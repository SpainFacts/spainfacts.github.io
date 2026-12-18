// El historial parte de la publicación visible, nunca de un build cuyo deploy falló.
import fs from 'node:fs';
const r=await fetch('https://spainfacts.org/chat/publicacion.json',{signal:AbortSignal.timeout(60000)});
if (r.status===404) {
    fs.rmSync('data/publicacion-anterior.json', { force:true });
    console.log('Primera publicación con historial');
} else {
    if(!r.ok)throw Error(`No se puede recuperar la publicación anterior: HTTP ${r.status}`);
    const d=await r.json();
    if(!d.snapshot_id || !Array.isArray(d.tablas) || !Array.isArray(d.historial))throw Error('Historial publicado incompatible');
    fs.mkdirSync('data',{recursive:true});fs.writeFileSync('data/publicacion-anterior.json',JSON.stringify(d));
    console.log(`Historial recuperado: ${d.snapshot_id.slice(0,12)}`);
}
