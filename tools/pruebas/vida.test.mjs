import test from 'node:test';
import assert from 'node:assert/strict';
import { cesta, periodoComun, csv } from '../../src/lib/vida.js';
import { estadoFuente, cambios } from '../publicacion.mjs';
import { validarRuta, serializar } from '../mcp/snapshot.mjs';

test('cesta ponderada, categorías equivalentes y cobertura incompleta',()=>{
 const g=[{categoria:'Alimentos',gasto:300},{categoria:'Servicios de educación',gasto:100}];
 assert.equal(cesta(g,[{grupo:'Alimentos',var_anual:4},{grupo:'Enseñanza',var_anual:2}]).tasa,3.5);
 assert.equal(cesta(g,[{grupo:'Alimentos',var_anual:4}]).tasa,null);
 assert.equal(cesta([{categoria:'Alimentos',gasto:-1}],[{grupo:'Alimentos',var_anual:4}]).tasa,null);
 assert.equal(cesta(g,[{grupo:'Alimentos',var_anual:NaN},{grupo:'Enseñanza',var_anual:2}]).tasa,null);
});
test('comparador exige último periodo común, sin mezclar fechas',()=>{
 assert.equal(periodoComun([{cod:'01',periodo:'2025-01-01',valor:1},{cod:'02',periodo:'2025-01-01',valor:2},{cod:'01',periodo:'2026-01-01',valor:3}],['01','02']),'2025-01-01');
 assert.equal(periodoComun([{cod:'01',periodo:'2025-01-01',valor:null}],['01']),null);
});
test('una fuente sin fecha no parece actualizada',()=>{
 const tabla={nombre:'electricidad_diaria',columnas:[{nombre:'fecha',max:'2026-09-10'}]};
 assert.equal(estadoFuente(tabla,new Date('2026-12-13')).estado,'retrasada');
 assert.equal(estadoFuente({...tabla,columnas:[]}).estado,'sin_fecha');
 const epa={nombre:'mercado_paro_trimestral',columnas:[{nombre:'trimestre',max:'2026-07-01'}]};
 assert.equal(estadoFuente(epa,new Date('2026-12-15')).estado,'en_plazo');
 assert.equal(estadoFuente(epa,new Date('2027-03-01')).estado,'retrasada');
});
test('detecta revisiones sin periodo nuevo y no inventa cambios',()=>{
 const a={tablas:[{nombre:'x',hash:'a',ultimo:'2025'}]};
 assert.deepEqual(cambios(a,a),[]);
 assert.equal(cambios({tablas:[{nombre:'x',hash:'b',ultimo:'2025'}]},a)[0].tipo,'revision_o_correccion');
});
test('las rutas MCP no escapan de su caché',()=>{
 assert.throws(()=>validarRuta('data/mother/../../secret.parquet'));
 assert.throws(()=>validarRuta('https://otro/x.parquet'));
 assert.equal(validarRuta('data/mother/x/abc/x.parquet'),'data/mother/x/abc/x.parquet');
});
test('actualizaciones y consultas MCP se serializan incluso tras un fallo',async()=>{
 const queue=serializar(), order=[];
 const first=queue(async()=>{order.push(1);throw Error('esperado');});
 const second=queue(async()=>{order.push(2);});
 await assert.rejects(first);await second;assert.deepEqual(order,[1,2]);
});
test('CSV conserva comillas, saltos y metadatos',()=>{
 assert.equal(csv([{valor:2,fuente:'INE "tabla"'}]),'\ufeff"valor","fuente"\r\n"2","INE ""tabla"""');
});
