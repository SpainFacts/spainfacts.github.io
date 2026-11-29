"""Fuente dlt de igualdad entre mujeres y hombres y de violencia de género.

Páginas: /sociedad/igualdad-de-genero y /sociedad/violencia-de-genero.

1) Eurostat (API de diseminación, JSON-stat 2.0; licencia CC BY 4.0), todos los países:
   - earn_gr_gpgr2 / earn_gr_gpgr2ag / earn_gr_gpgr2wt: brecha salarial no ajustada por
     hora (diferencia entre la ganancia bruta por hora de hombres y mujeres en % de la de
     los hombres; Encuesta de Estructura Salarial), por actividad, edad y jornada.
   - ilc_pnp13: brecha de género en pensiones (65 y más años, media).
   - lfsi_emp_a (tasa de empleo 20-64), une_rt_a (tasa de paro 15-74), lfsa_eppga
     (jornada parcial, % del empleo, 15-64), lfsa_epgar (parcial por cuidado de niños o
     dependientes, % de los que trabajan a tiempo parcial, 15-64), lfsa_igar (inactivos que
     no buscan empleo por cuidados, % de la población de 15-64).
   - sdg_05_50: escaños de mujeres en parlamentos nacionales y miembros de gobiernos.
   - educ_uoe_grad02: titulados superiores (CINE 5-8) por campo y sexo (para la cuota de
     mujeres entre los titulados en ciencias, TIC e ingeniería, campos F05-F07).
   - crim_hom_vrel: víctimas de homicidio intencionado por relación con el autor (pareja,
     familia) y sexo, número y por 100.000 (para sexo F, Eurostat lo da por 100.000 mujeres).
   - gbv_ipv_type: encuesta europea de violencia de género 2021 (EU-GBV): mujeres que han
     tenido pareja y han sufrido violencia de la pareja alguna vez, por tipo.
   Trampa: los agregados (EU27_2020, EA20...) vienen mezclados con los países; Grecia es
   «EL» en Eurostat. El modelo dbt traduce con el seed paises_iso.

2) EIGE, Gender Statistics Database (https://eige.europa.eu/gender-statistics/dgs; datos
   reutilizables citando la fuente). La web es una aplicación Backbone que pide los datos a
   /gender-statistics/dgs/json/db-data?path=indicator-data/<dataset>/<dim:cods>/...
   (sin autenticación; robots.txt solo veta /admin, /search...). Se piden:
   - index_scores: Índice de Igualdad de Género 2025 por país y dominio (la metodología
     cambió en 2025 y la base solo trae esa edición: no hay serie comparable).
   - wmid_comp: mujeres presidentas, consejeras y consejeras delegadas de las mayores
     cotizadas (dos oleadas al año, «2012-B1»/«2012-B2»; se guardan las dos).
   - wmid_locpol: alcaldesas y concejalas (% de mujeres) por país.
   - wmid_region: parlamentos y gobiernos autonómicos de España (% de mujeres) por comunidad.

3) INE, API Tempus3 (licencia: reutilización con cita, aviso legal del INE):
   - Encuesta anual de estructura salarial (EAES), ganancia media anual por trabajador:
     28186 por ocupación y sexo; 28187 por tipo de jornada y sexo; 28189 por edad y sexo;
     28191 medias y percentiles por sexo y comunidad; 30046 ganancia por hora por sexo,
     comunidad y sector. Trampa: algunas celdas de grupos pequeños vienen negativas o con
     «Secreto»: se descartan.
   - Estadística de Violencia Doméstica y Violencia de Género (VGD): 28289/28290 víctimas
     de violencia de género con orden de protección o medidas cautelares por edad y lugar de
     nacimiento, por comunidad; 28292/28293 denunciados por edad y lugar de nacimiento;
     28196 condenados por sentencia firme. Solo se guardan los «Dato base» (no las
     variaciones).

4) Delegación del Gobierno contra la Violencia de Género (DGVG, Ministerio de Igualdad;
   https://violenciagenero.igualdad.gob.es, robots.txt sin restricciones). El Portal
   Estadístico (estadisticasviolenciagenero.igualdad.gob.es) es un Saiku que exige sesión
   de usuario, así que NO se usa: se leen los PDF públicos con pdfplumber.
   - Fichas anuales de mujeres víctimas mortales (VMujeres_<año>_act_*.pdf 2012-2019,
     VMMortales_<año>_Act_*.pdf 2020-2025, actualizadas y revisadas; VMortales_<fecha>.pdf
     año en curso): total, por comunidad, con denuncia previa, nacidas fuera de España y
     huérfanos menores. La lista de ficheros se lee de la página de la ficha (los nombres
     llevan la fecha de actualización y cambian).
   - Fichas de menores víctimas mortales (Vmenores_<año>_act_*.pdf, 2013-).
   - Boletín estadístico anual (BEA_<año>.pdf, 2013-2024): la tabla de víctimas mortales por
     comunidad y provincia 2003-2013 (texto en el BEA 2013; en los posteriores es imagen) y
     el anexo de fichas territoriales (España, comunidades y provincias), con población de
     mujeres de 15 y más años, denuncias por violencia de género y órdenes de protección
     incoadas por año (CGPJ), órdenes adoptadas, denegadas e inadmitidas del año, casos
     activos en VioGén y mujeres con protección policial (Interior), dispositivos
     telemáticos activos, llamadas al 016 acumuladas desde 2007 y usuarias de ATENPRO.
     Trampas: el formato del anexo cambia de un año a otro (cabeceras en 1-3 líneas, años
     con punto final, «Sta.Cruz de Tenerife»...); las cifras de recuento llevan punto de
     miles y los porcentajes coma decimal, y así se distinguen. Los PDF pesan hasta 13 MB:
     se procesan página a página y solo las del anexo. Los recuentos de años anteriores se
     revisan en boletines posteriores: dbt se queda con el del boletín más reciente.

Recursos (replace):
  genero_eurostat        dataset x país x año x dimensiones (valor)
  genero_eige            dataset x país/región x periodo x dimensiones (valor)
  genero_ine             tabla INE x territorio x sexo x grupo x año (valor)
  genero_vm_fichas       año x indicador x territorio (fichas de víctimas mortales)
  genero_vm_historico    año x territorio, víctimas mortales 2003-2013 (BEA 2013)
  genero_bea_anexo       boletín x territorio x indicador x año (valor)
"""

import io
import json
import logging
import re
import time
import unicodedata
import urllib.parse
from pathlib import Path

import dlt
import requests

from ingestion.eurostat import parse_json_stat_series

log = logging.getLogger(__name__)

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE = REPO_ROOT / "data" / "genero_cache"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
EUROSTAT = "https://ec.europa.eu/eurostat/api/dissemination/statistics/1.0/data/"
EIGE = "https://eige.europa.eu/gender-statistics/dgs/json/db-data?path="
INE = "https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/"
DGVG = "https://violenciagenero.igualdad.gob.es"
UPLOADS = DGVG + "/wp-content/uploads/"

_sesion = requests.Session()
_sesion.headers.update(CABECERAS)


def _get(url: str, intentos: int = 4, timeout: int = 180) -> requests.Response:
    for i in range(intentos):
        try:
            r = _sesion.get(url, timeout=timeout)
            r.raise_for_status()
            return r
        except requests.RequestException as e:
            if i == intentos - 1:
                raise
            log.warning("Reintento %s (%s): %s", i + 1, url, e)
            time.sleep(3 * (i + 1))
    raise RuntimeError(url)


def _fichero(url: str, nombre: str, subdir: str, refrescar: bool = False) -> Path:
    """Descarga con caché en data/genero_cache/<subdir>/<nombre>."""
    destino = CACHE / subdir / nombre
    if destino.exists() and destino.stat().st_size > 0 and not refrescar:
        return destino
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_bytes(_get(url).content)
    return destino


def _norm(texto) -> str:
    t = unicodedata.normalize("NFKD", str(texto or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z]", "", t)


# ---------------------------------------------------------------------------
# 1) Eurostat
# dataset -> filtros (cada clave admite lista de códigos)
EUROSTAT_CONSULTAS = {
    "earn_gr_gpgr2": {"unit": ["PC"]},
    "earn_gr_gpgr2ag": {"unit": ["PC"]},
    "earn_gr_gpgr2wt": {"unit": ["PC"]},
    "ilc_pnp13": {"unit": ["PC"], "statinfo": ["AVG"], "age": ["Y_GE65"]},
    "lfsi_emp_a": {"indic_em": ["EMP_LFS"], "unit": ["PC_POP"], "age": ["Y20-64"]},
    "une_rt_a": {"unit": ["PC_ACT"], "age": ["Y15-74"]},
    "lfsa_eppga": {"unit": ["PC"], "age": ["Y15-64"]},
    "lfsa_epgar": {"unit": ["PC"], "age": ["Y15-64"], "reason": ["FAM_CARE"]},
    "lfsa_igar": {"unit": ["PC_POP"], "age": ["Y15-64"], "reason": ["FAM_CARE"]},
    "sdg_05_50": {"unit": ["PC_WMN"]},
    "educ_uoe_grad02": {
        "unit": ["NR"], "isced11": ["ED5-8"], "sex": ["T", "F"],
        "iscedf13": ["TOTAL", "F05", "F06", "F07"],
    },
    "crim_hom_vrel": {},
    "gbv_ipv_type": {"unit": ["PC"], "violence": ["PHY_THRT_SX", "PSY_PHY_THRT_SX", "PSY", "SX"]},
}
_DIMS_CONOCIDAS = {"freq", "geo", "time", "unit", "sex", "age"}


def _eurostat(dataset: str, filtros: dict):
    params = [("format", "JSON"), ("lang", "EN")]
    for k, vals in filtros.items():
        params += [(k, v) for v in vals]
    url = EUROSTAT + dataset + "?" + urllib.parse.urlencode(params)
    datos = _get(url).json()
    for coords, valor in parse_json_stat_series(datos):
        if valor is None:
            continue
        otras = {k: v for k, v in coords.items() if k not in _DIMS_CONOCIDAS}
        # Una sola dimensión extra por dataset (nace_r2, worktime, reason, org_inst,
        # iscedf13, pers_cat, violence...); isced11/indic_em/statinfo van filtradas.
        for fija in ("isced11", "indic_em", "statinfo"):
            otras.pop(fija, None)
        clave, cat = (next(iter(otras.items())) if otras else (None, None))
        yield {
            "dataset": dataset,
            "geo": coords.get("geo"),
            "anio": int(str(coords.get("time"))[:4]),
            "unidad": coords.get("unit"),
            "sexo": coords.get("sex"),
            "edad": coords.get("age"),
            "dimension": clave,
            "categoria": cat,
            "valor": float(valor),
        }


# ---------------------------------------------------------------------------
# 2) EIGE
EIGE_CONSULTAS = [
    ("index_scores", "domain:INDEX,WORK,MONEY,KNOWLEDGE,TIME,POWER,HEALTH,power_pol,power_econ,power_soc"),
    ("wmid_comp", "EGROUP:COMP/sex:W/UNIT:PC/POSITION:MEMB_BRD,PRES_BRD,CEO/NACE:TOT"),
    ("wmid_locpol", "EGROUP:MUNICIP/sex:W/UNIT:PC/POSITION:PRES_CNCL,MEMB_CNCL"),
    ("wmid_region", "EGROUP:REG_ALL/sex:W/UNIT:PC/POSITION:MEMB_PARL,PRES_PARL,PRES_GOV,MEMB_GOV/geo:ES/REGION:"
     "ES_ALL,ES_ANDA,ES_ARAG,ES_ASTU,ES_CANA,ES_CANT,ES_CAST_LEO,ES_CAST_MAN,ES_CATA,ES_EUSK,ES_EXTR,"
     "ES_GALI,ES_ILLE,ES_LA_R,ES_MADR,ES_MURC,ES_NAVA,ES_VALE"),
]


def _eige(dataset: str, filtro: str):
    ruta = f"indicator-data/{dataset}/{filtro}"
    datos = _get(EIGE + urllib.parse.quote(ruta, safe="")).json()
    for d in datos:
        if d.get("value") is None:
            continue
        yield {
            "dataset": dataset,
            "geo": d.get("geo"),
            "periodo": str(d.get("year")),
            "anio": int(str(d.get("year"))[:4]),
            "dominio": d.get("domain"),
            "cargo": d.get("POSITION"),
            "region": d.get("REGION"),
            "valor": float(d["value"]),
        }


# ---------------------------------------------------------------------------
# 3) INE
INE_TABLAS = {
    "28186": "ees_ocupacion", "28187": "ees_jornada", "28189": "ees_edad",
    "28191": "ees_ccaa", "30046": "ees_hora",
    "28289": "vg_victimas_edad", "28290": "vg_victimas_nacimiento",
    "28292": "vg_denunciados_edad", "28293": "vg_denunciados_nacimiento",
    "28196": "vg_condenados",
}
_SEXOS = {"Ambos sexos": "Total", "Mujeres": "Mujeres", "Hombres": "Hombres"}
_RUIDO = {"Dato base", "Salario medio bruto", "Salario por hora", "Violencia de genero",
          "Violencia de género", "Incoados", "Sentencias firmes"}
_ROLES = {"Víctimas", "Denunciados", "Condenados", "Absueltos"}
_ESTADISTICOS = {"Media", "Percentil 10", "Cuartil inferior", "Mediana", "Cuartil superior", "Percentil 90"}


def _ine(tabla: str, nombre: str):
    for serie in _get(INE + tabla).json():
        partes = [p.strip() for p in serie["Nombre"].strip().rstrip(".").split(". ")]
        if "Variación interanual" in partes:
            continue
        sexo = territorio = rol = estadistico = None
        grupos = []
        if partes[0].startswith("Salario medio por hora"):
            # 30046: el total nacional de todas las secciones solo viene con este nombre
            # («Salario medio por hora [de mujeres|de hombres]»), sin las partes habituales.
            n = partes[0]
            sexo = "Mujeres" if n.endswith("mujeres") else "Hombres" if n.endswith("hombres") else "Total"
            partes = ["Total Nacional", "Todas las secciones"]
        for p in partes:
            if p in _SEXOS:
                sexo = _SEXOS[p]
            elif p in _ROLES:
                rol = p
            elif p in _ESTADISTICOS:
                estadistico = p
            elif p in _RUIDO:
                continue
            elif _norm(p) in _INE_CCAA or p == "Total Nacional":
                territorio = p
            else:
                grupos.append(p)
        for punto in serie.get("Data", []):
            v = punto.get("Valor")
            if v is None or punto.get("Secreto"):
                continue
            yield {
                "tabla": tabla, "tabla_nombre": nombre, "serie": serie["Nombre"].strip(),
                "territorio": territorio, "cod_ccaa": _INE_CCAA.get(_norm(territorio), "00") if territorio else "00",
                "sexo": sexo, "rol": rol, "estadistico": estadistico,
                "grupo": ". ".join(grupos) if grupos else None,
                "anio": int(punto["Anyo"]), "valor": float(v),
            }


_INE_CCAA = {
    "totalnacional": "00", "andalucia": "01", "aragon": "02", "asturiasprincipadode": "03",
    "balearsilles": "04", "canarias": "05", "cantabria": "06", "castillayleon": "07",
    "castillalamancha": "08", "cataluna": "09", "comunitatvalenciana": "10", "extremadura": "11",
    "galicia": "12", "madridcomunidadde": "13", "murciareginde": "14", "murciaregionde": "14",
    "navarracomunidadforalde": "15", "paisvasco": "16", "riojala": "17", "ceuta": "18", "melilla": "19",
}


# ---------------------------------------------------------------------------
# 4) DGVG: territorios (nombre normalizado -> (nivel, código INE))
_CCAA = [
    ("01", ["andalucia"]), ("02", ["aragon"]), ("03", ["asturias", "principadodeasturias"]),
    ("04", ["baleares", "illesbalears", "balearsilles", "islasbaleares"]), ("05", ["canarias"]),
    ("06", ["cantabria"]), ("07", ["castillayleon"]), ("08", ["castillalamancha"]),
    ("09", ["cataluna", "catalunya"]),
    ("10", ["comvalenciana", "comunidadvalenciana", "comunitatvalenciana"]),
    ("11", ["extremadura"]), ("12", ["galicia"]), ("13", ["madrid", "comunidaddemadrid"]),
    ("14", ["murcia", "regiondemurcia"]), ("15", ["navarra", "comunidadforaldenavarra"]),
    ("16", ["paisvasco", "euskadi"]), ("17", ["larioja", "rioja"]),
    ("18", ["ceuta"]), ("19", ["melilla"]),
]
_UNIPROV = {"03": "33", "04": "07", "06": "39", "13": "28", "14": "30", "15": "31", "17": "26",
            "18": "51", "19": "52"}
_PROV = [
    ("04", ["almeria"]), ("11", ["cadiz"]), ("14", ["cordoba"]), ("18", ["granada"]),
    ("21", ["huelva"]), ("23", ["jaen"]), ("29", ["malaga"]), ("41", ["sevilla"]),
    ("22", ["huesca"]), ("44", ["teruel"]), ("50", ["zaragoza"]),
    ("35", ["laspalmas", "palmaslas"]), ("38", ["santacruzdetenerife", "stacruzdetenerife", "sctenerife", "tenerife"]),
    ("02", ["albacete"]), ("13", ["ciudadreal"]), ("16", ["cuenca"]), ("19", ["guadalajara"]), ("45", ["toledo"]),
    ("05", ["avila"]), ("09", ["burgos"]), ("24", ["leon"]), ("34", ["palencia"]), ("37", ["salamanca"]),
    ("40", ["segovia"]), ("42", ["soria"]), ("47", ["valladolid"]), ("49", ["zamora"]),
    ("08", ["barcelona"]), ("17", ["girona", "gerona"]), ("25", ["lleida", "lerida"]), ("43", ["tarragona"]),
    ("03", ["alicante", "alacant"]), ("12", ["castellon", "castello"]), ("46", ["valencia"]),
    ("06", ["badajoz"]), ("10", ["caceres"]),
    ("15", ["acoruna", "lacoruna", "coruna"]), ("27", ["lugo"]), ("32", ["ourense", "orense"]),
    ("36", ["pontevedra"]),
    ("01", ["alava", "araba"]), ("20", ["guipuzcoa", "gipuzkoa"]), ("48", ["vizcaya", "bizkaia"]),
]


def _ultimo(texto_norm: str, candidatos) -> str | None:
    """Código del candidato cuya variante aparece más a la derecha en el texto."""
    mejor, pos = None, -1
    for cod, variantes in candidatos:
        for v in variantes:
            i = texto_norm.rfind(v)
            if i >= 0 and i + len(v) > pos:
                mejor, pos = cod, i + len(v)
    return mejor


_ENTERO = re.compile(r"^\d+(\.\d{3})*$")
_PCT = re.compile(r"^\d+(,\d+)?%$|^\d+,\d+$")
_ANIO = re.compile(r"(20[0-3]\d)")


def _recuentos(linea: str, k: int) -> list[int] | None:
    """Los k recuentos (España, comunidad, provincia) de una fila del anexo.

    Los recuentos llevan punto de miles (a veces ninguno: «12506») y los porcentajes coma
    decimal o «%». Si la fila trae porcentaje por nivel (pct, n, pct, n...), los recuentos
    son los enteros que siguen al primer porcentaje; si no (dispositivos, contratos), son
    los k enteros justo antes del primer porcentaje, o los k últimos si no hay ninguno.
    Así no se confunden con los números de la etiqueta («Año 2016», «a 31 de diciembre»).
    """
    toks = linea.split()
    j = next((i for i, t in enumerate(toks) if _PCT.match(t)), None)
    if j is not None:
        despues = [t for t in toks[j + 1:] if _ENTERO.match(t)]
        if len(despues) >= k:
            return [int(t.replace(".", "")) for t in despues[:k]]
        antes = [t for t in toks[:j] if _ENTERO.match(t)]
        if len(antes) >= k:
            return [int(t.replace(".", "")) for t in antes[-k:]]
        return None
    ints = [t for t in toks if _ENTERO.match(t)]
    if len(ints) >= k:
        return [int(t.replace(".", "")) for t in ints[-k:]]
    return None


def _parsea_anexo(texto: str, boletin: int):
    """Una página del anexo territorial del BEA -> filas (nivel, cod, indicador, anio, valor)."""
    lineas = [l.strip() for l in texto.splitlines() if l.strip()]
    i_pob = next((i for i, l in enumerate(lineas) if l.upper().startswith("POBLACI")), None)
    if i_pob is None:
        return
    cabecera = " ".join(lineas[:i_pob])
    k = len(re.findall(r"N[úu]mero", cabecera))
    if k == 0:
        return
    cab_norm = _norm(cabecera.replace("ESPAÑA", " ").replace("España", " "))
    if k == 1:
        nivel, cod = "pais", "00"
    elif k == 2:
        nivel, cod = "ccaa", _ultimo(cab_norm, _CCAA)
    else:
        # El nombre se busca primero en la línea «Total España <comunidad> <provincia>»: más
        # abajo están «s/Castilla y / León» o «s/Com. / Valenciana» partidos en dos líneas.
        i_tot = next((i for i, l in enumerate(lineas[:i_pob]) if _norm(l).startswith("totalespana")), 0)
        cod = None
        for hasta in range(i_tot + 1, i_pob + 1):
            texto_cab = _norm(" ".join(lineas[i_tot:hasta]).replace("ESPAÑA", " ").replace("España", " "))
            for _, variantes in _CCAA:  # se borra el nombre de la comunidad
                for v in variantes:
                    texto_cab = texto_cab.replace(v, "#")
            cod = _ultimo(texto_cab, _PROV)
            if cod:
                break
        nivel = "provincia"
    if not cod:
        log.warning("BEA %s: territorio sin identificar: %s", boletin, cabecera[:120])
        return
    m = re.search(r"(\d{4})", lineas[i_pob])
    anio_pob = int(m.group(1)) if m else None
    # Año de referencia de la página (algunos boletines repiten fichas del año anterior)
    refs = [int(a) for a in re.findall(r"31\s+de\s+dic[a-z]*\s+de\s+(20\d\d)", texto)]
    anio_ref = max(refs) if refs else None

    # Une las líneas que son solo números a la etiqueta anterior (sin el número de página)
    cuerpo = lineas[i_pob:]
    if cuerpo and re.fullmatch(r"\d{1,3}", cuerpo[-1]):
        cuerpo = cuerpo[:-1]
    filas = []
    for l in cuerpo:
        if not re.search(r"[A-Za-zÁÉÍÓÚáéíóúñÑ]", l) and filas:
            filas[-1] = filas[-1] + " " + l
        else:
            filas.append(l)

    seccion, anio_sec = None, None
    for f in filas:
        fu = _norm(f)
        anios = [int(a) for a in _ANIO.findall(f)]
        if fu.startswith("denunciasporviolencia"):
            seccion = "denuncias"; continue
        if fu.startswith("ordenesdeproteccion"):
            seccion = "ordenes"; continue
        if fu.startswith("sistemadeseguimientointegral"):
            seccion, anio_sec = "viogen", (anios[-1] if anios else anio_ref); continue
        if fu.startswith("internosquecumplen"):
            seccion = "internos"; continue
        if fu.startswith("dispositivoselectronicos"):
            seccion = "dispositivos"; continue
        if fu.startswith("016") or fu.startswith("llamadas") or "016llamadas" in fu[:12]:
            seccion, anio_sec = "016", anio_ref; continue
        if "atenpro" in fu[:40] and ("usuarias" in fu[:20]):
            seccion, anio_sec = "atenpro", anio_ref; continue
        if fu.startswith("derechoslaborales") or fu.startswith("concesiones"):
            seccion = "otros"; continue
        if fu.startswith("victimasmortales"):
            seccion = "mortales"; continue

        nums = _recuentos(f, k)
        if not nums:
            continue
        valor = nums[-1]

        def fila(indicador, anio):
            return {"boletin": boletin, "nivel": nivel, "cod": cod, "indicador": indicador,
                    "anio": anio, "valor": valor}

        if fu.startswith("mujeresdeymas"):
            yield fila("mujeres_15", anio_pob)
        elif fu.startswith("poblaciontotal"):
            yield fila("poblacion", anio_pob)
        elif seccion == "denuncias" and anios and not fu.startswith("total"):
            yield fila("denuncias", anios[-1])
        elif seccion == "ordenes" and anios and not fu.startswith("total"):
            if fu.startswith("resueltas"):
                tipo = ("adoptadas" if "adoptada" in fu else "denegadas" if "denegada" in fu
                        else "inadmitidas" if "inadmitida" in fu else "pendientes" if "pendiente" in fu else None)
                if tipo:
                    yield fila("ordenes_" + tipo, anios[-1])
            else:
                yield fila("ordenes_incoadas", anios[-1])
        elif seccion == "viogen" and anio_sec:
            if fu.startswith("totalcasosactivos"):
                yield fila("viogen_casos_activos", anio_sec)
            elif fu.startswith("mujeresconproteccionpolicial"):
                yield fila("viogen_proteccion_policial", anio_sec)
        elif seccion == "dispositivos" and fu.startswith("numerodedispositivosactivos") and (anios or anio_ref):
            # 2021: «a 31 de diciembre de 2.620 ...» (falta el año en la etiqueta)
            yield fila("dispositivos_activos", anios[-1] if anios else anio_ref)
        elif seccion == "016" and anio_sec and fu.startswith("totalllamadas"):
            yield fila("llamadas_016_acumuladas", anio_sec)
        elif seccion == "atenpro" and anios and (fu.startswith("usuariasenalta") or fu.startswith("usuariasactivas")):
            yield fila("atenpro_activas", anios[-1])
        elif seccion == "mortales" and len(anios) >= 2:
            if anios[0] == anios[-1]:
                yield fila("victimas_mortales", anios[0])
            elif anios[0] == 2003:
                yield fila("victimas_mortales_acumuladas", anios[-1])


def _paginas_pdf(ruta: Path, filtro):
    import pdfplumber
    with pdfplumber.open(ruta) as pdf:
        for n, pagina in enumerate(pdf.pages):
            texto = pagina.extract_text() or ""
            if filtro(texto):
                yield n + 1, texto
            pagina.close()


BEA_ANIOS = range(2013, 2031)


def _bea_anexo():
    for anio in BEA_ANIOS:
        try:
            ruta = _fichero(f"{UPLOADS}BEA_{anio}.pdf", f"BEA_{anio}.pdf", "dgvg")
        except requests.HTTPError:
            continue  # boletín aún no publicado
        n = 0
        for _, texto in _paginas_pdf(ruta, lambda t: "denuncias por violencia" in t.lower()):
            for f in _parsea_anexo(texto, anio):
                n += 1
                yield f
        log.info("BEA %s: %s filas del anexo", anio, n)


def _vm_historico():
    """Víctimas mortales por comunidad y provincia, 2003-2013 (BEA 2013, tabla 1.x)."""
    ruta = _fichero(f"{UPLOADS}BEA_2013.pdf", "BEA_2013.pdf", "dgvg")
    for _, texto in _paginas_pdf(ruta, lambda t: "PROVINCIA 2003" in t and "Tasa" not in t and "tasa" not in t):
        cab = re.search(r"PROVINCIA ((?:20\d\d ?)+)", texto)
        anios = [int(a) for a in cab.group(1).split()]
        vistos = set()
        for l in texto.splitlines():
            m = re.match(r"^(.*?[A-Za-zÁÉÍÓÚáéíóúñÑ.])\s+((?:\d+\s+)+\d+)\s*$", l.strip())
            if not m:
                continue
            nombre, nums = m.group(1), [int(x) for x in m.group(2).split()]
            if len(nums) != len(anios) + 1:
                continue
            n = _norm(nombre)
            if n == "total":
                nivel, cod = "pais", "00"
            else:
                cod = next((c for c, vs in _CCAA if n in vs), None)
                nivel = "ccaa"
                if cod is None:
                    cod = next((c for c, vs in _PROV if n in vs), None)
                    nivel = "provincia"
            if cod is None:
                log.warning("BEA 2013: sin código para %s", nombre)
                continue
            if (nivel, cod) in vistos:  # la fila TOTAL se repite al pie
                continue
            vistos.add((nivel, cod))
            for a, v in zip(anios, nums[1:]):
                yield {"nivel": nivel, "cod": cod, "anio": a, "victimas_mortales": v}
        break  # la tabla aparece una vez


# Fichas de víctimas mortales ------------------------------------------------
_ORDEN_CCAA = ["01", "02", "03", "04", "05", "06", "07", "08", "09", "10", "11", "12", "13",
               "14", "15", "16", "17", "18", "19"]
_PAR = re.compile(r"(\d+)\s+(\d+\s*\.\s*\d)")


def _lista_fichas() -> list[tuple[str, str, int]]:
    """(tipo, url, año) de las fichas de mujeres y menores; se queda con la más reciente por año."""
    fichas = {}
    for tipo, pagina in (("mujeres", "/violenciaencifras/victimasmortales/fichamujeres/"),
                         ("menores", "/violenciaencifras/victimasmortales/fichamenores/")):
        html = _get(DGVG + pagina).text
        for url in sorted(set(re.findall(r"https://[^\"']+/wp-content/uploads/[^\"']+\.pdf", html))):
            nombre = url.rsplit("/", 1)[-1]
            m = re.match(r"(?:VMujeres|VMMortales|Vmenores)_(\d{4})_", nombre, re.I)
            if m:
                anio = int(m.group(1))
            else:  # ficha del año en curso: VMortales_<aaaa>_<mm>_<dd>.pdf
                m = re.match(r"VMortales(?:menores)?_(\d{4})_\d\d_\d\d\.pdf", nombre, re.I)
                if not m:
                    continue
                anio = int(m.group(1))
            clave = (tipo, anio)
            # Varias del mismo año: gana la revisada («_act_», «_Act_») y, entre iguales, la
            # de fecha de actualización más reciente (va al final del nombre).
            prioridad = ("_act_" in nombre.lower(), re.sub(r"\D", "", nombre)[-8:])
            if clave not in fichas or prioridad > fichas[clave][0]:
                fichas[clave] = (prioridad, url)
    return [(t, u, a) for (t, a), (_, u) in sorted(fichas.items())]


def _celda_par(c) -> list[int]:
    return [int(a) for a, _ in _PAR.findall(str(c or ""))]


def _ficha_mujeres(ruta: Path, anio: int, actualizacion: str):
    import pdfplumber
    with pdfplumber.open(ruta) as pdf:
        pagina = pdf.pages[0]
        tablas = pagina.extract_tables()
        texto = pagina.extract_text() or ""
    filas = []

    def fila(indicador, valor, nivel="pais", cod="00"):
        filas.append({"tipo": "mujeres", "anio": anio, "nivel": nivel, "cod": cod,
                      "indicador": indicador, "valor": valor, "fichero": ruta.name,
                      "actualizacion": actualizacion})

    for t in tablas:
        primera = [str(c or "") for c in t[0]]
        if primera and primera[0].startswith("Comunidad"):
            total = next(int(r[1]) for r in t if r and r[0] == "TOTAL")
            fila("victimas_mortales", total)
            cuentas = []
            for r in t[2:]:
                cuentas += _celda_par(" ".join(str(c or "") for c in r[1:]))
            if len(cuentas) == 19 and sum(cuentas) == total:
                for cod, v in zip(_ORDEN_CCAA, cuentas):
                    fila("victimas_mortales", v, "ccaa", cod)
            else:
                log.warning("Ficha %s: reparto por comunidad no cuadra (%s, %s)", ruta.name, len(cuentas), sum(cuentas))
        elif primera and primera[0].startswith("N.") and "rfanas" in primera[0]:
            v = str(t[0][1] or "").strip()
            if v.isdigit():
                fila("huerfanos_menores", int(v))
        elif len(t) > 1 and str(t[1][0] or "").startswith("Pa") and "nacimiento" in str(t[1][0]):
            # país de nacimiento de las víctimas: España / Otro país
            cuentas = []
            for r in t[3:]:
                cuentas += _celda_par(r[1])
            if len(cuentas) == 2:
                fila("victimas_nacidas_espana", cuentas[0])
                fila("victimas_nacidas_extranjero", cuentas[1])
        for r in t:
            c0 = str(r[0] or "")
            if c0.startswith("Con una o m") and "denuncias" in c0.replace(" ", ""):
                v = _celda_par(r[1])
                if v:
                    fila("con_denuncia_previa", v[0])
    if not any(f["indicador"] == "con_denuncia_previa" for f in filas):
        log.warning("Ficha %s: sin denuncias previas", ruta.name)
    m = re.search(r"en investigaci.n[^\d]{0,40}(\d+) casos? en investigaci", texto)
    if m:
        fila("casos_en_investigacion", int(m.group(1)))
    return filas


def _ficha_menores(ruta: Path, anio: int, actualizacion: str):
    import pdfplumber
    with pdfplumber.open(ruta) as pdf:
        tablas = pdf.pages[0].extract_tables()
    for t in tablas:
        if len(t) > 2 and str(t[1][0] or "").startswith("Grupo de edad") and t[2][0] == "TOTAL":
            return [{"tipo": "menores", "anio": anio, "nivel": "pais", "cod": "00",
                     "indicador": "menores_victimas_mortales", "valor": int(t[2][1]),
                     "fichero": ruta.name, "actualizacion": actualizacion}]
    log.warning("Ficha de menores %s sin total", ruta.name)
    return []


def _vm_fichas():
    for tipo, url, anio in _lista_fichas():
        nombre = url.rsplit("/", 1)[-1]
        actualizacion = nombre.rsplit(".", 1)[0]
        # la del año en curso se vuelve a bajar en cada carga
        ruta = _fichero(url, nombre, "fichas")
        try:
            filas = _ficha_mujeres(ruta, anio, actualizacion) if tipo == "mujeres" else _ficha_menores(ruta, anio, actualizacion)
        except Exception as e:  # noqa: BLE001 - una ficha mal formada no tumba la carga
            log.warning("Ficha %s ilegible: %s", nombre, e)
            continue
        yield from filas


# ---------------------------------------------------------------------------
@dlt.source(name="genero")
def genero():
    @dlt.resource(name="genero_eurostat", write_disposition="replace")
    def eurostat():
        for ds, filtros in EUROSTAT_CONSULTAS.items():
            yield from _eurostat(ds, filtros)

    @dlt.resource(name="genero_eige", write_disposition="replace")
    def eige():
        for ds, filtro in EIGE_CONSULTAS:
            yield from _eige(ds, filtro)

    @dlt.resource(name="genero_ine", write_disposition="replace")
    def ine():
        for tabla, nombre in INE_TABLAS.items():
            yield from _ine(tabla, nombre)

    @dlt.resource(name="genero_vm_fichas", write_disposition="replace")
    def vm_fichas():
        yield from _vm_fichas()

    @dlt.resource(name="genero_vm_historico", write_disposition="replace")
    def vm_historico():
        yield from _vm_historico()

    @dlt.resource(name="genero_bea_anexo", write_disposition="replace")
    def bea_anexo():
        yield from _bea_anexo()

    return eurostat, eige, ine, vm_fichas, vm_historico, bea_anexo
