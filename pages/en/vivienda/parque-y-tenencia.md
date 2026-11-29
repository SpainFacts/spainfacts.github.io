---
title: Housing stock and tenure
description: "How many homes there are in Spain per 1,000 inhabitants and per household, how many are empty according to electricity use in the 2021 Census, how old they are, who owns and who rents, how Spain compares with Europe and how many households are formed against the homes completed."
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

# 🏘️ Housing stock and tenure

How many homes there are in Spain, how many are empty or barely used, how old they are, who lives in a home they own or rent, and whether homes are being built as fast as households are formed. Figures are given **per 1,000 inhabitants**, **per household** or as a **% of the stock** so that territories of different sizes can be compared.

<Grid cols=4>
    <KpiCard
        title="Homes per 1,000 inhabitants"
        value={parque_hitos[0]?.por_1000_ult}
        formattedValue="{formatNumber(parque_hitos[0]?.por_1000_ult, 0)}"
        period="{parque_hitos[0]?.anio_ult} · {formatCompact(parque_hitos[0]?.viviendas_ult, 1)} homes"
        source="Ministry of Housing"
        sparklineData={parque.map(d => ({...d, y: d.viviendas_por_1000_hab}))}
    />
    <KpiCard
        title="Empty homes"
        value={vacias_es[0]?.vacias_pct}
        formattedValue="{formatNumber(vacias_es[0]?.vacias_pct, 1)} %"
        period="of the stock in 2021 · {formatCompact(vacias_es[0]?.vacias, 1)} homes"
        source="INE, 2021 Census"
    />
    <KpiCard
        title="Owner-occupied households"
        value={tenencia_hitos[0]?.prop_ult}
        formattedValue="{formatNumber(tenencia_hitos[0]?.prop_ult, 1)} %"
        period="{tenencia_hitos[0]?.anio_ult} · {formatNumber(tenencia_hitos[0]?.prop_ini, 1)} % in {tenencia_hitos[0]?.anio_ini}"
        source="INE, Living Conditions Survey"
        sparklineData={tenencia_prop.map(d => ({...d, y: d.hogares_pct}))}
    />
    <KpiCard
        title="New households without a new home"
        value={deficit_reciente[0]?.deficit_por_1000_hab}
        formattedValue="{formatNumber(deficit_reciente[0]?.deficit_por_1000_hab, 1)} per 1,000 inhab."
        period="{deficit_reciente[0]?.periodo} · SpainFacts calculation"
        source="INE and Ministry of Housing"
    />
</Grid>

## How many homes are there?

The Ministry of Housing estimates that at the end of {parque_hitos[0]?.anio_ult} there were **{formatNumber(parque_hitos[0]?.viviendas_ult, 0)} homes** in Spain: {formatNumber(parque_hitos[0]?.por_1000_ult, 0)} per 1,000 inhabitants and {formatNumber(parque_hitos[0]?.por_hogar_ult, 2)} per household. In {parque_hitos[0]?.anio_ini} there were {formatNumber(parque_hitos[0]?.por_1000_ini, 0)} per 1,000 inhabitants and {formatNumber(parque_hitos[0]?.por_hogar_ini, 2)} per household. The peak per inhabitant was reached in {parque_hitos[0]?.anio_por_1000_max} ({formatNumber(parque_hitos[0]?.por_1000_max, 0)}); since then the population has grown faster than the housing stock.

<LineChart
    data={parque}
    x=anio
    y=viviendas_por_1000_hab
    xFmt='0'
    yFmt='0'
    yAxisTitle="homes per 1,000 inhabitants"
    title="Homes per 1,000 inhabitants in Spain"
/>

A **main** home is a household's usual residence; the rest (**non-main** homes) are second homes, empty homes and others. In {parque_hitos[0]?.anio_ult} non-main homes made up {formatNumber(parque_hitos[0]?.no_princ_pct_ult, 1)} % of the stock.

<AreaChart
    data={parque_tipo}
    x=anio
    y=por_1000
    series=tipo
    xFmt='0'
    yFmt='0'
    yAxisTitle="per 1,000 inhabitants"
    title="Main and non-main homes per 1,000 inhabitants"
/>

<LineChart
    data={parque}
    x=anio
    y=viviendas_por_hogar
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="homes per household"
    title="Homes per household (main home)"
/>

### By region and province

Homes per 1,000 inhabitants in {parque_ccaa[0]?.anio}, by province.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry of Housing"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'viviendas_por_1000_hab', title: 'Homes per 1,000 inhab.', fmt: '0'},
        {id: 'viviendas_por_hogar', title: 'Homes per household', fmt: '0.00'},
        {id: 'no_principales_pct', title: '% non-main', fmt: '0.0'},
        {id: 'viviendas', title: 'Homes', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={parque_ccaa_serie}
    x=anio
    y=viviendas_por_1000_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="per 1,000 inhabitants"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Homes per 1,000 inhabitants in the most populous regions"
/>

<DataTable data={parque_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=viviendas_por_1000_hab title="Homes per 1,000 inhab." fmt='0' />
    <Column id=viviendas_por_hogar title="Homes per household" fmt='0.00' />
    <Column id=no_principales_pct title="% non-main" fmt='0.0' />
    <Column id=viviendas title="Homes" fmt='#,##0' />
</DataTable>

<DataTable data={parque_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Province" />
    <Column id=viviendas_por_1000_hab title="Homes per 1,000 inhab." fmt='0' />
    <Column id=viviendas_por_hogar title="Homes per household" fmt='0.00' />
    <Column id=no_principales_pct title="% non-main" fmt='0.0' />
    <Column id=viviendas title="Homes" fmt='#,##0' />
</DataTable>

## How many are empty?

The 2021 Census classified homes for the first time by their **electricity consumption** in the previous year. INE considers a home **empty** if it has no electricity contract or uses less than an average home in the municipality would use if occupied for one month, and **occasionally used** if it consumes between 251 and 750 kWh a year (a few weeks of use). On that basis, {formatNumber(vacias_es[0]?.vacias_pct, 1)} % of homes were empty ({formatNumber(vacias_es[0]?.vacias, 0)}), another {formatNumber(vacias_es[0]?.bajo_consumo_pct, 1)} % had very low consumption and {formatNumber(vacias_es[0]?.esporadicas_pct, 1)} % were used occasionally. That is {formatNumber(vacias_es[0]?.vacias_por_1000_hab, 0)} empty homes per 1,000 inhabitants.

<BarChart
    data={vacias_tipo}
    x=tipo
    y=pct
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% of homes"
    title="Homes by electricity consumption, % of the stock (2021 Census)"
/>

The share of empty homes ranges from {formatNumber(vacias_extremos[0]?.pct_min, 1)} % in {vacias_extremos[0]?.prov_min} to {formatNumber(vacias_extremos[0]?.pct_max, 1)} % in {vacias_extremos[0]?.prov_max}.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE, 2021 Census"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'vacias_pct', title: '% empty (2021)', fmt: '0.0'},
        {id: 'esporadicas_pct', title: '% occasional use', fmt: '0.0'},
        {id: 'vacias_por_1000_hab', title: 'Empty per 1,000 inhab.', fmt: '0'},
        {id: 'vacias', title: 'Empty homes', fmt: '#,##0'}
    ]}
/>

The smaller the municipality, the larger the share of empty and occasionally used homes:

<BarChart
    data={vacias_tramo_largo}
    x=tramo
    y=pct
    series=tipo
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="% of homes"
    title="Empty and occasionally used homes by municipality size (%, 2021)"
/>

The 2011 Census also counted empty homes, but by visiting buildings and asking, not by electricity use: the two figures cannot be subtracted to tell whether there are more or fewer empty homes than ten years earlier. For Spain it gave {formatNumber(vacias_es[0]?.vacias_2011_pct, 1)} %.

<DataTable data={vacias_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=vacias_pct title="% empty 2021" fmt='0.0' />
    <Column id=esporadicas_pct title="% occasional use 2021" fmt='0.0' />
    <Column id=vacias_2011_pct title="% empty 2011 (other method)" fmt='0.0' />
    <Column id=vacias title="Empty 2021" fmt='#,##0' />
</DataTable>

### Municipalities with more than 10,000 inhabitants

Of the {vacias_mun_hitos[0]?.municipios} municipalities with more than 10,000 inhabitants, the one with the highest share of empty homes is {vacias_mun_hitos[0]?.mun_max} ({formatNumber(vacias_mun_hitos[0]?.pct_max, 1)} %) and the one with the lowest, {vacias_mun_hitos[0]?.mun_min} ({formatNumber(vacias_mun_hitos[0]?.pct_min, 1)} %). Tourist rentals, which INE counts separately, are covered in [Tourism](/en/economia/turismo).

<DataTable data={vacias_mun} rows=15 search=true>
    <Column id=municipio title="Municipality" />
    <Column id=provincia title="Province" />
    <Column id=poblacion title="Inhabitants (2021)" fmt='#,##0' />
    <Column id=vacias_pct title="% empty" fmt='0.0' />
    <Column id=esporadicas_pct title="% occasional use" fmt='0.0' />
    <Column id=vacias_por_1000_hab title="Empty per 1,000 inhab." fmt='0' />
    <Column id=vacias title="Empty" fmt='#,##0' />
    <Column id=mediana_consumo_kwh title="Median consumption (kWh/year)" fmt='#,##0' />
</DataTable>

## How old are the homes?

{formatNumber(antig_hitos[0]?.pct_antes_1981, 1)} % of homes are in buildings built before 1981 (the first thermal insulation standard for buildings, NBE-CT-79, dates from 1979). {formatNumber(antig_hitos[0]?.pct_2001_2010, 1)} % were built in the decade 2001-2010 and {formatNumber(antig_hitos[0]?.pct_2011_2020, 1)} % between 2011 and 2020.

<BarChart
    data={antig}
    x=periodo
    y=viviendas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% of homes"
    title="Homes by year the building was built (% of the stock, 2021 Census)"
/>

<DataTable data={antig_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Province" />
    <Column id=pct_antes_1981 title="% before 1981" fmt='0.0' />
    <Column id=pct_1981_2000 title="% 1981-2000" fmt='0.0' />
    <Column id=pct_2001_2020 title="% 2001-2020" fmt='0.0' />
    <Column id=pct_no_consta title="% not stated" fmt='0.0' />
</DataTable>

## Who owns and who rents?

According to the Living Conditions Survey, in {tenencia_hitos[0]?.anio_ult} {formatNumber(tenencia_hitos[0]?.prop_ult, 1)} % of households lived in a home they owned ({formatNumber(tenencia_hitos[0]?.sinhip_ult, 1)} % without a mortgage and {formatNumber(tenencia_hitos[0]?.hip_ult, 1)} % with one), compared with {formatNumber(tenencia_hitos[0]?.prop_ini, 1)} % in {tenencia_hitos[0]?.anio_ini}. Renting at market price has gone from {formatNumber(tenencia_hitos[0]?.alq_ini, 1)} % to {formatNumber(tenencia_hitos[0]?.alq_ult, 1)} % of households.

<AreaChart
    data={tenencia}
    x=anio
    y=hogares_pct
    series=regimen
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% of households"
    title="Households by housing tenure (%)"
/>

Ownership depends heavily on age. In {tenencia_jovenes_hitos[0]?.anio_ult}, {formatNumber(tenencia_jovenes_hitos[0]?.jov_ult, 1)} % of households whose reference person was aged 16 to 29 owned their home ({formatNumber(tenencia_jovenes_hitos[0]?.jov_ini, 1)} % in {tenencia_jovenes_hitos[0]?.anio_ini}), against {formatNumber(tenencia_jovenes_hitos[0]?.may_ult, 1)} % of those aged 65 or over.

<BarChart
    data={tenencia_edad}
    x=grupo
    y=hogares_pct
    series=regimen
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="% of households"
    title="Tenure by age of the reference person (% of households, latest year)"
/>

<LineChart
    data={tenencia_jovenes}
    x=anio
    y=hogares_pct
    series=grupo
    xFmt='0'
    yFmt='0'
    yAxisTitle="% of households that own"
    title="Owner-occupied households by age of the reference person (%)"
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
    yAxisTitle="% of households"
    title="Tenure by nationality of the reference person (% of households, latest year)"
/>

### By region and province

The share of market-price renting varies widely between regions (Living Conditions Survey, latest year; samples are small in the smaller regions).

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE, Living Conditions Survey"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'alquiler_mercado', title: '% renting at market price', fmt: '0.0'},
        {id: 'alquiler_reducido', title: '% renting below market price', fmt: '0.0'},
        {id: 'propiedad', title: '% owners', fmt: '0.0'}
    ]}
/>

<DataTable data={tenencia_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=propiedad title="% owners" fmt='0.0' />
    <Column id=alquiler_mercado title="% market rent" fmt='0.0' />
    <Column id=alquiler_reducido title="% reduced rent" fmt='0.0' />
    <Column id=cesion title="% rent-free" fmt='0.0' />
</DataTable>

The 2021 Census allows a breakdown by province and municipality size: renting is much more common in large cities.

<BarChart
    data={tenencia_censo_tramo}
    x=tramo
    y=pct
    series=regimen
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="% of main homes"
    title="Tenure by municipality size (% of main homes, 2021 Census)"
/>

<DataTable data={tenencia_censo_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Province" />
    <Column id=alquiler_pct title="% renting (2021)" fmt='0.0' />
    <Column id=propiedad_pct title="% owning (2021)" fmt='0.0' />
</DataTable>

## Spain compared with Europe

According to the EU harmonised survey (which counts people, not households), in {ue_hitos[0]?.anio_ult} {formatNumber(ue_hitos[0]?.es_prop, 1)} % of Spain's population lived in an owner-occupied home, compared with {formatNumber(ue_hitos[0]?.ue_prop, 1)} % on average in the EU and {formatNumber(ue_hitos[0]?.de_prop, 1)} % in Germany. {formatNumber(ue_hitos[0]?.es_alq, 1)} % rented at market price (EU: {formatNumber(ue_hitos[0]?.ue_alq, 1)} %).

<BarChart
    data={ue_prop}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% of the population"
    seriesColors={{'España': '#dc2626', 'UE-27': '#64748b', 'Otros países': '#93c5fd'}}
    title="Population living in an owner-occupied home, EU countries (%, latest year)"
/>

<LineChart
    data={ue_prop_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% of the population"
    title="Population in owner-occupied homes: Spain and reference countries (%)"
/>

<LineChart
    data={ue_alq_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% of the population"
    title="Population renting at market price: Spain and reference countries (%)"
/>

## Overcrowding, cost and cold

Three European indicators of housing conditions, as a % of the population:

- **Overcrowding**: the home does not have the minimum number of rooms for the size of the household. Spain {formatNumber(ue_hitos[0]?.es_hac, 1)} %, EU {formatNumber(ue_hitos[0]?.ue_hac, 1)} %.
- **Housing cost overburden**: the household spends more than 40 % of its disposable income on housing. Spain {formatNumber(ue_hitos[0]?.es_sob, 1)} %, EU {formatNumber(ue_hitos[0]?.ue_sob, 1)} %.
- **Unable to keep the home warm** in winter. Spain {formatNumber(ue_hitos[0]?.es_frio, 1)} %, EU {formatNumber(ue_hitos[0]?.ue_frio, 1)} %.

<LineChart
    data={ue_sob_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% of the population"
    title="Housing cost overburden (more than 40 % of income), % of the population"
/>

<LineChart
    data={ue_hac_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% of the population"
    title="Overcrowding, % of the population"
/>

<LineChart
    data={ue_frio_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% of the population"
    title="Unable to keep the home adequately warm, % of the population"
/>

All three problems are concentrated among people on low incomes (below 60 % of the median):

<BarChart
    data={ue_pobreza}
    x=indicador
    y=valor_pct
    series=grupo
    type=grouped
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% of the population"
    title="Spain: housing conditions of the whole population and of people below the poverty threshold (%, latest year)"
/>

## Are as many homes built as households are formed?

SpainFacts calculation based on INE (households) and the Ministry of Housing (completed homes). Each year compares the **net increase in the number of households** with the **homes completed** (open-market and subsidised). If more households are formed than new homes, the difference has to come from the existing stock (empty or second homes that become main homes) or from more people sharing a home.

Between {deficit_reciente[0]?.desde} and {deficit_reciente[0]?.hasta}, a net **{formatNumber(deficit_reciente[0]?.hogares_netos, 0)} households** were formed and **{formatNumber(deficit_reciente[0]?.viviendas_terminadas, 0)} homes** were completed: {formatNumber(deficit_reciente[0]?.viviendas_por_hogar_nuevo, 2)} new homes per new household. The gap amounts to {formatNumber(deficit_reciente[0]?.deficit_por_1000_hab, 1)} homes per 1,000 inhabitants. Between 2015 and 2020 (with a different household source) it was {formatNumber(deficit_ech[0]?.deficit_por_1000_hab, 1)} per 1,000 inhabitants.

<BarChart
    data={hv_largo}
    x=anio
    y=por_1000
    series=serie
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="per 1,000 inhabitants"
    title="Net households formed and homes completed each year, per 1,000 inhabitants"
/>

Up to 2020 households come from INE's Continuous Household Survey and from 2021 from its Continuous Population Statistics; the method changes between the two, so the jump from 2020 to 2021 is partly due to the source and not only to population inflows.

### By province

Cumulative difference between households formed and homes completed in {deficit_reciente[0]?.periodo}, per 1,000 inhabitants. In red, provinces where more households were formed than new homes; in blue, where more homes were completed than new households (or the number of households fell).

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE and Ministry of Housing (SpainFacts calculation)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'deficit_por_1000_hab', title: 'Households without a new home per 1,000 inhab.', fmt: '0.0'},
        {id: 'hogares_netos', title: 'Net households formed', fmt: '#,##0'},
        {id: 'viviendas_terminadas', title: 'Homes completed', fmt: '#,##0'},
        {id: 'vacias_por_hogar_nuevo', title: 'Empty (2021) per new household', fmt: '0.0'},
        {id: 'grupo', title: 'Group'}
    ]}
/>

### Empty homes per new household

For each household formed since 2021, how many empty homes were there in the Census? In the ten provinces with the most expensive rents (**tensionada**, under pressure) there were {formatNumber(deficit_grupos_hitos[0]?.vac_tens, 1)} empty homes per new household; in the landlocked provinces of the **interior**, {formatNumber(deficit_grupos_hitos[0]?.vac_int, 1)}. Empty homes are plentiful where few households form and scarce where many do.

<DataTable data={deficit_grupos}>
    <Column id=grupo title="Group of provinces" />
    <Column id=provincias title="Provinces" fmt='0' />
    <Column id=hogares_netos title="Net households formed" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Homes completed" fmt='#,##0' />
    <Column id=deficit_por_1000_hab title="Gap per 1,000 inhab." fmt='0.0' />
    <Column id=viviendas_por_hogar_nuevo title="New homes per new household" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Empty (2021) per new household" fmt='0.0' />
</DataTable>

<DataTable data={deficit_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Province" />
    <Column id=grupo title="Group" />
    <Column id=deficit_por_1000_hab title="Gap per 1,000 inhab." fmt='0.0' />
    <Column id=hogares_netos title="Net households" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Homes completed" fmt='#,##0' />
    <Column id=viviendas_por_hogar_nuevo title="New homes per new household" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Empty (2021) per new household" fmt='0.0' />
    <Column id=alquiler_m2_mediana title="Rent €/m² (SERPAVI)" fmt='0.0' />
</DataTable>

<DataTable data={deficit_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=deficit_por_1000_hab title="Gap per 1,000 inhab." fmt='0.0' />
    <Column id=hogares_netos title="Net households" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Homes completed" fmt='#,##0' />
    <Column id=viviendas_por_hogar_nuevo title="New homes per new household" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Empty (2021) per new household" fmt='0.0' />
</DataTable>

**Groups of provinces**: Tensionada (under pressure) are the ten provinces with the highest median rent per square metre in the latest year of the State Rental Price Reference System (apartments; excluding Ceuta and Melilla); Interior, the landlocked provinces except Madrid; Resto, all the others. The indicator does not net out demolished homes, changes of use or refurbishments, and not all the empty homes in the Census are available (many are derelict or in villages with no demand). Full method in the repository (docs/elaboracion-propia/parquevivienda.md).

More on housing: [new builds](/en/vivienda/construccion), [prices](/en/vivienda/precios), [rent](/en/vivienda/alquiler), [public housing](/en/vivienda/vivienda-publica) and [tourist rentals](/en/economia/turismo).

---

**Sources:**

- [Ministry of Housing and Urban Agenda, statistical bulletin: housing stock estimate](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=33000000) (total, main and non-main homes by region and province, since 2001; year t is the stock at 31 December; the latest year is provisional; Ceuta and Melilla are combined and have no row of their own), [open-market homes completed](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=32000000) and [final approvals of subsidised housing](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=31000000). Free reuse with attribution.
- [INE, 2021 Population and Housing Census](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176992&menu=resultados&idp=1254735572981): [homes by electricity consumption](https://www.ine.es/jaxi/Tabla.htm?tpx=59531) (Spain, regions, provinces and published municipalities; INE groups the small ones as «rest of the province»), [year of construction](https://www.ine.es/jaxi/Tabla.htm?tpx=59521) and [tenure](https://www.ine.es/jaxi/Tabla.htm?tpx=59523); [2011 Census, homes by type](https://www.ine.es/jaxiT3/Tabla.htm?t=3457).
- [INE, Living Conditions Survey](https://www.ine.es/jaxiT3/Tabla.htm?t=9994): households by tenure by age ([9994](https://www.ine.es/jaxiT3/Tabla.htm?t=9994)), nationality ([9995](https://www.ine.es/jaxiT3/Tabla.htm?t=9995)) and region ([76845](https://www.ine.es/jaxiT3/Tabla.htm?t=76845)).
- INE, households: [Continuous Household Survey](https://www.ine.es/dynt3/inebase/index.htm?type=pcaxis&path=/t20/p274/serie/def/p03&file=pcaxis) (2014-2020, by province) and [Continuous Population Statistics](https://www.ine.es/jaxiT3/Tabla.htm?t=60133) (since 2021). INE licence: free reuse with attribution.
- Eurostat, EU-SILC: [ilc_lvho02](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho02/default/table) (tenure), [ilc_lvho05a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho05a/default/table) (overcrowding), [ilc_lvho07a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07a/default/table) (cost overburden) and [ilc_mdes01](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes01/default/table) (home temperature). CC BY 4.0 licence.
- Rent per square metre used to define the provinces under pressure: [Ministry of Housing, SERPAVI](https://www.mivau.gob.es/vivienda/alquila-bien-es-tu-derecho/serpavi).
