"""Localiza en el BOE las resoluciones mensuales de la IGAE con la ejecución del Presupuesto del Estado
de diciembre de cada año (tema `defensa`). Módulo auxiliar de ingestion/defensa.py.

La IGAE (igae.pap.hacienda.gob.es) y la SEPG (sepg.pap.hacienda.gob.es) tienen un robots.txt que
prohíbe todo («Disallow: /»), así que no se descargan de allí. El artículo 136 de la Ley General
Presupuestaria obliga a publicar en el BOE cada mes las «Operaciones de ejecución del Presupuesto del
Estado y de sus modificaciones y operaciones de Tesorería»; la del mes de diciembre trae el cierre del
año (créditos iniciales, modificaciones, créditos definitivos, obligaciones reconocidas y pagos por
sección). Se publica entre febrero y junio del año siguiente en la sección III («Tesoro y Presupuestos.
Resúmenes») del Ministerio de Hacienda. Se busca con la API de datos abiertos del BOE (sumario diario,
https://www.boe.es/datosabiertos/api/boe/sumario/AAAAMMDD), que el robots.txt del BOE permite.
"""

from __future__ import annotations

import json
import logging
import re
import time
import unicodedata
from datetime import date, timedelta
from pathlib import Path

import requests

log = logging.getLogger(__name__)

UA = {"User-Agent": "Mozilla/5.0 (spainfacts.org; datos abiertos)", "Accept": "application/json"}
SUMARIO = "https://www.boe.es/datosabiertos/api/boe/sumario/{:%Y%m%d}"


def _norm(s: str) -> str:
    return unicodedata.normalize("NFKD", s or "").encode("ascii", "ignore").decode().lower()


def _items(sumario: dict):
    """Recorre todos los items (identificador, título, url_pdf) del sumario JSON del BOE."""
    def rec(x):
        if isinstance(x, dict):
            if "identificador" in x and "titulo" in x:
                pdf = x.get("url_pdf")
                yield x["identificador"], x["titulo"], (pdf.get("texto") if isinstance(pdf, dict) else pdf)
            for v in x.values():
                yield from rec(v)
        elif isinstance(x, list):
            for v in x:
                yield from rec(v)
    yield from rec(sumario)


def _es_resolucion_diciembre(titulo: str, anio: int) -> bool:
    t = _norm(titulo)
    # el título dice «del mes de diciembre de 2023» o, algunos años, «del mes de diciembre 2024»
    return ("intervencion general" in t and "ejecucion del presupuesto del estado" in t
            and re.search(rf"diciembre (de |del )?{anio}\b", t) is not None)


def _get_json(url: str, intentos: int = 4):
    for i in range(intentos):
        try:
            r = requests.get(url, headers=UA, timeout=90)
            if r.status_code == 404:
                return None
            r.raise_for_status()
            return r.json()
        except (requests.RequestException, ValueError) as e:
            if i == intentos - 1:
                log.warning("BOE: fallo en %s: %s", url, e)
                return None
            time.sleep(3 * (i + 1))


def _dias_busqueda(anio: int):
    """Días del año siguiente en que suele publicarse el cierre de diciembre, del más probable al menos."""
    a = anio + 1
    ini, fin = date(a, 1, 20), date(a, 7, 31)
    dias = [ini + timedelta(d) for d in range((fin - ini).days + 1)]
    dias = [d for d in dias if d.weekday() != 6]  # el BOE no sale en domingo
    centro = date(a, 4, 1)
    return sorted(dias, key=lambda d: abs((d - centro).days))


def _buscar_anio(anio: int):
    for dia in _dias_busqueda(anio):
        if dia > date.today():
            continue
        s = _get_json(SUMARIO.format(dia))
        if not s:
            continue
        for ident, titulo, pdf in _items(s):
            if _es_resolucion_diciembre(titulo, anio):
                return {"id": ident, "pdf": pdf, "titulo": titulo, "fecha": dia.isoformat()}
        time.sleep(0.2)
    return None


def localizar(anios, cache: Path, hilos: int = 4) -> dict:
    """{anio: {"id": BOE-A-..., "pdf": url, "titulo": ...}} guardado en cache/boe_igae_diciembre.json.

    Cada año se busca una sola vez: lo encontrado queda en la caché y las cargas siguientes solo
    buscan los años nuevos (la del año pasado aparece en primavera)."""
    from concurrent.futures import ThreadPoolExecutor

    fichero = cache / "boe_igae_diciembre.json"
    hechos = json.loads(fichero.read_text(encoding="utf-8")) if fichero.exists() else {}
    pendientes = [a for a in anios if str(a) not in hechos and date(a + 1, 2, 1) <= date.today()]
    with ThreadPoolExecutor(hilos) as ex:
        for anio, encontrado in zip(pendientes, ex.map(_buscar_anio, pendientes)):
            if encontrado:
                log.info("BOE: diciembre de %s -> %s (%s)", anio, encontrado["id"], encontrado["fecha"])
                hechos[str(anio)] = encontrado
                fichero.write_text(json.dumps(hechos, ensure_ascii=False, indent=1), encoding="utf-8")
            else:
                log.warning("BOE: no se encontró la resolución de diciembre de %s", anio)
    return {int(k): v for k, v in hechos.items()}


if __name__ == "__main__":
    import sys
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s")
    raiz = Path(__file__).resolve().parent.parent / "data" / "defensa_cache"
    raiz.mkdir(parents=True, exist_ok=True)
    desde, hasta = int(sys.argv[1]), int(sys.argv[2])
    print(localizar(range(desde, hasta + 1), raiz))
