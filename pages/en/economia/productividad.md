---
title: Productivity and convergence with Europe
description: "Why Spain's GDP per inhabitant does not reach the EU average: productivity per hour, hours worked, employment, investment, wages, firm size and regions, with our own decomposition of the gap."
i18n_origen: 5a717b18008f
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import Comparativa from '../../../../../../../src/lib/components/Comparativa.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql es
SELECT
    anio,
    pib_hab_indice_ue,
    productividad_hora_indice_ue,
    productividad_ocupado_indice_ue,
    productividad_hora_real_i1995,
    horas_ocupado,
    tasa_empleo_15_64_pct,
    poblacion_15_64_pct,
    fbcf_pib_pct,
    propiedad_intelectual_pib_pct
FROM mother.productividad_paises
WHERE cod_pais = 'ES'
ORDER BY anio
```

```sql ultimo
SELECT
    max(anio) AS anio,
    max(pib_hab_indice_ue) FILTER (WHERE cod_pais = 'ES') AS es_pib,
    max(productividad_hora_indice_ue) FILTER (WHERE cod_pais = 'ES') AS es_hora,
    max(productividad_ocupado_indice_ue) FILTER (WHERE cod_pais = 'ES') AS es_ocupado,
    max(productividad_hora_real_i1995) FILTER (WHERE cod_pais = 'ES') - 100 AS es_crec_hora,
    max(productividad_hora_real_i1995) FILTER (WHERE cod_pais = 'EU27_2020') - 100 AS ue_crec_hora,
    max(productividad_hora_real_i1995) FILTER (WHERE cod_pais = 'DE') - 100 AS de_crec_hora,
    max(productividad_hora_real_i1995) FILTER (WHERE cod_pais = 'IT') - 100 AS it_crec_hora,
    max(horas_ocupado) FILTER (WHERE cod_pais = 'ES') AS es_horas,
    max(horas_ocupado) FILTER (WHERE cod_pais = 'DE') AS de_horas,
    max(horas_ocupado) FILTER (WHERE cod_pais = 'EU27_2020') AS ue_horas,
    max(tasa_empleo_15_64_pct) FILTER (WHERE cod_pais = 'ES') AS es_empleo,
    max(tasa_empleo_15_64_pct) FILTER (WHERE cod_pais = 'DE') AS de_empleo,
    max(tasa_empleo_15_64_pct) FILTER (WHERE cod_pais = 'EU27_2020') AS ue_empleo
FROM mother.productividad_paises
WHERE anio = (SELECT max(anio) FROM mother.productividad_paises WHERE cod_pais = 'ES' AND tasa_empleo_15_64_pct IS NOT NULL)
```

```sql hitos
SELECT
    max(pib_hab_indice_ue) FILTER (WHERE anio = 1995) AS pib_1995,
    max(pib_hab_indice_ue) FILTER (WHERE anio = 2006) AS pib_2006,
    max(pib_hab_indice_ue) FILTER (WHERE anio = 2013) AS pib_2013,
    max(productividad_hora_indice_ue) FILTER (WHERE anio = 1995) AS hora_1995
FROM mother.productividad_paises
WHERE cod_pais = 'ES'
```

```sql hitos_paises
SELECT
    max(pib_hab_indice_ue) FILTER (WHERE cod_pais = 'IT' AND anio = 1995) AS it_1995,
    max(pib_hab_indice_ue) FILTER (WHERE cod_pais = 'IT' AND anio = (SELECT max(anio) FROM mother.productividad_paises WHERE cod_pais = 'ES')) AS it_ult,
    max(pib_hab_indice_ue) FILTER (WHERE cod_pais = 'PT' AND anio = 1995) AS pt_1995,
    max(pib_hab_indice_ue) FILTER (WHERE cod_pais = 'PT' AND anio = (SELECT max(anio) FROM mother.productividad_paises WHERE cod_pais = 'ES')) AS pt_ult,
    max(clu_nominal_i2000) FILTER (WHERE cod_pais = 'ES' AND anio = 2008) AS clu_es_2008,
    max(clu_nominal_i2000) FILTER (WHERE cod_pais = 'ES' AND anio = 2016) AS clu_es_2016,
    max(clu_nominal_i2000) FILTER (WHERE cod_pais = 'DE' AND anio = 2008) AS clu_de_2008,
    max(clu_nominal_i2000) FILTER (WHERE cod_pais = 'DE' AND anio = 2016) AS clu_de_2016
FROM mother.productividad_paises
```

```sql comparativa_internacional
SELECT * FROM mother.internacional_ultimo
WHERE indicador_id IN ('pib_pc_ppa', 'tasa_empleo')
```

```sql convergencia
SELECT anio, pais, pib_hab_indice_ue
FROM mother.productividad_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql largo
SELECT anio, pais, espana_pct
FROM mother.productividad_largo
WHERE cod_pais IN ('DE', 'FR', 'IT', 'GB', 'US')
ORDER BY anio, pais
```

```sql largo_hitos
SELECT
    max(espana_pct) FILTER (WHERE anio = 1950 AND cod_pais = 'FR') AS fr_1950,
    max(espana_pct) FILTER (WHERE anio = 1975 AND cod_pais = 'FR') AS fr_1975,
    max(espana_pct) FILTER (WHERE anio = (SELECT max(anio) FROM mother.productividad_largo) AND cod_pais = 'FR') AS fr_ult,
    max(anio) AS anio_ult
FROM mother.productividad_largo
```

```sql brecha_ue
SELECT anio, factor, orden, contribucion_pp, brecha_pct
FROM mother.productividad_brecha
WHERE cod_pais_ref = 'EU27_2020'
ORDER BY anio, orden
```

```sql brecha_de
SELECT anio, factor, orden, contribucion_pp, brecha_pct
FROM mother.productividad_brecha
WHERE cod_pais_ref = 'DE'
ORDER BY anio, orden
```

```sql brecha_ult
SELECT
    cod_pais_ref,
    pais_ref,
    anio,
    max(brecha_pct) AS brecha_pct,
    max(contribucion_pp) FILTER (WHERE orden = 1) AS productividad,
    max(contribucion_pp) FILTER (WHERE orden = 2) AS horas,
    max(contribucion_pp) FILTER (WHERE orden = 3) AS empleo,
    max(contribucion_pp) FILTER (WHERE orden = 4) AS demografia
FROM mother.productividad_brecha
WHERE anio = (SELECT max(anio) FROM mother.productividad_brecha)
GROUP BY pais_ref, anio, cod_pais_ref
ORDER BY cod_pais_ref = 'EU27_2020' DESC, brecha_pct
```

```sql brecha_ue_ult
SELECT * FROM ${brecha_ult} WHERE cod_pais_ref = 'EU27_2020'
```

```sql brecha_de_ult
SELECT * FROM ${brecha_ult} WHERE cod_pais_ref = 'DE'
```

```sql hora_ue
SELECT anio, pais, productividad_hora_indice_ue
FROM mother.productividad_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql hora_eeuu
SELECT anio, pais, pib_hora_pct_eeuu
FROM mother.productividad_ocde
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'EU27_2020') AND anio >= 1995
ORDER BY anio, pais
```

```sql hora_eeuu_ult
SELECT anio, pib_hora_usd_ppa, pib_hora_pct_eeuu
FROM mother.productividad_ocde
WHERE cod_pais = 'ES' AND pib_hora_pct_eeuu IS NOT NULL
ORDER BY anio DESC
LIMIT 1
```

```sql hora_real
SELECT anio, pais, productividad_hora_real_i1995
FROM mother.productividad_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql periodos
WITH p AS (
    SELECT cod_pais, pais, anio, productividad_hora_real_i1995 AS v
    FROM mother.productividad_paises
    WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'IE', 'EU27_2020')
),
ult AS (SELECT max(anio) AS a FROM p WHERE cod_pais = 'ES' AND v IS NOT NULL)
SELECT
    pais,
    100 * (pow(max(v) FILTER (WHERE anio = 2007) / max(v) FILTER (WHERE anio = 1995), 1.0 / 12) - 1) AS p1995_2007,
    100 * (pow(max(v) FILTER (WHERE anio = 2019) / max(v) FILTER (WHERE anio = 2007), 1.0 / 12) - 1) AS p2007_2019,
    100 * (pow(max(v) FILTER (WHERE anio = (SELECT a FROM ult)) / max(v) FILTER (WHERE anio = 2019), 1.0 / ((SELECT a FROM ult) - 2019)) - 1) AS p2019_ult,
    max(v) FILTER (WHERE anio = (SELECT a FROM ult)) - 100 AS acumulado
FROM p
GROUP BY pais, cod_pais
ORDER BY acumulado DESC
```

```sql horas
SELECT anio, pais, horas_ocupado
FROM mother.productividad_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql empleo
SELECT anio, pais, tasa_empleo_15_64_pct
FROM mother.productividad_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND tasa_empleo_15_64_pct IS NOT NULL
ORDER BY anio, pais
```

```sql inversion
SELECT anio, pais, fbcf_pib_pct
FROM mother.productividad_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'EU27_2020')
ORDER BY anio, pais
```

```sql intangibles
SELECT anio, pais, propiedad_intelectual_pib_pct
FROM mother.productividad_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'EU27_2020')
ORDER BY anio, pais
```

```sql inversion_hitos
SELECT
    max(fbcf_pib_pct) FILTER (WHERE anio = 2007) AS fbcf_2007,
    max(fbcf_pib_pct) FILTER (WHERE anio = (SELECT max(anio) FROM mother.productividad_paises WHERE cod_pais = 'ES')) AS fbcf_ult,
    max(propiedad_intelectual_pib_pct) FILTER (WHERE anio = (SELECT max(anio) FROM mother.productividad_paises WHERE cod_pais = 'ES')) AS pi_ult
FROM mother.productividad_paises
WHERE cod_pais = 'ES'
```

```sql crecimiento_fuentes
WITH b AS (
    SELECT pais, cod_pais, anio, aporte_capital_pp, aporte_ptf_pp,
        CASE WHEN anio BETWEEN 1997 AND 2007 THEN '1997-2007'
             WHEN anio BETWEEN 2008 AND 2019 THEN '2008-2019'
             WHEN anio >= 2020 THEN 'desde 2020' END AS periodo
    FROM mother.productividad_ocde
    WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'US') AND aporte_capital_pp IS NOT NULL AND aporte_ptf_pp IS NOT NULL AND anio >= 1997
)
SELECT pais || ' ' || periodo AS pais_periodo, cod_pais, periodo, 'Más capital por hora' AS fuente, avg(aporte_capital_pp) AS aporte_pp
FROM b GROUP BY pais, cod_pais, periodo
UNION ALL
SELECT pais || ' ' || periodo, cod_pais, periodo, 'Productividad total de los factores', avg(aporte_ptf_pp)
FROM b GROUP BY pais, cod_pais, periodo
ORDER BY cod_pais, periodo, fuente
```

```sql salarios_es
SELECT anio, 'Productividad real por ocupado' AS serie, productividad_ocupado_real_i2000 AS indice FROM mother.productividad_paises WHERE cod_pais = 'ES' AND anio >= 2000
UNION ALL
SELECT anio, 'Remuneración por asalariado descontado el IPCA', remuneracion_real_i2000 FROM mother.productividad_paises WHERE cod_pais = 'ES' AND anio >= 2000
UNION ALL
SELECT anio, 'Remuneración por asalariado descontados los precios del PIB', remuneracion_deflactor_pib_i2000 FROM mother.productividad_paises WHERE cod_pais = 'ES' AND anio >= 2000
ORDER BY anio, serie
```

```sql salarios_paises
SELECT
    pais,
    anio,
    productividad_ocupado_real_i2000 - 100 AS productividad,
    remuneracion_real_i2000 - 100 AS salario_real,
    remuneracion_deflactor_pib_i2000 - 100 AS salario_producto,
    remuneracion_asalariado_eur_real,
    anio_base
FROM mother.productividad_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
  AND anio = (SELECT max(anio) FROM mother.productividad_paises WHERE cod_pais = 'ES' AND remuneracion_real_i2000 IS NOT NULL)
ORDER BY productividad DESC
```

```sql clu
SELECT anio, pais, clu_nominal_i2000
FROM mother.productividad_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'EU27_2020') AND anio >= 2000
ORDER BY anio, pais
```

```sql tamano
SELECT pais, tamano, orden, productividad_miles_eur, ocupados_pct, productividad_pct_total, anio
FROM mother.productividad_tamano_empresa
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT') AND tamano <> 'Total'
  AND anio = (SELECT max(anio) FROM mother.productividad_tamano_empresa WHERE cod_pais = 'ES')
ORDER BY orden, pais
```

```sql tamano_cruce
WITH t AS (
    SELECT cod_pais, tamano, productividad_miles_eur AS prod, ocupados_pct / 100 AS peso
    FROM mother.productividad_tamano_empresa
    WHERE cod_pais IN ('ES', 'DE') AND tamano <> 'Total'
      AND anio = (SELECT max(anio) FROM mother.productividad_tamano_empresa WHERE cod_pais = 'ES')
)
SELECT
    (SELECT max(anio) FROM mother.productividad_tamano_empresa WHERE cod_pais = 'ES') AS anio,
    sum(e.prod * e.peso) AS es_real,
    sum(e.prod * d.peso) AS es_con_estructura_de,
    sum(d.prod * d.peso) AS de_real,
    max(e.peso) FILTER (WHERE e.tamano = 'De 0 a 9') * 100 AS es_micro_pct,
    max(d.peso) FILTER (WHERE d.tamano = 'De 0 a 9') * 100 AS de_micro_pct,
    100 * (sum(e.prod * d.peso) - sum(e.prod * e.peso)) / (sum(d.prod * d.peso) - sum(e.prod * e.peso)) AS parte_estructura_pct
FROM t e
JOIN t d ON d.tamano = e.tamano AND d.cod_pais = 'DE'
WHERE e.cod_pais = 'ES'
```

```sql ccaa_ult
SELECT
    c.cod,
    c.nombre AS comunidad,
    t.ruta,
    c.anio,
    c.pib_hab_indice_espana,
    c.pib_hab_indice_ue,
    c.pib_hab_eur_real,
    c.anio_base,
    c.productividad_hora_indice_espana,
    c.horas_ocupado,
    c.tasa_empleo_15_64_pct,
    c.poblacion_15_64_pct,
    c.pib_hab_indice_ue - b.pib_hab_indice_ue AS cambio_ue_2000
FROM mother.productividad_ccaa c
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = c.cod
LEFT JOIN mother.productividad_ccaa b ON b.cod = c.cod AND b.anio = 2000
WHERE c.nivel = 'ccaa' AND c.anio = (SELECT max(anio) FROM mother.productividad_ccaa)
ORDER BY c.pib_hab_indice_espana DESC
```

```sql dispersion
SELECT
    anio,
    100 * stddev_pop(pib_hab_pps) / avg(pib_hab_pps) AS coef_variacion_pct,
    max(pib_hab_pps) / min(pib_hab_pps) AS max_min
FROM mother.productividad_ccaa
WHERE nivel = 'ccaa' AND cod NOT IN ('18', '19')
GROUP BY anio
ORDER BY anio
```

```sql ccaa_resumen
SELECT count(*) FILTER (WHERE cambio_ue_2000 < 0) AS pierden FROM ${ccaa_ult}
```

```sql ccaa_ue
SELECT anio, nombre, pib_hab_indice_ue
FROM mother.productividad_ccaa
WHERE cod IN ('00', '13', '16', '09', '01', '11', '10')
ORDER BY anio, nombre
```

```sql brecha_ccaa_ult
SELECT ccaa, factor, orden, contribucion_pp, brecha_pct, anio
FROM mother.productividad_brecha_ccaa
WHERE anio = (SELECT max(anio) FROM mother.productividad_brecha_ccaa)
ORDER BY brecha_pct DESC, orden
```

```sql lista_ccaa
SELECT DISTINCT cod_ccaa, ccaa FROM mother.productividad_brecha_ccaa ORDER BY ccaa
```

<Dropdown name=comunidad data={lista_ccaa} value=cod_ccaa label=ccaa title="Region" defaultValue="01" />

```sql brecha_ccaa_serie
SELECT anio, factor, orden, contribucion_pp, brecha_pct, ccaa
FROM mother.productividad_brecha_ccaa
WHERE cod_ccaa = '${inputs.comunidad.value}'
ORDER BY anio, orden
```

# 🧮 Productivity and convergence with Europe

Spain produces less per inhabitant than the European Union average and has not narrowed the gap in two decades. This page measures the gap in purchasing power standards (PPS, which corrects for prices not being the same in every country) and splits it into its parts: how much is produced per hour, how many hours each employed person works, how many people work and what share of the population is of working age.

<Grid cols=4>
    <KpiCard
        title="GDP per inhabitant vs the EU"
        value={ultimo[0]?.es_pib}
        formattedValue={formatNumber(ultimo[0]?.es_pib, 1)}
        period="EU-27 = 100, in PPS, {ultimo[0]?.anio}"
        source="Eurostat"
        sparklineData={es.filter(d => d.pib_hab_indice_ue != null).map(d => ({...d, y: d.pib_hab_indice_ue}))}
    />
    <KpiCard
        title="Productivity per hour vs the EU"
        value={ultimo[0]?.es_hora}
        formattedValue={formatNumber(ultimo[0]?.es_hora, 1)}
        period="GDP per hour worked, EU-27 = 100, {ultimo[0]?.anio}"
        source="Eurostat"
        sparklineData={es.filter(d => d.productividad_hora_indice_ue != null).map(d => ({...d, y: d.productividad_hora_indice_ue}))}
    />
    <KpiCard
        title="Real productivity per hour since 1995"
        value={ultimo[0]?.es_crec_hora}
        formattedValue="+{formatNumber(ultimo[0]?.es_crec_hora, 1)} %"
        period="EU-27: +{formatNumber(ultimo[0]?.ue_crec_hora, 1)} % · Germany: +{formatNumber(ultimo[0]?.de_crec_hora, 1)} %"
        source="Eurostat"
        sparklineData={es.filter(d => d.productividad_hora_real_i1995 != null).map(d => ({...d, y: d.productividad_hora_real_i1995}))}
    />
    <KpiCard
        title="Employment rate (15-64)"
        value={ultimo[0]?.es_empleo}
        formattedValue="{formatNumber(ultimo[0]?.es_empleo, 1)} %"
        period="employed per 100 people aged 15 to 64 · EU-27: {formatNumber(ultimo[0]?.ue_empleo, 1)} %"
        source="Eurostat"
        sparklineData={es.filter(d => d.tasa_empleo_15_64_pct != null).map(d => ({...d, y: d.tasa_empleo_15_64_pct}))}
    />
</Grid>

<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'pib_pc_ppa')} />
<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'tasa_empleo')} />

## Is Spain converging with Europe?

GDP per inhabitant in PPS with the EU-27 average = 100. Spain went from {formatNumber(hitos[0]?.pib_1995, 1)} in 1995 to {formatNumber(hitos[0]?.pib_2006, 1)} in 2006, fell to {formatNumber(hitos[0]?.pib_2013, 1)} in 2013 and in {ultimo[0]?.anio} stands at {formatNumber(ultimo[0]?.es_pib, 1)}: the same level as three decades ago. Over the same period Italy went from {formatNumber(hitos_paises[0]?.it_1995, 0)} to {formatNumber(hitos_paises[0]?.it_ult, 0)} and Portugal from {formatNumber(hitos_paises[0]?.pt_1995, 0)} to {formatNumber(hitos_paises[0]?.pt_ult, 0)}.

<LineChart
    data={convergencia}
    x=anio
    y=pib_hab_indice_ue
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="EU-27 = 100"
    startingAtZero={false}
    title="GDP per inhabitant in PPS (EU-27 = 100)"
>
    <ReferenceLine y=100 label="EU-27 average" color="#64748b" />
</LineChart>

A longer series, from the Maddison Project (2011 dollars at purchasing power parity), shows that the great convergence happened earlier: Spain's GDP per inhabitant went from {formatNumber(largo_hitos[0]?.fr_1950, 0)} % of France's in 1950 to {formatNumber(largo_hitos[0]?.fr_1975, 0)} % in 1975, and in {largo_hitos[0]?.anio_ult} it stands at {formatNumber(largo_hitos[0]?.fr_ult, 0)} %.

<LineChart
    data={largo.filter(d => d.anio >= 1900)}
    x=anio
    y=espana_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="Spain as % of the country"
    title="Spain's GDP per inhabitant as % of each country's (1900-{largo_hitos[0]?.anio_ult})"
>
    <ReferenceLine y=100 label="Same as Spain" color="#64748b" />
</LineChart>

<p class="text-xs text-gray-500"><em>Caveat: academic, unofficial source (Maddison Project Database, University of Groningen).</em></p>

## Why is it not converging? The four parts of GDP per inhabitant

GDP per inhabitant is the product of four factors: output per hour worked, the hours each employed person works, the share of the population aged 15 to 64 in work and the weight of that age group in the total. Own calculation based on Eurostat: each bar is what one factor contributes to the gap with the EU-27, in percentage points, and the four add up to the total gap ([method](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/productividad.md)).

In {brecha_ue_ult[0]?.anio}, Spain is {formatNumber(-brecha_ue_ult[0]?.brecha_pct, 1)} % below the EU-27. The employment rate takes away {formatNumber(-brecha_ue_ult[0]?.empleo, 1)} points and productivity per hour {formatNumber(-brecha_ue_ult[0]?.productividad, 1)}; hours per employed person add {formatNumber(brecha_ue_ult[0]?.horas, 1)} and demography (a larger working-age population than the average) {formatNumber(brecha_ue_ult[0]?.demografia, 1)}.

<BarChart
    data={brecha_ue}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="percentage points"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="Spain's GDP per inhabitant gap with the EU-27, by factor (points)"
/>

Against Germany the gap is larger, {formatNumber(-brecha_de_ult[0]?.brecha_pct, 1)} %. Here productivity per hour weighs more ({formatNumber(brecha_de_ult[0]?.productividad, 1)} points) and employment almost as much ({formatNumber(brecha_de_ult[0]?.empleo, 1)}); in Spain each employed person works more hours, which adds {formatNumber(brecha_de_ult[0]?.horas, 1)} points.

<BarChart
    data={brecha_de}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="percentage points"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="Spain's GDP per inhabitant gap with Germany, by factor (points)"
/>

<DataTable data={brecha_ult} rows=10>
    <Column id=pais_ref title="Compared with"/>
    <Column id=brecha_pct title="Total gap (%)" fmt='0.0' contentType=delta/>
    <Column id=productividad title="Productivity per hour" fmt='0.0' contentType=delta/>
    <Column id=horas title="Hours per employed person" fmt='0.0' contentType=delta/>
    <Column id=empleo title="Employment rate" fmt='0.0' contentType=delta/>
    <Column id=demografia title="Population 15-64" fmt='0.0' contentType=delta/>
</DataTable>

## Productivity per hour: the first factor

GDP per hour worked in PPS (EU-27 = 100). In 1995 Spain produced {formatNumber(hitos[0]?.hora_1995 - 100, 1)} % more per hour than the European average, because the EU-27 includes the eastern countries that were then far behind; in {ultimo[0]?.anio} it stands at {formatNumber(ultimo[0]?.es_hora, 1)}.

<LineChart
    data={hora_ue}
    x=anio
    y=productividad_hora_indice_ue
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="EU-27 = 100"
    startingAtZero={false}
    title="GDP per hour worked in PPS (EU-27 = 100)"
>
    <ReferenceLine y=100 label="EU-27 average" color="#64748b" />
</LineChart>

With the United States as the benchmark (OECD, dollars at purchasing power parity), Spain produces per hour {formatNumber(hora_eeuu_ult[0]?.pib_hora_pct_eeuu, 0)} % of what the United States does in {hora_eeuu_ult[0]?.anio}: {formatNumber(hora_eeuu_ult[0]?.pib_hora_usd_ppa, 0)} dollars per hour.

<LineChart
    data={hora_eeuu}
    x=anio
    y=pib_hora_pct_eeuu
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="United States = 100"
    startingAtZero={false}
    title="GDP per hour worked as % of the United States (PPP dollars)"
/>

The relative level depends on what the others do; growth depends only on each country. Real productivity per hour with 1995 = 100: since then it has grown {formatNumber(ultimo[0]?.es_crec_hora, 1)} % in Spain, compared with {formatNumber(ultimo[0]?.ue_crec_hora, 1)} % in the EU-27, {formatNumber(ultimo[0]?.de_crec_hora, 1)} % in Germany and {formatNumber(ultimo[0]?.it_crec_hora, 1)} % in Italy.

<LineChart
    data={hora_real}
    x=anio
    y=productividad_hora_real_i1995
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="1995 = 100"
    startingAtZero={false}
    title="Real productivity per hour worked (1995 = 100)"
/>

<DataTable data={periodos} rows=10>
    <Column id=pais title="Country"/>
    <Column id=p1995_2007 title="1995-2007 (% per year)" fmt='0.0'/>
    <Column id=p2007_2019 title="2007-2019 (% per year)" fmt='0.0'/>
    <Column id=p2019_ult title="Since 2019 (% per year)" fmt='0.0'/>
    <Column id=acumulado title="Cumulative since 1995 (%)" fmt='0.0'/>
</DataTable>

During the housing bubble (1995-2007) productivity per hour barely grew in Spain: employment rose mainly in construction and in services with low value added per hour. Between 2008 and 2013 it rose because mostly low-productivity jobs were destroyed, a composition effect that does not mean each worker produced more.

## Hours and employment: the second and third factors

In Spain each employed person works {formatNumber(ultimo[0]?.es_horas, 0)} hours a year, compared with an EU-27 average of {formatNumber(ultimo[0]?.ue_horas, 0)} and {formatNumber(ultimo[0]?.de_horas, 0)} in Germany, where part-time work is more widespread. More hours offset part of the lower productivity per hour.

<LineChart
    data={horas}
    x=anio
    y=horas_ocupado
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="hours per year"
    startingAtZero={false}
    title="Hours worked per year per employed person"
/>

Against the EU-27, the factor that weighs most is employment. Employed people per 100 people aged 15 to 64: {formatNumber(ultimo[0]?.es_empleo, 1)} in Spain, {formatNumber(ultimo[0]?.ue_empleo, 1)} in the EU-27 and {formatNumber(ultimo[0]?.de_empleo, 1)} in Germany. It is a national accounts ratio (employed people of any age divided by the population aged 15 to 64), not the Labour Force Survey employment rate, which is on the [unemployment and employment](/en/economia/paro) page.

<LineChart
    data={empleo}
    x=anio
    y=tasa_empleo_15_64_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of the population aged 15 to 64"
    startingAtZero={false}
    title="Employed people per 100 people aged 15 to 64"
/>

## Capital and intangibles

Productivity per hour rises when each worker has more capital (machines, buildings, software) or when what exists is used better: total factor productivity, which captures technology, organisation and the allocation of resources. Spain's investment in fixed capital reached {formatNumber(inversion_hitos[0]?.fbcf_2007, 1)} % of GDP in 2007, mostly in housing, and now stands at {formatNumber(inversion_hitos[0]?.fbcf_ult, 1)} %.

<LineChart
    data={inversion}
    x=anio
    y=fbcf_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of GDP"
    startingAtZero={false}
    title="Gross fixed capital formation (% of GDP)"
/>

Investment in intellectual property (R&D, software, databases) is the kind most associated with productivity gains. In Spain it is {formatNumber(inversion_hitos[0]?.pi_ult, 1)} % of GDP. R&D spending by sector and region is on the [businesses](/en/economia/empresas) page.

<LineChart
    data={intangibles}
    x=anio
    y=propiedad_intelectual_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of GDP"
    title="Investment in intellectual property products (% of GDP)"
/>

The OECD splits the annual growth of productivity per hour into two parts: the part that comes from having more capital per hour and total factor productivity (TFP). Annual average for each period, in percentage points. In Spain, between 1997 and 2007 TFP subtracted {formatNumber(-crecimiento_fuentes.find(d => d.cod_pais === 'ES' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)} points a year, while in Germany it added {formatNumber(crecimiento_fuentes.find(d => d.cod_pais === 'DE' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)} and in the United States {formatNumber(crecimiento_fuentes.find(d => d.cod_pais === 'US' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)}: there was investment, but no gain in efficiency.

<BarChart
    data={crecimiento_fuentes}
    x=pais_periodo
    y=aporte_pp
    series=fuente
    type=stacked
    sort=false
    swapXY=true
    yFmt='0.00'
    colorPalette={['#64748b', '#1d4ed8']}
    title="Sources of growth in productivity per hour (points per year)"
/>

## Have wages and productivity decoupled?

Indices with 2000 = 100 for Spain. Real productivity per employed person and compensation per employee (wages plus employer social contributions) adjusted for inflation in two ways: with consumer prices (HICP), what the earner gains in purchasing power, and with GDP prices, what it costs the employer in terms of what is produced. If the second grows less than productivity, the share of income going to wages falls. Between 2000 and {salarios_paises[0]?.anio}, Spain's real productivity per employed person grew {formatNumber(salarios_paises.find(d => d.pais === 'España')?.productividad, 1)} %; compensation per employee grew {formatNumber(salarios_paises.find(d => d.pais === 'España')?.salario_producto, 1)} % with GDP prices and {formatNumber(salarios_paises.find(d => d.pais === 'España')?.salario_real, 1)} % with consumer prices.

<LineChart
    data={salarios_es}
    x=anio
    y=indice
    series=serie
    xFmt='0'
    yFmt='0'
    yAxisTitle="2000 = 100"
    startingAtZero={false}
    colorPalette={['#1d4ed8', '#dc2626', '#f59e0b']}
    title="Spain: productivity and real wages (2000 = 100)"
/>

<DataTable data={salarios_paises} rows=10>
    <Column id=pais title="Country"/>
    <Column id=productividad title="Real productivity per employed person since 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=salario_real title="Real compensation (HICP) since 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=salario_producto title="Compensation at GDP prices since 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=remuneracion_asalariado_eur_real title="Compensation per employee (constant €)" fmt='#,##0'/>
</DataTable>

Unit labour cost measures what it costs in wages to produce one unit of GDP. If it rises more than in trading partners, price competitiveness is lost. With 2000 = 100, Spain's fell from {formatNumber(hitos_paises[0]?.clu_es_2008, 0)} in 2008 to {formatNumber(hitos_paises[0]?.clu_es_2016, 0)} in 2016, while Germany's rose from {formatNumber(hitos_paises[0]?.clu_de_2008, 0)} to {formatNumber(hitos_paises[0]?.clu_de_2016, 0)}.

<LineChart
    data={clu}
    x=anio
    y=clu_nominal_i2000
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="2000 = 100"
    startingAtZero={false}
    title="Nominal unit labour cost (2000 = 100)"
/>

## Firm size

Value added per person employed by size of firm, in industry, construction and market services (excluding finance), in {tamano[0]?.anio}, thousands of euros of that year. In every country large firms produce more per worker; Spain's difference is that it has more employment in micro-firms: {formatNumber(tamano_cruce[0]?.es_micro_pct, 1)} % of those employed work in firms with fewer than 10 people, compared with {formatNumber(tamano_cruce[0]?.de_micro_pct, 1)} % in Germany.

<BarChart
    data={tamano}
    x=tamano
    y=productividad_miles_eur
    series=pais
    type=grouped
    sort=false
    yFmt='#,##0.0'
    yAxisTitle="thousand euros per employed person"
    title="Apparent labour productivity by firm size, {tamano[0]?.anio} (thousand euros)"
/>

<BarChart
    data={tamano}
    x=tamano
    y=ocupados_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% of those employed"
    title="Distribution of employment by firm size, {tamano[0]?.anio} (%)"
/>

Own calculation: if Spain had Germany's distribution of employment by firm size, with Spanish productivity in each size class, value added per employed person would go from {formatNumber(tamano_cruce[0]?.es_real, 1)} to {formatNumber(tamano_cruce[0]?.es_con_estructura_de, 1)} thousand euros. That would close {formatNumber(tamano_cruce[0]?.parte_estructura_pct, 0)} % of the distance to Germany ({formatNumber(tamano_cruce[0]?.de_real, 1)} thousand euros); the rest is because each firm size is less productive in Spain.

## By region

GDP per inhabitant in PPS of each region in {ccaa_ult[0]?.anio}, as % of the Spanish average. {ccaa_ult[0]?.comunidad} tops the list with {formatNumber(ccaa_ult[0]?.pib_hab_indice_espana, 0)} and {ccaa_ult.slice(-1)[0]?.comunidad} closes it with {formatNumber(ccaa_ult.slice(-1)[0]?.pib_hab_indice_espana, 0)}. Every day Madrid receives workers who live in Castilla-La Mancha and Castilla y León, which raises its GDP per inhabitant.

<MapaEspana
    data={ccaa_ult}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="pib_hab_indice_espana"
    valueFmt='0'
    link="ruta"
    colorPalette={['#fef3c7', '#f59e0b', '#92400e']}
    height={440}
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'pib_hab_indice_espana', title: 'Spain = 100', fmt: '0.0'},
        {id: 'pib_hab_indice_ue', title: 'EU-27 = 100', fmt: '0'},
        {id: 'pib_hab_eur_real', title: 'GDP per inhabitant (constant €)', fmt: '#,##0'}
    ]}
/>

<DataTable data={ccaa_ult} rows=20>
    <Column id=comunidad title="Region"/>
    <Column id=pib_hab_indice_espana title="GDP/inh. (Spain = 100)" fmt='0.0'/>
    <Column id=pib_hab_indice_ue title="GDP/inh. (EU-27 = 100)" fmt='0'/>
    <Column id=cambio_ue_2000 title="Change vs the EU since 2000 (points)" fmt='0' contentType=delta/>
    <Column id=pib_hab_eur_real title="GDP/inh. (constant €)" fmt='#,##0'/>
    <Column id=productividad_hora_indice_espana title="Productivity per hour (Spain = 100)" fmt='0.0'/>
    <Column id=tasa_empleo_15_64_pct title="Employment rate 15-64 (%)" fmt='0.0'/>
    <Column id=horas_ocupado title="Hours per employed person" fmt='#,##0'/>
</DataTable>

Compared with the EU-27, {ccaa_resumen[0]?.pierden} of the 19 autonomous communities and cities have a lower index in {ccaa_ult[0]?.anio} than in 2000. Among themselves, the distance has barely narrowed: the dispersion of GDP per inhabitant (coefficient of variation, excluding Ceuta and Melilla) was {formatNumber(dispersion[0]?.coef_variacion_pct, 1)} % in 2000 and is {formatNumber(dispersion.slice(-1)[0]?.coef_variacion_pct, 1)} % in {dispersion.slice(-1)[0]?.anio}; it fell until 2008 and rose again with the crisis.

<LineChart
    data={ccaa_ue}
    echartsOptions={{ eventos: { gobiernos: false } }}
    x=anio
    y=pib_hab_indice_ue
    series=nombre
    xFmt='0'
    yFmt='0'
    yAxisTitle="EU-27 = 100"
    startingAtZero={false}
    title="GDP per inhabitant in PPS by region (EU-27 = 100)"
>
    <ReferenceLine y=100 label="EU-27 average" color="#64748b" />
</LineChart>

<LineChart
    data={dispersion}
    echartsOptions={{ eventos: { gobiernos: false } }}
    x=anio
    y=coef_variacion_pct
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="coefficient of variation (%)"
    startingAtZero={false}
    title="Dispersion of GDP per inhabitant across regions"
/>

### Why each region is above or below the average

The same four-factor decomposition, now for each region against the Spanish average (own calculation based on Eurostat). In the Basque Country productivity per hour weighs most; in Madrid, the employment rate; in Andalusia and the Canary Islands both employment and productivity pull down.

<BarChart
    data={brecha_ccaa_ult}
    echartsOptions={{ eventos: { gobiernos: false } }}
    x=ccaa
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    swapXY=true
    yFmt='0.0'
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="GDP per inhabitant gap with the Spanish average by factor, {brecha_ccaa_ult[0]?.anio} (points)"
/>

Choose a region to see how its gap with the Spanish average has evolved and which factors it comes from.

<BarChart
    data={brecha_ccaa_serie}
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="percentage points"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="{brecha_ccaa_serie[0]?.ccaa}: gap with the Spanish average by factor (points)"
/>

---

**Sources:** Eurostat, national accounts: [nama_10_lp_ulc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_lp_ulc/default/table) (productivity, hours, employment, unit labour costs, compensation), [nama_10_pc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_pc/default/table) (GDP per inhabitant in PPS), [nama_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10_gdp/default/table) (GDP, gross fixed capital formation, deflator) and [nama_10_an6](https://ec.europa.eu/eurostat/databrowser/view/nama_10_an6/default/table) (investment by type of asset); demography: [demo_pjanind](https://ec.europa.eu/eurostat/databrowser/view/demo_pjanind/default/table) and [demo_r_pjanaggr3](https://ec.europa.eu/eurostat/databrowser/view/demo_r_pjanaggr3/default/table); regional accounts: [nama_10r_2gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_2gdp/default/table), [nama_10r_2emhrw](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_2emhrw/default/table), [nama_10r_3empers](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_3empers/default/table) and [nama_10r_3popgdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_3popgdp/default/table) (compiled by Eurostat from INE's Regional Accounts); structural business statistics: [sbs_sc_ovw](https://ec.europa.eu/eurostat/databrowser/view/sbs_sc_ovw/default/table). [OECD Productivity Database](https://data-explorer.oecd.org/vis?df[ds]=dsDisseminateFinalDMZ&df[id]=DSD_PDB%40DF_PDB&df[ag]=OECD.SDD.TPS) (productivity in PPP dollars and growth accounting). [Maddison Project Database 2023](https://www.rug.nl/ggdc/historicaldevelopment/maddison/releases/maddison-project-database-2023) (University of Groningen, CC BY 4.0; academic, unofficial source).

**Notes:** figures in PPS are for comparing countries and regions in the same year; each country's change over time is measured with real (volume) productivity. The employment rate on this page divides national accounts employment (all ages, including non-residents working in the country) by the population aged 15 to 64. For regions, employment is counted by place of work and population by residence. The gap decomposition and the firm-size calculation are our own; the method, formulas and limitations are in [docs/elaboracion-propia/productividad.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/productividad.md). Constant euros use each country's HICP (Eurostat) or Spain's CPI (INE).
