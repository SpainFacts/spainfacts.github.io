// Configuración de SvelteKit que Evidence fusiona con la suya (.evidence/template/svelte.config.js).
//
// prerender.concurrency: SvelteKit prerenderiza de una en una por defecto y con ~1.800 páginas
// (5 idiomas) eso eran ~28 min del deploy. PRERENDER_CONCURRENCIA lo cambia sin tocar el código.
//
// En los builds parciales (tools/build-parcial.mjs pone BUILD_PARCIAL=1) faltan a propósito
// casi todas las páginas, así que los enlaces del menú a ellas dan 404 al prerenderizar y eso
// no debe parar el build. Lo mismo en los builds por idioma (tools/build-idioma.mjs): los
// enlaces a los otros idiomas no existen en ese build.
//
// version.name: SvelteKit escribe por defecto la hora del build en _app/version.json. El deploy
// compila cada idioma por separado y los junta (tools/fusionar-builds.mjs): con SPAINFACTS_VERSION
// los cinco builds llevan la misma versión y ese fichero no choca al fusionarlos. Tiene que ser una
// marca de tiempo en milisegundos, como la de SvelteKit: LastRefreshed («Última publicación del
// sitio», en la portada) la lee con Number(version) y con otro texto la portada da error 500.
const concurrency = Number(process.env.PRERENDER_CONCURRENCIA ?? 4);
const version = process.env.SPAINFACTS_VERSION;
const parcial = process.env.BUILD_PARCIAL === '1' || process.env.SPAINFACTS_404_RAPIDO === '1';

export default {
	kit: {
		prerender: {
			concurrency,
			handleHttpError: parcial ? ({ status, message }) => {
				if (status !== 404) throw new Error(message);
				console.warn(message);
			} : 'fail',
			handleMissingId: 'warn'
		},
		...(version ? { version: { name: version } } : {})
	}
};
