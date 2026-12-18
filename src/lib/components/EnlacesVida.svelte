<script>
 import { page } from '$app/stores';
 import { idiomaDeRuta, enlace } from '../i18n.js';
 import { VIDA_PAGINAS } from '../vida-paginas.js';
 $: lang=idiomaDeRuta($page.url.pathname);
</script>
<div class="herramientas">
 {#each VIDA_PAGINAS as p}<a href={enlace(p.href,lang)}><strong>{p.titulo[lang]}</strong><span>{p.desc[lang]}</span></a>{/each}
</div>
<style>.herramientas{display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:1rem;margin:2rem 0}.herramientas a{display:flex;flex-direction:column;gap:.7rem;padding:1.2rem;border:1px solid var(--sf-border,#cbd5e1);border-radius:.7rem;color:inherit;text-decoration:none}.herramientas a:hover{border-color:currentColor}.herramientas span{font-size:.85rem;line-height:1.5}</style>
