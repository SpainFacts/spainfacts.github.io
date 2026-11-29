---
title: "Families: couples, weddings, divorces and children"
description: "Marriages and divorces per 1,000 inhabitants since 1975, age at marriage and at first child, civil and same-sex weddings, joint custody, births outside marriage, household types and early childcare, by region and compared with the EU (INE, Eurostat)."
i18n_origen: c34b07d7ca18
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql mat
SELECT CAST(anio AS INTEGER) AS anio, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    matrimonios, matrimonios_mismo_sexo, matrimonios_mismo_sexo_pct, tasa_nupcialidad_por_1000_hab,
    edad_primer_matrimonio_hombres, edad_primer_matrimonio_mujeres,
    matrimonios_civiles_pct, matrimonios_extranjero, matrimonios_extranjero_pct
FROM mother.familias_matrimonios
WHERE nivel = 'pais'
ORDER BY anio
```

```sql mat_ult
SELECT a.*, p.anio AS anio_primero, p.matrimonios AS matrimonios_primero,
    p.tasa_nupcialidad_por_1000_hab AS tasa_primero,
    p.edad_primer_matrimonio_mujeres AS edad_m_primero, p.edad_primer_matrimonio_hombres AS edad_h_primero,
    c.anio AS anio_civil_primero, c.matrimonios_civiles_pct AS civiles_primero,
    s.matrimonios_mismo_sexo AS mismo_sexo_primero
FROM ${mat} a
CROSS JOIN (SELECT * FROM ${mat} WHERE tasa_nupcialidad_por_1000_hab IS NOT NULL ORDER BY anio LIMIT 1) p
CROSS JOIN (SELECT * FROM ${mat} WHERE matrimonios_civiles_pct IS NOT NULL ORDER BY anio LIMIT 1) c
CROSS JOIN (SELECT * FROM ${mat} WHERE anio = 2005) s
WHERE a.tasa_nupcialidad_por_1000_hab IS NOT NULL
ORDER BY a.anio DESC
LIMIT 1
```

```sql rup
SELECT CAST(anio AS INTEGER) AS anio, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    divorcios, separaciones, nulidades, tasa_divorcios_por_1000_hab,
    indicador_coyuntural_divorcialidad, indicador_coyuntural_nupcialidad,
    edad_media_divorcio_hombres, edad_media_divorcio_mujeres, divorcios_contenciosos_pct,
    divorcios_por_100_matrimonios, divorcio_probabilidad_pct
FROM mother.familias_rupturas
WHERE nivel = 'pais'
ORDER BY anio
```

```sql rup_ult
SELECT a.*, c.anio AS anio_completo, c.divorcios AS divorcios_completo, c.tasa_divorcios_por_1000_hab AS tasa_completo,
    c.divorcios_por_100_matrimonios AS por_100_completo, c.divorcio_probabilidad_pct AS probabilidad_completo,
    c.indicador_coyuntural_divorcialidad AS icd_completo, c.indicador_coyuntural_nupcialidad AS icn_completo,
    c.edad_media_divorcio_hombres AS edad_div_h, c.edad_media_divorcio_mujeres AS edad_div_m,
    m.anio AS anio_max, m.divorcios AS divorcios_max
FROM ${rup} a
CROSS JOIN (SELECT * FROM ${rup} WHERE tasa_divorcios_por_1000_hab IS NOT NULL ORDER BY anio DESC LIMIT 1) c
CROSS JOIN (SELECT * FROM ${rup} ORDER BY divorcios DESC LIMIT 1) m
ORDER BY a.anio DESC
LIMIT 1
```

```sql nac
SELECT CAST(anio AS INTEGER) AS anio, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    nacimientos, nacidos_madre_no_casada_pct, nacimientos_madre_40_mas, nacimientos_madre_40_mas_pct,
    nacimientos_madre_menor_20_pct
FROM mother.familias_nacimientos
WHERE nivel = 'pais'
ORDER BY anio
```

```sql nac_ult
SELECT a.*, p.anio AS anio_primero, p.nacidos_madre_no_casada_pct AS no_casada_primero,
    p.nacimientos_madre_40_mas_pct AS madre_40_primero,
    n.anio AS anio_min_40, n.nacimientos_madre_40_mas_pct AS min_40
FROM ${nac} a
CROSS JOIN (SELECT * FROM ${nac} ORDER BY anio LIMIT 1) p
CROSS JOIN (SELECT * FROM ${nac} ORDER BY nacimientos_madre_40_mas_pct LIMIT 1) n
ORDER BY a.anio DESC
LIMIT 1
```

```sql ue
SELECT cod_pais,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    CAST(anio AS INTEGER) AS anio, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    tasa_nupcialidad_por_1000_hab, tasa_divorcios_por_1000_hab, divorcios_por_100_matrimonios,
    edad_primer_matrimonio_mujeres, edad_primer_hijo, nacidos_fuera_matrimonio_pct, edad_emancipacion
FROM mother.familias_ue
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, cod_pais
```

```sql ue_ult
SELECT
    max(tasa_divorcios_por_1000_hab) FILTER (WHERE cod_pais = 'EU27_2020' AND anio = (SELECT max(anio) FROM mother.familias_ue WHERE cod_pais = 'EU27_2020' AND tasa_divorcios_por_1000_hab IS NOT NULL)) AS ue_divorcios,
    max(tasa_nupcialidad_por_1000_hab) FILTER (WHERE cod_pais = 'EU27_2020' AND anio = (SELECT max(anio) FROM mother.familias_ue WHERE cod_pais = 'EU27_2020' AND tasa_nupcialidad_por_1000_hab IS NOT NULL)) AS ue_nupcialidad,
    max(nacidos_fuera_matrimonio_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND anio = (SELECT max(anio) FROM mother.familias_ue WHERE cod_pais = 'EU27_2020' AND nacidos_fuera_matrimonio_pct IS NOT NULL)) AS ue_fuera,
    max(edad_primer_hijo) FILTER (WHERE cod_pais = 'EU27_2020' AND anio = (SELECT max(anio) FROM mother.familias_ue WHERE cod_pais = 'EU27_2020' AND edad_primer_hijo IS NOT NULL)) AS ue_primer_hijo,
    max(tasa_divorcios_por_1000_hab) FILTER (WHERE cod_pais = 'ES' AND anio = 1981) AS es_divorcios_1981,
    max(tasa_divorcios_por_1000_hab) FILTER (WHERE cod_pais = 'ES' AND anio = 2006) AS es_divorcios_2006
FROM mother.familias_ue
```

```sql ue_paises
WITH ult AS (
    SELECT cod_pais, pais,
        arg_max(tasa_divorcios_por_1000_hab, anio) FILTER (WHERE tasa_divorcios_por_1000_hab IS NOT NULL) AS tasa_divorcios,
        max(anio) FILTER (WHERE tasa_divorcios_por_1000_hab IS NOT NULL) AS anio_divorcios,
        arg_max(nacidos_fuera_matrimonio_pct, anio) FILTER (WHERE nacidos_fuera_matrimonio_pct IS NOT NULL) AS fuera_matrimonio,
        max(anio) FILTER (WHERE nacidos_fuera_matrimonio_pct IS NOT NULL) AS anio_fuera,
        arg_max(edad_primer_matrimonio_mujeres, anio) FILTER (WHERE edad_primer_matrimonio_mujeres IS NOT NULL) AS edad_boda_mujeres,
        max(anio) FILTER (WHERE edad_primer_matrimonio_mujeres IS NOT NULL) AS anio_boda
    FROM mother.familias_ue
    WHERE anio >= 2015
    GROUP BY cod_pais, pais
)
SELECT CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS pais,
    tasa_divorcios, anio_divorcios, fuera_matrimonio, anio_fuera, edad_boda_mujeres, anio_boda,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM ult
ORDER BY tasa_divorcios DESC NULLS LAST
```

# 💍 Families: couples, weddings, divorces and children

How many couples marry and divorce in Spain relative to its population, at what age and in what form, how many children are born outside marriage, what households look like and how many young children attend early childhood education. Each figure is compared with the EU average and with Germany, France, Italy and Portugal, and across regions. Births, children per woman and mothers' mean age are in [Births](/en/demografia/natalidad); household size, in [Households](/en/demografia/hogares); the age at which young people leave home, in [Young people](/en/sociedad/jovenes).

<Grid cols=4>
    <KpiCard
        title="Marriages per 1,000 inhabitants"
        value={mat_ult[0]?.tasa_nupcialidad_por_1000_hab}
        formattedValue="{formatNumber(mat_ult[0]?.tasa_nupcialidad_por_1000_hab, 2)}"
        period="{mat_ult[0]?.anio} · {formatNumber(mat_ult[0]?.tasa_primero, 2)} in {mat_ult[0]?.anio_primero} · EU-27 average: {formatNumber(ue_ult[0]?.ue_nupcialidad, 1)}"
        source="INE"
        sparklineData={mat.filter(d => d.tasa_nupcialidad_por_1000_hab !== null).map(d => ({...d, y: d.tasa_nupcialidad_por_1000_hab}))}
    />
    <KpiCard
        title="Divorces per 1,000 inhabitants"
        value={rup_ult[0]?.tasa_completo}
        formattedValue="{formatNumber(rup_ult[0]?.tasa_completo, 2)}"
        period="{rup_ult[0]?.anio_completo} · EU-27 average: {formatNumber(ue_ult[0]?.ue_divorcios, 1)}"
        source="INE"
        sparklineData={rup.filter(d => d.tasa_divorcios_por_1000_hab !== null).map(d => ({...d, y: d.tasa_divorcios_por_1000_hab}))}
    />
    <KpiCard
        title="Mean age at first marriage"
        value={mat_ult[0]?.edad_primer_matrimonio_mujeres}
        formattedValue="{formatNumber(mat_ult[0]?.edad_primer_matrimonio_mujeres, 1)} years"
        period="women, {mat_ult[0]?.anio} · men: {formatNumber(mat_ult[0]?.edad_primer_matrimonio_hombres, 1)} · {formatNumber(mat_ult[0]?.edad_m_primero, 1)} in {mat_ult[0]?.anio_primero}"
        source="INE"
        sparklineData={mat.filter(d => d.edad_primer_matrimonio_mujeres !== null).map(d => ({...d, y: d.edad_primer_matrimonio_mujeres}))}
    />
    <KpiCard
        title="Births to unmarried mothers"
        value={nac_ult[0]?.nacidos_madre_no_casada_pct}
        formattedValue="{formatNumber(nac_ult[0]?.nacidos_madre_no_casada_pct, 1)} %"
        period="{nac_ult[0]?.anio} · {formatNumber(nac_ult[0]?.no_casada_primero, 1)} % in {nac_ult[0]?.anio_primero} · EU-27: {formatNumber(ue_ult[0]?.ue_fuera, 1)} %"
        source="INE"
        sparklineData={nac.map(d => ({...d, y: d.nacidos_madre_no_casada_pct}))}
    />
</Grid>

## Are people marrying less?

In {mat_ult[0]?.anio} there were **{formatNumber(mat_ult[0]?.tasa_nupcialidad_por_1000_hab, 2)} marriages per 1,000 inhabitants**, compared with {formatNumber(mat_ult[0]?.tasa_primero, 2)} in {mat_ult[0]?.anio_primero}. In absolute numbers there were {formatNumber(mat_ult[0]?.matrimonios, 0)} weddings, against {formatNumber(mat_ult[0]?.matrimonios_primero, 0)} in {mat_ult[0]?.anio_primero}, when the population was much smaller. The EU-27 average is {formatNumber(ue_ult[0]?.ue_nupcialidad, 1)} marriages per 1,000 inhabitants. The slump in 2020 was caused by the pandemic.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.tasa_nupcialidad_por_1000_hab !== null && d.anio >= 1975)}
        x=anio_txt
        y=tasa_nupcialidad_por_1000_hab
        series=territorio
        yFmt='0.0'
        yAxisTitle="per 1,000 inhabitants"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Marriages per 1,000 inhabitants"
    />
    <BarChart
        data={mat.filter(d => d.matrimonios_civiles_pct !== null)}
        x=anio_txt
        y=matrimonios_civiles_pct
        yFmt='0"%"'
        fillColor="#7c3aed"
        yAxisTitle="% of weddings"
        title="Civil-only weddings, % of total"
    />
</Grid>

In {mat_ult[0]?.anio}, **{formatNumber(mat_ult[0]?.matrimonios_civiles_pct, 1)} %** of weddings were civil only, compared with {formatNumber(mat_ult[0]?.civiles_primero, 1)} % in {mat_ult[0]?.anio_civil_primero}. Since the law of July 2005 same-sex couples can marry: in {mat_ult[0]?.anio} there were {formatNumber(mat_ult[0]?.matrimonios_mismo_sexo, 0)} such weddings, {formatNumber(mat_ult[0]?.matrimonios_mismo_sexo_pct, 1)} % of the total ({formatNumber(mat_ult[0]?.mismo_sexo_primero, 0)} in the six months of 2005). In {formatNumber(mat_ult[0]?.matrimonios_extranjero_pct, 1)} % of weddings at least one spouse was a foreign national.

```sql mat_tipos
SELECT anio_txt, 'Mismo sexo' AS tipo, matrimonios_mismo_sexo_pct AS pct FROM ${mat} WHERE matrimonios_mismo_sexo_pct IS NOT NULL
UNION ALL
SELECT anio_txt, 'Con al menos un cónyuge extranjero', matrimonios_extranjero_pct FROM ${mat} WHERE matrimonios_extranjero_pct IS NOT NULL
ORDER BY anio_txt
```

<LineChart
    data={mat_tipos}
    x=anio_txt
    y=pct
    series=tipo
    yFmt='0.0"%"'
    yAxisTitle="% of weddings"
    colorPalette={['#db2777', '#0f766e']}
    title="Same-sex weddings and weddings with a foreign spouse, % of total"
/>

## At what age? The family calendar is getting later

```sql calendario
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, 'Salida del hogar de los padres (mujeres)' AS hito, edad_emancipacion_mujeres AS edad FROM mother.familias_calendario WHERE edad_emancipacion_mujeres IS NOT NULL
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR), 'Primer hijo (madres)', edad_primer_hijo FROM mother.familias_calendario WHERE edad_primer_hijo IS NOT NULL
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR), 'Primer matrimonio (mujeres)', edad_primer_matrimonio_mujeres FROM mother.familias_calendario WHERE edad_primer_matrimonio_mujeres IS NOT NULL
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR), 'Primer matrimonio (hombres)', edad_primer_matrimonio_hombres FROM mother.familias_calendario WHERE edad_primer_matrimonio_hombres IS NOT NULL
ORDER BY anio_txt
```

```sql cal_res
SELECT
    max(anio) FILTER (WHERE edad_primer_hijo IS NOT NULL AND edad_primer_matrimonio_mujeres IS NOT NULL) AS anio_ult,
    arg_max(edad_primer_hijo, anio) FILTER (WHERE edad_primer_hijo IS NOT NULL AND edad_primer_matrimonio_mujeres IS NOT NULL) AS hijo_ult,
    arg_max(edad_primer_matrimonio_mujeres, anio) FILTER (WHERE edad_primer_hijo IS NOT NULL AND edad_primer_matrimonio_mujeres IS NOT NULL) AS boda_ult,
    arg_max(edad_emancipacion_mujeres, anio) FILTER (WHERE edad_primer_hijo IS NOT NULL AND edad_emancipacion_mujeres IS NOT NULL) AS eman_ult,
    min(anio) FILTER (WHERE edad_primer_matrimonio_mujeres IS NOT NULL) AS anio_ini,
    arg_min(edad_primer_hijo, anio) FILTER (WHERE edad_primer_matrimonio_mujeres IS NOT NULL) AS hijo_ini,
    arg_min(edad_primer_matrimonio_mujeres, anio) FILTER (WHERE edad_primer_matrimonio_mujeres IS NOT NULL) AS boda_ini,
    min(anio) FILTER (WHERE edad_primer_hijo < edad_primer_matrimonio_mujeres) AS anio_cruce
FROM mother.familias_calendario
```

In {cal_res[0]?.anio_ini} Spanish women first married, on average, at {formatNumber(cal_res[0]?.boda_ini, 1)} and had their first child at {formatNumber(cal_res[0]?.hijo_ini, 1)}. In {cal_res[0]?.anio_ult}, at **{formatNumber(cal_res[0]?.boda_ult, 1)}** and **{formatNumber(cal_res[0]?.hijo_ult, 1)}**; and they left their parents' home, on average, at {formatNumber(cal_res[0]?.eman_ult, 1)}. Since {cal_res[0]?.anio_cruce} the first child comes before the first wedding: many couples have children without marrying, or never marry.

<LineChart
    data={calendario}
    x=anio_txt
    y=edad
    series=hito
    yFmt='0.0'
    yAxisTitle="years"
    startingAtZero={false}
    colorPalette={['#0f766e', '#db2777', '#7c3aed', '#c4b5fd']}
    title="Mean age at each milestone of the family calendar in Spain"
/>

<p class="text-xs text-gray-500">SpainFacts calculation based on INE (mean age at first marriage and of the mother at first child) and Eurostat (estimated mean age at leaving the parental home, since 2000). They are averages of different people at each milestone, not the life course of the same people. Method in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md">docs/elaboracion-propia/familias.md</a>.</p>

<BarChart
    data={ue_paises.filter(d => d.edad_boda_mujeres !== null).sort((a, b) => b.edad_boda_mujeres - a.edad_boda_mujeres)}
    x=pais
    y=edad_boda_mujeres
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Women's mean age at first marriage in the EU (latest year with data since 2015)"
/>

## How many marriages end in divorce?

Divorce has been legal in Spain since 1981. The law of July 2005 allowed divorce without prior separation or stating a cause: in 2006 the rate jumped to {formatNumber(ue_ult[0]?.es_divorcios_2006, 2)} divorces per 1,000 inhabitants, the highest in the series, and it has fallen since. In {rup_ult[0]?.anio_completo} there were **{formatNumber(rup_ult[0]?.tasa_completo, 2)} divorces per 1,000 inhabitants** ({formatNumber(rup_ult[0]?.divorcios_completo, 0)} divorces), compared with an EU-27 average of {formatNumber(ue_ult[0]?.ue_divorcios, 1)}. According to INE's judicial statistics, {formatNumber(rup_ult[0]?.divorcios, 0)} divorces, {formatNumber(rup_ult[0]?.separaciones, 0)} separations and {formatNumber(rup_ult[0]?.nulidades, 0)} annulments were granted in {rup_ult[0]?.anio}.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.tasa_divorcios_por_1000_hab !== null && d.anio >= 1975)}
        x=anio_txt
        y=tasa_divorcios_por_1000_hab
        series=territorio
        yFmt='0.0'
        yAxisTitle="per 1,000 inhabitants"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Divorces per 1,000 inhabitants"
    />
    <BarChart
        data={ue_paises.filter(d => d.tasa_divorcios !== null)}
        x=pais
        y=tasa_divorcios
        series=grupo
        swapXY=true
        sort=false
        yFmt='0.0'
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
        title="Divorces per 1,000 inhabitants in the EU (latest year with data since 2015)"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat series, which for Spain starts in 1981. Germany and France have stopped reporting this figure to Eurostat in recent years; the bar uses each country's latest available year.</p>

```sql prob
SELECT anio_txt, 'Divorcios por cada 100 bodas del mismo año' AS indicador, divorcios_por_100_matrimonios AS valor FROM ${rup} WHERE divorcios_por_100_matrimonios IS NOT NULL AND anio >= 2006
UNION ALL
SELECT anio_txt, 'Probabilidad aproximada de divorcio (%)', divorcio_probabilidad_pct FROM ${rup} WHERE divorcio_probabilidad_pct IS NOT NULL AND anio >= 2006
ORDER BY anio_txt
```

With the behaviour of {rup_ult[0]?.anio_completo}, each person would marry {formatNumber(rup_ult[0]?.icn_completo, 2)} times on average over their lifetime and divorce {formatNumber(rup_ult[0]?.icd_completo, 2)} times. Dividing one figure by the other, **about {formatNumber(rup_ult[0]?.probabilidad_completo, 0)} in every 100 marriages would end in divorce**. Another way of looking at it: that year there were {formatNumber(rup_ult[0]?.por_100_completo, 0)} divorces for every 100 weddings, although a year's divorces come from weddings held in many different years. Men divorce at {formatNumber(rup_ult[0]?.edad_div_h, 1)} on average and women at {formatNumber(rup_ult[0]?.edad_div_m, 1)}.

<LineChart
    data={prob}
    x=anio_txt
    y=valor
    series=indicador
    yFmt='0'
    colorPalette={['#64748b', '#b91c1c']}
    title="Divorces per 100 weddings and approximate probability of divorce"
/>

<p class="text-xs text-gray-500">SpainFacts calculation based on INE. Approximate probability = total divorce rate ÷ total marriage rate. It is a single-year measure, not the follow-up of a real generation: it soars in 2020 because the pandemic sank the number of weddings. From 2006 (first full year after the 2005 law). Method and limitations in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md">docs/elaboracion-propia/familias.md</a>.</p>

## What are divorces like? Children and custody

```sql perfil
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, CAST(anio AS INTEGER) AS anio, dimension, categoria, orden, divorcios, divorcios_pct
FROM mother.familias_divorcios_perfil
WHERE nivel = 'pais'
ORDER BY anio, dimension, orden
```

```sql custodia_res
SELECT
    max(anio) AS anio_ult, min(anio) AS anio_ini,
    arg_max(divorcios_pct, anio) FILTER (WHERE categoria = 'Custodia compartida') AS compartida_ult,
    arg_min(divorcios_pct, anio) FILTER (WHERE categoria = 'Custodia compartida') AS compartida_ini,
    arg_max(divorcios_pct, anio) FILTER (WHERE categoria = 'Madre') AS madre_ult,
    arg_max(divorcios_pct, anio) FILTER (WHERE categoria = 'Padre') AS padre_ult,
    arg_max(divorcios_pct, anio) FILTER (WHERE categoria = 'Con hijos menores') AS hijos_ult,
    arg_max(divorcios_pct, anio) FILTER (WHERE categoria = '20 y más años') AS largos_ult,
    arg_max(divorcios_pct, anio) FILTER (WHERE categoria IN ('Menos de 1 año')) AS menos1_ult
FROM ${perfil}
```

In {custodia_res[0]?.anio_ult}, {formatNumber(custodia_res[0]?.hijos_ult, 1)} % of divorces involved couples with minor children. When custody has to be decided, **joint custody** was agreed or ordered in **{formatNumber(custodia_res[0]?.compartida_ult, 1)} %** of cases, compared with {formatNumber(custodia_res[0]?.compartida_ini, 1)} % in {custodia_res[0]?.anio_ini}; the mother got custody in {formatNumber(custodia_res[0]?.madre_ult, 1)} % and the father in {formatNumber(custodia_res[0]?.padre_ult, 1)} %. {formatNumber(custodia_res[0]?.largos_ult, 1)} % of the marriages that ended in divorce had lasted 20 years or more.

<Grid cols=2>
    <BarChart
        data={perfil.filter(d => d.dimension === 'custodia')}
        x=anio_txt
        y=divorcios_pct
        series=categoria
        type=stacked
        yFmt='0"%"'
        colorPalette={['#db2777', '#7c3aed', '#1d4ed8', '#94a3b8']}
        yAxisTitle="% of divorces with custody"
        title="Who gets custody of minor children?"
    />
    <BarChart
        data={perfil.filter(d => d.dimension === 'duracion' && d.anio === custodia_res[0]?.anio_ult)}
        x=categoria
        y=divorcios_pct
        sort=false
        yFmt='0.0"%"'
        fillColor="#64748b"
        title="Divorces by length of marriage, {custodia_res[0]?.anio_ult} (%)"
    />
</Grid>

<p class="text-xs text-gray-500">Custody: only divorces between people of different sex with minor children to decide on. «Otros» (others): grandparents, other relatives or institutions. Source: INE, Annulments, Separations and Divorces Statistics; includes divorces before a notary or court clerk.</p>

## Children outside marriage and older mothers

In {nac_ult[0]?.anio}, **{formatNumber(nac_ult[0]?.nacidos_madre_no_casada_pct, 1)} %** of children were born to an unmarried mother, compared with {formatNumber(nac_ult[0]?.no_casada_primero, 1)} % in {nac_ult[0]?.anio_primero}; in the EU-27 the figure is {formatNumber(ue_ult[0]?.ue_fuera, 1)} %. One in every {formatNumber(100 / nac_ult[0]?.nacimientos_madre_40_mas_pct, 0)} births ({formatNumber(nac_ult[0]?.nacimientos_madre_40_mas_pct, 1)} %) was to a mother aged 40 or over: {formatNumber(nac_ult[0]?.nacimientos_madre_40_mas, 0)} children. In {nac_ult[0]?.anio_min_40} they were {formatNumber(nac_ult[0]?.min_40, 1)} %, the lowest in the series; in {nac_ult[0]?.anio_primero}, when large families were more common, {formatNumber(nac_ult[0]?.madre_40_primero, 1)} %.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.nacidos_fuera_matrimonio_pct !== null && d.anio >= 1975)}
        x=anio_txt
        y=nacidos_fuera_matrimonio_pct
        series=territorio
        yFmt='0"%"'
        yAxisTitle="% of births"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Births outside marriage (% of total)"
    />
    <LineChart
        data={ue.filter(d => d.edad_primer_hijo !== null)}
        x=anio_txt
        y=edad_primer_hijo
        series=territorio
        yFmt='0.0'
        yAxisTitle="years"
        startingAtZero={false}
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Mother's mean age at first child"
    />
</Grid>

```sql edades_madre
SELECT anio_txt, 'Madres de 40 años o más' AS grupo, nacimientos_madre_40_mas_pct AS pct FROM ${nac}
UNION ALL
SELECT anio_txt, 'Madres de menos de 20 años', nacimientos_madre_menor_20_pct FROM ${nac}
ORDER BY anio_txt
```

<LineChart
    data={edades_madre}
    x=anio_txt
    y=pct
    series=grupo
    yFmt='0.0"%"'
    yAxisTitle="% of births"
    colorPalette={['#7c3aed', '#f59e0b']}
    title="Births to mothers aged 40 or over and under 20, % of total"
/>

<p class="text-xs text-gray-500">Unmarried mother: single, separated, divorced or widowed at the time of birth, whether or not living with a partner. INE's 2018 Fertility Survey (desired versus actual children) is not available in INE's API and is not included.</p>

## How do people live? Household types

```sql hogares
SELECT CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio, cod_pais,
    CAST(anio AS INTEGER) AS anio, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, tipo_hogar_cod, tipo_hogar, orden, hogares_pct
FROM mother.familias_hogares_ue
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, orden
```

```sql hogares_ult
SELECT tipo_hogar, orden,
    max(hogares_pct) FILTER (WHERE cod_pais = 'ES') AS espana,
    max(hogares_pct) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
    max(hogares_pct) FILTER (WHERE cod_pais = 'DE') AS alemania,
    max(hogares_pct) FILTER (WHERE cod_pais = 'FR') AS francia,
    max(hogares_pct) FILTER (WHERE cod_pais = 'IT') AS italia,
    max(hogares_pct) FILTER (WHERE cod_pais = 'PT') AS portugal,
    max(anio) AS anio
FROM ${hogares}
WHERE anio = (SELECT max(anio) FROM ${hogares} WHERE cod_pais = 'ES')
  AND tipo_hogar_cod NOT IN ('M1', 'F1', 'DCH', 'NDCH')
GROUP BY tipo_hogar, orden
ORDER BY orden
```

```sql hog_res
SELECT max(anio) AS anio,
    arg_max(espana, orden) FILTER (WHERE tipo_hogar LIKE 'Una persona sola') AS solos,
    arg_max(ue, orden) FILTER (WHERE tipo_hogar LIKE 'Una persona sola') AS solos_ue,
    arg_max(espana, orden) FILTER (WHERE tipo_hogar LIKE 'Una persona sola de 65%') AS solos_65,
    arg_max(espana, orden) FILTER (WHERE tipo_hogar LIKE 'Un adulto con hijos%') AS monoparental,
    arg_max(ue, orden) FILTER (WHERE tipo_hogar LIKE 'Un adulto con hijos%') AS monoparental_ue,
    arg_max(espana, orden) FILTER (WHERE tipo_hogar = 'Tres o más adultos sin hijos dependientes') AS tres_adultos,
    arg_max(ue, orden) FILTER (WHERE tipo_hogar = 'Tres o más adultos sin hijos dependientes') AS tres_adultos_ue
FROM ${hogares_ult}
```

In {hog_res[0]?.anio}, {formatNumber(hog_res[0]?.solos, 1)} % of Spanish households were one person living alone (EU-27 average: {formatNumber(hog_res[0]?.solos_ue, 1)} %), and in {formatNumber(hog_res[0]?.solos_65, 1)} % that person was 65 or over. Single-parent households (one adult with dependent children) were {formatNumber(hog_res[0]?.monoparental, 1)} % ({formatNumber(hog_res[0]?.monoparental_ue, 1)} % in the EU). Households of **three or more adults without dependent children** weigh more in Spain than in the EU ({formatNumber(hog_res[0]?.tres_adultos, 1)} % against {formatNumber(hog_res[0]?.tres_adultos_ue, 1)} %): adult children still living with their parents and multigenerational households.

<DataTable data={hogares_ult} rows=all>
    <Column id=tipo_hogar title="Household type" />
    <Column id=espana title="Spain" fmt='0.0"%"' contentType=bar barColor="#fecaca" />
    <Column id=ue title="EU-27" fmt='0.0"%"' />
    <Column id=alemania title="Germany" fmt='0.0"%"' />
    <Column id=francia title="France" fmt='0.0"%"' />
    <Column id=italia title="Italy" fmt='0.0"%"' />
    <Column id=portugal title="Portugal" fmt='0.0"%"' />
</DataTable>

<LineChart
    data={hogares.filter(d => d.tipo_hogar_cod === 'A1_DCH')}
    x=anio_txt
    y=hogares_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% of households"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Single-parent households (one adult with dependent children), % of total"
/>

<p class="text-xs text-gray-500">Eurostat, Survey on Income and Living Conditions (EU-SILC). Dependent children: under 18 and inactive 18 to 24-year-olds living with at least one parent. Types overlap (by age and by sex), so they do not add up to 100. The breakdown of single-parent households by who heads them is only in the Continuous Household Survey (2013-2020) and the Census, which have no API; it is not included. People per household, by region and province, are in <a href="/en/demografia/hogares">Households</a>.</p>

## Who looks after the youngest children?

```sql cuidado
SELECT CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio, cod_pais,
    CAST(anio AS INTEGER) AS anio, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    cuidado_formal_pct, cuidado_30h_mas_pct, cuidado_1_29h_pct
FROM mother.familias_cuidado_infantil_ue
WHERE edad_cod = 'Y_LT3' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, cod_pais
```

```sql cuidado_paises
SELECT CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS pais,
    cuidado_formal_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM mother.familias_cuidado_infantil_ue
WHERE edad_cod = 'Y_LT3' AND anio = (SELECT max(anio) FROM mother.familias_cuidado_infantil_ue WHERE cod_pais = 'ES')
  AND cuidado_formal_pct IS NOT NULL
ORDER BY cuidado_formal_pct DESC
```

```sql cuidado_res
SELECT max(anio) AS anio,
    arg_max(cuidado_formal_pct, anio) FILTER (WHERE cod_pais = 'ES') AS es,
    arg_max(cuidado_30h_mas_pct, anio) FILTER (WHERE cod_pais = 'ES') AS es_30,
    arg_max(cuidado_formal_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
    arg_min(cuidado_formal_pct, anio) FILTER (WHERE cod_pais = 'ES') AS es_ini,
    min(anio) FILTER (WHERE cod_pais = 'ES') AS anio_ini
FROM ${cuidado}
```

In {cuidado_res[0]?.anio}, **{formatNumber(cuidado_res[0]?.es, 1)} %** of children under 3 attended early childhood education or had other formal care, compared with an EU-27 average of {formatNumber(cuidado_res[0]?.ue, 1)} % and {formatNumber(cuidado_res[0]?.es_ini, 1)} % in Spain in {cuidado_res[0]?.anio_ini}. {formatNumber(cuidado_res[0]?.es_30, 1)} % spent 30 hours a week or more there. The rest stay with their parents, grandparents or other people without a contract.

<Grid cols=2>
    <LineChart
        data={cuidado}
        x=anio_txt
        y=cuidado_formal_pct
        series=territorio
        yFmt='0"%"'
        yAxisTitle="% of children under 3"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Children under 3 in formal childcare or education (%)"
    />
    <BarChart
        data={cuidado_paises}
        x=pais
        y=cuidado_formal_pct
        series=grupo
        swapXY=true
        sort=false
        yFmt='0"%"'
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
        title="Children under 3 in formal childcare or education in the EU, {cuidado_res[0]?.anio} (%)"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, EU-SILC: nurseries, schools and paid professional childminders. Enrolment at ages 0 to 2 by region is in <a href="/en/sociedad/escuela-y-profesorado">Inside the school</a>; part-time work due to care, by sex, in <a href="/en/sociedad/igualdad-de-genero">Women and men</a>. Social Security birth leave is not included: its files distinguish first and second parent, not mother and father.</p>

## By region

```sql ccaa
SELECT r.cod, t.nombre AS comunidad, t.ruta,
    r.tasa_divorcios_por_1000_hab, r.divorcio_probabilidad_pct, r.divorcios_por_100_matrimonios,
    m.tasa_nupcialidad_por_1000_hab, m.edad_primer_matrimonio_mujeres,
    m.matrimonios_civiles_pct / 100 AS civiles, m.matrimonios_mismo_sexo_pct / 100 AS mismo_sexo,
    n.nacidos_madre_no_casada_pct / 100 AS no_casada,
    c.divorcios_pct / 100 AS custodia_compartida,
    r.anio
FROM mother.familias_rupturas r
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = r.cod
LEFT JOIN mother.familias_matrimonios m ON m.nivel = 'ccaa' AND m.cod = r.cod AND m.anio = r.anio
LEFT JOIN mother.familias_nacimientos n ON n.nivel = 'ccaa' AND n.cod = r.cod AND n.anio = r.anio
LEFT JOIN mother.familias_divorcios_perfil c ON c.nivel = 'ccaa' AND c.cod = r.cod AND c.anio = r.anio
    AND c.dimension = 'custodia' AND c.categoria = 'Custodia compartida'
WHERE r.nivel = 'ccaa'
  AND r.anio = (SELECT max(anio) FROM mother.familias_rupturas WHERE nivel = 'ccaa' AND tasa_divorcios_por_1000_hab IS NOT NULL)
ORDER BY r.tasa_divorcios_por_1000_hab DESC
```

```sql ccaa_res
SELECT max(anio) AS anio,
    arg_max(comunidad, custodia_compartida) AS max_comp, max(custodia_compartida) * 100 AS max_comp_pct,
    arg_min(comunidad, custodia_compartida) AS min_comp, min(custodia_compartida) * 100 AS min_comp_pct,
    arg_max(comunidad, no_casada) AS max_nc, max(no_casada) * 100 AS max_nc_pct,
    arg_min(comunidad, no_casada) AS min_nc, min(no_casada) * 100 AS min_nc_pct
FROM ${ccaa}
```

Divorces, civil weddings and children outside marriage vary widely between regions. In {ccaa_res[0]?.anio}, joint custody ranged from {formatNumber(ccaa_res[0]?.max_comp_pct, 1)} % of divorces with minor children in {ccaa_res[0]?.max_comp} to {formatNumber(ccaa_res[0]?.min_comp_pct, 1)} % in {ccaa_res[0]?.min_comp}; births to unmarried mothers, from {formatNumber(ccaa_res[0]?.max_nc_pct, 1)} % in {ccaa_res[0]?.max_nc} to {formatNumber(ccaa_res[0]?.min_nc_pct, 1)} % in {ccaa_res[0]?.min_nc}. Divorces are counted where they are granted; weddings and births, by place of residence.

<Grid cols=2>
    <MapaEspana
        data={ccaa}
        geoJsonUrl="/geo/ccaa.geojson"
        geoId="cod_ccaa"
        areaCol="cod"
        value="tasa_divorcios_por_1000_hab"
        valueFmt="num2"
        link="ruta"
        colorPalette={['#f8fafc', '#94a3b8', '#334155']}
        height={400}
        basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
        attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE"
        title="Divorces per 1,000 inhabitants, {ccaa_res[0]?.anio}"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'tasa_divorcios_por_1000_hab', title: 'Divorces per 1,000 inhab.', fmt: 'num2'},
            {id: 'divorcio_probabilidad_pct', title: 'Approx. probability of divorce (%)', fmt: 'num0'},
            {id: 'tasa_nupcialidad_por_1000_hab', title: 'Weddings per 1,000 inhab.', fmt: 'num2'}
        ]}
    />
    <MapaEspana
        data={ccaa}
        geoJsonUrl="/geo/ccaa.geojson"
        geoId="cod_ccaa"
        areaCol="cod"
        value="custodia_compartida"
        valueFmt="pct0"
        link="ruta"
        colorPalette={['#f5f3ff', '#a78bfa', '#5b21b6']}
        height={400}
        basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
        attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE"
        title="Joint custody, % of divorces with minor children, {ccaa_res[0]?.anio}"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'custodia_compartida', title: 'Joint custody', fmt: 'pct1'},
            {id: 'no_casada', title: 'Births to unmarried mothers', fmt: 'pct1'}
        ]}
    />
</Grid>

<DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region" />
    <Column id=tasa_divorcios_por_1000_hab title="Divorces per 1,000 inhab." fmt=num2 contentType=bar barColor="#cbd5e1" />
    <Column id=divorcio_probabilidad_pct title="Approx. prob. of divorce (%)" fmt=num0 />
    <Column id=tasa_nupcialidad_por_1000_hab title="Weddings per 1,000 inhab." fmt=num2 />
    <Column id=edad_primer_matrimonio_mujeres title="Age at 1st marriage (women)" fmt=num1 />
    <Column id=civiles title="Civil weddings" fmt=pct0 />
    <Column id=mismo_sexo title="Same-sex weddings" fmt=pct1 />
    <Column id=no_casada title="Births unmarried mother" fmt=pct0 />
    <Column id=custodia_compartida title="Joint custody" fmt=pct0 />
</DataTable>

```sql ccaa_sel
SELECT cod AS cod_ccaa, nombre AS ccaa FROM mother.territorios WHERE nivel = 'ccaa' ORDER BY nombre
```

<Dropdown name=comunidad data={ccaa_sel} value=cod_ccaa label=ccaa title="Region" defaultValue="01" />

```sql ccaa_serie
SELECT CAST(CAST(r.anio AS INTEGER) AS VARCHAR) AS anio_txt, r.tasa_divorcios_por_1000_hab AS valor, 'Divorcios por 1.000 hab.' AS indicador, t.nombre AS comunidad
FROM mother.familias_rupturas r JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = r.cod
WHERE r.nivel = 'ccaa' AND r.cod = '${inputs.comunidad.value}' AND r.tasa_divorcios_por_1000_hab IS NOT NULL
UNION ALL
SELECT CAST(CAST(m.anio AS INTEGER) AS VARCHAR), m.tasa_nupcialidad_por_1000_hab, 'Bodas por 1.000 hab.', t.nombre
FROM mother.familias_matrimonios m JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = m.cod
WHERE m.nivel = 'ccaa' AND m.cod = '${inputs.comunidad.value}' AND m.anio >= 2005 AND m.tasa_nupcialidad_por_1000_hab IS NOT NULL
ORDER BY anio_txt
```

<LineChart
    data={ccaa_serie}
    x=anio_txt
    y=valor
    series=indicador
    yFmt='0.0'
    yAxisTitle="per 1,000 inhabitants"
    colorPalette={['#334155', '#db2777']}
    title="Weddings and divorces per 1,000 inhabitants in {ccaa_serie[0]?.comunidad}"
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
/>

## By province

```sql provincias
SELECT r.cod AS cod_prov, t.nombre AS provincia, t.ruta, r.tasa_divorcios_por_1000_hab,
    m.tasa_nupcialidad_por_1000_hab, r.divorcios_por_100_matrimonios, r.anio
FROM mother.familias_rupturas r
JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = r.cod
LEFT JOIN mother.familias_matrimonios m ON m.nivel = 'provincia' AND m.cod = r.cod AND m.anio = r.anio
WHERE r.nivel = 'provincia'
  AND r.anio = (SELECT max(anio) FROM mother.familias_rupturas WHERE nivel = 'provincia')
ORDER BY r.tasa_divorcios_por_1000_hab DESC
```

In {provincias[0]?.anio}, the province with the most divorces per inhabitant was {provincias[0]?.provincia} ({formatNumber(provincias[0]?.tasa_divorcios_por_1000_hab, 2)} per 1,000 inhabitants) and the one with the fewest, {provincias.slice(-1)[0]?.provincia} ({formatNumber(provincias.slice(-1)[0]?.tasa_divorcios_por_1000_hab, 2)}).

<MapaEspana
    data={provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="tasa_nupcialidad_por_1000_hab"
    valueFmt="num2"
    link="ruta"
    colorPalette={['#fdf2f8', '#f472b6', '#9d174d']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE"
    title="Marriages per 1,000 inhabitants in each province, {provincias[0]?.anio}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'tasa_nupcialidad_por_1000_hab', title: 'Weddings per 1,000 inhab.', fmt: 'num2'},
        {id: 'tasa_divorcios_por_1000_hab', title: 'Divorces per 1,000 inhab.', fmt: 'num2'},
        {id: 'divorcios_por_100_matrimonios', title: 'Divorces per 100 weddings', fmt: 'num0'}
    ]}
/>

---

## Sources and notes

- **[INE – Indicadores Demográficos Básicos](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254735573002)**: crude marriage rate by region ([1456](https://www.ine.es/jaxiT3/Tabla.htm?t=1456)) and province ([1493](https://www.ine.es/jaxiT3/Tabla.htm?t=1493)), mean age at first marriage ([1430](https://www.ine.es/jaxiT3/Tabla.htm?t=1430)), total marriage rate ([1457](https://www.ine.es/jaxiT3/Tabla.htm?t=1457)), births to unmarried mothers ([1444](https://www.ine.es/jaxiT3/Tabla.htm?t=1444)), crude divorce rate by region ([25204](https://www.ine.es/jaxiT3/Tabla.htm?t=25204)) and province ([25212](https://www.ine.es/jaxiT3/Tabla.htm?t=25212)), total divorce rate ([25210](https://www.ine.es/jaxiT3/Tabla.htm?t=25210)) and mean age at divorce ([25211](https://www.ine.es/jaxiT3/Tabla.htm?t=25211)).
- **[INE – Movimiento Natural de la Población](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177007)**: marriages by residence ([6529](https://www.ine.es/jaxiT3/Tabla.htm?t=6529)), between men ([9109](https://www.ine.es/jaxiT3/Tabla.htm?t=9109)) and between women ([9110](https://www.ine.es/jaxiT3/Tabla.htm?t=9110)), by type of ceremony ([37643](https://www.ine.es/jaxiT3/Tabla.htm?t=37643)), with a foreign spouse ([53667](https://www.ine.es/jaxiT3/Tabla.htm?t=53667)) and births by mother's age ([6511](https://www.ine.es/jaxiT3/Tabla.htm?t=6511)).
- **[INE – Estadística de Nulidades, Separaciones y Divorcios](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176798)**: annulments, separations and divorces ([20171](https://www.ine.es/jaxiT3/Tabla.htm?t=20171)), divorces by type ([21475](https://www.ine.es/jaxiT3/Tabla.htm?t=21475)), length of marriage ([21477](https://www.ine.es/jaxiT3/Tabla.htm?t=21477)), children ([21478](https://www.ine.es/jaxiT3/Tabla.htm?t=21478)) and custody ([21549](https://www.ine.es/jaxiT3/Tabla.htm?t=21549)). It starts in 2005; the latest year ({rup_ult[0]?.anio}) is published before that year's weddings.
- **[Eurostat](https://ec.europa.eu/eurostat/web/population-demography/demography-population-stock-balance/database)**: marriage indicators ([demo_nind](https://ec.europa.eu/eurostat/databrowser/view/demo_nind/default/table)), divorce ([demo_ndivind](https://ec.europa.eu/eurostat/databrowser/view/demo_ndivind/default/table)) and fertility ([demo_find](https://ec.europa.eu/eurostat/databrowser/view/demo_find/default/table)), age at leaving the parental home ([yth_demo_030](https://ec.europa.eu/eurostat/databrowser/view/yth_demo_030/default/table)), household types ([ilc_lvph02](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvph02/default/table)) and formal childcare ([ilc_caindformal](https://ec.europa.eu/eurostat/databrowser/view/ilc_caindformal/default/table)).
- **SpainFacts calculations**: family calendar, divorces per 100 weddings and approximate probability of divorce. Method in [docs/elaboracion-propia/familias.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md).
- Not included: desired versus actual children (2018 Fertility Survey), childless women by generation, adoptions and children in care (Ministry of Social Rights bulletin in PDF), birth leave by sex and time spent on care (2009-2010 Time Use Survey).

<LastRefreshed prefix="Data updated" />
