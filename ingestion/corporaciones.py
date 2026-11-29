"""Fuente dlt de las corporaciones municipales (concejales) y del contacto de cada ayuntamiento.

Alimenta dos tablas que lee también el proyecto «competencias» del dueño
(contrato en data/huecos/encargos/competencias/contrato-spainfacts.md):
`concejales_actuales` y `municipios_contacto`.

1) Concejales del mandato 2023-2027 (recurso corporaciones_concejales)
   a) Registro de cargos electos locales del Ministerio de Política Territorial
      (portal de concejales, https://concejales.redsara.es/consulta/). El Excel que ya
      descarga ingestion/alcaldes.py (getAlcaldesLegislatura) trae SOLO la alcaldía
      (8.132 filas: Alcalde, Alcalde en Funciones, Presidente Gestor). Se prueban las
      descargas de corporación completa de CORPORACION_URLS; si alguna devuelve un
      Excel con concejales (columna CARGO con «Concejal»), se usa ese registro
      (origen = 'registro_cargos_electos').
      Trampa: el portal entra a menudo en «Servicio en mantenimiento» (devuelve 200 con
      una página HTML, no un error). Se detecta por el contenido (un .xlsx empieza por PK).
   b) Respaldo: candidatos electos de las elecciones municipales del 28 de mayo de 2023
      (Ministerio del Interior, infoelectoral, ZIP 04202305_MUNI.zip):
        04042305.DAT  candidatos de municipios de 250 o más habitantes (listas cerradas):
                      pos 10-11 provincia, 13-15 municipio, 16-21 candidatura,
                      22-24 orden, 25 T/S (titular/suplente), 26-100 nombre y apellidos,
                      101 sexo, 120 elegido (S/N)
        12042305.DAT  candidatos de municipios de menos de 250 habitantes (listas
                      abiertas): pos 1-2 tipo de municipio (08/09), 10-11 provincia,
                      12-14 municipio, 15-20 candidatura, 26-100 nombre, 101 sexo,
                      120-122 votos del candidato, 123 elegido (S/N)
      (origen = 'interior_electos_2023'). Es la corporación que salió de las urnas, no la
      vigente: no recoge renuncias, sustituciones ni cargos (teniente de alcalde...). La
      alcaldía vigente se toma en dbt de alcaldes_actuales.
      Trampa: en los municipios de concejo abierto no se eligen concejales (solo alcalde).
      ~67.000 electos (55.880 + 11.096).
   El partido se guarda con la etiqueta de la fuente; la familia se asigna en dbt.

2) Contacto de los ayuntamientos (recursos corporaciones_bdgel, corporaciones_dir3,
   corporaciones_wikidata, corporaciones_webs). Se leen los ficheros oficiales que ya
   descarga el robot de portales (ingestion/transparencia_robot/, carpeta
   data/transparencia_robot_cache o la que diga CORPORACIONES_ROBOT_CACHE):
     bdgel_direcciones.json  Base de Datos General de Entidades Locales (Hacienda, SGFAL):
                             dirección, CP, localidad, teléfono y web de cada entidad.
                             Trampa: su campo email es a menudo un buzón nominativo o de un
                             servicio (presupuestos@...): NO se carga.
                             Trampa: caCodigo es el código de comunidad de Hacienda (≠ INE);
                             aquí solo se usa provincia + corporación (= código INE).
     dir3_eell.xlsx          DIR3, unidades de las entidades locales (CTT, administración
                             electrónica): código L01 + INE (5) + dígito de control, NIF y
                             correo de contacto de la unidad (hoja «Unidades EELL», fila 2 de
                             cabecera; el formato «read_only» de openpyxl necesita
                             reset_dimensions porque la hoja declara mal su tamaño).
     wikidata_p856.json      web oficial (P856) por código INE (P772) de Wikidata.
   corporaciones_webs es una comprobación propia: para cada ayuntamiento con web conocida
   (BDGEL o, si no, Wikidata) se pide su robots.txt y, solo si lo permite, la portada
   (una petición por web, en serie y con pausa dentro de cada dominio). Se anota si
   responde por https, la URL final y los enlaces de la portada a la sede electrónica y
   al portal de transparencia. No se sigue ningún otro enlace, no se rodean cortafuegos
   ni retos anti-robots (se anotan como no comprobados) y no se adivinan subdominios.
   Caché de 30 días en data/corporaciones_cache/webs.jsonl.

Licencias: Interior y Política Territorial, reutilización (Ley 37/2007); BDGEL (Hacienda)
y DIR3 (CTT), reutilización con cita; Wikidata, CC0.
"""

from __future__ import annotations

import io
import json
import logging
import os
import re
import threading
import time
import urllib.parse
import zipfile
from concurrent.futures import ThreadPoolExecutor
from datetime import date, datetime, timedelta
from pathlib import Path

import dlt
import requests
from openpyxl import load_workbook

from ingestion.alcaldes import MANDATO_ACTUAL, _codigo_ine, _fecha, _filas, _texto

log = logging.getLogger("corporaciones")

UA = "spainfacts.org; datos abiertos"
CABECERAS = {"User-Agent": UA}
CACHE = Path("data/corporaciones_cache")

CORPORACION_URLS = [
    "https://concejales.redsara.es/consulta/getConcejalesLegislatura",
]
INTERIOR_URL = "https://infoelectoral.interior.gob.es/estaticos/docxl/apliextr/04202305_MUNI.zip"


def _cache_robot() -> Path:
    return Path(os.environ.get("CORPORACIONES_ROBOT_CACHE", "data/transparencia_robot_cache"))


def _get(url: str, timeout: int = 300, intentos: int = 3) -> bytes:
    ultimo = None
    for i in range(intentos):
        try:
            r = requests.get(url, timeout=timeout, headers=CABECERAS)
            r.raise_for_status()
            return r.content
        except requests.RequestException as e:  # noqa: PERF203
            ultimo = e
            time.sleep(5 * (i + 1))
    raise ultimo  # type: ignore[misc]


def _descargar_cache(url: str, nombre: str) -> bytes:
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if ruta.exists() and ruta.stat().st_size > 0:
        return ruta.read_bytes()
    contenido = _get(url)
    ruta.write_bytes(contenido)
    return contenido


# ---------------------------------------------------------------- concejales

def _registro_completo() -> list[dict] | None:
    """Corporación completa del registro de cargos electos, si el portal la sirve."""
    for url in CORPORACION_URLS:
        try:
            contenido = _get(url, intentos=1)
        except requests.RequestException as e:
            log.warning("Registro de concejales no disponible (%s): %s", url, e)
            continue
        if not contenido.startswith(b"PK"):
            log.warning("Registro de concejales: %s no devuelve un Excel (¿mantenimiento?)", url)
            continue
        filas = []
        for r in _filas(contenido):
            codigo, cod_mun = _codigo_ine(r.get("CODIGO INE"))
            if not cod_mun:
                continue
            partes = [_texto(r.get(c)) for c in ("NOMBRE", "1ER APELLIDO", "2O APELLIDO")]
            filas.append({
                "origen": "registro_cargos_electos",
                "mandato": MANDATO_ACTUAL,
                "cod_mun": cod_mun,
                "municipio_fuente": _texto(r.get("MUNICIPIO")),
                "nombre": " ".join(p for p in partes if p) or None,
                "cargo": _texto(r.get("CARGO")),
                "partido_original": _texto(r.get("PARTIDO") or r.get("LISTA")),
                "cod_candidatura": None,
                "sexo": _texto(r.get("SEXO")),
                "orden": None,
                "fecha_posesion": _fecha(r.get("FECHA DE POSESION") or r.get("FECHA POSESION")),
            })
        if any((f["cargo"] or "").upper().startswith("CONCEJAL") for f in filas):
            return filas
        log.warning("Registro de concejales: %s no trae concejales", url)
    return None


def _txt(linea: str, ini: int, fin: int) -> str:
    return linea[ini - 1:fin].strip()


def _electos_interior() -> list[dict]:
    contenido = _descargar_cache(INTERIOR_URL, "04202305_MUNI.zip")
    filas: list[dict] = []
    with zipfile.ZipFile(io.BytesIO(contenido)) as z:
        siglas = {}
        for linea in z.read("03042305.DAT").decode("latin-1").splitlines():
            # 03: 9-14 código de candidatura, 15-64 siglas
            siglas[linea[8:14]] = linea[14:64].strip()
        for linea in z.read("04042305.DAT").decode("latin-1").splitlines():
            if len(linea) < 120 or linea[119] != "S":
                continue
            cod = _txt(linea, 16, 21)
            filas.append({
                "cod_mun": _txt(linea, 10, 11) + _txt(linea, 13, 15),
                "cod_candidatura": cod,
                "orden": int(_txt(linea, 22, 24) or 0),
                "nombre": " ".join(p for p in (_txt(linea, 26, 50), _txt(linea, 51, 75), _txt(linea, 76, 100)) if p),
                "sexo": _txt(linea, 101, 101),
                "votos_candidato": None,
                "tamano": "250 o más habitantes",
                "partido_original": siglas.get(cod),
            })
        for linea in z.read("12042305.DAT").decode("latin-1").splitlines():
            if len(linea) < 123 or linea[122] != "S":
                continue
            cod = _txt(linea, 15, 20)
            filas.append({
                "cod_mun": _txt(linea, 10, 11) + _txt(linea, 12, 14),
                "cod_candidatura": cod,
                "orden": None,
                "nombre": " ".join(p for p in (_txt(linea, 26, 50), _txt(linea, 51, 75), _txt(linea, 76, 100)) if p),
                "sexo": _txt(linea, 101, 101),
                "votos_candidato": int(_txt(linea, 120, 122) or 0),
                "tamano": "100 a 249 habitantes" if linea[:2] == "08" else "menos de 100 habitantes",
                "partido_original": siglas.get(cod),
            })
    for f in filas:
        f.update({
            "origen": "interior_electos_2023",
            "mandato": MANDATO_ACTUAL,
            "municipio_fuente": None,
            "cargo": "Concejal",
            "fecha_posesion": None,
        })
    return filas


@dlt.resource(
    name="corporaciones_concejales",
    write_disposition="replace",
    # columnas que en una de las dos fuentes vienen siempre vacías
    columns={
        "fecha_posesion": {"data_type": "date"},
        "municipio_fuente": {"data_type": "text"},
        "cod_candidatura": {"data_type": "text"},
        "sexo": {"data_type": "text"},
        "orden": {"data_type": "bigint"},
        "votos_candidato": {"data_type": "bigint"},
        "tamano": {"data_type": "text"},
    },
)
def corporaciones_concejales():
    """Miembros de las corporaciones del mandato 2023-2027 (registro o, si no, electos de 2023)."""
    filas = _registro_completo() or []
    con_registro = {f["cod_mun"] for f in filas}
    # respaldo de Interior solo para los municipios que el registro no trae
    respaldo = [f for f in _electos_interior() if f["cod_mun"] not in con_registro]
    if respaldo:
        log.warning("Electos de 2023 de Interior como respaldo en %d municipios",
                    len({f["cod_mun"] for f in respaldo}))
    yield from filas
    yield from respaldo


# ------------------------------------------------------------------ contacto

def _limpio(valor) -> str | None:
    t = re.sub(r"\s+", " ", str(valor or "")).strip()
    return t or None


@dlt.resource(name="corporaciones_bdgel", write_disposition="replace")
def corporaciones_bdgel():
    """Ayuntamientos de la BDGEL (Hacienda) con dirección, teléfono y web."""
    datos = json.loads((_cache_robot() / "bdgel_direcciones.json").read_text(encoding="utf-8"))
    for r in datos:
        if r.get("tipoEntePrincipalCodigo") != "A" or r.get("tipoEntePrincipalODependienteCodigo") != "A":
            continue
        yield {
            "cod_mun": str(r.get("provinciaCodigo", "")).zfill(2) + str(r.get("corporacion", "")).zfill(3),
            "nombre": _limpio(r.get("nombreCorporacion")),
            "tipo_via": _limpio(r.get("abreviatura")),
            "via": _limpio(r.get("nombreVia")),
            "numero": _limpio(r.get("numeroVia")),
            "codigo_postal": _limpio(r.get("codigoPostal")),
            "localidad": _limpio(r.get("localidad")),
            "telefono": _limpio(r.get("telefono")),
            "web": _limpio(r.get("siteWeb")),
        }


@dlt.resource(name="corporaciones_dir3", write_disposition="replace")
def corporaciones_dir3():
    """Unidades raíz de los ayuntamientos en DIR3 (L01 + INE + control), con NIF y correo."""
    libro = load_workbook(_cache_robot() / "dir3_eell.xlsx", read_only=True, data_only=True)
    hoja = libro["Unidades EELL"]
    hoja.reset_dimensions()
    cab = None
    for fila in hoja.iter_rows(values_only=True):
        if cab is None:
            if fila and "C_ID_UD_ORGANICA" in fila:
                cab = {}
                for i, c in enumerate(fila):
                    if c and c not in cab:  # C_DNM_UD_ORGANICA se repite: vale la primera
                        cab[c] = i
            continue
        def v(col):
            i = cab.get(col)
            return fila[i] if i is not None and i < len(fila) else None
        uid = _limpio(v("C_ID_UD_ORGANICA"))
        if not uid or not uid.startswith("L01") or len(uid) != 9:
            continue
        yield {
            "dir3": uid,
            "cod_mun": uid[3:8],
            "nombre": _limpio(v("C_DNM_UD_ORGANICA")),
            "nivel_jerarquico": _limpio(v("N_NIVEL_JERARQUICO")),
            "unidad_raiz": _limpio(v("C_ID_DEP_UD_PRINCIPAL")),
            "estado": _limpio(v("C_ID_ESTADO")),
            "nif": _limpio(v("NIF_CIF")),
            "correo": (_limpio(v("CONTACTOS")) or "").lower() or None,
        }
    libro.close()


def _wikidata() -> dict[str, str]:
    ruta = _cache_robot() / "wikidata_p856.json"
    try:
        return json.loads(ruta.read_text(encoding="utf-8"))
    except UnicodeDecodeError:
        return json.loads(ruta.read_text(encoding="latin-1"))


@dlt.resource(name="corporaciones_wikidata", write_disposition="replace")
def corporaciones_wikidata():
    """Web oficial (P856) de cada municipio en Wikidata, por código INE."""
    for cod, url in _wikidata().items():
        if re.fullmatch(r"\d{5}", str(cod)) and url:
            yield {"cod_mun": str(cod), "web": str(url).strip()}


# --------------------------------------------------- comprobación de las webs

def normalizar_web(url: str | None) -> str | None:
    if not url:
        return None
    u = url.strip()
    if not u or " " in u or "@" in u:
        return None
    if any(e in u.lower() for e in ("no tiene", "sintiene", "notiene", "sinweb", "enconstruccion")):
        return None
    if not re.search(r"[a-z0-9-]+\.[a-z]{2,}", u.lower()):
        return None
    if not re.match(r"https?://", u, re.I):
        u = "http://" + u.lstrip("/")
    p = urllib.parse.urlsplit(u)
    host = re.sub(r"\.{2,}", ".", (p.hostname or "").lower()).strip(".")
    try:
        host = host.encode("idna").decode("ascii")  # dominios con ñ o tildes
    except UnicodeError:
        return None
    if not host or not re.fullmatch(r"[a-z0-9.-]+", host):
        return None
    return urllib.parse.urlunsplit((p.scheme.lower(), host, p.path.rstrip("/"), "", ""))


def _dominio(host: str) -> str:
    partes = host.split(".")
    if len(partes) >= 3 and partes[-2] in ("com", "org", "gob", "net", "edu", "nom"):
        return ".".join(partes[-3:])
    return ".".join(partes[-2:])


SEDE_HOST = re.compile(
    r"(sedelectronica\.es|sedipualba\.es|eadministracio\.cat|seu-e\.cat|sedeelectronica|"
    r"(^|\.)sede\.|(^|\.)seu\.|(^|\.)egoitza\.|carpetaciudadana|sede\.dip|sede\.dival|"
    r"seuelectronica|eadmin)", re.I)
SEDE_TEXTO = re.compile(r"sede\s+electr|seu\s+electr|egoitza\s+elektroniko", re.I)
TRANSP = re.compile(r"transpar[eèé]n|gardentasun", re.I)
ENLACE = re.compile(r"<a\b[^>]*?href\s*=\s*[\"']([^\"'#]+)[\"'][^>]*>(.*?)</a>", re.I | re.S)


def _enlaces(html: str, base: str):
    for href, texto in ENLACE.findall(html):
        href = href.strip()
        if href.lower().startswith(("javascript:", "mailto:", "tel:")):
            continue
        absoluta = urllib.parse.urljoin(base, href)
        if not absoluta.lower().startswith(("http://", "https://")):
            continue
        texto = re.sub(r"<[^>]+>|\s+", " ", texto).strip()
        yield absoluta, texto


def _buscar_enlaces(html: str, base: str) -> tuple[str | None, str | None]:
    sede = transp = None
    for url, texto in _enlaces(html, base):
        host = urllib.parse.urlsplit(url).hostname or ""
        if sede is None and (SEDE_HOST.search(host) or SEDE_TEXTO.search(texto) or
                             re.search(r"/sede[-_]?electr|/seu[-_]?electr", url, re.I)):
            sede = url
        if transp is None and (TRANSP.search(texto) or TRANSP.search(url)):
            transp = url
        if sede and transp:
            break
    return sede, transp


def _comprobar(web: str) -> dict:
    """robots.txt y, si lo permite, la portada. Una sola petición de cada tipo."""
    from protego import Protego

    p = urllib.parse.urlsplit(web)
    host = p.hostname
    res = {"robots_permite": None, "estado_http": None, "https": None, "url_final": None,
           "sede_enlazada": None, "transparencia_enlazada": None, "error": None,
           "fecha_comprobacion": date.today().isoformat()}
    sesion = requests.Session()
    sesion.headers.update({"User-Agent": UA, "Accept-Language": "es"})
    esquema = None
    robots = None
    for esq in ("https", "http"):
        try:
            r = sesion.get(f"{esq}://{host}/robots.txt", timeout=(8, 15), allow_redirects=True)
            esquema = esq
            if r.status_code == 200 and "text/plain" in r.headers.get("Content-Type", "") and len(r.content) < 500_000:
                robots = r.text
            elif r.status_code in (401, 403):
                robots = "User-agent: *\nDisallow: /"
            break
        except requests.RequestException as e:
            res["error"] = type(e).__name__
    if esquema is None:
        return res
    res["https"] = esquema == "https"
    portada = f"{esquema}://{host}{p.path or '/'}"
    if robots is not None and not Protego.parse(robots).can_fetch(portada, UA):
        res["robots_permite"] = False
        return res
    res["robots_permite"] = True
    time.sleep(1)
    try:
        r = sesion.get(portada, timeout=(8, 20), allow_redirects=True, stream=True)
        cuerpo = r.raw.read(2_000_000, decode_content=True)
        r.close()
        res["estado_http"] = r.status_code
        res["url_final"] = r.url
        res["error"] = None
        tipo = r.headers.get("Content-Type", "")
        if r.status_code == 200 and "html" in tipo:
            html = cuerpo.decode(r.encoding or "utf-8", errors="replace")
            if "TSPD" in html[:3000] or "captcha" in html[:5000].lower() or "Sede Indeterminada" in html:
                res["error"] = "reto_o_comodin"
            else:
                res["sede_enlazada"], res["transparencia_enlazada"] = _buscar_enlaces(html, r.url)
                if res["sede_enlazada"] is None and SEDE_HOST.search(urllib.parse.urlsplit(r.url).hostname or ""):
                    res["sede_enlazada"] = r.url  # la web registrada es ya la sede
    except requests.RequestException as e:
        res["error"] = type(e).__name__
    return res


def _webs_a_comprobar() -> dict[str, tuple[str, str]]:
    webs: dict[str, tuple[str, str]] = {}
    for r in corporaciones_bdgel():
        w = normalizar_web(r["web"])
        if w:
            webs[r["cod_mun"]] = (w, "bdgel")
    for cod, url in _wikidata().items():
        w = normalizar_web(url)
        if w and re.fullmatch(r"\d{5}", str(cod)) and cod not in webs:
            webs[cod] = (w, "wikidata")
    return webs


@dlt.resource(
    name="corporaciones_webs",
    write_disposition="replace",
    columns={
        "robots_permite": {"data_type": "bool"},
        "estado_http": {"data_type": "bigint"},
        "https": {"data_type": "bool"},
        "url_final": {"data_type": "text"},
        "sede_enlazada": {"data_type": "text"},
        "transparencia_enlazada": {"data_type": "text"},
        "error": {"data_type": "text"},
        "fecha_comprobacion": {"data_type": "date"},
    },
)
def corporaciones_webs():
    """Comprobación propia de la web de cada ayuntamiento (robots.txt + portada)."""
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / "webs.jsonl"
    previas: dict[str, dict] = {}
    if ruta.exists():
        for linea in ruta.read_text(encoding="utf-8").splitlines():
            d = json.loads(linea)
            previas[d["cod_mun"] + "|" + d["web"]] = d
    limite = (date.today() - timedelta(days=30)).isoformat()
    webs = _webs_a_comprobar()
    pendientes: dict[str, list[tuple[str, str, str]]] = {}
    resultados: list[dict] = []
    for cod, (web, origen) in webs.items():
        prev = previas.get(cod + "|" + web)
        if prev and prev["fecha_comprobacion"] >= limite and prev.get("error") not in ("ConnectTimeout", "ReadTimeout", "ConnectionError"):
            resultados.append(prev)
        else:
            dom = _dominio(urllib.parse.urlsplit(web).hostname or "")
            pendientes.setdefault(dom, []).append((cod, web, origen))
    log.info("Webs: %d en caché, %d por comprobar en %d dominios",
             len(resultados), sum(len(v) for v in pendientes.values()), len(pendientes))
    candado = threading.Lock()

    def grupo(items):
        for cod, web, origen in items:
            try:
                comprobacion = _comprobar(web)
            except Exception as e:  # URL mal formada en el registro, etc.: no para la carga
                comprobacion = {"robots_permite": None, "estado_http": None, "https": None,
                                "url_final": None, "sede_enlazada": None,
                                "transparencia_enlazada": None, "error": type(e).__name__,
                                "fecha_comprobacion": date.today().isoformat()}
            d = {"cod_mun": cod, "web": web, "origen_web": origen, **comprobacion}
            with candado:
                resultados.append(d)
                with ruta.open("a", encoding="utf-8") as f:
                    f.write(json.dumps(d, ensure_ascii=False) + "\n")
            time.sleep(1)

    with ThreadPoolExecutor(max_workers=int(os.environ.get("CORPORACIONES_HILOS", "48"))) as ex:
        list(ex.map(grupo, pendientes.values()))
    vistos = set()
    for d in resultados:
        clave = d["cod_mun"]
        if clave in vistos:
            continue
        vistos.add(clave)
        d = dict(d)
        d["fecha_comprobacion"] = datetime.strptime(d["fecha_comprobacion"], "%Y-%m-%d").date()
        yield d


@dlt.source(name="corporaciones")
def corporaciones():
    return [
        corporaciones_concejales,
        corporaciones_bdgel,
        corporaciones_dir3,
        corporaciones_wikidata,
        corporaciones_webs,
    ]
