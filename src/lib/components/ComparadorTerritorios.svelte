<script>
    import { onMount } from 'svelte';
    import { replaceState } from '$app/navigation';
    import { page } from '$app/stores';
    import { idiomaDeRuta, enlace } from '../i18n.js';
    import { periodoComun, numero, descargarCSV, vtexto } from '../vida.js';
    export let data = []; export let solo = '';
    $: lang = idiomaDeRuta($page.url.pathname); $: tx = n => vtexto(lang,n);
    $: filas = Array.from(data ?? []);
    let nivel = 'ccaa', codigos = ['01','13'];
    $: opciones = [...new Map(filas.filter(f=>f.nivel===nivel).map(f=>[f.cod,f.nombre])).entries()].sort((a,b)=>a[1].localeCompare(b[1]));
    $: indicadores = [...new Set(filas.filter(f=>f.nivel===nivel && (!solo || solo.split(',').includes(f.indicador))).map(f=>f.indicador))];
    $: comparaciones = indicadores.map(id=>{
        const todas=filas.filter(f=>f.nivel===nivel && f.indicador===id);
        const periodo=periodoComun(todas,[...new Set(codigos)]);
        const elegidas=todas.filter(f=>f.periodo===periodo && codigos.includes(f.cod));
        return {id,periodo,elegidas,unidad:elegidas[0]?.unidad};
    });
    const nombres = {es:{poblacion:'Población',renta:'Renta neta por persona',paro:'Tasa de paro',vivienda:'Esfuerzo de compra',turismo:'Presión hotelera'},en:{poblacion:'Population',renta:'Net income per person',paro:'Unemployment rate',vivienda:'Home purchase effort',turismo:'Hotel pressure'},ca:{poblacion:'Població',renta:'Renda neta per persona',paro:'Taxa d’atur',vivienda:'Esforç de compra',turismo:'Pressió hotelera'},gl:{poblacion:'Poboación',renta:'Renda neta por persoa',paro:'Taxa de paro',vivienda:'Esforzo de compra',turismo:'Presión hoteleira'},eu:{poblacion:'Biztanleria',renta:'Pertsonako errenta garbia',paro:'Langabezia-tasa',vivienda:'Etxea erosteko ahalegina',turismo:'Hotel-presioa'}};
    const unidades = {
        es: ['habitantes', '€/persona', 'años de salario', 'noches de hotel por habitante'],
        en: ['residents', '€/person', 'years of salary', 'hotel nights per resident'],
        ca: ['habitants', '€/persona', 'anys de sou', 'nits d’hotel per habitant'],
        gl: ['habitantes', '€/persoa', 'anos de salario', 'noites de hotel por habitante'],
        eu: ['biztanle', '€/pertsona', 'soldata-urte', 'hoteleko gauak biztanleko']
    };
    function unidadLocal(unidad, idioma) {
        const [poblacion,renta,vivienda,turismo] = unidades[idioma];
        return String(unidad ?? '').replace('habitantes',poblacion).replace('€/persona',renta)
            .replace('años de salario',vivienda).replace('noches de hotel/habitante',turismo);
    }
    onMount(() => {
        const q = new URLSearchParams(location.search);
        if (['ccaa','provincia'].includes(q.get('nivel'))) nivel = q.get('nivel');
        const seleccion = [...new Set((q.get('territorios') ?? '').split(',').filter(x => /^\d{2}$/.test(x)))];
        if (seleccion.length >= 2 && seleccion.length <= 4) codigos = seleccion;
    });
    // Solo una acción del usuario modifica la URL, una vez iniciado el enrutador.
    function seleccionar(nuevos) {
        codigos = nuevos;
        const url = new URL(location.href);
        url.searchParams.set('nivel', nivel);
        url.searchParams.set('territorios', codigos.join(','));
        replaceState(url, $page.state);
    }
    function cambiarNivel(event) {
        nivel = event.currentTarget.value;
        seleccionar([...new Set(filas.filter(f => f.nivel === nivel).map(f => f.cod))].sort().slice(0,2));
    }
</script>
<section class="comparador">
    <p>{tx(21)}</p>
    <label>{tx(0)} <select value={nivel} on:change={cambiarNivel}><option value="ccaa">{tx(18)}</option><option value="provincia">{tx(19)}</option></select></label>
    <div class="selecciones">{#each codigos as cod,i}<div><select aria-label={tx(0)+' '+(i+1)} value={cod} on:change={e=>seleccionar(codigos.map((actual,j)=>i===j?e.currentTarget.value:actual))}>{#each opciones as [codigo,nombre]}<option value={codigo} disabled={codigo !== cod && codigos.includes(codigo)}>{nombre}</option>{/each}</select>{#if codigos.length>2}<button aria-label={tx(16)+' '+(i+1)} on:click={()=>seleccionar(codigos.filter((_,j)=>i!==j))}>×</button>{/if}</div>{/each}</div>
    {#if codigos.length<4}<button on:click={()=>{const siguiente=opciones.find(([c])=>!codigos.includes(c));if(siguiente)seleccionar([...codigos,siguiente[0]]);}}>{tx(15)}</button>{/if}
    {#each comparaciones as c}<article>
        <h2>{nombres[lang]?.[c.id] ?? c.id}</h2>
        {#if c.periodo}<p>{tx(13)}: {c.periodo} · {unidadLocal(c.unidad,lang)}</p>
        <table><thead><tr><th>{tx(0)}</th><th>{tx(3)}</th></tr></thead><tbody>{#each c.elegidas as f}<tr><th><a href={enlace(f.pagina,lang)}>{f.nombre}</a></th><td>{numero(f.valor,lang)}</td></tr>{/each}</tbody></table>
        <p><a href={c.elegidas[0]?.url_fuente} target="_blank" rel="noreferrer">{tx(4)} · {c.elegidas[0]?.fuente}</a></p>
        {:else}<p>{tx(14)}</p>{/if}
    </article>{/each}
    <button on:click={()=>descargarCSV(comparaciones.flatMap(c=>c.elegidas),'comparacion-territorial')}>{tx(5)}</button>
</section>
<style>
    .comparador {border:1px solid var(--sf-border,#cbd5e1);padding:1.5rem;border-radius:1rem;} .selecciones{display:flex;flex-wrap:wrap;gap:.7rem;margin:1rem 0;} .selecciones>div{display:flex;max-width:100%;} select,button{padding:.6rem;border:1px solid #94a3b8;border-radius:.4rem;background:var(--sf-bg-card,#fff);color:inherit;max-width:100%;} article{margin:1rem 0;padding:1rem;border-radius:.7rem;background:var(--sf-bg-subtle,#f1f5f9);}table{width:100%;}th,td{text-align:left;padding:.6rem;border-bottom:1px solid var(--sf-border,#cbd5e1);}td{font-variant-numeric:tabular-nums;}
    @media(max-width:600px){.comparador{padding:.75rem}article{padding:.75rem}td,th{padding:.4rem;overflow-wrap:anywhere}select{min-width:0}}
</style>
