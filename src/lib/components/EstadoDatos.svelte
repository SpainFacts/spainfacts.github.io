<script>
    import { onMount } from 'svelte';
    import { page } from '$app/stores';
    import { idiomaDeRuta, enlace } from '../i18n.js';
    import { fechaISO } from '../vida.js';
    export let novedades = false; export let compacto = false;
    let datos = null, error = false;
    $: lang = idiomaDeRuta($page.url.pathname);
    const texto={es:['Estado de los datos','Periodo observado','Publicación del sitio','Revisar actualización','No se pudo consultar el estado.','Sin umbral automático','En plazo','Cambios detectados','Primera instantánea: aún no hay una versión anterior para comparar.'],en:['Data status','Observation period','Site publication','Check freshness','Data status unavailable.','No automatic threshold','On time','Detected changes','First snapshot: no previous version to compare yet.'],ca:['Estat de les dades','Període observat','Publicació del lloc','Revisa l’actualització','No s’ha pogut consultar l’estat.','Sense llindar automàtic','Al dia','Canvis detectats','Primera instantània: encara no hi ha una versió anterior per comparar.'],gl:['Estado dos datos','Período observado','Publicación do sitio','Revisar actualización','Non se puido consultar o estado.','Sen limiar automático','Ao día','Cambios detectados','Primeira instantánea: aínda non hai unha versión anterior para comparar.'],eu:['Datuen egoera','Behatutako aldia','Gunearen argitalpena','Egiaztatu eguneraketa','Ezin izan da egoera kontsultatu.','Atalase automatikorik gabe','Epean','Hautemandako aldaketak','Lehen instantanea: oraindik ez dago aurreko bertsiorik konparatzeko.']};
    const etiquetas = {
        es: ['Actualización pendiente','Último dato disponible','Nueva serie','Cambio de periodo o cobertura','Cambio en los datos','Electricidad','Embalses','IPC','Paro'],
        en: ['Update pending','Latest available data','New series','Period or coverage changed','Data changed','Electricity','Reservoirs','CPI','Unemployment'],
        ca: ['Actualització pendent','Última dada disponible','Sèrie nova','Canvi de període o cobertura','Canvi en les dades','Electricitat','Embassaments','IPC','Atur'],
        gl: ['Actualización pendente','Último dato dispoñible','Nova serie','Cambio de período ou cobertura','Cambio nos datos','Electricidade','Encoros','IPC','Paro'],
        eu: ['Eguneratzeke','Azken datu erabilgarria','Serie berria','Aldia edo estaldura aldatu da','Datuak aldatu dira','Elektrizitatea','Urtegiak','KPI','Langabezia']
    };
    $: et = etiquetas[lang];
    const nombres = {electricidad_diaria:5,embalses_semanal:6,mercado_ipc_mensual:7,mercado_paro_trimestral:8};
    $: tx=texto[lang]??texto.es;
    onMount(async()=>{try{const r=await fetch('/chat/publicacion.json');if(!r.ok)throw Error();const d=await r.json();datos={...d,tablas:d.tablas.map(t=>{if(t.limite_dias==null)return t;const dias=Math.floor((Date.now()-new Date(t.periodo))/86400000);return {...t,dias,estado:!t.periodo||!Number.isFinite(dias)?'sin_fecha':dias<0?'fecha_futura':dias>t.limite_dias?'retrasada':'en_plazo'};})};}catch{error=true;}});
</script>
{#if compacto}
    {#if error}
        <aside role="status">{tx[4]} · <a href={enlace('/estado-datos',lang)}>{tx[0]}</a></aside>
    {:else if datos}
        <div class="estado-resumen not-prose">
            {#each datos.tablas.filter(t=>nombres[t.nombre]) as tabla}
                <a href={enlace(tabla.pagina || '/estado-datos',lang)}>
                    <strong>{et[nombres[tabla.nombre]]}</strong>
                    <time>{tabla.periodo ? fechaISO(tabla.periodo) : '—'}</time>
                    <span class:pendiente={tabla.estado!=='en_plazo'}>{tabla.estado==='en_plazo' ? et[1] : tabla.estado==='retrasada' ? et[0] : tx[3]}</span>
                </a>
            {/each}
        </div>
    {/if}
{:else}
    {#if error}<p role="status">{tx[4]}</p>{:else if !datos}<p role="status">…</p>{:else}
    <p>{tx[2]}: {datos.generado} · <code>{datos.snapshot_id.slice(0,12)}</code></p>
    {#if novedades}
        {#if datos.historial.length===1}<p>{tx[8]}</p>{/if}
        {#each datos.historial as e}<details><summary>{fechaISO(e.fecha)} · {e.cambios.length} {tx[7]}</summary><ul>{#each e.cambios as c}<li><strong>{c.tabla}</strong> · {et[c.tipo==='nueva'?2:c.tipo==='periodo_o_cobertura'?3:4]} · {c.antes??'—'} → {c.despues??'—'} {#each c.paginas??[] as p}<a href={enlace(p.ruta??p.url??'/fuentes',lang)}>{p.titulo??p.ruta}</a>{/each}</li>{/each}</ul></details>{/each}
    {:else}
        <div class="tabla"><table><thead><tr><th>{tx[0]}</th><th>{tx[1]}</th><th></th></tr></thead><tbody>{#each datos.tablas as t}<tr><th>{t.nombre}</th><td>{t.periodo??t.ultimo??'—'}</td><td>{t.estado==='en_plazo'?tx[6]:t.estado==='sin_umbral'?tx[5]:t.estado==='retrasada'?et[0]:tx[3]}</td></tr>{/each}</tbody></table></div>
    {/if}
    {/if}
{/if}
<style>
.estado-resumen{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,13rem),1fr));gap:.8rem;margin-top:1rem}
.estado-resumen a{display:grid;gap:.2rem;border-left:3px solid var(--sf-accent);padding:.25rem .75rem;color:inherit;text-decoration:none}
.estado-resumen a:hover strong{text-decoration:underline}
.estado-resumen time,.estado-resumen span{font-size:.875rem}
.estado-resumen a:has(.pendiente){border-color:#d97706}
@media(max-width:600px){.estado-resumen{grid-template-columns:repeat(2,minmax(0,1fr))}.estado-resumen a{overflow-wrap:anywhere;padding:0 .5rem}}
aside{padding:1rem;border-left:4px solid #d97706;margin:1rem 0;background:var(--sf-bg-subtle,#f1f5f9)}.tabla{overflow:auto}table{width:100%;font-size:.85rem}td,th{text-align:left;padding:.6rem;border-bottom:1px solid var(--sf-border,#cbd5e1)}details{padding:1rem;border-bottom:1px solid var(--sf-border,#cbd5e1)}</style>
