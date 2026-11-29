"""Fuente dlt del coste de la vida y el poder adquisitivo (página /economia/coste-de-la-vida).

INE, API Tempus3 (https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/<id>), licencia
de reutilización del INE (cita de la fuente):

  76128  IPC base 2025, índices nacionales de subclases ECOICOP v2. 197 subclases
         (aceite, huevos, pan, electricidad, alquiler...). Trampa: cada subclase empieza
         en un año distinto (2002, 2007, 2017, 2019, 2020, 2022 o 2026); las nuevas de la
         base 2025 solo tienen datos desde enero de 2026. Solo se guardan las series
         «Índice» y «Variación anual» (se descartan la mensual y la acumulada del año).
  76159  IPC: ponderaciones de subclases (por mil). Solo publica el año en curso.
  76126  IPC: índices nacionales de subgrupos ECOICOP v2 (3 dígitos, la misma
         clasificación COICOP 2018 que la EPF). Se usan para la inflación por nivel
         de ingresos. Solo «Índice».
  73828  Encuesta de Presupuestos Familiares (EPF) base 2016, COICOP 2018: gasto medio
         por hogar y por persona y distribución por grupos y por quintiles de gasto,
         2016-2025. Trampa: el gasto de la EPF incluye el alquiler imputado de las
         viviendas en propiedad (unos 22 % del gasto), que el IPC no incluye.
  73991  EPF: gasto medio por hogar y por persona y distribución por grupos según
         comunidad autónoma, 2016-2025. Solo «Dato base».
  73823  EPF: distribución porcentual del gasto por subgrupos (3 dígitos) según el
         nivel de ingresos mensuales netos regulares del hogar, 2016-2025. Es la única
         tabla por tramos de renta con subgrupos, lo que permite quitar el alquiler
         imputado y casar cada subgrupo con su índice del IPC.
  73844  EPF: cantidades medias consumidas y valor unitario (precio medio pagado, en
         euros por kilo, litro, unidad o kWh) de alimentos, bebidas, tabaco y energía,
         2016-2025. Trampa: los huevos van por unidad, no por docena.
  10627  EPF base 2006: gasto medio por hogar y por persona, 2006-2015 (solo el total
         nacional; no se empalma con la base 2016, que mide el gasto de otra forma).
  6040   Encuesta Trimestral de Coste Laboral (ETCL): coste salarial (bruto) por hora
         efectiva, trimestral desde 2008.

Eurostat (API de difusión, JSON-stat; licencia CC BY 4.0):

  prc_ppp_ind  índices de nivel de precios (PLI, UE-27 = 100) por grupo de producto,
               anual desde 1995, todos los países. Se guardan las categorías de
               consumo de los hogares (A01...) y las agregadas de bienes y servicios.
  earn_nt_net  ganancia neta anual en PPS (estándar de poder adquisitivo) de un
               soltero sin hijos que gana el 50, 67, 100 o 167 % del salario medio,
               desde 2000.

Recursos (replace):
  costevida_ipc_subclases        mes x subclase x tipo (indice / var_anual)
  costevida_ipc_ponderaciones    año x subclase (por mil)
  costevida_ipc_subgrupos        mes x subgrupo, índice
  costevida_epf_quintiles        año x quintil x grupo x medida
  costevida_epf_ccaa             año x comunidad x grupo x medida
  costevida_epf_ingresos         año x tramo de ingresos x subgrupo, % del gasto
  costevida_epf_precios          año x producto x medida (cantidad, valor unitario)
  costevida_epf_serie2006        año x medida (base 2006, total nacional)
  costevida_etcl_salario_hora    trimestre x jornada x sector x concepto
  costevida_eurostat_pli         año x país x categoría
  costevida_eurostat_salario_neto  año x país x caso
"""

import datetime as dt
import json
import logging
import time
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

CACHE = Path(__file__).resolve().parent.parent / "data" / "costevida_cache"
INE = "https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
CADUCIDAD_HORAS = 20

_sesion = requests.Session()


def _descargar_json(url: str, fichero: str):
    """Descarga con caché en data/costevida_cache (válida CADUCIDAD_HORAS) y reintentos."""
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / fichero
    if ruta.exists() and time.time() - ruta.stat().st_mtime < CADUCIDAD_HORAS * 3600:
        return json.loads(ruta.read_text(encoding="utf-8"))
    ultimo = None
    for intento in range(4):
        try:
            r = _sesion.get(url, headers=CABECERAS, timeout=300)
            r.raise_for_status()
            datos = r.json()
            ruta.write_text(json.dumps(datos, ensure_ascii=False), encoding="utf-8")
            return datos
        except Exception as e:  # noqa: BLE001 - reintento genérico de red
            ultimo = e
            log.warning("costevida: fallo al descargar %s (intento %s): %s", url, intento + 1, e)
            time.sleep(5 * (intento + 1))
    raise RuntimeError(f"No se pudo descargar {url}: {ultimo}")


def _fecha_ine(ms) -> dt.date | None:
    # El INE da la fecha en milisegundos UTC de la medianoche de Madrid (p. ej. el
    # 1 de octubre llega como 30 de septiembre a las 22:00 UTC): se suman 12 horas.
    if ms is None:
        return None
    return (dt.datetime(1970, 1, 1) + dt.timedelta(milliseconds=ms) + dt.timedelta(hours=12)).date()


def _filas_ine(tabla: str, filtro=None):
    datos = _descargar_json(f"{INE}{tabla}", f"ine_{tabla}.json")
    for serie in datos:
        nombre = (serie.get("Nombre") or "").strip()
        if filtro and not filtro(nombre):
            continue
        for p in serie.get("Data", []):
            if p.get("Valor") is None:
                continue
            yield {
                "cod_serie": serie.get("COD"),
                "serie": nombre,
                "fecha": _fecha_ine(p.get("Fecha")),
                "anio": p.get("Anyo"),
                "periodo": p.get("FK_Periodo"),
                "valor": p.get("Valor"),
            }


# Categorías de prc_ppp_ind que se guardan (consumo de los hogares y agregados).
PLI_CATEGORIAS = [
    "A01", "A0101", "A010101", "A01010101", "A01010102", "A01010103", "A01010104",
    "A01010105", "A01010106", "A010102", "A0102", "A010201", "A010202", "A0103",
    "A0104", "A010405", "A0105", "A0106", "A0107", "A010701", "A010703", "A0108",
    "A0109", "A0110", "A0111", "A0112", "P01", "P02",
]


@dlt.source(name="costevida")
def costevida():
    @dlt.resource(name="costevida_ipc_subclases", write_disposition="replace")
    def ipc_subclases():
        yield from _filas_ine(
            "76128", lambda n: n.endswith("Índice.") or n.endswith("Variación anual.")
        )

    @dlt.resource(name="costevida_ipc_ponderaciones", write_disposition="replace")
    def ipc_ponderaciones():
        yield from _filas_ine("76159")

    @dlt.resource(name="costevida_ipc_subgrupos", write_disposition="replace")
    def ipc_subgrupos():
        yield from _filas_ine("76126", lambda n: n.endswith("Índice."))

    @dlt.resource(name="costevida_epf_quintiles", write_disposition="replace")
    def epf_quintiles():
        yield from _filas_ine("73828", lambda n: "Dato base" in n)

    @dlt.resource(name="costevida_epf_ccaa", write_disposition="replace")
    def epf_ccaa():
        yield from _filas_ine(
            "73991",
            lambda n: "Dato base" in n and "unidad de consumo" not in n,
        )

    @dlt.resource(name="costevida_epf_ingresos", write_disposition="replace")
    def epf_ingresos():
        yield from _filas_ine("73823")

    @dlt.resource(name="costevida_epf_precios", write_disposition="replace")
    def epf_precios():
        yield from _filas_ine(
            "73844",
            lambda n: "Dato base" in n and ("Valor unitario" in n or "por persona" in n),
        )

    @dlt.resource(name="costevida_epf_serie2006", write_disposition="replace")
    def epf_serie2006():
        yield from _filas_ine(
            "10627",
            lambda n: n.startswith("Base 2006. Anual. Total Nacional. Total.")
            and "Dato base" in n
            and ("por hogar" in n or "por persona" in n),
        )

    @dlt.resource(name="costevida_etcl_salario_hora", write_disposition="replace")
    def etcl_salario_hora():
        yield from _filas_ine("6040")

    @dlt.resource(name="costevida_eurostat_pli", write_disposition="replace")
    def eurostat_pli():
        url = EUROSTAT + "prc_ppp_ind?na_item=PLI_EU27_2020&format=JSON&lang=EN"
        datos = _descargar_json(url, "eurostat_prc_ppp_ind.json")
        etiquetas = datos["dimension"]["ppp_cat"]["category"]["label"]
        for c, v in parse_json_stat_series(datos):
            if c["ppp_cat"] not in PLI_CATEGORIAS or v is None:
                continue
            yield {
                "geo": c["geo"],
                "anio": int(c["time"]),
                "ppp_cat": c["ppp_cat"],
                "categoria_en": etiquetas.get(c["ppp_cat"]),
                "pli": float(v),
            }

    @dlt.resource(name="costevida_eurostat_salario_neto", write_disposition="replace")
    def eurostat_salario_neto():
        url = EUROSTAT + "earn_nt_net?currency=PPS&estruct=NET&format=JSON&lang=EN"
        datos = _descargar_json(url, "eurostat_earn_nt_net.json")
        for c, v in parse_json_stat_series(datos):
            if v is None or not c["ecase"].startswith("P1_NCH_"):
                continue
            yield {
                "geo": c["geo"],
                "anio": int(c["time"]),
                "ecase": c["ecase"],
                "neto_pps": float(v),
            }

    return (
        ipc_subclases, ipc_ponderaciones, ipc_subgrupos, epf_quintiles, epf_ccaa,
        epf_ingresos, epf_precios, epf_serie2006, etcl_salario_hora, eurostat_pli,
        eurostat_salario_neto,
    )
