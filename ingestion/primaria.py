"""Fuente dlt de la atención primaria: espera, recursos, actividad, gasto y profesionales.

Ministerio de Sanidad
  primaria_inclasns       Indicadores Clave del SNS (INCLASNS-BD, https://inclasns.sanidad.gob.es),
                          por comunidad autónoma y total España, anuales. La aplicación publica sus
                          datos en JSON en `export/data?indicators=<id>&sex=<id>&areaCode=<ids>&
                          nse=<id>&nsc=<id>&nsi=<id>&year=<ids>` (la misma llamada que hace su botón
                          de exportar). Indicadores cargados (id INCLASNS, fuente primaria):
                            65  médicos de atención primaria (familia + pediatría) por 1.000 personas
                                asignadas (SIAP)
                            67  enfermeras de atención primaria por 1.000 personas asignadas (SIAP)
                            71  consultas de medicina de AP por persona asignada y año (SIAP)
                            73  consultas de enfermería de AP por persona asignada y año (SIAP)
                            362 urgencias de AP por 1.000 personas asignadas (SIAP)
                            363 urgencias hospitalarias por 1.000 habitantes (SIAE / CMBD)
                            351 % que consiguió cita con el médico de familia el mismo día o al
                                siguiente (Barómetro Sanitario)
                            342 % que valora bien o muy bien la atención del médico de familia
                                (Barómetro Sanitario)
                            343 lo mismo con el especialista (Barómetro Sanitario)
                            134 satisfacción con el funcionamiento del sistema sanitario público,
                                media 1-10 (Barómetro Sanitario)
                          Trampas: sin filtros, `export/data` devuelve solo hombres y mujeres y los
                          totales salen NaN: hay que pedir sex=51 (total), nse=71 (todos los niveles
                          educativos), nsc=79, nsi=84 y la lista de ids de año (no son consecutivos:
                          2004-2014 = 17-27, 2015 = 64 ...). Los ids de área: 30-49 comunidades y
                          ciudades autónomas, 50 España. Los valores NaN se descartan. El Barómetro no
                          se hizo en 2020 y 2021. Desde 2020 hay ruptura de serie de recursos humanos
                          en Cataluña (lo avisa el propio SIAP).
  primaria_egsp_funcional Estadística de Gasto Sanitario Público (EGSP, XLS egspGastoReal), tablas
                          3.4.01-3.4.17: gasto consolidado de cada comunidad autónoma por
                          clasificación funcional (servicios hospitalarios y especializados,
                          servicios primarios de salud, salud pública, servicios colectivos,
                          farmacia, traslados y prótesis, gasto de capital), miles de euros,
                          2002-último año (los dos últimos, provisionales: '(*)').
                          Ceuta y Melilla no están: su sanidad la gestiona el INGESA (Administración
                          Central).
  primaria_centros        Catálogo de Centros de Atención Primaria del SNS (XLSX anual, hoja
                          «Catálogo - <año>»): centros de salud y consultorios locales por provincia,
                          agregados aquí (una fila por provincia y tipo de centro).

INE (API Tempus3, tablas px de la Estadística de Profesionales Sanitarios Colegiados)
  primaria_colegiados_edad   Médicos colegiados por comunidad, provincia de colegiación, edad y
                             sexo: tabla 75013 (año 2024) y 79766 (año 2025). Cada tabla px es un
                             solo año y sus datos no traen el año: se fija aquí (TABLAS_EDAD).
                             Las comunidades uniprovinciales solo salen como comunidad.
  primaria_colegiados_serie  Serie nacional de médicos (tabla 30719, desde 1986) y enfermeros
                             (30726, tipo «Enfermeros») colegiados por sexo.

Eurostat (API JSON-stat 2.0), UE-27 y países de la UE
  primaria_eurostat       hlth_rs_physcat (médicos generalistas GEN_PRAC por 100.000 hab.),
                          hlth_rs_prs2 (médicos PHYS y enfermeras NRS que ejercen, PRACT, por
                          100.000 hab.), hlth_hc_phys (consultas al médico por habitante, serie
                          histórica, GEN_SPEC) y hlth_silc_08 (necesidades de examen médico no
                          cubiertas por lista de espera, WLIST, % de 16 y más años, total).

Licencias: Ministerio de Sanidad (reutilización libre con cita de la fuente, Ley 37/2007 y aviso
legal de sanidad.gob.es); INE (reutilización libre citando la fuente); Eurostat (CC BY 4.0).
"""

import io
import json
import logging
import re
import time
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

CACHE = Path(__file__).resolve().parent.parent / "data" / "primaria_cache"
UA = {"User-Agent": "spainfacts.org; datos abiertos"}

INCLASNS = "https://inclasns.sanidad.gob.es/"
INDICADORES = {
    65: "medicos_ap_por_1000_asig",
    67: "enfermeras_ap_por_1000_asig",
    71: "consultas_medicina_por_hab",
    73: "consultas_enfermeria_por_hab",
    362: "urgencias_ap_por_1000",
    363: "urgencias_hosp_por_1000_hab",
    351: "cita_24_48h_pct",
    342: "valoracion_ap_pct",
    343: "valoracion_ae_pct",
    134: "satisfaccion_sistema",
}
AREAS = list(range(30, 51))
ANIOS_IDS = list(range(1, 201))

EGSP_XLS = ("https://www.sanidad.gob.es/estadEstudios/estadisticas/inforRecopilaciones/"
            "gastoSanitario2005/tablasEstEGSP/egspGastoReal..xls")
CENTROS_PAGINA = ("https://www.sanidad.gob.es/estadEstudios/estadisticas/sisInfSanSNS/"
                  "ofertaRecursos/centrosSalud/home.htm")

INE = "https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/"
TABLAS_EDAD = {"75013": 2024, "79766": 2025}
TABLAS_SERIE = {"30719": "medicos", "30726": "enfermeros"}

EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
UE27 = ["AT", "BE", "BG", "CY", "CZ", "DE", "DK", "EE", "EL", "ES", "FI", "FR", "HR", "HU", "IE",
        "IT", "LT", "LU", "LV", "MT", "NL", "PL", "PT", "RO", "SE", "SI", "SK"]


def _get(url, params=None, intentos=4, **kw):
    for i in range(intentos):
        try:
            r = requests.get(url, params=params, headers=UA, timeout=300, **kw)
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("reintento %s (%s)", url, e)
            time.sleep(5 * (i + 1))


def _cache(nombre: str, url: str, params=None) -> bytes:
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if ruta.exists() and ruta.stat().st_size > 0:
        return ruta.read_bytes()
    datos = _get(url, params).content
    ruta.write_bytes(datos)
    return datos


# ------------------------------------------------------------------ INCLASNS
def _inclasns():
    for ind, columna in INDICADORES.items():
        params = {"indicators": ind, "sex": 51, "areaCode": ",".join(map(str, AREAS)),
                  "nse": 71, "nsc": 79, "nsi": 84, "year": ",".join(map(str, ANIOS_IDS))}
        datos = json.loads(_cache(f"inclasns_{ind}.json", INCLASNS + "export/data", params))
        for bloque in datos:
            meta = bloque["indicator"]
            for r in bloque["data"]:
                v = r.get("value")
                if v in (None, "NaN"):
                    continue
                yield {"indicador_id": ind, "indicador": columna, "codigo": meta.get("code"),
                       "area": r["areaCode"]["name"], "anio": int(r["year"]["name"][4:]),
                       "sexo": r["sex"]["name"], "valor": float(v)}


# ------------------------------------------------------------------ EGSP
def _egsp_funcional():
    import xlrd

    from ingestion.sanidad import _cod_ccaa

    wb = xlrd.open_workbook(file_contents=_cache("egsp.xls", EGSP_XLS))
    for hoja in wb.sheet_names():
        if not re.match(r"^Tabla 3\.4\.\d\d$", hoja):
            continue
        sh = wb.sheet_by_name(hoja)
        titulo = str(sh.cell_value(9, 1))
        cod = _cod_ccaa(titulo.upper())
        inicio = next(f for f in range(sh.nrows)
                      if "FUNCIONAL" in str(sh.cell_value(f, 1)).upper() and f > 20)
        fila_anios = next(f for f in range(inicio, inicio + 6)
                          if re.match(r"^\d{4}", str(sh.cell_value(f, 4))))
        anios = {}
        for c in range(sh.ncols):
            m = re.match(r"^(\d{4})", str(sh.cell_value(fila_anios, c)))
            if m:
                anios[c] = (int(m.group(1)), "(*)" in str(sh.cell_value(fila_anios, c)))
        for f in range(fila_anios + 1, sh.nrows):
            etiqueta = str(sh.cell_value(f, 2)).strip() or str(sh.cell_value(f, 1)).strip()
            if etiqueta.upper().startswith("APORTACI"):
                concepto = "Total"
            elif str(sh.cell_value(f, 2)).strip():
                concepto = etiqueta
            else:
                continue  # filas de porcentaje (sin etiqueta)
            for c, (anio, provisional) in anios.items():
                v = sh.cell_value(f, c)
                if isinstance(v, float):
                    yield {"hoja": hoja, "cod_ccaa": cod, "comunidad_hoja": titulo.strip(),
                           "concepto": concepto, "anio": anio, "provisional": provisional,
                           "miles_eur": v}
            if concepto == "Total":
                break


# ------------------------------------------------------------------ Catálogo de centros
def _centros():
    import openpyxl

    html = _get(CENTROS_PAGINA).text
    href = re.search(r'href="([^"]*?(\d{4})_C_Catal_Centros_AP\.xlsx)"', html)
    url = requests.compat.urljoin(CENTROS_PAGINA, href.group(1))
    anio = int(href.group(2))
    wb = openpyxl.load_workbook(io.BytesIO(_cache(f"centros_ap_{anio}.xlsx", url)), read_only=True)
    ws = next(w for w in wb.worksheets if w.title.startswith("Catálogo"))
    filas = ws.iter_rows(values_only=True)
    cab = [str(x) for x in next(filas)]
    i_ccaa, i_prov, i_tipo = (cab.index("SIAP_CCAA.NOMBRE"), cab.index("SIAP_PROVINCIAS.NOMBRE"),
                              cab.index("TIPOCENTRO"))
    i_zbs = cab.index("SIAP_ZONABASICA.NOMBRE")
    cuenta, zonas = {}, {}
    for r in filas:
        if not r[i_prov]:
            continue
        clave = (r[i_ccaa], r[i_prov], r[i_tipo])
        cuenta[clave] = cuenta.get(clave, 0) + 1
        zonas.setdefault((r[i_ccaa], r[i_prov]), set()).add((r[i_ccaa], r[i_prov], r[i_zbs]))
    for (ccaa, prov, tipo), n in sorted(cuenta.items()):
        yield {"anio_catalogo": anio, "ccaa_catalogo": ccaa, "provincia_catalogo": prov,
               "tipo_centro": tipo, "centros": n,
               "zonas_basicas": len(zonas[(ccaa, prov)]), "url": url}


# ------------------------------------------------------------------ INE
def _ine_json(tabla: str, **params):
    return json.loads(_cache(f"ine_{tabla}.json", INE + tabla, params))


def _colegiados_edad():
    for tabla, anio in TABLAS_EDAD.items():
        for serie in _ine_json(tabla, nult=1, tip="AM"):
            meta = {m["T3_Variable"]: m for m in serie["MetaData"]}
            if "Provincias" in meta:
                nivel, geo = "provincia", meta["Provincias"]
            elif "Comunidades y Ciudades Autónomas" in meta:
                nivel, geo = "ccaa", meta["Comunidades y Ciudades Autónomas"]
            else:
                nivel, geo = "pais", meta["Total Nacional"]
            for punto in serie.get("Data", []):
                if punto.get("Valor") is None:
                    continue
                yield {"tabla": tabla, "anio": anio, "nivel": nivel, "cod": geo["Codigo"],
                       "nombre_ine": geo["Nombre"], "edad": meta["edad"]["Nombre"],
                       "sexo": meta["sexo"]["Nombre"], "medicos": punto["Valor"]}


def _colegiados_serie():
    for tabla, profesion in TABLAS_SERIE.items():
        for serie in _ine_json(tabla, nult=60, tip="AM"):
            meta = {m["T3_Variable"]: m["Nombre"] for m in serie["MetaData"]}
            if profesion == "enfermeros" and meta.get("tipo de profesional") != "Enfermeros":
                continue
            for punto in serie.get("Data", []):
                if punto.get("Valor") is None:
                    continue
                yield {"tabla": tabla, "profesion": profesion, "sexo": meta.get("sexo"),
                       "anio": int(punto["NombrePeriodo"]), "colegiados": punto["Valor"]}


# ------------------------------------------------------------------ Eurostat
def _eurostat(dataset, nombre, indicador, **filtros):
    params = {"format": "JSON", "lang": "EN", "geo": UE27 + ["EU27_2020"], **filtros}
    datos = json.loads(_cache(f"eurostat_{nombre}.json", EUROSTAT + dataset, params))
    for coords, valor in parse_json_stat_series(datos):
        if valor is None:
            continue
        yield {"dataset": dataset, "indicador": indicador, "geo": coords.get("geo"),
               "anio": int(coords.get("time")), "valor": float(valor)}


@dlt.source(name="primaria")
def primaria():
    @dlt.resource(name="primaria_inclasns", write_disposition="replace")
    def inclasns():
        yield from _inclasns()

    @dlt.resource(name="primaria_egsp_funcional", write_disposition="replace")
    def egsp():
        yield from _egsp_funcional()

    @dlt.resource(name="primaria_centros", write_disposition="replace")
    def centros():
        yield from _centros()

    @dlt.resource(name="primaria_colegiados_edad", write_disposition="replace")
    def colegiados_edad():
        yield from _colegiados_edad()

    @dlt.resource(name="primaria_colegiados_serie", write_disposition="replace")
    def colegiados_serie():
        yield from _colegiados_serie()

    @dlt.resource(name="primaria_eurostat", write_disposition="replace")
    def eurostat():
        yield from _eurostat("hlth_rs_physcat", "gp", "generalistas_por_100k_hab",
                             unit="P_HTHAB", med_spec="GEN_PRAC")
        yield from _eurostat("hlth_rs_prs2", "medicos", "medicos_por_100k_hab",
                             unit="P_HTHAB", med_spec="PHYS", wstatus="PRACT")
        yield from _eurostat("hlth_rs_prs2", "enfermeras", "enfermeras_por_100k_hab",
                             unit="P_HTHAB", med_spec="NRS", wstatus="PRACT")
        yield from _eurostat("hlth_hc_phys", "consultas", "consultas_medico_por_hab",
                             unit="NR_HAB", med_spec="GEN_SPEC")
        yield from _eurostat("hlth_silc_08", "espera", "necesidades_no_cubiertas_espera_pct",
                             unit="PC", reason="WLIST", quant_inc="TOTAL", age="Y_GE16", sex="T")

    return inclasns, egsp, centros, colegiados_edad, colegiados_serie, eurostat


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    from ingestion.destino import pipeline

    print(pipeline("primaria").run(primaria()))
