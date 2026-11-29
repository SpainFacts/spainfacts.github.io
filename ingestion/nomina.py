"""Fuente dlt de «Tu nómina y tus impuestos»: datos para la calculadora de la nómina.

La calculadora (pages/cuentas-publicas/tu-nomina.md) es elaboración propia: aplica a un
salario bruto los parámetros legales de cada año, que se mantienen a mano en seeds
versionados (transform/seeds/nomina_*.csv). Esta fuente carga lo que no es parámetro legal
y además regenera el seed de escalas del IRPF desde el Manual práctico de Renta de la AEAT.

1) Escalas del IRPF (estatal y autonómicas, régimen común), Manual práctico de Renta de la
   AEAT, capítulo 15, una página HTML por comunidad:
     https://sede.agenciatributaria.gob.es/Sede/ayuda/manuales-videos-folletos/manuales-practicos/irpf-<año>/c15-calculo-impuesto-determinacion-cuotas-integras/gravamen-base-liquidable-general/gravamen-autonomico.html
   (los enlaces a cada comunidad se leen de esa página; la estatal está en .../gravamen-estatal.html).
   Cada tabla tiene cuatro columnas: base liquidable desde, cuota íntegra acumulada, resto de
   base y tipo. Se comprueba que la cuota acumulada cuadra con los tramos anteriores (si no
   cuadra, se para: la tabla está mal leída). Trampas: el tipo viene con o sin «%» y algún
   año con punto final («29,50.»); los importes con o sin decimales («13.000» y «13.000,00»);
   la última fila dice «En adelante» o «en adelante.». Los manuales de 2019-2021 están
   vacíos en la web (las páginas existen pero sin tabla) y su estructura de rutas es otra
   («capitulo-15-...»): solo se usan 2022 en adelante. Ceuta y Melilla (página
   «especialidad») no se usan: tienen además una deducción del 60 % que la calculadora no
   modela. País Vasco y Navarra tienen IRPF foral propio y no están en el manual.
   No es un recurso dlt: `python -m ingestion.nomina --seed-escalas` escribe
   transform/seeds/nomina_irpf_escalas.csv, que se revisa y se sube a mano.

2) Encuesta Anual de Estructura Salarial del INE (tabla 28191): ganancia media anual por
   trabajador y percentiles 10, 25, 50, 75 y 90, por sexo y comunidad, desde 2008.
   https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/28191
   Nombre de serie «Ambos sexos. Total Nacional. Dato base. Percentil 10.».

3) Encuesta de Presupuestos Familiares del INE (tabla 73795): gasto medio por hogar, por
   persona y por unidad de consumo según el nivel de ingresos mensuales netos regulares del
   hogar (8 tramos, de «Hasta 499 euros» a «5.000 euros o más»), base 2016, desde 2016.
   https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/73795
   Se guardan solo las series «Dato base». El gasto de la EPF incluye el alquiler imputado
   de las viviendas en propiedad.

4) Eurostat: IVA (D211) e impuestos especiales sobre el consumo (D214A) de las
   administraciones (gov_10a_taxag, S13, MIO_EUR) y gasto en consumo final de los hogares
   (nama_10_fcs, P31_S14, CP_MEUR), para el tipo implícito sobre el consumo. España,
   Alemania, Francia, Italia, Portugal y la UE-27.

5) OCDE, Taxing Wages (API SDMX sin clave), DSD_TAX_WAGES_COMP@DF_TW_COMP 2.1: para el
   soltero sin hijos (S_C0) con el 67 %, 100 % y 167 % del salario medio (AW67, AW100,
   AW167): cuña fiscal (AV_TW, % del coste laboral), tipo medio del impuesto sobre la renta
   (AV_ITR), cotización media del trabajador (AV_R_EMPEE_SSC) y de la empresa
   (AV_R_EMPER_SSC), en % del salario bruto, y salario bruto y neto en moneda nacional
   (GEBT, NIAT; XDC). Países en ISO3; «OECD» es la media de la OCDE. Sirve también para
   contrastar la calculadora (la OCDE modela España con su propia hipótesis regional).

Recursos (replace):
  nomina_ine_eaes        año x territorio x sexo x estadístico (media, percentiles)
  nomina_ine_epf         año x tramo de ingresos x medida (gasto por hogar, persona, UC)
  nomina_eurostat_consumo año x país x concepto (D211, D214A, P31_S14), M€
  nomina_ocde_cuna       año x país x nivel de salario x medida
"""

from __future__ import annotations

import csv
import io
import logging
import re
import sys
import time
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

REPO = Path(__file__).resolve().parent.parent
CACHE = REPO / "data" / "nomina_cache"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
INE = "https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
OCDE = "https://sdmx.oecd.org/public/rest/data/"
AEAT = "https://sede.agenciatributaria.gob.es"
MANUAL = AEAT + "/Sede/ayuda/manuales-videos-folletos/manuales-practicos/irpf-{anio}/c15-calculo-impuesto-determinacion-cuotas-integras/gravamen-base-liquidable-general/"

ANIOS_ESCALAS = [2022, 2023, 2024, 2025]

# slug de la página del manual -> código INE de la comunidad
CCAA_MANUAL = {
    "andalucia": "01", "aragon": "02", "principado-asturias": "03", "illes-balears": "04",
    "canarias": "05", "cantabria": "06", "castilla-leon": "07", "castilla-mancha": "08",
    "cataluna": "09", "comunitat-valenciana": "10", "extremadura": "11", "galicia": "12",
    "madrid": "13", "region-murcia": "14", "rioja": "17",
}

_sesion = requests.Session()


def _get(url: str, intentos: int = 4, **kw) -> requests.Response:
    for i in range(intentos):
        try:
            r = _sesion.get(url, headers={**CABECERAS, **kw.pop("headers", {})}, timeout=180, **kw)
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("Reintento %s de %s: %s", i + 1, url, e)
            time.sleep(5 * (i + 1))
    raise RuntimeError(url)


def _get_cache(url: str, nombre: str) -> bytes:
    ruta = CACHE / nombre
    if ruta.exists() and ruta.stat().st_size > 0:
        return ruta.read_bytes()
    ruta.parent.mkdir(parents=True, exist_ok=True)
    contenido = _get(url).content
    ruta.write_bytes(contenido)
    time.sleep(1)
    return contenido


# ---------------------------------------------------------------------------
# 1) Escalas del IRPF desde el Manual práctico de Renta

def _num(texto: str) -> float | None:
    t = texto.strip().lower().replace("%", "").replace("\xa0", "").strip(" .")
    if not t or "adelante" in t:
        return None
    return float(t.replace(".", "").replace(",", "."))


def _tabla_escala(contenido: bytes) -> list[tuple[float, float, float]]:
    """(base desde, cuota acumulada, tipo %) de la única tabla de escala de la página."""
    from bs4 import BeautifulSoup

    sopa = BeautifulSoup(contenido, "lxml")
    tablas = sopa.find_all("table")
    if not tablas:
        raise ValueError("la página no tiene tabla")
    if len(tablas) > 1:
        # Valencia 2022: escala para fallecidos antes del 28-10-2022 y escala «resto de
        # contribuyentes». La general es siempre la última.
        log.warning("%s tablas en la página: se usa la última (escala general)", len(tablas))
    filas = []
    for tr in tablas[-1].find_all("tr"):
        celdas = [c.get_text(" ", strip=True) for c in tr.find_all(["td", "th"])]
        if len(celdas) != 4 or not re.match(r"^[\d.,]+$", celdas[0].replace(" ", "")):
            continue
        filas.append((_num(celdas[0]), _num(celdas[1]), _num(celdas[3])))
    # comprobación: la cuota acumulada de cada tramo = la del anterior + resto x tipo
    for (d0, c0, t0), (d1, c1, _) in zip(filas, filas[1:]):
        esperado = c0 + (d1 - d0) * t0 / 100
        if abs(esperado - c1) > 1.0:
            raise ValueError(f"la cuota no cuadra en el tramo {d1}: {c1} frente a {esperado:.2f}")
    if not filas or filas[0][0] != 0:
        raise ValueError("la escala no empieza en 0")
    return filas


def escalas_manual(anio: int):
    """Filas del seed nomina_irpf_escalas para un año (estatal + 15 comunidades)."""
    base = MANUAL.format(anio=anio)
    estatal = _get_cache(base + "gravamen-estatal.html", f"aeat/{anio}_estatal.html")
    for i, (desde, _, tipo) in enumerate(_tabla_escala(estatal), 1):
        yield {"anio": anio, "cod_ccaa": "00", "tramo": i, "base_desde_eur": desde, "tipo_pct": tipo,
               "referencia": f"AEAT, Manual práctico de Renta {anio}, cap. 15, gravamen estatal (art. 63 Ley IRPF)"}
    indice = _get_cache(base + "gravamen-autonomico.html", f"aeat/{anio}_gravamen_autonomico.html").decode("utf-8", "ignore")
    enlaces = sorted(set(re.findall(r'href="(/Sede/[^"]*/gravamen-autonomico/([^"/]+)\.html)"', indice)))
    vistos = set()
    for ruta, slug in enlaces:
        cod = next((c for k, c in CCAA_MANUAL.items() if slug.endswith(k)), None)
        if cod is None:
            log.info("Página sin comunidad de régimen común (se omite): %s", slug)
            continue
        contenido = _get_cache(AEAT + ruta, f"aeat/{anio}_{slug}.html")
        for i, (desde, _, tipo) in enumerate(_tabla_escala(contenido), 1):
            yield {"anio": anio, "cod_ccaa": cod, "tramo": i, "base_desde_eur": desde, "tipo_pct": tipo,
                   "referencia": f"AEAT, Manual práctico de Renta {anio}, cap. 15, gravamen autonómico ({slug})"}
        vistos.add(cod)
    faltan = set(CCAA_MANUAL.values()) - vistos
    if faltan:
        raise ValueError(f"{anio}: faltan escalas de {sorted(faltan)}")


def escribir_seed_escalas(ruta: Path = REPO / "transform" / "seeds" / "nomina_irpf_escalas.csv"):
    filas = [f for anio in ANIOS_ESCALAS for f in escalas_manual(anio)]
    with open(ruta, "w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=["anio", "cod_ccaa", "tramo", "base_desde_eur", "tipo_pct", "referencia"])
        w.writeheader()
        for f in filas:
            w.writerow({**f, "base_desde_eur": f"{f['base_desde_eur']:.2f}", "tipo_pct": f"{f['tipo_pct']:.2f}"})
    print(f"{len(filas)} tramos escritos en {ruta}")


# ---------------------------------------------------------------------------
# 2-3) INE

def _ine(tabla: str):
    for serie in _get(f"{INE}{tabla}").json():
        for punto in serie.get("Data", []):
            yield serie.get("Nombre"), punto.get("Anyo"), punto.get("Valor")


# ---------------------------------------------------------------------------
# 5) OCDE

def ocde_cuna():
    # dimensiones: REF_AREA.MEASURE.UNIT_MEASURE.HOUSEHOLD_TYPE.INCOME_PRINCIPAL.INCOME_SPOUSE.FREQ
    clave = ".AV_TW+AV_ITR+AV_R_EMPEE_SSC+AV_R_EMPER_SSC+GEBT+NIAT..S_C0.AW67+AW100+AW167..A"
    url = OCDE + "OECD.CTP.TPS,DSD_TAX_WAGES_COMP@DF_TW_COMP,2.1/" + clave
    texto = _get(url + "?startPeriod=2000&dimensionAtObservation=AllDimensions&format=csvfile").text
    for f in csv.DictReader(io.StringIO(texto)):
        if f.get("UNIT_MEASURE") not in ("PT_COS_LB", "PT_WG_EARN_G", "XDC"):
            continue
        if not f.get("OBS_VALUE"):
            continue
        yield {
            "iso3": f["REF_AREA"],
            "medida": f["MEASURE"],
            "unidad": f["UNIT_MEASURE"],
            "hogar": f["HOUSEHOLD_TYPE"],
            "nivel_salario": f["INCOME_PRINCIPAL"],
            "anio": int(f["TIME_PERIOD"]),
            "valor": float(f["OBS_VALUE"]),
        }


@dlt.source(name="nomina")
def nomina():
    @dlt.resource(name="nomina_ine_eaes", write_disposition="replace")
    def eaes():
        for serie, anio, valor in _ine("28191"):
            yield {"serie": serie, "anyo": anio, "valor": valor}

    @dlt.resource(name="nomina_ine_epf", write_disposition="replace")
    def epf():
        for serie, anio, valor in _ine("73795"):
            if "Dato base" in (serie or ""):
                yield {"serie": serie, "anyo": anio, "valor": valor}

    @dlt.resource(name="nomina_eurostat_consumo", write_disposition="replace")
    def consumo():
        geos = "".join(f"&geo={g}" for g in ["ES", "DE", "FR", "IT", "PT", "EU27_2020"])
        urls = [
            EUROSTAT + "gov_10a_taxag?sector=S13&unit=MIO_EUR&na_item=D211&na_item=D214A&format=JSON&lang=EN" + geos,
            EUROSTAT + "nama_10_fcs?unit=CP_MEUR&na_item=P31_S14&format=JSON&lang=EN" + geos,
        ]
        for url in urls:
            for coords, valor in parse_json_stat_series(_get(url).json()):
                yield {"geo": coords.get("geo"), "periodo": coords.get("time"),
                       "na_item": coords.get("na_item"), "valor": valor}

    @dlt.resource(name="nomina_ocde_cuna", write_disposition="replace")
    def ocde():
        yield from ocde_cuna()

    return eaes, epf, consumo, ocde


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    if "--seed-escalas" in sys.argv:
        escribir_seed_escalas()
    else:
        print("Uso: python -m ingestion.nomina --seed-escalas")
