---
title: "Genero-indarkeria"
description: "Bikotekideak edo bikotekide ohiak hil dituen emakumeak 2003tik, erkidegoka eta probintziaka eta milioi emakumeko; aurretiko salaketak, umezurtzak eta adingabeak; salaketak, emandako eta ukatutako babes-aginduak, VioGén kasuak, gailuak eta 016ra deiak; biktimak eta salatuak adinaren eta jatorriaren arabera; eta Europarekiko alderaketa."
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

# Genero-indarkeria

Espainian emakumeek beren bikotekidearen edo bikotekide ohiaren eskutik jasaten duten indarkeriari buruzko datu ofizialak: 2003tik hildako emakumeak, salaketak, babes-aginduak, jarraipen- eta babes-neurriak, eta Europako beste herrialde batzuekiko alderaketa. Datuak Genero Indarkeriaren aurkako Gobernu Ordezkaritzarenak (DGVG), INErenak eta Eurostatenak dira, eta grafiko bakoitzak bere iturria adierazten du. Tasak 15 urte edo gehiagoko emakumeen gainean kalkulatzen dira, lurraldeak eta urteak alderatu ahal izateko.

<Alert status="info">
016 telefonoak emakumeen aurkako indarkeria mota guztietako biktimei ematen die arreta egunean 24 orduz; doakoa da eta ez du arrastorik uzten fakturan. Larrialdietan, 112.
</Alert>

<Grid cols=4>
    <KpiCard
        title="Bikotekideak edo bikotekide ohiak hildako emakumeak"
        value={vm_resumen[0]?.ult}
        formattedValue="{formatNumber(vm_resumen[0]?.ult, 0)}"
        period="{vm_resumen[0]?.anio} · {formatNumber(vm_resumen[0]?.tasa_ult, 1)} 15 urte edo gehiagoko milioi emakumeko"
        direction="positive-down"
        source="DGVG"
        sparklineData={vm_completos.map(d => ({...d, y: d.victimas_mortales}))}
    />
    <KpiCard
        title="2003tik hildakoak"
        value={vm_resumen[0]?.acumuladas}
        formattedValue="{formatNumber(vm_resumen[0]?.acumuladas, 0)}"
        period="2003-{vm_resumen[0]?.anio_max} · {vm_resumen[0]?.anio_curso}: {formatNumber(vm_resumen[0]?.curso, 0)} orain arte"
        direction="positive-down"
        source="DGVG"
    />
    <KpiCard
        title="Genero-indarkeriagatiko salaketak"
        value={es_ult[0]?.denuncias_por_10000_mujeres}
        formattedValue="{formatNumber(es_ult[0]?.denuncias_por_10000_mujeres, 0)} 10.000ko"
        period="{es_ult[0]?.anio} · {formatNumber(es_ult[0]?.denuncias, 0)} salaketa, 15 urte edo gehiagoko 10.000 emakumeko"
        direction="neutral"
        source="DGVG (CGPJ)"
        sparklineData={es.map(d => ({...d, y: d.denuncias_por_10000_mujeres}))}
    />
    <KpiCard
        title="Ukatutako babes-aginduak"
        value={es_ult[0]?.denegadas_pct}
        formattedValue="{formatNumber(es_ult[0]?.denegadas_pct, 1)} %"
        period="{es_ult[0]?.anio} · ebatzitakoetatik · {formatNumber(es_ult[0]?.denegadas_ini, 1)} % {es_ult[0]?.anio_ini_ordenes}an"
        direction="positive-down"
        source="Kalkulu propioa (DGVG)"
        sparklineData={es.map(d => ({...d, y: d.denegadas_pct}))}
    />
</Grid>

## Bikotekideak edo bikotekide ohiak hildako emakumeak

2003tik, erregistro ofiziala hasi zenetik, {vm_resumen[0]?.anio_max}ra arte, DGVGk bikotekideak edo bikotekide ohiak hildako **{formatNumber(vm_resumen[0]?.acumuladas, 0)} emakume** zenbatu ditu. {vm_resumen[0]?.anio}an {formatNumber(vm_resumen[0]?.ult, 0)} izan ziren, 15 urte edo gehiagoko milioi emakumeko {formatNumber(vm_resumen[0]?.tasa_ult, 1)}; {vm_resumen[0]?.anio_ini}an, {formatNumber(vm_resumen[0]?.ini, 0)} (milioiko {formatNumber(vm_resumen[0]?.tasa_ini, 1)}). {vm_resumen[0]?.anio_curso}an, behin-behineko datua {formatNumber(vm_resumen[0]?.curso, 0)} da azken eguneraketaren arabera.

<BarChart
    data={vm}
    x=anio_txt
    y=victimas_mortales
    fillColor="#7f1d1d"
    yAxisTitle="emakumeak"
    title="Bikotekideak edo bikotekide ohiak hildako emakumeak"
/>

<LineChart
    data={vm_completos}
    x=anio
    y=victimas_por_millon_mujeres
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="15 urte edo gehiagoko milioi emakumeko"
    lineColor="#7f1d1d"
    title="Bikotekideak edo bikotekide ohiak hildako emakumeak, 15 urte edo gehiagoko milioi emakumeko"
/>

Iturria: DGVG, hildako biktimen fitxa estatistikoak (2012tik aurrera) eta 2013ko Urteko Buletin Estatistikoa (2003-2011). 15 urte edo gehiagoko biztanleria DGVGren buletinetatik dator (INEren erroldatik); hura ez duten urteetarako erroldatik abiatuta kalkulatzen da ([metodoa](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md)). DGVGk berresten dituen bikotekideek edo bikotekide ohiek egindako hilketak baino ez dira zenbatzen; ikertzen ari diren kasuak berresten direnean gehitzen dira.

### Gehienek ez zuten salaketarik jarri

{vm_resumen[0]?.denuncia_desde} eta {vm_resumen[0]?.anio} artean hildako {formatNumber(vm_resumen[0]?.victimas_con_dato, 0)} emakumeetatik {formatNumber(vm_resumen[0]?.denuncia_total, 0)}k salatua zuten aurretik erasotzailea ({formatNumber(vm_resumen[0]?.denuncia_total / vm_resumen[0]?.victimas_con_dato / 0.01, 0)} %). {vm_resumen[0]?.anio}an, {formatNumber(vm_resumen[0]?.ult, 0)}tik {formatNumber(vm_resumen[0]?.denuncia_ult, 0)} ({formatNumber(vm_resumen[0]?.denuncia_pct_ult, 0)} %).

<LineChart
    data={vm_completos}
    x=anio
    y=denuncia_previa_pct
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="hildakoen %"
    lineColor="#7f1d1d"
    title="Erasotzailea salatua zuten emakume hildakoak (%)"
/>

Kalkulu propioa, DGVGren hildako biktimen fitxetatik abiatuta.

### Umezurtzak eta hildako adingabeak

{vm_resumen[0]?.huerfanos_desde}tik, {formatNumber(vm_resumen[0]?.huerfanos_total, 0)} adingabe geratu dira umezurtz hilketa horien ondorioz, eta {vm_resumen[0]?.menores_desde}tik {formatNumber(vm_resumen[0]?.menores_total, 0)} haur hil dituzte amaren bikotekideak edo bikotekide ohiak edo aitak, genero-indarkeriako kasuetan.

<BarChart
    data={vm_menores}
    x=anio_txt
    y=personas
    series=serie
    type=grouped
    seriesColors={{'Huérfanos menores de edad': '#f59e0b', 'Menores asesinados': '#7f1d1d'}}
    title="Adingabe umezurtzak eta genero-indarkeriaz hildako adingabeak"
/>

Iturria: DGVG, hildako biktimen eta hildako adingabeen fitxa estatistikoak.

## Erkidegoka eta probintziaka

Probintzia baten urteko zifrak txikiak dira eta asko aldatzen dira urte batetik bestera; horregatik, mapak {periodo_tasa[0]?.desde}-{periodo_tasa[0]?.hasta} aldiko urte guztiak batzen ditu eta urte horietako 15 urte edo gehiagoko emakumeen baturarekin zatitzen ditu.

<MapaEspana
    data={prov_mapa}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod"
    value="tasa_millon"
    valueFmt='0.0'
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={460}
    title="Bikotekideak edo bikotekide ohiak hildako emakumeak, 15 urte edo gehiagoko milioi emakumeko eta urteko, {periodo_tasa[0]?.desde}-{periodo_tasa[0]?.hasta}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'tasa_millon', title: 'Milioiko eta urteko', fmt: '0.0'},
        {id: 'victimas', title: 'Aldian hildakoak', fmt: '0'}
    ]}
/>

<DataTable data={ccaa_vm} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa"/>
    <Column id=victimas title="Hildakoak {vm_desde[0]?.desde}-{vm_desde[0]?.hasta}" fmt='0'/>
    <Column id=tasa_millon title="Milioi emakumeko eta urteko" fmt='0.0' contentType=bar barColor="#fecaca"/>
</DataTable>

Iturria: DGVG (hildako biktimen fitxak, 2013ko Urteko Buletin Estatistikoa eta urteko buletinen lurralde-eranskinak). Erkidego bakoitzaren tasak buletinak 15 urte edo gehiagoko biztanleria ematen duen urteak baino ez ditu erabiltzen.

## Salaketak eta babes-aginduak

{es_ult[0]?.anio}an epaitegiek genero-indarkeriagatiko **{formatNumber(es_ult[0]?.denuncias, 0)} salaketa** jaso zituzten, 15 urte edo gehiagoko 10.000 emakumeko {formatNumber(es_ult[0]?.denuncias_por_10000_mujeres, 0)} ({formatNumber(es_ult[0]?.denuncias_ini, 0)} {es_ult[0]?.anio_ini}an). {formatNumber(es_ult[0]?.ordenes_incoadas, 0)} babes-agindu eskatu ziren: {formatNumber(es_ult[0]?.ordenes_adoptadas, 0)} eman ziren, {formatNumber(es_ult[0]?.ordenes_denegadas, 0)} ukatu eta {formatNumber(es_ult[0]?.ordenes_inadmitidas, 0)} ez ziren onartu. Epaitegiak ebatzitakoetatik **{formatNumber(es_ult[0]?.denegadas_pct, 1)} %** ukatu zen.

<LineChart
    data={es_denuncias}
    x=anio_txt
    y=denuncias_por_10000_mujeres
    yFmt='0'
    yAxisTitle="15 urte edo gehiagoko 10.000 emakumeko"
    lineColor="#7f1d1d"
    title="Genero-indarkeriagatiko salaketak, 15 urte edo gehiagoko 10.000 emakumeko"
/>

<BarChart
    data={es_ordenes}
    x=anio_txt
    y=ordenes
    series=resultado
    seriesColors={{'Adoptadas': '#0f766e', 'Denegadas': '#b91c1c', 'Inadmitidas': '#94a3b8'}}
    title="Babes-aginduak, nola ebatzi ziren"
/>

Iturria: DGVG, Urteko Buletin Estatistikoak, Botere Judizialaren Kontseilu Nagusiaren datuekin. Urte batean eskatutako salaketa edo agindu bat beste urte batean ebatz daiteke.

### Kalkulu propioa: non ukatzen diren babes-agindu gehiago

Ukatutako aginduen ehunekoa asko aldatzen da lurraldearen arabera. {es_ult[0]?.anio}an, {ccaa_denegadas_extremos[0]?.max_nombre}k ebatzitako aginduen {formatNumber(ccaa_denegadas_extremos[0]?.max_pct, 1)} % ukatu zuen eta {ccaa_denegadas_extremos[0]?.min_nombre}k {formatNumber(ccaa_denegadas_extremos[0]?.min_pct, 1)} %; Espainia osoan {formatNumber(es_ult[0]?.denegadas_pct, 1)} % (Ceuta eta Melilla kanpo, kasu gutxi baitaude). Aldeak berak ez du esaten epaitegi batek gehiegi edo gutxiegi ematen duen: kasuak nola iristen diren eta zer eskatzen den ere eragiten du.

<DataTable data={ccaa_ult} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa"/>
    <Column id=ordenes_incoadas title="Eskatutako aginduak" fmt='#,##0'/>
    <Column id=ordenes_adoptadas title="Emandakoak" fmt='#,##0'/>
    <Column id=ordenes_denegadas title="Ukatuak" fmt='#,##0'/>
    <Column id=denegadas_pct title="% ukatuak" fmt='0.0"%"' contentType=bar barColor="#fecaca"/>
    <Column id=denegadas_dif_espana_pp title="Aldea Espainiarekin (puntuak)" fmt='+0.0;-0.0;0.0'/>
    <Column id=denuncias_por_10000_mujeres title="Salaketak 10.000 emakumeko" fmt='0'/>
</DataTable>

<LineChart
    data={ccaa_denegadas_serie}
    x=anio_txt
    y=denegadas_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="ebatzitako aginduen %"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Ukatutako babes-aginduak: Espainia eta gehien eta gutxien ukatzen dituzten bi erkidegoak (%)"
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
    title="Ukatutako babes-aginduak probintziaka, aldi osoa (%)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'denegadas_pct', title: '% ukatuak', fmt: '0.0"%"'},
        {id: 'dif_pp', title: 'Aldea Espainiarekin (puntuak)', fmt: '+0.0;-0.0'},
        {id: 'resueltas', title: 'Ebatzitako aginduak', fmt: '#,##0'}
    ]}
/>

Kalkulu propioa, DGVGren Urteko Buletin Estatistikoen lurralde-eranskinetatik abiatuta: % ukatuak = ukatuak / (emandakoak + ukatuak). Mapak eskuragarri dauden urte guztiak batzen ditu, probintzia txikiak urte batetik bestera jauzika ibil ez daitezen. Botere Judizialaren Kontseilu Nagusiak barruti judizialeko datua kontsulta interaktiboetan baino ez du argitaratzen; horregatik, hemen probintziaraino iristen da ([metodoa](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md)).

## Biktimen jarraipena eta babesa

{es_ult[0]?.anio}ko amaieran, Barne Ministerioaren VioGén sistemak **{formatNumber(es_ult[0]?.viogen_casos_activos, 0)} kasu aktibo** zituen, 15 urte edo gehiagoko 10.000 emakumeko {formatNumber(es_ult[0]?.viogen_por_10000_mujeres, 0)}, eta {formatNumber(es_ult[0]?.viogen_proteccion_policial, 0)} polizia-babesarekin, arrisku-mailagatik. Urruntze-aginduak kontrolatzeko {formatNumber(es_ult[0]?.dispositivos_activos, 0)} gailu telematiko aktibo zeuden (eskumuturrekoak) eta ATENPRO telelaguntza-zerbitzuaren {formatNumber(es_ult[0]?.atenpro_activas, 0)} erabiltzaile.

<LineChart
    data={proteccion}
    x=anio_txt
    y=valor
    series=serie
    yFmt='#,##0'
    seriesColors={{'Casos VioGén activos': '#7f1d1d', 'Con protección policial': '#f87171', 'Usuarias de ATENPRO': '#1d4ed8'}}
    title="VioGén kasu aktiboak, polizia-babesa dutenak eta ATENPROren erabiltzaileak, urte amaieran"
/>

<BarChart
    data={dispositivos}
    x=anio_txt
    y=dispositivos_activos
    fillColor="#7f1d1d"
    title="Urruntze-aginduak kontrolatzeko gailu telematiko aktiboak, urte amaieran"
/>

016 telefonoak {formatNumber(llamadas_ult[0]?.llamadas_016, 0)} dei egoki jaso zituen {llamadas_ult[0]?.anio}an, eta {formatNumber(llamadas_ult[0]?.llamadas_016_acumuladas, 0)} 2007ko irailean martxan jarri zenetik.

<BarChart
    data={llamadas}
    x=anio_txt
    y=llamadas_016
    fillColor="#1d4ed8"
    title="016ra egindako dei egokiak urteka"
/>

Iturria: DGVG, Urteko Buletin Estatistikoak (Barne Ministerioa, Berdintasun Ministerioa). Urte bakoitzeko deiak elkarren segidako bi buletinen metatuen arteko aldea dira. Buletineko VioGén kasuen taula arrisku-mailaren arabera ezin da modu automatikoan irakurri, eta ez da sartzen.

## Biktimak eta salatuak adinaren eta jatorriaren arabera

Biktimak Babesteko Erregistro Zentralak babes-agindua edo kautela-neurriak dituzten emakumeak jasotzen ditu. {ine_resumen[0]?.anio}an {formatNumber(ine_resumen[0]?.victimas, 0)} biktima eta {formatNumber(ine_resumen[0]?.denunciados, 0)} salatu inskribatu ziren. Biktimen {formatNumber(ine_resumen[0]?.victimas_25_44_pct, 0)} % 25 eta 44 urte bitartekoak ziren. Biktimen {formatNumber(ine_resumen[0]?.victimas_espana_pct, 0)} % eta salatuen {formatNumber(ine_resumen[0]?.denunciados_espana_pct, 0)} % Espainian jaioak ziren.

<LineChart
    data={ine_victimas_es}
    x=anio_txt
    y=personas
    yFmt='#,##0'
    lineColor="#7f1d1d"
    title="Babes-agindua edo kautela-neurriak dituzten genero-indarkeriaren biktimak"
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
    title="Biktimak eta salatuak adinaren arabera, {ine_resumen[0]?.anio} (%)"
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
    title="Biktimak eta salatuak jaioterriaren arabera, {ine_resumen[0]?.anio} (%)"
/>

{sentencias_ult[0]?.anio_ult}an {formatNumber(sentencias_ult[0]?.condenados_ult, 0)} gizon kondenatu zituzten epai irmoz genero-indarkeriako auzietan. INEk absolbituak ere argitaratu zituen azken urtea {sentencias_ult[0]?.anio} izan zen: {formatNumber(sentencias_ult[0]?.condenados, 0)} kondenatu eta {formatNumber(sentencias_ult[0]?.absueltos, 0)} absolbitu; hau da, epaitutakoen {formatNumber(sentencias_ult[0]?.condenados_pct, 0)} % kondenatu zuten.

<BarChart
    data={sentencias}
    x=anio_txt
    y=personas
    series=grupo
    seriesColors={{'Condenados': '#7f1d1d', 'Absueltos': '#94a3b8'}}
    title="Epai irmoz kondenatutako eta absolbitutako gizonak"
/>

Iturria: INE, Etxeko Indarkeriaren eta Genero Indarkeriaren Estatistika (28289, 28290, 28292, 28293 eta 28196 taulak), Etxeko Indarkeriaren eta Genero Indarkeriaren Biktimak Babesteko Erregistro Zentraletik abiatuta. Delinkuentzia orokorra [Kriminalitatea](/eu/sociedad/criminalidad) orrian dago.

## Europan

Eurostatek bikotekideak edo bikotekide ohiak eragindako homizidioen biktimei buruzko polizia-estatistikak biltzen ditu. {europa_es[0]?.anio}an Espainiaren tasa milioi emakumeko {formatNumber(europa_es[0]?.es, 1)} emakume hildakoa izan zen. Herrialde bakoitzak bere erara erregistratzen ditu homizidio horiek; beraz, alderaketa orientagarria da, eta polizia-zifrak ez datoz beti bat DGVGrenekin.

<MapaMundo data={europa_mapa} vista="europa" decimales={1} unidad="milioi emakumeko" sentido="negativo" title="Bikotekideak edo bikotekide ohiak eragindako homizidioen emakume biktimak milioi emakumeko, azken hiru urteetako batez bestekoa" height={520} />

<LineChart
    data={europa_serie}
    x=anio_txt
    y=por_millon
    series=territorio
    yFmt='0.0'
    yAxisTitle="milioi emakumeko"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Bikotekideak edo bikotekide ohiak eragindako homizidioen emakume biktimak milioi emakumeko"
/>

{encuesta_es[0]?.anio}ko genero-indarkeriari buruzko Europako inkestak 18 eta 74 urte bitarteko emakumeei galdetu zien. Espainian, bikotekidea izan zutenen {formatNumber(encuesta_es[0]?.es_fis, 1)} %-k esan zuen bikotekidearen indarkeria fisikoa (mehatxuak barne) edo sexuala jasan zuela noizbait (inkestatutako herrialdeen batez bestekoa: {formatNumber(encuesta_es[0]?.ue_fis, 1)} %), eta {formatNumber(encuesta_es[0]?.es_todo, 1)} % indarkeria psikologikoa gehituta ({formatNumber(encuesta_es[0]?.ue_todo, 1)} %).

<BarChart
    data={encuesta}
    x=territorio
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media de los países encuestados': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Bikotekidearen indarkeria fisikoa edo sexuala noizbait jasan duten emakumeak, {encuesta_es[0]?.anio} (%)"
/>

Iturria: Eurostat (crim_hom_vrel eta gbv_ipv_type). 2021eko inkesta Eurostatek eta herrialde bakoitzeko estatistika-institutuek egin zuten; Espainian, INEk. Emakumeen enpleguari, soldatei eta botereari buruzko datu gehiago [Emakumeak eta gizonak](/eu/sociedad/igualdad-de-genero) orrian.
