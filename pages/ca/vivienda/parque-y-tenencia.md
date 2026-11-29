---
title: Parc d'habitatges i tinença
description: "Quants habitatges hi ha a Espanya per 1.000 habitants i per llar, quants són buits segons el consum elèctric del Cens 2021, de quin any són, qui viu en propietat o de lloguer, com es compara amb Europa i quantes llars es formen davant dels habitatges que s'acaben."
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

# 🏘️ Parc d'habitatges i tinença

Quants habitatges hi ha a Espanya, quants són buits o s'utilitzen poc, de quin any són, qui viu en un habitatge propi o de lloguer i si se'n construeixen al ritme al qual es formen les llars. Les xifres van **per 1.000 habitants**, **per llar** o en **% del parc** per poder comparar territoris de mida diferent.

<Grid cols=4>
    <KpiCard
        title="Habitatges per 1.000 habitants"
        value={parque_hitos[0]?.por_1000_ult}
        formattedValue="{formatNumber(parque_hitos[0]?.por_1000_ult, 0)}"
        period="{parque_hitos[0]?.anio_ult} · {formatCompact(parque_hitos[0]?.viviendas_ult, 1)} habitatges"
        source="Ministeri d'Habitatge"
        sparklineData={parque.map(d => ({...d, y: d.viviendas_por_1000_hab}))}
    />
    <KpiCard
        title="Habitatges buits"
        value={vacias_es[0]?.vacias_pct}
        formattedValue="{formatNumber(vacias_es[0]?.vacias_pct, 1)} %"
        period="del parc el 2021 · {formatCompact(vacias_es[0]?.vacias, 1)} habitatges"
        source="INE, Cens 2021"
    />
    <KpiCard
        title="Llars en propietat"
        value={tenencia_hitos[0]?.prop_ult}
        formattedValue="{formatNumber(tenencia_hitos[0]?.prop_ult, 1)} %"
        period="{tenencia_hitos[0]?.anio_ult} · {formatNumber(tenencia_hitos[0]?.prop_ini, 1)} % el {tenencia_hitos[0]?.anio_ini}"
        source="INE, ECV"
        sparklineData={tenencia_prop.map(d => ({...d, y: d.hogares_pct}))}
    />
    <KpiCard
        title="Llars noves sense habitatge nou"
        value={deficit_reciente[0]?.deficit_por_1000_hab}
        formattedValue="{formatNumber(deficit_reciente[0]?.deficit_por_1000_hab, 1)} per 1.000 hab."
        period="{deficit_reciente[0]?.periodo} · elaboració pròpia"
        source="INE i Ministeri d'Habitatge"
    />
</Grid>

## Quants habitatges hi ha?

El Ministeri d'Habitatge estima que a final de {parque_hitos[0]?.anio_ult} hi havia **{formatNumber(parque_hitos[0]?.viviendas_ult, 0)} habitatges** a Espanya: {formatNumber(parque_hitos[0]?.por_1000_ult, 0)} per cada 1.000 habitants i {formatNumber(parque_hitos[0]?.por_hogar_ult, 2)} per cada llar. El {parque_hitos[0]?.anio_ini} n'hi havia {formatNumber(parque_hitos[0]?.por_1000_ini, 0)} per 1.000 habitants i {formatNumber(parque_hitos[0]?.por_hogar_ini, 2)} per llar. El màxim per habitant es va assolir el {parque_hitos[0]?.anio_por_1000_max} ({formatNumber(parque_hitos[0]?.por_1000_max, 0)}); des d'aleshores la població ha crescut més de pressa que el parc.

<LineChart
    data={parque}
    x=anio
    y=viviendas_por_1000_hab
    xFmt='0'
    yFmt='0'
    yAxisTitle="habitatges per 1.000 habitants"
    title="Habitatges per 1.000 habitants a Espanya"
/>

Un habitatge **principal** és la residència habitual d'una llar; la resta (**no principals**) són segones residències, habitatges buits i altres. El {parque_hitos[0]?.anio_ult} els no principals eren el {formatNumber(parque_hitos[0]?.no_princ_pct_ult, 1)} % del parc.

<AreaChart
    data={parque_tipo}
    x=anio
    y=por_1000
    series=tipo
    xFmt='0'
    yFmt='0'
    yAxisTitle="per 1.000 habitants"
    title="Habitatges principals i no principals per 1.000 habitants"
/>

<LineChart
    data={parque}
    x=anio
    y=viviendas_por_hogar
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="habitatges per llar"
    title="Habitatges per cada llar (habitatge principal)"
/>

### Per comunitat i província

Habitatges per 1.000 habitants el {parque_ccaa[0]?.anio}, per província.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri d'Habitatge"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'viviendas_por_1000_hab', title: 'Habitatges per 1.000 hab.', fmt: '0'},
        {id: 'viviendas_por_hogar', title: 'Habitatges per llar', fmt: '0.00'},
        {id: 'no_principales_pct', title: '% no principals', fmt: '0.0'},
        {id: 'viviendas', title: 'Habitatges', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={parque_ccaa_serie}
    x=anio
    y=viviendas_por_1000_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="per 1.000 habitants"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Habitatges per 1.000 habitants a les comunitats més poblades"
/>

<DataTable data={parque_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=viviendas_por_1000_hab title="Habitatges per 1.000 hab." fmt='0' />
    <Column id=viviendas_por_hogar title="Habitatges per llar" fmt='0.00' />
    <Column id=no_principales_pct title="% no principals" fmt='0.0' />
    <Column id=viviendas title="Habitatges" fmt='#,##0' />
</DataTable>

<DataTable data={parque_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Província" />
    <Column id=viviendas_por_1000_hab title="Habitatges per 1.000 hab." fmt='0' />
    <Column id=viviendas_por_hogar title="Habitatges per llar" fmt='0.00' />
    <Column id=no_principales_pct title="% no principals" fmt='0.0' />
    <Column id=viviendas title="Habitatges" fmt='#,##0' />
</DataTable>

## Quants són buits?

El Cens del 2021 va classificar per primera vegada els habitatges segons el **consum elèctric** de l'any anterior. L'INE considera **buit** el que no té contracte de llum o gasta menys del que gastaria un habitatge mitjà del municipi ocupat un mes, i **d'ús esporàdic**, el que consumeix entre 251 i 750 kWh l'any (unes setmanes d'ús). Amb aquest criteri, el {formatNumber(vacias_es[0]?.vacias_pct, 1)} % dels habitatges era buit ({formatNumber(vacias_es[0]?.vacias, 0)}), un altre {formatNumber(vacias_es[0]?.bajo_consumo_pct, 1)} % tenia un consum molt baix i el {formatNumber(vacias_es[0]?.esporadicas_pct, 1)} % s'utilitzava de manera esporàdica. Són {formatNumber(vacias_es[0]?.vacias_por_1000_hab, 0)} habitatges buits per cada 1.000 habitants.

<BarChart
    data={vacias_tipo}
    x=tipo
    y=pct
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% dels habitatges"
    title="Habitatges segons el consum elèctric, % del parc (Cens 2021)"
/>

La proporció de buits va del {formatNumber(vacias_extremos[0]?.pct_min, 1)} % de {vacias_extremos[0]?.prov_min} al {formatNumber(vacias_extremos[0]?.pct_max, 1)} % de {vacias_extremos[0]?.prov_max}.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE, Cens 2021"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'vacias_pct', title: '% buits (2021)', fmt: '0.0'},
        {id: 'esporadicas_pct', title: '% ús esporàdic', fmt: '0.0'},
        {id: 'vacias_por_1000_hab', title: 'Buits per 1.000 hab.', fmt: '0'},
        {id: 'vacias', title: 'Habitatges buits', fmt: '#,##0'}
    ]}
/>

Com més petit és el municipi, més gran és la part d'habitatges buits i d'ús esporàdic:

<BarChart
    data={vacias_tramo_largo}
    x=tramo
    y=pct
    series=tipo
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="% dels habitatges"
    title="Habitatges buits i d'ús esporàdic segons la mida del municipi (%, 2021)"
/>

El Cens del 2011 també va comptar habitatges buits, però recorrent els edificis i preguntant, no pel consum de llum: les dues xifres no es poden restar per saber si hi ha més o menys habitatges buits que fa deu anys. A Espanya en sortia un {formatNumber(vacias_es[0]?.vacias_2011_pct, 1)} %.

<DataTable data={vacias_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=vacias_pct title="% buits 2021" fmt='0.0' />
    <Column id=esporadicas_pct title="% ús esporàdic 2021" fmt='0.0' />
    <Column id=vacias_2011_pct title="% buits 2011 (un altre mètode)" fmt='0.0' />
    <Column id=vacias title="Buits 2021" fmt='#,##0' />
</DataTable>

### Municipis de més de 10.000 habitants

Dels {vacias_mun_hitos[0]?.municipios} municipis de més de 10.000 habitants, el que té més habitatges buits en proporció és {vacias_mun_hitos[0]?.mun_max} ({formatNumber(vacias_mun_hitos[0]?.pct_max, 1)} %) i el que menys, {vacias_mun_hitos[0]?.mun_min} ({formatNumber(vacias_mun_hitos[0]?.pct_min, 1)} %). Els habitatges turístics, que l'INE compta a part, són a [Turisme](/ca/economia/turismo).

<DataTable data={vacias_mun} rows=15 search=true>
    <Column id=municipio title="Municipi" />
    <Column id=provincia title="Província" />
    <Column id=poblacion title="Habitants (2021)" fmt='#,##0' />
    <Column id=vacias_pct title="% buits" fmt='0.0' />
    <Column id=esporadicas_pct title="% ús esporàdic" fmt='0.0' />
    <Column id=vacias_por_1000_hab title="Buits per 1.000 hab." fmt='0' />
    <Column id=vacias title="Buits" fmt='#,##0' />
    <Column id=mediana_consumo_kwh title="Consum mitjà (kWh/any)" fmt='#,##0' />
</DataTable>

## De quin any són els habitatges?

El {formatNumber(antig_hitos[0]?.pct_antes_1981, 1)} % dels habitatges és en edificis construïts abans del 1981 (la primera norma d'aïllament tèrmic dels edificis, la NBE-CT-79, és del 1979). El {formatNumber(antig_hitos[0]?.pct_2001_2010, 1)} % es va aixecar en la dècada del 2001 al 2010 i el {formatNumber(antig_hitos[0]?.pct_2011_2020, 1)} % entre el 2011 i el 2020.

<BarChart
    data={antig}
    x=periodo
    y=viviendas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% dels habitatges"
    title="Habitatges segons l'any de construcció de l'edifici (% del parc, Cens 2021)"
/>

<DataTable data={antig_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Província" />
    <Column id=pct_antes_1981 title="% abans del 1981" fmt='0.0' />
    <Column id=pct_1981_2000 title="% 1981-2000" fmt='0.0' />
    <Column id=pct_2001_2020 title="% 2001-2020" fmt='0.0' />
    <Column id=pct_no_consta title="% no consta" fmt='0.0' />
</DataTable>

## Qui viu en un habitatge propi i qui de lloguer?

Segons l'Enquesta de condicions de vida, el {tenencia_hitos[0]?.anio_ult} el {formatNumber(tenencia_hitos[0]?.prop_ult, 1)} % de les llars vivia en un habitatge de propietat ({formatNumber(tenencia_hitos[0]?.sinhip_ult, 1)} % sense hipoteca i {formatNumber(tenencia_hitos[0]?.hip_ult, 1)} % amb hipoteca), davant del {formatNumber(tenencia_hitos[0]?.prop_ini, 1)} % del {tenencia_hitos[0]?.anio_ini}. El lloguer a preu de mercat ha passat del {formatNumber(tenencia_hitos[0]?.alq_ini, 1)} % al {formatNumber(tenencia_hitos[0]?.alq_ult, 1)} % de les llars.

<AreaChart
    data={tenencia}
    x=anio
    y=hogares_pct
    series=regimen
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de les llars"
    title="Llars per règim de tinença de l'habitatge (%)"
/>

La propietat depèn molt de l'edat. El {tenencia_jovenes_hitos[0]?.anio_ult} vivia en un habitatge propi el {formatNumber(tenencia_jovenes_hitos[0]?.jov_ult, 1)} % de les llars amb una persona de referència de 16 a 29 anys (el {formatNumber(tenencia_jovenes_hitos[0]?.jov_ini, 1)} % el {tenencia_jovenes_hitos[0]?.anio_ini}) i el {formatNumber(tenencia_jovenes_hitos[0]?.may_ult, 1)} % de les de 65 anys o més.

<BarChart
    data={tenencia_edad}
    x=grupo
    y=hogares_pct
    series=regimen
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="% de les llars"
    title="Règim de tinença per edat de la persona de referència (% de les llars, darrer any)"
/>

<LineChart
    data={tenencia_jovenes}
    x=anio
    y=hogares_pct
    series=grupo
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de les llars en propietat"
    title="Llars en propietat per edat de la persona de referència (%)"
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
    yAxisTitle="% de les llars"
    title="Règim de tinença per nacionalitat de la persona de referència (% de les llars, darrer any)"
/>

### Per comunitat i província

El pes del lloguer a preu de mercat varia molt entre comunitats (Enquesta de condicions de vida, darrer any; a les comunitats petites la mostra és reduïda).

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE, ECV"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'alquiler_mercado', title: '% lloguer a preu de mercat', fmt: '0.0'},
        {id: 'alquiler_reducido', title: '% lloguer per sota del mercat', fmt: '0.0'},
        {id: 'propiedad', title: '% en propietat', fmt: '0.0'}
    ]}
/>

<DataTable data={tenencia_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=propiedad title="% propietat" fmt='0.0' />
    <Column id=alquiler_mercado title="% lloguer de mercat" fmt='0.0' />
    <Column id=alquiler_reducido title="% lloguer reduït" fmt='0.0' />
    <Column id=cesion title="% cessió" fmt='0.0' />
</DataTable>

El Cens del 2021 permet baixar a la província i a la mida del municipi: el lloguer és molt més freqüent a les ciutats grans.

<BarChart
    data={tenencia_censo_tramo}
    x=tramo
    y=pct
    series=regimen
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="% dels habitatges principals"
    title="Règim de tinença segons la mida del municipi (% dels habitatges principals, Cens 2021)"
/>

<DataTable data={tenencia_censo_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Província" />
    <Column id=alquiler_pct title="% de lloguer (2021)" fmt='0.0' />
    <Column id=propiedad_pct title="% en propietat (2021)" fmt='0.0' />
</DataTable>

## Espanya davant d'Europa

Amb l'enquesta harmonitzada de la UE (que compta persones, no llars), el {ue_hitos[0]?.anio_ult} el {formatNumber(ue_hitos[0]?.es_prop, 1)} % de la població d'Espanya vivia en un habitatge de propietat, davant del {formatNumber(ue_hitos[0]?.ue_prop, 1)} % de la mitjana de la UE i el {formatNumber(ue_hitos[0]?.de_prop, 1)} % d'Alemanya. De lloguer a preu de mercat hi vivia el {formatNumber(ue_hitos[0]?.es_alq, 1)} % (UE: {formatNumber(ue_hitos[0]?.ue_alq, 1)} %).

<BarChart
    data={ue_prop}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% de la població"
    seriesColors={{'España': '#dc2626', 'UE-27': '#64748b', 'Otros países': '#93c5fd'}}
    title="Població que viu en un habitatge de propietat, països de la UE (%, darrer any)"
/>

<LineChart
    data={ue_prop_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de la població"
    title="Població en habitatge de propietat: Espanya i països de referència (%)"
/>

<LineChart
    data={ue_alq_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de la població"
    title="Població de lloguer a preu de mercat: Espanya i països de referència (%)"
/>

## Amuntegament, cost i fred

Tres indicadors europeus de les condicions de l'habitatge, en % de la població:

- **Amuntegament**: l'habitatge no té les habitacions mínimes per a la mida de la llar. Espanya {formatNumber(ue_hitos[0]?.es_hac, 1)} %, UE {formatNumber(ue_hitos[0]?.ue_hac, 1)} %.
- **Sobrecàrrega del cost**: la llar dedica a l'habitatge més del 40 % de la seva renda disponible. Espanya {formatNumber(ue_hitos[0]?.es_sob, 1)} %, UE {formatNumber(ue_hitos[0]?.ue_sob, 1)} %.
- **No pot mantenir la casa calenta** a l'hivern. Espanya {formatNumber(ue_hitos[0]?.es_frio, 1)} %, UE {formatNumber(ue_hitos[0]?.ue_frio, 1)} %.

<LineChart
    data={ue_sob_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de la població"
    title="Sobrecàrrega del cost de l'habitatge (més del 40 % de la renda), % de la població"
/>

<LineChart
    data={ue_hac_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de la població"
    title="Amuntegament, % de la població"
/>

<LineChart
    data={ue_frio_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de la població"
    title="No pot mantenir l'habitatge a una temperatura adequada, % de la població"
/>

Els tres problemes es concentren en les persones amb rendes baixes (per sota del 60 % de la mediana):

<BarChart
    data={ue_pobreza}
    x=indicador
    y=valor_pct
    series=grupo
    type=grouped
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% de la població"
    title="Espanya: condicions de l'habitatge de tota la població i de la que és sota el llindar de pobresa (%, darrer any)"
/>

## Es construeixen tants habitatges com llars es formen?

Elaboració pròpia a partir de l'INE (llars) i del Ministeri d'Habitatge (habitatges acabats). Cada any es compara l'**augment net del nombre de llars** amb els **habitatges que s'acaben** (lliures i protegits). Si es formen més llars que habitatges nous, la diferència ha de sortir del parc que ja existia (habitatges buits o de segona residència que passen a ser principals) o del fet que més persones comparteixin habitatge.

Entre el {deficit_reciente[0]?.desde} i el {deficit_reciente[0]?.hasta} es van formar en termes nets **{formatNumber(deficit_reciente[0]?.hogares_netos, 0)} llars** i es van acabar **{formatNumber(deficit_reciente[0]?.viviendas_terminadas, 0)} habitatges**: {formatNumber(deficit_reciente[0]?.viviendas_por_hogar_nuevo, 2)} habitatges nous per cada llar nova. La diferència equival a {formatNumber(deficit_reciente[0]?.deficit_por_1000_hab, 1)} habitatges per cada 1.000 habitants. Entre el 2015 i el 2020 (amb una altra font de llars) va ser de {formatNumber(deficit_ech[0]?.deficit_por_1000_hab, 1)} per 1.000 habitants.

<BarChart
    data={hv_largo}
    x=anio
    y=por_1000
    series=serie
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="per 1.000 habitants"
    title="Llars netes creades i habitatges acabats cada any, per 1.000 habitants"
/>

Fins al 2020 les llars surten de l'Enquesta contínua de llars i des del 2021 de l'Estadística contínua de població de l'INE; entre totes dues hi ha un canvi de mètode, de manera que el salt del 2020 al 2021 es deu en part a la font i no només a l'arribada de població.

### Per província

Diferència acumulada entre llars creades i habitatges acabats el període {deficit_reciente[0]?.periodo}, per 1.000 habitants. En vermell, províncies on s'han format més llars que habitatges nous; en blau, on s'han acabat més habitatges que llars noves (o el nombre de llars ha baixat).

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE i Ministeri d'Habitatge (elaboració pròpia)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'deficit_por_1000_hab', title: 'Llars sense habitatge nou per 1.000 hab.', fmt: '0.0'},
        {id: 'hogares_netos', title: 'Llars netes creades', fmt: '#,##0'},
        {id: 'viviendas_terminadas', title: 'Habitatges acabats', fmt: '#,##0'},
        {id: 'vacias_por_hogar_nuevo', title: 'Buits (2021) per llar nova', fmt: '0.0'},
        {id: 'grupo', title: 'Grup'}
    ]}
/>

### Habitatges buits per cada llar nova

Per cada llar que s'ha format des del 2021, quants habitatges buits hi havia al Cens? A les deu províncies amb el lloguer més car (**tensionades**) n'hi havia {formatNumber(deficit_grupos_hitos[0]?.vac_tens, 1)} per llar nova; a les províncies de l'**interior** sense litoral, {formatNumber(deficit_grupos_hitos[0]?.vac_int, 1)}. Els habitatges buits abunden on es formen poques llars i escassegen on se'n formen moltes.

<DataTable data={deficit_grupos}>
    <Column id=grupo title="Grup de províncies" />
    <Column id=provincias title="Províncies" fmt='0' />
    <Column id=hogares_netos title="Llars netes creades" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Habitatges acabats" fmt='#,##0' />
    <Column id=deficit_por_1000_hab title="Diferència per 1.000 hab." fmt='0.0' />
    <Column id=viviendas_por_hogar_nuevo title="Habitatges nous per llar nova" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Buits (2021) per llar nova" fmt='0.0' />
</DataTable>

<DataTable data={deficit_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Província" />
    <Column id=grupo title="Grup" />
    <Column id=deficit_por_1000_hab title="Diferència per 1.000 hab." fmt='0.0' />
    <Column id=hogares_netos title="Llars netes" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Habitatges acabats" fmt='#,##0' />
    <Column id=viviendas_por_hogar_nuevo title="Habitatges nous per llar nova" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Buits (2021) per llar nova" fmt='0.0' />
    <Column id=alquiler_m2_mediana title="Lloguer €/m² (SERPAVI)" fmt='0.0' />
</DataTable>

<DataTable data={deficit_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=deficit_por_1000_hab title="Diferència per 1.000 hab." fmt='0.0' />
    <Column id=hogares_netos title="Llars netes" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Habitatges acabats" fmt='#,##0' />
    <Column id=viviendas_por_hogar_nuevo title="Habitatges nous per llar nova" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Buits (2021) per llar nova" fmt='0.0' />
</DataTable>

**Grups de províncies**: tensionades (Tensionada) són les deu amb el lloguer mitjà per metre quadrat més alt el darrer any del Sistema Estatal de Referència del Preu del Lloguer (habitatge col·lectiu; sense comptar Ceuta i Melilla); interior (Interior), les províncies sense litoral excepte Madrid; la resta (Resto), les altres. L'indicador no descompta els habitatges que s'enderroquen, els que canvien d'ús ni els que es rehabiliten, i no tots els habitatges buits del Cens estan disponibles (molts estan en ruïna o en pobles sense demanda). Mètode complet al repositori (docs/elaboracion-propia/parquevivienda.md).

Més sobre habitatge: [obra nova](/ca/vivienda/construccion), [preus](/ca/vivienda/precios), [lloguer](/ca/vivienda/alquiler), [habitatge públic](/ca/vivienda/vivienda-publica) i [habitatges turístics](/ca/economia/turismo).

---

**Fonts:**

- [Ministeri d'Habitatge i Agenda Urbana, butlletí estadístic: estimació del parc d'habitatges](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=33000000) (total, principals i no principals per comunitat i província, des del 2001; l'any t és el parc a 31 de desembre; el darrer any és provisional; Ceuta i Melilla vénen juntes i no tenen fila pròpia), [habitatges lliures acabats](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=32000000) i [qualificacions definitives d'habitatge protegit](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=31000000). Reutilització lliure citant la font.
- [INE, Cens de població i habitatges 2021](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176992&menu=resultados&idp=1254735572981): [habitatges segons el consum elèctric](https://www.ine.es/jaxi/Tabla.htm?tpx=59531) (Espanya, comunitats, províncies i municipis publicats; els petits l'INE els agrupa en «resta de la província»), [any de construcció](https://www.ine.es/jaxi/Tabla.htm?tpx=59521) i [règim de tinença](https://www.ine.es/jaxi/Tabla.htm?tpx=59523); [Cens del 2011, habitatges per tipus](https://www.ine.es/jaxiT3/Tabla.htm?t=3457).
- [INE, Enquesta de condicions de vida](https://www.ine.es/jaxiT3/Tabla.htm?t=9994): llars per règim de tinença per edat ([9994](https://www.ine.es/jaxiT3/Tabla.htm?t=9994)), nacionalitat ([9995](https://www.ine.es/jaxiT3/Tabla.htm?t=9995)) i comunitat ([76845](https://www.ine.es/jaxiT3/Tabla.htm?t=76845)).
- INE, llars: [Enquesta contínua de llars](https://www.ine.es/dynt3/inebase/index.htm?type=pcaxis&path=/t20/p274/serie/def/p03&file=pcaxis) (2014-2020, per província) i [Estadística contínua de població](https://www.ine.es/jaxiT3/Tabla.htm?t=60133) (des del 2021). Llicència de l'INE: reutilització lliure citant la font.
- Eurostat, EU-SILC: [ilc_lvho02](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho02/default/table) (tinença), [ilc_lvho05a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho05a/default/table) (amuntegament), [ilc_lvho07a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07a/default/table) (sobrecàrrega del cost) i [ilc_mdes01](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes01/default/table) (temperatura de l'habitatge). Llicència CC BY 4.0.
- Lloguer per metre quadrat per definir les províncies tensionades: [Ministeri d'Habitatge, SERPAVI](https://www.mivau.gob.es/vivienda/alquila-bien-es-tu-derecho/serpavi).
