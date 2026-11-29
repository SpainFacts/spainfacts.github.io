"""Fuente dlt de justicia, policía y prisiones.

1) Actividad de los órganos judiciales (CGPJ, Sección de Estadística Judicial).
   Página: https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/
           Informes-por-territorios-sobre-la-actividad-de-los-organos-judiciales/
   Ficheros (series 2001-último año completo):
     https://www.poderjudicial.es/stfls/ESTADISTICA/FICHEROS/3002 Series estadisticas/Series Asuntos.xlsx
     .../3002 Series estadisticas/Series Asuntos por Provincias.xlsx
   Hojas «Serie Total», «Serie Civil», «Serie Penal», «Serie Contencioso»/«Serie Contenciosa»,
   «Serie Social»; en cada una tres bloques (Ingresados, Resueltos, En trámite al final del año)
   con una fila por territorio y una columna por año.
   Trampas: los territorios del fichero autonómico son los 17 Tribunales Superiores de Justicia
   (Ceuta va con Andalucía y Melilla también: no hay filas propias); la fila «España» no incluye los
   órganos centrales (Tribunal Supremo, Audiencia Nacional...). El provincial trae 50 provincias
   (sin Ceuta ni Melilla) y algún cero que es un hueco (Albacete 2023): se descartan los ceros.
   robots.txt de poderjudicial.es pide Crawl-delay 5: se espera 5 s entre descargas.

2) Estimación de los tiempos medios de los asuntos terminados (CGPJ), en meses, por TSJ y año
   (2002-), un libro por tipo de órgano:
     https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estadistica-por-temas/
       Actividad-de-los-organos-judiciales/Estimacion-de-los-tiempos-medios-de-los-asuntos-terminados/
   Los nombres de fichero llevan la fecha de publicación delante («20260416 Juzgado de lo Social -
   Duraciones.xlsx»), así que se rastrea la página. Se lee la primera hoja de datos (el total del órgano).

3) Estadística de la población reclusa a 31 de diciembre (Secretaría General de Instituciones
   Penitenciarias, publicada por el CGPJ), 2006-2023, un libro por año:
     https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Plan-Nacional-de-Estadistica-Judicial/
       Instituciones-Penitenciarias/Estadistica-de-la-Poblacion-Reclusa
   Hojas «1. CCAA» (incluye Cataluña, que gestiona sus cárceles), «2. Sit. proc.y sexo» y
   «7. Penados por delito y sexo». Trampas: el formato cambia (títulos, columnas de porcentajes en
   2021-2023); en los años antiguos el total de la hoja 2 no coincide con el de la hoja 1 (no incluye
   todos los centros): por eso solo se usan sus proporciones. La hoja 8 (extranjeros) de 2010 tiene
   filas desordenadas y no se usa.

4) Eurostat (JSON-stat 2.0, API de diseminación):
     crim_just_job  jueces profesionales, policías y personal de prisiones (número y por 100.000 hab.)
     crim_pris_cap  plazas oficiales y presos
     crim_pris_ctz  presos por nacionalidad
     crim_pris_age  presos por sexo y edad (adultos / menores)
     crim_pris_pop  presos 1993-2007 (serie antigua)
     crim_off_cat   delitos registrados por la policía (cesta para la comparación presos/delitos)
     gov_10a_exp    gasto de las AAPP en orden público y seguridad (COFOG GF03 y subfunciones),
                    millones de euros y % del PIB
   Licencia: reutilización libre con cita (Eurostat; CGPJ, aviso legal de poderjudicial.es).

Recursos (replace):
  justicia_cgpj_asuntos      ámbito (tsj/provincia) x territorio x jurisdicción x indicador x año
  justicia_cgpj_duraciones   órgano x territorio x año, meses
  justicia_sgip_ccaa         año x comunidad, presos por sexo
  justicia_sgip_situacion    año x situación procesal, presos por sexo
  justicia_sgip_delito       año x delito (penados, CP 1995), por sexo
  justicia_eurostat          dataset x indicador x unidad x país x año
  justicia_eurostat_cofog    función x unidad x país x año
"""

import html
import io
import logging
import re
import time
import unicodedata
import urllib.parse
from pathlib import Path

import dlt
import openpyxl
import requests

from ingestion.destino import REPO_ROOT
from ingestion.eurostat import parse_json_stat_series
from ingestion.pensiones import _TERRITORIOS

log = logging.getLogger(__name__)

CGPJ = "https://www.poderjudicial.es"
SERIES = CGPJ + "/stfls/ESTADISTICA/FICHEROS/3002 Series estadisticas/"
PAG_DURACIONES = (CGPJ + "/cgpj/es/Temas/Estadistica-Judicial/Estadistica-por-temas/Actividad-de-los-organos-judiciales/"
                  "Estimacion-de-los-tiempos-medios-de-los-asuntos-terminados/")
PAG_RECLUSA = (CGPJ + "/cgpj/es/Temas/Estadistica-Judicial/Plan-Nacional-de-Estadistica-Judicial/"
               "Instituciones-Penitenciarias/Estadistica-de-la-Poblacion-Reclusa")
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}
CACHE = REPO_ROOT / "data" / "justicia_cache"

_sesion = requests.Session()
_ultima_cgpj = [0.0]


def _norm(texto) -> str:
    t = unicodedata.normalize("NFKD", str(texto or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z]", "", t)


def _get(url: str, cache: str | None = None, refrescar: bool = False) -> bytes:
    """Descarga con caché en data/justicia_cache, reintentos y la pausa que pide el robots.txt del CGPJ."""
    ruta = CACHE / cache if cache else None
    if ruta and ruta.exists() and not refrescar:
        return ruta.read_bytes()
    if url.startswith(CGPJ):
        espera = 5 - (time.time() - _ultima_cgpj[0])
        if espera > 0:
            time.sleep(espera)
    ultimo = None
    for intento in range(4):
        try:
            r = _sesion.get(urllib.parse.quote(url, safe=":/?=&%"), headers=CABECERAS, timeout=180)
            if url.startswith(CGPJ):
                _ultima_cgpj[0] = time.time()
            r.raise_for_status()
            if ruta:
                ruta.parent.mkdir(parents=True, exist_ok=True)
                ruta.write_bytes(r.content)
            return r.content
        except requests.RequestException as e:  # noqa: PERF203
            ultimo = e
            time.sleep(5 * (intento + 1))
    raise ultimo


# Nombres de la estadística penitenciaria que no están en el diccionario común
_ALIAS = {
    "asturiasprincipado": "asturias", "comvalenciana": "comunidadvalenciana", "madridcomunidad": "madrid",
    "navarracforalde": "navarra", "castillalamancha": "castillalamancha",
}


def _territorio(nombre, nivel_preferido: str):
    n = _norm(nombre)
    if n in ("espana", "total", "totalnacional"):
        return ("pais", "00")
    n = _ALIAS.get(n, n)
    opciones = _TERRITORIOS.get(n)
    if not opciones:
        return None
    for nivel, cod in opciones:
        if nivel == nivel_preferido:
            return (nivel, cod)
    return opciones[0]


_JURIS = {"total": "Total", "civil": "Civil", "penal": "Penal", "contencioso": "Contencioso-administrativa",
          "contenciosa": "Contencioso-administrativa", "social": "Social"}
_BLOQUES = {"ingresados": "ingresados", "resueltos": "resueltos", "entramite": "en_tramite"}


def _parse_series_asuntos(contenido: bytes, ambito: str):
    wb = openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)
    nivel_pref = "ccaa" if ambito == "tsj" else "provincia"
    for hoja in wb.sheetnames:
        m = re.match(r"serie\s+(\w+)", hoja.strip().lower())
        if not m or m.group(1) not in _JURIS:
            continue
        jurisdiccion = _JURIS[m.group(1)]
        bloque, anios = None, None
        for fila in wb[hoja].iter_rows(values_only=True):
            etiqueta = fila[1] if len(fila) > 1 else None
            if etiqueta is None:
                continue
            clave = _norm(etiqueta)
            if clave in _BLOQUES:
                bloque = _BLOQUES[clave]
                anios = [(i, int(v)) for i, v in enumerate(fila) if isinstance(v, (int, float)) and 1990 < v < 2100]
                continue
            if not bloque:
                continue
            terr = _territorio(etiqueta, nivel_pref)
            if not terr:
                log.warning("justicia: territorio desconocido %r en %s", etiqueta, hoja)
                continue
            for i, anio in anios:
                v = fila[i] if i < len(fila) else None
                if isinstance(v, (int, float)) and v > 0:
                    yield {"ambito": ambito, "nivel": terr[0], "cod": terr[1], "territorio": str(etiqueta).strip(),
                           "jurisdiccion": jurisdiccion, "indicador": bloque, "anio": anio, "valor": float(v)}


def _enlaces(pagina: str, patron: str) -> list[str]:
    texto = _get(pagina).decode("utf-8", "ignore")
    hrefs = re.findall(r'href="(/stfls/[^"]+)"', texto)
    salida = []
    for h in hrefs:
        h = html.unescape(h).split("?t=")[0]
        if re.search(patron, h, re.I) and h not in salida:
            salida.append(h)
    return salida


# Órganos de la estimación de duraciones que se cargan (fragmento del nombre de fichero -> órgano)
_ORGANOS = [
    ("Primera Instancia  y Primera Instancia e Instruccion - Civil", "Primera instancia (civil)"),
    ("Instruccion y Primera Instancia e Instruccion - Penal", "Instrucción (penal)"),
    ("Juzgados Penal", "Juzgados de lo penal"),
    ("Juzgado Contencioso Administrativo", "Juzgados de lo contencioso-administrativo"),
    ("Juzgado de lo Social", "Juzgados de lo social"),
    ("Juzgado de lo Mercantil", "Juzgados de lo mercantil"),
    ("Audiencias Provinciales civil", "Audiencias provinciales (civil)"),
    ("Audiencias Provinciales Penal", "Audiencias provinciales (penal)"),
    ("Violencia sobre la Mujer - Penal", "Violencia sobre la mujer (penal)"),
    ("Tribunal Superior de Justicia - Contencioso", "TSJ (contencioso-administrativo)"),
    ("Tribunal Superior de Justicia -Social", "TSJ (social)"),
]


def _parse_duraciones(contenido: bytes, organo: str):
    wb = openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)
    hoja = None
    for h in wb.sheetnames:
        if _norm(h) not in ("inicio", "fuente"):
            hoja = wb[h]
            break
    anios = None
    for fila in hoja.iter_rows(values_only=True):
        valores = [v for v in fila if v is not None]
        if not valores:
            continue
        if anios is None:
            cand = [(i, int(v)) for i, v in enumerate(fila) if isinstance(v, (int, float)) and 1990 < v < 2100 and float(v).is_integer()]
            if len(cand) >= 3:
                anios = cand
            continue
        etiqueta = next((v for v in fila if isinstance(v, str) and v.strip()), None)
        if not etiqueta:
            continue
        terr = _territorio(etiqueta, "ccaa")
        if not terr:
            continue
        for i, anio in anios:
            v = fila[i] if i < len(fila) else None
            if isinstance(v, (int, float)) and v > 0:
                yield {"organo": organo, "nivel": terr[0], "cod": terr[1], "territorio": etiqueta.strip(),
                       "anio": anio, "meses": float(v)}


def _filas_hoja(ws):
    for fila in ws.iter_rows(values_only=True):
        valores = [v for v in fila if v is not None and not (isinstance(v, str) and not v.strip())]
        if valores and isinstance(valores[0], str):
            nums = [v for v in valores[1:] if isinstance(v, (int, float))]
            yield valores[0].strip(), nums


def _hoja(wb, prefijo: str):
    for h in wb.sheetnames:
        if h.strip().startswith(prefijo):
            return wb[h]
    return None


def _anio_libro(nombre: str) -> int:
    return int(re.findall(r"(20\d\d)", nombre)[-1])


@dlt.source(name="justicia")
def justicia():
    @dlt.resource(name="justicia_cgpj_asuntos", write_disposition="replace")
    def cgpj_asuntos():
        for fichero, ambito in (("Series Asuntos.xlsx", "tsj"), ("Series Asuntos por Provincias.xlsx", "provincia")):
            contenido = _get(SERIES + fichero, "cgpj/" + fichero)
            yield from _parse_series_asuntos(contenido, ambito)

    @dlt.resource(name="justicia_cgpj_duraciones", write_disposition="replace")
    def cgpj_duraciones():
        enlaces = _enlaces(PAG_DURACIONES, r"Duraciones\.xlsx$")
        for fragmento, organo in _ORGANOS:
            href = next((h for h in enlaces if fragmento.lower() in h.lower()), None)
            if not href:
                log.warning("justicia: no hay fichero de duraciones para %s", organo)
                continue
            contenido = _get(CGPJ + href, "cgpj/dur/" + _norm(organo) + ".xlsx")
            yield from _parse_duraciones(contenido, organo)

    def _libros_reclusa():
        for href in _enlaces(PAG_RECLUSA, r"Estadistica Poblacion Reclusa/.*\.xlsx$"):
            anio = _anio_libro(href)
            contenido = _get(CGPJ + href, f"sgip/reclusa_{anio}.xlsx")
            yield anio, openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)

    libros = []

    def _libros():
        if not libros:
            libros.extend(_libros_reclusa())
        return libros

    @dlt.resource(name="justicia_sgip_ccaa", write_disposition="replace")
    def sgip_ccaa():
        for anio, wb in _libros():
            for etiqueta, nums in _filas_hoja(_hoja(wb, "1")):
                terr = _territorio(etiqueta, "ccaa")
                if not terr or len(nums) < 3:
                    continue
                yield {"anio": anio, "nivel": terr[0], "cod": terr[1], "territorio": etiqueta,
                       "hombres": nums[0], "mujeres": nums[1], "total": nums[2]}

    @dlt.resource(name="justicia_sgip_situacion", write_disposition="replace")
    def sgip_situacion():
        for anio, wb in _libros():
            for etiqueta, nums in _filas_hoja(_hoja(wb, "2")):
                if len(nums) < 3 or _norm(etiqueta) in ("situacion", "hombres"):
                    continue
                yield {"anio": anio, "situacion": etiqueta, "hombres": nums[0], "mujeres": nums[1], "total": nums[2]}

    @dlt.resource(name="justicia_sgip_delito", write_disposition="replace")
    def sgip_delito():
        for anio, wb in _libros():
            for etiqueta, nums in _filas_hoja(_hoja(wb, "7")):
                if len(nums) < 3 or _norm(etiqueta).startswith(("leyorganica", "hombres", "nota")):
                    continue
                yield {"anio": anio, "delito": etiqueta, "hombres": nums[0], "mujeres": nums[1], "total": nums[2]}

    @dlt.resource(name="justicia_eurostat", write_disposition="replace")
    def eurostat():
        import json
        for dataset in ("crim_just_job", "crim_pris_cap", "crim_pris_ctz", "crim_pris_age", "crim_pris_pop", "crim_off_cat"):
            datos = json.loads(_get(EUROSTAT + dataset + "?lang=EN", f"{dataset}.json"))
            for coords, valor in parse_json_stat_series(datos):
                if valor is None:
                    continue
                # en el orden de las dimensiones del dataset (p. ej. OC2612A_T, TOTAL_F)
                indicador = "_".join(str(coords[k]) for k in datos["id"] if k not in ("freq", "unit", "geo", "time"))
                yield {"dataset": dataset, "indicador": indicador or "TOTAL", "unidad": coords.get("unit"),
                       "geo": coords["geo"], "anio": int(coords["time"]), "valor": float(valor)}

    @dlt.resource(name="justicia_eurostat_cofog", write_disposition="replace")
    def eurostat_cofog():
        import json
        consulta = ("gov_10a_exp?lang=EN&sector=S13&na_item=TE&unit=PC_GDP&unit=MIO_EUR"
                    + "".join(f"&cofog99={c}" for c in ("GF03", "GF0301", "GF0302", "GF0303", "GF0304", "GF0305", "GF0306", "TOTAL")))
        datos = json.loads(_get(EUROSTAT + consulta, "cofog.json"))
        for coords, valor in parse_json_stat_series(datos):
            if valor is None:
                continue
            yield {"cofog": coords["cofog99"], "unidad": coords["unit"], "geo": coords["geo"],
                   "anio": int(coords["time"]), "valor": float(valor)}

    return cgpj_asuntos, cgpj_duraciones, sgip_ccaa, sgip_situacion, sgip_delito, eurostat, eurostat_cofog
