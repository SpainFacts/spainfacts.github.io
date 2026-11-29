"""Fuente dlt: diputados y senadores de las Cortes Generales (tema `cargos`).

Pregunta: ¿quién representa a cada provincia en el Congreso y en el Senado?

Portado de ``scripts/actualizar_parlamentarios.py`` del proyecto competencias del dueño (que
lee la tabla publicada ``parlamentarios``). Aquí no se agrupa por provincia: una fila por
diputado o senador, con el texto original de la circunscripción y su código INE.

Fuentes (datos abiertos oficiales):

1) Congreso de los Diputados (``cargos_parlamentarios_congreso``):
   https://www.congreso.es/es/opendata/diputados . La página enlaza ficheros con marca de tiempo
   (``/webpublica/opendata/diputados/DiputadosActivos__AAAAMMDDhhmmss.json`` y
   ``DiputadosDeBaja__....json``) que cambian cada día: se rastrea la página. Campos: NOMBRE
   («Apellidos, Nombre»), CIRCUNSCRIPCION, FORMACIONELECTORAL, GRUPOPARLAMENTARIO, FECHAALTA,
   FECHABAJA (dd/mm/aaaa). Reutilización libre citando la fuente (aviso legal del Congreso).
   robots.txt solo prohíbe unos PDF de oposiciones y del BOCG. Tres peticiones con pausa.
   Trampas:
   - Con las Cortes disueltas, «DiputadosActivos» solo trae la Diputación Permanente (137 el
     06/10/2026). La composición al disolverse se reconstruye sumando las bajas con fecha de
     disolución (213): 350. La fecha de disolución se detecta como la fecha de baja que se
     repite al menos 100 veces.
   - «DiputadosDeBaja» trae también a quienes dejaron el escaño antes (sustituidos): se cargan
     con ``vigente = false``.
   - Cuando se constituyan las nuevas cámaras, los ficheros pasan a la nueva legislatura: la
     legislatura se toma de LEGISLATURAS (fecha de elecciones y de constitución) y las bajas se
     filtran por fecha de alta posterior a las elecciones.

2) Senado (``cargos_parlamentarios_senado``):
   https://www.senado.es/web/relacionesciudadanos/datosabiertos/catalogodatos/index.html
   ``/web/ficopendataservlet?tipoFich=10&legis=N`` («Senadores desde 1977», XML) y
   ``tipoFich=4`` (grupos parlamentarios). Reutilización libre citando la fuente.
   robots.txt del Senado: ``Crawl-delay: 60`` y ``Visit-time: 0200-0600`` para todos los
   agentes (y prohíbe todo el sitio a algunos robots con nombre, entre ellos los de Anthropic).
   Por eso: solo se descarga entre las 02:00 y las 06:00 (hora de Madrid), con 60 s entre las
   dos peticiones y comprobando robots.txt con el User-Agent propio; fuera de esa franja se usa
   la caché (data/cargos_cache/senado/). Sin caché y fuera de franja, falla, salvo que
   ``CARGOS_SIN_SENADO=1`` (entonces el recurso no se carga y el mart sale solo con el
   Congreso; así se cargó en local el 16/11/2026).
   Trampas:
   - El fichero no trae fechas de baja: incluye a quienes sustituyeron a otro senador durante
     la legislatura (``vigente`` queda NULL: no se sabe quién sigue).
   - Los campos de grupo vienen desplazados: el código del grupo va en ``grupoSiglas``; el
     nombre se toma del fichero de grupos (tipoFich=4).
   - ``procedTipo`` = D para los designados por parlamentos autonómicos; ``procedLugar``
     «Electo: Mallorca», «Designado: Parlamento de Andalucía»...; las circunscripciones
     insulares (Mallorca, Menorca, Eivissa-Formentera, Gran Canaria...) van con su isla.

Uso local: ``python -m ingestion.cargos`` llena la caché sin cargar nada.
"""

from __future__ import annotations

import csv
import json
import logging
import os
import re
import time
import unicodedata
import urllib.robotparser
import xml.etree.ElementTree as ET
from datetime import date, datetime, timedelta
from pathlib import Path
from zoneinfo import ZoneInfo

import dlt
import requests

log = logging.getLogger(__name__)

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE = REPO_ROOT / "data" / "cargos_cache"
SEEDS = REPO_ROOT / "transform" / "seeds"
UA = "Mozilla/5.0 (spainfacts.org; datos abiertos)"
CABECERAS = {"User-Agent": UA}

CONGRESO_BASE = "https://www.congreso.es"
CONGRESO_PAGINA = CONGRESO_BASE + "/es/opendata/diputados"
SENADO_BASE = "https://www.senado.es"
SENADO_FICHERO = SENADO_BASE + "/web/ficopendataservlet?tipoFich={tipo}&legis={legis}"
SENADO_PAUSA = 61  # Crawl-delay: 60 del robots.txt del Senado
SENADO_FRANJA = (2, 6)  # Visit-time: 0200-0600

# Legislatura: fecha de las elecciones y de constitución de las Cortes.
LEGISLATURAS = {
    15: (date(2023, 7, 23), date(2023, 8, 17)),
    16: (date(2026, 11, 29), date(2026, 12, 23)),
}

# Circunscripciones con nombre distinto del de territorios_provincias / provincias_codigos.
ALIAS = {
    "balears illes": "07", "illes balears": "07", "coruna a": "15", "a coruna": "15",
    "palmas las": "35", "las palmas": "35", "s c tenerife": "38",
    "santa cruz de tenerife": "38", "rioja la": "26", "la rioja": "26",
}
# Circunscripciones insulares del Senado: provincia e isla.
ISLAS_SENADO = {
    "mallorca": ("07", "Mallorca"), "menorca": ("07", "Menorca"),
    "eivissa formentera": ("07", "Eivissa-Formentera"), "ibiza formentera": ("07", "Eivissa-Formentera"),
    "gran canaria": ("35", "Gran Canaria"), "fuerteventura": ("35", "Fuerteventura"),
    "lanzarote": ("35", "Lanzarote"), "tenerife": ("38", "Tenerife"), "la palma": ("38", "La Palma"),
    "la gomera": ("38", "La Gomera"), "gomera": ("38", "La Gomera"), "el hierro": ("38", "El Hierro"),
    "hierro": ("38", "El Hierro"),
}
# Parlamento autonómico que designa senadores → código INE de la comunidad.
# (Se busca la clave dentro del texto normalizado: «castilla la mancha» va antes que «castilla y leon».)
PARLAMENTOS = [
    ("castilla la mancha", "08"), ("castilla y leon", "07"), ("andalucia", "01"), ("aragon", "02"),
    ("asturias", "03"), ("illes balears", "04"), ("balears", "04"), ("canarias", "05"),
    ("cantabria", "06"), ("cataluna", "09"), ("catalunya", "09"), ("corts valencianes", "10"),
    ("valencian", "10"), ("extremadura", "11"), ("galicia", "12"), ("madrid", "13"),
    ("murcia", "14"), ("navarra", "15"), ("vasco", "16"), ("la rioja", "17"),
]
PARTICULAS = {"de", "del", "la", "las", "los", "y", "i", "e", "da", "das", "do", "dos", "el", "al", "en", "por"}

_sesion = requests.Session()
_sesion.headers.update(CABECERAS)


# ---------------------------------------------------------------- utilidades

def clave(texto: str) -> str:
    t = unicodedata.normalize("NFKD", texto or "").encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", " ", t).strip()


def nombre_propio(texto: str) -> str:
    palabras = (texto or "").strip().split()
    salida = []
    for i, p in enumerate(palabras):
        baja = p.lower()
        if i and baja in PARTICULAS:
            salida.append(baja)
            continue
        abre = "(" if baja.startswith("(") else ""
        baja = baja[len(abre):]
        salida.append(abre + "-".join(x[:1].upper() + x[1:] for x in baja.split("-")))
    return " ".join(salida)


def nombre_congreso(texto: str) -> str:
    """«Apellidos, Nombre» → «Nombre Apellidos»."""
    apellidos, _, nombre = (texto or "").partition(",")
    return f"{nombre.strip()} {apellidos.strip()}".strip()


def fecha_es(texto: str | None) -> date | None:
    try:
        return datetime.strptime((texto or "").strip(), "%d/%m/%Y").date()
    except ValueError:
        return None


def legislatura_vigente(hoy: date | None = None) -> int:
    """Última legislatura cuyas Cortes ya se han constituido."""
    hoy = hoy or date.today()
    return max(n for n, (_, constitucion) in LEGISLATURAS.items() if constitucion <= hoy)


def provincias_por_nombre() -> dict[str, str]:
    """Nombre normalizado → código INE, desde los seeds del repo (más ALIAS)."""
    nombres: dict[str, str] = {}
    with open(SEEDS / "territorios_provincias.csv", encoding="utf-8") as f:
        for fila in csv.DictReader(f):
            nombres[clave(fila["nombre"])] = fila["cod_prov"]
    with open(SEEDS / "provincias_codigos.csv", encoding="utf-8") as f:
        for fila in csv.DictReader(f):
            nombres.setdefault(clave(fila["nombre_effis"]), fila["cod_prov"])
            nombres.setdefault(clave(fila["provincia"]), fila["cod_prov"])
    nombres.update(ALIAS)
    return nombres


def codigo_provincia(nombre: str, por_nombre: dict[str, str]) -> str | None:
    k = clave(nombre)
    if k in por_nombre:
        return por_nombre[k]
    for parte in re.split(r"/", nombre or ""):  # «Alicante/Alacant», «Araba/Álava»
        if clave(parte) in por_nombre:
            return por_nombre[clave(parte)]
    return None


def _get(url: str, intentos: int = 4) -> bytes:
    for i in range(intentos):
        try:
            r = _sesion.get(url, timeout=120)
            r.raise_for_status()
            return r.content
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("Reintento %s (%s): %s", i + 1, url, e)
            time.sleep(5 * (i + 1))
    raise RuntimeError("inalcanzable")


# ---------------------------------------------------------------- Congreso

def _enlaces_congreso() -> dict[str, str]:
    pagina = _get(CONGRESO_PAGINA).decode("utf-8", "replace")
    enlaces: dict[str, str] = {}
    for ruta, nombre in re.findall(r'href="(/webpublica/opendata/diputados/(\w+?)__\d+\.json)"', pagina):
        enlaces.setdefault(nombre, CONGRESO_BASE + ruta)
    for necesario in ("DiputadosActivos", "DiputadosDeBaja"):
        if necesario not in enlaces:
            raise RuntimeError(f"No se encuentra «{necesario}» en {CONGRESO_PAGINA}: ¿ha cambiado la página?")
    return enlaces


def _json_congreso(nombre: str, enlaces: dict[str, str]) -> list[dict]:
    """Descarga (o lee de la caché del día) un fichero de datos abiertos del Congreso."""
    destino = CACHE / "congreso" / f"{nombre}_{date.today():%Y%m%d}.json"
    if not destino.exists():
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_bytes(_get(enlaces[nombre]))
        time.sleep(1.5)
    return json.loads(destino.read_text(encoding="utf-8"))


def filas_congreso(disolucion: date | None = None) -> list[dict]:
    legis = legislatura_vigente()
    elecciones, _ = LEGISLATURAS[legis]
    enlaces = _enlaces_congreso()
    activos = _json_congreso("DiputadosActivos", enlaces)
    bajas = _json_congreso("DiputadosDeBaja", enlaces)
    # Solo los de esta legislatura (alta posterior a las elecciones).
    bajas = [b for b in bajas if (fecha_es(b.get("FECHAALTA")) or elecciones) >= elecciones]
    if disolucion is None:
        conteo: dict[date, int] = {}
        for b in bajas:
            f = fecha_es(b.get("FECHABAJA"))
            if f:
                conteo[f] = conteo.get(f, 0) + 1
        fecha, veces = max(conteo.items(), key=lambda x: x[1]) if conteo else (None, 0)
        disolucion = fecha if veces >= 100 else None

    por_nombre = provincias_por_nombre()
    filas = []
    for origen, lista in (("activo", activos), ("baja", bajas)):
        for d in lista:
            baja = fecha_es(d.get("FECHABAJA"))
            if origen == "activo":
                vigente = True
            elif disolucion:
                vigente = baja == disolucion
            else:
                vigente = False
            circ = (d.get("CIRCUNSCRIPCION") or "").strip()
            cod_prov = codigo_provincia(circ, por_nombre)
            if not cod_prov:
                raise RuntimeError(f"Circunscripción del Congreso desconocida: {circ}")
            filas.append({
                "legislatura": legis,
                "nombre_fuente": (d.get("NOMBRE") or "").strip(),
                "nombre": nombre_congreso(d.get("NOMBRE")),
                "circunscripcion": circ,
                "cod_prov": cod_prov,
                "formacion_electoral": (d.get("FORMACIONELECTORAL") or "").strip() or None,
                "grupo": (d.get("GRUPOPARLAMENTARIO") or "").strip() or None,
                "fecha_alta": fecha_es(d.get("FECHAALTA")),
                "fecha_baja": baja,
                "fichero": "DiputadosActivos" if origen == "activo" else "DiputadosDeBaja",
                # Con las Cortes disueltas, los activos son la Diputación Permanente; si no lo
                # están, este fichero no dice quién es miembro (NULL).
                "diputacion_permanente": (origen == "activo") if disolucion else None,
                "vigente": vigente,
                "disolucion": disolucion,
            })
    vigentes = sum(f["vigente"] for f in filas)
    if not 300 <= vigentes <= 350:
        raise RuntimeError(f"Se esperaban hasta 350 diputados vigentes y salen {vigentes}: revisa la fuente.")
    log.info("Congreso: %s filas, %s vigentes, disolución %s", len(filas), vigentes, disolucion)
    return filas


# ---------------------------------------------------------------- Senado

def _en_franja_senado(ahora: datetime | None = None) -> bool:
    ahora = ahora or datetime.now(ZoneInfo("Europe/Madrid"))
    return SENADO_FRANJA[0] <= ahora.hour < SENADO_FRANJA[1]


def _robots_senado_permite(url: str) -> bool:
    rp = urllib.robotparser.RobotFileParser()
    rp.parse(_get(SENADO_BASE + "/robots.txt").decode("utf-8", "replace").splitlines())
    return rp.can_fetch(UA, url)


def _xml_senado(tipo: int, legis: int, descargar: bool) -> bytes | None:
    """Fichero del Senado desde la caché; lo descarga solo si ``descargar`` (franja permitida)."""
    destino = CACHE / "senado" / f"tipoFich{tipo}_legis{legis}.xml"
    if descargar:
        url = SENADO_FICHERO.format(tipo=tipo, legis=legis)
        if not _robots_senado_permite(url):
            raise RuntimeError(f"robots.txt del Senado no permite {url} a «{UA}»")
        time.sleep(SENADO_PAUSA)
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_bytes(_get(url))
    return destino.read_bytes() if destino.exists() else None


def _grupos_senado(contenido: bytes) -> dict[str, str]:
    grupos = {}
    for g in ET.fromstring(contenido).findall("Grupo"):
        nombre = (g.findtext("datosCabecera/nombre") or "").strip()
        nombre = re.sub(r"^GRUPO PARLAMENTARIO\s+", "", nombre, flags=re.I)
        nombre = ("Grupo " + nombre_propio(nombre)).replace("En el Senado", "en el Senado") \
            .replace("Eaj-Pnv", "EAJ-PNV").replace("Junts Per ", "Junts per ")
        grupos[(g.findtext("datosCabecera/codigo") or "").strip()] = nombre
    return grupos


def filas_senado() -> list[dict]:
    legis = legislatura_vigente()
    caducada = True
    f10 = CACHE / "senado" / f"tipoFich10_legis{legis}.xml"
    if f10.exists():
        caducada = date.fromtimestamp(f10.stat().st_mtime) < date.today() - timedelta(days=6)
    descargar = caducada and _en_franja_senado()
    xml_grupos = _xml_senado(4, legis, descargar)
    xml_senadores = _xml_senado(10, legis, descargar)
    if xml_grupos is None or xml_senadores is None:
        raise RuntimeError(
            "No hay caché del Senado y fuera de la franja 02:00-06:00 (Visit-time de su robots.txt) "
            "no se descarga. Lanza la carga en esa franja o usa CARGOS_SIN_SENADO=1.")
    grupos = _grupos_senado(xml_grupos)
    por_nombre = provincias_por_nombre()
    filas = []
    for s in ET.fromstring(xml_senadores).findall("senador"):
        if (s.findtext("legislatura") or "").strip() != str(legis):
            continue
        lugar = re.sub(r"^\s*(Electo|Electa|Designado|Designada):\s*", "", s.findtext("procedLugar") or "").strip()
        tipo = (s.findtext("procedTipo") or "").strip()
        codigo_grupo = (s.findtext("grupoSiglas") or "").strip()  # campos desplazados
        fila = {
            "legislatura": legis,
            "nombre": nombre_propio(f"{s.findtext('nombre') or ''} {s.findtext('apellidos') or ''}"),
            "proced_tipo": tipo,
            "proced_lugar": lugar,
            "procedencia": "designado" if tipo == "D" else "electo",
            "cod_prov": None, "isla": None, "cod_ccaa": None,
            "grupo_codigo": codigo_grupo or None,
            "grupo": grupos.get(codigo_grupo) or (s.findtext("grupoNombre") or "").strip() or None,
        }
        if tipo == "D":
            k = clave(lugar)
            fila["cod_ccaa"] = next((c for texto, c in PARLAMENTOS if texto in k), None)
            if not fila["cod_ccaa"]:
                raise RuntimeError(f"Parlamento autonómico desconocido: {lugar}")
        else:
            k = clave(lugar)
            if k in ISLAS_SENADO:
                fila["cod_prov"], fila["isla"] = ISLAS_SENADO[k]
            else:
                fila["cod_prov"] = codigo_provincia(lugar, por_nombre)
            if not fila["cod_prov"]:
                raise RuntimeError(f"Circunscripción del Senado desconocida: {lugar}")
        filas.append(fila)
    electos = sum(f["procedencia"] == "electo" for f in filas)
    if not 200 <= electos <= 260:
        raise RuntimeError(f"Se esperaban unos 208 senadores electos y salen {electos}: revisa la fuente.")
    log.info("Senado: %s filas (%s electos)", len(filas), electos)
    return filas


# ---------------------------------------------------------------- dlt

@dlt.source(name="cargos")
def cargos():
    @dlt.resource(name="cargos_parlamentarios_congreso", write_disposition="replace",
                  columns={"diputacion_permanente": {"data_type": "bool", "nullable": True},
                           "disolucion": {"data_type": "date", "nullable": True},
                           "fecha_baja": {"data_type": "date", "nullable": True}})
    def parlamentarios_congreso():
        yield filas_congreso()

    @dlt.resource(name="cargos_parlamentarios_senado", write_disposition="replace",
                  columns={"cod_prov": {"data_type": "text", "nullable": True},
                           "isla": {"data_type": "text", "nullable": True},
                           "cod_ccaa": {"data_type": "text", "nullable": True}})
    def parlamentarios_senado():
        yield filas_senado()

    recursos = [parlamentarios_congreso]
    if os.environ.get("CARGOS_SIN_SENADO", "").strip() not in ("1", "true", "si", "sí"):
        recursos.append(parlamentarios_senado)
    return recursos


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    c = filas_congreso()
    print(f"Congreso: {len(c)} filas, {sum(f['vigente'] for f in c)} vigentes")
    if os.environ.get("CARGOS_SIN_SENADO", "").strip() not in ("1", "true", "si", "sí"):
        s = filas_senado()
        print(f"Senado: {len(s)} filas")
