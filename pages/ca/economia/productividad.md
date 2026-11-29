---
title: Productivitat i convergència amb Europa
description: "Per què el PIB per habitant d'Espanya no arriba a la mitjana de la UE: productivitat per hora, hores treballades, ocupació, inversió, salaris, mida d'empresa i comunitats autònomes, amb una descomposició pròpia de la bretxa."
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

<Dropdown name=comunidad data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunitat" defaultValue="01" />

```sql brecha_ccaa_serie
SELECT anio, factor, orden, contribucion_pp, brecha_pct, ccaa
FROM mother.productividad_brecha_ccaa
WHERE cod_ccaa = '${inputs.comunidad.value}'
ORDER BY anio, orden
```

# 🧮 Productivitat i convergència amb Europa

Espanya produeix per habitant menys que la mitjana de la Unió Europea i no retalla la distància des de fa dues dècades. Aquesta pàgina mesura la bretxa en paritat de poder de compra (PPS, que corregeix que els preus no són iguals a tots els països) i la separa en les seves peces: quant es produeix per hora, quantes hores treballa cada ocupat, quanta gent treballa i quina part de la població té edat de fer-ho.

<Grid cols=4>
    <KpiCard
        title="PIB per habitant respecte de la UE"
        value={ultimo[0]?.es_pib}
        formattedValue={formatNumber(ultimo[0]?.es_pib, 1)}
        period="UE-27 = 100, en PPS, {ultimo[0]?.anio}"
        source="Eurostat"
        sparklineData={es.filter(d => d.pib_hab_indice_ue != null).map(d => ({...d, y: d.pib_hab_indice_ue}))}
    />
    <KpiCard
        title="Productivitat per hora respecte de la UE"
        value={ultimo[0]?.es_hora}
        formattedValue={formatNumber(ultimo[0]?.es_hora, 1)}
        period="PIB per hora treballada, UE-27 = 100, {ultimo[0]?.anio}"
        source="Eurostat"
        sparklineData={es.filter(d => d.productividad_hora_indice_ue != null).map(d => ({...d, y: d.productividad_hora_indice_ue}))}
    />
    <KpiCard
        title="Productivitat real per hora des de 1995"
        value={ultimo[0]?.es_crec_hora}
        formattedValue="+{formatNumber(ultimo[0]?.es_crec_hora, 1)} %"
        period="UE-27: +{formatNumber(ultimo[0]?.ue_crec_hora, 1)} % · Alemanya: +{formatNumber(ultimo[0]?.de_crec_hora, 1)} %"
        source="Eurostat"
        sparklineData={es.filter(d => d.productividad_hora_real_i1995 != null).map(d => ({...d, y: d.productividad_hora_real_i1995}))}
    />
    <KpiCard
        title="Taxa d'ocupació (15-64)"
        value={ultimo[0]?.es_empleo}
        formattedValue="{formatNumber(ultimo[0]?.es_empleo, 1)} %"
        period="ocupats per cada 100 persones de 15 a 64 anys · UE-27: {formatNumber(ultimo[0]?.ue_empleo, 1)} %"
        source="Eurostat"
        sparklineData={es.filter(d => d.tasa_empleo_15_64_pct != null).map(d => ({...d, y: d.tasa_empleo_15_64_pct}))}
    />
</Grid>

<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'pib_pc_ppa')} />
<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'tasa_empleo')} />

## Convergeix Espanya amb Europa?

PIB per habitant en PPS amb la mitjana de la UE-27 = 100. Espanya va passar de {formatNumber(hitos[0]?.pib_1995, 1)} el 1995 a {formatNumber(hitos[0]?.pib_2006, 1)} el 2006, va caure a {formatNumber(hitos[0]?.pib_2013, 1)} el 2013 i el {ultimo[0]?.anio} és a {formatNumber(ultimo[0]?.es_pib, 1)}: el mateix nivell que fa tres dècades. En el mateix període Itàlia ha passat de {formatNumber(hitos_paises[0]?.it_1995, 0)} a {formatNumber(hitos_paises[0]?.it_ult, 0)} i Portugal, de {formatNumber(hitos_paises[0]?.pt_1995, 0)} a {formatNumber(hitos_paises[0]?.pt_ult, 0)}.

<LineChart
    data={convergencia}
    x=anio
    y=pib_hab_indice_ue
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="UE-27 = 100"
    startingAtZero={false}
    title="PIB per habitant en PPS (UE-27 = 100)"
>
    <ReferenceLine y=100 label="Mitjana UE-27" color="#64748b" />
</LineChart>

Amb una sèrie més llarga, la del Maddison Project (dòlars del 2011 en paritat de poder adquisitiu), es veu que la gran convergència va passar abans: el PIB per habitant d'Espanya va passar del {formatNumber(largo_hitos[0]?.fr_1950, 0)} % del francès el 1950 al {formatNumber(largo_hitos[0]?.fr_1975, 0)} % el 1975, i el {largo_hitos[0]?.anio_ult} és al {formatNumber(largo_hitos[0]?.fr_ult, 0)} %.

<LineChart
    data={largo.filter(d => d.anio >= 1900)}
    x=anio
    y=espana_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="Espanya en % del país"
    title="PIB per habitant d'Espanya en % del de cada país (1900-{largo_hitos[0]?.anio_ult})"
>
    <ReferenceLine y=100 label="Igual que Espanya" color="#64748b" />
</LineChart>

<p class="text-xs text-gray-500"><em>Avís: font acadèmica, no oficial (Maddison Project Database, Universitat de Groningen).</em></p>

## Per què no convergeix? Les quatre peces del PIB per habitant

El PIB per habitant és el producte de quatre factors: el que es produeix per hora treballada, les hores que treballa cada ocupat, la part de la població de 15 a 64 anys que té feina i el pes d'aquest grup d'edat en el total. Elaboració pròpia a partir d'Eurostat: cada barra és el que aporta un factor a la diferència amb la UE-27, en punts percentuals, i la suma de les quatre és la bretxa total ([mètode](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/productividad.md)).

El {brecha_ue_ult[0]?.anio}, Espanya està un {formatNumber(-brecha_ue_ult[0]?.brecha_pct, 1)} % per sota de la UE-27. La taxa d'ocupació resta {formatNumber(-brecha_ue_ult[0]?.empleo, 1)} punts i la productivitat per hora {formatNumber(-brecha_ue_ult[0]?.productividad, 1)}; les hores per ocupat sumen {formatNumber(brecha_ue_ult[0]?.horas, 1)} i la demografia (més població en edat de treballar que la mitjana) {formatNumber(brecha_ue_ult[0]?.demografia, 1)}.

<BarChart
    data={brecha_ue}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="punts percentuals"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="Bretxa de PIB per habitant d'Espanya amb la UE-27, per factor (punts)"
/>

Respecte d'Alemanya la bretxa és més gran, del {formatNumber(-brecha_de_ult[0]?.brecha_pct, 1)} %. Aquí pesa més la productivitat per hora ({formatNumber(brecha_de_ult[0]?.productividad, 1)} punts) i gairebé el mateix l'ocupació ({formatNumber(brecha_de_ult[0]?.empleo, 1)}); a Espanya es treballen més hores per ocupat, cosa que suma {formatNumber(brecha_de_ult[0]?.horas, 1)} punts.

<BarChart
    data={brecha_de}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="punts percentuals"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="Bretxa de PIB per habitant d'Espanya amb Alemanya, per factor (punts)"
/>

<DataTable data={brecha_ult} rows=10>
    <Column id=pais_ref title="Respecte de"/>
    <Column id=brecha_pct title="Bretxa total (%)" fmt='0.0' contentType=delta/>
    <Column id=productividad title="Productivitat per hora" fmt='0.0' contentType=delta/>
    <Column id=horas title="Hores per ocupat" fmt='0.0' contentType=delta/>
    <Column id=empleo title="Taxa d'ocupació" fmt='0.0' contentType=delta/>
    <Column id=demografia title="Població 15-64" fmt='0.0' contentType=delta/>
</DataTable>

## Productivitat per hora: el primer factor

PIB per hora treballada en PPS (UE-27 = 100). El 1995 Espanya produïa per hora un {formatNumber(hitos[0]?.hora_1995 - 100, 1)} % més que la mitjana europea, perquè la UE-27 inclou els països de l'est, que llavors anaven molt endarrerits; el {ultimo[0]?.anio} és a {formatNumber(ultimo[0]?.es_hora, 1)}.

<LineChart
    data={hora_ue}
    x=anio
    y=productividad_hora_indice_ue
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="UE-27 = 100"
    startingAtZero={false}
    title="PIB per hora treballada en PPS (UE-27 = 100)"
>
    <ReferenceLine y=100 label="Mitjana UE-27" color="#64748b" />
</LineChart>

Amb els Estats Units com a referència (OCDE, dòlars en paritat de poder adquisitiu), Espanya produeix per hora el {formatNumber(hora_eeuu_ult[0]?.pib_hora_pct_eeuu, 0)} % que els Estats Units el {hora_eeuu_ult[0]?.anio}: {formatNumber(hora_eeuu_ult[0]?.pib_hora_usd_ppa, 0)} dòlars per hora.

<LineChart
    data={hora_eeuu}
    x=anio
    y=pib_hora_pct_eeuu
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="Estats Units = 100"
    startingAtZero={false}
    title="PIB per hora treballada en % del dels Estats Units (dòlars PPA)"
/>

El nivell relatiu depèn del que facin els altres; el creixement, només de cada país. Productivitat real per hora amb 1995 = 100: des de llavors ha crescut un {formatNumber(ultimo[0]?.es_crec_hora, 1)} % a Espanya, davant del {formatNumber(ultimo[0]?.ue_crec_hora, 1)} % de la UE-27, el {formatNumber(ultimo[0]?.de_crec_hora, 1)} % d'Alemanya i el {formatNumber(ultimo[0]?.it_crec_hora, 1)} % d'Itàlia.

<LineChart
    data={hora_real}
    x=anio
    y=productividad_hora_real_i1995
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="1995 = 100"
    startingAtZero={false}
    title="Productivitat real per hora treballada (1995 = 100)"
/>

<DataTable data={periodos} rows=10>
    <Column id=pais title="País"/>
    <Column id=p1995_2007 title="1995-2007 (% anual)" fmt='0.0'/>
    <Column id=p2007_2019 title="2007-2019 (% anual)" fmt='0.0'/>
    <Column id=p2019_ult title="Des de 2019 (% anual)" fmt='0.0'/>
    <Column id=acumulado title="Acumulat des de 1995 (%)" fmt='0.0'/>
</DataTable>

Durant la bombolla immobiliària (1995-2007) la productivitat per hora amb prou feines va créixer a Espanya: l'ocupació va augmentar sobretot en la construcció i en serveis de poc valor afegit per hora. Entre 2008 i 2013 va pujar perquè es van destruir sobretot llocs de treball de baixa productivitat, un efecte de composició que no vol dir que cada treballador produís més.

## Hores i ocupació: el segon i el tercer factor

A Espanya cada ocupat treballa {formatNumber(ultimo[0]?.es_horas, 0)} hores l'any, davant de {formatNumber(ultimo[0]?.ue_horas, 0)} de mitjana a la UE-27 i {formatNumber(ultimo[0]?.de_horas, 0)} a Alemanya, on la feina a temps parcial és més habitual. Més hores compensen una part de la menor productivitat per hora.

<LineChart
    data={horas}
    x=anio
    y=horas_ocupado
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="hores l'any"
    startingAtZero={false}
    title="Hores treballades l'any per ocupat"
/>

Respecte de la UE-27, el factor que més pesa és l'ocupació. Ocupats per cada 100 persones de 15 a 64 anys: {formatNumber(ultimo[0]?.es_empleo, 1)} a Espanya, {formatNumber(ultimo[0]?.ue_empleo, 1)} a la UE-27 i {formatNumber(ultimo[0]?.de_empleo, 1)} a Alemanya. És una ràtio de la comptabilitat nacional (ocupats de qualsevol edat entre la població de 15 a 64 anys), no la taxa d'ocupació de l'EPA, que és a la pàgina d'[atur i ocupació](/ca/economia/paro).

<LineChart
    data={empleo}
    x=anio
    y=tasa_empleo_15_64_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de la població de 15 a 64 anys"
    startingAtZero={false}
    title="Ocupats per cada 100 persones de 15 a 64 anys"
/>

## Capital i intangibles

La productivitat per hora puja quan cada treballador disposa de més capital (màquines, edificis, programari) o quan s'aprofita millor el que hi ha: la productivitat total dels factors, que recull la tecnologia, l'organització i l'assignació de recursos. La inversió en capital fix d'Espanya va arribar al {formatNumber(inversion_hitos[0]?.fbcf_2007, 1)} % del PIB el 2007, sobretot en habitatge, i és al {formatNumber(inversion_hitos[0]?.fbcf_ult, 1)} %.

<LineChart
    data={inversion}
    x=anio
    y=fbcf_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    startingAtZero={false}
    title="Formació bruta de capital fix (% del PIB)"
/>

La inversió en propietat intel·lectual (R+D, programari, bases de dades) és la que més s'associa a l'augment de la productivitat. A Espanya és el {formatNumber(inversion_hitos[0]?.pi_ult, 1)} % del PIB. La despesa en R+D per sectors i comunitats és a la pàgina d'[empreses](/ca/economia/empresas).

<LineChart
    data={intangibles}
    x=anio
    y=propiedad_intelectual_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    title="Inversió en productes de la propietat intel·lectual (% del PIB)"
/>

L'OCDE separa el creixement anual de la productivitat per hora en dues parts: la que ve de tenir més capital per hora i la productivitat total dels factors (PTF). Mitjana anual de cada període, en punts percentuals. A Espanya, entre 1997 i 2007 la PTF va restar {formatNumber(-crecimiento_fuentes.find(d => d.cod_pais === 'ES' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)} punts l'any, mentre que a Alemanya en sumava {formatNumber(crecimiento_fuentes.find(d => d.cod_pais === 'DE' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)} i als Estats Units {formatNumber(crecimiento_fuentes.find(d => d.cod_pais === 'US' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)}: es va invertir, però sense guanyar eficiència.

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
    title="Fonts del creixement de la productivitat per hora (punts l'any)"
/>

## S'han desacoblat salaris i productivitat?

Índexs amb 2000 = 100 per a Espanya. La productivitat real per ocupat i la remuneració per assalariat (sou i cotitzacions a càrrec de l'empresa) descomptada la inflació de dues maneres: amb els preus de consum (IPCA), el que guanya en poder de compra qui cobra, i amb els preus del PIB, el que costa a l'empresa en termes del que produeix. Si la segona creix menys que la productivitat, la part de la renda que va als salaris baixa. Entre 2000 i {salarios_paises[0]?.anio}, la productivitat real per ocupat d'Espanya va créixer un {formatNumber(salarios_paises.find(d => d.pais === 'España')?.productividad, 1)} %; la remuneració per assalariat, un {formatNumber(salarios_paises.find(d => d.pais === 'España')?.salario_producto, 1)} % amb els preus del PIB i un {formatNumber(salarios_paises.find(d => d.pais === 'España')?.salario_real, 1)} % amb els de consum.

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
    title="Espanya: productivitat i salari real (2000 = 100)"
/>

<DataTable data={salarios_paises} rows=10>
    <Column id=pais title="País"/>
    <Column id=productividad title="Productivitat real per ocupat des de 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=salario_real title="Remuneració real (IPCA) des de 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=salario_producto title="Remuneració amb preus del PIB des de 2000 (%)" fmt='0.0' contentType=delta/>
    <Column id=remuneracion_asalariado_eur_real title="Remuneració per assalariat (€ constants)" fmt='#,##0'/>
</DataTable>

El cost laboral unitari mesura el que costa en salaris produir una unitat de PIB. Si puja més que als socis comercials, es perd competitivitat en preus. Amb 2000 = 100, el d'Espanya va baixar de {formatNumber(hitos_paises[0]?.clu_es_2008, 0)} el 2008 a {formatNumber(hitos_paises[0]?.clu_es_2016, 0)} el 2016, mentre que el d'Alemanya pujava de {formatNumber(hitos_paises[0]?.clu_de_2008, 0)} a {formatNumber(hitos_paises[0]?.clu_de_2016, 0)}.

<LineChart
    data={clu}
    x=anio
    y=clu_nominal_i2000
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="2000 = 100"
    startingAtZero={false}
    title="Cost laboral unitari nominal (2000 = 100)"
/>

## Mida d'empresa

Valor afegit per persona ocupada segons la mida de l'empresa, a la indústria, la construcció i els serveis de mercat (sense finances), el {tamano[0]?.anio}, milers d'euros d'aquell any. A tots els països les empreses grans produeixen més per treballador; la diferència d'Espanya és que té més ocupació en microempreses: el {formatNumber(tamano_cruce[0]?.es_micro_pct, 1)} % dels ocupats treballa en empreses de menys de 10 persones, davant del {formatNumber(tamano_cruce[0]?.de_micro_pct, 1)} % d'Alemanya.

<BarChart
    data={tamano}
    x=tamano
    y=productividad_miles_eur
    series=pais
    type=grouped
    sort=false
    yFmt='#,##0.0'
    yAxisTitle="milers d'euros per ocupat"
    title="Productivitat aparent del treball per mida d'empresa, {tamano[0]?.anio} (milers d'euros)"
/>

<BarChart
    data={tamano}
    x=tamano
    y=ocupados_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% dels ocupats"
    title="Repartiment de l'ocupació per mida d'empresa, {tamano[0]?.anio} (%)"
/>

Elaboració pròpia: si Espanya tingués el repartiment de l'ocupació per mides d'Alemanya, amb la productivitat espanyola de cada mida, el valor afegit per ocupat passaria de {formatNumber(tamano_cruce[0]?.es_real, 1)} a {formatNumber(tamano_cruce[0]?.es_con_estructura_de, 1)} milers d'euros. Això cobriria el {formatNumber(tamano_cruce[0]?.parte_estructura_pct, 0)} % de la distància amb Alemanya ({formatNumber(tamano_cruce[0]?.de_real, 1)} milers d'euros); la resta es deu al fet que cada mida d'empresa és menys productiva a Espanya.

## Per comunitat autònoma

PIB per habitant en PPS de cada comunitat el {ccaa_ult[0]?.anio}, en % de la mitjana espanyola. {ccaa_ult[0]?.comunidad} encapçala la llista amb {formatNumber(ccaa_ult[0]?.pib_hab_indice_espana, 0)} i {ccaa_ult.slice(-1)[0]?.comunidad} la tanca amb {formatNumber(ccaa_ult.slice(-1)[0]?.pib_hab_indice_espana, 0)}. Madrid rep cada dia treballadors que viuen a Castella-la Manxa i Castella i Lleó, cosa que n'eleva el PIB per habitant.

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
        {id: 'pib_hab_indice_espana', title: 'Espanya = 100', fmt: '0.0'},
        {id: 'pib_hab_indice_ue', title: 'UE-27 = 100', fmt: '0'},
        {id: 'pib_hab_eur_real', title: 'PIB per habitant (€ constants)', fmt: '#,##0'}
    ]}
/>

<DataTable data={ccaa_ult} rows=20>
    <Column id=comunidad title="Comunitat"/>
    <Column id=pib_hab_indice_espana title="PIB/hab. (Espanya = 100)" fmt='0.0'/>
    <Column id=pib_hab_indice_ue title="PIB/hab. (UE-27 = 100)" fmt='0'/>
    <Column id=cambio_ue_2000 title="Canvi respecte de la UE des de 2000 (punts)" fmt='0' contentType=delta/>
    <Column id=pib_hab_eur_real title="PIB/hab. (€ constants)" fmt='#,##0'/>
    <Column id=productividad_hora_indice_espana title="Productivitat per hora (Espanya = 100)" fmt='0.0'/>
    <Column id=tasa_empleo_15_64_pct title="Taxa d'ocupació 15-64 (%)" fmt='0.0'/>
    <Column id=horas_ocupado title="Hores per ocupat" fmt='#,##0'/>
</DataTable>

Respecte de la UE-27, {ccaa_resumen[0]?.pierden} de les 19 comunitats i ciutats autònomes tenen el {ccaa_ult[0]?.anio} un índex més baix que el 2000. Entre elles, la distància amb prou feines s'ha reduït: la dispersió del PIB per habitant (coeficient de variació, sense Ceuta ni Melilla) era del {formatNumber(dispersion[0]?.coef_variacion_pct, 1)} % el 2000 i és del {formatNumber(dispersion.slice(-1)[0]?.coef_variacion_pct, 1)} % el {dispersion.slice(-1)[0]?.anio}; va baixar fins al 2008 i va tornar a pujar amb la crisi.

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
    title="PIB per habitant en PPS per comunitat (UE-27 = 100)"
>
    <ReferenceLine y=100 label="Mitjana UE-27" color="#64748b" />
</LineChart>

<LineChart
    data={dispersion}
    echartsOptions={{ eventos: { gobiernos: false } }}
    x=anio
    y=coef_variacion_pct
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="coeficient de variació (%)"
    startingAtZero={false}
    title="Dispersió del PIB per habitant entre comunitats"
/>

### Per què cada comunitat està per sobre o per sota de la mitjana

La mateixa descomposició en quatre factors, ara de cada comunitat respecte de la mitjana espanyola (elaboració pròpia a partir d'Eurostat). Al País Basc pesa sobretot la productivitat per hora; a Madrid, la taxa d'ocupació; a Andalusia i Canàries resten tant l'ocupació com la productivitat.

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
    title="Diferència de PIB per habitant amb la mitjana d'Espanya per factor, {brecha_ccaa_ult[0]?.anio} (punts)"
/>

Tria una comunitat per veure l'evolució de la seva diferència amb la mitjana espanyola i de quins factors ve.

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
    yAxisTitle="punts percentuals"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="{brecha_ccaa_serie[0]?.ccaa}: diferència amb la mitjana d'Espanya per factor (punts)"
/>

---

**Fonts:** Eurostat, comptabilitat nacional: [nama_10_lp_ulc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_lp_ulc/default/table) (productivitat, hores, ocupació, costos laborals unitaris, remuneració), [nama_10_pc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_pc/default/table) (PIB per habitant en PPS), [nama_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10_gdp/default/table) (PIB, formació bruta de capital fix, deflactor) i [nama_10_an6](https://ec.europa.eu/eurostat/databrowser/view/nama_10_an6/default/table) (inversió per tipus d'actiu); demografia: [demo_pjanind](https://ec.europa.eu/eurostat/databrowser/view/demo_pjanind/default/table) i [demo_r_pjanaggr3](https://ec.europa.eu/eurostat/databrowser/view/demo_r_pjanaggr3/default/table); comptes regionals: [nama_10r_2gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_2gdp/default/table), [nama_10r_2emhrw](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_2emhrw/default/table), [nama_10r_3empers](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_3empers/default/table) i [nama_10r_3popgdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_3popgdp/default/table) (Eurostat les elabora amb la Comptabilitat Regional de l'INE); estadístiques estructurals d'empreses: [sbs_sc_ovw](https://ec.europa.eu/eurostat/databrowser/view/sbs_sc_ovw/default/table). [OCDE, base de dades de productivitat](https://data-explorer.oecd.org/vis?df[ds]=dsDisseminateFinalDMZ&df[id]=DSD_PDB%40DF_PDB&df[ag]=OECD.SDD.TPS) (productivitat en dòlars PPA i comptabilitat del creixement). [Maddison Project Database 2023](https://www.rug.nl/ggdc/historicaldevelopment/maddison/releases/maddison-project-database-2023) (Universitat de Groningen, CC BY 4.0; font acadèmica, no oficial).

**Notes:** les xifres en PPS serveixen per comparar països i comunitats en un mateix any; l'evolució en el temps de cada país es mesura amb la productivitat real (volum). La taxa d'ocupació d'aquesta pàgina divideix els ocupats de la comptabilitat nacional (totes les edats, també no residents que treballen al país) entre la població de 15 a 64 anys. A les comunitats els ocupats es compten per lloc de treball i la població per residència. La descomposició de la bretxa i el càlcul per mida d'empresa són elaboració pròpia; el mètode, les fórmules i els seus límits són a [docs/elaboracion-propia/productividad.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/productividad.md). Els euros constants fan servir l'IPCA de cada país (Eurostat) o l'IPC d'Espanya (INE).
