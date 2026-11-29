"""Fuente dlt de residuos, reciclaje y agua (tema `residuos`).

1) Eurostat, API de diseminación JSON-stat 2.0 (todas las geografías; se filtra en dbt):
     https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/<dataset>
   - env_wasmun: residuos municipales generados y tratados por operación (vertedero,
     incineración, valorización energética, reciclaje de materiales, compostaje y
     digestión), kg por habitante y miles de toneladas, 1995-.
     Trampa: los porcentajes de destino se calculan sobre lo GENERADO (GEN), igual que
     el indicador oficial sdg_11_60; la suma de destinos no da exactamente 100 %
     (exportaciones, existencias, residuos de tratamiento contados dos veces).
   - cei_wm020: tasa de reciclado de envases por material con el método de cálculo de
     los objetivos de 2025 (RT_TGT2025), 2000-.
   - env_waspac: residuos de envases generados (GEN) en kg por habitante.
   - env_wasgen: residuos generados por actividad económica (NACE) y peligrosidad,
     bienal desde 2004. Se piden solo waste=TOTAL y unas pocas ramas.
   - Indicadores sueltos (un valor por país y año): env_ac_cur (tasa de uso circular de
     materiales), sdg_11_60 (tasa de reciclado de residuos municipales), sdg_06_60
     (índice de explotación hídrica WEI+, valor anual), env_ww_con (población conectada a
     depuradora con al menos tratamiento secundario), env_bio4 (superficie terrestre y
     marina protegida), sdg_14_40 (aguas de baño costeras e interiores de calidad
     excelente) y sdg_06_40 (nitratos en aguas subterráneas, mg/l).
     Trampa: env_bio4 solo tiene los años de los informes (2011-), sdg_06_40 tiene
     muchos huecos y pocos países.
   - env_wat_abs: captación de agua dulce por sector (agricultura, abastecimiento
     público, industria, refrigeración eléctrica), millones de m³ y m³ por habitante.
     España solo hasta 2020.

2) INE, Estadísticas sobre Recogida y Tratamiento de Residuos (tabla 67547, CSV de
   JAXI; el API Tempus no la lista por operación):
     https://www.ine.es/jaxi/files/tpx/es/csv_bdsc/67547.csv
   Toneladas de residuos municipales recogidos por tipo y comunidad, 2010-.
   Trampas: sin Ceuta ni Melilla; «Total nacional» es España; separador «;», miles con
   punto y decimales con coma; el INE calcula el kg por habitante con «TOTAL RESIDUOS
   (sin RCD ni otros)».

3) INE, Estadística sobre el Suministro y Saneamiento del Agua (CSV de JAXI, series
   2000-último año por comunidad; anual hasta 2020 y bienal después):
     https://www.ine.es/jaxi/files/tpx/es/csv_bdsc/<id>.csv
   53454 indicadores en litros por habitante y día (agua suministrada, registrada,
         de los hogares, pérdidas reales y aparentes) y % de pérdidas reales;
   53456 coste unitario del agua (€/m³, corrientes): suministro y saneamiento;
   53448 volumen registrado por usuario (miles de m³) e importes facturados (miles €);
   53447 agua suministrada a la red y no registrada (miles de m³);
   53445 captación por origen (superficial, subterránea, desalación; miles de m³).
   Trampas: Ceuta y Melilla van juntas; «..» es dato no disponible.

Licencias: Eurostat, reutilización libre con cita (Decisión 2011/833/UE, CC BY 4.0);
INE, reutilización libre con cita de la fuente.

Recursos (replace): residuos_eurostat_municipales, residuos_eurostat_envases_tasa,
residuos_eurostat_envases_generados, residuos_eurostat_generacion,
residuos_eurostat_indicadores, residuos_eurostat_agua_captacion, residuos_ine_recogida,
residuos_ine_agua.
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

CACHE = Path(__file__).resolve().parent.parent / "data" / "residuos_cache"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
INE_TPX = "https://www.ine.es/jaxi/files/tpx/es/csv_bdsc/{}.csv"

_sesion = requests.Session()
_sesion.headers.update(CABECERAS)


def _pedir(url: str) -> requests.Response:
    ultimo = None
    for intento in range(5):
        try:
            r = _sesion.get(url, timeout=300)
            r.raise_for_status()
            return r
        except requests.RequestException as e:  # noqa: PERF203
            ultimo = e
            log.warning("reintento %s %s: %s", intento + 1, url, e)
            time.sleep(5 * (intento + 1))
    raise ultimo


def _eurostat(consulta: str, nombre: str) -> dict:
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if ruta.exists():
        return json.loads(ruta.read_text(encoding="utf-8"))
    datos = _pedir(EUROSTAT + consulta + ("&" if "?" in consulta else "?") + "lang=EN").json()
    ruta.write_text(json.dumps(datos), encoding="utf-8")
    return datos


def _ine_csv(tabla: str) -> list[list[str]]:
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / f"ine_{tabla}.csv"
    if not ruta.exists():
        ruta.write_bytes(_pedir(INE_TPX.format(tabla)).content)
    texto = ruta.read_text(encoding="utf-8-sig")
    return list(csv.reader(io.StringIO(texto), delimiter=";"))


def _num_es(v: str):
    v = (v or "").strip()
    if v in ("", "..", ".", "-"):
        return None
    try:
        return float(v.replace(".", "").replace(",", "."))
    except ValueError:
        return None


def _f(v):
    return float(v) if v is not None else None


@dlt.resource(name="residuos_eurostat_municipales", write_disposition="replace")
def residuos_eurostat_municipales():
    datos = _eurostat("env_wasmun?unit=KG_HAB&unit=THS_T", "env_wasmun.json")
    for c, v in parse_json_stat_series(datos):
        yield {"anio": int(c["time"]), "geo": c["geo"], "operacion": c["wst_oper"], "unidad": c["unit"], "valor": _f(v)}


@dlt.resource(name="residuos_eurostat_envases_tasa", write_disposition="replace")
def residuos_eurostat_envases_tasa():
    datos = _eurostat("cei_wm020?unit=RT_TGT2025", "cei_wm020.json")
    for c, v in parse_json_stat_series(datos):
        yield {"anio": int(c["time"]), "geo": c["geo"], "material": c["waste"], "tasa_pct": _f(v)}


@dlt.resource(name="residuos_eurostat_envases_generados", write_disposition="replace")
def residuos_eurostat_envases_generados():
    materiales = ["W1501", "W150101", "W150102", "W150103", "W150104", "W150107"]
    consulta = "env_waspac?wst_oper=GEN&unit=KG_HAB" + "".join(f"&waste={m}" for m in materiales)
    for c, v in parse_json_stat_series(_eurostat(consulta, "env_waspac_gen.json")):
        yield {"anio": int(c["time"]), "geo": c["geo"], "material": c["waste"], "kg_hab": _f(v)}


@dlt.resource(name="residuos_eurostat_generacion", write_disposition="replace")
def residuos_eurostat_generacion():
    ramas = ["TOTAL_HH", "A", "B", "C", "D", "E", "F", "G-U_X_G4677", "EP_HH"]
    consulta = ("env_wasgen?waste=TOTAL&unit=KG_HAB&unit=T&hazard=HAZ_NHAZ&hazard=HAZ"
                + "".join(f"&nace_r2={r}" for r in ramas))
    for c, v in parse_json_stat_series(_eurostat(consulta, "env_wasgen.json")):
        yield {"anio": int(c["time"]), "geo": c["geo"], "rama": c["nace_r2"], "peligrosidad": c["hazard"],
               "unidad": c["unit"], "valor": _f(v)}


# (indicador, consulta, fichero de caché)
INDICADORES = [
    ("circularidad", "env_ac_cur?unit=PC", "env_ac_cur.json"),
    ("reciclaje_municipal", "sdg_11_60?unit=PC", "sdg_11_60.json"),
    ("wei", "sdg_06_60?unit=PC&statinfo=VAL_A", "sdg_06_60.json"),
    ("depuracion_secundaria", "env_ww_con?unit=PC&ww_tp=WWT_GE2", "env_ww_con_ge2.json"),
    ("depuracion_total", "env_ww_con?unit=PC&ww_tp=TOTAL", "env_ww_con_total.json"),
    ("protegida_terrestre", "env_bio4?unit=PC&areaprot=TPA", "env_bio4_tpa.json"),
    ("protegida_marina", "env_bio4?unit=PC&areaprot=MPA", "env_bio4_mpa.json"),
    ("banos_costa_excelente", "sdg_14_40?unit=PC&aquaenv=CST_EXC", "sdg_14_40_cst.json"),
    ("banos_interior_excelente", "sdg_14_40?unit=PC&aquaenv=INL_EXC", "sdg_14_40_inl.json"),
    ("nitratos_subterraneas", "sdg_06_40?unit=MG_L", "sdg_06_40.json"),
]


@dlt.resource(name="residuos_eurostat_indicadores", write_disposition="replace")
def residuos_eurostat_indicadores():
    for indicador, consulta, fichero in INDICADORES:
        for c, v in parse_json_stat_series(_eurostat(consulta, fichero)):
            yield {"anio": int(c["time"]), "geo": c["geo"], "indicador": indicador, "valor": _f(v)}


@dlt.resource(name="residuos_eurostat_agua_captacion", write_disposition="replace")
def residuos_eurostat_agua_captacion():
    sectores = ["ABST", "ABS_PWS", "ABS_AGR", "ABS_IND", "ABS_ELC_CL", "ABS_SER"]
    consulta = "env_wat_abs?wat_src=FRW&unit=MIO_M3&unit=M3_HAB" + "".join(f"&wat_proc={s}" for s in sectores)
    for c, v in parse_json_stat_series(_eurostat(consulta, "env_wat_abs.json")):
        yield {"anio": int(c["time"]), "geo": c["geo"], "sector": c["wat_proc"], "unidad": c["unit"], "valor": _f(v)}


@dlt.resource(name="residuos_ine_recogida", write_disposition="replace")
def residuos_ine_recogida():
    filas = _ine_csv("67547")
    for tipo, ccaa, periodo, total in filas[1:]:
        yield {"tipo": tipo.strip(), "ccaa_ine": ccaa.strip(), "anio": int(periodo), "toneladas": _num_es(total)}


TABLAS_AGUA = {
    "53454": "litros_hab_dia",
    "53456": "coste_unitario",
    "53448": "usuarios_importes",
    "53447": "red_perdidas",
    "53445": "captacion_origen",
}


@dlt.resource(name="residuos_ine_agua", write_disposition="replace")
def residuos_ine_agua():
    for tabla, grupo in TABLAS_AGUA.items():
        filas = _ine_csv(tabla)
        for ccaa, indicador, periodo, total in filas[1:]:
            yield {"tabla": tabla, "grupo": grupo, "ccaa_ine": ccaa.strip(), "indicador": indicador.strip(),
                   "anio": int(periodo), "valor": _num_es(total)}


@dlt.source(name="residuos")
def residuos():
    return [
        residuos_eurostat_municipales, residuos_eurostat_envases_tasa, residuos_eurostat_envases_generados,
        residuos_eurostat_generacion, residuos_eurostat_indicadores, residuos_eurostat_agua_captacion,
        residuos_ine_recogida, residuos_ine_agua,
    ]
