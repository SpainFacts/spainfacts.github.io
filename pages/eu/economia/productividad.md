---
title: Produktibitatea eta Europarekiko konbergentzia
description: "Zergatik ez den Espainiako biztanleko BPGa EBko batez bestekora iristen: orduko produktibitatea, lan-orduak, enplegua, inbertsioa, soldatak, enpresaren tamaina eta autonomia-erkidegoak, aldearen deskonposizio propio batekin."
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

<Dropdown name=comunidad data={lista_ccaa} value=cod_ccaa label=ccaa title="Erkidegoa" defaultValue="01" />

```sql brecha_ccaa_serie
SELECT anio, factor, orden, contribucion_pp, brecha_pct, ccaa
FROM mother.productividad_brecha_ccaa
WHERE cod_ccaa = '${inputs.comunidad.value}'
ORDER BY anio, orden
```

# 🧮 Produktibitatea eta Europarekiko konbergentzia

Espainiak biztanleko Europar Batasuneko batez bestekoak baino gutxiago ekoizten du, eta ez du aldea murrizten duela bi hamarkadatik. Orri honek aldea erosteko ahalmenaren parekotasunean neurtzen du (PPS; prezioak herrialde guztietan berdinak ez direla zuzentzen du) eta bere osagaietan banatzen du: orduko zenbat ekoizten den, landun bakoitzak zenbat ordu lan egiten duen, zenbat jendek lan egiten duen eta biztanleriaren zer zati dagoen lan egiteko adinean.

<Grid cols=4>
    <KpiCard
        title="Biztanleko BPG EBrekin alderatuta"
        value={ultimo[0]?.es_pib}
        formattedValue={formatNumber(ultimo[0]?.es_pib, 1)}
        period="EB-27 = 100, PPStan, {ultimo[0]?.anio}"
        source="Eurostat"
        sparklineData={es.filter(d => d.pib_hab_indice_ue != null).map(d => ({...d, y: d.pib_hab_indice_ue}))}
    />
    <KpiCard
        title="Orduko produktibitatea EBrekin alderatuta"
        value={ultimo[0]?.es_hora}
        formattedValue={formatNumber(ultimo[0]?.es_hora, 1)}
        period="lan-orduko BPG, EB-27 = 100, {ultimo[0]?.anio}"
        source="Eurostat"
        sparklineData={es.filter(d => d.productividad_hora_indice_ue != null).map(d => ({...d, y: d.productividad_hora_indice_ue}))}
    />
    <KpiCard
        title="Orduko produktibitate erreala 1995etik"
        value={ultimo[0]?.es_crec_hora}
        formattedValue="+{formatNumber(ultimo[0]?.es_crec_hora, 1)} %"
        period="EB-27: +{formatNumber(ultimo[0]?.ue_crec_hora, 1)} % · Alemania: +{formatNumber(ultimo[0]?.de_crec_hora, 1)} %"
        source="Eurostat"
        sparklineData={es.filter(d => d.productividad_hora_real_i1995 != null).map(d => ({...d, y: d.productividad_hora_real_i1995}))}
    />
    <KpiCard
        title="Enplegu-tasa (15-64)"
        value={ultimo[0]?.es_empleo}
        formattedValue="{formatNumber(ultimo[0]?.es_empleo, 1)} %"
        period="landunak 15 eta 64 urte bitarteko 100 pertsonako · EB-27: {formatNumber(ultimo[0]?.ue_empleo, 1)} %"
        source="Eurostat"
        sparklineData={es.filter(d => d.tasa_empleo_15_64_pct != null).map(d => ({...d, y: d.tasa_empleo_15_64_pct}))}
    />
</Grid>

<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'pib_pc_ppa')} />
<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'tasa_empleo')} />

## Europarekin bat egiten ari da Espainia?

Biztanleko BPG PPStan, EB-27ko batez bestekoa = 100. Espainia {formatNumber(hitos[0]?.pib_1995, 1)} izatetik (1995) {formatNumber(hitos[0]?.pib_2006, 1)} izatera igaro zen (2006), {formatNumber(hitos[0]?.pib_2013, 1)}era jaitsi zen 2013an, eta {ultimo[0]?.anio}an {formatNumber(ultimo[0]?.es_pib, 1)}ean dago: duela hiru hamarkadako maila bera. Aldi berean Italia {formatNumber(hitos_paises[0]?.it_1995, 0)}tik {formatNumber(hitos_paises[0]?.it_ult, 0)}ra igaro da, eta Portugal {formatNumber(hitos_paises[0]?.pt_1995, 0)}tik {formatNumber(hitos_paises[0]?.pt_ult, 0)}ra.

<LineChart
    data={convergencia}
    x=anio
    y=pib_hab_indice_ue
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="EB-27 = 100"
    startingAtZero={false}
    title="Biztanleko BPG PPStan (EB-27 = 100)"
>
    <ReferenceLine y=100 label="EB-27ko batez bestekoa" color="#64748b" />
</LineChart>

Serie luzeago batekin, Maddison Projectekoarekin (2011ko dolarrak erosteko ahalmenaren parekotasunean), ikusten da konbergentzia handia lehenago gertatu zela: Espainiako biztanleko BPGa Frantziakoaren % {formatNumber(largo_hitos[0]?.fr_1950, 0)} zen 1950ean eta % {formatNumber(largo_hitos[0]?.fr_1975, 0)} 1975ean, eta {largo_hitos[0]?.anio_ult}an % {formatNumber(largo_hitos[0]?.fr_ult, 0)} da.

<LineChart
    data={largo.filter(d => d.anio >= 1900)}
    x=anio
    y=espana_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="Espainia herrialdearen %tan"
    title="Espainiako biztanleko BPGa herrialde bakoitzekoaren %tan (1900-{largo_hitos[0]?.anio_ult})"
>
    <ReferenceLine y=100 label="Espainiaren berdina" color="#64748b" />
</LineChart>

<p class="text-xs text-gray-500"><em>Oharra: iturri akademikoa, ez-ofiziala (Maddison Project Database, Groningengo Unibertsitatea).</em></p>

## Zergatik ez du bat egiten? Biztanleko BPGaren lau osagaiak

Biztanleko BPGa lau faktoreren biderkadura da: lan-orduko ekoizten dena, landun bakoitzak lan egiten dituen orduak, 15 eta 64 urte bitarteko biztanleriaren zer zatik duen enplegua eta adin-talde horrek guztizkoan duen pisua. Eurostateko datuetatik egindako kalkulu propioa: barra bakoitza faktore batek EB-27rekiko aldeari egiten dion ekarpena da, puntu portzentualetan, eta lauen batura alde osoa da ([metodoa](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/productividad.md)).

Azken urtean ({brecha_ue_ult[0]?.anio}), Espainia EB-27tik % {formatNumber(-brecha_ue_ult[0]?.brecha_pct, 1)} beherago dago. Enplegu-tasak {formatNumber(-brecha_ue_ult[0]?.empleo, 1)} puntu kentzen ditu eta orduko produktibitateak {formatNumber(-brecha_ue_ult[0]?.productividad, 1)}; landun bakoitzeko orduek {formatNumber(brecha_ue_ult[0]?.horas, 1)} gehitzen dituzte eta demografiak (lan egiteko adinean batez bestekoak baino biztanle gehiago) {formatNumber(brecha_ue_ult[0]?.demografia, 1)}.

<BarChart
    data={brecha_ue}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="puntu portzentualak"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="Espainiaren biztanleko BPGaren aldea EB-27rekin, faktoreka (puntuak)"
/>

Alemaniarekin alderatuta aldea handiagoa da, % {formatNumber(-brecha_de_ult[0]?.brecha_pct, 1)}. Hemen orduko produktibitateak pisu handiagoa du ({formatNumber(brecha_de_ult[0]?.productividad, 1)} puntu) eta enpleguak ia bestenbeste ({formatNumber(brecha_de_ult[0]?.empleo, 1)}); Espainian landun bakoitzak ordu gehiago egiten ditu, eta horrek {formatNumber(brecha_de_ult[0]?.horas, 1)} puntu gehitzen ditu.

<BarChart
    data={brecha_de}
    x=anio
    y=contribucion_pp
    series=factor
    type=stacked
    sort=false
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="puntu portzentualak"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="Espainiaren biztanleko BPGaren aldea Alemaniarekin, faktoreka (puntuak)"
/>

<DataTable data={brecha_ult} rows=10>
    <Column id=pais_ref title="Zeinekin"/>
    <Column id=brecha_pct title="Alde osoa (%)" fmt='0.0' contentType=delta/>
    <Column id=productividad title="Orduko produktibitatea" fmt='0.0' contentType=delta/>
    <Column id=horas title="Landun bakoitzeko orduak" fmt='0.0' contentType=delta/>
    <Column id=empleo title="Enplegu-tasa" fmt='0.0' contentType=delta/>
    <Column id=demografia title="15-64 urteko biztanleria" fmt='0.0' contentType=delta/>
</DataTable>

## Orduko produktibitatea: lehen faktorea

Lan-orduko BPG PPStan (EB-27 = 100). 1995ean Espainiak orduko Europako batez bestekoak baino % {formatNumber(hitos[0]?.hora_1995 - 100, 1)} gehiago ekoizten zuen, EB-27k orduan oso atzeratuta zeuden ekialdeko herrialdeak barne hartzen dituelako; {ultimo[0]?.anio}an {formatNumber(ultimo[0]?.es_hora, 1)}ean dago.

<LineChart
    data={hora_ue}
    x=anio
    y=productividad_hora_indice_ue
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="EB-27 = 100"
    startingAtZero={false}
    title="Lan-orduko BPG PPStan (EB-27 = 100)"
>
    <ReferenceLine y=100 label="EB-27ko batez bestekoa" color="#64748b" />
</LineChart>

Ameriketako Estatu Batuak erreferentziatzat hartuta (ELGA, dolarrak erosteko ahalmenaren parekotasunean), Espainiak orduko Estatu Batuek ekoizten dutenaren % {formatNumber(hora_eeuu_ult[0]?.pib_hora_pct_eeuu, 0)} ekoizten du {hora_eeuu_ult[0]?.anio}an: {formatNumber(hora_eeuu_ult[0]?.pib_hora_usd_ppa, 0)} dolar orduko.

<LineChart
    data={hora_eeuu}
    x=anio
    y=pib_hora_pct_eeuu
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="Estatu Batuak = 100"
    startingAtZero={false}
    title="Lan-orduko BPG Estatu Batuetakoaren %tan (PPA dolarrak)"
/>

Maila erlatiboa besteek egiten dutenaren araberakoa da; hazkundea, herrialde bakoitzarena soilik. Orduko produktibitate erreala, 1995 = 100: ordutik % {formatNumber(ultimo[0]?.es_crec_hora, 1)} hazi da Espainian, EB-27ko % {formatNumber(ultimo[0]?.ue_crec_hora, 1)}, Alemaniako % {formatNumber(ultimo[0]?.de_crec_hora, 1)} eta Italiako % {formatNumber(ultimo[0]?.it_crec_hora, 1)}aren aldean.

<LineChart
    data={hora_real}
    x=anio
    y=productividad_hora_real_i1995
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="1995 = 100"
    startingAtZero={false}
    title="Lan-orduko produktibitate erreala (1995 = 100)"
/>

<DataTable data={periodos} rows=10>
    <Column id=pais title="Herrialdea"/>
    <Column id=p1995_2007 title="1995-2007 (% urtean)" fmt='0.0'/>
    <Column id=p2007_2019 title="2007-2019 (% urtean)" fmt='0.0'/>
    <Column id=p2019_ult title="2019tik (% urtean)" fmt='0.0'/>
    <Column id=acumulado title="Metatua 1995etik (%)" fmt='0.0'/>
</DataTable>

Higiezinen burbuilan (1995-2007) orduko produktibitatea ia ez zen hazi Espainian: enplegua batez ere eraikuntzan eta orduko balio erantsi txikiko zerbitzuetan hazi zen. 2008 eta 2013 artean igo egin zen, batez ere produktibitate txikiko lanpostuak suntsitu zirelako; konposizio-efektu bat da, eta ez du esan nahi langile bakoitzak gehiago ekoizten zuenik.

## Orduak eta enplegua: bigarren eta hirugarren faktoreak

Espainian landun bakoitzak {formatNumber(ultimo[0]?.es_horas, 0)} ordu egiten ditu urtean, EB-27ko {formatNumber(ultimo[0]?.ue_horas, 0)} orduko batez bestekoaren eta Alemaniako {formatNumber(ultimo[0]?.de_horas, 0)}en aldean; Alemanian lanaldi partziala zabalduago dago. Ordu gehiagok orduko produktibitate txikiagoaren zati bat konpentsatzen dute.

<LineChart
    data={horas}
    x=anio
    y=horas_ocupado
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="ordu urtean"
    startingAtZero={false}
    title="Landun bakoitzak urtean lan egindako orduak"
/>

EB-27rekin alderatuta, pisu handiena duen faktorea enplegua da. Landunak 15 eta 64 urte bitarteko 100 pertsonako: {formatNumber(ultimo[0]?.es_empleo, 1)} Espainian, {formatNumber(ultimo[0]?.ue_empleo, 1)} EB-27n eta {formatNumber(ultimo[0]?.de_empleo, 1)} Alemanian. Kontabilitate nazionaleko zatidura bat da (edozein adinetako landunak 15 eta 64 urte bitarteko biztanleriaren artean), ez BJIko enplegu-tasa; hori [langabezia eta enplegua](/eu/economia/paro) orrian dago.

<LineChart
    data={empleo}
    x=anio
    y=tasa_empleo_15_64_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="15 eta 64 urte bitarteko biztanleriaren %"
    startingAtZero={false}
    title="Landunak 15 eta 64 urte bitarteko 100 pertsonako"
/>

## Kapitala eta ukiezinak

Orduko produktibitatea igotzen da langile bakoitzak kapital gehiago duenean (makinak, eraikinak, softwarea) edo dagoena hobeto erabiltzen denean: faktore guztien produktibitatea, teknologia, antolaketa eta baliabideen esleipena biltzen dituena. Espainiako kapital finkoko inbertsioa BPGaren % {formatNumber(inversion_hitos[0]?.fbcf_2007, 1)}ra iritsi zen 2007an, batez ere etxebizitzetan, eta orain % {formatNumber(inversion_hitos[0]?.fbcf_ult, 1)} da.

<LineChart
    data={inversion}
    x=anio
    y=fbcf_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="BPGaren %"
    startingAtZero={false}
    title="Kapital finkoaren eraketa gordina (BPGaren %)"
/>

Jabetza intelektualeko inbertsioa (I+G, softwarea, datu-baseak) da produktibitatearen igoerarekin gehien lotzen dena. Espainian BPGaren % {formatNumber(inversion_hitos[0]?.pi_ult, 1)} da. Sektoreka eta autonomia-erkidegoka I+Gn egindako gastua [enpresak](/eu/economia/empresas) orrian dago.

<LineChart
    data={intangibles}
    x=anio
    y=propiedad_intelectual_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="BPGaren %"
    title="Jabetza intelektualeko produktuetako inbertsioa (BPGaren %)"
/>

ELGAk orduko produktibitatearen urteko hazkundea bi zatitan banatzen du: orduko kapital gehiago izatetik datorrena eta faktore guztien produktibitatea (FGP). Aldi bakoitzeko urteko batez bestekoa, puntu portzentualetan. Espainian, 1997 eta 2007 artean FGPk {formatNumber(-crecimiento_fuentes.find(d => d.cod_pais === 'ES' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)} puntu kendu zituen urtean; Alemanian, berriz, {formatNumber(crecimiento_fuentes.find(d => d.cod_pais === 'DE' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)} gehitzen zituen, eta Estatu Batuetan {formatNumber(crecimiento_fuentes.find(d => d.cod_pais === 'US' && d.periodo === '1997-2007' && d.fuente === 'Productividad total de los factores')?.aporte_pp, 2)}: inbertitu egin zen, baina eraginkortasunik irabazi gabe.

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
    title="Orduko produktibitatearen hazkundearen iturriak (puntuak urtean)"
/>

## Soldatak eta produktibitatea bereizi egin dira?

Indizeak, 2000 = 100, Espainiarako. Landun bakoitzeko produktibitate erreala eta soldatapeko bakoitzeko ordainsaria (soldata eta enpresaren kargurako kotizazioak), inflazioa bi modutara kenduta: kontsumo-prezioekin (KPIH), kobratzen duenak erosteko ahalmenean irabazten duena, eta BPGaren prezioekin, enpresari ekoizten duenaren arabera kostatzen zaiona. Bigarrena produktibitatea baino gutxiago hazten bada, soldatetara doan errenta-zatia jaitsi egiten da. 2000 eta {salarios_paises[0]?.anio} artean, Espainiako landun bakoitzeko produktibitate erreala % {formatNumber(salarios_paises.find(d => d.pais === 'España')?.productividad, 1)} hazi zen; soldatapeko bakoitzeko ordainsaria, % {formatNumber(salarios_paises.find(d => d.pais === 'España')?.salario_producto, 1)} BPGaren prezioekin eta % {formatNumber(salarios_paises.find(d => d.pais === 'España')?.salario_real, 1)} kontsumokoekin.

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
    title="Espainia: produktibitatea eta soldata erreala (2000 = 100)"
/>

<DataTable data={salarios_paises} rows=10>
    <Column id=pais title="Herrialdea"/>
    <Column id=productividad title="Landun bakoitzeko produktibitate erreala 2000tik (%)" fmt='0.0' contentType=delta/>
    <Column id=salario_real title="Ordainsari erreala (KPIH) 2000tik (%)" fmt='0.0' contentType=delta/>
    <Column id=salario_producto title="Ordainsaria BPGaren prezioekin 2000tik (%)" fmt='0.0' contentType=delta/>
    <Column id=remuneracion_asalariado_eur_real title="Soldatapeko bakoitzeko ordainsaria (€ konstanteak)" fmt='#,##0'/>
</DataTable>

Unitateko lan-kostuak BPG unitate bat ekoizteak soldatetan zenbat kostatzen duen neurtzen du. Merkataritza-bazkideetan baino gehiago igotzen bada, prezio-lehiakortasuna galtzen da. 2000 = 100 hartuta, Espainiakoa {formatNumber(hitos_paises[0]?.clu_es_2008, 0)}tik (2008) {formatNumber(hitos_paises[0]?.clu_es_2016, 0)}ra (2016) jaitsi zen, eta Alemaniakoa, berriz, {formatNumber(hitos_paises[0]?.clu_de_2008, 0)}tik {formatNumber(hitos_paises[0]?.clu_de_2016, 0)}ra igo zen.

<LineChart
    data={clu}
    x=anio
    y=clu_nominal_i2000
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="2000 = 100"
    startingAtZero={false}
    title="Unitateko lan-kostu nominala (2000 = 100)"
/>

## Enpresaren tamaina

Pertsona landun bakoitzeko balio erantsia enpresaren tamainaren arabera, industrian, eraikuntzan eta merkatu-zerbitzuetan (finantzak kanpo), {tamano[0]?.anio}an, urte horretako milaka eurotan. Herrialde guztietan enpresa handiek gehiago ekoizten dute langile bakoitzeko; Espainiaren aldea da mikroenpresetan enplegu gehiago duela: landunen % {formatNumber(tamano_cruce[0]?.es_micro_pct, 1)} 10 pertsona baino gutxiagoko enpresetan aritzen da, Alemaniako % {formatNumber(tamano_cruce[0]?.de_micro_pct, 1)}aren aldean.

<BarChart
    data={tamano}
    x=tamano
    y=productividad_miles_eur
    series=pais
    type=grouped
    sort=false
    yFmt='#,##0.0'
    yAxisTitle="milaka euro landun bakoitzeko"
    title="Lanaren itxurazko produktibitatea enpresaren tamainaren arabera, {tamano[0]?.anio} (milaka euro)"
/>

<BarChart
    data={tamano}
    x=tamano
    y=ocupados_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="landunen %"
    title="Enpleguaren banaketa enpresaren tamainaren arabera, {tamano[0]?.anio} (%)"
/>

Kalkulu propioa: Espainiak Alemaniaren tamainakako enplegu-banaketa izango balu, tamaina bakoitzeko Espainiako produktibitatearekin, landun bakoitzeko balio erantsia {formatNumber(tamano_cruce[0]?.es_real, 1)} milatik {formatNumber(tamano_cruce[0]?.es_con_estructura_de, 1)} mila eurora igaroko litzateke. Horrek Alemaniarekiko aldearen % {formatNumber(tamano_cruce[0]?.parte_estructura_pct, 0)} estaliko luke ({formatNumber(tamano_cruce[0]?.de_real, 1)} mila euro); gainerakoa Espainian enpresa-tamaina bakoitza produktibitate txikiagokoa delako da.

## Autonomia-erkidegoka

Erkidego bakoitzeko biztanleko BPG PPStan {ccaa_ult[0]?.anio}an, Espainiako batez bestekoaren %tan. {ccaa_ult[0]?.comunidad} da zerrendako lehena, {formatNumber(ccaa_ult[0]?.pib_hab_indice_espana, 0)}ekin, eta {ccaa_ult.slice(-1)[0]?.comunidad} azkena, {formatNumber(ccaa_ult.slice(-1)[0]?.pib_hab_indice_espana, 0)}ekin. Madrilek egunero jasotzen ditu Gaztela-Mantxan eta Gaztela eta Leonen bizi diren langileak, eta horrek bere biztanleko BPGa igotzen du.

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
        {id: 'pib_hab_indice_espana', title: 'Espainia = 100', fmt: '0.0'},
        {id: 'pib_hab_indice_ue', title: 'EB-27 = 100', fmt: '0'},
        {id: 'pib_hab_eur_real', title: 'Biztanleko BPG (€ konstanteak)', fmt: '#,##0'}
    ]}
/>

<DataTable data={ccaa_ult} rows=20>
    <Column id=comunidad title="Erkidegoa"/>
    <Column id=pib_hab_indice_espana title="BPG/biz. (Espainia = 100)" fmt='0.0'/>
    <Column id=pib_hab_indice_ue title="BPG/biz. (EB-27 = 100)" fmt='0'/>
    <Column id=cambio_ue_2000 title="Aldaketa EBrekin 2000tik (puntuak)" fmt='0' contentType=delta/>
    <Column id=pib_hab_eur_real title="BPG/biz. (€ konstanteak)" fmt='#,##0'/>
    <Column id=productividad_hora_indice_espana title="Orduko produktibitatea (Espainia = 100)" fmt='0.0'/>
    <Column id=tasa_empleo_15_64_pct title="Enplegu-tasa 15-64 (%)" fmt='0.0'/>
    <Column id=horas_ocupado title="Landun bakoitzeko orduak" fmt='#,##0'/>
</DataTable>

EB-27rekin alderatuta, 19 autonomia-erkidego eta -hirietatik {ccaa_resumen[0]?.pierden}k indize txikiagoa dute {ccaa_ult[0]?.anio}an 2000an baino. Haien artean, aldea ia ez da murriztu: biztanleko BPGaren sakabanatzea (aldakuntza-koefizientea, Ceuta eta Melilla gabe) % {formatNumber(dispersion[0]?.coef_variacion_pct, 1)} zen 2000n eta % {formatNumber(dispersion.slice(-1)[0]?.coef_variacion_pct, 1)} da {dispersion.slice(-1)[0]?.anio}an; 2008ra arte jaitsi zen eta krisiarekin berriro igo zen.

<LineChart
    data={ccaa_ue}
    echartsOptions={{ eventos: { gobiernos: false } }}
    x=anio
    y=pib_hab_indice_ue
    series=nombre
    xFmt='0'
    yFmt='0'
    yAxisTitle="EB-27 = 100"
    startingAtZero={false}
    title="Biztanleko BPG PPStan erkidegoka (EB-27 = 100)"
>
    <ReferenceLine y=100 label="EB-27ko batez bestekoa" color="#64748b" />
</LineChart>

<LineChart
    data={dispersion}
    echartsOptions={{ eventos: { gobiernos: false } }}
    x=anio
    y=coef_variacion_pct
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="aldakuntza-koefizientea (%)"
    startingAtZero={false}
    title="Biztanleko BPGaren sakabanatzea erkidegoen artean"
/>

### Zergatik dagoen erkidego bakoitza batez bestekotik gora edo behera

Lau faktoreko deskonposizio bera, orain erkidego bakoitzarena Espainiako batez bestekoarekin alderatuta (Eurostateko datuetatik egindako kalkulu propioa). Euskadin orduko produktibitateak du pisurik handiena; Madrilen, enplegu-tasak; Andaluzian eta Kanarietan enpleguak zein produktibitateak kentzen dute.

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
    title="Biztanleko BPGaren aldea Espainiako batez bestekoarekin, faktoreka, {brecha_ccaa_ult[0]?.anio} (puntuak)"
/>

Aukeratu erkidego bat Espainiako batez bestekoarekiko aldearen bilakaera eta zein faktoretatik datorren ikusteko.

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
    yAxisTitle="puntu portzentualak"
    colorPalette={['#1d4ed8', '#f59e0b', '#dc2626', '#0f766e']}
    title="{brecha_ccaa_serie[0]?.ccaa}: aldea Espainiako batez bestekoarekin, faktoreka (puntuak)"
/>

---

**Iturriak:** Eurostat, kontabilitate nazionala: [nama_10_lp_ulc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_lp_ulc/default/table) (produktibitatea, orduak, enplegua, unitateko lan-kostuak, ordainsaria), [nama_10_pc](https://ec.europa.eu/eurostat/databrowser/view/nama_10_pc/default/table) (biztanleko BPG PPStan), [nama_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10_gdp/default/table) (BPG, kapital finkoaren eraketa gordina, deflatorea) eta [nama_10_an6](https://ec.europa.eu/eurostat/databrowser/view/nama_10_an6/default/table) (inbertsioa aktibo motaren arabera); demografia: [demo_pjanind](https://ec.europa.eu/eurostat/databrowser/view/demo_pjanind/default/table) eta [demo_r_pjanaggr3](https://ec.europa.eu/eurostat/databrowser/view/demo_r_pjanaggr3/default/table); eskualde-kontuak: [nama_10r_2gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_2gdp/default/table), [nama_10r_2emhrw](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_2emhrw/default/table), [nama_10r_3empers](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_3empers/default/table) eta [nama_10r_3popgdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10r_3popgdp/default/table) (Eurostatek INEren Eskualde Kontabilitatearekin egiten ditu); enpresen egitura-estatistikak: [sbs_sc_ovw](https://ec.europa.eu/eurostat/databrowser/view/sbs_sc_ovw/default/table). [ELGA, produktibitate-datu basea](https://data-explorer.oecd.org/vis?df[ds]=dsDisseminateFinalDMZ&df[id]=DSD_PDB%40DF_PDB&df[ag]=OECD.SDD.TPS) (produktibitatea PPA dolarretan eta hazkundearen kontabilitatea). [Maddison Project Database 2023](https://www.rug.nl/ggdc/historicaldevelopment/maddison/releases/maddison-project-database-2023) (Groningengo Unibertsitatea, CC BY 4.0; iturri akademikoa, ez-ofiziala).

**Oharrak:** PPSko zifrak urte berean herrialdeak eta erkidegoak alderatzeko dira; herrialde bakoitzaren denboran zeharreko bilakaera produktibitate errealarekin (bolumena) neurtzen da. Orri honetako enplegu-tasak kontabilitate nazionaleko landunak (adin guztietakoak, herrialdean lan egiten duten ez-egoiliarrak barne) 15 eta 64 urte bitarteko biztanleriaren artean zatitzen ditu. Erkidegoetan landunak lantokiaren arabera zenbatzen dira eta biztanleria bizilekuaren arabera. Aldearen deskonposizioa eta enpresa-tamainakako kalkulua kalkulu propioak dira; metodoa, formulak eta mugak [docs/elaboracion-propia/productividad.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/productividad.md) fitxategian daude. Euro konstanteek herrialde bakoitzeko KPIH (Eurostat) edo Espainiako KPI (INE) erabiltzen dute.
