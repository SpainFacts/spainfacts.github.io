"""Fuente dlt del tema «Hábitos de vida, drogas y salud mental» (página /sociedad/habitos-y-salud-mental).

Factores de riesgo (tabaco, obesidad, alcohol, actividad física, fruta y verdura), consumo de
drogas, salud mental, interrupción voluntaria del embarazo y vacunación, con series de España y
comparación europea. Todas las fuentes son oficiales.

1) INE, Encuesta Nacional de Salud (ENSE 2006, 2011, 2017), Encuesta Europea de Salud en España
   (EESE 2009, 2014, 2020) y Encuesta de Salud de España (ESdE 2023). Licencia: reutilización
   libre citando al INE (Ley 37/2007).
   - Ediciones 2006-2020: tablas PC-Axis, descarga CSV
       https://www.ine.es/jaxi/files/_px/es/csv_bdsc/<ruta>/<fichero>.csv_bdsc
   - Edición 2023: tablas tpx, descarga CSV
       https://www.ine.es/jaxi/files/tpx/es/csv_bdsc/<id>.csv
   Se cargan dos indicadores (consumo de tabaco e índice de masa corporal de los adultos) por
   comunidad autónoma y por nivel de estudios. Trampas:
   - Ninguna edición está en la API Tempus3: TABLAS_OPERACION devuelve [] para 229, 233 y 470.
   - La numeración de las tablas cambia en cada edición (ver TABLAS_INE). En cada edición hay dos
     copias de cada tabla: p03 (miles de personas) y p06 (porcentajes); se usa la de miles y el
     porcentaje se calcula sin la categoría «No consta», que es como lo publica el INE (en 2023
     el 16,64 % de fumadores diarios de la tabla 72776 sale de 6.936,4 / (41.929,2 − 246,2)).
   - En 2006 y 2009 el tabaco se pregunta a la población de 16 y más años; desde 2011, de 15.
   - Las categorías de estudios cambian de edición en edición; se agrupan en staging.
   - Las cabeceras y las etiquetas cambian de mayúsculas («AMBOS SEXOS» / «Ambos sexos»).

2) Eurostat, API de difusión JSON-stat 2.0 (licencia: reutilización libre citando la fuente,
   Decisión 2011/833/UE). https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/<ds>
   - hlth_ehis_sk1e / bm1e / al1e / pe9e / fv3e / mh1e / cd1e: Encuesta Europea de Salud (EHIS,
     oleadas 2014 y 2019) por sexo, edad y nivel de estudios.
   - sdg_02_10 obesidad de los adultos (2008-).
   - hlth_cd_asdr2: tasa de mortalidad estandarizada por 100.000 (suicidio X60-X84, dependencia
     de drogas TOXICO, trastornos por alcohol F10). Solo 2011-.
   - hlth_rs_spec: psiquiatras por 100.000 habitantes (serie histórica, hasta 2021).
   - hlth_co_disch2: altas hospitalarias por trastornos mentales (F) por 100.000 hab. (hasta 2021).
   - hlth_ps_immu: vacunación contra la gripe de los mayores de 65 años (%).
   - demo_fabort + demo_pjangroup (mujeres por edad): IVE por país; la tasa por 1.000 mujeres de
     15 a 44 años se calcula en dbt, con la misma definición que el Ministerio de Sanidad.
   Trampa: los agregados de la UE cambian de código; solo se conserva EU27_2020.

3) Observatorio Español de las Drogas y las Adicciones (OEDA, Ministerio de Sanidad), informe
   «Alcohol, tabaco y drogas ilegales en España. Estadísticas 2025» (PDF, 18 MB):
     https://pnsd.sanidad.gob.es/profesionales/sistemasInformacion/informesEstadisticas/pdf/2025_OEDA_Estadisticas.pdf
   No hay ficheros Excel ni CSV: se leen las tablas del PDF con pdfplumber.
   - Tablas 1.1.12, 1.1.13 y 1.1.14: prevalencia de consumo en los últimos 12 meses, 30 días y a
     diario por sustancia, 15-64 años (EDADES, 1995-2024). «-» = no se preguntaba.
   - Tabla 2.1.4: admisiones a tratamiento por droga principal (2019-2023).
   - Tabla 2.3.1: defunciones por reacción aguda a sustancias psicoactivas (1983-2023), estimación
     nacional del OEDA y registros. Los números llevan punto de miles salvo el último año («1360»).
   La encuesta a estudiantes (ESTUDES) no se carga: su informe de 2025 está en otro PDF con otra
   maquetación. Licencia: reutilización citando la fuente (aviso legal del Ministerio de Sanidad).

4) Ministerio de Sanidad, Interrupción Voluntaria del Embarazo, datos definitivos (PDF):
     https://www.sanidad.gob.es/areas/promocionPrevencion/embarazo/docs/IVE_<año>.pdf
   Solo siguen publicados 2023 y 2024 (2015-2022 dan 404). Se leen:
   - Tabla EV.2: tasa por 1.000 mujeres de 15 a 44 años por comunidad de residencia (10 años).
   - Tabla EV.4: % de IVE por tipo de centro (hospitalario/extrahospitalario, público/privado).
   - Tablas CA.2 (una por comunidad de residencia) y G.3 (total): número de IVE por tipo de centro.
     Trampa: en el PDF de 2023 la cabecera de Castilla-La Mancha dice «2022»; se usa el año del PDF.
   Ceuta y Melilla van juntas en EV.2 y separadas en CA.2.

Recursos (replace):
  habitos_ine_encuestas   edición x indicador x corte x sexo x edad x estudios x territorio x categoría
  habitos_eurostat        dataset x dimensiones x país x año (formato largo)
  habitos_oeda            tabla x serie x categoría x año (valores del PDF)
  habitos_ive             tabla x territorio x concepto x año (valores del PDF)
"""

import csv
import io
import json
import logging
import os
import re
import time
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
INE_PX = "https://www.ine.es/jaxi/files/_px/es/csv_bdsc/"
INE_TPX = "https://www.ine.es/jaxi/files/tpx/es/csv_bdsc/"
OEDA_PDF = "https://pnsd.sanidad.gob.es/profesionales/sistemasInformacion/informesEstadisticas/pdf/2025_OEDA_Estadisticas.pdf"
IVE_PDF = "https://www.sanidad.gob.es/areas/promocionPrevencion/embarazo/docs/IVE_{anio}.pdf"
IVE_ANIOS = [2023, 2024]
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}

CACHE = Path(__file__).resolve().parent.parent / "data" / "habitos_cache"
# HABITOS_REFRESCAR=1 ignora la caché y vuelve a descargar todo
REFRESCAR = os.environ.get("HABITOS_REFRESCAR", "").strip() == "1"

UE27 = [
    "AT", "BE", "BG", "CY", "CZ", "DE", "DK", "EE", "EL", "ES", "FI", "FR", "HR", "HU",
    "IE", "IT", "LT", "LU", "LV", "MT", "NL", "PL", "PT", "RO", "SE", "SI", "SK",
]
GEOS = set(UE27) | {"EU27_2020"}

# (edición, encuesta, indicador, corte, fuente) -> ruta PC-Axis o id tpx
TABLAS_INE = [
    (2006, "ENSE", "tabaco", "ccaa", "px", "t15/p419/a2006/p03/l0/03003"),
    (2006, "ENSE", "imc", "ccaa", "px", "t15/p419/a2006/p03/l0/03125"),
    (2009, "EESE", "tabaco", "ccaa", "px", "t15/p420/a2009/p03/l0/04003"),
    (2009, "EESE", "tabaco", "estudios", "px", "t15/p420/a2009/p03/l0/04002"),
    (2009, "EESE", "imc", "ccaa", "px", "t15/p420/a2009/p03/l0/01003"),
    (2009, "EESE", "imc", "estudios", "px", "t15/p420/a2009/p03/l0/01002"),
    (2011, "ENSE", "tabaco", "ccaa", "px", "t15/p419/a2011/p03/l0/03020"),
    (2011, "ENSE", "tabaco", "estudios", "px", "t15/p419/a2011/p03/l0/03021"),
    (2011, "ENSE", "imc", "ccaa", "px", "t15/p419/a2011/p03/l0/03004"),
    (2011, "ENSE", "imc", "estudios", "px", "t15/p419/a2011/p03/l0/03005"),
    (2014, "EESE", "tabaco", "ccaa", "px", "t15/p420/a2014/p03/l0/02004"),
    (2014, "EESE", "tabaco", "estudios", "px", "t15/p420/a2014/p03/l0/02005"),
    (2014, "EESE", "imc", "ccaa", "px", "t15/p420/a2014/p03/l0/01004"),
    (2014, "EESE", "imc", "estudios", "px", "t15/p420/a2014/p03/l0/01005"),
    (2017, "ENSE", "tabaco", "ccaa", "px", "t15/p419/a2017/p03/l0/02004"),
    (2017, "ENSE", "tabaco", "estudios", "px", "t15/p419/a2017/p03/l0/02005"),
    (2017, "ENSE", "imc", "ccaa", "px", "t15/p419/a2017/p03/l0/01004"),
    (2017, "ENSE", "imc", "estudios", "px", "t15/p419/a2017/p03/l0/01005"),
    (2020, "EESE", "tabaco", "ccaa", "px", "t15/p420/a2019/p03/l0/02004"),
    (2020, "EESE", "tabaco", "estudios", "px", "t15/p420/a2019/p03/l0/02005"),
    (2020, "EESE", "imc", "ccaa", "px", "t15/p420/a2019/p03/l0/01004"),
    (2020, "EESE", "imc", "estudios", "px", "t15/p420/a2019/p03/l0/01005"),
    (2023, "ESdE", "tabaco", "ccaa", "tpx", "72370"),
    (2023, "ESdE", "tabaco", "estudios", "tpx", "72371"),
    (2023, "ESdE", "imc", "ccaa", "tpx", "72359"),
    (2023, "ESdE", "imc", "estudios", "tpx", "72360"),
]

EDADES_EHIS = ["TOTAL", "Y_GE18", "Y15-64", "Y25-64", "Y15-24", "Y_GE65"]  # Y25-64 solo existe en 2014; en 2019 hay Y15-64
CONSULTAS = {
    "hlth_ehis_sk1e": {"unit": ["PC"], "smoking": ["SM_DAY", "SM_CUR"], "age": EDADES_EHIS},
    "hlth_ehis_bm1e": {"unit": ["PC"], "bmi": ["BMI_GE25", "BMI_GE30"], "age": EDADES_EHIS},
    "hlth_ehis_al1e": {"unit": ["PC"], "frequenc": ["DAY", "WEEK"], "age": EDADES_EHIS},
    "hlth_ehis_pe9e": {"unit": ["PC"], "physact": ["MV_AERO"], "age": EDADES_EHIS},
    "hlth_ehis_fv3e": {"unit": ["PC"], "n_portion": ["GE5"], "age": EDADES_EHIS},
    "hlth_ehis_mh1e": {"unit": ["PC"], "hlth_pb": ["DPR", "DPR_MJR"], "age": EDADES_EHIS},
    "hlth_ehis_cd1e": {"unit": ["PC"], "hlth_pb": ["DPR_CHR"], "age": EDADES_EHIS},
    "sdg_02_10": {"unit": ["PC"], "bmi": ["BMI_GE30"]},
    "hlth_cd_asdr2": {"unit": ["RT"], "age": ["TOTAL"], "icd10": ["X60-X84_Y870", "TOXICO", "F10"]},
    "hlth_rs_spec": {"unit": ["P_HTHAB"], "med_spec": ["PSY"]},
    "hlth_co_disch2": {"unit": ["P_HTHAB"], "indic_he": ["INPAT"], "sex": ["T"], "age": ["TOTAL"],
                       "icd10": ["F", "F10", "F11-F19", "F20-F29", "F30-F39"]},
    "hlth_ps_immu": {"unit": ["PC"]},
    "demo_fabort": {"unit": ["NR"], "age": ["TOTAL"], "sinceTimePeriod": ["1990"]},
    "demo_pjangroup": {"sex": ["F"], "sinceTimePeriod": ["1990"],
                       "age": ["Y15-19", "Y20-24", "Y25-29", "Y30-34", "Y35-39", "Y40-44"]},
}

_sesion = requests.Session()


def _get(url: str, params=None, intentos: int = 4) -> requests.Response:
    for i in range(intentos):
        try:
            r = _sesion.get(url, params=params, headers=CABECERAS, timeout=300)
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("Reintento %s (%s): %s", i + 1, url, e)
            time.sleep(5 * (i + 1))


def _cache_bytes(nombre: str, url: str) -> Path:
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if not ruta.exists() or REFRESCAR:
        ruta.write_bytes(_get(url).content)
    return ruta


def _cache_json(nombre: str, url: str, params) -> dict:
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if ruta.exists() and not REFRESCAR:
        return json.loads(ruta.read_text(encoding="utf-8"))
    datos = _get(url, params).json()
    ruta.write_text(json.dumps(datos), encoding="utf-8")
    return datos


def _num(txt: str):
    """«19.787» -> 19787; «12,67» -> 12.67; «-», «–», «_» -> None."""
    t = (txt or "").strip()
    if t in ("", "-", "–", "_", ".", ".."):
        return None
    t = t.replace(".", "").replace(",", ".")
    try:
        return float(t)
    except ValueError:
        return None


# ---------------------------------------------------------------- INE (encuestas de salud)

def _columna(cab: str) -> str:
    c = cab.strip().lower()
    if c.startswith("sexo"):
        return "sexo"
    if c.startswith("edad"):
        return "edad"
    if "estudios" in c:
        return "estudios"
    if "comunidad" in c:
        return "territorio"
    if "total nacional" in c:
        return "nacional"
    return "categoria"


def _filas_ine(texto: str):
    lector = csv.reader(io.StringIO(texto.lstrip("﻿")), delimiter=";")
    cab = next(lector)
    nombres = [_columna(c) for c in cab[:-1]]
    for fila in lector:
        if len(fila) != len(cab):
            continue
        d = dict(zip(nombres, fila[:-1]))
        territorio = d.get("territorio", "").strip()
        if not territorio:
            territorio = "Total Nacional" if ("territorio" in d or "nacional" in d) else ""
        yield {
            "sexo": d.get("sexo", "").strip(),
            "edad": d.get("edad", "").strip(),
            "estudios": d.get("estudios", "").strip(),
            "territorio": territorio,
            "categoria": d.get("categoria", "").strip(),
            "valor": _num(fila[-1]),
        }


# ---------------------------------------------------------------- PDF

def _texto_pdf(ruta: Path) -> list[str]:
    """Texto de cada página del PDF; se guarda en caché como .txt para no releerlo."""
    txt = ruta.with_suffix(".txt")
    if txt.exists() and txt.stat().st_mtime >= ruta.stat().st_mtime:
        return txt.read_text(encoding="utf-8").split("\f")
    import pdfplumber

    with pdfplumber.open(ruta) as pdf:
        paginas = [(p.extract_text() or "") for p in pdf.pages]
    txt.write_text("\f".join(paginas), encoding="utf-8")
    return paginas


def _lineas_tabla(lineas: list[str], titulo: str, ocurrencia: int = 2, maximo: int = 80) -> list[str]:
    """Líneas que siguen a la «ocurrencia»-ésima línea que empieza por «titulo»
    (la primera suele ser el índice del informe)."""
    n = 0
    for i, l in enumerate(lineas):
        if l.startswith(titulo):
            n += 1
            if n == ocurrencia:
                return lineas[i + 1:i + 1 + maximo]
    raise ValueError(f"No encuentro la tabla {titulo!r}")


_VALOR = re.compile(r"^(-|–|_|\d{1,3}(\.\d{3})*(,\d+)?|\d+(,\d+)?)$")


def _tabla_series(cuerpo: list[str], fin: str = "FUENTE"):
    """Tablas «etiqueta v1 v2 ... vn» con una línea de años de cabecera. Las etiquetas pueden
    ocupar dos líneas (la primera sin valores)."""
    anios, previa = None, ""
    for l in cuerpo:
        if l.startswith(fin):
            break
        tok = l.split()
        if tok and all(re.fullmatch(r"(19|20)\d\d", t) for t in tok):
            anios, previa = [int(t) for t in tok], ""
            continue
        if not anios:
            continue
        n = len(anios)
        if len(tok) > n and all(_VALOR.match(t) for t in tok[-n:]):
            etiqueta = (previa + " " + " ".join(tok[:-n])).strip()
            previa = ""
            for a, v in zip(anios, tok[-n:]):
                yield etiqueta, a, _num(v)
        else:
            previa = (previa + " " + l).strip()


@dlt.source(name="habitos")
def habitos():
    @dlt.resource(name="habitos_ine_encuestas", write_disposition="replace")
    def habitos_ine_encuestas():
        for edicion, encuesta, indicador, corte, tipo, ref in TABLAS_INE:
            if tipo == "px":
                url = f"{INE_PX}{ref}.csv_bdsc"
            else:
                url = f"{INE_TPX}{ref}.csv"
            nombre = f"ine_{edicion}_{indicador}_{corte}.csv"
            texto = _cache_bytes(nombre, url).read_bytes().decode("utf-8", errors="replace")
            n = 0
            for fila in _filas_ine(texto):
                fila.update({"edicion": edicion, "encuesta": encuesta, "indicador": indicador,
                             "corte": corte, "tabla_ine": ref})
                n += 1
                yield fila
            log.info("INE %s %s %s: %s filas", edicion, indicador, corte, n)

    @dlt.resource(name="habitos_eurostat", write_disposition="replace")
    def habitos_eurostat():
        for dataset, filtros in CONSULTAS.items():
            params = [("format", "JSON"), ("lang", "EN")]
            for k, vals in filtros.items():
                for v in vals:
                    params.append((k, v))
            datos = _cache_json(f"eurostat_{dataset}.json", EUROSTAT + dataset, params)
            for coords, valor in parse_json_stat_series(datos):
                if coords.get("geo") not in GEOS or valor is None:
                    continue
                fila = {"dataset": dataset, "anio": int(coords.pop("time")), "valor": float(valor)}
                coords.pop("freq", None)
                fila.update(coords)
                yield fila

    @dlt.resource(name="habitos_oeda", write_disposition="replace")
    def habitos_oeda():
        ruta = _cache_bytes("oeda_estadisticas_2025.pdf", OEDA_PDF)
        lineas = [l.strip() for p in _texto_pdf(ruta) for l in p.splitlines()]
        tablas = {
            "1.1.12": ("Tabla 1.1.12. Prevalencia", "edades_12_meses"),
            "1.1.13": ("Tabla 1.1.13. Prevalencia", "edades_30_dias"),
            "1.1.14": ("Tabla 1.1.14. Prevalencia", "edades_diario"),
        }
        for tabla, (titulo, serie) in tablas.items():
            for etiqueta, anio, valor in _tabla_series(_lineas_tabla(lineas, titulo, maximo=40)):
                yield {"tabla": tabla, "serie": serie, "categoria": etiqueta, "anio": anio, "valor": valor}
        # Defunciones por reacción aguda (bloques de años con cuatro filas cada uno)
        for etiqueta, anio, valor in _tabla_series(_lineas_tabla(lineas, "Tabla 2.3.1. Número de defunciones", maximo=25),
                                                   fin="Estimación nacional:"):
            yield {"tabla": "2.3.1", "serie": "defunciones", "categoria": etiqueta, "anio": anio, "valor": valor}
        # Admisiones a tratamiento: «droga n1 %1 n2 %2 ...» para 2019-2023
        cuerpo = _lineas_tabla(lineas, "Tabla 2.1.4. Número y porcentaje", maximo=30)
        anios = None
        for l in cuerpo:
            if l.startswith("FUENTE"):
                break
            tok = l.split()
            if tok and all(re.fullmatch(r"20\d\d", t) for t in tok):
                anios = [int(t) for t in tok]
                continue
            if not anios or len(tok) <= 2 * len(anios):
                continue
            valores = tok[-2 * len(anios):]
            if not all(_VALOR.match(t) for t in valores):
                continue
            etiqueta = " ".join(tok[:-2 * len(anios)])
            for k, a in enumerate(anios):
                yield {"tabla": "2.1.4", "serie": "admisiones", "categoria": etiqueta, "anio": a,
                       "valor": _num(valores[2 * k])}

    @dlt.resource(name="habitos_ive", write_disposition="replace")
    def habitos_ive():
        for anio_pdf in IVE_ANIOS:
            ruta = _cache_bytes(f"IVE_{anio_pdf}.pdf", IVE_PDF.format(anio=anio_pdf))
            lineas = [l.strip() for p in _texto_pdf(ruta) for l in p.splitlines()]
            # EV.2: tasas por comunidad de residencia, 10 años
            for etiqueta, anio, valor in _tabla_series(_lineas_tabla(lineas, "Tabla EV.2.", ocurrencia=1, maximo=30),
                                                       fin="Las poblaciones"):
                yield {"anio_pdf": anio_pdf, "tabla": "EV.2", "territorio": etiqueta, "concepto": "tasa_15_44",
                       "anio": anio, "valor": valor}
            # EV.4: % por tipo de centro (Público/Privado aparecen dos veces: hospitalario y no)
            cuerpo = _lineas_tabla(lineas, "Tabla EV.4.", ocurrencia=1, maximo=30)
            bloque = ""
            for etiqueta, anio, valor in _tabla_series(cuerpo, fin="Semanas de gestación"):
                # «Tipo de centro» no lleva valores y se pega como prefijo a la fila siguiente
                etiqueta = etiqueta.replace("Tipo de centro", "").strip()
                if etiqueta in ("HOSPITALARIO", "EXTRAHOSPITALARIO"):
                    bloque = etiqueta.lower()
                    concepto = bloque
                elif etiqueta in ("Público", "Privado"):
                    concepto = f"{bloque}_{etiqueta.lower().replace('ú', 'u')}"
                elif etiqueta.startswith("TOTAL"):
                    concepto = "total_ive"
                else:
                    continue
                unidad = "num" if concepto == "total_ive" else "pct"
                yield {"anio_pdf": anio_pdf, "tabla": "EV.4", "territorio": "Total Nacional",
                       "concepto": concepto if unidad == "num" else concepto + "_pct", "anio": anio, "valor": valor}
            # CA.2 (cada comunidad de residencia) y G.3 (total): número por tipo de centro
            i = 0
            while i < len(lineas):
                l = lineas[i]
                if l.startswith("Tabla CA.2.") or l.startswith("Tabla G.3."):
                    j = i + 1
                    while j < len(lineas) and not re.match(r"^(19|20)\d\d\. ", lineas[j]):
                        j += 1
                    territorio = lineas[j].split(". ", 1)[1].strip()
                    bloque = ""
                    for k in range(j + 1, min(j + 20, len(lineas))):
                        tok = lineas[k].split()
                        if not tok:
                            continue
                        if lineas[k].startswith("TOTAL I.V.E."):
                            concepto = "total_ive"
                        elif tok[0] in ("HOSPITALARIO", "EXTRAHOSPITALARIO"):
                            bloque = tok[0].lower()
                            concepto = bloque
                        elif tok[0] in ("Público", "Privado"):
                            concepto = f"{bloque}_{tok[0].lower().replace('ú', 'u')}"
                        elif lineas[k].startswith("Lugar de información"):
                            break
                        else:
                            continue
                        valor = next((t for t in tok if _VALOR.match(t)), None)
                        yield {"anio_pdf": anio_pdf, "tabla": "CA.2" if l.startswith("Tabla CA.2.") else "G.3",
                               "territorio": territorio, "concepto": concepto, "anio": anio_pdf,
                               "valor": _num(valor)}
                    i = j
                i += 1

    return habitos_ine_encuestas, habitos_eurostat, habitos_oeda, habitos_ive
