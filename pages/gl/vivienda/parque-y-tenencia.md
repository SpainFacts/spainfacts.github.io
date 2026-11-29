---
title: Parque de vivendas e tenza
description: "Cantas vivendas hai en España por 1.000 habitantes e por fogar, cantas están baleiras segundo o consumo eléctrico do Censo 2021, de que ano son, quen vive en propiedade ou de aluguer, como se compara con Europa e cantos fogares se forman fronte ás vivendas que se rematan."
i18n_origen: 7447fda05716
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../../../src/lib/utils.js';
</script>

```sql parque
SELECT anio, viviendas, principales, no_principales, no_principales_pct, viviendas_por_1000_hab,
       no_principales_por_1000_hab, viviendas_por_hogar, es_provisional
FROM mother.parquevivienda_parque
WHERE nivel = 'pais'
ORDER BY anio
```

```sql parque_hitos
SELECT
    max(anio) AS anio_ult,
    arg_max(viviendas, anio) AS viviendas_ult,
    arg_max(principales, anio) AS principales_ult,
    arg_max(viviendas_por_1000_hab, anio) AS por_1000_ult,
    arg_max(viviendas_por_hogar, anio) AS por_hogar_ult,
    arg_max(no_principales_pct, anio) AS no_princ_pct_ult,
    min(anio) AS anio_ini,
    arg_min(viviendas_por_1000_hab, anio) AS por_1000_ini,
    arg_min(viviendas_por_hogar, anio) AS por_hogar_ini,
    max(viviendas_por_1000_hab) AS por_1000_max,
    arg_max(anio, viviendas_por_1000_hab) AS anio_por_1000_max
FROM mother.parquevivienda_parque
WHERE nivel = 'pais'
```

```sql parque_tipo
SELECT anio, 'Principales (hogares)' AS tipo, 1000.0 * principales / poblacion AS por_1000
FROM mother.parquevivienda_parque WHERE nivel = 'pais'
UNION ALL
SELECT anio, 'No principales (segunda residencia, vacías y otras)' AS tipo, no_principales_por_1000_hab AS por_1000
FROM mother.parquevivienda_parque WHERE nivel = 'pais'
ORDER BY anio, tipo
```

```sql parque_ccaa
SELECT p.cod, p.nombre AS comunidad, t.ruta, p.anio, p.viviendas_por_1000_hab, p.viviendas_por_hogar,
       p.no_principales_pct, p.viviendas
FROM mother.parquevivienda_parque p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod
WHERE p.nivel = 'ccaa' AND p.anio = (SELECT max(anio) FROM mother.parquevivienda_parque)
ORDER BY p.viviendas_por_1000_hab DESC
```

```sql parque_ccaa_serie
SELECT anio, nombre AS comunidad, viviendas_por_1000_hab
FROM mother.parquevivienda_parque
WHERE nivel = 'ccaa' AND cod IN ('13', '09', '01', '07', '10', '16')
ORDER BY anio, comunidad
```

```sql parque_prov
SELECT p.cod AS cod_prov, p.nombre AS provincia, t.ruta, p.viviendas_por_1000_hab, p.viviendas_por_hogar,
       p.no_principales_pct, p.viviendas, p.principales
FROM mother.parquevivienda_parque p
JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = p.cod
WHERE p.nivel = 'provincia' AND p.anio = (SELECT max(anio) FROM mother.parquevivienda_parque)
ORDER BY p.viviendas_por_1000_hab DESC
```

```sql vacias_es
SELECT viviendas, vacias, bajo_consumo, esporadicas, vacias_pct, bajo_consumo_pct, esporadicas_pct,
       vacias_por_1000_hab, mediana_consumo_kwh, vacias_2011_pct,
       100 - vacias_pct - bajo_consumo_pct - esporadicas_pct AS resto_pct
FROM mother.parquevivienda_vacias
WHERE nivel = 'pais'
```

```sql vacias_tipo
SELECT 'Vacías' AS tipo, 1 AS orden, vacias_pct AS pct, vacias AS viviendas FROM mother.parquevivienda_vacias WHERE nivel = 'pais'
UNION ALL SELECT 'Bajo consumo', 2, bajo_consumo_pct, bajo_consumo FROM mother.parquevivienda_vacias WHERE nivel = 'pais'
UNION ALL SELECT 'Uso esporádico', 3, esporadicas_pct, esporadicas FROM mother.parquevivienda_vacias WHERE nivel = 'pais'
UNION ALL SELECT 'Uso habitual (más de 750 kWh al año)', 4, 100 - vacias_pct - bajo_consumo_pct - esporadicas_pct,
    viviendas - vacias - bajo_consumo - esporadicas FROM mother.parquevivienda_vacias WHERE nivel = 'pais'
ORDER BY orden
```

```sql vacias_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta, vacias_pct, esporadicas_pct, bajo_consumo_pct, vacias,
       vacias_por_1000_hab, vacias_2011_pct, viviendas
FROM mother.parquevivienda_vacias
WHERE nivel = 'provincia'
ORDER BY vacias_pct DESC
```

```sql vacias_ccaa
SELECT nombre AS comunidad, ruta, vacias_pct, esporadicas_pct, vacias_2011_pct, vacias
FROM mother.parquevivienda_vacias
WHERE nivel = 'ccaa'
ORDER BY vacias_pct DESC
```

```sql vacias_extremos
SELECT
    arg_max(provincia, vacias_pct) AS prov_max, max(vacias_pct) AS pct_max,
    arg_min(provincia, vacias_pct) AS prov_min, min(vacias_pct) AS pct_min
FROM ${vacias_prov}
```

```sql vacias_tramo
SELECT substr(tramo_poblacion, 4) AS tramo, tramo_poblacion AS orden, count(*) AS municipios,
       100.0 * sum(vacias) / sum(viviendas) AS vacias,
       100.0 * sum(esporadicas) / sum(viviendas) AS esporadicas
FROM mother.parquevivienda_vacias
WHERE nivel = 'municipio' AND tramo_poblacion IS NOT NULL
GROUP BY tramo_poblacion
ORDER BY orden
```

```sql vacias_tramo_largo
SELECT tramo, orden, 'Vacías' AS tipo, vacias AS pct FROM ${vacias_tramo}
UNION ALL
SELECT tramo, orden, 'Uso esporádico' AS tipo, esporadicas AS pct FROM ${vacias_tramo}
ORDER BY orden, tipo
```

```sql vacias_mun
SELECT v.nombre AS municipio, p.nombre AS provincia, v.poblacion, v.vacias_pct, v.esporadicas_pct,
       v.vacias, v.viviendas, v.vacias_por_1000_hab, v.mediana_consumo_kwh
FROM mother.parquevivienda_vacias v
LEFT JOIN mother.territorios p ON p.nivel = 'provincia' AND p.cod = v.cod_prov
WHERE v.nivel = 'municipio' AND v.poblacion > 10000
ORDER BY v.vacias_pct DESC
```

```sql vacias_mun_hitos
SELECT count(*) AS municipios,
       arg_max(municipio, vacias_pct) AS mun_max, max(vacias_pct) AS pct_max,
       arg_min(municipio, vacias_pct) AS mun_min, min(vacias_pct) AS pct_min
FROM ${vacias_mun}
```

```sql antig
SELECT categoria AS periodo, orden, viviendas, viviendas_pct
FROM mother.parquevivienda_censo
WHERE nivel = 'pais' AND variable = 'Año de construcción'
ORDER BY orden
```

```sql antig_hitos
SELECT
    sum(viviendas_pct) FILTER (WHERE orden <= 7) AS pct_antes_1981,
    sum(viviendas_pct) FILTER (WHERE orden = 10) AS pct_2001_2010,
    sum(viviendas_pct) FILTER (WHERE orden = 11) AS pct_2011_2020,
    sum(viviendas_pct) FILTER (WHERE orden <= 4) AS pct_antes_1951
FROM mother.parquevivienda_censo
WHERE nivel = 'pais' AND variable = 'Año de construcción'
```

```sql antig_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta,
       sum(viviendas_pct) FILTER (WHERE orden <= 7) AS pct_antes_1981,
       sum(viviendas_pct) FILTER (WHERE orden IN (8, 9)) AS pct_1981_2000,
       sum(viviendas_pct) FILTER (WHERE orden IN (10, 11)) AS pct_2001_2020,
       sum(viviendas_pct) FILTER (WHERE orden = 12) AS pct_no_consta
FROM mother.parquevivienda_censo
WHERE nivel = 'provincia' AND variable = 'Año de construcción'
GROUP BY cod, nombre, ruta
ORDER BY pct_antes_1981 DESC
```

```sql tenencia
SELECT anio, regimen, orden, hogares_pct
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Total' AND NOT es_subtotal
ORDER BY anio, orden
```

```sql tenencia_hitos
SELECT
    max(anio) AS anio_ult,
    arg_max(hogares_pct, anio) FILTER (WHERE regimen = 'Propiedad') AS prop_ult,
    arg_min(hogares_pct, anio) FILTER (WHERE regimen = 'Propiedad') AS prop_ini,
    min(anio) AS anio_ini,
    arg_max(hogares_pct, anio) FILTER (WHERE regimen = 'Alquiler a precio de mercado') AS alq_ult,
    arg_min(hogares_pct, anio) FILTER (WHERE regimen = 'Alquiler a precio de mercado') AS alq_ini,
    arg_max(hogares_pct, anio) FILTER (WHERE regimen = 'Propiedad con hipoteca') AS hip_ult,
    arg_max(hogares_pct, anio) FILTER (WHERE regimen = 'Propiedad sin hipoteca') AS sinhip_ult
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Total'
```

```sql tenencia_prop
SELECT anio, hogares_pct
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Total' AND regimen = 'Propiedad'
ORDER BY anio
```

```sql tenencia_edad
SELECT grupo, regimen, orden, hogares_pct
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Edad de la persona de referencia' AND NOT es_subtotal
  AND anio = (SELECT max(anio) FROM mother.parquevivienda_tenencia)
ORDER BY grupo, orden
```

```sql tenencia_jovenes
SELECT anio, grupo, hogares_pct
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Edad de la persona de referencia' AND regimen = 'Propiedad'
ORDER BY anio, grupo
```

```sql tenencia_jovenes_hitos
SELECT
    max(anio) AS anio_ult,
    arg_max(hogares_pct, anio) FILTER (WHERE grupo = 'De 16 a 29 años') AS jov_ult,
    arg_min(hogares_pct, anio) FILTER (WHERE grupo = 'De 16 a 29 años') AS jov_ini,
    arg_max(hogares_pct, anio) FILTER (WHERE grupo = '65 y más años') AS may_ult,
    min(anio) AS anio_ini
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Edad de la persona de referencia' AND regimen = 'Propiedad'
```

```sql tenencia_nac
SELECT grupo, regimen, orden, hogares_pct
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Nacionalidad de la persona de referencia' AND NOT es_subtotal
  AND anio = (SELECT max(anio) FROM mother.parquevivienda_tenencia)
ORDER BY grupo, orden
```

```sql tenencia_ccaa
SELECT cod, nombre AS comunidad, ruta,
       max(hogares_pct) FILTER (WHERE regimen = 'Propiedad') AS propiedad,
       max(hogares_pct) FILTER (WHERE regimen = 'Alquiler a precio de mercado') AS alquiler_mercado,
       max(hogares_pct) FILTER (WHERE regimen = 'Alquiler inferior al precio de mercado') AS alquiler_reducido,
       max(hogares_pct) FILTER (WHERE regimen = 'Cesión') AS cesion
FROM mother.parquevivienda_tenencia_ccaa
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.parquevivienda_tenencia_ccaa)
GROUP BY cod, nombre, ruta
ORDER BY alquiler_mercado DESC
```

```sql tenencia_censo_tramo
SELECT split_part(categoria, ' | ', 1) AS tramo, orden, split_part(categoria, ' | ', 2) AS regimen, viviendas_pct AS pct
FROM mother.parquevivienda_censo
WHERE nivel = 'pais' AND variable = 'Régimen de tenencia por tamaño de municipio'
ORDER BY orden
```

```sql tenencia_censo_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta,
       max(viviendas_pct) FILTER (WHERE categoria = 'Alquiler') AS alquiler_pct,
       max(viviendas_pct) FILTER (WHERE categoria = 'Propiedad') AS propiedad_pct
FROM mother.parquevivienda_censo
WHERE nivel = 'provincia' AND variable = 'Régimen de tenencia'
GROUP BY cod, nombre, ruta
ORDER BY alquiler_pct DESC
```

```sql ue_prop
SELECT pais, valor_pct AS valor, anio,
       CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros países' END AS grupo
FROM mother.parquevivienda_ue
WHERE indicador = 'Propietarios' AND grupo = 'Total'
  AND anio = (SELECT max(anio) FROM mother.parquevivienda_ue WHERE indicador = 'Propietarios' AND cod_pais = 'ES')
  AND (cod_pais IN (SELECT cod_pais FROM mother.paises_iso WHERE es_ue) OR cod_pais = 'EU27_2020')
ORDER BY valor DESC
```

```sql ue_serie
SELECT anio, pais, indicador, valor_pct
FROM mother.parquevivienda_ue
WHERE grupo = 'Total' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql ue_hitos
SELECT
    max(anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Propietarios') AS anio_ult,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Propietarios') AS es_prop,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'Propietarios') AS ue_prop,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'DE' AND indicador = 'Propietarios') AS de_prop,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Alquiler a precio de mercado') AS es_alq,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'Alquiler a precio de mercado') AS ue_alq,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Hacinamiento') AS es_hac,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'Hacinamiento') AS ue_hac,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Sobrecarga del coste de la vivienda') AS es_sob,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'Sobrecarga del coste de la vivienda') AS ue_sob,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'No puede mantener la casa caliente') AS es_frio,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'No puede mantener la casa caliente') AS ue_frio
FROM mother.parquevivienda_ue
WHERE grupo = 'Total'
```

```sql ue_prop_serie
SELECT anio, pais, valor_pct FROM ${ue_serie} WHERE indicador = 'Propietarios' ORDER BY anio, pais
```

```sql ue_alq_serie
SELECT anio, pais, valor_pct FROM ${ue_serie} WHERE indicador = 'Alquiler a precio de mercado' ORDER BY anio, pais
```

```sql ue_hac_serie
SELECT anio, pais, valor_pct FROM ${ue_serie} WHERE indicador = 'Hacinamiento' ORDER BY anio, pais
```

```sql ue_sob_serie
SELECT anio, pais, valor_pct FROM ${ue_serie} WHERE indicador = 'Sobrecarga del coste de la vivienda' ORDER BY anio, pais
```

```sql ue_frio_serie
SELECT anio, pais, valor_pct FROM ${ue_serie} WHERE indicador = 'No puede mantener la casa caliente' ORDER BY anio, pais
```

```sql ue_pobreza
SELECT indicador, grupo, valor_pct
FROM mother.parquevivienda_ue
WHERE cod_pais = 'ES' AND indicador IN ('Hacinamiento', 'Sobrecarga del coste de la vivienda', 'No puede mantener la casa caliente')
  AND anio = (SELECT max(anio) FROM mother.parquevivienda_ue WHERE cod_pais = 'ES' AND indicador = 'Hacinamiento')
ORDER BY indicador, grupo
```

```sql hv_espana
SELECT anio, fuente_hogares, hogares_netos, viviendas_terminadas, deficit, hogares_netos_por_1000_hab,
       viviendas_terminadas_por_1000_hab, deficit_por_1000_hab
FROM mother.parquevivienda_hogares_viviendas
WHERE nivel = 'pais'
ORDER BY anio
```

```sql hv_largo
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, 'Hogares netos creados' AS serie, hogares_netos_por_1000_hab AS por_1000 FROM ${hv_espana}
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, 'Viviendas terminadas (libres y protegidas)' AS serie, viviendas_terminadas_por_1000_hab AS por_1000 FROM ${hv_espana}
ORDER BY anio, serie
```

```sql deficit_es
SELECT periodo, desde, hasta, hogares_netos, viviendas_terminadas, deficit, deficit_por_1000_hab,
       viviendas_por_hogar_nuevo, vacias_2021, vacias_por_hogar_nuevo
FROM mother.parquevivienda_deficit
WHERE nivel = 'pais'
ORDER BY desde, hasta
```

```sql deficit_reciente
SELECT * FROM ${deficit_es} WHERE desde = 2021
```

```sql deficit_ech
SELECT * FROM ${deficit_es} WHERE desde = 2015 AND hasta = 2020
```

```sql deficit_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta, grupo, periodo, hogares_netos, viviendas_terminadas, deficit,
       deficit_por_1000_hab, viviendas_por_hogar_nuevo, vacias_2021, vacias_por_hogar_nuevo, alquiler_m2_mediana
FROM mother.parquevivienda_deficit
WHERE nivel = 'provincia' AND desde = 2021
ORDER BY deficit_por_1000_hab DESC
```

```sql deficit_grupos
SELECT grupo, count(*) AS provincias,
       sum(hogares_netos) AS hogares_netos,
       sum(viviendas_terminadas) AS viviendas_terminadas,
       1000.0 * sum(deficit) / sum(poblacion) AS deficit_por_1000_hab,
       sum(viviendas_terminadas) / sum(hogares_netos) AS viviendas_por_hogar_nuevo,
       sum(vacias_2021) / sum(hogares_netos) AS vacias_por_hogar_nuevo
FROM mother.parquevivienda_deficit
WHERE nivel = 'provincia' AND desde = 2021
GROUP BY grupo
ORDER BY CASE grupo WHEN 'Tensionada' THEN 1 WHEN 'Resto' THEN 2 ELSE 3 END
```

```sql deficit_grupos_hitos
SELECT
    max(vacias_por_hogar_nuevo) FILTER (WHERE grupo = 'Tensionada') AS vac_tens,
    max(vacias_por_hogar_nuevo) FILTER (WHERE grupo = 'Interior') AS vac_int,
    max(deficit_por_1000_hab) FILTER (WHERE grupo = 'Tensionada') AS def_tens,
    max(deficit_por_1000_hab) FILTER (WHERE grupo = 'Interior') AS def_int
FROM ${deficit_grupos}
```

```sql deficit_ccaa
SELECT cod, nombre AS comunidad, ruta, deficit_por_1000_hab, hogares_netos, viviendas_terminadas, deficit,
       viviendas_por_hogar_nuevo, vacias_por_hogar_nuevo
FROM mother.parquevivienda_deficit
WHERE nivel = 'ccaa' AND desde = 2021
ORDER BY deficit_por_1000_hab DESC
```

# 🏘️ Parque de vivendas e tenza

Cantas vivendas hai en España, cantas están baleiras ou se usan pouco, de que ano son, quen vive nunha casa propia ou de aluguer e se se constrúen ao ritmo ao que se forman os fogares. As cifras van **por 1.000 habitantes**, **por fogar** ou en **% do parque** para poder comparar territorios de distinto tamaño.

<Grid cols=4>
    <KpiCard
        title="Vivendas por 1.000 habitantes"
        value={parque_hitos[0]?.por_1000_ult}
        formattedValue="{formatNumber(parque_hitos[0]?.por_1000_ult, 0)}"
        period="{parque_hitos[0]?.anio_ult} · {formatCompact(parque_hitos[0]?.viviendas_ult, 1)} vivendas"
        source="Ministerio de Vivenda"
        sparklineData={parque.map(d => ({...d, y: d.viviendas_por_1000_hab}))}
    />
    <KpiCard
        title="Vivendas baleiras"
        value={vacias_es[0]?.vacias_pct}
        formattedValue="{formatNumber(vacias_es[0]?.vacias_pct, 1)} %"
        period="do parque en 2021 · {formatCompact(vacias_es[0]?.vacias, 1)} vivendas"
        source="INE, Censo 2021"
    />
    <KpiCard
        title="Fogares en propiedade"
        value={tenencia_hitos[0]?.prop_ult}
        formattedValue="{formatNumber(tenencia_hitos[0]?.prop_ult, 1)} %"
        period="{tenencia_hitos[0]?.anio_ult} · {formatNumber(tenencia_hitos[0]?.prop_ini, 1)} % en {tenencia_hitos[0]?.anio_ini}"
        source="INE, ECV"
        sparklineData={tenencia_prop.map(d => ({...d, y: d.hogares_pct}))}
    />
    <KpiCard
        title="Fogares novos sen vivenda nova"
        value={deficit_reciente[0]?.deficit_por_1000_hab}
        formattedValue="{formatNumber(deficit_reciente[0]?.deficit_por_1000_hab, 1)} por 1.000 hab."
        period="{deficit_reciente[0]?.periodo} · elaboración propia"
        source="INE e Ministerio de Vivenda"
    />
</Grid>

## Cantas vivendas hai?

O Ministerio de Vivenda estima que a finais de {parque_hitos[0]?.anio_ult} había **{formatNumber(parque_hitos[0]?.viviendas_ult, 0)} vivendas** en España: {formatNumber(parque_hitos[0]?.por_1000_ult, 0)} por cada 1.000 habitantes e {formatNumber(parque_hitos[0]?.por_hogar_ult, 2)} por cada fogar. En {parque_hitos[0]?.anio_ini} eran {formatNumber(parque_hitos[0]?.por_1000_ini, 0)} por 1.000 habitantes e {formatNumber(parque_hitos[0]?.por_hogar_ini, 2)} por fogar. O máximo por habitante alcanzouse en {parque_hitos[0]?.anio_por_1000_max} ({formatNumber(parque_hitos[0]?.por_1000_max, 0)}); desde entón a poboación medrou máis axiña que o parque.

<LineChart
    data={parque}
    x=anio
    y=viviendas_por_1000_hab
    xFmt='0'
    yFmt='0'
    yAxisTitle="vivendas por 1.000 habitantes"
    title="Vivendas por 1.000 habitantes en España"
/>

Unha vivenda **principal** é a residencia habitual dun fogar; o resto (**non principais**) son segundas residencias, vivendas baleiras e outras. En {parque_hitos[0]?.anio_ult} as non principais eran o {formatNumber(parque_hitos[0]?.no_princ_pct_ult, 1)} % do parque.

<AreaChart
    data={parque_tipo}
    x=anio
    y=por_1000
    series=tipo
    xFmt='0'
    yFmt='0'
    yAxisTitle="por 1.000 habitantes"
    title="Vivendas principais e non principais por 1.000 habitantes"
/>

<LineChart
    data={parque}
    x=anio
    y=viviendas_por_hogar
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="vivendas por fogar"
    title="Vivendas por cada fogar (vivenda principal)"
/>

### Por comunidade e provincia

Vivendas por 1.000 habitantes en {parque_ccaa[0]?.anio}, por provincia.

<MapaEspana
    data={parque_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="viviendas_por_1000_hab"
    valueFmt='0'
    link="ruta"
    colorPalette={['#eff6ff', '#3b82f6', '#1e3a8a']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Vivenda"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'viviendas_por_1000_hab', title: 'Vivendas por 1.000 hab.', fmt: '0'},
        {id: 'viviendas_por_hogar', title: 'Vivendas por fogar', fmt: '0.00'},
        {id: 'no_principales_pct', title: '% non principais', fmt: '0.0'},
        {id: 'viviendas', title: 'Vivendas', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={parque_ccaa_serie}
    x=anio
    y=viviendas_por_1000_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="por 1.000 habitantes"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Vivendas por 1.000 habitantes nas comunidades máis poboadas"
/>

<DataTable data={parque_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=viviendas_por_1000_hab title="Vivendas por 1.000 hab." fmt='0' />
    <Column id=viviendas_por_hogar title="Vivendas por fogar" fmt='0.00' />
    <Column id=no_principales_pct title="% non principais" fmt='0.0' />
    <Column id=viviendas title="Vivendas" fmt='#,##0' />
</DataTable>

<DataTable data={parque_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Provincia" />
    <Column id=viviendas_por_1000_hab title="Vivendas por 1.000 hab." fmt='0' />
    <Column id=viviendas_por_hogar title="Vivendas por fogar" fmt='0.00' />
    <Column id=no_principales_pct title="% non principais" fmt='0.0' />
    <Column id=viviendas title="Vivendas" fmt='#,##0' />
</DataTable>

## Cantas están baleiras?

O Censo de 2021 clasificou por primeira vez as vivendas segundo o seu **consumo eléctrico** do ano anterior. O INE considera **baleira** a que non ten contrato de luz ou gasta menos do que gastaría unha vivenda media do concello ocupada un mes, e **de uso esporádico**, a que consome entre 251 e 750 kWh ao ano (unhas semanas de uso). Con ese criterio, o {formatNumber(vacias_es[0]?.vacias_pct, 1)} % das vivendas estaba baleiro ({formatNumber(vacias_es[0]?.vacias, 0)}), outro {formatNumber(vacias_es[0]?.bajo_consumo_pct, 1)} % tiña un consumo moi baixo e o {formatNumber(vacias_es[0]?.esporadicas_pct, 1)} % usábase de forma esporádica. Son {formatNumber(vacias_es[0]?.vacias_por_1000_hab, 0)} vivendas baleiras por cada 1.000 habitantes.

<BarChart
    data={vacias_tipo}
    x=tipo
    y=pct
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% das vivendas"
    title="Vivendas segundo o seu consumo eléctrico, % do parque (Censo 2021)"
/>

A proporción de baleiras vai do {formatNumber(vacias_extremos[0]?.pct_min, 1)} % de {vacias_extremos[0]?.prov_min} ao {formatNumber(vacias_extremos[0]?.pct_max, 1)} % de {vacias_extremos[0]?.prov_max}.

<MapaEspana
    data={vacias_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="vacias_pct"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fff7ed', '#f97316', '#7c2d12']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE, Censo 2021"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'vacias_pct', title: '% baleiras (2021)', fmt: '0.0'},
        {id: 'esporadicas_pct', title: '% uso esporádico', fmt: '0.0'},
        {id: 'vacias_por_1000_hab', title: 'Baleiras por 1.000 hab.', fmt: '0'},
        {id: 'vacias', title: 'Vivendas baleiras', fmt: '#,##0'}
    ]}
/>

Canto máis pequeno é o concello, maior é a parte de vivendas baleiras e de uso esporádico:

<BarChart
    data={vacias_tramo_largo}
    x=tramo
    y=pct
    series=tipo
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="% das vivendas"
    title="Vivendas baleiras e de uso esporádico segundo o tamaño do concello (%, 2021)"
/>

O Censo de 2011 tamén contou vivendas baleiras, pero percorrendo os edificios e preguntando, non polo consumo de luz: as dúas cifras non se poden restar para saber se hai máis ou menos baleiras que hai dez anos. En España saía un {formatNumber(vacias_es[0]?.vacias_2011_pct, 1)} %.

<DataTable data={vacias_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=vacias_pct title="% baleiras 2021" fmt='0.0' />
    <Column id=esporadicas_pct title="% uso esporádico 2021" fmt='0.0' />
    <Column id=vacias_2011_pct title="% baleiras 2011 (outro método)" fmt='0.0' />
    <Column id=vacias title="Baleiras 2021" fmt='#,##0' />
</DataTable>

### Concellos de máis de 10.000 habitantes

Dos {vacias_mun_hitos[0]?.municipios} concellos de máis de 10.000 habitantes, o que ten máis vivendas baleiras en proporción é {vacias_mun_hitos[0]?.mun_max} ({formatNumber(vacias_mun_hitos[0]?.pct_max, 1)} %) e o que menos, {vacias_mun_hitos[0]?.mun_min} ({formatNumber(vacias_mun_hitos[0]?.pct_min, 1)} %). As vivendas turísticas, que o INE conta á parte, están en [Turismo](/gl/economia/turismo).

<DataTable data={vacias_mun} rows=15 search=true>
    <Column id=municipio title="Concello" />
    <Column id=provincia title="Provincia" />
    <Column id=poblacion title="Habitantes (2021)" fmt='#,##0' />
    <Column id=vacias_pct title="% baleiras" fmt='0.0' />
    <Column id=esporadicas_pct title="% uso esporádico" fmt='0.0' />
    <Column id=vacias_por_1000_hab title="Baleiras por 1.000 hab." fmt='0' />
    <Column id=vacias title="Baleiras" fmt='#,##0' />
    <Column id=mediana_consumo_kwh title="Consumo mediano (kWh/ano)" fmt='#,##0' />
</DataTable>

## De que ano son as vivendas?

O {formatNumber(antig_hitos[0]?.pct_antes_1981, 1)} % das vivendas está en edificios construídos antes de 1981 (a primeira norma de illamento térmico dos edificios, a NBE-CT-79, é de 1979). O {formatNumber(antig_hitos[0]?.pct_2001_2010, 1)} % levantouse na década de 2001 a 2010 e o {formatNumber(antig_hitos[0]?.pct_2011_2020, 1)} % entre 2011 e 2020.

<BarChart
    data={antig}
    x=periodo
    y=viviendas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% das vivendas"
    title="Vivendas segundo o ano de construción do edificio (% do parque, Censo 2021)"
/>

<DataTable data={antig_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Provincia" />
    <Column id=pct_antes_1981 title="% antes de 1981" fmt='0.0' />
    <Column id=pct_1981_2000 title="% 1981-2000" fmt='0.0' />
    <Column id=pct_2001_2020 title="% 2001-2020" fmt='0.0' />
    <Column id=pct_no_consta title="% non consta" fmt='0.0' />
</DataTable>

## Quen vive en casa propia e quen de aluguer?

Segundo a Enquisa de condicións de vida, en {tenencia_hitos[0]?.anio_ult} o {formatNumber(tenencia_hitos[0]?.prop_ult, 1)} % dos fogares vivía nunha vivenda da súa propiedade ({formatNumber(tenencia_hitos[0]?.sinhip_ult, 1)} % sen hipoteca e {formatNumber(tenencia_hitos[0]?.hip_ult, 1)} % con hipoteca), fronte ao {formatNumber(tenencia_hitos[0]?.prop_ini, 1)} % de {tenencia_hitos[0]?.anio_ini}. O aluguer a prezo de mercado pasou do {formatNumber(tenencia_hitos[0]?.alq_ini, 1)} % ao {formatNumber(tenencia_hitos[0]?.alq_ult, 1)} % dos fogares.

<AreaChart
    data={tenencia}
    x=anio
    y=hogares_pct
    series=regimen
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% dos fogares"
    title="Fogares por réxime de tenza da vivenda (%)"
/>

A propiedade depende moito da idade. En {tenencia_jovenes_hitos[0]?.anio_ult} vivía en casa propia o {formatNumber(tenencia_jovenes_hitos[0]?.jov_ult, 1)} % dos fogares cunha persoa de referencia de 16 a 29 anos (o {formatNumber(tenencia_jovenes_hitos[0]?.jov_ini, 1)} % en {tenencia_jovenes_hitos[0]?.anio_ini}) e o {formatNumber(tenencia_jovenes_hitos[0]?.may_ult, 1)} % dos de 65 anos ou máis.

<BarChart
    data={tenencia_edad}
    x=grupo
    y=hogares_pct
    series=regimen
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="% dos fogares"
    title="Réxime de tenza por idade da persoa de referencia (% dos fogares, último ano)"
/>

<LineChart
    data={tenencia_jovenes}
    x=anio
    y=hogares_pct
    series=grupo
    xFmt='0'
    yFmt='0'
    yAxisTitle="% dos fogares en propiedade"
    title="Fogares en propiedade por idade da persoa de referencia (%)"
/>

<BarChart
    data={tenencia_nac}
    x=grupo
    y=hogares_pct
    series=regimen
    type=stacked
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% dos fogares"
    title="Réxime de tenza por nacionalidade da persoa de referencia (% dos fogares, último ano)"
/>

### Por comunidade e provincia

O peso do aluguer a prezo de mercado varía moito entre comunidades (Enquisa de condicións de vida, último ano; nas comunidades pequenas a mostra é reducida).

<MapaEspana
    data={tenencia_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="alquiler_mercado"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#f5f3ff', '#8b5cf6', '#4c1d95']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE, ECV"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'alquiler_mercado', title: '% aluguer a prezo de mercado', fmt: '0.0'},
        {id: 'alquiler_reducido', title: '% aluguer por baixo do mercado', fmt: '0.0'},
        {id: 'propiedad', title: '% en propiedade', fmt: '0.0'}
    ]}
/>

<DataTable data={tenencia_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=propiedad title="% propiedade" fmt='0.0' />
    <Column id=alquiler_mercado title="% aluguer de mercado" fmt='0.0' />
    <Column id=alquiler_reducido title="% aluguer reducido" fmt='0.0' />
    <Column id=cesion title="% cesión" fmt='0.0' />
</DataTable>

O Censo de 2021 permite baixar á provincia e ao tamaño do concello: o aluguer é moito máis frecuente nas cidades grandes.

<BarChart
    data={tenencia_censo_tramo}
    x=tramo
    y=pct
    series=regimen
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="% das vivendas principais"
    title="Réxime de tenza segundo o tamaño do concello (% das vivendas principais, Censo 2021)"
/>

<DataTable data={tenencia_censo_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Provincia" />
    <Column id=alquiler_pct title="% en aluguer (2021)" fmt='0.0' />
    <Column id=propiedad_pct title="% en propiedade (2021)" fmt='0.0' />
</DataTable>

## España fronte a Europa

Coa enquisa harmonizada da UE (que conta persoas, non fogares), en {ue_hitos[0]?.anio_ult} o {formatNumber(ue_hitos[0]?.es_prop, 1)} % da poboación de España vivía nunha casa en propiedade, fronte ao {formatNumber(ue_hitos[0]?.ue_prop, 1)} % da media da UE e o {formatNumber(ue_hitos[0]?.de_prop, 1)} % de Alemaña. En aluguer a prezo de mercado vivía o {formatNumber(ue_hitos[0]?.es_alq, 1)} % (UE: {formatNumber(ue_hitos[0]?.ue_alq, 1)} %).

<BarChart
    data={ue_prop}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% da poboación"
    seriesColors={{'España': '#dc2626', 'UE-27': '#64748b', 'Otros países': '#93c5fd'}}
    title="Poboación que vive nunha vivenda en propiedade, países da UE (%, último ano)"
/>

<LineChart
    data={ue_prop_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% da poboación"
    title="Poboación en vivenda en propiedade: España e países de referencia (%)"
/>

<LineChart
    data={ue_alq_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% da poboación"
    title="Poboación en aluguer a prezo de mercado: España e países de referencia (%)"
/>

## Amoreamento, custo e frío

Tres indicadores europeos das condicións da vivenda, en % da poboación:

- **Amoreamento**: a vivenda non ten as habitacións mínimas para o tamaño do fogar. España {formatNumber(ue_hitos[0]?.es_hac, 1)} %, UE {formatNumber(ue_hitos[0]?.ue_hac, 1)} %.
- **Sobrecarga do custo**: o fogar dedica á vivenda máis do 40 % da súa renda dispoñible. España {formatNumber(ue_hitos[0]?.es_sob, 1)} %, UE {formatNumber(ue_hitos[0]?.ue_sob, 1)} %.
- **Non pode manter a casa quente** no inverno. España {formatNumber(ue_hitos[0]?.es_frio, 1)} %, UE {formatNumber(ue_hitos[0]?.ue_frio, 1)} %.

<LineChart
    data={ue_sob_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% da poboación"
    title="Sobrecarga do custo da vivenda (máis do 40 % da renda), % da poboación"
/>

<LineChart
    data={ue_hac_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% da poboación"
    title="Amoreamento, % da poboación"
/>

<LineChart
    data={ue_frio_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% da poboación"
    title="Non pode manter a vivenda a unha temperatura axeitada, % da poboación"
/>

Os tres problemas concéntranse nas persoas con rendas baixas (por baixo do 60 % da mediana):

<BarChart
    data={ue_pobreza}
    x=indicador
    y=valor_pct
    series=grupo
    type=grouped
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% da poboación"
    title="España: condicións da vivenda de toda a poboación e da que está baixo o limiar de pobreza (%, último ano)"
/>

## Constrúense tantas vivendas como fogares se forman?

Elaboración propia a partir do INE (fogares) e do Ministerio de Vivenda (vivendas rematadas). Cada ano compárase o **aumento neto do número de fogares** coas **vivendas que se rematan** (libres e protexidas). Se se forman máis fogares que vivendas novas, a diferenza ten que saír do parque que xa existía (vivendas baleiras ou de segunda residencia que pasan a ser principais) ou de que máis persoas compartan vivenda.

Entre {deficit_reciente[0]?.desde} e {deficit_reciente[0]?.hasta} formáronse en termos netos **{formatNumber(deficit_reciente[0]?.hogares_netos, 0)} fogares** e rematáronse **{formatNumber(deficit_reciente[0]?.viviendas_terminadas, 0)} vivendas**: {formatNumber(deficit_reciente[0]?.viviendas_por_hogar_nuevo, 2)} vivendas novas por cada fogar novo. A diferenza equivale a {formatNumber(deficit_reciente[0]?.deficit_por_1000_hab, 1)} vivendas por cada 1.000 habitantes. Entre 2015 e 2020 (con outra fonte de fogares) foi de {formatNumber(deficit_ech[0]?.deficit_por_1000_hab, 1)} por 1.000 habitantes.

<BarChart
    data={hv_largo}
    x=anio
    y=por_1000
    series=serie
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="por 1.000 habitantes"
    title="Fogares netos creados e vivendas rematadas cada ano, por 1.000 habitantes"
/>

Ata 2020 os fogares saen da Enquisa continua de fogares e desde 2021 da Estatística continua de poboación do INE; entre as dúas hai un cambio de método, polo que o salto de 2020 a 2021 débese en parte á fonte e non só á chegada de poboación.

### Por provincia

Diferenza acumulada entre fogares creados e vivendas rematadas no período {deficit_reciente[0]?.periodo}, por 1.000 habitantes. En vermello, provincias onde se formaron máis fogares que vivendas novas; en azul, onde se remataron máis vivendas que fogares novos (ou o número de fogares baixou).

<MapaEspana
    data={deficit_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="deficit_por_1000_hab"
    valueFmt='0.0'
    link="ruta"
    min={-40}
    max={40}
    colorPalette={['#2563eb', '#f8fafc', '#dc2626']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE e Ministerio de Vivenda (elaboración propia)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'deficit_por_1000_hab', title: 'Fogares sen vivenda nova por 1.000 hab.', fmt: '0.0'},
        {id: 'hogares_netos', title: 'Fogares netos creados', fmt: '#,##0'},
        {id: 'viviendas_terminadas', title: 'Vivendas rematadas', fmt: '#,##0'},
        {id: 'vacias_por_hogar_nuevo', title: 'Baleiras (2021) por fogar novo', fmt: '0.0'},
        {id: 'grupo', title: 'Grupo'}
    ]}
/>

### Vivendas baleiras por cada fogar novo

Por cada fogar que se formou desde 2021, cantas vivendas baleiras había no Censo? Nas dez provincias co aluguer máis caro (**tensionadas**) había {formatNumber(deficit_grupos_hitos[0]?.vac_tens, 1)} baleiras por fogar novo; nas provincias do **interior** sen litoral, {formatNumber(deficit_grupos_hitos[0]?.vac_int, 1)}. As vivendas baleiras abundan onde se forman poucos fogares e escasean onde se forman moitos.

<DataTable data={deficit_grupos}>
    <Column id=grupo title="Grupo de provincias" />
    <Column id=provincias title="Provincias" fmt='0' />
    <Column id=hogares_netos title="Fogares netos creados" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Vivendas rematadas" fmt='#,##0' />
    <Column id=deficit_por_1000_hab title="Diferenza por 1.000 hab." fmt='0.0' />
    <Column id=viviendas_por_hogar_nuevo title="Vivendas novas por fogar novo" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Baleiras (2021) por fogar novo" fmt='0.0' />
</DataTable>

<DataTable data={deficit_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Provincia" />
    <Column id=grupo title="Grupo" />
    <Column id=deficit_por_1000_hab title="Diferenza por 1.000 hab." fmt='0.0' />
    <Column id=hogares_netos title="Fogares netos" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Vivendas rematadas" fmt='#,##0' />
    <Column id=viviendas_por_hogar_nuevo title="Vivendas novas por fogar novo" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Baleiras (2021) por fogar novo" fmt='0.0' />
    <Column id=alquiler_m2_mediana title="Aluguer €/m² (SERPAVI)" fmt='0.0' />
</DataTable>

<DataTable data={deficit_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=deficit_por_1000_hab title="Diferenza por 1.000 hab." fmt='0.0' />
    <Column id=hogares_netos title="Fogares netos" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Vivendas rematadas" fmt='#,##0' />
    <Column id=viviendas_por_hogar_nuevo title="Vivendas novas por fogar novo" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Baleiras (2021) por fogar novo" fmt='0.0' />
</DataTable>

**Grupos de provincias**: tensionadas (Tensionada) son as dez co aluguer mediano por metro cadrado máis alto no último ano do Sistema Estatal de Referencia do Prezo do Aluguer (vivenda colectiva; sen contar Ceuta e Melilla); interior (Interior), as provincias sen litoral agás Madrid; o resto (Resto), as demais. O indicador non desconta as vivendas que se derruban, as que cambian de uso nin as que se rehabilitan, e as vivendas baleiras do Censo non están todas dispoñibles (moitas están en ruína ou en aldeas sen demanda). Método completo no repositorio (docs/elaboracion-propia/parquevivienda.md).

Máis sobre vivenda: [obra nova](/gl/vivienda/construccion), [prezos](/gl/vivienda/precios), [aluguer](/gl/vivienda/alquiler), [vivenda pública](/gl/vivienda/vivienda-publica) e [vivendas turísticas](/gl/economia/turismo).

---

**Fontes:**

- [Ministerio de Vivenda e Axenda Urbana, boletín estatístico: estimación do parque de vivendas](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=33000000) (total, principais e non principais por comunidade e provincia, desde 2001; o ano t é o parque a 31 de decembro; o último ano é provisional; Ceuta e Melilla veñen xuntas e non teñen fila propia), [vivendas libres rematadas](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=32000000) e [cualificacións definitivas de vivenda protexida](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=31000000). Reutilización libre citando a fonte.
- [INE, Censo de poboación e vivendas 2021](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176992&menu=resultados&idp=1254735572981): [vivendas segundo o consumo eléctrico](https://www.ine.es/jaxi/Tabla.htm?tpx=59531) (España, comunidades, provincias e concellos publicados; os pequenos o INE agrúpaos en «resto da provincia»), [ano de construción](https://www.ine.es/jaxi/Tabla.htm?tpx=59521) e [réxime de tenza](https://www.ine.es/jaxi/Tabla.htm?tpx=59523); [Censo de 2011, vivendas por tipo](https://www.ine.es/jaxiT3/Tabla.htm?t=3457).
- [INE, Enquisa de condicións de vida](https://www.ine.es/jaxiT3/Tabla.htm?t=9994): fogares por réxime de tenza por idade ([9994](https://www.ine.es/jaxiT3/Tabla.htm?t=9994)), nacionalidade ([9995](https://www.ine.es/jaxiT3/Tabla.htm?t=9995)) e comunidade ([76845](https://www.ine.es/jaxiT3/Tabla.htm?t=76845)).
- INE, fogares: [Enquisa continua de fogares](https://www.ine.es/dynt3/inebase/index.htm?type=pcaxis&path=/t20/p274/serie/def/p03&file=pcaxis) (2014-2020, por provincia) e [Estatística continua de poboación](https://www.ine.es/jaxiT3/Tabla.htm?t=60133) (desde 2021). Licenza do INE: reutilización libre citando a fonte.
- Eurostat, EU-SILC: [ilc_lvho02](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho02/default/table) (tenza), [ilc_lvho05a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho05a/default/table) (amoreamento), [ilc_lvho07a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07a/default/table) (sobrecarga do custo) e [ilc_mdes01](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes01/default/table) (temperatura da vivenda). Licenza CC BY 4.0.
- Aluguer por metro cadrado para definir as provincias tensionadas: [Ministerio de Vivenda, SERPAVI](https://www.mivau.gob.es/vivienda/alquila-bien-es-tu-derecho/serpavi).
