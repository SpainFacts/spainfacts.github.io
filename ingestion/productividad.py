"""Fuente dlt de productividad y convergencia con Europa (página /economia/productividad).

1) Eurostat, contabilidad nacional anual (API JSON-stat 2.0,
   https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/<dataset>):
   - nama_10_lp_ulc: productividad nominal por hora y por ocupado en PPS (NLPR_HW,
     NLPR_PER; nivel CP_MPPS_EU27_2020 e índice UE-27 = 100 PC_EU27_2020_MPPS_CP),
     productividad real (RLPR_HW, RLPR_PER, índice 2020 = 100), horas por ocupado
     (HW_EMP, unidad HW), ocupados por habitante (EMP_HAB, PC), horas por habitante
     (HW_HAB, HW), costes laborales unitarios nominales (NULC_PER, NULC_HW, I20) y
     remuneración por asalariado en euros (D1_SAL_PER, EUR).
     Trampa: EMP_HAB es ocupados (concepto interior, contabilidad nacional) entre la
     población TOTAL, no la tasa de empleo de la EPA.
   - nama_10_pc: PIB por habitante en PPS (CP_PPS_EU27_2020_HAB) e índice UE-27 = 100
     (PC_EU27_2020_HAB_MPPS_CP).
   - nama_10_gdp: PIB (B1GQ) y formación bruta de capital fijo (P51G) en millones de
     euros corrientes (CP_MEUR), FBCF en % del PIB (PC_GDP) y deflactor del PIB
     (PD20_EUR, índice 2020 = 100).
   - nama_10_an6: FBCF por activo; N117G (productos de la propiedad intelectual:
     I+D, programas informáticos, bases de datos...) y N11G (total) en CP_MEUR.
   - demo_pjanind: peso de la población de 0 a 14 años (PC_Y0_14) y de 65 o más
     (PC_Y65_MAX), % a 1 de enero; el de 15 a 64 se calcula como 100 menos ambos.
     Trampa: el indicador PC_Y15_64 no existe en este dataset (la API devuelve vacío).
   Países: UE-27 (EU27_2020) y sus 27 miembros más Noruega y Suiza. Eurostat usa EL
   para Grecia (el seed paises_iso traduce con su columna eurostat).

2) Eurostat, cuentas regionales NUTS 2 (las comunidades autónomas; Eurostat las toma
   de la Contabilidad Regional del INE):
   - nama_10r_2gdp: PIB en millones de PPS (MIO_PPS_EU27_2020), PIB por habitante en
     PPS (PPS_EU27_2020_HAB) e índice UE-27 = 100 (PPS_HAB_EU27_2020), en euros
     (EUR_HAB), desde 2000.
   - nama_10r_2emhrw: horas trabajadas por los ocupados (TOTAL, EMP, unidad THS = miles
     de horas). Trampa: la unidad se llama «THS» pero son miles de HORAS.
   - nama_10r_3empers: ocupados (TOTAL, EMP, miles de personas, lugar de trabajo).
   - nama_10r_3popgdp: población media anual que usa Eurostat para el PIB regional.
   - demo_r_pjanaggr3: población a 1 de enero por grandes grupos de edad (TOTAL y
     Y15-64, ambos sexos, número). Trampa: demo_r_pjanind2 (indicadores de estructura
     por región) no tiene PC_Y15_64 y le faltan 1992-2012 para las regiones españolas.
   NUTS 2 de España: ES11 ... ES70 (ES63 Ceuta, ES64 Melilla); la traducción a código
   INE de comunidad se hace en dbt (productividad_ccaa). Trampa: Madrid recibe
   trabajadores de Castilla-La Mancha y Castilla y León (ocupados por lugar de trabajo).

3) Eurostat, estadísticas estructurales de empresas (sbs_sc_ovw, desde 2021): productividad
   aparente del trabajo (LABPRY_TEUR, valor añadido por persona ocupada en miles de
   euros corrientes), personas ocupadas (EMP_NR) y valor añadido (AV_MEUR) por tamaño
   de empresa (0-9, 10-19, 20-49, 50-249, 250 o más) en la economía de mercado no
   financiera (B-S_X_O_S94: industria, construcción y servicios salvo finanzas,
   Administración y otros servicios personales). La serie anterior (sbs_sc_sca_r2,
   2008-2020) usa otra metodología y no se enlaza.

4) OCDE, base de productividad (SDMX, https://sdmx.oecd.org/public/rest/data/
   OECD.SDD.TPS,DSD_PDB@DF_PDB,/<clave>): PIB por hora trabajada y por ocupado en
   dólares PPA corrientes (V) y constantes (LR), horas medias por ocupado (HRSAV) y la
   contabilidad del crecimiento de la productividad por hora: aportación de la
   intensidad de capital (KSERHRS_PCCONLP) y de la productividad total de los
   factores (MFP_PCCONLP), en puntos porcentuales al año (1997-2023). Trampa: la
   clave tiene 9 dimensiones (REF_AREA.FREQ.MEASURE.ACTIVITY.UNIT_MEASURE.PRICE_BASE.
   TRANSFORMATION.ASSET_CODE.CONVERSION_TYPE); con 8 responde 403. El flujo antiguo
   DF_PDB_LV está archivado y da 500.

5) Maddison Project Database 2023 (Universidad de Groningen, DataverseNL,
   doi:10.34894/INZBF2, licencia CC BY 4.0): PIB por habitante en dólares
   internacionales de 2011 desde 1850, para la serie larga. Se descarga el xlsx
   (mpd2023_web.xlsx, hoja «Full data») y se guardan solo los países de referencia.
   AMECO (Comisión Europea) se intentó para el stock de capital y la PTF, pero su
   servicio web (ameco/wq/series) devuelve tablas vacías desde aquí; la contabilidad
   del crecimiento sale de la OCDE.

Recursos (replace):
  productividad_eurostat_nacional  dataset x indicador x unidad x país x año (largo)
  productividad_eurostat_regional  dataset x indicador x unidad x NUTS2 x año (largo)
  productividad_sbs                país x tamaño x indicador x año
  productividad_ocde               país x medida x unidad x precios x transformación x año
  productividad_maddison           país x año (PIB por habitante, población)

Licencias: Eurostat, reutilización libre citando la fuente (CC BY 4.0); OCDE, CC BY 4.0;
Maddison Project, CC BY 4.0.
"""

import csv
import io
import json
import logging
import time
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

REPO = Path(__file__).resolve().parent.parent
CACHE = REPO / "data" / "productividad_cache"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
OCDE = "https://sdmx.oecd.org/public/rest/data/OECD.SDD.TPS,DSD_PDB@DF_PDB,/"
MADDISON_DATASET = "https://dataverse.nl/api/datasets/:persistentId/?persistentId=doi:10.34894/INZBF2"
MADDISON_FICHERO = "https://dataverse.nl/api/access/datafile/{id}"
CADUCIDAD = 7 * 86400  # una semana

PAISES = [
    "EU27_2020", "AT", "BE", "BG", "CY", "CZ", "DE", "DK", "EE", "EL", "ES", "FI", "FR",
    "HR", "HU", "IE", "IT", "LT", "LU", "LV", "MT", "NL", "PL", "PT", "RO", "SE", "SI",
    "SK", "NO", "CH",
]
NUTS2 = [
    "ES", "ES11", "ES12", "ES13", "ES21", "ES22", "ES23", "ES24", "ES30", "ES41", "ES42",
    "ES43", "ES51", "ES52", "ES53", "ES61", "ES62", "ES63", "ES64", "ES70", "EU27_2020",
]
PAISES_SBS = ["EU27_2020", "ES", "DE", "FR", "IT", "PT", "NL", "AT", "BE", "PL", "SE", "IE"]
PAISES_OCDE = ["ESP", "DEU", "FRA", "ITA", "PRT", "IRL", "USA", "EU27_2020", "GBR", "NLD", "JPN", "KOR", "OECD"]
PAISES_MADDISON = ["ESP", "DEU", "FRA", "ITA", "PRT", "IRL", "USA", "GBR", "NLD", "JPN", "KOR"]

_sesion = requests.Session()


def _descargar(url: str, nombre: str, binario: bool = False, timeout: int = 300):
    """Descarga con caché en data/productividad_cache y tres reintentos."""
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if ruta.exists() and time.time() - ruta.stat().st_mtime < CADUCIDAD:
        return ruta.read_bytes() if binario else ruta.read_text(encoding="utf-8")
    ultimo = None
    for intento in range(3):
        try:
            r = _sesion.get(url, headers=CABECERAS, timeout=timeout)
            r.raise_for_status()
            if binario:
                ruta.write_bytes(r.content)
                return r.content
            r.encoding = "utf-8"
            ruta.write_text(r.text, encoding="utf-8")
            return r.text
        except requests.RequestException as e:  # red o 5xx: reintenta
            ultimo = e
            log.warning("Fallo %s (%s), reintento %d", url, e, intento + 1)
            time.sleep(5 * (intento + 1))
    raise ultimo


def _eurostat(dataset: str, filtros: dict, geos: list[str], nombre: str):
    """Pide un dataset de Eurostat con filtros (valores múltiples repetidos) y lo decodifica."""
    partes = [f"geo={g}" for g in geos] + ["lang=EN"]
    for dim, valores in filtros.items():
        for v in valores if isinstance(valores, (list, tuple)) else [valores]:
            partes.append(f"{dim}={v}")
    url = EUROSTAT + dataset + "?" + "&".join(partes)
    datos = json.loads(_descargar(url, nombre + ".json"))
    yield from parse_json_stat_series(datos)


# (dataset, nombre de la dimensión del indicador, filtros, [(indicador, unidad)] a conservar)
NACIONAL = [
    ("nama_10_lp_ulc", "na_item", {"na_item": ["NLPR_HW", "NLPR_PER", "RLPR_HW", "RLPR_PER", "HW_EMP",
                                               "EMP_HAB", "HW_HAB", "NULC_PER", "NULC_HW", "D1_SAL_PER"]},
     {("NLPR_HW", "CP_MPPS_EU27_2020"), ("NLPR_HW", "PC_EU27_2020_MPPS_CP"),
      ("NLPR_PER", "CP_MPPS_EU27_2020"), ("NLPR_PER", "PC_EU27_2020_MPPS_CP"),
      ("RLPR_HW", "I20"), ("RLPR_PER", "I20"), ("HW_EMP", "HW"), ("EMP_HAB", "PC"),
      ("HW_HAB", "HW"), ("NULC_PER", "I20"), ("NULC_HW", "I20"), ("D1_SAL_PER", "EUR")}),
    ("nama_10_pc", "na_item", {"na_item": "B1GQ", "unit": ["CP_PPS_EU27_2020_HAB", "PC_EU27_2020_HAB_MPPS_CP"]},
     None),
    ("nama_10_gdp", "na_item", {"na_item": ["B1GQ", "P51G"], "unit": ["CP_MEUR", "PC_GDP", "PD20_EUR"]},
     {("B1GQ", "CP_MEUR"), ("B1GQ", "PD20_EUR"), ("P51G", "CP_MEUR"), ("P51G", "PC_GDP")}),
    ("nama_10_an6", "asset10", {"asset10": ["N117G", "N11G"], "unit": "CP_MEUR"}, None),
    ("demo_pjanind", "indic_de", {"indic_de": ["PC_Y0_14", "PC_Y65_MAX"]}, None),
]

REGIONAL = [
    ("nama_10r_2gdp", None, {"unit": ["MIO_PPS_EU27_2020", "PPS_EU27_2020_HAB", "PPS_HAB_EU27_2020", "EUR_HAB"]}),
    ("nama_10r_2emhrw", "wstatus", {"nace_r2": "TOTAL", "wstatus": "EMP"}),
    ("nama_10r_3empers", "wstatus", {"nace_r2": "TOTAL", "wstatus": "EMP"}),
    ("nama_10r_3popgdp", None, {}),
    ("demo_r_pjanaggr3", "age", {"age": ["TOTAL", "Y15-64"], "sex": "T"}),
]


@dlt.source(name="productividad")
def productividad():
    @dlt.resource(name="productividad_eurostat_nacional", write_disposition="replace")
    def eurostat_nacional():
        for dataset, dim, filtros, conservar in NACIONAL:
            for co, valor in _eurostat(dataset, filtros, PAISES, f"nacional_{dataset}"):
                if valor is None:
                    continue
                clave = (co.get(dim), co.get("unit"))
                if conservar is not None and clave not in conservar:
                    continue
                yield {
                    "dataset": dataset,
                    "indicador": co.get(dim),
                    "unidad": co.get("unit"),
                    "geo": co["geo"],
                    "anio": int(co["time"]),
                    "valor": float(valor),
                }

    @dlt.resource(name="productividad_eurostat_regional", write_disposition="replace")
    def eurostat_regional():
        for dataset, dim, filtros in REGIONAL:
            for co, valor in _eurostat(dataset, filtros, NUTS2, f"regional_{dataset}"):
                if valor is None:
                    continue
                yield {
                    "dataset": dataset,
                    "indicador": co.get(dim) if dim else dataset,
                    "unidad": co.get("unit"),
                    "geo": co["geo"],
                    "anio": int(co["time"]),
                    "valor": float(valor),
                }

    @dlt.resource(name="productividad_sbs", write_disposition="replace")
    def sbs():
        filtros = {"nace_r2": "B-S_X_O_S94", "indic_sbs": ["LABPRY_TEUR", "EMP_NR", "AV_MEUR"]}
        for co, valor in _eurostat("sbs_sc_ovw", filtros, PAISES_SBS, "sbs_sc_ovw"):
            if valor is None:
                continue
            yield {
                "geo": co["geo"],
                "tamano": co["size_emp"],
                "indicador": co["indic_sbs"],
                "anio": int(co["time"]),
                "valor": float(valor),
            }

    @dlt.resource(name="productividad_ocde", write_disposition="replace")
    def ocde():
        medidas = "GDPHRS+GDPEMP+GDPPOP+HRSAV+MFP_PCCONLP+KSERHRS_PCCONLP+GVAHRS"
        clave = f"{'+'.join(PAISES_OCDE)}.A.{medidas}._T......"
        url = OCDE + clave + "?startPeriod=1970&format=csvfilewithlabels"
        texto = _descargar(url, "ocde_pdb.csv")
        for f in csv.DictReader(io.StringIO(texto)):
            if f.get("OBS_VALUE") in (None, ""):
                continue
            yield {
                "ref_area": f["REF_AREA"],
                "medida": f["MEASURE"],
                "unidad": f["UNIT_MEASURE"],
                "precios": f["PRICE_BASE"],
                "transformacion": f["TRANSFORMATION"],
                "activo": f["ASSET_CODE"],
                "conversion": f["CONVERSION_TYPE"],
                "anio": int(f["TIME_PERIOD"]),
                "valor": float(f["OBS_VALUE"]),
            }

    @dlt.resource(name="productividad_maddison", write_disposition="replace")
    def maddison():
        import openpyxl

        meta = json.loads(_descargar(MADDISON_DATASET, "maddison_meta.json", timeout=60))
        fichero = next(
            f["dataFile"] for f in meta["data"]["latestVersion"]["files"]
            if f["dataFile"]["filename"].endswith(".xlsx")
        )
        contenido = _descargar(MADDISON_FICHERO.format(id=fichero["id"]), "mpd2023_web.xlsx", binario=True)
        libro = openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)
        hoja = libro["Full data"]
        filas = hoja.iter_rows(values_only=True)
        cab = [str(c).strip() if c is not None else "" for c in next(filas)]
        i_cod, i_anio, i_pib, i_pob = (cab.index(c) for c in ("countrycode", "year", "gdppc", "pop"))
        for f in filas:
            if f[i_cod] not in PAISES_MADDISON or f[i_anio] is None or f[i_pib] in (None, ""):
                continue
            anio = int(f[i_anio])
            if anio < 1850:
                continue
            yield {
                "iso3": f[i_cod],
                "anio": anio,
                "pib_hab_usd2011": float(f[i_pib]),
                "poblacion_miles": float(f[i_pob]) if f[i_pob] not in (None, "") else None,
            }

    return eurostat_nacional, eurostat_regional, sbs, ocde, maddison
