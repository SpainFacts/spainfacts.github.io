"""Fuente dlt de la financiación autonómica (Ministerio de Hacienda).

1) Liquidación definitiva del sistema de financiación de las comunidades de
   régimen común (Ley 22/2009), un libro de cuadros por ejercicio, publicado
   unos dos años y medio después (el de 2024 en julio de 2026). Página:
     https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/
       InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas2.aspx
   Ficheros en https://www.hacienda.gob.es/cdi/sist%20financiacion%20y%20deuda/
   informaci%c3%b3nccaa/ :
     - 2015-2024 en Excel (cuadros_liquidaci%c3%b3n_2015.xlsx, ..._2016.xlsx,
       cuadros_liquidacion_2017.xlsx, _2018.xlsx, cuadros-liquidacion-2019.xlsx ...);
     - 2009-2014 solo en PDF (cuadros_liquidaci%c3%b3n_AAAA.pdf).
   Se leen, por comunidad (las 15 de régimen común; Ceuta y Melilla solo
   reciben Fondo de Suficiencia y Fondo de Cooperación y no entran en la
   población ajustada), estos cuadros (numeración de 2010 en adelante; en 2009
   todo va un nivel más abajo):
     1.9.1   población (padrón) y población ajustada (unidades de necesidad);
     1.9.3.4 recursos tributarios no sujetos a liquidación (tributos cedidos
             tradicionales: Patrimonio, Sucesiones, ITP-AJD, juego, tasas...) y
             sujetos a liquidación (IRPF, IVA, IIEE), ambos en términos
             NORMATIVOS (los que habría con la normativa estatal);
     2.2.1   recursos que da el sistema: capacidad tributaria + transferencia
             del Fondo de Garantía + Fondo de Suficiencia Global;
     2.2.3   competencias no homogéneas (las que no tienen todas: policía
             autonómica, prisiones...) y capacidad fiscal;
     2.1.3.3 reparto del Fondo de Cooperación;
     3.      liquidación definitiva conjunta: Fondo de Competitividad y de
             Cooperación (los fondos de convergencia no tienen entregas a
             cuenta: se pagan enteros en la liquidación).
   Trampas:
     - Miles de euros en los cuadros. En los PDF, formato español (1.234,56).
     - Hasta 2013 la liquidación conjunta da una sola columna «Fondos de
       Convergencia»; el Fondo de Competitividad se obtiene restándole el de
       Cooperación (la compensación de la D.A. 3.ª de la Ley 22/2009 ha sido 0).
     - 2009 es un año de transición (statu quo, recursos adicionales y
       anticipos): no hay cuadro 2.2.1; el Fondo de Suficiencia se toma como
       diferencia entre los recursos totales del cuadro de financiación
       homogénea (3.2.3) y la capacidad tributaria más el Fondo de Garantía.
     - Canarias no tiene IVA ni impuestos sobre tabaco e hidrocarburos en el
       sistema (su IGIC y el REF quedan fuera); por eso su capacidad
       tributaria es muy baja y su Fondo de Garantía alto.
     - Celdas vacías: en Excel se leen todas las cifras de la fila; en PDF se
       usan solo cuadros sin huecos (pdfplumber no conserva la posición).
   Se comprueba que la suma de las 15 comunidades cuadra con la fila «Total».

2) Entregas a cuenta del año (lo que el Estado adelanta cada mes a cuenta de
   la liquidación de dos años después), en millones de euros:
   entregas-a-cuenta-2026.xlsx, ...-2025.xlsx, entregas-a-cuenta-2024-actualizadas.xlsx,
   entregas-a-cuenta-2023.xlsx, entrega-a-cuenta-2022.xlsx, entrega_a_cuenta_2021.xlsx,
   entrega_a_cuenta_2020.xlsx. Página «Informes financiacion comunidades
   autonomas1.aspx». Columnas: tarifa autonómica del IRPF, IVA, IIEE...,
   total impuestos cedidos (10), Fondo de Suficiencia (11), Fondo de Garantía
   (12) y total (13). Si un fichero no tiene 13 columnas, se descarta.

3) Sistema de Cuentas Públicas Territorializadas (SCPT): las balanzas
   fiscales oficiales del Ministerio, ejercicios 2011-2014 (no se han vuelto a
   publicar; en 2024 el IEF solo difundió datos de partida de 2021). Solo
   enfoque carga-beneficio: el Ministerio no calcula el de flujo monetario.
     https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/SCPT%202011%20Informe.pdf
     .../scpt%202012%20informe.pdf
     .../Presentaci%C3%B3n%20SCPT%202013.pdf   (el informe de 2013 ya no está)
     .../informe_ministerio_scpt_2014.pdf
   Se leen dos cuadros de texto:
     - «Saldos fiscales relativos» (2011-2014): saldo por comunidad en
       millones, % del PIB regional y euros per cápita, separando ingresos
       (lo que se paga) y gasto (lo que se recibe). Relativo = frente a la
       media española: neutraliza el déficit del Estado y suma cero;
     - «Financiación regional a competencias homogéneas, euros per cápita»
       e «Índices de financiación...» (2011, 2012 y 2014; la presentación de
       2013 solo trae el gráfico): incluye País Vasco y Navarra, con su cupo
       o aportación al Estado restado.
   Ceuta y Melilla vienen juntas: no se cargan (no tienen un código INE único).

Recursos (replace):
  financiacion_liquidacion        año x comunidad de régimen común (2009-)
  financiacion_entregas_cuenta    año x comunidad (entregas a cuenta, 2020-)
  financiacion_scpt_saldos        año x comunidad (2011-2014)
  financiacion_scpt_homogenea     año x comunidad (2011, 2012, 2014)

Licencia: reutilización de la información del sector público (Ley 37/2007),
aviso legal de hacienda.gob.es.
"""

import logging
import re
import time
import unicodedata
from pathlib import Path

import dlt
import openpyxl
import pdfplumber
import requests

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE = REPO_ROOT / "data" / "financiacion_cache"
CABECERAS = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)"}
HACIENDA = "https://www.hacienda.gob.es"
CDI_CCAA = HACIENDA + "/cdi/sist%20financiacion%20y%20deuda/informaci%c3%b3nccaa/"
CDI_SCPT = HACIENDA + "/CDI/cuentas%20territorializadas/"

log = logging.getLogger(__name__)

# Libros de la liquidación: año -> (fichero, formato)
LIQUIDACIONES = {
    2009: "cuadros_liquidaci%c3%b3n_2009.pdf",
    2010: "cuadros_liquidaci%c3%b3n_2010.pdf",
    2011: "cuadros_liquidaci%c3%b3n_2011.pdf",
    2012: "cuadros_liquidaci%c3%b3n_2012.pdf",
    2013: "cuadros_liquidaci%c3%b3n_2013.pdf",
    2014: "cuadros_liquidaci%c3%b3n_2014.pdf",
    2015: "cuadros_liquidaci%c3%b3n_2015.xlsx",
    2016: "cuadros_liquidaci%c3%b3n_2016.xlsx",
    2017: "cuadros_liquidacion_2017.xlsx",
    2018: "cuadros_liquidacion_2018.xlsx",
}
# 2019 en adelante: patrón con guiones. Se prueban años hasta que falte el fichero.
PATRON_LIQUIDACION = "cuadros-liquidacion-{anio}.xlsx"

ENTREGAS = {
    2020: "entrega_a_cuenta_2020.xlsx",
    2021: "entrega_a_cuenta_2021.xlsx",
    2022: "entrega-a-cuenta-2022.xlsx",
    2023: "entregas-a-cuenta-2023.xlsx",
    2024: "entregas-a-cuenta-2024-actualizadas.xlsx",
}
PATRON_ENTREGAS = "entregas-a-cuenta-{anio}.xlsx"

SCPT = {
    2011: "SCPT%202011%20Informe.pdf",
    2012: "scpt%202012%20informe.pdf",
    2013: "Presentaci%C3%B3n%20SCPT%202013.pdf",
    2014: "informe_ministerio_scpt_2014.pdf",
}


# ---------------------------------------------------------------------------
# Utilidades
# ---------------------------------------------------------------------------

def _norm(texto) -> str:
    t = unicodedata.normalize("NFKD", str(texto or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z]", "", t)


# Nombre normalizado (prefijo) -> código INE. Sirve para los cuadros de la
# liquidación y para el SCPT (que usa nombres cortos).
_CCAA = [
    ("total", "00"), ("espana", "00"),
    ("andalucia", "01"), ("aragon", "02"),
    ("principadodeasturias", "03"), ("asturias", "03"),
    ("illesbalears", "04"), ("baleares", "04"),
    ("canarias", "05"), ("cantabria", "06"),
    ("castillayleon", "07"),
    ("castillalamancha", "08"), ("castlamancha", "08"), ("clamancha", "08"), ("castmancha", "08"),
    ("cataluna", "09"),
    ("cvalenciana", "10"), ("comunidadvalenciana", "10"), ("valencia", "10"),
    ("extremadura", "11"), ("galicia", "12"),
    ("comunidaddemadrid", "13"), ("madrid", "13"),
    ("regiondemurcia", "14"), ("murcia", "14"),
    ("navarra", "15"), ("comunidadforaldenavarra", "15"),
    ("paisvasco", "16"),
    ("larioja", "17"), ("rioja", "17"),
]


def _cod_ccaa(nombre: str, exacto: bool = True) -> str | None:
    n = _norm(nombre)
    for clave, cod in _CCAA:
        if n == clave:
            return cod
    if not exacto:
        for clave, cod in _CCAA:
            if n.startswith(clave):
                return cod
    return None


def _descargar(url: str, nombre: str, obligatorio: bool = True, refrescar: bool = False) -> Path | None:
    CACHE.mkdir(parents=True, exist_ok=True)
    destino = CACHE / nombre
    if destino.exists() and destino.stat().st_size > 2000 and not refrescar:
        return destino
    ultimo = None
    for intento in range(4):
        try:
            r = requests.get(url, headers=CABECERAS, timeout=180)
            if r.status_code == 404:
                if obligatorio:
                    raise RuntimeError(f"No existe {url}")
                return None
            r.raise_for_status()
            if r.content[:4] not in (b"%PDF", b"PK\x03\x04"):
                # Hacienda devuelve una página HTML de error con 200 a veces
                if obligatorio:
                    raise RuntimeError(f"{url} no es PDF ni Excel")
                return None
            destino.write_bytes(r.content)
            return destino
        except requests.RequestException as e:  # red
            ultimo = e
            time.sleep(3 * (intento + 1))
    raise RuntimeError(f"No se pudo descargar {url}: {ultimo}")


_NUM_PDF = re.compile(r"(?<![\w(,.])-?\d{1,3}(?:\.\d{3})*(?:,\d+)?(?![\w)])")


def _num_es(s: str) -> float:
    return float(s.replace(".", "").replace(",", "."))


def _filas_pdf(texto: str) -> list[tuple[str, list[float]]]:
    """Filas «Nombre 1.234,5 -6,7 ...» de un cuadro en texto."""
    filas = []
    for linea in texto.splitlines():
        m = re.match(r"^([A-Za-zÁÉÍÓÚÑáéíóúñü][^\d]*?)\s+(-?\d.*)$", linea.strip())
        if not m:
            continue
        nums = [_num_es(x) for x in _NUM_PDF.findall(m.group(2))]
        if nums:
            filas.append((m.group(1).strip(), nums))
    return filas


def _filas_xlsx(ws) -> list[tuple[str, list[float]]]:
    filas = []
    for row in ws.iter_rows(values_only=True):
        celdas = [c for c in row if c is not None and c != ""]
        if not celdas or not isinstance(celdas[0], str):
            continue
        nums = [float(c) for c in celdas[1:] if isinstance(c, (int, float))]
        if nums:
            filas.append((celdas[0].strip(), nums))
    return filas


def _por_ccaa(filas, minimo: int) -> dict[str, list[float]]:
    """Primera fila de cada comunidad (y del total) con al menos `minimo` cifras."""
    out: dict[str, list[float]] = {}
    for nombre, nums in filas:
        cod = _cod_ccaa(nombre)
        if cod is None and _norm(nombre).startswith("totalcc"):
            cod = "00"
        if cod and cod not in out and len(nums) >= minimo:
            out[cod] = nums
    return out


# ---------------------------------------------------------------------------
# 1) Liquidación del sistema
# ---------------------------------------------------------------------------

# Cuadros que se leen: clave -> (prefijo de la hoja Excel, patrón del título en PDF)
_CUADROS = {
    "pob": ("1.9.1", r"C.LCULO DE LA POBLACI.N AJUSTADA"),
    "trib": ("1.9.3.4", r"^\s*[\d.]+-?\s*FONDO DE GARANT.A DE SERVICIOS P.BLICOS FUNDAMENTALES DEL A"),
    "recfin": ("2.2.1", r"RECURSOS FINANCIEROS PROPORCIONADOS"),
    "homog": ("2.2.3", r"FINANCIACI.N HOMOG.NEA"),
    "coop": ("2.1.3.3", r"DISTRIBUCI.N DEL FONDO DE COOPERACI.N"),
    "final": ("3.", r"LIQUIDACI.N DEFINITIVA CONJUNTA|CUADRO RESUMEN DE LA LIQUIDACI.N GLOBAL"),
    "fg": (None, r"C.LCULO DE LA LIQUIDACI.N DE LA TRANSFERENCIA DEL FONDO DE GARANT"),
}


def _cuadros_xlsx(ruta: Path) -> dict[str, list]:
    wb = openpyxl.load_workbook(ruta, read_only=True, data_only=True)
    out = {}
    for clave, (prefijo, _) in _CUADROS.items():
        if not prefijo:
            continue
        hojas = [w for w in wb.worksheets if w.title.strip().startswith(prefijo)]
        if hojas:
            out[clave] = _filas_xlsx(hojas[0])
    return out


def _cuadros_pdf(ruta: Path) -> dict[str, list]:
    out: dict[str, list] = {}
    with pdfplumber.open(ruta) as pdf:
        for pagina in pdf.pages:
            texto = pagina.extract_text() or ""
            cabecera = "\n".join(texto.splitlines()[:4])
            for clave, (_, patron) in _CUADROS.items():
                if clave not in out and re.search(patron, cabecera, re.I | re.M):
                    out[clave] = _filas_pdf(texto)
    return out


def _cuadra(anio, nombre, valores: dict[str, float], total: float | None, tol: float = 5.0):
    if total is None:
        return
    suma = sum(v for c, v in valores.items() if c != "00")
    if abs(suma - total) > max(tol, abs(total) * 1e-6):
        raise ValueError(f"{anio} {nombre}: la suma de comunidades {suma:,.1f} no cuadra con el total {total:,.1f}")


def _liquidacion_anio(anio: int, ruta: Path) -> list[dict]:
    es_pdf = ruta.suffix.lower() == ".pdf"
    c = _cuadros_pdf(ruta) if es_pdf else _cuadros_xlsx(ruta)
    faltan = [k for k in ("pob", "trib", "homog", "coop", "final") if k not in c]
    if faltan:
        raise ValueError(f"{anio}: faltan cuadros {faltan} en {ruta.name}")

    pob = _por_ccaa(c["pob"], 20)
    trib = _por_ccaa(c["trib"], 3)
    homog = _por_ccaa(c["homog"], 6)
    coop = _por_ccaa(c["coop"], 1)
    final = _por_ccaa(c["final"], 7)

    if anio == 2009:
        fg = _por_ccaa(c["fg"], 6)
        recfin = {}
        for cod, h in homog.items():
            cap = trib[cod][0] + trib[cod][1]
            recfin[cod] = [cap, fg[cod][3], h[2] - cap - fg[cod][3], h[2]]
        # 2009: (1) no sujetos (2) sujetos (3) total (4) no homogéneas ... (7) capacidad fiscal
        homog = {cod: [h[2], h[3]] + h[4:] for cod, h in homog.items()}
    else:
        recfin = _por_ccaa(c["recfin"], 4)

    filas = []
    for cod in sorted(pob):
        if cod == "00":
            continue
        p, t, r, h, f = pob[cod], trib[cod], recfin[cod], homog[cod], final[cod]
        fcoop = coop.get(cod, [0.0])[-1]
        if anio <= 2013:
            fconv = f[6]
            fcomp = fconv - fcoop
        else:
            fcomp, fcoop_final = f[6], f[7]
            if abs(fcoop_final - fcoop) > 1:
                raise ValueError(f"{anio} {cod}: Fondo de Cooperación {fcoop_final} != {fcoop}")
            fconv = fcomp + fcoop
        if abs(r[0] + r[1] + r[2] - r[3]) > 5:
            raise ValueError(f"{anio} {cod}: recursos del sistema no cuadran {r}")
        if abs(h[0] - r[3]) > 5:
            raise ValueError(f"{anio} {cod}: recursos de 2.2.1 y 2.2.3 distintos {h[0]} {r[3]}")
        filas.append({
            "anio": anio,
            "cod_ccaa": cod,
            "comunidad_fuente": next(n for n, _ in c["pob"] if _cod_ccaa(n) == cod),
            "poblacion": int(round(p[0])),
            "poblacion_ajustada": int(round(p[-1])),
            "tributos_no_sujetos_miles": t[0],
            "tributos_sujetos_miles": t[1],
            "capacidad_tributaria_miles": r[0],
            "fondo_garantia_miles": r[1],
            "fondo_suficiencia_miles": r[2],
            "recursos_sistema_miles": r[3],
            "competencias_no_homogeneas_miles": h[1],
            "capacidad_fiscal_miles": h[-2],
            "fondo_competitividad_miles": fcomp,
            "fondo_cooperacion_miles": fcoop,
            "fondos_convergencia_miles": fconv,
            "formato_fuente": "pdf" if es_pdf else "xlsx",
        })
    if len(filas) != 15:
        raise ValueError(f"{anio}: {len(filas)} comunidades en vez de 15")
    _cuadra(anio, "población", {x["cod_ccaa"]: x["poblacion"] for x in filas}, pob.get("00", [None])[0], tol=2)
    _cuadra(anio, "Fondo de Garantía", {x["cod_ccaa"]: x["fondo_garantia_miles"] for x in filas},
            recfin.get("00", [None, None])[1] if anio > 2009 else None)
    _cuadra(anio, "recursos", {x["cod_ccaa"]: x["recursos_sistema_miles"] for x in filas},
            recfin.get("00", [None] * 4)[3] if anio > 2009 else None)
    return filas


@dlt.resource(name="financiacion_liquidacion", write_disposition="replace")
def financiacion_liquidacion():
    anio = 2009
    while True:
        if anio in LIQUIDACIONES:
            fichero = LIQUIDACIONES[anio]
        else:
            fichero = PATRON_LIQUIDACION.format(anio=anio)
        ext = fichero.rsplit(".", 1)[1]
        ruta = _descargar(CDI_CCAA + fichero, f"cuadros_{anio}.{ext}", obligatorio=anio <= 2024)
        if ruta is None:
            log.info("Liquidación %s aún no publicada", anio)
            break
        filas = _liquidacion_anio(anio, ruta)
        log.info("Liquidación %s: %s comunidades", anio, len(filas))
        yield from filas
        anio += 1


# ---------------------------------------------------------------------------
# 2) Entregas a cuenta
# ---------------------------------------------------------------------------

def _entregas_anio(anio: int, ruta: Path) -> list[dict]:
    wb = openpyxl.load_workbook(ruta, read_only=True, data_only=True)
    ws = wb.worksheets[0]
    filas = []
    for nombre, nums in _filas_xlsx(ws):
        cod = _cod_ccaa(nombre)
        if not cod or cod == "00" or len(nums) != 13:
            continue
        if any(x["cod_ccaa"] == cod for x in filas):
            continue
        filas.append({
            "anio": anio,
            "cod_ccaa": cod,
            "irpf_meur": nums[0],
            "iva_meur": nums[1],
            "impuestos_especiales_meur": nums[8],
            "impuestos_cedidos_meur": nums[9],
            "fondo_suficiencia_meur": nums[10],
            "fondo_garantia_meur": nums[11],
            "total_meur": nums[12],
        })
    if len(filas) != 15:
        log.warning("Entregas a cuenta %s: formato no reconocido (%s comunidades), se descarta", anio, len(filas))
        return []
    return filas


@dlt.resource(name="financiacion_entregas_cuenta", write_disposition="replace")
def financiacion_entregas_cuenta():
    anio = 2020
    while True:
        fichero = ENTREGAS.get(anio, PATRON_ENTREGAS.format(anio=anio))
        # El del año en curso se actualiza (real decreto-ley de actualización): se pide siempre
        ruta = _descargar(CDI_CCAA + fichero, f"entregas_{anio}.xlsx", obligatorio=anio <= 2025,
                          refrescar=anio >= 2026)
        if ruta is None:
            break
        yield from _entregas_anio(anio, ruta)
        anio += 1


# ---------------------------------------------------------------------------
# 3) SCPT (balanzas fiscales)
# ---------------------------------------------------------------------------

def _scpt_textos(ruta: Path) -> list[str]:
    with pdfplumber.open(ruta) as pdf:
        return [p.extract_text() or "" for p in pdf.pages]


def _tras_titulo(paginas: list[str], patron: str) -> str | None:
    for texto in paginas:
        m = re.search(patron, texto, re.I)
        if m:
            return texto[m.end():]
    return None


def _filas_scpt(texto: str, n: int) -> dict[str, list[float]]:
    out: dict[str, list[float]] = {}
    for nombre, nums in _filas_pdf(texto.replace("%", "")):
        cod = _cod_ccaa(nombre, exacto=False) if _norm(nombre) not in ("total",) else None
        if _norm(nombre) == "espana":
            cod = "00"
        if cod and cod not in out and len(nums) == n:
            out[cod] = nums
        if len(out) == 18:
            break
    return out


@dlt.resource(name="financiacion_scpt_saldos", write_disposition="replace")
def financiacion_scpt_saldos():
    for anio, fichero in SCPT.items():
        ruta = _descargar(CDI_SCPT + fichero, f"scpt_{anio}.pdf")
        texto = _tras_titulo(_scpt_textos(ruta), r"Cuadro \d+: Saldos fiscales relativos")
        if texto is None:
            raise ValueError(f"SCPT {anio}: no se encuentra el cuadro de saldos relativos")
        filas = _filas_scpt(texto, 7)
        # 7 columnas: ingresos, gasto y total (millones), total/PIB y los tres per cápita.
        # España viene con 6 ceros y no entra.
        if len([c for c in filas if c != "00"]) != 17:
            raise ValueError(f"SCPT {anio}: {len(filas)} filas de saldos")
        suma = sum(v[2] for c, v in filas.items() if c != "00")
        log.info("SCPT %s: suma de saldos relativos %s (Ceuta y Melilla fuera)", anio, suma)
        for cod, v in sorted(filas.items()):
            yield {
                "anio": anio,
                "cod_ccaa": cod,
                "saldo_ingresos_meur": v[0],
                "saldo_gasto_meur": v[1],
                "saldo_meur": v[2],
                "saldo_pct_pib": v[3],
                "saldo_ingresos_eur_hab": v[4],
                "saldo_gasto_eur_hab": v[5],
                "saldo_eur_hab": v[6],
            }


@dlt.resource(name="financiacion_scpt_homogenea", write_disposition="replace")
def financiacion_scpt_homogenea():
    for anio, fichero in SCPT.items():
        ruta = _descargar(CDI_SCPT + fichero, f"scpt_{anio}.pdf")
        paginas = _scpt_textos(ruta)
        euros = _tras_titulo(paginas, r"Cuadro \d+: Financiaci.n regional a competencias homog.neas, euros per c.pita")
        indices = _tras_titulo(paginas, r"Cuadro \d+: .ndices de financiaci.n a competencias homog.neas")
        if euros is None or indices is None:
            log.info("SCPT %s: sin cuadros de financiación homogénea (solo gráfico)", anio)
            continue
        e = _filas_scpt(euros, 6)
        i = _filas_scpt(indices, 4)
        if len([c for c in e if c != "00"]) != 17 or len([c for c in i if c != "00"]) != 17:
            raise ValueError(f"SCPT {anio}: financiación homogénea incompleta {len(e)} {len(i)}")
        for cod in sorted(e):
            v, w = e[cod], i.get(cod)
            yield {
                "anio": anio,
                "cod_ccaa": cod,
                "ingresos_homogeneizados_eur_hab": v[0],
                "cupo_aportacion_eur_hab": v[1],
                "ajuste_competencias_eur_hab": v[2],
                "financiacion_igual_esfuerzo_eur_hab": v[3],
                "sobreesfuerzo_fiscal_eur_hab": v[4],
                "financiacion_observada_eur_hab": v[5],
                "indice_hab_igual_esfuerzo": w[0] if w else None,
                "indice_hab_ajustado_igual_esfuerzo": w[1] if w else None,
                "indice_hab_observada": w[2] if w else None,
                "indice_hab_ajustado_observada": w[3] if w else None,
            }


@dlt.source(name="financiacion")
def financiacion():
    return [
        financiacion_liquidacion,
        financiacion_entregas_cuenta,
        financiacion_scpt_saldos,
        financiacion_scpt_homogenea,
    ]
