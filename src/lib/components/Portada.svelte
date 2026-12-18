<script>
  import { page } from '$app/stores';
  import { idiomaDeRuta, enlace, IDIOMAS } from '../i18n.js';
  import { textosPortada } from '../portada.js';
  import BuscadorInicio from './BuscadorInicio.svelte';
  export let bloque;
  export let datos = [];
  export let indicador = '';
  export let poblacion = [];
  export let vida = [];
  $: actual = poblacion[poblacion.length - 1];
  $: previo = actual && poblacion.find(d => Number(d.anio) === Number(actual.anio) - 10);
  $: nacional = indicador === 'crecimiento' && previo?.valor && actual.valor != null
    ? (actual.valor / previo.valor - 1) * 100
    : indicador === 'vida' ? vida[vida.length - 1]?.valor : null;
  $: lang = idiomaDeRuta($page.url.pathname);
  $: tx = textosPortada(lang);
  $: numero = new Intl.NumberFormat(IDIOMAS[lang].locale, { maximumFractionDigits: 1 });
  $: ultimo = bloque === 'bolsillo' ? datos[datos.length-1] : null;
  $: antes = ultimo && datos.find(d => Number(d.anio) === Number(ultimo.anio)-10);
  $: ranking = bloque === 'mapas' ? [...datos].filter(d=>d.valor != null && Number.isFinite(Number(d.valor))).sort((a,b)=>b.valor-a.valor) : [];
  $: max = Math.max(1,...ranking.map(d=>Math.abs(d.valor)));
  $: unidad = indicador==='vida' ? tx.anios : ['empleo','crimen'].includes(indicador) ? '/1 000' : '%';
  const rutas = {
    inicio: {municipio:'/territorios/municipios', comparar:'/comparar', coste:'/vida/coste-de-vida'},
    mapas: {agua:'/energia-clima/embalses',centrales:'/energia-clima/centrales',suelo:'/territorios/suelos'},
    bolsillo: {cesta:'/vida/coste-de-vida', vivienda:'/vivienda/acceso', salarios:'/economia/salarios'},
    temas: {poblacion:'/demografia',economia:'/economia',casas:'/vivienda',cuentas:'/cuentas-publicas',energia:'/energia-clima',movilidad:'/movilidad',sociedad:'/sociedad',turismo:'/economia/presion-turistica',medios:'/medios'},
    cambios: {cambios:'/novedades',estado:'/estado-datos',directo:'/energia-clima/directo'},
    fuentes: {fuentes:'/fuentes',transparencia:'/transparencia'}
  };
</script>

{#if bloque === 'inicio'}
  <div class="not-prose sf-hero portada">
    <h1 class="font-editorial">{tx.titulo}</h1>
    <p>{tx.lema}</p>
    <BuscadorInicio opciones={datos} />
    <div class="atajos">
      {#each Object.entries(rutas.inicio) as [key,path]}
        <a href={enlace(path,lang)}>{tx[key]} <span aria-hidden="true">↗</span></a>
      {/each}
    </div>
    <a class="rigor" href={enlace('/fuentes',lang)}>{tx.rigor}</a>
  </div>
{:else}
  <div class="not-prose seccion" class:mapas={bloque==='mapas'}>
    {#if bloque==='mapas'}
      <h3>{tx.ranking}</h3>
      {#if nacional != null && Number.isFinite(Number(nacional))}
        <div class="fila nacional"><span>{{es:'España',en:'Spain',ca:'Espanya',gl:'España',eu:'Espainia'}[lang]}</span><strong>{numero.format(nacional)} {unidad}</strong></div>
      {/if}
      {#each [ranking.slice(0,4),ranking.slice(4).slice(-4)] as grupo,i}
        {#if grupo.length}
          <small>{i ? tx.bajos : tx.altos}</small>
          {#each grupo as fila}
            <a class="fila" href={fila.ruta} style:--peso={Math.abs(fila.valor)*100/max+'%'}>
              <span>{fila.nombre}</span><strong>{numero.format(fila.valor)} {unidad}</strong>
            </a>
          {/each}
        {/if}
      {/each}
      <small><a href={enlace('/varios/mapas',lang)}>{tx.mapas} →</a></small>
    {/if}
    <div class="enlaces" class:lista={bloque==='mapas' || bloque==='fuentes'}>
      {#each Object.entries(rutas[bloque]) as [key,path]}
        <a href={enlace(path,lang)}>{tx[key]} <span aria-hidden="true">→</span></a>
      {/each}
    </div>
    {#if antes && Number(antes.valor)>0 && ultimo.valor != null}
      <a class="decada" href={enlace('/demografia/evolucion-poblacion',lang)}>
        <span><b>{tx.decada}</b><br/>{tx.padron}</span>
        <span>{antes.anio}<br/><b>{numero.format(antes.valor)}</b></span>
        <span>{ultimo.anio}<br/><b>{numero.format(ultimo.valor)}</b></span>
        <strong>{ultimo.valor>antes.valor?'+':''}{numero.format((ultimo.valor/antes.valor-1)*100)} %</strong>
      </a>
    {/if}
  </div>
{/if}

<style>
  .portada{display:flex;flex-direction:column;align-items:center;padding:2.1rem 1rem 1.5rem;color:white;text-align:center;border-radius:1.15rem;position:relative;z-index:5}
  .portada h1{font-size:clamp(2rem,4.7vw,3.8rem);line-height:1.12;letter-spacing:-.04em;font-weight:700;color:white;margin:0}
  .portada p{font-size:clamp(1rem,2vw,1.25rem);color:#dbeafe;margin:.55rem 0 1.25rem}
  .portada :global(.relative.w-full){text-align:left}
  .atajos,.lista{display:flex;justify-content:center;flex-wrap:wrap;gap:.45rem 1.3rem}
  .atajos{margin:.75rem 0;font-size:.95rem;font-weight:600}
  .portada a{color:white;text-decoration:none;padding:.25rem 0}
  .portada .rigor{color:#cbd5e1;font-size:.82rem;text-wrap:balance}
  .portada a:hover,.seccion a:hover{text-decoration:underline;text-underline-offset:4px}
  .seccion{line-height:1.45}
  .seccion a{color:inherit;text-decoration:none}
  .enlaces:not(.lista){display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:0 1.5rem}
  .enlaces a,.fila,.decada{display:flex;justify-content:space-between;align-items:center;gap:.65rem}
  .enlaces a{padding:.95rem 0;border-bottom:1px solid var(--sf-border);font-weight:600}
  .enlaces span,.seccion .lista a,.decada strong{color:var(--sf-accent)}
  .lista{justify-content:flex-start;font-size:.9rem;gap:.3rem 1rem}
  .lista a{padding:.35rem 0;border:none}
  .decada{margin-top:1.4rem;background:var(--sf-bg-subtle);border-radius:.8rem;padding:1.25rem;font-size:.92rem;font-variant-numeric:tabular-nums}
  .decada b{font-size:1.15rem}
  .decada strong{font-size:1.5rem}
  .mapas h3{margin:0;font-size:1.12rem;font-weight:700}
  .mapas small{display:block;font-weight:600;margin:.9rem 0 .35rem}
  .fila{padding:.36rem 0;font-size:.9rem;position:relative;font-variant-numeric:tabular-nums}
  .fila strong{white-space:nowrap}
  .nacional{border-bottom:1px solid var(--sf-border)}
  .fila:not(.nacional):after{content:'';position:absolute;bottom:0;height:2px;background:var(--sf-accent);opacity:.5;width:var(--peso)}
  @media(max-width:720px){
    .portada{padding:1.25rem .8rem .85rem}
    .portada p{margin:.5rem 0 .9rem}
    .atajos{gap:.15rem .8rem;font-size:.85rem;margin:.5rem 0}
    .portada .rigor{font-size:.76rem}
    .enlaces:not(.lista){grid-template-columns:1fr}
    .enlaces a{padding:.7rem 0;font-size:.92rem}
    .decada{display:grid;grid-template-columns:1fr 1fr;padding:1rem}
    .decada span:first-child,.decada strong{grid-column:span 2}
  }
</style>
