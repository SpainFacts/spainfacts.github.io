"""Fuente dlt del balance del sector público (administraciones públicas, S13), España y UE.

Todo sale de la API de diseminación de Eurostat (JSON-stat 2.0, licencia CC BY 4.0):
  https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/<tabla>?...

1) nasa_10_f_bs  Balance financiero anual por sector institucional (cuentas financieras;
   para España las compila el Banco de España). Sector S13, saldos consolidados (co_nco=CO),
   activos (finpos=ASS) y pasivos (LIAB) por instrumento, millones de euros, todos los países.
   Trampas: los pasivos de las AAPP en este balance van a valor de mercado e incluyen
   instrumentos que no son deuda PDE (otras cuentas pendientes de pago F8, que incluye la
   deuda comercial F81); por eso el total de pasivos no coincide con la deuda PDE (que va a
   valor nominal). BF90 (patrimonio financiero neto) = activos - pasivos y solo viene en LIAB.
   Algunos países no publican la serie consolidada antes de 1999.
2) nama_10_nfa_bs  Stock de capital neto por sector y tipo de activo (activos no financieros).
   Sector S13, CP_MEUR. Para España solo hay detalle por tipo de activo desde 2012 (la
   vivienda N111N desde 1995) y NO hay terrenos (N211N) para las AAPP. Varios países no
   publican el sector S13.
3) gov_10a_main  Cuenta de las AAPP: ingresos (TR), gastos (TE), saldo (B9), ahorro bruto
   (B8G), formación bruta de capital fijo (P51G), consumo de capital fijo (P51C),
   remuneración de asalariados (D1PAY), consumos intermedios (P2), prestaciones sociales en
   efectivo (D62PAY), intereses (D41PAY), transferencias de capital pagadas (D9PAY).
   MIO_EUR y PC_GDP, todos los países.
4) Pasivos contingentes y otros pasivos fuera de la deuda (suplemento de Eurostat sobre
   pasivos contingentes, desde 2010):
     gov_cl_guar  garantías concedidas (FGT total, FGO_T puntuales, FGO_PC a empresas
                  públicas, FGST estandarizadas);
     gov_cl_liab  pasivos de entidades controladas por las AAPP clasificadas fuera de ellas
                  (empresas públicas: TLGCE total, LIFA financieras, LIOA resto, LIOALM
                  deficitarias); co_nco CO/NCO;
     gov_cl_ppp   valor de capital ajustado de las colaboraciones público-privadas fuera
                  de balance (OFF_PPP);
     gov_cl_npl   préstamos dudosos concedidos por las AAPP (F4M2).
   Unidades MIO_NAC (moneda nacional: euros en la zona euro) y PC_GDP. Trampa: los
   importes de países fuera del euro no son euros; para comparar se usa el % del PIB.
5) nasa_10_pens1  Tabla complementaria 29 de pensiones (derechos de pensión devengados
   hasta la fecha). F63_LE = derechos al cierre. Esquemas: S13PS Seguridad Social (fuera de
   las cuentas centrales), S13PBX/S13PBI empleados públicos de prestación definida, S13PU
   total sin fondos, S1P total. Solo años 2012/2015/2018/2021 (trienal). No es deuda: son
   compromisos de pago ya devengados con las reglas vigentes, que la ley puede cambiar.
6) nama_10_gdp  PIB a precios corrientes (B1GQ, CP_MEUR) de todos los países, para
   calcular % del PIB de los activos no financieros.

Recursos (replace):
  balance_eurostat_financiero   año x país x lado x instrumento (MIO_EUR)
  balance_eurostat_capital      año x país x activo (CP_MEUR)
  balance_eurostat_cuenta       año x país x partida x unidad
  balance_eurostat_contingentes año x país x tabla x partida x subsector x consolidación x unidad
  balance_eurostat_pensiones    año x país x esquema x unidad
  balance_eurostat_pib          año x país (CP_MEUR)

El Fondo de Reserva de la Seguridad Social no tiene serie descargable: va en el seed
transform/seeds/balance_fondo_reserva.csv (informe anual a las Cortes Generales).
"""

import hashlib
import json
import logging
import os
import time

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
CACHE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "data", "balance_cache")
CACHE_HORAS = 20

INSTRUMENTOS_FIN = ["BF90", "F", "F2", "F3", "F4", "F5", "F51", "F511", "F512", "F519", "F52",
                    "F6", "F7", "F8", "F81", "F89"]
ACTIVOS_CAPITAL = ["N11N", "N111N", "N112N", "N1121N", "N1122N", "N11MN", "N117N", "N115N",
                   "N12N", "N1ON", "N211N"]
PARTIDAS_CUENTA = ["TR", "TE", "B9", "B8G", "P51G", "P51C", "D1PAY", "P2", "D62PAY", "D632PAY",
                   "D41PAY", "D9PAY", "D3PAY", "D7PAY"]


def _eurostat(tabla: str, params: list[tuple[str, str]]) -> dict:
    """Descarga una consulta de Eurostat con caché en disco (20 horas) y reintentos."""
    os.makedirs(CACHE, exist_ok=True)
    consulta = tabla + "?" + "&".join(f"{k}={v}" for k, v in params) + "&format=JSON&lang=EN"
    nombre = tabla + "_" + hashlib.md5(consulta.encode()).hexdigest()[:10] + ".json"
    ruta = os.path.join(CACHE, nombre)
    if os.path.exists(ruta) and time.time() - os.path.getmtime(ruta) < CACHE_HORAS * 3600:
        with open(ruta, encoding="utf-8") as f:
            return json.load(f)
    ultimo = None
    for intento in range(4):
        try:
            r = requests.get(EUROSTAT + consulta, headers=CABECERAS, timeout=300)
            r.raise_for_status()
            datos = r.json()
            with open(ruta, "w", encoding="utf-8") as f:
                json.dump(datos, f)
            return datos
        except (requests.RequestException, ValueError) as e:  # noqa: PERF203
            ultimo = e
            log.warning("Eurostat %s intento %s: %s", tabla, intento + 1, e)
            time.sleep(5 * (intento + 1))
    raise RuntimeError(f"No se pudo descargar {tabla}: {ultimo}")


def _num(v):
    return float(v) if v is not None else None


@dlt.source(name="balance")
def balance():
    @dlt.resource(name="balance_eurostat_financiero", write_disposition="replace")
    def financiero():
        params = [("freq", "A"), ("unit", "MIO_EUR"), ("sector", "S13"), ("co_nco", "CO")]
        params += [("na_item", x) for x in INSTRUMENTOS_FIN]
        for c, v in parse_json_stat_series(_eurostat("nasa_10_f_bs", params)):
            yield {"anio": int(c["time"]), "geo": c["geo"], "lado": c["finpos"],
                   "instrumento": c["na_item"], "valor_meur": _num(v)}

    @dlt.resource(name="balance_eurostat_capital", write_disposition="replace")
    def capital():
        params = [("freq", "A"), ("unit", "CP_MEUR"), ("sector", "S13")]
        params += [("asset10", x) for x in ACTIVOS_CAPITAL]
        for c, v in parse_json_stat_series(_eurostat("nama_10_nfa_bs", params)):
            yield {"anio": int(c["time"]), "geo": c["geo"], "activo": c["asset10"], "valor_meur": _num(v)}

    @dlt.resource(name="balance_eurostat_cuenta", write_disposition="replace")
    def cuenta():
        params = [("freq", "A"), ("sector", "S13"), ("unit", "MIO_EUR"), ("unit", "PC_GDP")]
        params += [("na_item", x) for x in PARTIDAS_CUENTA]
        for c, v in parse_json_stat_series(_eurostat("gov_10a_main", params)):
            yield {"anio": int(c["time"]), "geo": c["geo"], "partida": c["na_item"],
                   "unidad": c["unit"], "valor": _num(v)}

    @dlt.resource(name="balance_eurostat_contingentes", write_disposition="replace")
    def contingentes():
        for tabla in ["gov_cl_guar", "gov_cl_liab", "gov_cl_ppp", "gov_cl_npl"]:
            for c, v in parse_json_stat_series(_eurostat(tabla, [("freq", "A")])):
                yield {"anio": int(c["time"]), "geo": c["geo"], "tabla": tabla, "partida": c["na_item"],
                       "sector": c["sector"], "consolidacion": c.get("co_nco", "NA"),
                       "unidad": c["unit"], "valor": _num(v)}

    @dlt.resource(name="balance_eurostat_pensiones", write_disposition="replace")
    def pensiones():
        params = [("freq", "A"), ("na_item", "F63_LE"), ("unit", "MIO_EUR"), ("unit", "PC_GDP")]
        for c, v in parse_json_stat_series(_eurostat("nasa_10_pens1", params)):
            yield {"anio": int(c["time"]), "geo": c["geo"], "esquema": c["penscheme"],
                   "unidad": c["unit"], "valor": _num(v)}

    @dlt.resource(name="balance_eurostat_pib", write_disposition="replace")
    def pib():
        params = [("freq", "A"), ("na_item", "B1GQ"), ("unit", "CP_MEUR")]
        for c, v in parse_json_stat_series(_eurostat("nama_10_gdp", params)):
            yield {"anio": int(c["time"]), "geo": c["geo"], "pib_meur": _num(v)}

    return [financiero, capital, cuenta, contingentes, pensiones, pib]
