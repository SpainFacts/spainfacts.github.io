// Antes de empaquetar (npm pack / npm publish) copia src/lib/chat/herramientas.js a lib/,
// porque el paquete de npm no lleva el resto del repositorio. Con --borrar quita la copia
// después, para que en el repositorio siga habiendo una sola versión del fichero.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const aqui = path.dirname(fileURLToPath(import.meta.url));
const destino = path.join(aqui, 'lib', 'herramientas.js');

if (process.argv.includes('--borrar')) {
	fs.rmSync(path.join(aqui, 'lib'), { recursive: true, force: true });
} else {
	const original = path.resolve(aqui, '..', '..', 'src', 'lib', 'chat', 'herramientas.js');
	fs.mkdirSync(path.dirname(destino), { recursive: true });
	fs.copyFileSync(original, destino);
	console.error(`copiado ${path.relative(aqui, original)} -> lib/herramientas.js`);
}
