"""Fuente dlt del tema «Universidad: quién estudia, cuánto cuesta y qué empleo da»
(página /sociedad/universidad).

1) Ministerio de Ciencia, Innovación y Universidades — Sistema Integrado de Información
   Universitaria (SIIU). Tablas PC-Axis de descarga directa, sin formularios:
     https://estadisticas.ciencia.gob.es/jaxiPx/files/_px/es/px/<ruta>.px?nocab=1
   Índices navegables (para localizar tablas nuevas):
     https://estadisticas.ciencia.gob.es/dynPx/inebase/index.htm?type=pcaxis&path=/Universitaria/<carpeta>&file=pcaxis&l=s0
   Páginas del Ministerio: https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/<Estudiantes|Precios|
   Becas|Afiliacion|Rendimiento|Personal|Financiacion|Internacionalizacion>.html
   Licencia: reutilización libre citando la fuente (aviso legal del Ministerio, Ley 37/2007).

   universidad_siiu_estudiantes  Estadística de Estudiantes Universitarios, series del Sistema
                                 Universitario Español (HIST_SUE, *_sexo_rama_ca): matriculados
                                 y egresados por comunidad de la universidad, nivel (grado, 1.º y
                                 2.º ciclo, máster, doctorado), tipo (pública/privada), sexo y
                                 rama, desde 1985-86. Solo modalidad «Total».
   universidad_siiu_campos       Misma estadística (HIST_GRADO, *_sexo_campo_tot): matriculados y
                                 egresados de grado (y titulaciones anteriores) por campo de
                                 estudio CINE-F 2013 de 6 cifras, total nacional.
   universidad_siiu_precios      Estadística de Precios Públicos Universitarios (PreciosPublicos/
                                 2024/Grado y /Master, PM_*_Rama_CA): precio medio del crédito
                                 en primera matrícula por comunidad y rama, 2014-15 a 2024-25.
   universidad_siiu_becas        Estadística de Becas (BECAS/CONV): beneficiarios e importe de las
                                 becas generales de la AGE y del País Vasco por comunidad de la
                                 universidad y nivel, 2015-16 a 2023-24.
   universidad_siiu_becados_pct  BECAS/BECGRAD relacion_becados_ca: % de becarios sobre
                                 matriculados de grado (universidades presenciales).
   universidad_siiu_insercion    Estadística de afiliación a la Seguridad Social de los egresados
                                 (AFIL/GRADO_*, *_campo_sexo_tot): tasa de afiliación, base media
                                 de cotización anual, % indefinidos, % a tiempo completo y % en
                                 grupo de cotización de titulados, al 1.º y 4.º año de egresar,
                                 por campo de estudio, tipo de universidad y sexo, cohortes
                                 2009-10 y 2012-13 a 2019-20.
   universidad_siiu_bcm_ccaa     AFIL/GRADO_BCM px_afil_grado_bcm_rama_sexo_ca: base media de
                                 cotización de los egresados de grado por comunidad de la
                                 universidad (todas las ramas).
   universidad_siiu_rendimiento  REND/GRADO: tasas de abandono, de graduación y duración media de
                                 los grados por ámbito de estudio, tipo de universidad y sexo.
   universidad_siiu_pdi          RRHH/PDI: personal docente e investigador de los centros propios
                                 de las universidades públicas por categoría, sexo y edad.
   universidad_siiu_ingresos     ECONOMICA/PRES_INGRESO: derechos reconocidos netos de las
                                 universidades públicas por capítulo y comunidad (euros).
   universidad_siiu_internacional INTERN/EXTR y INTERN/MOVIL: extranjeros matriculados por zona de
                                 nacionalidad y nivel; estudiantes de movilidad entrantes y
                                 salientes (Erasmus y otros programas).

   Trampas:
   - Los códigos de comunidad no son iguales en todas las tablas: CAXX es el total y CA00 la
     universidad «Estado» (UNED, UIMP) en estudiantes, afiliación e ingresos, pero en precios
     CA00 es el total y CA20 la UNED. Se normaliza por el nombre: total -> '00', Estado/UNED ->
     'EST', resto los dos dígitos del código (que coinciden con el INE).
   - No hay Ceuta ni Melilla: sus campus son de la Universidad de Granada (Andalucía).
   - El servidor contesta 200 con una página HTML cuando un .px no existe: se comprueba que el
     contenido empiece por AXIS-VERSION.
   - Las tablas son cubos completos de hasta 3 millones de celdas: se filtra al leer (modalidad
     Total, etc.) para no guardar celdas que la página no usa.
   - Los precios de la carpeta 2024 traen la serie desde 2014-15; no hay carpeta 2025.
   - La afiliación mide a cada cohorte de egresados 1 y 4 años después (el año natural de la
     medición es el del final del curso más los años después de egresar).

2) Eurostat (API JSON-stat, licencia CC BY 4.0):
   https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/<tabla>
   universidad_eurostat   edat_lfse_03 (población de 25-34 con estudios superiores, ED5-8, %),
                          edat_lfse_24 (tasa de empleo de titulados superiores recientes, 20-34,
                          1-3 años tras acabar, %), lfsa_eoqgan (sobrecualificación de los
                          titulados superiores de 25-34, %), educ_uoe_fine09 (gasto por
                          estudiante de educación terciaria, ED5-8, euros y PPS). Todos los países.
   universidad_eurostat_poblacion  demo_r_d2jan: población a 1 de enero de 18 a 24 años por
                          región NUTS 2 (comunidades) y España, para estudiantes por 1.000 jóvenes.
"""

import itertools
import json
import logging
import re
import time
from pathlib import Path

import dlt
import requests

from ingestion.educacion_privada import parse_px

log = logging.getLogger(__name__)

CIENCIA = "https://estadisticas.ciencia.gob.es/jaxiPx/files/_px/es/px/Universitaria/"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
H = {"User-Agent": "spainfacts.org; datos abiertos"}
CACHE = Path(__file__).resolve().parent.parent / "data" / "universidad_cache"


def _get(url: str) -> bytes:
    for intento in range(4):
        try:
            r = requests.get(url, headers=H, timeout=300)
            r.raise_for_status()
            return r.content
        except requests.RequestException:
            if intento == 3:
                raise
            time.sleep(5 * (intento + 1))


def _cache(nombre: str, url: str) -> bytes:
    CACHE.mkdir(parents=True, exist_ok=True)
    f = CACHE / nombre
    if f.exists() and f.stat().st_size > 0:
        return f.read_bytes()
    contenido = _get(url)
    f.write_bytes(contenido)
    return contenido


def _px(ruta: str) -> dict:
    contenido = _cache(ruta.replace("/", "__"), f"{CIENCIA}{ruta}?nocab=1")
    if not contenido.lstrip().startswith(b"AXIS-VERSION"):
        raise ValueError(f"No es un fichero PC-Axis: {ruta}")
    return parse_px(contenido)


def _celdas(px: dict):
    nombres = [d for d, _ in px["dims"]]
    for combinacion, dato in zip(itertools.product(*[vs for _, vs in px["dims"]]), px["data"]):
        if dato is not None:
            yield dict(zip(nombres, combinacion)), dato


def _dim(celda: dict, prefijo: str) -> str:
    for k, v in celda.items():
        if k.startswith(prefijo):
            return v
    raise KeyError(prefijo)


def _cod_ccaa(px: dict, nombre: str) -> str:
    """Código INE de 2 cifras de la comunidad ('00' España, 'EST' universidades del Estado)."""
    if nombre == "Total":
        return "00"
    if nombre in ("Estado", "UNED"):
        return "EST"
    if nombre == "No desglosado":
        return "ND"
    dim = next(d for d, _ in px["dims"] if d.startswith("Comunidad"))
    codigo = dict(zip(dict(px["dims"])[dim], px["codes"][dim]))[nombre]
    return codigo[-2:]


def _anio_fin(curso: str) -> int:
    """'2023-2024' -> 2024 (año del final del curso)."""
    return int(re.findall(r"\d{4}", curso)[-1])


@dlt.source(name="universidad")
def universidad():
    @dlt.resource(name="universidad_siiu_estudiantes", write_disposition="replace")
    def estudiantes():
        for medida, ruta in [("matriculados", "ESTU/HIST_SUE/l0/px_estu_hist_sue_matric_sexo_rama_ca.px"),
                             ("egresados", "ESTU/HIST_SUE/l0/px_estu_hist_sue_egre_sexo_rama_ca.px")]:
            px = _px(ruta)
            for c, dato in _celdas(px):
                if c["Modalidad de la universidad"] != "Total" or c["Tipo de universidad"] == "No desglosado":
                    continue
                ccaa = c["Comunidad autónoma"]
                yield {
                    "medida": medida,
                    "cod_ccaa": _cod_ccaa(px, ccaa),
                    "territorio": ccaa,
                    "nivel_academico": _dim(c, "Nivel"),
                    "tipo_universidad": c["Tipo de universidad"],
                    "sexo": c["Sexo"],
                    "rama": _dim(c, "Rama"),
                    "curso": c["Periodo"],
                    "anio": _anio_fin(c["Periodo"]),
                    "estudiantes": dato,
                }

    @dlt.resource(name="universidad_siiu_campos", write_disposition="replace")
    def campos():
        for medida, ruta in [("matriculados", "ESTU/HIST_GRADO/l0/px_estu_hist_grado_matric_sexo_campo_tot.px"),
                             ("egresados", "ESTU/HIST_GRADO/l0/px_estu_hist_grado_egre_sexo_campo_tot.px")]:
            px = _px(ruta)
            for c, dato in _celdas(px):
                if (c["Modalidad de la universidad"] != "Total" or c["Tipo de universidad"] != "Total"
                        or _dim(c, "Nivel") != "Total"):
                    continue
                yield {
                    "medida": medida,
                    "sexo": c["Sexo"],
                    "campo": c["Campo de estudio"],
                    "curso": c["Periodo"],
                    "anio": _anio_fin(c["Periodo"]),
                    "estudiantes": dato,
                }

    @dlt.resource(name="universidad_siiu_precios", write_disposition="replace")
    def precios():
        for nivel, ruta in [("Grado", "PreciosPublicos/2024/Grado/l0/PM_Grado_Rama_CA.px"),
                            ("Máster", "PreciosPublicos/2024/Master/l0/PM_Master_Rama_CA.px")]:
            px = _px(ruta)
            for c, dato in _celdas(px):
                if _dim(c, "Matr") != "Primera":
                    continue
                ccaa = c["Comunidad autónoma"]
                yield {
                    "nivel_academico": nivel,
                    "tipo_master": c.get("Tipo de Máster"),
                    "cod_ccaa": _cod_ccaa(px, ccaa),
                    "territorio": ccaa,
                    "rama": _dim(c, "Rama"),
                    "indicador": c["Indicador"],
                    "curso": c["Periodo"],
                    "anio": _anio_fin(c["Periodo"]),
                    "eur_credito": dato,
                }

    @dlt.resource(name="universidad_siiu_becas", write_disposition="replace")
    def becas():
        for medida, ruta in [("beneficiarios", "BECAS/CONV/l0/px_becas_conv_beneficiarios_age_pv_ca.px"),
                             ("importe_miles_eur", "BECAS/CONV/l0/px_becas_conv_importe_age_pv_ca.px")]:
            px = _px(ruta)
            for c, dato in _celdas(px):
                if (c["Tipo de universidad"] != "Total" or c["Modalidad de la universidad"] != "Total"
                        or _dim(c, "Ámbito") != "Todos los ámbitos" or _dim(c, "Órgano") != "Total"
                        or c["Sexo"] != "Ambos sexos"):
                    continue
                ccaa = c["Comunidad autónoma"]
                yield {
                    "medida": medida,
                    "cod_ccaa": _cod_ccaa(px, ccaa),
                    "territorio": ccaa,
                    "nivel_academico": _dim(c, "Nivel"),
                    "curso": c["Periodo"],
                    "anio": _anio_fin(c["Periodo"]),
                    "valor": dato,
                }

    @dlt.resource(name="universidad_siiu_becados_pct", write_disposition="replace")
    def becados_pct():
        px = _px("BECAS/BECGRAD/l0/px_becas_becgrad_relacion_becados_ca.px")
        for c, dato in _celdas(px):
            if (c["Tipo de universidad"] != "Total" or _dim(c, "Ámbito") != "Todos los ámbitos"
                    or c["Sexo"] != "Ambos sexos"):
                continue
            ccaa = c["Comunidad autónoma"]
            yield {
                "cod_ccaa": _cod_ccaa(px, ccaa),
                "territorio": ccaa,
                "indicador": c["Indicador"],
                "curso": c["Periodo"],
                "anio": _anio_fin(c["Periodo"]),
                "pct": dato,
            }

    @dlt.resource(name="universidad_siiu_insercion", write_disposition="replace")
    def insercion():
        ficheros = {
            "tasa_afiliacion": ("AFIL/GRADO_TASAAFIL/l0/px_afil_grado_tasaafil_campo_sexo_tot.px", "Tasa de afiliación"),
            "bcm_anual": ("AFIL/GRADO_BCM/l0/px_afil_grado_bcm_campo_sexo_tot.px", "BCM Anual"),
            "indefinidos": ("AFIL/GRADO_TCONTRATO/l0/px_afil_grado_tcontrato_campo_sexo_tot.px", "% de Indefinidos"),
            "tiempo_completo": ("AFIL/GRADO_TJORNADA/l0/px_afil_grado_tjornada_campo_sexo_tot.px", "Tiempo completo"),
            "grupo_titulados": ("AFIL/GRADO_GRUPOCOT/l0/px_afil_grado_grupocot_campo_sexo_tot.px", "Grupo titulados"),
        }
        for medida, (ruta, valor_indicador) in ficheros.items():
            px = _px(ruta)
            dim_ind = next(d for d, _ in px["dims"] if d in ("Indicador", "Distribución"))
            for c, dato in _celdas(px):
                if c["Modalidad de la universidad"] != "Total" or c[dim_ind] != valor_indicador:
                    continue
                anios = int(re.match(r"\d+", _dim(c, "Años después")).group())
                yield {
                    "medida": medida,
                    "tipo_universidad": c["Tipo de universidad"],
                    "campo": c["Campo de estudio"],
                    "sexo": c["Sexo"],
                    "anios_despues": anios,
                    "curso": c["Periodo"],
                    "anio_egreso": _anio_fin(c["Periodo"]),
                    "valor": dato,
                }

    @dlt.resource(name="universidad_siiu_bcm_ccaa", write_disposition="replace")
    def bcm_ccaa():
        px = _px("AFIL/GRADO_BCM/l0/px_afil_grado_bcm_rama_sexo_ca.px")
        for c, dato in _celdas(px):
            if (c["Modalidad de la universidad"] != "Total" or c["Tipo de universidad"] != "Total"
                    or _dim(c, "Rama") != "Total" or c["Sexo"] != "Ambos sexos" or c["Indicador"] != "BCM Anual"):
                continue
            ccaa = c["Comunidad autónoma"]
            yield {
                "cod_ccaa": _cod_ccaa(px, ccaa),
                "territorio": ccaa,
                "anios_despues": int(re.match(r"\d+", _dim(c, "Años después")).group()),
                "curso": c["Periodo"],
                "anio_egreso": _anio_fin(c["Periodo"]),
                "bcm_eur": dato,
            }

    @dlt.resource(name="universidad_siiu_rendimiento", write_disposition="replace")
    def rendimiento():
        for medida, ruta in [("abandono", "REND/GRADO/l0/px_rend_grado_abandono_tot.px"),
                             ("graduacion", "REND/GRADO/l0/px_rend_grado_graduacion_tot.px"),
                             ("duracion", "REND/GRADO/l0/px_rend_grado_duracion_tot.px")]:
            px = _px(ruta)
            for c, dato in _celdas(px):
                if c["Modalidad de la universidad"] != "Total":
                    continue
                yield {
                    "medida": medida,
                    "tipo_universidad": c["Tipo de universidad"],
                    "ambito": _dim(c, "Ámbito"),
                    "sexo": c["Sexo"],
                    "indicador": c["Indicador"],
                    "curso": c["Periodo"],
                    "anio": _anio_fin(c["Periodo"]),
                    "valor": dato,
                }

    @dlt.resource(name="universidad_siiu_pdi", write_disposition="replace")
    def pdi():
        px = _px("RRHH/PDI/l0/px_rrhh_pdi_pupr_sexo_edad_categoria_tot.px")
        for c, dato in _celdas(px):
            if c["Indicador"] != "PDI Total":
                continue
            yield {
                "categoria": _dim(c, "Categor"),
                "sexo": c["Sexo"],
                "grupo_edad": c["Grupo de edad"],
                "curso": c["Periodo"],
                "anio": _anio_fin(c["Periodo"]),
                "personas": dato,
            }

    @dlt.resource(name="universidad_siiu_ingresos", write_disposition="replace")
    def ingresos():
        px = _px("ECONOMICA/PRES_INGRESO/l0/px_economica_pres_ingreso_drn_ca.px")
        for c, dato in _celdas(px):
            ccaa = c["Comunidad autónoma"]
            yield {
                "cod_ccaa": _cod_ccaa(px, ccaa),
                "territorio": ccaa,
                "capitulo": _dim(c, "Cap"),
                "anio": int(c["Periodo"]),
                "eur": dato,
            }

    @dlt.resource(name="universidad_siiu_internacional", write_disposition="replace")
    def internacional():
        px = _px("INTERN/EXTR/l0/px_intern_extr_mat_tot.px")
        for c, dato in _celdas(px):
            if c["Tipo de universidad"] != "Total" or c["Modalidad de la universidad"] != "Total" or c["Sexo"] != "Ambos sexos":
                continue
            yield {"indicador": "Extranjeros matriculados", "zona": c["Zona de nacionalidad"],
                   "nivel_academico": _dim(c, "Nivel"), "curso": c["Periodo"],
                   "anio": _anio_fin(c["Periodo"]), "estudiantes": dato}
        px = _px("INTERN/MOVIL/l0/px_intern_movil_entrantes_tot.px")
        for c, dato in _celdas(px):
            if (c["Tipo de universidad"] != "Total" or c["Sexo"] != "Ambos sexos"
                    or c["Indicador"] != "Estudiantes entrantes por programa"):
                continue
            yield {"indicador": "Entrantes por programa de movilidad", "zona": c["Zona de movilidad"],
                   "nivel_academico": "Total", "curso": c["Periodo"],
                   "anio": _anio_fin(c["Periodo"]), "estudiantes": dato}
        px = _px("INTERN/MOVIL/l0/px_intern_movil_salientes_tot.px")
        for c, dato in _celdas(px):
            if (c["Tipo de universidad"] != "Total" or c["Sexo"] != "Ambos sexos"
                    or c["Indicador"] != "Estudiantes salientes por programa"):
                continue
            yield {"indicador": "Salientes por programa de movilidad", "zona": c["Zona de movilidad"],
                   "nivel_academico": _dim(c, "Nivel"), "curso": c["Periodo"],
                   "anio": _anio_fin(c["Periodo"]), "estudiantes": dato}

    # -----------------------------------------------------------------------------------
    # Eurostat
    def _eurostat(nombre: str, consulta: str) -> dict:
        contenido = _cache(f"eurostat_{nombre}.json", f"{EUROSTAT}{consulta}&format=JSON&lang=EN")
        return json.loads(contenido)

    def _json_stat(datos: dict):
        from ingestion.eurostat import parse_json_stat_series
        yield from parse_json_stat_series(datos)

    @dlt.resource(name="universidad_eurostat", write_disposition="replace")
    def eurostat():
        consultas = {
            "titulados_25_34": ("edat_lfse_03", "edat_lfse_03?sex=T&age=Y25-34&isced11=ED5-8&unit=PC", "pct"),
            "empleo_recientes": ("edat_lfse_24", "edat_lfse_24?sex=T&age=Y20-34&isced11=ED5-8&duration=Y1-3&unit=PC", "pct"),
            "sobrecualificacion_25_34": ("lfsa_eoqgan", "lfsa_eoqgan?sex=T&age=Y25-34&citizen=TOTAL&unit=PC", "pct"),
            "gasto_estudiante_pps": ("educ_uoe_fine09", "educ_uoe_fine09?isced11=ED5-8&unit=PPS", "pps"),
            "gasto_estudiante_eur": ("educ_uoe_fine09", "educ_uoe_fine09?isced11=ED5-8&unit=EUR", "eur"),
        }
        for indicador, (tabla, consulta, unidad) in consultas.items():
            for coords, valor in _json_stat(_eurostat(indicador, consulta)):
                yield {"indicador": indicador, "tabla": tabla, "unidad": unidad,
                       "geo": coords["geo"], "anio": int(coords["time"]), "valor": valor}

    @dlt.resource(name="universidad_eurostat_poblacion", write_disposition="replace")
    def poblacion():
        geos = ["ES"] + [f"ES{x}" for x in ("11", "12", "13", "21", "22", "23", "24", "30", "41", "42",
                                             "43", "51", "52", "53", "61", "62", "70")]
        edades = "".join(f"&age=Y{e}" for e in range(18, 25))
        consulta = "demo_r_d2jan?sex=T&unit=NR" + edades + "".join(f"&geo={g}" for g in geos)
        for coords, valor in _json_stat(_eurostat("poblacion_18_24", consulta)):
            yield {"geo": coords["geo"], "edad": int(coords["age"][1:]), "anio": int(coords["time"]),
                   "poblacion": valor}

    return (estudiantes, campos, precios, becas, becados_pct, insercion, bcm_ccaa, rendimiento,
            pdi, ingresos, internacional, eurostat, poblacion)


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    from ingestion.destino import pipeline

    print(pipeline("universidad").run(universidad()))
