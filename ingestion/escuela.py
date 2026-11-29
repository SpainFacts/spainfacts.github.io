"""Fuente dlt `escuela`: la escuela por dentro (aulas, profesorado, repetición y resultados).

Cuatro familias de fuentes, todas oficiales y de descarga directa:

  escuela_educabase   Ministerio de Educación, Formación Profesional y Deportes, EDUCAbase
                      (tablas PC-Axis de descarga directa,
                      https://estadisticas.educacion.gob.es/EducaJaxiPx/files/_px/es/px/<ruta>.px?nocab=1).
                      Series por comunidad autónoma y curso: tasas de idoneidad (8, 10, 12, 14 y 15
                      años), tasa de repetidores (primaria, ESO, bachillerato) por titularidad, tasa
                      bruta de graduado en ESO, tasa neta de escolarización 0-2 años, alumnado por
                      unidad (grupo) por etapa y titularidad, profesorado y alumnos por profesor por
                      titularidad, % de profesoras, alumnado de régimen general por titularidad,
                      gasto público en instituciones no universitarias por administración y gasto en
                      conciertos (Estadística del Gasto Público en Educación). Además, la tabla
                      anual «Profesorado por titularidad, comunidad, sexo y edad» de cada curso
                      (resultados detallados), que se busca por título en el índice de cada curso.
                      Licencia: reutilización libre citando la fuente (aviso legal del Ministerio).
                      Trampas: el servidor contesta 200 con HTML cuando el .px no existe (se comprueba
                      la cabecera AXIS-VERSION); los nombres de comunidad llevan llamadas «(1)», «(2)»;
                      el último curso puede ser avance «(*)»; los periodos de las series de
                      profesorado son «2024-2025» y los de alumnado «2024-25».
  escuela_pisa        INEE (Ministerio de Educación), informes españoles de PISA en PDF:
                      PISA 2022 Informe español (https://www.libreria.educacion.gob.es/ebook/184935/free_download):
                        Cuadro 2.1 (media en matemáticas de países y comunidades), tablas 3.1.b, 3.2.b y
                        3.3.b (medias en matemáticas, lectura y ciencias por sexo, condición de
                        inmigrante y titularidad del centro, por comunidad);
                      PISA 2018 Informe español (https://www.libreria.educacion.gob.es/ebook/173777/free_download):
                        Cuadros 2.1 y 2.2 (medias en matemáticas y ciencias de países y comunidades;
                        la lectura de España en 2018 no se publicó por anomalías).
                      Trampas: las figuras por comunidad (niveles de rendimiento, ISEC) son imágenes
                      y no se pueden leer; en los cuadros la columna izquierda tiene «Territorio
                      (media)» (2022) o «media Territorio» (2018) y el resto de la fila son los
                      territorios sin diferencia significativa: se lee solo la columna izquierda
                      (x0 < 200 puntos). El PDF de 2022 pesa 123 MB: se guarda en caché.
                      La OCDE (oecd.org) contesta 403 a los robots, por eso no se usan sus tablas
                      regionales (Annex B2) y se leen los informes del INEE.
  escuela_eurostat    Eurostat (API JSON-stat): educ_uoe_perp04 (alumnos por docente por nivel CINE),
                      educ_uoe_perp01 (docentes por edad y sexo), ilc_caindformal (niños menores de
                      3 años en educación infantil formal por horas). Licencia CC BY 4.0.
  escuela_ocde        OCDE, Education at a Glance, API SDMX (https://sdmx.oecd.org/public/rest/data/...):
                      salarios reglamentarios del profesorado de centros públicos (DSD_EAG_SAL_STA@DF_TCH),
                      horas lectivas reglamentarias (DSD_EAG_WT@DF_STA_TCH) y alumnos por clase
                      (DSD_EAG_UOE_NON_FIN_PERS@DF_UOE_NF_PERS_CLS). Licencia CC BY 4.0 (OCDE).
                      Trampas: en los salarios no hay TIME_PERIOD, el año va en REF_PERIOD; el CSV
                      llega con cabeceras y valores «CÓDIGO: etiqueta» y se recortan al código.
"""

import csv
import io
import logging
import re
import time
from pathlib import Path

import dlt
import requests

from ingestion.educacion_privada import _celdas, parse_px
from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

REPO = Path(__file__).resolve().parent.parent
CACHE = REPO / "data" / "escuela_cache"
UA = {"User-Agent": "spainfacts.org; datos abiertos"}
EDUCA = "https://estadisticas.educacion.gob.es/EducaJaxiPx/files/_px/es/px/"
INDICE = "https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path={}&file=pcaxis&l=s0"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
OCDE = "https://sdmx.oecd.org/public/rest/data/OECD.EDU.IMEP,{}/all"

PDF_PISA = {
    2022: ("https://www.libreria.educacion.gob.es/ebook/184935/free_download", "pisa2022_informe_espanol.pdf"),
    2018: ("https://www.libreria.educacion.gob.es/ebook/173777/free_download", "pisa2018_informe_espanol.pdf"),
}

GEOS_UE = ["ES", "EU27_2020", "DE", "FR", "IT", "PT", "FI", "NL", "PL", "SE", "IE", "EE"]
GEOS_OCDE = {"ESP", "DEU", "FRA", "ITA", "PRT", "FIN", "NLD", "POL", "SWE", "IRL", "EST", "OECD", "EU25"}

# Tablas de series de EDUCAbase: id -> (ruta del .px, indicador)
SERIES = {
    "idoneidad_08": ("no-universitaria/alumnado/matriculado/series/gen-idoneidad/l0/idoneidad_01.px", "idoneidad_8"),
    "idoneidad_10": ("no-universitaria/alumnado/matriculado/series/gen-idoneidad/l0/idoneidad_02.px", "idoneidad_10"),
    "idoneidad_12": ("no-universitaria/alumnado/matriculado/series/gen-idoneidad/l0/idoneidad_03.px", "idoneidad_12"),
    "idoneidad_14": ("no-universitaria/alumnado/matriculado/series/gen-idoneidad/l0/idoneidad_04.px", "idoneidad_14"),
    "idoneidad_15": ("no-universitaria/alumnado/matriculado/series/gen-idoneidad/l0/idoneidad_05.px", "idoneidad_15"),
    "repetidores_primaria": ("no-universitaria/alumnado/matriculado/series/gen-repetidores/l0/repetidores_01.px", "repetidores_primaria"),
    "repetidores_eso": ("no-universitaria/alumnado/matriculado/series/gen-repetidores/l0/repetidores_03.px", "repetidores_eso"),
    "repetidores_bachillerato": ("no-universitaria/alumnado/matriculado/series/gen-repetidores/l0/repetidores_05.px", "repetidores_bachillerato"),
    "graduado_eso": ("no-universitaria/alumnado/resultados/series/alumnado/l0/series_1_03.px", "graduado_eso_tasa_bruta"),
    "escolar_0": ("no-universitaria/alumnado/matriculado/series/gen-escolar/l0/escolar_03.px", "escolarizacion_0"),
    "escolar_1": ("no-universitaria/alumnado/matriculado/series/gen-escolar/l0/escolar_04.px", "escolarizacion_1"),
    "escolar_0_2": ("no-universitaria/alumnado/matriculado/series/gen-escolar/l0/escolar_05.px", "escolarizacion_0_2"),
    "escolar_2": ("no-universitaria/alumnado/matriculado/series/gen-escolar/l0/escolar_06.px", "escolarizacion_2"),
    "unidad_infantil1": ("no-universitaria/centros/centrosyunid/series/unidades/l0/series_2_02.px", "alumnos_unidad_infantil_1"),
    "unidad_infantil2": ("no-universitaria/centros/centrosyunid/series/unidades/l0/series_2_03.px", "alumnos_unidad_infantil_2"),
    "unidad_primaria": ("no-universitaria/centros/centrosyunid/series/unidades/l0/series_2_04.px", "alumnos_unidad_primaria"),
    "unidad_eso": ("no-universitaria/centros/centrosyunid/series/unidades/l0/series_2_06.px", "alumnos_unidad_eso"),
    "unidad_bachillerato": ("no-universitaria/centros/centrosyunid/series/unidades/l0/series_2_07.px", "alumnos_unidad_bachillerato"),
    "profesorado": ("no-universitaria/profesorado/estadistica/series/l0/series03.px", "profesorado"),
    "profesorado_mujeres": ("no-universitaria/profesorado/estadistica/series/l0/series06.px", "profesorado_mujeres_pct"),
    "alumnos_profesor": ("no-universitaria/profesorado/estadistica/series/l0/series07.px", "alumnos_por_profesor"),
    "alumnado": ("no-universitaria/alumnado/matriculado/series/AlumnadoGen/l0/alumnado_1_01.px", "alumnado_regimen_general"),
    "gasto_no_universitario": ("economicas/gasto/series/l0/series_02.px", "gasto_no_universitario_miles_eur"),
    "gasto_conciertos": ("economicas/gasto/series/l0/series_07.px", "gasto_conciertos_miles_eur"),
}

# Nombre normalizado (sin tildes, minúsculas) -> código INE de comunidad
CCAA = [
    ("andalu", "01"), ("aragon", "02"), ("asturias", "03"), ("balears", "04"), ("canarias", "05"),
    ("cantabria", "06"), ("castilla y leon", "07"), ("castilla-la mancha", "08"), ("castilla la mancha", "08"),
    ("cataluna", "09"), ("valencia", "10"), ("extremadura", "11"), ("galicia", "12"), ("madrid", "13"),
    ("murcia", "14"), ("navarra", "15"), ("pais vasco", "16"), ("rioja", "17"), ("ceuta", "18"), ("melilla", "19"),
]


def _norm(texto: str) -> str:
    t = texto.lower()
    for a, b in zip("áéíóúüñ", "aeiouun"):
        t = t.replace(a, b)
    return re.sub(r"\s+", " ", t).strip()


def cod_ccaa(texto: str) -> str | None:
    """Código INE de una comunidad a partir de su nombre en cualquiera de las grafías de las fuentes."""
    t = _norm(re.sub(r"\(\d+\)", "", texto)).replace("- ", "-")
    if t in ("total", "espana", "00 total"):
        return "00"
    for clave, cod in CCAA:
        if clave in t:
            return cod
    return None


def _get(url: str, **kw) -> requests.Response:
    for intento in range(4):
        try:
            r = requests.get(url, headers={**UA, **kw.pop("headers", {})}, timeout=600, **kw)
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if intento == 3:
                raise
            log.warning("Reintento %s: %s", url, e)
            time.sleep(5 * (intento + 1))


def _cache(nombre: str, url: str, **kw) -> bytes:
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if not ruta.exists() or ruta.stat().st_size == 0:
        ruta.write_bytes(_get(url, **kw).content)
    return ruta.read_bytes()


def _px(ruta: str) -> dict | None:
    contenido = _get(EDUCA + ruta + "?nocab=1").content
    if not contenido.lstrip().startswith(b"AXIS-VERSION"):
        return None
    return parse_px(contenido)


def _dimension(celda: dict, *prefijos: str) -> str | None:
    for k, v in celda.items():
        if any(k.lower().startswith(p) for p in prefijos):
            return v
    return None


# ---------------------------------------------------------------------------------------------
# PISA: lectura de los informes españoles en PDF
# ---------------------------------------------------------------------------------------------
TABLAS_2022 = {  # título de la tabla -> (grupo de la primera columna, grupo de la segunda)
    "Tabla 3.1.b": ("Chicas", "Chicos"),
    "Tabla 3.2.b": ("Nativos", "Inmigrantes"),
    "Tabla 3.3.b": ("Pública", "Privada"),
}
COMPETENCIAS = ["Matemáticas", "Lectura", "Ciencias"]
# Países y medias de referencia que se conservan de los cuadros (el resto se descarta)
PAISES_PISA = {
    "Alemania": "DE", "Francia": "FR", "Italia": "IT", "Portugal": "PT", "Finlandia": "FI",
    "Países Bajos": "NL", "Polonia": "PL", "Suecia": "SE", "Irlanda": "IE", "Estonia": "EE",
    "Japón": "JP", "Corea": "KR", "Media OCDE": "OECD", "Promedio OCDE": "OECD", "Total UE": "EU27_2020",
}


def _pisa_cuadro(pdf, paginas, anio: int, competencia: str, patron: str):
    """Columna izquierda de un cuadro «territorio y media» (x0 < 200)."""
    for i in paginas:
        palabras = [w for w in pdf.pages[i].extract_words() if w["x0"] < 200]
        texto = " ".join(w["text"] for w in palabras)
        for m in re.finditer(patron, texto):
            nombre, media = (m.group("n").strip(), m.group("m"))
            yield {"anio": anio, "competencia": competencia, "grupo": "Total",
                   "territorio": nombre, "puntuacion": float(media), "pagina": i + 1}


def _pisa_tabla(pdf, pagina: int, anio: int, titulo: str):
    g1, g2 = TABLAS_2022[titulo]
    texto = pdf.pages[pagina].extract_text() or ""
    if titulo not in texto:
        raise ValueError(f"{titulo} no está en la página {pagina + 1}")
    for linea in texto.splitlines():
        m = re.match(r"^(\D+?) ((?:\d{3} ){5}\d{3})$", linea.strip())
        if not m:
            continue
        valores = [float(v) for v in m.group(2).split()]
        for k, comp in enumerate(COMPETENCIAS):
            for j, grupo in enumerate((g1, g2)):
                yield {"anio": anio, "competencia": comp, "grupo": grupo, "territorio": m.group(1).strip(),
                       "puntuacion": valores[2 * k + j], "pagina": pagina + 1}


def _buscar_pagina(pdf, titulo: str) -> int:
    for i, p in enumerate(pdf.pages):
        if titulo in (p.extract_text() or ""):
            return i
    raise ValueError(titulo)


def filas_pisa():
    import pdfplumber

    for anio, (url, nombre) in PDF_PISA.items():
        _cache(nombre, url)
    with pdfplumber.open(CACHE / PDF_PISA[2022][1]) as pdf:
        ini = _buscar_pagina(pdf, "Cuadro 2.1. Países, comunidades")
        # «Castilla-La Mancha (464)» puede partirse en dos palabras: el patrón admite cualquier nombre
        yield from _pisa_cuadro(pdf, range(ini, ini + 4), 2022, "Matemáticas",
                                r"(?P<n>[A-ZÁÉÍÓÚÑ][^()]*?) \((?P<m>\d{3})\)")
        for titulo in TABLAS_2022:
            yield from _pisa_tabla(pdf, _buscar_pagina(pdf, titulo + ". Rendimiento medio"), 2022, titulo)
    with pdfplumber.open(CACHE / PDF_PISA[2018][1]) as pdf:
        patron = r"(?P<m>\d{3}) (?P<n>[^\d]+?)(?= \d{3} |$)"
        for titulo, comp in (("Cuadro 2.1. Países/economías", "Matemáticas"), ("Cuadro 2.2. Países/economías", "Ciencias")):
            ini = _buscar_pagina(pdf, titulo)
            fin = ini + 8
            for fila in _pisa_cuadro(pdf, range(ini, fin), 2018, comp, patron):
                fila["territorio"] = re.sub(r"^.*Región ", "", fila["territorio"]) if "Media País" in fila["territorio"] else fila["territorio"]
                yield fila


# ---------------------------------------------------------------------------------------------
@dlt.source(name="escuela")
def escuela():
    @dlt.resource(name="escuela_educabase", write_disposition="replace")
    def educabase():
        for tabla, (ruta, indicador) in SERIES.items():
            px = _px(ruta)
            if px is None:
                log.warning("Sin PC-Axis: %s", ruta)
                continue
            n = 0
            for celda, dato in _celdas(px):
                if dato is None:
                    continue
                territorio = _dimension(celda, "comunidad", "administraci", "tipo de administraci")
                periodo = _dimension(celda, "periodo")
                n += 1
                yield {
                    "tabla": tabla,
                    "indicador": indicador,
                    "territorio": territorio,
                    "cod_ccaa": cod_ccaa(territorio) if territorio else None,
                    "periodo": periodo,
                    "titularidad": _dimension(celda, "titularidad"),
                    "sexo": _dimension(celda, "sexo"),
                    "curso": _dimension(celda, "curso"),
                    "cobertura": _dimension(celda, "cobertura"),
                    "valor": dato,
                }
            log.info("%s: %d celdas", tabla, n)

    @dlt.resource(name="escuela_profesorado_edad", write_disposition="replace")
    def profesorado_edad():
        """Tabla anual «Profesorado por titularidad, comunidad/provincia, sexo y edad» de cada curso."""
        for ini in range(2008, time.localtime().tm_year + 1):
            curso = f"{ini}-{ini + 1}"
            html = _get(INDICE.format(f"/no-universitaria/profesorado/estadistica/{curso}-rd/reggen")).text
            ruta = None
            for m in re.finditer(r'Tabla\.htm\?path=([^"&]*)&amp;file=([^"&]*)&amp;[^>]*>(.*?)</a>', html, re.S):
                titulo = " ".join(re.sub(r"<[^>]*>", " ", m.group(3)).split()).lower()
                if titulo.startswith("profesorado por titularidad") and "sexo y edad" in titulo:
                    ruta = m.group(1).lstrip("/") + m.group(2)
                    break
            if not ruta:
                log.info("Sin tabla de edad del profesorado en %s", curso)
                continue
            px = _px(ruta)
            if px is None:
                continue
            for celda, dato in _celdas(px):
                territorio = _dimension(celda, "comunidad")
                sexo = _dimension(celda, "sexo")
                if dato is None or not territorio or not re.match(r"^\d\d ", territorio):
                    continue  # solo España y comunidades (las provincias no llevan código)
                if sexo and sexo.upper() != "AMBOS SEXOS":
                    continue
                yield {"curso": curso, "cod_ccaa": territorio[:2], "territorio": territorio[3:],
                       "titularidad": _dimension(celda, "titularidad"), "edad": _dimension(celda, "edad"),
                       "profesores": dato}

    @dlt.resource(name="escuela_pisa", write_disposition="replace")
    def pisa():
        for fila in filas_pisa():
            fila["cod_pais"] = PAISES_PISA.get(fila["territorio"])
            fila["cod_ccaa"] = None if fila["cod_pais"] else cod_ccaa(fila["territorio"])
            if fila["cod_pais"] or fila["cod_ccaa"]:
                yield fila

    @dlt.resource(name="escuela_eurostat", write_disposition="replace")
    def eurostat():
        consultas = [
            ("educ_uoe_perp04", {"unit": "RT", "isced11": ["ED1", "ED2", "ED3", "ED02"]}),
            ("educ_uoe_perp01", {"unit": "NR", "isced11": ["ED1", "ED2-4"], "sex": ["T", "F"],
                                 "age": ["TOTAL", "Y_LT25", "Y25-29", "Y_GE50"]}),
            ("ilc_caindformal", {"unit": "PC", "age": "Y_LT3"}),
        ]
        for dataset, filtros in consultas:
            datos = _get(EUROSTAT + dataset, params={"format": "JSON", "lang": "EN", "geo": GEOS_UE, **filtros}).json()
            for coords, valor in parse_json_stat_series(datos):
                if valor is None:
                    continue
                yield {"dataset": dataset, "geo": coords.get("geo"), "anio": coords.get("time"),
                       "isced11": coords.get("isced11"), "edad": coords.get("age"), "sexo": coords.get("sex"),
                       "duracion": coords.get("duration"), "valor": float(valor)}

    @dlt.resource(name="escuela_ocde", write_disposition="replace")
    def ocde():
        flujos = {
            "salario": "DSD_EAG_SAL_STA@DF_TCH,2.1",
            "horas_lectivas": "DSD_EAG_WT@DF_STA_TCH,2.0",
            "alumnos_clase": "DSD_EAG_UOE_NON_FIN_PERS@DF_UOE_NF_PERS_CLS,1.1",
        }
        for medida, flujo in flujos.items():
            contenido = _cache(f"ocde_{medida}.csv", OCDE.format(flujo),
                               headers={"Accept": "application/vnd.sdmx.data+csv; charset=utf-8"})
            for fila in csv.DictReader(io.StringIO(contenido.decode("utf-8-sig"))):
                # La API devuelve las columnas como «CÓDIGO: etiqueta»: se quedan los códigos
                r = {k.split(":")[0]: (v.split(":")[0].strip() if v else v) for k, v in fila.items()}
                if r.get("REF_AREA") not in GEOS_OCDE or not r.get("OBS_VALUE"):
                    continue
                yield {
                    "medida": medida,
                    "ref_area": r["REF_AREA"],
                    "anio": r.get("TIME_PERIOD") or r.get("REF_PERIOD"),
                    "measure": r.get("MEASURE"),
                    "unidad": r.get("UNIT_MEASURE"),
                    "institucion": r.get("INST_TYPE_EDU"),
                    "nivel_educativo": r.get("EDUCATION_LEV"),
                    "cualificacion": r.get("PERS_QUAL_LEV"),
                    "experiencia": r.get("PERS_EXP_LEV"),
                    "precios": r.get("PRICE_BASE"),
                    "estado": r.get("OBS_STATUS"),
                    "valor": float(r["OBS_VALUE"]),
                }

    return educabase, profesorado_edad, pisa, eurostat, ocde


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    from ingestion.destino import pipeline

    print(pipeline("escuela").run(escuela()))
