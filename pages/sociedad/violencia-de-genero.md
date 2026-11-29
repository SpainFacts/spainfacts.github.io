---
title: "Violencia de género"
description: "Mujeres asesinadas por su pareja o expareja desde 2003, por comunidad y provincia y por millón de mujeres; denuncias previas, huérfanos y menores; denuncias, órdenes de protección concedidas y denegadas, casos VioGén, dispositivos y llamadas al 016; víctimas y denunciados por edad y origen; y comparación con Europa."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import MapaMundo from '../../../../../../src/lib/components/MapaMundo.svelte';
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# Violencia de género

Datos oficiales sobre la violencia que sufren las mujeres a manos de su pareja o expareja en España: mujeres asesinadas desde 2003, denuncias, órdenes de protección, medidas de seguimiento y protección, y comparación con otros países europeos. Las cifras proceden de la Delegación del Gobierno contra la Violencia de Género (DGVG), del INE y de Eurostat, y cada gráfico indica su fuente. Las tasas se calculan sobre las mujeres de 15 y más años para poder comparar territorios y años.

<Alert status="info">
El 016 atiende a víctimas de todas las violencias contra las mujeres las 24 horas, es gratuito y no deja rastro en la factura. En caso de emergencia, 112.
</Alert>

<Grid cols=4>
    <KpiCard
        title="Mujeres asesinadas por su pareja o expareja"
        value={vm_resumen[0]?.ult}
        formattedValue="{formatNumber(vm_resumen[0]?.ult, 0)}"
        period="{vm_resumen[0]?.anio} · {formatNumber(vm_resumen[0]?.tasa_ult, 1)} por millón de mujeres de 15 y más años"
        direction="positive-down"
        source="DGVG"
        sparklineData={vm_completos.map(d => ({...d, y: d.victimas_mortales}))}
    />
    <KpiCard
        title="Asesinadas desde 2003"
        value={vm_resumen[0]?.acumuladas}
        formattedValue="{formatNumber(vm_resumen[0]?.acumuladas, 0)}"
        period="2003-{vm_resumen[0]?.anio_max} · {vm_resumen[0]?.anio_curso}: {formatNumber(vm_resumen[0]?.curso, 0)} hasta la fecha"
        direction="positive-down"
        source="DGVG"
    />
    <KpiCard
        title="Denuncias por violencia de género"
        value={es_ult[0]?.denuncias_por_10000_mujeres}
        formattedValue="{formatNumber(es_ult[0]?.denuncias_por_10000_mujeres, 0)} por 10.000"
        period="{es_ult[0]?.anio} · {formatNumber(es_ult[0]?.denuncias, 0)} denuncias, por 10.000 mujeres de 15 y más años"
        direction="neutral"
        source="DGVG (CGPJ)"
        sparklineData={es.map(d => ({...d, y: d.denuncias_por_10000_mujeres}))}
    />
    <KpiCard
        title="Órdenes de protección denegadas"
        value={es_ult[0]?.denegadas_pct}
        formattedValue="{formatNumber(es_ult[0]?.denegadas_pct, 1)} %"
        period="{es_ult[0]?.anio} · de las resueltas · {formatNumber(es_ult[0]?.denegadas_ini, 1)} % en {es_ult[0]?.anio_ini_ordenes}"
        direction="positive-down"
        source="Elaboración propia (DGVG)"
        sparklineData={es.map(d => ({...d, y: d.denegadas_pct}))}
    />
</Grid>

## Mujeres asesinadas por su pareja o expareja

Desde 2003, cuando empieza el registro oficial, hasta {vm_resumen[0]?.anio_max}, la DGVG ha contabilizado **{formatNumber(vm_resumen[0]?.acumuladas, 0)} mujeres asesinadas** por su pareja o expareja. En {vm_resumen[0]?.anio} fueron {formatNumber(vm_resumen[0]?.ult, 0)}, {formatNumber(vm_resumen[0]?.tasa_ult, 1)} por cada millón de mujeres de 15 y más años; en {vm_resumen[0]?.anio_ini}, {formatNumber(vm_resumen[0]?.ini, 0)} ({formatNumber(vm_resumen[0]?.tasa_ini, 1)} por millón). En {vm_resumen[0]?.anio_curso}, el dato provisional es de {formatNumber(vm_resumen[0]?.curso, 0)} hasta la última actualización.

<BarChart
    data={vm}
    x=anio_txt
    y=victimas_mortales
    fillColor="#7f1d1d"
    yAxisTitle="mujeres"
    title="Mujeres asesinadas por su pareja o expareja"
/>

<LineChart
    data={vm_completos}
    x=anio
    y=victimas_por_millon_mujeres
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="por millón de mujeres de 15 y más años"
    lineColor="#7f1d1d"
    title="Mujeres asesinadas por su pareja o expareja por millón de mujeres de 15 y más años"
/>

Fuente: DGVG, fichas estadísticas de víctimas mortales (2012 en adelante) y Boletín Estadístico Anual 2013 (2003-2011). La población de 15 y más años sale de los boletines de la DGVG (padrón del INE); para los años que no la traen se estima a partir del padrón ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md)). Solo cuenta los asesinatos por la pareja o expareja que la DGVG confirma; los casos en investigación se suman cuando se confirman.

### La mayoría no había denunciado

De las {formatNumber(vm_resumen[0]?.victimas_con_dato, 0)} mujeres asesinadas entre {vm_resumen[0]?.denuncia_desde} y {vm_resumen[0]?.anio}, {formatNumber(vm_resumen[0]?.denuncia_total, 0)} habían denunciado antes a su agresor ({formatNumber(vm_resumen[0]?.denuncia_total / vm_resumen[0]?.victimas_con_dato / 0.01, 0)} %). En {vm_resumen[0]?.anio}, {formatNumber(vm_resumen[0]?.denuncia_ult, 0)} de {formatNumber(vm_resumen[0]?.ult, 0)} ({formatNumber(vm_resumen[0]?.denuncia_pct_ult, 0)} %).

<LineChart
    data={vm_completos}
    x=anio
    y=denuncia_previa_pct
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de las asesinadas"
    lineColor="#7f1d1d"
    title="Mujeres asesinadas que habían denunciado a su agresor (%)"
/>

Elaboración propia a partir de las fichas de víctimas mortales de la DGVG.

### Huérfanos y menores asesinados

Desde {vm_resumen[0]?.huerfanos_desde}, {formatNumber(vm_resumen[0]?.huerfanos_total, 0)} menores de edad se han quedado huérfanos por estos asesinatos, y desde {vm_resumen[0]?.menores_desde} han sido asesinados {formatNumber(vm_resumen[0]?.menores_total, 0)} niños y niñas por la pareja o expareja de su madre o por su padre en casos de violencia de género.

<BarChart
    data={vm_menores}
    x=anio_txt
    y=personas
    series=serie
    type=grouped
    seriesColors={{'Huérfanos menores de edad': '#f59e0b', 'Menores asesinados': '#7f1d1d'}}
    title="Huérfanos menores de edad y menores asesinados por violencia de género"
/>

Fuente: DGVG, fichas estadísticas de víctimas mortales y de menores víctimas mortales.

## Por comunidad y provincia

Las cifras anuales de una provincia son pequeñas y cambian mucho de un año a otro, así que el mapa suma todos los años del periodo {periodo_tasa[0]?.desde}-{periodo_tasa[0]?.hasta} y los divide entre la suma de las mujeres de 15 y más años de esos años.

<MapaEspana
    data={prov_mapa}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod"
    value="tasa_millon"
    valueFmt='0.0'
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={460}
    title="Mujeres asesinadas por su pareja o expareja por millón de mujeres de 15 y más años y año, {periodo_tasa[0]?.desde}-{periodo_tasa[0]?.hasta}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'tasa_millon', title: 'Por millón y año', fmt: '0.0'},
        {id: 'victimas', title: 'Asesinadas en el periodo', fmt: '0'}
    ]}
/>

<DataTable data={ccaa_vm} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidad"/>
    <Column id=victimas title="Asesinadas {vm_desde[0]?.desde}-{vm_desde[0]?.hasta}" fmt='0'/>
    <Column id=tasa_millon title="Por millón de mujeres y año" fmt='0.0' contentType=bar barColor="#fecaca"/>
</DataTable>

Fuente: DGVG (fichas de víctimas mortales, Boletín Estadístico Anual 2013 y anexos territoriales de los boletines anuales). La tasa de cada comunidad usa solo los años en que el boletín trae su población de 15 y más años.

## Denuncias y órdenes de protección

En {es_ult[0]?.anio} los juzgados recibieron **{formatNumber(es_ult[0]?.denuncias, 0)} denuncias** por violencia de género, {formatNumber(es_ult[0]?.denuncias_por_10000_mujeres, 0)} por cada 10.000 mujeres de 15 y más años ({formatNumber(es_ult[0]?.denuncias_ini, 0)} en {es_ult[0]?.anio_ini}). Se pidieron {formatNumber(es_ult[0]?.ordenes_incoadas, 0)} órdenes de protección: se adoptaron {formatNumber(es_ult[0]?.ordenes_adoptadas, 0)}, se denegaron {formatNumber(es_ult[0]?.ordenes_denegadas, 0)} y se inadmitieron {formatNumber(es_ult[0]?.ordenes_inadmitidas, 0)}. De las que el juzgado resolvió, se denegó el **{formatNumber(es_ult[0]?.denegadas_pct, 1)} %**.

<LineChart
    data={es_denuncias}
    x=anio_txt
    y=denuncias_por_10000_mujeres
    yFmt='0'
    yAxisTitle="por 10.000 mujeres de 15 y más años"
    lineColor="#7f1d1d"
    title="Denuncias por violencia de género por 10.000 mujeres de 15 y más años"
/>

<BarChart
    data={es_ordenes}
    x=anio_txt
    y=ordenes
    series=resultado
    seriesColors={{'Adoptadas': '#0f766e', 'Denegadas': '#b91c1c', 'Inadmitidas': '#94a3b8'}}
    title="Órdenes de protección según cómo se resolvieron"
/>

Fuente: DGVG, Boletines Estadísticos Anuales, con datos del Consejo General del Poder Judicial. Una denuncia o una orden pedida en un año puede resolverse en otro.

### Elaboración propia: dónde se deniegan más órdenes de protección

El porcentaje de órdenes denegadas cambia mucho según el territorio. En {es_ult[0]?.anio}, {ccaa_denegadas_extremos[0]?.max_nombre} denegó el {formatNumber(ccaa_denegadas_extremos[0]?.max_pct, 1)} % de las órdenes que resolvió y {ccaa_denegadas_extremos[0]?.min_nombre}, el {formatNumber(ccaa_denegadas_extremos[0]?.min_pct, 1)} %, frente al {formatNumber(es_ult[0]?.denegadas_pct, 1)} % del conjunto de España (sin contar Ceuta y Melilla, donde hay pocos casos). La diferencia no dice por sí sola si un juzgado concede de más o de menos: depende también de cómo llegan los casos y de qué se pide.

<DataTable data={ccaa_ult} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidad"/>
    <Column id=ordenes_incoadas title="Órdenes pedidas" fmt='#,##0'/>
    <Column id=ordenes_adoptadas title="Adoptadas" fmt='#,##0'/>
    <Column id=ordenes_denegadas title="Denegadas" fmt='#,##0'/>
    <Column id=denegadas_pct title="% denegadas" fmt='0.0"%"' contentType=bar barColor="#fecaca"/>
    <Column id=denegadas_dif_espana_pp title="Diferencia con España (puntos)" fmt='+0.0;-0.0;0.0'/>
    <Column id=denuncias_por_10000_mujeres title="Denuncias por 10.000 mujeres" fmt='0'/>
</DataTable>

<LineChart
    data={ccaa_denegadas_serie}
    x=anio_txt
    y=denegadas_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de las órdenes resueltas"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Órdenes de protección denegadas: España y las dos comunidades con más y con menos (%)"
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
    title="Órdenes de protección denegadas por provincia, todo el periodo (%)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'denegadas_pct', title: '% denegadas', fmt: '0.0"%"'},
        {id: 'dif_pp', title: 'Diferencia con España (puntos)', fmt: '+0.0;-0.0'},
        {id: 'resueltas', title: 'Órdenes resueltas', fmt: '#,##0'}
    ]}
/>

Elaboración propia a partir de los anexos territoriales de los Boletines Estadísticos Anuales de la DGVG: % denegadas = denegadas / (adoptadas + denegadas). El mapa suma todos los años disponibles para que las provincias pequeñas no salten de un año a otro. El Consejo General del Poder Judicial publica el dato por partido judicial solo en consultas interactivas, por lo que aquí llega a provincia ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md)).

## Seguimiento y protección de las víctimas

A final de {es_ult[0]?.anio} el sistema VioGén del Ministerio del Interior tenía **{formatNumber(es_ult[0]?.viogen_casos_activos, 0)} casos activos**, {formatNumber(es_ult[0]?.viogen_por_10000_mujeres, 0)} por cada 10.000 mujeres de 15 y más años, y {formatNumber(es_ult[0]?.viogen_proteccion_policial, 0)} con protección policial por su nivel de riesgo. Había {formatNumber(es_ult[0]?.dispositivos_activos, 0)} dispositivos telemáticos de control de alejamiento activos (pulseras) y {formatNumber(es_ult[0]?.atenpro_activas, 0)} usuarias del servicio de teleasistencia ATENPRO.

<LineChart
    data={proteccion}
    x=anio_txt
    y=valor
    series=serie
    yFmt='#,##0'
    seriesColors={{'Casos VioGén activos': '#7f1d1d', 'Con protección policial': '#f87171', 'Usuarias de ATENPRO': '#1d4ed8'}}
    title="Casos VioGén activos, con protección policial y usuarias de ATENPRO, a fin de año"
/>

<BarChart
    data={dispositivos}
    x=anio_txt
    y=dispositivos_activos
    fillColor="#7f1d1d"
    title="Dispositivos telemáticos de control de alejamiento activos a fin de año"
/>

El 016 recibió {formatNumber(llamadas_ult[0]?.llamadas_016, 0)} llamadas pertinentes en {llamadas_ult[0]?.anio} y {formatNumber(llamadas_ult[0]?.llamadas_016_acumuladas, 0)} desde que se puso en marcha en septiembre de 2007.

<BarChart
    data={llamadas}
    x=anio_txt
    y=llamadas_016
    fillColor="#1d4ed8"
    title="Llamadas pertinentes al 016 por año"
/>

Fuente: DGVG, Boletines Estadísticos Anuales (Ministerio del Interior, Ministerio de Igualdad). Las llamadas de cada año son la diferencia entre el acumulado de dos boletines seguidos. La tabla de casos VioGén por nivel de riesgo del boletín viene en un formato que no se puede leer de forma automática y no se incluye.

## Víctimas y denunciados por edad y origen

El Registro Central para la Protección de las Víctimas recoge a las mujeres con orden de protección o medidas cautelares. En {ine_resumen[0]?.anio} se inscribieron {formatNumber(ine_resumen[0]?.victimas, 0)} víctimas y {formatNumber(ine_resumen[0]?.denunciados, 0)} denunciados. El {formatNumber(ine_resumen[0]?.victimas_25_44_pct, 0)} % de las víctimas tenía entre 25 y 44 años. El {formatNumber(ine_resumen[0]?.victimas_espana_pct, 0)} % de las víctimas y el {formatNumber(ine_resumen[0]?.denunciados_espana_pct, 0)} % de los denunciados habían nacido en España.

<LineChart
    data={ine_victimas_es}
    x=anio_txt
    y=personas
    yFmt='#,##0'
    lineColor="#7f1d1d"
    title="Víctimas de violencia de género con orden de protección o medidas cautelares"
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
    title="Víctimas y denunciados por edad, {ine_resumen[0]?.anio} (%)"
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
    title="Víctimas y denunciados por lugar de nacimiento, {ine_resumen[0]?.anio} (%)"
/>

En {sentencias_ult[0]?.anio_ult} hubo {formatNumber(sentencias_ult[0]?.condenados_ult, 0)} hombres condenados por sentencia firme en asuntos de violencia de género. El último año en que el INE publicó también los absueltos fue {sentencias_ult[0]?.anio}: {formatNumber(sentencias_ult[0]?.condenados, 0)} condenados y {formatNumber(sentencias_ult[0]?.absueltos, 0)} absueltos, es decir, el {formatNumber(sentencias_ult[0]?.condenados_pct, 0)} % de los juzgados fue condenado.

<BarChart
    data={sentencias}
    x=anio_txt
    y=personas
    series=grupo
    seriesColors={{'Condenados': '#7f1d1d', 'Absueltos': '#94a3b8'}}
    title="Hombres condenados y absueltos por sentencia firme"
/>

Fuente: INE, Estadística de Violencia Doméstica y Violencia de Género (tablas 28289, 28290, 28292, 28293 y 28196), a partir del Registro Central para la Protección de las Víctimas de la Violencia Doméstica y de Género. La delincuencia en general está en [Criminalidad](/sociedad/criminalidad).

## En Europa

Eurostat reúne las estadísticas policiales de víctimas de homicidio a manos de su pareja o expareja. En {europa_es[0]?.anio} la tasa de España fue de {formatNumber(europa_es[0]?.es, 1)} mujeres asesinadas por millón de mujeres. Cada país registra estos homicidios a su manera, así que la comparación es orientativa, y las cifras policiales no coinciden siempre con las de la DGVG.

<MapaMundo data={europa_mapa} vista="europa" decimales={1} unidad="por millón de mujeres" sentido="negativo" title="Mujeres víctimas de homicidio a manos de su pareja o expareja por millón de mujeres, media de los tres últimos años" height={520} />

<LineChart
    data={europa_serie}
    x=anio_txt
    y=por_millon
    series=territorio
    yFmt='0.0'
    yAxisTitle="por millón de mujeres"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Mujeres víctimas de homicidio a manos de su pareja o expareja por millón de mujeres"
/>

La encuesta europea de violencia de género de {encuesta_es[0]?.anio} preguntó a mujeres de 18 a 74 años. En España, el {formatNumber(encuesta_es[0]?.es_fis, 1)} % de las que habían tenido pareja dijo haber sufrido violencia física (incluidas amenazas) o sexual de su pareja alguna vez (media de los países encuestados: {formatNumber(encuesta_es[0]?.ue_fis, 1)} %), y el {formatNumber(encuesta_es[0]?.es_todo, 1)} % si se suma la violencia psicológica ({formatNumber(encuesta_es[0]?.ue_todo, 1)} %).

<BarChart
    data={encuesta}
    x=territorio
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media de los países encuestados': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Mujeres que han sufrido violencia física o sexual de su pareja alguna vez, {encuesta_es[0]?.anio} (%)"
/>

Fuente: Eurostat (crim_hom_vrel y gbv_ipv_type). La encuesta de 2021 la hicieron Eurostat y los institutos de estadística de cada país; en España, el INE. Más datos sobre empleo, salarios y poder de las mujeres en [Mujeres y hombres](/sociedad/igualdad-de-genero).
