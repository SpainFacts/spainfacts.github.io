"""Fuente dlt: actividad del Congreso de los Diputados (tema `congreso`).

Pregunta: ¿quién forma el Congreso, qué vota y qué aprueba?

Fuentes (todas del Congreso de los Diputados, https://www.congreso.es; reutilización libre con cita
de la fuente según su aviso legal; robots.txt solo prohíbe unos PDF de oposiciones y del BOCG y
/c/portal/update_language, nada de lo que se usa aquí). Peticiones espaciadas (1-1,5 s) y caché en
data/congreso_cache/ (fuera de git). Las legislaturas cerradas no cambian: su caché es permanente.

1) Composición (``congreso_diputados``): buscador de diputados (``/es/busqueda-de-diputados``,
   recurso ``searchDiputados``, POST con ``idLegislatura``), una petición por legislatura (I-XV).
   Trae por diputado y legislatura: codParlamentario, género (1 hombre, 2 mujer), grupo, formación,
   circunscripción, fecha de alta y de baja. Es la misma información que los ficheros de datos
   abiertos «Todos los diputados de la legislatura N» (https://www.congreso.es/es/opendata/diputados),
   que no traen el género ni el identificador.
   Trampa: un diputado que cambia de grupo aparece una sola vez con el grupo ÚLTIMO; el grupo «de
   inicio» no viene. Los sustitutos entran con fecha de alta posterior a la constitución.
2) Fecha de nacimiento (``congreso_nacimientos``): ficha de cada diputado
   (``mostrarFicha=true&codParlamentario=..&idLegislatura=XV``), texto «Nacido/a el <fecha>».
   Solo legislaturas X-XV (una petición por diputado). Algunas fichas antiguas no la traen.
3) Votaciones del Pleno (``congreso_votaciones`` y ``congreso_votaciones_grupos``): datos abiertos
   de votaciones (https://www.congreso.es/es/opendata/votaciones), legislaturas X-XV. La página de
   cada legislatura trae en JS ``var diasVotaciones = [...]``; la de cada día
   (``targetLegislatura=XV&targetDate=dd/mm/aaaa``) enlaza un ZIP por sesión con un JSON por
   votación (informacion, totales y el voto de cada diputado con su grupo). Se agrega al bajar:
   por votación y grupo se guardan los síes, noes, abstenciones y «no vota» (no se publica el voto
   diputado a diputado). El ZIP (1-3 MB con PDF y PNG) se borra tras leerlo.
   Trampas: votaciones por asentimiento sin voto individual (``asentimiento = Sí``); el campo
   ``grupo`` usa siglas que cambian entre legislaturas (seed congreso_grupos); el voto telemático ya
   viene sumado; algunos días tienen dos sesiones (dos ZIP).
4) Preguntas escritas al Gobierno (``congreso_preguntas``): buscador de iniciativas
   (``/es/busqueda-de-iniciativas``, recurso ``resourceIDopendataExport``, JSON de 100 en 100),
   tipo «Pregunta al Gobierno con respuesta escrita», filtrado por FECHA DE CIERRE día a día
   (``fechaDe=2``): así cada pregunta queda con su fecha de cierre (la del día consultado), además de
   las fechas de registro y calificación y el autor «Apellidos, Nombre (GP)» con las siglas del
   grupo. El export no trae la tramitación seguida (fecha de la contestación), por eso se usa el
   cierre. Trampas: pedir un fileIndex mayor que el último devuelve otra vez la última página (se
   para cuando llegan menos de 100 filas o se repiten); el día de la disolución caducan miles a la
   vez (más de 1.000: se siguen pidiendo páginas).
5) Iniciativas legislativas (``congreso_iniciativas``): mismo buscador, competencia «Función
   legislativa», filtrado por fecha de cierre MES a MES (resolución de un mes en la duración) y, para
   las que siguen abiertas, sin filtro de fecha. Proyectos (121), proposiciones de grupos (122), de
   diputados, del Senado (124), de comunidades autónomas (125), iniciativa legislativa popular (120).
6) Leyes aprobadas en la legislatura en curso (``congreso_leyes_aprobadas``): datos abiertos
   «Iniciativas legislativas aprobadas» (número de ley, título, fecha y boletín).
7) Presupuesto de la Sección 02 «Cortes Generales» (``congreso_presupuesto_cortes``): obligaciones
   reconocidas de la ejecución del Presupuesto del Estado de diciembre de cada año (resolución de la
   IGAE publicada en el BOE). Reutiliza el localizador (ingestion/defensa_boe.py) y el lector de
   tablas (ingestion/defensa.py) del tema defensa; los PDF se guardan en data/congreso_cache/boe.

Uso: ``python -m ingestion.congreso --rastrear votaciones|diputados|fichas|preguntas|legislativas
--legs 15,14`` llena la caché sin cargar nada; los recursos dlt llaman a lo mismo (lo que ya está en
caché no se vuelve a pedir).
"""

from __future__ import annotations

import argparse
import io
import json
import logging
import re
import time
import unicodedata
import zipfile
from datetime import date, datetime, timedelta
from pathlib import Path

import dlt
import requests

log = logging.getLogger(__name__)

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE = REPO_ROOT / "data" / "congreso_cache"
BASE = "https://www.congreso.es"
UA = "Mozilla/5.0 (spainfacts.org; datos abiertos)"
PAUSA = 1.2

ROMANO = {1: "I", 2: "II", 3: "III", 4: "IV", 5: "V", 6: "VI", 7: "VII", 8: "VIII", 9: "IX", 10: "X",
          11: "XI", 12: "XII", 13: "XIII", 14: "XIV", 15: "XV"}
# Fechas de constitución y de disolución (fin) de cada legislatura con votaciones o preguntas.
# Fuente: Congreso (FECHAINICIOLEGISLATURA/FECHAFINLEGISLATURA del fichero «Diput»; la XV se
# disolvió el 6/10/2026, fecha de baja de los diputados que no siguen en la Diputación Permanente).
LEGISLATURAS = {
    10: (date(2011, 12, 13), date(2016, 1, 13)),
    11: (date(2016, 1, 13), date(2016, 7, 19)),
    12: (date(2016, 7, 19), date(2019, 5, 21)),
    13: (date(2019, 5, 21), date(2019, 12, 3)),
    14: (date(2019, 12, 3), date(2023, 8, 17)),
    15: (date(2023, 8, 17), date(2026, 10, 6)),
}
LEG_ACTUAL = 15

_ses = requests.Session()
_ses.headers["User-Agent"] = UA
_ultima = [0.0]


def _espera():
    t = time.time() - _ultima[0]
    if t < PAUSA:
        time.sleep(PAUSA - t)
    _ultima[0] = time.time()


def _peticion(metodo: str, url: str, **kw) -> requests.Response:
    url = url if url.startswith("http") else BASE + url
    for intento in range(5):
        _espera()
        try:
            r = _ses.request(metodo, url, timeout=120, **kw)
            if r.status_code == 200:
                return r
            if r.status_code in (403, 404):
                r.raise_for_status()
        except requests.HTTPError as e:
            if e.response is not None and e.response.status_code in (403, 404):
                raise
            if intento == 4:
                raise
            log.warning("reintento %s %s: %s", intento + 1, url, e)
        except requests.RequestException as e:
            if intento == 4:
                raise
            log.warning("reintento %s %s: %s", intento + 1, url, e)
        time.sleep(5 * (intento + 1))
    r.raise_for_status()
    return r


def _json_cache(ruta: Path):
    return json.loads(ruta.read_text(encoding="utf-8")) if ruta.exists() else None


def _solo_cache() -> bool:
    """CONGRESO_SOLO_CACHE=1: los recursos leen solo lo que ya está en caché (pruebas sin red)."""
    import os
    return os.environ.get("CONGRESO_SOLO_CACHE", "") == "1"


def _guardar(ruta: Path, datos) -> None:
    ruta.parent.mkdir(parents=True, exist_ok=True)
    tmp = ruta.with_suffix(".tmp")
    tmp.write_text(json.dumps(datos, ensure_ascii=False), encoding="utf-8")
    tmp.replace(ruta)


def _fecha(s: str | None) -> date | None:
    if not s:
        return None
    m = re.search(r"(\d{1,2})/(\d{1,2})/(\d{4})", s)
    return date(int(m.group(3)), int(m.group(2)), int(m.group(1))) if m else None


def _norm(s) -> str:
    return unicodedata.normalize("NFKD", str(s or "")).encode("ascii", "ignore").decode().lower().strip()


# ------------------------------------------------------------------------------------- diputados
def diputados_leg(leg: int) -> list[dict]:
    destino = CACHE / "diputados" / f"leg{leg:02d}.json"
    datos = _json_cache(destino)
    vieja = destino.exists() and time.time() - destino.stat().st_mtime > 7 * 86400
    if datos is None or (leg == LEG_ACTUAL and vieja):
        url = ("/es/busqueda-de-diputados?p_p_id=diputadomodule&p_p_lifecycle=2&p_p_state=normal"
               "&p_p_mode=view&p_p_resource_id=searchDiputados&p_p_cacheability=cacheLevelPage")
        cuerpo = {"_diputadomodule_idLegislatura": str(leg), "_diputadomodule_genero": "0",
                  "_diputadomodule_grupo": "all", "_diputadomodule_tipo": "2",
                  "_diputadomodule_nombre": "", "_diputadomodule_apellidos": "",
                  "_diputadomodule_formacion": "all", "_diputadomodule_filtroProvincias": "[]",
                  "_diputadomodule_nombreCircunscripcion": ""}
        datos = _peticion("POST", url, data=cuerpo).json()["data"]
        _guardar(destino, datos)
    return datos


_MESES_EN = {m: i + 1 for i, m in enumerate("Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec".split())}


def nacimientos_leg(leg: int) -> dict:
    """{codParlamentario: 'aaaa-mm-dd' | None} leído de las fichas (caché compacta por legislatura)."""
    destino = CACHE / "nacimientos" / f"leg{leg:02d}.json"
    hechos = _json_cache(destino) or {}
    if _solo_cache():
        return hechos
    pendientes = [d["codParlamentario"] for d in diputados_leg(leg) if str(d["codParlamentario"]) not in hechos]
    for i, cod in enumerate(pendientes):
        url = (f"/es/busqueda-de-diputados?p_p_id=diputadomodule&p_p_lifecycle=0&p_p_state=normal"
               f"&p_p_mode=view&_diputadomodule_mostrarFicha=true&codParlamentario={cod}"
               f"&idLegislatura={ROMANO[leg]}")
        try:
            html = _peticion("GET", url).text
        except requests.RequestException as e:
            log.warning("ficha %s/%s: %s", leg, cod, e)
            continue
        m = re.search(r"Nacid[oa] el\s+\w{3}\s+(\w{3})\s+(\d{1,2})\s+[\d:]+\s+\w+\s+(\d{4})", html)
        hechos[str(cod)] = (f"{int(m.group(3)):04d}-{_MESES_EN[m.group(1)]:02d}-{int(m.group(2)):02d}"
                            if m and m.group(1) in _MESES_EN else None)
        if i % 25 == 0:
            _guardar(destino, hechos)
    _guardar(destino, hechos)
    return hechos


# ------------------------------------------------------------------------------------ votaciones
_VOT = "/es/opendata/votaciones?p_p_id=votaciones&p_p_lifecycle=0&p_p_state=normal&p_p_mode=view"


def dias_votacion(leg: int) -> list[str]:
    destino = CACHE / "votaciones" / f"dias_leg{leg:02d}.json"
    datos = _json_cache(destino)
    vieja = destino.exists() and time.time() - destino.stat().st_mtime > 86400
    if _solo_cache() and datos is None:
        return []
    if datos is None or (leg == LEG_ACTUAL and vieja and not _solo_cache()):
        html = _peticion("GET", f"{_VOT}&targetLegislatura={ROMANO[leg]}").text
        m = re.search(r"var diasVotaciones\s*=\s*\[([^\]]*)\]", html)
        datos = sorted({x.strip() for x in m.group(1).split(",") if x.strip()}) if m else []
        _guardar(destino, datos)
    return datos


def _voto(v: str) -> str:
    n = _norm(v)
    if n.startswith("si"):
        return "si"
    if n == "no":
        return "no"
    if n.startswith("absten"):
        return "abst"
    return "novota"


def _resumen_votacion(d: dict) -> dict:
    inf, tot = d.get("informacion", {}), d.get("totales", {})
    grupos: dict[str, dict] = {}
    for v in d.get("votaciones") or []:
        g = grupos.setdefault((v.get("grupo") or "").strip() or "?", {"si": 0, "no": 0, "abst": 0, "novota": 0})
        g[_voto(v.get("voto", ""))] += 1
    return {
        "sesion": inf.get("sesion"), "numero": inf.get("numeroVotacion"), "fecha": inf.get("fecha"),
        "titulo": (inf.get("titulo") or "").strip(), "texto": (inf.get("textoExpediente") or "").strip()[:600],
        "subgrupo": (inf.get("tituloSubGrupo") or "").strip()[:300],
        "texto_subgrupo": (inf.get("textoSubGrupo") or "").strip()[:300],
        "asentimiento": _norm(tot.get("asentimiento")).startswith("si"),
        "presentes": tot.get("presentes"), "a_favor": tot.get("afavor"), "en_contra": tot.get("enContra"),
        "abstenciones": tot.get("abstenciones"), "no_votan": tot.get("noVotan"),
        "grupos": grupos,
    }


def votaciones_dia(leg: int, dia: str) -> list[dict]:
    destino = CACHE / "votaciones" / f"leg{leg:02d}" / f"{dia}.json"
    datos = _json_cache(destino)
    if datos is not None:
        return datos
    if _solo_cache():
        return []
    f = f"{dia[6:8]}/{dia[4:6]}/{dia[:4]}"
    html = _peticion("GET", f"{_VOT}&targetLegislatura={ROMANO[leg]}&targetDate={f}").text
    zips = sorted(set(re.findall(r'href="(/webpublica/opendata/votaciones/[^"]+\.zip)"', html)))
    zips = [z for z in zips if f"/{dia}/" in z]
    sueltos = sorted(set(re.findall(r'href="(/webpublica/opendata/votaciones/[^"]+/Votacion\d+/[^"]+\.json)"', html)))
    datos = []
    for z in zips:
        try:
            contenido = _peticion("GET", z).content
        except requests.HTTPError:
            # algunos ZIP enlazados no existen (404): se bajan los JSON sueltos de esa sesión
            sesion = z.rsplit("/", 2)[0]
            for u in [s for s in sueltos if s.startswith(sesion + "/")]:
                try:
                    d = json.loads(_peticion("GET", u).content.decode("utf-8-sig"))
                except (requests.HTTPError, ValueError) as e:
                    log.warning("votación %s: %s", u, e)
                    continue
                r = _resumen_votacion(d)
                r["zip"] = u
                datos.append(r)
            continue
        with zipfile.ZipFile(io.BytesIO(contenido)) as zf:
            for nombre in zf.namelist():
                if not nombre.lower().endswith(".json"):
                    continue
                d = json.loads(zf.read(nombre).decode("utf-8-sig"))
                r = _resumen_votacion(d)
                r["zip"] = z
                datos.append(r)
    datos.sort(key=lambda r: (r["sesion"] or 0, r["numero"] or 0))
    _guardar(destino, datos)
    return datos


# ---------------------------------------------------------------------------- buscador iniciativas
_INI = ("/es/busqueda-de-iniciativas?p_p_id=iniciativas&p_p_lifecycle=2&p_p_state=normal&p_p_mode=view"
        "&p_p_resource_id={}&p_p_cacheability=cacheLevelPage")
_CLAVES = ("legislatura titulo texto autor competencias tipo tramitacion expedientes hasta tipo_tramitacion "
           "comision_competente fase organo fechaDe fechaDesde fechaHasta materias iniciativas_relacionadas "
           "iniciativas_origen iscc tipoTramitacion comisionCompetente").split()
_sesion_ini = [False]


def _exportar(**filtro) -> list[dict]:
    """Todas las filas del export JSON del buscador para un filtro (páginas de 100)."""
    if not _sesion_ini[0]:
        _peticion("GET", "/es/busqueda-de-iniciativas")
        _sesion_ini[0] = True
    filas, vistos, i = [], set(), 1
    while True:
        datos = {f"_iniciativas_{k}": "" for k in _CLAVES}
        datos["_iniciativas_fechaDe"] = "0"
        datos.update({f"_iniciativas_{k}": v for k, v in filtro.items()})
        datos.update({"_iniciativas_fileIndex": str(i), "_iniciativas_fileType": "json",
                      "_iniciativas_lastResult": str(i * 100)})
        r = _peticion("POST", _INI.format("resourceIDopendataExport"), data=datos)
        pagina = json.loads(r.content.decode("utf-8")) if r.content.strip() else []
        nuevas = [p for p in pagina if p.get("id_iniciativa") not in vistos]
        for p in nuevas:
            vistos.add(p.get("id_iniciativa"))
        filas.extend(nuevas)
        if len(pagina) < 100 or not nuevas:
            return filas
        i += 1


def _grupos_autor(autor: str) -> str:
    sig = sorted(set(re.findall(r"\(([^()]{1,25})\)", autor or "")))
    if sig:
        return ",".join(sig)
    return (autor or "").strip()[:120]


def preguntas_mes(leg: int, anio: int, mes: int) -> list[dict]:
    """Preguntas escritas cerradas en un mes (consultadas día a día por fecha de cierre)."""
    destino = CACHE / "preguntas" / f"leg{leg:02d}" / f"{anio}{mes:02d}.json"
    datos = _json_cache(destino)
    hoy = date.today()
    if datos is not None and (date(anio, mes, 1) < date(hoy.year, hoy.month, 1) - timedelta(days=40) or leg != LEG_ACTUAL):
        return datos
    if _solo_cache():
        return datos or []
    ini, fin = LEGISLATURAS[leg]
    datos = []
    d = date(anio, mes, 1)
    while d.month == mes:
        if ini <= d <= min(fin + timedelta(days=60), hoy):
            f = d.strftime("%d/%m/%Y")
            for p in _exportar(legislatura=str(leg), tipo="Pregunta al Gobierno con respuesta escrita",
                               fechaDe="2", fechaDesde=f, fechaHasta=f):
                if not str(p.get("id_iniciativa", "")).startswith("184/"):
                    continue
                datos.append({"id": p["id_iniciativa"], "presentada": p.get("fecha_presentado"),
                              "calificada": p.get("fecha_calificado"), "cierre": f,
                              "resultado": (p.get("resultado_tram") or "").strip(),
                              "grupos": _grupos_autor(p.get("autor", "")),
                              "n_autores": max(1, len(re.findall(r"\([^()]{1,25}\)", p.get("autor") or "")))})
        d += timedelta(days=1)
    _guardar(destino, datos)
    return datos


def preguntas_abiertas(leg: int) -> list[dict]:
    """Preguntas sin cierre (solo tiene sentido en la legislatura en curso)."""
    destino = CACHE / "preguntas" / f"leg{leg:02d}" / "abiertas.json"
    datos = _json_cache(destino)
    if datos is not None and time.time() - destino.stat().st_mtime < 7 * 86400:
        return datos
    if _solo_cache():
        return datos or []
    datos = [{"id": p["id_iniciativa"], "presentada": p.get("fecha_presentado"), "calificada": p.get("fecha_calificado"),
              "cierre": None, "resultado": (p.get("resultado_tram") or "").strip(), "grupos": _grupos_autor(p.get("autor", "")),
              "n_autores": 1}
             for p in _exportar(legislatura=str(leg), tipo="Pregunta al Gobierno con respuesta escrita",
                                tramitacion="En tramitación")
             if str(p.get("id_iniciativa", "")).startswith("184/")]
    _guardar(destino, datos)
    return datos


MUESTRA_PREGUNTAS = {12: 400, 13: 150, 14: 300, 15: 300}


def _total_preguntas(leg: int) -> int:
    destino = CACHE / "muestra" / f"total_leg{leg:02d}.json"
    datos = _json_cache(destino)
    if datos is None:
        if not _sesion_ini[0]:
            _peticion("GET", "/es/busqueda-de-iniciativas")
            _sesion_ini[0] = True
        cuerpo = {f"_iniciativas_{k}": "" for k in _CLAVES}
        cuerpo.update({"_iniciativas_legislatura": str(leg), "_iniciativas_fechaDe": "0",
                       "_iniciativas_tipo": "Pregunta al Gobierno con respuesta escrita", "_iniciativas_paginaActual": "1"})
        r = _peticion("POST", _INI.format("filtrarListado"), data=cuerpo).json()
        datos = int(r.get("iniciativas_encontradas") or 0)
        if not 0 < datos < 200_000:
            # a veces el buscador devuelve el total sin filtrar: se usa el mayor número ya bajado
            datos = max((int(p["id"].split("/")[1]) for f in (CACHE / "preguntas" / f"leg{leg:02d}").glob("*.json")
                         for p in (_json_cache(f) or [])), default=0)
        _guardar(destino, datos)
    return datos


def _tramites(html: str) -> list[dict]:
    """Trámites de la ficha de una iniciativa: [{'tramite', 'desde', 'hasta'}] en orden."""
    import html as _html
    s = re.sub(r"<script.*?</script>", " ", html, flags=re.S)
    s = _html.unescape(re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", s)))
    i = s.find("Tramitación seguida por la iniciativa")
    j = s.find("Boletines", i)
    if i < 0:
        return []
    trozo = s[i + len("Tramitación seguida por la iniciativa"): j if j > i else None]
    return [{"tramite": m.group(1).strip(), "desde": m.group(2), "hasta": m.group(3)}
            for m in re.finditer(r"([A-Za-zÁÉÍÓÚáéíóúÑñ ().]+?) desde (\d{2}/\d{2}/\d{4}) hasta (\d{2}/\d{2}/\d{4})", trozo)]


def preguntas_muestra(leg: int) -> list[dict]:
    """Muestra aleatoria (semilla fija) de preguntas escritas con su ficha: fechas de publicación en el
    BOCG y de llegada de la contestación del Gobierno («Gobierno / Contestación desde .. hasta ..»).

    El export del buscador no trae esas fechas y la fecha de cierre es la de PUBLICACIÓN de la
    respuesta (una o dos semanas después de recibirla): para medir el plazo del art. 190 hace falta la
    ficha, una petición por pregunta. Por eso se usa una muestra."""
    import random

    destino = CACHE / "muestra" / f"leg{leg:02d}.json"
    hechas = {d["id"]: d for d in (_json_cache(destino) or [])}
    if _solo_cache():
        return list(hechas.values())
    total = _total_preguntas(leg)
    ids = random.Random(1000 + leg).sample(range(1, total + 1), min(MUESTRA_PREGUNTAS.get(leg, 300), total))
    for k, n in enumerate(ids):
        ident = f"184/{n:06d}"
        if ident in hechas:
            continue
        url = ("/es/busqueda-de-iniciativas?p_p_id=iniciativas&p_p_lifecycle=0&p_p_state=normal&p_p_mode=view"
               f"&_iniciativas_mode=mostrarDetalle&_iniciativas_legislatura={ROMANO[leg]}&_iniciativas_id=184%2F{n:06d}")
        try:
            html = _peticion("GET", url).text
        except requests.HTTPError:
            continue
        import html as _html
        s = _html.unescape(re.sub(r"\s+", " ", re.sub(r"<[^>]+>", " ", re.sub(r"<script.*?</script>", " ", html, flags=re.S))))
        m = re.search(r"Presentado el (\d{2}/\d{2}/\d{4})\s*,\s*calificado el (\d{2}/\d{2}/\d{4})", s)
        res = re.search(r"Resultado tramitación (.+?) Tramitación seguida", s)
        hechas[ident] = {"id": ident, "presentada": m.group(1) if m else None, "calificada": m.group(2) if m else None,
                         "resultado": res.group(1).strip() if res else None, "tramites": _tramites(html)}
        if k % 20 == 0:
            _guardar(destino, list(hechas.values()))
    _guardar(destino, list(hechas.values()))
    return list(hechas.values())


def _meses(leg: int, margen_dias: int = 60):
    ini, fin = LEGISLATURAS[leg]
    fin = min(fin + timedelta(days=margen_dias), date.today())
    a, m = ini.year, ini.month
    while (a, m) <= (fin.year, fin.month):
        yield a, m
        a, m = (a + 1, 1) if m == 12 else (a, m + 1)


def legislativas_mes(leg: int, anio: int, mes: int) -> list[dict]:
    destino = CACHE / "legislativas" / f"leg{leg:02d}" / f"{anio}{mes:02d}.json"
    datos = _json_cache(destino)
    hoy = date.today()
    if datos is not None and (date(anio, mes, 1) < date(hoy.year, hoy.month, 1) - timedelta(days=40) or leg != LEG_ACTUAL):
        return datos
    if _solo_cache():
        return datos or []
    desde = date(anio, mes, 1)
    hasta = (date(anio + (mes == 12), mes % 12 + 1, 1) - timedelta(days=1))
    filas = _exportar(legislatura=str(leg), competencias="Función legislativa", fechaDe="2",
                      fechaDesde=desde.strftime("%d/%m/%Y"), fechaHasta=hasta.strftime("%d/%m/%Y"))
    datos = [{"id": p["id_iniciativa"], "titulo": (p.get("titulo") or "").strip()[:500], "autor": (p.get("autor") or "").strip()[:200],
              "presentada": p.get("fecha_presentado"), "calificada": p.get("fecha_calificado"),
              "mes_cierre": f"{anio}-{mes:02d}", "resultado": (p.get("resultado_tram") or "").strip()} for p in filas]
    _guardar(destino, datos)
    return datos


def legislativas_todas(leg: int) -> list[dict]:
    """Todas las iniciativas legislativas de la legislatura (con y sin cierre)."""
    destino = CACHE / "legislativas" / f"leg{leg:02d}" / "todas.json"
    datos = _json_cache(destino)
    if datos is not None and (leg != LEG_ACTUAL or time.time() - destino.stat().st_mtime < 7 * 86400):
        return datos
    if _solo_cache():
        return datos or []
    filas = []
    ini, fin = LEGISLATURAS[leg]
    for anio in range(ini.year, min(fin.year, date.today().year) + 1):   # por año de registro (<1.000)
        filas += _exportar(legislatura=str(leg), competencias="Función legislativa", fechaDe="0",
                           fechaDesde=f"01/01/{anio}", fechaHasta=f"31/12/{anio}")
    datos = [{"id": p["id_iniciativa"], "titulo": (p.get("titulo") or "").strip()[:500], "autor": (p.get("autor") or "").strip()[:200],
              "presentada": p.get("fecha_presentado"), "calificada": p.get("fecha_calificado"),
              "resultado": (p.get("resultado_tram") or "").strip()} for p in filas]
    _guardar(destino, datos)
    return datos


# ------------------------------------------------------------------------------------ opendata
def _opendata(pagina: str, prefijo: str) -> list[dict]:
    destino = CACHE / "opendata" / f"{prefijo}.json"
    if not destino.exists() or time.time() - destino.stat().st_mtime > 86400:
        html = _peticion("GET", f"/es/opendata/{pagina}").text
        m = re.search(rf'href="(/webpublica/opendata/{pagina}/{prefijo}__\d+\.json)"', html)
        if not m:
            raise RuntimeError(f"no encuentro {prefijo} en /es/opendata/{pagina}")
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_bytes(_peticion("GET", m.group(1)).content)
    return json.loads(destino.read_text(encoding="utf-8"))


# ---------------------------------------------------------------------------- presupuesto Cortes
def presupuesto_cortes(desde: int = 2008) -> list[dict]:
    from ingestion.defensa import _parse_boe_presupuesto
    from ingestion.defensa_boe import localizar

    # localizar() guarda {anio: {"id", "pdf", ...}} en <cache>/boe_igae_diciembre.json y solo busca lo que falta
    if _solo_cache():
        fichero = CACHE / "boe" / "boe_igae_diciembre.json"
        indice = json.loads(fichero.read_text(encoding="utf-8")) if fichero.exists() else {}
    else:
        indice = localizar(range(desde, date.today().year), CACHE / "boe")
    filas = []
    for anio, info in sorted(indice.items(), key=lambda x: int(x[0])):
        if not info or not info.get("id"):
            continue
        ident = info["id"]
        pdf = CACHE / "boe" / f"{ident}.pdf"
        if not pdf.exists():
            otra = REPO_ROOT / "data" / "defensa_cache" / "boe" / f"{ident}.pdf"
            contenido = otra.read_bytes() if otra.exists() else _peticion("GET", info["pdf"]).content
            pdf.parent.mkdir(parents=True, exist_ok=True)
            pdf.write_bytes(contenido)
        leida = CACHE / "boe" / f"{ident}.cortes.json"   # leer el PDF tarda: se guarda lo extraído
        extraidas = _json_cache(leida)
        if extraidas is None:
            extraidas = [{"anio": int(anio), "boe": ident,
                          "credito_inicial_miles_eur": f.get("credito_inicial_miles_eur"),
                          "credito_definitivo_miles_eur": f.get("credito_definitivo_miles_eur"),
                          "obligaciones_miles_eur": f.get("obligaciones_miles_eur")}
                         for f in _parse_boe_presupuesto(int(anio), pdf.read_bytes(), ident)
                         if f["estado"] == "ejecucion" and _norm(f["seccion"]) == "cortes generales"]
            _guardar(leida, extraidas)
        filas += extraidas
    return filas


# ---------------------------------------------------------------------------------- fuente dlt
LEGS_DIPUTADOS = list(range(1, 16))
LEGS_FICHAS = [10, 11, 12, 13, 14, 15]
LEGS_VOTACIONES = [10, 11, 12, 13, 14, 15]
LEGS_PREGUNTAS = [12, 13, 14, 15]
LEGS_LEGISLATIVAS = [10, 11, 12, 13, 14, 15]


@dlt.source(name="congreso")
def congreso():
    @dlt.resource(name="congreso_diputados", write_disposition="replace")
    def diputados():
        for leg in LEGS_DIPUTADOS:
            for d in diputados_leg(leg):
                yield {"legislatura": leg, "cod_parlamentario": d.get("codParlamentario"),
                       "apellidos_nombre": d.get("apellidosNombre"), "genero": d.get("genero"),
                       "grupo": d.get("grupo"), "formacion": d.get("formacion"),
                       "id_circunscripcion": d.get("idCircunscripcion"), "circunscripcion": d.get("nombreCircunscripcion"),
                       "fecha_alta": _fecha(d.get("fchAlta")), "fecha_baja": _fecha(d.get("fchBaja"))}

    @dlt.resource(name="congreso_nacimientos", write_disposition="replace")
    def nacimientos():
        for leg in LEGS_FICHAS:
            for cod, f in nacimientos_leg(leg).items():
                yield {"legislatura": leg, "cod_parlamentario": int(cod),
                       "fecha_nacimiento": date.fromisoformat(f) if f else None}

    @dlt.resource(name="congreso_votaciones", write_disposition="replace")
    def votaciones():
        for leg in LEGS_VOTACIONES:
            for dia in dias_votacion(leg):
                for v in votaciones_dia(leg, dia):
                    yield {"legislatura": leg, "fecha": date(int(dia[:4]), int(dia[4:6]), int(dia[6:8])),
                           "sesion": v["sesion"], "numero": v["numero"], "titulo": v["titulo"], "texto": v["texto"],
                           "subgrupo": v["subgrupo"], "texto_subgrupo": v["texto_subgrupo"],
                           "asentimiento": v["asentimiento"], "presentes": v["presentes"], "a_favor": v["a_favor"],
                           "en_contra": v["en_contra"], "abstenciones": v["abstenciones"], "no_votan": v["no_votan"]}

    @dlt.resource(name="congreso_votaciones_grupos", write_disposition="replace")
    def votaciones_grupos():
        for leg in LEGS_VOTACIONES:
            for dia in dias_votacion(leg):
                for v in votaciones_dia(leg, dia):
                    for g, c in v["grupos"].items():
                        yield {"legislatura": leg, "fecha": date(int(dia[:4]), int(dia[4:6]), int(dia[6:8])),
                               "sesion": v["sesion"], "numero": v["numero"], "grupo_siglas": g,
                               "si": c["si"], "no": c["no"], "abst": c["abst"], "novota": c["novota"]}

    @dlt.resource(name="congreso_preguntas", write_disposition="replace")
    def preguntas():
        for leg in LEGS_PREGUNTAS:
            filas = []
            for a, m in _meses(leg):
                filas += preguntas_mes(leg, a, m)
            if leg == LEG_ACTUAL and date.today() <= LEGISLATURAS[leg][1]:
                filas += preguntas_abiertas(leg)
            vistos = set()
            for p in filas:
                if p["id"] in vistos:
                    continue
                vistos.add(p["id"])
                yield {"legislatura": leg, "id_iniciativa": p["id"], "fecha_presentada": _fecha(p["presentada"]),
                       "fecha_calificada": _fecha(p["calificada"]), "fecha_cierre": _fecha(p["cierre"]),
                       "resultado": p["resultado"], "grupos_autores": p["grupos"], "n_autores": p["n_autores"]}

    @dlt.resource(name="congreso_preguntas_muestra", write_disposition="replace")
    def preguntas_muestra_r():
        def fin(tramites, clave):
            for t in tramites:
                if clave in t["tramite"].lower():
                    return _fecha(t["hasta"])
            return None
        for leg in LEGS_PREGUNTAS:
            for p in preguntas_muestra(leg):
                if not p.get("presentada"):
                    continue  # número sin pregunta (ficha vacía)
                tr = p.get("tramites") or []
                yield {"legislatura": leg, "id_iniciativa": p["id"], "fecha_presentada": _fecha(p["presentada"]),
                       "fecha_calificada": _fecha(p["calificada"]), "resultado": p.get("resultado"),
                       "fecha_publicacion": fin(tr, "publicaci"), "fecha_contestacion": fin(tr, "contestaci"),
                       "fecha_cierre": fin(tr, "concluido"), "n_tramites": len(tr),
                       "tramites": "; ".join(f"{t['tramite']} {t['desde']}-{t['hasta']}" for t in tr)}

    @dlt.resource(name="congreso_iniciativas", write_disposition="replace")
    def iniciativas():
        for leg in LEGS_LEGISLATIVAS:
            cierre = {}
            for a, m in _meses(leg, margen_dias=60):
                for p in legislativas_mes(leg, a, m):
                    cierre[p["id"]] = p["mes_cierre"]
            for p in legislativas_todas(leg):
                mc = cierre.get(p["id"])
                yield {"legislatura": leg, "id_iniciativa": p["id"], "titulo": p["titulo"], "autor": p["autor"],
                       "fecha_presentada": _fecha(p["presentada"]), "fecha_calificada": _fecha(p["calificada"]),
                       "mes_cierre": date(int(mc[:4]), int(mc[5:7]), 1) if mc else None, "resultado": p["resultado"]}

    @dlt.resource(name="congreso_leyes_aprobadas", write_disposition="replace")
    def leyes_aprobadas():
        for p in _opendata("iniciativas", "IniciativasLegislativasAprobadas"):
            yield {"tipo": p.get("TIPO"), "numero_ley": p.get("NUMERO_LEY"), "titulo": p.get("TITULO_LEY"),
                   "fecha_ley": _fecha(p.get("FECHA_LEY")), "fecha_boletin": _fecha(p.get("FECHA_BOLETIN")),
                   "numero_boletin": p.get("NUMERO_BOLETIN")}

    @dlt.resource(name="congreso_presupuesto_cortes", write_disposition="replace")
    def presupuesto():
        yield from presupuesto_cortes()

    return [diputados, nacimientos, votaciones, votaciones_grupos, preguntas, preguntas_muestra_r, iniciativas, leyes_aprobadas, presupuesto]


def main() -> None:
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    ap = argparse.ArgumentParser()
    ap.add_argument("--rastrear", required=True,
                    choices=["votaciones", "diputados", "fichas", "preguntas", "legislativas", "presupuesto", "muestra"])
    ap.add_argument("--legs", default="15")
    a = ap.parse_args()
    legs = [int(x) for x in a.legs.split(",")]
    for leg in legs:
        if a.rastrear == "diputados":
            print(leg, len(diputados_leg(leg)), flush=True)
        elif a.rastrear == "fichas":
            n = nacimientos_leg(leg)
            print(leg, len(n), sum(1 for v in n.values() if v), flush=True)
        elif a.rastrear == "votaciones":
            dias = dias_votacion(leg)
            for i, dia in enumerate(dias):
                v = votaciones_dia(leg, dia)
                print(leg, i + 1, "/", len(dias), dia, len(v), flush=True)
        elif a.rastrear == "preguntas":
            for an, m in _meses(leg):
                print(leg, an, m, len(preguntas_mes(leg, an, m)), flush=True)
        elif a.rastrear == "muestra":
            m = preguntas_muestra(leg)
            print(leg, "muestra", len(m), sum(1 for x in m if x["tramites"]), flush=True)
        elif a.rastrear == "legislativas":
            print(leg, "todas", len(legislativas_todas(leg)), flush=True)
            for an, m in _meses(leg):
                print(leg, an, m, len(legislativas_mes(leg, an, m)), flush=True)
    if a.rastrear == "presupuesto":
        for f in presupuesto_cortes():
            print(f)


if __name__ == "__main__":
    main()
