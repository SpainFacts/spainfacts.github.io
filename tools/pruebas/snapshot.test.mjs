import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { cargarSnapshot, descargar } from '../mcp/snapshot.mjs';

test('el refresco detecta una nueva instantánea sin mezclar catálogo y manifiesto',async()=>{
 let version='uno',requests=[];
 const server=http.createServer((req,res)=>{requests.push(req.url);res.setHeader('content-type','application/json');res.end(JSON.stringify({formato:1,snapshot_id:version,tablas:[{nombre:'x'}],parquets:{x:`data/mother/x/${version}/x.parquet`}}));});
 await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
 try{
  const url=`http://127.0.0.1:${server.address().port}`;
  const a=await cargarSnapshot(url,1);version='dos';const b=await cargarSnapshot(url,1);
  assert.notEqual(a.id,b.id);assert.match(a.rutas.x,/uno/);assert.match(b.rutas.x,/dos/);
  assert.deepEqual(requests,['/chat/catalogo.json','/chat/catalogo.json']);
  await assert.rejects(descargar(url,4),/grande/);
 } finally {await new Promise(r=>server.close(r));}
});
