---
title: "Spain in figures: the state of the country in 50 data points"
description: "SpainFacts annual report: 50 indicators on population, the economy, prices and wages, housing, public finances, health, education, crime, energy, mobility and institutions, per person and in constant euros, with their change over 1, 5 and 10 years and Spain's position in the EU."
i18n_origen: b0ba5041b61e
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Page text in English (the SQL and the markup are the same as in Spanish)
    const ruta = (p) => '/en' + p;
    const EVOLUCION = {
        'Mejora': 'Improved',
        'Empeora': 'Worsened',
        'Estable': 'No clear change',
        'Sin valoración': 'Not assessed',
        'Sin serie de diez años': 'No ten-year series'
    };
    const PUNTOS = 'pp';
    const SENTIDO = { positivo: '↑ Higher is better', negativo: '↓ Lower is better', neutro: '○ Not assessed' };

    $: filas = Array.from(fichas ?? []);
    $: porId = Object.fromEntries(filas.map((d) => [d.indicador_id, d]));
    $: textoDe = Object.fromEntries(Array.from(textos ?? []).filter((t) => t.idioma === 'en').map((t) => [t.indicador_id, t]));

    const nombre = (d, tx) => tx[d?.indicador_id]?.nombre ?? d?.nombre ?? '';
    const unidad = (d, tx) => (tx[d?.indicador_id]?.unidad ?? d?.unidad ?? '').replace('constant euros', `${d?.anio_base} euros`);
    const sufijo = (d) => (d?.unidad?.startsWith('%') ? ' %' : d?.unidad?.startsWith('euros constantes') ? ' €' : '');
    const cifra = (v, d) => (v === null || v === undefined ? '-' : formatNumber(v, d?.decimales ?? 1) + sufijo(d));
    const cambioValor = (d, k) => (d?.variacion === 'relativa' ? d?.[`var_${k}_pct`] : d?.[`dif_${k}`]);
    const cambioUnidad = (d) => (d?.variacion === 'relativa' ? '%' : d?.unidad?.startsWith('%') ? PUNTOS : '');
    const cambioTexto = (d, k) => {
        const v = cambioValor(d, k);
        if (v === null || v === undefined) return '-';
        const dec = d?.variacion === 'relativa' ? 1 : (d?.decimales ?? 1);
        const u = cambioUnidad(d);
        return `${v > 0 ? '+' : ''}${formatNumber(v, dec)}${u ? ' ' + u : ''}`;
    };
    const direccion = (d) => (d?.sentido === 'positivo' ? 'positive-up' : d?.sentido === 'negativo' ? 'positive-down' : 'neutral');
    const periodo = (d, tx) => `${unidad(d, tx)} · ${d?.anio}`;
    const etiquetaCambio = (d) =>
        d?.valor_10 !== null && d?.valor_10 !== undefined
            ? `over 10 years (since ${d.anio_10}) · over one year: ${cambioTexto(d, 1)}`
            : `over one year`;
    const motivo = (d, tx) => tx[d?.indicador_id]?.motivo_sentido ?? '';
    // Direction and ten-year result, below the change on each card
    const etiquetaTarjeta = (d) => `${SENTIDO[d?.sentido] ?? ''} · ${EVOLUCION[d?.evolucion_10] ?? d?.evolucion_10 ?? ''}`;
    const serieDe = (id, s) => Array.from(s ?? []).filter((x) => x.indicador_id === id).map((x) => ({ ...x, y: x.valor }));
    const puesto = (d) => (d?.puesto_ue ? `${d.puesto_ue} of ${d.n_paises_ue}` : '-');
    const unidadUE = (d) => (d?.indicador_id === 'eco_pib_hab' ? 'index, EU-27 = 100 (PPS)' : unidad(d, textoDe));

    const x = (id, p) => cifra(p[id]?.valor, p[id]);
    const x10 = (id, p) => cifra(p[id]?.valor_10, p[id]);
    const a = (id, p) => p[id]?.anio ?? '';
    const a10 = (id, p) => p[id]?.anio_10 ?? '';
    const var10 = (id, p) => `${formatNumber(Math.abs(p[id]?.var_10_pct ?? 0), 1)} % ${(p[id]?.dif_10 ?? 0) >= 0 ? 'higher' : 'lower'}`;
    const ue = (id, p) =>
        p[id]?.puesto_ue
            ? `ranked ${p[id].puesto_ue} of ${p[id].n_paises_ue} in the EU (1 = the ${p[id].sentido === 'negativo' ? 'lowest' : 'highest'} value)`
            : 'no EU comparison';
</script>

```sql fichas
SELECT
    indicador_id, tema, orden_tema, orden, nombre, unidad, decimales, sentido, variacion,
    CAST(anio AS INTEGER) AS anio, valor, CAST(anio_base AS INTEGER) AS anio_base,
    valor_1, CAST(anio_5 AS INTEGER) AS anio_5, valor_5, CAST(anio_10 AS INTEGER) AS anio_10, valor_10,
    dif_1, dif_5, dif_10, var_1_pct, var_5_pct, var_10_pct,
    CAST(anio_inicio AS INTEGER) AS anio_inicio, maximo, CAST(anio_maximo AS INTEGER) AS anio_maximo,
    minimo, CAST(anio_minimo AS INTEGER) AS anio_minimo, evolucion_10,
    CAST(anio_ue AS INTEGER) AS anio_ue, valor_espana_ue, puesto_ue, n_paises_ue, valor_ue27,
    valor_alemania, valor_francia, valor_italia, valor_portugal, unidad_europa,
    fuente, url_fuente, pagina
FROM mother.cifras_ultimo
ORDER BY orden
```

```sql serie
SELECT indicador_id, CAST(anio AS INTEGER) AS anio, valor
FROM mother.cifras_indicadores
ORDER BY orden, anio
```

```sql textos
SELECT indicador_id, idioma, tema, nombre, unidad, motivo_sentido
FROM mother.cifras_textos
```

```sql resumen
SELECT
    count(*) AS indicadores,
    count(DISTINCT tema) AS temas,
    count(DISTINCT fuente) AS fuentes,
    CAST(min(anio) AS INTEGER) AS anio_min,
    CAST(max(anio) AS INTEGER) AS anio_max,
    CAST(min(anio_inicio) AS INTEGER) AS anio_inicio,
    count(*) FILTER (WHERE evolucion_10 = 'Mejora') AS mejoran,
    count(*) FILTER (WHERE evolucion_10 = 'Empeora') AS empeoran,
    count(*) FILTER (WHERE evolucion_10 = 'Estable') AS estables,
    count(*) FILTER (WHERE evolucion_10 = 'Sin valoración') AS neutros,
    count(*) FILTER (WHERE evolucion_10 = 'Sin serie de diez años') AS sin_serie,
    count(*) FILTER (WHERE evolucion_10 IN ('Mejora', 'Empeora', 'Estable')) AS valorables,
    count(*) FILTER (WHERE puesto_ue IS NOT NULL) AS con_ue,
    count(*) FILTER (WHERE puesto_ue IS NOT NULL AND puesto_ue <= n_paises_ue / 3.0 AND sentido <> 'neutro') AS ue_tercio_mejor,
    count(*) FILTER (WHERE puesto_ue IS NOT NULL AND puesto_ue > 2 * n_paises_ue / 3.0 AND sentido <> 'neutro') AS ue_tercio_peor,
    count(*) FILTER (WHERE puesto_ue IS NOT NULL AND sentido <> 'neutro') AS ue_valorables,
    CAST(max(anio_base) AS INTEGER) AS anio_base
FROM mother.cifras_ultimo
```

```sql evolucion
SELECT
    indicador_id, tema, orden_tema, nombre, unidad, decimales, variacion, evolucion_10,
    CAST(anio AS INTEGER) AS anio, CAST(anio_10 AS INTEGER) AS anio_10, valor, valor_10, dif_10, var_10_pct,
    abs(dif_10) / nullif(cambio_tipico, 0) AS intensidad,
    pagina
FROM mother.cifras_ultimo
WHERE evolucion_10 IN ('Mejora', 'Empeora', 'Estable')
ORDER BY evolucion_10, abs(dif_10) / nullif(cambio_tipico, 0) DESC
```

```sql europa
SELECT
    indicador_id, orden, nombre, unidad_europa, sentido, CAST(anio_ue AS INTEGER) AS anio_ue,
    valor_espana_ue, valor_ue27, valor_alemania, valor_francia, valor_italia, valor_portugal,
    puesto_ue, n_paises_ue, decimales, pagina
FROM mother.cifras_ultimo
WHERE puesto_ue IS NOT NULL
ORDER BY orden
```

<div class="not-prose mb-4 flex flex-wrap items-center gap-2 text-xs font-semibold text-gray-500 dark:text-gray-400">
    <a href="/en/analisis" class="text-blue-600 dark:text-blue-400 hover:underline no-underline">← Data Analysis</a>
    <span>·</span>
    <span class="rounded-full bg-sky-100 dark:bg-sky-950/60 px-2.5 py-0.5 text-sky-800 dark:text-sky-300">Annual report</span>
    <span>·</span>
    <a href="/en/varios/indicadores" class="hover:underline text-gray-600 dark:text-gray-400 no-underline">See all tracked series →</a>
</div>

# 🇪🇸 Spain in figures: the state of the country in 50 data points

This report sums up the state of Spain with **{resumen[0]?.indicadores} indicators** across {resumen[0]?.temas} topics, taken from the official tables that SpainFacts already publishes. The latest data run from {resumen[0]?.anio_min} to {resumen[0]?.anio_max}, depending on when each source publishes, and every figure is compared with the previous year, five years earlier and ten years earlier. Figures are given **per person, as a percentage or as a rate**, and amounts in **{resumen[0]?.anio_base} euros, adjusted for inflation**. This is SpainFacts' own analysis: the method is at the end of the page.

## How to read this page

Each indicator carries one of these three **direction** labels:

- **↑ Higher is better**: for example, the employment rate, life expectancy or renewable electricity.
- **↓ Lower is better**: for example, unemployment, public debt or emissions.
- **○ Not assessed**: a rise or a fall is not in itself better or worse, or it depends on who you are (inflation, house prices, public spending, the tax burden...).

**Who decides the direction?** SpainFacts does not decide it according to its own preferences: it is taken from the **declared objective of public policy** (the Constitution, a law, a national or European strategy with a specific target) or from the **consensus of the body that publishes the data** (Eurostat, the OECD, the WHO...). When there is no clear objective, or the same change is good for some and bad for others, the indicator is **not assessed**. The table below gives the reason for each one.

**What do “improved”, “worsened” and “stable” mean?** The latest figure is compared with the one from ten years earlier. If the change is smaller than what that indicator **usually moves from one year to the next** (the median of its annual changes over the whole series), it is considered **stable** (no clear change). If it is larger, it is **improved** or **worsened** depending on its direction. The label only describes which way the figure has moved: **it does not say why it changed, nor who deserves the credit or the blame**, which may lie with the international situation, the pandemic, the European Union, the autonomous communities or decisions taken years earlier.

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

<Grid cols=4>
    <KpiCard
        title="Improved over ten years"
        value={resumen[0]?.mejoran}
        formattedValue="{resumen[0]?.mejoran} of {resumen[0]?.valorables}"
        period="indicators with an assessment and a ten-year series"
        direction="positive-up"
    />
    <KpiCard
        title="Worsened over ten years"
        value={resumen[0]?.empeoran}
        formattedValue="{resumen[0]?.empeoran} of {resumen[0]?.valorables}"
        period="indicators with an assessment and a ten-year series"
        direction="positive-down"
    />
    <KpiCard
        title="No clear change"
        value={resumen[0]?.estables}
        formattedValue="{resumen[0]?.estables} of {resumen[0]?.valorables}"
        period="change smaller than the usual year-to-year variation"
    />
    <KpiCard
        title="Spain in the best third of the EU"
        value={resumen[0]?.ue_tercio_mejor}
        formattedValue="{resumen[0]?.ue_tercio_mejor} of {resumen[0]?.ue_valorables}"
        period="indicators with an EU comparison · {resumen[0]?.ue_tercio_peor} in the worst third"
        direction="positive-up"
    />
</Grid>

Each card shows the latest figure, its unit and its year; the coloured badge is the change over ten years (green if it improved, red if it worsened, blue if the indicator is not assessed), followed by the change over one year; below it are the indicator's direction and its ten-year result. Changes in percentages are given in percentage points (pp) and changes in euro or per-person figures in % change. The mini chart shows the full series and the link leads to the page with the details.

## 1. Population

In {a('pob_mayores_65', porId)}, {x('pob_mayores_65', porId)} of Spain's residents were aged 65 or over ({x10('pob_mayores_65', porId)} in {a10('pob_mayores_65', porId)}) and {x('pob_nacidos_extranjero', porId)} had been born in another country ({x10('pob_nacidos_extranjero', porId)} in {a10('pob_nacidos_extranjero', porId)}). The fertility rate was {x('pob_fecundidad', porId)} children per woman in {a('pob_fecundidad', porId)}, compared with {x10('pob_fecundidad', porId)} in {a10('pob_fecundidad', porId)}: {ue('pob_fecundidad', porId)}.

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 1) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 2. Economy and jobs

GDP per person, adjusted for inflation, was {x('eco_pib_hab', porId)} in {a('eco_pib_hab', porId)}, {var10('eco_pib_hab', porId)} than in {a10('eco_pib_hab', porId)}; productivity per hour worked stands at {x('eco_productividad_hora', porId)} of the EU average ({x10('eco_productividad_hora', porId)} in {a10('eco_productividad_hora', porId)}). The unemployment rate was {x('emp_tasa_paro', porId)} in {a('emp_tasa_paro', porId)} ({x10('emp_tasa_paro', porId)} in {a10('emp_tasa_paro', porId)}), {ue('emp_tasa_paro', porId)}, and {x('emp_paro_juvenil', porId)} among under-25s.

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 2) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 3. Prices, wages and income

The average gross wage was {x('pre_salario_real', porId)} a year in {a('pre_salario_real', porId)}, in {porId['pre_salario_real']?.anio_base} euros: {var10('pre_salario_real', porId)} than in {a10('pre_salario_real', porId)} once inflation is taken into account. Average income per person was {x('pre_renta_persona', porId)} ({var10('pre_renta_persona', porId)} than in {a10('pre_renta_persona', porId)}) and {x('pre_arope', porId)} of the population was at risk of poverty or social exclusion ({x10('pre_arope', porId)} in {a10('pre_arope', porId)}).

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 3) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 4. Housing

Buying a 90 m² flat cost {x('viv_anios_salario', porId)} years of the average gross wage in {a('viv_anios_salario', porId)}, compared with {x10('viv_anios_salario', porId)} in {a10('viv_anios_salario', porId)}, and the median rent took {x('viv_alquiler_salario', porId)} of the wage ({x10('viv_alquiler_salario', porId)} in {a10('viv_alquiler_salario', porId)}). Builders completed {x('viv_terminadas', porId)} homes per 1,000 inhabitants ({x10('viv_terminadas', porId)} in {a10('viv_terminadas', porId)}).

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 4) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 5. Public finances

Public debt stood at {x('cp_deuda_pib', porId)} of GDP in {a('cp_deuda_pib', porId)} ({x10('cp_deuda_pib', porId)} in {a10('cp_deuda_pib', porId)}), {ue('cp_deuda_pib', porId)}; per person it came to {x('cp_deuda_hab', porId)}, {var10('cp_deuda_hab', porId)} than in {a10('cp_deuda_hab', porId)} in constant euros. General government ended the year with a balance of {x('cp_saldo_pib', porId)} of GDP and spent {x('cp_gasto_hab', porId)} per person.

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 5) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 6. Health

Life expectancy at birth was {x('sal_esperanza_vida', porId)} years in {a('sal_esperanza_vida', porId)} ({x10('sal_esperanza_vida', porId)} in {a10('sal_esperanza_vida', porId)}), {ue('sal_esperanza_vida', porId)}. Public health spending was {x('sal_gasto_publico_hab', porId)} per person, {var10('sal_gasto_publico_hab', porId)} than in {a10('sal_gasto_publico_hab', porId)}, and the average wait for surgery was {x('sal_espera_quirurgica', porId)} days at the end of {a('sal_espera_quirurgica', porId)} ({x10('sal_espera_quirurgica', porId)} in {a10('sal_espera_quirurgica', porId)}).

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 6) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 7. Education

In {a('edu_abandono', porId)}, {x('edu_abandono', porId)} of young people aged 18 to 24 had left education without going beyond lower secondary school ({x10('edu_abandono', porId)} in {a10('edu_abandono', porId)}), {ue('edu_abandono', porId)}. Among people aged 25 to 34, {x('edu_superiores_25_34', porId)} have a tertiary qualification ({x10('edu_superiores_25_34', porId)} in {a10('edu_superiores_25_34', porId)}), and in PISA {a('edu_pisa_matematicas', porId)} {x('edu_pisa_matematicas', porId)} of 15-year-old students did not reach the basic level in maths ({x10('edu_pisa_matematicas', porId)} in {a10('edu_pisa_matematicas', porId)}).

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 7) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 8. Crime and justice

The police recorded {x('seg_infracciones', porId)} criminal offences per 1,000 inhabitants in {a('seg_infracciones', porId)} ({x10('seg_infracciones', porId)} in {a10('seg_infracciones', porId)}); cybercrime, counted separately since {porId['seg_ciberdelitos']?.anio_inicio}, accounted for {x('seg_ciberdelitos', porId)} per 1,000. There were {x('seg_homicidios', porId)} completed homicides and murders per 100,000 inhabitants ({x10('seg_homicidios', porId)} in {a10('seg_homicidios', porId)}), {ue('seg_homicidios', porId)}.

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 8) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 9. Energy and climate

Each inhabitant emitted {x('ene_gei_hab', porId)} tonnes of greenhouse gases in {a('ene_gei_hab', porId)} ({x10('ene_gei_hab', porId)} in {a10('ene_gei_hab', porId)}), {ue('ene_gei_hab', porId)}. Renewables produced {x('ene_renovable_electricidad', porId)} of electricity ({x10('ene_renovable_electricidad', porId)} in {a10('ene_renovable_electricidad', porId)}) and {x('ene_renovable_final', porId)} of all the energy consumed. The year's mean temperature was {x('ene_anomalia_temperatura', porId)} degrees above the 1991-2020 normal.

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 9) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 10. Mobility

In {a('mov_enchufables', porId)}, {x('mov_enchufables', porId)} of new cars registered were battery electric or plug-in hybrids ({x10('mov_enchufables', porId)} in {a10('mov_enchufables', porId)}). Each inhabitant made {x('mov_transporte_publico', porId)} public transport journeys ({x10('mov_transporte_publico', porId)} in {a10('mov_transporte_publico', porId)}), and {x('mov_muertes_trafico', porId)} people per 100,000 inhabitants died on the roads, {ue('mov_muertes_trafico', porId)}.

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 10) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 11. Institutions and transparency

In {a('ins_decretos_ley', porId)}, {x('ins_decretos_ley', porId)} of the rules with the force of law were passed as decree-laws ({x10('ins_decretos_ley', porId)} in {a10('ins_decretos_ley', porId)}) and the State Budget was under extension for {x('ins_prorroga', porId)} days of the year. Spain scored {x('ins_cpi', porId)} points in the Corruption Perceptions Index ({x10('ins_cpi', porId)} in {a10('ins_cpi', porId)}), {ue('ins_cpi', porId)}, and turnout at the last general election was {x('ins_participacion', porId)} of registered voters.

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 11) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 12. What has improved and what has worsened in ten years

Of the {resumen[0]?.valorables} indicators that can be assessed and have a series of at least ten years, **{resumen[0]?.mejoran} have improved**, **{resumen[0]?.empeoran} have worsened** and {resumen[0]?.estables} have moved less than they usually change from one year to the next. Another {resumen[0]?.neutros} indicators are not assessed (a rise or a fall is not in itself better or worse) and for {resumen[0]?.sin_serie} the series does not yet cover ten years. The classification is automatic: it compares the latest figure with the one from ten years earlier and takes into account whether a rise is good or bad for each indicator. Each list is sorted from the largest to the smallest change relative to the indicator's usual variation.

<div class="not-prose grid gap-4 md:grid-cols-3 my-4">
    <div class="rounded-xl border border-emerald-200 dark:border-emerald-900 bg-emerald-50/60 dark:bg-emerald-950/30 p-4">
        <p class="text-sm font-bold text-emerald-800 dark:text-emerald-300 mb-2">Improved ({resumen[0]?.mejoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Mejora') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-rose-200 dark:border-rose-900 bg-rose-50/60 dark:bg-rose-950/30 p-4">
        <p class="text-sm font-bold text-rose-800 dark:text-rose-300 mb-2">Worsened ({resumen[0]?.empeoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Empeora') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-[var(--sf-border)] bg-[var(--sf-bg-subtle)] p-4">
        <p class="text-sm font-bold text-gray-700 dark:text-gray-300 mb-2">No clear change ({resumen[0]?.estables})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Estable') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
</div>

## 13. Spain compared with the European Union

For {resumen[0]?.con_ue} of the indicators there is a comparable figure for the 27 EU countries (Eurostat and, for corruption, Transparency International). Spain is in the best third of the EU in {resumen[0]?.ue_tercio_mejor} of the {resumen[0]?.ue_valorables} assessed indicators and in the worst third in {resumen[0]?.ue_tercio_peor}. Rank 1 is the best figure (the lowest for unemployment, debt or emissions; the highest for employment or life expectancy); for neutral indicators, rank 1 is simply the highest value. Spain's figure in this table is the one from the European source and may differ slightly from the national figure on the cards.

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicator</th>
            <th class="py-2 px-2">Year</th>
            <th class="py-2 px-2 text-right">Spain</th>
            <th class="py-2 px-2 text-right">EU-27</th>
            <th class="py-2 px-2 text-right">Germany</th>
            <th class="py-2 px-2 text-right">France</th>
            <th class="py-2 px-2 text-right">Italy</th>
            <th class="py-2 px-2 text-right">Portugal</th>
            <th class="py-2 pl-2 text-right">Rank in the EU</th>
        </tr>
    </thead>
    <tbody>
        {#each Array.from(europa ?? []) as d}
            <tr class="border-b border-[var(--sf-border)]">
                <td class="py-2 pr-3"><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a><br/><span class="text-xs text-gray-500 dark:text-gray-400">{unidadUE(d)} · {SENTIDO[d.sentido]}</span></td>
                <td class="py-2 px-2">{d.anio_ue}</td>
                <td class="py-2 px-2 text-right font-semibold">{formatNumber(d.valor_espana_ue, d.decimales)}</td>
                <td class="py-2 px-2 text-right">{formatNumber(d.valor_ue27, d.decimales)}</td>
                <td class="py-2 px-2 text-right">{formatNumber(d.valor_alemania, d.decimales)}</td>
                <td class="py-2 px-2 text-right">{formatNumber(d.valor_francia, d.decimales)}</td>
                <td class="py-2 px-2 text-right">{formatNumber(d.valor_italia, d.decimales)}</td>
                <td class="py-2 px-2 text-right">{formatNumber(d.valor_portugal, d.decimales)}</td>
                <td class="py-2 pl-2 text-right">{puesto(d)}</td>
            </tr>
        {/each}
    </tbody>
</table>
</div>

## 14. Everything at a glance

The {resumen[0]?.indicadores} indicators with their latest figure and the change compared with one, five and ten years earlier (in points for percentages; in % change for euro and per-person figures).

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicator</th>
            <th class="py-2 px-2">Direction</th>
            <th class="py-2 px-2 text-right">Latest figure</th>
            <th class="py-2 px-2">Year</th>
            <th class="py-2 px-2 text-right">1 year</th>
            <th class="py-2 px-2 text-right">5 years</th>
            <th class="py-2 px-2 text-right">10 years</th>
            <th class="py-2 px-2">Trend</th>
            <th class="py-2 pl-2 text-right">EU</th>
        </tr>
    </thead>
    <tbody>
        {#each filas as d}
            <tr class="border-b border-[var(--sf-border)]">
                <td class="py-2 pr-3"><span class="text-xs text-gray-500 dark:text-gray-400">{textoDe[d.indicador_id]?.tema ?? d.tema}</span><br/><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a><br/><span class="text-xs text-gray-500 dark:text-gray-400">{unidad(d, textoDe)}</span></td>
                <td class="py-2 px-2 whitespace-nowrap text-xs">{SENTIDO[d.sentido]}</td>
                <td class="py-2 px-2 text-right font-semibold">{cifra(d.valor, d)}</td>
                <td class="py-2 px-2">{d.anio}</td>
                <td class="py-2 px-2 text-right">{cambioTexto(d, 1)}</td>
                <td class="py-2 px-2 text-right">{cambioTexto(d, 5)}</td>
                <td class="py-2 px-2 text-right">{cambioTexto(d, 10)}</td>
                <td class="py-2 px-2 {d.evolucion_10 === 'Mejora' ? 'text-emerald-700 dark:text-emerald-400' : d.evolucion_10 === 'Empeora' ? 'text-rose-700 dark:text-rose-400' : 'text-gray-500 dark:text-gray-400'}">{EVOLUCION[d.evolucion_10] ?? d.evolucion_10}</td>
                <td class="py-2 pl-2 text-right">{puesto(d)}</td>
            </tr>
        {/each}
    </tbody>
</table>
</div>

---

**Method, sources and notes**

- **SpainFacts' own analysis** based on tables that SpainFacts already publishes with official data: INE, Eurostat, Bank of Spain, IGAE, Social Security, Ministry of Housing and Urban Agenda, Ministry of Health, Ministry of the Interior, Red Eléctrica, AEMET, DGT, BOE, Council of Europe and Transparency International. Each card links to the SpainFacts page with the full series and, through its source label, to the official source's profile.
- **Selection:** {resumen[0]?.indicadores} indicators across {resumen[0]?.temas} topics, chosen because they are the reference measures in each area and have an official series, without looking at whether they improve or worsen. The list can be extended: the catalogue is a file maintained by hand.
- **Adjustments:** figures are per person (INE resident population), percentages or rates, and euro amounts are in constant {resumen[0]?.anio_base} euros using the CPI (GDP per person uses its own deflator). Only complete years are used: the current year is left out.
- **Changes:** “1 year” is the difference from the previous year; “5 years” and “10 years”, from the latest figure available at that distance (with up to two years of leeway for series that are not annual, such as PISA or general elections).
- **Improved and worsened:** each indicator has a direction (higher is better, lower is better or not assessed), taken from the declared objective of a public policy or from the consensus of the body that publishes the data; the reason for each one is in “How to read this page”. A change counts as an improvement or a deterioration only if it is larger than the indicator's typical change from one figure to the next (the median of those changes over the whole series); otherwise it is classified as “no clear change”.
- **EU comparison:** rank among EU countries with data in the latest year for which at least 20 of them have data (Eurostat; Transparency International for corruption).
- The full method, with the formula for each step, exclusions and limitations, is in the [SpainFacts repository](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/cifras.md) (in Spanish). For details on each topic, see [Indicators](/en/varios/indicadores) and [Spain in Europe](/en/varios/espana-en-europa).
