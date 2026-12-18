"""Prueba reproducible del protocolo oficial; guarda respuestas y procedencia localmente."""
import asyncio
import json
from pathlib import Path
from mcp import ClientSession, StdioServerParameters
from mcp.client.stdio import stdio_client

async def main():
    root = Path(__file__).resolve().parents[2]
    executable = root / 'data/ine-mcp/.venv/Scripts/ine-mcp.exe'
    results = []
    async with stdio_client(StdioServerParameters(command=str(executable), args=[])) as (read, write):
        async with ClientSession(read, write) as session:
            await session.initialize()
            async def call(name, params):
                result = await session.call_tool(name, {'params': params})
                record = result.model_dump(mode='json')
                results.append({'tool': name, 'params': params, 'result': record})
                (root / 'data/ine-mcp-prueba.json').write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding='utf-8')
                print(name, 'error' if result.is_error else 'ok', flush=True)
                if result.is_error:
                    raise RuntimeError(str(record)[:1500])
                return json.loads(record['content'][0]['text'])
            await call('ine_select_operation', {'queries': ['IPC', 'EPF', 'EFPA']})
            await call('ine_select_multiple_tables', {'operations': [{'operation_id': x} for x in ['25', '314', '205']], 'top_n':500})
            groups = await call('ine_select_multiple_table_groups', {'requests':[{'table_id':x} for x in ['76125','73991','66257']]})
            requests = [{'table_id':t['table_id'],'group_id':str(g['Id']),'top_n':300} for t in groups['results_by_table'] for g in t['selected_variables']]
            values = await call('ine_select_multiple_values', {'requests':requests, 'det':0})
            wanted = {
                '76125': ['Índice general','Variación anual'],
                '73991': ['Total Nacional','Dato base','Gasto medio por hogar','Índice general'],
                '66257': ['Ambos sexos','Ocupados (trimestre actual)','Parados (trimestre anterior)']
            }
            extractions=[]
            for table, names in wanted.items():
                tv=[]
                for group in values['results']:
                    if group['table_id'] != table:
                        continue
                    matches=[v for v in group['selected_values'] if v['Nombre'] in names]
                    if len(matches) != 1:
                        raise ValueError(f'Filtro ambiguo/ausente: {table} {group["group_id"]}')
                    v=matches[0]
                    tv.append(str(v['FK_Variable'])+':'+str(v['Id']))
                extractions.append({'table_id':table,'tv':tv,'nult':2})
            result = await call('ine_select_multiple_table_data', {'requests':extractions,'det':2,'tip':'AM'})
            if 'error' in result:
                raise RuntimeError(str(result)[:1000])

if __name__ == '__main__':
    asyncio.run(main())
