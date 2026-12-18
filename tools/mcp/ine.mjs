// Federación opcional: el ejecutable lo configura el operador, nunca una consulta.
import { Client } from '@modelcontextprotocol/sdk/client/index.js';
import { StdioClientTransport } from '@modelcontextprotocol/sdk/client/stdio.js';
import { z } from 'zod';

export async function conectarINE(servidor, command, args=[]) {
    const cliente = new Client({name:'spainfacts-ine',version:'0.1.0'});
    await cliente.connect(new StdioClientTransport({command,args,stderr:'inherit'}));
    const permitidas = new Set(['ine_select_operation','ine_select_multiple_tables','ine_select_multiple_table_groups','ine_select_multiple_values','ine_select_multiple_table_data']);
    const {tools} = await cliente.listTools();
    let cola=Promise.resolve();
    for (const tool of tools.filter(t=>permitidas.has(t.name))) {
        servidor.registerTool(tool.name, {
            title: tool.title ?? tool.name,
            description: 'INE EN DIRECTO, no snapshot de SpainFacts. '+tool.description,
            inputSchema:{params:z.record(z.string(),z.unknown())},
            annotations:{readOnlyHint:true,openWorldHint:true}
        }, input=>{
            const result=cola.then(async()=>{
                try {
                    const r=await cliente.callTool({name:tool.name,arguments:input},undefined,{timeout:120000});
                    return {...r, content:[...r.content,{type:'text',text:JSON.stringify({procedencia:{servicio:'MCP oficial INE',modo:'directo',consultado:new Date().toISOString(),herramienta:tool.name,parametros:input.params}})}]};
                } catch(e) {return {isError:true,content:[{type:'text',text:'Error del MCP oficial INE: '+e.message}]};}
            });
            cola=result.catch(()=>{});return result;
        });
    }
    return cliente;
}
