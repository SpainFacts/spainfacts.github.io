"""Fuente dlt de afiliación a la Seguridad Social, contratos, ERTE, temporalidad y salario mínimo
(página /economia/afiliacion-y-contratos).

Seguridad Social (licencia: reutilización libre citando la fuente, aviso legal de seg-social.es).
Página de afiliados medios: https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST291
  Un libro por año «Afiliación AAAA.xlsx» (desde 2021; el de 2026 es «Afiliación 2026_CNAE25.xlsx», ya con la
  CNAE-2025). Cada libro trae hojas de datos planas con columnas PERIODO (aaaamm) y SALDOS (afiliados medios del
  mes). OJO: los nombres de las hojas cambiaron en 2025 y el orden de columnas también; se localizan por cabecera.
    afiliacion_sexo_edad        Tabla_1_5 (antes DATOS PEST4): sexo x tramo de edad x régimen x AUXILIAR
                                (SISTEMA / CUIDADORES NO PROF). Se suma el régimen.
    afiliacion_cnae             Tabla_2 (antes DATOS PEST2): división CNAE a 2 dígitos x régimen (General y
                                Autónomos, sin Mar ni Carbón) x sexo.
    afiliacion_cnae_nombres     nombres de las divisiones: hoja «2. CNAE A DOS DIGITOS (RG+RETA)» de cada libro
                                (código, nombre y sección; la sección solo aparece en la primera división).
    afiliacion_contrato_edad    Tabla_7 (antes DATOS PEST8): tipo de contrato x tramo de edad x sexo, solo Régimen
                                General (con sus sistemas especiales).
    afiliacion_contrato_prov    Tabla_9 (antes DATOS PEST9): provincia x tipo de contrato (suma de sexos), Régimen
                                General. En 2021 la primera columna está vacía (' ').
    afiliacion_desest           Medias_afi_desest (desde 2022): afiliados medios y desestacionalizados por gran
                                sector (agricultura, industria, construcción, servicios) y asalariados / no
                                asalariados. Cada libro trae solo los meses de su año: la serie desestacionalizada
                                de años pasados no se revisa al publicar uno nuevo.
  Afiliados extranjeros: .../EST290/EST292, libros «Afiliación Medios Extranjeros AAAA.xlsx» desde 2022.
    afiliacion_ext_pais         Tabla 3 (antes DATOS PEST15): nacionalidad (código numérico ISO 3166 y nombre de la
                                Seguridad Social, España incluida) x régimen x sexo; se suma el régimen.
    afiliacion_ext_prov         Tabla 1 (antes DATOS PEST9): provincia x sexo x UE / no UE x régimen; se suma el
                                régimen.
  ERTE: .../EST8/22bfb5ae-8eba-4c44-a258-93a26194e11b (libros «AAAAMMDD_ERTES PUBLICACIÓN ...xlsx»):
    afiliacion_erte             hoja DATOS_SR: trabajadores en ERTE el último día del mes por tipo de ERTE (o de
                                restricción en los de la COVID) y suspensión total / parcial. Marzo 2020 - marzo
                                2022 son los ERTE de la COVID; desde abril de 2022, los de los artículos 47 y 47 bis
                                del Estatuto de los Trabajadores. Si un mes sale en varios libros, vale el más
                                reciente.
  Las tablas por régimen (serie desde 2001) y por provincia ya las carga ingestion/pensiones.py
  (raw.ss_afiliados_regimen, raw.ss_afiliados_provincia): aquí no se repiten.

SEPE, datos abiertos (licencia: reutilización con cita de la fuente):
  https://sede.sepe.gob.es/es/portaltrabaja/resources/sede/datos_abiertos/datos/Contratos_por_municipios_<año>_csv.csv
    afiliacion_sepe_contratos   un CSV por año desde 2006 (latin-1, «;», dos filas de cabecera) con los contratos
                                registrados por municipio y mes: total, iniciales indefinidos / temporales y
                                convertidos en indefinidos por sexo, y por sector. Las cifras de 1 a 4 se publican
                                como «<5»: cuentan como 2 (mismo criterio que el paro registrado en mercado.py). Se
                                agrega a provincia x mes. El CSV se guarda comprimido en la caché. OJO: www.sepe.es
                                prohíbe en robots.txt descargar .xls/.pdf: no se usan sus tablas de contratos por
                                modalidad (fijos discontinuos, duración).

Ministerio de Trabajo, Boletín de Estadísticas Laborales (licencia: reutilización con cita):
  https://www.mites.gob.es/estadisticas/bel/SMI/smi1.xls
    afiliacion_smi              evolución del salario mínimo interprofesional desde 1980: fecha de efectos, norma,
                                euros/día, euros/mes y euros/año (este desde 1990). OJO: la columna de la norma
                                trae el año truncado en algunas filas («1326/198»): se guarda tal cual.

Banco Mundial (CC BY 4.0), indicador FP.CPI.TOTL (IPC de España, 2010 = 100, fuente FMI):
    afiliacion_ipc_historico    1979-2000, solo para enlazar hacia atrás el deflactor del INE (main.deflactor
                                empieza en 1996) y expresar el SMI de 1980-1995 en euros de hoy.

INE, API Tempus3 (licencia: reutilización con cita):
    afiliacion_ine_temp_privado 65195: asalariados del sector privado por sexo y tipo de contrato (miles y %),
                                trimestral desde 2002.
    afiliacion_ine_temp_publico 65196: ídem del sector público.
    afiliacion_ine_smi_tramos   28182 (Encuesta Anual de Estructura Salarial): % de trabajadores por tramos de
                                ganancia en múltiplos del SMI, por sexo y jornada, desde 2008.
    afiliacion_ine_ees_ccaa     28191 (EAES): ganancia bruta anual media y percentiles por sexo y comunidad.

Eurostat (licencia CC BY 4.0), todos los países:
    afiliacion_eu_smi           earn_mw_cur: salario mínimo mensual en euros, PPS y moneda nacional, semestral.
                                Eurostat lo expresa en 12 mensualidades (el SMI español de 14 pagas x 14 / 12).
    afiliacion_eu_temporalidad  lfsa_etpgan: asalariados temporales en % del total de asalariados (15-64 años),
                                total, nacionales y extranjeros, anual desde 1995.
OCDE (licencia CC BY 4.0), DSD_EARNINGS@MIN2AVE:
    afiliacion_ocde_kaitz       salario mínimo en % del salario medio y del mediano de los trabajadores a tiempo
                                completo, anual desde 1980 (España, Francia, Portugal, Países Bajos...;
                                Alemania desde 2015). Se prefiere a Eurostat earn_mw_avgr2 porque su serie
                                es más larga y cubre más países con el mismo criterio.
"""

import csv
import gzip
import html
import io
import logging
import re
import time
from datetime import date
from pathlib import Path

import dlt
import openpyxl
import requests
import xlrd

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

CACHE = Path(__file__).resolve().parent.parent / "data" / "afiliacion_cache"
CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}

SS = "https://www.seg-social.es"
EST = "/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas"
PAG_AFILIACION = EST + "/EST8/EST10/EST290/EST291"
PAG_EXTRANJEROS = EST + "/EST8/EST10/EST290/EST292"
PAG_ERTE = EST + "/EST8/22bfb5ae-8eba-4c44-a258-93a26194e11b"
SEPE = "https://sede.sepe.gob.es/es/portaltrabaja/resources/sede/datos_abiertos/datos/Contratos_por_municipios_{}_csv.csv"
SEPE_DESDE = 2006
SMI_BEL = "https://www.mites.gob.es/estadisticas/bel/SMI/smi1.xls"
BANCO_MUNDIAL = "https://api.worldbank.org/v2/country/ESP/indicator/FP.CPI.TOTL?format=json&per_page=200&date=1979:2000"
INE = "https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/"
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
OCDE = ("https://sdmx.oecd.org/public/rest/data/OECD.ELS.SAE,DSD_EARNINGS@MIN2AVE,/all"
        "?startPeriod=1980&dimensionAtObservation=AllDimensions&format=csvfilewithlabels")

_sesion = requests.Session()


def _get(url: str, intentos: int = 4, timeout: int = 300) -> requests.Response:
    url = url if url.startswith("http") else SS + url
    for i in range(intentos):
        try:
            r = _sesion.get(url, headers=CABECERAS, timeout=timeout)
            if r.status_code == 404:
                return r
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("afiliacion: reintento %s (%s)", url[:100], e)
            time.sleep(5 * (i + 1))


def _cache(nombre: str, url: str, dias: float = 7, comprimir: bool = False) -> bytes | None:
    """Descarga con caché en data/afiliacion_cache. Se renueva si tiene más de `dias` días."""
    CACHE.mkdir(parents=True, exist_ok=True)
    ruta = CACHE / (nombre + (".gz" if comprimir else ""))
    if ruta.exists() and (time.time() - ruta.stat().st_mtime) < dias * 86400:
        datos = ruta.read_bytes()
        return gzip.decompress(datos) if comprimir else datos
    r = _get(url)
    if r.status_code == 404:
        return None
    ruta.write_bytes(gzip.compress(r.content) if comprimir else r.content)
    return r.content


def _enlaces(pagina: str):
    """(nombre de fichero, url) de los .xlsx/.xls enlazados en una página de la Seguridad Social."""
    texto = _get(pagina).text
    vistos = set()
    for m in re.finditer(r'href="(/wps/wcm/connect/wss/[^"]+?/([^/"?]+\.xlsx?)(?:\?[^"]*)?)"', texto, re.I):
        nombre = html.unescape(requests.utils.unquote(m.group(2).replace("+", " ")))
        if nombre not in vistos:
            vistos.add(nombre)
            yield nombre, html.unescape(m.group(1))


def _libro(nombre: str, url: str, dias: float):
    datos = _cache(re.sub(r"[^\w.-]+", "_", nombre), url, dias)
    return openpyxl.load_workbook(io.BytesIO(datos), read_only=True, data_only=True)


def _dias_cache(anio: int) -> float:
    # el libro del año en curso (y del anterior, que se revisa a principios de año) cambia cada mes
    return 1 if anio >= date.today().year - 1 else 365


def _hoja(wb, nombres):
    return next((wb[h] for h in nombres if h in wb.sheetnames), None)


def _filas(ws):
    """Itera diccionarios {cabecera en mayúsculas: valor} de una hoja de datos plana."""
    filas = ws.iter_rows(values_only=True)
    cab = [str(x or "").strip().upper() for x in next(filas)]
    for f in filas:
        if f is None or all(v is None for v in f):
            continue
        yield {c: v for c, v in zip(cab, f) if c}


def _periodo(valor):
    p = str(valor or "").strip()[:6]
    if len(p) == 6 and p.isdigit():
        return int(p[:4]), int(p[4:6])
    return None


def _num(v):
    return float(v) if isinstance(v, (int, float)) else None


def _sexo(v) -> str:
    t = str(v or "").strip().lower()
    return "Mujeres" if t.startswith("mujer") else "Hombres" if t.startswith("var") else "No consta"


def _regimen(v) -> str:
    t = str(v or "").upper()
    if "AUTONOM" in t:
        return "Autónomos"
    if "MAR" in t:
        return "Mar"
    if "CARBON" in t:
        return "Minería del carbón"
    return "General"


def _libros_afiliacion():
    for nombre, url in _enlaces(PAG_AFILIACION):
        m = re.search(r"afiliaci.n\s*(20\d\d)", nombre, re.I)
        if m:
            anio = int(m.group(1))
            yield anio, nombre, _libro(f"afiliacion_{anio}.xlsx", url, _dias_cache(anio))


def _libros_extranjeros():
    for nombre, url in _enlaces(PAG_EXTRANJEROS):
        m = re.search(r"extranjeros\s*(20\d\d)", nombre, re.I)
        if m:
            anio = int(m.group(1))
            yield anio, nombre, _libro(f"extranjeros_{anio}.xlsx", url, _dias_cache(anio))


def _ine(tabla: str):
    r = _get(INE + tabla, timeout=300)
    for serie in r.json():
        for punto in serie.get("Data", []):
            yield {"cod_serie": serie.get("COD"), "serie": serie.get("Nombre"), "fecha": punto.get("Fecha"),
                   "anyo": punto.get("Anyo"), "periodo": punto.get("FK_Periodo"), "valor": _num(punto.get("Valor")),
                   "secreto": punto.get("Secreto")}


def _eurostat(consulta: str):
    r = _get(EUROSTAT + consulta + "&format=JSON&lang=EN")
    return r.json()


@dlt.source(name="afiliacion")
def afiliacion():
    libros = None

    def _libros():
        nonlocal libros
        if libros is None:
            libros = list(_libros_afiliacion())
        return libros

    @dlt.resource(name="afiliacion_sexo_edad", write_disposition="replace")
    def sexo_edad():
        for anio, nombre, wb in _libros():
            ws = _hoja(wb, ["Tabla_1_5", "DATOS PEST4"])
            suma = {}
            for f in _filas(ws):
                p = _periodo(f.get("PERIODO"))
                v = _num(f.get("SALDOS"))
                if not p or v is None:
                    continue
                tipo = "Cuidadores no profesionales" if "CUIDADOR" in str(f.get("AUXILIAR")).upper() else "Sistema"
                clave = p + (_sexo(f.get("DESCRIPCION_SEXO")), str(f.get("TRAMOEDAD")).strip(), tipo)
                suma[clave] = suma.get(clave, 0.0) + v
            for (a, m, sexo, edad, tipo), v in suma.items():
                yield {"anio": a, "mes": m, "sexo": sexo, "tramo_edad": edad, "tipo": tipo, "afiliados": v,
                       "fichero": nombre}

    @dlt.resource(name="afiliacion_cnae", write_disposition="replace")
    def cnae():
        for anio, nombre, wb in _libros():
            ws = _hoja(wb, ["Tabla_2", "DATOS PEST2"])
            version = "CNAE-2025" if "CNAE25" in nombre.upper() else "CNAE-2009"
            suma = {}
            for f in _filas(ws):
                p = _periodo(f.get("PERIODO"))
                v = _num(f.get("SALDOS"))
                cod = f.get("CNAE_25", f.get("CNAE_09"))
                if not p or v is None or cod is None:
                    continue
                cod = str(cod).strip().zfill(2)
                clave = p + (cod, _regimen(f.get("DESREGIMEN")), _sexo(f.get("DESCRIPCION_SEXO")))
                suma[clave] = suma.get(clave, 0.0) + v
            for (a, m, cod, reg, sexo), v in suma.items():
                yield {"anio": a, "mes": m, "cnae": version, "division": cod, "regimen": reg, "sexo": sexo,
                       "afiliados": v, "fichero": nombre}

    @dlt.resource(name="afiliacion_cnae_nombres", write_disposition="replace", primary_key=("cnae", "division"))
    def cnae_nombres():
        vistos = set()
        for anio, nombre, wb in _libros():
            version = "CNAE-2025" if "CNAE25" in nombre.upper() else "CNAE-2009"
            ws = next((wb[h] for h in wb.sheetnames if h.startswith("2. CNAE")), None)
            if ws is None:
                continue
            seccion = None
            for f in ws.iter_rows(values_only=True):
                v = [x for x in f if x is not None]
                if len(v) < 3:
                    continue
                if isinstance(v[0], str) and re.fullmatch(r"[A-V]", v[0].strip()) and isinstance(v[1], str) \
                        and re.fullmatch(r"\d\d", v[1].strip()):
                    seccion, v = v[0].strip(), v[1:]
                if isinstance(v[0], str) and re.fullmatch(r"\d\d", v[0].strip()) and isinstance(v[1], str):
                    clave = (version, v[0].strip())
                    if clave not in vistos:
                        vistos.add(clave)
                        yield {"cnae": version, "division": v[0].strip(), "seccion": seccion,
                               "nombre": v[1].strip().rstrip(".")}

    @dlt.resource(name="afiliacion_contrato_edad", write_disposition="replace")
    def contrato_edad():
        for anio, nombre, wb in _libros():
            ws = _hoja(wb, ["Tabla_7", "DATOS PEST8"])
            suma = {}
            for f in _filas(ws):
                p = _periodo(f.get("PERIODO"))
                v = _num(f.get("SALDOS"))
                if not p or v is None:
                    continue
                clave = p + (str(f.get("CONTRATO")).strip(), str(f.get("TRAMOEDAD")).strip(),
                             _sexo(f.get("DESCRIPCION_SEXO")))
                suma[clave] = suma.get(clave, 0.0) + v
            for (a, m, contrato, edad, sexo), v in suma.items():
                yield {"anio": a, "mes": m, "contrato": contrato, "tramo_edad": edad, "sexo": sexo,
                       "afiliados": v, "fichero": nombre}

    @dlt.resource(name="afiliacion_contrato_prov", write_disposition="replace")
    def contrato_prov():
        for anio, nombre, wb in _libros():
            ws = _hoja(wb, ["Tabla_9", "DATOS PEST9"])
            suma = {}
            for f in _filas(ws):
                p = _periodo(f.get("PERIODO"))
                v = _num(f.get("SALDOS"))
                prov = f.get("PROVINCIA")
                if not p or v is None or not isinstance(prov, (int, float)):
                    continue
                clave = p + (f"{int(prov):02d}", str(f.get("CONTRATO")).strip())
                suma[clave] = suma.get(clave, 0.0) + v
            for (a, m, prov, contrato), v in suma.items():
                yield {"anio": a, "mes": m, "cod_prov": prov, "contrato": contrato, "afiliados": v,
                       "fichero": nombre}

    @dlt.resource(name="afiliacion_desest", write_disposition="replace")
    def desest():
        for anio, nombre, wb in _libros():
            ws = _hoja(wb, ["Medias_afi_desest"])
            if ws is None:
                continue
            for f in _filas(ws):
                p = _periodo(f.get("PERIODO"))
                sector = f.get("SECTOR")
                if not p or sector in (None, "None") or _num(f.get("SALDOS")) is None:
                    continue
                yield {"anio": p[0], "mes": p[1], "sector": str(sector).strip(),
                       "asalariados": str(f.get("ASALARIADOS")).strip(),
                       "afiliados": _num(f.get("SALDOS")),
                       "afiliados_desest": _num(f.get("DESESTACIONALIZADO_ASA")), "fichero": nombre}

    @dlt.resource(name="afiliacion_ext_pais", write_disposition="replace")
    def ext_pais():
        for anio, nombre, wb in _libros_extranjeros():
            ws = _hoja(wb, ["Tabla 3", "DATOS PEST15"])
            suma, nombres = {}, {}
            for f in _filas(ws):
                p = _periodo(f.get("PERIODO"))
                v = _num(f.get("SALDOS"))
                cod = f.get("CODIGO_ACT")
                if not p or v is None or not isinstance(cod, (int, float)):
                    continue
                cod = int(cod)
                nombres[cod] = str(f.get("DENOMINACION_ACTUAL") or "").strip()
                clave = p + (cod, _sexo(f.get("DESCRIPCION_SEXO")))
                suma[clave] = suma.get(clave, 0.0) + v
            for (a, m, cod, sexo), v in suma.items():
                yield {"anio": a, "mes": m, "cod_pais_num": cod, "pais_ss": nombres[cod], "sexo": sexo,
                       "afiliados": v, "fichero": nombre}

    @dlt.resource(name="afiliacion_ext_prov", write_disposition="replace")
    def ext_prov():
        for anio, nombre, wb in _libros_extranjeros():
            ws = _hoja(wb, ["Tabla 1", "DATOS PEST9"])
            suma = {}
            for f in _filas(ws):
                p = _periodo(f.get("PERIODO"))
                v = _num(f.get("SALDOS"))
                prov = f.get("PROVINCIA")
                if not p or v is None or not isinstance(prov, (int, float)):
                    continue
                origen = "Unión Europea" if str(f.get("CONTINENTE")).upper().startswith("UNION") else "Resto del mundo"
                clave = p + (f"{int(prov):02d}", _sexo(f.get("DESCRIPCION_SEXO")), origen)
                suma[clave] = suma.get(clave, 0.0) + v
            for (a, m, prov, sexo, origen), v in suma.items():
                yield {"anio": a, "mes": m, "cod_prov": prov, "sexo": sexo, "origen": origen, "afiliados": v,
                       "fichero": nombre}

    @dlt.resource(name="afiliacion_erte", write_disposition="replace")
    def erte():
        datos = {}
        # del libro más antiguo al más reciente: el más reciente sobrescribe
        for nombre, url in sorted(_enlaces(PAG_ERTE), key=lambda x: x[0][:8]):
            if not re.match(r"\d{8}", nombre):
                continue
            wb = _libro(f"erte_{nombre[:8]}.xlsx", url, 30)
            ws = _hoja(wb, ["DATOS_SR"])
            if ws is None:
                log.warning("afiliacion: %s sin hoja DATOS_SR", nombre)
                continue
            for f in _filas(ws):
                p = _periodo(f.get("PERIODO"))
                v = _num(f.get("COUNT"))
                if not p or v is None:
                    continue
                tipo = str(f.get("TIPO_ERTE", f.get("TIPO_RESTRICCION")) or "").strip()
                datos[p + (tipo, str(f.get("SUSPENSION")).strip().capitalize())] = (v, nombre)
        for (a, m, tipo, susp), (v, nombre) in datos.items():
            yield {"anio": a, "mes": m, "tipo_erte": tipo, "suspension": susp, "trabajadores": v,
                   "covid": (a, m) <= (2022, 3), "fichero": nombre}

    @dlt.resource(name="afiliacion_sepe_contratos", write_disposition="replace")
    def sepe_contratos():
        def n(t):
            t = (t or "").strip()
            if not t:
                return 0
            if t.startswith("<"):
                return 2
            return int(t.replace(".", ""))

        for anio in range(SEPE_DESDE, date.today().year + 1):
            contenido = _cache(f"sepe_contratos_{anio}.csv", SEPE.format(anio),
                               dias=_dias_cache(anio), comprimir=True)
            if contenido is None:
                log.info("SEPE contratos %s todavía no publicado", anio)
                continue
            suma = {}
            ocultos = {}
            for f in csv.reader(io.StringIO(contenido.decode("latin-1")), delimiter=";"):
                if len(f) < 19 or not f[0].strip().isdigit() or not f[4].strip().isdigit():
                    continue
                clave = (int(f[0][:4]), int(f[0][4:6]), f"{int(f[4]):02d}")
                vals = [n(x) for x in f[8:19]]
                acc = suma.setdefault(clave, [0] * 11)
                for i, x in enumerate(vals):
                    acc[i] += x
                ocultos[clave] = ocultos.get(clave, 0) + sum(1 for x in f[8:19] if x.strip().startswith("<"))
            log.info("SEPE contratos %s: %d provincia-mes", anio, len(suma))
            for (a, m, prov), v in suma.items():
                yield {"anio": a, "mes": m, "cod_prov": prov, "contratos": v[0],
                       "indefinidos_iniciales_hombres": v[1], "temporales_hombres": v[2],
                       "convertidos_hombres": v[3], "indefinidos_iniciales_mujeres": v[4],
                       "temporales_mujeres": v[5], "convertidos_mujeres": v[6], "agricultura": v[7],
                       "industria": v[8], "construccion": v[9], "servicios": v[10],
                       "celdas_ocultas": ocultos[(a, m, prov)]}

    @dlt.resource(name="afiliacion_smi", write_disposition="replace")
    def smi():
        hoja = xlrd.open_workbook(file_contents=_cache("smi1.xls", SMI_BEL, 7)).sheet_by_index(0)
        romanos = {"I": 1, "II": 2, "III": 3, "IV": 4, "V": 5, "VI": 6, "VII": 7, "VIII": 8, "IX": 9, "X": 10,
                   "XI": 11, "XII": 12}
        for i in range(hoja.nrows):
            f = hoja.row_values(i)
            m = re.fullmatch(r"(\d{1,2})-([IVX]+)-(\d{4})", str(f[0]).strip())
            if not m:
                continue
            # columnas: fecha, tipo de norma, número/año, nota, €/día, €/mes, €/año (desde 1990), incremento %,
            # temporeros (€/jornada), empleados de hogar (€/hora)
            dia, mes = f[4], f[5]
            if not isinstance(mes, float):
                continue
            anual = f[6] if isinstance(f[6], float) else None
            yield {"fecha_efectos": date(int(m.group(3)), romanos[m.group(2)], int(m.group(1))),
                   "norma": (str(f[1]).strip() + " " + str(f[2]).strip()).strip(),
                   "smi_dia": dia, "smi_mes": mes, "smi_anual": anual,
                   "incremento_pct": f[7] if isinstance(f[7], float) else None,
                   "smi_temporeros_dia": f[8] if isinstance(f[8], float) else None,
                   "smi_hogar_hora": f[9] if isinstance(f[9], float) else None}

    @dlt.resource(name="afiliacion_ipc_historico", write_disposition="replace")
    def ipc_historico():
        datos = _get(BANCO_MUNDIAL).json()
        for d in datos[1]:
            if d.get("value") is not None:
                yield {"anio": int(d["date"]), "ipc_2010": float(d["value"])}

    def _ine_resource(nombre, tabla):
        @dlt.resource(name=nombre, write_disposition="replace")
        def filas():
            yield from _ine(tabla)
        return filas

    @dlt.resource(name="afiliacion_eu_smi", write_disposition="replace")
    def eu_smi():
        for c, v in parse_json_stat_series(_eurostat("earn_mw_cur?freq=S")):
            yield {"periodo": c["time"], "geo": c["geo"], "moneda": c["currency"], "valor": _num(v)}

    @dlt.resource(name="afiliacion_eu_temporalidad", write_disposition="replace")
    def eu_temporalidad():
        consulta = "lfsa_etpgan?sex=T&age=Y15-64&unit=PC&citizen=TOTAL&citizen=NAT&citizen=FOR"
        for c, v in parse_json_stat_series(_eurostat(consulta)):
            yield {"anio": int(c["time"]), "geo": c["geo"], "nacionalidad": c["citizen"], "valor_pct": _num(v)}

    @dlt.resource(name="afiliacion_ocde_kaitz", write_disposition="replace")
    def ocde_kaitz():
        texto = _get(OCDE).content.decode("utf-8-sig")
        for f in csv.DictReader(io.StringIO(texto)):
            if f.get("OBS_VALUE"):
                yield {"anio": int(f["TIME_PERIOD"]), "iso3": f["REF_AREA"], "pais_ocde": f["Reference area"],
                       "medida": f["AGGREGATION_OPERATION"], "valor_pct": float(f["OBS_VALUE"])}

    return [
        sexo_edad, cnae, cnae_nombres, contrato_edad, contrato_prov, desest, ext_pais, ext_prov, erte,
        sepe_contratos, smi, ipc_historico, eu_smi, eu_temporalidad, ocde_kaitz,
        _ine_resource("afiliacion_ine_temp_privado", "65195"),
        _ine_resource("afiliacion_ine_temp_publico", "65196"),
        _ine_resource("afiliacion_ine_smi_tramos", "28182"),
        _ine_resource("afiliacion_ine_ees_ccaa", "28191"),
    ]


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    from ingestion.destino import pipeline

    print(pipeline("afiliacion").run(afiliacion()))
