---
title: "Familias: parellas, vodas, divorcios e fillos"
description: "Matrimonios e divorcios por cada 1.000 habitantes desde 1975, idade ao casar e ao primeiro fillo, vodas civís e entre persoas do mesmo sexo, custodia compartida, nados fóra do matrimonio, tipos de fogar e escola infantil, por comunidade e fronte á UE (INE, Eurostat)."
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

# 💍 Familias: parellas, vodas, divorcios e fillos

Cantas parellas casan e se divorcian en España en relación coa súa poboación, a que idade, de que forma, cantos nenos nacen fóra do matrimonio, como son os fogares e cantos nenos pequenos van á escola infantil. Cada dato compárase coa media da UE e con Alemaña, Francia, Italia e Portugal, e entre comunidades autónomas. Os nacementos, os fillos por muller e a idade media das nais están en [Natalidade](/gl/demografia/natalidad); o tamaño dos fogares, en [Fogares](/gl/demografia/hogares); a idade á que os mozos marchan da casa, en [Mozos](/gl/sociedad/jovenes).

<Grid cols=4>
    <KpiCard
        title="Matrimonios por cada 1.000 habitantes"
        value={mat_ult[0]?.tasa_nupcialidad_por_1000_hab}
        formattedValue="{formatNumber(mat_ult[0]?.tasa_nupcialidad_por_1000_hab, 2)}"
        period="{mat_ult[0]?.anio} · {formatNumber(mat_ult[0]?.tasa_primero, 2)} en {mat_ult[0]?.anio_primero} · media UE-27: {formatNumber(ue_ult[0]?.ue_nupcialidad, 1)}"
        source="INE"
        sparklineData={mat.filter(d => d.tasa_nupcialidad_por_1000_hab !== null).map(d => ({...d, y: d.tasa_nupcialidad_por_1000_hab}))}
    />
    <KpiCard
        title="Divorcios por cada 1.000 habitantes"
        value={rup_ult[0]?.tasa_completo}
        formattedValue="{formatNumber(rup_ult[0]?.tasa_completo, 2)}"
        period="{rup_ult[0]?.anio_completo} · media UE-27: {formatNumber(ue_ult[0]?.ue_divorcios, 1)}"
        source="INE"
        sparklineData={rup.filter(d => d.tasa_divorcios_por_1000_hab !== null).map(d => ({...d, y: d.tasa_divorcios_por_1000_hab}))}
    />
    <KpiCard
        title="Idade media ao primeiro matrimonio"
        value={mat_ult[0]?.edad_primer_matrimonio_mujeres}
        formattedValue="{formatNumber(mat_ult[0]?.edad_primer_matrimonio_mujeres, 1)} anos"
        period="elas, {mat_ult[0]?.anio} · eles: {formatNumber(mat_ult[0]?.edad_primer_matrimonio_hombres, 1)} · {formatNumber(mat_ult[0]?.edad_m_primero, 1)} en {mat_ult[0]?.anio_primero}"
        source="INE"
        sparklineData={mat.filter(d => d.edad_primer_matrimonio_mujeres !== null).map(d => ({...d, y: d.edad_primer_matrimonio_mujeres}))}
    />
    <KpiCard
        title="Nados de nai non casada"
        value={nac_ult[0]?.nacidos_madre_no_casada_pct}
        formattedValue="{formatNumber(nac_ult[0]?.nacidos_madre_no_casada_pct, 1)} %"
        period="{nac_ult[0]?.anio} · {formatNumber(nac_ult[0]?.no_casada_primero, 1)} % en {nac_ult[0]?.anio_primero} · UE-27: {formatNumber(ue_ult[0]?.ue_fuera, 1)} %"
        source="INE"
        sparklineData={nac.map(d => ({...d, y: d.nacidos_madre_no_casada_pct}))}
    />
</Grid>

## Cásase menos a xente?

En {mat_ult[0]?.anio} houbo **{formatNumber(mat_ult[0]?.tasa_nupcialidad_por_1000_hab, 2)} matrimonios por cada 1.000 habitantes**, fronte a {formatNumber(mat_ult[0]?.tasa_primero, 2)} en {mat_ult[0]?.anio_primero}. En números absolutos foron {formatNumber(mat_ult[0]?.matrimonios, 0)} vodas, fronte a {formatNumber(mat_ult[0]?.matrimonios_primero, 0)} en {mat_ult[0]?.anio_primero}, cunha poboación moito menor entón. A media da UE-27 está en {formatNumber(ue_ult[0]?.ue_nupcialidad, 1)} matrimonios por cada 1.000 habitantes. O afundimento de 2020 débese á pandemia.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.tasa_nupcialidad_por_1000_hab !== null && d.anio >= 1975)}
        x=anio_txt
        y=tasa_nupcialidad_por_1000_hab
        series=territorio
        yFmt='0.0'
        yAxisTitle="por cada 1.000 habitantes"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Matrimonios por cada 1.000 habitantes"
    />
    <BarChart
        data={mat.filter(d => d.matrimonios_civiles_pct !== null)}
        x=anio_txt
        y=matrimonios_civiles_pct
        yFmt='0"%"'
        fillColor="#7c3aed"
        yAxisTitle="% das vodas"
        title="Vodas só civís, en % do total"
    />
</Grid>

En {mat_ult[0]?.anio} o **{formatNumber(mat_ult[0]?.matrimonios_civiles_pct, 1)} %** das vodas foron só civís, fronte ao {formatNumber(mat_ult[0]?.civiles_primero, 1)} % en {mat_ult[0]?.anio_civil_primero}. Desde a lei de xullo de 2005 poden casar persoas do mesmo sexo: en {mat_ult[0]?.anio} foron {formatNumber(mat_ult[0]?.matrimonios_mismo_sexo, 0)} vodas, o {formatNumber(mat_ult[0]?.matrimonios_mismo_sexo_pct, 1)} % do total ({formatNumber(mat_ult[0]?.mismo_sexo_primero, 0)} nos seis meses de 2005). No {formatNumber(mat_ult[0]?.matrimonios_extranjero_pct, 1)} % das vodas polo menos un dos cónxuxes era estranxeiro.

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
    yAxisTitle="% das vodas"
    colorPalette={['#db2777', '#0f766e']}
    title="Vodas entre persoas do mesmo sexo e con algún cónxuxe estranxeiro, en % do total"
/>

## A que idade? O calendario familiar atrásase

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

En {cal_res[0]?.anio_ini} as españolas casaban por primeira vez, de media, aos {formatNumber(cal_res[0]?.boda_ini, 1)} anos e tiñan o seu primeiro fillo aos {formatNumber(cal_res[0]?.hijo_ini, 1)}. En {cal_res[0]?.anio_ult}, aos **{formatNumber(cal_res[0]?.boda_ult, 1)}** e aos **{formatNumber(cal_res[0]?.hijo_ult, 1)}**; e deixaban a casa dos seus pais, de media, aos {formatNumber(cal_res[0]?.eman_ult, 1)}. Desde {cal_res[0]?.anio_cruce} o primeiro fillo chega antes ca a primeira voda: moitas parellas teñen fillos sen casar, ou non casan nunca.

<LineChart
    data={calendario}
    x=anio_txt
    y=edad
    series=hito
    yFmt='0.0'
    yAxisTitle="anos"
    startingAtZero={false}
    colorPalette={['#0f766e', '#db2777', '#7c3aed', '#c4b5fd']}
    title="Idade media de cada fito do calendario familiar en España"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir do INE (idade media ao primeiro matrimonio e da nai ao primeiro fillo) e de Eurostat (idade media estimada de saída do fogar dos pais, desde 2000). Son medias de persoas distintas en cada fito, non a biografía das mesmas persoas. Método en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md">docs/elaboracion-propia/familias.md</a>.</p>

<BarChart
    data={ue_paises.filter(d => d.edad_boda_mujeres !== null).sort((a, b) => b.edad_boda_mujeres - a.edad_boda_mujeres)}
    x=pais
    y=edad_boda_mujeres
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Idade media das mulleres ao primeiro matrimonio na UE (último ano con dato desde 2015)"
/>

## Cantos matrimonios acaban en divorcio?

O divorcio é legal en España desde 1981. A lei de xullo de 2005 permitiu divorciarse sen separación previa nin alegar causa: en 2006 a taxa saltou a {formatNumber(ue_ult[0]?.es_divorcios_2006, 2)} divorcios por cada 1.000 habitantes, o máximo da serie, e desde entón baixou. En {rup_ult[0]?.anio_completo} houbo **{formatNumber(rup_ult[0]?.tasa_completo, 2)} divorcios por cada 1.000 habitantes** ({formatNumber(rup_ult[0]?.divorcios_completo, 0)} divorcios), fronte a {formatNumber(ue_ult[0]?.ue_divorcios, 1)} de media na UE-27. Segundo a estatística xudicial do INE, en {rup_ult[0]?.anio} resolvéronse {formatNumber(rup_ult[0]?.divorcios, 0)} divorcios, {formatNumber(rup_ult[0]?.separaciones, 0)} separacións e {formatNumber(rup_ult[0]?.nulidades, 0)} nulidades.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.tasa_divorcios_por_1000_hab !== null && d.anio >= 1975)}
        x=anio_txt
        y=tasa_divorcios_por_1000_hab
        series=territorio
        yFmt='0.0'
        yAxisTitle="por cada 1.000 habitantes"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Divorcios por cada 1.000 habitantes"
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
        title="Divorcios por cada 1.000 habitantes na UE (último ano con dato desde 2015)"
    />
</Grid>

<p class="text-xs text-gray-500">Serie de Eurostat, que para España comeza en 1981. Alemaña e Francia deixaron de enviar o dato a Eurostat nos últimos anos; a barra usa o último ano dispoñible de cada país.</p>

```sql prob
SELECT anio_txt, 'Divorcios por cada 100 bodas del mismo año' AS indicador, divorcios_por_100_matrimonios AS valor FROM ${rup} WHERE divorcios_por_100_matrimonios IS NOT NULL AND anio >= 2006
UNION ALL
SELECT anio_txt, 'Probabilidad aproximada de divorcio (%)', divorcio_probabilidad_pct FROM ${rup} WHERE divorcio_probabilidad_pct IS NOT NULL AND anio >= 2006
ORDER BY anio_txt
```

Co comportamento de {rup_ult[0]?.anio_completo}, cada persoa casaría de media {formatNumber(rup_ult[0]?.icn_completo, 2)} veces ao longo da súa vida e divorciaríase {formatNumber(rup_ult[0]?.icd_completo, 2)} veces. Dividindo unha cifra pola outra, **uns {formatNumber(rup_ult[0]?.probabilidad_completo, 0)} de cada 100 matrimonios acabarían en divorcio**. Outra forma de velo: ese ano houbo {formatNumber(rup_ult[0]?.por_100_completo, 0)} divorcios por cada 100 vodas, aínda que os divorcios dun ano veñen de vodas de moitos anos distintos. Os homes divórcianse de media aos {formatNumber(rup_ult[0]?.edad_div_h, 1)} anos e as mulleres aos {formatNumber(rup_ult[0]?.edad_div_m, 1)}.

<LineChart
    data={prob}
    x=anio_txt
    y=valor
    series=indicador
    yFmt='0'
    colorPalette={['#64748b', '#b91c1c']}
    title="Divorcios por cada 100 vodas e probabilidade aproximada de divorcio"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir do INE. Probabilidade aproximada = indicador conxuntural de divorcialidade ÷ indicador conxuntural de nupcialidade. É unha medida dun só ano, non o seguimento dunha xeración: en 2020 disparase porque a pandemia afundiu as vodas. Desde 2006 (primeiro ano completo tras a lei de 2005). Método e límites en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md">docs/elaboracion-propia/familias.md</a>.</p>

## Como son os divorcios? Fillos e custodia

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

En {custodia_res[0]?.anio_ult} o {formatNumber(custodia_res[0]?.hijos_ult, 1)} % dos divorcios afectaba a parellas con fillos menores. Cando hai que decidir a custodia, a **custodia compartida** acordouse ou ditouse no **{formatNumber(custodia_res[0]?.compartida_ult, 1)} %** dos casos, fronte ao {formatNumber(custodia_res[0]?.compartida_ini, 1)} % en {custodia_res[0]?.anio_ini}; a nai quedou coa custodia no {formatNumber(custodia_res[0]?.madre_ult, 1)} % e o pai no {formatNumber(custodia_res[0]?.padre_ult, 1)} %. O {formatNumber(custodia_res[0]?.largos_ult, 1)} % dos matrimonios que se divorciaron levaba 20 anos ou máis casado.

<Grid cols=2>
    <BarChart
        data={perfil.filter(d => d.dimension === 'custodia')}
        x=anio_txt
        y=divorcios_pct
        series=categoria
        type=stacked
        yFmt='0"%"'
        colorPalette={['#db2777', '#7c3aed', '#1d4ed8', '#94a3b8']}
        yAxisTitle="% dos divorcios con custodia"
        title="Quen queda coa custodia dos fillos menores?"
    />
    <BarChart
        data={perfil.filter(d => d.dimension === 'duracion' && d.anio === custodia_res[0]?.anio_ult)}
        x=categoria
        y=divorcios_pct
        sort=false
        yFmt='0.0"%"'
        fillColor="#64748b"
        title="Divorcios segundo canto durou o matrimonio, {custodia_res[0]?.anio_ult} (%)"
    />
</Grid>

<p class="text-xs text-gray-500">Custodia: só divorcios entre persoas de distinto sexo nos que hai fillos menores sobre os que decidir. «Otros» (outros): avós, outros familiares ou institucións. Fonte: INE, Estatística de Nulidades, Separacións e Divorcios; inclúe os divorcios ante notario ou letrado da Administración de Xustiza.</p>

## Fillos fóra do matrimonio e nais máis maiores

En {nac_ult[0]?.anio}, o **{formatNumber(nac_ult[0]?.nacidos_madre_no_casada_pct, 1)} %** dos nenos naceu de nai non casada, fronte ao {formatNumber(nac_ult[0]?.no_casada_primero, 1)} % en {nac_ult[0]?.anio_primero}; na UE-27 son o {formatNumber(ue_ult[0]?.ue_fuera, 1)} %. Un de cada {formatNumber(100 / nac_ult[0]?.nacimientos_madre_40_mas_pct, 0)} nacementos ({formatNumber(nac_ult[0]?.nacimientos_madre_40_mas_pct, 1)} %) foi dunha nai de 40 anos ou máis: {formatNumber(nac_ult[0]?.nacimientos_madre_40_mas, 0)} nenos. En {nac_ult[0]?.anio_min_40} eran o {formatNumber(nac_ult[0]?.min_40, 1)} %, o mínimo da serie; en {nac_ult[0]?.anio_primero}, cando as familias numerosas eran máis comúns, o {formatNumber(nac_ult[0]?.madre_40_primero, 1)} %.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.nacidos_fuera_matrimonio_pct !== null && d.anio >= 1975)}
        x=anio_txt
        y=nacidos_fuera_matrimonio_pct
        series=territorio
        yFmt='0"%"'
        yAxisTitle="% dos nados"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Nados fóra do matrimonio (% do total)"
    />
    <LineChart
        data={ue.filter(d => d.edad_primer_hijo !== null)}
        x=anio_txt
        y=edad_primer_hijo
        series=territorio
        yFmt='0.0'
        yAxisTitle="anos"
        startingAtZero={false}
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Idade media da nai ao primeiro fillo"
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
    yAxisTitle="% dos nacementos"
    colorPalette={['#7c3aed', '#f59e0b']}
    title="Nacementos de nais de 40 anos ou máis e de menos de 20, en % do total"
/>

<p class="text-xs text-gray-500">Nai non casada: solteira, separada, divorciada ou viúva no momento do parto, viva ou non en parella. A Enquisa de Fecundidade 2018 do INE (fillos desexados fronte a tidos) non está na API do INE e non se inclúe.</p>

## Como se vive? Tipos de fogar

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

En {hog_res[0]?.anio}, o {formatNumber(hog_res[0]?.solos, 1)} % dos fogares españois era dunha persoa soa (media UE-27: {formatNumber(hog_res[0]?.solos_ue, 1)} %), e no {formatNumber(hog_res[0]?.solos_65, 1)} % esa persoa tiña 65 anos ou máis. Os fogares monoparentais (un adulto con fillos dependentes) eran o {formatNumber(hog_res[0]?.monoparental, 1)} % ({formatNumber(hog_res[0]?.monoparental_ue, 1)} % na UE). En España pesan máis ca na UE os fogares de **tres ou máis adultos sen fillos dependentes** ({formatNumber(hog_res[0]?.tres_adultos, 1)} % fronte a {formatNumber(hog_res[0]?.tres_adultos_ue, 1)} %): fillos adultos que seguen na casa dos seus pais e fogares de varias xeracións.

<DataTable data={hogares_ult} rows=all>
    <Column id=tipo_hogar title="Tipo de fogar" />
    <Column id=espana title="España" fmt='0.0"%"' contentType=bar barColor="#fecaca" />
    <Column id=ue title="UE-27" fmt='0.0"%"' />
    <Column id=alemania title="Alemaña" fmt='0.0"%"' />
    <Column id=francia title="Francia" fmt='0.0"%"' />
    <Column id=italia title="Italia" fmt='0.0"%"' />
    <Column id=portugal title="Portugal" fmt='0.0"%"' />
</DataTable>

<LineChart
    data={hogares.filter(d => d.tipo_hogar_cod === 'A1_DCH')}
    x=anio_txt
    y=hogares_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% dos fogares"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Fogares monoparentais (un adulto con fillos dependentes), % do total"
/>

<p class="text-xs text-gray-500">Eurostat, Enquisa de Condicións de Vida (EU-SILC). Fillos dependentes: menores de 18 anos e mozos de 18 a 24 inactivos que viven con polo menos un dos seus pais. Os tipos sobrepóñense (por idade e por sexo), así que non suman 100. O reparto dos fogares monoparentais segundo quen os encabeza só está na Enquisa Continua de Fogares (2013-2020) e no Censo, que non teñen API; non se inclúe. As persoas por fogar, por comunidade e provincia, están en <a href="/gl/demografia/hogares">Fogares</a>.</p>

## Quen coida dos máis pequenos?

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

En {cuidado_res[0]?.anio}, o **{formatNumber(cuidado_res[0]?.es, 1)} %** dos nenos menores de 3 anos ía a unha escola infantil ou tiña outro coidado formal, fronte ao {formatNumber(cuidado_res[0]?.ue, 1)} % de media na UE-27 e ao {formatNumber(cuidado_res[0]?.es_ini, 1)} % de España en {cuidado_res[0]?.anio_ini}. O {formatNumber(cuidado_res[0]?.es_30, 1)} % pasaba 30 horas á semana ou máis. O resto queda cos seus pais, avós ou outras persoas sen contrato.

<Grid cols=2>
    <LineChart
        data={cuidado}
        x=anio_txt
        y=cuidado_formal_pct
        series=territorio
        yFmt='0"%"'
        yAxisTitle="% dos menores de 3 anos"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Menores de 3 anos en educación ou coidado formal (%)"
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
        title="Menores de 3 anos en educación ou coidado formal na UE, {cuidado_res[0]?.anio} (%)"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, EU-SILC: escolas infantís, colexios e coidadoras profesionais pagadas. A escolarización de 0 a 2 anos por comunidade está en <a href="/gl/sociedad/escuela-y-profesorado">A escola por dentro</a>; o emprego a tempo parcial por coidados, por sexo, en <a href="/gl/sociedad/igualdad-de-genero">Mulleres e homes</a>. Os permisos por nacemento da Seguridade Social non se inclúen: os seus ficheiros distinguen primeiro e segundo proxenitor, non nai e pai.</p>

## Por comunidade autónoma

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

Os divorcios, as vodas civís e os fillos fóra do matrimonio varían moito entre comunidades. En {ccaa_res[0]?.anio}, a custodia compartida ía do {formatNumber(ccaa_res[0]?.max_comp_pct, 1)} % dos divorcios con fillos menores en {ccaa_res[0]?.max_comp} ao {formatNumber(ccaa_res[0]?.min_comp_pct, 1)} % en {ccaa_res[0]?.min_comp}; os nados de nai non casada, do {formatNumber(ccaa_res[0]?.max_nc_pct, 1)} % en {ccaa_res[0]?.max_nc} ao {formatNumber(ccaa_res[0]?.min_nc_pct, 1)} % en {ccaa_res[0]?.min_nc}. Os divorcios cóntanse onde se resolven e as vodas e os nacementos, pola residencia.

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
        attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE"
        title="Divorcios por cada 1.000 habitantes, {ccaa_res[0]?.anio}"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'tasa_divorcios_por_1000_hab', title: 'Divorcios por 1.000 hab.', fmt: 'num2'},
            {id: 'divorcio_probabilidad_pct', title: 'Probabilidade aprox. de divorcio (%)', fmt: 'num0'},
            {id: 'tasa_nupcialidad_por_1000_hab', title: 'Vodas por 1.000 hab.', fmt: 'num2'}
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
        attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE"
        title="Custodia compartida, % dos divorcios con fillos menores, {ccaa_res[0]?.anio}"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'custodia_compartida', title: 'Custodia compartida', fmt: 'pct1'},
            {id: 'no_casada', title: 'Nados de nai non casada', fmt: 'pct1'}
        ]}
    />
</Grid>

<DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade" />
    <Column id=tasa_divorcios_por_1000_hab title="Divorcios por 1.000 hab." fmt=num2 contentType=bar barColor="#cbd5e1" />
    <Column id=divorcio_probabilidad_pct title="Prob. aprox. de divorcio (%)" fmt=num0 />
    <Column id=tasa_nupcialidad_por_1000_hab title="Vodas por 1.000 hab." fmt=num2 />
    <Column id=edad_primer_matrimonio_mujeres title="Idade 1.ª voda (elas)" fmt=num1 />
    <Column id=civiles title="Vodas civís" fmt=pct0 />
    <Column id=mismo_sexo title="Vodas mesmo sexo" fmt=pct1 />
    <Column id=no_casada title="Nados nai non casada" fmt=pct0 />
    <Column id=custodia_compartida title="Custodia compartida" fmt=pct0 />
</DataTable>

```sql ccaa_sel
SELECT cod AS cod_ccaa, nombre AS ccaa FROM mother.territorios WHERE nivel = 'ccaa' ORDER BY nombre
```

<Dropdown name=comunidad data={ccaa_sel} value=cod_ccaa label=ccaa title="Comunidade" defaultValue="01" />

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
    yAxisTitle="por cada 1.000 habitantes"
    colorPalette={['#334155', '#db2777']}
    title="Vodas e divorcios por cada 1.000 habitantes en {ccaa_serie[0]?.comunidad}"
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
/>

## Por provincia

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

En {provincias[0]?.anio}, a provincia con máis divorcios por habitante foi {provincias[0]?.provincia} ({formatNumber(provincias[0]?.tasa_divorcios_por_1000_hab, 2)} por cada 1.000 habitantes) e a que menos, {provincias.slice(-1)[0]?.provincia} ({formatNumber(provincias.slice(-1)[0]?.tasa_divorcios_por_1000_hab, 2)}).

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE"
    title="Matrimonios por cada 1.000 habitantes en cada provincia, {provincias[0]?.anio}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'tasa_nupcialidad_por_1000_hab', title: 'Vodas por 1.000 hab.', fmt: 'num2'},
        {id: 'tasa_divorcios_por_1000_hab', title: 'Divorcios por 1.000 hab.', fmt: 'num2'},
        {id: 'divorcios_por_100_matrimonios', title: 'Divorcios por 100 vodas', fmt: 'num0'}
    ]}
/>

---

## Fontes e notas

- **[INE – Indicadores Demográficos Básicos](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254735573002)**: taxa bruta de nupcialidade por comunidade ([1456](https://www.ine.es/jaxiT3/Tabla.htm?t=1456)) e provincia ([1493](https://www.ine.es/jaxiT3/Tabla.htm?t=1493)), idade media ao primeiro matrimonio ([1430](https://www.ine.es/jaxiT3/Tabla.htm?t=1430)), indicador conxuntural de nupcialidade ([1457](https://www.ine.es/jaxiT3/Tabla.htm?t=1457)), nados de nai non casada ([1444](https://www.ine.es/jaxiT3/Tabla.htm?t=1444)), taxa bruta de divorcios por comunidade ([25204](https://www.ine.es/jaxiT3/Tabla.htm?t=25204)) e provincia ([25212](https://www.ine.es/jaxiT3/Tabla.htm?t=25212)), indicador conxuntural de divorcialidade ([25210](https://www.ine.es/jaxiT3/Tabla.htm?t=25210)) e idade media ao divorcio ([25211](https://www.ine.es/jaxiT3/Tabla.htm?t=25211)).
- **[INE – Movimiento Natural de la Población](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177007)**: matrimonios por residencia ([6529](https://www.ine.es/jaxiT3/Tabla.htm?t=6529)), entre homes ([9109](https://www.ine.es/jaxiT3/Tabla.htm?t=9109)) e entre mulleres ([9110](https://www.ine.es/jaxiT3/Tabla.htm?t=9110)), por forma de celebración ([37643](https://www.ine.es/jaxiT3/Tabla.htm?t=37643)), con algún cónxuxe estranxeiro ([53667](https://www.ine.es/jaxiT3/Tabla.htm?t=53667)) e nacementos por idade da nai ([6511](https://www.ine.es/jaxiT3/Tabla.htm?t=6511)).
- **[INE – Estadística de Nulidades, Separaciones y Divorcios](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176798)**: nulidades, separacións e divorcios ([20171](https://www.ine.es/jaxiT3/Tabla.htm?t=20171)), divorcios por tipo ([21475](https://www.ine.es/jaxiT3/Tabla.htm?t=21475)), duración do matrimonio ([21477](https://www.ine.es/jaxiT3/Tabla.htm?t=21477)), fillos ([21478](https://www.ine.es/jaxiT3/Tabla.htm?t=21478)) e custodia ([21549](https://www.ine.es/jaxiT3/Tabla.htm?t=21549)). Comeza en 2005; o último ano ({rup_ult[0]?.anio}) publícase antes ca as vodas dese ano.
- **[Eurostat](https://ec.europa.eu/eurostat/web/population-demography/demography-population-stock-balance/database)**: indicadores de nupcialidade ([demo_nind](https://ec.europa.eu/eurostat/databrowser/view/demo_nind/default/table)), de divorcio ([demo_ndivind](https://ec.europa.eu/eurostat/databrowser/view/demo_ndivind/default/table)) e de fecundidade ([demo_find](https://ec.europa.eu/eurostat/databrowser/view/demo_find/default/table)), idade de saída do fogar dos pais ([yth_demo_030](https://ec.europa.eu/eurostat/databrowser/view/yth_demo_030/default/table)), tipos de fogar ([ilc_lvph02](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvph02/default/table)) e coidado formal dos nenos ([ilc_caindformal](https://ec.europa.eu/eurostat/databrowser/view/ilc_caindformal/default/table)).
- **Elaboración propia**: calendario familiar, divorcios por cada 100 vodas e probabilidade aproximada de divorcio. Método en [docs/elaboracion-propia/familias.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md).
- Non se inclúen: fillos desexados fronte a tidos (Enquisa de Fecundidade 2018), mulleres sen fillos por xeración, adopcións e menores tutelados (boletín do Ministerio de Dereitos Sociais en PDF), permisos por nacemento por sexo e tempo dedicado aos coidados (Enquisa de Emprego do Tempo 2009-2010).

<LastRefreshed prefix="Datos actualizados" />
