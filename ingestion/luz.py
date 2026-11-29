"""Fuente dlt del precio de la electricidad (página /energia-clima/precio-de-la-luz).

Fuentes y trampas:

OMIE (Operador del Mercado Ibérico de Energía, www.omie.es; uso libre citando la
fuente). Resultados del mercado diario:
  - Interanual: INTERANUAL_INT_MD_MIN_MAX_9_01_01_1998_31_12_2222.XLS (precio medio
    aritmético, máximo y mínimo de España y Portugal por año). Pese al nombre, solo
    trae datos desde 2007.
  - Anual: AGNO_<año>/ANUAL/XLV/ANU_INT_MD_MIN_MAX_9_01_01_<año>_31_12_<año>.XLS
    (precio medio aritmético por mes y energía casada). Existe desde 2007; antes
    responde una página HTML con código 200 (se comprueba la firma del XLS).
  - Los ficheros horarios `marginalpdbc` solo se publican desde 2018, así que los
    precios horarios salen de ESIOS (abajo), que empiezan en abril de 2014.
  - Los XLS de OMIE son BIFF antiguos con un aviso «OLE2 inconsistency» de xlrd que
    no afecta a los datos; los meses vienen abreviados en castellano. Los ficheros
    anuales de 2007-2009 van en cent/kWh (se multiplican por 10) y desde 2021 cambian
    las columnas (máximo y mínimo delante de la media): se leen por la cabecera.
    2007 empieza en julio (arranque del MIBEL): su media anual es solo de jul.-dic.

REE, API ESIOS (api.esios.ree.es; requiere ESIOS_TOKEN; licencia de reutilización de
REE con cita). Trampa: el cortafuegos responde 403 si el GET lleva Content-Type.
  - 600  precio del mercado diario (spot), filtrado a España (geo 3). Horario hasta el
         30/09/2025 y cuartohorario desde el 1/10/2025 (mercado de 15 minutos): se
         guarda la media horaria. Sin datos antes del 1/4/2014.
  - 1013 término de energía del PVPC 2.0A «peaje por defecto» (abr. 2014 - may. 2021).
  - 1001 término de energía del PVPC 2.0TD, península (geo 8741), desde jun. 2021.
         Incluye energía, peajes y cargos del término de energía; NO el término de
         potencia, el alquiler del contador ni los impuestos.
  - 10403 componente del mecanismo de ajuste del RDL 10/2022 («excepción ibérica»)
         en el precio medio de la demanda, península (jun. 2022 - dic. 2023).
  - 1391 precio de los derechos de emisión de CO2 que usa REE para el despacho de los
         sistemas no peninsulares (€/t, mensual). Es el precio de mercado del EUA.
  Se descarga por trimestres (las respuestas anuales cuartohorarias fallan a veces).

MIBGAS (www.mibgas.es; la información pública y gratuita puede usarse libremente
respetando su contenido): MIBGAS_Data_<año>.xlsx con hoja «Indices» (índice MIBGAS
diario de España, €/MWh, desde 2016) y hoja «PGN_RD_10_2022» (precio del gas natural
para el mecanismo de ajuste, 2022-2023). Ojo: la ruta es
/es/file-access/MIBGAS_Data_<año>.xlsx?path=AGNO_<año>/XLS.

Ember, «European wholesale electricity price data» (CC BY 4.0), CSV mensual por país
desde 2015. Es una recopilación de los precios del mercado diario de la plataforma de
transparencia de ENTSO-E (la fuente oficial, que pide clave de API).

Eurostat (API de difusión JSON-stat; CC BY 4.0):
  - nrg_pc_204  precio de la electricidad para hogares, banda DC (2.500-4.999 kWh/año),
                semestral desde 2007; sin impuestos, sin IVA y con todo; EUR y PPS.
  - nrg_pc_205  ídem para no hogares, banda ID (2.000-19.999 MWh/año, industria media).
  - nrg_pc_204_c componentes del precio de los hogares (energía y suministro, redes,
                impuestos...), anual desde 2017, banda DC, EUR.
  - ilc_mdes01  % de población que no puede mantener la vivienda a una temperatura
                adecuada; ilc_mdes07: con retrasos en facturas de suministros. Total y
                por debajo del umbral de riesgo de pobreza (B_60).

Recursos (todos replace):
  luz_omie_anual           año: precio medio, máximo y mínimo (España y Portugal)
  luz_omie_mensual         mes: precio medio aritmético España/Portugal y energía casada
  luz_esios_horario        indicador x hora (UTC y local): €/MWh
  luz_esios_co2            mes: precio del CO2 (€/t)
  luz_mibgas_diario        día: índice MIBGAS España (€/MWh)
  luz_mibgas_pgn           día: precio del gas para el tope ibérico (€/MWh)
  luz_ember_mensual        país (ISO3) x mes: precio mayorista (€/MWh)
  luz_eurostat_precios     dataset (204/205) x país x semestre x impuestos x moneda
  luz_eurostat_componentes país x año x componente x moneda
  luz_eurostat_pobreza     indicador x país x año x umbral (%)
"""

import csv
import datetime as dt
import io
import json
import logging
import os
import time
from pathlib import Path
from zoneinfo import ZoneInfo

import dlt
import openpyxl
import requests
import xlrd

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

CACHE = Path(__file__).resolve().parent.parent / "data" / "luz_cache"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
CADUCIDAD_HORAS = 20
MADRID = ZoneInfo("Europe/Madrid")

OMIE = "https://www.omie.es/sites/default/files/dados/"
OMIE_INTERANUAL = OMIE + "AGNO_2222/INTERANUAL/XLV/INTERANUAL_INT_MD_MIN_MAX_9_01_01_1998_31_12_2222.XLS"
OMIE_ANUAL = OMIE + "AGNO_{a}/ANUAL/XLV/ANU_INT_MD_MIN_MAX_9_01_01_{a}_31_12_{a}.XLS"
OMIE_PRIMER_ANIO = 2007
MESES = {"ene": 1, "feb": 2, "mar": 3, "abr": 4, "may": 5, "jun": 6,
         "jul": 7, "ago": 8, "sep": 9, "oct": 10, "nov": 11, "dic": 12}

ESIOS = "https://api.esios.ree.es/indicators/{id}"
# indicador -> (concepto, geo_id o None, primera fecha, última fecha o None)
ESIOS_HORARIOS = {
    600: ("spot", 3, dt.date(2014, 4, 1), None),
    1013: ("pvpc_20a", 3, dt.date(2014, 4, 1), dt.date(2021, 5, 31)),
    1001: ("pvpc_20td", 8741, dt.date(2021, 6, 1), None),
    10403: ("ajuste_rdl_10_2022", 8741, dt.date(2022, 6, 1), dt.date(2023, 12, 31)),
}
ESIOS_CO2 = 1391

MIBGAS = "https://www.mibgas.es/es/file-access/MIBGAS_Data_{a}.xlsx?path=AGNO_{a}/XLS"
MIBGAS_PRIMER_ANIO = 2016

EMBER = "https://files.ember-energy.org/public-downloads/price/outputs/european_wholesale_electricity_price_data_monthly.csv"

EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"

_sesion = requests.Session()


def _hoy() -> dt.date:
    return dt.datetime.now(MADRID).date()


def _descargar(url: str, ruta: Path, fija: bool = False, cabeceras: dict | None = None,
               params: dict | None = None) -> bytes | None:
    """GET con caché en data/luz_cache. `fija`: el fichero no cambia (periodo cerrado).

    Devuelve None si el servidor responde 404 (o una página HTML en lugar del fichero).
    """
    ruta.parent.mkdir(parents=True, exist_ok=True)
    if ruta.exists() and (fija or time.time() - ruta.stat().st_mtime < CADUCIDAD_HORAS * 3600):
        return ruta.read_bytes()
    ultimo = None
    for intento in range(5):
        try:
            r = _sesion.get(url, headers=cabeceras or CABECERAS, params=params, timeout=300)
            if r.status_code == 404:
                return None
            if r.status_code in (429,) or r.status_code >= 500:
                raise RuntimeError(f"HTTP {r.status_code}")
            r.raise_for_status()
            ruta.write_bytes(r.content)
            return r.content
        except Exception as e:  # noqa: BLE001 - reintento genérico de red
            ultimo = e
            log.warning("luz: fallo al descargar %s (intento %s): %s", url, intento + 1, e)
            time.sleep(3 * (intento + 1))
    raise RuntimeError(f"No se pudo descargar {url}: {ultimo}")


def _es_xls(contenido: bytes | None) -> bool:
    return bool(contenido) and contenido[:8] == b"\xd0\xcf\x11\xe0\xa1\xb1\x1a\xe1"


def _num(x):
    if x is None or x == "":
        return None
    try:
        return float(x)
    except (TypeError, ValueError):
        return None


# ----------------------------------------------------------------------------- OMIE

def _omie_hoja(contenido: bytes):
    libro = xlrd.open_workbook(file_contents=contenido, logfile=io.StringIO())
    return libro.sheet_by_index(0)


@dlt.resource(name="luz_omie_anual", write_disposition="replace")
def luz_omie_anual():
    contenido = _descargar(OMIE_INTERANUAL, CACHE / "omie" / "interanual.xls")
    if not _es_xls(contenido):
        raise RuntimeError("OMIE interanual: no es un XLS")
    hoja = _omie_hoja(contenido)
    for r in range(hoja.nrows):
        fila = hoja.row_values(r)
        if not isinstance(fila[0], float):
            continue
        yield {
            "anio": int(fila[0]),
            "max_es_eur_mwh": _num(fila[1]),
            "max_pt_eur_mwh": _num(fila[2]),
            "min_es_eur_mwh": _num(fila[3]),
            "min_pt_eur_mwh": _num(fila[4]),
            "media_es_eur_mwh": _num(fila[5]),
            "media_pt_eur_mwh": _num(fila[6]),
        }


@dlt.resource(name="luz_omie_mensual", write_disposition="replace")
def luz_omie_mensual():
    hoy = _hoy()
    for anio in range(OMIE_PRIMER_ANIO, hoy.year + 1):
        contenido = _descargar(OMIE_ANUAL.format(a=anio), CACHE / "omie" / f"anual_{anio}.xls",
                               fija=anio < hoy.year - 1)
        if not _es_xls(contenido):
            log.warning("OMIE anual %s: sin fichero", anio)
            continue
        hoja = _omie_hoja(contenido)
        # Trampas: 2007-2009 vienen en cent/kWh (x10 -> €/MWh); desde 2021 las columnas
        # cambian (máximo y mínimo delante de la media). Se leen por el título y la cabecera.
        titulo = " ".join(str(c) for c in hoja.row_values(1))
        factor = 10.0 if "cent/kWh" in titulo else 1.0
        col = {}
        for r in range(hoja.nrows):
            fila = hoja.row_values(r)
            if str(fila[0]).strip() == "Mes":
                for i, c in enumerate(fila):
                    c = str(c)
                    if "medio aritm" in c:
                        col["es" if "Espa" in c else "pt"] = i
                    elif c.startswith("Energ"):
                        col["bil" if "bilaterales" in c else "gwh"] = i
                continue
            mes = MESES.get(str(fila[0]).strip().lower()[:3])
            if not mes or "es" not in col or _num(fila[col["es"]]) is None:
                continue
            yield {
                "fecha": dt.date(anio, mes, 1),
                "media_es_eur_mwh": _num(fila[col["es"]]) * factor,
                "media_pt_eur_mwh": (_num(fila[col["pt"]]) or 0) * factor if "pt" in col and _num(fila[col["pt"]]) is not None else None,
                "energia_gwh": _num(fila[col["gwh"]]) if "gwh" in col else None,
                "energia_bilaterales_gwh": _num(fila[col["bil"]]) if "bil" in col else None,
            }


# ---------------------------------------------------------------------------- ESIOS

def _cabeceras_esios() -> dict | None:
    token = os.environ.get("ESIOS_TOKEN")
    if not token:
        return None
    # sin Content-Type: el WAF de ESIOS responde 403 si se manda en un GET
    return {"Accept": "application/json; application/vnd.esios-api-v1+json", "x-api-key": token,
            "User-Agent": CABECERAS["User-Agent"]}


def _trimestres(inicio: dt.date, fin: dt.date):
    t = dt.date(inicio.year, 3 * ((inicio.month - 1) // 3) + 1, 1)
    while t <= fin:
        sig = dt.date(t.year + (t.month == 10), (t.month + 2) % 12 + 1, 1)
        yield max(t, inicio), min(sig - dt.timedelta(days=1), fin)
        t = sig


def _esios_valores(indicador: int, desde: dt.date, hasta: dt.date, geo: int | None, cab: dict) -> list:
    hoy = _hoy()
    ruta = CACHE / "esios" / f"{indicador}_{desde.isoformat()}_{hasta.isoformat()}.json"
    params = {"start_date": f"{desde.isoformat()}T00:00", "end_date": f"{hasta.isoformat()}T23:59"}
    if geo:
        params["geo_ids[]"] = geo
    fija = hasta < hoy - dt.timedelta(days=60)
    if ruta.exists() and (fija or time.time() - ruta.stat().st_mtime < CADUCIDAD_HORAS * 3600):
        return json.loads(ruta.read_text(encoding="utf-8"))
    contenido = _descargar(ESIOS.format(id=indicador), ruta.with_suffix(".tmp"), cabeceras=cab, params=params)
    ruta.with_suffix(".tmp").unlink(missing_ok=True)
    if not contenido:
        return []
    valores = [
        [v["datetime_utc"], v["datetime"], v["value"]]
        for v in json.loads(contenido).get("indicator", {}).get("values", [])
        if v.get("value") is not None and (geo is None or v.get("geo_id") == geo)
    ]
    ruta.write_text(json.dumps(valores), encoding="utf-8")  # caché compacta
    return valores


@dlt.resource(name="luz_esios_horario", write_disposition="replace")
def luz_esios_horario():
    cab = _cabeceras_esios()
    if not cab:
        log.warning("luz_esios_horario: falta ESIOS_TOKEN, no se carga")
        return
    hoy = _hoy()
    for ind, (concepto, geo, inicio, fin) in ESIOS_HORARIOS.items():
        for desde, hasta in _trimestres(inicio, min(fin or hoy, hoy)):
            # media horaria (desde oct. 2025 el spot es cuartohorario)
            horas: dict[str, list] = {}
            for utc, local, valor in _esios_valores(ind, desde, hasta, geo, cab):
                hora_utc = utc[:13]  # '2025-11-01T00'
                h = horas.setdefault(hora_utc, [local[:13], []])
                h[1].append(float(valor))
            filas = []
            for hora_utc, (local, vals) in sorted(horas.items()):
                ts_local = dt.datetime.fromisoformat(local + ":00")
                filas.append({
                    "indicador_id": ind,
                    "concepto": concepto,
                    "hora_utc": dt.datetime.fromisoformat(hora_utc + ":00:00+00:00"),
                    "fecha": ts_local.date(),
                    "hora": ts_local.hour,
                    "n_periodos": len(vals),
                    "eur_mwh": sum(vals) / len(vals),
                })
            if filas:
                yield filas


@dlt.resource(name="luz_esios_co2", write_disposition="replace")
def luz_esios_co2():
    cab = _cabeceras_esios()
    if not cab:
        log.warning("luz_esios_co2: falta ESIOS_TOKEN, no se carga")
        return
    hoy = _hoy()
    for anio in range(2014, hoy.year + 1):
        desde, hasta = dt.date(anio, 1, 1), min(dt.date(anio, 12, 31), hoy)
        for utc, local, valor in _esios_valores(ESIOS_CO2, desde, hasta, 3, cab):
            f = dt.date.fromisoformat(local[:10])
            yield {"fecha": f.replace(day=1), "co2_eur_t": float(valor)}


# --------------------------------------------------------------------------- MIBGAS

def _mibgas_libro(anio: int):
    hoy = _hoy()
    contenido = _descargar(MIBGAS.format(a=anio), CACHE / "mibgas" / f"MIBGAS_Data_{anio}.xlsx",
                           fija=anio < hoy.year)
    if not contenido or contenido[:2] != b"PK":
        return None
    return openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)


@dlt.resource(name="luz_mibgas_diario", write_disposition="replace")
def luz_mibgas_diario():
    for anio in range(MIBGAS_PRIMER_ANIO, _hoy().year + 1):
        libro = _mibgas_libro(anio)
        # la hoja se llama «Indices» hasta 2022 y «MIBGAS Indexes» desde 2023
        hoja = next((h for h in (libro.sheetnames if libro else []) if h in ("Indices", "MIBGAS Indexes")), None)
        if hoja is None:
            log.warning("MIBGAS %s: sin hoja de índices", anio)
            continue
        filas, vistos, cab = [], set(), None
        for r in libro[hoja].iter_rows(values_only=True):
            if cab is None:
                cab = [str(c or "").replace("\n", " ") for c in r]
                # hasta 2022: columna «Area» (ES/PT) y el índice en «MIBGAS Index» (2016,
                # 2017, 2021, 2022) o «MIBGAS-ES Index» (2018-2020); desde 2023, sin
                # «Area» y una columna por zona («MIBGAS-ES Index»)
                con_area = "Area" in cab
                i_val = next(i for i, c in enumerate(cab) if c.startswith(("MIBGAS Index", "MIBGAS-ES Index")))
                i_vol = next((i for i, c in enumerate(cab) if c.startswith(("MIBGAS Volume", "MIBGAS-ES Volume"))), None)
                continue
            if not r or not isinstance(r[0], dt.datetime) or (con_area and r[cab.index("Area")] != "ES"):
                continue
            f = r[0].date()
            if f in vistos or _num(r[i_val]) is None:
                continue
            vistos.add(f)
            filas.append({"fecha": f, "indice_eur_mwh": _num(r[i_val]),
                          "volumen_mwh": _num(r[i_vol]) if i_vol is not None else None})
        libro.close()
        yield filas


@dlt.resource(name="luz_mibgas_pgn", write_disposition="replace")
def luz_mibgas_pgn():
    vistos = set()
    for anio in (2022, 2023, 2024):
        libro = _mibgas_libro(anio)
        if libro is None:
            continue
        hoja = next((h for h in libro.sheetnames if h.upper().startswith("PGN")), None)
        if hoja:
            for i, r in enumerate(libro[hoja].iter_rows(values_only=True)):
                if i == 0 or not r or not isinstance(r[0], dt.datetime) or _num(r[1]) is None:
                    continue
                f = r[0].date()
                if f not in vistos:
                    vistos.add(f)
                    yield {"fecha": f, "pgn_eur_mwh": _num(r[1])}
        libro.close()


# ---------------------------------------------------------------------------- Ember

@dlt.resource(name="luz_ember_mensual", write_disposition="replace")
def luz_ember_mensual():
    contenido = _descargar(EMBER, CACHE / "ember" / "mensual.csv")
    for r in csv.DictReader(io.StringIO(contenido.decode("utf-8-sig"))):
        precio = _num(r.get("Price (EUR/MWhe)"))
        if precio is None:
            continue
        yield {
            "pais_ember": r["Country"],
            "iso3": r["ISO3 Code"],
            "fecha": dt.date.fromisoformat(r["Date"][:10]),
            "eur_mwh": precio,
        }


# ------------------------------------------------------------------------- Eurostat

def _eurostat(dataset: str, consulta: str):
    url = f"{EUROSTAT}{dataset}?{consulta}&format=JSON&lang=EN"
    contenido = _descargar(url, CACHE / "eurostat" / f"{dataset}.json")
    return parse_json_stat_series(json.loads(contenido))


@dlt.resource(name="luz_eurostat_precios", write_disposition="replace")
def luz_eurostat_precios():
    for dataset, banda in (("nrg_pc_204", "KWH2500-4999"), ("nrg_pc_205", "MWH2000-19999")):
        consulta = f"nrg_cons={banda}&currency=EUR&currency=PPS&unit=KWH"
        for c, v in _eurostat(dataset, consulta):
            if v is None:
                continue
            yield {"dataset": dataset, "banda": c["nrg_cons"], "geo": c["geo"], "semestre": c["time"],
                   "impuestos": c["tax"], "moneda": c["currency"], "valor_kwh": float(v)}


@dlt.resource(name="luz_eurostat_componentes", write_disposition="replace")
def luz_eurostat_componentes():
    for c, v in _eurostat("nrg_pc_204_c", "nrg_cons=KWH2500-4999&currency=EUR"):
        if v is None:
            continue
        yield {"banda": c["nrg_cons"], "geo": c["geo"], "anio": int(c["time"]),
               "componente": c["nrg_prc"], "moneda": c["currency"], "valor_kwh": float(v)}


@dlt.resource(name="luz_eurostat_pobreza", write_disposition="replace")
def luz_eurostat_pobreza():
    for dataset in ("ilc_mdes01", "ilc_mdes07"):
        for c, v in _eurostat(dataset, "hhcomp=TOTAL&rskpovth=TOTAL&rskpovth=B_60&unit=PC"):
            if v is None:
                continue
            yield {"dataset": dataset, "geo": c["geo"], "anio": int(c["time"]),
                   "umbral": c["rskpovth"], "pct": float(v)}


@dlt.source(name="luz")
def luz():
    """Precio de la electricidad: mercado mayorista, PVPC, gas, CO2 y comparación europea."""
    return [
        luz_omie_anual,
        luz_omie_mensual,
        luz_esios_horario,
        luz_esios_co2,
        luz_mibgas_diario,
        luz_mibgas_pgn,
        luz_ember_mensual,
        luz_eurostat_precios,
        luz_eurostat_componentes,
        luz_eurostat_pobreza,
    ]
