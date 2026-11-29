"""Fuente dlt de condiciones de trabajo: accidentes, enfermedades profesionales, huelgas,
convenios colectivos, horas, teletrabajo y sindicación.

1) Ministerio de Trabajo y Economía Social, Anuario de Estadísticas (licencia: reutilización
   libre citando la fuente, aviso legal de mites.gob.es). Un libro Excel por estadística y año:
     https://www.mites.gob.es/es/estadisticas/anuarios/<año>/index.htm   (2014 en adelante)
       -> /ficheros/ministerio/estadisticas/anuarios/<año>/<COD>/<COD>.xls(x)
     https://www.mites.gob.es/estadisticas/ANUARIO<año>/<COD>/<tabla>.xls  (2002-2013, una
       hoja por fichero; el índice es un frameset con JavaScript, así que las rutas se construyen)
   Estadísticas: ATR (accidentes de trabajo), EPR (enfermedades profesionales, CEPROSS),
   HUE (huelgas y cierres patronales), CCT (convenios colectivos).
   Trampas:
   - la numeración de las hojas cambia (ATR-23 en 2014 es ATR-2 desde 2018): las hojas se
     localizan por las palabras de su título, no por su número;
   - cada anuario trae el año y el anterior (o una serie de 10 años en los índices); los datos
     se revisan, así que en dbt se queda la cifra del anuario más reciente;
   - las tablas por gravedad de 2014-2017 solo traen accidentes en jornada; desde 2018 también
     in itinere; la incidencia de mortales por comunidad/sector solo se publica hasta 2017
     (después se calcula en dbt con los mortales y la población afiliada implícita);
   - en el anuario 2025 (avance) no hay libro CCT;
   - huelgas: en los anuarios antiguos los participantes y jornadas van «(Miles)»;
   - el índice del anuario es HTML estático; robots.txt de mites.gob.es no prohíbe nada.
   - www.trabajo.gob.es no resuelve: se usa www.mites.gob.es.

2) Eurostat (licencia CC BY 4.0), API JSON-stat:
   hsw_n2_02 accidentes mortales, hsw_n2_01 no mortales (tasa de incidencia estandarizada por
   100.000 trabajadores, todas las actividades), lfsa_ewhan2 horas efectivas semanales,
   lfsa_ehomp ocupados que trabajan desde casa, lfsa_eppgai parcial involuntaria.

3) OIT, ILOSTAT (CC BY 4.0): STR_DAYS_ECO_RT_A, días no trabajados por huelgas por 1.000
   trabajadores (https://rplumber.ilo.org/data/indicator/?id=STR_DAYS_ECO_RT_A&format=.csv).
   Trampa: un país-año puede venir de varias fuentes y clasificaciones; se elige en dbt.

4) OCDE/AIAS ICTWSS (OCDE, condiciones de uso de la OCDE): DF_TUD afiliación sindical,
   DF_CBC cobertura de la negociación colectiva (sdmx.oecd.org, CSV).

5) INE, Encuesta Trimestral de Coste Laboral (licencia INE: reutilización citando la fuente),
   tabla 6063: tiempo de trabajo por trabajador y mes por comunidad autónoma (API Tempus3).

Recursos (replace):
  condiciones_anuario_atr     accidentes: cifras e índices por territorio y sector
  condiciones_anuario_epr     enfermedades profesionales (total e incidencia por comunidad)
  condiciones_anuario_hue     huelgas: número, participantes, jornadas no trabajadas
  condiciones_anuario_cct     convenios: trabajadores, subida pactada, jornada pactada
  condiciones_eurostat        indicadores de Eurostat (formato largo)
  condiciones_ilo_huelgas     OIT, días no trabajados por 1.000 trabajadores
  condiciones_ocde_sindicatos OCDE, afiliación y cobertura
  condiciones_ine_etcl        INE ETCL tiempo de trabajo por comunidad (trimestral)
"""

import csv
import io
import json
import logging
import re
import ssl
import time
import unicodedata
from pathlib import Path

import dlt
import openpyxl
import requests
import xlrd

from ingestion.pensiones import _TERRITORIOS

log = logging.getLogger(__name__)

MITES = "https://www.mites.gob.es"
URL_INTERMEDIO_FNMT = "http://www.cert.fnmt.es/certs/ACCOMP.crt"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
CACHE = Path(__file__).resolve().parent.parent / "data" / "condiciones_cache"
PRIMER_ANUARIO_NUEVO = 2014
PRIMER_ANUARIO_ANTIGUO = 2002

_sesion = requests.Session()

TERRITORIOS = dict(_TERRITORIOS)
TERRITORIOS.update({
    "madridcomunidadde": [("ccaa", "13"), ("provincia", "28")],
    "navarracforalde": [("ccaa", "15"), ("provincia", "31")],
    "navarracomunidadforalde": [("ccaa", "15"), ("provincia", "31")],
    "cvalenciana": [("ccaa", "10")],
})

SECTORES = {"total": "Total", "agrario": "Agrario", "industria": "Industria",
            "construccion": "Construcción", "servicios": "Servicios"}


def _norm(texto) -> str:
    t = unicodedata.normalize("NFKD", str(texto or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z]", "", t)


def _txt(texto) -> str:
    t = unicodedata.normalize("NFKD", str(texto or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"\s+", " ", t)


def _ca_bundle() -> str:
    """certifi + el intermedio de la FNMT (AC Componentes Informáticos) que www.mites.gob.es
    no envía en el saludo TLS. La verificación TLS se mantiene."""
    destino = CACHE / "ca_bundle_fnmt.pem"
    if not destino.exists():
        import certifi
        CACHE.mkdir(parents=True, exist_ok=True)
        der = requests.get(URL_INTERMEDIO_FNMT, headers=CABECERAS, timeout=60).content
        pem = ssl.DER_cert_to_PEM_cert(der) if not der.startswith(b"-----") else der.decode()
        destino.write_text(open(certifi.where(), encoding="utf-8").read() + "\n" + pem, encoding="utf-8")
    return str(destino)


def _descargar(url: str, nombre: str, refrescar: bool = False) -> bytes | None:
    """Descarga con caché en data/condiciones_cache y reintentos. None si no existe."""
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if ruta.exists() and ruta.stat().st_size > 0 and not refrescar:
        return ruta.read_bytes()
    for intento in range(4):
        try:
            verify = _ca_bundle() if url.startswith(MITES) else True
            r = _sesion.get(url, headers=CABECERAS, timeout=180, allow_redirects=False, verify=verify)
            if r.status_code in (301, 302, 404):
                return None
            r.raise_for_status()
            ruta.write_bytes(r.content)
            return r.content
        except requests.RequestException as e:  # pragma: no cover - red
            log.warning("Fallo %s (%s), reintento %s", url, e, intento + 1)
            time.sleep(5 * (intento + 1))
    raise RuntimeError(f"No se pudo descargar {url}")


# ---------------------------------------------------------------------------
# Lectura de libros del anuario

def _hojas(contenido: bytes, nombre: str):
    """[(nombre_hoja, filas)] de un .xls o .xlsx."""
    if nombre.endswith(".xlsx"):
        wb = openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)
        return [(ws.title, [list(r) for r in ws.iter_rows(values_only=True)]) for ws in wb.worksheets]
    wb = xlrd.open_workbook(file_contents=contenido)
    return [(ws.name, [ws.row_values(i) for i in range(ws.nrows)]) for ws in wb.sheets()]


def _titulo(filas) -> str:
    return _txt(" ".join(str(c) for f in filas[:6] for c in f if isinstance(c, str)))


def _num(c):
    if isinstance(c, bool) or c is None:
        return None
    if isinstance(c, (int, float)):
        return float(c)
    s = str(c).strip().replace(".", "").replace(",", ".")
    try:
        return float(s)
    except ValueError:
        return None


def _anio_celda(c):
    """Año de una celda de cabecera (2024, 2024.0, '2024(*)'); None si no lo es."""
    if isinstance(c, (int, float)) and not isinstance(c, bool) and 1980 <= c <= 2035 and float(c).is_integer():
        return int(c), False
    m = re.fullmatch(r"\s*((?:19|20)\d\d)(?:\.0)?\s*(\(\s*\*\s*\))?\s*", str(c or ""))
    if m:
        return int(m.group(1)), bool(m.group(2))
    return None


def _cabeceras(filas, max_fila=14):
    """Localiza la fila de años y las filas de etiquetas por encima.

    Devuelve (fila_datos_desde, {col: (anio, provisional)}, [ {col: etiqueta} ... ])."""
    fila_anios, anios = None, {}
    for i, f in enumerate(filas[:max_fila]):
        a = {j: _anio_celda(c) for j, c in enumerate(f)}
        a = {j: v for j, v in a.items() if v}
        otros = [c for j, c in enumerate(f) if j not in a and not isinstance(c, str) and _num(c) is not None]
        if a and not otros and (len(a) >= 2 or i > 3):
            fila_anios, anios = i, a
            break
    etiquetas = []
    hasta = fila_anios if fila_anios is not None else max_fila
    for f in filas[3:hasta]:
        d = {j: _txt(c).strip() for j, c in enumerate(f) if isinstance(c, str) and c.strip() and j > 0}
        if d:
            etiquetas.append(d)
    return (fila_anios + 1 if fila_anios is not None else None), anios, etiquetas


def _a_la_izquierda(d: dict, j: int):
    cols = [k for k in d if k <= j]
    return d[max(cols)] if cols else None


def _etiqueta_fila(f):
    """Texto de las celdas de texto antes del primer número."""
    partes = []
    for c in f:
        if _num(c) is not None and not isinstance(c, str):
            break
        if isinstance(c, str) and c.strip():
            partes.append(c.strip())
    return " ".join(partes)


# ---------------------------------------------------------------------------
# ATR: accidentes de trabajo

def _clase_atr(t: str):
    """Tipo de tabla ATR según su título (texto normalizado)."""
    if "reca" in t or "sexo" in t or "frecuencia" in t or "duracion" in t:
        return None
    por_terr = "comunidad autonoma" in t and "segun sector" not in t
    por_sector = ("por sector" in t or "sector y" in t) and "comunidad" not in t
    if "gravedad" in t and (por_terr or por_sector):
        return ("gravedad_", "territorio" if por_terr else "sector")
    if "incidencia" in t and "itinere" not in t.split("incidencia")[1][:80] and (por_terr or por_sector):
        base = "incidencia_mortal_" if "mortal" in t else "incidencia_"
        return (base, "territorio" if por_terr else "sector")
    return None


def _medida_gravedad(etqs: list, j: int):
    ambito, medida = "jornada", None
    for d in etqs:
        e = _a_la_izquierda(d, j)
        if not e:
            continue
        n = _norm(e)
        if n.startswith("enjornada"):
            ambito = "jornada"
        elif n.startswith("initinere"):
            ambito = "itinere"
        for m in ("total", "leves", "graves", "mortales"):
            if n.startswith(m):
                medida = m
    return ambito, medida


def _destinos(etiqueta: str, dim: str):
    n = _norm(etiqueta)
    if dim == "sector":
        return [("sector", SECTORES[n])] if n in SECTORES else []
    if n == "total":
        return [("pais", "00")]
    return TERRITORIOS.get(n, [])


def _parse_atr(anuario: int, hoja: str, filas):
    if _norm(hoja).startswith(("indice", "ndice", "fuentes")):
        return
    t = _titulo(filas)
    clase = _clase_atr(t)
    if not clase:
        return
    base, dim = clase
    desde, anios, etqs = _cabeceras(filas)
    anio_unico = None
    m = re.search(r"ano ((?:19|20)\d\d)", _txt(" ".join(str(c) for f in filas[:8] for c in f if isinstance(c, str))))
    if m:
        anio_unico = int(m.group(1))
    if desde is None:  # tablas sin fila de años («Año 2018»)
        for i, f in enumerate(filas[:14]):
            if any(_norm(c).startswith("leves") for c in f if isinstance(c, str)):
                desde = i + 1
        if desde is None or anio_unico is None:
            return
        etqs = [{j: _txt(c).strip() for j, c in enumerate(f) if isinstance(c, str) and c.strip() and j > 0}
                for f in filas[3:desde]]
    vistos = set()
    for f in filas[desde:]:
        etiqueta = _etiqueta_fila(f)
        if not etiqueta:
            continue
        for nivel, cod in _destinos(etiqueta, dim):
            for j, c in enumerate(f):
                v = _num(c) if not isinstance(c, str) else None
                if v is None:
                    continue
                anio, prov = anios.get(j, (anio_unico, False)) if anios else (anio_unico, False)
                if anio is None:
                    continue
                if base == "gravedad_":
                    ambito, medida = _medida_gravedad(etqs, j)
                    if medida is None:
                        continue
                else:
                    ambito, medida = "jornada", base.rstrip("_")
                clave = (nivel, cod, anio, ambito, medida)
                if clave in vistos:
                    continue
                vistos.add(clave)
                yield {"anuario": anuario, "hoja": hoja, "dimension": dim, "etiqueta": etiqueta.strip(),
                       "nivel": nivel, "cod": cod, "anio": anio, "ambito": ambito, "medida": medida,
                       "valor": v}


# ---------------------------------------------------------------------------
# Huelgas (HUE-1), convenios (CCT), enfermedades profesionales (EPR)

def _columnas_absolutas(filas, desde_cab):
    """Columnas de año antes del bloque «VARIACIONES»."""
    desde, anios, etqs = _cabeceras(filas, desde_cab)
    corte = None
    for d in etqs:
        for j, e in d.items():
            if e.startswith("variaciones"):
                corte = j if corte is None else min(corte, j)
    return desde, {j: a for j, a in anios.items() if corte is None or j < corte}


def _parse_hue1(anuario: int, filas):
    desde, anios = _columnas_absolutas(filas, 16)
    if desde is None:
        return
    vistos = set()
    pendiente = ""
    for f in filas[desde:]:
        etiqueta = _etiqueta_fila(f)
        n = _norm(etiqueta)
        valores = {j: _num(c) for j, c in enumerate(f) if j in anios and not isinstance(c, str)}
        valores = {j: v for j, v in valores.items() if v is not None}
        if not valores:
            pendiente = n
            continue
        if n.startswith("huelgas"):
            medida = "huelgas"
        elif n.startswith("participantes") or (n.startswith("trabajadores") and "participantes" in n):
            medida = "participantes"
        elif n.startswith("notrabajadas") or (pendiente.startswith("jornadas") and n.startswith("notrab")):
            medida = "jornadas_no_trabajadas"
        else:
            pendiente = n
            continue
        factor = 1000.0 if "miles" in n else 1.0
        for j, v in valores.items():
            anio, prov = anios[j]
            if (medida, anio) in vistos:
                continue
            vistos.add((medida, anio))
            yield {"anuario": anuario, "anio": anio, "medida": medida, "valor": v * factor}
        pendiente = n


_MEDIDAS_CCT = [("convenios", "convenios"), ("empresas", "empresas"), ("trabajadores", "trabajadores"),
                ("aumentosalarialpactado", "variacion_pactada"), ("variacionsalarialmediapactada", "variacion_pactada"),
                ("aumentosalarialrevisado", "variacion_revisada"), ("variacionsalarialmediarevisada", "variacion_revisada"),
                ("jornadamedia", "jornada_media")]


def _medida_cct(texto):
    n = _norm(texto)
    for clave, medida in _MEDIDAS_CCT:
        if n.startswith(clave):
            return medida
    return None


def _parse_cct_antiguo(anuario: int, filas):
    """ANUARIO2002-2012 cct01: fila TOTAL; columnas medida x año."""
    desde, anios, etqs = _cabeceras(filas)
    if desde is None:
        return
    for f in filas[desde:]:
        if _norm(_etiqueta_fila(f)) != "total":
            continue
        for j, c in enumerate(f):
            v = _num(c) if not isinstance(c, str) else None
            if v is None or j not in anios:
                continue
            medida = None
            for d in etqs:
                e = _a_la_izquierda(d, j)
                if e and _medida_cct(e):
                    medida = _medida_cct(e)
            if medida:
                anio, prov = anios[j]
                yield {"anuario": anuario, "anio": anio, "provisional": prov, "medida": medida, "valor": v}
        break


def _parse_cct_nuevo(anuario: int, filas):
    """CCT-5 (2013 en adelante): filas medida, columnas del bloque TOTAL por año."""
    desde, anios, etqs = _cabeceras(filas)
    if desde is None:
        return
    total = {j: a for j, a in anios.items()
             if any((_a_la_izquierda(d, j) or "").startswith("total") for d in etqs)}
    en_total, leidas = False, 0
    for f in filas[desde:]:
        etiqueta = _etiqueta_fila(f)
        n = _norm(etiqueta)
        if not en_total:
            if n in ("total", "totalconvenios"):
                en_total, medida = True, "convenios"
            else:
                continue
        elif n.startswith("conveniosde") or (not n and leidas):
            break
        elif not n:
            continue
        else:
            medida = _medida_cct(etiqueta) or ("variacion_pactada" if n.startswith("variacionsalarialmedia") else None)
        if not medida:
            continue
        for j, (anio, prov) in total.items():
            v = _num(f[j]) if j < len(f) and not isinstance(f[j], str) else None
            if v is not None:
                leidas += 1
                yield {"anuario": anuario, "anio": anio, "provisional": prov, "medida": medida, "valor": v}


def _parse_epr(anuario: int, hoja: str, filas):
    if _norm(hoja).startswith(("indice", "ndice", "fuentes")):
        return
    t = _titulo(filas)
    if "con baja" in t and "sin baja" in t:  # EPR-1
        desde, anios = _columnas_absolutas(filas, 14)
        if desde is None:
            return
        for f in filas[desde:]:
            n = _norm(_etiqueta_fila(f))
            medida = {"enfermedadesprofesionales": "total", "conbaja": "con_baja", "sinbaja": "sin_baja"}.get(n)
            if not medida:
                continue
            for j, (anio, prov) in anios.items():
                v = _num(f[j]) if j < len(f) and not isinstance(f[j], str) else None
                if v is not None:
                    yield {"anuario": anuario, "nivel": "pais", "cod": "00", "anio": anio,
                           "medida": medida, "valor": v}
    elif "incidencia" in t and "comunidad" in t:  # EPR-8
        desde, anios, etqs = _cabeceras(filas)
        if desde is None:
            return
        cols = {j: a for j, a in anios.items()
                if all("normalizado" not in (_a_la_izquierda(d, j) or "") for d in etqs)}
        for f in filas[desde:]:
            for nivel, cod in _destinos(_etiqueta_fila(f), "territorio"):
                if nivel == "provincia":
                    continue
                for j, (anio, prov) in cols.items():
                    v = _num(f[j]) if j < len(f) and not isinstance(f[j], str) else None
                    if v is not None:
                        yield {"anuario": anuario, "nivel": nivel, "cod": cod, "anio": anio,
                               "medida": "incidencia", "valor": v}


def _libros_anuario(codigo: str):
    """(anuario, nombre_fichero, contenido) de los anuarios nuevos (2014 en adelante)."""
    anio = PRIMER_ANUARIO_NUEVO
    while True:
        indice = _descargar(f"{MITES}/es/estadisticas/anuarios/{anio}/index.htm", f"indice_{anio}.htm",
                            refrescar=anio >= time.localtime().tm_year - 1)
        if indice is None:
            break
        m = re.search(rf"anuarios/{anio}/{codigo}/[^\"']+\.xlsx?", indice.decode("latin-1"))
        if m:
            nombre = f"anuario_{anio}_{codigo}.{m.group(0).rsplit('.', 1)[1]}"
            contenido = _descargar(f"{MITES}/ficheros/ministerio/estadisticas/{m.group(0)}", nombre,
                                   refrescar=anio >= time.localtime().tm_year - 1)
            if contenido:
                yield anio, nombre, contenido
        anio += 1


def _libro_antiguo(anio: int, ruta: str, nombre: str):
    return _descargar(f"{MITES}/estadisticas/ANUARIO{anio}/{ruta}", nombre)


# ---------------------------------------------------------------------------

@dlt.source(name="condiciones")
def condiciones():
    @dlt.resource(name="condiciones_anuario_atr", write_disposition="replace")
    def anuario_atr():
        for anuario, nombre, contenido in _libros_anuario("ATR"):
            filas = []
            for hoja, rows in _hojas(contenido, nombre):
                filas.extend(_parse_atr(anuario, hoja, rows))
            log.info("ATR %s: %s filas", anuario, len(filas))
            yield filas

    @dlt.resource(name="condiciones_anuario_epr", write_disposition="replace")
    def anuario_epr():
        for anuario, nombre, contenido in _libros_anuario("EPR"):
            for hoja, rows in _hojas(contenido, nombre):
                yield list(_parse_epr(anuario, hoja, rows))

    @dlt.resource(name="condiciones_anuario_hue", write_disposition="replace")
    def anuario_hue():
        for anio in range(PRIMER_ANUARIO_ANTIGUO, PRIMER_ANUARIO_NUEVO):
            contenido = _libro_antiguo(anio, "HUE/hue01.xls", f"anuario_{anio}_HUE01.xls")
            if contenido:
                for hoja, rows in _hojas(contenido, "x.xls"):
                    yield list(_parse_hue1(anio, rows))
        for anuario, nombre, contenido in _libros_anuario("HUE"):
            for hoja, rows in _hojas(contenido, nombre):
                if re.fullmatch(r"hue-?0?1", hoja.strip().lower()):
                    yield list(_parse_hue1(anuario, rows))

    @dlt.resource(name="condiciones_anuario_cct", write_disposition="replace")
    def anuario_cct():
        for anio in range(PRIMER_ANUARIO_ANTIGUO, 2013):
            contenido = _libro_antiguo(anio, "CCT/cct01.xls", f"anuario_{anio}_CCT01.xls")
            if contenido:
                for hoja, rows in _hojas(contenido, "x.xls"):
                    yield list(_parse_cct_antiguo(anio, rows))
        contenido = _libro_antiguo(2013, "CCT/cct05.xls", "anuario_2013_CCT05.xls")
        if contenido:
            for hoja, rows in _hojas(contenido, "x.xls"):
                yield list(_parse_cct_nuevo(2013, rows))
        for anuario, nombre, contenido in _libros_anuario("CCT"):
            for hoja, rows in _hojas(contenido, nombre):
                if "ano de firma" in _titulo(rows):
                    yield list(_parse_cct_nuevo(anuario, rows))

    @dlt.resource(name="condiciones_eurostat", write_disposition="replace")
    def eurostat():
        consultas = [
            ("hsw_n2_02", "unit=RT_INC&nace_r2=TOTAL", "mortales_por_100k", None),
            ("hsw_n2_01", "unit=RT_INC&nace_r2=TOTAL&sex=T", "no_mortales_por_100k", None),
            ("lfsa_ewhan2", "nace_r2=TOTAL&wstatus=EMP&worktime=TOTAL&age=Y15-64&sex=T", "horas_semana", None),
            ("lfsa_ewhan2", "nace_r2=TOTAL&wstatus=EMP&worktime=FT&age=Y15-64&sex=T", "horas_semana_completa", None),
            ("lfsa_ehomp", "unit=PC&sex=T&age=Y15-64&wstatus=EMP&frequenc=USU", "teletrabajo_habitual_pct", None),
            ("lfsa_ehomp", "unit=PC&sex=T&age=Y15-64&wstatus=EMP&frequenc=SMT", "teletrabajo_ocasional_pct", None),
            ("lfsa_eppgai", "unit=PC&sex=T&age=Y15-64", "parcial_involuntaria_pct", None),
        ]
        from ingestion.eurostat import parse_json_stat_series
        for dataset, filtros, indicador, _ in consultas:
            contenido = _descargar(f"{EUROSTAT}{dataset}?{filtros}&lang=EN",
                                   f"eurostat_{indicador}.json", refrescar=True)
            datos = json.loads(contenido)
            yield [{"dataset": dataset, "indicador": indicador, "geo": c["geo"], "anio": int(c["time"]),
                    "valor": v} for c, v in parse_json_stat_series(datos) if v is not None]

    @dlt.resource(name="condiciones_ilo_huelgas", write_disposition="replace")
    def ilo_huelgas():
        contenido = _descargar("https://rplumber.ilo.org/data/indicator/?id=STR_DAYS_ECO_RT_A&format=.csv",
                               "ilo_str_days_rt.csv", refrescar=True)
        filas = []
        for f in csv.DictReader(io.StringIO(contenido.decode("utf-8-sig"))):
            if not f["classif1"].endswith("_TOTAL") or not f["obs_value"]:
                continue
            filas.append({"ref_area": f["ref_area"], "fuente": f["source"], "clasificacion": f["classif1"],
                          "anio": int(f["time"]), "valor": float(f["obs_value"])})
        yield filas

    @dlt.resource(name="condiciones_ocde_sindicatos", write_disposition="replace")
    def ocde_sindicatos():
        for flujo in ("DF_TUD", "DF_CBC"):
            contenido = _descargar(
                f"https://sdmx.oecd.org/public/rest/data/OECD.ELS.SAE,DSD_TUD_CBC@{flujo},1.0/all?format=csvfilewithlabels",
                f"ocde_{flujo}.csv", refrescar=True)
            filas = []
            for f in csv.DictReader(io.StringIO(contenido.decode("utf-8-sig"))):
                if f.get("OBS_VALUE"):
                    filas.append({"flujo": flujo, "ref_area": f["REF_AREA"], "medida": f["MEASURE"],
                                  "medida_nombre": f["Measure"], "anio": int(f["TIME_PERIOD"]),
                                  "valor": float(f["OBS_VALUE"])})
            yield filas

    @dlt.resource(name="condiciones_ine_etcl", write_disposition="replace")
    def ine_etcl():
        contenido = _descargar("https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/6063?nult=200",
                               "ine_6063.json", refrescar=True)
        medidas = {"horaspactadas": "horas_pactadas", "horaspagadas": "horas_pagadas",
                   "horasefectivas": "horas_efectivas", "horasnotrabajadas": "horas_no_trabajadas",
                   "horasextrasportrabajador": "horas_extra"}
        filas = []
        for serie in json.loads(contenido):
            partes = [p.strip() for p in serie["Nombre"].split(". ") if p.strip()]
            normas = [_norm(p) for p in partes]
            if "ambasjornadas" not in normas or not any(n.startswith("industriaconstruccionyservicios") for n in normas):
                continue
            medida = next((medidas[n] for n in normas if n in medidas), None)
            territorio = partes[0] if not normas[0].startswith("industria") else "Total Nacional"
            if "totalnacional" in normas:
                territorio = "Total Nacional"
            if medida is None:
                continue
            for d in serie["Data"]:
                if d.get("Valor") is None:
                    continue
                trimestre = {19: 1, 20: 2, 21: 3, 22: 4}.get(d["FK_Periodo"])
                if trimestre is None:
                    continue
                filas.append({"territorio": territorio, "medida": medida, "anio": d["Anyo"],
                              "trimestre": trimestre, "valor": d["Valor"]})
        yield filas

    return (anuario_atr, anuario_epr, anuario_hue, anuario_cct, eurostat, ilo_huelgas,
            ocde_sindicatos, ine_etcl)
