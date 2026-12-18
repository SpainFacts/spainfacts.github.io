<script>
    import { onMount, tick } from 'svelte';
    import { replaceState } from '$app/navigation';
    import { page } from '$app/stores';
    import { idiomaDeRuta } from '../i18n.js';
    import { numero, fechaISO, descargarCSV, vtexto } from '../vida.js';
    import ChatGrafico from './ChatGrafico.svelte';
    export let data = [];
    export let tema = '';
    $: lang = idiomaDeRuta($page.url.pathname);
    $: tx = n => vtexto(lang, n);
    $: filas = Array.from(data ?? []);
    $: territorios = [...new Set(filas.map(f => f.territorio))].sort();
    let territorio = '', categoria = '';
    $: if (territorios.length && !territorios.includes(territorio)) territorio = territorios.includes('Total Nacional') ? 'Total Nacional' : territorios[0];
    $: categorias = [...new Set(filas.filter(f => f.territorio === territorio).map(f => f.categoria))].sort();
    $: if (categorias.length && !categorias.includes(categoria)) categoria = categorias.includes('Parados → Ocupados') ? 'Parados → Ocupados' : categorias.includes('1') ? '1' : categorias[0];
    $: seleccion = filas.filter(f => f.territorio === territorio && f.categoria === categoria).sort((a,b) => fechaISO(a.periodo).localeCompare(fechaISO(b.periodo)));
    $: ultima = seleccion.at(-1);
    onMount(() => {
        const q = new URLSearchParams(location.search);
        territorio = q.get('territorio') ?? territorio;
        categoria = q.get('categoria') ?? categoria;
    });
    async function sincronizar() {
        // Al montar solo leemos la URL. Tras una selección, espera a que Svelte
        // ajuste también la categoría a las opciones del territorio nuevo.
        await tick();
        const url = new URL(location.href);
        url.searchParams.set('territorio', territorio);
        url.searchParams.set('categoria', categoria);
        replaceState(url, $page.state);
    }
</script>

<section class="vida-panel">
    <div class="vida-filtros">
        <label>{tx(0)}<select bind:value={territorio} on:change={sincronizar}>{#each territorios as t}<option>{t}</option>{/each}</select></label>
        <label>{tx(1)}<select bind:value={categoria} on:change={sincronizar}>{#each categorias as c}<option>{c}</option>{/each}</select></label>
    </div>
    {#if ultima}
        {#if ultima.es_proyeccion}<p class="vida-aviso">{tx(7)} · {ultima.periodo_txt}</p>{/if}
        <p class="vida-cifra">{numero(ultima.valor, lang)} <small>{ultima.unidad}</small></p>
        <p>{tx(2)}: {ultima.periodo_txt} · {tx(22)}: {fechaISO(ultima.extraido_en)}</p>
        <a href={ultima.url_fuente} target="_blank" rel="noreferrer">{tx(4)} · INE {ultima.tabla}</a>
        <ChatGrafico {lang} grafico={{tipo:'linea', x:'periodo', y:'valor', serie:'', titulo:categoria + ' · ' + ultima.unidad, filas:seleccion.map(f=>({...f, periodo:fechaISO(f.periodo)}))}} />
        <button on:click={() => descargarCSV(seleccion.map(f=>({...f,periodo:fechaISO(f.periodo),extraido_en:f.extraido_en instanceof Date ? f.extraido_en.toISOString() : f.extraido_en})),tema)}>{tx(5)}</button>
    {:else}<p role="status">{tx(6)}</p>{/if}
</section>

<style>
    .vida-panel { padding:1.5rem; border:1px solid var(--sf-border,#cbd5e1); border-radius:1rem; margin:1.5rem 0; }
    .vida-filtros { display:flex; flex-wrap:wrap; gap:1rem; }
    label { display:grid; gap:.4rem; flex:1; min-width:180px; }
    select { width:100%; padding:.7rem; border:1px solid #94a3b8; border-radius:.5rem; background:var(--sf-bg-card,#fff); color:inherit; }
    .vida-cifra { font-size:2.7rem; font-weight:750; margin:1rem 0; } small { font-size:1rem; }
    .vida-aviso { border-left:4px solid #d97706; padding:.7rem; }
    button { padding:.7rem 1rem; border:1px solid #94a3b8; border-radius:.5rem; }
</style>
