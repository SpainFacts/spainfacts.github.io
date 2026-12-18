"""Series verificadas de EPF, flujos EPA, proyección de hogares y uso de Internet.

Conserva serie, unidad, escala, estado y URL oficial. No agrega categorías ni
confunde proyecciones con observaciones. Una respuesta vacía aborta la carga.
"""
from datetime import datetime, timedelta, timezone
import json
import math
from pathlib import Path
import re

import dlt
import requests
from requests.adapters import HTTPAdapter
from urllib3.util.retry import Retry

TABLAS = {'73991': 'epf', '66257': 'flujos', '54562': 'hogares', '45877': 'digital'}
BASE = 'https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/'

def normalizar(tabla, series, extraido=None):
    extraido = extraido or datetime.now(timezone.utc).isoformat()
    for s in series:
        partes = [x.strip() for x in s['Nombre'].split('. ') if x.strip()]
        tema = TABLAS[tabla]
        if tema == 'epf':
            if len(partes) != 4 or partes[1:3] != ['Dato base', 'Gasto medio por hogar']:
                continue
            territorio, categoria = partes[0], partes[3]
            origen = destino = None
        elif tema == 'flujos':
            if len(partes) != 6 or partes[1] != 'Ambos sexos':
                continue
            territorio = partes[0]
            destino = partes[2].replace(' (trimestre actual)', '')
            origen = partes[3].replace(' (trimestre anterior)', '')
            if destino == 'Total' or origen in ('Total', 'No consta'):
                continue
            categoria = origen + ' → ' + destino
        elif tema == 'hogares':
            tamanos = {'Total', '1', '2', '3', '4 y más', 'Tamaño medio del hogar'}
            if len(partes) != 2 or len(set(partes) & tamanos) != 1:
                raise ValueError(f'Dimensiones inesperadas en {tabla}: {s["Nombre"]}')
            categoria = next(x for x in partes if x in tamanos)
            territorio = next(x for x in partes if x not in tamanos)
            origen = destino = None
        else:
            if len(partes) != 3 or partes[-1] != 'Dato base':
                raise ValueError(f'Dimensiones inesperadas en {tabla}: {s["Nombre"]}')
            territorio, categoria = partes[1], 'Uso de Internet (16–74 años)'
            origen = destino = None
        factor = float(s.get('Escala', {}).get('Factor') or 1)
        for dato in s.get('Data', []):
            valor = dato.get('Valor')
            if valor is None or dato.get('Secreto'):
                continue
            valor = float(valor) * factor
            if not math.isfinite(valor):
                raise ValueError(f'Valor no finito: {tabla}/{s["COD"]}')
            fecha = (datetime.fromtimestamp(dato['Fecha'] / 1000, timezone.utc) + timedelta(hours=12)).date()
            yield dict(tema=tema, tabla=tabla, cod_serie=s['COD'], serie=s['Nombre'],
                territorio=territorio, categoria=categoria, origen=origen, destino=destino,
                periodo=fecha.isoformat(), periodo_txt=dato['NombrePeriodo'], anio=int(dato['Anyo']),
                valor=valor, unidad='%' if tema == 'digital' else s['Unidad']['Nombre'],
                escala_original=factor, es_proyeccion=tema == 'hogares',
                estado=dato.get('TipoDato', {}).get('Nombre', ''), extraido_en=extraido,
                url_fuente=f'https://www.ine.es/jaxiT3/Tabla.htm?t={tabla}')

def descargar():
    session = requests.Session()
    session.mount('https://', HTTPAdapter(max_retries=Retry(total=3, backoff_factor=1, status_forcelist=[429, 502, 503, 504])))
    filas = []
    for tabla in TABLAS:
        respuesta = session.get(BASE + tabla, params={'det': 2}, timeout=(15, 120))
        respuesta.raise_for_status()
        lote = list(normalizar(tabla, respuesta.json()))
        if not lote:
            raise ValueError(f'La tabla {tabla} no produjo filas: se conserva la publicación anterior')
        filas.extend(lote)
    claves = [(f['tabla'], f['cod_serie'], f['periodo']) for f in filas]
    if len(claves) != len(set(claves)):
        raise ValueError('Observaciones duplicadas en INE')
    return filas

@dlt.source(name='vida')
def vida():
    @dlt.resource(name='ine_vida', write_disposition='replace')
    def observaciones():
        yield from descargar()
    return observaciones

if __name__ == '__main__':
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument('--json', help='Exporta un snapshot local sin tocar bases de datos')
    args = p.parse_args()
    if args.json:
        datos = descargar()
        salida = Path(args.json)
        salida.parent.mkdir(parents=True, exist_ok=True)
        salida.write_text(json.dumps(datos, ensure_ascii=False), encoding='utf-8')
        print(f'{len(datos)} observaciones verificadas -> {salida}')
    else:
        from ingestion.destino import pipeline
        print(pipeline('vida').run(vida()))
