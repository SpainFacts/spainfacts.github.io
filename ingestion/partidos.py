"""Fuente dlt de la financiación de los partidos políticos.

1) Subvenciones estatales anuales a los partidos con representación en el
   Congreso (Ministerio del Interior, publicadas en el BOE).
   Cada trimestre la Dirección General de Política Interior (antes la
   Subsecretaría) publica dos resoluciones en la sección III del BOE: lo abonado
   a cada formación para gastos de funcionamiento ordinario (art. 3 de la Ley
   Orgánica 8/2007; antes, LO 3/1987) y para gastos de seguridad. Publicarlas es
   obligatorio desde la LO 3/2015 (art. 3.9), pero el Ministerio lo hace desde
   los años noventa.
   - Lista de resoluciones: buscador del BOE
     https://www.boe.es/buscar/boe.php (títulos con «subvenciones» y
     «formaciones políticas»), por tramos de fechas de publicación (200
     resultados por página). /buscar/boe.php no está vetado en robots.txt.
   - Texto: https://www.boe.es/diario_boe/txt.php?id=BOE-A-AAAA-NNNN, una
     petición por resolución con pausa de 1 s; el HTML se guarda en
     data/partidos_cache/boe/ (los textos publicados no cambian).
   Trampas:
   - Hasta 2001 los importes van en pesetas («918.430.977 pesetas»); se pasan a
     euros a 166,386 pesetas por euro. Desde 2002, en euros con coma decimal.
   - Formato de lista «Nombre: importe pesetas.» (años noventa) o de tabla
     (celdas alternas nombre / importe). Algunas filas son solo la cabecera de
     una coalición («COALICIÓN SUMAR.» sin importe) y debajo van sus partidos
     con importe: se guarda la cabecera en `coalicion`.
   - El título dice el trimestre («durante el cuarto trimestre del ejercicio
     2024») y si es de funcionamiento o de seguridad. Algunas resoluciones
     agrupan dos trimestres o el año entero: se guarda `trimestres` (lista
     de trimestres cubiertos, texto «1,2»...).
   - Hay resoluciones de comunidades autónomas (Andalucía, Navarra) con títulos
     parecidos: se descartan (solo Ministerio del Interior).
   - Los importes de un mismo trimestre se reparten según las últimas
     elecciones al Congreso; las formaciones cambian de nombre (CiU, PDeCAT,
     Junts...): la equivalencia con las familias de partidos va en el seed
     partidos_formaciones.

2) Cuentas de los partidos fiscalizadas por el Tribunal de Cuentas.
   Informes de fiscalización de los estados contables de los partidos
   políticos (https://www.tcu.es, repositorio2/INFORME/<año>/I<n>.pdf; la URL
   redirige a /export/sites/portal/...). Informes y ejercicios: ver INFORMES_TCU.
   De cada informe se leen solo los anexos de resumen por formación:
   recursos públicos (subvenciones estatales, autonómicas, aportaciones de
   grupos parlamentarios y locales), recursos privados (cuotas, aportaciones de
   cargos públicos, donaciones, otros), endeudamiento con entidades de crédito
   y subvenciones electorales. Se extraen con pdfplumber, asignando cada
   importe a su columna por la posición horizontal de los importes de la fila
   TOTAL (las celdas vacías no se imprimen y el texto plano descuadra las
   columnas). Ver _parse_anexo_tcu.
   Trampas:
   - El formato de los anexos ha cambiado de un informe a otro (títulos,
     columnas); se localizan por el título del anexo y se normalizan las
     cabeceras a conceptos fijos (CONCEPTOS_TCU).
   - Los nombres de formación largos parten la línea: un renglón sin importes
     es el principio del nombre del siguiente.
   - Informes plurianuales (2009-2011, 2014-2015, 2018-2019) traen una tabla
     por ejercicio o columnas por ejercicio.
   - No se guardan datos personales: los anexos de donaciones nominativas no
     se leen.
   Licencia: los informes del Tribunal de Cuentas y el BOE son documentos
   oficiales de reutilización libre citando la fuente (Ley 37/2007).

Recursos (replace):
  partidos_boe_subvenciones   resolución x formación (importe en euros)
  partidos_tcu_cuadros        informe x ejercicio x anexo x formación x concepto
"""

from __future__ import annotations

import json
import logging
import re
import time
import unicodedata
from datetime import date
from pathlib import Path

import dlt
import requests

log = logging.getLogger(__name__)

REPO_ROOT = Path(__file__).resolve().parent.parent
CACHE = REPO_ROOT / "data" / "partidos_cache"
CABECERAS = {"User-Agent": "spainfacts.org; datos abiertos"}
PESETAS_EURO = 166.386

_sesion = requests.Session()
_sesion.headers.update(CABECERAS)


def _get(url: str, params=None, intentos: int = 4) -> requests.Response:
    for i in range(intentos):
        try:
            r = _sesion.get(url, params=params, timeout=120)
            if r.status_code >= 500:
                raise requests.HTTPError(f"{r.status_code}")
            r.raise_for_status()
            return r
        except (requests.ConnectionError, requests.Timeout, requests.HTTPError) as e:
            if i == intentos - 1:
                raise
            log.warning("Reintento %s (%s)", url, e)
            time.sleep(5 * (i + 1))
    raise RuntimeError("inalcanzable")


def _norm(t: str) -> str:
    t = unicodedata.normalize("NFKD", str(t or "")).encode("ascii", "ignore").decode().lower()
    return re.sub(r"\s+", " ", re.sub(r"[^a-z0-9 ]", " ", t)).strip()


def _importe(t: str) -> float | None:
    """'4.720.921,34' -> 4720921.34; '918.430.977' (pesetas) -> 918430977."""
    t = t.strip().rstrip(".").replace("\xa0", "").replace(" ", "")
    if not re.fullmatch(r"-?[\d.]+(,\d+)?", t):
        return None
    # erratas del BOE: «267.980.09» o «129.239.34» (punto en vez de coma decimal);
    # los importes en pesetas van siempre en grupos de tres cifras
    if "," not in t and re.search(r"\.\d{2}$", t):
        t = t[:-3] + "," + t[-2:]
    return float(t.replace(".", "").replace(",", "."))


# ---------------------------------------------------------------------------
# 1) BOE
BUSCADOR = "https://www.boe.es/buscar/boe.php"
TXT = "https://www.boe.es/diario_boe/txt.php"
TRAMOS_BOE = [("1990-01-01", "2004-12-31"), ("2005-01-01", "2014-12-31"), ("2015-01-01", "2099-12-31")]
TRIMESTRES = {"primer": 1, "segundo": 2, "tercer": 3, "tercero": 3, "cuarto": 4}


def _parametros_busqueda(desde: str, hasta: str) -> list[tuple[str, str]]:
    p = [("campo[0]", "ORIS")] + [(f"dato[0][{k}]", k) for k in ["1", "2", "3", "4", "5", "T"]]
    p += [("operador[0]", "and"), ("campo[1]", "TITULOS"), ("dato[1]", "subvenciones formaciones políticas"),
          ("operador[1]", "and")]
    for i, c in [(2, "DEM"), (3, "DOC"), (4, "NBOS"), (5, "NOF")]:
        p += [(f"campo[{i}]", c), (f"dato[{i}]", ""), (f"operador[{i}]", "and")]
    p += [("operador[6]", "and"), ("campo[6]", "FPU"), ("dato[6][0]", desde), ("dato[6][1]", hasta),
          ("page_hits", "200"), ("sort_field[0]", "FPU"), ("sort_order[0]", "asc"),
          ("sort_field[1]", "ORI"), ("sort_order[1]", "asc"), ("sort_field[2]", "REF"),
          ("sort_order[2]", "asc"), ("accion", "Buscar")]
    return p


def _lista_boe() -> list[tuple[str, str]]:
    """[(id BOE, departamento)] de las resoluciones que casan con la búsqueda."""
    from bs4 import BeautifulSoup

    ids: dict[str, str] = {}
    for desde, hasta in TRAMOS_BOE:
        hasta = min(hasta, date.today().isoformat())
        r = _get(BUSCADOR, params=_parametros_busqueda(desde, hasta))
        s = BeautifulSoup(r.text, "lxml")
        pag = s.find(class_="paginar")
        total = re.search(r"de (\d+)", pag.get_text(" ", strip=True)) if pag else None
        if total and int(total.group(1)) > 200:
            raise RuntimeError(f"Más de 200 resultados entre {desde} y {hasta}: partir el tramo")
        for li in s.select("li.resultado-busqueda"):
            a = li.find("a", href=True)
            m = re.search(r"id=(BOE-A-\d{4}-\d+)", a["href"] if a else "")
            dep = li.find("p", class_="linea-dem")
            if m:
                ids[m.group(1)] = dep.get_text(" ", strip=True) if dep else ""
        time.sleep(1)
    return sorted(ids.items())


def _texto_boe(boe_id: str) -> str:
    f = CACHE / "boe" / f"{boe_id}.html"
    if f.exists():
        return f.read_text(encoding="utf-8")
    r = _get(TXT, params={"id": boe_id})
    r.encoding = "utf-8"
    f.parent.mkdir(parents=True, exist_ok=True)
    f.write_text(r.text, encoding="utf-8")
    time.sleep(1)
    return r.text


def _parse_titulo(titulo: str) -> dict | None:
    t = _norm(titulo)
    if "subvenciones" not in t or "formaciones politicas" not in t:
        return None
    if "seguridad" in t:
        tipo = "seguridad"
    elif "funcionamiento" in t or "mantenimiento" in t or "subvenciones estatales anuales" in t:
        tipo = "funcionamiento"
    else:
        return None
    m = re.search(r"(?:ejercicio|ano)(?: de)? (\d{4})\s*$", t) or re.search(r"(?:ejercicio|ano)(?: de)? (\d{4})", t)
    if not m:
        return None
    ejercicio = int(m.group(1))
    trs = []
    for palabra, n in TRIMESTRES.items():
        if re.search(rf"\b{palabra}\b", t) and n not in trs:
            trs.append(n)
    if "trimestre" not in t:
        trs = []  # ejercicio completo u otro periodo: se marca sin trimestre
    return {"tipo": tipo, "ejercicio": ejercicio, "trimestres": ",".join(str(x) for x in sorted(trs))}


def _parse_boe(boe_id: str, html: str) -> list[dict]:
    from bs4 import BeautifulSoup

    s = BeautifulSoup(html, "lxml")
    h = s.find("h3", class_="documento-tit")
    if not h:
        return []
    titulo = h.get_text(" ", strip=True)
    meta = _parse_titulo(titulo)
    if not meta:
        return []
    fecha_pub = None
    m = re.search(r"BOE-A-(\d{4})", boe_id)
    meses = ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto",
             "septiembre", "octubre", "noviembre", "diciembre"]
    for dt in s.select("dl dt"):
        if "Publicado en" not in dt.get_text():
            continue
        dd = dt.find_next_sibling("dd")
        mm = re.search(r"de (\d{1,2}) de ([a-z]+) de (\d{4})", dd.get_text(" ", strip=True) if dd else "")
        if mm and mm.group(2) in meses:
            fecha_pub = date(int(mm.group(3)), meses.index(mm.group(2)) + 1, int(mm.group(1)))
        break
    cuerpo = s.find(id="textoxslt")
    if not cuerpo:
        return []
    texto = cuerpo.get_text("\n", strip=True)
    # Correcciones de erratas (solo 2017, primer trimestre): las que corrigen unas
    # líneas («donde dice... debe decir») se descartan; las que sustituyen el
    # listado entero sustituyen a la resolución original (lo hace el staging).
    sustituye = False
    if _norm(titulo).startswith("correccion"):
        if "queda sustituido" not in _norm(texto):
            return []
        sustituye = True
    pesetas = "pesetas" in _norm(texto)
    # El título dice el trimestre en que se abona, pero a veces se pagan juntos
    # varios (julio de 2024: «correspondientes al primer y segundo trimestre»)
    mc = re.search(r"correspondientes? al ((?:\w+(?:,| y)? )+)trimestres?", _norm(texto))
    if mc and meta["trimestres"]:
        trs = sorted({n for p, n in TRIMESTRES.items() if re.search(rf"\b{p}\b", mc.group(1))})
        if len(trs) > 1:
            meta = {**meta, "trimestres": ",".join(str(x) for x in trs)}
    # espacios de anchura cero y viñetas («• PARTIDO POPULAR»); dos formaciones en un
    # mismo párrafo («Izquierda Unida: 168.544.209 pesetas. Convergencia i Unió: ...»)
    texto = re.sub(r"[​‌‍﻿•]", "", texto)
    texto = re.sub(r"(pesetas\.)\s+(?=\S)", r"\1\n", texto)
    lineas = [l.strip() for l in texto.split("\n") if l.strip()]
    # Saltar el preámbulo: empezar tras la frase «siguientes cantidades»
    ini = 0
    for i, l in enumerate(lineas):
        if "siguientes cantidades" in _norm(l) or "las cantidades siguientes" in _norm(l):
            ini = i + 1
            break
    filas: list[dict] = []
    coalicion = None
    pendiente: str | None = None
    # Tabla aplanada en dos columnas (p. ej. BOE-A-2001-8069): primero todos los
    # nombres y luego todos los importes. Las cabeceras de coalición acaban en «:»
    # y no tienen importe.
    cuerpo_l = []
    for l in lineas[ini:]:
        n = _norm(l)
        if n.startswith("lo que se hace publico") or n.startswith("madrid") or n.startswith("de conformidad"):
            break
        if n in {"formacion politica", "formacion", "cuantia", "euros", "", "entidad", "importe",
                 "formaciones politicas", "cuantia euros", "pesetas"}:
            continue
        cuerpo_l.append(l)
    es_imp = [_importe(l) is not None for l in cuerpo_l]
    if sum(es_imp) >= 3 and es_imp == sorted(es_imp):  # nombres... y luego importes...
        nombres = [l for l, e in zip(cuerpo_l, es_imp) if not e and not l.endswith(":")
                   and not _norm(l).startswith("total")]
        importes = [_importe(l) for l, e in zip(cuerpo_l, es_imp) if e]
        if any(_norm(l).startswith("total") for l in cuerpo_l) and len(importes) == len(nombres) + 1:
            importes = importes[:-1]  # la última cifra es el total
        if len(nombres) == len(importes):
            filas = [{"formacion": a, "importe": b, "coalicion": None} for a, b in zip(nombres, importes)]
            lineas = []  # ya resuelto
        else:
            log.warning("BOE %s: %d nombres y %d importes en columnas", boe_id, len(nombres), len(importes))
    for l in lineas[ini:]:
        n = _norm(l)
        if n.startswith("lo que se hace publico") or n.startswith("madrid") or n.startswith("de conformidad"):
            break
        if n in {"formacion politica", "formacion", "cuantia", "euros", "", "entidad", "importe",
                 "formaciones politicas", "cuantia euros", "pesetas", "total"} or n.startswith("total"):
            if n.startswith("total"):
                pendiente = None
            continue
        # Formato «Nombre: 123.456 pesetas.» / «Nombre: 123,45 euros»
        # o «Nombre / 865.016.388» (1997-2001)
        mm = re.match(r"^(.*?)\s*[:/]\s*([\d.]+(?:,\d+)?)\s*(pesetas|euros)?\.?$", l) \
            or re.match(r"^(.*[A-Za-zÀ-ÿ)].*?)\s+([\d.]+(?:,\d+)?)\s*(pesetas|euros)?\.?$", l)
        if mm:
            filas.append({"formacion": mm.group(1).strip(), "importe": _importe(mm.group(2)), "coalicion": None})
            pendiente = None
            continue
        imp = _importe(l)
        if imp is not None:
            if pendiente:
                filas.append({"formacion": pendiente, "importe": imp, "coalicion": coalicion})
                pendiente = None
                coalicion = None  # solo se sabe seguro para la primera fila tras la cabecera
            continue
        if pendiente:
            # dos nombres seguidos: el primero era cabecera de coalición
            coalicion = pendiente.rstrip(".:").strip()
        pendiente = l
    salida = []
    for f in filas:
        if f["importe"] is None:
            continue
        eur = f["importe"] / PESETAS_EURO if pesetas else f["importe"]
        # párrafo de abono atrasado (cuarto trimestre de 2023, Nueva Canarias):
        # «... a la formación política NUEVA CANARIAS de las subvenciones ... por una cuantía de»
        m2 = re.search(r"(?i)formaci[oó]n pol[ií]tica\s+(.+?)\s+de las subvenciones", f["formacion"])
        if m2:
            f["formacion"] = m2.group(1)
        salida.append({
            "boe_id": boe_id, "fecha_publicacion": fecha_pub, "titulo": titulo,
            "tipo": meta["tipo"], "ejercicio": meta["ejercicio"], "trimestres": meta["trimestres"],
            "formacion": f["formacion"].rstrip(".:").strip(), "coalicion": f.get("coalicion"),
            "importe_eur": round(eur, 2), "moneda_original": "pesetas" if pesetas else "euros",
            "importe_original": f["importe"], "sustituye_listado": sustituye,
        })
    return salida


@dlt.resource(name="partidos_boe_subvenciones", write_disposition="replace")
def partidos_boe_subvenciones():
    lista = _lista_boe()
    log.info("BOE: %d resoluciones candidatas", len(lista))
    n = 0
    for boe_id, dep in lista:
        if dep and "interior" not in _norm(dep):
            continue
        filas = _parse_boe(boe_id, _texto_boe(boe_id))
        if not filas:
            log.info("BOE %s sin filas (título no casa)", boe_id)
        n += len(filas)
        yield from filas
    log.info("BOE: %d filas", n)


# ---------------------------------------------------------------------------
# 2) Tribunal de Cuentas
TCU = "https://www.tcu.es/repositorio2/INFORME/"
# informe -> (ruta en el repositorio, ejercicios fiscalizados, páginas a leer:
# (desde, hasta) en numeración 0 del PDF; las tablas resumen están en el
# apartado de resultados generales o en los anexos)
INFORMES_TCU = {
    "I933": ("2012/I933.pdf", [2007], [(18, 30)]),
    "I988": ("2013/I988.pdf", [2008], [(18, 30)]),
    "I1001": ("2013/I1001.pdf", [2009, 2010, 2011], [(18, 34)]),
    "I1042": ("2014/I1042.pdf", [2012], [(18, 28)]),
    "I1108": ("2015/I1108.pdf", [2013], [(17, 26)]),
    "I1262": ("2017/I1262.pdf", [2014, 2015], [(955, 980)]),
    "I1378": ("2020/I1378.pdf", [2016], [(645, 668)]),
    "I1468": ("2022/I1468.pdf", [2017], [(540, 552)]),
    "I1532": ("2023/I1532.pdf", [2018, 2019], [(546, 560)]),
    "I1573": ("2024/I1573.pdf", [2020], [(419, 424)]),
}

RE_NUM = re.compile(r"^\(?-?[\d.]+,\d{2}\)?%?$|^\(?-?\d{1,3}(\.\d{3})+\)?$|^-?\d+,\d+%$")
RE_VACIO = re.compile(r"^-{1,3}$|^—$")

# Título del cuadro -> tabla
TABLAS_TCU = [
    (r"funcionamiento ordinario|financiacion publica|subvenciones publicas", "publica"),
    (r"subvenciones electorales", "electoral"),
    (r"cuotas aportaciones y donaciones|financiacion privada", "privada"),
    (r"deuda con entidades de credito|endeudamiento", "deuda"),
]

# Cabecera de columna -> concepto (el primero que case)
CONCEPTOS_TCU = [
    ("total deudas", "deuda_total"), ("deudas total balance", "deuda_pct_balance"),
    ("total balance", "deuda_pct_balance"), ("total ingresos privados", "total"),
    ("total subvenciones", "total"), ("total donaciones", "donaciones"),
    ("total cuotas", "cuotas_afiliados"),
    ("subvencion estatal", "subv_estatal"), ("subvenciones estatales", "subv_estatal"),
    ("gobiernos autonomicos", "subv_autonomica"), ("cortes generales", "cortes_generales"),
    ("asambleas", "asambleas_autonomicas"), ("entidades locales", "entidades_locales"),
    ("otras subvenciones", "otras_subvenciones"),
    ("cuotas", "cuotas_afiliados"), ("cargos publicos", "aportaciones_cargos"),
    ("donaciones", "donaciones"),
    ("otros recursos", "otros_privados"), ("otros", "otros_privados"),
    ("hipotecaria", "deuda_terceros"), ("terceros", "deuda_terceros"),
    ("largo plazo", "deuda_credito_lp"), ("corto plazo", "deuda_credito_cp"),
    ("electoral", "deuda_credito_electoral"), ("ordinaria", "deuda_credito_ordinaria"),
    ("total", "total"),
]

_NO_NOMBRE = re.compile(
    r"formacion|euros|subvencion|ejercicio|anexo|cuotas|aportacion|donacion|recursos|"
    r"tribunal|informe|estados contables|total|fuente|deuda|cuadro|registros contables|obligadas")


def _pdf_tcu(informe: str) -> Path:
    ruta, _, _ = INFORMES_TCU[informe]
    f = CACHE / "tcu" / f"{informe}.pdf"
    if not f.exists() or f.stat().st_size < 10000:
        r = _get(TCU + ruta)
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(r.content)
        time.sleep(2)
    return f


def _lineas(page) -> list[dict]:
    """Palabras de la página agrupadas en renglones por su posición vertical."""
    ws = page.extract_words(x_tolerance=1.5, keep_blank_chars=False)
    ws.sort(key=lambda w: (round(w["top"]), w["x0"]))
    lineas: list[dict] = []
    for w in ws:
        if lineas and abs(w["top"] - lineas[-1]["top"]) <= 3:
            lineas[-1]["ws"].append(w)
        else:
            lineas.append({"top": w["top"], "ws": [w]})
    for l in lineas:
        l["ws"].sort(key=lambda w: w["x0"])
        l["texto"] = " ".join(w["text"] for w in l["ws"])
        l["norm"] = _norm(l["texto"])
        l["nums"] = [w for w in l["ws"] if RE_NUM.match(w["text"]) or RE_VACIO.match(w["text"])]
    return lineas


def _num_tcu(t: str) -> float | None:
    if RE_VACIO.match(t):
        return None
    neg = t.startswith("(") and t.rstrip("%").endswith(")")
    v = _importe(t.strip("()%"))
    return -v if (neg and v is not None) else v


def _tipo_tabla(titulo: str) -> str | None:
    for patron, tabla in TABLAS_TCU:
        if re.search(patron, titulo):
            return tabla
    return None


def _concepto(cabecera: str) -> str:
    # sin espacios: algunas cabeceras salen letra a letra («a p o r t a c io n e s»)
    junta = cabecera.replace(" ", "")
    for clave, concepto in CONCEPTOS_TCU:
        if clave.replace(" ", "") in junta:
            return concepto
    return "valor"


def _es_titulo(l: dict) -> str | None:
    """Título de cuadro: renglón sin importes, casi todo en mayúsculas («INGRESOS ...
    SEGÚN Total», «(en euros)»), o corto («Deuda con entidades de crédito», 2016)."""
    if l["nums"]:
        return None
    letras = [c for c in re.sub(r"\([^)]*\)", "", l["texto"]) if c.isalpha()]
    mayus = sum(c.isupper() for c in letras) / len(letras) if letras else 0
    if mayus < 0.75 and len(l["texto"]) > 45:
        return None
    return _tipo_tabla(l["norm"])


def _es_total(l: dict) -> bool:
    return l["norm"].replace(" ", "").startswith("total") and len(l["nums"]) >= 1


def _parse_pagina_tcu(page, informe: str, pagina: int, ejercicios: list[int]) -> list[dict]:
    """Cuadros de una página: título (renglón en mayúsculas que casa con TABLAS_TCU),
    cabeceras, filas de formaciones y fila TOTAL (sus importes dan la posición de
    cada columna: los importes van alineados a la derecha)."""
    lineas = _lineas(page)
    filas: list[dict] = []
    i = 0
    while i < len(lineas):
        tabla = _es_titulo(lineas[i])
        if not tabla:
            i += 1
            continue
        titulo = lineas[i]["norm"]
        j = i + 1
        while j < len(lineas) and not _es_total(lineas[j]):
            if _es_titulo(lineas[j]) and any(lineas[k]["nums"] for k in range(i + 1, j)):
                break
            j += 1
        if j >= len(lineas) or not _es_total(lineas[j]):
            i += 1
            continue
        anclas = [w["x1"] for w in lineas[j]["nums"]]
        datos = [k for k in range(i + 1, j) if lineas[k]["nums"]]
        if not datos:
            i = j + 1
            continue
        k0 = datos[0]
        cab_ws = [w for k in range(i + 1, k0) for w in lineas[k]["ws"]]
        x_nombre = min(lineas[k]["ws"][0]["x0"] for k in datos)
        anios = [w for w in cab_ws if re.fullmatch(r"(19|20)\d\d", w["text"])]
        cabeceras = []
        for n, a in enumerate(anclas):
            izq = anclas[n - 1] + 2 if n else x_nombre + 120
            txt = " ".join(
                w["text"] for w in sorted(cab_ws, key=lambda w: (w["top"], w["x0"]))
                if w["x0"] < a + 5 and (w["x0"] + w["x1"]) / 2 > izq - 10
                and not re.fullmatch(r"(19|20)\d\d", w["text"]))
            anio = None
            if anios:
                anio = int(min(anios, key=lambda w: abs((w["x0"] + w["x1"]) / 2 - (a - 25)))["text"])
            cabeceras.append((_norm(txt), anio))
        m = re.search(r"(?:ejercicio|ejercicicio)s?\s+(\d{4})(?!\s*(?:y|a)\s*\d)", titulo)
        anio_titulo = int(m.group(1)) if m else None
        # Nombres partidos en dos renglones: el renglón sin importes se une a la
        # fila de datos más cercana en vertical (los importes van centrados en la celda)
        trozos: dict[int, list[tuple[float, str]]] = {}
        filas_datos = datos + [j]
        tops = sorted(lineas[d]["top"] for d in filas_datos)
        saltos = sorted(b - a for a, b in zip(tops, tops[1:]) if b - a > 4)
        paso = saltos[len(saltos) // 2] if saltos else 12
        # un renglón a un paso de fila entero es otra formación sin importes, no un trozo
        tope = min(14, 0.75 * paso)
        for k in range(i + 1, j):
            lk = lineas[k]
            if lk["nums"] or not lk["norm"] or _NO_NOMBRE.search(lk["norm"]) \
                    or lk["ws"][0]["x0"] > x_nombre + 15 or lk["top"] < lineas[k0]["top"] - 14:
                continue
            cerca = min(filas_datos, key=lambda d: abs(lineas[d]["top"] - lk["top"]))
            if abs(lineas[cerca]["top"] - lk["top"]) <= tope:
                trozos.setdefault(cerca, []).append((lk["top"], lk["texto"]))
        for k in filas_datos:
            lk = lineas[k]
            x_primero = lk["nums"][0]["x0"]
            nombre = " ".join(w["text"] for w in lk["ws"] if w["x1"] <= x_primero + 1 and w not in lk["nums"])
            partes = sorted(trozos.get(k, []) + [(lk["top"], nombre)])
            nombre = " ".join(p for _, p in partes if p).strip()
            es_total = k == j
            if not nombre and not es_total:
                continue
            for w in lk["nums"]:
                n = min(range(len(anclas)), key=lambda c: abs(anclas[c] - w["x1"]))
                if abs(anclas[n] - w["x1"]) > 30:
                    continue
                v = _num_tcu(w["text"])
                if v is None:
                    continue
                cab, anio = cabeceras[n]
                filas.append({
                    "informe": informe, "pagina": pagina + 1, "tabla": tabla, "titulo": titulo[:200],
                    "ejercicio": anio_titulo or anio or (ejercicios[0] if len(ejercicios) == 1 else None),
                    "formacion": "TOTAL" if es_total else nombre, "es_total": es_total,
                    "columna": n, "cabecera": cab[:200], "concepto": _concepto(cab),
                    "es_pct": w["text"].endswith("%"), "valor": v,
                })
        i = j + 1
    return filas


def _cuadros_tcu(informe: str) -> list[dict]:
    import pdfplumber

    cache = CACHE / "tcu" / f"{informe}.cuadros.json"
    if cache.exists():
        return json.loads(cache.read_text(encoding="utf-8"))
    _, ejercicios, rangos = INFORMES_TCU[informe]
    filas: list[dict] = []
    with pdfplumber.open(_pdf_tcu(informe)) as pdf:
        for desde, hasta in rangos:
            for p in range(desde, min(hasta, len(pdf.pages))):
                filas.extend(_parse_pagina_tcu(pdf.pages[p], informe, p, ejercicios))
    cache.write_text(json.dumps(filas, ensure_ascii=False), encoding="utf-8")
    return filas


@dlt.resource(name="partidos_tcu_cuadros", write_disposition="replace")
def partidos_tcu_cuadros():
    for informe in INFORMES_TCU:
        filas = _cuadros_tcu(informe)
        log.info("TCu %s: %d valores", informe, len(filas))
        yield from filas


@dlt.source(name="partidos")
def partidos():
    return [partidos_boe_subvenciones, partidos_tcu_cuadros]
