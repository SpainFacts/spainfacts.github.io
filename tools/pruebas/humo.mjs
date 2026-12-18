// Prueba de humo de la web compilada con un navegador real (Playwright + Chromium).
// Abre una muestra de páginas (todas las secciones, los 5 idiomas, páginas dinámicas y
// casos que ya se rompieron alguna vez) y falla si encuentra:
//   - respuesta distinta de 200 o error de JavaScript no capturado
//   - cuadros de error de Evidence (consultas o gráficas que fallan)
//   - «undefined» o «NaN» visibles, o «Loading...» que no termina
//   - gráficas sin pintar o páginas sin título h1
//   - comprobaciones específicas (p. ej. municipios con ?m= muestra ese municipio)
//   - navegación desde una página abierta: el cambio de idioma (menú o enlace) carga la página del
//     otro idioma entera, con sus gráficas, y dentro de un idioma navega el router (NAVEGACIONES)
//
//   node tools/pruebas/humo.mjs                      -> sirve build/ en un puerto local y lo prueba
//   node tools/pruebas/humo.mjs --base https://spainfacts.org   -> prueba la web publicada
//   node tools/pruebas/humo.mjs --solo /territorios/municipios/?m=41091 --solo /varios/mapas/
//   node tools/pruebas/humo.mjs --rapido             -> solo castellano y menos páginas
//   node tools/pruebas/humo.mjs --disponibles        -> solo las páginas que existan en build/
//                                                       (útil tras un build parcial)
//   node tools/pruebas/humo.mjs --solo / --navegacion  -> con --solo, hace también las navegaciones
import { createReadStream, existsSync, readdirSync, statSync } from 'node:fs';
import { createServer } from 'node:http';
import { extname, join, relative, sep } from 'node:path';
import { chromium } from 'playwright';
import { idiomaDeRuta, t } from '../../src/lib/i18n.js';

const args = process.argv.slice(2);
const valor = (n, def) => {
	const i = args.indexOf(n);
	return i >= 0 ? args[i + 1] : def;
};
const todos = (n) => args.flatMap((a, i) => (a === n ? [args[i + 1]] : []));
const BUILD = valor('--dir', 'build'); // --dir: otra carpeta compilada (p. ej. el artefacto descargado de GitHub)
const RAPIDO = args.includes('--rapido');
const DISPONIBLES = args.includes('--disponibles');
const CONCURRENCIA = Number(valor('--concurrencia', 4));
const ESPERA_MAX = Number(valor('--espera', 45000));

// ---------------------------------------------------------------------------
// Páginas a probar
// ---------------------------------------------------------------------------
const IDIOMAS = ['en', 'ca', 'gl', 'eu'];

/** Comprobaciones extra por ruta: { h2, texto } */
const ESPECIALES = {
    ...Object.fromEntries(['', ...IDIOMAS.map(lang => '/' + lang)].map(prefijo => [
        prefijo + '/territorios/municipios/?m=15030', { h2: 'A Coruña', texto: 'Anabel' }
    ])),
    '/vida/coste-de-vida/': { texto: 'Inflación de tu cesta' },
    '/comparar/': { texto: 'Último periodo común' },
    '/economia/transiciones-laborales/': { texto: 'Parados → Ocupados' },
    '/demografia/hogares-futuros/': { texto: 'Proyección, no observación' },
    '/sociedad/brecha-digital/': { texto: 'Fuente oficial' },
	// Se rompió en producción: al entrar con ?m= la página mostraba «undefined»
	'/territorios/municipios/?m=41091': { h2: 'Sevilla' },
	'/territorios/municipios/?m=08019': { h2: 'Barcelona' },
	'/en/territorios/municipios/?m=41091': { h2: 'Sevilla' },
	'/territorios/andalucia/': { h1: 'Andalucía' },
	'/territorios/andalucia/sevilla/': { texto: 'Sevilla' },
	// Las etiquetas de fuente de los KPI llevan aquí: debe salir la ficha filtrada con su linaje
	'/fuentes/?fuente=INE%20%2F%20EPA': { texto: 'Encuesta de Población Activa' },
	'/fuentes/?id=ine_epa_65219': { texto: 'ingestion/ine.py' },
	// Se rompió al compilar: el desplegable de legislatura no cogía su valor por defecto («15.0» en vez de «15»,
	// porque Evidence guarda los números como decimales) y cinco gráficas se quedaban en «Loading...»
	'/sociedad/congreso/': { texto: 'XV (2023)' }
};

// Todas las páginas estáticas en castellano (pages/**.md sin corchetes ni redirecciones)
function paginasCastellano(dir = 'pages', out = []) {
	for (const n of readdirSync(dir)) {
		const r = join(dir, n);
		if (statSync(r).isDirectory()) {
			if (dir === 'pages' && IDIOMAS.includes(n)) continue;
			if (n.startsWith('[')) continue;
			paginasCastellano(r, out);
		} else if (n.endsWith('.md') && !n.startsWith('[')) {
			const ruta = '/' + relative('pages', r).split(sep).join('/').replace(/(index)?\.md$/, '');
			out.push(ruta.endsWith('/') ? ruta : ruta + '/');
		}
	}
	return out;
}
const REDIRECCIONES = ['/indicadores/', '/varios/mapa-poblacion/'];

// Git Bash convierte '/ruta' en 'C:/Program Files/Git/ruta': se deshace, y se admite sin barra
const normalizar = (r) => '/' + r.replace(/^[A-Za-z]:\/.*?\/Git\//, '').replace(/^\/+/, '');
let rutas = todos('--solo').map(normalizar);
if (!rutas.length) {
	const es = paginasCastellano().filter((r) => !REDIRECCIONES.includes(r));
	const dinamicas = [
		'/territorios/andalucia/',
		'/territorios/madrid/',
		'/territorios/canarias/',
		'/territorios/andalucia/sevilla/',
		'/territorios/galicia/a-coruna/',
		'/varios/indicadores/tasa_paro/',
		'/varios/indicadores/sociedad_esperanza_vida/'
	];
	// en otros idiomas: la portada de cada apartado y unas cuantas páginas profundas
	const muestra = ['/', '/economia/', '/economia/paro/', '/sociedad/', '/sociedad/salud/', '/vivienda/', '/vivienda/vivienda-publica/', '/energia-clima/', '/movilidad/', '/demografia/', '/cuentas-publicas/', '/transparencia/', '/transparencia/decretos-ley/', '/territorios/', '/territorios/andalucia/', '/varios/', '/varios/mapas/'];
	const traducidas = RAPIDO ? [] : IDIOMAS.flatMap((l) => muestra.map((r) => `/${l}${r}`));
	rutas = [...new Set([...(RAPIDO ? es.slice(0, 25) : es), ...dinamicas, ...Object.keys(ESPECIALES), ...traducidas])];
}

// Tras un build parcial solo existen algunas páginas
const existeEnBuild = (ruta) => {
	const p = ruta.split('?')[0];
	return existsSync(join(BUILD, p, 'index.html')) || existsSync(join(BUILD, p.replace(/\/$/, '') + '.html'));
};
if (DISPONIBLES) rutas = rutas.filter(existeEnBuild);

// Navegaciones desde una página ya abierta. Cada idioma es una app de SvelteKit distinta
// (tools/build-idioma.mjs): al pasar a otro idioma debe haber carga completa con sus gráficas, no un
// 404 del router; dentro del mismo idioma, navegación del router sin recargar.
// Con --solo no se hacen salvo que se pida --navegacion; las que no estén en build/ se saltan.
const NAVEGACIONES = [
	{ desde: '/economia/paro/', menu: 'en', hasta: '/en/economia/paro/', recarga: true },
	{ desde: '/en/economia/paro/', menu: 'es', hasta: '/economia/paro/', recarga: true },
	{ desde: '/vivienda/precios/', enlace: '/ca/vivienda/precios/', hasta: '/ca/vivienda/precios/', recarga: true },
	{ desde: '/eu/vivienda/', enlace: '/gl/vivienda/', hasta: '/gl/vivienda/', recarga: true },
	{ desde: '/economia/paro/', enlace: '/vivienda/precios/', hasta: '/vivienda/precios/', recarga: false },
	{ desde: '/en/economia/paro/', enlace: '/en/vivienda/precios/', hasta: '/en/vivienda/precios/', recarga: false },
	// Enlace normal (sin data-sveltekit-reload) a otro idioma dentro del texto: el router no lo conoce,
	// avisa en la consola («Error in client-side routing ... Not found») y hace la carga completa
	{ desde: '/en/vivienda/precios/', enlace: '/vivienda/precios/', inyectar: true, hasta: '/vivienda/precios/', recarga: true }
];
let navegaciones = RAPIDO || (todos('--solo').length && !args.includes('--navegacion')) ? [] : NAVEGACIONES;
if (!valor('--base')) navegaciones = navegaciones.filter((n) => existeEnBuild(n.desde) && existeEnBuild(n.hasta));

// ---------------------------------------------------------------------------
// Servidor estático para build/ (si no se pasa --base)
// ---------------------------------------------------------------------------
const TIPOS = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.wasm': 'application/wasm', '.parquet': 'application/octet-stream', '.arrow': 'application/octet-stream', '.geojson': 'application/geo+json', '.woff2': 'font/woff2', '.xml': 'application/xml' };
function servir(dir) {
	return new Promise((ok) => {
		const srv = createServer((req, res) => {
			let p = decodeURIComponent(req.url.split('?')[0]);
			let f = join(dir, p);
			if (existsSync(f) && statSync(f).isDirectory()) f = join(f, 'index.html');
			else if (!existsSync(f) && existsSync(f + '.html')) f = f + '.html';
			if (!existsSync(f)) {
				res.writeHead(404, { 'content-type': 'text/html' });
				return res.end('404');
			}
			// Peticiones por rangos, como GitHub Pages: DuckDB lee trozos de los parquet
			const tam = statSync(f).size;
			const tipo = TIPOS[extname(f)] ?? 'application/octet-stream';
			const rango = /bytes=(\d*)-(\d*)/.exec(req.headers.range ?? '');
			if (rango) {
				const ini = rango[1] === '' ? Math.max(0, tam - Number(rango[2])) : Number(rango[1]);
				const fin = rango[1] !== '' && rango[2] !== '' ? Math.min(Number(rango[2]), tam - 1) : tam - 1;
				res.writeHead(206, { 'content-type': tipo, 'accept-ranges': 'bytes', 'content-range': `bytes ${ini}-${fin}/${tam}`, 'content-length': fin - ini + 1 });
				if (req.method === 'HEAD') return res.end();
				return createReadStream(f, { start: ini, end: fin }).pipe(res);
			}
			res.writeHead(200, { 'content-type': tipo, 'accept-ranges': 'bytes', 'content-length': tam });
			if (req.method === 'HEAD') return res.end();
			createReadStream(f).pipe(res);
		});
		srv.listen(Number(process.env.HUMO_PUERTO ?? 0), '127.0.0.1', () => ok(srv));
	});
}

// ---------------------------------------------------------------------------
// Prueba de una página
// ---------------------------------------------------------------------------
// Mensajes de consola que no indican un fallo de la web
const RUIDO = [/favicon/i, /fall back to full HTTP read/i, /\[ECharts\]/i, /was created (with unknown|without expected) prop/i, /service ?worker/i, /Download the React DevTools/i];

// Espera a que la página termine de cargar (sin «Loading...» y con la red en calma)
async function esperarCarga(pagina) {
	const inicio = Date.now();
	await pagina.waitForLoadState('networkidle', { timeout: ESPERA_MAX }).catch(() => {});
	// hace falta un rato SIN «Loading...»: los inputs leídos de la URL relanzan consultas
	// justo después de la primera carga, y entonces vuelve a aparecer
	let quieto = 0;
	while (Date.now() - inicio < ESPERA_MAX && quieto < 3) {
		// data-municipio-pendiente: la ficha de municipio tapa los datos (y sus «Loading...») hasta tener los de la URL
		const cargando = await pagina.evaluate(
			() => document.documentElement.hasAttribute('data-municipio-pendiente') || /Loading\.\.\./.test(document.querySelector('main')?.innerText ?? '')
		);
		quieto = cargando ? 0 : quieto + 1;
		await pagina.waitForTimeout(1000);
	}
	await pagina.waitForTimeout(1500); // margen para consultas reactivas (inputs desde la URL)
}

// Errores visibles en la página ya cargada (los mismos para todas las comprobaciones)
async function revisar(pagina, errores) {
	const r = await pagina.evaluate(() => {
		const main = document.querySelector('main');
		const texto = main?.innerText ?? '';
		const graficas = [...document.querySelectorAll('.chart[role=img]')];
		return {
			h1: document.querySelector('main h1')?.innerText?.trim() ?? '',
			h2: document.querySelector('main h2')?.innerText?.trim() ?? '',
			texto,
			cargando: /Loading\.\.\./.test(texto),
			erroresEvidence: [...document.querySelectorAll('[class*="bg-negative/10"]')].map((e) => e.innerText.trim().slice(0, 160)),
			undef: (texto.match(/[^\n]{0,40}\b(undefined|NaN)\b[^\n]{0,40}/g) ?? []).slice(0, 3),
			graficasSinPintar: graficas.filter((g) => g.offsetParent && !g.querySelector('canvas, svg')).length,
			graficas: graficas.length
		};
	});
	if (!r.h1) errores.push('sin h1');
	if (r.cargando) errores.push('se queda en «Loading...»');
	for (const e of r.erroresEvidence) errores.push(`error de Evidence: ${e.replace(/\s+/g, ' ')}`);
	for (const u of r.undef) errores.push(`texto con undefined/NaN: «${u.trim()}»`);
	if (r.graficasSinPintar) errores.push(`${r.graficasSinPintar} de ${r.graficas} gráficas sin pintar`);
	return r;
}

function abrir(navegador, base) {
	return navegador.newPage({ viewport: { width: 1280, height: 900 } }).then((pagina) => {
		const errores = [];
		const avisos = [];
		pagina.on('pageerror', (e) => errores.push(`JS: ${e.message.split('\n')[0]}`));
		pagina.on('console', (m) => {
			if (m.type() !== 'error') return;
			const t = m.text();
			if (RUIDO.some((r) => r.test(t))) return;
			// El Worker de datos en directo solo acepta el origen spainfacts.org: probando build/
			// en local (o en GitHub) el navegador lo bloquea por CORS y la página dice «No en directo»
			if (!base.includes('spainfacts.org') && /workers\.dev/.test(t) && /CORS|ERR_FAILED/.test(t)) return;
			// los 404 de recursos se anotan (se comprueban aparte en la prueba estática)
			if (/Failed to load resource/.test(t)) return avisos.push(t);
			errores.push(`consola: ${t.slice(0, 200)}`);
		});
		return { pagina, errores, avisos };
	});
}

async function probar(navegador, base, ruta) {
	const { pagina, errores, avisos } = await abrir(navegador, base);
	try {
		const resp = await pagina.goto(base + ruta, { waitUntil: 'load', timeout: 60000 });
		if (!resp || resp.status() !== 200) errores.push(`HTTP ${resp?.status()}`);
		await esperarCarga(pagina);
		const r = await revisar(pagina, errores);
		const esp = ESPECIALES[ruta];
		if (esp?.h1 && r.h1 !== esp.h1) errores.push(`h1 «${r.h1}», se esperaba «${esp.h1}»`);
		if (esp?.h2 && r.h2 !== esp.h2) errores.push(`primer h2 «${r.h2}», se esperaba «${esp.h2}»`);
		if (esp?.texto && !r.texto.includes(esp.texto)) errores.push(`no aparece «${esp.texto}»`);
	} catch (e) {
		errores.push(`no se pudo cargar: ${e.message.split('\n')[0]}`);
	} finally {
		await pagina.close();
	}
	return { ruta, errores, avisos };
}

// ---------------------------------------------------------------------------
// Navegación entre páginas ya abiertas (no carga directa)
// ---------------------------------------------------------------------------
// Cada idioma se compila como una app de SvelteKit distinta (tools/build-idioma.mjs): el router de
// una no conoce las rutas de otra y SvelteKit debe abrirlas con una carga completa, no con un 404.
// Se prueba con el menú de idioma (goto) y con un enlace normal, y que dentro de un mismo idioma la
// navegación siga siendo del router (sin recargar).
//   menu: idioma del menú «Más opciones»; enlace: href del <a> que se pulsa; recarga: si debe haber carga completa
async function navegar(navegador, base, { desde, menu, enlace, inyectar, hasta, recarga }) {
	const nombre = `${desde} → ${hasta} (${menu ? `menú ${menu}` : inyectar ? 'enlace en el texto' : 'enlace'})`;
	const { pagina, errores, avisos } = await abrir(navegador, base);
	const desdeRuta = `Not found: ${hasta.split('?')[0]}`;
	try {
		await pagina.goto(base + desde, { waitUntil: 'load', timeout: 60000 });
		await esperarCarga(pagina);
		await pagina.evaluate(() => (window.__humoSinRecarga = true));
		if (menu) {
			// Menú «Más opciones» de la cabecera (CustomKebabMenu) → idioma
			await pagina.click(`header button[aria-label="${t('opc.mas', idiomaDeRuta(desde))}"]`);
			await pagina.locator(`[role=menuitem]:has(span[lang="${menu}"])`).first().click();
		} else {
			// Un enlace de la página con ese destino (p. ej. los idiomas del pie); si no lo hay, uno
			// añadido dentro de <main>, donde el router de SvelteKit intercepta los clics
			const existente = pagina.locator(`a[href="${enlace}"]`).first();
			if (!inyectar && (await existente.count())) await existente.click();
			else {
				await pagina.evaluate((href) => {
					const a = document.createElement('a');
					a.href = href;
					a.id = 'humo-enlace';
					a.textContent = 'enlace de prueba';
					document.querySelector('main').prepend(a);
				}, enlace);
				await pagina.click('#humo-enlace');
			}
		}
		await pagina.waitForURL((u) => u.pathname === hasta.split('?')[0], { timeout: 30000 });
		await pagina.waitForLoadState('load');
		await esperarCarga(pagina);
		// El aviso del router de la página de origen ante un enlace a otro idioma es lo esperado
		if (inyectar) for (let i = errores.length - 1; i >= 0; i--) if (errores[i].includes('Error in client-side routing') && errores[i].includes(desdeRuta)) errores.splice(i, 1);
		const sinRecarga = await pagina.evaluate(() => window.__humoSinRecarga === true);
		if (recarga && sinRecarga) errores.push('se quedó en la app del otro idioma (sin carga completa)');
		if (!recarga && !sinRecarga) errores.push('recargó la página entera dentro del mismo idioma');
		const texto = await pagina.evaluate(() => document.querySelector('main')?.innerText ?? '');
		if (/\b404\b|Not found|Page not found/i.test(texto.slice(0, 300))) errores.push('página de error 404 del router');
		await revisar(pagina, errores);
	} catch (e) {
		errores.push(`no se pudo navegar: ${e.message.split('\n')[0]}`);
	} finally {
		await pagina.close();
	}
	return { ruta: nombre, errores, avisos };
}

// ---------------------------------------------------------------------------
const inicio = Date.now();
let servidor = null;
let base = valor('--base');
if (!base) {
	if (!existsSync(join(BUILD, 'index.html'))) {
		console.error('No hay build/ (ejecuta antes npm run build o build:parcial) o usa --base <url>.');
		process.exit(2);
	}
	servidor = await servir(BUILD);
	base = `http://127.0.0.1:${servidor.address().port}`;
}
base = base.replace(/\/$/, '');
// --servir: solo sirve build/ (con rangos, como GitHub Pages) para mirarlo en un navegador
if (args.includes('--servir')) {
	console.log(`Sirviendo build/ en ${base} (Ctrl+C para parar)`);
	await new Promise(() => {});
}
console.log(`Prueba de humo: ${rutas.length} páginas y ${navegaciones.length} navegaciones en ${base} (concurrencia ${CONCURRENCIA})`);

const navegador = await chromium.launch();
const resultados = [];
const cola = [...rutas.map((ruta) => () => probar(navegador, base, ruta)), ...navegaciones.map((n) => () => navegar(navegador, base, n))];
await Promise.all(
	Array.from({ length: CONCURRENCIA }, async () => {
		while (cola.length) {
			const r = await cola.shift()();
			resultados.push(r);
			console.log(`${r.errores.length ? '✗' : '✓'} ${r.ruta}${r.errores.length ? '\n    ' + r.errores.join('\n    ') : ''}`);
		}
	})
);
await navegador.close();
servidor?.close();

const fallos = resultados.filter((r) => r.errores.length);
const segundos = Math.round((Date.now() - inicio) / 1000);
console.log(`\n${resultados.length - fallos.length}/${resultados.length} páginas correctas en ${segundos} s`);
if (fallos.length) {
	console.log(`Fallan ${fallos.length}:`);
	for (const f of fallos) console.log(`  ${f.ruta}: ${f.errores[0]}${f.errores.length > 1 ? ` (+${f.errores.length - 1})` : ''}`);
}
process.exitCode = fallos.length ? 1 : 0;
