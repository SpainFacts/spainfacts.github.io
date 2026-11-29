"""Fuente dlt de defensa (tema `defensa`): gasto militar, objetivo del 2 %, efectivos, presupuesto del
Ministerio de Defensa frente a lo gastado y exportaciones de material de defensa.

1) OTAN, «Defence Expenditure of NATO Countries» (comunicado anual, finales de agosto). Libro Excel
   con 9 hojas (Table 1 ... Table 8b), un bloque por indicador con una fila por aliado y columnas
   2014 ... último año (los dos últimos con sufijo «e», estimación):
     https://www.nato.int/content/dam/nato/webready/documents/finance/def-exp-<año>-en.xlsx
   Se toma el del año en curso y, si no está publicado, el del anterior. Trampas: desde la edición
   2026 la OTAN llama al gasto «core defence expenditure» (el compromiso de La Haya, 2025, separa un
   3,5 % del PIB de gasto militar básico y un 1,5 % de gasto en resiliencia y seguridad); las series se
   revisan cada año, así que solo se usa la última edición. Los nombres de país llevan a veces «*»
   (nota) y en la Tabla 1 la moneda entre paréntesis. Agregados: «NATO Europe and Canada» y «NATO
   Total». Licencia: contenido de nato.int reutilizable citando la fuente.   -> defensa_otan

2) Eurostat gov_10a_exp, gasto de las administraciones públicas (S13) por función COFOG: GF02
   Defensa y sus grupos GF0201 defensa militar, GF0202 defensa civil, GF0203 ayuda militar al
   exterior, GF0204 I+D de defensa, GF0205 defensa n.c.o.p. Unidades PC_GDP (% del PIB) y MIO_EUR
   (millones de euros corrientes). Desde 1995. Licencia CC BY 4.0.   -> defensa_cofog

3) Banco Mundial (API v2, CC BY 4.0), series largas desde 1960 para todos los países:
     MS.MIL.XPND.GD.ZS  gasto militar en % del PIB (fuente original: SIPRI Military Expenditure Database)
     MS.MIL.XPND.ZS     gasto militar en % del gasto de las administraciones públicas (SIPRI)
     MS.MIL.XPRT.KD     exportaciones de armas, valores indicadores de tendencia (TIV) del SIPRI
     MS.MIL.MPRT.KD     importaciones de armas, TIV del SIPRI
     SP.POP.TOTL        población
   No se usa MS.MIL.TOTL.P1 (efectivos): su fuente es el IISS y cuenta a los paramilitares (en
   España, la Guardia Civil), así que no casa con la OTAN. La base del SIPRI no se descarga directa
   (sus condiciones piden permiso para redistribuir la base entera); el Banco Mundial la redistribuye
   en los WDI.   -> defensa_bancomundial

4) Presupuesto del Estado, Sección 14 «Defensa»: resolución mensual de la IGAE publicada en el BOE
   con las «Operaciones de ejecución del Presupuesto del Estado y de sus modificaciones y operaciones de
   Tesorería» del mes de diciembre (cierre del año). Se localiza con la API de sumarios del BOE (ver
   ingestion/defensa_boe.py; la web de la IGAE prohíbe los robots). En el PDF (páginas giradas 90°)
   se leen dos estados por sección: «Estado de ejecución. Secciones» (créditos iniciales,
   modificaciones, créditos definitivos, gastos comprometidos, obligaciones reconocidas netas, pagos,
   pendiente de pago, remanentes) y «Modificaciones de crédito por secciones» (créditos extraordinarios,
   suplementos, ampliaciones, transferencias positivas y negativas, incorporaciones de remanentes,
   créditos generados por ingresos, bajas por anulación, otras y total). Las palabras de las páginas
   giradas salen al revés: se invierten y se agrupan por su coordenada x (cada fila de la tabla es una
   columna de la página). Se guardan las filas de todas las secciones; el modelo usa Defensa, Industria
   (que adelantó los préstamos de los programas especiales de armamento) y el total. Miles de euros.
                                                                     -> defensa_presupuesto_estado

5) Secretaría de Estado de Comercio, «Estadísticas españolas de exportación de material de defensa, de
   otro material y de productos y tecnologías de doble uso», informe anual en PDF desde 2005:
     https://comercio.gob.es/ImportacionExportacion/Informes_Estadisticas/Paginas/Hitorico_Material_Defensa.aspx
   (sic, «Hitorico»). De cada informe anual se lee la tabla «Exportaciones realizadas de material de
   defensa por países ... valor (€)»: una línea por país de destino y el total. Se descartan los
   informes semestrales y las versiones en inglés. Trampa TLS: el servidor no envía el certificado
   intermedio (HARICA GEANT TLS RSA 1); se descarga de la dirección AIA del certificado
   (crt.harica.gr) y se añade a los de certifi, sin desactivar la verificación.
                                                                     -> defensa_exportaciones

Uso: defensa(cache_dir=..., desde_presupuesto=2008).
"""

from __future__ import annotations

import hashlib
import io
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
import openpyxl
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE_POR_DEFECTO = REPO_ROOT / "data" / "defensa_cache"
UA = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}

OTAN = "https://www.nato.int/content/dam/nato/webready/documents/finance/def-exp-{}-en.xlsx"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/gov_10a_exp"
BANCO_MUNDIAL = "https://api.worldbank.org/v2/country/all/indicator/{}?format=json&per_page=20000&date=1960:{}"
INDICADORES_BM = ["MS.MIL.XPND.GD.ZS", "MS.MIL.XPND.ZS", "MS.MIL.XPRT.KD", "MS.MIL.MPRT.KD", "SP.POP.TOTL"]
COMERCIO = "https://comercio.gob.es"
COMERCIO_INDICE = COMERCIO + "/ImportacionExportacion/Informes_Estadisticas/Paginas/Hitorico_Material_Defensa.aspx"
HARICA_INTERMEDIO = "http://crt.harica.gr/HARICA-GEANT-TLS-R1.cer"


def norm(s) -> str:
    return unicodedata.normalize("NFKD", str(s or "")).encode("ascii", "ignore").decode().upper().strip()


def _get(url: str, sesion: requests.Session | None = None, intentos: int = 4, timeout: int = 300) -> requests.Response:
    s = sesion or requests
    for i in range(intentos):
        try:
            r = s.get(url, headers=UA, timeout=timeout)
            if r.status_code == 404:
                return r
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("defensa: %s (%s); reintento", url, e)
            time.sleep(5 * (i + 1))
    raise RuntimeError(url)


def _cache_bytes(cache: Path, nombre: str, url: str, sesion=None, refrescar: bool = False) -> bytes | None:
    f = cache / nombre
    if f.exists() and not refrescar:
        return f.read_bytes()
    r = _get(url, sesion)
    if r.status_code == 404:
        return None
    f.parent.mkdir(parents=True, exist_ok=True)
    f.write_bytes(r.content)
    return r.content


def _num(v):
    """Número de una celda o de un texto con formato español (1.234.567 / -1.234 / 12,5)."""
    if v is None:
        return None
    if isinstance(v, (int, float)):
        return float(v)
    t = str(v).strip().replace("−", "-")
    if t in ("", "-", "--", "..", "n.d.", "n.a."):
        return None
    t = t.replace(".", "").replace(",", ".")
    try:
        return float(t)
    except ValueError:
        return None


# --------------------------------------------------------------------------------------------
# 1) OTAN
def _otan_libro(cache: Path):
    """(edición, bytes) del último libro Excel publicado por la OTAN."""
    hoy = date.today()
    for edicion in (hoy.year, hoy.year - 1, hoy.year - 2):
        refrescar = edicion == hoy.year  # la del año en curso puede aparecer en cualquier momento
        contenido = _cache_bytes(cache, f"otan/def_exp_{edicion}.xlsx", OTAN.format(edicion), refrescar=refrescar)
        if contenido and contenido[:2] == b"PK":
            return edicion, contenido
    raise RuntimeError("OTAN: no se encontró el Excel de gasto en defensa")


def _otan_filas(edicion: int, contenido: bytes):
    wb = openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)
    for ws in wb.worksheets:
        filas = list(ws.iter_rows(values_only=True))
        titulo = str(filas[0][0] or "").strip()
        if ws.title == "Table 4":  # tabla resumen 2014 frente al último año; se deduce de las demás
            continue
        bloque, anios, columnas = None, None, []
        pendientes = []  # líneas de texto (unidad, precios, categoría) que abren el bloque siguiente
        for f in filas[1:]:
            celdas = [c for c in f if c is not None and str(c).strip() != ""]
            if not celdas:
                continue
            primero = celdas[0]
            # cabecera de años: celdas 2014, 2015 ... '2025e' (no se repite en los bloques de una hoja)
            if len(celdas) >= 3 and all(re.fullmatch(r"\d{4}e?", str(c).strip()) for c in celdas[:3]):
                columnas = [j for j, c in enumerate(f) if c is not None and re.fullmatch(r"\d{4}e?", str(c).strip())]
                anios = [(int(str(f[j]).strip()[:4]), str(f[j]).strip().endswith("e")) for j in columnas]
                if pendientes:
                    bloque, pendientes = " / ".join(pendientes), []
                continue
            if len(celdas) == 1 and isinstance(primero, str):
                if not primero.startswith("Note"):
                    pendientes.append(primero.strip())
                continue
            if anios is None or not isinstance(primero, str):
                continue
            if pendientes:
                bloque, pendientes = " / ".join(pendientes), []
            nombre = primero.strip()
            moneda = None
            m = re.match(r"(.+?)\s*\((.+)\)$", nombre)
            if m:
                nombre, moneda = m.group(1).strip(), m.group(2).strip()
            nombre = nombre.rstrip("*").strip()
            for (anio, est), j in zip(anios, columnas):
                v = _num(f[j]) if j < len(f) else None
                if v is None:
                    continue
                yield {"edicion": edicion, "hoja": ws.title, "tabla": titulo, "bloque": bloque,
                       "pais_otan": nombre, "moneda": moneda, "anio": anio, "es_estimacion": est, "valor": v}


# --------------------------------------------------------------------------------------------
# 2) Eurostat COFOG
def _cofog():
    r = requests.get(EUROSTAT, headers=UA, timeout=300, params={
        "unit": ["PC_GDP", "MIO_EUR"], "sector": "S13", "na_item": "TE",
        "cofog99": ["GF02", "GF0201", "GF0202", "GF0203", "GF0204", "GF0205", "TOTAL"],
        "format": "JSON", "lang": "EN"})
    r.raise_for_status()
    datos = r.json()
    for coords, valor in parse_json_stat_series(datos):
        yield {"anio": int(coords["time"]), "geo": coords["geo"], "cofog": coords["cofog99"],
               "unidad": coords["unit"], "valor": float(valor)}


# --------------------------------------------------------------------------------------------
# 3) Banco Mundial
def _banco_mundial(cache: Path):
    hasta = date.today().year
    for ind in INDICADORES_BM:
        contenido = _cache_bytes(cache, f"bm/{ind}.json", BANCO_MUNDIAL.format(ind, hasta), refrescar=True)
        import json
        datos = json.loads(contenido)
        if len(datos) < 2 or not datos[1]:
            log.warning("Banco Mundial: %s sin datos", ind)
            continue
        for d in datos[1]:
            if d.get("value") is None or not d.get("countryiso3code"):
                continue
            yield {"indicador": ind, "iso3": d["countryiso3code"], "pais_bm": d["country"]["value"],
                   "anio": int(d["date"]), "valor": float(d["value"])}


# --------------------------------------------------------------------------------------------
# 4) Presupuesto del Estado (BOE, resolución de diciembre de la IGAE)
_NUM = re.compile(r"^-?\d{1,3}(\.\d{3})*(,\d+)?$|^-$")

_COLS_EJECUCION = ["credito_inicial", "modificaciones", "credito_definitivo", "gastos_comprometidos",
                   "obligaciones", "pagos", "pendiente_pago", "remanentes"]
_COLS_MODIFICACIONES = ["creditos_extraordinarios", "suplementos", "ampliaciones", "transferencias_positivas",
                        "transferencias_negativas", "incorporaciones", "generados_ingresos", "bajas_anulacion",
                        "otras", "total_modificaciones"]


def _filas_girada(pagina):
    """Filas de una tabla en una página girada: palabras agrupadas por su x, leídas de abajo arriba."""
    palabras = pagina.extract_words()
    girada = sum(1 for w in palabras if not w.get("upright", True)) > len(palabras) / 2
    grupos: dict[int, list] = {}
    for w in palabras:
        clave = round((w["x0"] + w["x1"]) / 2 / 3) if girada else round(w["top"] / 3)
        grupos.setdefault(clave, []).append(w)
    filas = []
    for clave in sorted(grupos):
        ws = sorted(grupos[clave], key=(lambda w: -w["top"]) if girada else (lambda w: w["x0"]))
        textos = [w["text"][::-1] if girada else w["text"] for w in ws]
        filas.append(textos)
    return filas, " ".join(" ".join(f) for f in filas)


def _parse_boe_presupuesto(anio: int, contenido: bytes, ident: str):
    import pdfplumber

    with pdfplumber.open(io.BytesIO(contenido)) as pdf:
        for pagina in pdf.pages:
            filas, texto = _filas_girada(pagina)
            t = norm(texto)
            if "SECCIONES" not in t or "PRESUPUESTO DE GASTOS" not in t:
                continue
            if "EJECUCION" in t and "MODIFICACIONES DE CREDITO" not in t and "PAGOS APLICADOS" not in t:
                estado, columnas = "ejecucion", _COLS_EJECUCION
            elif "MODIFICACIONES DE CREDITO" in t:
                estado, columnas = "modificaciones", _COLS_MODIFICACIONES
            else:
                continue
            for f in filas:
                etiqueta = [x for x in f if not _NUM.match(x)]
                numeros = [x for x in f if _NUM.match(x)]
                if len(numeros) != len(columnas) or not etiqueta:
                    continue
                seccion = " ".join(etiqueta).strip()
                if re.search(r"\d", seccion) or len(seccion) < 4:
                    continue
                fila = {"anio": anio, "boe": ident, "estado": estado, "seccion": seccion}
                for c, v in zip(columnas, numeros):
                    fila[c + "_miles_eur"] = _num(v) if v != "-" else 0.0
                yield fila


# --------------------------------------------------------------------------------------------
# 5) Exportaciones de material de defensa (Secretaría de Estado de Comercio)
class _ConIntermedio(requests.adapters.HTTPAdapter):
    def __init__(self, pem: str, *a, **k):
        self._pem = pem
        super().__init__(*a, **k)

    def init_poolmanager(self, *args, **kwargs):
        ctx = ssl.create_default_context(cafile=certifi.where())
        ctx.load_verify_locations(cadata=self._pem)
        kwargs["ssl_context"] = ctx
        return super().init_poolmanager(*args, **kwargs)


def _sesion_comercio() -> requests.Session:
    der = _get(HARICA_INTERMEDIO).content
    s = requests.Session()
    s.mount(COMERCIO + "/", _ConIntermedio(ssl.DER_cert_to_PEM_cert(der)))
    return s


def _informes_anuales(cache: Path, sesion):
    """{año: [(ruta, bytes)]} de los informes anuales (no semestrales ni en inglés)."""
    indice = _get(COMERCIO_INDICE, sesion).text
    (cache / "comercio").mkdir(parents=True, exist_ok=True)
    (cache / "comercio" / "indice.html").write_text(indice, encoding="utf-8")
    informes: dict[int, list] = {}
    for ruta in re.findall(r'href="([^"]*Material Defansa Doble Uso/(\d{4})/[^"]*\.pdf)"', indice):
        ruta, anio = ruta[0], int(ruta[1])
        nombre = norm(ruta.rsplit("/", 1)[-1])
        if "SPANISH" in nombre or "SEMESTR" in nombre:
            continue
        clave = hashlib.md5(ruta.encode()).hexdigest()[:6]
        contenido = _cache_bytes(cache, f"comercio/{anio}_{clave}.pdf", COMERCIO + urllib.parse.quote(ruta), sesion)
        if contenido:
            informes.setdefault(anio, []).append((ruta, contenido))
    return informes


_LINEA_PAIS = re.compile(r"^([A-ZÁÉÍÓÚÜÑ][A-ZÁÉÍÓÚÜÑ .,'()\-/]+?)\s+((?:-?[\d.]+\s*)+)$")


def _parse_exportaciones(anio_carpeta: int, ruta: str, contenido: bytes):
    """Filas país/valor de la tabla «Exportaciones realizadas de material de defensa por países»."""
    import pdfplumber

    filas, en_tabla, anio_tabla = [], False, None
    with pdfplumber.open(io.BytesIO(contenido)) as pdf:
        # los informes del primer semestre (XMDDU<año>I.pdf) no sirven para el año completo
        if "PRIMER SEMESTRE" in norm(" ".join((p.extract_text() or "") for p in pdf.pages[:2])):
            return []
        for pagina in pdf.pages:
            texto = pagina.extract_text() or ""
            t = norm(texto)
            # la tabla buscada: realizadas, material de defensa, por países (con categorías o no)
            cabecera = re.search(r"EXPORTACIONES REALIZADAS DE MATERIAL DE DEFENSA POR PAIS", t)
            if cabecera:
                en_tabla = True
                m = re.search(r"ANO (\d{4})", t[cabecera.start():])
                anio_tabla = int(m.group(1)) if m else anio_carpeta
            elif en_tabla and ("EXPORTACIONES" in t[:400] and not re.search(r"REALIZADAS DE MATERIAL DE DEFENSA POR PAIS", t)):
                en_tabla = False
            if not en_tabla:
                continue
            for linea in texto.splitlines():
                linea = linea.strip()
                m = _LINEA_PAIS.match(linea)
                if not m:
                    continue
                pais = m.group(1).strip()
                if (norm(pais) in ("PAIS DE DESTINO", "PAIS", "ANO", "CATEGORIAS")
                        or re.search(r"INFORME|ANEXO|PAGINA|^ANO\b|SEMESTRE|ESTADISTICAS", norm(pais))):
                    continue
                valor = _num(m.group(2).split()[-1])
                if valor is None:
                    continue
                filas.append({"anio": anio_tabla, "pais_destino": pais, "valor_eur": valor,
                              "es_total": norm(pais).startswith("TOTAL"), "informe": ruta.rsplit("/", 1)[-1]})
    # Los informes parten la tabla en varias (por grupos de categorías, o en dos mitades de
    # columnas) y la última es la que lleva la columna del valor total; cada bloque termina en su
    # fila TOTAL. Se toma el TOTAL del último bloque. Los países se guardan solo si suman al menos
    # el 95 % de ese total (algunas líneas partidas no se leen); si no, solo el total.
    bloques, actual = [], []
    for f in filas:
        actual.append(f)
        if f["es_total"]:
            bloques.append(actual)
            actual = []
    if not bloques:
        return []
    ultimo = bloques[-1]
    total, suma = ultimo[-1]["valor_eur"], sum(f["valor_eur"] for f in ultimo[:-1])
    if total > 0 and len(ultimo) > 5 and 0.95 * total <= suma <= 1.005 * total:
        return ultimo
    return [ultimo[-1]]


# --------------------------------------------------------------------------------------------
@dlt.source(name="defensa")
def defensa(cache_dir: str | Path | None = None, desde_presupuesto: int = 2008):
    cache = Path(cache_dir) if cache_dir else CACHE_POR_DEFECTO
    cache.mkdir(parents=True, exist_ok=True)

    @dlt.resource(name="defensa_otan", write_disposition="replace")
    def otan():
        edicion, contenido = _otan_libro(cache)
        log.info("OTAN: edición %s", edicion)
        yield list(_otan_filas(edicion, contenido))

    @dlt.resource(name="defensa_cofog", write_disposition="replace")
    def cofog():
        yield list(_cofog())

    @dlt.resource(name="defensa_bancomundial", write_disposition="replace")
    def banco_mundial():
        yield list(_banco_mundial(cache))

    @dlt.resource(name="defensa_presupuesto_estado", write_disposition="replace")
    def presupuesto():
        from ingestion.defensa_boe import localizar

        resoluciones = localizar(range(desde_presupuesto, date.today().year), cache)
        for anio, r in sorted(resoluciones.items()):
            contenido = _cache_bytes(cache, f"boe/{r['id']}.pdf", r["pdf"])
            filas = list(_parse_boe_presupuesto(anio, contenido, r["id"]))
            if not any("DEFENSA" in norm(f["seccion"]) for f in filas):
                log.warning("BOE %s (%s): no se encontró la fila de Defensa", r["id"], anio)
            yield filas

    @dlt.resource(name="defensa_exportaciones", write_disposition="replace")
    def exportaciones():
        sesion = _sesion_comercio()
        for anio, informes in sorted(_informes_anuales(cache, sesion).items()):
            # si en la carpeta del año hay también el semestral, el anual es el de mayor total
            mejor = []
            for ruta, contenido in informes:
                filas = [f for f in _parse_exportaciones(anio, ruta, contenido) if f["anio"] == anio]
                total = max((f["valor_eur"] for f in filas if f["es_total"]), default=-1)
                if total > max((f["valor_eur"] for f in mejor if f["es_total"]), default=-1):
                    mejor = filas
            if not mejor:
                log.warning("Comercio: %s sin tabla de exportaciones realizadas por país", anio)
            yield mejor

    return otan, cofog, banco_mundial, presupuesto, exportaciones


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    from ingestion.destino import pipeline

    print(pipeline("defensa").run(defensa()))
