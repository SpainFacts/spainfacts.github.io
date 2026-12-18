"""Descubre tablas oficiales y guarda metadatos revisables. No escribe en producción."""
import argparse
import json
from pathlib import Path
import requests

BASE = 'https://servicios.ine.es/wstempus/js/ES/'

def get(endpoint, **params):
    r = requests.get(BASE + endpoint, params=params, timeout=(15, 90))
    r.raise_for_status()
    return r.json()

def main():
    p = argparse.ArgumentParser()
    p.add_argument('--operaciones', nargs='+', default=['314', '205', '70', '153'])
    p.add_argument('--salida', default='data/ine-descubrimiento.json')
    p.add_argument('--tablas', nargs='*')
    a = p.parse_args()
    resultado = {}
    if a.tablas:
        for tabla in a.tablas:
            resultado[tabla] = get('DATOS_TABLA/' + tabla, nult=8, det=2)
            print(tabla, len(resultado[tabla]), 'series')
        destino = Path(a.salida)
        destino.parent.mkdir(parents=True, exist_ok=True)
        destino.write_text(json.dumps(resultado, ensure_ascii=False), encoding='utf-8')
        return
    for op in a.operaciones:
        tablas = get('TABLAS_OPERACION/' + op)
        resultado[op] = tablas
        print(op, len(tablas), 'tablas')
    destino = Path(a.salida)
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text(json.dumps(resultado, ensure_ascii=False, indent=2), encoding='utf-8')

if __name__ == '__main__':
    main()
