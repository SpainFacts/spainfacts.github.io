---
title: Produtividade e converxencia con Europa
description: "Por que o PIB por habitante de España non alcanza a media da UE: produtividade por hora, horas traballadas, emprego, investimento, salarios, tamaño de empresa e comunidades autónomas, cunha descomposición propia da fenda."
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

<Dropdown name=comunidad data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunidade" defaultValue="01" />

```sql brecha_ccaa_serie
SELECT anio, factor, orden, contribucion_pp, brecha_pct, ccaa
FROM mother.productividad_brecha_ccaa
WHERE cod_ccaa = '${inputs.comunidad.value}'
ORDER BY anio, orden
```

# 🧮 Produtividade e converxencia con Europa

España produce por habitante menos que a media da Unión Europea e non recorta a distancia dende hai dúas décadas. Esta páxina mide a fenda en paridade de poder de compra (PPS, que corrixe que os prezos non son iguais en todos os países) e sepáraa nas súas pezas: canto se produce por hora, cantas horas traballa cada ocupado, canta xente traballa e que parte da poboación está en idade de facelo.

<Grid cols=4>
    <KpiCard
        title="PIB por habitante fronte á UE"
        value={ultimo[0]?.es_pib}
        formattedValue={formatNumber(ultimo[0]?.es_pib, 1)}
        period="UE-27 = 100, en PPS, {ultimo[0]?.anio}"
        source="Eurostat"
        sparklineData={es.filter(d => d.pib_hab_indice_ue != null).map(d => ({...d, y: d.pib_hab_indice_ue}))}
    />
    <KpiCard
        title="Produtividade por hora fronte á UE"
        value={ultimo[0]?.es_hora}
        formattedValue={formatNumber(ultimo[0]?.es_hora, 1)}
        period="PIB por hora traballada, UE-27 = 100, {ultimo[0]?.anio}"
        source="Eurostat"
        sparklineData={es.filter(d => d.productividad_hora_indice_ue != null).map(d => ({...d, y: d.productividad_hora_indice_ue}))}
    />
    <KpiCard
        title="Produtividade real por hora dende 1995"
        value={ultimo[0]?.es_crec_hora}
        formattedValue="+{formatNumber(ultimo[0]?.es_crec_hora, 1)} %"
        period="UE-27: +{formatNumber(ultimo[0]?.ue_crec_hora, 1)} % · Alemaña: +{formatNumber(ultimo[0]?.de_crec_hora, 1)} %"
        source="Eurostat"
        sparklineData={es.filter(d => d.productividad_hora_real_i1995 != null).map(d => ({...d, y: d.productividad_hora_real_i1995}))}
    />
    <KpiCard
        title="Taxa de emprego (15-64)"
        value={ultimo[0]?.es_empleo}
        formattedValue="{formatNumber(ultimo[0]?.es_empleo, 1)} %"
        period="ocupados por cada 100 persoas de 15 a 64 anos · UE-27: {formatNumber(ultimo[0]?.ue_empleo, 1)} %"
        source="Eurostat"
        sparklineData={es.filter(d => d.tasa_empleo_15_64_pct != null).map(d => ({...d, y: d.tasa_empleo_15_64_pct}))}
    />
</Grid>

<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'pib_pc_ppa')} />
<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'tasa_empleo')} />

## Converxe España con Europa?

PIB por habitante en PPS coa media da UE-27 = 100. España pasou de {formatNumber(hitos[0]?.pib_1995, 1)} en 1995 a {formatNumber(hitos[0]?.pib_2006, 1)} en 2006, caeu a {formatNumber(hitos[0]?.pib_2013, 1)} en 2013 e en {ultimo[0]?.anio} está en {formatNumber(ultimo[0]?.es_pib, 1)}: o mesmo nivel que hai tres décadas. No mesmo período Italia pasou de {formatNumber(hitos_paises[0]?.it_1995, 0)} a {formatNumber(hitos_paises[0]?.it_ult, 0)} e Portugal, de {formatNumber(hitos_paises[0]?.pt_1995, 0)} a {formatNumber(hitos_paises[0]?.pt_ult, 0)}.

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

Cunha serie máis longa, a do Maddison Project (dólares de 2011 en paridade de poder adquisitivo), vese que a gran converxencia ocorreu antes: o PIB por habitante de España pasou do {formatNumber(largo_hitos[0]?.fr_1950, 0)} % do francés en 1950 ao {formatNumber(largo_hitos[0]?.fr_1975, 0)} % en 1975, e en {largo_hitos[0]?.anio_ult} está no {formatNumber(largo_hitos[0]?.fr_ult, 0)} %.

<LineChart
    data={largo.filter(d => d.anio >= 1900)}
    x=anio
    y=espana_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="España en % do país"
    title="PIB por habitante de España en % do de cada país (1900-{largo_hitos[0]?.anio_ult})"
>
    <ReferenceLine y=100 label="Igual que España" color="#64748b" />
</LineChart>

<p class="text-xs text-gray-500"><em>Aviso: fonte académica, non oficial (Maddison Project Database, Universidade de Groningen).</em></p>

## Por que non converxe? As catro pezas do PIB por habitante

O PIB por habitante é o produto de catro factores: o que se produce por hora traballada, as horas que traballa cada ocupado, a parte da poboación de 15 a 64 anos que ten emprego e o peso dese grupo de idade no total. Elaboración propia a partir de Eurostat: cada barra é o que achega un factor á diferenza coa UE-27, en puntos porcentuais, e a suma das catro é a fenda total ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/productividad.md)).

En {brecha_ue_ult[0]?.anio}, España está un {formatNumber(-brecha_ue_ult[0]?.brecha_pct, 1)} % por debaixo da UE-27. A taxa de emprego resta {formatNumber(-brecha_ue_ult[0]?.empleo, 1)} puntos e a produtividade por hora {formatNumber(-brecha_ue_ult[0]?.productividad, 1)}; as horas por ocupado suman {formatNumber(brecha_ue_ult[0]?.horas, 1)} e a demografía (máis poboación en idade de traballar ca a media) {formatNumber(brecha_ue_ult[0]?.demografia, 1)}.

<BarChart
    data={brecha_ue}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="puntos porcentuais"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="Fenda de PIB por habitante de España coa UE-27, por factor (puntos)"
/>

Fronte a Alemaña a fenda é maior, do {formatNumber(-brecha_de_ult[0]?.brecha_pct, 1)} %. Aquí pesa máis a produtividade por hora ({formatNumber(brecha_de_ult[0]?.productividad, 1)} puntos) e case o mesmo o emprego ({formatNumber(brecha_de_ult[0]?.empleo, 1)}); en España trabállanse máis horas por ocupado, o que suma {formatNumber(brecha_de_ult[0]?.horas, 1)} puntos.

<BarChart
    data={brecha_de}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="puntos porcentuais"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="Fenda de PIB por habitante de España con Alemaña, por factor (puntos)"
/>

<DataTable data={brecha_ult} rows=10>
    <Column id=pais_ref title="Fronte a"/>
    <Column id=brecha_pct title="Fenda total (%)" fmt='0.0' contentType=delta/>
    <Column id=productividad title="Produtividade por hora" fmt='0.0' contentType=delta/>
    <Column id=horas title="Horas por ocupado" fmt='0.0' contentType=delta/>
    <Column id=empleo title="Taxa de emprego" fmt='0.0' contentType=delta/>
    <Column id=demografia title="Poboación 15-64" fmt='0.0' contentType=delta/>
</DataTable>

## Produtividade por hora: o primeiro factor

PIB por hora traballada en PPS (UE-27 = 100). En 1995 España producía por hora un {formatNumber(hitos[0]?.hora_1995 - 100, 1)} % máis ca a media europea, porque a UE-27 inclúe os países do leste, que entón estaban moi atrasados; en {ultimo[0]?.anio} está en {formatNumber(ultimo[0]?.es_hora, 1)}.

<LineChart
    data={hora_ue}
    x=anio
    y=productividad_hora_indice_ue
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="UE-27 = 100"
    startingAtZero={false}
    title="PIB por hora traballada en PPS (UE-27 = 100)"
>
    <ReferenceLine y=100 label="Media UE-27" color="#64748b" />
</LineChart>

Cos Estados Unidos como referencia (OCDE, dólares en paridade de poder adquisitivo), España produce por hora o {formatNumber(hora_eeuu_ult[0]?.pib_hora_pct_eeuu, 0)} % que os Estados Unidos en {hora_eeuu_ult[0]?.anio}: {formatNumber(hora_eeuu_ult[0]?.pib_hora_usd_ppa, 0)} dólares por hora.

<LineChart
    data={hora_eeuu}
    x=anio
    y=pib_hora_pct_eeuu
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="Estados Unidos = 100"
    startingAtZero={false}
    title="PIB por hora traballada en % do dos Estados Unidos (dólares PPA)"
/>

O nivel relativo depende do que fagan os demais; o crecemento, só de cada país. Produtividade real por hora con 1995 = 100: dende entón medrou un {formatNumber(ultimo[0]?.es_crec_hora, 1)} % en España, fronte ao {formatNumber(ultimo[0]?.ue_crec_hora, 1)} % da UE-27, o {formatNumber(ultimo[0]?.de_crec_hora, 1)} % de Alemaña e o {formatNumber(ultimo[0]?.it_crec_hora, 1)} % de Italia.

<LineChart
    data={hora_real}
    x=anio
    y=productividad_hora_real_i1995
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="1995 = 100"
    startingAtZero={false}
    title="Produtividade real por hora traballada (1995 = 100)"
/>

<DataTable data={periodos} rows=10>
    <Column id=pais title="País"/>
    <Column id=p1995_2007 title="1995-2007 (% anual)" fmt='0.0'/>
    <Column id=p2007_2019 title="2007-2019 (% anual)" fmt='0.0'/>
    <Column id=p2019_ult title="Dende 2019 (% anual)" fmt='0.0'/>
    <Column id=acumulado title="Acumulado dende 1995 (%)" fmt='0.0'/>
</DataTable>

Durante a burbulla inmobiliaria (1995-2007) a produtividade por hora apenas medrou en España: o emprego aumentou sobre todo na construción e en servizos de pouco valor engadido por hora. Entre 2008 e 2013 subiu porque se destruíron sobre todo empregos de baixa produtividade, un efecto de composición que non significa que cada traballador producise máis.

## Horas e emprego: o segundo e o terceiro factor

En España cada ocupado traballa {formatNumber(ultimo[0]?.es_horas, 0)} horas ao ano, fronte a {formatNumber(ultimo[0]?.ue_horas, 0)} de media na UE-27 e {formatNumber(ultimo[0]?.de_horas, 0)} en Alemaña, onde o traballo a tempo parcial está máis estendido. Máis horas compensan parte da menor produtividade por hora.

<LineChart
    data={horas}
    x=anio
    y=horas_ocupado
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="horas ao ano"
    startingAtZero={false}
    title="Horas traballadas ao ano por ocupado"
/>

Fronte á UE-27, o factor que máis pesa é o emprego. Ocupados por cada 100 persoas de 15 a 64 anos: {formatNumber(ultimo[0]?.es_empleo, 1)} en España, {formatNumber(ultimo[0]?.ue_empleo, 1)} na UE-27 e {formatNumber(ultimo[0]?.de_empleo, 1)} en Alemaña. É un cociente da contabilidade nacional (ocupados de calquera idade entre a poboación de 15 a 64 anos), non a taxa de emprego da EPA, que está na páxina de [paro e emprego](/gl/economia/paro).

<LineChart
    data={empleo}
    x=anio
    y=tasa_empleo_15_64_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% da poboación de 15 a 64 anos"
    startingAtZero={false}
    title="Ocupados por cada 100 persoas de 15 a 64 anos"
/>

## Capital e intanxibles

A produtividade por hora sobe cando cada traballador dispón de máis capital (máquinas, edificios, programas informáticos) ou cando se usa mellor o que hai: a produtividade total dos factores, que recolle a tecnoloxía, a organización e a asignación de recursos. O investimento en capital fixo de España chegou ao {formatNumber(inversion_hitos[0]?.fbcf_2007, 1)} % do PIB en 2007, sobre todo en vivenda, e está no {formatNumber(inversion_hitos[0]?.fbcf_ult, 1)} %.

<LineChart
    data={inversion}
    x=anio
    y=fbcf_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% do PIB"
    startingAtZero={false}
    title="Formación bruta de capital fixo (% do PIB)"
/>

O investimento en propiedade intelectual (I+D, programas informáticos, bases de datos) é o que máis se asocia ao aumento da produtividade. En España é o {formatNumber(inversion_hitos[0]?.pi_ult, 1)} % do PIB. O gasto en I+D por sectores e comunidades está na páxina de [empresas](/gl/economia/empresas).

<LineChart
    data={intangibles}
    x=anio
    y=propiedad_intelectual_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% do PIB"
    title="Investimento en produtos da propiedade intelectual (% do PIB)"
/>

A OCDE separa o crecemento anual da produtividade por hora en dúas partes: a que vén de ter máis capital por hora e a produtividade total dos factores (PTF). Media anual de cada período, en puntos porcentuais. En España, entre 1997 e 2007 a PTF restou {formatNumber(-crecimiento_fuentes.find(d => d.cod_pais === 'ES' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)} puntos ao ano, mentres en Alemaña sumaba {formatNumber(crecimiento_fuentes.find(d => d.cod_pais === 'DE' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)} e nos Estados Unidos {formatNumber(crecimiento_fuentes.find(d => d.cod_pais === 'US' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)}: investiuse, pero sen gañar eficiencia.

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
    title="Fontes do crecemento da produtividade por hora (puntos ao ano)"
/>

## Desacopláronse salarios e produtividade?

Índices con 2000 = 100 para España. A produtividade real por ocupado e a remuneración por asalariado (soldo e cotizacións a cargo da empresa) descontada a inflación de dúas maneiras: cos prezos de consumo (IPCA), o que gaña en poder de compra quen cobra, e cos prezos do PIB, o que lle custa á empresa en termos do que produce. Se a segunda medra menos ca a produtividade, a parte da renda que vai aos salarios baixa. Entre 2000 e {salarios_paises[0]?.anio}, a produtividade real por ocupado de España medrou un {formatNumber(salarios_paises.find(d => d.pais === 'España')?.productividad, 1)} %; a remuneración por asalariado, un {formatNumber(salarios_paises.find(d => d.pais === 'España')?.salario_producto, 1)} % cos prezos do PIB e un {formatNumber(salarios_paises.find(d => d.pais === 'España')?.salario_real, 1)} % cos de consumo.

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
    title="España: produtividade e salario real (2000 = 100)"
/>

<DataTable data={salarios_paises} rows=10>
    <Column id=pais title="País"/>
    <Column id=productividad title="Produtividade real por ocupado dende 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=salario_real title="Remuneración real (IPCA) dende 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=salario_producto title="Remuneración con prezos do PIB dende 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=remuneracion_asalariado_eur_real title="Remuneración por asalariado (€ constantes)" fmt='#,##0'/>
</DataTable>

O custo laboral unitario mide o que custa en salarios producir unha unidade de PIB. Se sobe máis que nos socios comerciais, pérdese competitividade en prezos. Con 2000 = 100, o de España baixou de {formatNumber(hitos_paises[0]?.clu_es_2008, 0)} en 2008 a {formatNumber(hitos_paises[0]?.clu_es_2016, 0)} en 2016, mentres o de Alemaña subía de {formatNumber(hitos_paises[0]?.clu_de_2008, 0)} a {formatNumber(hitos_paises[0]?.clu_de_2016, 0)}.

<LineChart
    data={clu}
    x=anio
    y=clu_nominal_i2000
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="2000 = 100"
    startingAtZero={false}
    title="Custo laboral unitario nominal (2000 = 100)"
/>

## Tamaño de empresa

Valor engadido por persoa ocupada segundo o tamaño da empresa, na industria, a construción e os servizos de mercado (sen finanzas), en {tamano[0]?.anio}, miles de euros dese ano. En todos os países as empresas grandes producen máis por traballador; a diferenza de España é que ten máis emprego en microempresas: o {formatNumber(tamano_cruce[0]?.es_micro_pct, 1)} % dos ocupados traballa en empresas de menos de 10 persoas, fronte ao {formatNumber(tamano_cruce[0]?.de_micro_pct, 1)} % de Alemaña.

<BarChart
    data={tamano}
    x=tamano
    y=productividad_miles_eur
    series=pais
    type=grouped
    sort=false
    yFmt='#,##0.0'
    yAxisTitle="miles de euros por ocupado"
    title="Produtividade aparente do traballo por tamaño de empresa, {tamano[0]?.anio} (miles de euros)"
/>

<BarChart
    data={tamano}
    x=tamano
    y=ocupados_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% dos ocupados"
    title="Reparto do emprego por tamaño de empresa, {tamano[0]?.anio} (%)"
/>

Elaboración propia: se España tivese o reparto do emprego por tamaños de Alemaña, coa produtividade española de cada tamaño, o valor engadido por ocupado pasaría de {formatNumber(tamano_cruce[0]?.es_real, 1)} a {formatNumber(tamano_cruce[0]?.es_con_estructura_de, 1)} miles de euros. Iso cubriría o {formatNumber(tamano_cruce[0]?.parte_estructura_pct, 0)} % da distancia con Alemaña ({formatNumber(tamano_cruce[0]?.de_real, 1)} miles de euros); o resto débese a que cada tamaño de empresa é menos produtivo en España.

## Por comunidade autónoma

PIB por habitante en PPS de cada comunidade en {ccaa_ult[0]?.anio}, en % da media española. {ccaa_ult[0]?.comunidad} encabeza a lista con {formatNumber(ccaa_ult[0]?.pib_hab_indice_espana, 0)} e {ccaa_ult.slice(-1)[0]?.comunidad} péchaa con {formatNumber(ccaa_ult.slice(-1)[0]?.pib_hab_indice_espana, 0)}. Madrid recibe cada día traballadores que viven en Castela-A Mancha e Castela e León, o que eleva o seu PIB por habitante.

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
    <Column id=comunidad title="Comunidade"/>
    <Column id=pib_hab_indice_espana title="PIB/hab. (España = 100)" fmt='0.0'/>
    <Column id=pib_hab_indice_ue title="PIB/hab. (UE-27 = 100)" fmt='0'/>
    <Column id=cambio_ue_2000 title="Cambio fronte á UE dende 2000 (puntos)" fmt='0' contentType=delta/>
    <Column id=pib_hab_eur_real title="PIB/hab. (€ constantes)" fmt='#,##0'/>
    <Column id=productividad_hora_indice_espana title="Produtividade por hora (España = 100)" fmt='0.0'/>
    <Column id=tasa_empleo_15_64_pct title="Taxa de emprego 15-64 (%)" fmt='0.0'/>
    <Column id=horas_ocupado title="Horas por ocupado" fmt='#,##0'/>
</DataTable>

Fronte á UE-27, {ccaa_resumen[0]?.pierden} das 19 comunidades e cidades autónomas teñen en {ccaa_ult[0]?.anio} un índice máis baixo ca en 2000. Entre elas, a distancia apenas se reduciu: a dispersión do PIB por habitante (coeficiente de variación, sen Ceuta nin Melilla) era do {formatNumber(dispersion[0]?.coef_variacion_pct, 1)} % en 2000 e é do {formatNumber(dispersion.slice(-1)[0]?.coef_variacion_pct, 1)} % en {dispersion.slice(-1)[0]?.anio}; baixou ata 2008 e volveu subir coa crise.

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
    title="PIB por habitante en PPS por comunidade (UE-27 = 100)"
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
    title="Dispersión do PIB por habitante entre comunidades"
/>

### Por que cada comunidade está por riba ou por debaixo da media

A mesma descomposición en catro factores, agora de cada comunidade fronte á media española (elaboración propia a partir de Eurostat). No País Vasco pesa sobre todo a produtividade por hora; en Madrid, a taxa de emprego; en Andalucía e Canarias restan tanto o emprego como a produtividade.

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
    title="Diferenza de PIB por habitante coa media de España por factor, {brecha_ccaa_ult[0]?.anio} (puntos)"
/>

Escolle unha comunidade para ver a evolución da súa diferenza coa media española e de que factores vén.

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
    yAxisTitle="puntos porcentuais"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="{brecha_ccaa_serie[0]?.ccaa}: diferenza coa media de España por factor (puntos)"
/>

---

**Fontes:** Eurostat, contabilidade nacional: [nama_10_lp_ulc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_lp_ulc/default/table) (produtividade, horas, emprego, custos laborais unitarios, remuneración), [nama_10_pc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_pc/default/table) (PIB por habitante en PPS), [nama_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10_gdp/default/table) (PIB, formación bruta de capital fixo, deflactor) e [nama_10_an6](https://ec.europa.eu/eurostat/databrowser/view/nama_10_an6/default/table) (investimento por tipo de activo); demografía: [demo_pjanind](https://ec.europa.eu/eurostat/databrowser/view/demo_pjanind/default/table) e [demo_r_pjanaggr3](https://ec.europa.eu/eurostat/databrowser/view/demo_r_pjanaggr3/default/table); contas rexionais: [nama_10r_2gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_2gdp/default/table), [nama_10r_2emhrw](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_2emhrw/default/table), [nama_10r_3empers](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_3empers/default/table) e [nama_10r_3popgdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_3popgdp/default/table) (Eurostat elabóraas coa Contabilidade Rexional do INE); estatísticas estruturais de empresas: [sbs_sc_ovw](https://ec.europa.eu/eurostat/databrowser/view/sbs_sc_ovw/default/table). [OCDE, base de datos de produtividade](https://data-explorer.oecd.org/vis?df[ds]=dsDisseminateFinalDMZ&df[id]=DSD_PDB%40DF_PDB&df[ag]=OECD.SDD.TPS) (produtividade en dólares PPA e contabilidade do crecemento). [Maddison Project Database 2023](https://www.rug.nl/ggdc/historicaldevelopment/maddison/releases/maddison-project-database-2023) (Universidade de Groningen, CC BY 4.0; fonte académica, non oficial).

**Notas:** as cifras en PPS serven para comparar países e comunidades nun mesmo ano; a evolución no tempo de cada país mídese coa produtividade real (volume). A taxa de emprego desta páxina divide os ocupados da contabilidade nacional (todas as idades, tamén non residentes que traballan no país) entre a poboación de 15 a 64 anos. Nas comunidades os ocupados cóntanse por lugar de traballo e a poboación por residencia. A descomposición da fenda e o cálculo por tamaño de empresa son elaboración propia; o método, as fórmulas e os seus límites están en [docs/elaboracion-propia/productividad.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/productividad.md). Os euros constantes usan o IPCA de cada país (Eurostat) ou o IPC de España (INE).
