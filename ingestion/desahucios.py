"""Fuente dlt de desahucios, ejecuciones hipotecarias, ocupación ilegal y personas sin hogar
(tema «desahucios»).

1) CGPJ, «Efecto de la crisis en los órganos judiciales» (Sección de Estadística Judicial).
   Página: https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/
           Efecto-de-la-Crisis-en-los-organos-judiciales/
   Un libro Excel por trimestre y otro por año («Datos sobre el efecto de la crisis en los
   organos judiciales 2T-2026- con Microempresas.xlsx», «... - Anual 2025.xlsx»...). Los nombres
   cambian de un trimestre a otro (guiones, «V2», «_revisado», «órganos» con tilde), así que se
   rastrea la página y se clasifican los enlaces por el texto del enlace.
   - Hoja «Resumen» del último libro trimestral: series nacionales trimestrales largas
     (lanzamientos practicados total / por ejecución hipotecaria / por la LAU desde 2013-T1;
     ejecuciones hipotecarias presentadas, lanzamientos recibidos en los servicios comunes y con
     cumplimiento positivo, despidos, monitorios... desde 2007-T1).
   - Hojas «... TSJ» de los libros anuales (2021-último): el dato de cada Tribunal Superior de
     Justicia (= comunidad autónoma; Ceuta va con Andalucía y Melilla también) del año y del
     anterior. Solo están en la web los libros desde 2021, así que la serie por comunidad empieza
     en 2020. Si dos libros dan el mismo año, vale el más reciente.
   - Hoja «Provincias» de los libros anuales: un año por libro (2021-último), 50 provincias sin
     Ceuta ni Melilla.
   - No se carga la hoja «Anexo suspensión lanzamientos» (peticiones de suspensión por especial
     vulnerabilidad, RDL 11/2020): solo aparece desde el libro 4T-2025 y sus dos bloques no llevan
     rótulo.
   Trampas: los lanzamientos de los servicios comunes no cubren todos los partidos judiciales
   (sirven para la evolución, no para el total); el total exhaustivo es el de los juzgados de
   primera instancia, disponible desde 2013-T1. Las variaciones vienen como proporciones
   (-0,06) y no se cargan. robots.txt de poderjudicial.es pide Crawl-delay 5: se espera 5 s
   entre descargas.

2) Ministerio del Interior, Portal Estadístico de Criminalidad (motor JAXI):
     https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/files/_px/es/csv_bdsc/Datos11/l0/11001.csv_bdsc?nocab=1
     (11001 comunidades, 11002 provincias): hechos conocidos de allanamiento de morada y
   usurpación de inmuebles (arts. 202-204 y 245 del Código Penal) juntos, 2010-último año.
   El CSV viene en ISO-8859-15 con miles con punto. Son hechos conocidos (denuncias o
   actuaciones de oficio), no ocupaciones comprobadas.

3) INE, Estadística sobre Ejecuciones Hipotecarias (Registros de la Propiedad), API Tempus3:
     10741  viviendas con ejecución hipotecaria iniciada por titular (persona física/jurídica)
            y comunidad, anual desde 2014
     49281  ejecuciones hipotecarias iniciadas e inscritas por tipo de finca y comunidad
     24468  viviendas habituales de personas físicas con ejecución hipotecaria, total nacional,
            trimestral desde 2014
   Formato Tempus (serie con nombre «Territorio. Categoría. Número.», FK_Periodo 28 = año,
   19-22 = trimestres).

4) INE, Encuesta a las personas sin hogar (2005, 2012, 2022) y Encuesta de centros y servicios
   de atención a personas sin hogar (2018, 2020, 2022, 2024), tablas JAXI por comunidad en CSV
   (https://www.ine.es/jaxi/files/tpx/es/csv_bdsc/<tpx>.csv; ISO-8859-15, miles con punto,
   decimales con coma). La encuesta de personas cuenta a quienes usan centros de alojamiento y
   restauración en municipios de más de 20.000 habitantes: no incluye a quien no usa esos
   servicios. Las comunidades vienen con el código INE delante en 2022 («01 Andalucía»).

5) Eurostat (EU-SILC, JSON-stat):
     ilc_mdes06   retrasos en el pago de la hipoteca o el alquiler (% de la población),
                  hhcomp=TOTAL, total y bajo el umbral de pobreza
     ilc_lvho07c  sobrecarga del coste de la vivienda por régimen de tenencia (% de la población)

Licencias: CGPJ (reutilización con cita, aviso legal de poderjudicial.es); Ministerio del
Interior (reutilización con cita); INE (reutilización libre citando la fuente); Eurostat
(CC BY 4.0).

Recursos (replace):
  desahucios_cgpj_trimestral   serie x año x trimestre, España
  desahucios_cgpj_tsj          indicador x TSJ (comunidad) x año, 2020-
  desahucios_cgpj_provincias   indicador x provincia x año, 2021-
  desahucios_ses_ocupacion     nivel x territorio x año
  desahucios_ine_eh            tabla Tempus x serie x periodo
  desahucios_ine_sinhogar      tabla JAXI x edición x dimensiones
  desahucios_eurostat          dataset x indicador x país x año
"""

import csv
import datetime as dt
import html
import io
import json
import logging
import re
import time
import unicodedata
import urllib.parse

import dlt
import openpyxl
import requests

from ingestion.destino import REPO_ROOT
from ingestion.eurostat import parse_json_stat_series
from ingestion.pensiones import _TERRITORIOS

log = logging.getLogger(__name__)

CGPJ = "https://www.poderjudicial.es"
PAG_CRISIS = (CGPJ + "/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/"
              "Efecto-de-la-Crisis-en-los-organos-judiciales/")
SES = "https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/files/_px/es/csv_bdsc/Datos11/l0/{id}.csv_bdsc?nocab=1"
TEMPUS = "https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/{id}?nult=200"
JAXI = "https://www.ine.es/jaxi/files/tpx/es/csv_bdsc/{id}.csv"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}
CACHE = REPO_ROOT / "data" / "desahucios_cache"

_sesion = requests.Session()
_ultima_cgpj = [0.0]


def _norm(texto) -> str:
    t = unicodedata.normalize("NFKD", str(texto or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z]", "", t)


def _get(url: str, cache: str | None = None, refrescar: bool = False) -> bytes:
    """Descarga con caché en data/desahucios_cache, reintentos y la pausa de 5 s del robots.txt del CGPJ."""
    ruta = CACHE / cache if cache else None
    if ruta and ruta.exists() and not refrescar:
        return ruta.read_bytes()
    es_cgpj = url.startswith(CGPJ)
    ultimo = None
    for intento in range(4):
        if es_cgpj:
            espera = 5 - (time.time() - _ultima_cgpj[0])
            if espera > 0:
                time.sleep(espera)
        try:
            r = _sesion.get(urllib.parse.quote(url, safe=":/?=&%"), headers=CABECERAS, timeout=180)
            if es_cgpj:
                _ultima_cgpj[0] = time.time()
            r.raise_for_status()
            if ruta:
                ruta.parent.mkdir(parents=True, exist_ok=True)
                ruta.write_bytes(r.content)
            return r.content
        except requests.RequestException as e:  # noqa: PERF203
            ultimo = e
            time.sleep(5 * (intento + 1))
    raise ultimo


def _texto(contenido: bytes) -> str:
    try:
        return contenido.decode("utf-8-sig")
    except UnicodeDecodeError:
        return contenido.decode("latin-1")


# Nombres de las fuentes que no están en el diccionario común
_ALIAS = {
    "asturiasprincipado": "asturias", "madridcomunidad": "madrid", "madridcomunidadde": "madrid",
    "navarracomforal": "navarra", "navarracomunidadforalde": "navarra", "murciaregion": "murcia",
    "castillaleon": "castillayleon", "ciudadautonomadeceuta": "ceuta", "ciudadautonomademelilla": "melilla",
    "comunidadvalenciana": "cvalenciana", "baleares": "balears", "valenciavalencia": "valencia",
    "castelloncastello": "castellon", "alicantealacant": "alicante", "balearesislas": "balears",
}


def _territorio(nombre, nivel_preferido: str):
    n = _norm(re.sub(r"^\s*\d+\s+", "", str(nombre or "")))
    if n in ("espana", "total", "totalnacional"):
        return ("pais", "00")
    n = _ALIAS.get(n, n)
    opciones = _TERRITORIOS.get(n)
    if not opciones:
        return None
    for nivel, cod in opciones:
        if nivel == nivel_preferido:
            return (nivel, cod)
    return opciones[0]


# ---------------------------------------------------------------- CGPJ

def _libros_crisis() -> list[tuple[str, str]]:
    """(texto del enlace, href) de los libros «Datos sobre el efecto de la crisis en órganos judiciales»."""
    texto = _get(PAG_CRISIS).decode("utf-8", "ignore")
    salida, vistos = [], set()
    for m in re.finditer(r'<a[^>]+href="(/stfls/ESTADISTICA/FICHEROS/Crisis/[^"]+\.xlsx)[^"]*"[^>]*>(.*?)</a>', texto, re.S):
        href = html.unescape(m.group(1))
        etiqueta = re.sub(r"<[^>]+>|\s+", " ", html.unescape(m.group(2))).strip()
        if href in vistos or "rganos judiciales" not in etiqueta:
            continue
        vistos.add(href)
        salida.append((etiqueta, href))
    return salida


_TRIMESTRES = {"primer": 1, "segundo": 2, "tercer": 3, "cuarto": 4}


def _clasificar(etiqueta: str):
    """('anual', 2025, None) o ('trimestral', 2026, 2) a partir del texto del enlace."""
    m = re.search(r"Anual\s+(20\d\d)", etiqueta)
    if m:
        return "anual", int(m.group(1)), None
    m = re.search(r"(Primer|Segundo|Tercer|Cuarto)\s+Trimestre\s+(20\d\d)", etiqueta, re.I)
    if m:
        return "trimestral", int(m.group(2)), _TRIMESTRES[m.group(1).lower()]
    return None


def _libro(href: str, nombre_cache: str):
    contenido = _get(CGPJ + href, "cgpj/" + nombre_cache)
    return openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)


def _libros(tipo: str):
    """Libros anuales o trimestrales, del más antiguo al más reciente: (anio, trimestre, workbook)."""
    lista = []
    for etiqueta, href in _libros_crisis():
        c = _clasificar(etiqueta)
        if not c or c[0] != tipo:
            continue
        nombre = f"crisis_{c[1]}" + (f"T{c[2]}" if c[2] else "") + ".xlsx"
        lista.append((c[1], c[2] or 0, href, nombre))
    lista.sort()
    for anio, trim, href, nombre in lista:
        yield anio, trim, _libro(href, nombre)


def _hoja_indicador(titulo: str) -> str | None:
    n = _norm(titulo)
    if not n.endswith("tsj") and not n.startswith("verbpos"):
        return None
    if n.startswith("verbpos"):
        return "verbales_ocupacion"
    if "noemp" in n and "concurs" in n:
        return "concursos_pn_no_empresarios"
    tabla = {
        "lanzamientospractictotaltsj": "lanzamientos_practicados",
        "lanzamientosehipotecariatsj": "lanzamientos_eh",
        "lanzamientoslautsj": "lanzamientos_lau",
        "lanzamientosotrostsj": "lanzamientos_otros",
        "ejhipotpresentadostsj": "ejecuciones_hipotecarias",
        "lanzamientosscrecibidostsj": "lanzamientos_sc_recibidos",
        "lanzamientosconcumpptivotsj": "lanzamientos_sc_positivos",
    }
    return tabla.get(n)


def _anio_celda(v):
    if isinstance(v, dt.datetime):
        return v.year
    if isinstance(v, (int, float)) and 1990 < v < 2100 and float(v).is_integer():
        return int(v)
    return None


def _primer_bloque(ws):
    """Primer bloque de una hoja «... TSJ»: fila de años y una fila por TSJ hasta TOTAL."""
    anios = None
    for fila in ws.iter_rows(values_only=True):
        if anios is None:
            cand = [(i, _anio_celda(v)) for i, v in enumerate(fila) if i >= 2 and _anio_celda(v)]
            if cand:
                anios = cand
            continue
        etiqueta = fila[1] if len(fila) > 1 else None
        if not isinstance(etiqueta, str) or not etiqueta.strip():
            continue
        yield etiqueta.strip(), [(a, fila[i] if i < len(fila) else None) for i, a in anios]
        if _norm(etiqueta) == "total":
            return


_COLS_PROV = {
    "totallanzamientospracticados": "lanzamientos_practicados",
    "lanzamientosderivadosehpracticados": "lanzamientos_eh",
    "lanzamientosderivadoslaupracticados": "lanzamientos_lau",
    "restolanzamientopracticados": "lanzamientos_otros",
    "restolanzamientospracticados": "lanzamientos_otros",
    "ejecucioneshipotecariasingresadas": "ejecuciones_hipotecarias",
    "verbalesposesoriosporocupacionilegalviviendasingresados": "verbales_ocupacion",
    "concursospersonasnaturalesnoempresariaspresentados": "concursos_pn_no_empresarios",
    "concursospersonasnaturalesnoempresariospresentados": "concursos_pn_no_empresarios",
}


@dlt.source(name="desahucios")
def desahucios():
    @dlt.resource(name="desahucios_cgpj_trimestral", write_disposition="replace")
    def cgpj_trimestral():
        libros = list(_libros("trimestral"))
        anio_libro, trim_libro, wb = libros[-1]
        ws = next(w for w in wb.worksheets if _norm(w.title) == "resumen")
        cabecera = None
        for fila in ws.iter_rows(values_only=True):
            periodo = fila[1] if len(fila) > 1 else None
            m = re.match(r"^\s*(\d\d)-T([1-4])\s*$", str(periodo or ""))
            if m and cabecera:
                anio, trim = 2000 + int(m.group(1)), int(m.group(2))
                for i, serie in cabecera:
                    v = fila[i] if i < len(fila) else None
                    if isinstance(v, (int, float)):
                        yield {"serie": serie, "anio": anio, "trimestre": trim, "valor": float(v),
                               "libro": f"{anio_libro}-T{trim_libro}"}
                continue
            textos = [(i, v.strip()) for i, v in enumerate(fila) if i >= 2 and isinstance(v, str) and v.strip()]
            if textos and periodo is None:
                cabecera = [(i, t) for i, t in textos if not _norm(t).startswith("evolucion")]

    @dlt.resource(name="desahucios_cgpj_tsj", write_disposition="replace")
    def cgpj_tsj():
        filas = {}
        for anio_libro, _, wb in _libros("anual"):
            for ws in wb.worksheets:
                indicador = _hoja_indicador(ws.title)
                if not indicador:
                    continue
                for etiqueta, valores in _primer_bloque(ws):
                    terr = _territorio(etiqueta, "ccaa")
                    if not terr:
                        log.warning("desahucios: TSJ desconocido %r en %s", etiqueta, ws.title)
                        continue
                    for anio, v in valores:
                        if isinstance(v, (int, float)):
                            # el libro más reciente sustituye al anterior
                            filas[(indicador, terr, anio)] = {
                                "indicador": indicador, "nivel": terr[0], "cod": terr[1], "territorio": etiqueta,
                                "anio": anio, "valor": float(v), "libro": anio_libro}
        yield from filas.values()

    @dlt.resource(name="desahucios_cgpj_provincias", write_disposition="replace")
    def cgpj_provincias():
        for anio_libro, _, wb in _libros("anual"):
            ws = next((w for w in wb.worksheets if _norm(w.title) == "provincias"), None)
            if ws is None:
                continue
            columnas = None
            for fila in ws.iter_rows(values_only=True):
                if columnas is None:
                    if any(isinstance(v, str) and "anzamientos" in v for v in fila):
                        columnas = {i: _COLS_PROV[_norm(v)] for i, v in enumerate(fila)
                                    if isinstance(v, str) and _norm(v) in _COLS_PROV}
                    continue
                etiqueta = fila[1] if len(fila) > 1 else None
                if not isinstance(etiqueta, str) or not etiqueta.strip():
                    continue
                terr = _territorio(etiqueta, "provincia")
                if not terr:
                    log.warning("desahucios: provincia desconocida %r (%s)", etiqueta, anio_libro)
                    continue
                for i, indicador in columnas.items():
                    v = fila[i] if i < len(fila) else None
                    if isinstance(v, (int, float)):
                        yield {"indicador": indicador, "nivel": terr[0], "cod": terr[1], "territorio": etiqueta.strip(),
                               "anio": anio_libro, "valor": float(v)}
                if terr[0] == "pais":
                    break

    @dlt.resource(name="desahucios_ses_ocupacion", write_disposition="replace")
    def ses_ocupacion():
        for tabla, nivel in (("11001", "ccaa"), ("11002", "provincia")):
            texto = _texto(_get(SES.format(id=tabla), f"ses/{tabla}.csv", refrescar=True))
            lector = csv.reader(io.StringIO(texto), delimiter=";")
            next(lector)
            for fila in lector:
                if len(fila) < 3 or not fila[1].strip().isdigit():
                    continue
                if _norm(fila[0]) in ("enelextranjero", "desconocida"):
                    continue
                terr = _territorio(fila[0], nivel)
                if not terr:
                    log.warning("desahucios: territorio SES desconocido %r", fila[0])
                    continue
                valor = fila[2].strip().replace(".", "").replace(",", ".")
                if not valor or valor in ("-", ".."):
                    continue
                yield {"tabla": tabla, "nivel": terr[0], "cod": terr[1], "territorio": fila[0].strip(),
                       "anio": int(fila[1]), "hechos": float(valor)}

    @dlt.resource(name="desahucios_ine_eh", write_disposition="replace")
    def ine_eh():
        for tabla in (10741, 49281, 24468):
            datos = json.loads(_get(TEMPUS.format(id=tabla), f"ine/tempus_{tabla}.json", refrescar=True))
            for serie in datos:
                for d in serie.get("Data", []):
                    if d.get("Valor") is None:
                        continue
                    yield {"tabla": tabla, "serie": serie["Nombre"], "anio": int(d["Anyo"]),
                           "fk_periodo": int(d["FK_Periodo"]), "valor": float(d["Valor"])}

    @dlt.resource(name="desahucios_ine_sinhogar", write_disposition="replace")
    def ine_sinhogar():
        # tpx -> (encuesta, año)
        tablas = {
            54265: ("personas", 2022), 54266: ("personas", 2022), 54267: ("personas", 2022),
            54270: ("personas", 2022), 54271: ("personas", 2022),
            10032: ("personas", 2012), 10033: ("personas", 2012),
            10246: ("personas", 2005), 10247: ("personas", 2005),
            32417: ("centros", 2018), 49499: ("centros", 2020), 59743: ("centros", 2022), 75682: ("centros", 2024),
            32413: ("centros", 2018), 49495: ("centros", 2020), 59739: ("centros", 2022), 75678: ("centros", 2024),
            32412: ("centros", 2018), 49494: ("centros", 2020), 59738: ("centros", 2022), 75677: ("centros", 2024),
        }
        for tpx, (encuesta, anio) in tablas.items():
            texto = _texto(_get(JAXI.format(id=tpx), f"ine/jaxi_{tpx}.csv"))
            filas = list(csv.reader(io.StringIO(texto), delimiter=";"))
            cab = filas[0]
            for f in filas[1:]:
                if len(f) != len(cab):
                    continue
                v = f[-1].strip().replace(".", "").replace(",", ".")
                try:
                    valor = float(v)
                except ValueError:
                    continue
                dims = [x.strip() for x in f[:-1]]
                # la primera dimensión de la EPSH 2022 es «Total Nacional» (fija) y la segunda la comunidad
                if cab[0].strip().lower() == "total nacional":
                    dims = dims[1:]
                    nombres = cab[1:-1]
                else:
                    nombres = cab[:-1]
                territorio = dims[0] or "Total nacional"
                terr = _territorio(territorio, "ccaa")
                yield {"tabla": tpx, "encuesta": encuesta, "anio": anio,
                       "nivel": terr[0] if terr else None, "cod": terr[1] if terr else None,
                       "territorio": territorio,
                       "dim1_nombre": nombres[1].strip() if len(nombres) > 1 else None,
                       "dim1": dims[1] if len(dims) > 1 else None,
                       "dim2_nombre": nombres[2].strip() if len(nombres) > 2 else None,
                       "dim2": dims[2] if len(dims) > 2 else None,
                       "valor": valor}

    @dlt.resource(name="desahucios_eurostat", write_disposition="replace")
    def eurostat():
        consultas = {
            "ilc_mdes06": "ilc_mdes06?lang=EN&hhcomp=TOTAL&unit=PC&rskpovth=TOTAL&rskpovth=B_60",
            "ilc_lvho07c": "ilc_lvho07c?lang=EN&unit=PC",
        }
        for dataset, consulta in consultas.items():
            datos = json.loads(_get(EUROSTAT + consulta, f"eurostat/{dataset}.json", refrescar=True))
            for coords, valor in parse_json_stat_series(datos):
                if valor is None:
                    continue
                indicador = coords.get("rskpovth") or coords.get("tenure")
                yield {"dataset": dataset, "indicador": indicador, "geo": coords["geo"],
                       "anio": int(coords["time"]), "valor": float(valor)}

    return (cgpj_trimestral, cgpj_tsj, cgpj_provincias, ses_ocupacion,
            ine_eh, ine_sinhogar, eurostat)
