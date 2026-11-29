---
title: Air quality
description: "Air pollution in Spain since 2001: nitrogen dioxide, particulate matter and ozone at every monitoring station, cities above today's limits and the 2030 limits, exposed population, attributable deaths per 100,000 people and emissions by sector, compared with Europe."
i18n_origen: 168869f5a798
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql ult
SELECT
    CAST(max(anio) AS INTEGER) AS anio,
    CAST(max(anio) FILTER (WHERE contaminante = 'PM2.5') AS INTEGER) AS anio_pm25
FROM mother.aire_espana_anual
```

```sql serie_no2_trafico
SELECT anio, media_ugm3, n_estaciones
FROM mother.aire_espana_anual
WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio >= 2001
ORDER BY anio
```

```sql serie_pm25_fondo
SELECT anio, media_ugm3, n_estaciones
FROM mother.aire_espana_anual
WHERE contaminante = 'PM2.5' AND grupo_estaciones = 'Fondo urbano' AND anio >= 2005
ORDER BY anio
```

```sql kpi_no2
SELECT
    CAST(anio AS INTEGER) AS anio,
    media_ugm3,
    n_estaciones,
    100 * (media_ugm3 / (SELECT media_ugm3 FROM mother.aire_espana_anual WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio = 2005) - 1) AS var_2005,
    (SELECT n_estaciones FROM mother.aire_espana_anual t WHERE t.contaminante = 'NO2' AND t.grupo_estaciones = 'Todas' AND t.anio = e.anio) AS n_estaciones_total
FROM mother.aire_espana_anual e
WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano'
ORDER BY anio DESC
LIMIT 1
```

```sql kpi_pm25
SELECT
    CAST(anio AS INTEGER) AS anio,
    media_ugm3,
    n_estaciones,
    100 * (media_ugm3 / (SELECT media_ugm3 FROM mother.aire_espana_anual WHERE contaminante = 'PM2.5' AND grupo_estaciones = 'Fondo urbano' AND anio = 2010) - 1) AS var_2010
FROM mother.aire_espana_anual
WHERE contaminante = 'PM2.5' AND grupo_estaciones = 'Fondo urbano'
ORDER BY anio DESC
LIMIT 1
```

```sql pob_umbral
SELECT anio, contaminante, umbral, poblacion_sobre_pct, poblacion_sobre, n_municipios_sobre, poblacion_cubierta_pct, estaciones_sobre_pct, n_estaciones_sobre, n_estaciones
FROM mother.aire_umbral_poblacion
WHERE anio >= 2005
ORDER BY anio
```

```sql kpi_pob
SELECT
    CAST(anio AS INTEGER) AS anio,
    max(poblacion_sobre_pct) FILTER (WHERE contaminante = 'PM2.5' AND umbral = 'Límite UE 2030') AS pm25_2030_pct,
    max(poblacion_sobre) FILTER (WHERE contaminante = 'PM2.5' AND umbral = 'Límite UE 2030') AS pm25_2030,
    max(poblacion_sobre_pct) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Límite UE 2030') AS no2_2030_pct,
    max(poblacion_sobre) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Límite UE 2030') AS no2_2030,
    max(poblacion_sobre_pct) FILTER (WHERE contaminante = 'PM2.5' AND umbral = 'Guía OMS 2021') AS pm25_oms_pct,
    max(poblacion_sobre_pct) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Guía OMS 2021') AS no2_oms_pct,
    max(poblacion_cubierta_pct) FILTER (WHERE contaminante = 'PM2.5' AND umbral = 'Guía OMS 2021') AS pm25_cubierta_pct,
    max(poblacion_cubierta_pct) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Guía OMS 2021') AS no2_cubierta_pct,
    max(poblacion_sobre_pct) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Límite vigente') AS no2_vig_pct,
    max(n_estaciones_sobre) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Límite vigente') AS no2_vig_est,
    max(n_estaciones_sobre) FILTER (WHERE contaminante = 'PM10' AND umbral = 'Límite vigente') AS pm10_vig_est,
    max(n_estaciones_sobre) FILTER (WHERE contaminante = 'PM2.5' AND umbral = 'Límite vigente') AS pm25_vig_est,
    max(n_estaciones_sobre) FILTER (WHERE contaminante = 'O3' AND umbral = 'Límite vigente') AS o3_vig_est,
    max(n_estaciones) FILTER (WHERE contaminante = 'O3' AND umbral = 'Límite vigente') AS o3_est
FROM mother.aire_umbral_poblacion
WHERE anio = (SELECT max(anio) FROM mother.aire_umbral_poblacion)
GROUP BY anio
```

```sql serie_pob_pm25
SELECT anio, poblacion_sobre_pct
FROM mother.aire_umbral_poblacion
WHERE contaminante = 'PM2.5' AND umbral = 'Límite UE 2030' AND anio >= 2005
ORDER BY anio
```

```sql salud_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    muertes,
    muertes_por_100k_hab,
    (SELECT muertes_por_100k_hab FROM mother.aire_salud_paises u WHERE u.cod_pais = 'EU27_2020' AND u.contaminante = 'PM2.5' AND u.anio = s.anio) AS ue_100k,
    (SELECT muertes FROM mother.aire_salud_paises u WHERE u.cod_pais = 'ES' AND u.contaminante = 'PM2.5' AND u.anio = 2005) AS muertes_2005
FROM mother.aire_salud_paises s
WHERE cod_pais = 'ES' AND contaminante = 'PM2.5'
ORDER BY anio DESC
LIMIT 1
```

```sql serie_salud_es
SELECT anio, muertes_por_100k_hab
FROM mother.aire_salud_paises
WHERE cod_pais = 'ES' AND contaminante = 'PM2.5'
ORDER BY anio
```

# 🌫️ Air quality in Spain

How much nitrogen dioxide (NO₂), particulate matter (PM10 and PM2.5) and ozone (O₃) people breathe in Spain, as measured by the regional and municipal monitoring networks ({kpi_no2[0]?.n_estaciones_total} NO₂ stations in {kpi_no2[0]?.anio}), whose validated data are compiled by the European Environment Agency (EEA). Three yardsticks are used: the **legal limits in force**, the **limits the EU will apply from 2030** (Directive 2024/2881, which halves or more than halves today's values for NO₂ and particulate matter) and the **World Health Organization's 2021 guidelines**. Health and emissions figures are given **per 100,000 people** and **per person**.

<Grid cols=4>
    <KpiCard
        title="NO₂ at traffic stations"
        value={kpi_no2[0]?.media_ugm3}
        formattedValue="{formatNumber(kpi_no2[0]?.media_ugm3, 1)} µg/m³"
        period="annual mean of {kpi_no2[0]?.n_estaciones} urban traffic stations in {kpi_no2[0]?.anio} · 2030 limit: 20"
        change={kpi_no2[0]?.var_2005?.toFixed(0)}
        changePeriod="vs 2005"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_no2_trafico.map(d => ({...d, y: d.media_ugm3}))}
    />
    <KpiCard
        title="PM2.5 in urban background"
        value={kpi_pm25[0]?.media_ugm3}
        formattedValue="{formatNumber(kpi_pm25[0]?.media_ugm3, 1)} µg/m³"
        period="annual mean of {kpi_pm25[0]?.n_estaciones} urban background stations in {kpi_pm25[0]?.anio} · 2030 limit: 10; WHO: 5"
        change={kpi_pm25[0]?.var_2010?.toFixed(0)}
        changePeriod="vs 2010"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_pm25_fondo.map(d => ({...d, y: d.media_ugm3}))}
    />
    <KpiCard
        title="Population with PM2.5 above the 2030 limit"
        value={kpi_pob[0]?.pm25_2030_pct}
        formattedValue="{formatNumber(kpi_pob[0]?.pm25_2030_pct, 1)} %"
        period="live in a municipality with at least one station above 10 µg/m³ in {kpi_pob[0]?.anio} ({formatNumber(kpi_pob[0]?.pm25_2030 / 1e6, 1)} million). SpainFacts calculation"
        direction="positive-down"
        source="EEA and INE"
        sparklineData={serie_pob_pm25.map(d => ({...d, y: d.poblacion_sobre_pct}))}
    />
    <KpiCard
        title="Deaths attributable to PM2.5"
        value={salud_es[0]?.muertes_por_100k_hab}
        formattedValue="{formatNumber(salud_es[0]?.muertes_por_100k_hab, 0)} per 100,000 people"
        period="{formatNumber(salud_es[0]?.muertes, 0)} deaths in {salud_es[0]?.anio} above the WHO guideline · EU-27: {formatNumber(salud_es[0]?.ue_100k, 0)}"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_salud_es.map(d => ({...d, y: d.muertes_por_100k_hab}))}
    />
</Grid>

## Has the air improved?

Annual mean of the stations of each type. **Traffic** stations sit next to busy streets; **background** stations measure the air most of the population breathes, away from any specific source. The network changes over time (there are more PM2.5 stations every year), so each point is the mean of the stations that measured that year. The EEA has no data for Spain for 2020: that year is missing from all station series.

```sql opciones_contaminante
SELECT * FROM (VALUES ('NO2', 'Dióxido de nitrógeno (NO₂)', 1), ('PM2.5', 'Partículas finas (PM2,5)', 2), ('PM10', 'Partículas (PM10)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_contaminante} name=contaminante value=contaminante label=nombre order=orden title="Pollutant" defaultValue="NO2" />

```sql evolucion
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, grupo_estaciones, media_ugm3, n_estaciones
FROM mother.aire_espana_anual
WHERE contaminante = '${inputs.contaminante.value}'
  AND grupo_estaciones IN ('Tráfico urbano', 'Fondo urbano', 'Fondo suburbano', 'Fondo rural', 'Industrial')
  AND anio >= 2001
  AND n_estaciones >= 3
ORDER BY anio, grupo_estaciones
```

```sql umbrales_sel
SELECT
    max(valor) FILTER (WHERE umbral = 'Límite vigente') AS vigente,
    max(valor) FILTER (WHERE umbral = 'Límite UE 2030') AS ue2030,
    max(valor) FILTER (WHERE umbral = 'Guía OMS 2021') AS oms
FROM (VALUES ('NO2', 'Límite vigente', 40), ('NO2', 'Límite UE 2030', 20), ('NO2', 'Guía OMS 2021', 10),
             ('PM10', 'Límite vigente', 40), ('PM10', 'Límite UE 2030', 20), ('PM10', 'Guía OMS 2021', 15),
             ('PM2.5', 'Límite vigente', 25), ('PM2.5', 'Límite UE 2030', 10), ('PM2.5', 'Guía OMS 2021', 5)) t(contaminante, umbral, valor)
WHERE contaminante = '${inputs.contaminante.value}'
```

<LineChart
    data={evolucion}
    x=año
    y=media_ugm3
    series=grupo_estaciones
    yFmt='0.0'
    yAxisTitle="µg/m³ (annual mean)"
    title="Annual mean concentration by station type"
    colorPalette={['#dc2626', '#2563eb', '#60a5fa', '#16a34a', '#a16207']}
>
    <ReferenceLine y={umbrales_sel[0]?.vigente} label="Limit in force" color="#6b7280" />
    <ReferenceLine y={umbrales_sel[0]?.ue2030} label="EU 2030 limit" color="#f97316" />
    <ReferenceLine y={umbrales_sel[0]?.oms} label="WHO 2021 guideline" color="#16a34a" />
</LineChart>

```sql bajada
SELECT
    max(media_ugm3) FILTER (WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio = 2005) AS no2_traf_2005,
    max(media_ugm3) FILTER (WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio = (SELECT max(anio) FROM mother.aire_espana_anual)) AS no2_traf_ult,
    max(media_ugm3) FILTER (WHERE contaminante = 'PM10' AND grupo_estaciones = 'Todas' AND anio = 2005) AS pm10_2005,
    max(media_ugm3) FILTER (WHERE contaminante = 'PM10' AND grupo_estaciones = 'Todas' AND anio = (SELECT max(anio) FROM mother.aire_espana_anual)) AS pm10_ult
FROM mother.aire_espana_anual
```

At urban traffic stations, NO₂ has fallen from an average of {formatNumber(bajada[0]?.no2_traf_2005, 1)} µg/m³ in 2005 to {formatNumber(bajada[0]?.no2_traf_ult, 1)} in {ult[0]?.anio}; PM10 across all stations, from {formatNumber(bajada[0]?.pm10_2005, 1)} to {formatNumber(bajada[0]?.pm10_ult, 1)} µg/m³. PM10 and PM2.5 in Spain include Saharan dust, which in some years and areas (the Canary Islands, the south-east) pushes the average up considerably.

## How many stations exceed the limits?

Share of stations whose annual mean exceeds each threshold. A station above the limit in force obliges the responsible authority to adopt an air quality plan; with the 2030 limits, the bar drops by half or more.

```sql estaciones_sobre
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, umbral, estaciones_sobre_pct, n_estaciones_sobre, n_estaciones
FROM mother.aire_umbral_poblacion
WHERE contaminante = '${inputs.contaminante.value}' AND anio >= 2001
ORDER BY anio, orden
```

<LineChart
    data={estaciones_sobre}
    x=año
    y=estaciones_sobre_pct
    series=umbral
    yFmt='0'
    yAxisTitle="% of stations"
    title="Stations above each threshold"
    colorPalette={['#16a34a', '#f97316', '#6b7280']}
/>

In {kpi_pob[0]?.anio}, {kpi_pob[0]?.no2_vig_est} stations exceeded the NO₂ limit in force, {kpi_pob[0]?.pm10_vig_est} the PM10 limit and {kpi_pob[0]?.pm25_vig_est} the PM2.5 limit. The problem that remains under current law is **ozone**: {kpi_pob[0]?.o3_vig_est} of {kpi_pob[0]?.o3_est} stations exceeded the target value (more than 25 days a year with a maximum 8-hour mean above 120 µg/m³, averaged over three years). Nobody emits ozone directly: it forms in sunlight from NO₂ and volatile organic compounds, and it is higher in summer and away from city centres.

```sql ozono
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, umbral, estaciones_sobre_pct
FROM mother.aire_umbral_poblacion
WHERE contaminante = 'O3'
ORDER BY anio, orden
```

<LineChart
    data={ozono}
    x=año
    y=estaciones_sobre_pct
    series=umbral
    yFmt='0'
    yAxisTitle="% of stations"
    title="Ozone: stations above the target value"
    colorPalette={['#f97316', '#6b7280']}
/>

## How many people live with air above the limits?

SpainFacts calculation: population of the municipalities with **at least one station** above each threshold, as a share of Spain's population (INE municipal register). It is an upper bound: not the whole municipality breathes what its worst station measures, and nothing is known about municipalities without stations (municipalities with an NO₂ station account for {formatNumber(kpi_pob[0]?.no2_cubierta_pct, 0)} % of the population and those with a PM2.5 station, {formatNumber(kpi_pob[0]?.pm25_cubierta_pct, 0)} %). The method is explained in the notes at the end.

```sql pob_sel
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, umbral, poblacion_sobre_pct, poblacion_sobre, n_municipios_sobre
FROM mother.aire_umbral_poblacion
WHERE contaminante = '${inputs.contaminante.value}' AND anio >= 2005
ORDER BY anio, orden
```

<LineChart
    data={pob_sel}
    x=año
    y=poblacion_sobre_pct
    series=umbral
    yFmt='0'
    yAxisTitle="% of Spain's population"
    title="Population in municipalities with at least one station above each threshold"
    colorPalette={['#16a34a', '#f97316', '#6b7280']}
/>

In {kpi_pob[0]?.anio}, {formatNumber(kpi_pob[0]?.no2_2030_pct, 1)} % of the population ({formatNumber(kpi_pob[0]?.no2_2030 / 1e6, 1)} million people) lived in a municipality with at least one station above the 2030 NO₂ limit and {formatNumber(kpi_pob[0]?.pm25_2030_pct, 1)} % in one above the PM2.5 limit. Against the WHO guidelines, the figures rise to {formatNumber(kpi_pob[0]?.no2_oms_pct, 0)} % and {formatNumber(kpi_pob[0]?.pm25_oms_pct, 0)} %: almost every municipality that measures PM2.5 is above the 5 µg/m³ recommended by the WHO.

## Station map

```sql opciones_mapa
SELECT * FROM (VALUES ('NO2', 'Dióxido de nitrógeno (NO₂)', 1), ('PM2.5', 'Partículas finas (PM2,5)', 2), ('PM10', 'Partículas (PM10)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_mapa} name=contaminante_mapa value=contaminante label=nombre order=orden title="Pollutant on the map" defaultValue="NO2" />

```sql mapa
-- Un punto de cada nivel primero (en orden) para fijar los colores de la leyenda;
-- luego el resto, de menos a más concentración para que las peores queden encima.
SELECT *
FROM (
    SELECT
        estacion, municipio, provincia, tipo_estacion, zona, lat, lon, media_ugm3,
        CAST(anio AS INTEGER) AS anio,
        CASE
            WHEN supera_limite_vigente THEN 'Por encima del límite vigente'
            WHEN supera_limite_2030 THEN 'Por encima del límite de 2030'
            WHEN supera_guia_oms THEN 'Por encima de la guía de la OMS'
            ELSE 'Dentro de la guía de la OMS'
        END AS nivel,
        CASE
            WHEN supera_limite_vigente THEN 4
            WHEN supera_limite_2030 THEN 3
            WHEN supera_guia_oms THEN 2
            ELSE 1
        END AS nivel_orden,
        row_number() OVER (PARTITION BY CASE WHEN supera_limite_vigente THEN 4 WHEN supera_limite_2030 THEN 3 WHEN supera_guia_oms THEN 2 ELSE 1 END ORDER BY media_ugm3 DESC) = 1 AS primera
    FROM mother.aire_estaciones_anual
    WHERE contaminante = '${inputs.contaminante_mapa.value}'
      AND media_ugm3 IS NOT NULL
      AND lat IS NOT NULL
      AND anio = (SELECT max(anio) FROM mother.aire_estaciones_anual WHERE contaminante = '${inputs.contaminante_mapa.value}')
)
ORDER BY primera DESC, CASE WHEN primera THEN nivel_orden END, media_ugm3
```

```sql colores_mapa
SELECT DISTINCT nivel, nivel_orden,
    CASE nivel_orden WHEN 1 THEN '#16a34a' WHEN 2 THEN '#facc15' WHEN 3 THEN '#f97316' ELSE '#991b1b' END AS color
FROM ${mapa}
ORDER BY nivel_orden
```

<MapaEspana
    data={mapa}
    lat=lat
    long=lon
    value=nivel
    legendType=categorical
    colorPalette={colores_mapa?.length ? colores_mapa.map(d => d.color) : ['#16a34a', '#facc15', '#f97316', '#991b1b']}
    maxSize={6}
    opacity={0.85}
    pointName=estacion
    height={600}
    tooltip={[
        {id: 'estacion', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'municipio', title: 'Municipality'},
        {id: 'tipo_estacion', title: 'Type'},
        {id: 'zona', title: 'Area'},
        {id: 'media_ugm3', title: 'Annual mean (µg/m³)', fmt: 'num1'},
        {id: 'anio', title: 'Year', fmt: '0'}
    ]}
/>

<p class="text-xs text-gray-500">Each dot is a station with its annual mean for the latest year with data. Green: below the WHO guideline; yellow: between the WHO guideline and the 2030 limit; orange: between the 2030 limit and the limit in force; maroon: above the limit in force.</p>

## The big cities

Municipalities of more than 100,000 inhabitants with stations, in the latest year with data: the mean of their stations and their **worst station**, which is the one that counts for legal compliance (the limit applies at every monitoring point).

```sql ciudades
SELECT
    n.municipio,
    n.provincia,
    n.poblacion,
    n.n_estaciones AS est_no2,
    n.media_ugm3 AS no2_media,
    n.max_ugm3 AS no2_peor,
    n.estacion_peor AS no2_estacion_peor,
    p.media_ugm3 AS pm25_media,
    p.max_ugm3 AS pm25_peor,
    p.estacion_peor AS pm25_estacion_peor,
    CAST(n.anio AS INTEGER) AS anio
FROM mother.aire_municipios n
LEFT JOIN mother.aire_municipios p
    ON p.cod_mun = n.cod_mun AND p.anio = n.anio AND p.contaminante = 'PM2.5'
WHERE n.contaminante = 'NO2'
  AND n.anio = (SELECT max(anio) FROM mother.aire_municipios)
  AND n.poblacion >= 100000
ORDER BY n.max_ugm3 DESC
```

<DataTable data={ciudades} search=true rows=15>
    <Column id=municipio title="Municipality" />
    <Column id=provincia title="Province" />
    <Column id=no2_peor title="NO₂ worst station" fmt="num1" contentType=colorscale colorScale={['#dcfce7', '#fef08a', '#dc2626']} colorMin={5} colorMax={40} />
    <Column id=no2_estacion_peor title="Station" />
    <Column id=no2_media title="NO₂ mean" fmt="num1" />
    <Column id=pm25_peor title="PM2.5 worst station" fmt="num1" contentType=colorscale colorScale={['#dcfce7', '#fef08a', '#dc2626']} colorMin={3} colorMax={20} />
    <Column id=pm25_media title="PM2.5 mean" fmt="num1" />
    <Column id=est_no2 title="NO₂ stations" fmt="num0" />
    <Column id=poblacion title="Population" fmt="num0" />
</DataTable>

### Madrid and Barcelona: the traffic stations

```sql mad_bcn
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año,
    municipio,
    round(avg(media_ugm3), 1) AS media_trafico,
    max(media_ugm3) AS peor_trafico
FROM mother.aire_estaciones_anual
WHERE cod_mun IN ('28079', '08019') AND contaminante = 'NO2' AND tipo_estacion = 'Tráfico' AND anio >= 2001
GROUP BY anio, municipio
ORDER BY anio, municipio
```

```sql mad_bcn_ult
SELECT
    municipio,
    CAST(max(anio) AS INTEGER) AS anio,
    arg_max(peor, anio) AS peor,
    max(peor) FILTER (WHERE anio = 2010) AS peor_2010
FROM (
    SELECT anio, municipio, max(media_ugm3) AS peor
    FROM mother.aire_estaciones_anual
    WHERE cod_mun IN ('28079', '08019') AND contaminante = 'NO2' AND tipo_estacion = 'Tráfico'
    GROUP BY anio, municipio
)
GROUP BY municipio
ORDER BY municipio
```

The two most populous cities exceeded the annual NO₂ limit (40 µg/m³) at their traffic stations for two decades, which led the European Commission to take Spain to the EU Court of Justice (judgment of 22 December 2022, case C-125/20). The worst traffic station in {mad_bcn_ult[0]?.municipio} recorded {formatNumber(mad_bcn_ult[0]?.peor_2010, 0)} µg/m³ in 2010 and {formatNumber(mad_bcn_ult[0]?.peor, 0)} in {mad_bcn_ult[0]?.anio}; the one in {mad_bcn_ult[1]?.municipio}, {formatNumber(mad_bcn_ult[1]?.peor_2010, 0)} and {formatNumber(mad_bcn_ult[1]?.peor, 0)}.

<LineChart
    data={mad_bcn}
    x=año
    y=peor_trafico
    series=municipio
    yFmt='0'
    yAxisTitle="µg/m³ (annual mean)"
    title="NO₂ at the worst traffic station in Madrid and Barcelona"
    colorPalette={['#2563eb', '#dc2626']}
>
    <ReferenceLine y=40 label="Limit in force" color="#6b7280" />
    <ReferenceLine y=20 label="EU 2030 limit" color="#f97316" />
</LineChart>

## When will each city meet the 2030 limit?

SpainFacts calculation, an **approximation**: a trend line is fitted to each municipality's worst station over the last ten years to find the year in which it would fall below the 2030 limit (NO₂ 20 µg/m³, PM2.5 10 µg/m³). The "years of delay" are the difference from 2030 (negative: it would get there earlier). Concentrations do not fall in a straight line: they depend on each year's weather and on policy (low-emission zones, renewal of the car fleet), so this indicates the pace, not a forecast.

```sql retraso_resumen
SELECT
    contaminante,
    count(*) AS municipios,
    count(*) FILTER (WHERE situacion = 'Ya cumple') AS ya_cumple,
    count(*) FILTER (WHERE situacion = 'Cumpliría a tiempo') AS a_tiempo,
    count(*) FILTER (WHERE situacion = 'Llegaría tarde') AS tarde,
    count(*) FILTER (WHERE situacion IN ('Sin tendencia a la baja', 'Sin serie suficiente')) AS sin_tendencia
FROM mother.aire_ciudades_retraso
WHERE poblacion >= 100000
GROUP BY contaminante
ORDER BY contaminante
```

Of the {retraso_resumen[0]?.municipios} municipalities of more than 100,000 inhabitants that measure NO₂, {retraso_resumen[0]?.ya_cumple} are already below the 2030 limit at all their stations, {retraso_resumen[0]?.a_tiempo} would make it in time at their current pace and {retraso_resumen[0]?.tarde} would be late. For PM2.5 ({retraso_resumen[1]?.municipios} municipalities), {retraso_resumen[1]?.ya_cumple} already comply, {retraso_resumen[1]?.a_tiempo} would make it in time, {retraso_resumen[1]?.tarde} would be late and {retraso_resumen[1]?.sin_tendencia} show no clear downward trend or have too short a series.

```sql retraso
SELECT
    municipio,
    provincia,
    contaminante,
    valor_ultimo,
    estacion_peor,
    CAST(anio_ultimo AS INTEGER) AS anio_ultimo,
    pendiente_anual,
    anio_cumple,
    retraso_anios,
    situacion,
    poblacion
FROM mother.aire_ciudades_retraso
WHERE poblacion >= 100000
ORDER BY contaminante, CASE situacion WHEN 'Llegaría tarde' THEN 1 WHEN 'Sin tendencia a la baja' THEN 2 WHEN 'Sin serie suficiente' THEN 3 WHEN 'Cumpliría a tiempo' THEN 4 ELSE 5 END, retraso_anios DESC NULLS LAST, valor_ultimo DESC
```

<DataTable data={retraso} search=true rows=15>
    <Column id=municipio title="Municipality" />
    <Column id=contaminante title="Pollutant" />
    <Column id=valor_ultimo title="Worst station (µg/m³)" fmt="num1" />
    <Column id=estacion_peor title="Station" />
    <Column id=pendiente_anual title="Trend (µg/m³ per year)" fmt="num2" />
    <Column id=anio_cumple title="Year it would comply" fmt="0" />
    <Column id=retraso_anios title="Years of delay" fmt="num0" contentType=delta downIsGood=true />
    <Column id=situacion title="Status" />
</DataTable>

## Spain compared with Europe

The comparison between countries uses the **population-weighted mean concentration** that the EEA calculates from its maps (stations and models): what the average inhabitant breathes, not what a single station measures.

```sql paises_serie
SELECT anio, pais, conc_ponderada_ugm3
FROM mother.aire_salud_paises
WHERE contaminante = 'PM2.5' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

<LineChart
    data={paises_serie}
    x=anio
    y=conc_ponderada_ugm3
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="µg/m³ weighted by population"
    title="PM2.5: population-weighted mean concentration"
>
    <ReferenceLine y=10 label="EU 2030 limit" color="#f97316" />
    <ReferenceLine y=5 label="WHO 2021 guideline" color="#16a34a" />
</LineChart>

```sql paises_no2
SELECT anio, pais, conc_ponderada_ugm3
FROM mother.aire_salud_paises
WHERE contaminante = 'NO2' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

<LineChart
    data={paises_no2}
    x=anio
    y=conc_ponderada_ugm3
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="µg/m³ weighted by population"
    title="NO₂: population-weighted mean concentration"
/>

```sql ciudades_ue
-- Capitales europeas y las cinco ciudades españolas más pobladas, último año
SELECT
    ciudad || CASE WHEN NOT es_espana THEN ' (' || pais || ')' ELSE '' END AS ciudad,
    conc_ponderada_ugm3,
    CASE WHEN es_espana THEN 'España' ELSE 'Otras capitales europeas' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.aire_ciudades_europa
WHERE contaminante = '${inputs.contaminante_ue.value}'
  AND anio = (SELECT max(anio) FROM mother.aire_ciudades_europa)
  AND (es_capital OR cod_mun IN ('28079', '08019', '46250', '41091', '50297'))
ORDER BY conc_ponderada_ugm3 DESC
```

```sql opciones_ue
SELECT * FROM (VALUES ('PM2.5', 'Partículas finas (PM2,5)', 1), ('NO2', 'Dióxido de nitrógeno (NO₂)', 2)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_ue} name=contaminante_ue value=contaminante label=nombre order=orden title="Pollutant" defaultValue="PM2.5" />

<BarChart
    data={ciudades_ue}
    x=ciudad
    y=conc_ponderada_ugm3
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="µg/m³ weighted by population"
    title="Big Spanish cities and European capitals in {ciudades_ue[0]?.anio}"
    colorPalette={['#dc2626', '#94a3b8']}
/>

## Health: deaths attributable to air pollution

The EEA estimates how many deaths can be attributed to breathing PM2.5 and NO₂ above the WHO guidelines (long-term exposure, people aged 30 or over) and to ozone peaks. These are statistical estimates with a wide confidence interval, not deaths certified as due to that cause, and they **cannot be added up** across pollutants because they partly overlap.

```sql salud_serie
SELECT anio, pais, muertes_por_100k_hab
FROM mother.aire_salud_paises
WHERE contaminante = '${inputs.contaminante_salud.value}' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql opciones_salud
SELECT * FROM (VALUES ('PM2.5', 'Partículas finas (PM2,5)', 1), ('NO2', 'Dióxido de nitrógeno (NO₂)', 2), ('O3', 'Ozono (O₃)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_salud} name=contaminante_salud value=contaminante label=nombre order=orden title="Pollutant" defaultValue="PM2.5" />

<LineChart
    data={salud_serie}
    x=anio
    y=muertes_por_100k_hab
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="deaths per 100,000 people"
    title="Attributable deaths per 100,000 people"
/>

```sql salud_resumen
SELECT
    CAST(anio AS INTEGER) AS anio,
    max(muertes) FILTER (WHERE contaminante = 'PM2.5') AS pm25,
    max(muertes_min) FILTER (WHERE contaminante = 'PM2.5') AS pm25_min,
    max(muertes_max) FILTER (WHERE contaminante = 'PM2.5') AS pm25_max,
    max(muertes) FILTER (WHERE contaminante = 'NO2') AS no2,
    max(muertes) FILTER (WHERE contaminante = 'O3') AS o3
FROM mother.aire_salud_paises
WHERE cod_pais = 'ES'
GROUP BY anio
ORDER BY anio DESC
LIMIT 1
```

In {salud_resumen[0]?.anio}, the EEA attributes {formatNumber(salud_resumen[0]?.pm25, 0)} deaths in Spain to PM2.5 (between {formatNumber(salud_resumen[0]?.pm25_min, 0)} and {formatNumber(salud_resumen[0]?.pm25_max, 0)}), compared with {formatNumber(salud_es[0]?.muertes_2005, 0)} in 2005; {formatNumber(salud_resumen[0]?.no2, 0)} to NO₂ and {formatNumber(salud_resumen[0]?.o3, 0)} to ozone.

```sql provincias_salud
SELECT cod_prov, provincia, muertes_por_100k_hab, muertes, conc_ponderada_ugm3, CAST(anio AS INTEGER) AS anio
FROM mother.aire_salud_provincias
WHERE contaminante = '${inputs.contaminante_salud.value}'
  AND anio = (SELECT max(anio) FROM mother.aire_salud_provincias)
ORDER BY muertes_por_100k_hab DESC
```

<MapaEspana
    data={provincias_salud}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="muertes_por_100k_hab"
    valueFmt="num0"
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={460}
    title="Attributable deaths per 100,000 people in {provincias_salud[0]?.anio}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'muertes_por_100k_hab', title: 'Per 100,000 people', fmt: 'num0'},
        {id: 'muertes', title: 'Attributable deaths', fmt: 'num0'},
        {id: 'conc_ponderada_ugm3', title: 'Weighted concentration (µg/m³)', fmt: 'num1'}
    ]}
/>

<p class="text-xs text-gray-500">The EEA gives no provincial data for the Canary Islands. For ozone, exposure is measured with the SOMO35 indicator and is not shown in the tooltip.</p>

## Who pollutes? Emissions by sector

Tonnes of each pollutant emitted into the air in Spain, in **kilograms per person**, according to the inventory the Ministry for the Ecological Transition reports to the EU. Nitrogen oxides (NOx) come mostly from road traffic; ammonia (NH₃), from livestock and fertilisers; sulphur oxides (SOx), from coal power plants and refineries; non-methane volatile organic compounds (NMVOC), from solvents and paints. All of them help form particulate matter and ozone.

```sql opciones_emis
SELECT DISTINCT cod_contaminante, contaminante,
    CASE cod_contaminante WHEN 'NOX' THEN 1 WHEN 'PM2_5' THEN 2 WHEN 'NH3' THEN 3 WHEN 'SOX' THEN 4 ELSE 5 END AS orden
FROM mother.aire_emisiones_sectores
ORDER BY orden
```

<Dropdown data={opciones_emis} name=emis value=cod_contaminante label=contaminante order=orden title="Pollutant" defaultValue="NOX" />

```sql emis_sectores
SELECT anio, sector, kg_hab
FROM mother.aire_emisiones_sectores
WHERE cod_contaminante = '${inputs.emis.value}' AND anio >= 1990
ORDER BY anio, sector
```

<AreaChart
    data={emis_sectores}
    x=anio
    y=kg_hab
    series=sector
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="kg per person"
    title="Emissions by sector (kg per person)"
/>

### Emission ceilings: does Spain comply?

The National Emission Ceilings Directive (2016/2284) requires Spain to cut each pollutant by a fixed percentage from 2005 levels, every year from 2020 and by more from 2030.

```sql techos
SELECT
    contaminante,
    CAST(anio AS INTEGER) AS anio,
    kg_hab,
    var_2005_pct / 100.0 AS var_2005,
    compromiso_2020_pct / 100.0 AS compromiso_2020,
    compromiso_2030_pct / 100.0 AS compromiso_2030,
    CASE WHEN var_2005_pct <= compromiso_2030_pct THEN 'Ya cumple el de 2030'
         WHEN var_2005_pct <= compromiso_2020_pct THEN 'Cumple el de 2020; no aún el de 2030'
         ELSE 'No cumple el de 2020' END AS situacion
FROM mother.aire_emisiones_paises
WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM mother.aire_emisiones_paises WHERE cod_pais = 'ES')
ORDER BY var_2005_pct
```

<DataTable data={techos} search=false rows=10>
    <Column id=contaminante title="Pollutant" />
    <Column id=kg_hab title="kg/hab" fmt="num1" />
    <Column id=var_2005 title="Change since 2005" fmt="pct0" contentType=delta downIsGood=true />
    <Column id=compromiso_2020 title="Required 2020-2029" fmt="pct0" />
    <Column id=compromiso_2030 title="Required from 2030" fmt="pct0" />
    <Column id=situacion title="Status" />
</DataTable>

```sql emis_paises
SELECT anio, pais, kg_hab
FROM mother.aire_emisiones_paises
WHERE cod_contaminante = '${inputs.emis.value}' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND anio >= 1990
ORDER BY anio, pais
```

<LineChart
    data={emis_paises}
    x=anio
    y=kg_hab
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="kg per person"
    title="Emissions per person: Spain and Europe"
/>

Related: [greenhouse gas emissions](/en/energia-clima/emisiones), [electricity mix](/en/energia-clima/mix-electrico) and [mobility](/en/movilidad).

---

## Sources and notes

- **Annual statistics by station**: European Environment Agency (EEA), [air quality statistics service (AQ e-Reporting)](https://air.discomap.eea.europa.eu/arcgis/rest/services/AirQuality/AQ_Statistics_WM/MapServer), calculated by the EEA from the validated data reported by the Ministry for the Ecological Transition and the regional and municipal networks (from 2015), and [AirBase](https://air.discomap.eea.europa.eu/arcgis/rest/services/Airbase), the earlier European database (up to 2014). Only years with at least 75 % valid data. The EEA publishes no data for Spain for 2020. EEA viewer: [Air Quality Statistics](https://www.eea.europa.eu/data-and-maps/dashboards/air-quality-statistics). Licence CC BY 4.0.
- **Municipality of each station**: the first five digits of its national code are the municipality's INE code. **Population**: INE continuous municipal register.
- **Thresholds**: limit values of Directive 2008/50/EC ([Real Decreto 102/2011](https://www.boe.es/eli/es/rd/2011/01/28/102/con)), of [Directive (EU) 2024/2881](https://eur-lex.europa.eu/eli/dir/2024/2881/oj) for 2030 and the [2021 WHO guidelines](https://www.who.int/publications/i/item/9789240034228).
- **Health**: EEA, [burden of disease from air pollution](https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.countries_and_nuts) by country and NUTS3 region and [by city](https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.cities), baseline scenario of the 2021 WHO guidelines; report [Harm to human health from air pollution](https://www.eea.europa.eu/en/analysis/publications/harm-to-human-health-from-air-pollution). Rates per 100,000 people use Eurostat population (countries) and INE population (provinces).
- **Emissions**: Eurostat [env_air_emis](https://ec.europa.eu/eurostat/databrowser/view/env_air_emis/default/table) (MITECO air pollutant inventory). Reduction commitments: [Directiva (UE) 2016/2284](https://eur-lex.europa.eu/eli/dir/2016/2284/oj) y [Real Decreto 818/2018](https://www.boe.es/eli/es/rd/2018/07/06/818).
- **SpainFacts calculation**: population in municipalities above each threshold and each city's years of delay with respect to the 2030 limit; method, exclusions and limitations in `docs/elaboracion-propia/aire.md`.

<LastRefreshed prefix="Last data sync" />
