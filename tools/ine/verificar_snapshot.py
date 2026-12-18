"""Compara las muestras oficiales obtenidas vía MCP con la nueva ingesta local."""
import json
from datetime import datetime
from pathlib import Path

def verificar(mcp_path='data/ine-mcp-prueba.json', snapshot_path='data/vida-verificada.json'):
    steps=json.loads(Path(mcp_path).read_text(encoding='utf-8'))
    response=json.loads(steps[-1]['result']['content'][0]['text'])
    local=json.loads(Path(snapshot_path).read_text(encoding='utf-8'))
    index={(r['tabla'],r['cod_serie'],r['periodo']):r for r in local}
    verified=[]
    for table in response['results']:
        if table.get('error') or not table.get('results'):
            raise ValueError(f'No hay muestra oficial para {table["table_id"]}')
        if table['table_id']=='76125':
            continue  # IPC tiene su prueba dbt de coherencia; aquí se verifican series nuevas.
        for series in table['results']:
            for obs in series['Data']:
                key=(table['table_id'],series['COD'],obs['Fecha'][:10])
                expected=float(obs['Valor'])*float(series['Escala']['Factor'])
                row=index[key]
                if abs(expected-row['valor'])>1e-6:
                    raise ValueError(f'Diferencia: {key}: {expected} != {row["valor"]}')
                verified.append({'tabla':key[0],'serie':key[1],'periodo':key[2],'valor':row['valor'],'unidad':row['unidad'],'fuente':table['source']})
    Path('data/ine-verificacion.json').write_text(json.dumps(verified,ensure_ascii=False,indent=2),encoding='utf-8')
    print(f'{len(verified)} observaciones coinciden con la extracción del MCP oficial')

if __name__=='__main__': verificar()
