"""Fuente dlt de internet, banda ancha y brecha digital.

1) Cobertura de banda ancha por municipio, provincia, comunidad y España (Secretaría de Estado
   de Telecomunicaciones e Infraestructuras Digitales, «Informe de cobertura de banda ancha»).
   Dos libros Excel catalogados en datos.gob.es (dataset
   e05251701-base-de-datos-historica-desde-2013-a2020-de-cobertura-banda-ancha-fija-y-movil):
     .../Cobertura_BA_España_2013-2020_ESP_MUN_PROV_CCAA_Nacional_datosgob.xlsx  (dic 2013 - jun 2020)
     .../Cobertura_BA_España_2021-2024_MUN_PROV_CCAA_Nacional_datosgob.xlsx      (jun 2021 - jun 2024)
   bajo https://avance.digital.gob.es/banda-ancha/cobertura/Documents/.
   TRAMPAS:
   - Desde la migración de la web del ministerio a digital.gob.es (2025) esas URL redirigen a una
     portada y los libros no están enlazados en la web nueva (solo los PDF del informe). Se intenta
     la URL oficial y, si no devuelve un .xlsx, se baja la copia del mismo fichero oficial que
     guarda el Internet Archive (web.archive.org, instantáneas de 2024-12 y 2025-06).
   - El dato de 2025 (informe de marzo de 2026) solo está en PDF: no se carga.
   - Valores en proporción 0-1. Hasta 2020 la unidad de cálculo es la entidad singular de población;
     desde junio de 2021 la parcela catastral (% de viviendas catastradas): la serie tiene un salto
     de método en 2021. 30 y 100 Mbps se miden «en condiciones de máxima demanda» desde 2022.
   - 2013-2015 son datos de diciembre; desde 2016, de junio (en 2016 solo FTTH, LTE y velocidades).
     El libro antiguo trae también «dic. 2019» para las velocidades: se descarta (se usa junio).
   - Libro 2021-2024: se leen las hojas «%viviendas» (las «%hogar» solo tienen 2023-2024).
   - Las hojas de provincia y comunidad no traen códigos: se traducen por nombre (provincia con el
     prefijo de CMUN de la hoja de municipios; comunidad con un diccionario).

2) Uso de internet y competencias digitales de las personas (Eurostat, encuesta TIC en hogares,
   la armonizada de la que forma parte la TIC-H del INE), países de la UE y grupos de población:
   isoc_ci_ifp_iu (uso en los últimos 12 meses, nunca), isoc_ci_ifp_fu (uso diario),
   isoc_ec_ibuy (compras por internet hasta 2019) e isoc_ec_ib20 (desde 2020),
   isoc_sk_dskl_i21 (competencias digitales básicas, 2021, 2023, 2025),
   isoc_ciegi_ac (relación con la administración por internet: I_IUGOV12 hasta 2021, I_IUGOV1 desde 2022),
   isoc_ci_in_h (hogares con acceso a internet).
   TRAMPA: IND_TOTAL = personas de 16 a 74 años; los mayores de 75 son el grupo Y75_MAX hasta 2024
   y Y75_89 (75 a 89 años) en 2025; los cuartiles de renta (HHI_Q*) solo llegan a 2020 en España.

3) Lo mismo por región NUTS 2 (comunidades autónomas): isoc_r_iuse_i, isoc_r_blt12_i,
   isoc_r_gov_i, isoc_r_iacc_h. No traen la media de la UE.

4) Empresas de 10 o más empleados (Eurostat, encuesta TIC en empresas), por tamaño:
   isoc_eb_ai (E_AI_TANY, alguna tecnología de inteligencia artificial),
   isoc_cicce_use (E_CC, nube de pago), isoc_ec_eseln2 (E_AESELL, ventas por comercio electrónico).

5) Década Digital / DESI (Comisión Europea, https://digital-decade-desi.digital-strategy.ec.europa.eu,
   API /api/v1/indicators/<código>/facts/ en CSV): cobertura FTTP, redes de muy alta capacidad (VHCN)
   y 5G, total de hogares y hogares de zonas rurales.
   TRAMPA: «period» es la edición (desi_2025) y «reference_period» el año del dato.

6) Suscripciones de banda ancha por 100 habitantes (OCDE, Broadband database,
   DSD_BB_DATABASE@DF_BB_TEL_DATABASE en https://sdmx.oecd.org): fija por tecnología y móvil.

7) Mercado de telecomunicaciones (CNMC, CNMCData, catálogo CKAN https://catalogodatos.cnmc.es):
   - ds_24495_1 «Telecomunicaciones Mensual»: líneas por operador y portabilidades;
   - ds_24375_1 «Telecomunicaciones Geográfico»: líneas de banda ancha fija por provincia y tecnología;
   - ds_24233_1 «Telecomunicaciones Anual Datos Generales»: ingresos por servicio e inversión.
   TRAMPA: CSV con «;» y coma decimal; el operador fusionado aparece como MASORANGE (abr 2024 - ago 2026)
   y como «Orange España» desde sep 2026; las líneas M2M van con operador N/A.

Recursos (replace):
  digital_cobertura_municipios   municipio x periodo x tecnología (proporción 0-1)
  digital_cobertura_territorios  provincia/comunidad/España x periodo x tecnología
  digital_eurostat_personas      país x grupo x indicador x año (%)
  digital_eurostat_regiones      región NUTS 2 x indicador x año (%)
  digital_eurostat_empresas      país x tamaño x indicador x año (% de empresas)
  digital_desi                   país x indicador x desglose x año
  digital_ocde_suscripciones     país x red x tecnología x unidad x año
  digital_cnmc_mensual           mes x servicio x operador (líneas y portabilidades)
  digital_cnmc_provincias        año x provincia x tecnología (líneas de banda ancha fija)
  digital_cnmc_anual             año x concepto x tipo de ingreso (millones de euros)
"""

import csv
import io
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

REPO = Path(__file__).resolve().parent.parent
CACHE = REPO / "data" / "digital_cache"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
DESI = "https://digital-decade-desi.digital-strategy.ec.europa.eu/api/v1/indicators/{}/facts/"
OCDE = "https://sdmx.oecd.org/public/rest/data/OECD.STI.DEP,DSD_BB_DATABASE@DF_BB_TEL_DATABASE,/{}?startPeriod=2005&format=csvfile"
CKAN = "https://catalogodatos.cnmc.es/api/3/action/package_show?id={}"

COBERTURA = {
    "2013_2020": (
        "https://avance.digital.gob.es/banda-ancha/cobertura/Documents/"
        "Cobertura_BA_Espa%C3%B1a_2013-2020_ESP_MUN_PROV_CCAA_Nacional_datosgob.xlsx",
        "20241220135832",
    ),
    "2021_2024": (
        "https://avance.digital.gob.es/banda-ancha/cobertura/Documents/"
        "Cobertura_BA_Espa%C3%B1a_2021-2024_MUN_PROV_CCAA_Nacional_datosgob.xlsx",
        "20250612214754",
    ),
}

UE27 = ["AT", "BE", "BG", "CY", "CZ", "DE", "DK", "EE", "EL", "ES", "FI", "FR", "HR", "HU", "IE", "IT",
        "LT", "LU", "LV", "MT", "NL", "PL", "PT", "RO", "SE", "SI", "SK", "EU27_2020"]
GRUPOS = ["IND_TOTAL", "Y16_24", "Y25_54", "Y55_74", "Y65_74", "Y75_MAX", "HHI_Q1", "HHI_Q2", "HHI_Q3",
          "HHI_Q4", "I0_2", "I3_4", "I5_8", "IND_DEG1", "IND_DEG2", "IND_DEG3", "M_Y16_74", "F_Y16_74", "Y75_89"]
NUTS2_ES = ["ES", "ES11", "ES12", "ES13", "ES21", "ES22", "ES23", "ES24", "ES30", "ES41", "ES42", "ES43",
            "ES51", "ES52", "ES53", "ES61", "ES62", "ES63", "ES64", "ES70"]
OCDE_PAISES = ["AUT", "BEL", "CZE", "DEU", "DNK", "ESP", "EST", "FIN", "FRA", "GRC", "HUN", "IRL", "ITA",
               "LTU", "LUX", "LVA", "NLD", "POL", "PRT", "SVK", "SVN", "SWE", "USA", "JPN", "KOR", "GBR", "OECD"]

_sesion = requests.Session()


def _get(url: str, intentos: int = 4, timeout: int = 300) -> requests.Response:
    for i in range(intentos):
        try:
            r = _sesion.get(url, headers=CABECERAS, timeout=timeout)
            if r.status_code in (429, 500, 502, 503, 504):
                raise requests.HTTPError(f"{r.status_code} {url}")
            r.raise_for_status()
            return r
        except (requests.ConnectionError, requests.Timeout, requests.HTTPError) as e:
            if i == intentos - 1:
                raise
            log.warning("Reintento %s de %s: %s", i + 1, url, e)
            time.sleep(5 * (i + 1))
    raise RuntimeError(url)


def _cache(nombre: str, url: str, dias: int = 20) -> bytes:
    ruta = CACHE / nombre
    if ruta.exists() and time.time() - ruta.stat().st_mtime < dias * 86400:
        return ruta.read_bytes()
    datos = _get(url).content
    ruta.parent.mkdir(parents=True, exist_ok=True)
    ruta.write_bytes(datos)
    return datos


def _norm(texto) -> str:
    t = unicodedata.normalize("NFKD", str(texto or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z]", "", t)


# ---------------------------------------------------------------------------
# 1) Cobertura
def _libro_cobertura(clave: str) -> openpyxl.Workbook:
    ruta = CACHE / "cobertura" / f"cob_{clave}.xlsx"
    if not ruta.exists():
        url, instantanea = COBERTURA[clave]
        datos = b""
        try:
            datos = _get(url, intentos=1, timeout=120).content
        except Exception as e:  # noqa: BLE001 - la web oficial ya no sirve el fichero
            log.warning("URL oficial sin fichero (%s); se usa la copia del Internet Archive", e)
        if not datos.startswith(b"PK"):
            datos = _get(f"http://web.archive.org/web/{instantanea}id_/{url}").content
        if not datos.startswith(b"PK"):
            raise RuntimeError(f"No se pudo bajar el libro de cobertura {clave}")
        ruta.parent.mkdir(parents=True, exist_ok=True)
        ruta.write_bytes(datos)
    return openpyxl.load_workbook(ruta, read_only=True, data_only=True)


_MES = {"dic": 12, "junio": 6, "jun": 6}


def _columna_cobertura(cabecera):
    """'FTTH (junio 2020)' -> ('ftth', 2020, 6, 'FTTH (junio 2020)'); None si no interesa."""
    if cabecera is None:
        return None
    t = re.sub(r"\s+", " ", str(cabecera)).strip()
    m = re.search(r"\((dic|junio|jun)\.? (\d{4})\)", t)
    if not m:
        return None
    if m.group(0).startswith("(dic.") or "dic. 2019" in t:
        return None  # dato intermedio de diciembre de 2019: se usa junio
    n = t.lower()
    if n.startswith("ftth"):
        tec = "ftth"
    elif n.startswith("hfc"):
        tec = "hfc"
    elif n.startswith("cob. 30mbps") and "criterio" not in n:
        tec = "mbps30"
    elif n.startswith("cob. 100mbps"):
        tec = "mbps100"
    elif n.startswith("cob. 1gbps"):
        tec = "gbps1"
    elif n.startswith("lte") or n.startswith("4g"):
        tec = "movil_4g"
    elif n.startswith("5g ") or n.startswith("5g("):
        tec = "movil_5g"
    else:
        return None
    return tec, int(m.group(2)), _MES[m.group(1)], t


def _filas_hoja(ws):
    filas = ws.iter_rows(values_only=True)
    cab = next(filas)
    return cab, filas


_CCAA = {
    "andalucia": "01", "aragon": "02", "asturias": "03", "principadodeasturias": "03", "asturiasprincipadode": "03",
    "baleares": "04", "illesbalears": "04", "balearsilles": "04", "islasbaleares": "04", "canarias": "05",
    "cantabria": "06", "castillayleon": "07", "castillalamancha": "08", "cataluna": "09", "catalunya": "09",
    "comunidadvalenciana": "10", "comunitatvalenciana": "10", "extremadura": "11", "galicia": "12",
    "madrid": "13", "comunidaddemadrid": "13", "madridcomunidadde": "13", "murcia": "14", "regiondemurcia": "14",
    "murciaregionde": "14", "navarra": "15", "comunidadforaldenavarra": "15", "navarracomunidadforalde": "15",
    "paisvasco": "16", "rioja": "17", "larioja": "17", "riojala": "17", "ceuta": "18", "melilla": "19",
}


def _codigo_ccaa(nombre) -> str | None:
    n = _norm(nombre)
    if n in _CCAA:
        return _CCAA[n]
    for k, v in _CCAA.items():
        if n.startswith(k) or k.startswith(n):
            return v
    return None


@dlt.resource(name="digital_cobertura_municipios", write_disposition="replace")
def cobertura_municipios():
    for clave, hoja in (("2013_2020", "Municipio"), ("2021_2024", "Municipio_%viviendas")):
        wb = _libro_cobertura(clave)
        cab, filas = _filas_hoja(wb[hoja])
        i_cmun = next(i for i, c in enumerate(cab) if _norm(c) == "cmun")
        i_mun = next(i for i, c in enumerate(cab) if _norm(c) == "municipio")
        i_hab = next(i for i, c in enumerate(cab) if _norm(c) == "habitantes")
        cols = [(i, _columna_cobertura(c)) for i, c in enumerate(cab)]
        cols = [(i, c) for i, c in cols if c]
        for f in filas:
            if not f or f[i_cmun] is None:
                continue
            cod = str(f[i_cmun]).strip().zfill(5)
            if not cod.isdigit():
                continue
            for i, (tec, anio, mes, etiqueta) in cols:
                v = f[i]
                if v is None or not isinstance(v, (int, float)):
                    continue
                yield {"cod_mun": cod, "municipio": f[i_mun], "habitantes_fichero": f[i_hab], "tecnologia": tec,
                       "anio": anio, "mes": mes, "columna": etiqueta, "cobertura": float(v), "libro": clave}


@dlt.resource(name="digital_cobertura_territorios", write_disposition="replace")
def cobertura_territorios():
    for clave, hojas in (("2013_2020", ("Provincia", "CCAA", "Nacional")),
                         ("2021_2024", ("Provincia_%viviendas", "CCAA_%viviendas", "Nacional_%viviendas"))):
        wb = _libro_cobertura(clave)
        # nombre de provincia -> código, a partir de la hoja de municipios
        cab, filas = _filas_hoja(wb["Municipio" if clave == "2013_2020" else "Municipio_%viviendas"])
        i_prov = next(i for i, c in enumerate(cab) if _norm(c) == "provincia")
        i_cmun = next(i for i, c in enumerate(cab) if _norm(c) == "cmun")
        provincias = {}
        for f in filas:
            if f and f[i_cmun] and f[i_prov]:
                provincias[_norm(f[i_prov])] = str(f[i_cmun]).zfill(5)[:2]
        for hoja in hojas:
            cab, filas = _filas_hoja(wb[hoja])
            cols = [(i, _columna_cobertura(c)) for i, c in enumerate(cab)]
            cols = [(i, c) for i, c in cols if c]
            nivel = "provincia" if hoja.startswith("Provincia") else ("ccaa" if hoja.startswith("CCAA") else "pais")
            i_nom = 1 if nivel == "provincia" else 0
            for f in filas:
                if not f or f[i_nom] is None or not any(isinstance(f[i], (int, float)) for i, _ in cols):
                    continue
                nombre = str(f[i_nom]).strip()
                if nivel == "provincia":
                    cod = provincias.get(_norm(nombre))
                elif nivel == "ccaa":
                    cod = _codigo_ccaa(nombre)
                else:
                    cod = "00"
                if cod is None:
                    if _norm(nombre) not in ("total", "totalespana", "espana"):
                        log.warning("Territorio sin código en %s: %s", hoja, nombre)
                    continue
                for i, (tec, anio, mes, etiqueta) in cols:
                    v = f[i]
                    if v is None or not isinstance(v, (int, float)):
                        continue
                    yield {"nivel": nivel, "cod": cod, "nombre_fichero": nombre, "tecnologia": tec, "anio": anio,
                           "mes": mes, "columna": etiqueta, "cobertura": float(v), "libro": clave}


# ---------------------------------------------------------------------------
# 2-4) Eurostat
def _eurostat(consulta: str) -> dict:
    import hashlib
    import json
    # nombre corto: las rutas largas fallan en Windows
    nombre = f"eurostat/{consulta.split('?')[0]}_{hashlib.md5(consulta.encode()).hexdigest()[:10]}.json"
    return json.loads(_cache(nombre, EUROSTAT + consulta + "&format=JSON&lang=EN", dias=7))


_PERSONAS = [
    # (dataset, indic_is, indicador, unidad)
    ("isoc_ci_ifp_iu", "I_ILT12", "uso_12m", "PC_IND"),
    ("isoc_ci_ifp_iu", "I_IUX", "nunca", "PC_IND"),
    ("isoc_ci_ifp_fu", "I_IDAY", "uso_diario", "PC_IND"),
    ("isoc_ec_ibuy", "I_BLT12", "compras_12m", "PC_IND"),
    ("isoc_ec_ib20", "I_BLT12", "compras_12m", "PC_IND"),
    ("isoc_sk_dskl_i21", "I_DSK2_BAB", "competencias_basicas", "PC_IND"),
    ("isoc_ciegi_ac", "I_IUGOV12", "administracion", "PC_IND"),
    ("isoc_ciegi_ac", "I_IUGOV1", "administracion", "PC_IND"),
]


@dlt.resource(name="digital_eurostat_personas", write_disposition="replace")
def eurostat_personas():
    geos = "".join(f"&geo={g}" for g in UE27)
    grupos = "".join(f"&ind_type={g}" for g in GRUPOS)
    for ds, indic, indicador, unidad in _PERSONAS:
        datos = _eurostat(f"{ds}?indic_is={indic}&unit={unidad}{geos}{grupos}")
        for c, v in parse_json_stat_series(datos):
            yield {"dataset": ds, "indic_is": indic, "indicador": indicador, "grupo": c.get("ind_type"),
                   "geo": c.get("geo"), "anio": int(c.get("time")), "valor": float(v) if v is not None else None}
    # hogares con acceso a internet (base: hogares)
    hh = {"TOTAL": "IND_TOTAL", "HH_DEG1": "IND_DEG1", "HH_DEG2": "IND_DEG2", "HH_DEG3": "IND_DEG3",
          "HHI_Q1": "HHI_Q1", "HHI_Q2": "HHI_Q2", "HHI_Q3": "HHI_Q3", "HHI_Q4": "HHI_Q4"}
    datos = _eurostat("isoc_ci_in_h?unit=PC_HH" + geos + "".join(f"&hhtyp={h}" for h in hh))
    for c, v in parse_json_stat_series(datos):
        yield {"dataset": "isoc_ci_in_h", "indic_is": "H_IACC", "indicador": "hogares_internet",
               "grupo": hh[c.get("hhtyp")], "geo": c.get("geo"), "anio": int(c.get("time")),
               "valor": float(v) if v is not None else None}


_REGIONES = [
    ("isoc_r_iuse_i", "I_IDAY", "uso_diario"),
    ("isoc_r_iuse_i", "I_ILT12", "uso_12m"),
    ("isoc_r_iuse_i", "I_IUX", "nunca"),
    ("isoc_r_blt12_i", "I_BLT12", "compras_12m"),
    ("isoc_r_gov_i", "I_IUGOV12", "administracion"),
    ("isoc_r_gov_i", "I_IUGOV1", "administracion"),
]


@dlt.resource(name="digital_eurostat_regiones", write_disposition="replace")
def eurostat_regiones():
    geos = "".join(f"&geo={g}" for g in NUTS2_ES)
    for ds, indic, indicador in _REGIONES:
        for c, v in parse_json_stat_series(_eurostat(f"{ds}?indic_is={indic}&unit=PC_IND{geos}")):
            yield {"dataset": ds, "indic_is": indic, "indicador": indicador, "geo": c.get("geo"),
                   "anio": int(c.get("time")), "valor": float(v) if v is not None else None}
    for c, v in parse_json_stat_series(_eurostat(f"isoc_r_iacc_h?unit=PC_HH{geos}")):
        yield {"dataset": "isoc_r_iacc_h", "indic_is": "H_IACC", "indicador": "hogares_internet", "geo": c.get("geo"),
               "anio": int(c.get("time")), "valor": float(v) if v is not None else None}


_EMPRESAS = [
    ("isoc_eb_ai", "E_AI_TANY", "inteligencia_artificial"),
    ("isoc_cicce_use", "E_CC", "nube"),
    ("isoc_ec_eseln2", "E_AESELL", "venta_online"),
]


@dlt.resource(name="digital_eurostat_empresas", write_disposition="replace")
def eurostat_empresas():
    geos = "".join(f"&geo={g}" for g in UE27)
    for ds, indic, indicador in _EMPRESAS:
        consulta = f"{ds}?indic_is={indic}&unit=PC_ENT&nace_r2=C10-S951_X_K{geos}"
        for c, v in parse_json_stat_series(_eurostat(consulta)):
            yield {"dataset": ds, "indic_is": indic, "indicador": indicador, "tamano": c.get("size_emp"),
                   "geo": c.get("geo"), "anio": int(c.get("time")), "valor": float(v) if v is not None else None}


# ---------------------------------------------------------------------------
# 5) DESI
_DESI = ["desi_fttp", "desi_vhcn", "desi_5gcov"]


@dlt.resource(name="digital_desi", write_disposition="replace")
def desi():
    for ind in _DESI:
        texto = _cache(f"desi/{ind}.csv", DESI.format(ind), dias=7).decode("utf-8-sig")
        for f in csv.DictReader(io.StringIO(texto)):
            if not f.get("reference_period", "").isdigit() or f.get("value") in ("", None):
                continue
            yield {"indicador": ind, "edicion": f["period"], "geo": f["country"], "desglose": f["breakdown"],
                   "unidad": f["unit"], "anio": int(f["reference_period"]), "valor": float(f["value"])}


# ---------------------------------------------------------------------------
# 6) OCDE
@dlt.resource(name="digital_ocde_suscripciones", write_disposition="replace")
def ocde_suscripciones():
    clave = "+".join(OCDE_PAISES) + ".A..SUB...100HB+PT_SB_FBB"
    texto = _cache("ocde/bb_suscripciones.csv", OCDE.format(clave), dias=7).decode("utf-8-sig")
    for f in csv.DictReader(io.StringIO(texto)):
        if f.get("OBS_VALUE") in ("", None):
            continue
        yield {"ref_area": f["REF_AREA"], "red": f["NETWORK_TYPE"], "tecnologia": f["NETWORK_ACCESS_MODE"],
               "velocidad": f["NETWORK_SPEED"], "unidad": f["UNIT_MEASURE"], "anio": int(f["TIME_PERIOD"]),
               "valor": float(f["OBS_VALUE"])}


# ---------------------------------------------------------------------------
# 7) CNMC
def _cnmc_csv(dataset: str):
    import json
    meta = json.loads(_get(CKAN.format(dataset)).content)
    url = next(r["url"] for r in meta["result"]["resources"] if r["name"].endswith(".csv"))
    texto = _cache(f"cnmc/{dataset}.csv", url, dias=20).decode("utf-8-sig")
    return csv.DictReader(io.StringIO(texto), delimiter=";")


def _num(v):
    if v in (None, "", "N/A"):
        return None
    return float(str(v).replace(".", "").replace(",", ".")) if "," in str(v) else float(v)


@dlt.resource(name="digital_cnmc_mensual", write_disposition="replace")
def cnmc_mensual():
    for f in _cnmc_csv("ds_24495_1"):
        if "mayorista" in f["Servicio"].lower():
            continue
        yield {"mes": f["Mes"], "servicio": f["Servicio"], "concepto": f["Concepto"], "operador": f["Operador"],
               "segmento": f["Segmento"], "tecnologia": f["Tecnología de Acceso"], "contrato": f["Contrato"],
               "terminal": f["Terminal de Telefonía Móvil"], "linea_ba_movil": f["Línea BA Móvil"],
               "tipo_portabilidad": f["Tipo de Portabilidad"], "lineas": _num(f["Líneas (Núm)"]),
               "portabilidades": _num(f["Portabilidades (Núm)"])}


@dlt.resource(name="digital_cnmc_provincias", write_disposition="replace")
def cnmc_provincias():
    for f in _cnmc_csv("ds_24375_1"):
        if f["Servicio"] not in ("Banda ancha fija", "Telefonía móvil", "Telefonía fija"):
            continue
        yield {"anio": int(f["Año"]), "provincia": f["Provincia"], "ccaa": f["CCAA"], "servicio": f["Servicio"],
               "operador": f["Operador"], "tecnologia": f["Tecnología de Acceso BAF"],
               "lineas": _num(f["Lineas o Accesos (Núm)"])}


@dlt.resource(name="digital_cnmc_anual", write_disposition="replace")
def cnmc_anual():
    for f in _cnmc_csv("ds_24233_1"):
        if f["Concepto"] not in ("Ingresos", "Inversiones en infraestr. de telec. y serv. audiov."):
            continue
        valor = _num(f["Ingresos (Millones €)"]) if f["Concepto"] == "Ingresos" else _num(f["Inversiones por Operador (Millones €)"])
        if valor is None:
            continue
        yield {"anio": int(f["Año"]), "concepto": f["Concepto"], "operador": f["Operador"],
               "tipo_ingreso": f["Tipo de Ingreso"], "millones_eur": valor}


@dlt.source(name="digital")
def digital():
    return [cobertura_municipios, cobertura_territorios, eurostat_personas, eurostat_regiones, eurostat_empresas,
            desi, ocde_suscripciones, cnmc_mensual, cnmc_provincias, cnmc_anual]
