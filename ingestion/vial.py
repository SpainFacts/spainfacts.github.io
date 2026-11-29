"""Fuente dlt de la siniestralidad vial: accidentes de tráfico, fallecidos y heridos (tema `vial`).

1) DGT, «Series históricas de accidentes con víctimas, fallecidos 30 días, heridos hospitalizados
   y heridos no hospitalizados» (un XLSX al año con las tablas del Anuario estadístico de
   accidentes desde 1993):
     https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Series-historicas-de-accidentes-con-victimas-fallecidos-30-dias-heridos-hospitalizados-y-heridos-no-hospitalizados-<AAAA>/
     .../Series-Historicas-Anuario-Accidentes/Series-Historicas-Anuario-Accidentes-<AAAA>.xlsx
   Una hoja por tabla (Acc_Vict, MU_I-U_Provincias, Cond-Pasj_MU_I-U, Tasas_Acc_Vic...). Las
   hojas de años van en filas; las de provincias, en columnas. Trampas:
   - Los fallecidos son a 30 días, pero hasta 2010 la DGT los estima con factores correctores
     sacados del seguimiento de una muestra de heridos hospitalizados; desde 2011 se cruzan con
     los registros (metodología del anexo del Anuario). Hasta 2013 los heridos hospitalizados se
     llamaban «heridos graves».
   - En la tabla 17 (conductores y pasajeros por vehículo), «.» = no se recogía (VMP antes de 2020).
   - Las hojas por zona terminan en _I (interurbanas), _U (urbanas) o _I-U / _I_U (todas).
   - Tabla 13 (edad) y 12 (sexo) tienen dos filas de cabecera: tipo de víctima y grupo.
   - Cataluña y el País Vasco tienen la competencia de tráfico: sus datos llegan de sus
     servicios (Servei Català de Trànsit, Trafikoa), integrados por la DGT.
   Se busca el fichero del último año publicado (se prueba el año en curso y los anteriores).

2) DGT, microdatos de accidentes con víctimas (una fila por accidente, XLSX de unos 25 MB):
     .../dgt-en-cifras-detalle/Ficheros-(de-)microdatos-de-accidentes-con-victimas-<AAAA>/
   Desde 2016. Los enlaces cambian de carpeta y de nombre cada año (Tabla-Accidentes-2016.xlsx,
   24h/TABLA_ACCIDENTES_20.xlsx, TABLA_ACCIDENTES_2025.XLSX...) y la página de 2021 enlaza por
   error el fichero de 2020: se rastrea la página y, si el enlace no lleva el año, se usa la
   lista de respaldo URL_MICRO. Diccionario: Diccionario_Tabla_Accidentes.xlsx. Columnas por
   nombre en la primera fila (TOTAL_MU30DF, TOT_PEAT_MU30DF, ZONA_AGRUPADA, TIPO_VIA, HORA...).
   TOT_VMP_MU30DF solo existe desde 2020; la primera columna se llama SECUENCIAL hasta 2020 e
   ID_ACCIDENTE después. Un agregado vacío no se guarda en caché. Nada se carga fila a fila: cada fichero se agrega al
   vuelo (dos agregados) y el agregado se guarda en data/vial_cache/micro/agregado_<AAAA>.json;
   el XLSX se borra después. El servidor de la DGT responde a veces 404 a ficheros que existen
   (balanceador): se reintenta antes de dar un año por no publicado.

3) OCDE / Foro Internacional del Transporte (ITF), API SDMX (https://sdmx.oecd.org/public/rest):
   - OECD.ITF,DSD_TRENDS@DF_TRENDSSAFETY: fallecidos en carretera por país desde 1970. Para España
     coincide con la DGT desde 1993 (a 30 días); de 1970 a 1992 son fallecidos a 24 horas (la DGT
     aplica después un factor 1,30 de la CEMT para estimarlos a 30 días). Años 1970-1974 y
     1976-1979 redondeados a la centena.
   - OECD.ITF,DSD_INDICATORS@DF_SAFETY, medida 10P9VEHKM: fallecidos por 1.000 millones de
     vehículos-km por país (desde 1995 en España). Hay que dar las 8 posiciones de la clave.
   Licencia: términos de la OCDE (reutilización libre citando la fuente).

4) Eurostat (API JSON-stat, licencia CC BY 4.0):
   - sdg_11_40: fallecidos en carretera por país y tipo de vía (TOTAL, MWAY autopistas,
     RD_RUR interurbanas, RD_URB urbanas), número (NR) y tasa por 100.000 habitantes (RT).
   - road_tf_vehmov: vehículos-km en el territorio nacional por tipo de vehículo (España
     desde 2013; las motos cambian de método en 2016).
   - tran_sf_roadus: fallecidos por edad y sexo (todas las categorías de usuario), número (NR)
     y por millón de habitantes de esa edad y sexo (P_MHAB).

Recursos (todos replace):
  vial_dgt_anual       año x zona: accidentes, fallecidos, heridos hospitalizados y no hospitalizados (1993-)
  vial_dgt_provincia   año x provincia x zona x medida (1993-)
  vial_dgt_usuario     año x zona x tipo de usuario x medida (fallecidos, heridos hospitalizados)
  vial_dgt_edad        año x grupo de edad x medida
  vial_dgt_sexo        año x sexo x medida
  vial_dgt_tasas       año: parque de vehículos y tasas publicadas por la DGT
  vial_micro_tiempo    año x mes x día de la semana x hora x zona (microdatos 2016-)
  vial_micro_via       año x provincia x zona x tipo de vía x titularidad (microdatos 2016-)
  vial_itf_fallecidos  país x año (ITF, 1970-)
  vial_itf_vehkm       país x año: fallecidos por 1.000 millones de vehículos-km (ITF)
  vial_eurostat_tasa   país x año x tipo de vía: fallecidos y tasa por 100.000 hab. (Eurostat)
  vial_eurostat_vehkm  país x año x vehículo: millones de vehículos-km (Eurostat)
  vial_eurostat_edad   país x año x sexo x edad: fallecidos y por millón de habitantes (Eurostat)
"""

import csv
import io
import json
import logging
import re
import time
import unicodedata
from collections import defaultdict
from datetime import date
from pathlib import Path

import dlt
import openpyxl
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE = REPO_ROOT / "data" / "vial_cache"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}

DGT = "https://www.dgt.es"
DETALLE = DGT + "/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/"
GALERIA = DGT + "/export/sites/web-DGT/.galleries/downloads/dgt-en-cifras/"
SERIES_PAGINA = DETALLE + (
    "Series-historicas-de-accidentes-con-victimas-fallecidos-30-dias-heridos-hospitalizados-"
    "y-heridos-no-hospitalizados-{anio}/"
)
SERIES_XLSX = GALERIA + "publicaciones/Series-Historicas-Anuario-Accidentes/Series-Historicas-Anuario-Accidentes-{anio}.xlsx"
PRIMER_MICRO = 2016
_MP = "publicaciones/Ficheros_microdatos_de_accidentalidad_con_victimas/"
URL_MICRO = {  # respaldo si la página no enlaza el fichero del año
    2016: _MP + "Tabla-Accidentes-2016.xlsx", 2017: _MP + "Tabla-Accidentes-2017.xlsx",
    2018: _MP + "Tabla-Accidentes-2018.xlsx", 2019: _MP + "Tabla-Accidentes-2019.xlsx",
    2020: "24h/TABLA_ACCIDENTES_20.xlsx", 2021: "24h/TABLA_ACCIDENTES_21.xlsx",
    2022: "24h/TABLA_ACCIDENTES_22.xlsx", 2023: "24h/TABLA_ACCIDENTES_23.XLSX",
    2024: _MP + "TABLA_ACCIDENTES_24.XLSX", 2025: _MP + "TABLA_ACCIDENTES_2025.XLSX",
}
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
OCDE = "https://sdmx.oecd.org/public/rest/data/"

_sesion = requests.Session()
_sesion.headers.update(CABECERAS)


def _get(url: str, intentos: int = 4, **kw) -> requests.Response:
    for i in range(intentos):
        try:
            r = _sesion.get(url, timeout=300, **kw)
            if r.status_code == 404:
                return r
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("Reintento %s (%s)", url, e)
            time.sleep(5 * (i + 1))
    raise RuntimeError(url)


def _descargar(url: str, destino: Path) -> Path | None:
    """Descarga con caché; None si el servidor da 404 o devuelve HTML."""
    if destino.exists() and destino.stat().st_size > 1000:
        return destino
    # El servidor de la DGT da a veces 404 («Not found») a ficheros que sí existen: se reintenta
    for i in range(10):
        r = requests.get(url, headers={**CABECERAS, "Connection": "close"}, timeout=300)
        if r.status_code == 200 and r.content[:2] == b"PK":
            break
        time.sleep(2 * (i + 1))
    else:
        return None
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_bytes(r.content)
    return destino


def _norm(t) -> str:
    t = unicodedata.normalize("NFKD", str(t or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]", "", t)


def _num(v):
    if v is None or isinstance(v, str) and v.strip() in ("", ".", "-", "..", "—"):
        return None
    if isinstance(v, (int, float)):
        return float(v)  # siempre float: dlt crea columnas variantes si mezcla enteros y decimales
    s = str(v).strip().replace(".", "").replace(",", ".")
    try:
        return float(s)
    except ValueError:
        return None


# ---------------------------------------------------------------------------
# 1) Series históricas del Anuario


def _libro_series():
    """Ruta y año del XLSX de series históricas más reciente."""
    hoy = date.today().year
    for anio in range(hoy, hoy - 4, -1):
        ruta = CACHE / f"series{anio}.xlsx"
        if _descargar(SERIES_XLSX.format(anio=anio), ruta):
            return ruta, anio
    raise RuntimeError("No se encuentra el XLSX de series históricas de la DGT")


def _filas(ws):
    return [r for r in ws.iter_rows(values_only=True) if any(v is not None for v in r)]


def _zona_de_hoja(nombre: str) -> str:
    n = nombre.upper().replace("-", "_")
    if "I_U" in n:
        return "todas"
    if n.endswith("_I") or "_I_" in n:
        return "interurbanas"
    if n.endswith("_U") or "_U_" in n:
        return "urbanas"
    return "todas"


def _hojas(wb, prefijo: str) -> list:
    """Hojas cuyo nombre empieza por el prefijo (sin distinguir - y _)."""
    p = prefijo.upper().replace("-", "_")
    return [ws for ws in wb.worksheets if ws.title.upper().replace("-", "_").startswith(p)]


def _total_meses(ws):
    """Tablas año x meses: devuelve {año: TOTAL}."""
    out = {}
    for r in _filas(ws):
        if isinstance(r[0], (int, float)) and 1900 < r[0] < 2100:
            vals = [v for v in r[1:] if v is not None]
            if vals:
                out[int(r[0])] = _num(vals[-1])
    return out


def _series(wb, anio_libro: int):
    """Genera los registros de las tablas del Anuario por recurso."""
    # --- anual: accidentes (tabla 1) y víctimas por zona (tablas 3, 4, 5: TOTAL de los meses)
    anual = defaultdict(dict)
    for r in _filas(wb["Acc_Vict"]):
        if isinstance(r[0], (int, float)) and 1900 < r[0] < 2100:
            a = int(r[0])
            anual[(a, "todas")]["accidentes"] = _num(r[1])
            anual[(a, "interurbanas")]["accidentes"] = _num(r[3])
            anual[(a, "urbanas")]["accidentes"] = _num(r[5])
    for prefijo, medida in (("M_", "fallecidos"), ("HG_", "heridos_hospitalizados"), ("HL_", "heridos_no_hospitalizados")):
        for ws in wb.worksheets:
            t = ws.title.upper()
            if t.startswith(prefijo) and t.endswith("MESES"):
                zona = _zona_de_hoja(t.replace("_MESES", ""))
                for a, v in _total_meses(ws).items():
                    anual[(a, zona)][medida] = v
    anual_rows = [{"anio": a, "zona": z, **m} for (a, z), m in sorted(anual.items())]

    # --- provincias (tablas 7, 8, 9)
    prov_rows = []
    for prefijo, medida in (("Acc_Vict_", "accidentes"), ("MU_", "fallecidos"), ("HG_", "heridos_hospitalizados")):
        for ws in wb.worksheets:
            t = ws.title
            if not (t.upper().startswith(prefijo.upper()) and "PROVINCIAS" in t.upper()):
                continue
            zona = _zona_de_hoja(t.upper().replace("PROVINCIAS", "").replace("-", "_").rstrip("_"))
            filas = _filas(ws)
            cab = next(r for r in filas if str(r[0]).strip().lower().startswith("provincia"))
            anios = [int(_num(v)) if _num(v) else None for v in cab]
            for r in filas[filas.index(cab) + 1:]:
                nombre = str(r[0] or "").strip()
                if not nombre or nombre.upper() == "TOTAL" or nombre.startswith(("¹", "²", "Fuente", "Nota")):
                    continue
                for j, a in enumerate(anios):
                    if a and j < len(r) and _num(r[j]) is not None:
                        prov_rows.append({"anio": a, "provincia_dgt": nombre, "zona": zona,
                                          "medida": medida, "valor": _num(r[j])})

    # --- usuario: peatones (tabla 14) y conductores+pasajeros por vehículo (17 y 18)
    usuario_rows = []
    for ws in _hojas(wb, "Pea_Vic_"):
        zona = _zona_de_hoja(ws.title)
        for r in _filas(ws):
            if isinstance(r[0], (int, float)) and 1900 < r[0] < 2100:
                usuario_rows.append({"anio": int(r[0]), "zona": zona, "usuario": "Peatones", "medida": "fallecidos", "valor": _num(r[2])})
                usuario_rows.append({"anio": int(r[0]), "zona": zona, "usuario": "Peatones", "medida": "heridos_hospitalizados", "valor": _num(r[3])})
    for prefijo, medida in (("Cond-Pasj_MU_", "fallecidos"), ("Cond-Pasj_HG_", "heridos_hospitalizados")):
        for ws in _hojas(wb, prefijo):
            zona = _zona_de_hoja(ws.title)
            filas = _filas(ws)
            cab = next(r for r in filas if str(r[0]).strip().lower().startswith("año"))
            nombres = [re.sub(r"\s+", " ", str(v or "")).strip() for v in cab]
            for r in filas[filas.index(cab) + 1:]:
                if not (isinstance(r[0], (int, float)) and 1900 < r[0] < 2100):
                    continue
                for j, n in enumerate(nombres[1:], start=1):
                    if n and n.upper() != "TOTAL":
                        usuario_rows.append({"anio": int(r[0]), "zona": zona, "usuario": n, "medida": medida, "valor": _num(r[j])})

    # --- edad (tabla 13) y sexo (tabla 12), solo todas las vías: dos filas de cabecera
    def _dos_cabeceras(ws, campo):
        filas = _filas(ws)
        i = next(k for k, r in enumerate(filas) if str(r[0]).strip().lower().startswith("año"))
        sup, inf = filas[i], filas[i + 1]
        grupos, actual = [], None
        for j in range(len(inf)):
            if j < len(sup) and sup[j] is not None and j > 0:
                actual = re.sub(r"\s+", " ", str(sup[j])).strip()
            grupos.append((actual, re.sub(r"\s+", " ", str(inf[j] or "")).strip()))
        out = []
        for r in filas[i + 2:]:
            if not (isinstance(r[0], (int, float)) and 1900 < r[0] < 2100):
                continue
            for j in range(1, len(r)):
                g_sup, g_inf = grupos[j] if j < len(grupos) else (None, "")
                if not g_sup or not g_inf:
                    continue
                out.append({"anio": int(r[0]), "sup": g_sup, "inf": g_inf, "valor": _num(r[j])})
        return out

    medidas = {"fallecidos": "fallecidos", "heridoshospitalizados": "heridos_hospitalizados",
               "heridosnohospitalizados": "heridos_no_hospitalizados", "total": "victimas"}
    edad_rows = []
    for d in _dos_cabeceras(wb["Vict_ED_I_U"], "edad"):
        m = medidas.get(_norm(d["sup"]))
        if m:  # en la tabla 13 arriba va la medida y abajo el grupo de edad
            edad_rows.append({"anio": d["anio"], "edad": d["inf"], "medida": m, "valor": d["valor"]})
    sexo_rows = []
    for d in _dos_cabeceras(wb["Vict_SX_I_U"], "sexo"):
        m = medidas.get(_norm(d["inf"]))
        if m and _norm(d["sup"]) != "total":  # en la 12 arriba va el sexo y abajo la medida
            sexo_rows.append({"anio": d["anio"], "sexo": d["sup"], "medida": m, "valor": d["valor"]})

    # --- tasas (tabla 16)
    tasas_rows = []
    for r in _filas(wb["Tasas_Acc_Vic"]):
        if isinstance(r[0], (int, float)) and 1900 < r[0] < 2100:
            tasas_rows.append({"anio": int(r[0]), "parque_vehiculos": _num(r[1]),
                               "accidentes_por_10000_veh": _num(r[2]),
                               "fallecidos_por_10000_veh": _num(r[3]),
                               "fallecidos_por_1000_accidentes": _num(r[4]),
                               "heridos_por_1000_accidentes": _num(r[5]),
                               "fallecidos_por_10000_hab": _num(r[6])})
    for rows in (anual_rows, prov_rows, usuario_rows, edad_rows, sexo_rows, tasas_rows):
        for x in rows:
            x["edicion"] = anio_libro
    return {"anual": anual_rows, "provincia": prov_rows, "usuario": usuario_rows,
            "edad": edad_rows, "sexo": sexo_rows, "tasas": tasas_rows}


_SERIES_MEMO = {}


def _series_memo():
    if not _SERIES_MEMO:
        ruta, anio = _libro_series()
        wb = openpyxl.load_workbook(ruta, read_only=True, data_only=True)
        _SERIES_MEMO.update(_series(wb, anio))
        wb.close()
    return _SERIES_MEMO


# ---------------------------------------------------------------------------
# 2) Microdatos de accidentes con víctimas

USUARIOS_MICRO = {  # columna (sin el sufijo _MU30DF) -> usuario
    "TOT_PEAT": "peaton", "TOT_BICI": "bicicleta", "TOT_VMP": "vmp", "TOT_CICLO": "ciclomotor",
    "TOT_MOTO": "motocicleta", "TOT_TUR": "turismo", "TOT_FURG": "furgoneta",
    "TOT_CAM_MENOS3500": "camion_ligero", "TOT_CAM_MAS3500": "camion_pesado", "TOT_BUS": "autobus",
    "TOT_OTRO": "otro", "TOT_SINESPECIF": "sin_especificar",
}
MEDIDAS_MICRO = ["accidentes", "fallecidos", "heridos_hospitalizados", "heridos_no_hospitalizados"] + [
    "fallecidos_" + u for u in USUARIOS_MICRO.values()]


def _url_micro(anio: int) -> str:
    for slug in (f"Ficheros-de-microdatos-de-accidentes-con-victimas-{anio}",
                 f"Ficheros-microdatos-de-accidentes-con-victimas-{anio}"):
        r = _get(DETALLE + slug + "/")
        if r.status_code != 200:
            continue
        for href in re.findall(r'href="([^"]+\.xlsx)"', r.text, flags=re.I):
            nombre = href.rsplit("/", 1)[-1].lower()
            if "diccionario" in nombre:
                continue
            if str(anio) in nombre or f"_{anio % 100:02d}." in nombre:
                return DGT + "/export/" + href.split("/export/", 1)[1]
    if anio in URL_MICRO:
        return GALERIA + URL_MICRO[anio]
    return ""


def _agregar_micro(ruta: Path, anio: int) -> dict:
    wb = openpyxl.load_workbook(ruta, read_only=True, data_only=True)
    ws = wb.worksheets[0]
    filas = ws.iter_rows(values_only=True)
    cab = [str(v or "").strip().upper() for v in next(filas)]
    ix = {c: i for i, c in enumerate(cab)}

    def val(r, c):
        i = ix.get(c)
        return r[i] if i is not None and i < len(r) else None

    tiempo = defaultdict(lambda: [0] * len(MEDIDAS_MICRO))
    via = defaultdict(lambda: [0] * len(MEDIDAS_MICRO))
    for r in filas:
        # El identificador se llama SECUENCIAL hasta 2020 e ID_ACCIDENTE después
        if r is None or (val(r, "ID_ACCIDENTE") is None and val(r, "SECUENCIAL") is None):
            continue
        v = [1, val(r, "TOTAL_MU30DF") or 0, val(r, "TOTAL_HG30DF") or 0, val(r, "TOTAL_HL30DF") or 0]
        v += [val(r, c + "_MU30DF") or 0 for c in USUARIOS_MICRO]
        v = [int(_num(x) or 0) for x in v]
        a = int(_num(val(r, "ANYO")) or anio)
        zona = {1: "interurbanas", 2: "urbanas"}.get(int(_num(val(r, "ZONA_AGRUPADA")) or 0), "sin_dato")
        hora = _num(val(r, "HORA"))
        kt = (a, int(_num(val(r, "MES")) or 0), int(_num(val(r, "DIA_SEMANA")) or 0),
              int(hora) if hora is not None else -1, zona)
        prov = _num(val(r, "COD_PROVINCIA"))
        kv = (a, f"{int(prov):02d}" if prov else "", zona, int(_num(val(r, "TIPO_VIA")) or 0),
              int(_num(val(r, "TITULARIDAD_VIA")) or 0))
        for d, k in ((tiempo, kt), (via, kv)):
            acc = d[k]
            for i, x in enumerate(v):
                acc[i] += x
    wb.close()
    return {"tiempo": [list(k) + acc for k, acc in tiempo.items()],
            "via": [list(k) + acc for k, acc in via.items()]}


def _micro_agregados():
    """{año: agregado} de todos los años publicados (caché JSON por año)."""
    carpeta = CACHE / "micro"
    carpeta.mkdir(parents=True, exist_ok=True)
    out = {}
    for anio in range(PRIMER_MICRO, date.today().year + 1):
        json_ruta = carpeta / f"agregado_{anio}.json"
        if json_ruta.exists():
            out[anio] = json.loads(json_ruta.read_text(encoding="utf-8"))
            continue
        url = _url_micro(anio)
        if not url:
            continue
        xlsx = carpeta / f"accidentes_{anio}.xlsx"
        if not _descargar(url, xlsx):
            log.info("Microdatos %s no publicados (%s)", anio, url)
            continue
        log.info("Agregando microdatos %s", anio)
        ag = _agregar_micro(xlsx, anio)
        if not ag["tiempo"]:
            raise RuntimeError(f"Microdatos {anio}: ninguna fila leída (¿ha cambiado la cabecera?)")
        json_ruta.write_text(json.dumps(ag), encoding="utf-8")
        xlsx.unlink()
        out[anio] = ag
    return out


# ---------------------------------------------------------------------------
# 3) y 4) ITF (OCDE) y Eurostat


def _ocde_csv(flujo: str, clave: str, inicio: int):
    url = f"{OCDE}{flujo}/{clave}?startPeriod={inicio}"
    r = _get(url, headers={"Accept": "application/vnd.sdmx.data+csv; charset=utf-8"})
    r.raise_for_status()
    return list(csv.DictReader(io.StringIO(r.content.decode("utf-8-sig"))))


def _eurostat(dataset: str, filtros: str = ""):
    r = _get(f"{EUROSTAT}{dataset}?lang=EN{filtros}")
    r.raise_for_status()
    return parse_json_stat_series(r.json())


@dlt.source(name="vial")
def vial():
    @dlt.resource(name="vial_dgt_anual", write_disposition="replace")
    def dgt_anual():
        yield _series_memo()["anual"]

    @dlt.resource(name="vial_dgt_provincia", write_disposition="replace")
    def dgt_provincia():
        yield _series_memo()["provincia"]

    @dlt.resource(name="vial_dgt_usuario", write_disposition="replace")
    def dgt_usuario():
        yield _series_memo()["usuario"]

    @dlt.resource(name="vial_dgt_edad", write_disposition="replace")
    def dgt_edad():
        yield _series_memo()["edad"]

    @dlt.resource(name="vial_dgt_sexo", write_disposition="replace")
    def dgt_sexo():
        yield _series_memo()["sexo"]

    @dlt.resource(name="vial_dgt_tasas", write_disposition="replace")
    def dgt_tasas():
        yield _series_memo()["tasas"]

    micro = {}

    def _micro():
        if not micro:
            micro.update(_micro_agregados())
        return micro

    @dlt.resource(name="vial_micro_tiempo", write_disposition="replace")
    def micro_tiempo():
        cols = ["anio", "mes", "dia_semana", "hora", "zona"] + MEDIDAS_MICRO
        for ag in _micro().values():
            yield [dict(zip(cols, f)) for f in ag["tiempo"]]

    @dlt.resource(name="vial_micro_via", write_disposition="replace")
    def micro_via():
        cols = ["anio", "cod_prov", "zona", "tipo_via", "titularidad"] + MEDIDAS_MICRO
        for ag in _micro().values():
            yield [dict(zip(cols, f)) for f in ag["via"]]

    @dlt.resource(name="vial_itf_fallecidos", write_disposition="replace")
    def itf_fallecidos():
        filas = _ocde_csv("OECD.ITF,DSD_TRENDS@DF_TRENDSSAFETY,", ".A.FATALITIES.....", 1970)
        yield [{"iso3": f["REF_AREA"], "anio": int(f["TIME_PERIOD"]), "fallecidos": float(f["OBS_VALUE"])}
               for f in filas if f.get("OBS_VALUE") not in (None, "")]

    @dlt.resource(name="vial_itf_vehkm", write_disposition="replace")
    def itf_vehkm():
        filas = _ocde_csv("OECD.ITF,DSD_INDICATORS@DF_SAFETY,", ".A.FATALITIES.10P9VEHKM.....", 1990)
        yield [{"iso3": f["REF_AREA"], "anio": int(f["TIME_PERIOD"]),
                "fallecidos_por_1000m_vehkm": float(f["OBS_VALUE"])}
               for f in filas if f.get("OBS_VALUE") not in (None, "")]

    @dlt.resource(name="vial_eurostat_tasa", write_disposition="replace")
    def eurostat_tasa():
        filas = []
        for c, v in _eurostat("sdg_11_40"):
            filas.append({"geo": c["geo"], "anio": int(c["time"]), "tipo_via": c["tra_infr"],
                          "unidad": c["unit"], "valor": None if v is None else float(v)})
        yield filas

    @dlt.resource(name="vial_eurostat_vehkm", write_disposition="replace")
    def eurostat_vehkm():
        filas = []
        for c, v in _eurostat("road_tf_vehmov", "&regisveh=TERNAT_REG&unit=MIO_VKM"):
            filas.append({"geo": c["geo"], "anio": int(c["time"]), "vehiculo": c["vehicle"], "mio_vehkm": None if v is None else float(v)})
        yield filas

    @dlt.resource(name="vial_eurostat_edad", write_disposition="replace")
    def eurostat_edad():
        filas = []
        for c, v in _eurostat("tran_sf_roadus", "&pers_cat=TOTAL"):
            filas.append({"geo": c["geo"], "anio": int(c["time"]), "sexo": c["sex"], "edad": c["age"],
                          "unidad": c["unit"], "valor": None if v is None else float(v)})
        yield filas

    return (dgt_anual, dgt_provincia, dgt_usuario, dgt_edad, dgt_sexo, dgt_tasas, micro_tiempo,
            micro_via, itf_fallecidos, itf_vehkm, eurostat_tasa, eurostat_vehkm, eurostat_edad)
