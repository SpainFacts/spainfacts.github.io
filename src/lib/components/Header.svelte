<script>
    import CustomKebabMenu from "./CustomKebabMenu.svelte";
    import BuscadorGlobal from "./BuscadorGlobal.svelte";
    import { cargarTodosMunicipios } from "../indice-busqueda.js";
    import { VIDA_PAGINAS } from "../vida-paginas.js";
    import { etiquetasNavegacion, gruposTemas } from "../navegacion.js";
    import { page } from "$app/stores";
    import { IDIOMAS, idiomaDeRuta, rutaBase, rutaEnIdioma, enlace, t } from "../i18n.js";
    import { getThemeStores } from "../themes/themes.js";

    let isMenuOpen = false;
    let buscadorAbierto = false;
    let menuTemas;
    let menuHerramientas;
    let menuTerritorios;
    let botonMenu;
    let cabecera;
    let menuMovil;
    const { cycleAppearance, themesConfig, activeAppearance } = getThemeStores();
    const principales = [
        { href: "/comparar", etiqueta: "comparar" },
        { href: "/analisis", clave: "menu.analisis" }
    ];
    const territorios = [
        { href: '/territorios', titulo: {es:'Comunidades y provincias',en:'Regions and provinces',ca:'Comunitats i províncies',gl:'Comunidades e provincias',eu:'Erkidegoak eta probintziak'} },
        { href: '/territorios/municipios', clave:'buscador.municipios' },
        { href: '/varios/ciudades', titulo: {es:'Ciudades',en:'Cities',ca:'Ciutats',gl:'Cidades',eu:'Hiriak'} },
        { href: '/varios/mapas', titulo: {es:'España en mapas',en:'Spain in maps',ca:'Espanya en mapes',gl:'España en mapas',eu:'Espainia mapetan'} }
    ];
    const herramientas = [
        { href: "/varios", clave: "menu.varios" },
        { href: "/chat", clave: "menu.chat" },
        { href: "/fuentes", clave: "menu.fuentes" }
    ];
    $: lang = idiomaDeRuta($page.url.pathname);
    $: ruta = rutaBase($page.url.pathname);
    $: herramientasVida = VIDA_PAGINAS.filter(p => p.href !== "/comparar");

    function etiqueta(item, idioma) {
        return item.clave ? t(item.clave, idioma) : item.etiqueta
            ? etiquetasNavegacion[item.etiqueta][idioma] : (item.nombre ?? item.titulo)[idioma] ?? (item.nombre ?? item.titulo).es;
    }
    function activo(base, actual) {
        return actual === base || actual.startsWith(base + "/");
    }
    function cerrar() {
        isMenuOpen = false;
        if (menuTemas) menuTemas.open = false;
        if (menuTerritorios) menuTerritorios.open = false;
        if (menuHerramientas) menuHerramientas.open = false;
    }
    $: ruta, cerrar();
    function clicGlobal(e) {
        if (menuTerritorios?.open && !menuTerritorios.contains(e.target)) menuTerritorios.open = false;
        if (menuTemas?.open && !menuTemas.contains(e.target)) menuTemas.open = false;
        if (menuHerramientas?.open && !menuHerramientas.contains(e.target)) menuHerramientas.open = false;
        if (isMenuOpen && !e.composedPath().includes(cabecera)) cerrar();
    }
    function teclaGlobal(e) {
        if (e.key !== "Escape") return;
        const abierto = menuMovil?.querySelector("details[open]") ??
            [menuTemas,menuTerritorios,menuHerramientas].find(menu => menu?.open);
        if (abierto) {
            abierto.open = false;
            abierto.querySelector("summary")?.focus();
        } else if (isMenuOpen) {
            isMenuOpen = false;
            botonMenu?.focus();
        }
    }
    function salirDelMenu(e) {
        if (!e.currentTarget.contains(e.relatedTarget)) e.currentTarget.open = false;
    }
    function cambiarIdioma(e) {
        const nuevo = e.currentTarget.value;
        try { localStorage.setItem("idioma", nuevo); } catch {}
        window.location.assign(rutaEnIdioma($page.url.pathname, nuevo) + location.search + location.hash);
    }
</script>

<svelte:window on:keydown={teclaGlobal} on:click={clicGlobal} />

<header bind:this={cabecera} class="sf-header sticky top-0 z-50 border-b border-[var(--sf-border)] backdrop-blur-md print:hidden">
    <div class="mx-auto max-w-7xl px-3 sm:px-6 lg:px-8">
        <div class="flex h-16 items-center justify-between gap-2">
            <div class="flex min-w-0 items-center gap-2 lg:gap-5">
                <button type="button" class="nav-icon lg:hidden" aria-label={isMenuOpen ? t("menu.cerrar", lang) : t("menu.abrir", lang)}
                    aria-expanded={isMenuOpen} aria-controls="mobile-menu" bind:this={botonMenu}
                    on:click={() => (isMenuOpen = !isMenuOpen)}>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">
                        {#if isMenuOpen}<path d="M6 6l12 12M18 6L6 18" />{:else}<path d="M4 6h16M4 12h16M4 18h16" />{/if}
                    </svg>
                </button>
                <a href={enlace("/", lang)} class="brand" aria-label={t("menu.inicio", lang)} on:click={cerrar}>Spain<span class="sf-brand-accent">Facts</span></a>
                <nav class="hidden items-center gap-1 lg:flex" aria-label={t("menu.principal", lang)}>
                    <details class="nav-disclosure" bind:this={menuTemas} on:focusout={salirDelMenu}>
                        <summary class:nav-active={gruposTemas.some(grupo => grupo.enlaces.some(p => activo(p.href, ruta)))}>
                            {etiquetasNavegacion.temas[lang]} <span class="chevron" aria-hidden="true">⌄</span>
                        </summary>
                        <div class="nav-panel topics-panel">
                            {#each gruposTemas as grupo}
                                <div class="space-y-1">
                                    <h2 class="group-title">{grupo.titulo[lang]}</h2>
                                    {#each grupo.enlaces as item}
                                        <a class="panel-link" class:current={activo(item.href, ruta)} href={enlace(item.href, lang)}
                                            aria-current={ruta === item.href ? "page" : undefined} on:click={cerrar}>{etiqueta(item, lang)}</a>
                                    {/each}
                                </div>
                            {/each}
                        </div>
                    </details>
                    <details class="nav-disclosure" bind:this={menuTerritorios} on:focusout={salirDelMenu}>
                        <summary class:nav-active={territorios.some(item=>activo(item.href,ruta))}>{t("menu.territorios",lang)} <span class="chevron" aria-hidden="true">⌄</span></summary>
                        <div class="nav-panel tools-panel">
                            {#each territorios as item}
                                <a class="panel-link" href={enlace(item.href,lang)} on:click={cerrar}>{etiqueta(item,lang)}</a>
                            {/each}
                        </div>
                    </details>
                    {#each principales as item}
                        <a class="nav-link" class:nav-active={activo(item.href, ruta)} href={enlace(item.href, lang)}
                            aria-current={ruta === item.href ? "page" : undefined} on:click={cerrar}>{etiqueta(item, lang)}</a>
                    {/each}
                    <details class="nav-disclosure" bind:this={menuHerramientas} on:focusout={salirDelMenu}>
                        <summary class:nav-active={[...herramientas, ...herramientasVida].some(p => activo(p.href, ruta))}>
                            {etiquetasNavegacion.herramientas[lang]} <span class="chevron" aria-hidden="true">⌄</span>
                        </summary>
                        <div class="nav-panel tools-panel">
                            {#each [...herramientas, ...herramientasVida] as item}
                                <a class="panel-link" class:current={activo(item.href, ruta)} href={enlace(item.href, lang)}
                                    aria-current={ruta === item.href ? "page" : undefined} on:click={cerrar}>{etiqueta(item, lang)}</a>
                            {/each}
                        </div>
                    </details>
                </nav>
            </div>
            <div class="flex shrink-0 items-center gap-1 sm:gap-2">
                <button type="button" class="nav-icon" aria-label={t("menu.buscar", lang)} title={t("menu.buscar", lang)}
                    on:click={() => { cerrar(); buscadorAbierto = true; }}
                    on:mouseenter={() => cargarTodosMunicipios()} on:focus={() => cargarTodosMunicipios()}>
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><circle cx="10.5" cy="10.5" r="6.5"/><path d="m16 16 5 5"/></svg>
                </button>
                <label class="language-control">
                    <span class="sr-only">{t("menu.idioma", lang)}</span>
                    <select value={lang} on:change={cambiarIdioma}>
                            {#each Object.entries(IDIOMAS) as [codigo, info]}
                            <option value={codigo} lang={codigo} title={info.nombre}>{info.corto}</option>
                        {/each}
                    </select>
                </label>
                {#if $themesConfig.appearance.switcher}
                    <button type="button" class="nav-icon" aria-label={etiquetasNavegacion.apariencia[lang]}
                        title={etiquetasNavegacion.apariencia[lang]} on:click={cycleAppearance}>
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true">
                            {#if $activeAppearance === "dark"}<path d="M20 15.5A8.5 8.5 0 0 1 8.5 4 8.5 8.5 0 1 0 20 15.5Z"/>
                            {:else}<circle cx="12" cy="12" r="4"/><path d="M12 2v3m0 14v3M2 12h3m14 0h3M5 5l2 2m10 10 2 2M19 5l-2 2M7 17l-2 2"/>{/if}
                        </svg>
                    </button>
                {/if}
                <CustomKebabMenu />
            </div>
        </div>
    </div>
    {#if isMenuOpen}
        <nav bind:this={menuMovil} id="mobile-menu" class="mobile-panel lg:hidden" aria-label={t("menu.principal", lang)}>
            <details class="mobile-group">
                <summary>{t("menu.territorios",lang)}</summary>
                {#each territorios as item}
                    <a class="panel-link" href={enlace(item.href,lang)} on:click={cerrar}>{etiqueta(item,lang)}</a>
                {/each}
            </details>
            {#each principales as item}
                <a class="panel-link" class:current={activo(item.href, ruta)} href={enlace(item.href, lang)}
                    aria-current={ruta === item.href ? "page" : undefined} on:click={cerrar}>{etiqueta(item, lang)}</a>
            {/each}
            <details class="mobile-group">
                <summary>{etiquetasNavegacion.temas[lang]}</summary>
                {#each gruposTemas as grupo}
                    <div class="mobile-topic-group">
                        <h2 class="group-title">{grupo.titulo[lang]}</h2>
                        {#each grupo.enlaces as item}
                            <a class="panel-link" class:current={activo(item.href, ruta)} href={enlace(item.href, lang)}
                                aria-current={ruta === item.href ? "page" : undefined} on:click={cerrar}>{etiqueta(item, lang)}</a>
                        {/each}
                    </div>
                {/each}
            </details>
            <details class="mobile-group">
                <summary>{etiquetasNavegacion.herramientas[lang]}</summary>
                {#each [...herramientas, ...herramientasVida] as item}
                    <a class="panel-link" class:current={activo(item.href, ruta)} href={enlace(item.href, lang)}
                        aria-current={ruta === item.href ? "page" : undefined} on:click={cerrar}>{etiqueta(item, lang)}</a>
                {/each}
            </details>
        </nav>
    {/if}
</header>

<BuscadorGlobal bind:abierto={buscadorAbierto} />

<style>
    .sf-header { color: #374151; background: var(--sf-bg-card, white); }
    .brand { white-space: nowrap; font-size: 1.25rem; font-weight: 800; letter-spacing: -.055em; color: inherit; text-decoration: none; }
    .nav-link, .nav-disclosure > summary, .mobile-group > summary {
        display: flex; align-items: center; gap: .35rem; padding: .5rem .65rem;
        border-radius: .55rem; font-size: .9rem; font-weight: 600; white-space: nowrap;
        cursor: pointer; color: inherit; text-decoration: none;
    }
    summary { list-style: none; }
    summary::-webkit-details-marker { display: none; }
    .nav-link:hover, .nav-disclosure > summary:hover, .nav-icon:hover, .panel-link:hover, .mobile-group > summary:hover { background: var(--sf-bg-subtle, #e5e7eb); }
    .nav-active, .current { color: #2563eb !important; background: #2563eb12; }
    .nav-disclosure { position: relative; }
    .chevron { font-size: 1rem; line-height: .8; }
    .nav-panel { position: absolute; top: calc(100% + .5rem); padding: .65rem; border: 1px solid var(--sf-border, #d1d5db); border-radius: .85rem; background: var(--sf-bg-card, white); box-shadow: 0 12px 30px #0002; }
    .topics-panel { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: .5rem; width: 40rem; left: 0; }
    .group-title { padding: .5rem .65rem; font-size: .75rem; font-weight: 700; color: var(--sf-accent, #2563eb); }
    .mobile-topic-group { margin: .25rem 0 .5rem; border-top: 1px solid var(--sf-border, #d1d5db); }
    .tools-panel { width: 17rem; right: 0; max-height: 65vh; overflow-y: auto; }
    .panel-link { display: block; padding: .55rem .65rem; border-radius: .5rem; font-size: .875rem; font-weight: 500; color: inherit; text-decoration: none; }
    .nav-icon { display: inline-flex; align-items: center; justify-content: center; width: 2.25rem; height: 2.25rem; border-radius: .55rem; color: inherit; }
    .nav-icon svg { width: 1.25rem; height: 1.25rem; }
    .language-control select { background: transparent; color: inherit; border: 1px solid var(--sf-border, #d1d5db); border-radius: .5rem; padding: .3rem .15rem .3rem .35rem; font-size: .75rem; cursor: pointer; }
    .language-control option { background: white; color: #111827; }
    .mobile-panel { border-top: 1px solid var(--sf-border, #d1d5db); padding: .5rem .75rem 1rem; max-height: calc(100dvh - 4rem); overflow-y: auto; }
    .mobile-group > summary { justify-content: space-between; }
    .mobile-group > summary::after { content: "⌄"; }
    .mobile-group[open] > summary::after { transform: rotate(180deg); }
    .mobile-group .panel-link { margin-left: .75rem; }
    a:focus-visible, button:focus-visible, summary:focus-visible, select:focus-visible { outline: 2px solid #2563eb; outline-offset: 2px; }
    :global(.theme-dark) .sf-header { color: #e5e7eb; }
    :global(.theme-dark) .nav-active, :global(.theme-dark) .current { color: #93c5fd !important; }
    @media(min-width:1024px){button[aria-controls="mobile-menu"],.mobile-panel{display:none}}
</style>
