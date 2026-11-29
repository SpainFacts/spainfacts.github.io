"""Fuente dlt del tema «Jóvenes: la brecha entre generaciones» (página /sociedad/jovenes).

Reúne lo que separa a los jóvenes de los mayores con tablas de Eurostat (comparables
entre países de la UE) y del INE (series de España con más detalle).

1) Eurostat, API de difusión JSON-stat 2.0
     https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/<dataset>?<filtros>
   Licencia: reutilización libre citando la fuente (Decisión 2011/833/UE).
   Se filtra en la propia consulta para bajar solo lo que usa la página:
   - yth_demo_030   edad media estimada de salida del hogar familiar (2000-)
   - ilc_lvps08     % de 18-34 y 25-29 que vive con sus padres (EU-SILC, 2003-)
   - une_rt_a       tasa de paro anual por edad (no hay 25-29: el grupo joven ancho es 15-29)
   - lfsa_etpgan    % de asalariados con contrato temporal por edad (citizen=TOTAL).
                    Trampa: lfsa_etpga ya no se difunde (404); se usa la tabla por nacionalidad.
   - lfsa_eppgai    parcialidad involuntaria (% del empleo a tiempo parcial)
   - lfsa_eoqgan    sobrecualificación de titulados superiores por edad (citizen=TOTAL)
   - ilc_li02       tasa de riesgo de pobreza (umbral 60 % de la mediana) por edad
   - ilc_di03       renta neta equivalente mediana por edad, en euros
   - ilc_lvho07a    sobrecarga del coste de la vivienda (gasto > 40 % de la renta) por edad
   - gov_10a_exp    gasto de las AAPP (S13) por función COFOG, % del PIB y millones de euros
   - demo_pjangroup población a 1 de enero por grupos quinquenales (para el gasto por persona)
   - migr_emi1ctz / migr_imm1ctz / migr_pop1ctz  emigración, inmigración y población por grupo
                    de edad y nacionalidad (NAT = nacionales del país; TOTAL), solo España y países
                    de comparación. Trampa: la API devuelve «:» (sin valor) como ausencia de clave.
   Trampa general: los agregados de la UE cambian de código (EU27_2020, EU28...); solo se
   conserva EU27_2020. Los años con rotura de serie no se marcan en el JSON (están en los
   metadatos de cada tabla); la página lo advierte en las notas.

2) INE, API Tempus3 https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/<id>
   Licencia: reutilización libre citando al INE como fuente.
   - 28189  Encuesta anual de estructura salarial: ganancia media anual por trabajador por
            sexo y grupo de edad quinquenal, total nacional (2008-). Trampa: el INE devuelve
            con signo negativo las celdas de poca fiabilidad (muestra pequeña); se guardan en
            valor absoluto con la marca baja_fiabilidad en staging. La cuatrienal (2002, 2006...)
            solo está en Tempus para 2018 y 2022 (tablas 70676 y 36834); 2002 y 2006 no tienen
            tabla en la API y no se cargan.
   - 9994   ECV: hogares por régimen de tenencia de la vivienda y edad de la persona de
            referencia (2004-; propiedad con/sin hipoteca desde 2008).
   - 59585  Estadística continua de población: población residente por fecha (semestral),
            grupo de edad quinquenal y nacionalidad (española/extranjera), total nacional.
            No hay edad simple con nacionalidad: el grupo joven es 20-29 (18 y 19 años van
            dentro de 15-19, que incluye menores de edad).
   - 36643  Proyecciones de población 2024-2074 (INE): población residente a 1 de enero por
            edad simple (sin nacionalidad).

Recursos (replace):
  jovenes_eurostat   dataset x dimensiones x país x año (formato largo, columnas por dimensión)
  jovenes_ine        tabla x serie x periodo (formato Tempus: nombre de la serie, fecha, valor)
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
GEOS_MIGRA = ["ES", "PT", "IT", "FR", "DE", "EL", "IE"]
EDADES_QUINQ = [
    "TOTAL", "Y15-19", "Y20-24", "Y25-29", "Y30-34", "Y35-39", "Y40-44", "Y45-49",
    "Y50-54", "Y55-59", "Y60-64", "Y_GE65",
]

# dataset -> filtros (cada valor de una lista se repite como parámetro)
CONSULTAS = {
    "yth_demo_030": {"sex": ["T"]},
    "ilc_lvps08": {"sex": ["T"], "unit": ["PC"], "age": ["Y18-34", "Y25-29"]},
    "une_rt_a": {"sex": ["T"], "unit": ["PC_ACT"], "age": ["Y15-24", "Y15-29", "Y15-74", "Y25-54", "Y55-74"]},
    "lfsa_etpgan": {"sex": ["T"], "citizen": ["TOTAL"], "age": ["Y15-24", "Y15-29", "Y25-54", "Y55-64", "Y15-64"]},
    "lfsa_eppgai": {"sex": ["T"], "age": ["Y15-24", "Y15-29", "Y25-49", "Y50-64", "Y15-64"]},
    "lfsa_eoqgan": {"sex": ["T"], "citizen": ["TOTAL"], "age": ["Y25-34", "Y35-64", "Y20-64"]},
    "ilc_li02": {"sex": ["T"], "unit": ["PC"], "rskpovth": ["B_60"],
                 "age": ["TOTAL", "Y_LT18", "Y16-29", "Y18-24", "Y25-49", "Y50-64", "Y_GE65"]},
    "ilc_di03": {"sex": ["T"], "unit": ["EUR"], "statinfo": ["MED_EI"],
                 "age": ["TOTAL", "Y_LT18", "Y16-24", "Y18-24", "Y25-49", "Y50-64", "Y_GE65"]},
    "ilc_lvho07a": {"sex": ["T"], "rskpovth": ["TOTAL"], "age": ["TOTAL", "Y15-29", "Y25-29", "Y18-64", "Y_GE65"]},
    "gov_10a_exp": {"sector": ["S13"], "na_item": ["TE"], "unit": ["PC_GDP", "MIO_EUR"],
                    "cofog99": ["TOTAL", "GF09", "GF1002", "GF1003", "GF1004", "GF1006"]},
    "demo_pjangroup": {"sex": ["T"], "sinceTimePeriod": ["1995"],
                       "age": ["TOTAL", "Y_LT5", "Y5-9", "Y10-14", "Y15-19", "Y20-24", "Y25-29",
                               "Y65-69", "Y70-74", "Y_GE75"]},
    "migr_emi1ctz": {"sex": ["T"], "agedef": ["COMPLET"], "citizen": ["NAT", "TOTAL"],
                     "age": EDADES_QUINQ, "geo": GEOS_MIGRA},
    "migr_imm1ctz": {"sex": ["T"], "agedef": ["COMPLET"], "citizen": ["NAT", "TOTAL"],
                     "age": EDADES_QUINQ, "geo": GEOS_MIGRA},
    "migr_pop1ctz": {"sex": ["T"], "citizen": ["NAT", "TOTAL"], "age": EDADES_QUINQ, "geo": GEOS_MIGRA},
}

TABLAS_INE = {
    "28189": None,     # EAES, ganancia media anual por sexo y edad quinquenal
    "9994": None,      # ECV, tenencia de la vivienda por edad de la persona de referencia
    "59585": None,     # ECP, población por grupo de edad y nacionalidad
    "36643": None,     # Proyecciones de población 2024-2074, edad simple
}

_sesion = requests.Session()
CACHE = Path(__file__).resolve().parent.parent / "data" / "jovenes_cache"
# JOVENES_REFRESCAR=1 ignora la caché y vuelve a descargar todo
REFRESCAR = os.environ.get("JOVENES_REFRESCAR", "").strip() == "1"


def _cacheado(clave: str, descargar):
    """Guarda cada respuesta JSON en data/jovenes_cache/<clave>.json y la reutiliza."""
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


@dlt.source(name="jovenes")
def jovenes():
    @dlt.resource(name="jovenes_eurostat", write_disposition="replace")
    def jovenes_eurostat():
        for dataset, filtros in CONSULTAS.items():
            datos = _eurostat(dataset, filtros)
            n = 0
            for coords, valor in parse_json_stat_series(datos):
                if coords.get("geo") not in GEOS or valor is None:
                    continue
                fila = {"dataset": dataset, "anio": int(coords.pop("time")), "valor": float(valor)}
                coords.pop("freq", None)
                fila.update({k: v for k, v in coords.items()})
                n += 1
                yield fila
            log.info("Eurostat %s: %s filas", dataset, n)

    @dlt.resource(name="jovenes_ine", write_disposition="replace")
    def jovenes_ine():
        for tabla in TABLAS_INE:
            datos = _cacheado(f"ine_{tabla}", lambda: _get_json(f"{INE}{tabla}", {"nult": "100"}))
            for serie in datos:
                for punto in serie.get("Data", []):
                    yield {
                        "tabla": tabla,
                        "cod_serie": serie.get("COD"),
                        "serie": serie.get("Nombre"),
                        "fecha": punto.get("Fecha"),  # epoch en milisegundos
                        "anyo": punto.get("Anyo"),
                        "valor": punto.get("Valor"),
                        "secreto": punto.get("Secreto"),
                    }

    return jovenes_eurostat, jovenes_ine
