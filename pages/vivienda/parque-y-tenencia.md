---
title: Parque de viviendas y tenencia
description: "Cuántas viviendas hay en España por 1.000 habitantes y por hogar, cuántas están vacías según el consumo eléctrico del Censo 2021, de qué año son, quién vive en propiedad o de alquiler, cómo se compara con Europa y cuántos hogares se forman frente a las viviendas que se terminan."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../../src/lib/utils.js';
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

# 🏘️ Parque de viviendas y tenencia

Cuántas viviendas hay en España, cuántas están vacías o se usan poco, de qué año son, quién vive en una casa propia o de alquiler y si se construyen al ritmo al que se forman los hogares. Las cifras van **por 1.000 habitantes**, **por hogar** o en **% del parque** para poder comparar territorios de distinto tamaño.

<Grid cols=4>
    <KpiCard
        title="Viviendas por 1.000 habitantes"
        value={parque_hitos[0]?.por_1000_ult}
        formattedValue="{formatNumber(parque_hitos[0]?.por_1000_ult, 0)}"
        period="{parque_hitos[0]?.anio_ult} · {formatCompact(parque_hitos[0]?.viviendas_ult, 1)} viviendas"
        source="Ministerio de Vivienda"
        sparklineData={parque.map(d => ({...d, y: d.viviendas_por_1000_hab}))}
    />
    <KpiCard
        title="Viviendas vacías"
        value={vacias_es[0]?.vacias_pct}
        formattedValue="{formatNumber(vacias_es[0]?.vacias_pct, 1)} %"
        period="del parque en 2021 · {formatCompact(vacias_es[0]?.vacias, 1)} viviendas"
        source="INE, Censo 2021"
    />
    <KpiCard
        title="Hogares en propiedad"
        value={tenencia_hitos[0]?.prop_ult}
        formattedValue="{formatNumber(tenencia_hitos[0]?.prop_ult, 1)} %"
        period="{tenencia_hitos[0]?.anio_ult} · {formatNumber(tenencia_hitos[0]?.prop_ini, 1)} % en {tenencia_hitos[0]?.anio_ini}"
        source="INE, ECV"
        sparklineData={tenencia_prop.map(d => ({...d, y: d.hogares_pct}))}
    />
    <KpiCard
        title="Hogares nuevos sin vivienda nueva"
        value={deficit_reciente[0]?.deficit_por_1000_hab}
        formattedValue="{formatNumber(deficit_reciente[0]?.deficit_por_1000_hab, 1)} por 1.000 hab."
        period="{deficit_reciente[0]?.periodo} · elaboración propia"
        source="INE y Ministerio de Vivienda"
    />
</Grid>

## ¿Cuántas viviendas hay?

El Ministerio de Vivienda estima que a finales de {parque_hitos[0]?.anio_ult} había **{formatNumber(parque_hitos[0]?.viviendas_ult, 0)} viviendas** en España: {formatNumber(parque_hitos[0]?.por_1000_ult, 0)} por cada 1.000 habitantes y {formatNumber(parque_hitos[0]?.por_hogar_ult, 2)} por cada hogar. En {parque_hitos[0]?.anio_ini} eran {formatNumber(parque_hitos[0]?.por_1000_ini, 0)} por 1.000 habitantes y {formatNumber(parque_hitos[0]?.por_hogar_ini, 2)} por hogar. El máximo por habitante se alcanzó en {parque_hitos[0]?.anio_por_1000_max} ({formatNumber(parque_hitos[0]?.por_1000_max, 0)}); desde entonces la población ha crecido más deprisa que el parque.

<LineChart
    data={parque}
    x=anio
    y=viviendas_por_1000_hab
    xFmt='0'
    yFmt='0'
    yAxisTitle="viviendas por 1.000 habitantes"
    title="Viviendas por 1.000 habitantes en España"
/>

Una vivienda **principal** es la residencia habitual de un hogar; el resto (**no principales**) son segundas residencias, viviendas vacías y otras. En {parque_hitos[0]?.anio_ult} las no principales eran el {formatNumber(parque_hitos[0]?.no_princ_pct_ult, 1)} % del parque.

<AreaChart
    data={parque_tipo}
    x=anio
    y=por_1000
    series=tipo
    xFmt='0'
    yFmt='0'
    yAxisTitle="por 1.000 habitantes"
    title="Viviendas principales y no principales por 1.000 habitantes"
/>

<LineChart
    data={parque}
    x=anio
    y=viviendas_por_hogar
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="viviendas por hogar"
    title="Viviendas por cada hogar (vivienda principal)"
/>

### Por comunidad y provincia

Viviendas por 1.000 habitantes en {parque_ccaa[0]?.anio}, por provincia.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Vivienda"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'viviendas_por_1000_hab', title: 'Viviendas por 1.000 hab.', fmt: '0'},
        {id: 'viviendas_por_hogar', title: 'Viviendas por hogar', fmt: '0.00'},
        {id: 'no_principales_pct', title: '% no principales', fmt: '0.0'},
        {id: 'viviendas', title: 'Viviendas', fmt: '#,##0'}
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
    title="Viviendas por 1.000 habitantes en las comunidades más pobladas"
/>

<DataTable data={parque_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=viviendas_por_1000_hab title="Viviendas por 1.000 hab." fmt='0' />
    <Column id=viviendas_por_hogar title="Viviendas por hogar" fmt='0.00' />
    <Column id=no_principales_pct title="% no principales" fmt='0.0' />
    <Column id=viviendas title="Viviendas" fmt='#,##0' />
</DataTable>

<DataTable data={parque_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Provincia" />
    <Column id=viviendas_por_1000_hab title="Viviendas por 1.000 hab." fmt='0' />
    <Column id=viviendas_por_hogar title="Viviendas por hogar" fmt='0.00' />
    <Column id=no_principales_pct title="% no principales" fmt='0.0' />
    <Column id=viviendas title="Viviendas" fmt='#,##0' />
</DataTable>

## ¿Cuántas están vacías?

El Censo de 2021 clasificó por primera vez las viviendas según su **consumo eléctrico** del año anterior. El INE considera **vacía** la que no tiene contrato de luz o gasta menos de lo que gastaría una vivienda media del municipio ocupada un mes; **de uso esporádico**, la que consume entre 251 y 750 kWh al año (unas semanas de uso). Con ese criterio, el {formatNumber(vacias_es[0]?.vacias_pct, 1)} % de las viviendas estaba vacío ({formatNumber(vacias_es[0]?.vacias, 0)}), otro {formatNumber(vacias_es[0]?.bajo_consumo_pct, 1)} % tenía un consumo muy bajo y el {formatNumber(vacias_es[0]?.esporadicas_pct, 1)} % se usaba de forma esporádica. Son {formatNumber(vacias_es[0]?.vacias_por_1000_hab, 0)} viviendas vacías por cada 1.000 habitantes.

<BarChart
    data={vacias_tipo}
    x=tipo
    y=pct
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% de las viviendas"
    title="Viviendas según su consumo eléctrico, % del parque (Censo 2021)"
/>

La proporción de vacías va del {formatNumber(vacias_extremos[0]?.pct_min, 1)} % de {vacias_extremos[0]?.prov_min} al {formatNumber(vacias_extremos[0]?.pct_max, 1)} % de {vacias_extremos[0]?.prov_max}.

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
        {id: 'vacias_pct', title: '% vacías (2021)', fmt: '0.0'},
        {id: 'esporadicas_pct', title: '% uso esporádico', fmt: '0.0'},
        {id: 'vacias_por_1000_hab', title: 'Vacías por 1.000 hab.', fmt: '0'},
        {id: 'vacias', title: 'Viviendas vacías', fmt: '#,##0'}
    ]}
/>

Cuanto más pequeño es el municipio, mayor es la parte de viviendas vacías y de uso esporádico:

<BarChart
    data={vacias_tramo_largo}
    x=tramo
    y=pct
    series=tipo
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="% de las viviendas"
    title="Viviendas vacías y de uso esporádico según el tamaño del municipio (%, 2021)"
/>

El Censo de 2011 también contó viviendas vacías, pero recorriendo los edificios y preguntando, no por el consumo de luz: las dos cifras no se pueden restar para saber si hay más o menos vacías que hace diez años. En España salía un {formatNumber(vacias_es[0]?.vacias_2011_pct, 1)} %.

<DataTable data={vacias_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=vacias_pct title="% vacías 2021" fmt='0.0' />
    <Column id=esporadicas_pct title="% uso esporádico 2021" fmt='0.0' />
    <Column id=vacias_2011_pct title="% vacías 2011 (otro método)" fmt='0.0' />
    <Column id=vacias title="Vacías 2021" fmt='#,##0' />
</DataTable>

### Municipios de más de 10.000 habitantes

De los {vacias_mun_hitos[0]?.municipios} municipios de más de 10.000 habitantes, el que tiene más viviendas vacías en proporción es {vacias_mun_hitos[0]?.mun_max} ({formatNumber(vacias_mun_hitos[0]?.pct_max, 1)} %) y el que menos, {vacias_mun_hitos[0]?.mun_min} ({formatNumber(vacias_mun_hitos[0]?.pct_min, 1)} %). Las viviendas turísticas, que el INE cuenta aparte, están en [Turismo](/economia/turismo).

<DataTable data={vacias_mun} rows=15 search=true>
    <Column id=municipio title="Municipio" />
    <Column id=provincia title="Provincia" />
    <Column id=poblacion title="Habitantes (2021)" fmt='#,##0' />
    <Column id=vacias_pct title="% vacías" fmt='0.0' />
    <Column id=esporadicas_pct title="% uso esporádico" fmt='0.0' />
    <Column id=vacias_por_1000_hab title="Vacías por 1.000 hab." fmt='0' />
    <Column id=vacias title="Vacías" fmt='#,##0' />
    <Column id=mediana_consumo_kwh title="Consumo mediano (kWh/año)" fmt='#,##0' />
</DataTable>

## ¿De qué año son las viviendas?

El {formatNumber(antig_hitos[0]?.pct_antes_1981, 1)} % de las viviendas está en edificios construidos antes de 1981 (la primera norma de aislamiento térmico de los edificios, la NBE-CT-79, es de 1979). El {formatNumber(antig_hitos[0]?.pct_2001_2010, 1)} % se levantó en la década de 2001 a 2010 y el {formatNumber(antig_hitos[0]?.pct_2011_2020, 1)} % entre 2011 y 2020.

<BarChart
    data={antig}
    x=periodo
    y=viviendas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% de las viviendas"
    title="Viviendas según el año de construcción del edificio (% del parque, Censo 2021)"
/>

<DataTable data={antig_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Provincia" />
    <Column id=pct_antes_1981 title="% antes de 1981" fmt='0.0' />
    <Column id=pct_1981_2000 title="% 1981-2000" fmt='0.0' />
    <Column id=pct_2001_2020 title="% 2001-2020" fmt='0.0' />
    <Column id=pct_no_consta title="% no consta" fmt='0.0' />
</DataTable>

## ¿Quién vive en casa propia y quién de alquiler?

Según la Encuesta de Condiciones de Vida, en {tenencia_hitos[0]?.anio_ult} el {formatNumber(tenencia_hitos[0]?.prop_ult, 1)} % de los hogares vivía en una vivienda de su propiedad ({formatNumber(tenencia_hitos[0]?.sinhip_ult, 1)} % sin hipoteca y {formatNumber(tenencia_hitos[0]?.hip_ult, 1)} % con hipoteca), frente al {formatNumber(tenencia_hitos[0]?.prop_ini, 1)} % de {tenencia_hitos[0]?.anio_ini}. El alquiler a precio de mercado ha pasado del {formatNumber(tenencia_hitos[0]?.alq_ini, 1)} % al {formatNumber(tenencia_hitos[0]?.alq_ult, 1)} % de los hogares.

<AreaChart
    data={tenencia}
    x=anio
    y=hogares_pct
    series=regimen
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de los hogares"
    title="Hogares por régimen de tenencia de la vivienda (%)"
/>

La propiedad depende mucho de la edad. En {tenencia_jovenes_hitos[0]?.anio_ult} vivía en casa propia el {formatNumber(tenencia_jovenes_hitos[0]?.jov_ult, 1)} % de los hogares cuya persona de referencia tenía de 16 a 29 años (el {formatNumber(tenencia_jovenes_hitos[0]?.jov_ini, 1)} % en {tenencia_jovenes_hitos[0]?.anio_ini}) y el {formatNumber(tenencia_jovenes_hitos[0]?.may_ult, 1)} % de los de 65 años o más.

<BarChart
    data={tenencia_edad}
    x=grupo
    y=hogares_pct
    series=regimen
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="% de los hogares"
    title="Régimen de tenencia por edad de la persona de referencia (% de los hogares, último año)"
/>

<LineChart
    data={tenencia_jovenes}
    x=anio
    y=hogares_pct
    series=grupo
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de los hogares en propiedad"
    title="Hogares en propiedad por edad de la persona de referencia (%)"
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
    yAxisTitle="% de los hogares"
    title="Régimen de tenencia por nacionalidad de la persona de referencia (% de los hogares, último año)"
/>

### Por comunidad y provincia

El peso del alquiler a precio de mercado varía mucho entre comunidades (Encuesta de Condiciones de Vida, último año; en las comunidades pequeñas la muestra es reducida).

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
        {id: 'alquiler_mercado', title: '% alquiler a precio de mercado', fmt: '0.0'},
        {id: 'alquiler_reducido', title: '% alquiler por debajo del mercado', fmt: '0.0'},
        {id: 'propiedad', title: '% en propiedad', fmt: '0.0'}
    ]}
/>

<DataTable data={tenencia_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=propiedad title="% propiedad" fmt='0.0' />
    <Column id=alquiler_mercado title="% alquiler de mercado" fmt='0.0' />
    <Column id=alquiler_reducido title="% alquiler reducido" fmt='0.0' />
    <Column id=cesion title="% cesión" fmt='0.0' />
</DataTable>

El Censo de 2021 permite bajar a la provincia y al tamaño del municipio: el alquiler es mucho más frecuente en las ciudades grandes.

<BarChart
    data={tenencia_censo_tramo}
    x=tramo
    y=pct
    series=regimen
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="% de las viviendas principales"
    title="Régimen de tenencia según el tamaño del municipio (% de las viviendas principales, Censo 2021)"
/>

<DataTable data={tenencia_censo_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Provincia" />
    <Column id=alquiler_pct title="% en alquiler (2021)" fmt='0.0' />
    <Column id=propiedad_pct title="% en propiedad (2021)" fmt='0.0' />
</DataTable>

## España frente a Europa

Con la encuesta armonizada de la UE (que cuenta personas, no hogares), en {ue_hitos[0]?.anio_ult} el {formatNumber(ue_hitos[0]?.es_prop, 1)} % de la población de España vivía en una casa en propiedad, frente al {formatNumber(ue_hitos[0]?.ue_prop, 1)} % de la media de la UE y el {formatNumber(ue_hitos[0]?.de_prop, 1)} % de Alemania. En alquiler a precio de mercado vivía el {formatNumber(ue_hitos[0]?.es_alq, 1)} % (UE: {formatNumber(ue_hitos[0]?.ue_alq, 1)} %).

<BarChart
    data={ue_prop}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% de la población"
    seriesColors={{'España': '#dc2626', 'UE-27': '#64748b', 'Otros países': '#93c5fd'}}
    title="Población que vive en una vivienda en propiedad, países de la UE (%, último año)"
/>

<LineChart
    data={ue_prop_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de la población"
    title="Población en vivienda en propiedad: España y países de referencia (%)"
/>

<LineChart
    data={ue_alq_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de la población"
    title="Población en alquiler a precio de mercado: España y países de referencia (%)"
/>

## Hacinamiento, coste y frío

Tres indicadores europeos de las condiciones de la vivienda, en % de la población:

- **Hacinamiento**: la vivienda no tiene las habitaciones mínimas para el tamaño del hogar. España {formatNumber(ue_hitos[0]?.es_hac, 1)} %, UE {formatNumber(ue_hitos[0]?.ue_hac, 1)} %.
- **Sobrecarga del coste**: el hogar dedica a la vivienda más del 40 % de su renta disponible. España {formatNumber(ue_hitos[0]?.es_sob, 1)} %, UE {formatNumber(ue_hitos[0]?.ue_sob, 1)} %.
- **No puede mantener la casa caliente** en invierno. España {formatNumber(ue_hitos[0]?.es_frio, 1)} %, UE {formatNumber(ue_hitos[0]?.ue_frio, 1)} %.

<LineChart
    data={ue_sob_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de la población"
    title="Sobrecarga del coste de la vivienda (más del 40 % de la renta), % de la población"
/>

<LineChart
    data={ue_hac_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de la población"
    title="Hacinamiento, % de la población"
/>

<LineChart
    data={ue_frio_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de la población"
    title="No puede mantener la vivienda a una temperatura adecuada, % de la población"
/>

Los tres problemas se concentran en las personas con rentas bajas (por debajo del 60 % de la mediana):

<BarChart
    data={ue_pobreza}
    x=indicador
    y=valor_pct
    series=grupo
    type=grouped
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% de la población"
    title="España: condiciones de la vivienda de toda la población y de la que está bajo el umbral de pobreza (%, último año)"
/>

## ¿Se construyen tantas viviendas como hogares se forman?

Elaboración propia a partir del INE (hogares) y del Ministerio de Vivienda (viviendas terminadas). Cada año se compara el **aumento neto del número de hogares** con las **viviendas que se terminan** (libres y protegidas). Si se forman más hogares que viviendas nuevas, la diferencia tiene que salir del parque que ya existía (viviendas vacías o de segunda residencia que pasan a ser principales) o de que más personas compartan vivienda.

Entre {deficit_reciente[0]?.desde} y {deficit_reciente[0]?.hasta} se formaron en términos netos **{formatNumber(deficit_reciente[0]?.hogares_netos, 0)} hogares** y se terminaron **{formatNumber(deficit_reciente[0]?.viviendas_terminadas, 0)} viviendas**: {formatNumber(deficit_reciente[0]?.viviendas_por_hogar_nuevo, 2)} viviendas nuevas por cada hogar nuevo. La diferencia equivale a {formatNumber(deficit_reciente[0]?.deficit_por_1000_hab, 1)} viviendas por cada 1.000 habitantes. Entre 2015 y 2020 (con otra fuente de hogares) fue de {formatNumber(deficit_ech[0]?.deficit_por_1000_hab, 1)} por 1.000 habitantes.

<BarChart
    data={hv_largo}
    x=anio
    y=por_1000
    series=serie
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="por 1.000 habitantes"
    title="Hogares netos creados y viviendas terminadas cada año, por 1.000 habitantes"
/>

Hasta 2020 los hogares salen de la Encuesta Continua de Hogares y desde 2021 de la Estadística Continua de Población del INE; entre las dos hay un cambio de método, por lo que el salto de 2020 a 2021 se debe en parte a la fuente y no solo a la llegada de población.

### Por provincia

Diferencia acumulada entre hogares creados y viviendas terminadas en {deficit_reciente[0]?.periodo}, por 1.000 habitantes. En rojo, provincias donde se han formado más hogares que viviendas nuevas; en azul, donde se han terminado más viviendas que hogares nuevos (o el número de hogares ha bajado).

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE y Ministerio de Vivienda (elaboración propia)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'deficit_por_1000_hab', title: 'Hogares sin vivienda nueva por 1.000 hab.', fmt: '0.0'},
        {id: 'hogares_netos', title: 'Hogares netos creados', fmt: '#,##0'},
        {id: 'viviendas_terminadas', title: 'Viviendas terminadas', fmt: '#,##0'},
        {id: 'vacias_por_hogar_nuevo', title: 'Vacías (2021) por hogar nuevo', fmt: '0.0'},
        {id: 'grupo', title: 'Grupo'}
    ]}
/>

### Viviendas vacías por cada hogar nuevo

Por cada hogar que se ha formado desde 2021, ¿cuántas viviendas vacías había en el Censo? En las diez provincias con el alquiler más caro (**tensionadas**) había {formatNumber(deficit_grupos_hitos[0]?.vac_tens, 1)} vacías por hogar nuevo; en las provincias del **interior** sin litoral, {formatNumber(deficit_grupos_hitos[0]?.vac_int, 1)}. Las viviendas vacías abundan donde se forman pocos hogares y escasean donde se forman muchos.

<DataTable data={deficit_grupos}>
    <Column id=grupo title="Grupo de provincias" />
    <Column id=provincias title="Provincias" fmt='0' />
    <Column id=hogares_netos title="Hogares netos creados" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Viviendas terminadas" fmt='#,##0' />
    <Column id=deficit_por_1000_hab title="Diferencia por 1.000 hab." fmt='0.0' />
    <Column id=viviendas_por_hogar_nuevo title="Viviendas nuevas por hogar nuevo" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Vacías (2021) por hogar nuevo" fmt='0.0' />
</DataTable>

<DataTable data={deficit_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Provincia" />
    <Column id=grupo title="Grupo" />
    <Column id=deficit_por_1000_hab title="Diferencia por 1.000 hab." fmt='0.0' />
    <Column id=hogares_netos title="Hogares netos" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Viviendas terminadas" fmt='#,##0' />
    <Column id=viviendas_por_hogar_nuevo title="Viviendas por hogar nuevo" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Vacías por hogar nuevo" fmt='0.0' />
    <Column id=alquiler_m2_mediana title="Alquiler €/m² (SERPAVI)" fmt='0.0' />
</DataTable>

<DataTable data={deficit_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=deficit_por_1000_hab title="Diferencia por 1.000 hab." fmt='0.0' />
    <Column id=hogares_netos title="Hogares netos" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Viviendas terminadas" fmt='#,##0' />
    <Column id=viviendas_por_hogar_nuevo title="Viviendas por hogar nuevo" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Vacías por hogar nuevo" fmt='0.0' />
</DataTable>

**Grupos de provincias**: tensionadas son las diez con el alquiler mediano por metro cuadrado más alto en el último año del Sistema Estatal de Referencia del Precio del Alquiler (vivienda colectiva; sin contar Ceuta y Melilla); interior, las provincias sin litoral salvo Madrid; el resto, las demás. El indicador no descuenta las viviendas que se derriban, las que cambian de uso ni las que se rehabilitan, y las viviendas vacías del Censo no están todas disponibles (muchas están en ruina o en pueblos sin demanda). Método completo en el repositorio (docs/elaboracion-propia/parquevivienda.md).

Más sobre vivienda: [obra nueva](/vivienda/construccion), [precios](/vivienda/precios), [alquiler](/vivienda/alquiler), [vivienda pública](/vivienda/vivienda-publica) y [viviendas turísticas](/economia/turismo).

---

**Fuentes:**

- [Ministerio de Vivienda y Agenda Urbana, boletín estadístico: estimación del parque de viviendas](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=33000000) (total, principales y no principales por comunidad y provincia, desde 2001; el año t es el parque a 31 de diciembre; el último año es provisional; Ceuta y Melilla vienen juntas y no tienen fila propia), [viviendas libres terminadas](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=32000000) y [calificaciones definitivas de vivienda protegida](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=31000000). Reutilización libre citando la fuente.
- [INE, Censo de Población y Viviendas 2021](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176992&menu=resultados&idp=1254735572981): [viviendas según consumo eléctrico](https://www.ine.es/jaxi/Tabla.htm?tpx=59531) (España, comunidades, provincias y municipios publicados; los pequeños el INE los agrupa en «resto de la provincia»), [año de construcción](https://www.ine.es/jaxi/Tabla.htm?tpx=59521) y [régimen de tenencia](https://www.ine.es/jaxi/Tabla.htm?tpx=59523); [Censo de 2011, viviendas por tipo](https://www.ine.es/jaxiT3/Tabla.htm?t=3457).
- [INE, Encuesta de Condiciones de Vida](https://www.ine.es/jaxiT3/Tabla.htm?t=9994): hogares por régimen de tenencia por edad ([9994](https://www.ine.es/jaxiT3/Tabla.htm?t=9994)), nacionalidad ([9995](https://www.ine.es/jaxiT3/Tabla.htm?t=9995)) y comunidad ([76845](https://www.ine.es/jaxiT3/Tabla.htm?t=76845)).
- INE, hogares: [Encuesta Continua de Hogares](https://www.ine.es/dynt3/inebase/index.htm?type=pcaxis&path=/t20/p274/serie/def/p03&file=pcaxis) (2014-2020, por provincia) y [Estadística Continua de Población](https://www.ine.es/jaxiT3/Tabla.htm?t=60133) (desde 2021). Licencia del INE: reutilización libre citando la fuente.
- Eurostat, EU-SILC: [ilc_lvho02](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho02/default/table) (tenencia), [ilc_lvho05a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho05a/default/table) (hacinamiento), [ilc_lvho07a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07a/default/table) (sobrecarga del coste) e [ilc_mdes01](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes01/default/table) (temperatura de la vivienda). Licencia CC BY 4.0.
- Alquiler por metro cuadrado para definir las provincias tensionadas: [Ministerio de Vivienda, SERPAVI](https://www.mivau.gob.es/vivienda/alquila-bien-es-tu-derecho/serpavi).
