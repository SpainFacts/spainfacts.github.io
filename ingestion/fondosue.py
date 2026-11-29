"""Fuente dlt «España y el dinero de la Unión Europea» (tema `fondosue`).

1. Presupuesto de la UE por Estado miembro (Comisión Europea, DG BUDG, «EU spending and revenue»):
   https://commission.europa.eu/strategy-and-policy/eu-budget/long-term-eu-budget/2021-2027/spending-and-revenue_en
   Un Excel con una hoja por año (2000-último cerrado) con el gasto asignado a cada país por partida y
   los ingresos (recursos propios) que aporta cada país, en millones de euros corrientes, y la RNB.
   Trampas:
   - La estructura cambia con cada marco financiero (2000-2006, 2007-2013, 2014-2020, 2021-2027):
     la etiqueta y el código de la partida están en columnas distintas (D; C+D; B+C; A+B) y las
     rúbricas son otras. Desde 2021 la tabla principal no incluye NextGenerationEU (va en una
     segunda tabla por país: se guardan su total y la línea del MRR). Se clasifica cada año en 7 políticas comparables (ver `_clasificar`);
     «otras» se obtiene por diferencia con el TOTAL EXPENDITURE para que la suma cuadre.
   - La cabecera de países (BE, BG...) no está siempre en la misma fila (2004-2006 tienen 13 filas
     vacías) y desde 2021 hay tres tablas en la hoja (gasto, NextGenerationEU y ingresos), cada una
     con su cabecera: se lee la cabecera vigente en cada fila.
   - Hasta 2020 los ingresos traen «TOTAL national contribution» (IVA + RNB + correcciones) y los
     recursos propios tradicionales (aranceles) netos de gastos de recaudación. Desde 2021 no hay
     total de contribución nacional: se guardan las piezas (IVA, RNB, reducción bruta, plástico y
     saldos y ajustes) y se suman en dbt. Celdas «-» = 0.
   - Reino Unido (UK) es miembro hasta 2020 y Grecia viene como EL.
   Licencia: reutilización de documentos de la Comisión (Decisión 2011/833/UE, CC BY 4.0).
                                                               -> fondosue_ue_gasto, fondosue_ue_ingresos

2. Mecanismo de Recuperación y Resiliencia en contabilidad nacional (Eurostat, CC BY 4.0):
   - gov_rrf_fa: fondos recibidos (F2R_F4R) por subvenciones (GRNT) y préstamos (LOAN), en millones,
     % del PIB y % de la asignación (PC_ALLOC), por año y país.
   - gov_rrf_use: usos (gasto financiado con el MRR: corriente, capital, FBCF...) con las mismas unidades.
   El cuadro de mando de la Comisión (Recovery and Resilience Scoreboard) no tiene descarga abierta
   (es una aplicación Qlik); por eso no hay desembolsos por fecha ni hitos.  -> fondosue_rrf

3. Ejecución presupuestaria del MRR en el Estado (IGAE, «Estadísticas mensuales de ejecución del
   presupuesto», libro Excel). Página por año:
   https://www.igae.pap.hacienda.gob.es/sitios/igae/es-ES/Contabilidad/ContabilidadPublica/CPE/EjecucionPresupuestaria/Paginas/imejecucionpresupuesto<AAAA>.aspx
   (el año en curso, sin año en el nombre). Se toma el libro de diciembre de cada año desde 2021 y el
   último mes del año en curso. Hojas: «MRR 00» por sección (ministerio), «MRR 01» por capítulo y
   «MRR nn» por programa y concepto de cada sección. Miles de euros: créditos iniciales,
   modificaciones, definitivos, autorizaciones, compromisos, obligaciones reconocidas netas y pagos.
   Trampas: el nombre del fichero cambia («MENSUAL DICIEMBRE 2024 (EXCEL).xlsx», «12-MENSUAL
   DICIEMBRE 2022 (EXCEL).xlsx», «MENSUAL DICIEMBRE 2025.xlsx»), se busca en la página; los nombres
   de hoja llevan espacios al final; el programa («12KB-C11.I02 ...») lleva el componente del Plan
   (C11) en el nombre; «000X-Transferencias y libramientos internos» son transferencias a organismos.
   Licencia: reutilización de la información del sector público (Ley 37/2007), citando la fuente.
                                                               -> fondosue_mrr_secciones, fondosue_mrr_capitulos, fondosue_mrr_programas

4. Política de cohesión (Comisión Europea, Cohesion Open Data Platform, Socrata, CC BY 4.0):
   - 2014-2020 «ESIF 2014-2020 EU payments» (gayr-92qh): importe UE planificado y pagos netos
     acumulados a final de cada año, por programa (incluye FEADER y FEMP).
   - 2021-2027 «EU payment details (timeseries)» (pbbz-hmfu): lo mismo para FEDER, FSE+, FC, FTJ,
     FEMPA, fondos de Interior y el Plan Estratégico de la PAC (FEADER).
   Se agrega en la propia consulta SoQL por país, fondo y año, y para España por programa.
   Trampas: los pagos son acumulados (no anuales); el año en curso se actualiza a diario
   (is_latest_period = 'Y'); los programas de cooperación territorial (Interreg) van con ms = 'TC'.
                                                               -> fondosue_cohesion_paises, fondosue_cohesion_programas_es
"""

from __future__ import annotations

import hashlib
import json
import logging
import re
import time
import unicodedata
from pathlib import Path
from urllib.parse import unquote, urljoin

import dlt
import openpyxl
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE_POR_DEFECTO = REPO_ROOT / "data" / "fondosue_cache"
UA = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}

URL_UE_PAGINA = ("https://commission.europa.eu/strategy-and-policy/eu-budget/long-term-eu-budget/"
                 "2021-2027/spending-and-revenue_en")
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
IGAE = "https://www.igae.pap.hacienda.gob.es"
IGAE_PAGINA = (IGAE + "/sitios/igae/es-ES/Contabilidad/ContabilidadPublica/CPE/EjecucionPresupuestaria/"
               "Paginas/imejecucionpresupuesto{anio}.aspx")
COHESION = "https://cohesiondata.ec.europa.eu/resource/{id}.json"
MESES = ["ENERO", "FEBRERO", "MARZO", "ABRIL", "MAYO", "JUNIO", "JULIO", "AGOSTO", "SEPTIEMBRE",
         "OCTUBRE", "NOVIEMBRE", "DICIEMBRE"]


# --- utilidades -------------------------------------------------------------------------------
def _norm(t) -> str:
    t = unicodedata.normalize("NFKD", str(t or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"\s+", " ", t).strip()


def _get(url, params=None, intentos=5, timeout=(30, 300)):
    for i in range(intentos):
        try:
            r = requests.get(url, params=params, headers=UA, timeout=timeout)
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            log.warning("GET %s (intento %d): %s", url[:150], i + 1, e)
            if i == intentos - 1:
                raise
            time.sleep(3 * (i + 1))


class Cache:
    def __init__(self, cache_dir):
        self.dir = Path(cache_dir)
        self.dir.mkdir(parents=True, exist_ok=True)

    def ruta(self, nombre):
        return self.dir / nombre

    def bytes(self, nombre, url, params=None, refrescar=False):
        p = self.ruta(nombre)
        if p.exists() and p.stat().st_size > 0 and not refrescar:
            return p.read_bytes()
        datos = _get(url, params=params).content
        p.write_bytes(datos)
        return datos


def _num(v):
    if v is None:
        return None
    if isinstance(v, (int, float)):
        return float(v)
    s = str(v).strip()
    if s in ("", "-", "–", "n.a.", ":"):
        return 0.0 if s in ("-", "–") else None
    try:
        return float(s.replace(".", "").replace(",", ".")) if re.search(r",\d+$", s) else float(s)
    except ValueError:
        return None


# --- 1. Presupuesto de la UE por país ------------------------------------------------------------
RE_CODIGO = re.compile(r"^(\d+(\.[0-9A-Z]*)*\.?|[OS](\.[0-9A-Z.]*)?)$")


def _url_excel_ue(cache: Cache) -> str:
    html = cache.bytes("ue_spending_revenue.html", URL_UE_PAGINA, refrescar=True).decode("utf-8", "ignore")
    enlaces = re.findall(r'href="([^"]*eu_budget_spending_and_revenue_[^"]*\.xlsx)"', html)
    if not enlaces:
        raise RuntimeError("No se encuentra el Excel «eu_budget_spending_and_revenue» en la página de la Comisión")
    return urljoin("https://commission.europa.eu/", enlaces[0].replace("&amp;", "&"))


def _filas_hoja(ws):
    """Devuelve (tabla, codigo, etiqueta, {pais: valor}) por fila con datos. `tabla` es la tabla de la
    hoja en la que está la fila según su cabecera: gasto, ngeu (desde 2021) o ingresos (desde 2021)."""
    cab, tabla = None, "gasto"
    for r in ws.iter_rows(values_only=True):
        celdas = list(r)
        textos = [str(v).strip() if isinstance(v, str) else v for v in celdas]
        if "BE" in textos and "DE" in textos:
            cab = {j: v for j, v in enumerate(textos) if isinstance(v, str) and re.fullmatch(r"[A-Z]{2}", v)}
            cabecera = _norm(" ".join(str(v) for v in textos if isinstance(v, str)))
            tabla = ("ngeu" if "nextgeneration" in cabecera.replace(" ", "") else
                     "ingresos" if "revenue" in cabecera else "gasto")
            continue
        if cab is None:
            continue
        codigo, etiqueta = None, None
        for v in celdas[:4]:
            if v is None:
                continue
            s = str(v).strip()
            if not s:
                continue
            if codigo is None and etiqueta is None and RE_CODIGO.match(s) and len(s) <= 12:
                codigo = s
            elif isinstance(v, str) and etiqueta is None:
                etiqueta = s
        if etiqueta is None and codigo in ("O", "S"):
            etiqueta = codigo
        if etiqueta is None:
            continue
        valores = {p: _num(celdas[j]) if j < len(celdas) else None for j, p in cab.items()}
        yield tabla, codigo, etiqueta, valores


def _clasificar(anio, codigo, etiqueta):
    """Clave de la partida que se guarda (None si no se usa). Gasto: total y bloques sin solapes."""
    e = _norm(etiqueta)
    c = (codigo or "").rstrip(".").strip()
    if e.startswith("total expenditure"):
        return "gasto_total"
    if anio <= 2006:
        if e.startswith("1. agriculture"):
            return "agricultura"
        if e == "rural development":
            return "desarrollo_rural"
        if e.startswith("2. structural actions"):
            return "cohesion"
        if e.startswith("3. internal policies"):
            return "competitividad"
        if e.startswith("5. administration"):
            return "administracion"
        return None
    if anio <= 2020:
        return {"1.1": "competitividad", "1.2": "cohesion", "2.0.1": "agricultura_mercados",
                "2": "recursos_naturales", "5": "administracion"}.get(c)
    return {"1": "competitividad", "2.1": "cohesion", "3.1": "agricultura_mercados",
            "3.2": "rural_medioambiente", "7": "administracion"}.get(c)


INGRESOS = [
    (r"^total national contribution", "contribucion_nacional"),
    (r"^traditional own resources", "rpt"),
    (r"^customs duties$", "aranceles"),
    (r"^sugar levies$", "cotizaciones_azucar"),
    (r"^(vat-based own resource|own resources based on vat)", "recurso_iva"),
    (r"^(gni-based own resource|gnp-based own resource|own resources based on gni)", "recurso_rnb"),
    (r"^uk correction", "correccion_uk"),
    (r"^gross reduction", "reduccion_bruta"),
    (r"^own resources based on plastic", "recurso_plastico"),
    (r"^total own resources", "recursos_propios"),
    (r"^total balances and adjustments", "saldos_ajustes"),
    (r"^gross national income", "rnb"),
]


def ue_presupuesto(cache: Cache):
    url = _url_excel_ue(cache)
    nombre = "ue_" + re.search(r"filename=([^&]+)", url).group(1) if "filename=" in url else "ue_presupuesto.xlsx"
    datos = cache.bytes(nombre, url)
    p = cache.ruta(nombre)
    wb = openpyxl.load_workbook(p, read_only=True, data_only=True)
    gasto, ingresos = [], []
    for hoja in wb.sheetnames:
        if not re.fullmatch(r"\d{4}", hoja.strip()):
            continue
        anio = int(hoja.strip())
        for tabla, codigo, etiqueta, valores in _filas_hoja(wb[hoja]):
            e = _norm(etiqueta)
            if tabla == "ngeu":
                c = (codigo or "").rstrip(".").strip()
                clave = "ngeu_total" if e.startswith("total ngeu") else "ngeu_mrr" if c == "2.2.21" else None
                if clave:
                    for pais, v in valores.items():
                        if v is not None:
                            gasto.append({"anio": anio, "concepto": clave, "codigo": codigo, "partida": etiqueta,
                                          "cod_pais_fuente": pais, "valor_meur": v})
                continue
            clave_ing = next((k for patron, k in INGRESOS if re.search(patron, e)), None)
            if clave_ing:
                for pais, v in valores.items():
                    if v is not None:
                        ingresos.append({"anio": anio, "concepto": clave_ing, "partida": etiqueta,
                                         "cod_pais_fuente": pais, "valor_meur": v})
                continue
            if tabla == "ingresos":
                continue
            clave = _clasificar(anio, codigo, etiqueta)
            if clave:
                for pais, v in valores.items():
                    if v is not None:
                        gasto.append({"anio": anio, "concepto": clave, "codigo": codigo, "partida": etiqueta,
                                      "cod_pais_fuente": pais, "valor_meur": v})
    wb.close()
    log.info("UE: %d filas de gasto, %d de ingresos", len(gasto), len(ingresos))
    return gasto, ingresos


# --- 2. Eurostat MRR -------------------------------------------------------------------------------
def eurostat_rrf(cache: Cache):
    filas = []
    for tabla in ("gov_rrf_fa", "gov_rrf_use"):
        datos = json.loads(cache.bytes(f"{tabla}.json", EUROSTAT + tabla, params={"lang": "en"}, refrescar=True))
        for c, v in parse_json_stat_series(datos):
            if v is None:
                continue
            if tabla == "gov_rrf_fa" and not (c.get("na_item") == "F2R_F4R" and c.get("finpos") == "NET"
                                                and c.get("stk_flow") == "TRN"):
                continue
            filas.append({"tabla": tabla, "na_item": c.get("na_item"), "fin_typ": c.get("fin_typ"),
                          "unit": c.get("unit"), "geo": c.get("geo"), "anio": int(c["time"]), "valor": float(v)})
    return filas


# --- 3. IGAE: ejecución del MRR ----------------------------------------------------------------------
RE_LIBRO = re.compile(r"MENSUAL (" + "|".join(MESES) + r") (\d{4})( \(EXCEL\))?\.xlsx$", re.I)


def _libros_igae(anio, actual):
    url = IGAE_PAGINA.format(anio="" if actual else anio)
    html = _get(url).text
    libros = {}
    for href in re.findall(r'href="([^"]+\.xlsx)"', html):
        nombre = unquote(href.split("/")[-1])
        if "ANEXO" in nombre.upper():
            continue
        m = RE_LIBRO.search(nombre)
        if m and int(m.group(2)) == anio:
            libros[MESES.index(m.group(1).upper()) + 1] = urljoin(IGAE, href)
    return libros


def _valores_igae(fila, prorroga=False):
    """Hasta 2024: iniciales, modificaciones, definitivos, autorizaciones, compromisos, obligaciones,
    pagos, %. Con presupuesto prorrogado (libros de 2025 y 2026) hay una columna más tras los iniciales,
    «Adaptación A.C.M. prórroga», y el crédito «total ajustado» (= 1 - 2 + 3) ocupa el lugar del definitivo."""
    claves = ["credito_inicial", "modificaciones", "credito_definitivo", "autorizaciones",
              "comprometido", "obligaciones", "pagos"]
    if prorroga:
        claves = ["credito_inicial", "adaptacion_prorroga"] + claves[1:]
    nums = [_num(v) for v in fila[1:1 + len(claves)]]
    vals = {k: (nums[i] if i < len(nums) else None) for i, k in enumerate(claves)}
    vals.setdefault("adaptacion_prorroga", 0.0 if any(v is not None for v in vals.values()) else None)
    return vals


def igae_mrr(cache: Cache, desde=2021, hasta=None):
    from datetime import date
    hoy = date.today()
    hasta = hasta or hoy.year
    secciones, capitulos, programas = [], [], []
    for anio in range(desde, hasta + 1):
        try:
            libros = _libros_igae(anio, actual=(anio == hoy.year))
        except requests.RequestException as e:
            log.warning("IGAE %s: sin página (%s)", anio, e)
            continue
        if not libros:
            log.warning("IGAE %s: sin libros Excel", anio)
            continue
        mes = max(libros)
        url = libros[mes]
        nombre = f"igae_mensual_{anio}_{mes:02d}.xlsx"
        cache.bytes(nombre, url, refrescar=(anio == hoy.year))
        wb = openpyxl.load_workbook(cache.ruta(nombre), read_only=True, data_only=True)
        # «MRR 00» hasta 2024, «MRR00 25» desde 2025; 2021 trae además «MRR 26 51» (segunda hoja de una sección)
        hojas = {}
        for h in wb.sheetnames:
            m = re.match(r"^MRR\s*(\d{2})", h.strip().upper())
            if m:
                hojas[h] = "MRR " + m.group(1)
        if not hojas:
            log.warning("IGAE %s-%02d: el libro no tiene hojas MRR", anio, mes)
            continue
        base = {"anio": anio, "mes": mes, "fichero": url}
        for hoja, clave in hojas.items():
            filas = list(wb[hoja].iter_rows(values_only=True))
            prorroga = any(isinstance(v, str) and "ADAPTACI" in v.upper() for r in filas[:6] for v in r)
            titulo = next((str(r[0]) for r in filas if r and isinstance(r[0], str) and "RECUPERACI" in r[0].upper()), "")
            if "RESILIENCIA" not in titulo.upper():
                continue  # «MRR 26 51» es REACT-EU (servicio 51), no el MRR
            seccion_hoja = titulo.split("\n")[1].strip() if "\n" in titulo else ""
            orden = 0
            for r in filas:
                if not r or not isinstance(r[0], str):
                    continue
                etiqueta = r[0].strip()
                if "RECUPERACI" in etiqueta.upper() or etiqueta.upper().startswith(("MILES", "INICIALES")):
                    continue
                vals = _valores_igae(r, prorroga)
                etiqueta = etiqueta.replace("	", " ").strip()
                if all(v is None for v in vals.values()):
                    continue
                orden += 1
                if clave == "MRR 00":
                    secciones.append({**base, "seccion": etiqueta, "orden": orden, **vals})
                elif clave == "MRR 01":
                    capitulos.append({**base, "capitulo": etiqueta, "orden": orden, **vals})
                else:
                    m = re.match(r"^([0-9A-ZÑ]{4})\s*-\s*(.*)$", etiqueta)  # «42ÑA-...» lleva Ñ
                    if not m:
                        continue  # conceptos económicos (3-5 cifras): ya están en el programa
                    comp = re.search(r"\bC(\d{2})\.?[IR]?\d*", m.group(2))
                    programas.append({**base, "hoja": clave, "seccion": seccion_hoja, "programa_cod": m.group(1),
                                      "programa": m.group(2).strip(), "hoja_libro": hoja,
                                      "componente": f"C{comp.group(1)}" if comp else None, **vals})
        wb.close()
    return secciones, capitulos, programas


# --- 4. Cohesión ---------------------------------------------------------------------------------
COH = {
    "2014-2020": {"id": "gayr-92qh", "plan": "net_planned_eu_amount"},
    "2021-2027": {"id": "pbbz-hmfu", "plan": "actual_plan_eu_amt_latest_adop"},
}


def _soql(cache, nombre, dataset, params):
    clave = hashlib.md5(json.dumps(params, sort_keys=True).encode()).hexdigest()[:8]
    datos = cache.bytes(f"coh_{nombre}_{clave}.json", COHESION.format(id=dataset), params={**params, "$limit": 50000},
                        refrescar=True)
    return json.loads(datos)


def cohesion(cache: Cache):
    paises, programas = [], []
    for periodo, cfg in COH.items():
        sel = f"ms,fund,year,sum({cfg['plan']}) as planificado,sum(total_net_payments) as pagado"
        for r in _soql(cache, f"paises_{periodo}", cfg["id"], {"$select": sel, "$group": "ms,fund,year"}):
            paises.append({"periodo": periodo, "ms": r.get("ms"), "fondo": r.get("fund"), "anio": int(r["year"]),
                           "planificado_eur": float(r.get("planificado") or 0), "pagado_eur": float(r.get("pagado") or 0)})
        sel = (f"cci,title,fund,year,sum({cfg['plan']}) as planificado,sum(total_net_payments) as pagado")
        for r in _soql(cache, f"es_{periodo}", cfg["id"], {"$select": sel, "$where": "ms='ES'",
                                                            "$group": "cci,title,fund,year"}):
            programas.append({"periodo": periodo, "cci": r.get("cci"), "programa": (r.get("title") or "").strip(),
                              "fondo": r.get("fund"), "anio": int(r["year"]),
                              "planificado_eur": float(r.get("planificado") or 0),
                              "pagado_eur": float(r.get("pagado") or 0)})
    return paises, programas


# --- fuente dlt ------------------------------------------------------------------------------------
@dlt.source(name="fondosue")
def fondosue(cache_dir: str | None = None, desde_igae: int = 2021):
    cache = Cache(cache_dir or CACHE_POR_DEFECTO)
    memo = {}

    def una_vez(clave, funcion):
        if clave not in memo:
            memo[clave] = funcion()
        return memo[clave]

    @dlt.resource(name="fondosue_ue_gasto", write_disposition="replace")
    def fondosue_ue_gasto():
        yield una_vez("ue", lambda: ue_presupuesto(cache))[0]

    @dlt.resource(name="fondosue_ue_ingresos", write_disposition="replace")
    def fondosue_ue_ingresos():
        yield una_vez("ue", lambda: ue_presupuesto(cache))[1]

    @dlt.resource(name="fondosue_rrf", write_disposition="replace")
    def fondosue_rrf():
        yield eurostat_rrf(cache)

    @dlt.resource(name="fondosue_mrr_secciones", write_disposition="replace")
    def fondosue_mrr_secciones():
        yield una_vez("igae", lambda: igae_mrr(cache, desde_igae))[0]

    @dlt.resource(name="fondosue_mrr_capitulos", write_disposition="replace")
    def fondosue_mrr_capitulos():
        yield una_vez("igae", lambda: igae_mrr(cache, desde_igae))[1]

    @dlt.resource(name="fondosue_mrr_programas", write_disposition="replace")
    def fondosue_mrr_programas():
        yield una_vez("igae", lambda: igae_mrr(cache, desde_igae))[2]

    @dlt.resource(name="fondosue_cohesion_paises", write_disposition="replace")
    def fondosue_cohesion_paises():
        yield una_vez("coh", lambda: cohesion(cache))[0]

    @dlt.resource(name="fondosue_cohesion_programas_es", write_disposition="replace")
    def fondosue_cohesion_programas_es():
        yield una_vez("coh", lambda: cohesion(cache))[1]

    return (fondosue_ue_gasto, fondosue_ue_ingresos, fondosue_rrf, fondosue_mrr_secciones,
            fondosue_mrr_capitulos, fondosue_mrr_programas, fondosue_cohesion_paises,
            fondosue_cohesion_programas_es)
