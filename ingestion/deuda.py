"""Fuente dlt de la deuda pública del conjunto de las administraciones públicas.

1) Banco de España, Boletín Estadístico, capítulo 11 «Administraciones Públicas»
   (zip con un CSV por cuadro, ISO-8859-1, cabecera de metadatos y una fila por
   periodo «AGO 2026»):
     https://www.bde.es/webbe/es/estadisticas/compartido/datos/zip/be11.zip
   - be11b: deuda PDE MENSUAL de las AAPP y de cada subsector (Estado, organismos
     de la Administración central, comunidades autónomas, corporaciones locales,
     Seguridad Social) y la deuda que unas AAPP tienen de otras (consolidación),
     en miles de euros, desde enero de 1995.
   - be1113: deuda PDE TRIMESTRAL de las AAPP por tenedor (sectores residentes,
     instituciones financieras, de ellas el Banco de España, otros residentes y
     resto del mundo), en miles de euros, desde 1994.
   Trampas: «_» es sin dato; las instituciones financieras INCLUYEN al Banco de
   España (hay que restarlo para no contarlo dos veces); la suma de subsectores
   supera el total porque la deuda que una administración tiene de otra (préstamos
   del FLA del Estado a las comunidades, bonos del Estado en el Fondo de Reserva
   de la Seguridad Social...) se resta al consolidar.
   Se reutiliza el lector de cuadros de ingestion/bde.py.

2) Eurostat (API JSON-stat 2.0, licencia CC BY 4.0):
   - gov_10dd_edpt1: datos de la notificación del Procedimiento de Déficit Excesivo
     (anual, 1995-): deuda bruta consolidada (GD), capacidad/necesidad de
     financiación (B9), intereses pagados (D41PAY) y PIB (B1GQ), en millones de
     euros, millones de moneda nacional y % del PIB, para las AAPP (S13) y sus subsectores (S1311 central,
     S1312 regional, S1313 local, S1314 Seguridad Social), todos los países.
     Trampas: la deuda de cada subsector no está consolidada entre subsectores;
     el PIB (B1GQ) solo viene con el sector S1 (total de la economía) y los
     intereses (D41PAY) solo con S13, no por subsector.
   - gov_10a_exp: gasto de las AAPP (S13, TE) por función COFOG: total, transacciones
     de la deuda pública (GF0107), defensa (GF02), sanidad (GF07), educación (GF09)
     y protección social (GF10), millones de euros y % del PIB, todos los países.
     COFOG va un año por detrás de la notificación PDE.
   - gov_10a_main: gasto total de las AAPP (S13, TE), millones de euros y de moneda
     nacional, para los «días de gasto» que se van en intereses del último año.
   - irt_lt_mcby_m: rendimiento de la deuda pública a 10 años (criterio de
     convergencia de Maastricht), mensual, % anual, todos los países.

3) Tesoro Público, estadísticas mensuales de la deuda del Estado (XLSX):
     https://www.tesoro.es/deuda-publica/estad%C3%ADsticas-mensuales
   - 02-xlsx: vida media de la deuda del Estado (años): fin de año 2007-2024 y
     meses de los dos últimos años.
   - 03-xlsx + histórico «historico_t-int-medio-xlsx»: tipo de interés medio de la
     deuda del Estado en circulación (TIR de emisión de la deuda viva), mensual
     desde 2001. En el fichero vigente las filas de importes (nominal en
     circulación) van intercaladas sin fecha: se saltan.
   - 10-xlsx + histórico «historico_t-int-nuevas_em-xlsx»: tipo efectivo medio de
     las nuevas emisiones (columna «RENDIMIENTO EFECTIVO MEDIO»), media anual en la
     fila del año y mensual en las filas de meses, desde 2001. Los años vienen
     como número o como texto según la fila.
   - 14-xlsx (perfil de vencimientos) es una imagen dentro de un libro vacío: no se
     puede leer y no se carga.
   Las URL /documents/d/tesoro/<nn>-xlsx son estables y redirigen al fichero
   vigente. robots.txt del Tesoro no prohíbe nada.

Recursos (replace):
  deuda_bde_series      serie x periodo (be11b mensual, be1113 trimestral)
  deuda_eurostat_pde    año x país x sector x partida x unidad (gov_10dd_edpt1)
  deuda_eurostat_cofog  año x país x función x unidad (gov_10a_exp)
  deuda_eurostat_gasto  año x país x unidad, gasto total (gov_10a_main)
  deuda_eurostat_bono10 mes x país (irt_lt_mcby_m)
  deuda_tesoro          indicador x año x mes (mes NULL = dato del año)
"""

import io
import logging
import time
import unicodedata
import zipfile
from pathlib import Path

import dlt
import openpyxl
import requests

from ingestion.bde import _leer_cuadro
from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

CACHE = Path(__file__).resolve().parent.parent / "data" / "deuda_cache"
CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}
BDE_ZIP = "https://www.bde.es/webbe/es/estadisticas/compartido/datos/zip/be11.zip"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
TESORO = "https://www.tesoro.es/documents/d/tesoro/"

_MESES = {"enero": 1, "febrero": 2, "marzo": 3, "abril": 4, "mayo": 5, "junio": 6, "julio": 7,
          "agosto": 8, "septiembre": 9, "setiembre": 9, "octubre": 10, "noviembre": 11, "diciembre": 12}


def _descargar(url: str, fichero: str, params=None) -> bytes:
    """Descarga con reintentos y deja copia en data/deuda_cache (se sobrescribe en cada carga)."""
    CACHE.mkdir(parents=True, exist_ok=True)
    ultimo_error = None
    for intento in range(4):
        try:
            r = requests.get(url, params=params, headers=CABECERAS, timeout=240, allow_redirects=True)
            r.raise_for_status()
            (CACHE / fichero).write_bytes(r.content)
            return r.content
        except requests.RequestException as e:  # red o 5xx: se reintenta
            ultimo_error = e
            log.warning("Fallo al descargar %s (%s), reintento %d", url, e, intento + 1)
            time.sleep(5 * (intento + 1))
    raise RuntimeError(f"No se pudo descargar {url}: {ultimo_error}")


def _eurostat(dataset: str, params: list[tuple[str, str]]):
    contenido = _descargar(EUROSTAT + dataset, f"{dataset}.json",
                           params=params + [("format", "JSON"), ("lang", "EN")])
    import json
    return json.loads(contenido)


@dlt.resource(name="deuda_bde_series", write_disposition="replace")
def deuda_bde_series():
    with zipfile.ZipFile(io.BytesIO(_descargar(BDE_ZIP, "be11.zip"))) as z:
        nombres = {n.rsplit("/", 1)[-1].lower(): n for n in z.namelist()}
        for cuadro in ("be11b", "be1113"):
            nombre = nombres.get(f"{cuadro}.csv")
            if nombre is None:
                raise FileNotFoundError(f"{cuadro}.csv no está en be11.zip")
            yield from _leer_cuadro(z.read(nombre), cuadro)


@dlt.resource(name="deuda_eurostat_pde", write_disposition="replace")
def deuda_eurostat_pde():
    params = [("freq", "A")]
    params += [("unit", u) for u in ("MIO_EUR", "MIO_NAC", "PC_GDP")]
    params += [("sector", s) for s in ("S1", "S13", "S1311", "S1312", "S1313", "S1314")]
    params += [("na_item", n) for n in ("GD", "B9", "D41PAY", "B1GQ")]
    datos = _eurostat("gov_10dd_edpt1", params)
    for c, v in parse_json_stat_series(datos):
        if v is None:
            continue
        yield {"anio": int(c["time"]), "geo": c["geo"], "sector": c["sector"], "na_item": c["na_item"],
               "unidad": c["unit"], "valor": float(v)}


@dlt.resource(name="deuda_eurostat_cofog", write_disposition="replace")
def deuda_eurostat_cofog():
    params = [("freq", "A"), ("sector", "S13"), ("na_item", "TE")]
    params += [("unit", u) for u in ("MIO_EUR", "PC_GDP")]
    params += [("cofog99", f) for f in ("TOTAL", "GF0107", "GF02", "GF07", "GF09", "GF10")]
    datos = _eurostat("gov_10a_exp", params)
    for c, v in parse_json_stat_series(datos):
        if v is None:
            continue
        yield {"anio": int(c["time"]), "geo": c["geo"], "cofog": c["cofog99"], "unidad": c["unit"],
               "valor": float(v)}


@dlt.resource(name="deuda_eurostat_gasto", write_disposition="replace")
def deuda_eurostat_gasto():
    datos = _eurostat("gov_10a_main", [("freq", "A"), ("sector", "S13"), ("na_item", "TE"),
                                       ("unit", "MIO_EUR"), ("unit", "MIO_NAC")])
    for c, v in parse_json_stat_series(datos):
        if v is None:
            continue
        yield {"anio": int(c["time"]), "geo": c["geo"], "unidad": c["unit"], "valor": float(v)}


@dlt.resource(name="deuda_eurostat_bono10", write_disposition="replace")
def deuda_eurostat_bono10():
    datos = _eurostat("irt_lt_mcby_m", [("freq", "M"), ("int_rt", "MCBY")])
    for c, v in parse_json_stat_series(datos):
        if v is None:
            continue
        anio, mes = c["time"].split("-")
        yield {"anio": int(anio), "mes": int(mes), "geo": c["geo"], "rendimiento_pct": float(v)}


# ---------------------------------------------------------------------------
# Tesoro Público

def _norm(texto) -> str:
    t = unicodedata.normalize("NFKD", str(texto or "")).encode("ascii", "ignore").decode().lower()
    return "".join(ch for ch in t if ch.isalpha())


def _anio(celda) -> int | None:
    texto = str(celda).strip() if celda is not None else ""
    if texto.endswith(".0"):
        texto = texto[:-2]
    return int(texto) if texto.isdigit() and len(texto) == 4 and 1990 <= int(texto) <= 2100 else None


def _numero(celda) -> float | None:
    if isinstance(celda, (int, float)):
        return float(celda)
    return None


def _filas_tesoro(contenido: bytes, indicador: str, columna: int, fichero: str):
    """Recorre un libro del Tesoro y devuelve (indicador, anio, mes, valor).

    Filas con el año en la primera celda y dato en `columna`: dato del año (mes NULL).
    Filas con el nombre de un mes: dato mensual del último año visto.
    Filas sin fecha (importes intercalados, notas): se saltan.
    """
    wb = openpyxl.load_workbook(io.BytesIO(contenido), data_only=True, read_only=True)
    for ws in wb.worksheets:
        anio_actual = None
        for fila in ws.iter_rows(values_only=True):
            if not fila:
                continue
            primera = fila[0]
            valor = _numero(fila[columna]) if len(fila) > columna else None
            anio = _anio(primera)
            if anio is not None:
                anio_actual = anio
                if valor is not None:
                    yield {"indicador": indicador, "anio": anio, "mes": None, "valor": valor,
                           "fichero": fichero, "hoja": ws.title}
                continue
            mes = _MESES.get(_norm(primera))
            if mes and anio_actual and valor is not None:
                yield {"indicador": indicador, "anio": anio_actual, "mes": mes, "valor": valor,
                       "fichero": fichero, "hoja": ws.title}


# (indicador, fichero en tesoro.es, columna del dato)
_TESORO = [
    ("vida_media_anios", "02-xlsx", 10),                    # TOTAL VIDA MEDIA (deuda propia y asumida)
    ("tipo_medio_viva_pct", "historico_t-int-medio-xlsx", 7),  # TIPO INTERES MEDIO TOTAL
    ("tipo_medio_viva_pct", "03-xlsx", 7),
    ("tipo_nuevas_emisiones_pct", "historico_t-int-nuevas_em-xlsx", 14),  # RENDIMIENTO EFECTIVO MEDIO
    ("tipo_nuevas_emisiones_pct", "10-xlsx", 14),
]


@dlt.resource(name="deuda_tesoro", write_disposition="replace")
def deuda_tesoro():
    for indicador, fichero, columna in _TESORO:
        contenido = _descargar(TESORO + fichero, f"tesoro_{fichero}.xlsx")
        yield from _filas_tesoro(contenido, indicador, columna, fichero)


@dlt.source(name="deuda")
def deuda():
    return (deuda_bde_series, deuda_eurostat_pde, deuda_eurostat_cofog, deuda_eurostat_gasto,
            deuda_eurostat_bono10, deuda_tesoro)


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    from ingestion.destino import pipeline

    print(pipeline("deuda").run(deuda()))
