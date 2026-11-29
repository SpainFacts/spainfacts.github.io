"""Fuente dlt de protección social: prestaciones no contributivas, desempleo, IMV,
rentas mínimas autonómicas, gasto social por función y efecto de las transferencias
sobre la pobreza.

1) Eurostat, ESSPROS (Sistema Europeo de Estadísticas Integradas de Protección Social),
   API JSON-stat https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/
   - spr_exp_func: gasto en prestaciones sociales por función (enfermedad, discapacidad,
     vejez, supervivencia, familia, desempleo, vivienda, exclusión social), en % del PIB,
     euros por habitante (EUR_HAB), PPS por habitante y millones de euros; todos los países.
   - spr_exp_fol, _fsu, _fsi, _fdi, _ffa, _fun, _fho, _fex: la misma función partida en
     prestaciones condicionadas a la renta (spdepm=MT, «means-tested») y no condicionadas,
     y en dinero (CASH) o en especie. Se baja SPR (todas) y CASH, TOTAL y MT, % PIB y MIO_EUR.
     TRAMPA: spr_exp_sum, spr_exp_type por condición de renta y spr_exp_fto ya no se
     difunden (404); el total condicionado se obtiene sumando las ocho funciones.
     TRAMPA: vivienda (fho) no tiene NMT ni CASH: todo es en especie y condicionado.
   - ilc_li02 (riesgo de pobreza tras transferencias), ilc_li09 (antes de todas las
     transferencias, pensiones incluidas) e ilc_li10 (antes de transferencias, pero
     contando las pensiones como renta). Umbral 60 % de la mediana (B_60), statinfo MED_EI,
     ambos sexos, edades TOTAL, Y_LT18, Y18-64, Y_GE65.
     TRAMPA: la EU-SILC del año N mide la renta del año N-1 (salvo Irlanda); al cruzarla
     con el gasto ESSPROS hay que emparejar la encuesta N con el gasto N-1.

2) Seguridad Social (INSS), estadística del Ingreso Mínimo Vital, libros mensuales
   «<aaaamm>_IMV - Nómina.xlsx» por comunidad y provincia (prestaciones = hogares,
   beneficiarios adultos y menores, hogares con complemento de ayuda para la infancia
   (CAPI), importe bruto de la nómina y cuantía media por hogar).
   Páginas por año en
     https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/cbe2fda1-3ac7-4bc8-a5ec-06c178839e11/d1fee385-f3ad-4e58-a129-d8818d93ea4b
   TRAMPA: solo se publican en esa web los libros desde enero de 2024 (falta julio de 2024);
   lo anterior (junio de 2020 a 2023) solo está en notas de prensa del Ministerio de
   Inclusión con enlaces sueltos, y no se carga. Los enlaces llevan identificadores que
   cambian: se rastrean las páginas. El mes se toma del título («nómina de octubre 2026»).
   TRAMPA: el importe bruto incluye atrasos; la cuantía media por hogar no.
   País Vasco (desde junio de 2022) y Navarra (desde noviembre de 2022) gestionan el IMV:
   sus cifras las facilitan Lanbide y el Servicio Navarro de Garantía de Ingresos.

3) Ministerio de Trabajo, Estadística de Prestaciones por Desempleo (PRD), libros mensuales
   https://www.mites.gob.es/es/estadisticas/prestaciones_SS_otra_proteccion/PRD/welcome.htm
   - PRD-E1 (beneficiarios por tipo y tasa de cobertura, media anual y meses recientes) y
     PRD-E2 (gasto en miles de euros, incluye cotizaciones a la Seguridad Social):
     el libro de diciembre de 2019 trae 2004-2019 y el último libro 2016-hoy.
   - PRD-7 (beneficiarios por tipo, comunidad y provincia, último día del mes): se leen los
     libros de diciembre de 2015 en adelante y el último mes publicado.
   TRAMPA: desde noviembre de 2024 los subsidios son provisionales (reforma del RDL 2/2024);
   de algunos meses hay un segundo libro «sin RDL 2/2024» que no se usa.
   TRAMPA: los libros hasta 2020 son .xls (xlrd) y desde 2021 .xlsx (openpyxl).

4) Ministerio de Trabajo, Anuario de Estadísticas, capítulo PNC (prestaciones no
   contributivas, datos del IMSERSO): PNC-12 (beneficiarios de pensiones no contributivas
   por clase, sexo, comunidad y provincia, media anual) y PNC-15 (importe mensual medio de
   la nómina, euros/mes). Cada anuario trae dos años: se leen los de los años pares
   2014-2024 (datos 2013-2024).
     https://www.mites.gob.es/ficheros/ministerio/estadisticas/anuarios/<año>/PNC/PNC.xlsx (.xls hasta 2016)

5) Ministerio de Derechos Sociales, «Informe de Rentas Mínimas de Inserción» (PDF anual)
   https://www.dsca.gob.es/es/derechos-sociales/servicios-sociales/rentas-minimas
   - Cuadro 2.1 de los informes 2024 y 2025: cuantía básica, gasto ejecutado, titulares y
     perceptores por comunidad (pdfplumber extract_tables).
   - Cuadro 9 del último informe: serie nacional 2003-hoy (texto).
   TRAMPA: los informes anteriores a 2024 maquetan las tablas de otra forma; no se leen.
   TRAMPA: las cifras de personas son las atendidas a lo largo del año, no a una fecha.

6) INE, Atlas de Distribución de Renta de los Hogares (ADRH), tabla 53694: % de población
   con ingresos por unidad de consumo por debajo del 40, 50 y 60 % de la mediana, por
   comunidad y provincia (CSV https://www.ine.es/jaxiT3/files/t/es/csv_bdsc/53694.csv).
   TRAMPA: hasta el ADRH 2022 la mediana de referencia era la del territorio fiscal común;
   desde el ADRH 2023, la nacional.

Recursos (replace): proteccion_eurostat_funcion, proteccion_eurostat_tipo,
proteccion_eurostat_pobreza, proteccion_imv_nomina, proteccion_desempleo_evolucion,
proteccion_desempleo_territorio, proteccion_pnc_territorio, proteccion_rmi_ccaa,
proteccion_rmi_serie, proteccion_adrh_umbrales.

Licencias: Eurostat (reutilización libre con cita, Decisión 2011/833/UE); Seguridad Social,
Ministerio de Trabajo, Ministerio de Derechos Sociales e INE (reutilización con cita de la
fuente, Ley 37/2007 y RD 1495/2011).
"""

import codecs
import csv
import html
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
import xlrd

from ingestion.eurostat import parse_json_stat_series
from ingestion.pensiones import _TERRITORIOS

log = logging.getLogger(__name__)

CACHE = Path(__file__).resolve().parent.parent / "data" / "proteccion_cache"
CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
SS = "https://www.seg-social.es"
IMV_NOMINAS = ("/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/"
               "cbe2fda1-3ac7-4bc8-a5ec-06c178839e11/d1fee385-f3ad-4e58-a129-d8818d93ea4b")
PRD_PAGINA = "https://www.mites.gob.es/es/estadisticas/prestaciones_SS_otra_proteccion/PRD/welcome.htm"
PRD_HISTORICO = "https://www.mites.gob.es/estadisticas/PRD/prd19_dic/prd_12_19.xls"
ANUARIO_PNC = "https://www.mites.gob.es/ficheros/ministerio/estadisticas/anuarios/{anio}/PNC/PNC.{ext}"
RMI_PAGINA = "https://www.dsca.gob.es/es/derechos-sociales/servicios-sociales/rentas-minimas"
ADRH_UMBRALES = "https://www.ine.es/jaxiT3/files/t/es/csv_bdsc/53694.csv"

_sesion = requests.Session()
_sesion.headers.update(CABECERAS)


# ---------------------------------------------------------------------------
# Descargas con caché y reintentos
# TRAMPA: www.mites.gob.es no envía el certificado intermedio de la FNMT (AC Componentes
# Informáticos): curl en Windows lo tolera y requests falla con CERTIFICATE_VERIFY_FAILED.
# Se añade el intermedio (publicado por la FNMT, URL de la extensión AIA del certificado)
# a certifi: la verificación TLS sigue intacta.
URL_INTERMEDIO_FNMT = "http://www.cert.fnmt.es/certs/ACCOMP.crt"


def _ca_bundle_mites() -> str:
    import ssl

    import certifi
    destino = CACHE / "ca_bundle_mites.pem"
    if not destino.exists():
        CACHE.mkdir(parents=True, exist_ok=True)
        der = requests.get(URL_INTERMEDIO_FNMT, headers=CABECERAS, timeout=60).content
        pem = ssl.DER_cert_to_PEM_cert(der) if not der.startswith(b"-----") else der.decode()
        destino.write_text(open(certifi.where(), encoding="utf-8").read() + "\n" + pem, encoding="utf-8")
    return str(destino)


def _get(url: str, intentos: int = 4) -> bytes:
    url = url if url.startswith("http") else SS + url
    verificar = _ca_bundle_mites() if "mites.gob.es" in url else True
    for i in range(intentos):
        try:
            r = _sesion.get(url, timeout=180, verify=verificar)
            r.raise_for_status()
            return r.content
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("Reintento %s de %s: %s", i + 1, url, e)
            time.sleep(5 * (i + 1))


def _cacheado(url: str, nombre: str, fijo: bool = False, horas: float = 20) -> bytes:
    """Descarga con caché en data/proteccion_cache. `fijo`: el fichero no cambia
    (libros de meses cerrados, anuarios, informes en PDF) y no se vuelve a bajar."""
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / nombre
    if ruta.exists() and (fijo or time.time() - ruta.stat().st_mtime < horas * 3600):
        return ruta.read_bytes()
    datos = _get(url)
    ruta.write_bytes(datos)
    return datos


def _eurostat(consulta: str, nombre: str) -> dict:
    return json.loads(_cacheado(EUROSTAT + consulta + "&format=JSON&lang=EN", f"eurostat_{nombre}.json"))


# ---------------------------------------------------------------------------
# Territorios: nombre -> [(nivel, código INE)]
def _norm(texto) -> str:
    t = unicodedata.normalize("NFKD", str(texto or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z]", "", t)


_EXTRA = {
    "madridcomunidadde": [("ccaa", "13"), ("provincia", "28")],
    "navarracforalde": [("ccaa", "15"), ("provincia", "31")],
    "navarra": [("ccaa", "15"), ("provincia", "31")],
    "castillala": [("ccaa", "08")], "comunitat": [("ccaa", "10")],
    "cylen": [("ccaa", "07")], "castyleon": [("ccaa", "07")],
    "scdetenerife": [("provincia", "38")], "santacruztenerife": [("provincia", "38")],
    "palmasdegrancanarialas": [("provincia", "35")],
}
_MAPA = {**_TERRITORIOS, **_EXTRA}


def _territorios(nombre) -> list:
    n = _norm(nombre)
    if n in ("total", "totalnacional", "totalsistema", "totales", "totalmedias", "espana"):
        return [("pais", "00")]
    return _MAPA.get(n, [])


def _num(v):
    if v is None or isinstance(v, bool):
        return None
    if isinstance(v, (int, float)):
        return float(v)
    t = str(v).strip().replace("€", "").replace("%", "").strip()
    if t in ("", "-", "..", "."):
        return None
    # formato español en los PDF: «1.446.243.237,87», «6.227» (punto de miles)
    if "," in t:
        t = t.replace(".", "").replace(",", ".")
    elif re.fullmatch(r"-?\d{1,3}(\.\d{3})+", t):
        t = t.replace(".", "")
    try:
        return float(t)
    except ValueError:
        return None


def _filas_libro(contenido: bytes, hoja_buscada: str):
    """Filas (listas) de la hoja cuyo nombre, sin espacios ni puntos, coincide. xls o xlsx."""
    clave = hoja_buscada.replace(" ", "").upper().rstrip(".")
    if contenido[:4] == b"PK\x03\x04":
        wb = openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)
        for nombre in wb.sheetnames:
            if nombre.replace(" ", "").upper().rstrip(".") == clave:
                return [list(f) for f in wb[nombre].iter_rows(values_only=True)]
    else:
        wb = xlrd.open_workbook(file_contents=contenido)
        for nombre in wb.sheet_names():
            if nombre.replace(" ", "").upper().rstrip(".") == clave:
                hoja = wb.sheet_by_name(nombre)
                return [hoja.row_values(i) for i in range(hoja.nrows)]
    raise KeyError(f"No está la hoja {hoja_buscada}")


_MESES = {"enero": 1, "febrero": 2, "marzo": 3, "abril": 4, "mayo": 5, "junio": 6, "julio": 7,
          "agosto": 8, "septiembre": 9, "setiembre": 9, "octubre": 10, "noviembre": 11, "diciembre": 12}


# ---------------------------------------------------------------------------
@dlt.source(name="proteccion")
def proteccion():

    # --- 1. Eurostat ESSPROS y EU-SILC -------------------------------------
    @dlt.resource(name="proteccion_eurostat_funcion", write_disposition="replace")
    def eurostat_funcion():
        consulta = ("spr_exp_func?spdeps=SPR&unit=PC_GDP&unit=EUR_HAB&unit=PPS_HAB&unit=MIO_EUR")
        for coords, valor in parse_json_stat_series(_eurostat(consulta, "spr_exp_func")):
            if valor is None:
                continue
            yield {"anio": int(coords["time"]), "geo": coords["geo"], "funcion": coords["spfunc"],
                   "unidad": coords["unit"], "valor": float(valor)}

    @dlt.resource(name="proteccion_eurostat_tipo", write_disposition="replace")
    def eurostat_tipo():
        funciones = {"fol": "OLD", "fsu": "SRV", "fsi": "SICK", "fdi": "DIS", "ffa": "FAM",
                     "fun": "UNE", "fho": "HOU", "fex": "EXCL"}
        for sufijo, funcion in funciones.items():
            consulta = (f"spr_exp_{sufijo}?spscheme=TOTAL&spdep=SPR&spdep=CASH&spdepm=TOTAL&spdepm=MT"
                        "&unit=PC_GDP&unit=MIO_EUR")
            try:
                datos = _eurostat(consulta, f"spr_exp_{sufijo}")
            except requests.HTTPError:
                # vivienda no tiene CASH: se pide solo SPR
                datos = _eurostat(f"spr_exp_{sufijo}?spscheme=TOTAL&spdep=SPR&spdepm=TOTAL&spdepm=MT"
                                  "&unit=PC_GDP&unit=MIO_EUR", f"spr_exp_{sufijo}_spr")
            for coords, valor in parse_json_stat_series(datos):
                if valor is None:
                    continue
                yield {"anio": int(coords["time"]), "geo": coords["geo"], "funcion": funcion,
                       "prestacion": coords["spdep"], "condicion": coords["spdepm"],
                       "unidad": coords["unit"], "valor": float(valor)}

    @dlt.resource(name="proteccion_eurostat_pobreza", write_disposition="replace")
    def eurostat_pobreza():
        edades = "&age=TOTAL&age=Y_LT18&age=Y18-64&age=Y_GE65"
        tablas = {
            "despues": "ilc_li02?unit=PC&rskpovth=B_60&sex=T&statinfo=MED_EI" + edades,
            "antes_todas": "ilc_li09?unit=PC&rskpovth=B_60&sex=T&statinfo=MED_EI" + edades,
            "antes_sin_pensiones": "ilc_li10?unit=PC&rskpovth=B_60&sex=T&statinfo=MED_EI" + edades,
        }
        for medida, consulta in tablas.items():
            for coords, valor in parse_json_stat_series(_eurostat(consulta, consulta.split("?")[0])):
                if valor is None:
                    continue
                yield {"anio": int(coords["time"]), "geo": coords["geo"], "edad": coords["age"],
                       "medida": medida, "pct": float(valor)}

    # --- 2. Ingreso Mínimo Vital (Seguridad Social) --------------------------
    def _libros_imv():
        principal = _get(IMV_NOMINAS).decode("utf-8", "ignore")
        anios = set(re.findall(r'href="(' + re.escape(IMV_NOMINAS) + r'/[0-9a-f-]{36})"', principal))
        enlaces = {}
        for pagina in sorted(anios):
            texto = html.unescape(_get(pagina).decode("utf-8", "ignore"))
            # TRAMPA: sin «?MOD=AJPERES» el servidor responde 404
            for ruta in re.findall(r'(/wps/wcm/connect/wss/[^"\s?]+?\.xlsx)\?MOD=AJPERES', texto):
                ruta += "?MOD=AJPERES"
                m = re.search(r"/(\d{6})[^/]*N%C3%B3mina", ruta) or re.search(r"/(\d{6})_IMV", ruta)
                if m:
                    enlaces.setdefault(m.group(1), ruta)
        if not enlaces:
            raise RuntimeError("No se encontraron libros de nómina del IMV")
        return enlaces

    def _parse_imv(contenido: bytes, aaaamm: str):
        wb = openpyxl.load_workbook(io.BytesIO(contenido), read_only=True, data_only=True)
        filas = [list(f) for f in wb.worksheets[0].iter_rows(values_only=True)]
        titulo = " ".join(str(v) for f in filas[:2] for v in f if v)
        m = re.search(r"n[oó]mina de\s+([a-záéíóú]+)\s+(?:de\s+)?(\d{4})", titulo.lower())
        anio, mes = (int(m.group(2)), _MESES[m.group(1)]) if m else (int(aaaamm[:4]), int(aaaamm[4:]))
        # cabeceras: fila con «PROVINCIAS» y la de debajo (subcolumnas)
        i_cab = next(i for i, f in enumerate(filas) if any(_norm(v) == "provincias" for v in f))
        cab, sub = filas[i_cab], filas[i_cab + 1]
        col = {}
        for j, v in enumerate(cab):
            t = _norm(v)
            if t.startswith("numerodeprestaciones"):
                col["prestaciones"] = j
            elif t.startswith("hogaresconcapi") or t.startswith("prestacionesconapi"):
                col["hogares_capi"] = j
            elif t.startswith("numerodebeneficiarios"):
                col["beneficiarios"] = j
            elif t.startswith("tipodebeneficiarios"):
                col["beneficiarios_adultos"] = j
                col["beneficiarios_menores"] = j + 1
            elif t.startswith("sexodeltitular"):
                col["titulares_mujeres"] = j
            elif t.startswith("importebrutodelasnominas"):
                col["importe_bruto_eur"] = j
            elif t.startswith("cuantiamediamensualporhogar"):
                col["cuantia_media_hogar_eur"] = j
        if "beneficiarios_menores" in col and _norm(sub[col["beneficiarios_menores"]]) != "menores":
            col.pop("beneficiarios_menores"), col.pop("beneficiarios_adultos")
        vistos = set()
        for f in filas[i_cab + 2:]:
            nombre = f[1] if f[0] is None and f[1] not in (None, "", "Total") else f[0]
            if nombre is None or _num(f[col["prestaciones"]]) is None:
                continue
            for nivel, cod in _territorios(nombre):
                if (nivel, cod) in vistos:
                    continue
                vistos.add((nivel, cod))
                fila = {"anio": anio, "mes": mes, "nivel": nivel, "cod": cod, "nombre_fuente": str(nombre).strip()}
                for clave, j in col.items():
                    fila[clave] = _num(f[j])
                yield fila

    @dlt.resource(name="proteccion_imv_nomina", write_disposition="replace")
    def imv_nomina():
        enlaces = _libros_imv()
        ultimo = max(enlaces)
        for aaaamm, ruta in sorted(enlaces.items()):
            contenido = _cacheado(ruta, f"imv_nomina_{aaaamm}.xlsx", fijo=aaaamm != ultimo)
            yield from _parse_imv(contenido, aaaamm)

    # --- 3. Prestaciones por desempleo (PRD) ---------------------------------
    def _enlaces_prd():
        texto = html.unescape(_get(PRD_PAGINA).decode("utf-8", "ignore"))
        enlaces = re.findall(r'href="(https://www\.mites\.gob\.es/estadisticas/PRD/[^"]+?\.xlsx?)"[^>]*>\s*'
                             r'([A-Za-z]+)\s+(\d{4})\s*<', texto)
        libros = {}
        for url, mes, anio in enlaces:
            if "sin_RDL" in url or mes.lower() not in _MESES:
                continue
            libros.setdefault((int(anio), _MESES[mes.lower()]), url)
        return libros

    def _parse_evolucion(contenido: bytes):
        """PRD-E1 y PRD-E2: filas anuales (año) y mensuales (año: + meses)."""
        e1_cols = ["beneficiarios_total", "contributivo_total", "contributiva", "contributiva_agrarios",
                   "asistencial_total", "subsidio", "renta_agraria", "subsidio_agrarios", "rai", "pae",
                   "tasa_cobertura_pct"]
        e2_cols = ["gasto_total_miles", "gasto_contributivo_miles", "gasto_asistencial_miles",
                   "gasto_subsidio_miles", "gasto_subsidio_agrarios_miles", "gasto_rai_miles",
                   "gasto_pae_miles", "cuantia_media_contributiva_eur"]
        datos = {}
        for hoja, columnas in (("PRD-E1", e1_cols), ("PRD-E2", e2_cols)):
            anio_bloque = None
            for f in _filas_libro(contenido, hoja):
                etiqueta = str(f[0] if f[0] is not None else "").strip()
                if isinstance(f[0], float):
                    etiqueta = str(int(f[0]))
                if re.fullmatch(r"\d{4}:?\s*", etiqueta) and etiqueta.strip().endswith(":"):
                    anio_bloque = int(etiqueta[:4])
                    continue
                valores = [_num(v) for v in f[1:1 + len(columnas)]]
                if valores[0] is None:
                    continue
                if re.fullmatch(r"\d{4}", etiqueta):
                    clave = (int(etiqueta), None)
                elif etiqueta.lower() in _MESES and anio_bloque:
                    clave = (anio_bloque, _MESES[etiqueta.lower()])
                else:
                    continue
                fila = datos.setdefault(clave, {"anio": clave[0], "mes": clave[1]})
                fila.update(dict(zip(columnas, valores)))
        return list(datos.values())

    @dlt.resource(name="proteccion_desempleo_evolucion", write_disposition="replace")
    def desempleo_evolucion():
        libros = _enlaces_prd()
        ultimo = max(libros)
        filas = {}
        historico = _cacheado(PRD_HISTORICO, "prd_12_19.xls", fijo=True)
        for f in _parse_evolucion(historico):
            filas[(f["anio"], f["mes"])] = f
        reciente = _cacheado(libros[ultimo], f"prd_{ultimo[0]}{ultimo[1]:02d}{Path(libros[ultimo]).suffix}")
        for f in _parse_evolucion(reciente):
            filas[(f["anio"], f["mes"])] = f  # el libro reciente manda (datos revisados)
        for f in filas.values():
            f["libro"] = f"{ultimo[0]}-{ultimo[1]:02d}"
            yield f

    @dlt.resource(name="proteccion_desempleo_territorio", write_disposition="replace")
    def desempleo_territorio():
        libros = _enlaces_prd()
        ultimo = max(libros)
        elegidos = sorted(k for k in libros if (k[1] == 12 and k[0] >= 2015) or k == ultimo)
        columnas = ["beneficiarios_total", "contributivo_total", "contributiva", "contributiva_agrarios",
                    "asistencial_total", "subsidio", "renta_agraria", "subsidio_agrarios", "rai"]
        for anio, mes in elegidos:
            url = libros[(anio, mes)]
            contenido = _cacheado(url, f"prd_{anio}{mes:02d}{Path(url).suffix}", fijo=(anio, mes) != ultimo)
            vistos = set()
            for f in _filas_libro(contenido, "PRD-7"):
                nombre = f[0]
                valores = [_num(v) for v in f[1:1 + len(columnas)]]
                if not nombre or valores[0] is None:
                    continue
                for nivel, cod in _territorios(nombre):
                    if (nivel, cod) in vistos:
                        continue
                    vistos.add((nivel, cod))
                    yield {"anio": anio, "mes": mes, "nivel": nivel, "cod": cod,
                           "nombre_fuente": str(nombre).strip(), **dict(zip(columnas, valores))}

    # --- 4. Pensiones no contributivas (Anuario, capítulo PNC) ---------------
    def _anuario_pnc(anio: int) -> bytes:
        for ext in ("xlsx", "xls"):
            try:
                datos = _cacheado(ANUARIO_PNC.format(anio=anio, ext=ext), f"pnc_anuario_{anio}.{ext}", fijo=True)
            except requests.HTTPError:
                continue
            if datos[:4] in (b"PK\x03\x04", b"\xd0\xcf\x11\xe0"):
                return datos
            (CACHE / f"pnc_anuario_{anio}.{ext}").unlink(missing_ok=True)
        raise RuntimeError(f"No se encontró el anuario PNC {anio}")

    @dlt.resource(name="proteccion_pnc_territorio", write_disposition="replace")
    def pnc_territorio():
        anio_actual = time.localtime().tm_year
        for anuario in range(2014, anio_actual + 1, 2):
            try:
                contenido = _anuario_pnc(anuario)
            except RuntimeError:
                log.warning("Anuario PNC %s no disponible", anuario)
                continue
            anios = (anuario - 1, anuario)
            # PNC-12: total (ambos, varones, mujeres) x 2 años, invalidez, jubilación
            def _clave(nombre):
                return _norm(re.sub(r"\(\d\)", "", str(nombre)))

            benef = {}
            for f in _filas_libro(contenido, "PNC-12"):
                nums = [_num(v) for v in f[1:] if _num(v) is not None]
                if not f[0] or len(nums) < 18 or isinstance(f[0], (int, float)):
                    continue
                benef[str(f[0]).strip()] = nums
            importe = {}
            for f in _filas_libro(contenido, "PNC-15"):
                nums = [_num(v) for v in f[1:] if _num(v) is not None]
                if not f[0] or len(nums) < 6 or isinstance(f[0], (int, float)):
                    continue
                importe[_clave(f[0])] = nums
            vistos = set()
            for nombre, n in benef.items():
                imp = importe.get(_clave(nombre))
                for nivel, cod in _territorios(re.sub(r"\(\d\)", "", nombre)):
                    if (nivel, cod) in vistos:
                        continue
                    vistos.add((nivel, cod))
                    for k, anio in enumerate(anios):
                        yield {"anio": anio, "anuario": anuario, "nivel": nivel, "cod": cod,
                               "nombre_fuente": nombre,
                               "beneficiarios": n[k], "beneficiarios_hombres": n[2 + k],
                               "beneficiarios_mujeres": n[4 + k],
                               "beneficiarios_invalidez": n[6 + k], "beneficiarios_jubilacion": n[12 + k],
                               "importe_mensual_eur": imp[k] if imp else None,
                               "importe_mensual_invalidez_eur": imp[2 + k] if imp else None,
                               "importe_mensual_jubilacion_eur": imp[4 + k] if imp else None}

    # --- 5. Rentas mínimas autonómicas (informe anual) -----------------------
    def _informes_rmi():
        texto = _get(RMI_PAGINA).decode("utf-8", "ignore")
        informes = {}
        for url in re.findall(r'href="(https://www\.dsca\.gob\.es/sites/default/files/derechos-sociales/[^"]+?\.pdf)"', texto):
            m = re.search(r"RRMM_?(\d{4})", url) or re.search(r"RRMM_?(\d{2})\.pdf", url)
            if m:
                anio = int(m.group(1)) if len(m.group(1)) == 4 else 2000 + int(m.group(1))
                informes.setdefault(anio, url)
        return informes

    def _pdf(url: str, anio: int):
        import pdfplumber
        return pdfplumber.open(io.BytesIO(_cacheado(url, f"rmi_informe_{anio}.pdf", fijo=True)))

    @dlt.resource(name="proteccion_rmi_ccaa", write_disposition="replace")
    def rmi_ccaa():
        for anio, url in sorted(_informes_rmi().items()):
            if anio < 2024:
                continue  # maquetación distinta: ver docstring
            pdf = _pdf(url, anio)
            # el índice también nombra el cuadro: se exige que la página traiga datos
            pagina = next((p for p in pdf.pages if "CUADRO 2.1" in (p.extract_text() or "")
                           and "TITULARES" in (p.extract_text() or "").upper()
                           and "ANDALUC" in (p.extract_text() or "").upper()), None)
            if pagina is None:
                log.warning("Informe RMI %s sin cuadro 2.1", anio)
                continue
            pendiente = None
            vistos = set()
            for tabla in pagina.extract_tables():
                for f in tabla:
                    nombre = (f[0] or "").replace("\n", " ").strip()
                    nums = [_num(v) for v in f[1:7]]
                    if nums[2] is not None:  # fila con datos (titulares)
                        if nombre:
                            pendiente = None
                            filas = [(nombre, nums)]
                        else:
                            pendiente = nums
                            continue
                    elif nombre and pendiente is not None:
                        filas = [(nombre, pendiente)]
                        pendiente = None
                    else:
                        continue
                    for nom, n in filas:
                        for nivel, cod in _territorios(nom):
                            if nivel == "provincia" or (nivel, cod) in vistos:
                                continue
                            vistos.add((nivel, cod))
                            yield {"anio": anio, "nivel": nivel, "cod": cod, "nombre_fuente": nom,
                                   "cuantia_basica_eur": n[0], "gasto_eur": n[1], "titulares": n[2],
                                   "perceptores": n[3]}

    @dlt.resource(name="proteccion_rmi_serie", write_disposition="replace")
    def rmi_serie():
        informes = _informes_rmi()
        anio = max(informes)
        pdf = _pdf(informes[anio], anio)
        for p in pdf.pages:
            texto = p.extract_text() or ""
            if "CUADRO 9" not in texto or not re.search(r"^2003\s", texto, re.M):
                continue
            for linea in texto.splitlines():
                m = re.match(r"^(20\d{2})\s+(.*)$", linea.strip())
                if not m:
                    continue
                trozos = [t for t in re.split(r"\s+", m.group(2).replace("€", " ")) if t and "%" not in t and t != "-"]
                nums = [_num(t) for t in trozos]
                nums = [x for x in nums if x is not None]
                if len(nums) < 6:
                    continue
                yield {"anio": int(m.group(1)), "informe": anio, "cuantia_minima_media_eur": nums[0],
                       "cuantia_maxima_media_eur": nums[1], "titulares": nums[2],
                       "dependientes": nums[3], "perceptores": nums[4], "gasto_eur": nums[5]}
            break

    # --- 6. INE ADRH: población bajo umbrales de la mediana -------------------
    @dlt.resource(name="proteccion_adrh_umbrales", write_disposition="replace")
    def adrh_umbrales():
        contenido = _cacheado(ADRH_UMBRALES, "adrh_53694.csv", horas=24 * 7)
        lector = csv.reader(codecs.iterdecode(io.BytesIO(contenido), "utf-8-sig"), delimiter=";")
        next(lector)
        for nacional, ccaa, provincia, isla, sexo, umbral, periodo, total in lector:
            if sexo.strip() != "Total" or isla.strip() or "debajo" not in umbral:
                continue
            if provincia.strip():
                nivel, etiqueta = "provincia", provincia
            elif ccaa.strip():
                nivel, etiqueta = "ccaa", ccaa
            else:
                nivel, etiqueta = "pais", nacional
            pct = re.search(r"(\d+)%", umbral)
            yield {"nivel": nivel, "nombre": etiqueta.strip(), "umbral_pct_mediana": int(pct.group(1)),
                   "anio": int(periodo), "pct": _num(total)}

    return [eurostat_funcion, eurostat_tipo, eurostat_pobreza, imv_nomina, desempleo_evolucion,
            desempleo_territorio, pnc_territorio, rmi_ccaa, rmi_serie, adrh_umbrales]
