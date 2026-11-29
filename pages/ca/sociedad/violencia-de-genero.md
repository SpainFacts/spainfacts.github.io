---
title: "Violència de gènere"
description: "Dones assassinades per la seva parella o exparella des del 2003, per comunitat i província i per milió de dones; denúncies prèvies, orfes i menors; denúncies, ordres de protecció concedides i denegades, casos VioGén, dispositius i trucades al 016; víctimes i denunciats per edat i origen; i comparació amb Europa."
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

# Violència de gènere

Dades oficials sobre la violència que pateixen les dones a mans de la seva parella o exparella a Espanya: dones assassinades des del 2003, denúncies, ordres de protecció, mesures de seguiment i protecció, i comparació amb altres països europeus. Les xifres provenen de la Delegació del Govern contra la Violència de Gènere (DGVG), de l'INE i d'Eurostat, i cada gràfic n'indica la font. Les taxes es calculen sobre les dones de 15 anys o més per poder comparar territoris i anys.

<Alert status="info">
El 016 atén víctimes de totes les violències contra les dones les 24 hores, és gratuït i no deixa rastre a la factura. En cas d'emergència, 112.
</Alert>

<Grid cols=4>
    <KpiCard
        title="Dones assassinades per la parella o exparella"
        value={vm_resumen[0]?.ult}
        formattedValue="{formatNumber(vm_resumen[0]?.ult, 0)}"
        period="{vm_resumen[0]?.anio} · {formatNumber(vm_resumen[0]?.tasa_ult, 1)} per milió de dones de 15 anys o més"
        direction="positive-down"
        source="DGVG"
        sparklineData={vm_completos.map(d => ({...d, y: d.victimas_mortales}))}
    />
    <KpiCard
        title="Assassinades des del 2003"
        value={vm_resumen[0]?.acumuladas}
        formattedValue="{formatNumber(vm_resumen[0]?.acumuladas, 0)}"
        period="2003-{vm_resumen[0]?.anio_max} · {vm_resumen[0]?.anio_curso}: {formatNumber(vm_resumen[0]?.curso, 0)} fins avui"
        direction="positive-down"
        source="DGVG"
    />
    <KpiCard
        title="Denúncies per violència de gènere"
        value={es_ult[0]?.denuncias_por_10000_mujeres}
        formattedValue="{formatNumber(es_ult[0]?.denuncias_por_10000_mujeres, 0)} per 10.000"
        period="{es_ult[0]?.anio} · {formatNumber(es_ult[0]?.denuncias, 0)} denúncies, per 10.000 dones de 15 anys o més"
        direction="neutral"
        source="DGVG (CGPJ)"
        sparklineData={es.map(d => ({...d, y: d.denuncias_por_10000_mujeres}))}
    />
    <KpiCard
        title="Ordres de protecció denegades"
        value={es_ult[0]?.denegadas_pct}
        formattedValue="{formatNumber(es_ult[0]?.denegadas_pct, 1)} %"
        period="{es_ult[0]?.anio} · de les resoltes · {formatNumber(es_ult[0]?.denegadas_ini, 1)} % el {es_ult[0]?.anio_ini_ordenes}"
        direction="positive-down"
        source="Elaboració pròpia (DGVG)"
        sparklineData={es.map(d => ({...d, y: d.denegadas_pct}))}
    />
</Grid>

## Dones assassinades per la parella o exparella

Des del 2003, quan comença el registre oficial, fins al {vm_resumen[0]?.anio_max}, la DGVG ha comptabilitzat **{formatNumber(vm_resumen[0]?.acumuladas, 0)} dones assassinades** per la seva parella o exparella. El {vm_resumen[0]?.anio} en van ser {formatNumber(vm_resumen[0]?.ult, 0)}, {formatNumber(vm_resumen[0]?.tasa_ult, 1)} per cada milió de dones de 15 anys o més; el {vm_resumen[0]?.anio_ini}, {formatNumber(vm_resumen[0]?.ini, 0)} ({formatNumber(vm_resumen[0]?.tasa_ini, 1)} per milió). El {vm_resumen[0]?.anio_curso}, la dada provisional és de {formatNumber(vm_resumen[0]?.curso, 0)} fins a l'última actualització.

<BarChart
    data={vm}
    x=anio_txt
    y=victimas_mortales
    fillColor="#7f1d1d"
    yAxisTitle="dones"
    title="Dones assassinades per la parella o exparella"
/>

<LineChart
    data={vm_completos}
    x=anio
    y=victimas_por_millon_mujeres
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="per milió de dones de 15 anys o més"
    lineColor="#7f1d1d"
    title="Dones assassinades per la parella o exparella per milió de dones de 15 anys o més"
/>

Font: DGVG, fitxes estadístiques de víctimes mortals (des del 2012) i Butlletí Estadístic Anual 2013 (2003-2011). La població de 15 anys o més surt dels butlletins de la DGVG (padró de l'INE); per als anys que no la porten s'estima a partir del padró ([mètode](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md)). Només compta els assassinats per la parella o exparella que la DGVG confirma; els casos en investigació se sumen quan es confirmen.

### La majoria no havia denunciat

De les {formatNumber(vm_resumen[0]?.victimas_con_dato, 0)} dones assassinades entre el {vm_resumen[0]?.denuncia_desde} i el {vm_resumen[0]?.anio}, {formatNumber(vm_resumen[0]?.denuncia_total, 0)} havien denunciat abans el seu agressor ({formatNumber(vm_resumen[0]?.denuncia_total / vm_resumen[0]?.victimas_con_dato / 0.01, 0)} %). El {vm_resumen[0]?.anio}, {formatNumber(vm_resumen[0]?.denuncia_ult, 0)} de {formatNumber(vm_resumen[0]?.ult, 0)} ({formatNumber(vm_resumen[0]?.denuncia_pct_ult, 0)} %).

<LineChart
    data={vm_completos}
    x=anio
    y=denuncia_previa_pct
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de les assassinades"
    lineColor="#7f1d1d"
    title="Dones assassinades que havien denunciat el seu agressor (%)"
/>

Elaboració pròpia a partir de les fitxes de víctimes mortals de la DGVG.

### Orfes i menors assassinats

Des del {vm_resumen[0]?.huerfanos_desde}, {formatNumber(vm_resumen[0]?.huerfanos_total, 0)} menors d'edat s'han quedat orfes per aquests assassinats, i des del {vm_resumen[0]?.menores_desde} han estat assassinats {formatNumber(vm_resumen[0]?.menores_total, 0)} nens i nenes per la parella o exparella de la seva mare o pel seu pare en casos de violència de gènere.

<BarChart
    data={vm_menores}
    x=anio_txt
    y=personas
    series=serie
    type=grouped
    seriesColors={{'Huérfanos menores de edad': '#f59e0b', 'Menores asesinados': '#7f1d1d'}}
    title="Orfes menors d'edat i menors assassinats per violència de gènere"
/>

Font: DGVG, fitxes estadístiques de víctimes mortals i de menors víctimes mortals.

## Per comunitat i província

Les xifres anuals d'una província són petites i canvien molt d'un any a l'altre, de manera que el mapa suma tots els anys del període {periodo_tasa[0]?.desde}-{periodo_tasa[0]?.hasta} i els divideix entre la suma de les dones de 15 anys o més d'aquests anys.

<MapaEspana
    data={prov_mapa}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod"
    value="tasa_millon"
    valueFmt='0.0'
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={460}
    title="Dones assassinades per la parella o exparella per milió de dones de 15 anys o més i any, {periodo_tasa[0]?.desde}-{periodo_tasa[0]?.hasta}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'tasa_millon', title: 'Per milió i any', fmt: '0.0'},
        {id: 'victimas', title: 'Assassinades en el període', fmt: '0'}
    ]}
/>

<DataTable data={ccaa_vm} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat"/>
    <Column id=victimas title="Assassinades {vm_desde[0]?.desde}-{vm_desde[0]?.hasta}" fmt='0'/>
    <Column id=tasa_millon title="Per milió de dones i any" fmt='0.0' contentType=bar barColor="#fecaca"/>
</DataTable>

Font: DGVG (fitxes de víctimes mortals, Butlletí Estadístic Anual 2013 i annexos territorials dels butlletins anuals). La taxa de cada comunitat només fa servir els anys en què el butlletí en porta la població de 15 anys o més.

## Denúncies i ordres de protecció

El {es_ult[0]?.anio} els jutjats van rebre **{formatNumber(es_ult[0]?.denuncias, 0)} denúncies** per violència de gènere, {formatNumber(es_ult[0]?.denuncias_por_10000_mujeres, 0)} per cada 10.000 dones de 15 anys o més ({formatNumber(es_ult[0]?.denuncias_ini, 0)} el {es_ult[0]?.anio_ini}). Es van demanar {formatNumber(es_ult[0]?.ordenes_incoadas, 0)} ordres de protecció: se'n van adoptar {formatNumber(es_ult[0]?.ordenes_adoptadas, 0)}, se'n van denegar {formatNumber(es_ult[0]?.ordenes_denegadas, 0)} i se'n van inadmetre {formatNumber(es_ult[0]?.ordenes_inadmitidas, 0)}. De les que el jutjat va resoldre, se'n va denegar el **{formatNumber(es_ult[0]?.denegadas_pct, 1)} %**.

<LineChart
    data={es_denuncias}
    x=anio_txt
    y=denuncias_por_10000_mujeres
    yFmt='0'
    yAxisTitle="per 10.000 dones de 15 anys o més"
    lineColor="#7f1d1d"
    title="Denúncies per violència de gènere per 10.000 dones de 15 anys o més"
/>

<BarChart
    data={es_ordenes}
    x=anio_txt
    y=ordenes
    series=resultado
    seriesColors={{'Adoptadas': '#0f766e', 'Denegadas': '#b91c1c', 'Inadmitidas': '#94a3b8'}}
    title="Ordres de protecció segons com es van resoldre"
/>

Font: DGVG, Butlletins Estadístics Anuals, amb dades del Consell General del Poder Judicial. Una denúncia o una ordre demanada en un any es pot resoldre en un altre.

### Elaboració pròpia: on es deneguen més ordres de protecció

El percentatge d'ordres denegades canvia molt segons el territori. El {es_ult[0]?.anio}, {ccaa_denegadas_extremos[0]?.max_nombre} va denegar el {formatNumber(ccaa_denegadas_extremos[0]?.max_pct, 1)} % de les ordres que va resoldre i {ccaa_denegadas_extremos[0]?.min_nombre}, el {formatNumber(ccaa_denegadas_extremos[0]?.min_pct, 1)} %, davant del {formatNumber(es_ult[0]?.denegadas_pct, 1)} % del conjunt d'Espanya (sense comptar Ceuta i Melilla, on hi ha pocs casos). La diferència no diu per si sola si un jutjat concedeix de més o de menys: depèn també de com arriben els casos i de què es demana.

<DataTable data={ccaa_ult} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat"/>
    <Column id=ordenes_incoadas title="Ordres demanades" fmt='#,##0'/>
    <Column id=ordenes_adoptadas title="Adoptades" fmt='#,##0'/>
    <Column id=ordenes_denegadas title="Denegades" fmt='#,##0'/>
    <Column id=denegadas_pct title="% denegades" fmt='0.0"%"' contentType=bar barColor="#fecaca"/>
    <Column id=denegadas_dif_espana_pp title="Diferència amb Espanya (punts)" fmt='+0.0;-0.0;0.0'/>
    <Column id=denuncias_por_10000_mujeres title="Denúncies per 10.000 dones" fmt='0'/>
</DataTable>

<LineChart
    data={ccaa_denegadas_serie}
    x=anio_txt
    y=denegadas_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de les ordres resoltes"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Ordres de protecció denegades: Espanya i les dues comunitats amb més i amb menys (%)"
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
    title="Ordres de protecció denegades per província, tot el període (%)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'denegadas_pct', title: '% denegades', fmt: '0.0"%"'},
        {id: 'dif_pp', title: 'Diferència amb Espanya (punts)', fmt: '+0.0;-0.0'},
        {id: 'resueltas', title: 'Ordres resoltes', fmt: '#,##0'}
    ]}
/>

Elaboració pròpia a partir dels annexos territorials dels Butlletins Estadístics Anuals de la DGVG: % denegades = denegades / (adoptades + denegades). El mapa suma tots els anys disponibles perquè les províncies petites no saltin d'un any a l'altre. El Consell General del Poder Judicial publica la dada per partit judicial només en consultes interactives, i per això aquí arriba a província ([mètode](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md)).

## Seguiment i protecció de les víctimes

A final del {es_ult[0]?.anio} el sistema VioGén del Ministeri de l'Interior tenia **{formatNumber(es_ult[0]?.viogen_casos_activos, 0)} casos actius**, {formatNumber(es_ult[0]?.viogen_por_10000_mujeres, 0)} per cada 10.000 dones de 15 anys o més, i {formatNumber(es_ult[0]?.viogen_proteccion_policial, 0)} amb protecció policial pel seu nivell de risc. Hi havia {formatNumber(es_ult[0]?.dispositivos_activos, 0)} dispositius telemàtics de control d'allunyament actius (polseres) i {formatNumber(es_ult[0]?.atenpro_activas, 0)} usuàries del servei de teleassistència ATENPRO.

<LineChart
    data={proteccion}
    x=anio_txt
    y=valor
    series=serie
    yFmt='#,##0'
    seriesColors={{'Casos VioGén activos': '#7f1d1d', 'Con protección policial': '#f87171', 'Usuarias de ATENPRO': '#1d4ed8'}}
    title="Casos VioGén actius, amb protecció policial i usuàries d'ATENPRO, a final d'any"
/>

<BarChart
    data={dispositivos}
    x=anio_txt
    y=dispositivos_activos
    fillColor="#7f1d1d"
    title="Dispositius telemàtics de control d'allunyament actius a final d'any"
/>

El 016 va rebre {formatNumber(llamadas_ult[0]?.llamadas_016, 0)} trucades pertinents el {llamadas_ult[0]?.anio} i {formatNumber(llamadas_ult[0]?.llamadas_016_acumuladas, 0)} des que es va posar en marxa el setembre del 2007.

<BarChart
    data={llamadas}
    x=anio_txt
    y=llamadas_016
    fillColor="#1d4ed8"
    title="Trucades pertinents al 016 per any"
/>

Font: DGVG, Butlletins Estadístics Anuals (Ministeri de l'Interior, Ministeri d'Igualtat). Les trucades de cada any són la diferència entre l'acumulat de dos butlletins seguits. La taula de casos VioGén per nivell de risc del butlletí ve en un format que no es pot llegir de manera automàtica i no s'inclou.

## Víctimes i denunciats per edat i origen

El Registre Central per a la Protecció de les Víctimes recull les dones amb ordre de protecció o mesures cautelars. El {ine_resumen[0]?.anio} s'hi van inscriure {formatNumber(ine_resumen[0]?.victimas, 0)} víctimes i {formatNumber(ine_resumen[0]?.denunciados, 0)} denunciats. El {formatNumber(ine_resumen[0]?.victimas_25_44_pct, 0)} % de les víctimes tenia entre 25 i 44 anys. El {formatNumber(ine_resumen[0]?.victimas_espana_pct, 0)} % de les víctimes i el {formatNumber(ine_resumen[0]?.denunciados_espana_pct, 0)} % dels denunciats havien nascut a Espanya.

<LineChart
    data={ine_victimas_es}
    x=anio_txt
    y=personas
    yFmt='#,##0'
    lineColor="#7f1d1d"
    title="Víctimes de violència de gènere amb ordre de protecció o mesures cautelars"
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
    title="Víctimes i denunciats per edat, {ine_resumen[0]?.anio} (%)"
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
    title="Víctimes i denunciats per lloc de naixement, {ine_resumen[0]?.anio} (%)"
/>

El {sentencias_ult[0]?.anio_ult} hi va haver {formatNumber(sentencias_ult[0]?.condenados_ult, 0)} homes condemnats per sentència ferma en assumptes de violència de gènere. L'últim any en què l'INE va publicar també els absolts va ser el {sentencias_ult[0]?.anio}: {formatNumber(sentencias_ult[0]?.condenados, 0)} condemnats i {formatNumber(sentencias_ult[0]?.absueltos, 0)} absolts, és a dir, el {formatNumber(sentencias_ult[0]?.condenados_pct, 0)} % dels jutjats va ser condemnat.

<BarChart
    data={sentencias}
    x=anio_txt
    y=personas
    series=grupo
    seriesColors={{'Condenados': '#7f1d1d', 'Absueltos': '#94a3b8'}}
    title="Homes condemnats i absolts per sentència ferma"
/>

Font: INE, Estadística de Violència Domèstica i Violència de Gènere (taules 28289, 28290, 28292, 28293 i 28196), a partir del Registre Central per a la Protecció de les Víctimes de la Violència Domèstica i de Gènere. La delinqüència en general és a [Criminalitat](/ca/sociedad/criminalidad).

## A Europa

Eurostat reuneix les estadístiques policials de víctimes d'homicidi a mans de la seva parella o exparella. El {europa_es[0]?.anio} la taxa d'Espanya va ser de {formatNumber(europa_es[0]?.es, 1)} dones assassinades per milió de dones. Cada país registra aquests homicidis a la seva manera, de manera que la comparació és orientativa, i les xifres policials no sempre coincideixen amb les de la DGVG.

<MapaMundo data={europa_mapa} vista="europa" decimales={1} unidad="per milió de dones" sentido="negativo" title="Dones víctimes d'homicidi a mans de la parella o exparella per milió de dones, mitjana dels tres últims anys" height={520} />

<LineChart
    data={europa_serie}
    x=anio_txt
    y=por_millon
    series=territorio
    yFmt='0.0'
    yAxisTitle="per milió de dones"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Dones víctimes d'homicidi a mans de la parella o exparella per milió de dones"
/>

L'enquesta europea de violència de gènere del {encuesta_es[0]?.anio} va preguntar a dones de 18 a 74 anys. A Espanya, el {formatNumber(encuesta_es[0]?.es_fis, 1)} % de les que havien tingut parella va dir haver patit violència física (incloses amenaces) o sexual de la parella alguna vegada (mitjana dels països enquestats: {formatNumber(encuesta_es[0]?.ue_fis, 1)} %), i el {formatNumber(encuesta_es[0]?.es_todo, 1)} % si s'hi suma la violència psicològica ({formatNumber(encuesta_es[0]?.ue_todo, 1)} %).

<BarChart
    data={encuesta}
    x=territorio
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media de los países encuestados': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Dones que han patit violència física o sexual de la parella alguna vegada, {encuesta_es[0]?.anio} (%)"
/>

Font: Eurostat (crim_hom_vrel i gbv_ipv_type). L'enquesta del 2021 la van fer Eurostat i els instituts d'estadística de cada país; a Espanya, l'INE. Més dades sobre ocupació, salaris i poder de les dones a [Dones i homes](/ca/sociedad/igualdad-de-genero).
