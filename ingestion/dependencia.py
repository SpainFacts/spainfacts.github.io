"""Fuente dlt del Sistema para la Autonomía y Atención a la Dependencia (SAAD), residencias
y cuidados de larga duración.

1) Estadística mensual del SAAD (IMSERSO). Un libro Excel por mes («estsisaad<aaaammdd>.xls»
   hasta 2022, «estsisaad_<aaaammdd>.xlsx» desde 2023) con la situación a fin de mes por
   comunidad autónoma. El último está en
     https://imserso.es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual
   y los anteriores en el histórico (una página por año, enlaces «/-/<slug>»):
     .../estadisticas-mensual/historico-informes-publicados
   Hay Excel desde febrero de 2012 (2008-2011 solo PDF, no se cargan).
   Trampas:
   - Los nombres de los ficheros no son uniformes: «estsisaad2022331.xls» (mes sin cero),
     «estsisaad_2023331.xlsx», «estsisaad_semestral...» (informe semestral, se descarta).
     La página del año 2018 tiene el slug «informes-publicados-2028» (errata del IMSERSO).
   - Las hojas cambian de nombre y de número (1solsaad/11solsaad/21solsaad, 4dictsaad/
     21dictsaad/31dictsaad, 7benpresaad/31benpresaad/41benpresaad...). Se localizan por
     el título de la fila 3-4 («SOLICITUDES», «DICTÁMENES»/«RESOLUCIONES DE GRADO»,
     «PERSONAS BENEFICIARIAS Y PRESTACIONES»/«PERSONAS CON RESOLUCIÓN DE PIA Y PRESTACIONES»).
   - Las columnas se leen por posición de cabecera, no por orden de valores: hay celdas
     sueltas (p. ej. una celda «47094» delante de «Murcia» en 2019) y columnas ocultas.
   - Ceuta y Melilla salen juntas («Ceuta y Melilla») hasta 2022 y separadas después:
     la fila conjunta se guarda con el código «18+19» y el modelo la descarta para el
     detalle por comunidad (el total nacional sí la incluye).
   - Desde 2023 la «persona beneficiaria con prestación» pasa a llamarse «persona con
     resolución de PIA»; el IMSERSO mantiene la serie (hoja EVO), así que se tratan igual.
   - Lista de espera = personas con derecho − personas con resolución de PIA (definición
     del IMSERSO, comprobada con la hoja EVO).
   - Desde 2023 hay además: tiempo medio de resolución (hoja 9TiempoEspera, con el número
     de resoluciones de los últimos 12 meses), personas pendientes de resolución de grado o
     de PIA desde hace 6 meses o más (10pend) y personas con PIA sin prestación efectiva
     (12BenefEfect). Se leen cuando existen.
   Los libros se cachean en data/dependencia_cache/saad/ (unos 200 MB en total).

2) Personas cuidadoras no profesionales con convenio especial en la Seguridad Social
   (IMSERSO, «cecuidadores_<aaaammdd>.xlsx», hoja CCAA). Se carga el último libro y el
   histórico de la página «historico-datos-cuidadores-no-profesionales».

3) Personas fallecidas en lista de espera (IMSERSO, «evo_per_fallecidas_<aaaammdd>.xlsx»,
   hoja Cuadro_fallecidos_por_CCAA): personas que fallecen con la solicitud pendiente de
   resolución de grado o con derecho reconocido y sin prestación.

4) Censo de centros residenciales 2025 (IMSERSO; situación en 2025, recogida desde febrero
   de 2025): agregado por provincia
   «cenres_2024_agregado_provincia.csv», pese al nombre, es el censo 2025: sus centros
   suman los 7.319 del informe 2025 (plazas permanentes y concertadas, plazas
   temporales, residentes por edad y grado, centros por titularidad y gestión).
     https://imserso.es/documents/d/global/cenres_2024_agregado_provincia
   Trampa: las plazas suman centros de personas mayores y de personas con discapacidad
   (el agregado no las separa); los residentes sí vienen por tramo de edad.

5) Eurostat (todos los países):
   - hlth_sha11_hc: gasto sanitario en cuidados de larga duración (HC3), % del PIB y PPS
     por habitante. Solo la parte sanitaria (HC.3); no incluye la parte social (HCR.1).
   - hlth_rs_bdltc: camas en centros de cuidados de larga duración (número).
   - demo_pjanbroad: población de 65 y más y de 80 y más (para las tasas).
   - ilc_lvps30: población de 65 y más por tipo de hogar (A1_GE65 = vive sola).
   - hlth_ehis_ic1e: personas de 15 y más que cuidan a otra (EHIS 2014 y 2019).
   - proj_23ndbi: proyecciones EUROPOP2023 (escenario base): % de 65 y más, % de 80 y más
     y tasa de dependencia de mayores hasta 2100.

Recursos (replace):
  dependencia_saad            mes x territorio (España, CCAA) x variable (formato largo)
  dependencia_saad_gestion    mes x territorio x variable de gestión (2023-)
  dependencia_cuidadores      mes x territorio: cuidadores con convenio especial
  dependencia_fallecidos      periodo x territorio: fallecidos en lista de espera
  dependencia_censo_residencias  provincia: censo de centros residenciales 2024
  dependencia_eurostat        país x año x indicador (formato largo con unidad)

Licencias: IMSERSO, reutilización de la información del sector público (Ley 37/2007,
con cita de la fuente); Eurostat, CC BY 4.0.
"""

import csv
import functools
import io
import json
import logging
import os
import re
import time
import unicodedata
from datetime import date
from pathlib import Path

import dlt
import openpyxl
import requests
import xlrd

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

REPO = Path(__file__).resolve().parent.parent
CACHE = REPO / "data" / "dependencia_cache"
IMSERSO = "https://imserso.es"
MENSUAL = IMSERSO + "/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual"
HISTORICO = MENSUAL + "/historico-informes-publicados"
HIST_CUIDADORES = IMSERSO + "/es/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual/historico-datos-cuidadores-no-profesionales"
HIST_FALLECIDOS = IMSERSO + "/es/web/imserso/el-imserso/documentacion/estadisticas/sistema-autonomia-atencion-dependencia-saad/estadisticas-mensual/datos-mensuales-sobre-la-evoluci%C3%B3n-de-personas-fallecidas"
FINANCIACION = IMSERSO + "/autonomia-personal-dependencia/sistema-autonomia-atencion-dependencia-saad/financiacion-saad"
CENSO = IMSERSO + "/documents/d/global/cenres_2024_agregado_provincia"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}

_sesion = requests.Session()


def _get(url: str, intentos: int = 6) -> requests.Response:
    """GET con reintentos. El servidor del IMSERSO corta a veces la conexión TLS
    (SSLEOFError) si se le piden muchas páginas seguidas: se espera un segundo entre
    peticiones y se reintenta con espera creciente."""
    url = url if url.startswith("http") else IMSERSO + url
    for i in range(intentos):
        try:
            time.sleep(1)
            r = _sesion.get(url, headers=CABECERAS, timeout=180)
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("reintento %s (%s)", url, e)
            time.sleep(10 * (i + 1))


def _cache(nombre: str, url: str, refrescar: bool = False) -> Path:
    ruta = CACHE / nombre
    # Los libros mensuales llevan la fecha en el nombre y no cambian; Eurostat y el censo
    # tienen nombre fijo: DEPENDENCIA_REFRESCAR=1 los vuelve a descargar.
    if os.environ.get("DEPENDENCIA_REFRESCAR") == "1" and nombre.startswith(("eurostat/", "censo/")):
        refrescar = True
    if refrescar or not ruta.exists() or ruta.stat().st_size == 0:
        ruta.parent.mkdir(parents=True, exist_ok=True)
        ruta.write_bytes(_get(url).content)
    return ruta


def _norm(texto) -> str:
    t = unicodedata.normalize("NFKD", str(texto or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]", "", t)


def _num(v):
    if v is None or v == "" or v == "-":
        return None
    if isinstance(v, (int, float)):
        return float(v)
    s = str(v).strip().replace(".", "").replace(",", ".")
    try:
        return float(s)
    except ValueError:
        return None


# ---------------------------------------------------------------------------
# Territorios (nombre normalizado -> código INE de comunidad; '00' España)
_CCAA = {
    "andalucia": "01", "aragon": "02", "asturias": "03", "asturiasprincipadode": "03",
    "principadodeasturias": "03", "balearsilles": "04", "illesbalears": "04", "balears": "04",
    "baleares": "04", "canarias": "05", "cantabria": "06", "castillayleon": "07",
    "castillalamancha": "08", "cataluna": "09", "catalunya": "09", "comunitatvalenciana": "10",
    "comunidadvalenciana": "10", "extremadura": "11", "galicia": "12", "madrid": "13",
    "madridcomunidadde": "13", "comunidaddemadrid": "13", "murcia": "14", "murciaregionde": "14",
    "regiondemurcia": "14", "navarra": "15", "navarracomunidadforalde": "15",
    "comunidadforaldenavarra": "15", "paisvasco": "16", "euskadi": "16", "riojala": "17",
    "larioja": "17", "rioja": "17", "ceuta": "18", "melilla": "19", "ceutaymelilla": "18+19",
    "total": "00", "totalnacional": "00", "espana": "00", "totalespana": "00",
}


def _cod_ccaa(texto):
    n = _norm(texto)
    if not n:
        return None
    if n in _CCAA:
        return _CCAA[n]
    n = n.rstrip("0123456789")  # llamadas de nota: «Cantabria ¹»
    return _CCAA.get(n)


# ---------------------------------------------------------------------------
# Lectura genérica de hojas (xls y xlsx) como listas de filas
def _hojas(ruta: Path) -> dict:
    """Devuelve {nombre_hoja: [filas]} con los valores de las celdas."""
    hojas = {}
    if ruta.suffix == ".xls":
        libro = xlrd.open_workbook(str(ruta), on_demand=True)
        for nombre in libro.sheet_names():
            h = libro.sheet_by_name(nombre)
            hojas[nombre] = [h.row_values(i) for i in range(h.nrows)]
            libro.unload_sheet(nombre)
    else:
        import warnings

        with warnings.catch_warnings():
            warnings.simplefilter("ignore")
            libro = openpyxl.load_workbook(str(ruta), read_only=True, data_only=True)
        for h in libro.worksheets:
            hojas[h.title] = [list(f) for f in h.iter_rows(values_only=True)]
        libro.close()
    return hojas


def _titulo(filas, n=8) -> str:
    textos = []
    for f in filas[:n]:
        for v in f:
            if isinstance(v, str) and v.strip():
                textos.append(v)
    return _norm(" ".join(textos))


def _filas_territorio(filas):
    """(cod, fila) de cada fila cuya primera celda de texto es una comunidad o el total.
    Ignora celdas numéricas sueltas delante del nombre."""
    vistos = set()
    for f in filas:
        for j, v in enumerate(f[:3]):
            if isinstance(v, str) and v.strip():
                cod = _cod_ccaa(v)
                if cod and cod not in vistos:
                    vistos.add(cod)
                    yield cod, j, f
                break


def _cabecera_cols(filas, claves: dict, hasta: int = 14):
    """Localiza la columna de cada clave buscando el texto normalizado en las filas de
    cabecera. claves = {variable: [fragmentos normalizados]}; devuelve {variable: col}."""
    cols = {}
    # Se empieza en la fila anterior a «ÁMBITO TERRITORIAL» (algunas hojas llevan arriba
    # una fila auxiliar de gráficos con los mismos rótulos).
    inicio = next((i for i, f in enumerate(filas[:hasta + 10])
                   if any(_norm(v).startswith("ambitoterritorial") for v in f)), None)
    desde = max(0, inicio - 2) if inicio is not None else 0
    for f in filas[desde:desde + hasta]:
        for j, v in enumerate(f):
            n = _norm(v)
            if not n:
                continue
            for var, frags in claves.items():
                if var not in cols and any(n.startswith(fr) for fr in frags):
                    cols[var] = j
    return cols


def _primer_num(f, col, hasta=None):
    """Primer número en la columna col o, si la celda está vacía (celdas combinadas en
    xls), en las siguientes hasta 'hasta'."""
    fin = hasta if hasta is not None else col + 1
    for k in range(col, min(fin, len(f))):
        x = _num(f[k])
        if x is not None:
            return x
    return None


# ---------------------------------------------------------------------------
# 1) Estadística mensual del SAAD
_RE_FICHERO = re.compile(r"estsisaad_?(\d{4})(\d{3,4})\.xlsx?$", re.I)


@functools.lru_cache(maxsize=1)
def _enlaces_saad():
    """{fecha: url} de los libros mensuales (sin los semestrales), de todo el histórico."""
    html = _get(HISTORICO).text
    paginas = sorted(set(re.findall(r'href="(https://imserso\.es/(?:es/)?-/[^"]+)"', html)))
    enlaces = {}
    for p in paginas + [MENSUAL]:
        try:
            h = _get(p).text
        except requests.RequestException as e:
            raise RuntimeError(f"SAAD: no se pudo leer la página del histórico {p}") from e
        for href in re.findall(r'href="(/documents/[^"]+\.xlsx?/[^"]+)"', h):
            nombre = href.split("/")[-2]
            m = _RE_FICHERO.match(nombre)
            if not m or "semestral" in nombre.lower():
                continue
            anio, resto = int(m.group(1)), m.group(2)
            mes = int(resto[:-2])
            if not 1 <= mes <= 12:
                continue
            fecha = date(anio, mes, 1)
            # si hay xls y xlsx del mismo mes, el xlsx
            if fecha not in enlaces or ".xlsx/" in href:
                enlaces[fecha] = href
    if len(enlaces) < 100:
        raise RuntimeError(f"SAAD: solo {len(enlaces)} libros mensuales en el histórico")
    return enlaces


def _libro_saad(fecha: date, href: str) -> Path:
    ext = ".xlsx" if ".xlsx/" in href else ".xls"
    return _cache(f"saad/estsisaad_{fecha:%Y%m}{ext}", href)


_PRESTACIONES = {
    "papd": ["prevencion"],
    "teleasistencia": ["teleasistencia"],
    "ayuda_domicilio": ["ayudaadomicilio"],
    "centros_dia": ["centrosdedia", "centrosdia"],
    "residencial": ["atencionresidencial"],
    "pe_vinculada": ["pevinculada"],
    "pe_cuidados_familiares": ["pecuidados"],
    "pe_asistencia_personal": ["peasist"],
}


def _leer_saad(ruta: Path):
    """Variables por comunidad de un libro mensual: lista de (cod, variable, valor)."""
    hojas = _hojas(ruta)
    salida = []
    for nombre, filas in hojas.items():
        if not filas:
            continue
        t = _titulo(filas, 6)
        n = _norm(nombre)
        # -- solicitudes (1solsaad / 11solsaad / 21solsaad)
        if re.fullmatch(r"\d*solsaad", n) and "solicitudes" in t:
            for cod, j, f in _filas_territorio(filas):
                v = _primer_num(f, j + 1, j + 3)
                if v is not None:
                    salida.append((cod, "solicitudes", v))
        # -- resoluciones de grado y personas con derecho (4dictsaad / 21dictsaad / 31dictsaad)
        elif re.fullmatch(r"\d*dictsaad", n):
            cab = _cabecera_cols(filas, {
                "resoluciones_grado": ["dictamenes", "resoluciones"],
                "grado3": ["gradoiii"],
                "grado2": ["gradoii"],
                "grado1": ["gradoi", "1gradol", "gradol"],
                "con_derecho": ["totalpersonasbeneficiarias"],
            })
            # "gradoii" también empieza por "gradoi": se resuelve con el orden de las columnas
            for cod, j, f in _filas_territorio(filas):
                for var in ("resoluciones_grado", "con_derecho"):
                    if var in cab:
                        v = _primer_num(f, cab[var], cab[var] + 2)
                        if v is not None:
                            salida.append((cod, var, v))
        # -- personas con prestación / resolución de PIA y prestaciones por tipo
        elif re.fullmatch(r"\d*benpresaad", n):
            cab = _cabecera_cols(filas, {
                "con_prestacion": ["personasbeneficiariascon", "personasconresolucion"],
                **_PRESTACIONES,
                "prestaciones": ["total"],
            })
            for cod, j, f in _filas_territorio(filas):
                for var, col in cab.items():
                    v = _primer_num(f, col, col + 1)
                    if v is not None:
                        salida.append((cod, var if var in ("con_prestacion", "prestaciones") else "prest_" + var, v))
    return salida


def _leer_gestion(ruta: Path):
    """Variables de gestión (libros desde 2023): tiempo medio, pendientes, sin efectividad."""
    if ruta.suffix != ".xlsx":
        return []
    hojas = _hojas(ruta)
    salida = []
    h = hojas.get("9TiempoEspera")
    if h:
        for cod, j, f in _filas_territorio(h):
            nums = [_num(x) for x in f[j + 1:] if not isinstance(x, str)]
            nums = [x for x in nums if x is not None]
            if len(nums) >= 6:
                for var, v in zip(["resol_grado_12m", "dias_solicitud_grado", "resol_pia_12m",
                                   "dias_grado_pia", "resol_pia_12m_b", "dias_solicitud_pia"], nums):
                    if var != "resol_pia_12m_b":
                        salida.append((cod, var, v))
    h = hojas.get("10pend")
    if h:
        for cod, j, f in _filas_territorio(h):
            nums = [_num(x) for x in f[j + 1:] if not isinstance(x, str)]
            nums = [x for x in nums if x is not None]
            if len(nums) >= 6:
                salida += [(cod, "pend_grado_6m", nums[1]), (cod, "pend_pia_6m", nums[3]),
                           (cod, "pend_grado_o_pia_6m", nums[5])]
    h = hojas.get("12BenefEfect")
    if h:
        for cod, j, f in _filas_territorio(h):
            vals = [x for x in f[j + 1:] if x is not None and x != ""][:11]
            nums = [_num(x) if not isinstance(x, str) else None for x in vals] + [None] * 11
            # columnas: PIA, efectiva, %, sin efectividad, %, motivo ajeno, %, <6m, %, >=6m, %
            if nums[0] is not None and nums[1] is not None:
                salida += [(cod, "con_pia", nums[0]), (cod, "prestacion_efectiva", nums[1])]
                if nums[3] is not None:
                    salida.append((cod, "pia_sin_efectividad", nums[3]))
                if nums[5] is not None:
                    salida.append((cod, "sin_efectividad_motivo_ajeno", nums[5]))
                if nums[7] is not None:
                    salida.append((cod, "sin_efectividad_menos_6m", nums[7]))
                if nums[9] is not None:
                    salida.append((cod, "sin_efectividad_6m_o_mas", nums[9]))
    return salida


# ---------------------------------------------------------------------------
# 2) y 3) Cuidadores con convenio especial y fallecidos en lista de espera
def _enlaces_pagina(url: str, patron: str):
    """Enlaces a libros Excel (xls o xlsx) cuyo nombre contiene el patrón."""
    h = _get(url).text
    return sorted(set(re.findall(r'href="(/documents/[^"]*' + patron + r'[^"]*\.xlsx?/[^"]+)"', h)))


def _leer_cuidadores(ruta: Path):
    """Hoja CCAA: convenios resueltos por comunidad. La hoja trae dos columnas de
    territorios (comunidad y sus provincias) y un cuadro de sexo y edad a la derecha: se
    toma cada celda con nombre de comunidad y el primer número de las 3 columnas
    siguientes; las provincias no están en el diccionario y se ignoran."""
    hojas = _hojas(ruta)
    filas = hojas.get("CCAA") or next(iter(hojas.values()))
    salida, vistos = [], set()
    for f in filas:
        for k, v in enumerate(f):
            if isinstance(v, str) and v.strip():
                n = _norm(v)
                cod = _cod_ccaa(v) or ("00" if n.startswith("totalestado") else None)
                if n in ("mujeres", "hombres"):
                    x = _primer_num(f, k + 1, k + 3)
                    if x is not None and n not in vistos:
                        vistos.add(n)
                        salida.append(("00", "convenios_" + n, x))
                    continue
                if not cod or cod in vistos:
                    continue
                x = _primer_num(f, k + 1, k + 4)
                if x is not None:
                    vistos.add(cod)
                    salida.append((cod, "convenios", x))
    return salida


def _leer_fallecidos(filas, fichero):
    """Cuadro de fallecidos (acumulado del año hasta el mes del fichero). Las columnas se
    localizan por los rótulos «(1) TOTAL SOLICITUDES», «(2) SOLICITUDES SIN VALORAR»...
    y «PERSONAS PENDIENTES DE RECIBIR PRESTACIÓN». Filas: comunidades y TOTAL, o meses."""
    claves = {
        "total": ["1totalsolicitudes"],
        "sin_valorar": ["2solicitudessinvalorar"],
        "con_resolucion_grado": ["3personasconresolucion"],
        "dependientes": ["4personasvaloradas"],
        "con_prestacion": ["personasconprestacion"],
        "pendientes_prestacion": ["personaspendientesderecibir"],
        "sin_grado": ["5soluciones", "5resoluciones"],
    }
    cab = _cabecera_cols(filas, claves, 12)
    meses = ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto",
             "septiembre", "octubre", "noviembre", "diciembre"]
    for f in filas:
        etiqueta = next((v for v in f[:5] if isinstance(v, str) and v.strip()), None)
        if etiqueta is None:
            continue
        n = _norm(etiqueta)
        cod = _cod_ccaa(etiqueta)
        mes = meses.index(n) + 1 if n in meses else None
        if cod is None and mes is None:
            continue
        for var, col in cab.items():
            x = _num(f[col]) if col < len(f) and not isinstance(f[col], str) else None
            if x is not None:
                yield {"cod": cod or "00", "mes": mes, "variable": var, "valor": x, "fichero": fichero}


# ---------------------------------------------------------------------------
# 5) Eurostat
def _eurostat(consulta: str, nombre: str) -> dict:
    ruta = _cache(f"eurostat/{nombre}.json", EUROSTAT + consulta)
    return json.loads(ruta.read_text(encoding="utf-8"))


_EUROSTAT = [
    # (nombre en caché, consulta, indicador, unidad, filtro de coordenadas)
    ("sha_hc3_pib", "hlth_sha11_hc?icha11_hc=HC3&unit=PC_GDP", "gasto_cld_sanitario_pib", "% del PIB", {}),
    ("sha_hc3_pps", "hlth_sha11_hc?icha11_hc=HC3&unit=PPS_HAB", "gasto_cld_sanitario_pps_hab", "PPS por habitante", {}),
    ("camas_cld", "hlth_rs_bdltc?unit=NR", "camas_cld", "camas", {}),
    ("pob_65", "demo_pjanbroad?sex=T&unit=NR&age=Y_GE65", "poblacion_65", "personas", {}),
    ("pob_80_pct", "demo_pjanind?indic_de=PC_Y80_MAX", "poblacion_80_pct", "% de la población", {}),
    ("viven_solos", "ilc_lvps30?sex=T&hhcomp=A1_GE65&unit=PC", "mayores_viven_solos_pct", "% de la población de 65 y más", {}),
    ("cuidadores_ehis", "hlth_ehis_ic1e?unit=PC&assist=PROV&isced11=TOTAL&sex=T&age=TOTAL", "cuidadores_informales_pct", "% de la población de 15 y más", {}),
    ("cuidadores_ehis_m", "hlth_ehis_ic1e?unit=PC&assist=PROV&isced11=TOTAL&sex=F&age=TOTAL", "cuidadoras_informales_mujeres_pct", "% de las mujeres de 15 y más", {}),
    ("proj_65", "proj_23ndbi?projection=BSL&indic_de=PC_Y65_MAX", "proy_65_pct", "% de la población", {}),
    ("proj_80", "proj_23ndbi?projection=BSL&indic_de=PC_Y80_MAX", "proy_80_pct", "% de la población", {}),
    ("proj_olddep", "proj_23ndbi?projection=BSL&indic_de=OLDDEP1", "proy_dependencia_mayores", "personas de 65 y más por 100 de 15 a 64", {}),
]


@dlt.source(name="dependencia")
def dependencia():
    @dlt.resource(name="dependencia_saad", write_disposition="replace")
    def saad():
        enlaces = _enlaces_saad()
        log.info("SAAD: %d libros mensuales", len(enlaces))
        for fecha in sorted(enlaces):
            try:
                ruta = _libro_saad(fecha, enlaces[fecha])
                datos = _leer_saad(ruta)
            except Exception as e:  # noqa: BLE001 - un libro dañado no para la carga
                log.warning("SAAD %s: %s", fecha, e)
                continue
            vistos = set()
            for cod, var, v in datos:
                if (cod, var) in vistos:
                    continue
                vistos.add((cod, var))
                yield {"fecha": fecha, "cod": cod, "variable": var, "valor": v, "fichero": ruta.name}

    @dlt.resource(name="dependencia_saad_gestion", write_disposition="replace")
    def gestion():
        enlaces = _enlaces_saad()
        for fecha in sorted(enlaces):
            if fecha.year < 2023:
                continue
            ruta = _libro_saad(fecha, enlaces[fecha])
            try:
                datos = _leer_gestion(ruta)
            except Exception as e:  # noqa: BLE001
                log.warning("gestión %s: %s", fecha, e)
                continue
            vistos = set()
            for cod, var, v in datos:
                if (cod, var) not in vistos:
                    vistos.add((cod, var))
                    yield {"fecha": fecha, "cod": cod, "variable": var, "valor": v}

    @dlt.resource(name="dependencia_cuidadores", write_disposition="replace")
    def cuidadores():
        hrefs = set(_enlaces_pagina(MENSUAL, "cecuidadores"))
        for pagina in sorted(set(re.findall(r'href="(https://imserso\.es/(?:es/)?-/[^"]+)"', _get(HIST_CUIDADORES).text))):
            try:
                hrefs |= set(_enlaces_pagina(pagina, "cecuidadores"))
            except requests.RequestException as e:
                log.warning("histórico de cuidadores %s: %s", pagina, e)
        for href in sorted(hrefs):
            m = re.search(r"cecuidadores_?(\d{4})(\d{2})(\d{2})\.(xlsx?)/", href)
            if not m:
                continue
            fecha = date(int(m.group(1)), int(m.group(2)), 1)
            ruta = _cache(f"cuidadores/cecuidadores_{fecha:%Y%m}.{m.group(4)}", href)
            try:
                datos = _leer_cuidadores(ruta)
            except Exception as e:  # noqa: BLE001
                log.warning("cuidadores %s: %s", fecha, e)
                continue
            vistos = set()
            for cod, var, v in datos:
                if (cod, var) not in vistos:
                    vistos.add((cod, var))
                    yield {"fecha": fecha, "cod": cod, "variable": var, "valor": v}

    @dlt.resource(name="dependencia_fallecidos", write_disposition="replace")
    def fallecidos():
        # Un libro por mes, acumulado del año: se toma el último de cada año.
        hrefs = set(_enlaces_pagina(MENSUAL, "fallecidas"))
        for pagina in sorted(set(re.findall(r'href="(https://imserso\.es/(?:es/)?-/[^"]+)"', _get(HIST_FALLECIDOS).text))):
            try:
                hrefs |= set(_enlaces_pagina(pagina, "fallecidas"))
            except requests.RequestException as e:
                log.warning("histórico de fallecidos %s: %s", pagina, e)
        ultimo = {}
        for href in hrefs:
            m = re.search(r"fallecidas_?(\d{4})(\d{2})(\d{2})\.xlsx/", href)
            if m:
                anio, mes = int(m.group(1)), int(m.group(2))
                if anio not in ultimo or mes > ultimo[anio][0]:
                    ultimo[anio] = (mes, href)
        for anio, (mes_hasta, href) in sorted(ultimo.items()):
            ruta = _cache(f"fallecidos/fallecidas_{anio}{mes_hasta:02d}.xlsx", href)
            hojas = _hojas(ruta)
            # la hoja por comunidad se llama «Cuadro_fallecidos_por_CCAA» o «..._porCCAA»
            por_nombre = {_norm(k): v for k, v in hojas.items()}
            for hoja, nivel in (("cuadrofallecidosporccaa", "ccaa"), ("cuadrofallecidos", "mes")):
                for fila in _leer_fallecidos(por_nombre.get(hoja) or [], ruta.name):
                    if nivel == "ccaa" and fila["mes"] is not None:
                        continue
                    if nivel == "mes" and fila["mes"] is None:
                        continue
                    yield {**fila, "anio": anio, "mes_hasta": mes_hasta, "cuadro": nivel}

    @dlt.resource(name="dependencia_financiacion", write_disposition="replace")
    def financiacion():
        # El enlace «f_general_<aaaamm>» cambia cada mes: se busca en la página. Hay dos
        # enlaces con el mismo nombre (PDF y, con sufijo «-1-», el XLSX).
        html = _get(FINANCIACION).text
        nombres = sorted(set(re.findall(r'href="/documents/d/global/(f_general_\d{6}(?:-1-)?)"', html)))
        xlsx = None
        for n in nombres:
            ruta = _cache(f"financ/{n}.bin", f"/documents/d/global/{n}")
            if ruta.read_bytes()[:2] == b"PK":  # zip: es el XLSX (el otro es el PDF)
                xlsx = ruta.with_suffix(".xlsx")
                xlsx.write_bytes(ruta.read_bytes())
        if xlsx is None:
            log.warning("financiación: no se encontró el XLSX")
            return
        yield from _leer_financiacion(xlsx)

    @dlt.resource(name="dependencia_censo_residencias", write_disposition="replace")
    def censo():
        ruta = _cache("censo/cenres_2024_agregado_provincia.csv", CENSO)
        texto = ruta.read_bytes().decode("utf-8-sig")
        for fila in csv.DictReader(io.StringIO(texto)):
            out = {"anio": 2025, "provincia_fuente": fila.pop("IMP_PROV"), "ccaa_fuente": fila.pop("IMP_CCAA")}
            for k, v in fila.items():
                out[k.lower()] = _num(v)
            yield out

    @dlt.resource(name="dependencia_eurostat", write_disposition="replace")
    def eurostat():
        for nombre, consulta, indicador, unidad, _ in _EUROSTAT:
            try:
                datos = _eurostat(consulta + ("&" if "?" in consulta else "?") + "lang=en", nombre)
            except requests.RequestException as e:
                log.warning("Eurostat %s: %s", nombre, e)
                continue
            for coords, valor in parse_json_stat_series(datos):
                if valor is None:
                    continue
                yield {"indicador": indicador, "unidad": unidad, "geo": coords.get("geo"),
                       "anio": int(coords.get("time")), "valor": float(valor)}

    return saad, gestion, cuidadores, fallecidos, financiacion, censo, eurostat


def _leer_financiacion(ruta: Path):
    """Libro «f_general»: una hoja por comunidad (y «Total») con, por año, el nivel mínimo
    abonado por la AGE, el nivel acordado asignado, el total de la AGE y el gasto en
    dependencia certificado por la comunidad (desde 2012). Las columnas se localizan por
    los rótulos de la fila de cabecera («AÑO», «IMPORTE ABONADO», «% sobre el gasto»...);
    el gasto certificado va en la columna siguiente al porcentaje. Algunas celdas son texto
    («(1)904.197.420 €») y se limpian."""
    hojas = _hojas(ruta)
    for nombre, filas in hojas.items():
        cod = "00" if _norm(nombre) == "total" else _cod_ccaa(nombre)
        if cod is None:
            titulo = next((v for f in filas[2:5] for v in f if isinstance(v, str) and v.strip()), "")
            cod = _cod_ccaa(re.sub(r"(?i)^(comunidad|principado|region|ciudad).*? de ", "", titulo))
        if cod is None:
            continue
        cab_i = next((i for i, f in enumerate(filas[:15]) if any(_norm(v) == "ano" for v in f)), None)
        if cab_i is None:
            continue
        cab = filas[cab_i]
        c_anio = next(k for k, v in enumerate(cab) if _norm(v) == "ano")
        importes = [k for k, v in enumerate(cab) if _norm(v).startswith("importe")]
        c_pct = next((k for k, v in enumerate(cab) if _norm(v).startswith("sobreelgasto")), None)
        if len(importes) < 2 or c_pct is None:
            continue
        c_min, c_tot = importes[0], importes[-1]
        for f in filas[cab_i + 1:]:
            if c_anio >= len(f):
                continue
            a = f[c_anio]
            anio = int(a) if isinstance(a, (int, float)) else None
            if anio is None and isinstance(a, str):
                m = re.match(r"\s*(20\d\d)", a)
                anio = int(m.group(1)) if m else None
            if anio is None or not 2006 <= anio <= 2035:
                if isinstance(a, str) and _norm(a).startswith("fondoespecial"):
                    break  # tabla del Plan E, otra cosa
                continue
            parcial = isinstance(a, str) and "hasta" in a.lower()

            def limpio(k):
                if k is None or k >= len(f):
                    return None
                v = f[k]
                if isinstance(v, str):
                    v = re.sub(r"\(\d\)", "", v).replace("€", "").strip()
                return _num(v)

            # el gasto certificado: primer número a la derecha del porcentaje
            gasto = None
            for k in range(c_pct + 1, min(c_pct + 4, len(f))):
                gasto = limpio(k)
                if gasto is not None:
                    break
            yield {"cod": cod, "anio": anio, "parcial": parcial,
                   "age_nivel_minimo_eur": limpio(c_min), "age_total_eur": limpio(c_tot),
                   "gasto_certificado_eur": gasto}

