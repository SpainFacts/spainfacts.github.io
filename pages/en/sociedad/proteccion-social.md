---
title: "Social protection: benefits and allowances"
description: "Minimum Living Income, regional minimum incomes, unemployment benefits and non-contributory pensions in Spain, by region and province; social spending by function compared with the EU and how much poverty transfers reduce."
i18n_origen: 8e0b7a9a5b8b
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql gasto_es
SELECT anio, gasto_pib_pct, gasto_pps_hab, gasto_eur_hab_real, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.proteccion_gasto_funcion
WHERE cod_pais = 'ES' AND funcion = 'TOTAL' AND gasto_pib_pct IS NOT NULL
ORDER BY anio
```

```sql gasto_hitos
WITH es AS (SELECT * FROM mother.proteccion_gasto_funcion WHERE cod_pais = 'ES' AND funcion = 'TOTAL'),
ue AS (SELECT * FROM mother.proteccion_gasto_funcion WHERE cod_pais = 'EU27_2020' AND funcion = 'TOTAL'),
anio_comun AS (SELECT max(es.anio) AS anio FROM es JOIN ue USING (anio) WHERE es.gasto_pps_hab IS NOT NULL AND ue.gasto_pps_hab IS NOT NULL)
SELECT
    CAST(a.anio AS INTEGER) AS anio,
    es.gasto_pib_pct AS es_pib, ue.gasto_pib_pct AS ue_pib,
    es.gasto_pps_hab AS es_pps, ue.gasto_pps_hab AS ue_pps,
    100 * es.gasto_pps_hab / ue.gasto_pps_hab AS es_sobre_ue_pct,
    es.gasto_eur_hab_real AS es_eur_real, CAST(es.anio_base AS INTEGER) AS anio_base
FROM anio_comun a
JOIN es ON es.anio = a.anio
JOIN ue ON ue.anio = a.anio
```

```sql imv_es
SELECT fecha, anio, mes, hogares, beneficiarios, beneficiarios_menores, hogares_capi,
    cuantia_media_hogar_eur, cuantia_media_hogar_eur_real, beneficiarios_por_1000_hab, titulares_mujeres_pct,
    CASE mes WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(CAST(anio AS INTEGER) AS VARCHAR) AS mes_texto
FROM mother.proteccion_imv_mensual
WHERE nivel = 'pais'
ORDER BY fecha
```

```sql imv_hitos
SELECT
    u.mes_texto, u.hogares, u.beneficiarios, u.beneficiarios_menores, u.hogares_capi, u.cuantia_media_hogar_eur,
    u.beneficiarios_por_1000_hab, u.titulares_mujeres_pct,
    100 * u.beneficiarios_menores / u.beneficiarios AS menores_pct,
    u.mes AS mes_num, CAST(u.anio AS INTEGER) AS anio_num, p.mes AS mes_num_ini, CAST(p.anio AS INTEGER) AS anio_num_ini,
    p.mes_texto AS mes_ini, p.beneficiarios AS beneficiarios_ini,
    100 * (u.beneficiarios / p.beneficiarios - 1) AS var_beneficiarios_pct
FROM (SELECT * FROM ${imv_es} ORDER BY fecha DESC LIMIT 1) u,
     (SELECT * FROM ${imv_es} ORDER BY fecha LIMIT 1) p
```

```sql pobreza_es
SELECT anio, anio_renta, tasa_antes_todas_pct, tasa_antes_otras_pct, tasa_despues_pct,
    reduccion_pensiones_pp, reduccion_otras_pp, reduccion_otras_pct
FROM mother.proteccion_pobreza_transferencias
WHERE cod_pais = 'ES' AND edad = 'Total'
ORDER BY anio
```

```sql pobreza_hitos
SELECT
    CAST(es.anio AS INTEGER) AS anio, CAST(es.anio_renta AS INTEGER) AS anio_renta,
    es.tasa_antes_todas_pct AS es_antes_todas, es.tasa_antes_otras_pct AS es_antes_otras, es.tasa_despues_pct AS es_despues,
    es.reduccion_pensiones_pp AS es_red_pensiones, es.reduccion_otras_pp AS es_red_otras, es.reduccion_otras_pct AS es_red_otras_pct,
    ue.tasa_antes_otras_pct AS ue_antes_otras, ue.tasa_despues_pct AS ue_despues,
    ue.reduccion_otras_pp AS ue_red_otras, ue.reduccion_otras_pct AS ue_red_otras_pct
FROM mother.proteccion_pobreza_transferencias es
JOIN mother.proteccion_pobreza_transferencias ue ON ue.anio = es.anio AND ue.edad = es.edad AND ue.cod_pais = 'EU27_2020'
WHERE es.cod_pais = 'ES' AND es.edad = 'Total'
ORDER BY es.anio DESC
LIMIT 1
```

```sql paro_es
SELECT anio, meses, es_parcial, beneficiarios, contributiva, asistencial, rai, pae, tasa_cobertura_pct,
    gasto_meur_real, gasto_eur_hab_real, beneficiarios_por_1000_hab, cuantia_media_contributiva_eur_real,
    CAST(anio_base AS INTEGER) AS anio_base,
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)'
         ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_etiqueta
FROM mother.proteccion_desempleo_anual
ORDER BY anio
```

```sql paro_completos
SELECT * FROM ${paro_es} WHERE NOT es_parcial ORDER BY anio
```

```sql paro_hitos
SELECT
    CAST(u.anio AS INTEGER) AS anio, u.beneficiarios, u.contributiva, u.asistencial, u.tasa_cobertura_pct,
    u.gasto_meur_real, u.gasto_eur_hab_real, u.anio_base,
    CAST(m.anio AS INTEGER) AS anio_max, m.beneficiarios AS beneficiarios_max,
    (SELECT CAST(anio AS INTEGER) FROM ${paro_es} WHERE es_parcial) AS anio_parcial,
    (SELECT meses FROM ${paro_es} WHERE es_parcial) AS meses_parcial,
    (SELECT tasa_cobertura_pct FROM ${paro_es} WHERE es_parcial) AS cobertura_parcial,
    (SELECT CAST(anio AS INTEGER) FROM ${paro_completos} ORDER BY tasa_cobertura_pct LIMIT 1) AS anio_cobertura_min,
    (SELECT min(tasa_cobertura_pct) FROM ${paro_completos}) AS cobertura_min
FROM (SELECT * FROM ${paro_completos} ORDER BY anio DESC LIMIT 1) u,
     (SELECT * FROM ${paro_completos} ORDER BY beneficiarios DESC LIMIT 1) m
```

# 🤝 Social protection: benefits and allowances

Which benefits households receive when they lack income (the Minimum Living Income, the regions' minimum incomes, unemployment benefits and non-contributory pensions), how much Spain spends on social protection compared with Europe and how much poverty those transfers remove. Contributory pensions have their own page: [Pensions](/en/cuentas-publicas/pensiones).

<Grid cols=4>
    <KpiCard
        title="Social protection spending"
        value={gasto_hitos[0]?.es_pib}
        formattedValue="{formatNumber(gasto_hitos[0]?.es_pib, 1)} % of GDP"
        period="{gasto_hitos[0]?.anio} · EU-27: {formatNumber(gasto_hitos[0]?.ue_pib, 1)} % · {formatNumber(gasto_hitos[0]?.es_eur_real, 0)} € per inhabitant ({gasto_hitos[0]?.anio_base} euros)"
        source="Eurostat – ESSPROS"
        sparklineData={gasto_es.map(d => ({...d, y: d.gasto_pib_pct}))}
    />
    <KpiCard
        title="Minimum Living Income recipients"
        value={imv_hitos[0]?.beneficiarios_por_1000_hab}
        formattedValue="{formatNumber(imv_hitos[0]?.beneficiarios_por_1000_hab, 1)} per 1,000 inhab."
        period="payroll of {imv_hitos[0]?.mes_num}/{imv_hitos[0]?.anio_num} · {formatNumber(imv_hitos[0]?.beneficiarios, 0)} people in {formatNumber(imv_hitos[0]?.hogares, 0)} households"
        change={imv_hitos[0]?.var_beneficiarios_pct}
        changeUnit="%"
        changePeriod="vs {imv_hitos[0]?.mes_num_ini}/{imv_hitos[0]?.anio_num_ini}"
        direction="neutral"
        source="Social Security"
        sparklineData={imv_es.map(d => ({...d, y: d.beneficiarios_por_1000_hab}))}
    />
    <KpiCard
        title="Unemployment benefit coverage"
        value={paro_hitos[0]?.cobertura_parcial}
        formattedValue="{formatNumber(paro_hitos[0]?.cobertura_parcial, 1)} %"
        period="average of the first {paro_hitos[0]?.meses_parcial} months of {paro_hitos[0]?.anio_parcial} · {paro_hitos[0]?.anio}: {formatNumber(paro_hitos[0]?.tasa_cobertura_pct, 1)} % and {formatNumber(paro_hitos[0]?.beneficiarios, 0)} recipients"
        source="Ministry of Labour – PRD"
        sparklineData={paro_completos.map(d => ({...d, y: d.tasa_cobertura_pct}))}
    />
    <KpiCard
        title="Poverty removed by benefits (excluding pensions)"
        value={pobreza_hitos[0]?.es_red_otras_pct}
        formattedValue="{formatNumber(pobreza_hitos[0]?.es_red_otras_pct, 0)} %"
        period="of prior poverty risk ({pobreza_hitos[0]?.anio_renta} income) · EU-27: {formatNumber(pobreza_hitos[0]?.ue_red_otras_pct, 0)} %"
        direction="positive-up"
        source="Eurostat – EU-SILC"
        sparklineData={pobreza_es.map(d => ({...d, y: d.reduccion_otras_pct}))}
    />
</Grid>

<p class="text-xs text-gray-500">All euro figures compared across years are adjusted for inflation (INE CPI for Spain, Eurostat HICP for each country) and those compared across territories are per inhabitant. Countries are compared in Eurostat's purchasing power standard (PPS), which removes price differences.</p>

## How much does Spain spend on social protection, and on what?

```sql gasto_paises_serie
SELECT anio, pais, gasto_pib_pct
FROM mother.proteccion_gasto_funcion
WHERE funcion = 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND gasto_pib_pct IS NOT NULL
ORDER BY anio, pais
```

```sql gasto_funciones
SELECT funcion_nombre, orden, pais, gasto_pps_hab, gasto_pib_pct
FROM mother.proteccion_gasto_funcion
WHERE funcion <> 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT anio FROM ${gasto_hitos})
ORDER BY orden, pais
```

```sql gasto_diferencias
SELECT
    max(CASE WHEN cod_pais = 'ES' THEN gasto_pps_hab END) / max(CASE WHEN cod_pais = 'EU27_2020' THEN gasto_pps_hab END) * 100 AS ratio,
    funcion_nombre
FROM mother.proteccion_gasto_funcion
WHERE funcion IN ('FAM', 'UNE', 'HOU', 'EXCL') AND cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT anio FROM ${gasto_hitos})
GROUP BY funcion_nombre
ORDER BY funcion_nombre
```

```sql gasto_ranking
SELECT pais, gasto_pps_hab,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_gasto_funcion
WHERE funcion = 'TOTAL' AND (es_miembro_ue OR es_ue) AND anio = (SELECT anio FROM ${gasto_hitos}) AND gasto_pps_hab IS NOT NULL
ORDER BY gasto_pps_hab DESC
```

In {gasto_hitos[0]?.anio}, Spain devoted {formatNumber(gasto_hitos[0]?.es_pib, 1)} % of its GDP to social protection benefits, against {formatNumber(gasto_hitos[0]?.ue_pib, 1)} % on average in the EU-27. Per inhabitant and adjusting for price differences, Spanish spending is {formatNumber(gasto_hitos[0]?.es_sobre_ue_pct, 0)} % of the European level. Most of it goes to pensions (old age and survivors) and health care; family and children, and housing, are where Spain departs most from the average.

<LineChart
    data={gasto_paises_serie}
    x=anio
    y=gasto_pib_pct
    series=pais
    xFmt="0"
    yFmt='0.0"%"'
    yMin=15
    colorPalette={['#64748b', '#b91c1c', '#0f766e', '#7c3aed', '#f59e0b', '#1d4ed8']}
    title="Spending on social protection benefits, % of GDP"
/>

<BarChart
    data={gasto_funciones}
    x=funcion_nombre
    y=gasto_pps_hab
    series=pais
    type=grouped
    sort=false
    swapXY=true
    yFmt='#,##0" PPS"'
    colorPalette={['#b91c1c', '#94a3b8']}
    height={420}
    title="Spending per inhabitant by function in {gasto_hitos[0]?.anio}, in purchasing power standard (PPS)"
/>

<DataTable data={gasto_diferencias} rows=all>
    <Column id=funcion_nombre title="Function" />
    <Column id=ratio title="Spain's spending per inhabitant, % of EU-27 average" fmt='0"%"' contentType=bar barColor="#fecaca" />
</DataTable>

<BarChart
    data={gasto_ranking}
    x=pais
    y=gasto_pps_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
    height={560}
    title="Social protection spending per inhabitant in the EU ({gasto_hitos[0]?.anio}, PPS)"
/>

<p class="text-xs text-gray-500">Eurostat, European System of integrated Social PROtection Statistics (ESSPROS). Includes all benefits, in cash and in kind, of all schemes (Social Security, public administrations, mutual societies and compulsory occupational schemes). Sickness includes public health care. The last year may be provisional.</p>

## How much poverty do social transfers remove?

```sql pobreza_grafico
SELECT anio, 'Sin ninguna transferencia (ni pensiones)' AS medida, tasa_antes_todas_pct AS pct FROM ${pobreza_es}
UNION ALL
SELECT anio, 'Con las pensiones, sin las demás ayudas', tasa_antes_otras_pct FROM ${pobreza_es}
UNION ALL
SELECT anio, 'Con todas las transferencias', tasa_despues_pct FROM ${pobreza_es}
ORDER BY anio, medida
```

```sql pobreza_edades
SELECT edad, orden, pais, reduccion_otras_pct
FROM mother.proteccion_pobreza_transferencias
WHERE cod_pais IN ('ES', 'EU27_2020') AND edad <> 'Total' AND anio = (SELECT anio FROM ${pobreza_hitos})
ORDER BY orden, pais
```

```sql pobreza_paises
SELECT pais, reduccion_otras_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_pobreza_transferencias
WHERE edad = 'Total' AND (es_miembro_ue OR es_ue) AND anio = (SELECT anio FROM ${pobreza_hitos}) AND reduccion_otras_pct IS NOT NULL
ORDER BY reduccion_otras_pct DESC
```

Without any social transfer, {formatNumber(pobreza_hitos[0]?.es_antes_todas, 1)} % of Spain's population would have been at risk of poverty with {pobreza_hitos[0]?.anio_renta} income. Old-age and survivors' pensions lower that rate by {formatNumber(pobreza_hitos[0]?.es_red_pensiones, 1)} points, to {formatNumber(pobreza_hitos[0]?.es_antes_otras, 1)} %. The other benefits (unemployment, family, disability, Minimum Living Income, minimum incomes, housing...) lower it by another {formatNumber(pobreza_hitos[0]?.es_red_otras, 1)} points, to {formatNumber(pobreza_hitos[0]?.es_despues, 1)} %: they remove {formatNumber(pobreza_hitos[0]?.es_red_otras_pct, 0)} % of the remaining poverty, against {formatNumber(pobreza_hitos[0]?.ue_red_otras_pct, 0)} % on average in the EU-27.

<LineChart
    data={pobreza_grafico}
    x=anio
    y=pct
    series=medida
    xFmt="0"
    yFmt='0.0"%"'
    colorPalette={['#64748b', '#f59e0b', '#b91c1c']}
    title="Spain: risk of poverty before and after transfers, % of population (survey year)"
/>

<Grid cols=2>
    <BarChart
        data={pobreza_edades}
        x=edad
        y=reduccion_otras_pct
        series=pais
        type=grouped
        sort=false
        yFmt='0"%"'
        colorPalette={['#b91c1c', '#94a3b8']}
        title="% of poverty removed by benefits other than pensions, by age ({pobreza_hitos[0]?.anio})"
    />
    <BarChart
        data={pobreza_paises}
        x=pais
        y=reduccion_otras_pct
        series=grupo
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="% of poverty removed by benefits other than pensions ({pobreza_hitos[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Risk of poverty: income per consumption unit below 60 % of each country's median. Each year's survey (EU-SILC; in Spain, INE's Living Conditions Survey) measures the previous year's income. The «before transfers» rates are an accounting exercise: they subtract benefits from income without assuming behavioural changes, so they measure the weight of benefits, not what would happen if they did not exist.</p>

## How much poverty does each point of GDP remove? (own calculation)

```sql eficacia
SELECT pais, cod_pais, pp_por_punto_pib, reduccion_otras_pp, gasto_otras_pib_pct, puesto_ue, CAST(anio AS INTEGER) AS anio,
    CAST(anio_renta AS INTEGER) AS anio_renta,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_eficacia
WHERE (es_miembro_ue OR es_ue) AND anio = (SELECT max(anio) FROM mother.proteccion_eficacia WHERE cod_pais = 'ES')
ORDER BY pp_por_punto_pib DESC
```

```sql eficacia_hitos
SELECT
    max(CASE WHEN cod_pais = 'ES' THEN pp_por_punto_pib END) AS es, max(CASE WHEN cod_pais = 'EU27_2020' THEN pp_por_punto_pib END) AS ue,
    max(CASE WHEN cod_pais = 'ES' THEN puesto_ue END) AS puesto, count(*) FILTER (WHERE puesto_ue IS NOT NULL) AS n,
    max(CASE WHEN cod_pais = 'ES' THEN gasto_otras_pib_pct END) AS es_gasto, max(CASE WHEN cod_pais = 'EU27_2020' THEN gasto_otras_pib_pct END) AS ue_gasto,
    max(CASE WHEN cod_pais = 'ES' THEN reduccion_otras_pp END) AS es_red, max(CASE WHEN cod_pais = 'EU27_2020' THEN reduccion_otras_pp END) AS ue_red,
    max(anio) AS anio, max(anio_renta) AS anio_renta
FROM ${eficacia}
```

```sql eficacia_serie
SELECT anio, pais, pp_por_punto_pib
FROM mother.proteccion_eficacia
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

To compare countries that spend different amounts, we divide the poverty points removed by benefits other than pensions by what those cash benefits cost, as % of GDP. With {eficacia_hitos[0]?.anio_renta} income, Spain removed {formatNumber(eficacia_hitos[0]?.es, 2)} poverty points per point of GDP spent ({formatNumber(eficacia_hitos[0]?.es_red, 1)} points with spending of {formatNumber(eficacia_hitos[0]?.es_gasto, 1)} % of GDP), against {formatNumber(eficacia_hitos[0]?.ue, 2)} on average in the EU-27 ({formatNumber(eficacia_hitos[0]?.ue_red, 1)} points with {formatNumber(eficacia_hitos[0]?.ue_gasto, 1)} %). That is position {eficacia_hitos[0]?.puesto} of {eficacia_hitos[0]?.n} EU countries.

<Grid cols=2>
    <BarChart
        data={eficacia}
        x=pais
        y=pp_por_punto_pib
        series=grupo
        swapXY=true
        sort=false
        yFmt="0.00"
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="Poverty points removed per point of GDP spent on benefits ({eficacia_hitos[0]?.anio} survey)"
    />
    <LineChart
        data={eficacia_serie}
        x=anio
        y=pp_por_punto_pib
        series=pais
        xFmt="0"
        yFmt="0.00"
        colorPalette={['#64748b', '#b91c1c', '#0f766e', '#7c3aed', '#f59e0b', '#1d4ed8']}
        title="Poverty points removed per point of GDP, series"
    />
</Grid>

<p class="text-xs text-gray-500">Own calculation based on Eurostat (ilc_li10, ilc_li02 and ESSPROS). Spending: cash benefits for sickness, disability, family and children, unemployment and social exclusion, plus housing benefits, in the income year. A high value may reflect benefits well targeted at poor households or many households just below the threshold. Method and limitations in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/proteccion.md">docs/elaboracion-propia/proteccion.md</a>.</p>

## Means-tested benefits

```sql condicionadas_paises
SELECT pais, condicionadas_cuota_pct AS cuota,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_condicionadas
WHERE funcion = 'TOTAL' AND (es_miembro_ue OR es_ue)
    AND anio = (SELECT max(anio) FROM mother.proteccion_condicionadas WHERE funcion = 'TOTAL' AND cod_pais = 'EU27_2020')
ORDER BY condicionadas_cuota_pct DESC
```

```sql condicionadas_funcion
SELECT funcion_nombre, orden, pais, condicionadas_cuota_pct AS cuota, CAST(anio AS INTEGER) AS anio
FROM mother.proteccion_condicionadas
WHERE funcion <> 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020')
    AND anio = (SELECT max(anio) FROM mother.proteccion_condicionadas WHERE funcion = 'TOTAL' AND cod_pais = 'EU27_2020')
ORDER BY orden, pais
```

```sql condicionadas_hitos
SELECT CAST(anio AS INTEGER) AS anio,
    max(CASE WHEN cod_pais = 'ES' THEN condicionadas_cuota_pct END) AS es_cuota,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN condicionadas_cuota_pct END) AS ue_cuota,
    max(CASE WHEN cod_pais = 'ES' THEN condicionadas_pib_pct END) AS es_pib,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN condicionadas_pib_pct END) AS ue_pib
FROM mother.proteccion_condicionadas
WHERE funcion = 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020')
    AND anio = (SELECT max(anio) FROM mother.proteccion_condicionadas WHERE funcion = 'TOTAL' AND cod_pais = 'EU27_2020')
GROUP BY anio
```

Most social protection in Europe does not depend on the recipient's income: it is received for having contributed (pensions, contributory unemployment benefit) or for belonging to a group (health care, universal child benefits). In {condicionadas_hitos[0]?.anio}, {formatNumber(condicionadas_hitos[0]?.es_cuota, 1)} % of Spain's social spending was conditional on not exceeding an income level ({formatNumber(condicionadas_hitos[0]?.es_pib, 1)} % of GDP), against {formatNumber(condicionadas_hitos[0]?.ue_cuota, 1)} % in the EU-27.

<Grid cols=2>
    <BarChart
        data={condicionadas_funcion}
        x=funcion_nombre
        y=cuota
        series=pais
        type=grouped
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#b91c1c', '#94a3b8']}
        height={420}
        title="% of each function's spending that is means-tested ({condicionadas_hitos[0]?.anio})"
    />
    <BarChart
        data={condicionadas_paises}
        x=pais
        y=cuota
        series=grupo
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="% of social spending that is means-tested ({condicionadas_hitos[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, ESSPROS by function and means test. The total is the sum of the eight functions, because Eurostat no longer publishes the aggregate.</p>

## Minimum Living Income

```sql imv_grafico
SELECT fecha, 'Beneficiarios' AS medida, beneficiarios AS personas FROM ${imv_es}
UNION ALL
SELECT fecha, 'De ellos, menores de 18 años', beneficiarios_menores FROM ${imv_es}
UNION ALL
SELECT fecha, 'Hogares', hogares FROM ${imv_es}
ORDER BY fecha, medida
```

```sql imv_provincias
SELECT i.cod AS cod_prov, i.nombre AS provincia, '/en' || t.ruta AS ruta, i.beneficiarios_por_1000_hab, i.beneficiarios, i.hogares,
    i.cuantia_media_hogar_eur
FROM mother.proteccion_imv_mensual i
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = i.cod
WHERE i.nivel = 'provincia' AND i.fecha = (SELECT max(fecha) FROM mother.proteccion_imv_mensual)
ORDER BY i.beneficiarios_por_1000_hab DESC
```

```sql imv_ccaa
SELECT i.nombre AS comunidad, '/en' || t.ruta AS ruta, i.beneficiarios_por_1000_hab, i.beneficiarios, i.hogares, i.hogares_capi,
    i.cuantia_media_hogar_eur, i.titulares_mujeres_pct
FROM mother.proteccion_imv_mensual i
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = i.cod
WHERE i.nivel = 'ccaa' AND i.fecha = (SELECT max(fecha) FROM mother.proteccion_imv_mensual)
ORDER BY i.beneficiarios_por_1000_hab DESC
```

```sql imv_extremos
SELECT arg_max(provincia, beneficiarios_por_1000_hab) AS prov_max, max(beneficiarios_por_1000_hab) AS max_tasa,
    arg_min(provincia, beneficiarios_por_1000_hab) AS prov_min, min(beneficiarios_por_1000_hab) AS min_tasa
FROM ${imv_provincias}
```

The Minimum Living Income (IMV) is the national benefit for households without sufficient income, in force since June 2020. In the payroll of {imv_hitos[0]?.mes_num}/{imv_hitos[0]?.anio_num} it was received by {formatNumber(imv_hitos[0]?.hogares, 0)} households with {formatNumber(imv_hitos[0]?.beneficiarios, 0)} people, {formatNumber(imv_hitos[0]?.beneficiarios_por_1000_hab, 1)} of every 1,000 inhabitants. {formatNumber(imv_hitos[0]?.menores_pct, 0)} % of recipients are minors and {formatNumber(imv_hitos[0]?.hogares_capi, 0)} households receive the child support supplement. The average amount was {formatNumber(imv_hitos[0]?.cuantia_media_hogar_eur, 0)} € a month per household and {formatNumber(imv_hitos[0]?.titulares_mujeres_pct, 0)} % of claimants are women.

<LineChart
    data={imv_grafico}
    x=fecha
    y=personas
    series=medida
    yFmt='#,##0'
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Minimum Living Income: households and recipients on each month's payroll"
/>

The share of inhabitants receiving the IMV ranges from {formatNumber(imv_extremos[0]?.min_tasa, 1)} per 1,000 in {imv_extremos[0]?.prov_min} to {formatNumber(imv_extremos[0]?.max_tasa, 1)} in {imv_extremos[0]?.prov_max}.

<MapaEspana
    data={imv_provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="beneficiarios_por_1000_hab"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fef2f2', '#f87171', '#991b1b']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Social Security"
    title="IMV recipients per 1,000 inhabitants ({imv_hitos[0]?.mes_num}/{imv_hitos[0]?.anio_num})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_1000_hab', title: 'Per 1,000 inhabitants', fmt: '0.0'},
        {id: 'beneficiarios', title: 'Recipients', fmt: 'num0'},
        {id: 'hogares', title: 'Households', fmt: 'num0'},
        {id: 'cuantia_media_hogar_eur', title: 'Average amount per household', fmt: '#,##0" €"'}
    ]}
/>

<DataTable data={imv_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region" />
    <Column id=beneficiarios_por_1000_hab title="Recipients per 1,000 inhab." fmt='0.0' contentType=bar barColor="#fecaca" />
    <Column id=beneficiarios title="Recipients" fmt=num0 />
    <Column id=hogares title="Households" fmt=num0 />
    <Column id=hogares_capi title="Households with child supplement" fmt=num0 />
    <Column id=cuantia_media_hogar_eur title="Average amount per household (€/month)" fmt='#,##0' />
    <Column id=titulares_mujeres_pct title="Female claimants" fmt='0"%"' />
</DataTable>

<p class="text-xs text-gray-500">Social Security, IMV statistics (monthly payroll by region and province). The Social Security website publishes the files from January 2024 (July 2024 is missing). The Basque Country and Navarre have managed the IMV since 2022: their data are provided by their income guarantee services. The average amount excludes arrears and is in each month's euros.</p>

### How many low-income people does the IMV reach? (own calculation)

```sql cobertura
SELECT c.cod AS cod_prov, c.nombre AS provincia, '/en' || t.ruta AS ruta, c.cobertura_40_pct, c.cobertura_60_pct, c.bajo_40_pct,
    c.personas_bajo_40, c.beneficiarios_imv, CAST(c.anio AS INTEGER) AS anio, c.meses_imv
FROM mother.proteccion_imv_cobertura c
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = c.cod
WHERE c.nivel = 'provincia' AND c.anio = (SELECT max(anio) FROM mother.proteccion_imv_cobertura)
ORDER BY c.cobertura_40_pct DESC
```

```sql cobertura_hitos
SELECT CAST(anio AS INTEGER) AS anio, cobertura_40_pct, cobertura_60_pct, bajo_40_pct, personas_bajo_40, beneficiarios_imv, meses_imv,
    (SELECT arg_max(provincia, cobertura_40_pct) FROM ${cobertura}) AS prov_max,
    (SELECT max(cobertura_40_pct) FROM ${cobertura}) AS max_cob,
    (SELECT arg_min(provincia, cobertura_40_pct) FROM ${cobertura}) AS prov_min,
    (SELECT min(cobertura_40_pct) FROM ${cobertura}) AS min_cob
FROM mother.proteccion_imv_cobertura
WHERE nivel = 'pais' AND anio = (SELECT max(anio) FROM mother.proteccion_imv_cobertura)
```

INE's Household Income Distribution Atlas, built with tax data, estimates what share of each province's population has income per consumption unit below 40 % of the Spanish median, a severe poverty threshold. In {cobertura_hitos[0]?.anio} that was {formatNumber(cobertura_hitos[0]?.bajo_40_pct, 1)} % of the population, about {formatNumber(cobertura_hitos[0]?.personas_bajo_40, 0)} people. That year the IMV reached on average {formatNumber(cobertura_hitos[0]?.beneficiarios_imv, 0)} people: {formatNumber(cobertura_hitos[0]?.cobertura_40_pct, 0)} for every 100 people below that threshold (and {formatNumber(cobertura_hitos[0]?.cobertura_60_pct, 0)} for every 100 below 60 %). By province, the ratio ranges from {formatNumber(cobertura_hitos[0]?.min_cob, 0)} in {cobertura_hitos[0]?.prov_min} to {formatNumber(cobertura_hitos[0]?.max_cob, 0)} in {cobertura_hitos[0]?.prov_max}.

<MapaEspana
    data={cobertura}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="cobertura_40_pct"
    valueFmt='0'
    link="ruta"
    colorPalette={['#fff7ed', '#fb923c', '#9a3412']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Social Security and INE"
    title="IMV recipients per 100 people below 40 % of the median ({cobertura_hitos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'cobertura_40_pct', title: 'IMV per 100 people below 40 %', fmt: '0'},
        {id: 'bajo_40_pct', title: '% of population below 40 %', fmt: '0.0"%"'},
        {id: 'beneficiarios_imv', title: 'IMV recipients (average)', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Own calculation based on Social Security (IMV, average of the {cobertura_hitos[0]?.meses_imv} months published in the year) and INE (Household Income Distribution Atlas, table 53694, and municipal register). It is not a coverage rate in the strict sense: the IMV measures income and assets differently, it includes people lifted above the threshold by the benefit itself, and the Atlas does not capture exempt income. It is useful to compare provinces with each other. Method in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/proteccion.md">docs/elaboracion-propia/proteccion.md</a>.</p>

## Regional minimum incomes

```sql rmi_es
SELECT anio, titulares, perceptores, gasto_eur_real / 1e6 AS gasto_meur_real, gasto_eur_hab_real, perceptores_por_1000_hab,
    cuantia_basica_eur_real, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.proteccion_rentas_minimas
WHERE nivel = 'pais'
ORDER BY anio
```

```sql rmi_hitos
SELECT CAST(u.anio AS INTEGER) AS anio, u.perceptores, u.titulares, u.gasto_meur_real, u.perceptores_por_1000_hab, u.anio_base,
    CAST(m.anio AS INTEGER) AS anio_max, m.perceptores AS perceptores_max, m.gasto_meur_real AS gasto_max
FROM (SELECT * FROM ${rmi_es} ORDER BY anio DESC LIMIT 1) u,
     (SELECT * FROM ${rmi_es} ORDER BY gasto_meur_real DESC LIMIT 1) m
```

```sql rmi_ccaa
SELECT r.nombre AS comunidad, '/en' || t.ruta AS ruta, r.gasto_eur_hab_real, r.perceptores_por_1000_hab, r.perceptores, r.titulares,
    r.cuantia_basica_eur, i.beneficiarios_por_1000_hab AS imv_por_1000_hab, CAST(r.anio AS INTEGER) AS anio
FROM mother.proteccion_rentas_minimas r
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = r.cod
LEFT JOIN (
    SELECT cod, anio, avg(beneficiarios_por_1000_hab) AS beneficiarios_por_1000_hab
    FROM mother.proteccion_imv_mensual WHERE nivel = 'ccaa' GROUP BY cod, anio
) i ON i.cod = r.cod AND i.anio = r.anio
WHERE r.nivel = 'ccaa' AND r.anio = (SELECT max(anio) FROM mother.proteccion_rentas_minimas WHERE nivel = 'ccaa')
ORDER BY r.gasto_eur_hab_real DESC
```

```sql rmi_ccaa_grafico
SELECT comunidad, 'Renta mínima autonómica (perceptores)' AS prestacion, perceptores_por_1000_hab AS por_1000 FROM ${rmi_ccaa}
UNION ALL
SELECT comunidad, 'Ingreso Mínimo Vital (beneficiarios, media del año)', imv_por_1000_hab FROM ${rmi_ccaa}
ORDER BY comunidad, prestacion
```

Before the IMV, each region had its own minimum insertion income, and they keep it as a top-up or as a benefit of their own. In {rmi_hitos[0]?.anio} regional minimum incomes reached {formatNumber(rmi_hitos[0]?.perceptores, 0)} people ({formatNumber(rmi_hitos[0]?.titulares, 0)} claimants) with spending of {formatNumber(rmi_hitos[0]?.gasto_meur_real, 0)} million euros at {rmi_hitos[0]?.anio_base} prices. Spending peaked in {rmi_hitos[0]?.anio_max}: {formatNumber(rmi_hitos[0]?.gasto_max, 0)} million in today's euros. The differences between regions are very large.

<Grid cols=2>
    <BarChart
        data={rmi_es}
        x=anio
        y=gasto_meur_real
        xFmt="0"
        yFmt='#,##0'
        fillColor="#0f766e"
        title="Spending on regional minimum incomes, million euros at {rmi_hitos[0]?.anio_base} prices"
    />
    <LineChart
        data={rmi_es}
        x=anio
        y=perceptores_por_1000_hab
        xFmt="0"
        yFmt="0.0"
        lineColor="#0f766e"
        title="Minimum income recipients per 1,000 inhabitants"
    />
</Grid>

<BarChart
    data={rmi_ccaa_grafico}
    x=comunidad
    y=por_1000
    series=prestacion
    type=grouped
    swapXY=true
    yFmt='0.0'
    colorPalette={['#0f766e', '#b91c1c']}
    height={560}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="People per 1,000 inhabitants with a regional minimum income and with the IMV ({rmi_ccaa[0]?.anio})"
/>

<DataTable data={rmi_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region" />
    <Column id=gasto_eur_hab_real title="Spending per inhabitant (€)" fmt='#,##0.0' contentType=bar barColor="#99f6e4" />
    <Column id=perceptores_por_1000_hab title="Recipients per 1,000 inhab." fmt='0.0' />
    <Column id=perceptores title="Recipients" fmt=num0 />
    <Column id=titulares title="Claimants" fmt=num0 />
    <Column id=cuantia_basica_eur title="Basic amount (€/month)" fmt='#,##0' />
    <Column id=imv_por_1000_hab title="IMV per 1,000 inhab." fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Ministry of Social Rights, Minimum Insertion Income Report. People are those reached during the year, not at a given date, so they cannot simply be added to IMV recipients (those on each monthly payroll). Some regions do not report dependent household members. Basic amount: what a single person receives per month, in each year's euros.</p>

## Unemployment benefits

```sql paro_tipos
SELECT anio_etiqueta, anio, 'Contributiva' AS tipo, contributiva AS beneficiarios FROM ${paro_es}
UNION ALL
SELECT anio_etiqueta, anio, 'Subsidio (asistencial)', asistencial FROM ${paro_es}
UNION ALL
SELECT anio_etiqueta, anio, 'Renta activa de inserción', rai FROM ${paro_es}
UNION ALL
SELECT anio_etiqueta, anio, 'Programa de activación', pae FROM ${paro_es}
ORDER BY anio, tipo
```

```sql paro_gasto
SELECT anio, gasto_meur_real, gasto_eur_hab_real FROM ${paro_completos} WHERE gasto_meur_real IS NOT NULL ORDER BY anio
```

In {paro_hitos[0]?.anio}, {formatNumber(paro_hitos[0]?.beneficiarios, 0)} people received an unemployment benefit on average ({formatNumber(paro_hitos[0]?.contributiva, 0)} the contributory benefit and {formatNumber(paro_hitos[0]?.asistencial, 0)} an allowance), far from the peak of {formatNumber(paro_hitos[0]?.beneficiarios_max, 0)} in {paro_hitos[0]?.anio_max}. The official coverage rate, which compares recipients with registered unemployed people who have worked before, was {formatNumber(paro_hitos[0]?.tasa_cobertura_pct, 1)} % (series low: {formatNumber(paro_hitos[0]?.cobertura_min, 1)} % in {paro_hitos[0]?.anio_cobertura_min}). Spending was {formatNumber(paro_hitos[0]?.gasto_meur_real, 0)} million euros at {paro_hitos[0]?.anio_base} prices, {formatNumber(paro_hitos[0]?.gasto_eur_hab_real, 0)} € per inhabitant.

<BarChart
    data={paro_tipos}
    x=anio_etiqueta
    y=beneficiarios
    series=tipo
    type=stacked
    sort=false
    yFmt='#,##0'
    colorPalette={['#1d4ed8', '#f59e0b', '#7c3aed', '#94a3b8']}
    title="Unemployment benefit recipients, annual average"
/>

<Grid cols=2>
    <LineChart
        data={paro_completos}
        x=anio
        y=tasa_cobertura_pct
        xFmt="0"
        yFmt='0.0"%"'
        lineColor="#1d4ed8"
        title="Official coverage rate of unemployment benefits"
    />
    <BarChart
        data={paro_gasto}
        x=anio
        y=gasto_eur_hab_real
        xFmt="0"
        yFmt='#,##0" €"'
        fillColor="#1d4ed8"
        title="Unemployment benefit spending per inhabitant, euros at {paro_hitos[0]?.anio_base} prices"
    />
</Grid>

```sql paro_provincias
SELECT d.cod AS cod_prov, d.nombre AS provincia, '/en' || t.ruta AS ruta, d.beneficiarios_por_100_parados, d.beneficiarios_por_1000_hab,
    d.beneficiarios, d.asistencial_pct, d.paro_registrado, d.mes AS mes_num, CAST(d.anio AS INTEGER) AS anio_num,
    CASE d.mes WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(CAST(d.anio AS INTEGER) AS VARCHAR) AS mes_texto
FROM mother.proteccion_desempleo_territorio d
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = d.cod
WHERE d.nivel = 'provincia' AND d.beneficiarios_por_100_parados IS NOT NULL
    AND d.fecha = (SELECT max(fecha) FROM mother.proteccion_desempleo_territorio WHERE beneficiarios_por_100_parados IS NOT NULL)
ORDER BY d.beneficiarios_por_100_parados DESC
```

```sql paro_prov_extremos
SELECT arg_max(provincia, beneficiarios_por_100_parados) AS prov_max, max(beneficiarios_por_100_parados) AS max_v,
    arg_min(provincia, beneficiarios_por_100_parados) AS prov_min, min(beneficiarios_por_100_parados) AS min_v,
    max(mes_texto) AS mes_texto, max(mes_num) AS mes_num, max(anio_num) AS anio_num
FROM ${paro_provincias}
```

By province, in {paro_prov_extremos[0]?.mes_num}/{paro_prov_extremos[0]?.anio_num} there were between {formatNumber(paro_prov_extremos[0]?.min_v, 0)} recipients per 100 registered unemployed in {paro_prov_extremos[0]?.prov_min} and {formatNumber(paro_prov_extremos[0]?.max_v, 0)} in {paro_prov_extremos[0]?.prov_max}. The highest figures are in tourist provinces, because seasonal permanent workers (fijos discontinuos) draw the benefit in the off-season without counting as registered unemployed, and where the agricultural allowance and agrarian income for temporary farm workers exist (Andalusia and Extremadura).

<MapaEspana
    data={paro_provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="beneficiarios_por_100_parados"
    valueFmt='0'
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry of Labour and SEPE"
    title="Unemployment benefit recipients per 100 registered unemployed ({paro_prov_extremos[0]?.mes_num}/{paro_prov_extremos[0]?.anio_num})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_100_parados', title: 'Per 100 registered unemployed', fmt: '0'},
        {id: 'beneficiarios_por_1000_hab', title: 'Per 1,000 inhabitants', fmt: '0.0'},
        {id: 'asistencial_pct', title: '% with allowance', fmt: '0"%"'},
        {id: 'beneficiarios', title: 'Recipients', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Ministry of Labour, Unemployment Benefits Statistics (SEPE data). Spending includes the Social Security contributions paid by SEPE. Since November 2024 allowance data are provisional because of the reform of the assistance level (Royal Decree-law 2/2024); the active insertion income is being phased out as it merges into the allowance. The map is an own calculation (recipients divided by registered unemployed in the same month) and is not the official coverage rate, which is only published for Spain.</p>

## Non-contributory pensions

```sql pnc_es
SELECT anio, beneficiarios, beneficiarios_invalidez, beneficiarios_jubilacion, pension_media_eur_real, pension_media_eur,
    beneficiarios_por_1000_hab, mujeres_pct, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.proteccion_pnc
WHERE nivel = 'pais'
ORDER BY anio
```

```sql pnc_hitos
SELECT CAST(u.anio AS INTEGER) AS anio, u.beneficiarios, u.beneficiarios_invalidez, u.beneficiarios_jubilacion,
    u.pension_media_eur, u.pension_media_eur_real, u.beneficiarios_por_1000_hab, u.mujeres_pct, u.anio_base,
    CAST(p.anio AS INTEGER) AS anio_ini, 100 * (u.pension_media_eur_real / p.pension_media_eur_real - 1) AS var_real_pct
FROM (SELECT * FROM ${pnc_es} ORDER BY anio DESC LIMIT 1) u,
     (SELECT * FROM ${pnc_es} ORDER BY anio LIMIT 1) p
```

```sql pnc_tipos
SELECT anio, 'Jubilación' AS clase, beneficiarios_jubilacion AS beneficiarios FROM ${pnc_es}
UNION ALL
SELECT anio, 'Invalidez', beneficiarios_invalidez FROM ${pnc_es}
ORDER BY anio, clase
```

```sql pnc_provincias
SELECT p.cod AS cod_prov, p.nombre AS provincia, '/en' || t.ruta AS ruta, p.beneficiarios_por_1000_hab, p.beneficiarios, p.pension_media_eur
FROM mother.proteccion_pnc p
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = p.cod
WHERE p.nivel = 'provincia' AND p.anio = (SELECT max(anio) FROM mother.proteccion_pnc)
ORDER BY p.beneficiarios_por_1000_hab DESC
```

Non-contributory pensions are for people over 65 or with a disability of 65 % or more who have not contributed enough and have no income. In {pnc_hitos[0]?.anio} they were received by {formatNumber(pnc_hitos[0]?.beneficiarios, 0)} people on average ({formatNumber(pnc_hitos[0]?.beneficiarios_por_1000_hab, 1)} per 1,000 inhabitants), {formatNumber(pnc_hitos[0]?.mujeres_pct, 0)} % of them women. The average pension was {formatNumber(pnc_hitos[0]?.pension_media_eur, 0)} € a month in fourteen payments; adjusted for inflation, {formatNumber(pnc_hitos[0]?.var_real_pct, 1)} % more than in {pnc_hitos[0]?.anio_ini}.

<Grid cols=2>
    <BarChart
        data={pnc_tipos}
        x=anio
        y=beneficiarios
        series=clase
        type=stacked
        xFmt="0"
        yFmt='#,##0'
        colorPalette={['#7c3aed', '#c4b5fd']}
        title="Non-contributory pension recipients, annual average"
    />
    <LineChart
        data={pnc_es}
        x=anio
        y=pension_media_eur_real
        xFmt="0"
        yFmt='#,##0" €"'
        lineColor="#7c3aed"
        title="Average non-contributory pension, euros a month at {pnc_hitos[0]?.anio_base} prices"
    />
</Grid>

<MapaEspana
    data={pnc_provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="beneficiarios_por_1000_hab"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#f5f3ff', '#a78bfa', '#5b21b6']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry of Labour (IMSERSO)"
    title="Non-contributory pension recipients per 1,000 inhabitants ({pnc_hitos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_1000_hab', title: 'Per 1,000 inhabitants', fmt: '0.0'},
        {id: 'beneficiarios', title: 'Recipients', fmt: 'num0'},
        {id: 'pension_media_eur', title: 'Average pension (€/month)', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Ministry of Labour, Statistical Yearbook, chapter on non-contributory benefits (data from IMSERSO and the regions that manage them). Average pension: average monthly payroll amount per recipient, excluding rent supplements.</p>

---

## Official sources

- **[Eurostat – Social protection (ESSPROS)](https://ec.europa.eu/eurostat/web/social-protection)**: spending by function ([spr_exp_func](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_func/default/table)) and by means test ([spr_exp_fol](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fol/default/table), [spr_exp_ffa](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_ffa/default/table), [spr_exp_fun](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fun/default/table), [spr_exp_fex](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fex/default/table) and the other functions).
- **[Eurostat – EU-SILC](https://ec.europa.eu/eurostat/web/income-and-living-conditions)**: risk of poverty after ([ilc_li02](https://ec.europa.eu/eurostat/databrowser/view/ilc_li02/default/table)) and before transfers ([ilc_li09](https://ec.europa.eu/eurostat/databrowser/view/ilc_li09/default/table), [ilc_li10](https://ec.europa.eu/eurostat/databrowser/view/ilc_li10/default/table)).
- **[Social Security – Minimum Living Income statistics](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/cbe2fda1-3ac7-4bc8-a5ec-06c178839e11)**: monthly payrolls by region and province.
- **[Ministry of Labour – Unemployment Benefits Statistics](https://www.mites.gob.es/es/estadisticas/prestaciones_SS_otra_proteccion/PRD/welcome.htm)**: tables PRD-E1, PRD-E2 and PRD-7.
- **[Ministry of Labour – Statistical Yearbook](https://www.mites.gob.es/es/estadisticas/anuarios/index.htm)**: non-contributory benefits (PNC-12 and PNC-15).
- **[Ministry of Social Rights – Minimum Insertion Income Report](https://www.dsca.gob.es/es/derechos-sociales/servicios-sociales/rentas-minimas)**: tables 2.1 and 9.
- **[INE – Household Income Distribution Atlas](https://www.ine.es/jaxiT3/Tabla.htm?t=53694)**: population below income thresholds (table 53694).
- **SEPE – Registered unemployment** (see [Unemployment](/en/economia/paro)), **INE – Municipal register** and **CPI** for per-inhabitant rates and constant euros; **Eurostat – HICP** for other countries.
- Related: [Income, poverty and inequality](/en/sociedad/desigualdad) and [Pensions](/en/cuentas-publicas/pensiones).

<LastRefreshed prefix="Data updated" />
