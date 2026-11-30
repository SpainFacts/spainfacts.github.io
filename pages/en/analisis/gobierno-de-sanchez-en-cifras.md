---
title: "The Sánchez Government in figures (2018-2026)"
description: "A data review of Pedro Sánchez's time in office, from taking office on 2 June 2018 to the general election of 29 November 2026: 74 official indicators per person and in constant euros, their starting point and latest figure, the EU's change over the same period, the prior trend and the pandemic."
i18n_origen: 9eff9495132c
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import DownloadCsvButton from '../../../../../../../src/lib/components/DownloadCsvButton.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Page text in English (the SQL and the markup are the same as in Spanish)
    const IDIOMA = 'en';
    const ruta = (p) => '/en' + p;
    const PUNTOS = 'pp';
    const MESES = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    const MESES_CORTOS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const SENTIDO = { positivo: '↑ Higher is better', negativo: '↓ Lower is better', neutro: '○ Not assessed' };
    const SENTIDO_TITULO = { positivo: 'Higher is better', negativo: 'Lower is better', neutro: 'Not assessed' };
    const EVOLUCION = {
        'Mejora': 'Improved',
        'Empeora': 'Worsened',
        'Estable': 'Stable',
        'Sin valoración': 'Not assessed',
        'Sin dato': 'No data before 2018'
    };
    const PREVIA = {
        'Mejoraba': 'Was improving',
        'Empeoraba': 'Was worsening',
        'Estable': 'Stable',
        'Sin valoración': 'Not assessed',
        'Sin serie previa': 'No earlier series'
    };
    const UE = {
        'Mejor que la UE': 'Better than the EU',
        'Peor que la UE': 'Worse than the EU',
        'Similar a la UE': 'Similar to the EU',
        'Sin valoración': 'Not assessed'
    };
    const T = {
        desde: 'since',
        datoHasta: 'data up to',
        ue: 'EU',
        sinUe: 'no EU comparison',
        marca: 'Jun 2018',
        de: 'of'
    };

    $: filas = Array.from(fichas ?? []);
    $: porId = Object.fromEntries(filas.map((d) => [d.indicador_id, d]));
    $: textoDe = Object.fromEntries(Array.from(textos ?? []).filter((t) => t.idioma === IDIOMA).map((t) => [t.indicador_id, t]));
    $: total = Array.from(balance ?? []).find((b) => b.orden_tema === 0) ?? {};
    $: porTema = Object.fromEntries(Array.from(balance ?? []).map((b) => [b.orden_tema, b]));

    // Dates and periods
    const fecha = (d, m, a) => (a ? `${d} ${MESES[m - 1]} ${a}` : '');
    // Etiquetas de periodo de sanchez_indicadores: 'AAAA', 'AAAA-MM', 'AAAA-TN', 'AAAA-SN',
    // 'AAAA-M01-MMM' (de enero a MMM) y '12M-AAAA-MM' (doce meses hasta AAAA-MM)
    const SEMESTRES = ['H1', 'H2'];
    const periodo = (p) => {
        const s = String(p ?? '');
        let r = s.match(/^(\d{4})-T(\d)$/);
        if (r) return `Q${r[2]} ${r[1]}`;
        r = s.match(/^(\d{4})-S(\d)$/);
        if (r) return `${SEMESTRES[Number(r[2]) - 1]} ${r[1]}`;
        r = s.match(/^(\d{4})-M(\d{2})-M(\d{2})$/);
        if (r) return `${r[1]} (${MESES_CORTOS[Number(r[2]) - 1]}-${MESES_CORTOS[Number(r[3]) - 1]})`;
        r = s.match(/^12M-(\d{4})-(\d{2})$/);
        if (r) return `12 months to ${MESES_CORTOS[Number(r[2]) - 1]} ${r[1]}`;
        r = s.match(/^(\d{4})-(\d{2})$/);
        if (r) return `${MESES_CORTOS[Number(r[2]) - 1]} ${r[1]}`;
        return s;
    };

    // Names, units and figures
    const nombre = (d, tx) => tx[d?.indicador_id]?.nombre ?? d?.nombre ?? '';
    const unidad = (d, tx) => (tx[d?.indicador_id]?.unidad ?? d?.unidad ?? '').replace('constant euros', `${d?.anio_base} euros`);
    const motivo = (d, tx) => tx[d?.indicador_id]?.motivo_sentido ?? '';
    const sufijo = (d) => (d?.unidad?.startsWith('%') ? ' %' : d?.unidad?.startsWith('euros constantes') ? ' €' : '');
    const cifra = (v, d) => (v === null || v === undefined ? '-' : formatNumber(v, d?.decimales ?? 1) + sufijo(d));
    const signo = (v) => (v > 0 ? '+' : '');
    // Change over the period: difference ('absoluta' indicators) or % change ('relativa')
    const cambioValor = (d) => (d?.variacion === 'relativa' ? d?.var_pct : d?.dif);
    const cambioUnidad = (d) => (d?.variacion === 'relativa' ? '%' : d?.unidad?.startsWith('%') ? PUNTOS : d?.unidad?.startsWith('euros constantes') ? '€' : '');
    const cambioTexto = (d) => {
        const v = cambioValor(d);
        if (v === null || v === undefined) return '-';
        const u = cambioUnidad(d);
        return `${signo(v)}${formatNumber(v, d?.variacion === 'relativa' ? 1 : (d?.decimales ?? 1))}${u ? ' ' + u : ''}`;
    };
    const previaTexto = (d) => {
        const v = d?.variacion === 'relativa' ? d?.var_previa_pct : d?.dif_previa;
        if (v === null || v === undefined) return '-';
        const u = cambioUnidad(d);
        return `${signo(v)}${formatNumber(v, d?.variacion === 'relativa' ? 1 : (d?.decimales ?? 1))}${u ? ' ' + u : ''}`;
    };
    // Change in the European source (in % if the indicator is 'relativa'; otherwise in its unit)
    const ueUnidad = (d) => (d?.variacion === 'relativa' ? '%' : d?.unidad_europa?.startsWith('%') ? PUNTOS : '');
    const ueCambio = (v, d) =>
        v === null || v === undefined ? '-' : `${signo(v)}${formatNumber(v, d?.variacion === 'relativa' ? 1 : (d?.decimales ?? 1))}${ueUnidad(d) ? ' ' + ueUnidad(d) : ''}`;
    const puesto = (p, n) => (p ? `${p} of ${n}` : '-');
    const direccion = (d) => (d?.sentido === 'positivo' ? 'positive-up' : d?.sentido === 'negativo' ? 'positive-down' : 'neutral');
    const colorEvolucion = (e) =>
        e === 'Mejora' || e === 'Mejoraba' || e === 'Mejor que la UE'
            ? 'text-emerald-700 dark:text-emerald-400'
            : e === 'Empeora' || e === 'Empeoraba' || e === 'Peor que la UE'
              ? 'text-rose-700 dark:text-rose-400'
              : 'text-gray-500 dark:text-gray-400';

    // Cards
    const periodoTarjeta = (d, tx) => `${unidad(d, tx)} · ${periodo(d?.periodo_ultimo)}`;
    const cambioTarjeta = (d) =>
        d?.valor_partida === null || d?.valor_partida === undefined ? EVOLUCION['Sin dato'] : `${T.desde} ${periodo(d?.periodo_partida)}: ${cifra(d?.valor_partida, d)}`;
    const etiquetaTarjeta = (d) =>
        [
            SENTIDO[d?.sentido],
            EVOLUCION[d?.evolucion] ?? d?.evolucion,
            d?.cambio_ue !== null && d?.cambio_ue !== undefined ? `${T.ue} ${d.anio_ue_partida}-${d.anio_ue_fin}: ${ueCambio(d.cambio_ue, d)}` : null,
            d?.dato_hasta ? `${T.datoHasta} ${d.dato_hasta}` : null
        ].filter(Boolean).join(' · ');
    const serieDe = (id, s) => Array.from(s ?? []).filter((x) => x.indicador_id === id).map((x) => ({ ...x, y: x.valor }));

    // Paragraph for each block, generated from the data
    const plural = (n, uno, varios) => `${n ?? 0} ${n === 1 ? uno : varios}`;
    const parrafoTema = (o, b, f, tx) => {
        const r = b[o];
        if (!r) return '';
        const lista = f.filter((d) => d.orden_tema === o);
        const top = lista
            .filter((d) => d.evolucion === 'Mejora' || d.evolucion === 'Empeora')
            .sort((x, y) => (y.intensidad ?? 0) - (x.intensidad ?? 0))[0];
        let t = `This block brings together ${plural(r.indicadores, 'indicator', 'indicators')}. `;
        if (r.valorables > 0) {
            t += `Of the ${r.valorables} that are assessed, ${r.mejoran} improved, ${r.empeoran} worsened and ${r.estables} stayed stable`;
            t += r.neutros > 0 ? `; ${plural(r.neutros, 'is', 'are')} not assessed.` : '.';
        } else {
            t += 'None is assessed: a rise or a fall is not in itself better or worse.';
        }
        if (top) {
            t += ` The one that moved most relative to its usual variation is “${nombre(top, tx)}”: ${cifra(top.valor_partida, top)} in ${periodo(top.periodo_partida)} and ${cifra(top.valor_ultimo, top)} in ${periodo(top.periodo_ultimo)} (${(EVOLUCION[top.evolucion] ?? '').toLowerCase()}).`;
        }
        if (r.ue_valorables > 0) {
            t += ` Compared with the EU's change over the same years: ${r.ue_mejor} better, ${r.ue_peor} worse and ${r.ue_similar} similar.`;
        }
        if (r.dato_corto > 0) {
            t += ` For ${plural(r.dato_corto, 'indicator', 'indicators')} the latest published figure is from before ${total.anio_fin_max}.`;
        }
        return t;
    };
</script>

```sql fichas
SELECT
    indicador_id, tema, CAST(orden_tema AS INTEGER) AS orden_tema, orden, nombre, unidad, decimales, sentido, variacion,
    frecuencia, modo, sin_estacionalidad,
    periodo_partida, valor_partida, periodo_ultimo, valor_ultimo,
    CAST(CAST(anio_base AS INTEGER) AS VARCHAR) AS anio_base,
    CAST(CAST(dato_hasta AS INTEGER) AS VARCHAR) AS dato_hasta,
    dif, var_pct, cambio_tipico, evolucion,
    periodo_mismo, valor_mismo, dif_mismo,
    CAST(CAST(anio_previo_inicio AS INTEGER) AS VARCHAR) AS anio_previo_inicio, valor_previo_inicio,
    CAST(CAST(anio_previo_fin AS INTEGER) AS VARCHAR) AS anio_previo_fin, valor_previo_fin,
    dif_previa, var_previa_pct, evolucion_previa,
    valor_2019, valor_2020, valor_2021,
    CAST(CAST(anio_ue_partida AS INTEGER) AS VARCHAR) AS anio_ue_partida,
    CAST(CAST(anio_ue_fin AS INTEGER) AS VARCHAR) AS anio_ue_fin,
    es_ue_partida, es_ue_fin, ue_partida, ue_fin, ue_media_simple,
    cambio_es_ue, cambio_ue, dif_es_ue, comparacion_ue,
    puesto_ue_partida, n_paises_ue_partida, puesto_ue_fin, n_paises_ue_fin, unidad_europa,
    abs(dif) / nullif(cambio_tipico, 0) AS intensidad,
    fuente, url_fuente, pagina
FROM mother.sanchez_indicadores
ORDER BY orden
```

```sql serie
SELECT indicador_id, CAST(anio AS INTEGER) AS anio, valor
FROM mother.sanchez_series
WHERE anio >= 2005
ORDER BY orden, anio
```

```sql textos
SELECT indicador_id, idioma, tema, nombre, unidad, motivo_sentido
FROM mother.sanchez_textos
```

```sql balance
SELECT
    tema, CAST(orden_tema AS INTEGER) AS orden_tema,
    indicadores, valorables, mejoran, empeoran, estables, neutros, sin_dato, dato_corto,
    con_ue, ue_valorables, ue_mejor, ue_peor, ue_similar,
    previa_valorables, previa_mejoraba, previa_empeoraba, previa_estable,
    mejoran_y_mejoraban, empeoran_y_empeoraban, mejoran_y_empeoraban, empeoran_y_mejoraban,
    sentido_positivo, sentido_negativo, fuentes,
    CAST(CAST(anio_base AS INTEGER) AS VARCHAR) AS anio_base,
    CAST(day(fecha_inicio) AS INTEGER) AS dia_inicio, CAST(month(fecha_inicio) AS INTEGER) AS mes_inicio,
    CAST(CAST(year(fecha_inicio) AS INTEGER) AS VARCHAR) AS anio_inicio,
    CAST(day(fecha_fin) AS INTEGER) AS dia_fin, CAST(month(fecha_fin) AS INTEGER) AS mes_fin,
    CAST(CAST(year(fecha_fin) AS INTEGER) AS VARCHAR) AS anio_fin,
    CAST(CAST(year(fecha_inicio) - 1 AS INTEGER) AS VARCHAR) AS anio_partida,
    CAST(CAST(year(fecha_fin + INTERVAL 1 DAY) - 1 AS INTEGER) AS VARCHAR) AS anio_fin_max,
    presidente
FROM mother.sanchez_balance
ORDER BY orden_tema
```

```sql pandemia
WITH v AS (
    SELECT
        sentido, cambio_tipico,
        CASE WHEN sentido = 'positivo' THEN 1 WHEN sentido = 'negativo' THEN -1 END AS s,
        valor_2019, valor_2020, valor_2021, evolucion
    FROM mother.sanchez_indicadores
    WHERE sentido <> 'neutro' AND valor_2019 IS NOT NULL AND valor_2020 IS NOT NULL
)
SELECT
    count(*) AS con_dato,
    count(*) FILTER (WHERE (valor_2020 - valor_2019) * s <= -cambio_tipico) AS peor_2020,
    count(*) FILTER (WHERE (valor_2020 - valor_2019) * s >= cambio_tipico) AS mejor_2020,
    count(*) FILTER (WHERE valor_2021 IS NOT NULL AND (valor_2020 - valor_2019) * s <= -cambio_tipico
                     AND (valor_2021 - valor_2019) * s > -cambio_tipico) AS recuperado_2021
FROM v
```

<div class="not-prose mb-4 flex flex-wrap items-center gap-2 text-xs font-semibold text-gray-500 dark:text-gray-400">
    <a href="/en/analisis" class="text-blue-600 dark:text-blue-400 hover:underline no-underline">← Data Analysis</a>
    <span>·</span>
    <span class="rounded-full bg-sky-100 dark:bg-sky-950/60 px-2.5 py-0.5 text-sky-800 dark:text-sky-300">Term in review</span>
    <span>·</span>
    <a href="/en/analisis/espana-en-cifras" class="hover:underline text-gray-600 dark:text-gray-400 no-underline">Spain in figures: the last ten years →</a>
</div>

# 🏛️ The Sánchez Government in figures (2018-2026)

This page measures how **{total.indicadores} official indicators** for Spain changed between {total.presidente} taking office on {fecha(total.dia_inicio, total.mes_inicio, total.anio_inicio)} and the general election of {fecha(total.dia_fin, total.mes_fin, total.anio_fin)}. They are the same indicators as in [Spain in figures](/en/analisis/espana-en-cifras) plus {total.indicadores - 50} more, from {total.fuentes} sources: employment, prices and wages, housing, public finances, health, education, crime and justice, energy and the environment, mobility, institutions, social protection and equality. All figures are given **per person, as a percentage or as a rate**, and amounts in **{total.anio_base} euros, adjusted for inflation**.

For each indicator the page gives the **starting point** (the last complete figure before June 2018: the year {total.anio_partida}, or May or the first quarter of 2018 for monthly and quarterly series), the **latest published figure**, including 2026 where it already exists, and the change between the two, with three comparisons to put it in context: how much the **European Union** changed over the same years, the **prior trend** (how much the same indicator moved over a period of equal length before 2018) and the **pandemic** years.

Before reading the figures, three caveats:

- **A figure changing during a government's term does not mean the government changed it.** Many indicators depend on the international situation (energy prices, European Central Bank interest rates), on the European Union (funds, rules, climate targets), on decisions by previous governments and on the autonomous communities.
- **The 2020 pandemic falls in the middle of the period.** It sank economic activity, employment and mobility in 2020 and sent public spending and debt soaring; much of what can be seen in 2020 and 2021 is due to it.
- **Health, education and housing are the responsibility of the autonomous communities.** The central government sets the framework and part of the funding, but waiting lists, primary care doctors, teachers or public housing depend above all on the regional governments.

The same method works for any other prime minister: the dates are in a single place and only need to be changed. This is SpainFacts' own analysis with official data; the full method is at the end.

## How to read this page

Each indicator carries one of these three **direction** labels:

- **↑ Higher is better**: for example, the employment rate, life expectancy or recycling.
- **↓ Lower is better**: for example, unemployment, public debt or emissions.
- **○ Not assessed**: a rise or a fall is not in itself better or worse, or it depends on who you are (inflation, house prices, public spending, defence spending, the minimum wage...).

**Who decides the direction?** SpainFacts does not decide it according to its own preferences: it is taken from the **declared objective of public policy** (the Constitution, a law, a national or European strategy with a specific target) or from the **consensus of the body that publishes the data** (Eurostat, the OECD, the WHO...). When there is no clear objective, or the same change is good for some and bad for others, the indicator is **not assessed**. The table below gives the reason for each one.

**What do “improved”, “worsened” and “stable” mean?** The latest figure is compared with the starting point. If the change is smaller than what that indicator **usually moves from one year to the next** (the median of its annual changes over the whole series), it is considered **stable**. If it is larger, it is **improved** or **worsened** depending on its direction. The label only describes which way the figure has moved: **it does not say why it changed, nor who deserves the credit or the blame**.

**How recent is the latest figure?** It is the most recent period published, including 2026: the latest month or quarter for rates, prices and stocks (“Oct 2026”, “Q2 2026”); the last twelve months for what adds up over the year, such as crimes or journeys (“12 months to Jun 2026”); and January to the latest month, compared with the same months of {total.anio_partida}, for shares that change a lot from one month to the next, such as electric cars (“2026 (Jan-Sep)”). What is only published once a year stays at the latest year published, and the card flags it with “data up to”.

<details class="my-4">
<summary class="cursor-pointer font-semibold">All indicators, grouped by direction, with the reason for each one</summary>
<div class="not-prose overflow-x-auto my-3">
<table class="w-full text-sm">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicator</th>
            <th class="py-2 pl-2">Why it has this direction</th>
        </tr>
    </thead>
    <tbody>
        {#each ['positivo', 'negativo', 'neutro'] as s}
            <tr class="border-b border-[var(--sf-border)] bg-[var(--sf-bg-subtle)]">
                <td colspan="2" class="py-2 pr-3 font-bold text-gray-800 dark:text-gray-200">{SENTIDO[s]} ({filas.filter((d) => d.sentido === s).length})</td>
            </tr>
            {#each filas.filter((d) => d.sentido === s) as d}
                <tr class="border-b border-[var(--sf-border)] align-top">
                    <td class="py-1.5 pr-3"><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a></td>
                    <td class="py-1.5 pl-2 text-gray-600 dark:text-gray-400">{motivo(d, textoDe)}</td>
                </tr>
            {/each}
        {/each}
    </tbody>
</table>
</div>
</details>

On the cards, the coloured badge is the change over the period (green if it improved, red if it worsened, blue if it is not assessed); below it are the direction, the result and the EU's change over the same years. The dashed line on the mini chart marks 2018. Changes in percentages are given in percentage points (pp) and changes in euro or per-person figures in % change.

## Summary: what has improved and what has worsened

<Grid cols=4>
    <KpiCard
        title="Improved"
        value={total.mejoran}
        formattedValue="{total.mejoran} of {total.valorables}"
        period="assessed indicators"
        direction="positive-up"
    />
    <KpiCard
        title="Worsened"
        value={total.empeoran}
        formattedValue="{total.empeoran} of {total.valorables}"
        period="assessed indicators"
        direction="positive-down"
    />
    <KpiCard
        title="Stable"
        value={total.estables}
        formattedValue="{total.estables} of {total.valorables}"
        period="change smaller than the usual year-to-year variation"
    />
    <KpiCard
        title="Better than the EU over the same period"
        value={total.ue_mejor}
        formattedValue="{total.ue_mejor} of {total.ue_valorables}"
        period="indicators with EU data · {total.ue_peor} worse · {total.ue_similar} similar"
        direction="positive-up"
    />
</Grid>

Of the {total.indicadores} indicators, **{total.valorables} are assessed** and have data at the start and end of the period: **{total.mejoran} improved, {total.empeoran} worsened and {total.estables} stayed stable**. Another {total.neutros} are not assessed and for {total.sin_dato} there is no data before 2018. For {total.dato_corto} indicators the latest published figure is from before {total.anio_fin_max}, so it does not cover the whole period: the card flags this with “data up to”.

**Compared with the European Union.** For {total.ue_valorables} of the assessed indicators there is a comparable European figure for the same years. Spain improved more (or worsened less) than the EU average in **{total.ue_mejor}**, less in **{total.ue_peor}** and similarly in {total.ue_similar}.

**Was it already happening?** Over the period of the same length before 2018, {total.previa_mejoraba} of these indicators were already improving, {total.previa_empeoraba} were worsening and {total.previa_estable} were stable. Of the {total.mejoran} that improved, **{total.mejoran_y_mejoraban} were already improving**; of the {total.empeoran} that worsened, **{total.empeoran_y_empeoraban} were already worsening**. The trend reversed for {total.mejoran_y_empeoraban} that were worsening and now improved and for {total.empeoran_y_mejoraban} that were improving and now worsened. This is only a figure to show the momentum of each series: it attributes nothing to anyone.

**The pandemic.** Of the {pandemia[0]?.con_dato} assessed indicators with data for 2019 and 2020, {pandemia[0]?.peor_2020} worsened in 2020 by more than they usually move in a year and {pandemia[0]?.mejor_2020} improved; for {pandemia[0]?.recuperado_2021} of those that worsened, the 2021 figure was already within one usual variation of the 2019 figure. The 2019, 2020 and 2021 values of each indicator are in the final table.

<div class="not-prose grid gap-4 md:grid-cols-3 my-4">
    <div class="rounded-xl border border-emerald-200 dark:border-emerald-900 bg-emerald-50/60 dark:bg-emerald-950/30 p-4">
        <p class="text-sm font-bold text-emerald-800 dark:text-emerald-300 mb-2">Improved ({total.mejoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each filas.filter((d) => d.evolucion === 'Mejora').sort((a, b) => (b.intensidad ?? 0) - (a.intensidad ?? 0)) as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_partida, d)} ({periodo(d.periodo_partida)}) → {cifra(d.valor_ultimo, d)} ({periodo(d.periodo_ultimo)})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-rose-200 dark:border-rose-900 bg-rose-50/60 dark:bg-rose-950/30 p-4">
        <p class="text-sm font-bold text-rose-800 dark:text-rose-300 mb-2">Worsened ({total.empeoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each filas.filter((d) => d.evolucion === 'Empeora').sort((a, b) => (b.intensidad ?? 0) - (a.intensidad ?? 0)) as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_partida, d)} ({periodo(d.periodo_partida)}) → {cifra(d.valor_ultimo, d)} ({periodo(d.periodo_ultimo)})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-[var(--sf-border)] bg-[var(--sf-bg-subtle)] p-4">
        <p class="text-sm font-bold text-gray-700 dark:text-gray-300 mb-2">Stable ({total.estables})</p>
        <ul class="space-y-1.5 text-sm">
            {#each filas.filter((d) => d.evolucion === 'Estable') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_partida, d)} ({periodo(d.periodo_partida)}) → {cifra(d.valor_ultimo, d)} ({periodo(d.periodo_ultimo)})</span></li>
            {/each}
        </ul>
    </div>
</div>

Each list is sorted from the largest to the smallest change relative to the indicator's usual variation.

## 1. Population

{parrafoTema(1, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 1) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 2. Economy and jobs

{parrafoTema(2, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 2) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

The unemployment rate, youth unemployment and temporary employment are quarterly (Labour Force Survey) and Social Security affiliation is monthly: the starting point is the first quarter or May 2018 and the latest figure is the latest quarter or month published. As these series are not seasonally adjusted, the CSV download of the final table also gives the change compared with the same quarter or month of the latest year. GDP per head is that of the latest four quarters published (compared with the four ending in the first quarter of 2018).

## 3. Prices, wages and income

{parrafoTema(3, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 3) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 4. Housing

{parrafoTema(4, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 4) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 5. Public finances

{parrafoTema(5, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 5) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 6. Health

{parrafoTema(6, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 6) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 7. Education

{parrafoTema(7, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 7) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

PISA is held every three years: the starting point is the 2015 round and the latest figure, the 2022 round.

## 8. Crime and justice

{parrafoTema(8, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 8) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

Cybercrime has been counted separately since 2019, so it has no starting point in this review.

## 9. Energy, climate and the environment

{parrafoTema(9, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 9) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 10. Mobility and connectivity

{parrafoTema(10, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 10) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 11. Institutions and transparency

{parrafoTema(11, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 11) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

Turnout compares the 2016 and 2023 general elections: the election of {fecha(total.dia_fin, total.mes_fin, total.anio_fin)} has no official results published in the source yet (the Ministry of the Interior's results files, which usually take several weeks), so it is not yet in the series. Decree-laws and the extension of the Budget are analysed government by government in [Decree-laws](/en/transparencia/decretos-ley) and [Budgets](/en/transparencia/presupuestos).

## 12. Social protection and equality

{parrafoTema(12, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 12) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## Spain and the European Union over the same period

For {total.con_ue} indicators there is a comparable European series (Eurostat and, for perceived corruption, Transparency International). The table compares Spain's change with that of the EU-27 average over the same years, using the European source's figure, which may differ slightly from the national figure on the cards. “Similar” means that the difference between the two changes is smaller than Spain's figure usually moves from one year to the next. Rank 1 is the best figure in the EU according to the indicator's direction; for indicators that are not assessed, the highest value.

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicator</th>
            <th class="py-2 px-2">Years</th>
            <th class="py-2 px-2 text-right">Change in Spain</th>
            <th class="py-2 px-2 text-right">Change in the EU</th>
            <th class="py-2 px-2">Result</th>
            <th class="py-2 pl-2 text-right">Rank in the EU</th>
        </tr>
    </thead>
    <tbody>
        {#each filas.filter((d) => d.comparacion_ue) as d}
            <tr class="border-b border-[var(--sf-border)]">
                <td class="py-2 pr-3"><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a><br/><span class="text-xs text-gray-500 dark:text-gray-400">{SENTIDO[d.sentido]}</span></td>
                <td class="py-2 px-2 whitespace-nowrap">{d.anio_ue_partida}-{d.anio_ue_fin}</td>
                <td class="py-2 px-2 text-right font-semibold">{ueCambio(d.cambio_es_ue, d)}</td>
                <td class="py-2 px-2 text-right">{ueCambio(d.cambio_ue, d)}</td>
                <td class="py-2 px-2 {colorEvolucion(d.comparacion_ue)}">{UE[d.comparacion_ue] ?? d.comparacion_ue}</td>
                <td class="py-2 pl-2 text-right whitespace-nowrap">{puesto(d.puesto_ue_partida, d.n_paises_ue_partida)} → {puesto(d.puesto_ue_fin, d.n_paises_ue_fin)}</td>
            </tr>
        {/each}
    </tbody>
</table>
</div>

## All indicators

The table brings together all the columns of the review: direction, starting point, latest figure, change and result; the change over a period of equal length before 2018; the EU's change over the same years and the values for 2019, 2020 and 2021. It can be downloaded in full as a CSV.

<DownloadCsvButton data={fichas} filename="gobierno_sanchez_en_cifras" label="Download CSV" />

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicator</th>
            <th class="py-2 px-2">Direction</th>
            <th class="py-2 px-2 text-right">Start</th>
            <th class="py-2 px-2 text-right">Latest figure</th>
            <th class="py-2 px-2 text-right">Change</th>
            <th class="py-2 px-2">Result</th>
            <th class="py-2 px-2 text-right">Before 2018</th>
            <th class="py-2 px-2 text-right">EU</th>
            <th class="py-2 pl-2 text-right">2019 · 2020 · 2021</th>
        </tr>
    </thead>
    <tbody>
        {#each filas as d}
            <tr class="border-b border-[var(--sf-border)] align-top">
                <td class="py-2 pr-3"><span class="text-xs text-gray-500 dark:text-gray-400">{textoDe[d.indicador_id]?.tema ?? d.tema}</span><br/><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a><br/><span class="text-xs text-gray-500 dark:text-gray-400">{unidad(d, textoDe)}</span></td>
                <td class="py-2 px-2 whitespace-nowrap text-xs">{SENTIDO[d.sentido]}</td>
                <td class="py-2 px-2 text-right whitespace-nowrap">{cifra(d.valor_partida, d)}<br/><span class="text-xs text-gray-500 dark:text-gray-400">{periodo(d.periodo_partida)}</span></td>
                <td class="py-2 px-2 text-right whitespace-nowrap font-semibold">{cifra(d.valor_ultimo, d)}<br/><span class="text-xs font-normal text-gray-500 dark:text-gray-400">{periodo(d.periodo_ultimo)}</span></td>
                <td class="py-2 px-2 text-right whitespace-nowrap">{cambioTexto(d)}</td>
                <td class="py-2 px-2 {colorEvolucion(d.evolucion)}">{EVOLUCION[d.evolucion] ?? d.evolucion}</td>
                <td class="py-2 px-2 text-right whitespace-nowrap">{previaTexto(d)}<br/><span class="text-xs {colorEvolucion(d.evolucion_previa)}">{d.anio_previo_inicio ? `${d.anio_previo_inicio}-${d.anio_previo_fin} · ` : ''}{PREVIA[d.evolucion_previa] ?? d.evolucion_previa}</span></td>
                <td class="py-2 px-2 text-right whitespace-nowrap">{d.comparacion_ue ? `${ueCambio(d.cambio_es_ue, d)} / ${ueCambio(d.cambio_ue, d)}` : '-'}<br/><span class="text-xs {colorEvolucion(d.comparacion_ue)}">{d.comparacion_ue ? UE[d.comparacion_ue] : T.sinUe}</span></td>
                <td class="py-2 pl-2 text-right whitespace-nowrap">{cifra(d.valor_2019, d)} · {cifra(d.valor_2020, d)} · {cifra(d.valor_2021, d)}</td>
            </tr>
        {/each}
    </tbody>
</table>
</div>

In the EU column, the first number is Spain's change and the second the EU-27's, both from the European source. “Before 2018” is the change in the same indicator over a period of the same length ending in {total.anio_partida}.

---

**Method, sources and notes**

- **SpainFacts' own analysis** based on tables that SpainFacts already publishes with official data: INE, Eurostat, Bank of Spain, IGAE, Social Security, IMSERSO, General Council of the Judiciary, the ministries of Labour, Housing, Health, Education, the Interior, Ecological Transition and Digital Transformation, Red Eléctrica, AEMET, DGT, BOE, NATO, Council of Europe, European Environment Agency and Transparency International. Each card links to the page with the full series and, through its source label, to the official source's profile.
- **Period:** from {fecha(total.dia_inicio, total.mes_inicio, total.anio_inicio)} to {fecha(total.dia_fin, total.mes_fin, total.anio_fin)}. **Starting point:** the last complete period before taking office ({total.anio_partida} for annual series; May 2018 for monthly ones; the first quarter of 2018 for quarterly ones; the latest figure from the previous three years for series that are not annual, such as PISA or elections). **Latest figure:** the most recent published before the end of the period, including 2026: the latest month, quarter or half-year for rates, prices and stocks; the last twelve months for flows that add up over the year (compared with the twelve months ending before June 2018, or the year {total.anio_partida}); January to the latest month for seasonal monthly shares (compared with the same months of {total.anio_partida}); for what is only published by year, the latest complete year. The small charts show complete years only.
- **Adjustments:** per person (INE resident population), as a percentage or as a rate; euro amounts in constant {total.anio_base} euros using the CPI.
- **Improved, worsened, stable:** according to each indicator's direction and whether the change exceeds the median of its year-to-year changes. The counts are just counts: indicators are not added up or weighted into a score.
- **Prior trend:** the change in the indicator over a period of the same length ending in {total.anio_partida} (or the closest the series allows, of at least three years). It is given as context, not to attribute the change.
- **EU:** change in Spain and in the EU-27 between the last year with data up to {total.anio_partida} and the latest available, using the European source; when the source does not give the EU aggregate, the simple average of the member states with data (at least 20).
- **Same treatment for any government:** the dates of the period are in a single place (the `sanchez_mandato` file in the repository); by changing them, the same calculation works for another prime minister.
- The full method, with the formulas, the indicators left out and the limitations, is in the [SpainFacts repository](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/gobierno-sanchez.md) (in Spanish). For the last ten years of each indicator, see [Spain in figures](/en/analisis/espana-en-cifras).
