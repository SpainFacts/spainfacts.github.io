"""Convierte el cargos.json de competencias en el seed transform/seeds/cargos_gobiernos.csv.

Arranque del seed `cargos_gobiernos` (mart `gobiernos_cargos`): quién está HOY al frente de
cada órgano. Después del arranque el seed se mantiene a mano (ver
docs/elaboracion-propia/cargos.md); volver a lanzar este script solo si se quiere rehacer el
seed desde un cargos.json más reciente (sobrescribe las ediciones manuales).

Uso:
  python tools/cargos/json_a_seed.py [ruta/a/cargos.json] [--salida transform/seeds/cargos_gobiernos.csv]

Reglas:
- `organo` es EXACTAMENTE el nombre que trae cargos.json (el consumidor empareja por él):
  `cargo` de cada presidencia, `nombre` de ministerios, consejerías y defensores.
- Comunidades: ISO 3166-2 (ES-AN...) → código INE (01-19). Provincias: código INE tal cual.
  Islas: `cod` = nombre de la isla tal como viene.
- `desde` se copia tal cual (AAAA-MM-DD, AAAA-MM o AAAA): el mart solo lo convierte a fecha
  cuando es completo y deja el texto en `desde_texto`.
- `fecha_revision`: la de cada bloque de consejerías (`consejerias_revision`) para las
  consejerías; la general del fichero para todo lo demás.
- Los defensores no traen titular ni partido en cargos.json: quedan vacíos.
"""

from __future__ import annotations

import argparse
import csv
import json
import re
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
ENTRADA = REPO / "data" / "huecos" / "encargos" / "competencias" / "cargos.json"
SALIDA = REPO / "transform" / "seeds" / "cargos_gobiernos.csv"

ISO_INE = {
    "ES-AN": "01", "ES-AR": "02", "ES-AS": "03", "ES-IB": "04", "ES-CN": "05", "ES-CB": "06",
    "ES-CL": "07", "ES-CM": "08", "ES-CT": "09", "ES-VC": "10", "ES-EX": "11", "ES-GA": "12",
    "ES-MD": "13", "ES-MC": "14", "ES-NC": "15", "ES-PV": "16", "ES-RI": "17", "ES-CE": "18",
    "ES-ML": "19",
}
COLUMNAS = ["nivel", "cod", "tipo", "institucion", "organo", "titular", "partido", "desde",
            "vicepresidencia", "web", "fuente", "fecha_revision"]


def institucion_autonomica(cargo: str) -> str:
    """«Presidencia de la Junta de Andalucía» → «Junta de Andalucía»."""
    m = re.search(r"\(Presidencia del (.+)\)", cargo)  # «Lehendakaritza (Presidencia del Gobierno Vasco)»
    if m:
        return m.group(1)
    return re.sub(r"^Presidencia (?:del |de la |de les |de )", "", cargo).strip()


def _limpio(v):
    if v is None:
        return ""
    return str(v).strip()


def filas(datos: dict) -> list[dict]:
    revision = datos["fecha_revision"]
    salida: list[dict] = []

    def fila(**k):
        f = {c: _limpio(k.get(c)) for c in COLUMNAS}
        f["fecha_revision"] = _limpio(k.get("fecha_revision") or revision)
        salida.append(f)

    # Estado
    p = datos["estado"]["presidencia"]
    fila(nivel="estatal", cod="00", tipo="presidencia", institucion="Gobierno de España",
         organo=p["cargo"], titular=p.get("nombre"), partido=p.get("partido"), desde=p.get("desde"),
         web=p.get("web"), fuente=p.get("fuente"))
    for m in datos["estado"]["ministerios"]:
        fila(nivel="estatal", cod="00", tipo="ministerio", institucion="Gobierno de España",
             organo=m["nombre"], titular=m.get("titular"), partido=m.get("partido"), desde=m.get("desde"),
             vicepresidencia=m.get("vicepresidencia"), web=m.get("web"), fuente=m.get("fuente"))
    dp = datos.get("reclamar", {}).get("defensor_pueblo")
    if dp:
        fila(nivel="estatal", cod="00", tipo="defensor", institucion=dp["nombre"], organo=dp["nombre"],
             web=dp.get("web"), fuente=dp.get("web"))

    # Comunidades autónomas
    for iso, c in datos["ccaa"].items():
        cod = ISO_INE[iso]
        inst = institucion_autonomica(c["cargo"])
        fila(nivel="autonomico", cod=cod, tipo="presidencia", institucion=inst, organo=c["cargo"],
             titular=c.get("nombre"), partido=c.get("partido"), desde=c.get("desde"),
             web=c.get("web"), fuente=c.get("fuente"))
        for x in c.get("consejerias") or []:
            fila(nivel="autonomico", cod=cod, tipo="consejeria", institucion=inst, organo=x["nombre"],
                 titular=x.get("titular"), partido=x.get("partido"), desde=x.get("desde"),
                 vicepresidencia=x.get("vicepresidencia"), web=x.get("web"), fuente=x.get("fuente"),
                 fecha_revision=c.get("consejerias_revision"))
        d = c.get("defensor")
        if d:
            fila(nivel="autonomico", cod=cod, tipo="defensor", institucion=d["nombre"], organo=d["nombre"],
                 web=d.get("web"), fuente=d.get("web"))

    # Diputaciones (provinciales y forales)
    for cod, v in sorted(datos["intermedias"]["provincias"].items()):
        fila(nivel="provincial", cod=cod, tipo="presidencia", institucion=v["institucion"], organo=v["cargo"],
             titular=v.get("nombre"), partido=v.get("partido"), desde=v.get("desde"),
             web=v.get("web"), fuente=v.get("fuente"))

    # Cabildos y consells insulares
    for isla, v in datos["intermedias"]["islas"].items():
        fila(nivel="insular", cod=isla, tipo="presidencia", institucion=v["institucion"], organo=v["cargo"],
             titular=v.get("nombre"), partido=v.get("partido"), desde=v.get("desde"),
             web=v.get("web"), fuente=v.get("fuente"))
    return salida


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("entrada", nargs="?", default=str(ENTRADA))
    ap.add_argument("--salida", default=str(SALIDA))
    a = ap.parse_args()
    datos = json.loads(Path(a.entrada).read_text(encoding="utf-8"))
    lista = filas(datos)
    claves = [(f["nivel"], f["cod"], f["tipo"], f["organo"]) for f in lista]
    repetidas = {k for k in claves if claves.count(k) > 1}
    if repetidas:
        raise SystemExit(f"Claves repetidas (nivel, cod, tipo, organo): {sorted(repetidas)}")
    with open(a.salida, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=COLUMNAS, lineterminator="\n")
        w.writeheader()
        w.writerows(lista)
    cuenta: dict[tuple, int] = {}
    for f in lista:
        cuenta[(f["nivel"], f["tipo"])] = cuenta.get((f["nivel"], f["tipo"]), 0) + 1
    for k, n in sorted(cuenta.items()):
        print(f"{k[0]:<11} {k[1]:<12} {n}")
    print(f"{len(lista)} filas → {a.salida}")


if __name__ == "__main__":
    main()
