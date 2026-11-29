"""Fuente dlt de catástrofes naturales: daños asegurados, pérdidas, fallecidos y terremotos.

1) Daños asegurados por riesgos extraordinarios (Consorcio de Compensación de Seguros,
   difundido por el INE en los indicadores de la Agenda 2030, subindicador 1.5.2.1 / 11.5.2.1,
   serie ODS225, fuente «MECM»): millones de euros corrientes al año desde 2012.
     https://www.ine.es/consul/excelCesta.do?tipofichero=3&serie=ODS225
     ficha: https://www.ine.es/dyngs/ODS/es/indicador.htm?id=5094
   Trampas: CSV con «;» y coma decimal con punto de miles («4.904,04»); el INE solo
   difunde el total anual (sin causa ni provincia).
   Por qué no se lee la estadística del propio Consorcio (serie 1971-, por causa y
   provincia): el robots.txt de www.consorseguros.es prohíbe a los robots «/*» y
   «/documents/*», que es donde están los PDF y Excel de la «Estadística de Riesgos
   Extraordinarios». Se respeta y se usa la vía del INE.

2) Pérdidas económicas por fenómenos meteorológicos y climáticos (Eurostat cli_iad_loss,
   datos de CATDAT/RiskLayer a través de la Agencia Europea de Medio Ambiente), 1980-,
   por país y tipo de fenómeno (meteorológico, hidrológico, climatológico), en millones
   de euros y euros por habitante a precios constantes (2022 según los metadatos).
     https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/cli_iad_loss
   Trampas: Grecia viene como EL; además del valor anual trae la media de 30 años
   (statinfo AVG_30Y), que aquí se descarta.

3) Defunciones por exposición a fuerzas de la naturaleza (CIE-10 X30-X39: calor, frío,
   rayo, terremoto, volcán, alud y desprendimiento, tormenta, inundación...) por país y
   año, base de datos de mortalidad de la OMS (WHO Mortality Database, datos que envía
   cada instituto de estadística; los de España son los de la estadística de defunciones
   según la causa de muerte del INE, cuyo detalle por códigos CIE no se publica en
   INEbase).
     https://www.who.int/data/data-collection-tools/who-mortality-database
     ficheros morticd10_part1..6.zip (CSV): Country, Year, List, Cause, Sex, Deaths1 (todas
     las edades).
   Trampas: no hay fila de ambos sexos (se suman 1, 2 y 9); cada país usa una lista
   (104 = CIE a 4 caracteres, 103 = a 3, 10M = mixta): se toman las filas cuyo código
   empieza por X3 y se agrupa a 3 caracteres; un año sin ninguna muerte por estas causas
   no aparece (no es un hueco: es cero si el país tiene datos de ese año, lo que se
   comprueba con el recuento de defunciones totales del país, código AAA).
   Licencia CC BY-NC-SA 3.0 IGO.

4) Catálogo de terremotos del Instituto Geográfico Nacional (IGN):
     https://www.ign.es/web/ign/portal/sis-catalogo-terremotos
   El formulario de búsqueda descarga un CSV (petición POST multiparte al recurso del
   portlet). Se piden dos listados del recuadro 26-45 N, 20 O-6 E: los terremotos de
   magnitud 4 o más desde 1900 y los de intensidad VI o más desde el año 1000 (los
   históricos no tienen magnitud instrumental). Columnas separadas por «;» con espacios
   de relleno; la localización acaba en la abreviatura de la provincia («.MU», «.GR»), de
   la isla («.ILP», «.IHI») o del país («.ARG», «.MAC», «.POR», «.FRA»); las del mar no
   llevan sufijo («GOLFO DE CÁDIZ», «ALBORÁN SUR»).

Recursos (replace):
  catastrofes_ods_danos          año: daños asegurados del Consorcio, M€ corrientes
  catastrofes_eurostat_perdidas  año x país x tipo x unidad: pérdidas (Eurostat)
  catastrofes_oms_defunciones    año x país x causa CIE-10 (X30-X39): defunciones
  catastrofes_oms_totales        año x país: defunciones por todas las causas (control)
  catastrofes_ign_terremotos     un terremoto por fila
"""

import csv
import io
import logging
import re
import time
import zipfile
from datetime import date
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

CACHE = Path(__file__).resolve().parent.parent / "data" / "catastrofes_cache"
CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}
DIAS_CACHE = 6  # se vuelve a descargar si la copia tiene más días

ODS_URL = "https://www.ine.es/consul/excelCesta.do?tipofichero=3&serie=ODS225"
EUROSTAT_URL = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/cli_iad_loss?lang=EN"
OMS_PAGINA = "https://www.who.int/data/data-collection-tools/who-mortality-database"
IGN_RECURSO = (
    "https://www.ign.es/web/ign/portal/sis-catalogo-terremotos?p_p_id=IGNSISCatalogoTerremotos_WAR_"
    "IGNSISCatalogoTerremotosportlet&p_p_lifecycle=2&p_p_state=normal&p_p_mode=view&p_p_cacheability="
    "cacheLevelPage&p_p_col_id=column-1&p_p_col_count=1&_IGNSISCatalogoTerremotos_WAR_"
    "IGNSISCatalogoTerremotosportlet_jspPage=%2Fjsp%2Fterremoto.jsp"
)
IGN_P = "_IGNSISCatalogoTerremotos_WAR_IGNSISCatalogoTerremotosportlet_"

# Nombre del país en la OMS -> ISO 3166-1 alfa-2 (UE-27 y vecinos de referencia)
OMS_PAISES = {
    "Austria": "AT", "Belgium": "BE", "Bulgaria": "BG", "Croatia": "HR", "Cyprus": "CY",
    "Czech Republic": "CZ", "Czechia": "CZ", "Denmark": "DK", "Estonia": "EE", "Finland": "FI",
    "France": "FR", "Germany": "DE", "Greece": "GR", "Hungary": "HU", "Ireland": "IE", "Italy": "IT",
    "Latvia": "LV", "Lithuania": "LT", "Luxembourg": "LU", "Malta": "MT", "Netherlands": "NL",
    "Poland": "PL", "Portugal": "PT", "Romania": "RO", "Slovakia": "SK", "Slovenia": "SI",
    "Spain": "ES", "Sweden": "SE", "Norway": "NO", "Switzerland": "CH",
    "United Kingdom": "GB", "United Kingdom of Great Britain and Northern Ireland": "GB",
}

_sesion = requests.Session()


def _descargar(url: str, destino: Path, intentos: int = 4, **kw) -> Path:
    """Descarga con caché de DIAS_CACHE días y reintentos."""
    if destino.exists() and (time.time() - destino.stat().st_mtime) < DIAS_CACHE * 86400:
        return destino
    destino.parent.mkdir(parents=True, exist_ok=True)
    metodo = "POST" if ("files" in kw or "data" in kw) else "GET"
    for i in range(intentos):
        try:
            kw.setdefault("headers", CABECERAS)
            r = _sesion.request(metodo, url, timeout=300, **kw)
            r.raise_for_status()
            destino.write_bytes(r.content)
            return destino
        except requests.RequestException as e:
            log.warning("Descarga fallida (%s/%s) %s: %s", i + 1, intentos, url, e)
            if i == intentos - 1:
                raise
            time.sleep(5 * (i + 1))
    return destino


def _num_es(texto: str):
    t = (texto or "").strip().replace(".", "").replace(",", ".")
    return float(t) if t else None


# ---------------------------------------------------------------------------
# 1) INE ODS225
def _ods_danos():
    f = _descargar(ODS_URL, CACHE / "ine_ods225.csv")
    texto = f.read_bytes().decode("utf-8-sig", errors="replace")
    for fila in csv.reader(io.StringIO(texto), delimiter=";"):
        if len(fila) < 4 or not re.fullmatch(r"\d{4}", fila[2].strip()):
            continue
        yield {"anio": int(fila[2]), "danos_meur": _num_es(fila[3]), "serie": "ODS225"}


# ---------------------------------------------------------------------------
# 2) Eurostat cli_iad_loss
def _eurostat_perdidas():
    import json

    f = _descargar(EUROSTAT_URL, CACHE / "eurostat_cli_iad_loss.json")
    datos = json.loads(f.read_text(encoding="utf-8"))
    for c, valor in parse_json_stat_series(datos):
        if c.get("statinfo") != "VAL_A":
            continue
        yield {
            "anio": int(c["time"]), "geo": c["geo"], "tipo": c["stk_flow"],
            "unidad": c["unit"], "valor": valor,
        }


# ---------------------------------------------------------------------------
# 3) OMS: defunciones X30-X39
def _oms_ficheros() -> list[Path]:
    pagina = _descargar(OMS_PAGINA, CACHE / "who" / "who_pagina.html").read_text(encoding="utf-8", errors="replace")
    enlaces = sorted(set(re.findall(r'https://cdn\.who\.int[^"\']*?(?:morticd10_part\d|mort_country_codes)[^"\']*', pagina)))
    ficheros = []
    for u in enlaces:
        u = u.replace("&amp;", "&")
        nombre = re.search(r"/([^/?]+)\?", u).group(1)
        ficheros.append(_descargar(u, CACHE / "who" / nombre))
    if not any("part" in f.name for f in ficheros):
        raise RuntimeError("No se encontraron los ficheros morticd10 en la página de la OMS")
    return ficheros


def _oms_codigos(ficheros) -> dict:
    zc = next(f for f in ficheros if "country_codes" in f.name)
    z = zipfile.ZipFile(zc)
    lector = csv.DictReader(io.TextIOWrapper(z.open(z.namelist()[0]), encoding="latin-1"))
    return {r["country"]: OMS_PAISES[r["name"].strip()] for r in lector if r["name"].strip() in OMS_PAISES}


def _oms_leer():
    ficheros = _oms_ficheros()
    codigos = _oms_codigos(ficheros)
    causas, totales = {}, {}
    for f in ficheros:
        if "part" not in f.name:
            continue
        z = zipfile.ZipFile(f)
        lector = csv.DictReader(io.TextIOWrapper(z.open(z.namelist()[0]), encoding="latin-1"))
        for r in lector:
            pais = codigos.get(r["Country"])
            if not pais or r["Admin1"] or r["SubDiv"]:
                continue
            causa, lista = r["Cause"].strip(), r["List"].strip()
            muertes = int(r["Deaths1"] or 0)
            clave_t = (int(r["Year"]), pais)
            if causa == "AAA":
                totales[clave_t] = totales.get(clave_t, 0) + muertes
            elif causa.startswith("X3") and lista in ("103", "104", "10M"):
                k = (int(r["Year"]), pais, causa[:3])
                causas[k] = causas.get(k, 0) + muertes
    return causas, totales


_OMS_CACHE: dict = {}


def _oms():
    if not _OMS_CACHE:
        _OMS_CACHE["datos"] = _oms_leer()
    return _OMS_CACHE["datos"]


# ---------------------------------------------------------------------------
# 4) IGN: catálogo de terremotos
def _ign_csv(nombre: str, inicio: str, magnitud: bool):
    campos = {
        "fases": "no", "selIntensidad": "N" if magnitud else "Y", "selMagnitud": "Y" if magnitud else "N",
        "selProf": "N", "latMin": "26", "latMax": "45", "longMin": "-20", "longMax": "6",
        "startDate": inicio, "endDate": date.today().strftime("%d/%m/%Y"),
        "intMin": "0" if magnitud else "6", "intMax": "12",
        "magMin": "4" if magnitud else "", "magMax": "10" if magnitud else "",
        "cond": "", "profMin": "", "profMax": "", "tipoDescarga": "csv",
    }
    # Trampa: el portlet (Liferay 6.2) responde 400 al multipart que genera requests
    # (frontera hexadecimal); con una frontera al estilo de curl («----...») funciona.
    frontera = "------------------------spainfactsCatalogoIGN"
    cuerpo = "".join(
        f'--{frontera}\r\nContent-Disposition: form-data; name="{IGN_P + k}"\r\n\r\n{v}\r\n'
        for k, v in campos.items()
    ) + f"--{frontera}--\r\n"
    f = _descargar(
        IGN_RECURSO, CACHE / f"ign_{nombre}.csv", data=cuerpo.encode("utf-8"),
        headers={**CABECERAS, "Accept": "*/*", "Content-Type": f"multipart/form-data; boundary={frontera}"},
    )
    crudo = f.read_bytes()
    try:
        texto = crudo.decode("utf-8")
    except UnicodeDecodeError:
        texto = crudo.decode("latin-1")
    lineas = texto.splitlines()
    if not lineas or "Evento" not in lineas[0]:
        raise RuntimeError(f"El IGN no devolvió el CSV esperado ({nombre})")
    for linea in lineas[1:]:
        p = [x.strip() for x in linea.split(";")]
        if len(p) < 10 or not p[0]:
            continue
        yield p


def _float(x):
    try:
        return float(x) if x not in ("", None) else None
    except ValueError:
        return None


def _ign_terremotos():
    vistos = set()
    for nombre, inicio, magnitud in (("magnitud4_desde1900", "01/01/1900", True),
                                    ("intensidad6_desde1000", "01/01/1000", False)):
        for p in _ign_csv(nombre, inicio, magnitud):
            evento = p[0]
            if evento in vistos:
                continue
            vistos.add(evento)
            d, m, a = p[1].split("/")
            yield {
                "evento": evento,
                "fecha": f"{int(a):04d}-{int(m):02d}-{int(d):02d}",
                "hora": p[2],
                "latitud": _float(p[3]), "longitud": _float(p[4]),
                "profundidad_km": _float(p[5]),
                "intensidad": p[6] or None,
                "magnitud": _float(p[7]),
                "tipo_magnitud": p[8] or None,
                "localizacion": ";".join(p[9:]).strip(),
            }


@dlt.source(name="catastrofes")
def catastrofes():
    @dlt.resource(name="catastrofes_ods_danos", write_disposition="replace")
    def ods_danos():
        yield from _ods_danos()

    @dlt.resource(name="catastrofes_eurostat_perdidas", write_disposition="replace")
    def eurostat_perdidas():
        yield from _eurostat_perdidas()

    @dlt.resource(name="catastrofes_oms_defunciones", write_disposition="replace")
    def oms_defunciones():
        causas, _ = _oms()
        for (anio, pais, causa), muertes in sorted(causas.items()):
            yield {"anio": anio, "cod_pais": pais, "causa_cie": causa, "defunciones": muertes}

    @dlt.resource(name="catastrofes_oms_totales", write_disposition="replace")
    def oms_totales():
        _, totales = _oms()
        for (anio, pais), muertes in sorted(totales.items()):
            yield {"anio": anio, "cod_pais": pais, "defunciones_todas_causas": muertes}

    @dlt.resource(name="catastrofes_ign_terremotos", write_disposition="replace")
    def ign_terremotos():
        yield from _ign_terremotos()

    return ods_danos, eurostat_perdidas, oms_defunciones, oms_totales, ign_terremotos
