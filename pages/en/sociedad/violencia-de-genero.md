---
title: "Gender-based violence"
description: "Women killed by their partner or ex-partner since 2003, by region and province and per million women; prior complaints, orphans and children killed; complaints, protection orders granted and denied, VioGén cases, tracking devices and calls to 016; victims and accused by age and origin; and comparison with Europe."
i18n_origen: 9a05538a8adf
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql vm
SELECT
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN anio_incompleto THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt,
    anio_incompleto,
    victimas_mortales,
    con_denuncia_previa,
    denuncia_previa_pct,
    huerfanos_menores,
    menores_victimas_mortales,
    nacidas_extranjero,
    nacidas_extranjero_pct,
    victimas_acumuladas,
    victimas_por_millon_mujeres,
    mujeres_15_estimada
FROM mother.genero_vg_feminicidios_anual
ORDER BY anio
```

```sql vm_completos
SELECT * FROM ${vm} WHERE NOT anio_incompleto ORDER BY anio
```

```sql vm_resumen
SELECT
    u.anio,
    u.victimas_mortales AS ult,
    u.victimas_por_millon_mujeres AS tasa_ult,
    u.con_denuncia_previa AS denuncia_ult,
    u.denuncia_previa_pct AS denuncia_pct_ult,
    u.huerfanos_menores AS huerfanos_ult,
    u.menores_victimas_mortales AS menores_ult,
    p.anio AS anio_ini,
    p.victimas_mortales AS ini,
    p.victimas_por_millon_mujeres AS tasa_ini,
    c.anio AS anio_curso,
    c.victimas_mortales AS curso,
    (SELECT max(victimas_acumuladas) FROM ${vm}) AS acumuladas,
    (SELECT sum(huerfanos_menores) FROM ${vm}) AS huerfanos_total,
    (SELECT min(anio) FROM ${vm} WHERE huerfanos_menores IS NOT NULL) AS huerfanos_desde,
    (SELECT sum(menores_victimas_mortales) FROM ${vm}) AS menores_total,
    (SELECT min(anio) FROM ${vm} WHERE menores_victimas_mortales IS NOT NULL) AS menores_desde,
    (SELECT sum(con_denuncia_previa) FROM ${vm_completos}) AS denuncia_total,
    (SELECT sum(victimas_mortales) FROM ${vm_completos} WHERE con_denuncia_previa IS NOT NULL) AS victimas_con_dato,
    (SELECT min(anio) FROM ${vm_completos} WHERE con_denuncia_previa IS NOT NULL) AS denuncia_desde,
    (SELECT max(anio) FROM ${vm}) AS anio_max
FROM ${vm_completos} u
CROSS JOIN (SELECT * FROM ${vm} ORDER BY anio LIMIT 1) p
LEFT JOIN (SELECT * FROM ${vm} WHERE anio_incompleto) c ON true
ORDER BY u.anio DESC
LIMIT 1
```

```sql vm_menores
SELECT anio_txt, 'Huérfanos menores de edad' AS serie, huerfanos_menores AS personas FROM ${vm} WHERE huerfanos_menores IS NOT NULL
UNION ALL
SELECT anio_txt, 'Menores asesinados', menores_victimas_mortales FROM ${vm} WHERE menores_victimas_mortales IS NOT NULL
ORDER BY anio_txt, serie
```

```sql terr
SELECT
    nivel,
    cod,
    nombre,
    cod_ccaa,
    ruta,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    victimas_mortales,
    mujeres_15,
    denuncias,
    ordenes_incoadas,
    ordenes_adoptadas,
    ordenes_denegadas,
    ordenes_inadmitidas,
    denegadas_pct,
    denegadas_dif_espana_pp,
    viogen_casos_activos,
    viogen_proteccion_policial,
    dispositivos_activos,
    atenpro_activas,
    llamadas_016,
    llamadas_016_acumuladas,
    denuncias_por_10000_mujeres,
    ordenes_por_10000_mujeres,
    viogen_por_10000_mujeres
FROM mother.genero_vg_territorio
ORDER BY anio
```

```sql es
SELECT * FROM ${terr} WHERE nivel = 'pais' AND denuncias IS NOT NULL ORDER BY anio
```

```sql es_ult
SELECT
    u.*,
    p.anio AS anio_ini,
    p.denuncias AS denuncias_ini,
    o.anio AS anio_ini_ordenes,
    o.denegadas_pct AS denegadas_ini
FROM ${es} u
CROSS JOIN (SELECT * FROM ${es} ORDER BY anio LIMIT 1) p
CROSS JOIN (SELECT * FROM ${es} WHERE denegadas_pct IS NOT NULL ORDER BY anio LIMIT 1) o
ORDER BY u.anio DESC
LIMIT 1
```

```sql periodo_tasa
-- años con víctimas y población de 15 y más años en el boletín
SELECT min(anio) AS desde, max(anio) AS hasta
FROM ${terr}
WHERE nivel = 'provincia' AND victimas_mortales IS NOT NULL AND mujeres_15 IS NOT NULL
```

```sql prov_mapa
SELECT
    cod,
    nombre AS provincia,
    sum(victimas_mortales) AS victimas,
    1e6 * sum(victimas_mortales) / sum(mujeres_15) AS tasa_millon
FROM ${terr}
WHERE nivel = 'provincia' AND victimas_mortales IS NOT NULL AND mujeres_15 IS NOT NULL
GROUP BY cod, nombre
```

```sql ccaa_vm
SELECT
    t.nombre AS comunidad,
    t.cod,
    t.ruta,
    sum(t.victimas_mortales) AS victimas,
    1e6 * sum(CASE WHEN t.mujeres_15 IS NOT NULL THEN t.victimas_mortales END) / sum(CASE WHEN t.victimas_mortales IS NOT NULL THEN t.mujeres_15 END) AS tasa_millon
FROM ${terr} t
WHERE t.nivel = 'ccaa'
GROUP BY t.nombre, t.cod, t.ruta
ORDER BY tasa_millon DESC
```

```sql vm_desde
SELECT min(anio) AS desde, max(anio) AS hasta FROM ${terr} WHERE nivel = 'ccaa' AND victimas_mortales IS NOT NULL
```

```sql es_denuncias
SELECT anio_txt, denuncias, denuncias_por_10000_mujeres FROM ${es} ORDER BY anio
```

```sql es_ordenes
SELECT anio_txt, 'Adoptadas' AS resultado, ordenes_adoptadas AS ordenes FROM ${es}
UNION ALL
SELECT anio_txt, 'Denegadas', ordenes_denegadas FROM ${es}
UNION ALL
SELECT anio_txt, 'Inadmitidas', ordenes_inadmitidas FROM ${es}
ORDER BY anio_txt, resultado
```

```sql ccaa_ult
SELECT
    nombre AS comunidad,
    cod,
    ruta,
    anio,
    denuncias_por_10000_mujeres,
    ordenes_incoadas,
    ordenes_adoptadas,
    ordenes_denegadas,
    denegadas_pct,
    denegadas_dif_espana_pp,
    viogen_por_10000_mujeres
FROM ${terr}
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM ${es})
ORDER BY denegadas_pct DESC
```

```sql ccaa_denegadas_extremos
SELECT
    (SELECT comunidad FROM ${ccaa_ult} WHERE denegadas_pct IS NOT NULL AND cod NOT IN ('18', '19') ORDER BY denegadas_pct DESC LIMIT 1) AS max_nombre,
    (SELECT denegadas_pct FROM ${ccaa_ult} WHERE denegadas_pct IS NOT NULL AND cod NOT IN ('18', '19') ORDER BY denegadas_pct DESC LIMIT 1) AS max_pct,
    (SELECT comunidad FROM ${ccaa_ult} WHERE denegadas_pct IS NOT NULL AND cod NOT IN ('18', '19') ORDER BY denegadas_pct LIMIT 1) AS min_nombre,
    (SELECT denegadas_pct FROM ${ccaa_ult} WHERE denegadas_pct IS NOT NULL AND cod NOT IN ('18', '19') ORDER BY denegadas_pct LIMIT 1) AS min_pct
```

```sql ccaa_denegadas_serie
SELECT
    anio_txt,
    nombre AS territorio,
    denegadas_pct
FROM ${terr}
WHERE (nivel = 'pais' OR (nivel = 'ccaa' AND cod IN (
        SELECT cod FROM ${ccaa_ult} WHERE denegadas_pct IS NOT NULL AND cod NOT IN ('18', '19') ORDER BY denegadas_pct DESC LIMIT 2)) OR (nivel = 'ccaa' AND cod IN (
        SELECT cod FROM ${ccaa_ult} WHERE denegadas_pct IS NOT NULL AND cod NOT IN ('18', '19') ORDER BY denegadas_pct LIMIT 2)))
  AND denegadas_pct IS NOT NULL
ORDER BY anio_txt, territorio
```

```sql prov_denegadas
SELECT
    cod,
    nombre AS provincia,
    anio,
    denegadas_pct,
    denegadas_dif_espana_pp,
    ordenes_adoptadas,
    ordenes_denegadas
FROM ${terr}
WHERE nivel = 'provincia' AND anio = (SELECT max(anio) FROM ${es}) AND denegadas_pct IS NOT NULL
```

```sql prov_denegadas_media
SELECT
    t.cod,
    t.nombre AS provincia,
    100.0 * sum(t.ordenes_denegadas) / sum(t.ordenes_adoptadas + t.ordenes_denegadas) AS denegadas_pct,
    100.0 * sum(t.ordenes_denegadas) / sum(t.ordenes_adoptadas + t.ordenes_denegadas)
      - (SELECT 100.0 * sum(ordenes_denegadas) / sum(ordenes_adoptadas + ordenes_denegadas) FROM ${es}) AS dif_pp,
    sum(t.ordenes_adoptadas + t.ordenes_denegadas) AS resueltas
FROM ${terr} t
WHERE t.nivel = 'provincia' AND t.ordenes_denegadas IS NOT NULL
GROUP BY t.cod, t.nombre
ORDER BY denegadas_pct DESC
```

```sql proteccion
SELECT anio_txt, 'Casos VioGén activos' AS serie, viogen_casos_activos AS valor FROM ${es} WHERE viogen_casos_activos IS NOT NULL
UNION ALL
SELECT anio_txt, 'Con protección policial', viogen_proteccion_policial FROM ${es} WHERE viogen_proteccion_policial IS NOT NULL
UNION ALL
SELECT anio_txt, 'Usuarias de ATENPRO', atenpro_activas FROM ${es} WHERE atenpro_activas IS NOT NULL
ORDER BY anio_txt, serie
```

```sql dispositivos
SELECT anio_txt, dispositivos_activos FROM ${es} WHERE dispositivos_activos IS NOT NULL ORDER BY anio
```

```sql llamadas
SELECT anio_txt, llamadas_016 FROM ${terr} WHERE nivel = 'pais' AND llamadas_016 IS NOT NULL ORDER BY anio
```

```sql llamadas_ult
SELECT anio, llamadas_016, llamadas_016_acumuladas FROM ${terr}
WHERE nivel = 'pais' AND llamadas_016_acumuladas IS NOT NULL
ORDER BY anio DESC LIMIT 1
```

```sql ine
SELECT
    cod_ccaa,
    ccaa,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    rol,
    desglose,
    grupo,
    orden,
    personas,
    pct_del_total
FROM mother.genero_vg_ine
ORDER BY anio, orden
```

```sql ine_ult_anio
SELECT max(anio) AS anio FROM ${ine} WHERE rol = 'Víctimas'
```

```sql ine_victimas_es
SELECT anio_txt, personas FROM ${ine}
WHERE cod_ccaa = '00' AND rol = 'Víctimas' AND desglose = 'Edad' AND grupo = 'Total'
ORDER BY anio
```

```sql ine_edad
SELECT rol, grupo, orden, pct_del_total
FROM ${ine}
WHERE cod_ccaa = '00' AND desglose = 'Edad' AND grupo <> 'Total' AND anio = (SELECT anio FROM ${ine_ult_anio})
ORDER BY orden, rol
```

```sql ine_origen
SELECT rol, grupo, orden, pct_del_total
FROM ${ine}
WHERE cod_ccaa = '00' AND desglose = 'Lugar de nacimiento' AND grupo <> 'Total' AND anio = (SELECT anio FROM ${ine_ult_anio})
ORDER BY orden, rol
```

```sql ine_resumen
SELECT
    max(CASE WHEN rol = 'Víctimas' AND desglose = 'Edad' AND grupo = 'Total' THEN personas END) AS victimas,
    max(CASE WHEN rol = 'Denunciados' AND desglose = 'Edad' AND grupo = 'Total' THEN personas END) AS denunciados,
    max(CASE WHEN rol = 'Víctimas' AND grupo = 'España' THEN pct_del_total END) AS victimas_espana_pct,
    max(CASE WHEN rol = 'Denunciados' AND grupo = 'España' THEN pct_del_total END) AS denunciados_espana_pct,
    max(CASE WHEN rol = 'Víctimas' AND grupo = 'De 25 a 44 años' THEN pct_del_total END) AS victimas_25_44_pct,
    max(anio) AS anio
FROM ${ine}
WHERE cod_ccaa = '00' AND anio = (SELECT anio FROM ${ine_ult_anio})
```

```sql sentencias
SELECT anio_txt, grupo, personas FROM ${ine}
WHERE desglose = 'Sentencia' AND cod_ccaa = '00'
ORDER BY anio_txt, orden
```

```sql sentencias_ult
SELECT
    a.anio,
    max(CASE WHEN a.grupo = 'Condenados' THEN a.personas END) AS condenados,
    max(CASE WHEN a.grupo = 'Absueltos' THEN a.personas END) AS absueltos,
    100.0 * max(CASE WHEN a.grupo = 'Condenados' THEN a.personas END) / sum(a.personas) AS condenados_pct,
    (SELECT max(anio) FROM ${ine} WHERE desglose = 'Sentencia' AND grupo = 'Condenados') AS anio_ult,
    (SELECT max(personas) FROM ${ine} WHERE desglose = 'Sentencia' AND grupo = 'Condenados'
        AND anio = (SELECT max(anio) FROM ${ine} WHERE desglose = 'Sentencia' AND grupo = 'Condenados')) AS condenados_ult
FROM ${ine} a
WHERE a.desglose = 'Sentencia' AND a.cod_ccaa = '00'
  AND a.anio = (SELECT max(anio) FROM ${ine} WHERE desglose = 'Sentencia' AND grupo = 'Absueltos')
GROUP BY a.anio
```

```sql europa
SELECT
    cod_pais,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    es_ue,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    indicador,
    sexo,
    unidad,
    valor
FROM mother.genero_vg_paises
```

```sql europa_ultimo_anio
SELECT max(anio) AS anio FROM ${europa}
WHERE indicador = 'homicidio_pareja' AND sexo = 'Mujeres' AND unidad = 'por 100.000 habitantes del mismo sexo' AND cod_pais = 'ES'
```

```sql europa_mapa
-- media de los tres últimos años, porque en países pequeños el dato anual salta mucho
SELECT cod_pais, max(territorio) AS pais, max(anio) AS anio, avg(valor) * 10 AS valor
FROM ${europa}
WHERE indicador = 'homicidio_pareja' AND sexo = 'Mujeres' AND unidad = 'por 100.000 habitantes del mismo sexo'
  AND cod_pais <> 'EU27_2020' AND anio > (SELECT anio FROM ${europa_ultimo_anio}) - 3
GROUP BY cod_pais
```

```sql europa_serie
SELECT anio_txt, territorio, valor * 10 AS por_millon
FROM ${europa}
WHERE indicador = 'homicidio_pareja' AND sexo = 'Mujeres' AND unidad = 'por 100.000 habitantes del mismo sexo'
  AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio_txt, territorio
```

```sql europa_es
SELECT
    max(CASE WHEN cod_pais = 'ES' THEN valor END) * 10 AS es,
    max(anio) AS anio
FROM ${europa}
WHERE indicador = 'homicidio_pareja' AND sexo = 'Mujeres' AND unidad = 'por 100.000 habitantes del mismo sexo'
  AND anio = (SELECT anio FROM ${europa_ultimo_anio})
```

```sql encuesta
SELECT
    territorio,
    valor,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU_V' THEN 'Media de los países encuestados' ELSE 'Otros países' END AS grupo
FROM ${europa}
WHERE indicador = 'pareja_fisica_sexual'
ORDER BY valor DESC
```

```sql encuesta_es
SELECT
    max(CASE WHEN cod_pais = 'ES' AND indicador = 'pareja_fisica_sexual' THEN valor END) AS es_fis,
    max(CASE WHEN cod_pais = 'EU_V' AND indicador = 'pareja_fisica_sexual' THEN valor END) AS ue_fis,
    max(CASE WHEN cod_pais = 'ES' AND indicador = 'pareja_cualquiera' THEN valor END) AS es_todo,
    max(CASE WHEN cod_pais = 'EU_V' AND indicador = 'pareja_cualquiera' THEN valor END) AS ue_todo,
    max(anio) AS anio
FROM ${europa}
WHERE indicador IN ('pareja_fisica_sexual', 'pareja_cualquiera')
```

# Gender-based violence

Official data on violence suffered by women at the hands of their partner or ex-partner in Spain: women killed since 2003, complaints, protection orders, monitoring and protection measures, and comparison with other European countries. Figures come from the Government Delegation against Gender Violence (DGVG), the INE and Eurostat, and each chart states its source. Rates are calculated on women aged 15 and over so that regions and years can be compared.

<Alert status="info">
The 016 helpline assists victims of all forms of violence against women 24 hours a day; it is free and leaves no trace on the phone bill. In an emergency, call 112.
</Alert>

<Grid cols=4>
    <KpiCard
        title="Women killed by their partner or ex-partner"
        value={vm_resumen[0]?.ult}
        formattedValue="{formatNumber(vm_resumen[0]?.ult, 0)}"
        period="{vm_resumen[0]?.anio} · {formatNumber(vm_resumen[0]?.tasa_ult, 1)} per million women aged 15 and over"
        direction="positive-down"
        source="DGVG"
        sparklineData={vm_completos.map(d => ({...d, y: d.victimas_mortales}))}
    />
    <KpiCard
        title="Women killed since 2003"
        value={vm_resumen[0]?.acumuladas}
        formattedValue="{formatNumber(vm_resumen[0]?.acumuladas, 0)}"
        period="2003-{vm_resumen[0]?.anio_max} · {vm_resumen[0]?.anio_curso}: {formatNumber(vm_resumen[0]?.curso, 0)} so far"
        direction="positive-down"
        source="DGVG"
    />
    <KpiCard
        title="Gender-based violence complaints"
        value={es_ult[0]?.denuncias_por_10000_mujeres}
        formattedValue="{formatNumber(es_ult[0]?.denuncias_por_10000_mujeres, 0)} per 10,000"
        period="{es_ult[0]?.anio} · {formatNumber(es_ult[0]?.denuncias, 0)} complaints, per 10,000 women aged 15 and over"
        direction="neutral"
        source="DGVG (CGPJ)"
        sparklineData={es.map(d => ({...d, y: d.denuncias_por_10000_mujeres}))}
    />
    <KpiCard
        title="Protection orders denied"
        value={es_ult[0]?.denegadas_pct}
        formattedValue="{formatNumber(es_ult[0]?.denegadas_pct, 1)} %"
        period="{es_ult[0]?.anio} · of those decided · {formatNumber(es_ult[0]?.denegadas_ini, 1)} % in {es_ult[0]?.anio_ini_ordenes}"
        direction="positive-down"
        source="Our calculation (DGVG)"
        sparklineData={es.map(d => ({...d, y: d.denegadas_pct}))}
    />
</Grid>

## Women killed by their partner or ex-partner

From 2003, when the official record begins, to {vm_resumen[0]?.anio_max}, the DGVG has counted **{formatNumber(vm_resumen[0]?.acumuladas, 0)} women killed** by their partner or ex-partner. In {vm_resumen[0]?.anio} there were {formatNumber(vm_resumen[0]?.ult, 0)}, {formatNumber(vm_resumen[0]?.tasa_ult, 1)} per million women aged 15 and over; in {vm_resumen[0]?.anio_ini}, {formatNumber(vm_resumen[0]?.ini, 0)} ({formatNumber(vm_resumen[0]?.tasa_ini, 1)} per million). For {vm_resumen[0]?.anio_curso}, the provisional figure is {formatNumber(vm_resumen[0]?.curso, 0)} as of the latest update.

<BarChart
    data={vm}
    x=anio_txt
    y=victimas_mortales
    fillColor="#7f1d1d"
    yAxisTitle="women"
    title="Women killed by their partner or ex-partner"
/>

<LineChart
    data={vm_completos}
    x=anio
    y=victimas_por_millon_mujeres
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="per million women aged 15 and over"
    lineColor="#7f1d1d"
    title="Women killed by their partner or ex-partner per million women aged 15 and over"
/>

Source: DGVG, statistical sheets on fatal victims (2012 onwards) and Annual Statistical Bulletin 2013 (2003-2011). The population aged 15 and over comes from the DGVG bulletins (INE population register); for years without it, it is estimated from the register ([method](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md)). Only killings by a partner or ex-partner confirmed by the DGVG are counted; cases under investigation are added once confirmed.

### Most had not reported their aggressor

Of the {formatNumber(vm_resumen[0]?.victimas_con_dato, 0)} women killed between {vm_resumen[0]?.denuncia_desde} and {vm_resumen[0]?.anio}, {formatNumber(vm_resumen[0]?.denuncia_total, 0)} had previously reported their aggressor ({formatNumber(vm_resumen[0]?.denuncia_total / vm_resumen[0]?.victimas_con_dato / 0.01, 0)} %). In {vm_resumen[0]?.anio}, {formatNumber(vm_resumen[0]?.denuncia_ult, 0)} of {formatNumber(vm_resumen[0]?.ult, 0)} ({formatNumber(vm_resumen[0]?.denuncia_pct_ult, 0)} %).

<LineChart
    data={vm_completos}
    x=anio
    y=denuncia_previa_pct
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of women killed"
    lineColor="#7f1d1d"
    title="Women killed who had reported their aggressor (%)"
/>

Our own calculation based on the DGVG's sheets on fatal victims.

### Orphans and children killed

Since {vm_resumen[0]?.huerfanos_desde}, {formatNumber(vm_resumen[0]?.huerfanos_total, 0)} minors have been orphaned by these killings, and since {vm_resumen[0]?.menores_desde} {formatNumber(vm_resumen[0]?.menores_total, 0)} children have been killed by their mother's partner or ex-partner or by their father in cases of gender-based violence.

<BarChart
    data={vm_menores}
    x=anio_txt
    y=personas
    series=serie
    type=grouped
    seriesColors={{'Huérfanos menores de edad': '#f59e0b', 'Menores asesinados': '#7f1d1d'}}
    title="Orphaned minors and children killed in gender-based violence"
/>

Source: DGVG, statistical sheets on fatal victims and on child fatal victims.

## By region and province

Yearly figures for a province are small and vary a lot from year to year, so the map adds up all the years in {periodo_tasa[0]?.desde}-{periodo_tasa[0]?.hasta} and divides them by the sum of women aged 15 and over in those years.

<MapaEspana
    data={prov_mapa}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod"
    value="tasa_millon"
    valueFmt='0.0'
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={460}
    title="Women killed by their partner or ex-partner per million women aged 15 and over per year, {periodo_tasa[0]?.desde}-{periodo_tasa[0]?.hasta}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'tasa_millon', title: 'Per million per year', fmt: '0.0'},
        {id: 'victimas', title: 'Killed in the period', fmt: '0'}
    ]}
/>

<DataTable data={ccaa_vm} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region"/>
    <Column id=victimas title="Killed {vm_desde[0]?.desde}-{vm_desde[0]?.hasta}" fmt='0'/>
    <Column id=tasa_millon title="Per million women per year" fmt='0.0' contentType=bar barColor="#fecaca"/>
</DataTable>

Source: DGVG (sheets on fatal victims, Annual Statistical Bulletin 2013 and regional annexes of the annual bulletins). Each region's rate only uses the years for which the bulletin gives its population aged 15 and over.

## Complaints and protection orders

In {es_ult[0]?.anio} the courts received **{formatNumber(es_ult[0]?.denuncias, 0)} complaints** of gender-based violence, {formatNumber(es_ult[0]?.denuncias_por_10000_mujeres, 0)} per 10,000 women aged 15 and over ({formatNumber(es_ult[0]?.denuncias_ini, 0)} in {es_ult[0]?.anio_ini}). {formatNumber(es_ult[0]?.ordenes_incoadas, 0)} protection orders were requested: {formatNumber(es_ult[0]?.ordenes_adoptadas, 0)} were granted, {formatNumber(es_ult[0]?.ordenes_denegadas, 0)} denied and {formatNumber(es_ult[0]?.ordenes_inadmitidas, 0)} not admitted. Of those the courts decided, **{formatNumber(es_ult[0]?.denegadas_pct, 1)} %** were denied.

<LineChart
    data={es_denuncias}
    x=anio_txt
    y=denuncias_por_10000_mujeres
    yFmt='0'
    yAxisTitle="per 10,000 women aged 15 and over"
    lineColor="#7f1d1d"
    title="Gender-based violence complaints per 10,000 women aged 15 and over"
/>

<BarChart
    data={es_ordenes}
    x=anio_txt
    y=ordenes
    series=resultado
    seriesColors={{'Adoptadas': '#0f766e', 'Denegadas': '#b91c1c', 'Inadmitidas': '#94a3b8'}}
    title="Protection orders by outcome"
/>

Source: DGVG, Annual Statistical Bulletins, with data from the General Council of the Judiciary. A complaint or an order requested in one year may be decided in another.

### Our calculation: where more protection orders are denied

The share of orders denied varies widely by territory. In {es_ult[0]?.anio}, {ccaa_denegadas_extremos[0]?.max_nombre} denied {formatNumber(ccaa_denegadas_extremos[0]?.max_pct, 1)} % of the orders it decided and {ccaa_denegadas_extremos[0]?.min_nombre} {formatNumber(ccaa_denegadas_extremos[0]?.min_pct, 1)} %, against {formatNumber(es_ult[0]?.denegadas_pct, 1)} % for Spain as a whole (excluding Ceuta and Melilla, where there are few cases). The difference alone does not show whether a court grants too many or too few: it also depends on how cases arrive and what is requested.

<DataTable data={ccaa_ult} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region"/>
    <Column id=ordenes_incoadas title="Orders requested" fmt='#,##0'/>
    <Column id=ordenes_adoptadas title="Granted" fmt='#,##0'/>
    <Column id=ordenes_denegadas title="Denied" fmt='#,##0'/>
    <Column id=denegadas_pct title="% denied" fmt='0.0"%"' contentType=bar barColor="#fecaca"/>
    <Column id=denegadas_dif_espana_pp title="Difference from Spain (points)" fmt='+0.0;-0.0;0.0'/>
    <Column id=denuncias_por_10000_mujeres title="Complaints per 10,000 women" fmt='0'/>
</DataTable>

<LineChart
    data={ccaa_denegadas_serie}
    x=anio_txt
    y=denegadas_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% of orders decided"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Protection orders denied: Spain and the two regions with the highest and lowest shares (%)"
/>

<MapaEspana
    data={prov_denegadas_media}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod"
    value="denegadas_pct"
    valueFmt='0.0"%"'
    colorPalette={['#f0fdf4', '#fca5a5', '#7f1d1d']}
    height={460}
    title="Protection orders denied by province, whole period (%)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'denegadas_pct', title: '% denied', fmt: '0.0"%"'},
        {id: 'dif_pp', title: 'Difference from Spain (points)', fmt: '+0.0;-0.0'},
        {id: 'resueltas', title: 'Orders decided', fmt: '#,##0'}
    ]}
/>

Our own calculation based on the regional annexes of the DGVG's Annual Statistical Bulletins: % denied = denied / (granted + denied). The map adds up all available years so that small provinces do not jump from year to year. The General Council of the Judiciary only publishes judicial-district figures in interactive queries, so this goes down to province level ([method](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md)).

## Monitoring and protection of victims

At the end of {es_ult[0]?.anio} the Interior Ministry's VioGén system had **{formatNumber(es_ult[0]?.viogen_casos_activos, 0)} active cases**, {formatNumber(es_ult[0]?.viogen_por_10000_mujeres, 0)} per 10,000 women aged 15 and over, and {formatNumber(es_ult[0]?.viogen_proteccion_policial, 0)} with police protection because of their risk level. There were {formatNumber(es_ult[0]?.dispositivos_activos, 0)} active electronic restraining-order devices (tags) and {formatNumber(es_ult[0]?.atenpro_activas, 0)} users of the ATENPRO remote assistance service.

<LineChart
    data={proteccion}
    x=anio_txt
    y=valor
    series=serie
    yFmt='#,##0'
    seriesColors={{'Casos VioGén activos': '#7f1d1d', 'Con protección policial': '#f87171', 'Usuarias de ATENPRO': '#1d4ed8'}}
    title="Active VioGén cases, cases with police protection and ATENPRO users, end of year"
/>

<BarChart
    data={dispositivos}
    x=anio_txt
    y=dispositivos_activos
    fillColor="#7f1d1d"
    title="Active electronic restraining-order devices, end of year"
/>

The 016 helpline received {formatNumber(llamadas_ult[0]?.llamadas_016, 0)} relevant calls in {llamadas_ult[0]?.anio} and {formatNumber(llamadas_ult[0]?.llamadas_016_acumuladas, 0)} since it started in September 2007.

<BarChart
    data={llamadas}
    x=anio_txt
    y=llamadas_016
    fillColor="#1d4ed8"
    title="Relevant calls to 016 per year"
/>

Source: DGVG, Annual Statistical Bulletins (Interior Ministry, Equality Ministry). Calls in each year are the difference between the cumulative totals of two consecutive bulletins. The bulletin's table of VioGén cases by risk level comes in a format that cannot be read automatically and is not included.

## Victims and accused by age and origin

The Central Register for the Protection of Victims records women with a protection order or precautionary measures. In {ine_resumen[0]?.anio} {formatNumber(ine_resumen[0]?.victimas, 0)} victims and {formatNumber(ine_resumen[0]?.denunciados, 0)} accused were registered. {formatNumber(ine_resumen[0]?.victimas_25_44_pct, 0)} % of victims were aged 25 to 44. {formatNumber(ine_resumen[0]?.victimas_espana_pct, 0)} % of victims and {formatNumber(ine_resumen[0]?.denunciados_espana_pct, 0)} % of the accused were born in Spain.

<LineChart
    data={ine_victimas_es}
    x=anio_txt
    y=personas
    yFmt='#,##0'
    lineColor="#7f1d1d"
    title="Victims of gender-based violence with a protection order or precautionary measures"
/>

<BarChart
    data={ine_edad}
    x=grupo
    y=pct_del_total
    series=rol
    type=grouped
    sort=false
    yFmt='0"%"'
    seriesColors={{'Víctimas': '#7f1d1d', 'Denunciados': '#64748b'}}
    title="Victims and accused by age, {ine_resumen[0]?.anio} (%)"
/>

<BarChart
    data={ine_origen}
    x=grupo
    y=pct_del_total
    series=rol
    type=grouped
    sort=false
    yFmt='0"%"'
    seriesColors={{'Víctimas': '#7f1d1d', 'Denunciados': '#64748b'}}
    title="Victims and accused by place of birth, {ine_resumen[0]?.anio} (%)"
/>

In {sentencias_ult[0]?.anio_ult} {formatNumber(sentencias_ult[0]?.condenados_ult, 0)} men were convicted by final judgment in gender-based violence cases. The last year in which the INE also published acquittals was {sentencias_ult[0]?.anio}: {formatNumber(sentencias_ult[0]?.condenados, 0)} convicted and {formatNumber(sentencias_ult[0]?.absueltos, 0)} acquitted, so {formatNumber(sentencias_ult[0]?.condenados_pct, 0)} % of those tried were convicted.

<BarChart
    data={sentencias}
    x=anio_txt
    y=personas
    series=grupo
    seriesColors={{'Condenados': '#7f1d1d', 'Absueltos': '#94a3b8'}}
    title="Men convicted and acquitted by final judgment"
/>

Source: INE, Domestic Violence and Gender Violence Statistics (tables 28289, 28290, 28292, 28293 and 28196), based on the Central Register for the Protection of Victims of Domestic and Gender Violence. Crime in general is in [Crime](/en/sociedad/criminalidad).

## In Europe

Eurostat compiles police statistics on victims of homicide by a partner or ex-partner. In {europa_es[0]?.anio} Spain's rate was {formatNumber(europa_es[0]?.es, 1)} women killed per million women. Each country records these homicides in its own way, so the comparison is indicative, and police figures do not always match the DGVG's.

<MapaMundo data={europa_mapa} vista="europa" decimales={1} unidad="per million women" sentido="negativo" title="Women victims of homicide by a partner or ex-partner per million women, average of the last three years" height={520} />

<LineChart
    data={europa_serie}
    x=anio_txt
    y=por_millon
    series=territorio
    yFmt='0.0'
    yAxisTitle="per million women"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Women victims of homicide by a partner or ex-partner per million women"
/>

The {encuesta_es[0]?.anio} European survey on gender-based violence asked women aged 18 to 74. In Spain, {formatNumber(encuesta_es[0]?.es_fis, 1)} % of those who had ever had a partner said they had suffered physical violence (including threats) or sexual violence from a partner at some point (average of surveyed countries: {formatNumber(encuesta_es[0]?.ue_fis, 1)} %), and {formatNumber(encuesta_es[0]?.es_todo, 1)} % including psychological violence ({formatNumber(encuesta_es[0]?.ue_todo, 1)} %).

<BarChart
    data={encuesta}
    x=territorio
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media de los países encuestados': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Women who have ever suffered physical or sexual violence from a partner, {encuesta_es[0]?.anio} (%)"
/>

Source: Eurostat (crim_hom_vrel and gbv_ipv_type). The 2021 survey was carried out by Eurostat and each country's statistical institute; in Spain, the INE. More on women's jobs, pay and power in [Women and men](/en/sociedad/igualdad-de-genero).
