<script>
    import { page } from '$app/stores';
    import { idiomaDeRuta } from '../i18n.js';
    import { numero, vtexto, descargarCSV } from '../vida.js';
    export let data=[];
    $: lang=idiomaDeRuta($page.url.pathname); $: tx=n=>vtexto(lang,n);
    const textos={es:['Ingreso neto mensual del hogar (€)','Superficie (m²)','Precio orientativo','Alquiler mediano mensual','Años de ingresos netos íntegros','del ingreso neto mensual','Simulación, no oferta. No incluye impuestos, gastos de compra, financiación ni mantenimiento. Los datos pueden corresponder a años distintos.'],en:['Monthly net household income (€)','Floor area (m²)','Indicative price','Median monthly rent','Years of full net income','of monthly net income','Simulation, not an offer. Excludes taxes, purchase costs, financing and maintenance. Data may refer to different years.'],ca:['Ingressos nets mensuals de la llar (€)','Superfície (m²)','Preu orientatiu','Lloguer mitjà (mediana) mensual','Anys d’ingressos nets íntegres','dels ingressos nets mensuals','Simulació, no oferta. No inclou impostos, despeses de compra, finançament ni manteniment. Les dades poden correspondre a anys diferents.'],gl:['Ingreso neto mensual do fogar (€)','Superficie (m²)','Prezo orientativo','Alugueiro mediano mensual','Anos de ingresos netos íntegros','do ingreso neto mensual','Simulación, non oferta. Non inclúe impostos, gastos de compra, financiamento nin mantemento. Os datos poden corresponder a anos distintos.'],eu:['Etxeko hileko diru-sarrera garbiak (€)','Azalera (m²)','Gutxi gorabeherako prezioa','Hileko alokairuaren mediana','Diru-sarrera garbi osoen urteak','hileko diru-sarrera garbietatik','Simulazioa, ez eskaintza. Ez ditu zergak, erosketa-gastuak, finantzaketa edo mantentzea barne hartzen. Datuak urte desberdinetakoak izan daitezke.']};
    $: z=textos[lang]??textos.es;
    let cod='13',ingreso=2500,metros=90;
    $: filas=Array.from(data??[]); $: opciones=[...new Map(filas.map(f=>[f.cod,f.nombre])).entries()];
    $: propias=filas.filter(f=>f.cod===cod).sort((a,b)=>a.anio-b.anio);
    $: precio=propias.filter(f=>f.euros_m2!=null).at(-1);
    $: alquiler=propias.filter(f=>f.alquiler_mes_mediana!=null).at(-1);
    $: total=metros>0 && metros<=10000 && precio ? metros*precio.euros_m2 : null;
    $: anios=ingreso>0 && total!=null ? total/(ingreso*12):null;
    $: pct=ingreso>0 && alquiler ? alquiler.alquiler_mes_mediana/ingreso*100:null;
</script>
<section><div class="filtros"><label>{tx(0)}<select bind:value={cod}>{#each opciones as [c,n]}<option value={c}>{n}</option>{/each}</select></label><label>{z[0]}<input type="number" min="1" step="100" bind:value={ingreso}/></label><label>{z[1]}<input type="number" min="1" max="10000" bind:value={metros}/></label></div>
<p>{z[6]}</p><div class="resultados"><article><h2>{z[2]}</h2><strong>{numero(total,lang,0)} €</strong><p>{precio?.anio??'—'} · {numero(anios,lang)} {z[4]}</p></article><article><h2>{z[3]}</h2><strong>{numero(alquiler?.alquiler_mes_mediana,lang,0)} €</strong><p>{alquiler?.anio??'—'} · {numero(pct,lang)} % {z[5]}</p></article></div>
<button on:click={()=>descargarCSV([{territorio:precio?.nombre,ingreso_neto_mensual:ingreso,metros,precio:total,anio_precio:precio?.anio,alquiler:alquiler?.alquiler_mes_mediana,anio_alquiler:alquiler?.anio,anios_ingreso:anios,pct_alquiler:pct,fuente:'https://spainfacts.org/vivienda/esfuerzo/',tipo:'Simulación'}],'acceso-vivienda')}>{tx(5)}</button></section>
<style>section{padding:1.5rem;border:1px solid var(--sf-border,#cbd5e1);border-radius:1rem}.filtros,.resultados{display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:1rem}label{display:grid;gap:.5rem}input,select,button{padding:.7rem;border:1px solid #94a3b8;border-radius:.4rem;background:var(--sf-bg-card,#fff);color:inherit;max-width:100%}article{padding:1rem;background:var(--sf-bg-subtle,#f1f5f9);border-radius:.7rem}strong{font-size:2rem}</style>
