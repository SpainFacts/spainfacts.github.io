"""Fuente dlt del parque de viviendas, las viviendas vacías y la tenencia (tema «parquevivienda»).

1) Ministerio de Vivienda y Agenda Urbana (MIVAU), boletín estadístico en XLS(X)
   (https://apps.fomento.gob.es/BoletinOnline2/sedal/<fichero>.XLS):
   - 33102000  Estimación del parque de viviendas: total, principales y no principales
               por año (2001-), España, comunidades y provincias.
               Trampas: aunque la extensión es .XLS el fichero es un XLSX (se abre con
               openpyxl desde bytes); la cabecera tiene el año en una fila y
               Total/Principales/No principales en la siguiente (3 columnas por año);
               Ceuta y Melilla vienen sumadas en una sola fila (se descarta); las
               comunidades uniprovinciales solo vienen como comunidad (se duplican como
               provincia). El último año es provisional.
   - 31205000  Vivienda protegida: calificaciones definitivas (planes estatales y
               autonómicos) por mes desde 2008, España, comunidades y provincias. Se usa
               como «viviendas protegidas terminadas» del año. Fichero XLS de verdad (xlrd).
               Cabecera en dos filas («2008 por meses» / «Ene.»...).

2) INE, Censo de Población y Viviendas 2021 (tablas JAXI «tpx», CSV con separador «;»
   y miles con punto: https://www.ine.es/jaxi/files/tpx/es/csv_bdsc/<id>.csv):
   - 59531  Viviendas según consumo eléctrico (vacías, de bajo consumo, de uso
            esporádico, tramos de kWh, mediana de consumo) por España, comunidad,
            provincia y municipio. Solo trae los municipios que el INE publica (unos
            3.200; los más pequeños no salen por secreto estadístico).
   - 59521  Viviendas por tipo (principal/no principal) y año de construcción del
            edificio, España, comunidades y provincias. Trampa: comunidades y provincias
            van en la misma columna con códigos que se solapan («01 Andalucía» y
            «01 Araba/Álava»): se distinguen por el nombre.
   - 59523  Viviendas principales por régimen de tenencia (propiedad, alquiler, otro)
            y tamaño de municipio, España, comunidades y provincias (misma trampa).

3) INE, Censo de 2011 (API Tempus3, https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/3457):
   viviendas por tipo (principal, secundaria, vacía) por comunidad y provincia.
   Las vacías de 2011 se midieron con otro método (recorrido de campo y encuesta),
   no por consumo eléctrico: no son comparables al pie de la letra con 2021.

4) INE, Encuesta de Condiciones de Vida (API Tempus3): hogares por régimen de tenencia
   (propiedad sin/con hipoteca, alquiler a precio de mercado, alquiler inferior al de
   mercado, cesión), % de hogares, anual desde 2004:
   - 9994   por edad y sexo de la persona de referencia
   - 9995   por nacionalidad de la persona de referencia
   - 76845  por comunidad autónoma

5) INE, Encuesta Continua de Hogares (ECH, 2014-2020, extinguida): número de hogares
   por provincia (miles, muestra acumulada de dos años), PC-Axis 03007 en CSV:
   https://www.ine.es/jaxi/files/_px/es/csv_bdsc/t20/p274/serie/def/p03/l0/03007.csv_bdsc
   Desde 2021 los hogares salen de la Estadística Continua de Población (ya cargada por
   ingestion/demografia.py, mart demografia_hogares). Entre ECH 2020 y ECP 2021 hay un
   salto de método (unos -150.000 hogares): no se encadenan.

6) Eurostat (EU-SILC), JSON-stat, todos los países:
   - ilc_lvho02   población por régimen de tenencia (OWN, OWN_L, OWN_NL, RENT, RENT_MKT,
                  RENT_FR), total y bajo el umbral de pobreza (B_60), hhcomp TOTAL
   - ilc_lvho05a  tasa de hacinamiento (edad TOTAL, sexo T)
   - ilc_lvho07a  tasa de sobrecarga del coste de la vivienda (edad TOTAL, sexo T)
   - ilc_mdes01   incapacidad de mantener la vivienda a una temperatura adecuada

Recursos (replace):
  parquevivienda_parque_mivau        nivel, cod, nombre, anio, viviendas, principales, no_principales
  parquevivienda_protegidas_mivau    nivel, cod, nombre, anio, mes, viviendas
  parquevivienda_censo2021_consumo   nivel, cod, cod_ccaa, cod_prov, nombre, medida, valor
  parquevivienda_censo2021_antiguedad nivel, cod, nombre, tipo, periodo, viviendas
  parquevivienda_censo2021_tenencia  nivel, cod, nombre, regimen, tamano_municipio, viviendas
  parquevivienda_censo2011           nivel, cod, nombre, tipo, anio, viviendas
  parquevivienda_ecv_tenencia        tabla + formato Tempus
  parquevivienda_ech_hogares         cod_prov, nombre, anio, hogares_miles
  parquevivienda_eurostat            dataset, cod_pais_eurostat, anio, grupo, categoria, valor
"""

import csv
import io
import logging
import os
import time
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series
from ingestion.vivienda import _norm, _num
from ingestion.vivienda import _territorio as _territorio_vivienda

log = logging.getLogger(__name__)

CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}
BOLETIN = "https://apps.fomento.gob.es/BoletinOnline2/sedal/{}.XLS"
TPX = "https://www.ine.es/jaxi/files/tpx/es/csv_bdsc/{}.csv"
TEMPUS = "https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/{}?nult=40"
ECH_HOGARES = "https://www.ine.es/jaxi/files/_px/es/csv_bdsc/t20/p274/serie/def/p03/l0/03007.csv_bdsc"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"

CACHE = Path(os.environ.get("PARQUEVIVIENDA_CACHE", Path(__file__).resolve().parents[1] / "data" / "parquevivienda_cache"))

_sesion = requests.Session()


def _territorio(nombre: str):
    """Como ingestion.vivienda._territorio, más la variante «Asturias (Ppdo. de )» del parque."""
    if _norm(nombre).startswith("asturias"):
        return [("ccaa", "03"), ("provincia", "33")]
    return _territorio_vivienda(nombre)


def _descarga(url: str, fichero: str) -> bytes:
    """Descarga con caché en data/parquevivienda_cache y tres reintentos."""
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / fichero
    if ruta.exists() and ruta.stat().st_size > 0:
        return ruta.read_bytes()
    ultimo = None
    for intento in range(3):
        try:
            r = _sesion.get(url, headers=CABECERAS, timeout=300)
            r.raise_for_status()
            ruta.write_bytes(r.content)
            return r.content
        except requests.RequestException as e:  # pragma: no cover - red
            ultimo = e
            log.warning("Fallo al descargar %s (intento %s): %s", url, intento + 1, e)
            time.sleep(5 * (intento + 1))
    raise ultimo


def _filas_libro(contenido: bytes):
    """Filas de la primera hoja de un libro del boletín, sea XLS o XLSX."""
    if contenido[:2] == b"PK":
        import openpyxl

        libro = openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)
        return [list(f) for f in libro.worksheets[0].iter_rows(values_only=True)]
    import xlrd

    hoja = xlrd.open_workbook(file_contents=contenido).sheet_by_index(0)
    return [hoja.row_values(i) for i in range(hoja.nrows)]


def _anio(v):
    if isinstance(v, (int, float)) and 1950 < v < 2100:
        return int(v)
    t = str(v or "").strip()[:4]
    return int(t) if t.isdigit() and 1950 < int(t) < 2100 else None


# ---------------------------------------------------------------------------
# 1) Ministerio: parque de viviendas


def _filas_parque():
    filas = _filas_libro(_descarga(BOLETIN.format("33102000"), "33102000.XLS"))
    fila_anios = next(i for i, f in enumerate(filas[:30]) if sum(1 for v in f if _anio(v)) > 5)
    cab_anios, cab_tipo = filas[fila_anios], filas[fila_anios + 1]
    columnas = {}  # j -> (anio, campo)
    anio = None
    for j, v in enumerate(cab_anios):
        if _anio(v):
            anio = _anio(v)
        t = str(cab_tipo[j] or "").strip().lower() if j < len(cab_tipo) else ""
        if anio and t:
            campo = "viviendas" if t.startswith("total") else "principales" if t.startswith("princ") else "no_principales" if t.startswith("no") else None
            if campo:
                columnas[j] = (anio, campo)
    vistos = set()
    for f in filas[fila_anios + 2:]:
        nombre = str(f[1] or "").strip() if len(f) > 1 else ""
        if not nombre or nombre.startswith("("):
            continue
        territorios = _territorio(nombre)
        if not territorios:
            log.info("Parque: fila sin territorio: %r", nombre)
            continue
        por_anio = {}
        for j, (a, campo) in columnas.items():
            v = _num(f[j]) if j < len(f) else None
            if v is not None:
                por_anio.setdefault(a, {})[campo] = v
        for nivel, cod in territorios:
            for a, valores in por_anio.items():
                if (nivel, cod, a) in vistos:
                    continue
                vistos.add((nivel, cod, a))
                yield {"nivel": nivel, "cod": cod, "nombre": nombre, "anio": a, **valores}


_MESES = {"ene": 1, "feb": 2, "mar": 3, "abr": 4, "may": 5, "jun": 6, "jul": 7, "ago": 8, "sep": 9, "oct": 10, "nov": 11, "dic": 12}


def _filas_protegidas():
    filas = _filas_libro(_descarga(BOLETIN.format("31205000"), "31205000.XLS"))
    fila_anios = next(i for i, f in enumerate(filas[:30]) if sum(1 for v in f if "por meses" in str(v or "")) > 3)
    cab_anios, cab_mes = filas[fila_anios], filas[fila_anios + 1]
    columnas, anio = {}, None
    for j, v in enumerate(cab_anios):
        if _anio(v):
            anio = _anio(v)
        m = _MESES.get(str(cab_mes[j] or "").strip().lower()[:3]) if j < len(cab_mes) else None
        if anio and m:
            columnas[j] = (anio, m)
    vistos = set()
    for f in filas[fila_anios + 2:]:
        nombre = str(f[1] or "").strip() if len(f) > 1 else ""
        territorios = _territorio(nombre) if nombre and not nombre.startswith("(") else []
        for nivel, cod in territorios:
            for j, (a, m) in columnas.items():
                v = _num(f[j]) if j < len(f) else None
                if v is None or (nivel, cod, a, m) in vistos:
                    continue
                vistos.add((nivel, cod, a, m))
                yield {"nivel": nivel, "cod": cod, "nombre": nombre, "anio": a, "mes": m, "viviendas": v}


# ---------------------------------------------------------------------------
# 2) INE: Censo 2021 (tpx)


def _csv_ine(contenido: bytes):
    texto = contenido.decode("utf-8-sig", errors="replace")
    lector = csv.reader(io.StringIO(texto), delimiter=";")
    cabecera = next(lector)
    for fila in lector:
        if fila:
            yield dict(zip(cabecera, fila))


def _num_ine(texto):
    t = str(texto or "").strip()
    if t in ("", ".", "..", "-"):
        return None
    try:
        return float(t.replace(".", "").replace(",", "."))
    except ValueError:
        return None


def _cod_nombre(texto: str):
    t = (texto or "").strip()
    partes = t.split(" ", 1)
    if partes and partes[0].isdigit():
        return partes[0], partes[1] if len(partes) > 1 else ""
    return None, t


# Nombres de comunidad tal como los escribe el INE (para separarlas de las provincias
# con el mismo código en las tablas que mezclan los dos niveles)
_CCAA_INE = {
    "Andalucía": "01", "Aragón": "02", "Asturias, Principado de": "03", "Balears, Illes": "04",
    "Canarias": "05", "Cantabria": "06", "Castilla y León": "07", "Castilla - La Mancha": "08",
    "Cataluña": "09", "Comunitat Valenciana": "10", "Extremadura": "11", "Galicia": "12",
    "Madrid, Comunidad de": "13", "Murcia, Región de": "14", "Navarra, Comunidad Foral de": "15",
    "País Vasco": "16", "Rioja, La": "17", "Ceuta": "18", "Melilla": "19",
}


def _nivel_mixto(texto: str):
    """«Total Nacional» / «01 Andalucía» / «04 Almería» -> (nivel, cod, nombre)."""
    if texto.strip().startswith("Total Nacional"):
        return "pais", "00", "España"
    cod, nombre = _cod_nombre(texto)
    if cod is None:
        return None
    if _CCAA_INE.get(nombre) == cod:
        return "ccaa", cod, nombre
    return "provincia", cod, nombre


def _filas_consumo():
    for d in _csv_ine(_descarga(TPX.format("59531"), "tpx_59531.csv")):
        cod_ccaa, _ = _cod_nombre(d.get("Comunidades y Ciudades Autónomas", ""))
        cod_prov, _ = _cod_nombre(d.get("Provincias", ""))
        cod_mun, nom_mun = _cod_nombre(d.get("Municipios", ""))
        if cod_mun:
            nivel, cod, nombre = "municipio", cod_mun, nom_mun
        elif cod_prov:
            nivel, cod, nombre = "provincia", cod_prov, _cod_nombre(d["Provincias"])[1]
        elif cod_ccaa:
            nivel, cod, nombre = "ccaa", cod_ccaa, _cod_nombre(d["Comunidades y Ciudades Autónomas"])[1]
        else:
            nivel, cod, nombre = "pais", "00", "España"
        yield {
            "nivel": nivel, "cod": cod, "cod_ccaa": cod_ccaa, "cod_prov": cod_prov, "nombre": nombre,
            "medida": d.get("Consumo eléctrico"), "valor": _num_ine(d.get("Total")),
        }


def _filas_antiguedad():
    for d in _csv_ine(_descarga(TPX.format("59521"), "tpx_59521.csv")):
        t = _nivel_mixto(d.get("Comunidad Autónoma y Provincia", ""))
        if not t:
            continue
        yield {
            "nivel": t[0], "cod": t[1], "nombre": t[2], "tipo": d.get("Tipo de vivienda (principal o no)"),
            "periodo": d.get("Año de construcción del edificio"), "viviendas": _num_ine(d.get("Total")),
        }


def _filas_tenencia_censo():
    for d in _csv_ine(_descarga(TPX.format("59523"), "tpx_59523.csv")):
        t = _nivel_mixto(d.get("Comunidad Autónoma y Provincia", ""))
        if not t:
            continue
        yield {
            "nivel": t[0], "cod": t[1], "nombre": t[2], "regimen": d.get("Régimen de tenencia de la vivienda"),
            "tamano_municipio": d.get("Tamaño del municipio"), "viviendas": _num_ine(d.get("Total")),
        }


# ---------------------------------------------------------------------------
# 3) y 4) INE Tempus (Censo 2011 y ECV)


def _tempus(tabla: str):
    import json

    datos = json.loads(_descarga(TEMPUS.format(tabla), f"tempus_{tabla}.json").decode("utf-8"))
    for serie in datos:
        for punto in serie.get("Data", []):
            yield {
                "tabla": tabla, "cod_serie": serie.get("COD"), "serie": serie.get("Nombre"),
                "anyo": punto.get("Anyo"), "valor": punto.get("Valor"), "secreto": punto.get("Secreto"),
            }


_TIPOS_2011 = {"Total viviendas", "Vivienda familiar", "Vivienda principal", "Vivienda no principal",
               "Vivienda secundaria", "Vivienda vacía", "Vivienda colectiva"}


def _filas_censo2011():
    """Censo 2011 (tabla 3457) con nivel y código INE deducidos del nombre de la serie."""
    for d in _tempus("3457"):
        partes = [p.strip() for p in str(d["serie"]).split(". ") if p.strip()]
        nombre = partes[0]
        tipo = next((p for p in partes if p in _TIPOS_2011), None)
        if nombre == "Total Nacional":
            nivel, cod = "pais", "00"
        elif nombre in _CCAA_INE:
            nivel, cod = "ccaa", _CCAA_INE[nombre]
        else:
            provs = [c for n, c in _territorio(nombre) if n == "provincia"]
            if not provs:
                log.warning("Censo 2011: territorio sin código: %r", nombre)
                continue
            nivel, cod = "provincia", provs[0]
        yield {"nivel": nivel, "cod": cod, "nombre": nombre, "tipo": tipo, "anio": d["anyo"], "viviendas": d["valor"]}


# ---------------------------------------------------------------------------
# 5) INE ECH: hogares por provincia 2014-2020


def _filas_ech():
    for d in _csv_ine(_descarga(ECH_HOGARES, "ech_03007.csv")):
        if d.get("Tipo de hogar") != "Total (tipo de hogar)" or d.get("Tamaño del hogar") != "Total":
            continue
        nombre = d.get("Provincias", "").strip()
        if nombre == "Total":
            cod_prov = "00"
        else:
            provs = [c for n, c in _territorio(nombre) if n == "provincia"]
            if not provs:
                log.warning("ECH: provincia sin código: %r", nombre)
                continue
            cod_prov = provs[0]
        yield {"cod_prov": cod_prov, "nombre": nombre, "anio": int(d["periodo"]), "hogares_miles": _num_ine(d.get("Total"))}


# ---------------------------------------------------------------------------
# 6) Eurostat

_EUROSTAT = {
    "ilc_lvho02": "hhcomp=TOTAL&rskpovth=TOTAL&rskpovth=B_60",
    "ilc_lvho05a": "age=TOTAL&sex=T&rskpovth=TOTAL&rskpovth=B_60",
    "ilc_lvho07a": "age=TOTAL&sex=T&rskpovth=TOTAL&rskpovth=B_60",
    "ilc_mdes01": "hhcomp=TOTAL&rskpovth=TOTAL&rskpovth=B_60",
}


def _filas_eurostat():
    import json

    for dataset, filtro in _EUROSTAT.items():
        datos = json.loads(_descarga(f"{EUROSTAT}{dataset}?{filtro}&lang=en", f"eurostat_{dataset}.json").decode("utf-8"))
        for coords, valor in parse_json_stat_series(datos):
            if valor is None:
                continue
            yield {
                "dataset": dataset, "cod_pais_eurostat": coords.get("geo"), "anio": int(coords.get("time")),
                "grupo": coords.get("rskpovth"), "categoria": coords.get("tenure", "TOTAL"), "valor": float(valor),
            }


@dlt.source(name="parquevivienda")
def parquevivienda():
    @dlt.resource(name="parquevivienda_parque_mivau", write_disposition="replace")
    def parque():
        yield from _filas_parque()

    @dlt.resource(name="parquevivienda_protegidas_mivau", write_disposition="replace")
    def protegidas():
        yield from _filas_protegidas()

    @dlt.resource(name="parquevivienda_censo2021_consumo", write_disposition="replace")
    def consumo():
        yield from _filas_consumo()

    @dlt.resource(name="parquevivienda_censo2021_antiguedad", write_disposition="replace")
    def antiguedad():
        yield from _filas_antiguedad()

    @dlt.resource(name="parquevivienda_censo2021_tenencia", write_disposition="replace")
    def tenencia_censo():
        yield from _filas_tenencia_censo()

    @dlt.resource(name="parquevivienda_censo2011", write_disposition="replace")
    def censo2011():
        yield from _filas_censo2011()

    @dlt.resource(name="parquevivienda_ecv_tenencia", write_disposition="replace")
    def ecv():
        for tabla in ("9994", "9995", "76845"):
            yield from _tempus(tabla)

    @dlt.resource(name="parquevivienda_ech_hogares", write_disposition="replace")
    def ech():
        yield from _filas_ech()

    @dlt.resource(name="parquevivienda_eurostat", write_disposition="replace")
    def eurostat():
        yield from _filas_eurostat()

    return [parque, protegidas, consumo, antiguedad, tenencia_censo, censo2011, ecv, ech, eurostat]
