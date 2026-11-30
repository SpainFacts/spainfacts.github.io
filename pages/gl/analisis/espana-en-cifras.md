---
title: "España en cifras: o estado do país en 50 datos"
description: "Informe anual de SpainFacts: 50 indicadores de poboación, economía, prezos e salarios, vivenda, contas públicas, saúde, educación, seguridade, enerxía, mobilidade e institucións, por habitante e en euros constantes, coa súa evolución a 1, 5 e 10 anos e a posición de España na UE."
i18n_origen: b0ba5041b61e
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Textos da páxina en galego (o SQL e o marcado son os mesmos ca en castelán)
    const ruta = (p) => '/gl' + p;
    const EVOLUCION = {
        'Mejora': 'Mellora',
        'Empeora': 'Empeora',
        'Estable': 'Sen cambio claro',
        'Sin valoración': 'Sen valoración',
        'Sin serie de diez años': 'Sen serie de dez anos'
    };
    const PUNTOS = 'p.p.';
    const SENTIDO = { positivo: '↑ Subir é mellor', negativo: '↓ Baixar é mellor', neutro: '○ Sen valoración' };

    $: filas = Array.from(fichas ?? []);
    $: porId = Object.fromEntries(filas.map((d) => [d.indicador_id, d]));
    $: textoDe = Object.fromEntries(Array.from(textos ?? []).filter((t) => t.idioma === 'gl').map((t) => [t.indicador_id, t]));

    const nombre = (d, tx) => tx[d?.indicador_id]?.nombre ?? d?.nombre ?? '';
    const unidad = (d, tx) => (tx[d?.indicador_id]?.unidad ?? d?.unidad ?? '').replace('euros constantes', `euros de ${d?.anio_base}`);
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
            ? `en 10 anos (desde ${d.anio_10}) · nun ano: ${cambioTexto(d, 1)}`
            : `nun ano`;
    const motivo = (d, tx) => tx[d?.indicador_id]?.motivo_sentido ?? '';
    // Sentido e resultado en dez anos, debaixo do cambio de cada tarxeta
    const etiquetaTarjeta = (d) => `${SENTIDO[d?.sentido] ?? ''} · ${EVOLUCION[d?.evolucion_10] ?? d?.evolucion_10 ?? ''}`;
    const serieDe = (id, s) => Array.from(s ?? []).filter((x) => x.indicador_id === id).map((x) => ({ ...x, y: x.valor }));
    const puesto = (d) => (d?.puesto_ue ? `${d.puesto_ue} de ${d.n_paises_ue}` : '-');
    const unidadUE = (d) => (d?.indicador_id === 'eco_pib_hab' ? 'índice, UE-27 = 100 (paridade de poder adquisitivo)' : unidad(d, textoDe));

    const x = (id, p) => cifra(p[id]?.valor, p[id]);
    const x10 = (id, p) => cifra(p[id]?.valor_10, p[id]);
    const a = (id, p) => p[id]?.anio ?? '';
    const a10 = (id, p) => p[id]?.anio_10 ?? '';
    const var10 = (id, p) => `${formatNumber(Math.abs(p[id]?.var_10_pct ?? 0), 1)} % ${(p[id]?.dif_10 ?? 0) >= 0 ? 'máis' : 'menos'}`;
    const ue = (id, p) =>
        p[id]?.puesto_ue
            ? `posto ${p[id].puesto_ue} de ${p[id].n_paises_ue} na UE (1 = o valor máis ${p[id].sentido === 'negativo' ? 'baixo' : 'alto'})`
            : 'sen comparación europea';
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
    <a href="/gl/analisis" class="text-blue-600 dark:text-blue-400 hover:underline no-underline">← Análise en datos</a>
    <span>·</span>
    <span class="rounded-full bg-sky-100 dark:bg-sky-950/60 px-2.5 py-0.5 text-sky-800 dark:text-sky-300">Informe anual</span>
    <span>·</span>
    <a href="/gl/varios/indicadores" class="hover:underline text-gray-600 dark:text-gray-400 no-underline">Ver todas as series de seguimento →</a>
</div>

# 🇪🇸 España en cifras: o estado do país en 50 datos

Este informe resume como está España con **{resumen[0]?.indicadores} indicadores** de {resumen[0]?.temas} temas, sacados das táboas oficiais que SpainFacts xa publica. Os últimos datos son de {resumen[0]?.anio_min} a {resumen[0]?.anio_max}, segundo cando publica cada fonte, e todos se comparan co ano anterior, con hai cinco anos e con hai dez. As cifras van **por habitante, en porcentaxe ou en taxa**, e os importes en **euros de {resumen[0]?.anio_base}, descontada a inflación**. É unha elaboración propia: o método está ao final da páxina.

## Como ler esta páxina

Cada indicador leva unha destas tres etiquetas de **sentido**:

- **↑ Subir é mellor**: por exemplo, a taxa de emprego, a esperanza de vida ou a electricidade renovable.
- **↓ Baixar é mellor**: por exemplo, o paro, a débeda pública ou as emisións.
- **○ Sen valoración**: que suba ou baixe non é en si mellor nin peor, ou depende de para quen (a inflación, o prezo da vivenda, o gasto público, a presión fiscal...).

**Quen decide o sentido?** Non o decide SpainFacts segundo as súas preferencias: tómase do **obxectivo declarado das políticas públicas** (a Constitución, unha lei, unha estratexia nacional ou europea cunha meta concreta) ou do **consenso do organismo que publica o dato** (Eurostat, a OCDE, a OMS...). Cando non hai un obxectivo claro, ou o mesmo cambio é bo para uns e malo para outros, o indicador queda **sen valoración**. A táboa de embaixo dá o motivo de cada un.

**Que quere dicir «mellora», «empeora» ou «estable»?** Compárase o último dato co de hai dez anos. Se o cambio é menor do que ese indicador **adoita moverse dun ano a outro** (a mediana dos seus cambios anuais en toda a serie), considérase **estable** (sen cambio claro). Se é maior, é **mellora** ou **empeora** segundo o seu sentido. A etiqueta só describe cara a onde se moveu o dato: **non di por que cambiou nin de quen é o mérito ou a culpa**, que pode ser da conxuntura internacional, da pandemia, da Unión Europea, das comunidades autónomas ou de decisións tomadas anos antes.

<details class="my-4">
<summary class="cursor-pointer font-semibold">Todos os indicadores, agrupados polo seu sentido, co motivo de cada un</summary>
<div class="not-prose overflow-x-auto my-3">
<table class="w-full text-sm">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 pl-2">Por que ten este sentido</th>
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
        title="Melloraron en dez anos"
        value={resumen[0]?.mejoran}
        formattedValue="{resumen[0]?.mejoran} de {resumen[0]?.valorables}"
        period="indicadores con valoración e serie de dez anos"
        direction="positive-up"
    />
    <KpiCard
        title="Empeoraron en dez anos"
        value={resumen[0]?.empeoran}
        formattedValue="{resumen[0]?.empeoran} de {resumen[0]?.valorables}"
        period="indicadores con valoración e serie de dez anos"
        direction="positive-down"
    />
    <KpiCard
        title="Sen cambio claro"
        value={resumen[0]?.estables}
        formattedValue="{resumen[0]?.estables} de {resumen[0]?.valorables}"
        period="cambio menor ca a variación habitual dun ano"
    />
    <KpiCard
        title="España no terzo mellor da UE"
        value={resumen[0]?.ue_tercio_mejor}
        formattedValue="{resumen[0]?.ue_tercio_mejor} de {resumen[0]?.ue_valorables}"
        period="indicadores con comparación europea · {resumen[0]?.ue_tercio_peor} no terzo peor"
        direction="positive-up"
    />
</Grid>

Cada tarxeta dá o último dato, a súa unidade e o seu ano; a etiqueta de cor é o cambio en dez anos (verde se mellora, vermello se empeora, azul se o indicador non se valora) e ao lado vai o cambio nun ano; debaixo, o sentido do indicador e o seu resultado en dez anos. Os cambios das porcentaxes van en puntos (p.p.) e os das cifras en euros ou por habitante, en % de variación. A minigráfica é a serie completa e a ligazón leva á páxina co detalle.

## 1. Poboación

En {a('pob_mayores_65', porId)}, o {x('pob_mayores_65', porId)} dos residentes en España tiña 65 anos ou máis ({x10('pob_mayores_65', porId)} en {a10('pob_mayores_65', porId)}) e o {x('pob_nacidos_extranjero', porId)} nacera noutro país ({x10('pob_nacidos_extranjero', porId)} en {a10('pob_nacidos_extranjero', porId)}). A fecundidade foi de {x('pob_fecundidad', porId)} fillos por muller en {a('pob_fecundidad', porId)}, fronte a {x10('pob_fecundidad', porId)} en {a10('pob_fecundidad', porId)}: {ue('pob_fecundidad', porId)}.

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

## 2. Economía e emprego

O PIB por habitante, descontada a inflación, foi de {x('eco_pib_hab', porId)} en {a('eco_pib_hab', porId)}, un {var10('eco_pib_hab', porId)} ca en {a10('eco_pib_hab', porId)}; a produtividade por hora traballada está no {x('eco_productividad_hora', porId)} da media europea ({x10('eco_productividad_hora', porId)} en {a10('eco_productividad_hora', porId)}). A taxa de paro foi do {x('emp_tasa_paro', porId)} en {a('emp_tasa_paro', porId)} ({x10('emp_tasa_paro', porId)} en {a10('emp_tasa_paro', porId)}), {ue('emp_tasa_paro', porId)}, e a dos menores de 25 anos, do {x('emp_paro_juvenil', porId)}.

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

## 3. Prezos, salarios e renda

O salario bruto medio foi de {x('pre_salario_real', porId)} ao ano en {a('pre_salario_real', porId)}, en euros de {porId['pre_salario_real']?.anio_base}: un {var10('pre_salario_real', porId)} ca en {a10('pre_salario_real', porId)} unha vez descontada a inflación. A renda media por persoa foi de {x('pre_renta_persona', porId)} ({var10('pre_renta_persona', porId)} ca en {a10('pre_renta_persona', porId)}) e o {x('pre_arope', porId)} da poboación estaba en risco de pobreza ou exclusión social ({x10('pre_arope', porId)} en {a10('pre_arope', porId)}).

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

## 4. Vivenda

Comprar un piso de 90 m² custaba {x('viv_anios_salario', porId)} anos de salario bruto medio en {a('viv_anios_salario', porId)}, fronte a {x10('viv_anios_salario', porId)} en {a10('viv_anios_salario', porId)}, e o alugueiro mediano levaba o {x('viv_alquiler_salario', porId)} do salario ({x10('viv_alquiler_salario', porId)} en {a10('viv_alquiler_salario', porId)}). Rematáronse {x('viv_terminadas', porId)} vivendas por cada 1.000 habitantes ({x10('viv_terminadas', porId)} en {a10('viv_terminadas', porId)}).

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

## 5. Contas públicas

A débeda pública foi do {x('cp_deuda_pib', porId)} do PIB en {a('cp_deuda_pib', porId)} ({x10('cp_deuda_pib', porId)} en {a10('cp_deuda_pib', porId)}), {ue('cp_deuda_pib', porId)}; por habitante, {x('cp_deuda_hab', porId)}, un {var10('cp_deuda_hab', porId)} ca en {a10('cp_deuda_hab', porId)} en euros constantes. As administracións pecharon o ano cun saldo do {x('cp_saldo_pib', porId)} do PIB e gastaron {x('cp_gasto_hab', porId)} por habitante.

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

## 6. Saúde

A esperanza de vida ao nacer foi de {x('sal_esperanza_vida', porId)} anos en {a('sal_esperanza_vida', porId)} ({x10('sal_esperanza_vida', porId)} en {a10('sal_esperanza_vida', porId)}), {ue('sal_esperanza_vida', porId)}. O gasto sanitario público foi de {x('sal_gasto_publico_hab', porId)} por habitante, un {var10('sal_gasto_publico_hab', porId)} ca en {a10('sal_gasto_publico_hab', porId)}, e a espera media para operarse, de {x('sal_espera_quirurgica', porId)} días a final de {a('sal_espera_quirurgica', porId)} ({x10('sal_espera_quirurgica', porId)} en {a10('sal_espera_quirurgica', porId)}).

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

## 7. Educación

O {x('edu_abandono', porId)} dos mozos de 18 a 24 anos deixara de estudar sen pasar da ESO en {a('edu_abandono', porId)} ({x10('edu_abandono', porId)} en {a10('edu_abandono', porId)}), {ue('edu_abandono', porId)}. O {x('edu_superiores_25_34', porId)} dos de 25 a 34 anos ten estudos superiores ({x10('edu_superiores_25_34', porId)} en {a10('edu_superiores_25_34', porId)}), e en PISA {a('edu_pisa_matematicas', porId)} o {x('edu_pisa_matematicas', porId)} dos alumnos de 15 anos non chegou ao nivel básico de matemáticas ({x10('edu_pisa_matematicas', porId)} en {a10('edu_pisa_matematicas', porId)}).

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

## 8. Seguridade

As forzas de seguridade coñeceron {x('seg_infracciones', porId)} infraccións penais por cada 1.000 habitantes en {a('seg_infracciones', porId)} ({x10('seg_infracciones', porId)} en {a10('seg_infracciones', porId)}); os ciberdelitos, que se contan á parte desde {porId['seg_ciberdelitos']?.anio_inicio}, foron {x('seg_ciberdelitos', porId)} por cada 1.000. Houbo {x('seg_homicidios', porId)} homicidios e asasinatos consumados por cada 100.000 habitantes ({x10('seg_homicidios', porId)} en {a10('seg_homicidios', porId)}), {ue('seg_homicidios', porId)}.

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

## 9. Enerxía e clima

Cada habitante emitiu {x('ene_gei_hab', porId)} toneladas de gases de efecto invernadoiro en {a('ene_gei_hab', porId)} ({x10('ene_gei_hab', porId)} en {a10('ene_gei_hab', porId)}), {ue('ene_gei_hab', porId)}. As renovables deron o {x('ene_renovable_electricidad', porId)} da electricidade ({x10('ene_renovable_electricidad', porId)} en {a10('ene_renovable_electricidad', porId)}) e o {x('ene_renovable_final', porId)} de toda a enerxía consumida. A temperatura media do ano quedou {x('ene_anomalia_temperatura', porId)} graos por riba da normal de 1991-2020.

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

## 10. Mobilidade

O {x('mov_enchufables', porId)} dos coches novos matriculados en {a('mov_enchufables', porId)} foron eléctricos ou híbridos enchufables ({x10('mov_enchufables', porId)} en {a10('mov_enchufables', porId)}). Cada habitante fixo {x('mov_transporte_publico', porId)} viaxes en transporte público ({x10('mov_transporte_publico', porId)} en {a10('mov_transporte_publico', porId)}), e nas estradas morreron {x('mov_muertes_trafico', porId)} persoas por cada 100.000 habitantes, {ue('mov_muertes_trafico', porId)}.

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

## 11. Institucións e transparencia

En {a('ins_decretos_ley', porId)}, o {x('ins_decretos_ley', porId)} das normas con rango de lei aprobáronse por decreto lei ({x10('ins_decretos_ley', porId)} en {a10('ins_decretos_ley', porId)}) e os Orzamentos do Estado estiveron prorrogados {x('ins_prorroga', porId)} días do ano. España obtivo {x('ins_cpi', porId)} puntos no Índice de Percepción da Corrupción ({x10('ins_cpi', porId)} en {a10('ins_cpi', porId)}), {ue('ins_cpi', porId)}, e nas últimas eleccións xerais votou o {x('ins_participacion', porId)} do censo.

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

## 12. Que mellorou e que empeorou en dez anos

Dos {resumen[0]?.valorables} indicadores que se poden valorar e teñen unha serie de polo menos dez anos, **{resumen[0]?.mejoran} melloraron**, **{resumen[0]?.empeoran} empeoraron** e {resumen[0]?.estables} móvense menos do que adoitan cambiar dun ano a outro. Outros {resumen[0]?.neutros} indicadores non se valoran (que suban ou baixen non é en si mellor nin peor) e en {resumen[0]?.sin_serie} a serie aínda non chega a dez anos. A clasificación é automática: compara o último dato co de hai dez anos e ten en conta se subir é bo ou malo en cada indicador. Cada lista vai ordenada de maior a menor cambio respecto á variación habitual do indicador.

<div class="not-prose grid gap-4 md:grid-cols-3 my-4">
    <div class="rounded-xl border border-emerald-200 dark:border-emerald-900 bg-emerald-50/60 dark:bg-emerald-950/30 p-4">
        <p class="text-sm font-bold text-emerald-800 dark:text-emerald-300 mb-2">Melloraron ({resumen[0]?.mejoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Mejora') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-rose-200 dark:border-rose-900 bg-rose-50/60 dark:bg-rose-950/30 p-4">
        <p class="text-sm font-bold text-rose-800 dark:text-rose-300 mb-2">Empeoraron ({resumen[0]?.empeoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Empeora') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-[var(--sf-border)] bg-[var(--sf-bg-subtle)] p-4">
        <p class="text-sm font-bold text-gray-700 dark:text-gray-300 mb-2">Sen cambio claro ({resumen[0]?.estables})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Estable') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
</div>

## 13. España fronte á Unión Europea

En {resumen[0]?.con_ue} dos indicadores hai un dato comparable dos 27 países da UE (Eurostat e, en corrupción, Transparency International). España está no terzo mellor da UE en {resumen[0]?.ue_tercio_mejor} dos {resumen[0]?.ue_valorables} que se valoran e no terzo peor en {resumen[0]?.ue_tercio_peor}. O posto 1 é o mellor dato (o máis baixo en paro, débeda ou emisións; o máis alto en emprego ou esperanza de vida); nos indicadores neutros, o posto 1 é só o valor máis alto. A cifra de España nesta táboa é a da fonte europea e pode diferir algo da nacional das tarxetas.

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Ano</th>
            <th class="py-2 px-2 text-right">España</th>
            <th class="py-2 px-2 text-right">UE-27</th>
            <th class="py-2 px-2 text-right">Alemaña</th>
            <th class="py-2 px-2 text-right">Francia</th>
            <th class="py-2 px-2 text-right">Italia</th>
            <th class="py-2 px-2 text-right">Portugal</th>
            <th class="py-2 pl-2 text-right">Posto na UE</th>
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

## 14. Todo dunha ollada

Os {resumen[0]?.indicadores} indicadores co seu último dato e o cambio fronte a hai un, cinco e dez anos (en puntos se son porcentaxes; en % de variación se son euros ou cifras por habitante).

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Sentido</th>
            <th class="py-2 px-2 text-right">Último dato</th>
            <th class="py-2 px-2">Ano</th>
            <th class="py-2 px-2 text-right">1 ano</th>
            <th class="py-2 px-2 text-right">5 anos</th>
            <th class="py-2 px-2 text-right">10 anos</th>
            <th class="py-2 px-2">Evolución</th>
            <th class="py-2 pl-2 text-right">UE</th>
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

**Método, fontes e notas**

- **Elaboración propia** a partir de táboas que SpainFacts xa publica con datos oficiais: INE, Eurostat, Banco de España, IGAE, Seguridade Social, Ministerio de Vivenda e Axenda Urbana, Ministerio de Sanidade, Ministerio do Interior, Red Eléctrica, AEMET, DGT, BOE, Consello de Europa e Transparency International. Cada tarxeta liga á páxina de SpainFacts coa serie completa e, desde a súa etiqueta de fonte, á ficha da fonte oficial.
- **Selección:** {resumen[0]?.indicadores} indicadores repartidos entre {resumen[0]?.temas} temas, elixidos por seren as medidas de referencia de cada área e ter serie oficial, sen mirar se melloran ou empeoran. Pódese ampliar: o catálogo é un ficheiro que se mantén a man.
- **Axustes:** as cifras van por habitante (poboación residente do INE), en porcentaxe ou en taxa, e os euros, en euros constantes de {resumen[0]?.anio_base} co IPC (o PIB por habitante, co seu propio deflactor). Só se usan anos completos: o ano en curso non entra.
- **Cambios:** «1 ano» é a diferenza co ano anterior; «5 anos» e «10 anos», co último dato dispoñible nese prazo (con ata dous anos de marxe en series que non son anuais, como PISA ou as eleccións).
- **Mellora e empeora:** cada indicador ten un sentido (subir é mellor, baixar é mellor ou sen valoración), tomado do obxectivo declarado dunha política pública ou do consenso do organismo que publica o dato; o motivo de cada un está en «Como ler esta páxina». Un cambio conta como mellora ou empeoramento só se é maior ca a variación típica do indicador dun dato ao seguinte (mediana desas variacións en toda a serie); se non, clasifícase como «sen cambio claro».
- **Comparación europea:** posto entre os países da UE con dato no último ano en que hai polo menos 20 (Eurostat; Transparency International en corrupción).
- O método completo, coa fórmula de cada paso, as exclusións e as limitacións, está no [repositorio de SpainFacts](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/cifras.md) (en castelán). Para o detalle de cada tema, consulta [Indicadores](/gl/varios/indicadores) e [España en Europa](/gl/varios/espana-en-europa).
