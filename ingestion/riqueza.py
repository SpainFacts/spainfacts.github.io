"""Fuente dlt de riqueza, ahorro y deuda de los hogares.

1) Encuesta Financiera de las Familias (EFF, Banco de España). La herramienta interactiva
   (https://app.bde.es/efs_www/) es una aplicación Dash detrás de un cortafuegos que
   rechaza las peticiones automáticas, así que NO se usa. Se leen los cuadros de los
   artículos de resultados de cada oleada (PDF), que publican la oleada nueva y las dos
   anteriores en euros del año de la oleada nueva:
     eff2005  Separata EFF 2007 (oleadas 2002 y 2005, euros de 2005)
              https://www.bde.es/f/webbde/SES/estadis/eff/Separata_EFF_2007.pdf
     eff2014  Boletín Económico 1/2017 (2008, 2011 y 2014, euros de 2014)
              .../ArticulosAnaliticos/2017/T1/fich/beaa1701-art2.pdf
     eff2017  Boletín Económico 4/2019 (2011, 2014 y 2017, euros de 2017)
              .../ArticulosAnaliticos/19/T4/descargar/Fich/be1904-art38.pdf
     eff2020  Boletín Económico 3/2022 (2014, 2017 y 2020, euros de 2020)
              .../ArticulosAnaliticos/22/T3/Fich/be2203-art21.pdf
     eff2024  Documento Ocasional 2610 (2020, 2022 y 2024, euros de 2024)
              .../DocumentosOcasionales/26/Fich/do2610.pdf
   Se leen:
     - Cuadro 1.A (renta) y 1.B (riqueza neta): % de hogares, mediana y media por
       características del hogar (percentil de renta y de riqueza, edad, situación laboral
       y educación del cabeza de familia, régimen de tenencia, miembros...).
     - Cuadros 3, 5 y 7, solo la fila «Todos los hogares» del panel «Porcentaje de hogares
       que poseen el activo / que tienen deudas pendientes».
   Trampas:
     - Algunos PDF separan los dígitos con espacios («2 0,1 3 5,5»): todas las cifras
       llevan exactamente un decimal, así que se quitan los espacios de la parte numérica
       y se cortan con la expresión -?\\d{1,3}(\\.\\d{3})*,\\d.
     - Las etiquetas llevan números («Entre 60 y 80»): se reconocen con una lista
       cerrada de límites para no comerse la primera cifra.
     - En la Separata de 2007 los cuadros 5 ponen la etiqueta a la derecha.
     - Una oleada aparece en varios artículos (con revisiones y en euros de otro año): el
       modelo dbt se queda con el artículo más reciente.
     - La renta de cada oleada es la del año anterior a la encuesta; la riqueza, la del
       momento de la entrevista. El BdE las da en euros del año de la oleada nueva.

2) Cuentas distributivas de la riqueza del BCE (Distributional Wealth Accounts, DWA),
   API SDMX https://data-api.ecb.europa.eu/service/data/DWA/...
   Trampa: el cortafuegos del BCE devuelve 400 («access blocked») si la clave lleva más
   de dos puntos seguidos (comodines): se piden las claves enteras con listas «+».
   Se cargan: reparto de la riqueza neta (5 % y 10 % más ricos, mitad inferior),
   coeficiente de Gini, media y mediana por hogar y riqueza por habitante por
   instrumento (vivienda, depósitos, acciones, fondos, pensiones, préstamos...), por país
   de la zona euro y trimestre desde 2009. UNIT_MULT=3 son miles.

3) Eurostat, indicadores clave de las cuentas de sectores:
     nasa_10_ki  anual: tasa de ahorro bruto (SRG_S14_S15), deuda/renta (DIR_S14_S15) y
                 activos financieros netos/renta (NFW_S14_S15) de hogares e ISFLSH.
     nasq_10_ki  trimestral, desestacionalizada (SCA): tasa de ahorro.

4) Tipos de interés (BCE):
     MIR  coste de financiación de los préstamos nuevos a hogares para vivienda
          (A2C.AM) en España, Alemania, Francia, Italia, Portugal y zona euro; en España,
          además, a tipo variable o fijado hasta un año (A2C.F) y a más de diez (A2C.P).
     FM   euríbor a 12 meses, media mensual (EURIBOR1YD_).

Licencias: Banco de España (reutilización con cita de la fuente), BCE (reutilización
libre con cita), Eurostat (CC BY 4.0).

Recursos (replace):
  riqueza_eff_cuadro1     oleada x artículo x cuadro (1A renta, 1B riqueza) x categoría x medida
  riqueza_eff_tenencia    oleada x artículo x tipo (real, financiero, deuda) x activo
  riqueza_dwa             trimestre x país x serie DWA
  riqueza_eurostat_anual  año x país x indicador (nasa_10_ki)
  riqueza_eurostat_trim   trimestre x país (nasq_10_ki, tasa de ahorro)
  riqueza_tipos_interes   mes x país x serie (MIR y euríbor)
"""

import csv
import io
import logging
import re
import time
import unicodedata
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}
CACHE = Path(__file__).resolve().parent.parent / "data" / "riqueza_cache"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
ECB = "https://data-api.ecb.europa.eu/service/data/"

_BDE = "https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/"
ARTICULOS = [
    ("eff2005", 2005, "https://www.bde.es/f/webbde/SES/estadis/eff/Separata_EFF_2007.pdf"),
    ("eff2014", 2014, _BDE + "2017/T1/fich/beaa1701-art2.pdf"),
    ("eff2017", 2017, _BDE + "19/T4/descargar/Fich/be1904-art38.pdf"),
    ("eff2020", 2020, _BDE + "22/T3/Fich/be2203-art21.pdf"),
    ("eff2024", 2024, "https://www.bde.es/f/webbe/SES/Secciones/Publicaciones/PublicacionesSeriadas/"
                      "DocumentosOcasionales/26/Fich/do2610.pdf"),
]

# Países de las DWA (las publica el BCE solo para la zona euro). I10 = zona euro actual.
DWA_AREAS = ["AT", "BE", "CY", "DE", "EE", "ES", "FI", "FR", "GR", "HR", "HU", "IE", "IT",
             "LT", "LU", "LV", "MT", "NL", "PT", "SI", "SK", "I10"]
DWA_INSTR = ["NWA", "NUN", "BW", "NUB", "F2M", "F3", "F5", "F51", "F511", "F51M", "F52",
             "F62_63", "F4B", "F4X", "F_NNA"]


def _get(url: str, intentos: int = 4, **kw) -> requests.Response:
    for i in range(intentos):
        try:
            r = requests.get(url, headers=CABECERAS, timeout=300, **kw)
            if r.status_code in (404,):
                return r
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("reintento %s (%s)", url, e)
            time.sleep(5 * (i + 1))


def _cacheado(nombre: str, url: str) -> bytes:
    ruta = CACHE / nombre
    if ruta.exists() and ruta.stat().st_size > 0:
        return ruta.read_bytes()
    ruta.parent.mkdir(parents=True, exist_ok=True)
    datos = _get(url).content
    ruta.write_bytes(datos)
    return datos


# ---------------------------------------------------------------------------
# EFF: lectura de los cuadros de los PDF

def _norm(texto: str) -> str:
    t = unicodedata.normalize("NFKD", texto or "").encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9,.()\-]", "", t)


_NUM = re.compile(r"-?\d{1,3}(?:\.\d{3})*,\d")
_LIM = r"(100|90|80|75|74|64|60|54|50|44|40|35|25|20)"
_ETIQUETA = re.compile(
    r"^(todosloshogares"
    r"|menorde(?:20|25|35)(?:a?n?os)?"
    r"|mayorde74(?:a?n?os)?"
    r"|entre(?:20|25|35|40|45|50|55|60|65|75|80|90)y" + _LIM + r"(?:a?n?os)?"
    r"|[a-z().]+?)(?=-?\d)"
)

_DIMENSIONES = [
    ("percentilderiquezaneta", "Percentil de riqueza neta"),
    ("percentilderenta", "Percentil de renta"),
    ("edaddelcabezadefamilia", "Edad del cabeza de familia"),
    ("situacionlaboraldelcabezadefamilia", "Situación laboral del cabeza de familia"),
    ("educaciondelcabezadefamilia", "Educación del cabeza de familia"),
    ("regimendetenenciadelaviviendaprincipal", "Régimen de tenencia de la vivienda principal"),
    ("numerodemiembrosdelhogartrabajando", "Miembros del hogar que trabajan"),
    ("numerodemiembrosdelhogar", "Miembros del hogar"),
]

_CATEGORIAS = {
    "todosloshogares": "Todos los hogares",
    "empleadoporcuentaajena": "Empleado por cuenta ajena",
    "empleadoporcuentapropia": "Empleado por cuenta propia",
    "jubilado": "Jubilado",
    "otrotipodeinactivooparado": "Otro inactivo o parado",
    "inferiorabachillerato": "Inferior a bachillerato",
    "bachillerato": "Bachillerato",
    "estudiosuniversitarios": "Estudios universitarios",
    "propiedad": "Propiedad",
    "otrosregimenesdetenencia": "Otros regímenes de tenencia",
    "ninguno": "Ninguno", "uno": "Uno", "dos": "Dos", "tres": "Tres", "cuatro": "Cuatro",
    "tresomas": "Tres o más", "cincoomas": "Cinco o más",
}


def _categoria(etq: str) -> str | None:
    m = re.fullmatch(r"menorde(\d+)(a?n?os)?", etq)
    if m:
        return f"Menor de {m.group(1)}" + (" años" if m.group(2) else "")
    m = re.fullmatch(r"mayorde(\d+)(a?n?os)?", etq)
    if m:
        return f"Mayor de {m.group(1)}" + (" años" if m.group(2) else "")
    m = re.fullmatch(r"entre(\d+)y(\d+)(a?n?os)?", etq)
    if m:
        return f"Entre {m.group(1)} y {m.group(2)}" + (" años" if m.group(3) else "")
    return _CATEGORIAS.get(etq)


def _paginas(pdf_bytes: bytes) -> list[str]:
    import pdfplumber

    with pdfplumber.open(io.BytesIO(pdf_bytes)) as pdf:
        return [(p.extract_text() or "") for p in pdf.pages]


def _oleadas(texto: str) -> list[int]:
    vistas = []
    for a in re.findall(r"EFF ?(\d{4})", texto):
        a = int(a)
        if 2002 <= a <= 2040 and a not in vistas:
            vistas.append(a)
    return vistas


def _parsear_cuadro1(texto: str, por_oleada: int) -> list[dict]:
    """Filas de los cuadros 1.A (3 columnas por oleada) y 1.B (2 columnas por oleada)."""
    lineas = texto.split("\n")
    cabecera = "\n".join(lineas[:8])
    oleadas = _oleadas(cabecera)
    medidas = ["pct_hogares", "mediana", "media"] if por_oleada == 3 else ["mediana", "media"]
    filas, dimension, orden = [], "Total", 0
    for linea in lineas:
        n = _norm(linea)
        if not n or n.startswith("("):
            continue
        dim = next((d for clave, d in _DIMENSIONES if n.startswith(clave) and not _NUM.search(n)), None)
        if dim:
            dimension = dim
            continue
        m = _ETIQUETA.match(n)
        if not m:
            continue
        cat = _categoria(m.group(1))
        if not cat:
            continue
        numeros = _NUM.findall(n[m.end():])
        if len(numeros) != por_oleada * len(oleadas):
            log.warning("fila con %s cifras (esperadas %s): %s", len(numeros), por_oleada * len(oleadas), linea)
            continue
        if cat == "Todos los hogares":
            dimension = "Total"
        orden += 1
        for i, ola in enumerate(oleadas):
            for j, medida in enumerate(medidas):
                v = numeros[i * por_oleada + j]
                filas.append({
                    "oleada": ola, "dimension": dimension, "categoria": cat, "orden": orden,
                    "medida": medida, "valor": float(v.replace(".", "").replace(",", ".")),
                })
    return filas


_TENENCIA_COLUMNAS = {
    ("real", 6): ["vivienda_principal", "otras_propiedades", "negocios", "joyas_arte",
                  "algun_activo_real", "algun_activo"],
    ("financiero", 9): ["cuentas_pagos", "cuentas_no_pagos", "acciones_cotizadas", "fondos_inversion",
                        "renta_fija", "pensiones_seguros", "acciones_no_cotizadas",
                        "otros_financieros", "algun_activo_financiero"],
    ("financiero", 5): ["cuentas_pagos", "cuentas_no_pagos", "acciones_cotizadas", "fondos_inversion",
                        "renta_fija"],
    ("financiero", 4): ["pensiones_seguros", "acciones_no_cotizadas", "otros_financieros",
                        "algun_activo_financiero"],
}


def _parsear_tenencia(texto: str) -> list[dict]:
    n_todo = _norm(texto.replace("\n", " "))
    if "poseenelactivo" in n_todo:
        # la Separata de 2007 no repite el título en la segunda mitad del cuadro 5
        tipo = ("real" if "activosreales" in n_todo else
                "financiero" if ("activosfinancieros" in n_todo or "planesdepensiones" in n_todo) else None)
    elif "tienendeudaspendientes" in n_todo:
        tipo = "deuda"
    else:
        return []
    if tipo is None:
        return []
    lineas = texto.split("\n")
    k = next((i for i, l in enumerate(lineas) if "porcentajedehogaresque" in _norm(l)), None)
    if k is None:
        return []
    oleadas = _oleadas("\n".join(lineas[:k]))
    if not oleadas:
        return []
    fila = next((l for l in lineas[k + 1:k + 4] if "todosloshogares" in _norm(l)), None)
    if fila is None:
        return []
    numeros = [float(v.replace(".", "").replace(",", "."))
               for v in _NUM.findall(_norm(fila).replace("todosloshogares", ""))]
    if tipo == "deuda":
        if len(numeros) < 7:
            return []
        valores = {"vivienda_principal": numeros[0], "otras_propiedades": numeros[2],
                   "credito_personal": numeros[4], "alguna_deuda": numeros[-1]}
    else:
        cols = _TENENCIA_COLUMNAS.get((tipo, len(numeros)))
        if not cols:
            log.warning("tenencia %s con %s cifras: %s", tipo, len(numeros), fila)
            return []
        valores = dict(zip(cols, numeros))
    return [{"oleada": oleadas[0], "tipo": tipo, "activo": a, "hogares_pct": v} for a, v in valores.items()]


# ---------------------------------------------------------------------------
# BCE (SDMX en CSV)

def _ecb_csv(flujo: str, clave: str, nombre_cache: str) -> list[dict]:
    if "..." in clave:
        raise ValueError("el cortafuegos del BCE bloquea claves con muchos comodines: " + clave)
    url = f"{ECB}{flujo}/{clave}?format=csvdata"
    ruta = CACHE / nombre_cache
    r = _get(url)
    if r.status_code == 404:
        return []
    ruta.parent.mkdir(parents=True, exist_ok=True)
    ruta.write_bytes(r.content)
    return list(csv.DictReader(io.StringIO(r.content.decode("utf-8-sig"))))


def _eurostat(dataset: str, consulta: str) -> dict:
    return _get(f"{EUROSTAT}{dataset}?{consulta}&format=JSON&lang=EN").json()


@dlt.source(name="riqueza")
def riqueza():
    @dlt.resource(name="riqueza_eff_cuadro1", write_disposition="replace")
    def eff_cuadro1():
        for articulo, anio_euros, url in ARTICULOS:
            paginas = _paginas(_cacheado(f"eff/{articulo}.pdf", url))
            for texto in paginas:
                cab = _norm(" ".join(texto.split("\n")[:4]))
                if "cuadro1.a" in cab and "rentadeloshogares" in cab:
                    cuadro, por = "1A", 3
                elif "cuadro1.b" in cab and "riquezanetadeloshogares" in cab:
                    cuadro, por = "1B", 2
                else:
                    continue
                for f in _parsear_cuadro1(texto, por):
                    yield {**f, "cuadro": cuadro, "articulo": articulo, "anio_euros": anio_euros}

    @dlt.resource(name="riqueza_eff_tenencia", write_disposition="replace")
    def eff_tenencia():
        vistos = set()
        for articulo, anio_euros, url in ARTICULOS:
            for texto in _paginas(_cacheado(f"eff/{articulo}.pdf", url)):
                for f in _parsear_tenencia(texto):
                    clave = (articulo, f["oleada"], f["tipo"], f["activo"])
                    if clave in vistos:
                        continue
                    vistos.add(clave)
                    yield {**f, "articulo": articulo, "anio_euros": anio_euros}

    @dlt.resource(name="riqueza_dwa", write_disposition="replace")
    def dwa():
        areas = "+".join(DWA_AREAS)
        consultas = [
            ("reparto", f"Q.{areas}.S14._Z._Z.NWA.B50+T10+T5+_Z.PT+GI.S.N"),
            ("hogar", f"Q.{areas}.S14.N.LE.NWA._Z.EUR_MN+EUR_MD.S.N"),
            ("habitante", f"Q.{areas}.S14.A+L+N.LE.{'+'.join(DWA_INSTR)}._Z.EUR_R_POP.S.N"),
        ]
        for nombre, clave in consultas:
            for r in _ecb_csv("DWA", clave, f"dwa_{nombre}.csv"):
                if r.get("OBS_VALUE") in (None, "", "NaN"):
                    continue
                mult = int(r.get("UNIT_MULT") or 0)
                yield {
                    "clave": r["KEY"], "periodo": r["TIME_PERIOD"], "area": r["REF_AREA"],
                    "lado": r["ACCOUNT_ENTRY"], "instrumento": r["INSTR_ASSET"], "grupo": r["DWA_GRP"],
                    "unidad": r["UNIT_MEASURE"], "valor": float(r["OBS_VALUE"]) * 10 ** mult,
                    "estado": r.get("OBS_STATUS"),
                }

    @dlt.resource(name="riqueza_eurostat_anual", write_disposition="replace")
    def eurostat_anual():
        datos = _eurostat("nasa_10_ki", "na_item=SRG_S14_S15&na_item=DIR_S14_S15&na_item=NFW_S14_S15"
                                        "&sector=S14_S15&unit=PC")
        for c, v in parse_json_stat_series(datos):
            if v is None:
                continue
            yield {"geo": c["geo"], "anio": int(c["time"]), "indicador": c["na_item"], "valor": float(v)}

    @dlt.resource(name="riqueza_eurostat_trim", write_disposition="replace")
    def eurostat_trim():
        datos = _eurostat("nasq_10_ki", "na_item=SRG_S14_S15&sector=S14_S15&unit=PC&s_adj=SCA")
        for c, v in parse_json_stat_series(datos):
            if v is None:
                continue
            yield {"geo": c["geo"], "periodo": c["time"], "indicador": c["na_item"], "valor": float(v)}

    @dlt.resource(name="riqueza_tipos_interes", write_disposition="replace")
    def tipos():
        series = [
            ("MIR", "M.ES+DE+FR+IT+PT+U2.B.A2C.AM.R.A.2250.EUR.N", "hipotecas_coste"),
            ("MIR", "M.ES.B.A2C.F.R.A.2250.EUR.N", "hipotecas_variable"),
            ("MIR", "M.ES.B.A2C.P.R.A.2250.EUR.N", "hipotecas_fijo_10"),
            ("FM", "M.U2.EUR.RT.MM.EURIBOR1YD_.HSTA", "euribor_12m"),
        ]
        for flujo, clave, serie in series:
            for r in _ecb_csv(flujo, clave, f"{serie}.csv"):
                if r.get("OBS_VALUE") in (None, "", "NaN"):
                    continue
                yield {"serie": serie, "area": r["REF_AREA"], "periodo": r["TIME_PERIOD"],
                       "valor": float(r["OBS_VALUE"]), "clave": r["KEY"]}

    return eff_cuadro1, eff_tenencia, dwa, eurostat_anual, eurostat_trim, tipos
