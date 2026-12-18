<script>
    import { page } from '$app/stores';
    import { idiomaDeRuta } from '../i18n.js';
    import { cesta, numero, descargarCSV, fechaISO, vtexto } from '../vida.js';
    export let data = []; export let precios = [];
    $: lang = idiomaDeRuta($page.url.pathname); $: tx = n => vtexto(lang,n);
    $: filas = Array.from(data ?? []);
    $: territorios = [...new Set(filas.map(f=>f.territorio))].sort();
    let territorio = 'Total Nacional'; let gastos = []; let clave = '';
    $: anio = Math.max(...filas.filter(f=>f.territorio===territorio).map(f=>f.anio));
    $: base = filas.filter(f=>f.territorio===territorio && f.anio===anio && f.categoria!=='Índice general');
    $: if (base.length && clave!==territorio+anio) { clave=territorio+anio; reset(base); }
    function reset(rows) { gastos = rows.map(f=>({...f,gasto:Math.round(f.valor/12*100)/100})); }
    $: resultado = cesta(gastos, Array.from(precios ?? []));
</script>

<section class="coste">
    <label>{tx(0)} <select bind:value={territorio}>{#each territorios as t}<option>{t}</option>{/each}</select></label>
    <p>EPF {anio} · <a href="https://www.ine.es/jaxiT3/Tabla.htm?t=73991">INE 73991</a> · IPC {fechaISO(precios[0]?.mes)} · <a href="https://www.ine.es/jaxiT3/Tabla.htm?t=76125">INE 76125</a></p>
    <p>{tx(10)}</p>
    <div class="resumen" aria-live="polite"><span>{tx(9)}</span><strong>{numero(resultado.tasa,lang)} %</strong><span>{numero(resultado.diferencia,lang)} €/mes · {numero(resultado.total,lang)} €</span></div>
    <div class="grupos">{#each gastos as g, i}<label>{g.categoria}<input aria-label={g.categoria + ' — ' + tx(8)} type="number" min="0" max="1000000" step="1" bind:value={gastos[i].gasto} /><small>{tx(8)}</small></label>{/each}</div>
    <button on:click={()=>reset(base)}>{tx(17)}</button>
    <button on:click={()=>descargarCSV(resultado.filas.map(f=>({grupo:f.categoria,gasto_mensual:f.gasto,tasa_anual:f.precio?.var_anual,periodo_ipc:fechaISO(f.precio?.mes),anio_epf:anio,territorio,fuente_epf:f.url_fuente,fuente_ipc:'https://www.ine.es/jaxiT3/Tabla.htm?t=76125',tipo:'Simulación de pesos fijos'})), 'cesta-coste-vida')}>{tx(5)}</button>
    {#if resultado.cobertura<100}<p role="status">{tx(6)} · {numero(resultado.cobertura,lang)} %</p>{/if}
</section>

<style>
    .coste { border:1px solid var(--sf-border,#cbd5e1); border-radius:1rem; padding:1.5rem; }
    .grupos {display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:1rem;margin:1.5rem 0;}
    label {display:grid;gap:.5rem;align-content:start;} input,select {padding:.6rem;border:1px solid #94a3b8;border-radius:.4rem;background:var(--sf-bg-card,#fff);color:inherit;max-width:100%;}
    .resumen {display:flex;flex-direction:column;gap:.4rem;padding:1.2rem;background:var(--sf-bg-subtle,#f1f5f9);border-radius:.7rem;} strong {font-size:2.5rem;}
    button {padding:.6rem;border:1px solid #94a3b8;border-radius:.4rem;margin:.5rem .5rem 0 0;} small {font-size:.75rem;}
</style>
