// Junta los builds por idioma (tools/build-idioma.mjs) en un único build/ igual al de un build
// completo. El primero (el castellano) es la base: aporta la raíz, static/, static-extra/ y data/.
//
//   node tools/fusionar-builds.mjs                       -> build-es + build-en|ca|gl|eu que existan -> build/
//   node tools/fusionar-builds.mjs build-es build-en     -> solo esos
//   node tools/fusionar-builds.mjs --salida otra --mover -> mueve en vez de copiar (más rápido; vacía las carpetas de origen)
//   npm run build:fusionar
//
// Qué choca al juntarlos y cómo se resuelve:
//   _app/immutable/**          nombres con el hash del contenido: misma ruta = mismo fichero; se unen
//   api/prerendered_queries/*  ídem (hash del resultado de la consulta)
//   api/<hash ruta>/**, api/<ruta>/evidencemeta.json y <idioma>/**  rutas propias de cada idioma
//   api/pagesManifest.json     árbol de páginas que el layout pide al navegar: se fusionan los árboles
//   _app/version.json          igual en todos si se compiló con la misma SPAINFACTS_VERSION; si no, aviso
//   cualquier otro fichero repetido (env.js, manifest.webmanifest, data/, estáticos...) debe ser
//   idéntico: si no lo es, la fusión falla, porque una de las dos versiones se perdería.
import { copyFileSync, cpSync, existsSync, mkdirSync, readdirSync, readFileSync, renameSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, sep } from 'node:path';

const args = process.argv.slice(2);
const valor = (n) => {
	const i = args.indexOf(n);
	return i >= 0 ? args[i + 1] : undefined;
};
const SALIDA = valor('--salida') ?? 'build';
const MOVER = args.includes('--mover');
let origenes = args.filter((a, i) => !a.startsWith('--') && args[i - 1] !== '--salida');
if (!origenes.length) origenes = ['build-es', 'build-en', 'build-ca', 'build-gl', 'build-eu'].filter((d) => existsSync(d));
if (!origenes.length || !existsSync(join(origenes[0], 'index.html'))) {
	console.error('El primer build debe ser el del castellano (con index.html en la raíz). Uso: node tools/fusionar-builds.mjs build-es build-en ...');
	process.exit(2);
}

const inicio = Date.now();
rmSync(SALIDA, { recursive: true, force: true });
const [base, ...resto] = origenes;
if (MOVER) renameSync(base, SALIDA);
else cpSync(base, SALIDA, { recursive: true });

/** Une los hijos de dos árboles de pagesManifest ({label, href, children, frontMatter, isTemplated...}) */
function fusionarArbol(a, b) {
	for (const [k, v] of Object.entries(b)) {
		if (k === 'children') {
			a.children ??= {};
			for (const [hijo, nodo] of Object.entries(v)) a.children[hijo] = a.children[hijo] ? fusionarArbol(a.children[hijo], nodo) : nodo;
		} else if (!(k in a) || a[k] === null || a[k] === undefined || (k === 'frontMatter' && !Object.keys(a[k] ?? {}).length)) {
			a[k] = v;
		}
	}
	return a;
}

const iguales = (x, y) => {
	const sx = statSync(x).size;
	if (sx !== statSync(y).size) return false;
	return sx === 0 || readFileSync(x).equals(readFileSync(y));
};

function ficheros(dir, out = []) {
	for (const n of readdirSync(dir, { withFileTypes: true })) {
		const r = join(dir, n.name);
		if (n.isDirectory()) ficheros(r, out);
		else out.push(r);
	}
	return out;
}

const choques = [];
const avisos = [];
const cuenta = { nuevos: 0, iguales: 0 };
for (const origen of resto) {
	if (!existsSync(origen)) {
		console.error(`No existe ${origen}/.`);
		process.exit(2);
	}
	for (const f of ficheros(origen)) {
		const rel = relative(origen, f).split(sep).join('/');
		const destino = join(SALIDA, rel);
		if (!existsSync(destino)) {
			mkdirSync(dirname(destino), { recursive: true });
			if (MOVER) renameSync(f, destino);
			else copyFileSync(f, destino);
			cuenta.nuevos++;
		} else if (rel === 'api/pagesManifest.json') {
			const arbol = fusionarArbol(JSON.parse(readFileSync(destino, 'utf8')), JSON.parse(readFileSync(f, 'utf8')));
			writeFileSync(destino, JSON.stringify(arbol));
		} else if (iguales(f, destino)) {
			cuenta.iguales++;
		} else if (rel === '_app/version.json') {
			avisos.push(`_app/version.json distinto en ${origen} (¿sin SPAINFACTS_VERSION?): se queda el de ${base}`);
		} else {
			choques.push(`${rel}: distinto en ${base} y ${origen}`);
		}
	}
	if (MOVER) rmSync(origen, { recursive: true, force: true });
}

const segundos = Math.round((Date.now() - inicio) / 1000);
console.log(`Fusión de ${origenes.join(', ')} en ${SALIDA}/: ${cuenta.nuevos} ficheros añadidos, ${cuenta.iguales} repetidos idénticos (${segundos} s)`);
for (const a of avisos) console.log(`  ! ${a}`);
if (choques.length) {
	console.error(`${choques.length} ficheros chocan con contenido distinto:`);
	for (const c of choques.slice(0, 40)) console.error(`  ✗ ${c}`);
	process.exitCode = 1;
}
