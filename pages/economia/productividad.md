---
title: Productividad y convergencia con Europa
description: "Por qué el PIB por habitante de España no alcanza la media de la UE: productividad por hora, horas trabajadas, empleo, inversión, salarios, tamaño de empresa y comunidades autónomas, con una descomposición propia de la brecha."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import Comparativa from '../../../../../../src/lib/components/Comparativa.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

<Dropdown name=comunidad data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunidad" defaultValue="01" />

```sql brecha_ccaa_serie
SELECT anio, factor, orden, contribucion_pp, brecha_pct, ccaa
FROM mother.productividad_brecha_ccaa
WHERE cod_ccaa = '${inputs.comunidad.value}'
ORDER BY anio, orden
```

# 🧮 Productividad y convergencia con Europa

España produce por habitante menos que la media de la Unión Europea y no recorta la distancia desde hace dos décadas. Esta página mide la brecha en paridad de poder de compra (PPS, que corrige que los precios no son iguales en todos los países) y la separa en sus piezas: cuánto se produce por hora, cuántas horas trabaja cada ocupado, cuánta gente trabaja y qué parte de la población está en edad de hacerlo.

<Grid cols=4>
    <KpiCard
        title="PIB por habitante frente a la UE"
        value={ultimo[0]?.es_pib}
        formattedValue={formatNumber(ultimo[0]?.es_pib, 1)}
        period="UE-27 = 100, en PPS, {ultimo[0]?.anio}"
        source="Eurostat"
        sparklineData={es.filter(d => d.pib_hab_indice_ue != null).map(d => ({...d, y: d.pib_hab_indice_ue}))}
    />
    <KpiCard
        title="Productividad por hora frente a la UE"
        value={ultimo[0]?.es_hora}
        formattedValue={formatNumber(ultimo[0]?.es_hora, 1)}
        period="PIB por hora trabajada, UE-27 = 100, {ultimo[0]?.anio}"
        source="Eurostat"
        sparklineData={es.filter(d => d.productividad_hora_indice_ue != null).map(d => ({...d, y: d.productividad_hora_indice_ue}))}
    />
    <KpiCard
        title="Productividad real por hora desde 1995"
        value={ultimo[0]?.es_crec_hora}
        formattedValue="+{formatNumber(ultimo[0]?.es_crec_hora, 1)} %"
        period="UE-27: +{formatNumber(ultimo[0]?.ue_crec_hora, 1)} % · Alemania: +{formatNumber(ultimo[0]?.de_crec_hora, 1)} %"
        source="Eurostat"
        sparklineData={es.filter(d => d.productividad_hora_real_i1995 != null).map(d => ({...d, y: d.productividad_hora_real_i1995}))}
    />
    <KpiCard
        title="Tasa de empleo (15-64)"
        value={ultimo[0]?.es_empleo}
        formattedValue="{formatNumber(ultimo[0]?.es_empleo, 1)} %"
        period="ocupados por 100 personas de 15 a 64 años · UE-27: {formatNumber(ultimo[0]?.ue_empleo, 1)} %"
        source="Eurostat"
        sparklineData={es.filter(d => d.tasa_empleo_15_64_pct != null).map(d => ({...d, y: d.tasa_empleo_15_64_pct}))}
    />
</Grid>

<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'pib_pc_ppa')} />
<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'tasa_empleo')} />

## ¿Converge España con Europa?

PIB por habitante en PPS con la media de la UE-27 = 100. España pasó de {formatNumber(hitos[0]?.pib_1995, 1)} en 1995 a {formatNumber(hitos[0]?.pib_2006, 1)} en 2006, cayó a {formatNumber(hitos[0]?.pib_2013, 1)} en 2013 y en {ultimo[0]?.anio} está en {formatNumber(ultimo[0]?.es_pib, 1)}: el mismo nivel que hace tres décadas. En el mismo periodo Italia ha pasado de {formatNumber(hitos_paises[0]?.it_1995, 0)} a {formatNumber(hitos_paises[0]?.it_ult, 0)} y Portugal, de {formatNumber(hitos_paises[0]?.pt_1995, 0)} a {formatNumber(hitos_paises[0]?.pt_ult, 0)}.

<LineChart
    data={convergencia}
    x=anio
    y=pib_hab_indice_ue
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="UE-27 = 100"
    startingAtZero={false}
    title="PIB por habitante en PPS (UE-27 = 100)"
>
    <ReferenceLine y=100 label="Media UE-27" color="#64748b" />
</LineChart>

Con una serie más larga, la del Maddison Project (dólares de 2011 a paridad de poder adquisitivo), se ve que la gran convergencia ocurrió antes: el PIB por habitante de España pasó del {formatNumber(largo_hitos[0]?.fr_1950, 0)} % del francés en 1950 al {formatNumber(largo_hitos[0]?.fr_1975, 0)} % en 1975, y en {largo_hitos[0]?.anio_ult} está en el {formatNumber(largo_hitos[0]?.fr_ult, 0)} %.

<LineChart
    data={largo.filter(d => d.anio >= 1900)}
    x=anio
    y=espana_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="España en % del país"
    title="PIB por habitante de España en % del de cada país (1900-{largo_hitos[0]?.anio_ult})"
>
    <ReferenceLine y=100 label="Igual que España" color="#64748b" />
</LineChart>

<p class="text-xs text-gray-500"><em>Aviso: fuente académica, no oficial (Maddison Project Database, Universidad de Groningen).</em></p>

## ¿Por qué no converge? Las cuatro piezas del PIB por habitante

El PIB por habitante es el producto de cuatro factores: lo que se produce por hora trabajada, las horas que trabaja cada ocupado, la parte de la población de 15 a 64 años que tiene empleo y el peso de ese grupo de edad en el total. Elaboración propia a partir de Eurostat: cada barra es lo que aporta un factor a la diferencia con la UE-27, en puntos porcentuales, y la suma de las cuatro es la brecha total ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/productividad.md)).

En {brecha_ue_ult[0]?.anio}, España está un {formatNumber(-brecha_ue_ult[0]?.brecha_pct, 1)} % por debajo de la UE-27. La tasa de empleo resta {formatNumber(-brecha_ue_ult[0]?.empleo, 1)} puntos y la productividad por hora {formatNumber(-brecha_ue_ult[0]?.productividad, 1)}; las horas por ocupado suman {formatNumber(brecha_ue_ult[0]?.horas, 1)} y la demografía (más población en edad de trabajar que la media) {formatNumber(brecha_ue_ult[0]?.demografia, 1)}.

<BarChart
    data={brecha_ue}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="puntos porcentuales"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="Brecha de PIB por habitante de España con la UE-27, por factor (puntos)"
/>

Frente a Alemania la brecha es mayor, del {formatNumber(-brecha_de_ult[0]?.brecha_pct, 1)} %. Aquí pesa más la productividad por hora ({formatNumber(brecha_de_ult[0]?.productividad, 1)} puntos) y casi lo mismo el empleo ({formatNumber(brecha_de_ult[0]?.empleo, 1)}); en España se trabajan más horas por ocupado, lo que suma {formatNumber(brecha_de_ult[0]?.horas, 1)} puntos.

<BarChart
    data={brecha_de}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="puntos porcentuales"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="Brecha de PIB por habitante de España con Alemania, por factor (puntos)"
/>

<DataTable data={brecha_ult} rows=10>
    <Column id=pais_ref title="Frente a"/>
    <Column id=brecha_pct title="Brecha total (%)" fmt='0.0' contentType=delta/>
    <Column id=productividad title="Productividad por hora" fmt='0.0' contentType=delta/>
    <Column id=horas title="Horas por ocupado" fmt='0.0' contentType=delta/>
    <Column id=empleo title="Tasa de empleo" fmt='0.0' contentType=delta/>
    <Column id=demografia title="Población 15-64" fmt='0.0' contentType=delta/>
</DataTable>

## Productividad por hora: el primer factor

PIB por hora trabajada en PPS (UE-27 = 100). En 1995 España producía por hora un {formatNumber(hitos[0]?.hora_1995 - 100, 1)} % más que la media europea, porque la UE-27 incluye a los países del este que entonces estaban muy por detrás; en {ultimo[0]?.anio} está en {formatNumber(ultimo[0]?.es_hora, 1)}.

<LineChart
    data={hora_ue}
    x=anio
    y=productividad_hora_indice_ue
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="UE-27 = 100"
    startingAtZero={false}
    title="PIB por hora trabajada en PPS (UE-27 = 100)"
>
    <ReferenceLine y=100 label="Media UE-27" color="#64748b" />
</LineChart>

Con Estados Unidos como referencia (OCDE, dólares a paridad de poder adquisitivo), España produce por hora el {formatNumber(hora_eeuu_ult[0]?.pib_hora_pct_eeuu, 0)} % que Estados Unidos en {hora_eeuu_ult[0]?.anio}: {formatNumber(hora_eeuu_ult[0]?.pib_hora_usd_ppa, 0)} dólares por hora.

<LineChart
    data={hora_eeuu}
    x=anio
    y=pib_hora_pct_eeuu
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="Estados Unidos = 100"
    startingAtZero={false}
    title="PIB por hora trabajada en % del de Estados Unidos (dólares PPA)"
/>

El nivel relativo depende de lo que hagan los demás; el crecimiento, solo de cada país. Productividad real por hora con 1995 = 100: desde entonces ha crecido un {formatNumber(ultimo[0]?.es_crec_hora, 1)} % en España, frente al {formatNumber(ultimo[0]?.ue_crec_hora, 1)} % de la UE-27, el {formatNumber(ultimo[0]?.de_crec_hora, 1)} % de Alemania y el {formatNumber(ultimo[0]?.it_crec_hora, 1)} % de Italia.

<LineChart
    data={hora_real}
    x=anio
    y=productividad_hora_real_i1995
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="1995 = 100"
    startingAtZero={false}
    title="Productividad real por hora trabajada (1995 = 100)"
/>

<DataTable data={periodos} rows=10>
    <Column id=pais title="País"/>
    <Column id=p1995_2007 title="1995-2007 (% anual)" fmt='0.0'/>
    <Column id=p2007_2019 title="2007-2019 (% anual)" fmt='0.0'/>
    <Column id=p2019_ult title="Desde 2019 (% anual)" fmt='0.0'/>
    <Column id=acumulado title="Acumulado desde 1995 (%)" fmt='0.0'/>
</DataTable>

En la burbuja inmobiliaria (1995-2007) la productividad por hora apenas creció en España: el empleo aumentó sobre todo en construcción y servicios de poco valor añadido por hora. Entre 2008 y 2013 subió porque se destruyeron sobre todo empleos de baja productividad, un efecto de composición que no refleja que cada trabajador produjera más.

## Horas y empleo: el segundo y el tercer factor

En España cada ocupado trabaja {formatNumber(ultimo[0]?.es_horas, 0)} horas al año, frente a {formatNumber(ultimo[0]?.ue_horas, 0)} de media en la UE-27 y {formatNumber(ultimo[0]?.de_horas, 0)} en Alemania, donde el trabajo a tiempo parcial está más extendido. Más horas compensan parte de la menor productividad por hora.

<LineChart
    data={horas}
    x=anio
    y=horas_ocupado
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="horas al año"
    startingAtZero={false}
    title="Horas trabajadas al año por ocupado"
/>

Frente a la UE-27, el factor que más pesa es el empleo. Ocupados por cada 100 personas de 15 a 64 años: {formatNumber(ultimo[0]?.es_empleo, 1)} en España, {formatNumber(ultimo[0]?.ue_empleo, 1)} en la UE-27 y {formatNumber(ultimo[0]?.de_empleo, 1)} en Alemania. Es un cociente de la contabilidad nacional (ocupados de cualquier edad entre la población de 15 a 64 años), no la tasa de empleo de la EPA, que está en la página de [paro y empleo](/economia/paro).

<LineChart
    data={empleo}
    x=anio
    y=tasa_empleo_15_64_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de la población de 15 a 64 años"
    startingAtZero={false}
    title="Ocupados por 100 personas de 15 a 64 años"
/>

## Capital e intangibles

La productividad por hora sube cuando cada trabajador dispone de más capital (máquinas, edificios, programas informáticos) o cuando se usa mejor lo que hay: la productividad total de los factores, que recoge la tecnología, la organización y la asignación de recursos. La inversión en capital fijo de España llegó al {formatNumber(inversion_hitos[0]?.fbcf_2007, 1)} % del PIB en 2007, sobre todo en vivienda, y está en el {formatNumber(inversion_hitos[0]?.fbcf_ult, 1)} %.

<LineChart
    data={inversion}
    x=anio
    y=fbcf_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    startingAtZero={false}
    title="Formación bruta de capital fijo (% del PIB)"
/>

La inversión en propiedad intelectual (I+D, programas informáticos, bases de datos) es la que más se asocia al aumento de la productividad. En España es el {formatNumber(inversion_hitos[0]?.pi_ult, 1)} % del PIB. El gasto en I+D por sectores y comunidades está en la página de [empresas](/economia/empresas).

<LineChart
    data={intangibles}
    x=anio
    y=propiedad_intelectual_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    title="Inversión en productos de la propiedad intelectual (% del PIB)"
/>

La OCDE separa el crecimiento anual de la productividad por hora en dos partes: la que viene de tener más capital por hora y la productividad total de los factores (PTF). Media anual de cada periodo, en puntos porcentuales. En España, entre 1997 y 2007 la PTF restó {formatNumber(-crecimiento_fuentes.find(d => d.cod_pais === 'ES' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)} puntos al año, mientras en Alemania sumaba {formatNumber(crecimiento_fuentes.find(d => d.cod_pais === 'DE' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)} y en Estados Unidos {formatNumber(crecimiento_fuentes.find(d => d.cod_pais === 'US' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)}: se invirtió, pero sin ganar eficiencia.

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
    title="Fuentes del crecimiento de la productividad por hora (puntos al año)"
/>

## ¿Se han desacoplado salarios y productividad?

Índices con 2000 = 100 para España. La productividad real por ocupado y la remuneración por asalariado (sueldo y cotizaciones a cargo de la empresa) descontada la inflación de dos maneras: con los precios de consumo (IPCA), lo que gana en poder de compra quien cobra, y con los precios del PIB, lo que cuesta a la empresa en términos de lo que produce. Si la segunda crece menos que la productividad, la parte de la renta que va a los salarios baja. Entre 2000 y {salarios_paises[0]?.anio}, la productividad real por ocupado de España creció un {formatNumber(salarios_paises.find(d => d.pais === 'España')?.productividad, 1)} %; la remuneración por asalariado, un {formatNumber(salarios_paises.find(d => d.pais === 'España')?.salario_producto, 1)} % con los precios del PIB y un {formatNumber(salarios_paises.find(d => d.pais === 'España')?.salario_real, 1)} % con los de consumo.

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
    title="España: productividad y salario real (2000 = 100)"
/>

<DataTable data={salarios_paises} rows=10>
    <Column id=pais title="País"/>
    <Column id=productividad title="Productividad real por ocupado desde 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=salario_real title="Remuneración real (IPCA) desde 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=salario_producto title="Remuneración con precios del PIB desde 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=remuneracion_asalariado_eur_real title="Remuneración por asalariado (€ constantes)" fmt='#,##0'/>
</DataTable>

El coste laboral unitario mide lo que cuesta en salarios producir una unidad de PIB. Si sube más que en los socios comerciales, se pierde competitividad en precios. Con 2000 = 100, el de España bajó de {formatNumber(hitos_paises[0]?.clu_es_2008, 0)} en 2008 a {formatNumber(hitos_paises[0]?.clu_es_2016, 0)} en 2016, mientras el de Alemania subía de {formatNumber(hitos_paises[0]?.clu_de_2008, 0)} a {formatNumber(hitos_paises[0]?.clu_de_2016, 0)}.

<LineChart
    data={clu}
    x=anio
    y=clu_nominal_i2000
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="2000 = 100"
    startingAtZero={false}
    title="Coste laboral unitario nominal (2000 = 100)"
/>

## Tamaño de empresa

Valor añadido por persona ocupada según el tamaño de la empresa, en la industria, la construcción y los servicios de mercado (sin finanzas), en {tamano[0]?.anio}, miles de euros de ese año. En todos los países las empresas grandes producen más por trabajador; la diferencia de España es que tiene más empleo en microempresas: el {formatNumber(tamano_cruce[0]?.es_micro_pct, 1)} % de los ocupados trabaja en empresas de menos de 10 personas, frente al {formatNumber(tamano_cruce[0]?.de_micro_pct, 1)} % de Alemania.

<BarChart
    data={tamano}
    x=tamano
    y=productividad_miles_eur
    series=pais
    type=grouped
    sort=false
    yFmt='#,##0.0'
    yAxisTitle="miles de euros por ocupado"
    title="Productividad aparente del trabajo por tamaño de empresa, {tamano[0]?.anio} (miles de euros)"
/>

<BarChart
    data={tamano}
    x=tamano
    y=ocupados_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% de los ocupados"
    title="Reparto del empleo por tamaño de empresa, {tamano[0]?.anio} (%)"
/>

Elaboración propia: si España tuviera el reparto del empleo por tamaños de Alemania, con la productividad española de cada tamaño, el valor añadido por ocupado pasaría de {formatNumber(tamano_cruce[0]?.es_real, 1)} a {formatNumber(tamano_cruce[0]?.es_con_estructura_de, 1)} miles de euros. Eso cubriría el {formatNumber(tamano_cruce[0]?.parte_estructura_pct, 0)} % de la distancia con Alemania ({formatNumber(tamano_cruce[0]?.de_real, 1)} miles de euros); el resto se debe a que cada tamaño de empresa es menos productivo en España.

## Por comunidad autónoma

PIB por habitante en PPS de cada comunidad en {ccaa_ult[0]?.anio}, en % de la media española. {ccaa_ult[0]?.comunidad} encabeza la lista con {formatNumber(ccaa_ult[0]?.pib_hab_indice_espana, 0)} y {ccaa_ult.slice(-1)[0]?.comunidad} la cierra con {formatNumber(ccaa_ult.slice(-1)[0]?.pib_hab_indice_espana, 0)}. Madrid recibe cada día trabajadores que viven en Castilla-La Mancha y Castilla y León, lo que eleva su PIB por habitante.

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
        {id: 'pib_hab_indice_espana', title: 'España = 100', fmt: '0.0'},
        {id: 'pib_hab_indice_ue', title: 'UE-27 = 100', fmt: '0'},
        {id: 'pib_hab_eur_real', title: 'PIB por habitante (€ constantes)', fmt: '#,##0'}
    ]}
/>

<DataTable data={ccaa_ult} rows=20>
    <Column id=comunidad title="Comunidad"/>
    <Column id=pib_hab_indice_espana title="PIB/hab. (España = 100)" fmt='0.0'/>
    <Column id=pib_hab_indice_ue title="PIB/hab. (UE-27 = 100)" fmt='0'/>
    <Column id=cambio_ue_2000 title="Cambio frente a la UE desde 2000 (puntos)" fmt='0' contentType=delta/>
    <Column id=pib_hab_eur_real title="PIB/hab. (€ constantes)" fmt='#,##0'/>
    <Column id=productividad_hora_indice_espana title="Productividad por hora (España = 100)" fmt='0.0'/>
    <Column id=tasa_empleo_15_64_pct title="Tasa de empleo 15-64 (%)" fmt='0.0'/>
    <Column id=horas_ocupado title="Horas por ocupado" fmt='#,##0'/>
</DataTable>

Frente a la UE-27, {ccaa_resumen[0]?.pierden} de las 19 comunidades y ciudades autónomas tienen en {ccaa_ult[0]?.anio} un índice más bajo que en 2000. Entre ellas, la distancia apenas se ha reducido: la dispersión del PIB por habitante (coeficiente de variación, sin Ceuta ni Melilla) era del {formatNumber(dispersion[0]?.coef_variacion_pct, 1)} % en 2000 y es del {formatNumber(dispersion.slice(-1)[0]?.coef_variacion_pct, 1)} % en {dispersion.slice(-1)[0]?.anio}; bajó hasta 2008 y volvió a subir con la crisis.

<LineChart
    data={ccaa_ue}
    echartsOptions={{ eventos: { gobiernos: false } }}
    x=anio
    y=pib_hab_indice_ue
    series=nombre
    xFmt='0'
    yFmt='0'
    yAxisTitle="UE-27 = 100"
    startingAtZero={false}
    title="PIB por habitante en PPS por comunidad (UE-27 = 100)"
>
    <ReferenceLine y=100 label="Media UE-27" color="#64748b" />
</LineChart>

<LineChart
    data={dispersion}
    echartsOptions={{ eventos: { gobiernos: false } }}
    x=anio
    y=coef_variacion_pct
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="coeficiente de variación (%)"
    startingAtZero={false}
    title="Dispersión del PIB por habitante entre comunidades"
/>

### Por qué cada comunidad está por encima o por debajo de la media

La misma descomposición en cuatro factores, ahora de cada comunidad frente a la media española (elaboración propia a partir de Eurostat). En el País Vasco pesa sobre todo la productividad por hora; en Madrid, la tasa de empleo; en Andalucía y Canarias restan tanto el empleo como la productividad.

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
    title="Diferencia de PIB por habitante con la media de España por factor, {brecha_ccaa_ult[0]?.anio} (puntos)"
/>

Elige una comunidad para ver la evolución de su diferencia con la media española y de qué factores viene.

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
    yAxisTitle="puntos porcentuales"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="{brecha_ccaa_serie[0]?.ccaa}: diferencia con la media de España por factor (puntos)"
/>

---

**Fuentes:** Eurostat, contabilidad nacional: [nama_10_lp_ulc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_lp_ulc/default/table) (productividad, horas, empleo, costes laborales unitarios, remuneración), [nama_10_pc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_pc/default/table) (PIB por habitante en PPS), [nama_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10_gdp/default/table) (PIB, formación bruta de capital fijo, deflactor) y [nama_10_an6](https://ec.europa.eu/eurostat/databrowser/view/nama_10_an6/default/table) (inversión por tipo de activo); demografía: [demo_pjanind](https://ec.europa.eu/eurostat/databrowser/view/demo_pjanind/default/table) y [demo_r_pjanaggr3](https://ec.europa.eu/eurostat/databrowser/view/demo_r_pjanaggr3/default/table); cuentas regionales: [nama_10r_2gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_2gdp/default/table), [nama_10r_2emhrw](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_2emhrw/default/table), [nama_10r_3empers](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_3empers/default/table) y [nama_10r_3popgdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_3popgdp/default/table) (Eurostat las elabora con la Contabilidad Regional del INE); estadísticas estructurales de empresas: [sbs_sc_ovw](https://ec.europa.eu/eurostat/databrowser/view/sbs_sc_ovw/default/table). [OCDE, base de datos de productividad](https://data-explorer.oecd.org/vis?df[ds]=dsDisseminateFinalDMZ&df[id]=DSD_PDB%40DF_PDB&df[ag]=OECD.SDD.TPS) (productividad en dólares PPA y contabilidad del crecimiento). [Maddison Project Database 2023](https://www.rug.nl/ggdc/historicaldevelopment/maddison/releases/maddison-project-database-2023) (Universidad de Groningen, CC BY 4.0; fuente académica, no oficial).

**Notas:** las cifras en PPS sirven para comparar países y comunidades en un mismo año; la evolución en el tiempo de cada país se mide con la productividad real (volumen). La tasa de empleo de esta página divide los ocupados de la contabilidad nacional (todas las edades, también no residentes que trabajan en el país) entre la población de 15 a 64 años. En las comunidades los ocupados se cuentan por lugar de trabajo y la población por residencia. La descomposición de la brecha y el cruce por tamaño de empresa son elaboración propia; el método, las fórmulas y sus límites están en [docs/elaboracion-propia/productividad.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/productividad.md). Los euros constantes usan el IPCA de cada país (Eurostat) o el IPC de España (INE).
