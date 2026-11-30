// Mecánica común de tools/build-parcial.mjs y tools/build-idioma.mjs: aparta a .pages-apartadas/
// las páginas que no se van a compilar y SIEMPRE las devuelve a pages/ (también si el build falla
// o se corta con Ctrl+C). Un cerrojo impide que dos builds a la vez se pisen las páginas apartadas.
import { existsSync, mkdirSync, readdirSync, readFileSync, renameSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, sep } from 'node:path';

export const PAGES = 'pages';
export const APARTADAS = '.pages-apartadas';
export const IDIOMAS = ['en', 'ca', 'gl', 'eu'];
const CERROJO = '.build-parcial.lock';

/** Todas las páginas .md de pages/ (rutas relativas a pages/ con barras /) */
export function todas(dir = PAGES, out = []) {
	for (const n of readdirSync(dir)) {
		const r = join(dir, n);
		if (statSync(r).isDirectory()) todas(r, out);
		else if (n.endsWith('.md')) out.push(relative(PAGES, r).split(sep).join('/'));
	}
	return out;
}

/** Idioma de una página (ruta relativa a pages/) y su ruta sin el prefijo de idioma ni .md */
export function idiomaDe(rel) {
	const partes = rel.split('/');
	const lang = IDIOMAS.includes(partes[0]) ? partes[0] : 'es';
	return { lang, sinIdioma: (lang === 'es' ? partes : partes.slice(1)).join('/').replace(/\.md$/, '') };
}

/** Devuelve a pages/ todo lo apartado (y limpia carpetas vacías) */
export function restaurar() {
	if (!existsSync(APARTADAS)) return;
	const mover = (dir) => {
		for (const n of readdirSync(dir)) {
			const origen = join(dir, n);
			const destino = join(PAGES, relative(APARTADAS, origen));
			if (statSync(origen).isDirectory()) mover(origen);
			else {
				mkdirSync(dirname(destino), { recursive: true });
				renameSync(origen, destino);
			}
		}
	};
	mover(APARTADAS);
	rmSync(APARTADAS, { recursive: true, force: true });
	console.log('Páginas restauradas.');
}

const vivo = (pid) => {
	try {
		process.kill(pid, 0);
		return true;
	} catch {
		return false;
	}
};
const esperar = (ms) => Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms);

/**
 * Toma el cerrojo (espera si otro build con páginas apartadas sigue vivo), restaura lo que quedara
 * de una ejecución cortada y deja instalada la restauración ante Ctrl+C / SIGTERM.
 */
export function prepararApartado() {
	for (;;) {
		try {
			writeFileSync(CERROJO, String(process.pid), { flag: 'wx' });
			break;
		} catch {
			const otro = Number(readFileSync(CERROJO, 'utf8'));
			if (!vivo(otro)) {
				rmSync(CERROJO, { force: true });
				continue;
			}
			console.log(`Otro build con páginas apartadas en marcha (pid ${otro}); esperando…`);
			esperar(20000);
		}
	}
	process.on('exit', () => rmSync(CERROJO, { force: true }));
	restaurar(); // por si quedó algo de una ejecución cortada
	for (const s of ['SIGINT', 'SIGTERM', 'SIGHUP'])
		process.on(s, () => {
			restaurar();
			process.exit(130);
		});
}

/** Aparta las páginas para las que seQueda(rel) es falso. Devuelve cuántas ha apartado. */
export function apartar(seQueda) {
	let apartadas = 0;
	for (const rel of todas()) {
		if (seQueda(rel)) continue;
		const destino = join(APARTADAS, rel);
		mkdirSync(dirname(destino), { recursive: true });
		renameSync(join(PAGES, rel), destino);
		apartadas++;
	}
	return apartadas;
}
