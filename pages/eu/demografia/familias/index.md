---
title: "Familiak: bikoteak, ezkontzak, dibortzioak eta seme-alabak"
description: "Ezkontzak eta dibortzioak 1.000 biztanleko 1975etik, ezkontzeko eta lehen umea izateko adina, ezkontza zibilak eta sexu bereko pertsonen artekoak, zaintza partekatua, ezkontzatik kanpo jaiotakoak, etxe motak eta haur eskola, erkidegoka eta EBrekin alderatuta (INE, Eurostat)."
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

# 💍 Familiak: bikoteak, ezkontzak, dibortzioak eta seme-alabak

Espainian zenbat bikote ezkontzen eta dibortziatzen diren biztanleriarekiko, zein adinetan eta nola, zenbat haur jaiotzen diren ezkontzatik kanpo, nolakoak diren etxeak eta zenbat haur txiki joaten diren haur eskolara. Datu bakoitza EBko batez bestekoarekin eta Alemania, Frantzia, Italia eta Portugalekin alderatzen da, baita autonomia erkidegoen artean ere. Jaiotzak, emakume bakoitzeko seme-alabak eta amen batez besteko adina [Jaiotza-tasa](/eu/demografia/natalidad) orrian daude; etxeen tamaina, [Etxeak](/eu/demografia/hogares) orrian; gazteek etxetik alde egiteko adina, [Gazteak](/eu/sociedad/jovenes) orrian.

<Grid cols=4>
    <KpiCard
        title="Ezkontzak 1.000 biztanleko"
        value={mat_ult[0]?.tasa_nupcialidad_por_1000_hab}
        formattedValue="{formatNumber(mat_ult[0]?.tasa_nupcialidad_por_1000_hab, 2)}"
        period="{mat_ult[0]?.anio} · {formatNumber(mat_ult[0]?.tasa_primero, 2)} {mat_ult[0]?.anio_primero}an · EB-27ko batez bestekoa: {formatNumber(ue_ult[0]?.ue_nupcialidad, 1)}"
        source="INE"
        sparklineData={mat.filter(d => d.tasa_nupcialidad_por_1000_hab !== null).map(d => ({...d, y: d.tasa_nupcialidad_por_1000_hab}))}
    />
    <KpiCard
        title="Dibortzioak 1.000 biztanleko"
        value={rup_ult[0]?.tasa_completo}
        formattedValue="{formatNumber(rup_ult[0]?.tasa_completo, 2)}"
        period="{rup_ult[0]?.anio_completo} · EB-27ko batez bestekoa: {formatNumber(ue_ult[0]?.ue_divorcios, 1)}"
        source="INE"
        sparklineData={rup.filter(d => d.tasa_divorcios_por_1000_hab !== null).map(d => ({...d, y: d.tasa_divorcios_por_1000_hab}))}
    />
    <KpiCard
        title="Lehen ezkontzako batez besteko adina"
        value={mat_ult[0]?.edad_primer_matrimonio_mujeres}
        formattedValue="{formatNumber(mat_ult[0]?.edad_primer_matrimonio_mujeres, 1)} urte"
        period="emakumeak, {mat_ult[0]?.anio} · gizonak: {formatNumber(mat_ult[0]?.edad_primer_matrimonio_hombres, 1)} · {formatNumber(mat_ult[0]?.edad_m_primero, 1)} {mat_ult[0]?.anio_primero}an"
        source="INE"
        sparklineData={mat.filter(d => d.edad_primer_matrimonio_mujeres !== null).map(d => ({...d, y: d.edad_primer_matrimonio_mujeres}))}
    />
    <KpiCard
        title="Ezkondu gabeko amen jaiotzak"
        value={nac_ult[0]?.nacidos_madre_no_casada_pct}
        formattedValue="{formatNumber(nac_ult[0]?.nacidos_madre_no_casada_pct, 1)} %"
        period="{nac_ult[0]?.anio} · % {formatNumber(nac_ult[0]?.no_casada_primero, 1)} {nac_ult[0]?.anio_primero}an · EB-27: % {formatNumber(ue_ult[0]?.ue_fuera, 1)}"
        source="INE"
        sparklineData={nac.map(d => ({...d, y: d.nacidos_madre_no_casada_pct}))}
    />
</Grid>

## Gutxiago ezkontzen da jendea?

{mat_ult[0]?.anio}an **{formatNumber(mat_ult[0]?.tasa_nupcialidad_por_1000_hab, 2)} ezkontza izan ziren 1.000 biztanleko**, {mat_ult[0]?.anio_primero}an {formatNumber(mat_ult[0]?.tasa_primero, 2)} izan ziren bitartean. Zenbaki absolututan {formatNumber(mat_ult[0]?.matrimonios, 0)} ezkontza izan ziren, {mat_ult[0]?.anio_primero}ko {formatNumber(mat_ult[0]?.matrimonios_primero, 0)}en aldean, orduan biztanleria askoz txikiagoa zela. EB-27ko batez bestekoa {formatNumber(ue_ult[0]?.ue_nupcialidad, 1)} ezkontzakoa da 1.000 biztanleko. 2020ko beherakada pandemiak eragin zuen.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.tasa_nupcialidad_por_1000_hab !== null && d.anio >= 1975)}
        x=anio_txt
        y=tasa_nupcialidad_por_1000_hab
        series=territorio
        yFmt='0.0'
        yAxisTitle="1.000 biztanleko"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Ezkontzak 1.000 biztanleko"
    />
    <BarChart
        data={mat.filter(d => d.matrimonios_civiles_pct !== null)}
        x=anio_txt
        y=matrimonios_civiles_pct
        yFmt='0"%"'
        fillColor="#7c3aed"
        yAxisTitle="ezkontzen %"
        title="Ezkontza zibilak soilik, guztizkoaren %"
    />
</Grid>

{mat_ult[0]?.anio}an ezkontzen **% {formatNumber(mat_ult[0]?.matrimonios_civiles_pct, 1)}** zibilak soilik izan ziren, {mat_ult[0]?.anio_civil_primero}ko % {formatNumber(mat_ult[0]?.civiles_primero, 1)}en aldean. 2005eko uztaileko legeaz geroztik sexu bereko pertsonak ezkon daitezke: {mat_ult[0]?.anio}an {formatNumber(mat_ult[0]?.matrimonios_mismo_sexo, 0)} ezkontza izan ziren, guztizkoaren % {formatNumber(mat_ult[0]?.matrimonios_mismo_sexo_pct, 1)} (2005eko sei hilabeteetan {formatNumber(mat_ult[0]?.mismo_sexo_primero, 0)}). Ezkontzen % {formatNumber(mat_ult[0]?.matrimonios_extranjero_pct, 1)}ean ezkontideetako bat gutxienez atzerritarra zen.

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
    yAxisTitle="ezkontzen %"
    colorPalette={['#db2777', '#0f766e']}
    title="Sexu bereko ezkontzak eta ezkontide atzerritarren bat dutenak, guztizkoaren %"
/>

## Zein adinetan? Familia-egutegia atzeratzen ari da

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

{cal_res[0]?.anio_ini}an Espainiako emakumeak, batez beste, {formatNumber(cal_res[0]?.boda_ini, 1)} urterekin ezkontzen ziren lehen aldiz, eta {formatNumber(cal_res[0]?.hijo_ini, 1)} urterekin zuten lehen umea. {cal_res[0]?.anio_ult}an, **{formatNumber(cal_res[0]?.boda_ult, 1)}** eta **{formatNumber(cal_res[0]?.hijo_ult, 1)}** urterekin; eta gurasoen etxetik, batez beste, {formatNumber(cal_res[0]?.eman_ult, 1)} urterekin irteten ziren. {cal_res[0]?.anio_cruce}az geroztik lehen umea lehen ezkontza baino lehen dator: bikote askok ezkondu gabe dituzte seme-alabak, edo ez dira inoiz ezkontzen.

<LineChart
    data={calendario}
    x=anio_txt
    y=edad
    series=hito
    yFmt='0.0'
    yAxisTitle="urteak"
    startingAtZero={false}
    colorPalette={['#0f766e', '#db2777', '#7c3aed', '#c4b5fd']}
    title="Familia-egutegiko mugarri bakoitzeko batez besteko adina Espainian"
/>

<p class="text-xs text-gray-500">Elaborazio propioa, INEren datuetatik (lehen ezkontzako batez besteko adina eta amak lehen umea izateko adina) eta Eurostaten datuetatik (gurasoen etxetik irteteko batez besteko adin estimatua, 2000tik). Mugarri bakoitzean pertsona desberdinen batez bestekoak dira, ez pertsona beren biografia. Metodoa: <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md">docs/elaboracion-propia/familias.md</a>.</p>

<BarChart
    data={ue_paises.filter(d => d.edad_boda_mujeres !== null).sort((a, b) => b.edad_boda_mujeres - a.edad_boda_mujeres)}
    x=pais
    y=edad_boda_mujeres
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Emakumeen lehen ezkontzako batez besteko adina EBn (2015etik datua duen azken urtea)"
/>

## Zenbat ezkontza amaitzen dira dibortzioan?

Dibortzioa legezkoa da Espainian 1981etik. 2005eko uztaileko legeak aurretiko banantzerik gabe eta arrazoirik eman gabe dibortziatzea ahalbidetu zuen: 2006an tasa {formatNumber(ue_ult[0]?.es_divorcios_2006, 2)} dibortziora igo zen 1.000 biztanleko, serieko maximoa, eta ordutik behera egin du. {rup_ult[0]?.anio_completo}an **{formatNumber(rup_ult[0]?.tasa_completo, 2)} dibortzio izan ziren 1.000 biztanleko** ({formatNumber(rup_ult[0]?.divorcios_completo, 0)} dibortzio), EB-27ko batez besteko {formatNumber(ue_ult[0]?.ue_divorcios, 1)}en aldean. INEren estatistika judizialaren arabera, {rup_ult[0]?.anio}an {formatNumber(rup_ult[0]?.divorcios, 0)} dibortzio, {formatNumber(rup_ult[0]?.separaciones, 0)} banantze eta {formatNumber(rup_ult[0]?.nulidades, 0)} deuseztapen ebatzi ziren.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.tasa_divorcios_por_1000_hab !== null && d.anio >= 1975)}
        x=anio_txt
        y=tasa_divorcios_por_1000_hab
        series=territorio
        yFmt='0.0'
        yAxisTitle="1.000 biztanleko"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Dibortzioak 1.000 biztanleko"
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
        title="Dibortzioak 1.000 biztanleko EBn (2015etik datua duen azken urtea)"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostaten seriea; Espainiarentzat 1981ean hasten da. Alemaniak eta Frantziak azken urteotan utzi diote datua Eurostati bidaltzeari; barrak herrialde bakoitzaren azken urte erabilgarria erabiltzen du.</p>

```sql prob
SELECT anio_txt, 'Divorcios por cada 100 bodas del mismo año' AS indicador, divorcios_por_100_matrimonios AS valor FROM ${rup} WHERE divorcios_por_100_matrimonios IS NOT NULL AND anio >= 2006
UNION ALL
SELECT anio_txt, 'Probabilidad aproximada de divorcio (%)', divorcio_probabilidad_pct FROM ${rup} WHERE divorcio_probabilidad_pct IS NOT NULL AND anio >= 2006
ORDER BY anio_txt
```

{rup_ult[0]?.anio_completo}ko portaerarekin, pertsona bakoitza batez beste {formatNumber(rup_ult[0]?.icn_completo, 2)} aldiz ezkonduko litzateke bizitzan zehar eta {formatNumber(rup_ult[0]?.icd_completo, 2)} aldiz dibortziatuko litzateke. Zifra bat bestearekin zatituz, **100 ezkontzatik {formatNumber(rup_ult[0]?.probabilidad_completo, 0)} inguru dibortzioan amaituko lirateke**. Beste modu batera: urte hartan {formatNumber(rup_ult[0]?.por_100_completo, 0)} dibortzio izan ziren 100 ezkontzako, nahiz eta urte bateko dibortzioak urte askotako ezkontzetatik datozen. Gizonak batez beste {formatNumber(rup_ult[0]?.edad_div_h, 1)} urterekin dibortziatzen dira eta emakumeak {formatNumber(rup_ult[0]?.edad_div_m, 1)} urterekin.

<LineChart
    data={prob}
    x=anio_txt
    y=valor
    series=indicador
    yFmt='0'
    colorPalette={['#64748b', '#b91c1c']}
    title="Dibortzioak 100 ezkontzako eta dibortzioaren gutxi gorabeherako probabilitatea"
/>

<p class="text-xs text-gray-500">Elaborazio propioa, INEren datuetatik. Gutxi gorabeherako probabilitatea = dibortzio-adierazle konjunturala ÷ ezkontza-adierazle konjunturala. Urte bakarreko neurria da, ez belaunaldi erreal baten jarraipena: 2020an gora egiten du pandemiak ezkontzak hondoratu zituelako. 2006tik (2005eko legearen ondorengo lehen urte osoa). Metodoa eta mugak: <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md">docs/elaboracion-propia/familias.md</a>.</p>

## Nolakoak dira dibortzioak? Seme-alabak eta zaintza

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

{custodia_res[0]?.anio_ult}an dibortzioen % {formatNumber(custodia_res[0]?.hijos_ult, 1)}ek seme-alaba adingabeak zituzten bikoteei eragiten zien. Zaintza erabaki behar denean, **zaintza partekatua** kasuen **% {formatNumber(custodia_res[0]?.compartida_ult, 1)}ean** adostu edo ebatzi zen, {custodia_res[0]?.anio_ini}ko % {formatNumber(custodia_res[0]?.compartida_ini, 1)}en aldean; amak hartu zuen zaintza % {formatNumber(custodia_res[0]?.madre_ult, 1)}ean eta aitak % {formatNumber(custodia_res[0]?.padre_ult, 1)}ean. Dibortziatu ziren ezkontzen % {formatNumber(custodia_res[0]?.largos_ult, 1)}ek 20 urte edo gehiago zeramatzan.

<Grid cols=2>
    <BarChart
        data={perfil.filter(d => d.dimension === 'custodia')}
        x=anio_txt
        y=divorcios_pct
        series=categoria
        type=stacked
        yFmt='0"%"'
        colorPalette={['#db2777', '#7c3aed', '#1d4ed8', '#94a3b8']}
        yAxisTitle="zaintza duten dibortzioen %"
        title="Nork hartzen du seme-alaba adingabeen zaintza?"
    />
    <BarChart
        data={perfil.filter(d => d.dimension === 'duracion' && d.anio === custodia_res[0]?.anio_ult)}
        x=categoria
        y=divorcios_pct
        sort=false
        yFmt='0.0"%"'
        fillColor="#64748b"
        title="Dibortzioak ezkontzaren iraupenaren arabera, {custodia_res[0]?.anio_ult} (%)"
    />
</Grid>

<p class="text-xs text-gray-500">Zaintza: erabaki beharreko seme-alaba adingabeak dituzten sexu desberdineko pertsonen arteko dibortzioak soilik. «Otros» (besteak): aiton-amonak, beste senideak edo erakundeak. Iturria: INE, Deuseztapen, Banantze eta Dibortzioen Estatistika; notarioaren edo Justizia Administrazioko letratuaren aurreko dibortzioak barne.</p>

## Ezkontzatik kanpoko seme-alabak eta ama zaharragoak

{nac_ult[0]?.anio}an haurren **% {formatNumber(nac_ult[0]?.nacidos_madre_no_casada_pct, 1)}** ezkondu gabeko amarengandik jaio zen, {nac_ult[0]?.anio_primero}ko % {formatNumber(nac_ult[0]?.no_casada_primero, 1)}en aldean; EB-27n % {formatNumber(ue_ult[0]?.ue_fuera, 1)} dira. {formatNumber(100 / nac_ult[0]?.nacimientos_madre_40_mas_pct, 0)} jaiotzatik bat (% {formatNumber(nac_ult[0]?.nacimientos_madre_40_mas_pct, 1)}) 40 urte edo gehiagoko ama batena izan zen: {formatNumber(nac_ult[0]?.nacimientos_madre_40_mas, 0)} haur. {nac_ult[0]?.anio_min_40}an % {formatNumber(nac_ult[0]?.min_40, 1)} ziren, serieko minimoa; {nac_ult[0]?.anio_primero}an, familia ugariak ohikoagoak zirenean, % {formatNumber(nac_ult[0]?.madre_40_primero, 1)}.

<Grid cols=2>
    <LineChart
        data={ue.filter(d => d.nacidos_fuera_matrimonio_pct !== null && d.anio >= 1975)}
        x=anio_txt
        y=nacidos_fuera_matrimonio_pct
        series=territorio
        yFmt='0"%"'
        yAxisTitle="jaiotakoen %"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Ezkontzatik kanpo jaiotakoak (guztizkoaren %)"
    />
    <LineChart
        data={ue.filter(d => d.edad_primer_hijo !== null)}
        x=anio_txt
        y=edad_primer_hijo
        series=territorio
        yFmt='0.0'
        yAxisTitle="urteak"
        startingAtZero={false}
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="Amaren batez besteko adina lehen umea izatean"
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
    yAxisTitle="jaiotzen %"
    colorPalette={['#7c3aed', '#f59e0b']}
    title="40 urte edo gehiagoko eta 20 urtetik beherako amen jaiotzak, guztizkoaren %"
/>

<p class="text-xs text-gray-500">Ezkondu gabeko ama: erditzean ezkongabea, banandua, dibortziatua edo alarguna, bikotean bizi edo ez. INEren 2018ko Ugalkortasun Inkesta (nahi diren seme-alabak eta dituztenak) ez dago INEren APIan eta ez da sartzen.</p>

## Nola bizi da jendea? Etxe motak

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

{hog_res[0]?.anio}an Espainiako etxeen % {formatNumber(hog_res[0]?.solos, 1)} pertsona bakarrekoa zen (EB-27ko batez bestekoa: % {formatNumber(hog_res[0]?.solos_ue, 1)}), eta % {formatNumber(hog_res[0]?.solos_65, 1)}ean pertsona horrek 65 urte edo gehiago zituen. Guraso bakarreko etxeak (heldu bat mendeko seme-alabekin) % {formatNumber(hog_res[0]?.monoparental, 1)} ziren (% {formatNumber(hog_res[0]?.monoparental_ue, 1)} EBn). Espainian EBn baino pisu handiagoa dute **mendeko seme-alabarik gabeko hiru heldu edo gehiagoko etxeek** (% {formatNumber(hog_res[0]?.tres_adultos, 1)}, % {formatNumber(hog_res[0]?.tres_adultos_ue, 1)}en aldean): gurasoen etxean jarraitzen duten seme-alaba helduak eta belaunaldi anitzeko etxeak.

<DataTable data={hogares_ult} rows=all>
    <Column id=tipo_hogar title="Etxe mota" />
    <Column id=espana title="Espainia" fmt='0.0"%"' contentType=bar barColor="#fecaca" />
    <Column id=ue title="EB-27" fmt='0.0"%"' />
    <Column id=alemania title="Alemania" fmt='0.0"%"' />
    <Column id=francia title="Frantzia" fmt='0.0"%"' />
    <Column id=italia title="Italia" fmt='0.0"%"' />
    <Column id=portugal title="Portugal" fmt='0.0"%"' />
</DataTable>

<LineChart
    data={hogares.filter(d => d.tipo_hogar_cod === 'A1_DCH')}
    x=anio_txt
    y=hogares_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="etxeen %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Guraso bakarreko etxeak (heldu bat mendeko seme-alabekin), guztizkoaren %"
/>

<p class="text-xs text-gray-500">Eurostat, Bizi Baldintzei buruzko Inkesta (EU-SILC). Mendeko seme-alabak: 18 urtetik beherakoak eta gutxienez guraso batekin bizi diren 18-24 urteko inaktiboak. Motak gainjartzen dira (adinaren eta sexuaren arabera), beraz ez dute 100 batzen. Guraso bakarreko etxeen banaketa nor den buru, Etxeen Etengabeko Inkestan (2013-2020) eta Erroldan baino ez dago, eta horiek ez dute APIrik; ez da sartzen. Etxeko pertsonak, erkidegoka eta probintziaka, <a href="/eu/demografia/hogares">Etxeak</a> orrian daude.</p>

## Nork zaintzen ditu txikienak?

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

{cuidado_res[0]?.anio}an 3 urtetik beherako haurren **% {formatNumber(cuidado_res[0]?.es, 1)}** haur eskola batera joaten zen edo beste zaintza formal bat zuen, EB-27ko batez besteko % {formatNumber(cuidado_res[0]?.ue, 1)}en eta Espainiako {cuidado_res[0]?.anio_ini}ko % {formatNumber(cuidado_res[0]?.es_ini, 1)}en aldean. % {formatNumber(cuidado_res[0]?.es_30, 1)}ek astean 30 ordu edo gehiago ematen zituen. Gainerakoak gurasoekin, aiton-amonekin edo kontraturik gabeko beste pertsona batzuekin geratzen dira.

<Grid cols=2>
    <LineChart
        data={cuidado}
        x=anio_txt
        y=cuidado_formal_pct
        series=territorio
        yFmt='0"%"'
        yAxisTitle="3 urtetik beherakoen %"
        seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
        title="3 urtetik beherakoak hezkuntza edo zaintza formalean (%)"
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
        title="3 urtetik beherakoak hezkuntza edo zaintza formalean EBn, {cuidado_res[0]?.anio} (%)"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, EU-SILC: haur eskolak, ikastetxeak eta ordaindutako zaintzaile profesionalak. 0-2 urteko eskolatzea erkidegoka <a href="/eu/sociedad/escuela-y-profesorado">Eskola barrutik</a> orrian dago; zaintzagatiko lanaldi partziala, sexuaren arabera, <a href="/eu/sociedad/igualdad-de-genero">Emakumeak eta gizonak</a> orrian. Gizarte Segurantzaren jaiotza-baimenak ez dira sartzen: haren fitxategiek lehen eta bigarren gurasoa bereizten dituzte, ez ama eta aita.</p>

## Autonomia erkidegoka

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

Dibortzioak, ezkontza zibilak eta ezkontzatik kanpoko seme-alabak asko aldatzen dira erkidego batetik bestera. {ccaa_res[0]?.anio}an, zaintza partekatua seme-alaba adingabeak zituzten dibortzioen % {formatNumber(ccaa_res[0]?.max_comp_pct, 1)} zen {ccaa_res[0]?.max_comp}n eta % {formatNumber(ccaa_res[0]?.min_comp_pct, 1)} {ccaa_res[0]?.min_comp}n; ezkondu gabeko amen jaiotzak, % {formatNumber(ccaa_res[0]?.max_nc_pct, 1)} {ccaa_res[0]?.max_nc}n eta % {formatNumber(ccaa_res[0]?.min_nc_pct, 1)} {ccaa_res[0]?.min_nc}n. Dibortzioak ebazten diren tokian zenbatzen dira; ezkontzak eta jaiotzak, bizilekuaren arabera.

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
        attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE"
        title="Dibortzioak 1.000 biztanleko, {ccaa_res[0]?.anio}"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'tasa_divorcios_por_1000_hab', title: 'Dibortzioak 1.000 biztanleko', fmt: 'num2'},
            {id: 'divorcio_probabilidad_pct', title: 'Dibortzio-probabilitatea, gutxi gorabehera (%)', fmt: 'num0'},
            {id: 'tasa_nupcialidad_por_1000_hab', title: 'Ezkontzak 1.000 biztanleko', fmt: 'num2'}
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
        attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE"
        title="Zaintza partekatua, seme-alaba adingabeak dituzten dibortzioen %, {ccaa_res[0]?.anio}"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'custodia_compartida', title: 'Zaintza partekatua', fmt: 'pct1'},
            {id: 'no_casada', title: 'Ezkondu gabeko amen jaiotzak', fmt: 'pct1'}
        ]}
    />
</Grid>

<DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=tasa_divorcios_por_1000_hab title="Dibortzioak 1.000 biztanleko" fmt=num2 contentType=bar barColor="#cbd5e1" />
    <Column id=divorcio_probabilidad_pct title="Dibortzio-prob. (%)" fmt=num0 />
    <Column id=tasa_nupcialidad_por_1000_hab title="Ezkontzak 1.000 biztanleko" fmt=num2 />
    <Column id=edad_primer_matrimonio_mujeres title="1. ezkontzako adina (emakumeak)" fmt=num1 />
    <Column id=civiles title="Ezkontza zibilak" fmt=pct0 />
    <Column id=mismo_sexo title="Sexu bereko ezkontzak" fmt=pct1 />
    <Column id=no_casada title="Ezkongabeen jaiotzak" fmt=pct0 />
    <Column id=custodia_compartida title="Zaintza partekatua" fmt=pct0 />
</DataTable>

```sql ccaa_sel
SELECT cod AS cod_ccaa, nombre AS ccaa FROM mother.territorios WHERE nivel = 'ccaa' ORDER BY nombre
```

<Dropdown name=comunidad data={ccaa_sel} value=cod_ccaa label=ccaa title="Erkidegoa" defaultValue="01" />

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
    yAxisTitle="1.000 biztanleko"
    colorPalette={['#334155', '#db2777']}
    title="Ezkontzak eta dibortzioak 1.000 biztanleko: {ccaa_serie[0]?.comunidad}"
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
/>

## Probintziaka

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

{provincias[0]?.anio}an biztanleko dibortzio gehien izan zituen probintzia {provincias[0]?.provincia} izan zen ({formatNumber(provincias[0]?.tasa_divorcios_por_1000_hab, 2)} 1.000 biztanleko) eta gutxien izan zituena, {provincias.slice(-1)[0]?.provincia} ({formatNumber(provincias.slice(-1)[0]?.tasa_divorcios_por_1000_hab, 2)}).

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE"
    title="Ezkontzak 1.000 biztanleko probintzia bakoitzean, {provincias[0]?.anio}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'tasa_nupcialidad_por_1000_hab', title: 'Ezkontzak 1.000 biztanleko', fmt: 'num2'},
        {id: 'tasa_divorcios_por_1000_hab', title: 'Dibortzioak 1.000 biztanleko', fmt: 'num2'},
        {id: 'divorcios_por_100_matrimonios', title: 'Dibortzioak 100 ezkontzako', fmt: 'num0'}
    ]}
/>

---

## Iturriak eta oharrak

- **[INE – Indicadores Demográficos Básicos](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254735573002)**: ezkontza-tasa gordina erkidegoka ([1456](https://www.ine.es/jaxiT3/Tabla.htm?t=1456)) eta probintziaka ([1493](https://www.ine.es/jaxiT3/Tabla.htm?t=1493)), lehen ezkontzako batez besteko adina ([1430](https://www.ine.es/jaxiT3/Tabla.htm?t=1430)), ezkontza-adierazle konjunturala ([1457](https://www.ine.es/jaxiT3/Tabla.htm?t=1457)), ezkondu gabeko amen jaiotzak ([1444](https://www.ine.es/jaxiT3/Tabla.htm?t=1444)), dibortzio-tasa gordina erkidegoka ([25204](https://www.ine.es/jaxiT3/Tabla.htm?t=25204)) eta probintziaka ([25212](https://www.ine.es/jaxiT3/Tabla.htm?t=25212)), dibortzio-adierazle konjunturala ([25210](https://www.ine.es/jaxiT3/Tabla.htm?t=25210)) eta dibortzioko batez besteko adina ([25211](https://www.ine.es/jaxiT3/Tabla.htm?t=25211)).
- **[INE – Movimiento Natural de la Población](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177007)**: ezkontzak bizilekuaren arabera ([6529](https://www.ine.es/jaxiT3/Tabla.htm?t=6529)), gizonen artean ([9109](https://www.ine.es/jaxiT3/Tabla.htm?t=9109)) eta emakumeen artean ([9110](https://www.ine.es/jaxiT3/Tabla.htm?t=9110)), ospakizun motaren arabera ([37643](https://www.ine.es/jaxiT3/Tabla.htm?t=37643)), ezkontide atzerritarren batekin ([53667](https://www.ine.es/jaxiT3/Tabla.htm?t=53667)) eta jaiotzak amaren adinaren arabera ([6511](https://www.ine.es/jaxiT3/Tabla.htm?t=6511)).
- **[INE – Estadística de Nulidades, Separaciones y Divorcios](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176798)**: deuseztapenak, banantzeak eta dibortzioak ([20171](https://www.ine.es/jaxiT3/Tabla.htm?t=20171)), dibortzioak motaren arabera ([21475](https://www.ine.es/jaxiT3/Tabla.htm?t=21475)), ezkontzaren iraupena ([21477](https://www.ine.es/jaxiT3/Tabla.htm?t=21477)), seme-alabak ([21478](https://www.ine.es/jaxiT3/Tabla.htm?t=21478)) eta zaintza ([21549](https://www.ine.es/jaxiT3/Tabla.htm?t=21549)). 2005ean hasten da; azken urtea ({rup_ult[0]?.anio}) urte horretako ezkontzak baino lehen argitaratzen da.
- **[Eurostat](https://ec.europa.eu/eurostat/web/population-demography/demography-population-stock-balance/database)**: ezkontza-adierazleak ([demo_nind](https://ec.europa.eu/eurostat/databrowser/view/demo_nind/default/table)), dibortzio-adierazleak ([demo_ndivind](https://ec.europa.eu/eurostat/databrowser/view/demo_ndivind/default/table)) eta ugalkortasun-adierazleak ([demo_find](https://ec.europa.eu/eurostat/databrowser/view/demo_find/default/table)), gurasoen etxetik irteteko adina ([yth_demo_030](https://ec.europa.eu/eurostat/databrowser/view/yth_demo_030/default/table)), etxe motak ([ilc_lvph02](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvph02/default/table)) eta haurren zaintza formala ([ilc_caindformal](https://ec.europa.eu/eurostat/databrowser/view/ilc_caindformal/default/table)).
- **Elaborazio propioa**: familia-egutegia, dibortzioak 100 ezkontzako eta dibortzioaren gutxi gorabeherako probabilitatea. Metodoa: [docs/elaboracion-propia/familias.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/familias.md).
- Ez dira sartzen: nahi diren seme-alabak eta dituztenak (2018ko Ugalkortasun Inkesta), seme-alabarik gabeko emakumeak belaunaldika, adopzioak eta tutoretzapeko adingabeak (Gizarte Eskubideen Ministerioaren buletina PDFn), jaiotza-baimenak sexuaren arabera eta zaintzari emandako denbora (2009-2010eko Denbora Erabileraren Inkesta).

<LastRefreshed prefix="Datuak eguneratuta" />
