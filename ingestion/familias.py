"""Fuente dlt del tema «Familias: parejas, bodas, divorcios e hijos» (página /demografia/familias).

1) INE, API Tempus3 https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/<id>?nult=100
   Licencia: reutilización libre citando al INE como fuente (aviso legal del INE).
   Indicadores Demográficos Básicos (IDB, https://www.ine.es/jaxiT3/Tabla.htm?t=<id>):
   - 1456  tasa bruta de nupcialidad por comunidad (incluye Total Nacional), 1976-
   - 1493  tasa bruta de nupcialidad por provincia, 1976-
   - 1430  edad media al primer matrimonio por comunidad, sexo y nacionalidad, 1976-
   - 1429  indicador coyuntural de primo-nupcialidad por comunidad, sexo y nacionalidad, 1976-
           (primeros matrimonios por persona si se mantuvieran las tasas por edad del año)
   - 1457  indicador coyuntural de nupcialidad (todos los matrimonios, también segundas nupcias)
           por comunidad, sexo y nacionalidad, 1976-
   - 1444  % de nacidos de madre no casada por comunidad y nacionalidad de la madre, 1975-
   - 25204 tasa bruta de divorcios por comunidad, 2005-
   - 25212 tasa bruta de divorcios por provincia, 2005-
   - 25210 indicador coyuntural de divorcialidad por comunidad, sexo y nacionalidad, 2005-
           (número medio de divorcios por persona si se mantuvieran las tasas por edad del año)
   - 25211 edad media al divorcio por comunidad, sexo y nacionalidad, 2005-
   MNP, Estadística de Matrimonios:
   - 6529  matrimonios de distinto sexo por comunidad de residencia, 1975-
   - 9109 / 9110  matrimonios entre hombres / entre mujeres por comunidad, 2005-
   - 37643 matrimonios por comunidad, mes y forma de celebración (civil/religiosa), 2010-
           TRAMPA: el mes es una dimensión (Total, Enero...): solo vale la fila «Total».
   - 53667 matrimonios con al menos un cónyuge extranjero por comunidad, 2010-
   TRAMPA: la tabla 6541 («serie desde 1975») es mensual y con nult=100 solo llega a 2016;
   por eso la serie larga se arma con 6529 (distinto sexo) + 9109 + 9110 (mismo sexo).
   MNP, Estadística de Nacimientos:
   - 6511  nacimientos por comunidad de residencia de la madre, sexo y grupo de edad de la
           madre, 1975- (se usa para el % de nacimientos de madres de 40 y más años)
   Estadística de Nulidades, Separaciones y Divorcios (ENSD, desde 2005; dato de 2025):
   - 20171 nulidades, separaciones y divorcios por comunidad, 2005-
   - 21475 divorcios por tipo (contencioso / no contencioso) y comunidad, 2013-
   - 21477 divorcios por duración del matrimonio y comunidad, 2013-
   - 21478 divorcios por número de hijos (menores y mayores dependientes), 2013-
   - 21549 divorcios de distinto sexo según el cónyuge que ejerce la custodia, 2013-
   TRAMPA: la ENSD tiene las mismas tablas repetidas por tramos (2005-2012, desde 2013) y por
   ámbito (comunidad / provincia); se usan las de comunidad desde 2013, que traen el total.
   TRAMPA: los nombres de las regiones cambian entre tablas («Asturias, Principado de» y
   «Asturias (Principado de)»); se traducen a código INE en staging.

2) Eurostat, API JSON-stat 2.0
     https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/<dataset>
   Licencia: reutilización libre citando la fuente (Decisión 2011/833/UE).
   - demo_nind       indicadores de nupcialidad (tasa bruta GNUPRT, edad media al primer
                     matrimonio por sexo FAGEMAR1/MAGEMAR1, matrimonios MARRIAGE)
   - demo_ndivind    indicadores de divorcio (tasa bruta GDIVRT, divorcios por 100
                     matrimonios DIVMARPCT, divorcios DIV)
   - demo_find       indicadores de fecundidad (edad media al primer hijo AGEMOTH1,
                     % de nacidos fuera del matrimonio NMARPCT)
   - yth_demo_030    edad media estimada de salida del hogar de los padres (2000-)
   - ilc_lvph02      reparto de los hogares por tipo (EU-SILC, 2003-)
   - ilc_caindformal niños en educación o cuidado formal por edad y horas semanales
   TRAMPA: Eurostat no tiene divorcios de varios países (Italia hasta 1971, Malta hasta 2011)
   y la serie de divorcios de España empieza en 1981 (ley 30/1981).
"""

import json
import logging
import os
import time
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
INE = "https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}

UE27 = [
    "AT", "BE", "BG", "CY", "CZ", "DE", "DK", "EE", "EL", "ES", "FI", "FR", "HR", "HU",
    "IE", "IT", "LT", "LU", "LV", "MT", "NL", "PL", "PT", "RO", "SE", "SI", "SK",
]
GEOS = set(UE27) | {"EU27_2020"}

CONSULTAS = {
    "demo_nind": {"indic_de": ["GNUPRT", "FAGEMAR1", "MAGEMAR1", "MARRIAGE"]},
    "demo_ndivind": {"indic_de": ["GDIVRT", "DIVMARPCT", "DIV"]},
    "demo_find": {"indic_de": ["AGEMOTH1", "NMARPCT"]},
    "yth_demo_030": {"sex": ["T", "M", "F"]},
    "ilc_lvph02": {"unit": ["PC"]},
    "ilc_caindformal": {"unit": ["PC"]},
}

TABLAS_INE = [
    "1456", "1493", "1430", "1429", "1457", "1444", "25204", "25212", "25210", "25211",
    "6529", "9109", "9110", "37643", "53667", "6511",
    "20171", "21475", "21477", "21478", "21549",
]

_sesion = requests.Session()
CACHE = Path(__file__).resolve().parent.parent / "data" / "familias_cache"
# FAMILIAS_REFRESCAR=1 ignora la caché y vuelve a descargar todo
REFRESCAR = os.environ.get("FAMILIAS_REFRESCAR", "").strip() == "1"


def _cacheado(clave: str, descargar):
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / f"{clave}.json"
    if ruta.exists() and not REFRESCAR:
        return json.loads(ruta.read_text(encoding="utf-8"))
    datos = descargar()
    ruta.write_text(json.dumps(datos), encoding="utf-8")
    return datos


def _get_json(url: str, params=None, intentos: int = 4):
    for i in range(intentos):
        try:
            r = _sesion.get(url, params=params, headers=CABECERAS, timeout=300)
            r.raise_for_status()
            return r.json()
        except (requests.RequestException, ValueError) as e:
            if i == intentos - 1:
                raise
            log.warning("Reintento %s (%s): %s", i + 1, url, e)
            time.sleep(5 * (i + 1))


def _eurostat(dataset: str, filtros: dict) -> dict:
    params = [("format", "JSON"), ("lang", "EN")]
    for k, vals in filtros.items():
        for v in vals:
            params.append((k, v))
    return _cacheado(f"eurostat_{dataset}", lambda: _get_json(EUROSTAT + dataset, params))


@dlt.source(name="familias")
def familias():
    @dlt.resource(name="familias_eurostat", write_disposition="replace")
    def familias_eurostat():
        for dataset, filtros in CONSULTAS.items():
            datos = _eurostat(dataset, filtros)
            n = 0
            for coords, valor in parse_json_stat_series(datos):
                if coords.get("geo") not in GEOS or valor is None:
                    continue
                fila = {
                    "dataset": dataset,
                    "anio": int(coords.pop("time")),
                    "valor": float(valor),
                    "geo": coords.pop("geo"),
                }
                coords.pop("freq", None)
                # dimensiones variables en una sola columna clave=valor|clave=valor
                fila["dims"] = "|".join(f"{k}={v}" for k, v in sorted(coords.items()))
                n += 1
                yield fila
            log.info("Eurostat %s: %s filas", dataset, n)

    @dlt.resource(name="familias_ine", write_disposition="replace")
    def familias_ine():
        for tabla in TABLAS_INE:
            datos = _cacheado(f"ine_{tabla}", lambda: _get_json(f"{INE}{tabla}", {"nult": "100"}))
            for serie in datos:
                for punto in serie.get("Data", []):
                    if punto.get("Valor") is None:
                        continue
                    yield {
                        "tabla": tabla,
                        "cod_serie": serie.get("COD"),
                        "serie": serie.get("Nombre"),
                        "anyo": punto.get("Anyo"),
                        "valor": punto.get("Valor"),
                    }

    return familias_eurostat, familias_ine
