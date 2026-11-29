---
title: "Famílies: parelles, casaments, divorcis i fills"
description: "Matrimonis i divorcis per cada 1.000 habitants des del 1975, edat en casar-se i en tenir el primer fill, casaments civils i entre persones del mateix sexe, custòdia compartida, nascuts fora del matrimoni, tipus de llar i escola bressol, per comunitat i davant la UE (INE, Eurostat)."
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

# 💍 Famílies: parelles, casaments, divorcis i fills

Quantes parelles es casen i es divorcien a Espanya en relació amb la seva població, a quina edat, de quina manera, quants infants neixen fora del matrimoni, com són les llars i quants infants petits van a l'escola bressol. Cada dada es compara amb la mitjana de la UE i amb Alemanya, França, Itàlia i Portugal, i entre comunitats autònomes. Els naixements, els fills per dona i l'edat mitjana de les mares són a [Natalitat](/ca/demografia/natalidad); la mida de les llars, a [Llars](/ca/demografia/hogares); l'edat a què els joves se'n van de casa, a [Joves](/ca/sociedad/jovenes).

<Grid cols=4>
    <KpiCard
        title="Matrimonis per cada 1.000 habitants"
        value={mat_ult[0]?.tasa_nupcialidad_por_1000_hab}
        formattedValue="{formatNumber(mat_ult[0]?.tasa_nupcialidad_por_1000_hab, 2)}"
        period="{mat_ult[0]?.anio} · {formatNumber(mat_ult[0]?.tasa_primero, 2)} el {mat_ult[0]?.anio_primero} · mitjana UE-27: {formatNumber(ue_ult[0]?.ue_nupcialidad, 1)}"
        source="INE"
        sparklineData={mat.filter(d => d.tasa_nupcialidad_por_1000_hab !== null).map(d => ({...d, y: d.tasa_nupcialidad_por_1000_hab}))}
    />
    <KpiCard
        title="Divorcis per cada 1.000 habitants"
        value={rup_ult[0]?.tasa_completo}
        formattedValue="{formatNumber(rup_ult[0]?.tasa_completo, 2)}"
        period="{rup_ult[0]?.anio_completo} · mitjana UE-27: {formatNumber(ue_ult[0]?.ue_divorcios, 1)}"
        source="INE"
        sparklineData={rup.filter(d => d.tasa_divorcios_por_1000_hab !== null).map(d => ({...d, y: d.tasa_divorcios_por_1000_hab}))}
    />
    <KpiCard
        title="Edat mitjana al primer matrimoni"
        value={mat_ult[0]?.edad_primer_matrimonio_mujeres}
        formattedValue="{formatNumber(mat_ult[0]?.edad_primer_matrimonio_mujeres, 1)} anys"
        period="elles, {mat_ult[0]?.anio} · ells: {formatNumber(mat_ult[0]?.edad_primer_matrimonio_hombres, 1)} · {formatNumber(mat_ult[0]?.edad_m_primero, 1)} el {mat_ult[0]?.anio_primero}"
        source="INE"
        sparklineData={mat.filter(d => d.edad_primer_matrimonio_mujeres !== null).map(d => ({...d, y: d.edad_primer_matrimonio_mujeres}))}
    />
    <KpiCard
        title="Nascuts de mare no casada"
        value={nac_ult[0]?.nacidos_madre_no_casada_pct}
        formattedValue="{formatNumber(nac_ult[0]?.nacidos_madre_no_casada_pct, 1)} %"
        period="{nac_ult[0]?.anio} · {formatNumber(nac_ult[0]?.no_casada_primero, 1)} % el {nac_ult[0]?.anio_primero} · UE-27: {formatNumber(ue_ult[0]?.ue_fuera, 1)} %"
        source="INE"
        sparklineData={nac.map(d => ({...d, y: d.nacidos_madre_no_casada_pct}))}
    />
</Grid>

## La gent es casa menys?

El {mat_ult[0]?.anio} hi va haver **{formatNumber(mat_ult[0]?.tasa_nupcialidad_por_1000_hab, 2)} matrimonis per cada 1.000 habitants**, davant de {formatNumber(mat_ult[0]?.tasa_primero, 2)} el {mat_ult[0]?.anio_primero}. En nombres absoluts van ser {formatNumber(mat_ult[0]?.matrimonios, 0)} casaments, davant de {formatNumber(mat_ult[0]?.matrimonios_primero, 0)} el {mat_ult[0]?.anio_primero}, amb una població molt més petita llavors. La mitjana de la UE-27 és de {formatNumber(ue_ult[0]?.ue_nupcialidad, 1)} matrimonis per cada 1.000 habitants. L'enfonsament del 2020 es deu a la pandèmia.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.tasa_nupcialidad_por_1000_hab !== null && d.anio >= 1975)}
        x=anio_txt
        y=tasa_nupcialidad_por_1000_hab
        series=territorio
        yFmt='0.0'
        yAxisTitle="per cada 1.000 habitants"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Matrimonis per cada 1.000 habitants"
    />
    <BarChart
        data={mat.filter(d => d.matrimonios_civiles_pct !== null)}
        x=anio_txt
        y=matrimonios_civiles_pct
        yFmt='0"%"'
        fillColor="#7c3aed"
        yAxisTitle="% dels casaments"
        title="Casaments només civils, en % del total"
    />
</Grid>

El {mat_ult[0]?.anio} el **{formatNumber(mat_ult[0]?.matrimonios_civiles_pct, 1)} %** dels casaments van ser només civils, davant del {formatNumber(mat_ult[0]?.civiles_primero, 1)} % el {mat_ult[0]?.anio_civil_primero}. Des de la llei de juliol del 2005 es poden casar persones del mateix sexe: el {mat_ult[0]?.anio} van ser {formatNumber(mat_ult[0]?.matrimonios_mismo_sexo, 0)} casaments, el {formatNumber(mat_ult[0]?.matrimonios_mismo_sexo_pct, 1)} % del total ({formatNumber(mat_ult[0]?.mismo_sexo_primero, 0)} en els sis mesos del 2005). En el {formatNumber(mat_ult[0]?.matrimonios_extranjero_pct, 1)} % dels casaments almenys un dels cònjuges era estranger.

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
    yAxisTitle="% dels casaments"
    colorPalette={['#db2777', '#0f766e']}
    title="Casaments entre persones del mateix sexe i amb algun cònjuge estranger, en % del total"
/>

## A quina edat? El calendari familiar s'endarrereix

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

El {cal_res[0]?.anio_ini} les espanyoles es casaven per primera vegada, de mitjana, als {formatNumber(cal_res[0]?.boda_ini, 1)} anys i tenien el primer fill als {formatNumber(cal_res[0]?.hijo_ini, 1)}. El {cal_res[0]?.anio_ult}, als **{formatNumber(cal_res[0]?.boda_ult, 1)}** i als **{formatNumber(cal_res[0]?.hijo_ult, 1)}**; i deixaven la casa dels pares, de mitjana, als {formatNumber(cal_res[0]?.eman_ult, 1)}. Des del {cal_res[0]?.anio_cruce} el primer fill arriba abans que el primer casament: moltes parelles tenen fills sense casar-se, o no es casen mai.

<LineChart
    data={calendario}
    x=anio_txt
    y=edad
    series=hito
    yFmt='0.0'
    yAxisTitle="anys"
    startingAtZero={false}
    colorPalette={['#0f766e', '#db2777', '#7c3aed', '#c4b5fd']}
    title="Edat mitjana de cada fita del calendari familiar a Espanya"
/>

<p class="text-xs text-gray-500">Elaboració pròpia a partir de l'INE (edat mitjana al primer matrimoni i de la mare al primer fill) i d'Eurostat (edat mitjana estimada de sortida de la llar dels pares, des del 2000). Són mitjanes de persones diferents en cada fita, no la biografia de les mateixes persones. Mètode a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md">docs/elaboracion-propia/familias.md</a>.</p>

<BarChart
    data={ue_paises.filter(d => d.edad_boda_mujeres !== null).sort((a, b) => b.edad_boda_mujeres - a.edad_boda_mujeres)}
    x=pais
    y=edad_boda_mujeres
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Edat mitjana de les dones al primer matrimoni a la UE (últim any amb dada des del 2015)"
/>

## Quants matrimonis acaben en divorci?

El divorci és legal a Espanya des del 1981. La llei de juliol del 2005 va permetre divorciar-se sense separació prèvia ni al·legar causa: el 2006 la taxa va saltar a {formatNumber(ue_ult[0]?.es_divorcios_2006, 2)} divorcis per cada 1.000 habitants, el màxim de la sèrie, i des de llavors ha baixat. El {rup_ult[0]?.anio_completo} hi va haver **{formatNumber(rup_ult[0]?.tasa_completo, 2)} divorcis per cada 1.000 habitants** ({formatNumber(rup_ult[0]?.divorcios_completo, 0)} divorcis), davant de {formatNumber(ue_ult[0]?.ue_divorcios, 1)} de mitjana a la UE-27. Segons l'estadística judicial de l'INE, el {rup_ult[0]?.anio} es van resoldre {formatNumber(rup_ult[0]?.divorcios, 0)} divorcis, {formatNumber(rup_ult[0]?.separaciones, 0)} separacions i {formatNumber(rup_ult[0]?.nulidades, 0)} nul·litats.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.tasa_divorcios_por_1000_hab !== null && d.anio >= 1975)}
        x=anio_txt
        y=tasa_divorcios_por_1000_hab
        series=territorio
        yFmt='0.0'
        yAxisTitle="per cada 1.000 habitants"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Divorcis per cada 1.000 habitants"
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
        title="Divorcis per cada 1.000 habitants a la UE (últim any amb dada des del 2015)"
    />
</Grid>

<p class="text-xs text-gray-500">Sèrie d'Eurostat, que per a Espanya comença el 1981. Alemanya i França han deixat d'enviar la dada a Eurostat els darrers anys; la barra fa servir l'últim any disponible de cada país.</p>

```sql prob
SELECT anio_txt, 'Divorcios por cada 100 bodas del mismo año' AS indicador, divorcios_por_100_matrimonios AS valor FROM ${rup} WHERE divorcios_por_100_matrimonios IS NOT NULL AND anio >= 2006
UNION ALL
SELECT anio_txt, 'Probabilidad aproximada de divorcio (%)', divorcio_probabilidad_pct FROM ${rup} WHERE divorcio_probabilidad_pct IS NOT NULL AND anio >= 2006
ORDER BY anio_txt
```

Amb el comportament del {rup_ult[0]?.anio_completo}, cada persona es casaria de mitjana {formatNumber(rup_ult[0]?.icn_completo, 2)} vegades al llarg de la vida i es divorciaria {formatNumber(rup_ult[0]?.icd_completo, 2)} vegades. Dividint una xifra per l'altra, **uns {formatNumber(rup_ult[0]?.probabilidad_completo, 0)} de cada 100 matrimonis acabarien en divorci**. Una altra manera de veure-ho: aquell any hi va haver {formatNumber(rup_ult[0]?.por_100_completo, 0)} divorcis per cada 100 casaments, encara que els divorcis d'un any vénen de casaments de molts anys diferents. Els homes es divorcien de mitjana als {formatNumber(rup_ult[0]?.edad_div_h, 1)} anys i les dones als {formatNumber(rup_ult[0]?.edad_div_m, 1)}.

<LineChart
    data={prob}
    x=anio_txt
    y=valor
    series=indicador
    yFmt='0'
    colorPalette={['#64748b', '#b91c1c']}
    title="Divorcis per cada 100 casaments i probabilitat aproximada de divorci"
/>

<p class="text-xs text-gray-500">Elaboració pròpia a partir de l'INE. Probabilitat aproximada = indicador conjuntural de divorcialitat ÷ indicador conjuntural de nupcialitat. És una mesura d'un sol any, no el seguiment d'una generació: el 2020 es dispara perquè la pandèmia va enfonsar els casaments. Des del 2006 (primer any complet després de la llei del 2005). Mètode i límits a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md">docs/elaboracion-propia/familias.md</a>.</p>

## Com són els divorcis? Fills i custòdia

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

El {custodia_res[0]?.anio_ult} el {formatNumber(custodia_res[0]?.hijos_ult, 1)} % dels divorcis afectava parelles amb fills menors. Quan cal decidir la custòdia, la **custòdia compartida** es va acordar o dictar en el **{formatNumber(custodia_res[0]?.compartida_ult, 1)} %** dels casos, davant del {formatNumber(custodia_res[0]?.compartida_ini, 1)} % el {custodia_res[0]?.anio_ini}; la mare es va quedar la custòdia en el {formatNumber(custodia_res[0]?.madre_ult, 1)} % i el pare en el {formatNumber(custodia_res[0]?.padre_ult, 1)} %. El {formatNumber(custodia_res[0]?.largos_ult, 1)} % dels matrimonis que es van divorciar duraven 20 anys o més.

<Grid cols=2>
    <BarChart
        data={perfil.filter(d => d.dimension === 'custodia')}
        x=anio_txt
        y=divorcios_pct
        series=categoria
        type=stacked
        yFmt='0"%"'
        colorPalette={['#db2777', '#7c3aed', '#1d4ed8', '#94a3b8']}
        yAxisTitle="% dels divorcis amb custòdia"
        title="Qui es queda la custòdia dels fills menors?"
    />
    <BarChart
        data={perfil.filter(d => d.dimension === 'duracion' && d.anio === custodia_res[0]?.anio_ult)}
        x=categoria
        y=divorcios_pct
        sort=false
        yFmt='0.0"%"'
        fillColor="#64748b"
        title="Divorcis segons quant va durar el matrimoni, {custodia_res[0]?.anio_ult} (%)"
    />
</Grid>

<p class="text-xs text-gray-500">Custòdia: només divorcis entre persones de sexe diferent en què hi ha fills menors sobre els quals decidir. «Otros» (altres): avis, altres familiars o institucions. Font: INE, Estadística de Nul·litats, Separacions i Divorcis; inclou els divorcis davant notari o lletrat de l'Administració de Justícia.</p>

## Fills fora del matrimoni i mares més grans

El {nac_ult[0]?.anio}, el **{formatNumber(nac_ult[0]?.nacidos_madre_no_casada_pct, 1)} %** dels infants va néixer de mare no casada, davant del {formatNumber(nac_ult[0]?.no_casada_primero, 1)} % el {nac_ult[0]?.anio_primero}; a la UE-27 són el {formatNumber(ue_ult[0]?.ue_fuera, 1)} %. Un de cada {formatNumber(100 / nac_ult[0]?.nacimientos_madre_40_mas_pct, 0)} naixements ({formatNumber(nac_ult[0]?.nacimientos_madre_40_mas_pct, 1)} %) va ser d'una mare de 40 anys o més: {formatNumber(nac_ult[0]?.nacimientos_madre_40_mas, 0)} infants. El {nac_ult[0]?.anio_min_40} eren el {formatNumber(nac_ult[0]?.min_40, 1)} %, el mínim de la sèrie; el {nac_ult[0]?.anio_primero}, quan les famílies nombroses eren més comunes, el {formatNumber(nac_ult[0]?.madre_40_primero, 1)} %.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.nacidos_fuera_matrimonio_pct !== null && d.anio >= 1975)}
        x=anio_txt
        y=nacidos_fuera_matrimonio_pct
        series=territorio
        yFmt='0"%"'
        yAxisTitle="% dels nascuts"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Nascuts fora del matrimoni (% del total)"
    />
    <LineChart
        data={ue.filter(d => d.edad_primer_hijo !== null)}
        x=anio_txt
        y=edad_primer_hijo
        series=territorio
        yFmt='0.0'
        yAxisTitle="anys"
        startingAtZero={false}
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Edat mitjana de la mare al primer fill"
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
    yAxisTitle="% dels naixements"
    colorPalette={['#7c3aed', '#f59e0b']}
    title="Naixements de mares de 40 anys o més i de menys de 20, en % del total"
/>

<p class="text-xs text-gray-500">Mare no casada: soltera, separada, divorciada o vídua en el moment del part, visqui o no en parella. L'Enquesta de Fecunditat 2018 de l'INE (fills desitjats davant de tinguts) no és a l'API de l'INE i no s'inclou.</p>

## Com es viu? Tipus de llar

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

El {hog_res[0]?.anio}, el {formatNumber(hog_res[0]?.solos, 1)} % de les llars espanyoles era d'una persona sola (mitjana UE-27: {formatNumber(hog_res[0]?.solos_ue, 1)} %), i en el {formatNumber(hog_res[0]?.solos_65, 1)} % aquesta persona tenia 65 anys o més. Les llars monoparentals (un adult amb fills dependents) eren el {formatNumber(hog_res[0]?.monoparental, 1)} % ({formatNumber(hog_res[0]?.monoparental_ue, 1)} % a la UE). A Espanya pesen més que a la UE les llars de **tres o més adults sense fills dependents** ({formatNumber(hog_res[0]?.tres_adultos, 1)} % davant del {formatNumber(hog_res[0]?.tres_adultos_ue, 1)} %): fills adults que continuen a casa dels pares i llars de diverses generacions.

<DataTable data={hogares_ult} rows=all>
    <Column id=tipo_hogar title="Tipus de llar" />
    <Column id=espana title="Espanya" fmt='0.0"%"' contentType=bar barColor="#fecaca" />
    <Column id=ue title="UE-27" fmt='0.0"%"' />
    <Column id=alemania title="Alemanya" fmt='0.0"%"' />
    <Column id=francia title="França" fmt='0.0"%"' />
    <Column id=italia title="Itàlia" fmt='0.0"%"' />
    <Column id=portugal title="Portugal" fmt='0.0"%"' />
</DataTable>

<LineChart
    data={hogares.filter(d => d.tipo_hogar_cod === 'A1_DCH')}
    x=anio_txt
    y=hogares_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% de les llars"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Llars monoparentals (un adult amb fills dependents), % del total"
/>

<p class="text-xs text-gray-500">Eurostat, Enquesta de Condicions de Vida (EU-SILC). Fills dependents: menors de 18 anys i joves de 18 a 24 inactius que viuen amb almenys un dels pares. Els tipus se superposen (per edat i per sexe), així que no sumen 100. El repartiment de les llars monoparentals segons qui les encapçala només és a l'Enquesta Contínua de Llars (2013-2020) i al Cens, que no tenen API; no s'inclou. Les persones per llar, per comunitat i província, són a <a href="/ca/demografia/hogares">Llars</a>.</p>

## Qui té cura dels més petits?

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

El {cuidado_res[0]?.anio}, el **{formatNumber(cuidado_res[0]?.es, 1)} %** dels infants de menys de 3 anys anava a una escola bressol o tenia una altra cura formal, davant del {formatNumber(cuidado_res[0]?.ue, 1)} % de mitjana a la UE-27 i del {formatNumber(cuidado_res[0]?.es_ini, 1)} % d'Espanya el {cuidado_res[0]?.anio_ini}. El {formatNumber(cuidado_res[0]?.es_30, 1)} % hi passava 30 hores a la setmana o més. La resta es queda amb els pares, els avis o altres persones sense contracte.

<Grid cols=2>
    <LineChart
        data={cuidado}
        x=anio_txt
        y=cuidado_formal_pct
        series=territorio
        yFmt='0"%"'
        yAxisTitle="% dels menors de 3 anys"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Menors de 3 anys en educació o cura formal (%)"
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
        title="Menors de 3 anys en educació o cura formal a la UE, {cuidado_res[0]?.anio} (%)"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, EU-SILC: escoles bressol, escoles i cuidadores professionals pagades. L'escolarització de 0 a 2 anys per comunitat és a <a href="/ca/sociedad/escuela-y-profesorado">L'escola per dins</a>; la feina a temps parcial per cures, per sexe, a <a href="/ca/sociedad/igualdad-de-genero">Dones i homes</a>. Els permisos per naixement de la Seguretat Social no s'inclouen: els seus fitxers distingeixen primer i segon progenitor, no mare i pare.</p>

## Per comunitat autònoma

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

Els divorcis, els casaments civils i els fills fora del matrimoni varien molt entre comunitats. El {ccaa_res[0]?.anio}, la custòdia compartida anava del {formatNumber(ccaa_res[0]?.max_comp_pct, 1)} % dels divorcis amb fills menors a {ccaa_res[0]?.max_comp} al {formatNumber(ccaa_res[0]?.min_comp_pct, 1)} % a {ccaa_res[0]?.min_comp}; els nascuts de mare no casada, del {formatNumber(ccaa_res[0]?.max_nc_pct, 1)} % a {ccaa_res[0]?.max_nc} al {formatNumber(ccaa_res[0]?.min_nc_pct, 1)} % a {ccaa_res[0]?.min_nc}. Els divorcis es compten on es resolen i els casaments i els naixements, per la residència.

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
        attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE"
        title="Divorcis per cada 1.000 habitants, {ccaa_res[0]?.anio}"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'tasa_divorcios_por_1000_hab', title: 'Divorcis per 1.000 hab.', fmt: 'num2'},
            {id: 'divorcio_probabilidad_pct', title: 'Probabilitat aprox. de divorci (%)', fmt: 'num0'},
            {id: 'tasa_nupcialidad_por_1000_hab', title: 'Casaments per 1.000 hab.', fmt: 'num2'}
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
        attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE"
        title="Custòdia compartida, % dels divorcis amb fills menors, {ccaa_res[0]?.anio}"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'custodia_compartida', title: 'Custòdia compartida', fmt: 'pct1'},
            {id: 'no_casada', title: 'Nascuts de mare no casada', fmt: 'pct1'}
        ]}
    />
</Grid>

<DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat" />
    <Column id=tasa_divorcios_por_1000_hab title="Divorcis per 1.000 hab." fmt=num2 contentType=bar barColor="#cbd5e1" />
    <Column id=divorcio_probabilidad_pct title="Prob. aprox. de divorci (%)" fmt=num0 />
    <Column id=tasa_nupcialidad_por_1000_hab title="Casaments per 1.000 hab." fmt=num2 />
    <Column id=edad_primer_matrimonio_mujeres title="Edat 1r casament (elles)" fmt=num1 />
    <Column id=civiles title="Casaments civils" fmt=pct0 />
    <Column id=mismo_sexo title="Casaments mateix sexe" fmt=pct1 />
    <Column id=no_casada title="Nascuts mare no casada" fmt=pct0 />
    <Column id=custodia_compartida title="Custòdia compartida" fmt=pct0 />
</DataTable>

```sql ccaa_sel
SELECT cod AS cod_ccaa, nombre AS ccaa FROM mother.territorios WHERE nivel = 'ccaa' ORDER BY nombre
```

<Dropdown name=comunidad data={ccaa_sel} value=cod_ccaa label=ccaa title="Comunitat" defaultValue="01" />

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
    yAxisTitle="per cada 1.000 habitants"
    colorPalette={['#334155', '#db2777']}
    title="Casaments i divorcis per cada 1.000 habitants a {ccaa_serie[0]?.comunidad}"
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
/>

## Per província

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

El {provincias[0]?.anio}, la província amb més divorcis per habitant va ser {provincias[0]?.provincia} ({formatNumber(provincias[0]?.tasa_divorcios_por_1000_hab, 2)} per cada 1.000 habitants) i la que menys, {provincias.slice(-1)[0]?.provincia} ({formatNumber(provincias.slice(-1)[0]?.tasa_divorcios_por_1000_hab, 2)}).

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE"
    title="Matrimonis per cada 1.000 habitants a cada província, {provincias[0]?.anio}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'tasa_nupcialidad_por_1000_hab', title: 'Casaments per 1.000 hab.', fmt: 'num2'},
        {id: 'tasa_divorcios_por_1000_hab', title: 'Divorcis per 1.000 hab.', fmt: 'num2'},
        {id: 'divorcios_por_100_matrimonios', title: 'Divorcis per 100 casaments', fmt: 'num0'}
    ]}
/>

---

## Fonts i notes

- **[INE – Indicadores Demográficos Básicos](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254735573002)**: taxa bruta de nupcialitat per comunitat ([1456](https://www.ine.es/jaxiT3/Tabla.htm?t=1456)) i província ([1493](https://www.ine.es/jaxiT3/Tabla.htm?t=1493)), edat mitjana al primer matrimoni ([1430](https://www.ine.es/jaxiT3/Tabla.htm?t=1430)), indicador conjuntural de nupcialitat ([1457](https://www.ine.es/jaxiT3/Tabla.htm?t=1457)), nascuts de mare no casada ([1444](https://www.ine.es/jaxiT3/Tabla.htm?t=1444)), taxa bruta de divorcis per comunitat ([25204](https://www.ine.es/jaxiT3/Tabla.htm?t=25204)) i província ([25212](https://www.ine.es/jaxiT3/Tabla.htm?t=25212)), indicador conjuntural de divorcialitat ([25210](https://www.ine.es/jaxiT3/Tabla.htm?t=25210)) i edat mitjana al divorci ([25211](https://www.ine.es/jaxiT3/Tabla.htm?t=25211)).
- **[INE – Movimiento Natural de la Población](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177007)**: matrimonis per residència ([6529](https://www.ine.es/jaxiT3/Tabla.htm?t=6529)), entre homes ([9109](https://www.ine.es/jaxiT3/Tabla.htm?t=9109)) i entre dones ([9110](https://www.ine.es/jaxiT3/Tabla.htm?t=9110)), per forma de celebració ([37643](https://www.ine.es/jaxiT3/Tabla.htm?t=37643)), amb algun cònjuge estranger ([53667](https://www.ine.es/jaxiT3/Tabla.htm?t=53667)) i naixements per edat de la mare ([6511](https://www.ine.es/jaxiT3/Tabla.htm?t=6511)).
- **[INE – Estadística de Nulidades, Separaciones y Divorcios](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176798)**: nul·litats, separacions i divorcis ([20171](https://www.ine.es/jaxiT3/Tabla.htm?t=20171)), divorcis per tipus ([21475](https://www.ine.es/jaxiT3/Tabla.htm?t=21475)), durada del matrimoni ([21477](https://www.ine.es/jaxiT3/Tabla.htm?t=21477)), fills ([21478](https://www.ine.es/jaxiT3/Tabla.htm?t=21478)) i custòdia ([21549](https://www.ine.es/jaxiT3/Tabla.htm?t=21549)). Comença el 2005; l'últim any ({rup_ult[0]?.anio}) es publica abans que els casaments d'aquell any.
- **[Eurostat](https://ec.europa.eu/eurostat/web/population-demography/demography-population-stock-balance/database)**: indicadors de nupcialitat ([demo_nind](https://ec.europa.eu/eurostat/databrowser/view/demo_nind/default/table)), de divorci ([demo_ndivind](https://ec.europa.eu/eurostat/databrowser/view/demo_ndivind/default/table)) i de fecunditat ([demo_find](https://ec.europa.eu/eurostat/databrowser/view/demo_find/default/table)), edat de sortida de la llar dels pares ([yth_demo_030](https://ec.europa.eu/eurostat/databrowser/view/yth_demo_030/default/table)), tipus de llar ([ilc_lvph02](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvph02/default/table)) i cura formal dels infants ([ilc_caindformal](https://ec.europa.eu/eurostat/databrowser/view/ilc_caindformal/default/table)).
- **Elaboració pròpia**: calendari familiar, divorcis per cada 100 casaments i probabilitat aproximada de divorci. Mètode a [docs/elaboracion-propia/familias.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md).
- No s'inclouen: fills desitjats davant de tinguts (Enquesta de Fecunditat 2018), dones sense fills per generació, adopcions i menors tutelats (butlletí del Ministeri de Drets Socials en PDF), permisos per naixement per sexe i temps dedicat a les cures (Enquesta d'Ocupació del Temps 2009-2010).

<LastRefreshed prefix="Dades actualitzades" />
