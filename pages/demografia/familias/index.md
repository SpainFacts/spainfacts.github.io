---
title: "Familias: parejas, bodas, divorcios e hijos"
description: "Matrimonios y divorcios por 1.000 habitantes desde 1975, edad al casarse y al primer hijo, bodas civiles y entre personas del mismo sexo, custodia compartida, nacidos fuera del matrimonio, tipos de hogar y escuela infantil, por comunidad y frente a la UE (INE, Eurostat)."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# 💍 Familias: parejas, bodas, divorcios e hijos

Cuántas parejas se casan y se divorcian en España en relación con su población, a qué edad, de qué forma, cuántos niños nacen fuera del matrimonio, cómo son los hogares y cuántos niños pequeños van a la escuela infantil. Cada dato se compara con la media de la UE y con Alemania, Francia, Italia y Portugal, y entre comunidades autónomas. Los nacimientos, los hijos por mujer y la edad media de las madres están en [Natalidad](/demografia/natalidad); el tamaño de los hogares, en [Hogares](/demografia/hogares); la edad a la que los jóvenes se van de casa, en [Jóvenes](/sociedad/jovenes).

<Grid cols=4>
    <KpiCard
        title="Matrimonios por 1.000 habitantes"
        value={mat_ult[0]?.tasa_nupcialidad_por_1000_hab}
        formattedValue="{formatNumber(mat_ult[0]?.tasa_nupcialidad_por_1000_hab, 2)}"
        period="{mat_ult[0]?.anio} · {formatNumber(mat_ult[0]?.tasa_primero, 2)} en {mat_ult[0]?.anio_primero} · media UE-27: {formatNumber(ue_ult[0]?.ue_nupcialidad, 1)}"
        source="INE"
        sparklineData={mat.filter(d => d.tasa_nupcialidad_por_1000_hab !== null).map(d => ({...d, y: d.tasa_nupcialidad_por_1000_hab}))}
    />
    <KpiCard
        title="Divorcios por 1.000 habitantes"
        value={rup_ult[0]?.tasa_completo}
        formattedValue="{formatNumber(rup_ult[0]?.tasa_completo, 2)}"
        period="{rup_ult[0]?.anio_completo} · media UE-27: {formatNumber(ue_ult[0]?.ue_divorcios, 1)}"
        source="INE"
        sparklineData={rup.filter(d => d.tasa_divorcios_por_1000_hab !== null).map(d => ({...d, y: d.tasa_divorcios_por_1000_hab}))}
    />
    <KpiCard
        title="Edad media al primer matrimonio"
        value={mat_ult[0]?.edad_primer_matrimonio_mujeres}
        formattedValue="{formatNumber(mat_ult[0]?.edad_primer_matrimonio_mujeres, 1)} años"
        period="ellas, {mat_ult[0]?.anio} · ellos: {formatNumber(mat_ult[0]?.edad_primer_matrimonio_hombres, 1)} · {formatNumber(mat_ult[0]?.edad_m_primero, 1)} en {mat_ult[0]?.anio_primero}"
        source="INE"
        sparklineData={mat.filter(d => d.edad_primer_matrimonio_mujeres !== null).map(d => ({...d, y: d.edad_primer_matrimonio_mujeres}))}
    />
    <KpiCard
        title="Nacidos de madre no casada"
        value={nac_ult[0]?.nacidos_madre_no_casada_pct}
        formattedValue="{formatNumber(nac_ult[0]?.nacidos_madre_no_casada_pct, 1)} %"
        period="{nac_ult[0]?.anio} · {formatNumber(nac_ult[0]?.no_casada_primero, 1)} % en {nac_ult[0]?.anio_primero} · UE-27: {formatNumber(ue_ult[0]?.ue_fuera, 1)} %"
        source="INE"
        sparklineData={nac.map(d => ({...d, y: d.nacidos_madre_no_casada_pct}))}
    />
</Grid>

## ¿Se casa menos la gente?

En {mat_ult[0]?.anio} hubo **{formatNumber(mat_ult[0]?.tasa_nupcialidad_por_1000_hab, 2)} matrimonios por cada 1.000 habitantes**, frente a {formatNumber(mat_ult[0]?.tasa_primero, 2)} en {mat_ult[0]?.anio_primero}. En números absolutos fueron {formatNumber(mat_ult[0]?.matrimonios, 0)} bodas, frente a {formatNumber(mat_ult[0]?.matrimonios_primero, 0)} en {mat_ult[0]?.anio_primero}, con una población mucho menor entonces. La media de la UE-27 está en {formatNumber(ue_ult[0]?.ue_nupcialidad, 1)} matrimonios por 1.000 habitantes. El hundimiento de 2020 se debe a la pandemia.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.tasa_nupcialidad_por_1000_hab !== null && d.anio >= 1975)}
        x=anio_txt
        y=tasa_nupcialidad_por_1000_hab
        series=territorio
        yFmt='0.0'
        yAxisTitle="por 1.000 habitantes"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Matrimonios por 1.000 habitantes"
    />
    <BarChart
        data={mat.filter(d => d.matrimonios_civiles_pct !== null)}
        x=anio_txt
        y=matrimonios_civiles_pct
        yFmt='0"%"'
        fillColor="#7c3aed"
        yAxisTitle="% de las bodas"
        title="Bodas solo civiles, en % del total"
    />
</Grid>

En {mat_ult[0]?.anio} el **{formatNumber(mat_ult[0]?.matrimonios_civiles_pct, 1)} %** de las bodas fueron solo civiles, frente al {formatNumber(mat_ult[0]?.civiles_primero, 1)} % en {mat_ult[0]?.anio_civil_primero}. Desde la ley de julio de 2005 pueden casarse personas del mismo sexo: en {mat_ult[0]?.anio} fueron {formatNumber(mat_ult[0]?.matrimonios_mismo_sexo, 0)} bodas, el {formatNumber(mat_ult[0]?.matrimonios_mismo_sexo_pct, 1)} % del total ({formatNumber(mat_ult[0]?.mismo_sexo_primero, 0)} en los seis meses de 2005). En el {formatNumber(mat_ult[0]?.matrimonios_extranjero_pct, 1)} % de las bodas al menos uno de los cónyuges era extranjero.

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
    yAxisTitle="% de las bodas"
    colorPalette={['#db2777', '#0f766e']}
    title="Bodas entre personas del mismo sexo y con algún cónyuge extranjero, en % del total"
/>

## ¿A qué edad? El calendario familiar se retrasa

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

En {cal_res[0]?.anio_ini} las españolas se casaban por primera vez, de media, a los {formatNumber(cal_res[0]?.boda_ini, 1)} años y tenían su primer hijo a los {formatNumber(cal_res[0]?.hijo_ini, 1)}. En {cal_res[0]?.anio_ult}, a los **{formatNumber(cal_res[0]?.boda_ult, 1)}** y a los **{formatNumber(cal_res[0]?.hijo_ult, 1)}**; y dejaban la casa de sus padres, de media, a los {formatNumber(cal_res[0]?.eman_ult, 1)}. Desde {cal_res[0]?.anio_cruce} el primer hijo llega antes que la primera boda: muchas parejas tienen hijos sin casarse, o no se casan nunca.

<LineChart
    data={calendario}
    x=anio_txt
    y=edad
    series=hito
    yFmt='0.0'
    yAxisTitle="años"
    startingAtZero={false}
    colorPalette={['#0f766e', '#db2777', '#7c3aed', '#c4b5fd']}
    title="Edad media de cada hito del calendario familiar en España"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir del INE (edad media al primer matrimonio y de la madre al primer hijo) y de Eurostat (edad media estimada de salida del hogar de los padres, desde 2000). Son medias de personas distintas en cada hito, no la biografía de las mismas personas. Método en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md">docs/elaboracion-propia/familias.md</a>.</p>

<BarChart
    data={ue_paises.filter(d => d.edad_boda_mujeres !== null).sort((a, b) => b.edad_boda_mujeres - a.edad_boda_mujeres)}
    x=pais
    y=edad_boda_mujeres
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Edad media de las mujeres al primer matrimonio en la UE (último año con dato desde 2015)"
/>

## ¿Cuántos matrimonios acaban en divorcio?

El divorcio es legal en España desde 1981. La ley de julio de 2005 permitió divorciarse sin separación previa ni alegar causa: en 2006 la tasa saltó a {formatNumber(ue_ult[0]?.es_divorcios_2006, 2)} divorcios por 1.000 habitantes, el máximo de la serie, y desde entonces ha bajado. En {rup_ult[0]?.anio_completo} hubo **{formatNumber(rup_ult[0]?.tasa_completo, 2)} divorcios por 1.000 habitantes** ({formatNumber(rup_ult[0]?.divorcios_completo, 0)} divorcios), frente a {formatNumber(ue_ult[0]?.ue_divorcios, 1)} de media en la UE-27. Según la estadística judicial del INE, en {rup_ult[0]?.anio} se resolvieron {formatNumber(rup_ult[0]?.divorcios, 0)} divorcios, {formatNumber(rup_ult[0]?.separaciones, 0)} separaciones y {formatNumber(rup_ult[0]?.nulidades, 0)} nulidades.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.tasa_divorcios_por_1000_hab !== null && d.anio >= 1975)}
        x=anio_txt
        y=tasa_divorcios_por_1000_hab
        series=territorio
        yFmt='0.0'
        yAxisTitle="por 1.000 habitantes"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Divorcios por 1.000 habitantes"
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
        title="Divorcios por 1.000 habitantes en la UE (último año con dato desde 2015)"
    />
</Grid>

<p class="text-xs text-gray-500">Serie de Eurostat, que para España empieza en 1981. Alemania y Francia han dejado de enviar el dato a Eurostat en los últimos años; la barra usa el último año disponible de cada país.</p>

```sql prob
SELECT anio_txt, 'Divorcios por cada 100 bodas del mismo año' AS indicador, divorcios_por_100_matrimonios AS valor FROM ${rup} WHERE divorcios_por_100_matrimonios IS NOT NULL AND anio >= 2006
UNION ALL
SELECT anio_txt, 'Probabilidad aproximada de divorcio (%)', divorcio_probabilidad_pct FROM ${rup} WHERE divorcio_probabilidad_pct IS NOT NULL AND anio >= 2006
ORDER BY anio_txt
```

Con el comportamiento de {rup_ult[0]?.anio_completo}, cada persona se casaría de media {formatNumber(rup_ult[0]?.icn_completo, 2)} veces a lo largo de su vida y se divorciaría {formatNumber(rup_ult[0]?.icd_completo, 2)} veces. Dividiendo una cifra por otra, **unos {formatNumber(rup_ult[0]?.probabilidad_completo, 0)} de cada 100 matrimonios acabarían en divorcio**. Otra forma de verlo: ese año hubo {formatNumber(rup_ult[0]?.por_100_completo, 0)} divorcios por cada 100 bodas, aunque los divorcios de un año vienen de bodas de muchos años distintos. Los hombres se divorcian de media a los {formatNumber(rup_ult[0]?.edad_div_h, 1)} años y las mujeres a los {formatNumber(rup_ult[0]?.edad_div_m, 1)}.

<LineChart
    data={prob}
    x=anio_txt
    y=valor
    series=indicador
    yFmt='0'
    colorPalette={['#64748b', '#b91c1c']}
    title="Divorcios por cada 100 bodas y probabilidad aproximada de divorcio"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir del INE. Probabilidad aproximada = indicador coyuntural de divorcialidad ÷ indicador coyuntural de nupcialidad. Es una medida de un solo año, no el seguimiento de una generación: en 2020 se dispara porque la pandemia hundió las bodas. Desde 2006 (primer año completo tras la ley de 2005). Método y límites en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md">docs/elaboracion-propia/familias.md</a>.</p>

## ¿Cómo son los divorcios? Hijos y custodia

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

En {custodia_res[0]?.anio_ult} el {formatNumber(custodia_res[0]?.hijos_ult, 1)} % de los divorcios afectaba a parejas con hijos menores. Cuando hay que decidir la custodia, la **custodia compartida** se acordó o se dictó en el **{formatNumber(custodia_res[0]?.compartida_ult, 1)} %** de los casos, frente al {formatNumber(custodia_res[0]?.compartida_ini, 1)} % en {custodia_res[0]?.anio_ini}; la madre se quedó con la custodia en el {formatNumber(custodia_res[0]?.madre_ult, 1)} % y el padre en el {formatNumber(custodia_res[0]?.padre_ult, 1)} %. El {formatNumber(custodia_res[0]?.largos_ult, 1)} % de los matrimonios que se divorciaron llevaba 20 años o más casado.

<Grid cols=2>
    <BarChart
        data={perfil.filter(d => d.dimension === 'custodia')}
        x=anio_txt
        y=divorcios_pct
        series=categoria
        type=stacked
        yFmt='0"%"'
        colorPalette={['#db2777', '#7c3aed', '#1d4ed8', '#94a3b8']}
        yAxisTitle="% de los divorcios con custodia"
        title="¿Quién se queda con la custodia de los hijos menores?"
    />
    <BarChart
        data={perfil.filter(d => d.dimension === 'duracion' && d.anio === custodia_res[0]?.anio_ult)}
        x=categoria
        y=divorcios_pct
        sort=false
        yFmt='0.0"%"'
        fillColor="#64748b"
        title="Divorcios según cuánto duró el matrimonio, {custodia_res[0]?.anio_ult} (%)"
    />
</Grid>

<p class="text-xs text-gray-500">Custodia: solo divorcios entre personas de distinto sexo en los que hay hijos menores sobre los que decidir. «Otros»: abuelos, otros familiares o instituciones. Fuente: INE, Estadística de Nulidades, Separaciones y Divorcios; incluye los divorcios ante notario o letrado de la Administración de Justicia.</p>

## Hijos fuera del matrimonio y madres más mayores

En {nac_ult[0]?.anio}, el **{formatNumber(nac_ult[0]?.nacidos_madre_no_casada_pct, 1)} %** de los niños nació de madre no casada, frente al {formatNumber(nac_ult[0]?.no_casada_primero, 1)} % en {nac_ult[0]?.anio_primero}; en la UE-27 son el {formatNumber(ue_ult[0]?.ue_fuera, 1)} %. Uno de cada {formatNumber(100 / nac_ult[0]?.nacimientos_madre_40_mas_pct, 0)} nacimientos ({formatNumber(nac_ult[0]?.nacimientos_madre_40_mas_pct, 1)} %) fue de una madre de 40 años o más: {formatNumber(nac_ult[0]?.nacimientos_madre_40_mas, 0)} niños. En {nac_ult[0]?.anio_min_40} eran el {formatNumber(nac_ult[0]?.min_40, 1)} %, el mínimo de la serie; en {nac_ult[0]?.anio_primero}, cuando las familias numerosas eran más comunes, el {formatNumber(nac_ult[0]?.madre_40_primero, 1)} %.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.nacidos_fuera_matrimonio_pct !== null && d.anio >= 1975)}
        x=anio_txt
        y=nacidos_fuera_matrimonio_pct
        series=territorio
        yFmt='0"%"'
        yAxisTitle="% de los nacidos"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Nacidos fuera del matrimonio (% del total)"
    />
    <LineChart
        data={ue.filter(d => d.edad_primer_hijo !== null)}
        x=anio_txt
        y=edad_primer_hijo
        series=territorio
        yFmt='0.0'
        yAxisTitle="años"
        startingAtZero={false}
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Edad media de la madre al primer hijo"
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
    yAxisTitle="% de los nacimientos"
    colorPalette={['#7c3aed', '#f59e0b']}
    title="Nacimientos de madres de 40 años o más y de menos de 20, en % del total"
/>

<p class="text-xs text-gray-500">Madre no casada: soltera, separada, divorciada o viuda en el momento del parto, viva o no en pareja. La Encuesta de Fecundidad 2018 del INE (hijos deseados frente a tenidos) no está en la API del INE y no se incluye.</p>

## ¿Cómo se vive? Tipos de hogar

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

En {hog_res[0]?.anio}, el {formatNumber(hog_res[0]?.solos, 1)} % de los hogares españoles era de una persona sola (media UE-27: {formatNumber(hog_res[0]?.solos_ue, 1)} %), y en el {formatNumber(hog_res[0]?.solos_65, 1)} % esa persona tenía 65 años o más. Los hogares monoparentales (un adulto con hijos dependientes) eran el {formatNumber(hog_res[0]?.monoparental, 1)} % ({formatNumber(hog_res[0]?.monoparental_ue, 1)} % en la UE). En España pesan más que en la UE los hogares de **tres o más adultos sin hijos dependientes** ({formatNumber(hog_res[0]?.tres_adultos, 1)} % frente a {formatNumber(hog_res[0]?.tres_adultos_ue, 1)} %): hijos adultos que siguen en casa de sus padres y hogares de varias generaciones.

<DataTable data={hogares_ult} rows=all>
    <Column id=tipo_hogar title="Tipo de hogar" />
    <Column id=espana title="España" fmt='0.0"%"' contentType=bar barColor="#fecaca" />
    <Column id=ue title="UE-27" fmt='0.0"%"' />
    <Column id=alemania title="Alemania" fmt='0.0"%"' />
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
    yAxisTitle="% de los hogares"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Hogares monoparentales (un adulto con hijos dependientes), % del total"
/>

<p class="text-xs text-gray-500">Eurostat, Encuesta de Condiciones de Vida (EU-SILC). Hijos dependientes: menores de 18 años y jóvenes de 18 a 24 inactivos que viven con al menos uno de sus padres. Los tipos se solapan (por edad y por sexo), así que no suman 100. El reparto de los hogares monoparentales según quién los encabeza solo está en la Encuesta Continua de Hogares (2013-2020) y en el Censo, que no tienen API; no se incluye. Las personas por hogar, por comunidad y provincia, están en <a href="/demografia/hogares">Hogares</a>.</p>

## ¿Quién cuida de los más pequeños?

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

En {cuidado_res[0]?.anio}, el **{formatNumber(cuidado_res[0]?.es, 1)} %** de los niños menores de 3 años iba a una escuela infantil o tenía otro cuidado formal, frente al {formatNumber(cuidado_res[0]?.ue, 1)} % de media en la UE-27 y al {formatNumber(cuidado_res[0]?.es_ini, 1)} % de España en {cuidado_res[0]?.anio_ini}. El {formatNumber(cuidado_res[0]?.es_30, 1)} % pasaba 30 horas a la semana o más. El resto se queda con sus padres, abuelos u otras personas sin contrato.

<Grid cols=2>
    <LineChart
        data={cuidado}
        x=anio_txt
        y=cuidado_formal_pct
        series=territorio
        yFmt='0"%"'
        yAxisTitle="% de los menores de 3 años"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Menores de 3 años en educación o cuidado formal (%)"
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
        title="Menores de 3 años en educación o cuidado formal en la UE, {cuidado_res[0]?.anio} (%)"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, EU-SILC: escuelas infantiles, colegios y cuidadoras profesionales pagadas. La escolarización de 0 a 2 años por comunidad está en <a href="/sociedad/escuela-y-profesorado">La escuela por dentro</a>; el empleo a tiempo parcial por cuidados, por sexo, en <a href="/sociedad/igualdad-de-genero">Mujeres y hombres</a>. Los permisos por nacimiento de la Seguridad Social no se incluyen: sus ficheros distinguen primer y segundo progenitor, no madre y padre.</p>

## Por comunidad autónoma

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

Los divorcios, las bodas civiles y los hijos fuera del matrimonio varían mucho entre comunidades. En {ccaa_res[0]?.anio}, la custodia compartida iba del {formatNumber(ccaa_res[0]?.max_comp_pct, 1)} % de los divorcios con hijos menores en {ccaa_res[0]?.max_comp} al {formatNumber(ccaa_res[0]?.min_comp_pct, 1)} % en {ccaa_res[0]?.min_comp}; los nacidos de madre no casada, del {formatNumber(ccaa_res[0]?.max_nc_pct, 1)} % en {ccaa_res[0]?.max_nc} al {formatNumber(ccaa_res[0]?.min_nc_pct, 1)} % en {ccaa_res[0]?.min_nc}. Los divorcios se cuentan donde se resuelven y las bodas y los nacimientos, por la residencia.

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
        title="Divorcios por 1.000 habitantes, {ccaa_res[0]?.anio}"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'tasa_divorcios_por_1000_hab', title: 'Divorcios por 1.000 hab.', fmt: 'num2'},
            {id: 'divorcio_probabilidad_pct', title: 'Probabilidad aprox. de divorcio (%)', fmt: 'num0'},
            {id: 'tasa_nupcialidad_por_1000_hab', title: 'Bodas por 1.000 hab.', fmt: 'num2'}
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
        title="Custodia compartida, % de los divorcios con hijos menores, {ccaa_res[0]?.anio}"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'custodia_compartida', title: 'Custodia compartida', fmt: 'pct1'},
            {id: 'no_casada', title: 'Nacidos de madre no casada', fmt: 'pct1'}
        ]}
    />
</Grid>

<DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidad" />
    <Column id=tasa_divorcios_por_1000_hab title="Divorcios por 1.000 hab." fmt=num2 contentType=bar barColor="#cbd5e1" />
    <Column id=divorcio_probabilidad_pct title="Prob. aprox. de divorcio (%)" fmt=num0 />
    <Column id=tasa_nupcialidad_por_1000_hab title="Bodas por 1.000 hab." fmt=num2 />
    <Column id=edad_primer_matrimonio_mujeres title="Edad 1.ª boda (ellas)" fmt=num1 />
    <Column id=civiles title="Bodas civiles" fmt=pct0 />
    <Column id=mismo_sexo title="Bodas mismo sexo" fmt=pct1 />
    <Column id=no_casada title="Nacidos madre no casada" fmt=pct0 />
    <Column id=custodia_compartida title="Custodia compartida" fmt=pct0 />
</DataTable>

```sql ccaa_sel
SELECT cod AS cod_ccaa, nombre AS ccaa FROM mother.territorios WHERE nivel = 'ccaa' ORDER BY nombre
```

<Dropdown name=comunidad data={ccaa_sel} value=cod_ccaa label=ccaa title="Comunidad" defaultValue="01" />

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
    yAxisTitle="por 1.000 habitantes"
    colorPalette={['#334155', '#db2777']}
    title="Bodas y divorcios por 1.000 habitantes en {ccaa_serie[0]?.comunidad}"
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

En {provincias[0]?.anio}, la provincia con más divorcios por habitante fue {provincias[0]?.provincia} ({formatNumber(provincias[0]?.tasa_divorcios_por_1000_hab, 2)} por 1.000 habitantes) y la que menos, {provincias.slice(-1)[0]?.provincia} ({formatNumber(provincias.slice(-1)[0]?.tasa_divorcios_por_1000_hab, 2)}).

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
    title="Matrimonios por 1.000 habitantes en cada provincia, {provincias[0]?.anio}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'tasa_nupcialidad_por_1000_hab', title: 'Bodas por 1.000 hab.', fmt: 'num2'},
        {id: 'tasa_divorcios_por_1000_hab', title: 'Divorcios por 1.000 hab.', fmt: 'num2'},
        {id: 'divorcios_por_100_matrimonios', title: 'Divorcios por 100 bodas', fmt: 'num0'}
    ]}
/>

---

## Fuentes y notas

- **[INE – Indicadores Demográficos Básicos](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254735573002)**: tasa bruta de nupcialidad por comunidad ([1456](https://www.ine.es/jaxiT3/Tabla.htm?t=1456)) y provincia ([1493](https://www.ine.es/jaxiT3/Tabla.htm?t=1493)), edad media al primer matrimonio ([1430](https://www.ine.es/jaxiT3/Tabla.htm?t=1430)), indicador coyuntural de nupcialidad ([1457](https://www.ine.es/jaxiT3/Tabla.htm?t=1457)), nacidos de madre no casada ([1444](https://www.ine.es/jaxiT3/Tabla.htm?t=1444)), tasa bruta de divorcios por comunidad ([25204](https://www.ine.es/jaxiT3/Tabla.htm?t=25204)) y provincia ([25212](https://www.ine.es/jaxiT3/Tabla.htm?t=25212)), indicador coyuntural de divorcialidad ([25210](https://www.ine.es/jaxiT3/Tabla.htm?t=25210)) y edad media al divorcio ([25211](https://www.ine.es/jaxiT3/Tabla.htm?t=25211)).
- **[INE – Movimiento Natural de la Población](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177007)**: matrimonios por residencia ([6529](https://www.ine.es/jaxiT3/Tabla.htm?t=6529)), entre hombres ([9109](https://www.ine.es/jaxiT3/Tabla.htm?t=9109)) y entre mujeres ([9110](https://www.ine.es/jaxiT3/Tabla.htm?t=9110)), por forma de celebración ([37643](https://www.ine.es/jaxiT3/Tabla.htm?t=37643)), con algún cónyuge extranjero ([53667](https://www.ine.es/jaxiT3/Tabla.htm?t=53667)) y nacimientos por edad de la madre ([6511](https://www.ine.es/jaxiT3/Tabla.htm?t=6511)).
- **[INE – Estadística de Nulidades, Separaciones y Divorcios](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176798)**: nulidades, separaciones y divorcios ([20171](https://www.ine.es/jaxiT3/Tabla.htm?t=20171)), divorcios por tipo ([21475](https://www.ine.es/jaxiT3/Tabla.htm?t=21475)), duración del matrimonio ([21477](https://www.ine.es/jaxiT3/Tabla.htm?t=21477)), hijos ([21478](https://www.ine.es/jaxiT3/Tabla.htm?t=21478)) y custodia ([21549](https://www.ine.es/jaxiT3/Tabla.htm?t=21549)). Empieza en 2005; el último año ({rup_ult[0]?.anio}) se publica antes que las bodas de ese año.
- **[Eurostat](https://ec.europa.eu/eurostat/web/population-demography/demography-population-stock-balance/database)**: indicadores de nupcialidad ([demo_nind](https://ec.europa.eu/eurostat/databrowser/view/demo_nind/default/table)), de divorcio ([demo_ndivind](https://ec.europa.eu/eurostat/databrowser/view/demo_ndivind/default/table)) y de fecundidad ([demo_find](https://ec.europa.eu/eurostat/databrowser/view/demo_find/default/table)), edad de salida del hogar de los padres ([yth_demo_030](https://ec.europa.eu/eurostat/databrowser/view/yth_demo_030/default/table)), tipos de hogar ([ilc_lvph02](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvph02/default/table)) y cuidado formal de los niños ([ilc_caindformal](https://ec.europa.eu/eurostat/databrowser/view/ilc_caindformal/default/table)).
- **Elaboración propia**: calendario familiar, divorcios por cada 100 bodas y probabilidad aproximada de divorcio. Método en [docs/elaboracion-propia/familias.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md).
- No se incluyen: hijos deseados frente a tenidos (Encuesta de Fecundidad 2018), mujeres sin hijos por generación, adopciones y menores tutelados (boletín del Ministerio de Derechos Sociales en PDF), permisos por nacimiento por sexo y tiempo dedicado a los cuidados (Encuesta de Empleo del Tiempo 2009-2010).

<LastRefreshed prefix="Datos actualizados" />
