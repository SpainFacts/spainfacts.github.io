<script>
    import { temasEditoriales } from '../temas-editoriales.js';
    import { rutaEnIdioma } from '../i18n.js';

    export let tema;
    export let lang = 'es';
    export let titulo;
    export let mostrarPreguntas = true;

    $: contenido = temasEditoriales[tema];
    $: texto = contenido?.textos[lang] ?? contenido?.textos.es;
    $: etiqueta = ({ es: 'Explora por pregunta', en: 'Explore by question', ca: 'Explora per pregunta', gl: 'Explora por pregunta', eu: 'Arakatu galderen bidez' })[lang];
</script>

<header class="tema-cabecera">
    <h1>{titulo}</h1>
    {#if texto}
        <p>{texto.intro}</p>
        {#if mostrarPreguntas}
        <nav aria-label={etiqueta}>
            <span>{etiqueta}</span>
            <div class="preguntas">
                {#each contenido.rutas as ruta, i}
                    <a href={rutaEnIdioma('/' + ruta, lang)}>{texto.preguntas[i]} <span aria-hidden="true">→</span></a>
                {/each}
            </div>
        </nav>
        {/if}
    {/if}
</header>

<style>
    .tema-cabecera { margin: 0 0 1.5rem; }
    h1 { font-weight: 700; font-family: var(--sf-font-editorial, Georgia, serif); font-size: clamp(2rem, 4vw, 3rem); line-height: 1.12; letter-spacing: -.035em; margin: 0; color: var(--sf-text, inherit); }
    p { margin: .65rem 0 1.1rem; max-width: 70ch; line-height: 1.55; color: inherit; }
    nav { border-top: 1px solid var(--sf-border, #94a3b8); padding-top: .75rem; }
    nav > span { font-size: .75rem; font-weight: 650; letter-spacing: .035em; }
    .preguntas { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 16rem), 1fr)); gap: .45rem .8rem; margin-top: .4rem; }
    a { border: 1px solid var(--sf-border, #94a3b8); border-radius: .55rem; padding: .65rem .8rem; color: inherit; font-size: .9rem; font-weight: 600; text-decoration: none; line-height: 1.35; }
    a:hover, a:focus-visible { border-color: var(--sf-topic-color, #2563eb); text-decoration: underline; }
    a span { color: var(--sf-topic-color, #2563eb); }
</style>
