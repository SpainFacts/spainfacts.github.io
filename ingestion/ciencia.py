"""Fuente dlt «Ciencia e innovación» (tema `ciencia`): quién hace y quién paga la I+D, el presupuesto
público de I+D+I aprobado frente al ejecutado, las personas que investigan y los resultados.

1) Ministerio de Ciencia, Innovación y Universidades, Sistema de Información sobre Ciencia, Tecnología e
   Innovación (SICTI), «Estadística de créditos presupuestarios de I+D+I»:
     https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age.html
     https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age_ccaa.html
   Dos libros XLSX (tabla 1.1 de cada uno): ejecución del presupuesto de gastos en I+D+I del Estado
   (fuente IGAE) y de las comunidades autónomas, por capítulos y por políticas de gasto (Política de
   Gasto 46 «Investigación, desarrollo, innovación y digitalización», otras políticas con programas de
   I+D+I y, en las comunidades, Fondos Generales Universitarios), con créditos iniciales, créditos
   definitivos y obligaciones reconocidas netas, en millones de euros, 2017 en adelante.
   Trampas:
     - El enlace al libro lleva un identificador /dam/jcr:<uuid>/ que cambia en cada edición: se busca
       en la página HTML el primer enlace .xlsx.
     - Cada año ocupa 4 columnas (iniciales, definitivos, obligaciones, % de ejecución); la cabecera del
       año está en la fila superior, a veces como texto «2025 (P)» (provisional). A la derecha vienen las
       tasas de variación (cabecera «TASA...»), que se ignoran.
     - El «Estado» de la estadística del Ministerio incluye los organismos autónomos y agencias (AEI,
       ISCIII, OPI...), no solo el subsector Estado del BOE: la PG46 de 2023 da 17.767 M€ de créditos
       iniciales frente a los 14.410 M€ del subsector Estado en la resolución de la IGAE en el BOE.
     - Los datos de comunidades excluyen los fondos MRR (pestaña aparte, no se carga) y los programas
       de la PG46 autonómica que no son I+D+I (estadística, sociedad de la información...). No hay Ceuta
       ni Melilla.
   La web de la IGAE y la de la SEPG prohíben los robots (robots.txt «Disallow: /»); ciencia.gob.es no
   tiene robots.txt.                                     -> ciencia_presupuesto_age, ciencia_presupuesto_ccaa

2) Eurostat (API de diseminación JSON-stat, licencia CC BY 4.0):
     rd_e_gerdfund  gasto interno en I+D (GERD) por origen de los fondos, % PIB, €/hab y M€
                                                          -> ciencia_gerd_fondos
     gba_nabsfin07  créditos presupuestarios públicos para I+D (GBARD): total, civil y defensa
                                                          -> ciencia_gbard
     rd_p_persocc   personal investigador por sector y sexo (EJC y personas)
     rd_p_perslf    investigadores en % del empleo por sector (EJC)  -> ciencia_personal
     pat_ep_tot     solicitudes de patentes a la Oficina Europea de Patentes por país del solicitante
                    (número y por millón de habitantes)   -> ciencia_patentes
     htec_si_exp4   exportaciones de alta tecnología en % de las exportaciones -> ciencia_alta_tecnologia
     educ_uoe_grad02 titulados de doctorado (CINE 8), total y mujeres -> ciencia_doctorados
     inn_cis11_bas / inn_cis12_bas / inn_cis13_bas  encuesta comunitaria de innovación 2018, 2020 y
                    2022: empresas con actividad innovadora, % del total (10 o más asalariados,
                    actividades B-M73 del reglamento)   -> ciencia_innovacion
   Trampa: los ficheros JSON de algunos datasets pesan decenas de MB si no se filtran; se piden solo
   las dimensiones necesarias.

3) Banco Mundial, World Development Indicators (CC BY 4.0): IP.JRN.ARTC.SC, artículos científicos y
   técnicos publicados por país (fuente: National Science Foundation con datos de Scopus).
     https://api.worldbank.org/v2/country/all/indicator/IP.JRN.ARTC.SC?format=json&per_page=20000
   La API tarda a veces más de dos minutos: se guarda en caché.  -> ciencia_publicaciones

Uso: ciencia(cache_dir=...). Las descargas quedan en data/ciencia_cache/.
"""

from __future__ import annotations

import io
import json
import logging
import re
import time
import unicodedata
from pathlib import Path

import dlt
import openpyxl
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE_POR_DEFECTO = REPO_ROOT / "data" / "ciencia_cache"
UA = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}
CIENCIA = "https://www.ciencia.gob.es"
PAGINA_AGE = CIENCIA + "/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age.html"
PAGINA_CCAA = CIENCIA + "/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age_ccaa.html"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
BANCO_MUNDIAL = "https://api.worldbank.org/v2/country/all/indicator/IP.JRN.ARTC.SC?format=json&per_page=20000&date=1990:2030"


def _get(url: str, params=None, timeout=300, intentos=4) -> requests.Response:
    for i in range(intentos):
        try:
            r = requests.get(url, params=params, headers=UA, timeout=timeout)
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("ciencia: reintento %s (%s)", url, e)
            time.sleep(5 * (i + 1))


def _cache(cache: Path, nombre: str, descarga) -> bytes:
    f = cache / nombre
    if f.exists() and f.stat().st_size > 0:
        return f.read_bytes()
    contenido = descarga()
    f.write_bytes(contenido)
    return contenido


def _norm(s) -> str:
    t = unicodedata.normalize("NFKD", str(s or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]", "", t)


# ---------------------------------------------------------------------------------------------
# 1) SICTI: créditos presupuestarios de I+D+I
_CCAA = {
    "andalucia": "01", "aragon": "02", "asturiasprincipadode": "03", "balearsilles": "04", "canarias": "05",
    "cantabria": "06", "castillayleon": "07", "castillalamancha": "08", "cataluna": "09",
    "comunitatvalenciana": "10", "extremadura": "11", "galicia": "12", "madridcomunidadde": "13",
    "murciareginde": "14", "murciaregionde": "14", "navarracomunidadforalde": "15", "paisvasco": "16",
    "riojala": "17", "ceuta": "18", "melilla": "19",
}


def _libro_sicti(cache: Path, pagina: str, nombre: str) -> bytes:
    def descarga():
        html = _get(pagina).text
        enlaces = re.findall(r'href="(/dam/[^"]+\.xlsx)"', html)
        if not enlaces:
            raise RuntimeError(f"SICTI: sin enlace .xlsx en {pagina}")
        # en la página de comunidades el primero es el de las CCAA y el segundo el de la AGE
        enlace = next((e for e in enlaces if ("CCAA" in e) == ("ccaa" in pagina)), enlaces[0])
        log.info("SICTI: %s", enlace)
        return _get(CIENCIA + enlace).content
    return _cache(cache, nombre, descarga)


def _filas_sicti(contenido: bytes, por_ccaa: bool):
    """Filas (comunidad, grupo, partida, año, iniciales, definitivos, obligaciones) de la tabla 1.1."""
    wb = openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)
    filas = list(wb["1.1"].iter_rows(values_only=True))
    i_cab = next(i for i, f in enumerate(filas) if any("CREDITOS INICIALES" in str(v or "").upper() for v in f))
    anios = {}  # columna de créditos iniciales -> (año, provisional)
    for j, v in enumerate(filas[i_cab - 1]):
        if v is None:
            continue
        m = re.match(r"^\s*(\d{4})\s*(\(P\))?", str(v))
        if m and "INICIALES" in str(filas[i_cab][j] or "").upper():
            anios[j] = (int(m.group(1)), bool(m.group(2)))
    col_etiqueta = 3 if por_ccaa else 1
    comunidad, grupo = None, None
    for f in filas[i_cab + 1:]:
        if por_ccaa and f[2] is not None and str(f[2]).strip():
            comunidad = str(f[2]).strip()
        etiqueta = str(f[col_etiqueta] or "").strip()
        if not etiqueta:
            continue
        if etiqueta.upper().startswith("TOTALES"):
            grupo, partida = etiqueta, "Total"
        else:
            partida = etiqueta
        for j, (anio, provisional) in anios.items():
            ci, cd, orn = f[j], f[j + 1], f[j + 2]
            if not any(isinstance(x, (int, float)) for x in (ci, cd, orn)):
                continue
            yield {"comunidad": comunidad, "grupo": grupo, "partida": partida, "anio": anio,
                   "provisional": provisional,
                   "creditos_iniciales_meur": float(ci) if isinstance(ci, (int, float)) else None,
                   "creditos_definitivos_meur": float(cd) if isinstance(cd, (int, float)) else None,
                   "obligaciones_meur": float(orn) if isinstance(orn, (int, float)) else None}


# ---------------------------------------------------------------------------------------------
# 2) Eurostat
def _eurostat(cache: Path, ds: str, nombre: str, **params):
    def descarga():
        p = {"format": "JSON", "lang": "EN", **params}
        return _get(EUROSTAT + ds, params=p).content
    datos = json.loads(_cache(cache, f"eurostat_{nombre}.json", descarga))
    for coords, valor in parse_json_stat_series(datos):
        if valor is None:
            continue
        fila = {k: v for k, v in coords.items() if k not in ("freq", "time")}
        fila["anio"] = int(str(coords["time"])[:4])
        fila["valor"] = float(valor)
        fila["dataset"] = ds
        yield fila


@dlt.source(name="ciencia")
def ciencia(cache_dir: str | Path | None = None):
    cache = Path(cache_dir) if cache_dir else CACHE_POR_DEFECTO
    cache.mkdir(parents=True, exist_ok=True)

    @dlt.resource(name="ciencia_presupuesto_age", write_disposition="replace")
    def presupuesto_age():
        contenido = _libro_sicti(cache, PAGINA_AGE, "sicti_creditos_age.xlsx")
        yield [{k: v for k, v in f.items() if k != "comunidad"} for f in _filas_sicti(contenido, False)]

    @dlt.resource(name="ciencia_presupuesto_ccaa", write_disposition="replace")
    def presupuesto_ccaa():
        contenido = _libro_sicti(cache, PAGINA_CCAA, "sicti_creditos_ccaa.xlsx")
        filas = []
        for f in _filas_sicti(contenido, True):
            n = _norm(f["comunidad"])
            if n.startswith("totales"):
                continue
            cod = _CCAA.get(n)
            if not cod:
                log.warning("SICTI: comunidad sin código %r", f["comunidad"])
                continue
            filas.append({"cod_ccaa": cod, **f})
        yield filas

    @dlt.resource(name="ciencia_gerd_fondos", write_disposition="replace")
    def gerd_fondos():
        yield list(_eurostat(cache, "rd_e_gerdfund", "gerdfund", sectperf="TOTAL",
                             unit=["PC_GDP", "EUR_HAB", "MIO_EUR"],
                             sectfund=["TOTAL", "BES", "GOV", "HES", "PNP", "ROW", "ROW_EC"]))

    @dlt.resource(name="ciencia_gbard", write_disposition="replace")
    def gbard():
        yield list(_eurostat(cache, "gba_nabsfin07", "gbard", nabs07=["TOTAL", "TOTALXNABS14", "NABS14"],
                             unit=["PC_GDP", "EUR_HAB", "MIO_EUR"]))

    @dlt.resource(name="ciencia_personal", write_disposition="replace")
    def personal():
        filas = list(_eurostat(cache, "rd_p_persocc", "persocc", prof_pos="RSE", unit=["FTE", "HC"]))
        filas += list(_eurostat(cache, "rd_p_perslf", "perslf", prof_pos="RSE", sex="T", unit="PC_EMP_FTE"))
        yield filas

    @dlt.resource(name="ciencia_patentes", write_disposition="replace")
    def patentes():
        yield list(_eurostat(cache, "pat_ep_tot", "patentes", coop_ptn="APPL", unit=["NR", "P_MHAB"]))

    @dlt.resource(name="ciencia_alta_tecnologia", write_disposition="replace")
    def alta_tecnologia():
        yield list(_eurostat(cache, "htec_si_exp4", "htec"))

    @dlt.resource(name="ciencia_doctorados", write_disposition="replace")
    def doctorados():
        yield list(_eurostat(cache, "educ_uoe_grad02", "doctorados", isced11="ED8", iscedf13="TOTAL",
                             sex=["T", "F"], unit="NR"))

    @dlt.resource(name="ciencia_innovacion", write_disposition="replace")
    def innovacion():
        filas = []
        for ds, ola in (("inn_cis11_bas", 2018), ("inn_cis12_bas", 2020), ("inn_cis13_bas", 2022)):
            for f in _eurostat(cache, ds, f"cis{ola}", unit="PC", indic_inn="ENT", enterpr=["INN", "PRD"],
                               sizeclas=["TOTAL", "10-49", "50-249", "GE250"], nace_r2="B-M73_INN"):
                f["ola"] = ola
                filas.append(f)
        yield filas

    @dlt.resource(name="ciencia_publicaciones", write_disposition="replace")
    def publicaciones():
        datos = json.loads(_cache(cache, "wb_articulos.json", lambda: _get(BANCO_MUNDIAL, timeout=600).content))
        yield [{"iso3": d["countryiso3code"], "pais_bm": d["country"]["value"], "anio": int(d["date"]),
                "articulos": float(d["value"])}
               for d in datos[1] if d.get("value") is not None and d.get("countryiso3code")]

    return (presupuesto_age, presupuesto_ccaa, gerd_fondos, gbard, personal, patentes, alta_tecnologia,
            doctorados, innovacion, publicaciones)


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    from ingestion.destino import pipeline

    print(pipeline("ciencia").run(ciencia()))
