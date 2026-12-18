---
title: SpainFacts · Spain in figures
description: "Explore official data on Spain. Find your municipality, compare areas and track prices, wages and population."
hide_toc: true
hide_breadcrumbs: true
i18n_origen: c6ad2ed5f309
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import Portada from '../../../../../src/lib/components/Portada.svelte';
    import EstadoDatos from '../../../../../src/lib/components/EstadoDatos.svelte';
    import MapaEspana from '../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber, formatCompact } from '../../../../../src/lib/utils.js';
    import KpiCard from '../../../../../src/lib/components/KpiCard.svelte';
    import Chat from '../../../../../src/lib/components/Chat.svelte';
</script>

```sql lista_municipios
SELECT m.cod_mun, CASE WHEN m.cod_mun = '15030' THEN 'A Coruña' ELSE m.municipio END AS municipio, p.nombre AS provincia, m.poblacion
FROM mother.poblacion_municipios m
JOIN mother.territorios p ON p.nivel = 'provincia' AND p.cod = m.cod_prov
WHERE m.anio = (SELECT max(anio) FROM mother.poblacion_municipios)
```

```sql poblacion
SELECT CAST(anio AS INTEGER) AS anio, poblacion AS valor
FROM mother.poblacion_territorios
WHERE nivel = 'pais' AND sexo = 'Total' AND anio >= 2000
ORDER BY anio
```

```sql metricas
SELECT metrica_id, periodo, valor
FROM mother.metricas
WHERE metrica_id IN ('tasa_paro', 'ipc_variacion_anual', 'deuda_publica_pib')
ORDER BY periodo
```

```sql ultimas_metricas
SELECT
    metrica_id,
    arg_max(valor, periodo) AS valor,
    arg_max(periodo, periodo) AS periodo,
    CASE WHEN metrica_id = 'ipc_variacion_anual' THEN strftime(max(periodo), '%m/%Y')
         ELSE CAST(CAST(year(max(periodo)) AS INTEGER) AS VARCHAR) || '-T' || CAST(CAST(quarter(max(periodo)) AS INTEGER) AS VARCHAR) END AS periodo_txt
FROM ${metricas}
GROUP BY metrica_id
```

```sql renovables_mes
SELECT
    date_trunc('month', fecha) AS mes,
    sum(renovable_mwh) / sum(generacion_total_mwh) AS valor
FROM mother.electricidad_diaria
WHERE fecha < date_trunc('month', (SELECT max(fecha) FROM mother.electricidad_diaria))
GROUP BY 1
ORDER BY 1
```

```sql renovables_30
WITH fin AS (SELECT max(fecha) AS hasta FROM mother.electricidad_diaria),
ventanas AS (
    SELECT 'actual' AS ventana, hasta FROM fin
    UNION ALL SELECT 'anterior', hasta - INTERVAL 1 YEAR FROM fin
), resumen AS (
    SELECT v.ventana, v.hasta, min(e.fecha) AS desde, count(DISTINCT e.fecha) AS dias,
        sum(e.renovable_mwh) / nullif(sum(e.generacion_total_mwh), 0) AS cuota
    FROM ventanas v LEFT JOIN mother.electricidad_diaria e
      ON e.fecha > v.hasta - INTERVAL 30 DAY AND e.fecha <= v.hasta
    GROUP BY 1, 2
)
SELECT a.cuota, a.hasta, a.dias,
    strftime(a.desde, '%d/%m/%Y') || ' – ' || strftime(a.hasta, '%d/%m/%Y') AS intervalo,
    CASE WHEN a.dias = 30 AND b.dias = 30 THEN 100 * (a.cuota - b.cuota) END AS cambio
FROM resumen a LEFT JOIN resumen b ON b.ventana = 'anterior'
WHERE a.ventana = 'actual'
```

```sql embalses
SELECT fecha, pct_llenado AS valor
FROM mother.embalses_semanal
WHERE nivel = 'pais' AND fecha >= (SELECT max(fecha) FROM mother.embalses_semanal WHERE nivel = 'pais') - INTERVAL 3 YEAR
ORDER BY fecha
```

```sql embalses_hoy
SELECT pct_llenado, dif_vs_media_10_anios, strftime(fecha, '%d/%m/%Y') AS fecha_txt
FROM mother.embalses_estado_actual
WHERE nivel = 'pais'
```

```sql enchufables
SELECT
    mes, strftime(mes, '%m/%Y') AS mes_txt,
    sum(matriculaciones) FILTER (WHERE energia IN ('bev', 'phev')) / sum(matriculaciones) AS valor
FROM mother.movilidad_matriculaciones_mensual
WHERE grupo = 'turismo' AND nuevo_usado = 'N' AND mes >= (SELECT max(mes) FROM mother.movilidad_matriculaciones_mensual) - INTERVAL 36 MONTH
GROUP BY mes
ORDER BY mes
```

```sql vida
SELECT anio, anios AS valor
FROM mother.salud_esperanza_vida
WHERE nivel = 'pais' AND sexo = 'Ambos sexos' AND anio >= 2000
ORDER BY anio
```

```sql precio
SELECT fecha, periodo, precio_90m2_real, euros_m2_real AS valor, interanual_real, anio_base
FROM mother.vivienda_precio_tasado
WHERE nivel = 'pais' AND euros_m2_real IS NOT NULL
ORDER BY fecha
```

<Portada bloque="inicio" datos={lista_municipios} />

## Spain in figures

<div class="sf-cifras not-prose">
    <KpiCard
        title="Population"
        value={poblacion.slice(-1)[0]?.valor}
        formattedValue={formatCompact(poblacion.slice(-1)[0]?.valor, 2)}
        unit="people"
        period="1 January {poblacion.slice(-1)[0]?.anio}"
        change={poblacion.slice(-2)[1]?.valor && poblacion.slice(-2)[0]?.valor ? (100 * (poblacion.slice(-2)[1].valor / poblacion.slice(-2)[0].valor - 1)).toFixed(1) : null}
        changeUnit="%"
        changePeriod="in one year"
        direction="neutral"
        source="INE · Municipal Register"
        href="/en/demografia"
        sparklineData={poblacion}
    />
    <KpiCard
        title="Unemployment rate"
        value={ultimas_metricas.find(d => d.metrica_id === 'tasa_paro')?.valor}
        formattedValue="{formatNumber(ultimas_metricas.find(d => d.metrica_id === 'tasa_paro')?.valor, 1)} %"
        period={ultimas_metricas.find(d => d.metrica_id === 'tasa_paro')?.periodo_txt}
        change={metricas.filter(d => d.metrica_id === 'tasa_paro').slice(-5).length === 5 ? (metricas.filter(d => d.metrica_id === 'tasa_paro').slice(-1)[0].valor - metricas.filter(d => d.metrica_id === 'tasa_paro').slice(-5)[0].valor).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="in one year"
        direction="positive-down"
        source="INE (EPA)"
        href="/en/economia/paro"
        sparklineData={metricas.filter(d => d.metrica_id === 'tasa_paro')}
    />
    <KpiCard
        title="Inflation"
        value={ultimas_metricas.find(d => d.metrica_id === 'ipc_variacion_anual')?.valor}
        formattedValue="{formatNumber(ultimas_metricas.find(d => d.metrica_id === 'ipc_variacion_anual')?.valor, 1)} %"
        period="Annual CPI · {ultimas_metricas.find(d => d.metrica_id === 'ipc_variacion_anual')?.periodo_txt}"
        change={metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-2).length === 2 ? (metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-1)[0].valor - metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-2)[0].valor).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="vs prev. mo."
        direction="positive-down"
        source="INE"
        href="/en/economia/ipc"
        sparklineData={metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-60)}
    />
    <KpiCard
        title="Housing"
        value={precio.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(precio.slice(-1)[0]?.valor, 0)} €/m²"
        period="{precio.slice(-1)[0]?.periodo} · € {precio.slice(-1)[0]?.anio_base}"
        change={precio.slice(-1)[0]?.interanual_real?.toFixed(1)}
        changePeriod="year on year"
        direction="neutral"
        source="MIVAU"
        contexto={precio.slice(-1)[0]?.precio_90m2_real ? "90 m² ≈ " + formatNumber(precio.slice(-1)[0].precio_90m2_real, 0) + " €" : ""}
        href="/en/vivienda"
        sparklineData={precio}
    />
</div>

<details class="sf-desplegable">
    <summary>All indicators</summary>
    <div class="sf-cifras not-prose">
    <KpiCard
        title="Public debt"
        value={ultimas_metricas.find(d => d.metrica_id === 'deuda_publica_pib')?.valor}
        formattedValue="{formatNumber(ultimas_metricas.find(d => d.metrica_id === 'deuda_publica_pib')?.valor, 1)} % of GDP"
        period={ultimas_metricas.find(d => d.metrica_id === 'deuda_publica_pib')?.periodo_txt}
        change={metricas.filter(d => d.metrica_id === 'deuda_publica_pib').slice(-5).length === 5 ? (metricas.filter(d => d.metrica_id === 'deuda_publica_pib').slice(-1)[0].valor - metricas.filter(d => d.metrica_id === 'deuda_publica_pib').slice(-5)[0].valor).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="in one year"
        direction="positive-down"
        source="Eurostat / BdE"
        href="/en/cuentas-publicas"
        sparklineData={metricas.filter(d => d.metrica_id === 'deuda_publica_pib')}
    />
    <KpiCard
        title="Renewable electricity"
        value={renovables_30[0]?.cuota}
        formattedValue="{formatNumber(renovables_30[0]?.cuota / 0.01, 0)} %"
        period="{renovables_30[0]?.intervalo}"
        change={renovables_30[0]?.cambio?.toFixed(1)}
        changeUnit=" p.p."
        changePeriod="year-on-year"
        direction="positive-up"
        source="REE"
        href="/en/energia-clima/mix-electrico"
        sparklineData={renovables_mes.slice(-36)}
    />
    <KpiCard
        title="Reservoir water reserves"
        value={embalses_hoy[0]?.pct_llenado}
        formattedValue="{formatNumber(embalses_hoy[0]?.pct_llenado, 1)} %"
        period="{embalses_hoy[0]?.fecha_txt}"
        change={embalses_hoy[0]?.dif_vs_media_10_anios?.toFixed(1)}
        changeUnit=" p.p."
        changePeriod="vs 10-yr avg."
        direction="positive-up"
        source="MITECO"
        href="/en/energia-clima/embalses"
        sparklineData={embalses}
    />
    <KpiCard
        title="New plug-in cars"
        value={enchufables.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(enchufables.slice(-1)[0]?.valor / 0.01, 1)} %"
        period={enchufables.slice(-1)[0]?.mes_txt}
        change={enchufables.slice(-13).length === 13 ? (100 * (enchufables.slice(-1)[0].valor - enchufables.slice(-13)[0].valor)).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="in one year"
        direction="positive-up"
        source="DGT"
        href="/en/movilidad/coche-electrico"
        sparklineData={enchufables}
    />
    <KpiCard
        title="Life expectancy"
        value={vida.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(vida.slice(-1)[0]?.valor, 1)} years"
        period="at birth · {vida.slice(-1)[0]?.anio}"
        change={vida.slice(-2).length === 2 ? (vida.slice(-1)[0].valor - vida.slice(-2)[0].valor).toFixed(1) : null}
        changeUnit=" yrs"
        changePeriod="in one year"
        direction="positive-up"
        source="INE / Eurostat"
        href="/en/sociedad/salud"
        sparklineData={vida}
    />
    </div>
    <p class="my-3 text-sm text-gray-600 dark:text-gray-400">
    The population figure here uses the INE Municipal Register as of 1 January. The <a href="/en/demografia">Demography</a> section also shows the Continuous Population Statistics, a different series, so the figures may differ slightly.
</p>
</details>

## Spain in maps

```sql mapa_ccaa
WITH ccaa AS (
    SELECT cod, nombre, ruta FROM mother.territorios WHERE nivel = 'ccaa'
),
crimen AS (
    SELECT cod, tasa_1000 AS valor FROM mother.crimen_balance
    WHERE nivel = 'ccaa' AND categoria = 'Total infracciones penales' AND anio = (SELECT max(anio) FROM mother.crimen_balance)
),
vida AS (
    SELECT cod, anios AS valor FROM mother.salud_esperanza_vida
    WHERE nivel = 'ccaa' AND sexo = 'Ambos sexos' AND anio = (SELECT max(anio) FROM mother.salud_esperanza_vida WHERE nivel = 'ccaa')
),
empleo AS (
    SELECT cod, por_1000_hab AS valor FROM mother.empleo_territorio
    WHERE nivel = 'ccaa' AND administracion = 'Total' AND fecha = (SELECT max(fecha) FROM mother.empleo_territorio)
),
deuda AS (
    SELECT cod_ccaa AS cod, deuda_pct_pib AS valor FROM mother.ccaa_deuda WHERE fecha = (SELECT max(fecha) FROM mother.ccaa_deuda)
),
enchufables AS (
    SELECT cod_ccaa AS cod,
        100.0 * sum(matriculaciones) FILTER (WHERE energia IN ('bev', 'phev')) / sum(matriculaciones) AS valor
    FROM mother.movilidad_matriculaciones_provincia
    WHERE nuevo_usado = 'N' AND mes > (SELECT max(mes) FROM mother.movilidad_matriculaciones_provincia) - INTERVAL 12 MONTH
    GROUP BY cod_ccaa
),
crecimiento AS (
    SELECT a.cod, 100.0 * (a.poblacion / b.poblacion - 1) AS valor
    FROM mother.poblacion_territorios a
    JOIN mother.poblacion_territorios b ON b.nivel = a.nivel AND b.cod = a.cod AND b.sexo = a.sexo AND b.anio = a.anio - 10
    WHERE a.nivel = 'ccaa' AND a.sexo = 'Total' AND a.anio = (SELECT max(anio) FROM mother.poblacion_territorios)
)
SELECT c.cod, c.nombre, '/en' || c.ruta AS ruta, x.valor
FROM ccaa c
LEFT JOIN (
    SELECT 'crimen' AS indicador, * FROM crimen
    UNION ALL SELECT 'vida', * FROM vida
    UNION ALL SELECT 'empleo', * FROM empleo
    UNION ALL SELECT 'deuda', * FROM deuda
    UNION ALL SELECT 'enchufables', * FROM enchufables
    UNION ALL SELECT 'crecimiento', * FROM crecimiento
) x ON x.cod = c.cod AND x.indicador = '${inputs.indicador_mapa}'
```

<ButtonGroup name=indicador_mapa>
    <ButtonGroupItem valueLabel="Population growth" value="crecimiento" default />
    <ButtonGroupItem valueLabel="Life expectancy" value="vida" />
    <ButtonGroupItem valueLabel="Crime" value="crimen" />
    <ButtonGroupItem valueLabel="Public employees" value="empleo" />
    <ButtonGroupItem valueLabel="Plug-in cars" value="enchufables" />
    <ButtonGroupItem valueLabel="Debt" value="deuda" />
</ButtonGroup>

<div class="sf-mapas">
    <div>
    <MapaEspana
    data={mapa_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="valor"
    valueFmt="num1"
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={365}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional"
    tooltip={[
        {id: 'nombre', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'valor', title: 'Value', fmt: 'num1'}
    ]}
/>

<p class="text-xs text-gray-500">
{#if inputs.indicador_mapa === 'crecimiento'}Population growth over the last 10 years (%), INE municipal register.{/if}
{#if inputs.indicador_mapa === 'vida'}Life expectancy at birth (years), INE.{/if}
{#if inputs.indicador_mapa === 'crimen'}Recorded criminal offences per 1,000 inhabitants in the last year, Ministry of the Interior. Tourist regions score higher because visitors are not counted in the denominator.{/if}
{#if inputs.indicador_mapa === 'empleo'}Employees of the three tiers of government working in the region per 1,000 inhabitants, Central Personnel Register.{/if}
{#if inputs.indicador_mapa === 'enchufables'}Share of battery electric and plug-in hybrid cars among new passenger cars over the last 12 months, DGT.{/if}
{#if inputs.indicador_mapa === 'deuda'}Debt of the autonomous community as a % of its GDP, Banco de España. Ceuta and Melilla have no regional debt of their own.{/if}
Click on a region to open its profile.
</p>
    </div>
    <Portada bloque="mapas" datos={mapa_ccaa} poblacion={poblacion} vida={vida} indicador={inputs.indicador_mapa} />
</div>

## My finances

<Portada bloque="bolsillo" datos={poblacion} />

## Stories in the data

<div class="sf-historias not-prose">
    <a href="/en/varios/diputados-caseros"><small>Parliament & Housing</small><strong class="font-editorial">How many MPs are landlords?</strong><span>Cross-referencing the 350 asset declarations in Congress with income tax statistics: who declares rental income or multiple properties by party.</span></a>
    <a href="/en/analisis/brecha-vivienda-salarios"><small>Housing & Wages</small><strong class="font-editorial">The gap between housing and wages</strong></a>
    <a href="/en/movilidad/flotas-e-impuestos"><small>Mobility & Taxation</small><strong class="font-editorial">Who buys new cars and where do they pay tax?</strong></a>
</div>

[__All stories →__](/en/analisis)

## Explore by topic

<Portada bloque="temas" />

## Latest available data

<Portada bloque="cambios" />

<LastRefreshed prefix="Site last published" />

<EstadoDatos compacto />

## Ask SpainFacts

<Chat perezoso />

<Portada bloque="fuentes" />
