#!/usr/bin/env node
// Servidor MCP de SpainFacts: deja consultar los datos de la web desde Claude Code,
// Claude Desktop u otro cliente MCP. Corre en el ordenador de quien lo usa: el modelo lo
// pone el cliente y las consultas las hace DuckDB en local, sin servidor nuestro.
//
//   claude mcp add spainfacts -- npx -y spainfacts-mcp          (paquete de npm)
//   claude mcp add spainfacts -- node <ruta>/tools/mcp/servidor.mjs   (desde el repositorio)
//
// Por defecto descarga el catálogo y los parquets publicados en https://spainfacts.org
// (solo los que use, y se guardan en ~/.cache/spainfacts-mcp: las rutas llevan un hash
// del contenido; actualizar_datos cambia de instantánea). Con --local (solo desde el
// repositorio) usa .evidence/template/static/data/mother y build/chat/catalogo.json.

import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { McpServer } from '@modelcontextprotocol/sdk/server/mcp.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import { z } from 'zod';
import { DuckDBInstance } from '@duckdb/node-api';
import { cargarSnapshot, guardarParquet, serializar } from './snapshot.mjs';
import { conectarINE } from './ine.mjs';

const aqui = path.dirname(fileURLToPath(import.meta.url));
const raizRepo = path.resolve(aqui, '..', '..');

// Las herramientas son las del chat de la web (src/lib/chat/herramientas.js). El paquete de
// npm lleva una copia en lib/ (la pone copiar-herramientas.mjs al empaquetar)
const copiaPaquete = path.join(aqui, 'lib', 'herramientas.js');
const original = path.join(raizRepo, 'src', 'lib', 'chat', 'herramientas.js');
const { crearIndice, ejecutarHerramienta, promptSistema, URL_WEB, FORMATO_CATALOGO } = await import(
	pathToFileURL(fs.existsSync(copiaPaquete) ? copiaPaquete : original).href
);
const { version: VERSION } = JSON.parse(fs.readFileSync(path.join(aqui, 'package.json'), 'utf8'));

const args = process.argv.slice(2);
if (args.includes('--version') || args.includes('-v')) {
	console.log(VERSION);
	process.exit(0);
}
const LOCAL = args.includes('--local');
const BASE = (process.env.SPAINFACTS_URL || URL_WEB).replace(/\/+$/, '');
const CACHE = process.env.SPAINFACTS_CACHE || path.join(os.homedir(), '.cache', 'spainfacts-mcp');
const DATOS_LOCAL = path.join(raizRepo, '.evidence', 'template', 'static', 'data', 'mother');
const CATALOGO_LOCAL = path.join(raizRepo, 'build', 'chat', 'catalogo.json');

// stdout es el canal MCP: los avisos van a stderr
const log = (...a) => console.error('[spainfacts-mcp]', ...a);
const barra = (p) => p.replace(/\\/g, '/');

// ---------- Catálogo y ubicación de los parquets ----------

async function descargarJSON(url) {
    const r = await fetch(url, { signal: AbortSignal.timeout(60000) });
	if (!r.ok) throw new Error(`${url}: HTTP ${r.status}`);
	return r.json();
}

let catalogo;
let snapshot;
/** nombre de tabla -> ruta remota relativa (data/mother/x/<hash>/x.parquet) */
const rutasRemotas = new Map();

if (LOCAL) {
	if (!fs.existsSync(CATALOGO_LOCAL)) {
		log(`Falta ${CATALOGO_LOCAL}. Genéralo con: node tools/chat/catalogo.mjs`);
		process.exit(1);
	}
	catalogo = JSON.parse(fs.readFileSync(CATALOGO_LOCAL, 'utf8'));
} else {
    snapshot = await cargarSnapshot(BASE, FORMATO_CATALOGO);
    catalogo = snapshot.catalogo;
    for (const [nombre, rel] of Object.entries(snapshot.rutas)) rutasRemotas.set(nombre, rel);
}
// Catálogos anteriores al campo `formato` son el formato 1
if ((catalogo.formato ?? 1) > FORMATO_CATALOGO) {
	log(
		`El catálogo de ${LOCAL ? 'este repositorio' : BASE} usa el formato ${catalogo.formato} y esta versión (${VERSION}) solo entiende hasta el ${FORMATO_CATALOGO}.`,
		'Actualiza el servidor: npx -y spainfacts-mcp@latest (o git pull si lo usas desde el repositorio).'
	);
	process.exit(1);
}
const indice = crearIndice(catalogo);
const directorioDatos = LOCAL ? DATOS_LOCAL : CACHE;
fs.mkdirSync(directorioDatos, { recursive: true });

/** Ruta local del parquet de una tabla (lo descarga si hace falta) */
async function parquetLocal(nombre) {
	if (LOCAL) {
		const p = path.join(DATOS_LOCAL, nombre, `${nombre}.parquet`);
		if (!fs.existsSync(p)) throw new Error(`No existe la tabla mother.${nombre}`);
		return p;
	}
	const rel = rutasRemotas.get(nombre);
	if (!rel) throw new Error(`No existe la tabla mother.${nombre}`);
    return guardarParquet(BASE, CACHE, rel);
}

// ---------- DuckDB de solo lectura ----------

const instancia = await DuckDBInstance.create(':memory:');
const con = await instancia.connect();
await con.run('CREATE SCHEMA mother');
await con.run("SET memory_limit = '512MB'");
await con.run('SET threads = 2');
await con.run("SET max_temp_directory_size = '0B'");
// Solo puede leer ficheros de la carpeta de datos: nada de rutas arbitrarias ni URLs
await con.run(`SET allowed_directories = ['${barra(directorioDatos).replace(/'/g, "''")}']`);
await con.run('SET enable_external_access = false');
await con.run('SET autoinstall_known_extensions = false');
await con.run('SET autoload_known_extensions = false');
await con.run('SET lock_configuration = true');

const vistas = new Map(); // nombre -> promesa de creación
function asegurarVista(nombre) {
	if (!vistas.has(nombre)) {
		const p = parquetLocal(nombre).then((f) =>
			con.run(`CREATE OR REPLACE VIEW mother."${nombre}" AS SELECT * FROM read_parquet('${barra(f).replace(/'/g, "''")}')`)
		);
		p.catch(() => vistas.delete(nombre));
		vistas.set(nombre, p);
	}
	return vistas.get(nombre);
}

async function consultar(sql) {
	const nombres = new Set([...sql.matchAll(/mother\s*\.\s*"?([a-z0-9_]+)"?/gi)].map((m) => m[1].toLowerCase()));
	await Promise.all([...nombres].map(asegurarVista));
    const timer = setTimeout(() => con.interrupt(), 15000);
    try { return (await con.runAndReadAll(sql)).getRowObjectsJS(); }
    finally { clearTimeout(timer); }
}

let sqlEjecutado = null;
const ctx = { catalogo, indice, consultar: async (sql) => {
    sqlEjecutado = sql;
    return consultar(sql);
} };

// ---------- Servidor MCP ----------

const servidor = new McpServer(
	{ name: 'spainfacts', version: VERSION },
	{ instructions: promptSistema(catalogo, 'es', { graficos: false }) }
);

const enCola = serializar();
const comoTexto = (nombre, entrada) => enCola(async () => {
    sqlEjecutado = null;
    const r = await ejecutarHerramienta(nombre, entrada, ctx);
    let resultado;
    try { resultado = JSON.parse(r.resultado); } catch { resultado = { texto: r.resultado }; }
    if (!resultado || typeof resultado !== 'object' || Array.isArray(resultado)) resultado = { datos: resultado };
    const usadas = new Set([...(entrada.sql ?? '').matchAll(/mother\s*\.\s*"?([a-z0-9_]+)/gi)].map(m => m[1].toLowerCase()));
    resultado.procedencia = { snapshot_id: snapshot?.id ?? 'local', generado: catalogo.generado,
        consultado: snapshot?.consultado, sql: sqlEjecutado, sql_solicitado: entrada.sql ?? null,
        tablas: catalogo.tablas.filter(t => usadas.has(t.nombre) || entrada.tabla?.replace(/^mother\./,'')===t.nombre).map(t => ({ nombre: t.nombre, paginas: t.paginas, descripcion:t.descripcion, semantica: t.semantica, periodos:t.columnas.filter(c=>c.temporal).map(c=>({columna:c.nombre,min:c.min,max:c.max})), unidades:t.columnas.filter(c=>/unidad/.test(c.nombre)) })),
        nota: 'Instantánea de SpainFacts. No es una consulta en directo al INE. Usa actualizar_datos para comprobar una publicación nueva.' };
    return { isError: Boolean(resultado.error), content: [{ type: 'text', text: JSON.stringify(resultado) }] };
});
const soloLectura = { readOnlyHint: true, openWorldHint: false };

servidor.registerTool('actualizar_datos', {
    title: 'Actualizar la instantánea de SpainFacts',
    description: 'Comprueba una nueva publicación y cambia de instantánea entre consultas, sin mezclar versiones.',
    inputSchema: {}, annotations: { readOnlyHint: true, openWorldHint: true }
}, () => enCola(async () => {
    if (LOCAL) return { content: [{ type: 'text', text: 'Modo local: reinicia tras reconstruir los datos.' }] };
    try {
        const nuevo = await cargarSnapshot(BASE, FORMATO_CATALOGO);
        const nuevoIndice = crearIndice(nuevo.catalogo);
        // Vaciar las vistas antes de cambiar el estado; no se ejecuta otra herramienta en paralelo.
        await con.run('BEGIN TRANSACTION');
        try {
            for (const nombre of vistas.keys()) await con.run(`DROP VIEW IF EXISTS mother."${nombre}"`);
            await con.run('COMMIT');
        } catch (e) { await con.run('ROLLBACK'); throw e; }
        vistas.clear(); rutasRemotas.clear();
        for (const [nombre, rel] of Object.entries(nuevo.rutas)) rutasRemotas.set(nombre, rel);
        snapshot = nuevo; catalogo = nuevo.catalogo;
        ctx.catalogo = catalogo; ctx.indice = nuevoIndice;
        return { content: [{ type: 'text', text: JSON.stringify({ snapshot_id: nuevo.id, generado: catalogo.generado }) }] };
    } catch (e) { return { isError: true, content: [{ type: 'text', text: String(e.message) }] }; }
}));

servidor.registerTool(
	'buscar_tablas',
	{
		title: 'Buscar tablas de SpainFacts',
		description:
			'Busca en el catálogo de SpainFacts (datos públicos oficiales de España) las tablas relacionadas con un tema. Devuelve nombre, descripción, columnas y páginas de la web. Úsala primero.',
		inputSchema: { texto: z.string().describe('Palabras clave del tema, en castellano (p. ej. "paro juvenil", "deuda comunidades")') },
		annotations: soloLectura
	},
	({ texto }) => comoTexto('buscar_tablas', { texto })
);

servidor.registerTool(
	'describir_tabla',
	{
		title: 'Ficha de una tabla',
		description:
			'Columnas con tipo y rango, valores posibles de las columnas de texto, filas de ejemplo y páginas de spainfacts.org que usan la tabla. Léela antes de escribir SQL.',
		inputSchema: { tabla: z.string().describe('Nombre de la tabla, p. ej. mother.ccaa_deuda') },
		annotations: soloLectura
	},
	({ tabla }) => comoTexto('describir_tabla', { tabla })
);

servidor.registerTool(
	'consultar_sql',
	{
		title: 'Consultar los datos con SQL',
		description:
			'Ejecuta una consulta SELECT de DuckDB sobre las tablas mother.<nombre> y devuelve hasta 60 filas. Filtra y agrega en SQL. Compara por habitante y en euros reales cuando se pueda.',
		inputSchema: { sql: z.string().describe('Una sola consulta SELECT de DuckDB sobre mother.<tabla>') },
		annotations: soloLectura
	},
	({ sql }) => comoTexto('consultar_sql', { sql })
);

let ine;
if (process.env.SPAINFACTS_INE_COMMAND) {
    const parametros=JSON.parse(process.env.SPAINFACTS_INE_ARGS ?? '[]');
    if (!Array.isArray(parametros) || !parametros.every(p=>typeof p==='string')) throw Error('SPAINFACTS_INE_ARGS debe ser un array JSON de textos');
    ine=await conectarINE(servidor,process.env.SPAINFACTS_INE_COMMAND,parametros);
    log('Federación con el MCP oficial INE activada');
}
await servidor.connect(new StdioServerTransport());
process.stdin.on('end',()=>ine?.close());
log(`listo: ${catalogo.tablas.length} tablas (${LOCAL ? 'datos locales' : BASE})`);
