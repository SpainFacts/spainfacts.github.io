// Une catálogo y parquets en una instantánea y conserva el historial entre builds.
import fs from 'node:fs';
import path from 'node:path';
import { createHash } from 'node:crypto';
import { pathToFileURL } from 'node:url';

export const contratos = {
    mercado_ipc_mensual: { columna:'mes', dias:75, frecuencia:'mensual', pagina:'/economia/ipc/' },
    // `trimestre` es el primer día: incluye el trimestre, el desfase de difusión
    // y la espera hasta el siguiente dato (no medir desde la fecha de publicación).
    mercado_paro_trimestral: { columna:'trimestre', dias:210, frecuencia:'trimestral', pagina:'/economia/paro/' },
    electricidad_diaria: { columna:'fecha', dias:7, frecuencia:'diaria', pagina:'/energia-clima/mix-electrico/' },
    embalses_semanal: { columna:'fecha', dias:21, frecuencia:'semanal', pagina:'/energia-clima/embalses/' }
};
export function estadoFuente(tabla, ahora = new Date()) {
    const regla = contratos[tabla.nombre];
    if (!regla) return { estado:'sin_umbral', periodo:null };
    const periodo = tabla.columnas.find(c=>c.nombre===regla.columna)?.max;
    const fecha = new Date(String(periodo).slice(0,10));
    const dias = Number.isFinite(+fecha) ? Math.floor((ahora-fecha)/86400000) : null;
    return { ...regla, limite_dias:regla.dias, periodo, dias, estado:dias==null?'sin_fecha':dias>regla.dias?'retrasada':dias<0?'fecha_futura':'en_plazo' };
}
export function cambios(actual, anterior) {
    const prev = new Map((anterior?.tablas??[]).map(t=>[t.nombre,t]));
    return actual.tablas.flatMap(t=>{
        const a=prev.get(t.nombre); if(a?.hash===t.hash)return [];
        return [{tabla:t.nombre,tipo:!a?'nueva':t.ultimo!==a.ultimo?'periodo_o_cobertura':'revision_o_correccion',antes:a?.ultimo??null,despues:t.ultimo,paginas:t.paginas}];
    });
}
export function publicar(dir='build', cache='data/publicacion-anterior.json') {
    const archivo=path.join(dir,'chat/catalogo.json'); const catalogo=JSON.parse(fs.readFileSync(archivo));
    const manifest=JSON.parse(fs.readFileSync(path.join(dir,'data/manifest.json')));
    for (const nombre of Object.keys(contratos)) if (!catalogo.tablas.some(t=>t.nombre===nombre)) throw Error(`Falta fuente vigilada: ${nombre}`);
    const parquets=Object.fromEntries((manifest.renderedFiles?.mother??[]).map(p=>{const rel=p.replace(/^static\//,'');return [path.posix.basename(rel,'.parquet'),rel];}));
    const tablas=catalogo.tablas.map(t=>{
        const rel=parquets[t.nombre]; if(!rel)throw new Error(`Falta parquet: ${t.nombre}`);
        const hash=createHash('sha256').update(fs.readFileSync(path.join(dir,rel))).digest('hex');
        const temporal=t.columnas.find(c=>c.temporal && /^\d{4}-/.test(c.max));
        return {nombre:t.nombre,hash,filas:t.filas,ultimo:temporal?.max??null,paginas:t.paginas,descripcion:t.descripcion, ...estadoFuente(t)};
    });
    const id=createHash('sha256').update(JSON.stringify(tablas.map(t=>[t.nombre,t.hash]))).digest('hex');
    let anterior=null; try{anterior=JSON.parse(fs.readFileSync(cache));}catch(e){if(e.code!=='ENOENT')throw e;}
    const actual={snapshot_id:id,generado:catalogo.generado,tablas};
    const evento={fecha:catalogo.generado,snapshot_id:id,cambios:cambios(actual,anterior)};
    const historial=[...(anterior?.historial??[])]; if(anterior?.snapshot_id!==id)historial.unshift(evento);
    actual.historial=historial.slice(0,90);
    catalogo.snapshot_id=id; catalogo.parquets=parquets;
    fs.writeFileSync(archivo,JSON.stringify(catalogo));
    fs.writeFileSync(path.join(dir,'chat/publicacion.json'),JSON.stringify(actual));
    fs.mkdirSync(path.dirname(cache),{recursive:true});fs.writeFileSync(cache,JSON.stringify(actual));
    console.log(`Snapshot ${id.slice(0,12)}: ${tablas.length} tablas, ${evento.cambios.length} cambios`);
}
if(process.argv[1] && import.meta.url===pathToFileURL(path.resolve(process.argv[1])).href)publicar(process.argv[2]??'build',process.env.SPAINFACTS_PUBLICACION_CACHE??'data/publicacion-anterior.json');
