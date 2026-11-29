"""Fuente dlt del sector exterior: socios comerciales, productos, servicios, balanza de
pagos, inversión extranjera directa, empresas exportadoras y remesas.

1) Comercio de bienes por socio y producto: Eurostat Comext, conjunto DS-045409
   «EU trade since 1988 by HS2-4-6 and CN8», datos anuales (freq=A), valor en euros
   (indicators=VALUE_IN_EUROS). API JSON-stat:
     https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409?format=JSON&freq=A&reporter=ES&...
   Trampas:
   - flow 1 = importación, 2 = exportación.
   - partner: códigos ISO2 de Eurostat (GB, no UK; EL no se usa aquí, Grecia es GR) y
     agregados INT_EU / EXT_EU / INT_EA / EXT_EA (se descartan: la UE se recalcula con
     la composición fija UE-27 de 2020). Hay códigos de «país no especificado» (QU, QV,
     QW, QX, QY, QZ...), aguas internacionales (QP) y avituallamiento (QQ, QR, QS).
   - product: mezcla en la misma dimensión códigos de 2, 4, 6 y 8 cifras y «TOTAL».
     No hay filtro por nivel: se pide la lista de códigos explícita (por tandas para
     no pasarse del largo de URL). La lista sale de una consulta sin filtro de producto.
   - El año en curso aparece como dato anual aunque esté incompleto: se descarta todo
     año >= año actual.
   - Es el comercio según el «concepto comunitario» de Eurostat; las cifras de la
     Secretaría de Estado de Comercio (DataComex, concepto nacional) difieren algo.
   - Las etiquetas de producto solo existen en inglés, francés o alemán (lang=ES da
     error 400): se guardan en inglés y los capítulos se traducen con el seed
     exterior_capitulos_sa.
   - La conexión TLS a veces se corta (ConnectionResetError): reintentos.
   Recursos: exterior_comext_socios, exterior_comext_capitulos, exterior_comext_energia,
   exterior_comext_hs6_origen, exterior_comext_conc_socios, exterior_comext_conc_productos.

2) Eurostat (API de diseminación JSON-stat 2.0,
   https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/<tabla>):
   - bop_gdp6_q (freq=A): saldos de la balanza de pagos en % del PIB (cuenta corriente
     CA, capital KA, ambas CKA, bienes G, servicios S, rentas IN1 e IN2), partner
     WRL_REST, stk_flow BAL, s_adj NSA. Desde 1991 para España.
   - tipsii10: posición de inversión internacional neta en % del PIB (FA, N_LE,
     WRL_REST). Desde 1995.
   - bop_its6_det: comercio internacional de servicios por tipo (S total, SC
     transporte, SD viajes = turismo, SI telecomunicaciones e informática, SJ otros
     servicios empresariales, SF seguros, SG financieros, SH propiedad intelectual,
     SK personales y culturales...), ingresos (CRE) y pagos (DEB), millones de euros.
     Desde 2010 (BPM6). Ojo: no tiene dimensión «unit», sino «currency».
   - bop_rem6: remesas. D752 «personal transfers» (transferencias personales entre
     hogares) recibidas (CRE) y enviadas (DEB), WRL_REST, por país declarante. Trampa:
     España no publica R1 («personal remittances»); por país contraparte solo da D752W
     de dos o tres países (Marruecos, Rumanía), así que no se carga el reparto por país.
   - ext_tec01: comercio por características de las empresas: número de empresas
     exportadoras (NR_ENT) y valor (THS_EUR), NACE TOTAL, partner WORLD. Desde 2012.
   Grecia viene como EL y el Reino Unido como UK (se traducen con paises_iso.eurostat).

3) Banco Mundial (API v2): BX.KLT.DINV.WD.GD.ZS, entrada neta de inversión extranjera
   directa en % del PIB, desde 1970. https://api.worldbank.org/v2/country/ESP;DEU/indicator/...
   Licencia CC BY 4.0.

4) DataInvex (Secretaría de Estado de Comercio, Registro de Inversiones Exteriores):
   https://datainvex.comercio.es/  Flujos de inversión extranjera directa bruta y neta
   en España (cubo «Inversión Extranjera», país último inversor, comunidad autónoma
   de destino, sector) y de inversión española en el exterior (cubo «Inversion
   Española», país inmediato de destino). Miles de euros, operaciones NO ETVE (las
   ETVE, entidades de tenencia de valores extranjeros, son operaciones de tránsito y
   se excluyen por defecto, como en las notas oficiales).
   Es una aplicación ASP.NET sobre Analysis Services, sin API. Recorrido que sigue un
   navegador:
     init.aspx?cubo=..  -> dif/seleccion.aspx (POST con __VIEWSTATE, medidas,
     listaInforme) -> CabeceraPersonalizada.aspx (devuelve en el iframe la consulta
     con id=N) -> ...?action=drilldown&eje=Filas|Columnas (desglosa) ->
     PaginaInforme.aspx?ext=EXCEL&<consulta> (libro .xls).
   Trampas:
   - El servidor no envía el certificado intermedio (HARICA GEANT TLS ECC 1): se arma
     en caché un bundle certifi + intermedio descargado de la URL AIA del certificado
     (verificación TLS intacta).
   - Los enlaces de desglose vienen con escapes %uXXXX de JavaScript: requests los
     recodifica como %25u... y Analysis Services da «token no válido». Se traducen a
     UTF-8 antes de pedirlos.
   - La comunidad autónoma es la de la sede social de la empresa receptora: Madrid
     concentra la inversión de empresas que operan en toda España.
   - Ceuta y Melilla vienen juntas; hay filas «SIN ASIGNAR». El último periodo es un
     semestre («ENERO-JUNIO 2026»): se guarda con anio NULL y periodo literal.
   - robots.txt no existe (404): sin restricciones de rastreo. Pocas peticiones.

Todas las descargas se guardan en data/exterior_cache/ (JSON comprimido y .xls).
"""

import gzip
import hashlib
import html
import json
import logging
import re
import ssl
import time
import unicodedata
import urllib.parse
from datetime import date
from pathlib import Path

import certifi
import dlt
import requests
import xlrd
from bs4 import BeautifulSoup

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

CACHE = Path(__file__).resolve().parent.parent / "data" / "exterior_cache"
CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}
COMEXT = "https://ec.europa.eu/eurostat/api/comext/dissemination/statistics/1.0/data/DS-045409?format=JSON&"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
BM = "https://api.worldbank.org/v2/country/{paises}/indicator/{ind}?format=json&per_page=20000"
DATAINVEX = "https://datainvex.comercio.es/"
INTERMEDIO_DATAINVEX = "http://crt.harica.gr/HARICA-GEANT-TLS-E1.cer"

ANIO_INICIO = 2000
ULTIMO_ANIO = date.today().year - 1  # el año en curso está incompleto
# Países declarantes con los que se compara la concentración de las exportaciones
DECLARANTES = ["ES", "DE", "FR", "IT", "PT", "NL", "PL", "BE"]
# Geo de Eurostat para comparaciones (Grecia = EL)
GEO_EUROSTAT = ["ES", "DE", "FR", "IT", "PT", "NL", "PL", "BE", "EL", "IE", "AT", "SE", "EU27_2020"]
PAISES_BM = "ESP;DEU;FRA;ITA;PRT;NLD;POL;BEL;IRL;GBR;USA;EUU"

_sesion = requests.Session()


# ---------------------------------------------------------------------------
# Descarga con caché y reintentos
def _clave(url: str) -> str:
    return hashlib.sha1(url.encode()).hexdigest()[:20]


def _get_json(url: str, prefijo: str) -> dict:
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / f"{prefijo}_{_clave(url)}.json.gz"
    if ruta.exists():
        with gzip.open(ruta, "rt", encoding="utf-8") as f:
            return json.load(f)
    ultimo = None
    for intento in range(6):
        try:
            r = _sesion.get(url, headers=CABECERAS, timeout=600)
            if r.status_code in (429, 500, 502, 503, 504):
                raise requests.HTTPError(f"HTTP {r.status_code}")
            datos = r.json()
            if r.status_code >= 400 and "error" in datos:
                raise ValueError(f"{url}: {datos['error']}")
            with gzip.open(ruta, "wt", encoding="utf-8") as f:
                json.dump(datos, f)
            return datos
        except (requests.ConnectionError, requests.Timeout, requests.HTTPError) as e:
            ultimo = e
            log.warning("Reintento %s de %s: %s", intento + 1, url[:160], e)
            time.sleep(5 * (intento + 1))
    raise RuntimeError(f"No se pudo descargar {url}: {ultimo}")


def _comext(consulta: str, prefijo: str) -> dict:
    return _get_json(COMEXT + consulta, prefijo)


def _anio_valido(t) -> bool:
    return str(t).isdigit() and ANIO_INICIO <= int(t) <= ULTIMO_ANIO


def _es_pais(cod: str) -> bool:
    return len(cod) == 2


# ---------------------------------------------------------------------------
# Lista de códigos de producto de Comext (2, 4 y 6 cifras)
def _productos() -> dict:
    datos = _comext(
        f"freq=A&reporter=ES&partner=EXT_EU&flow=1&indicators=VALUE_IN_EUROS&time={ULTIMO_ANIO}",
        "productos",
    )
    return datos["dimension"]["product"]["category"]["label"]


def _codigos(nivel: int) -> list:
    return sorted(k for k in _productos() if len(k) == nivel and k.isdigit() and not k.startswith("00"))


def _tandas(lista, n):
    for i in range(0, len(lista), n):
        yield lista[i:i + n]


# ---------------------------------------------------------------------------
# Eurostat / Banco Mundial
def _eurostat(tabla: str, filtros: dict) -> dict:
    partes = []
    for k, v in filtros.items():
        for x in (v if isinstance(v, (list, tuple)) else [v]):
            partes.append(f"{k}={urllib.parse.quote(str(x))}")
    url = EUROSTAT + tabla + "?" + "&".join(partes + ["format=JSON", "lang=EN"])
    return _get_json(url, tabla)


# ---------------------------------------------------------------------------
# DataInvex
def _bundle_datainvex() -> str:
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / "bundle_datainvex.pem"
    if not ruta.exists():
        der = requests.get(INTERMEDIO_DATAINVEX, headers=CABECERAS, timeout=60).content
        pem = der.decode() if der.startswith(b"-----") else ssl.DER_cert_to_PEM_cert(der)
        ruta.write_text(Path(certifi.where()).read_text() + "\n" + pem)
    return str(ruta)


def _norm(t) -> str:
    t = unicodedata.normalize("NFKD", str(t or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]", "", t)


def _datainvex_xls(cubo: str, medida: str, informe: str, desglose_filas: bool) -> Path:
    """Ejecuta un informe de DataInvex, desglosa columnas (años) y, si se pide, filas, y
    devuelve la ruta del .xls exportado (en caché)."""
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / f"datainvex_{_norm(cubo)}_{_norm(medida)}_{_norm(informe)}_{'filas' if desglose_filas else 'total'}.xls"
    if ruta.exists():
        return ruta
    s = requests.Session()
    s.verify = _bundle_datainvex()
    c = urllib.parse.quote(cubo)
    s.get(DATAINVEX + f"init.aspx?cubo={c}&idioma=es-ES", headers=CABECERAS, timeout=120)
    u = DATAINVEX + f"dif/seleccion.aspx?cubo={c}"
    sopa = BeautifulSoup(s.get(u, headers=CABECERAS, timeout=120).text, "lxml")
    datos = {i["name"]: i.get("value", "") for i in sopa.select("input[type=hidden]")}

    def opcion(nombre, etiqueta):
        for o in sopa.select(f"select#{nombre} option"):
            if _norm(o.get_text()) == _norm(etiqueta):
                return o["value"]
        raise ValueError(f"DataInvex: no hay «{etiqueta}» en {nombre} del cubo {cubo}")

    datos.update({"medidas": opcion("medidas", medida), "listaInforme": opcion("listaInforme", informe),
                  "enviarDatos": "Ver el informe"})
    s.post(u, data=datos, headers=CABECERAS, timeout=300)

    def cabecera(q):
        r = s.get(DATAINVEX + "CabeceraPersonalizada.aspx" + q, headers=CABECERAS, timeout=600)
        r.encoding = "utf-8"
        m = re.search(r'id="marcoInforme"[^>]*src="([^"]+)"', r.text)
        src = html.unescape(m.group(1))
        src = re.sub(r"%u([0-9a-fA-F]{4})", lambda k: urllib.parse.quote(chr(int(k.group(1), 16))), src)
        qs = src.split("?", 1)[1] if "?" in src else ""
        r = s.get(DATAINVEX + "PaginaInforme.aspx?" + qs, headers=CABECERAS, timeout=600)
        r.encoding = "utf-8"
        return r.text, qs

    texto, qs = cabecera(f"?cubo={c}")
    for eje in (["Columnas", "Filas"] if desglose_filas else ["Columnas"]):
        m = re.search(r"ir\('https?://datainvex\.comercio\.es(?::443)?/(CabeceraPersonalizada\.aspx(\?action=drilldown&amp;eje="
                      + eje + r"[^']*))'", texto)
        if not m:
            raise RuntimeError(f"DataInvex: sin enlace de desglose {eje} ({cubo}, {informe})")
        texto, qs = cabecera(html.unescape(m.group(2)))
    r = s.get(DATAINVEX + "PaginaInforme.aspx?ext=EXCEL&" + qs, headers=CABECERAS, timeout=600)
    if not r.content.startswith(b"\xd0\xcf\x11\xe0"):
        raise RuntimeError(f"DataInvex no devolvió un .xls ({cubo}, {medida}, {informe})")
    ruta.write_bytes(r.content)
    time.sleep(2)
    return ruta


def _leer_datainvex(ruta: Path):
    """Filas (elemento, periodo, anio, valor_miles_eur) de un .xls de DataInvex."""
    libro = xlrd.open_workbook(str(ruta))
    h = libro.sheet_by_index(0)
    cab = h.row_values(1)
    for i in range(3, h.nrows):
        fila = h.row_values(i)
        elemento = str(fila[0]).strip()
        if not elemento:
            continue
        for j in range(1, len(cab)):
            periodo = str(cab[j]).strip()
            if not periodo or fila[j] in ("", None):
                continue
            yield {
                "elemento": elemento,
                "periodo": periodo,
                "anio": int(periodo) if periodo.isdigit() else None,
                "valor_miles_eur": float(fila[j]),
            }


DATAINVEX_INFORMES = [
    # (sentido, cubo, medida, informe, desglosar filas, dimensión)
    ("recibida", "Inversión Extranjera", "Flujos Inversión Bruta en miles de euros", "Histórico por Comunidad Autónoma", False, "total"),
    ("recibida", "Inversión Extranjera", "Flujos Inversión neta en miles de euros", "Histórico por Comunidad Autónoma", False, "total"),
    ("recibida", "Inversión Extranjera", "Flujos Inversión Bruta en miles de euros", "Histórico por Comunidad Autónoma", True, "ccaa"),
    ("recibida", "Inversión Extranjera", "Flujos Inversión Bruta en miles de euros", "Histórico por País Último", True, "pais"),
    ("recibida", "Inversión Extranjera", "Flujos Inversión Bruta en miles de euros", "Histórico por Sector de la Inversión", True, "sector"),
    ("emitida", "Inversion Española", "Flujos Inversión Bruta en miles de euros", "Histórico por Comunidad Autónoma", False, "total"),
    ("emitida", "Inversion Española", "Flujos Inversión Neta en miles de euros", "Histórico por Comunidad Autónoma", False, "total"),
    ("emitida", "Inversion Española", "Flujos Inversión Bruta en miles de euros", "Histórico por País Inmediato", True, "pais"),
]


# ---------------------------------------------------------------------------
@dlt.source(name="exterior")
def exterior():

    @dlt.resource(name="exterior_comext_socios", write_disposition="replace")
    def comext_socios():
        """España: exportaciones e importaciones de bienes por país socio y año."""
        d = _comext(f"freq=A&reporter=ES&product=TOTAL&flow=1&flow=2&indicators=VALUE_IN_EUROS"
                    f"&sinceTimePeriod={ANIO_INICIO}", "socios")
        etiquetas = d["dimension"]["partner"]["category"]["label"]
        for c, v in parse_json_stat_series(d):
            if _anio_valido(c["time"]) and _es_pais(c["partner"]) and v is not None:
                yield {"anio": int(c["time"]), "partner": c["partner"], "partner_en": etiquetas.get(c["partner"]),
                       "flujo": "importacion" if c["flow"] == "1" else "exportacion", "valor_eur": float(v)}

    @dlt.resource(name="exterior_comext_capitulos", write_disposition="replace")
    def comext_capitulos():
        """España: comercio por capítulo del Sistema Armonizado (2 cifras), dentro y fuera de la UE."""
        prods = "&".join(f"product={p}" for p in _codigos(2))
        d = _comext(f"freq=A&reporter=ES&partner=INT_EU&partner=EXT_EU&{prods}&flow=1&flow=2"
                    f"&indicators=VALUE_IN_EUROS&sinceTimePeriod={ANIO_INICIO}", "capitulos")
        etiquetas = d["dimension"]["product"]["category"]["label"]
        for c, v in parse_json_stat_series(d):
            if _anio_valido(c["time"]) and v is not None:
                yield {"anio": int(c["time"]), "capitulo": c["product"], "capitulo_en": etiquetas.get(c["product"]),
                       "zona": "intra_ue" if c["partner"] == "INT_EU" else "extra_ue",
                       "flujo": "importacion" if c["flow"] == "1" else "exportacion", "valor_eur": float(v)}

    @dlt.resource(name="exterior_comext_energia", write_disposition="replace")
    def comext_energia():
        """España: importaciones de combustibles y energía (capítulo 27 y partidas 2709-2711) por país de origen."""
        d = _comext(f"freq=A&reporter=ES&product=27&product=2709&product=2710&product=2711&flow=1"
                    f"&indicators=VALUE_IN_EUROS&sinceTimePeriod={ANIO_INICIO}", "energia")
        for c, v in parse_json_stat_series(d):
            if _anio_valido(c["time"]) and _es_pais(c["partner"]) and v is not None:
                yield {"anio": int(c["time"]), "producto": c["product"], "partner": c["partner"], "valor_eur": float(v)}

    @dlt.resource(name="exterior_comext_hs6_origen", write_disposition="replace")
    def comext_hs6_origen():
        """España: importaciones por subpartida HS6 y país de origen, últimos dos años completos."""
        codigos = _codigos(6)
        etiquetas = _productos()
        for anio in (ULTIMO_ANIO - 1, ULTIMO_ANIO):
            for tanda in _tandas(codigos, 250):
                prods = "&".join(f"product={p}" for p in tanda)
                d = _comext(f"freq=A&reporter=ES&{prods}&flow=1&indicators=VALUE_IN_EUROS&time={anio}", "hs6")
                if "value" not in d:
                    continue
                for c, v in parse_json_stat_series(d):
                    if _es_pais(c["partner"]) and v:
                        yield {"anio": anio, "producto": c["product"], "producto_en": etiquetas.get(c["product"]),
                               "partner": c["partner"], "valor_eur": float(v)}

    @dlt.resource(name="exterior_comext_conc_socios", write_disposition="replace")
    def comext_conc_socios():
        """Exportaciones totales por país socio de varios países de la UE (para el índice de concentración)."""
        for rep in DECLARANTES:
            d = _comext(f"freq=A&reporter={rep}&product=TOTAL&flow=2&indicators=VALUE_IN_EUROS"
                        f"&sinceTimePeriod={ANIO_INICIO}", f"concsoc_{rep}")
            for c, v in parse_json_stat_series(d):
                if _anio_valido(c["time"]) and _es_pais(c["partner"]) and v:
                    yield {"declarante": rep, "anio": int(c["time"]), "partner": c["partner"], "valor_eur": float(v)}

    @dlt.resource(name="exterior_comext_conc_productos", write_disposition="replace")
    def comext_conc_productos():
        """Exportaciones al mundo por partida HS4 de varios países de la UE (para el índice de concentración)."""
        codigos = _codigos(4)
        for rep in DECLARANTES:
            acumulado = {}
            for tanda in _tandas(codigos, 300):
                prods = "&".join(f"product={p}" for p in tanda)
                d = _comext(f"freq=A&reporter={rep}&partner=INT_EU&partner=EXT_EU&{prods}&flow=2"
                            f"&indicators=VALUE_IN_EUROS&sinceTimePeriod={ANIO_INICIO}", f"concprod_{rep}")
                for c, v in parse_json_stat_series(d):
                    if _anio_valido(c["time"]) and v:
                        k = (int(c["time"]), c["product"])
                        acumulado[k] = acumulado.get(k, 0.0) + float(v)
            for (anio, prod), v in acumulado.items():
                yield {"declarante": rep, "anio": anio, "producto": prod, "valor_eur": v}

    @dlt.resource(name="exterior_eurostat_balanza", write_disposition="replace")
    def eurostat_balanza():
        d = _eurostat("bop_gdp6_q", {"freq": "A", "unit": "PC_GDP", "s_adj": "NSA", "stk_flow": "BAL",
                                     "partner": "WRL_REST", "bop_item": ["CA", "KA", "CKA", "G", "S", "IN1", "IN2"],
                                     "geo": GEO_EUROSTAT})
        for c, v in parse_json_stat_series(d):
            if v is not None and str(c["time"]).isdigit():
                yield {"anio": int(c["time"]), "geo": c["geo"], "partida": c["bop_item"], "pct_pib": float(v)}

    @dlt.resource(name="exterior_eurostat_piin", write_disposition="replace")
    def eurostat_piin():
        d = _eurostat("tipsii10", {"unit": "PC_GDP", "partner": "WRL_REST"})
        for c, v in parse_json_stat_series(d):
            if v is not None and str(c["time"]).isdigit():
                yield {"anio": int(c["time"]), "geo": c["geo"], "pct_pib": float(v)}

    @dlt.resource(name="exterior_eurostat_servicios", write_disposition="replace")
    def eurostat_servicios():
        d = _eurostat("bop_its6_det", {"currency": "MIO_EUR", "partner": "WRL_REST", "stk_flow": ["CRE", "DEB"],
                                       "bop_item": ["S", "SA", "SB", "SC", "SD", "SE", "SF", "SG", "SH", "SI", "SJ", "SK", "SL"],
                                       "geo": GEO_EUROSTAT})
        for c, v in parse_json_stat_series(d):
            if v is not None and str(c["time"]).isdigit():
                yield {"anio": int(c["time"]), "geo": c["geo"], "partida": c["bop_item"], "flujo": c["stk_flow"],
                       "valor_meur": float(v)}

    @dlt.resource(name="exterior_eurostat_remesas", write_disposition="replace")
    def eurostat_remesas():
        # España no publica la partida R1 (remesas personales) en bop_rem6: se usa D752
        # (transferencias personales entre hogares), que sí está para casi todos los países.
        d = _eurostat("bop_rem6", {"currency": "MIO_EUR", "partner": "WRL_REST", "bop_item": "D752",
                                   "stk_flow": ["CRE", "DEB"], "geo": GEO_EUROSTAT})
        for c, v in parse_json_stat_series(d):
            if v is not None and str(c["time"]).isdigit():
                yield {"anio": int(c["time"]), "geo": c["geo"], "partner": "WRL_REST", "partida": "D752",
                       "flujo": c["stk_flow"], "valor_meur": float(v)}

    @dlt.resource(name="exterior_eurostat_exportadoras", write_disposition="replace")
    def eurostat_exportadoras():
        d = _eurostat("ext_tec01", {"nace_r2": "TOTAL", "partner": "WORLD", "stk_flow": "EXP",
                                    "unit": ["NR_ENT", "THS_EUR"], "geo": GEO_EUROSTAT})
        for c, v in parse_json_stat_series(d):
            if v is not None and str(c["time"]).isdigit():
                yield {"anio": int(c["time"]), "geo": c["geo"], "tamano": c["sizeclas"], "unidad": c["unit"],
                       "valor": float(v)}

    @dlt.resource(name="exterior_bm_ied", write_disposition="replace")
    def bm_ied():
        d = _get_json(BM.format(paises=PAISES_BM, ind="BX.KLT.DINV.WD.GD.ZS"), "bm_ied")
        for fila in (d[1] if isinstance(d, list) and len(d) > 1 else []) or []:
            if fila.get("value") is not None:
                yield {"anio": int(fila["date"]), "iso3": fila["countryiso3code"] or fila["country"]["id"],
                       "pais_en": fila["country"]["value"], "pct_pib": float(fila["value"])}

    @dlt.resource(name="exterior_datainvex", write_disposition="replace")
    def datainvex():
        for sentido, cubo, medida, informe, filas, dim in DATAINVEX_INFORMES:
            ruta = _datainvex_xls(cubo, medida, informe, filas)
            for fila in _leer_datainvex(ruta):
                yield {"sentido": sentido, "dimension": dim,
                       "medida": "bruta" if "bruta" in medida.lower() else "neta", **fila}

    return (comext_socios, comext_capitulos, comext_energia, comext_hs6_origen, comext_conc_socios,
            comext_conc_productos, eurostat_balanza, eurostat_piin, eurostat_servicios, eurostat_remesas,
            eurostat_exportadoras, bm_ied, datainvex)
