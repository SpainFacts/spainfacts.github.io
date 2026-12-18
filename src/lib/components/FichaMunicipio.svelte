<script>
    import { onMount } from 'svelte';
    import { page } from '$app/stores';
    import { idiomaDeRuta } from '../i18n.js';
    export let municipio = {};
    export let opciones = [];
    export let disponibles = [];
    $: lang = idiomaDeRuta($page.url.pathname);
    const textos = {
        es: ['Ubicación aproximada','Comparar población','Segundo municipio','Población','Secciones','Cuentas','Transparencia','Renta y paro','Barrios','Turismo','Suelo','Seguridad','Elecciones','Alcaldía','Fuentes'],
        en: ['Approximate location','Compare population','Second municipality','Population','Sections','Accounts','Transparency','Income and unemployment','Neighbourhoods','Tourism','Land','Crime','Elections','Mayor','Sources'],
        ca: ['Ubicació aproximada','Compara la població','Segon municipi','Població','Seccions','Comptes','Transparència','Renda i atur','Barris','Turisme','Sòl','Seguretat','Eleccions','Alcaldia','Fonts'],
        gl: ['Localización aproximada','Comparar poboación','Segundo municipio','Poboación','Seccións','Contas','Transparencia','Renda e paro','Barrios','Turismo','Solo','Seguridade','Eleccións','Alcaldía','Fontes'],
        eu: ['Gutxi gorabeherako kokapena','Biztanleria alderatu','Bigarren udalerria','Biztanleria','Atalak','Kontuak','Gardentasuna','Errenta eta langabezia','Auzoak','Turismoa','Lurzorua','Segurtasuna','Hauteskundeak','Alkatetza','Iturriak']
    };
    $: tx = textos[lang] ?? textos.es;
    const ids = ['cuentas','transparencia','renta','barrios','turismo','suelo','seguridad','elecciones','alcaldia','fuentes'];
    let cajas = {}, geo = null, segundo = '';
    onMount(() => {
        let activo = true;
        Promise.all([
            fetch('/geo/municipios-cajas.json').then(r => r.json()),
            fetch('/geo/ccaa.geojson').then(r => r.json())
        ]).then(([c,g]) => { if (activo) { cajas = c; geo = g; } }).catch(() => {});
        return () => { activo = false; };
    });
    const zona = (x,y) => y < 30 ? 'canarias' : y < 36.05 && y > 35.1 && x > -5.5 && x < -5.2 ? 'ceuta' : y < 35.5 && y > 35.1 && x > -3.1 && x < -2.8 ? 'melilla' : 'principal';
    const vistas = {
        principal: [-10,35.6,4.6,44.1,4,4,172,111],
        canarias: [-18.5,27.4,-12.8,29.6,4,119,67,30],
        ceuta: [-5.43,35.83,-5.27,35.94,77,119,47,30],
        melilla: [-3.04,35.25,-2.91,35.34,130,119,46,30]
    };
    function proyectar(x,y,z) {
        const [l,b,r,t,px,py,w,h] = vistas[z];
        return [px+(x-l)/(r-l)*w, py+(t-y)/(t-b)*h];
    }
    function formas(g) {
        return (g?.features ?? []).flatMap(f => {
            const ps = f.geometry?.type === 'Polygon' ? [f.geometry.coordinates] : f.geometry?.type === 'MultiPolygon' ? f.geometry.coordinates : [];
            return ps.map(p => {
                const [x,y] = p[0][0], z = zona(x,y);
                return p.map(anillo => anillo.map(([a,b],i) => {
                    const [u,v] = proyectar(a,b,z);
                    return (i ? 'L' : 'M') + u.toFixed(1) + ',' + v.toFixed(1);
                }).join('')+'Z').join('');
            });
        });
    }
    $: paths = formas(geo);
    $: caja = cajas[municipio?.cod_mun];
    $: punto = caja ? (() => { const x=(caja[0]+caja[2])/2, y=(caja[1]+caja[3])/2; return proyectar(x,y,zona(x,y)); })() : null;
    const etiqueta = o => o ? o.municipio + ' · ' + o.provincia + ' [' + o.cod_mun + ']' : '';
    $: filas = Array.from(opciones ?? []);
    $: sugerencias = segundo.trim().length >= 2 ? filas.filter(o => o.cod_mun !== municipio?.cod_mun && etiqueta(o).toLocaleLowerCase().includes(segundo.trim().toLocaleLowerCase())).slice(0, 15) : [];
    $: elegido = filas.find(o => etiqueta(o) === segundo && o.cod_mun !== municipio?.cod_mun);
    const numero = (n,l) => n == null ? '—' : new Intl.NumberFormat(l).format(n);
</script>

<div class="ficha not-prose">
    {#if punto && paths.length}
        <figure>
            <svg viewBox="0 0 180 153" role="img" aria-label={tx[0]}>
                {#each paths as d}<path {d} fill="#cbd5e1" stroke="#64748b" stroke-width=".55" />{/each}
                <circle cx={punto[0]} cy={punto[1]} r="3.8" fill="#dc2626" stroke="white" stroke-width="1.5" />
            </svg>
            <figcaption>{tx[0]}</figcaption>
        </figure>
    {/if}
    <div class="comparar">
        <h3>{tx[1]}</h3>
        <label for="comparar-municipio">{tx[2]}</label>
        <input id="comparar-municipio" list="municipios-comparacion" bind:value={segundo} placeholder={tx[2]} />
        <datalist id="municipios-comparacion">
            {#each sugerencias as o}
                <option value={etiqueta(o)}></option>
            {/each}
        </datalist>
        {#if elegido}
            <div class="barras">
                {#each [municipio, elegido] as m}
                    <div><span>{m.municipio}</span><strong>{numero(m.poblacion,lang)}</strong></div>
                    <div class="pista"><i style:width={Math.max(1,100 * Number(m.poblacion) / Math.max(Number(municipio.poblacion),Number(elegido.poblacion),1))+'%'}></i></div>
                {/each}
            </div>
        {/if}
    </div>
</div>
<nav class="secciones not-prose" aria-label={tx[4]}>
    <span>{tx[4]}</span>
    <a href="#poblacion">{tx[3]}</a>
    {#each ids as id,i}{#if disponibles[i] !== false}<a href={'#'+id}>{tx[i+5]}</a>{/if}{/each}
</nav>
<style>
    .ficha{display:flex;align-items:center;gap:1.25rem;border:1px solid #94a3b8;border-radius:.75rem;padding:1rem;margin:1rem 0}
    figure{flex:0 0 150px;margin:0;text-align:center}svg{width:100%;display:block}figcaption,label{font-size:.8rem;color:inherit;opacity:.8}
    .comparar{flex:1;min-width:0}h3{font-size:1rem;font-weight:650;margin:0 0 .4rem}label{display:block}
    input{border:1px solid #94a3b8;border-radius:.4rem;padding:.5rem;width:100%;background:transparent;color:inherit}
    .barras{margin-top:.7rem}.barras span{overflow-wrap:anywhere}.barras>div:not(.pista){display:flex;justify-content:space-between;gap:.5rem;font-size:.85rem}
    .pista{height:.45rem;background:#94a3b844;border-radius:1rem;margin:.25rem 0 .6rem;overflow:hidden}.pista i{display:block;height:100%;background:#2563eb;border-radius:1rem}
    .secciones{display:flex;flex-wrap:wrap;gap:.4rem;margin:1rem 0 1.5rem;align-items:center}.secciones span{font-size:.8rem;font-weight:650;margin-right:.3rem}
    .secciones a{font-size:.8rem;padding:.3rem .6rem;border:1px solid #94a3b8;border-radius:1rem;text-decoration:none}
    .secciones a:hover{text-decoration:underline}
    @media(max-width:520px){.ficha{flex-direction:column;align-items:stretch;gap:.7rem}figure{flex:auto;width:130px;align-self:center}}
</style>
