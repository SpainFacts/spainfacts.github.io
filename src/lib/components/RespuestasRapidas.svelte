<script>
 import { page } from '$app/stores';
 import { query } from '@evidence-dev/universal-sql/client-duckdb';
 import { idiomaDeRuta, enlace } from '../i18n.js';
 import { numero, fechaISO } from '../vida.js';
 $: lang=idiomaDeRuta($page.url.pathname);
 const textos={es:['Consulta rápida sin modelo','IPC general','Tasa de paro','Población','No se pudo consultar el dato.','Periodo observado'],en:['Quick lookup without a model','Headline CPI','Unemployment rate','Population','Data lookup failed.','Observation period'],ca:['Consulta ràpida sense model','IPC general','Taxa d’atur','Població','No s’ha pogut consultar la dada.','Període observat'],gl:['Consulta rápida sen modelo','IPC xeral','Taxa de paro','Poboación','Non se puido consultar o dato.','Período observado'],eu:['Kontsulta azkarra eredurik gabe','KPI orokorra','Langabezia-tasa','Biztanleria','Ezin izan da datua kontsultatu.','Behatutako aldia']};
 $: tx=textos[lang]??textos.es;
 const consultas=[
  {sql:'SELECT mes AS periodo, var_anual AS valor FROM mother.mercado_ipc_mensual ORDER BY mes DESC LIMIT 1',unidad:'%',ruta:'/economia/ipc'},
  {sql:"SELECT periodo, valor FROM mother.metricas WHERE metrica_id = 'tasa_paro' ORDER BY periodo DESC LIMIT 1",unidad:'%',ruta:'/economia/paro'},
  {sql:"SELECT anio::VARCHAR AS periodo, poblacion AS valor FROM mother.poblacion_territorios WHERE nivel = 'pais' AND sexo = 'Total' ORDER BY anio DESC LIMIT 1",unidad:'',ruta:'/demografia'}
 ];
 let resultado=null,cargando=false,error=false;
 async function consultar(i){cargando=true;error=false;resultado=null;try{const filas=await query(consultas[i].sql);if(!filas[0])throw Error();resultado={...filas[0],...consultas[i],i};}catch{error=true;}finally{cargando=false;}}
</script>
<section aria-label={tx[0]} class="rapidas"><strong>{tx[0]}</strong><div>{#each consultas as _,i}<button disabled={cargando} on:click={()=>consultar(i)}>{tx[i+1]}</button>{/each}</div>
<div aria-live="polite">{#if cargando}…{:else if error}{tx[4]}{:else if resultado}<p><a href={enlace(resultado.ruta,lang)}>{tx[resultado.i+1]}: {numero(resultado.valor,lang,resultado.i===2?0:1)} {resultado.unidad}</a> · {tx[5]}: {fechaISO(resultado.periodo)}</p>{/if}</div></section>
<style>.rapidas{padding:1rem;border:1px solid var(--sf-border,#cbd5e1);border-radius:.7rem;margin:1rem 0}.rapidas>div{display:flex;flex-wrap:wrap;gap:.5rem}button{padding:.5rem .7rem;border:1px solid #94a3b8;border-radius:.5rem;margin-top:.7rem}p{margin-top:.7rem}</style>
