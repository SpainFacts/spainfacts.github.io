---
title: "Violencia de xénero"
description: "Mulleres asasinadas pola súa parella ou exparella desde 2003, por comunidade e provincia e por millón de mulleres; denuncias previas, orfos e menores; denuncias, ordes de protección concedidas e denegadas, casos VioGén, dispositivos e chamadas ao 016; vítimas e denunciados por idade e orixe; e comparación con Europa."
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

# Violencia de xénero

Datos oficiais sobre a violencia que sofren as mulleres a mans da súa parella ou exparella en España: mulleres asasinadas desde 2003, denuncias, ordes de protección, medidas de seguimento e protección, e comparación con outros países europeos. As cifras proceden da Delegación do Goberno contra a Violencia de Xénero (DGVG), do INE e de Eurostat, e cada gráfico indica a súa fonte. As taxas calcúlanse sobre as mulleres de 15 e máis anos para poder comparar territorios e anos.

<Alert status="info">
O 016 atende vítimas de todas as violencias contra as mulleres as 24 horas, é gratuíto e non deixa rastro na factura. En caso de emerxencia, 112.
</Alert>

<Grid cols=4>
    <KpiCard
        title="Mulleres asasinadas pola parella ou exparella"
        value={vm_resumen[0]?.ult}
        formattedValue="{formatNumber(vm_resumen[0]?.ult, 0)}"
        period="{vm_resumen[0]?.anio} · {formatNumber(vm_resumen[0]?.tasa_ult, 1)} por millón de mulleres de 15 e máis anos"
        direction="positive-down"
        source="DGVG"
        sparklineData={vm_completos.map(d => ({...d, y: d.victimas_mortales}))}
    />
    <KpiCard
        title="Asasinadas desde 2003"
        value={vm_resumen[0]?.acumuladas}
        formattedValue="{formatNumber(vm_resumen[0]?.acumuladas, 0)}"
        period="2003-{vm_resumen[0]?.anio_max} · {vm_resumen[0]?.anio_curso}: {formatNumber(vm_resumen[0]?.curso, 0)} ata a data"
        direction="positive-down"
        source="DGVG"
    />
    <KpiCard
        title="Denuncias por violencia de xénero"
        value={es_ult[0]?.denuncias_por_10000_mujeres}
        formattedValue="{formatNumber(es_ult[0]?.denuncias_por_10000_mujeres, 0)} por 10.000"
        period="{es_ult[0]?.anio} · {formatNumber(es_ult[0]?.denuncias, 0)} denuncias, por 10.000 mulleres de 15 e máis anos"
        direction="neutral"
        source="DGVG (CGPJ)"
        sparklineData={es.map(d => ({...d, y: d.denuncias_por_10000_mujeres}))}
    />
    <KpiCard
        title="Ordes de protección denegadas"
        value={es_ult[0]?.denegadas_pct}
        formattedValue="{formatNumber(es_ult[0]?.denegadas_pct, 1)} %"
        period="{es_ult[0]?.anio} · das resoltas · {formatNumber(es_ult[0]?.denegadas_ini, 1)} % en {es_ult[0]?.anio_ini_ordenes}"
        direction="positive-down"
        source="Elaboración propia (DGVG)"
        sparklineData={es.map(d => ({...d, y: d.denegadas_pct}))}
    />
</Grid>

## Mulleres asasinadas pola parella ou exparella

Desde 2003, cando empeza o rexistro oficial, ata {vm_resumen[0]?.anio_max}, a DGVG contabilizou **{formatNumber(vm_resumen[0]?.acumuladas, 0)} mulleres asasinadas** pola súa parella ou exparella. En {vm_resumen[0]?.anio} foron {formatNumber(vm_resumen[0]?.ult, 0)}, {formatNumber(vm_resumen[0]?.tasa_ult, 1)} por cada millón de mulleres de 15 e máis anos; en {vm_resumen[0]?.anio_ini}, {formatNumber(vm_resumen[0]?.ini, 0)} ({formatNumber(vm_resumen[0]?.tasa_ini, 1)} por millón). En {vm_resumen[0]?.anio_curso}, o dato provisional é de {formatNumber(vm_resumen[0]?.curso, 0)} ata a última actualización.

<BarChart
    data={vm}
    x=anio_txt
    y=victimas_mortales
    fillColor="#7f1d1d"
    yAxisTitle="mulleres"
    title="Mulleres asasinadas pola parella ou exparella"
/>

<LineChart
    data={vm_completos}
    x=anio
    y=victimas_por_millon_mujeres
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="por millón de mulleres de 15 e máis anos"
    lineColor="#7f1d1d"
    title="Mulleres asasinadas pola parella ou exparella por millón de mulleres de 15 e máis anos"
/>

Fonte: DGVG, fichas estatísticas de vítimas mortais (desde 2012) e Boletín Estatístico Anual 2013 (2003-2011). A poboación de 15 e máis anos sae dos boletíns da DGVG (padrón do INE); para os anos que non a traen estímase a partir do padrón ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md)). Só conta os asasinatos pola parella ou exparella que a DGVG confirma; os casos en investigación súmanse cando se confirman.

### A maioría non denunciara

Das {formatNumber(vm_resumen[0]?.victimas_con_dato, 0)} mulleres asasinadas entre {vm_resumen[0]?.denuncia_desde} e {vm_resumen[0]?.anio}, {formatNumber(vm_resumen[0]?.denuncia_total, 0)} denunciaran antes o seu agresor ({formatNumber(vm_resumen[0]?.denuncia_total / vm_resumen[0]?.victimas_con_dato / 0.01, 0)} %). En {vm_resumen[0]?.anio}, {formatNumber(vm_resumen[0]?.denuncia_ult, 0)} de {formatNumber(vm_resumen[0]?.ult, 0)} ({formatNumber(vm_resumen[0]?.denuncia_pct_ult, 0)} %).

<LineChart
    data={vm_completos}
    x=anio
    y=denuncia_previa_pct
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% das asasinadas"
    lineColor="#7f1d1d"
    title="Mulleres asasinadas que denunciaran o seu agresor (%)"
/>

Elaboración propia a partir das fichas de vítimas mortais da DGVG.

### Orfos e menores asasinados

Desde {vm_resumen[0]?.huerfanos_desde}, {formatNumber(vm_resumen[0]?.huerfanos_total, 0)} menores de idade quedaron orfos por estes asasinatos, e desde {vm_resumen[0]?.menores_desde} foron asasinados {formatNumber(vm_resumen[0]?.menores_total, 0)} nenos e nenas pola parella ou exparella da súa nai ou polo seu pai en casos de violencia de xénero.

<BarChart
    data={vm_menores}
    x=anio_txt
    y=personas
    series=serie
    type=grouped
    seriesColors={{'Huérfanos menores de edad': '#f59e0b', 'Menores asesinados': '#7f1d1d'}}
    title="Orfos menores de idade e menores asasinados por violencia de xénero"
/>

Fonte: DGVG, fichas estatísticas de vítimas mortais e de menores vítimas mortais.

## Por comunidade e provincia

As cifras anuais dunha provincia son pequenas e cambian moito dun ano a outro, así que o mapa suma todos os anos do período {periodo_tasa[0]?.desde}-{periodo_tasa[0]?.hasta} e divídeos entre a suma das mulleres de 15 e máis anos deses anos.

<MapaEspana
    data={prov_mapa}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod"
    value="tasa_millon"
    valueFmt='0.0'
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={460}
    title="Mulleres asasinadas pola parella ou exparella por millón de mulleres de 15 e máis anos e ano, {periodo_tasa[0]?.desde}-{periodo_tasa[0]?.hasta}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'tasa_millon', title: 'Por millón e ano', fmt: '0.0'},
        {id: 'victimas', title: 'Asasinadas no período', fmt: '0'}
    ]}
/>

<DataTable data={ccaa_vm} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade"/>
    <Column id=victimas title="Asasinadas {vm_desde[0]?.desde}-{vm_desde[0]?.hasta}" fmt='0'/>
    <Column id=tasa_millon title="Por millón de mulleres e ano" fmt='0.0' contentType=bar barColor="#fecaca"/>
</DataTable>

Fonte: DGVG (fichas de vítimas mortais, Boletín Estatístico Anual 2013 e anexos territoriais dos boletíns anuais). A taxa de cada comunidade usa só os anos en que o boletín trae a súa poboación de 15 e máis anos.

## Denuncias e ordes de protección

En {es_ult[0]?.anio} os xulgados recibiron **{formatNumber(es_ult[0]?.denuncias, 0)} denuncias** por violencia de xénero, {formatNumber(es_ult[0]?.denuncias_por_10000_mujeres, 0)} por cada 10.000 mulleres de 15 e máis anos ({formatNumber(es_ult[0]?.denuncias_ini, 0)} en {es_ult[0]?.anio_ini}). Pedíronse {formatNumber(es_ult[0]?.ordenes_incoadas, 0)} ordes de protección: adoptáronse {formatNumber(es_ult[0]?.ordenes_adoptadas, 0)}, denegáronse {formatNumber(es_ult[0]?.ordenes_denegadas, 0)} e inadmitíronse {formatNumber(es_ult[0]?.ordenes_inadmitidas, 0)}. Das que o xulgado resolveu, denegouse o **{formatNumber(es_ult[0]?.denegadas_pct, 1)} %**.

<LineChart
    data={es_denuncias}
    x=anio_txt
    y=denuncias_por_10000_mujeres
    yFmt='0'
    yAxisTitle="por 10.000 mulleres de 15 e máis anos"
    lineColor="#7f1d1d"
    title="Denuncias por violencia de xénero por 10.000 mulleres de 15 e máis anos"
/>

<BarChart
    data={es_ordenes}
    x=anio_txt
    y=ordenes
    series=resultado
    seriesColors={{'Adoptadas': '#0f766e', 'Denegadas': '#b91c1c', 'Inadmitidas': '#94a3b8'}}
    title="Ordes de protección segundo como se resolveron"
/>

Fonte: DGVG, Boletíns Estatísticos Anuais, con datos do Consello Xeral do Poder Xudicial. Unha denuncia ou unha orde pedida nun ano pode resolverse noutro.

### Elaboración propia: onde se deniegan máis ordes de protección

A porcentaxe de ordes denegadas cambia moito segundo o territorio. En {es_ult[0]?.anio}, {ccaa_denegadas_extremos[0]?.max_nombre} denegou o {formatNumber(ccaa_denegadas_extremos[0]?.max_pct, 1)} % das ordes que resolveu e {ccaa_denegadas_extremos[0]?.min_nombre}, o {formatNumber(ccaa_denegadas_extremos[0]?.min_pct, 1)} %, fronte ao {formatNumber(es_ult[0]?.denegadas_pct, 1)} % do conxunto de España (sen contar Ceuta e Melilla, onde hai poucos casos). A diferenza non di por si soa se un xulgado concede de máis ou de menos: depende tamén de como chegan os casos e de que se pide.

<DataTable data={ccaa_ult} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade"/>
    <Column id=ordenes_incoadas title="Ordes pedidas" fmt='#,##0'/>
    <Column id=ordenes_adoptadas title="Adoptadas" fmt='#,##0'/>
    <Column id=ordenes_denegadas title="Denegadas" fmt='#,##0'/>
    <Column id=denegadas_pct title="% denegadas" fmt='0.0"%"' contentType=bar barColor="#fecaca"/>
    <Column id=denegadas_dif_espana_pp title="Diferenza con España (puntos)" fmt='+0.0;-0.0;0.0'/>
    <Column id=denuncias_por_10000_mujeres title="Denuncias por 10.000 mulleres" fmt='0'/>
</DataTable>

<LineChart
    data={ccaa_denegadas_serie}
    x=anio_txt
    y=denegadas_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% das ordes resoltas"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Ordes de protección denegadas: España e as dúas comunidades con máis e con menos (%)"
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
    title="Ordes de protección denegadas por provincia, todo o período (%)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'denegadas_pct', title: '% denegadas', fmt: '0.0"%"'},
        {id: 'dif_pp', title: 'Diferenza con España (puntos)', fmt: '+0.0;-0.0'},
        {id: 'resueltas', title: 'Ordes resoltas', fmt: '#,##0'}
    ]}
/>

Elaboración propia a partir dos anexos territoriais dos Boletíns Estatísticos Anuais da DGVG: % denegadas = denegadas / (adoptadas + denegadas). O mapa suma todos os anos dispoñibles para que as provincias pequenas non salten dun ano a outro. O Consello Xeral do Poder Xudicial publica o dato por partido xudicial só en consultas interactivas, polo que aquí chega a provincia ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md)).

## Seguimento e protección das vítimas

A finais de {es_ult[0]?.anio} o sistema VioGén do Ministerio do Interior tiña **{formatNumber(es_ult[0]?.viogen_casos_activos, 0)} casos activos**, {formatNumber(es_ult[0]?.viogen_por_10000_mujeres, 0)} por cada 10.000 mulleres de 15 e máis anos, e {formatNumber(es_ult[0]?.viogen_proteccion_policial, 0)} con protección policial polo seu nivel de risco. Había {formatNumber(es_ult[0]?.dispositivos_activos, 0)} dispositivos telemáticos de control de afastamento activos (pulseiras) e {formatNumber(es_ult[0]?.atenpro_activas, 0)} usuarias do servizo de teleasistencia ATENPRO.

<LineChart
    data={proteccion}
    x=anio_txt
    y=valor
    series=serie
    yFmt='#,##0'
    seriesColors={{'Casos VioGén activos': '#7f1d1d', 'Con protección policial': '#f87171', 'Usuarias de ATENPRO': '#1d4ed8'}}
    title="Casos VioGén activos, con protección policial e usuarias de ATENPRO, a fin de ano"
/>

<BarChart
    data={dispositivos}
    x=anio_txt
    y=dispositivos_activos
    fillColor="#7f1d1d"
    title="Dispositivos telemáticos de control de afastamento activos a fin de ano"
/>

O 016 recibiu {formatNumber(llamadas_ult[0]?.llamadas_016, 0)} chamadas pertinentes en {llamadas_ult[0]?.anio} e {formatNumber(llamadas_ult[0]?.llamadas_016_acumuladas, 0)} desde que se puxo en marcha en setembro de 2007.

<BarChart
    data={llamadas}
    x=anio_txt
    y=llamadas_016
    fillColor="#1d4ed8"
    title="Chamadas pertinentes ao 016 por ano"
/>

Fonte: DGVG, Boletíns Estatísticos Anuais (Ministerio do Interior, Ministerio de Igualdade). As chamadas de cada ano son a diferenza entre o acumulado de dous boletíns seguidos. A táboa de casos VioGén por nivel de risco do boletín vén nun formato que non se pode ler de forma automática e non se inclúe.

## Vítimas e denunciados por idade e orixe

O Rexistro Central para a Protección das Vítimas recolle as mulleres con orde de protección ou medidas cautelares. En {ine_resumen[0]?.anio} inscribíronse {formatNumber(ine_resumen[0]?.victimas, 0)} vítimas e {formatNumber(ine_resumen[0]?.denunciados, 0)} denunciados. O {formatNumber(ine_resumen[0]?.victimas_25_44_pct, 0)} % das vítimas tiña entre 25 e 44 anos. O {formatNumber(ine_resumen[0]?.victimas_espana_pct, 0)} % das vítimas e o {formatNumber(ine_resumen[0]?.denunciados_espana_pct, 0)} % dos denunciados naceran en España.

<LineChart
    data={ine_victimas_es}
    x=anio_txt
    y=personas
    yFmt='#,##0'
    lineColor="#7f1d1d"
    title="Vítimas de violencia de xénero con orde de protección ou medidas cautelares"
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
    title="Vítimas e denunciados por idade, {ine_resumen[0]?.anio} (%)"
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
    title="Vítimas e denunciados por lugar de nacemento, {ine_resumen[0]?.anio} (%)"
/>

En {sentencias_ult[0]?.anio_ult} houbo {formatNumber(sentencias_ult[0]?.condenados_ult, 0)} homes condenados por sentenza firme en asuntos de violencia de xénero. O último ano en que o INE publicou tamén os absoltos foi {sentencias_ult[0]?.anio}: {formatNumber(sentencias_ult[0]?.condenados, 0)} condenados e {formatNumber(sentencias_ult[0]?.absueltos, 0)} absoltos, é dicir, o {formatNumber(sentencias_ult[0]?.condenados_pct, 0)} % dos xulgados foi condenado.

<BarChart
    data={sentencias}
    x=anio_txt
    y=personas
    series=grupo
    seriesColors={{'Condenados': '#7f1d1d', 'Absueltos': '#94a3b8'}}
    title="Homes condenados e absoltos por sentenza firme"
/>

Fonte: INE, Estatística de Violencia Doméstica e Violencia de Xénero (táboas 28289, 28290, 28292, 28293 e 28196), a partir do Rexistro Central para a Protección das Vítimas da Violencia Doméstica e de Xénero. A delincuencia en xeral está en [Criminalidade](/gl/sociedad/criminalidad).

## En Europa

Eurostat reúne as estatísticas policiais de vítimas de homicidio a mans da súa parella ou exparella. En {europa_es[0]?.anio} a taxa de España foi de {formatNumber(europa_es[0]?.es, 1)} mulleres asasinadas por millón de mulleres. Cada país rexistra estes homicidios ao seu xeito, así que a comparación é orientativa, e as cifras policiais non sempre coinciden coas da DGVG.

<MapaMundo data={europa_mapa} vista="europa" decimales={1} unidad="por millón de mulleres" sentido="negativo" title="Mulleres vítimas de homicidio a mans da parella ou exparella por millón de mulleres, media dos tres últimos anos" height={520} />

<LineChart
    data={europa_serie}
    x=anio_txt
    y=por_millon
    series=territorio
    yFmt='0.0'
    yAxisTitle="por millón de mulleres"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Mulleres vítimas de homicidio a mans da parella ou exparella por millón de mulleres"
/>

A enquisa europea de violencia de xénero de {encuesta_es[0]?.anio} preguntou a mulleres de 18 a 74 anos. En España, o {formatNumber(encuesta_es[0]?.es_fis, 1)} % das que tiveran parella dixo ter sufrido violencia física (incluídas ameazas) ou sexual da parella algunha vez (media dos países enquisados: {formatNumber(encuesta_es[0]?.ue_fis, 1)} %), e o {formatNumber(encuesta_es[0]?.es_todo, 1)} % se se suma a violencia psicolóxica ({formatNumber(encuesta_es[0]?.ue_todo, 1)} %).

<BarChart
    data={encuesta}
    x=territorio
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media de los países encuestados': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Mulleres que sufriron violencia física ou sexual da parella algunha vez, {encuesta_es[0]?.anio} (%)"
/>

Fonte: Eurostat (crim_hom_vrel e gbv_ipv_type). A enquisa de 2021 fixérona Eurostat e os institutos de estatística de cada país; en España, o INE. Máis datos sobre emprego, salarios e poder das mulleres en [Mulleres e homes](/gl/sociedad/igualdad-de-genero).
