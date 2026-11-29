"""Fuente dlt de calidad del aire (tema `aire`): estaciones, salud y emisiones.

1) Estadísticas anuales por estación de la Agencia Europea de Medio Ambiente (EEA),
   calculadas por la EEA a partir de las series validadas (flujo E1a) que España
   (MITECO y redes autonómicas y municipales) reporta en el AQ e-Reporting:
     https://air.discomap.eea.europa.eu/arcgis/rest/services/AirQuality/AQ_Statistics_WM/MapServer/0
   Servicio ArcGIS (consulta con where=Country_ISO='ES', 1.000 filas por página,
   paginación con resultOffset). Se piden NO2, PM10, PM2.5 y O3 y las métricas
   «Annual mean / average», «Days in exceedance in a calendar year» (PM10 > 50 µg/m³
   diarios; O3 máximo diario de 8 h > 120 µg/m³), «Days in exceedance averaged over
   3 calendar years» (O3, el criterio legal) y «Hours in exceedance» (NO2 > 200).
   Trampas: una fila por estación, punto de muestreo y régimen de evaluación (la
   misma medida puede repetirse con otro AssessmentRegimeId): se deduplica en dbt.
   El último año viene marcado Preliminary = 1 hasta que se valida. El código
   nacional de la estación (8 cifras: provincia + municipio INE + número) va dentro
   de SamplingPoint (SP_50297029_8_8): sus 5 primeras cifras son el código INE del
   municipio. Los nombres llegan a veces con la codificación rota («FERR�N»).
   Cubre 2013-año en curso (para España, NO2 desde 2015).

2) AirBase v8 (EEA), la base anterior al e-Reporting, 1990-2012, mismas estaciones
   (código europeo ES1047A) y código local de 8 cifras (station_local_code):
     https://air.discomap.eea.europa.eu/arcgis/rest/services/Airbase/<contaminante>/MapServer/<capa>
   Capas: NO2 media anual con datos horarios (2) y horas > 200 (48); PM10 media con
   datos diarios (2) y horarios (3) y días > 50 (36); PM2.5 media diaria (2) y
   horaria (3); O3 días con máximo de 8 h > 120 (26). Se usa para los años anteriores
   al primer año del e-Reporting de cada contaminante.

3) Carga de enfermedad atribuible a la contaminación (EEA, «Harm to human health from
   air pollution», escenario de referencia de las guías de la OMS de 2021), visor
   tabular AQViewer con descarga CSV en ZIP (POST ./download con el filtro en JSON):
     https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.countries_and_nuts
     https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.cities
   Muertes atribuibles (todas las causas) a PM2.5, NO2 y O3 (SOMO35) y concentración
   media ponderada por población, 2005-2023, por país, por NUTS3 de España (las
   provincias, salvo islas) y por ciudad (Urban Audit, límite municipal LAU).
   Trampa: «Value for 100k» es por 100.000 personas de la población afectada (≥ 30
   años para PM2.5); la tasa por 100.000 habitantes se calcula en dbt con Population.

4) Emisiones de contaminantes atmosféricos (Eurostat env_air_emis, inventario LRTAP/NEC
   que reporta el MITECO): toneladas por sector NFR para España y total nacional de
   cumplimiento (NFR_TOT_NAT_C) para todos los países, NOx, PM2,5, SOx, NH3 y COVNM.
     https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/env_air_emis

Licencias: EEA, reutilización libre con cita (CC BY 4.0); Eurostat, reutilización libre
con cita (Decisión 2011/833/UE).

Recursos (replace): aire_ereporting, aire_airbase, aire_salud_paises, aire_salud_nuts,
aire_salud_ciudades, aire_emisiones_sectores, aire_emisiones_paises.
"""

import csv
import io
import json
import logging
import time
import zipfile
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

CACHE = Path(__file__).resolve().parent.parent / "data" / "aire_cache"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
ARCGIS = "https://air.discomap.eea.europa.eu/arcgis/rest/services"
EREPORTING = ARCGIS + "/AirQuality/AQ_Statistics_WM/MapServer/0/query"
AQVIEWER = "https://discomap.eea.europa.eu/App/AQViewer/download"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"

CONTAMINANTES = ["NO2", "PM10", "PM2.5", "O3"]
METRICAS = [
    "Annual mean / average",
    "Days in exceedance in a calendar year",
    "Days in exceedance averaged over 3 calendar years",
    "Hours in exceedance in a calendar year",
]
CAMPOS_EREPORTING = [
    "OBJECTID", "AirPollutant", "ReportingMetric", "YearOfStatistics", "AirPollutionLevel",
    "UnitOfAirpollutionLevel", "AirQualityEoICode", "AirQualityStation", "SamplingPoint",
    "StationName", "TypeOfMeasurementStation", "AreaOfMeasurementStation",
    "LatitudeOfMeasurementStation", "LongitudeOfMeasurementStation", "AirQualityNetworkName",
    "DataCoverage", "Timecoverage", "DataVerification", "Preliminary", "ObjectiveType",
    "exceedanceThreshold", "AssessmentRegimeId", "ZoneId",
]

# (servicio, capa, contaminante, métrica normalizada, agregación de partida)
CAPAS_AIRBASE = [
    ("Nitrogen_dioxide_NO2", 2, "NO2", "media", "hora"),
    ("Nitrogen_dioxide_NO2", 48, "NO2", "horas_superacion", "hora"),
    ("Particulate_matter_PM10", 2, "PM10", "media", "dia"),
    ("Particulate_matter_PM10", 3, "PM10", "media", "hora"),
    ("Particulate_matter_PM10", 36, "PM10", "dias_superacion", "dia"),
    ("Particulate_matter_PM2_5", 2, "PM2.5", "media", "dia"),
    ("Particulate_matter_PM2_5", 3, "PM2.5", "media", "hora"),
    ("Ozone_O3", 26, "O3", "dias_superacion", "8h"),
]

EMISIONES_POLUCIONANTES = ["NOX", "PM2_5", "SOX", "NH3", "NMVOC"]

_sesion = requests.Session()
_sesion.headers.update(CABECERAS)


def _pedir(metodo: str, url: str, **kw) -> requests.Response:
    ultimo = None
    for intento in range(5):
        try:
            r = _sesion.request(metodo, url, timeout=300, **kw)
            r.raise_for_status()
            return r
        except requests.RequestException as e:  # noqa: PERF203
            ultimo = e
            log.warning("reintento %s %s: %s", intento + 1, url, e)
            time.sleep(5 * (intento + 1))
    raise ultimo


def _cache_json(nombre: str, funcion):
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if ruta.exists():
        return json.loads(ruta.read_text(encoding="utf-8"))
    datos = funcion()
    ruta.write_text(json.dumps(datos, ensure_ascii=False), encoding="utf-8")
    return datos


def _arcgis_todo(url: str, where: str, campos: str = "*") -> list[dict]:
    filas, offset = [], 0
    while True:
        r = _pedir("GET", url, params={
            "where": where, "outFields": campos, "returnGeometry": "false",
            "orderByFields": "OBJECTID", "resultOffset": offset, "resultRecordCount": 1000,
            "f": "json",
        })
        datos = r.json()
        if "error" in datos:
            raise RuntimeError(f"{url}: {datos['error']}")
        lote = [f["attributes"] for f in datos.get("features", [])]
        filas.extend(lote)
        if not lote or not datos.get("exceededTransferLimit") and len(lote) < 1000:
            break
        offset += len(lote)
    return filas


def _num(v):
    try:
        return None if v is None or v == "" else float(v)
    except (TypeError, ValueError):
        return None


@dlt.resource(name="aire_ereporting", write_disposition="replace")
def aire_ereporting():
    for cont in CONTAMINANTES:
        where = (
            f"Country_ISO='ES' AND AirPollutant='{cont}' AND ReportingMetric IN ("
            + ",".join(f"'{m}'" for m in METRICAS) + ")"
        )
        filas = _cache_json(
            f"ereporting_{cont.replace('.', '')}.json",
            lambda w=where: _arcgis_todo(EREPORTING, w, ",".join(CAMPOS_EREPORTING)),
        )
        log.info("e-Reporting %s: %s filas", cont, len(filas))
        for a in filas:
            sp = a.get("SamplingPoint") or ""
            partes = sp.split("_")
            codigo_nacional = partes[1] if len(partes) > 1 and partes[1].isdigit() else None
            yield {
                "objectid": a["OBJECTID"],
                "contaminante": a["AirPollutant"],
                "metrica": a["ReportingMetric"],
                "anio": int(a["YearOfStatistics"]),
                "valor": _num(a["AirPollutionLevel"]),
                "unidad": a["UnitOfAirpollutionLevel"],
                "cod_estacion": a["AirQualityEoICode"],
                "punto_muestreo": sp,
                "codigo_nacional": codigo_nacional,
                "estacion": a["StationName"],
                "tipo_estacion": a["TypeOfMeasurementStation"],
                "zona": a["AreaOfMeasurementStation"],
                "lat": _num(a["LatitudeOfMeasurementStation"]),
                "lon": _num(a["LongitudeOfMeasurementStation"]),
                "red": a["AirQualityNetworkName"],
                "cobertura_pct": _num(a["DataCoverage"]),
                "cobertura_tiempo_pct": _num(a["Timecoverage"]),
                "verificacion": a["DataVerification"],
                "provisional": str(a.get("Preliminary")) == "1",
                "tipo_objetivo": a["ObjectiveType"],
                "umbral": a["exceedanceThreshold"],
                "regimen": a["AssessmentRegimeId"],
                "zona_evaluacion": a["ZoneId"],
            }


@dlt.resource(name="aire_airbase", write_disposition="replace")
def aire_airbase():
    for servicio, capa, cont, metrica, base in CAPAS_AIRBASE:
        url = f"{ARCGIS}/Airbase/{servicio}/MapServer/{capa}/query"
        filas = _cache_json(
            f"airbase_{servicio}_{capa}.json",
            lambda u=url: _arcgis_todo(u, "country_iso_code='ES'"),
        )
        log.info("AirBase %s/%s: %s filas", servicio, capa, len(filas))
        for a in filas:
            local = a.get("station_local_code") or ""
            yield {
                "contaminante": cont,
                "metrica": metrica,
                "agregacion": base,
                "anio": int(a["statistics_year"]),
                "valor": _num(a["statistic_value"]),
                "cobertura_pct": _num(a["statistics_percentage_valid"]),
                "cod_estacion": a["station_european_code"],
                "codigo_nacional": local if local.isdigit() else None,
                "estacion": a["station_name"],
                "tipo_estacion": a["type_of_station"],
                "zona": a["station_type_of_area"],
                "lat": _num(a["station_latitude_deg"]),
                "lon": _num(a["station_longitude_deg"]),
                "ciudad": a["station_city"],
            }


def _aqviewer(fqn: str, filtro: dict, nombre: str) -> list[dict]:
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if not ruta.exists():
        cuerpo = {
            "Page": 0, "SortBy": None, "SortAscending": True,
            "RequestFilter": {k: {"FieldName": k, "Values": v} for k, v in filtro.items()},
        }
        r = _pedir("POST", f"{AQVIEWER}?fqn={fqn}&f=csv", json=cuerpo)
        with zipfile.ZipFile(io.BytesIO(r.content)) as z:
            ruta.write_bytes(z.read(z.namelist()[0]))
    texto = ruta.read_text(encoding="utf-8-sig")
    return list(csv.DictReader(io.StringIO(texto)))


FILTRO_EBD = {
    "ScenarioDescription": ["Baseline from WHO 2021 AQG"],
    "Category": ["Mortality"],
    "Outcome": ["All causes"],
    "HealthIndicator": ["Attributable deaths (AD)"],
    "Sex": ["Total"],
}


def _fila_ebd(f: dict) -> dict:
    return {
        "anio": int(f["Year"]),
        "contaminante": f["Air Pollutant"],
        "agregacion": f["Data Aggregation Id"],
        "edades": f["Description Of Age Group"],
        "poblacion": _num(f["Population"]),
        "poblacion_afectada": _num(f.get("Affected Population") or f.get("Affected  Population")),
        "conc_media": _num(f["Air Pollution Average [ug/m3]"]),
        "conc_ponderada": _num(f["Air Pollution Population Weighted Average [ug/m3]"]),
        "muertes": _num(f["Value"]),
        "muertes_min": _num(f["Value - lower CI"]),
        "muertes_max": _num(f["Value - upper CI"]),
        # por 100.000 personas de la población afectada (≥ 30 años en PM2.5 y NO2)
        "muertes_100k_afectados": _num(f["Value for 100k Of Affected Population"]),
    }


@dlt.resource(name="aire_salud_paises", write_disposition="replace")
def aire_salud_paises():
    filas = _aqviewer(
        "Airquality_Dissem.ebd.countries_and_nuts",
        {**FILTRO_EBD, "Detail": ["Country specific", "Totals"],
         "UrbanisationDegree": ["All Areas (incl.unclassified)"]},
        "ebd_paises.csv",
    )
    for f in filas:
        yield {"pais_eea": f["Country Or Territory"], "cod_eea": f["NUTS Code"], **_fila_ebd(f)}


@dlt.resource(name="aire_salud_nuts", write_disposition="replace")
def aire_salud_nuts():
    filas = _aqviewer(
        "Airquality_Dissem.ebd.countries_and_nuts",
        {**FILTRO_EBD, "Detail": ["NUTS3 specific"], "CountryOrTerritory": ["Spain"],
         "UrbanisationDegree": ["All Areas (incl.unclassified)"]},
        "ebd_nuts3_es.csv",
    )
    for f in filas:
        yield {"nuts": f["NUTS Code"], "nombre_nuts": f["NUTS Name"], **_fila_ebd(f)}


@dlt.resource(name="aire_salud_ciudades", write_disposition="replace", columns={"poblacion": {"data_type": "double"}})
def aire_salud_ciudades():
    filas = _aqviewer(
        "Airquality_Dissem.ebd.cities",
        {**FILTRO_EBD, "Detail": ["City specific"],
         "CitySpecification": ["ESTAT Urban Audit Cities (LAU)"]},
        "ebd_ciudades.csv",
    )
    for f in filas:
        yield {
            "pais_eea": f["Country Or Territory"],
            "cod_ciudad": f.get("City Code"),
            "ciudad_eea": f.get("City Or Territory"),
            # el CSV de ciudades no trae «Population», solo la población afectada
            **_fila_ebd({**f, "Population": f.get("Population")}),
        }


def _eurostat(consulta: str, nombre: str) -> dict:
    return _cache_json(nombre, lambda: _pedir("GET", EUROSTAT + consulta).json())


@dlt.resource(name="aire_emisiones_sectores", write_disposition="replace")
def aire_emisiones_sectores():
    for pol in EMISIONES_POLUCIONANTES:
        datos = _eurostat(f"env_air_emis?geo=ES&airpol={pol}&unit=T&lang=EN", f"emis_es_{pol}.json")
        etiquetas = datos["dimension"]["src_nfr"]["category"]["label"]
        for c, v in parse_json_stat_series(datos):
            yield {
                "anio": int(c["time"]),
                "contaminante": c["airpol"],
                "nfr": c["src_nfr"],
                "nfr_nombre": etiquetas.get(c["src_nfr"]),
                "toneladas": v,
            }


@dlt.resource(name="aire_emisiones_paises", write_disposition="replace")
def aire_emisiones_paises():
    pols = "&".join(f"airpol={p}" for p in EMISIONES_POLUCIONANTES)
    datos = _eurostat(f"env_air_emis?src_nfr=NFR_TOT_NAT_C&unit=T&{pols}&lang=EN", "emis_paises.json")
    for c, v in parse_json_stat_series(datos):
        yield {"anio": int(c["time"]), "geo": c["geo"], "contaminante": c["airpol"], "toneladas": v}


@dlt.source(name="aire")
def aire():
    return [
        aire_ereporting, aire_airbase, aire_salud_paises, aire_salud_nuts,
        aire_salud_ciudades, aire_emisiones_sectores, aire_emisiones_paises,
    ]
