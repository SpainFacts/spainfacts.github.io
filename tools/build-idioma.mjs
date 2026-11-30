// Compila un solo idioma de la web y deja el resultado en build-<idioma>/. El deploy compila así
// los cinco idiomas en paralelo (un trabajo por idioma) y luego los junta con
// tools/fusionar-builds.mjs: un build único de las ~890 páginas pasaba de 14 GB de RAM.
//
//   node tools/build-idioma.mjs es                  -> castellano (pages/ sin en|ca|gl|eu) en build-es/
//   node tools/build-idioma.mjs en                  -> pages/en/** en build-en/
//   node tools/build-idioma.mjs en --paginas economia/paro,vivienda   -> solo esas (más la portada del idioma)
//   node tools/build-idioma.mjs gl --normal         -> build en vez de build:strict
//   node tools/build-idioma.mjs ca --salida /tmp/ca -> otra carpeta de salida
//   node tools/build-idioma.mjs eu --completo       -> sin podar (ver abajo)
//   npm run build:idioma -- en
//
// Mientras compila aparta a .pages-apartadas/ las páginas de los otros idiomas, con el mismo cerrojo
// y la misma restauración que tools/build-parcial.mjs (si se corta, el siguiente build lo devuelve
// todo a pages/). Cada idioma es una app de SvelteKit distinta: los enlaces de un idioma a otro
// no los conoce su router y SvelteKit los abre con una carga completa de página.
//
// Poda: cada build copia static/, static-extra/ y los parquets (cientos de MB). En los idiomas que
// no son el castellano solo se conservan _app/, api/ y <idioma>/ (sin api/evidencemeta.json, que es
// de la portada); el resto es idéntico al del castellano, que es el que lo aporta al fusionar.
// --completo no poda (para comprobar la fusión).
//
// Versión de la app: SvelteKit pone por defecto la hora del build en _app/version.json. Para que
// los cinco builds coincidan se fija SPAINFACTS_VERSION (svelte.config.js), que debe ser una marca de
// tiempo en milisegundos (la portada la muestra como «Última publicación del sitio»): en el deploy,
// la hora de la extracción de datos; aquí, si no viene dada, la hora actual (para fusionar builds de
// varios idiomas sin aviso, pasa la misma SPAINFACTS_VERSION a todos).
import { spawnSync } from 'node:child_process';
import { existsSync, readdirSync, renameSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { IDIOMAS, apartar, idiomaDe, prepararApartado, restaurar, todas } from './lib/paginas-apartadas.mjs';

const args = process.argv.slice(2);
const opcion = (n) => args.includes(n);
const valor = (n) => {
	const i = args.indexOf(n);
	return i >= 0 ? args[i + 1] : undefined;
};
const lang = args[0];
if (!['es', ...IDIOMAS].includes(lang)) {
	console.error(`Uso: node tools/build-idioma.mjs <es|${IDIOMAS.join('|')}> [--paginas a,b] [--normal] [--salida dir] [--completo]`);
	process.exit(1);
}
const salida = valor('--salida') ?? `build-${lang}`;
const paginas = (valor('--paginas') ?? '')
	.split(',')
	.map((p) => p.trim().replace(/\\/g, '/').replace(/^\/|\/$|\.md$/g, ''))
	.filter(Boolean);

// ¿Se conserva esta página? (ruta relativa a pages/, con .md)
function seQueda(rel) {
	const { lang: suyo, sinIdioma } = idiomaDe(rel);
	if (suyo !== lang) return false;
	if (!paginas.length || sinIdioma === 'index') return true;
	return paginas.some((p) => sinIdioma === p || sinIdioma === `${p}/index` || sinIdioma.startsWith(`${p}/`));
}

process.env.SPAINFACTS_VERSION ||= String(Date.now());
if (!/^[0-9]{12,}$/.test(process.env.SPAINFACTS_VERSION)) {
	console.error(`SPAINFACTS_VERSION debe ser una marca de tiempo en milisegundos (p. ej. ${Date.now()}), no «${process.env.SPAINFACTS_VERSION}».`);
	process.exit(1);
}

prepararApartado();
const inicio = Date.now();
try {
	const apartadas = apartar(seQueda);
	const quedan = todas();
	console.log(`Build de «${lang}»: ${quedan.length} páginas (${apartadas} apartadas), versión ${process.env.SPAINFACTS_VERSION}`);
	for (const d of ['build', salida]) rmSync(d, { recursive: true, force: true });
	const script = opcion('--normal') ? 'build' : 'build:strict';
	// Los enlaces a páginas que no están en este build (otros idiomas, o las que deja fuera --paginas)
	// dan 404 al prerenderizar: svelte.config.js los deja en aviso (handleHttpError: 'warn') y
	// SPAINFACTS_404_RAPIDO hace que no se pinten ni se rastreen (patches/@evidence-dev+evidence)
	const r = spawnSync('npm', ['run', script], { stdio: 'inherit', shell: true, env: { ...process.env, SPAINFACTS_404_RAPIDO: '1' } });
	process.exitCode = r.status ?? 1;
} finally {
	restaurar();
}

if (process.exitCode === 0) {
	renameSync('build', salida);
	if (lang !== 'es' && !opcion('--completo')) {
		const conservar = new Set(['_app', 'api', lang]);
		let podados = 0;
		for (const n of readdirSync(salida)) {
			if (conservar.has(n)) continue;
			rmSync(join(salida, n), { recursive: true, force: true });
			podados++;
		}
		// Metadatos de consultas de la ruta raíz «/»: son de la portada en castellano; este build no
		// tiene portada en la raíz y genera uno vacío que chocaría al fusionar
		rmSync(join(salida, 'api', 'evidencemeta.json'), { force: true });
		console.log(`Poda: ${podados} entradas de la raíz fuera (las aporta el build del castellano).`);
	}
	if (!existsSync(join(salida, lang === 'es' ? 'index.html' : `${lang}/index.html`))) {
		console.error(`Falta la portada de «${lang}» en ${salida}/.`);
		process.exitCode = 1;
	}
	console.log(`Build de «${lang}» en ${salida}/ en ${Math.round((Date.now() - inicio) / 60000)} min.`);
}
