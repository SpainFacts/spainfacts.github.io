"""Fuente dlt de impuestos: quién paga el IRPF, recaudación por figura, presión fiscal y cuña fiscal.

1) AEAT, «Distribución de las declaraciones de IRPF» (actualización de la nota 3 del
   Informe Anual de Recaudación Tributaria 2020):
     https://sede.agenciatributaria.gob.es/static_files/Sede/Tema/Estadisticas/Recaudacion_Tributaria/Informes_anuales/DistribucionesIRPF.xlsx
   Hoja «datos»: por ejercicio (2003-), ámbito (Nacional / Autonómico) y comunidad, deciles
   D01-D10 de la distribución de rendimientos y los cuantiles P99, P999 y P9999 (el 1 %,
   0,1 % y 0,01 % de declaraciones con más rendimientos; están DENTRO de D10, no se suman),
   más la fila TOT. Columnas: límite superior del decil (inferior en los P), número de
   declarantes, rendimientos totales y por tipo y cuota resultante de la autoliquidación.
   Hoja «índices»: S80/S20, Palma, Gini (de rendimientos), índice de concentración (de la
   cuota) y Kakwani. Trampas: solo territorio de régimen común (sin País Vasco ni Navarra);
   la AEAT quita las declaraciones que darían tipo medio negativo y en la práctica el número
   de declarantes coincide con el de liquidaciones con cuota resultante positiva (16,7
   millones en 2023 frente a 24 millones de liquidaciones): es el reparto entre quienes
   pagan. Murcia aparece como «Murcia» en unos años y «Murcia (Región de)» en otros.
   Límite «----» = sin límite (último decil). Nota metodológica:
     .../Informes_Anuales_de_Recaudacion_Tributaria/Ejercicio_2020/Nota3.pdf

2) AEAT, Estadística de los declarantes del IRPF (tablas HTML «jrubik», una web por año):
     https://sede.agenciatributaria.gob.es/AEAT/Contenidos_Comunes/La_Agencia_Tributaria/Estadisticas/Publicaciones/sites/irpf/<año>/home.html
   Del mapa web de cada año se toman las tablas por tramos de rendimientos e imputaciones de
   las partidas «Cuota resultante de la autoliquidación», «Base imponible general» y «Base
   imponible del ahorro» (sus números de casilla cambian cada año: 741 en 2007-2013, 589 en
   2014, 595 en 2023; se buscan por el nombre). Cada fila: tramo (miles de euros nominales),
   liquidaciones totales del tramo, liquidaciones con la partida e importe. Incluye TODAS
   las liquidaciones (también las que no pagan). Desde 2007 (antes la ley tenía otra base
   imponible). Régimen común. Los tramos son nominales y no se deflactan: sirven para ver
   la progresividad en frío.

3) AEAT, Informe Anual de Recaudación Tributaria, cuadros en Excel del último informe:
     https://sede.agenciatributaria.gob.es/static_files/AEAT/Estudios/Estadisticas/Informes_Estadisticos/Informes_Anuales_de_Recaudacion_Tributaria/Ejercicio_<año>/Cuadros_IART<aa>_es_es.xlsx
   Cuadro 1.6 (ingresos tributarios totales por figura, millones de euros, 1995-) y cuadro
   1.3 (bases imponibles, tipos efectivos e impuestos devengados). Se recorren las filas con
   su número de fila para distinguir etiquetas repetidas (en el 1.6 las retenciones aparecen
   bajo IRPF y bajo Sociedades; en el 1.3 «Hidrocarburos» aparece como base, tipo e
   impuesto). El último año va sombreado como provisional (p). Antes de 2005 el IRPF y
   Sociedades usan otra clasificación de conceptos (nota (1) del cuadro). Se prueba el
   informe del año en curso y los dos anteriores.

4) Eurostat gov_10a_taxag: impuestos y cotizaciones sociales por figura, % del PIB, sector
   S13_S212 (AAPP más instituciones de la UE, la definición de la presión fiscal), todos
   los países. Grecia es EL.

5) Comisión Europea (DG TAXUD), «Taxation Trends», perfiles de país (Part2_country_profiles.xlsx,
   una hoja por país): estructura por función económica (consumo, trabajo, capital, % PIB) y
   tipos implícitos sobre consumo y trabajo (desde 2012). El enlace lleva un identificador
   que cambia con cada edición: se lee de la página
     https://taxation-customs.ec.europa.eu/taxation/economic-analysis-taxation/data-taxation-trends_en
   La fila de tipos implícitos está alineada con la cabecera de años de la tabla.

6) OCDE, Taxing Wages (API SDMX, sin clave):
     DSD_TAX_WAGES_COMP@DF_TW_COMP: cuña fiscal media (AV_TW, % del coste laboral) por tipo
       de hogar y nivel de salario (AW = salario medio), todos los países, 2000-.
     DSD_TAX_WAGES_DECOMP@DF_TW_DECOMP: descomposición de la cuña del soltero sin hijos con el
       salario medio (S_C0, AW100): IRPF estatal (AV_CIT), IRPF autonómico/local (AV_LIT),
       cotizaciones del trabajador (EESSC) y de la empresa (ERSSC_PT), prestaciones (CB).
   Códigos de país ISO3 (más agregados OECD_REP y EU22OECD).

Recursos (replace):
  impuestos_aeat_deciles        año x ámbito/comunidad x cuantil (D01-D10, P99, P999, P9999, TOT)
  impuestos_aeat_indices        año x ámbito/comunidad: Gini, Kakwani...
  impuestos_aeat_tramos         año x partida x tramo de rendimientos (España, régimen común)
  impuestos_aeat_recaudacion    cuadro 1.6 en largo (fila, concepto, año, M€)
  impuestos_aeat_tipos          cuadro 1.3 en largo (sección, fila, concepto, año, valor)
  impuestos_eurostat_taxag      país x año x figura, % PIB
  impuestos_taxud_perfiles      país x año x indicador (función económica y tipo implícito)
  impuestos_ocde_cuna           país x año x hogar x medida, % del coste laboral
"""

from __future__ import annotations

import csv
import hashlib
import html
import io
import logging
import re
import time
from datetime import date
from pathlib import Path

import dlt
import openpyxl
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

REPO = Path(__file__).resolve().parent.parent
CACHE = REPO / "data" / "impuestos_cache"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
SEDE = "https://sede.agenciatributaria.gob.es"
IRPF = SEDE + "/AEAT/Contenidos_Comunes/La_Agencia_Tributaria/Estadisticas/Publicaciones/sites/irpf"
DISTRIBUCIONES = SEDE + "/static_files/Sede/Tema/Estadisticas/Recaudacion_Tributaria/Informes_anuales/DistribucionesIRPF.xlsx"
CUADROS = (SEDE + "/static_files/AEAT/Estudios/Estadisticas/Informes_Estadisticos/"
           "Informes_Anuales_de_Recaudacion_Tributaria/Ejercicio_{a}/Cuadros_IART{aa}_es_es.xlsx")
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
TAXUD = "https://taxation-customs.ec.europa.eu"
TAXUD_PAGINA = TAXUD + "/taxation/economic-analysis-taxation/data-taxation-trends_en"
OCDE = "https://sdmx.oecd.org/public/rest/data/"

_sesion = requests.Session()


def _get(url: str, intentos: int = 4, **kw) -> requests.Response:
    ultimo = None
    for i in range(intentos):
        try:
            r = _sesion.get(url, headers={**CABECERAS, **kw.pop("headers", {})}, timeout=180, **kw)
            r.raise_for_status()
            return r
        except requests.HTTPError as e:
            if e.response is not None and e.response.status_code == 404:
                raise
            ultimo = e
        except requests.RequestException as e:  # noqa: PERF203
            ultimo = e
        time.sleep(3 * (i + 1))
    raise ultimo  # type: ignore[misc]


def _cache(url: str, nombre: str | None = None, subdir: str = "", **kw) -> Path:
    destino = CACHE / subdir / (nombre or hashlib.sha1(url.encode()).hexdigest()[:16])
    if not destino.exists():
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_bytes(_get(url, **kw).content)
        time.sleep(0.6)
    return destino


def _num(v) -> float | None:
    if v is None:
        return None
    if isinstance(v, (int, float)):
        return float(v)
    s = str(v).strip().replace("\xa0", "")
    if s in ("", "-", "--", "----", "..", "(p)"):
        return None
    s = s.replace(".", "").replace(",", ".")
    try:
        return float(s)
    except ValueError:
        return None


def _texto(v) -> str:
    return re.sub(r"\s+", " ", str(v or "")).strip()


# --------------------------------------------------------------------------- 1. distribuciones
def _libro_distribuciones():
    ruta = _cache(DISTRIBUCIONES, "DistribucionesIRPF.xlsx", "aeat")
    return openpyxl.load_workbook(ruta, read_only=True, data_only=True)


def aeat_deciles():
    wb = _libro_distribuciones()
    ws = wb["datos"]
    for r in ws.iter_rows(min_row=2, values_only=True):
        if r[0] is None or not str(r[0]).strip().isdigit():
            continue
        yield {
            "anio": int(r[0]), "ambito": _texto(r[1]), "comunidad": _texto(r[2]),
            "limite_eur": _num(r[3]), "cuantil": _texto(r[4]), "declarantes": _num(r[5]),
            "rendimientos_eur": _num(r[6]), "rend_trabajo_eur": _num(r[7]),
            "rend_capital_mobiliario_eur": _num(r[8]), "rend_capital_inmobiliario_eur": _num(r[9]),
            "rend_actividades_eur": _num(r[10]), "ganancias_patrimoniales_eur": _num(r[11]),
            "rend_imputados_eur": _num(r[12]), "cuota_eur": _num(r[13]),
        }


def aeat_indices():
    wb = _libro_distribuciones()
    ws = [w for w in wb.worksheets if w.title.lower().startswith(("índ", "ind", "�nd"))][0]
    for r in ws.iter_rows(min_row=2, values_only=True):
        if r[0] is None or not str(r[0]).strip().isdigit():
            continue
        yield {
            "anio": int(r[0]), "ambito": _texto(r[1]), "comunidad": _texto(r[2]),
            "declarantes": _num(r[3]), "s80_s20": _num(r[4]), "indice_palma": _num(r[5]),
            "indice_gini": _num(r[6]), "indice_concentracion": _num(r[7]), "indice_kakwani": _num(r[8]),
        }


# --------------------------------------------------------------------------- 2. tramos (jrubik)
PARTIDAS = {
    "cuota_resultante": re.compile(r"^\d+\.?\s*Cuota resultante de la autoliquidaci", re.I),
    "base_imponible_general": re.compile(r"^\d+\.?\s*Base imponible general\s*$", re.I),
    "base_imponible_ahorro": re.compile(r"^\d+\.?\s*Base imponible del ahorro\s*$", re.I),
}


def _html(url: str) -> str:
    return _cache(url, hashlib.sha1(url.encode()).hexdigest()[:16] + ".html", "aeat_irpf").read_bytes() \
        .decode("utf-8", errors="replace")


def _enlaces(t: str) -> list[tuple[str, str]]:
    return [(m.group(1), html.unescape(_texto(re.sub(r"<[^>]+>", "", m.group(2)))))
            for m in re.finditer(r'<a[^>]+href="([^"]+)"[^>]*>(.*?)</a>', t, re.S)]


def _filas(t: str) -> list[list[str]]:
    return [[html.unescape(_texto(re.sub(r"<[^>]+>", "", x)))
             for x in re.findall(r"<t[hd][^>]*>(.*?)</t[hd]>", f, re.S)]
            for f in re.findall(r"<tr[^>]*>(.*?)</tr>", t, re.S)]


def aeat_tramos(anios=None):
    anios = anios or range(2007, date.today().year)
    for anio in anios:
        base = f"{IRPF}/{anio}/"
        try:
            home = _html(base + "home.html")
        except requests.HTTPError:
            log.info("IRPF %s sin publicar", anio)
            continue
        mapas = [h for h, _ in _enlaces(home) if h.startswith("mapa")]
        if not mapas:
            continue
        enlaces = _enlaces(_html(base + mapas[0]))
        for clave, patron in PARTIDAS.items():
            url = next((base + h for h, txt in enlaces if h.startswith("jrubik") and patron.match(txt)), None)
            if not url:
                log.warning("IRPF %s: no encuentro la tabla %s", anio, clave)
                continue
            nombre = next(txt for h, txt in enlaces if base + h == url)
            for c in _filas(_html(url)):
                if len(c) != 8 or _num(c[1]) is None:
                    continue
                yield {
                    "anio": anio, "partida": clave, "partida_nombre": nombre, "tramo": c[0],
                    "liquidaciones": _num(c[1]), "liquidaciones_pct": _num(c[2]),
                    "liquidaciones_partida": _num(c[3]), "importe_eur": _num(c[5]), "url": url,
                }


# --------------------------------------------------------------------------- 3. informe anual
def _cuadros():
    hoy = date.today().year
    for a in range(hoy, hoy - 4, -1):
        url = CUADROS.format(a=a, aa=str(a)[2:])
        try:
            return openpyxl.load_workbook(_cache(url, f"Cuadros_IART{str(a)[2:]}.xlsx", "aeat"),
                                          read_only=True, data_only=True), a, url
        except requests.HTTPError:
            continue
    raise RuntimeError("No encuentro los cuadros del Informe Anual de Recaudación")


def _anio_cab(c) -> int | None:
    """Año de una celda de cabecera: 2023, o «2024 (p)» en los años provisionales."""
    if isinstance(c, int) and 1990 < c < 2100:
        return c
    m = re.fullmatch(r"\s*((?:19|20)\d\d)\s*\(p\)\s*", str(c or ""))
    return int(m.group(1)) if m else None


def _cuadro_largo(ws, secciones: dict[str, str] | None = None):
    filas = list(ws.iter_rows(values_only=True))
    cab = None
    for i, r in enumerate(filas):
        anios = [c for c in r if _anio_cab(c)]
        if len(anios) > 10:
            cab = (i, r)
            break
    if not cab:
        return
    i0, r0 = cab
    cols = {}
    provisionales: set[int] = set()
    for j, c in enumerate(r0):
        a = _anio_cab(c)
        if a and a not in cols.values():
            cols[j] = a
            if isinstance(c, str) and "(p)" in c:
                provisionales.add(a)
    seccion = "bases"
    for i, r in enumerate(filas[i0 + 1:], start=i0 + 1):
        etiqueta = r[1] if len(r) > 1 else None
        if not etiqueta or not isinstance(etiqueta, str):
            continue
        e = _texto(etiqueta)
        if secciones:
            for patron, nombre in secciones.items():
                if e.lower().startswith(patron):
                    seccion = nombre
        if e.startswith("(") or e.lower().startswith(("fuente", "nota")):
            continue
        for j, anio in cols.items():
            v = r[j] if j < len(r) else None
            if isinstance(v, (int, float)):
                yield {"fila": i, "seccion": seccion if secciones else None, "concepto": e,
                       "sangria": len(str(etiqueta)) - len(str(etiqueta).lstrip()),
                       "anio": anio, "valor": float(v), "provisional": anio in provisionales}


def aeat_recaudacion():
    wb, a, url = _cuadros()
    for f in _cuadro_largo(wb["1.6"]):
        yield {**f, "informe": a, "url": url}


def aeat_tipos():
    wb, a, url = _cuadros()
    secciones = {"tipos efectivos": "tipos", "impuestos devengados": "impuestos"}
    for f in _cuadro_largo(wb["1.3"], secciones):
        yield {**f, "informe": a, "url": url}


# --------------------------------------------------------------------------- 4. Eurostat
FIGURAS_UE = [
    "D2_D5_D91_D61_M_D995", "D2_D5_D91", "D2", "D211", "D214", "D29", "D5", "D51A_C1",
    "D51B_C2", "D59", "D61", "D611", "D613", "D91",
]


def eurostat_taxag():
    url = (EUROSTAT + "gov_10a_taxag?sector=S13_S212&unit=PC_GDP&format=JSON&lang=EN&sinceTimePeriod=1995"
           + "".join(f"&na_item={x}" for x in FIGURAS_UE))
    datos = _get(url).json()
    for coords, valor in parse_json_stat_series(datos):
        if valor is None:
            continue
        yield {"geo": coords.get("geo"), "anio": int(coords.get("time")), "na_item": coords.get("na_item"),
               "valor_pct_pib": float(valor)}


# --------------------------------------------------------------------------- 5. DG TAXUD
def taxud_perfiles():
    pagina = _get(TAXUD_PAGINA).text
    m = re.search(r'href="([^"]*Part2_country_profiles\.xlsx[^"]*)"', pagina)
    if not m:
        raise RuntimeError("No encuentro Part2_country_profiles.xlsx en la página de Taxation Trends")
    url = html.unescape(m.group(1))
    url = url if url.startswith("http") else TAXUD + url
    ruta = CACHE / "taxud" / "Part2_country_profiles.xlsx"
    ruta.parent.mkdir(parents=True, exist_ok=True)
    ruta.write_bytes(_get(url).content)
    wb = openpyxl.load_workbook(ruta, read_only=True, data_only=True)
    for ws in wb.worksheets:
        geo = ws.title.strip()
        seccion = None
        cols: dict[int, int] = {}
        for i, r in enumerate(ws.iter_rows(values_only=True)):
            if i > 70:
                break
            if not r or r[0] is None and len(r) > 1 and str(r[1] or "").strip().isdigit():
                cols = {j: int(str(c).strip()) for j, c in enumerate(r)
                        if c is not None and str(c).strip().isdigit()}
                continue
            e = _texto(r[0])
            m2 = re.match(r"^([A-G])\.\s*(.+)$", e)
            if m2:
                seccion = m2.group(2)
                continue
            if not seccion or not cols or not e:
                continue
            for j, anio in cols.items():
                v = r[j] if j < len(r) else None
                if isinstance(v, (int, float)):
                    yield {"geo": geo, "seccion": seccion, "indicador": e, "fila": i, "anio": anio,
                           "valor": float(v), "url": url}


# --------------------------------------------------------------------------- 6. OCDE
def _sdmx_csv(url: str):
    r = _get(url, headers={"Accept": "application/vnd.sdmx.data+csv; charset=utf-8"})
    yield from csv.DictReader(io.StringIO(r.content.decode("utf-8-sig")))


def ocde_cuna():
    comp = (OCDE + "OECD.CTP.TPS,DSD_TAX_WAGES_COMP@DF_TW_COMP,2.1/"
            ".AV_TW.PT_COS_LB....A?startPeriod=2000")
    for f in _sdmx_csv(comp):
        yield {"iso3": f["REF_AREA"], "medida": f["MEASURE"], "hogar": f["HOUSEHOLD_TYPE"],
               "salario_principal": f["INCOME_PRINCIPAL"], "salario_conyuge": f["INCOME_SPOUSE"],
               "anio": int(f["TIME_PERIOD"]), "valor_pct": float(f["OBS_VALUE"]) if f["OBS_VALUE"] else None,
               "tabla": "COMP"}
    decomp = (OCDE + "OECD.CTP.TPS,DSD_TAX_WAGES_DECOMP@DF_TW_DECOMP,2.1/"
              ".AV_CIT+AV_LIT+EESSC+ERSSC_PT+CB+AV_TW.PT_COS_LB.S_C0.AW100._Z.A?startPeriod=2000")
    for f in _sdmx_csv(decomp):
        yield {"iso3": f["REF_AREA"], "medida": f["MEASURE"], "hogar": f["HOUSEHOLD_TYPE"],
               "salario_principal": f["INCOME_PRINCIPAL"], "salario_conyuge": f["INCOME_SPOUSE"],
               "anio": int(f["TIME_PERIOD"]), "valor_pct": float(f["OBS_VALUE"]) if f["OBS_VALUE"] else None,
               "tabla": "DECOMP"}


# --------------------------------------------------------------------------- dlt
@dlt.source(name="impuestos")
def impuestos():
    @dlt.resource(name="impuestos_aeat_deciles", write_disposition="replace")
    def r_deciles():
        yield from aeat_deciles()

    @dlt.resource(name="impuestos_aeat_indices", write_disposition="replace")
    def r_indices():
        yield from aeat_indices()

    @dlt.resource(name="impuestos_aeat_tramos", write_disposition="replace")
    def r_tramos():
        yield from aeat_tramos()

    @dlt.resource(name="impuestos_aeat_recaudacion", write_disposition="replace")
    def r_recaudacion():
        yield from aeat_recaudacion()

    @dlt.resource(name="impuestos_aeat_tipos", write_disposition="replace")
    def r_tipos():
        yield from aeat_tipos()

    @dlt.resource(name="impuestos_eurostat_taxag", write_disposition="replace")
    def r_taxag():
        yield from eurostat_taxag()

    @dlt.resource(name="impuestos_taxud_perfiles", write_disposition="replace")
    def r_taxud():
        yield from taxud_perfiles()

    @dlt.resource(name="impuestos_ocde_cuna", write_disposition="replace")
    def r_ocde():
        yield from ocde_cuna()

    return r_deciles, r_indices, r_tramos, r_recaudacion, r_tipos, r_taxag, r_taxud, r_ocde
