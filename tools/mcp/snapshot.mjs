import { createHash, randomUUID } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

export async function descargar(url, maxBytes = 32 * 1024 * 1024) {
    const r = await fetch(url, { signal: AbortSignal.timeout(60000) });
    if (!r.ok) throw new Error(`HTTP ${r.status}: ${url}`);
    if (Number(r.headers.get('content-length')) > maxBytes) { await r.body.cancel(); throw new Error('Descarga demasiado grande'); }
    const chunks = []; let bytes = 0;
    for await (const chunk of r.body) {
        bytes += chunk.length;
        if (bytes > maxBytes) throw new Error('Descarga demasiado grande');
        chunks.push(chunk);
    }
    return Buffer.concat(chunks);
}

export function validarRuta(rel) {
    if (!/^data\/mother\/[a-z0-9_]+\/(?:[a-zA-Z0-9_-]+\/)?[a-z0-9_]+\.parquet$/.test(rel)) throw new Error('Ruta de parquet no válida');
    return rel;
}

export async function cargarSnapshot(base, formato) {
    const catalogo = JSON.parse((await descargar(`${base}/chat/catalogo.json`)).toString());
    if (!Array.isArray(catalogo.tablas) || (catalogo.formato ?? 1) > formato) throw new Error('Catálogo incompatible: actualiza spainfacts-mcp');
    // Los catálogos nuevos incluyen las rutas en el mismo documento: lectura atómica.
    let rutas = catalogo.parquets;
    if (!rutas) {
        const manifest = JSON.parse((await descargar(`${base}/data/manifest.json`)).toString());
        rutas = Object.fromEntries((manifest.renderedFiles?.mother ?? []).map(r => {
            const rel = r.replace(/^static\//, '');
            return [path.posix.basename(rel, '.parquet'), rel];
        }));
    }
    for (const t of catalogo.tablas) {
        if (!/^[a-z0-9_]+$/.test(t.nombre) || !rutas[t.nombre]) throw new Error(`Falta parquet de ${t.nombre}`);
        validarRuta(rutas[t.nombre]);
    }
    return { catalogo, rutas, id: catalogo.snapshot_id ?? createHash('sha256').update(JSON.stringify(rutas)).digest('hex'), consultado: new Date().toISOString() };
}

export async function guardarParquet(base, cache, rel) {
    validarRuta(rel);
    const destino = path.join(cache, ...rel.split('/'));
    if (!fs.existsSync(destino)) {
        const datos = await descargar(`${base}/${rel}`, 256 * 1024 * 1024);
        if (datos.subarray(0, 4).toString() !== 'PAR1' || datos.subarray(-4).toString() !== 'PAR1') throw new Error('Parquet incompleto');
        fs.mkdirSync(path.dirname(destino), { recursive: true });
        const tmp = destino + '.' + randomUUID() + '.tmp';
        try { fs.writeFileSync(tmp, datos); fs.renameSync(tmp, destino); }
        finally { if (fs.existsSync(tmp)) fs.unlinkSync(tmp); }
    }
    return destino;
}

export function serializar() {
    let cola = Promise.resolve();
    return fn => { const p = cola.then(fn); cola = p.catch(() => {}); return p; };
}
