---
title: Calidad del aire
description: "Contaminación del aire en España desde 2001: dióxido de nitrógeno, partículas y ozono en cada estación de medida, ciudades que superan los límites de hoy y los de 2030, población expuesta, muertes atribuibles por 100.000 habitantes y emisiones por sector, comparado con Europa."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# 🌫️ Calidad del aire en España

Cuánto dióxido de nitrógeno (NO₂), partículas (PM10 y PM2,5) y ozono (O₃) se respira en España, medido en las estaciones de las redes autonómicas y municipales ({kpi_no2[0]?.n_estaciones_total} de NO₂ en {kpi_no2[0]?.anio}), cuyos datos validados recopila la Agencia Europea de Medio Ambiente (EEA). Se compara con tres varas de medir: los **límites legales vigentes**, los **límites que la UE aplicará desde 2030** (Directiva 2024/2881, que reduce a la mitad o menos los valores actuales de NO₂ y partículas) y las **guías de la Organización Mundial de la Salud de 2021**. Las cifras de salud y de emisiones van **por 100.000 habitantes** y **por habitante**.

<Grid cols=4>
    <KpiCard
        title="NO₂ en estaciones de tráfico"
        value={kpi_no2[0]?.media_ugm3}
        formattedValue="{formatNumber(kpi_no2[0]?.media_ugm3, 1)} µg/m³"
        period="media anual de {kpi_no2[0]?.n_estaciones} estaciones urbanas de tráfico en {kpi_no2[0]?.anio} · límite 2030: 20"
        change={kpi_no2[0]?.var_2005?.toFixed(0)}
        changePeriod="frente a 2005"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_no2_trafico.map(d => ({...d, y: d.media_ugm3}))}
    />
    <KpiCard
        title="PM2,5 en el fondo urbano"
        value={kpi_pm25[0]?.media_ugm3}
        formattedValue="{formatNumber(kpi_pm25[0]?.media_ugm3, 1)} µg/m³"
        period="media anual de {kpi_pm25[0]?.n_estaciones} estaciones urbanas de fondo en {kpi_pm25[0]?.anio} · límite 2030: 10; OMS: 5"
        change={kpi_pm25[0]?.var_2010?.toFixed(0)}
        changePeriod="frente a 2010"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_pm25_fondo.map(d => ({...d, y: d.media_ugm3}))}
    />
    <KpiCard
        title="Población con PM2,5 por encima del límite de 2030"
        value={kpi_pob[0]?.pm25_2030_pct}
        formattedValue="{formatNumber(kpi_pob[0]?.pm25_2030_pct, 1)} %"
        period="vive en un municipio con alguna estación por encima de 10 µg/m³ en {kpi_pob[0]?.anio} ({formatNumber(kpi_pob[0]?.pm25_2030 / 1e6, 1)} millones). Elaboración propia"
        direction="positive-down"
        source="EEA e INE"
        sparklineData={serie_pob_pm25.map(d => ({...d, y: d.poblacion_sobre_pct}))}
    />
    <KpiCard
        title="Muertes atribuibles a las PM2,5"
        value={salud_es[0]?.muertes_por_100k_hab}
        formattedValue="{formatNumber(salud_es[0]?.muertes_por_100k_hab, 0)} por 100.000 hab."
        period="{formatNumber(salud_es[0]?.muertes, 0)} muertes en {salud_es[0]?.anio} por encima de la guía de la OMS · UE-27: {formatNumber(salud_es[0]?.ue_100k, 0)}"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_salud_es.map(d => ({...d, y: d.muertes_por_100k_hab}))}
    />
</Grid>

## ¿Ha mejorado el aire?

Media anual de las estaciones de cada tipo. Las de **tráfico** están junto a calles con mucha circulación; las de **fondo** miden el aire que respira la mayoría de la población, lejos de una fuente concreta. La red cambia con los años (hay más estaciones de PM2,5 cada año), así que cada punto es la media de las estaciones que midieron ese año. La EEA no tiene datos de España de 2020: ese año falta en todas las series de estaciones.

```sql opciones_contaminante
SELECT * FROM (VALUES ('NO2', 'Dióxido de nitrógeno (NO₂)', 1), ('PM2.5', 'Partículas finas (PM2,5)', 2), ('PM10', 'Partículas (PM10)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_contaminante} name=contaminante value=contaminante label=nombre order=orden title="Contaminante" defaultValue="NO2" />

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
    yAxisTitle="µg/m³ (media anual)"
    title="Concentración media anual por tipo de estación"
    colorPalette={['#dc2626', '#2563eb', '#60a5fa', '#16a34a', '#a16207']}
>
    <ReferenceLine y={umbrales_sel[0]?.vigente} label="Límite vigente" color="#6b7280" />
    <ReferenceLine y={umbrales_sel[0]?.ue2030} label="Límite UE 2030" color="#f97316" />
    <ReferenceLine y={umbrales_sel[0]?.oms} label="Guía OMS 2021" color="#16a34a" />
</LineChart>

```sql bajada
SELECT
    max(media_ugm3) FILTER (WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio = 2005) AS no2_traf_2005,
    max(media_ugm3) FILTER (WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio = (SELECT max(anio) FROM mother.aire_espana_anual)) AS no2_traf_ult,
    max(media_ugm3) FILTER (WHERE contaminante = 'PM10' AND grupo_estaciones = 'Todas' AND anio = 2005) AS pm10_2005,
    max(media_ugm3) FILTER (WHERE contaminante = 'PM10' AND grupo_estaciones = 'Todas' AND anio = (SELECT max(anio) FROM mother.aire_espana_anual)) AS pm10_ult
FROM mother.aire_espana_anual
```

En las estaciones urbanas de tráfico, el NO₂ ha pasado de {formatNumber(bajada[0]?.no2_traf_2005, 1)} µg/m³ de media en 2005 a {formatNumber(bajada[0]?.no2_traf_ult, 1)} en {ult[0]?.anio}; las PM10 del conjunto de estaciones, de {formatNumber(bajada[0]?.pm10_2005, 1)} a {formatNumber(bajada[0]?.pm10_ult, 1)} µg/m³. Las PM10 y PM2,5 de España incluyen polvo del Sáhara, que en algunos años y zonas (Canarias, el sureste) sube mucho la media.

## ¿Cuántas estaciones superan los límites?

Porcentaje de estaciones cuya media anual supera cada umbral. Una estación por encima del límite vigente obliga a la administración responsable a aprobar un plan de calidad del aire; con los límites de 2030, el listón baja a la mitad o más.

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
    yAxisTitle="% de estaciones"
    title="Estaciones por encima de cada umbral"
    colorPalette={['#16a34a', '#f97316', '#6b7280']}
/>

En {kpi_pob[0]?.anio}, {kpi_pob[0]?.no2_vig_est} estaciones superaron el límite vigente de NO₂, {kpi_pob[0]?.pm10_vig_est} el de PM10 y {kpi_pob[0]?.pm25_vig_est} el de PM2,5. El problema que queda con la ley actual es el **ozono**: {kpi_pob[0]?.o3_vig_est} de {kpi_pob[0]?.o3_est} estaciones superaron el valor objetivo (más de 25 días al año con un máximo octohorario por encima de 120 µg/m³, de media en tres años). El ozono no lo emite nadie directamente: se forma con el sol a partir del NO₂ y de compuestos orgánicos volátiles, y es mayor en verano y lejos de los centros urbanos.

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
    yAxisTitle="% de estaciones"
    title="Ozono: estaciones por encima del valor objetivo"
    colorPalette={['#f97316', '#6b7280']}
/>

## ¿Cuánta gente vive con aire por encima de los límites?

Elaboración propia: población de los municipios con **al menos una estación** por encima de cada umbral, en porcentaje de la población de España (padrón del INE). Es una cota: no todo el municipio respira lo que mide su peor estación, y en los municipios sin estaciones no se sabe (los municipios con estación de NO₂ suman el {formatNumber(kpi_pob[0]?.no2_cubierta_pct, 0)} % de la población y los de PM2,5, el {formatNumber(kpi_pob[0]?.pm25_cubierta_pct, 0)} %). El método está explicado en las notas del final.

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
    yAxisTitle="% de la población de España"
    title="Población en municipios con alguna estación por encima de cada umbral"
    colorPalette={['#16a34a', '#f97316', '#6b7280']}
/>

En {kpi_pob[0]?.anio}, el {formatNumber(kpi_pob[0]?.no2_2030_pct, 1)} % de la población ({formatNumber(kpi_pob[0]?.no2_2030 / 1e6, 1)} millones de personas) vivía en un municipio con alguna estación por encima del límite de NO₂ de 2030 y el {formatNumber(kpi_pob[0]?.pm25_2030_pct, 1)} % en uno por encima del de PM2,5. Con las guías de la OMS, las cifras suben al {formatNumber(kpi_pob[0]?.no2_oms_pct, 0)} % y al {formatNumber(kpi_pob[0]?.pm25_oms_pct, 0)} %: casi todos los municipios que miden PM2,5 superan los 5 µg/m³ que recomienda la OMS.

## Mapa de estaciones

```sql opciones_mapa
SELECT * FROM (VALUES ('NO2', 'Dióxido de nitrógeno (NO₂)', 1), ('PM2.5', 'Partículas finas (PM2,5)', 2), ('PM10', 'Partículas (PM10)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_mapa} name=contaminante_mapa value=contaminante label=nombre order=orden title="Contaminante del mapa" defaultValue="NO2" />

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
        {id: 'municipio', title: 'Municipio'},
        {id: 'tipo_estacion', title: 'Tipo'},
        {id: 'zona', title: 'Zona'},
        {id: 'media_ugm3', title: 'Media anual (µg/m³)', fmt: 'num1'},
        {id: 'anio', title: 'Año', fmt: '0'}
    ]}
/>

<p class="text-xs text-gray-500">Cada punto es una estación con su media anual del último año con datos. Verde: por debajo de la guía de la OMS; amarillo: entre la guía de la OMS y el límite de 2030; naranja: entre el límite de 2030 y el vigente; granate: por encima del límite vigente.</p>

## Las grandes ciudades

Municipios de más de 100.000 habitantes con estaciones, en el último año con datos: media de sus estaciones y su **peor estación**, que es la que cuenta para cumplir la ley (el límite se aplica en cada punto de medida).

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
    <Column id=municipio title="Municipio" />
    <Column id=provincia title="Provincia" />
    <Column id=no2_peor title="NO₂ peor estación" fmt="num1" contentType=colorscale colorScale={['#dcfce7', '#fef08a', '#dc2626']} colorMin={5} colorMax={40} />
    <Column id=no2_estacion_peor title="Estación" />
    <Column id=no2_media title="NO₂ media" fmt="num1" />
    <Column id=pm25_peor title="PM2,5 peor estación" fmt="num1" contentType=colorscale colorScale={['#dcfce7', '#fef08a', '#dc2626']} colorMin={3} colorMax={20} />
    <Column id=pm25_media title="PM2,5 media" fmt="num1" />
    <Column id=est_no2 title="Estaciones NO₂" fmt="num0" />
    <Column id=poblacion title="Población" fmt="num0" />
</DataTable>

### Madrid y Barcelona: las estaciones de tráfico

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

Las dos ciudades más pobladas superaron el límite anual de NO₂ (40 µg/m³) en sus estaciones de tráfico durante dos decenios, lo que llevó a la Comisión Europea a denunciar a España ante el Tribunal de Justicia de la UE (sentencia de 22 de diciembre de 2022, asunto C-125/20). La peor estación de tráfico de {mad_bcn_ult[0]?.municipio} marcó {formatNumber(mad_bcn_ult[0]?.peor_2010, 0)} µg/m³ en 2010 y {formatNumber(mad_bcn_ult[0]?.peor, 0)} en {mad_bcn_ult[0]?.anio}; la de {mad_bcn_ult[1]?.municipio}, {formatNumber(mad_bcn_ult[1]?.peor_2010, 0)} y {formatNumber(mad_bcn_ult[1]?.peor, 0)}.

<LineChart
    data={mad_bcn}
    x=año
    y=peor_trafico
    series=municipio
    yFmt='0'
    yAxisTitle="µg/m³ (media anual)"
    title="NO₂ en la peor estación de tráfico de Madrid y Barcelona"
    colorPalette={['#2563eb', '#dc2626']}
>
    <ReferenceLine y=40 label="Límite vigente" color="#6b7280" />
    <ReferenceLine y=20 label="Límite UE 2030" color="#f97316" />
</LineChart>

## ¿Cuándo cumplirá cada ciudad el límite de 2030?

Elaboración propia, **aproximación**: se traza la recta de tendencia de la peor estación de cada municipio en los últimos diez años y se calcula en qué año bajaría del límite de 2030 (NO₂ 20 µg/m³, PM2,5 10 µg/m³). Los «años de retraso» son la diferencia con 2030 (negativos: llegaría antes). Las concentraciones no bajan en línea recta: dependen del tiempo de cada año y de las medidas (zonas de bajas emisiones, renovación del parque de coches), así que es una indicación de ritmo, no una previsión.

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

De los {retraso_resumen[0]?.municipios} municipios de más de 100.000 habitantes que miden NO₂, {retraso_resumen[0]?.ya_cumple} ya están por debajo del límite de 2030 en todas sus estaciones, {retraso_resumen[0]?.a_tiempo} llegarían a tiempo a su ritmo actual y {retraso_resumen[0]?.tarde} llegarían tarde. Con las PM2,5 ({retraso_resumen[1]?.municipios} municipios), {retraso_resumen[1]?.ya_cumple} ya cumplen, {retraso_resumen[1]?.a_tiempo} llegarían a tiempo, {retraso_resumen[1]?.tarde} llegarían tarde y {retraso_resumen[1]?.sin_tendencia} no tienen una tendencia clara a la baja o no tienen serie suficiente.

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
    <Column id=municipio title="Municipio" />
    <Column id=contaminante title="Contaminante" />
    <Column id=valor_ultimo title="Peor estación (µg/m³)" fmt="num1" />
    <Column id=estacion_peor title="Estación" />
    <Column id=pendiente_anual title="Tendencia (µg/m³ al año)" fmt="num2" />
    <Column id=anio_cumple title="Año en que cumpliría" fmt="0" />
    <Column id=retraso_anios title="Años de retraso" fmt="num0" contentType=delta downIsGood=true />
    <Column id=situacion title="Situación" />
</DataTable>

## España frente a Europa

La comparación entre países usa la **concentración media ponderada por población** que calcula la EEA con sus mapas (estaciones y modelos): lo que respira de media cada habitante, no lo que mide una estación.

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
    yAxisTitle="µg/m³ ponderados por población"
    title="PM2,5: concentración media ponderada por población"
>
    <ReferenceLine y=10 label="Límite UE 2030" color="#f97316" />
    <ReferenceLine y=5 label="Guía OMS 2021" color="#16a34a" />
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
    yAxisTitle="µg/m³ ponderados por población"
    title="NO₂: concentración media ponderada por población"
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

<Dropdown data={opciones_ue} name=contaminante_ue value=contaminante label=nombre order=orden title="Contaminante" defaultValue="PM2.5" />

<BarChart
    data={ciudades_ue}
    x=ciudad
    y=conc_ponderada_ugm3
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="µg/m³ ponderados por población"
    title="Grandes ciudades españolas y capitales europeas en {ciudades_ue[0]?.anio}"
    colorPalette={['#dc2626', '#94a3b8']}
/>

## Salud: muertes atribuibles a la contaminación

La EEA estima cuántas muertes se pueden atribuir a respirar PM2,5 y NO₂ por encima de las guías de la OMS (exposición prolongada, personas de 30 años o más) y a los picos de ozono. Son estimaciones estadísticas con un intervalo de confianza amplio, no muertes certificadas por esa causa, y **no se pueden sumar** entre contaminantes porque se solapan en parte.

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

<Dropdown data={opciones_salud} name=contaminante_salud value=contaminante label=nombre order=orden title="Contaminante" defaultValue="PM2.5" />

<LineChart
    data={salud_serie}
    x=anio
    y=muertes_por_100k_hab
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="muertes por 100.000 habitantes"
    title="Muertes atribuibles por 100.000 habitantes"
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

En {salud_resumen[0]?.anio}, la EEA atribuye a las PM2,5 {formatNumber(salud_resumen[0]?.pm25, 0)} muertes en España (entre {formatNumber(salud_resumen[0]?.pm25_min, 0)} y {formatNumber(salud_resumen[0]?.pm25_max, 0)}), frente a {formatNumber(salud_es[0]?.muertes_2005, 0)} en 2005; al NO₂, {formatNumber(salud_resumen[0]?.no2, 0)}, y al ozono, {formatNumber(salud_resumen[0]?.o3, 0)}.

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
    title="Muertes atribuibles por 100.000 habitantes en {provincias_salud[0]?.anio}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'muertes_por_100k_hab', title: 'Por 100.000 hab.', fmt: 'num0'},
        {id: 'muertes', title: 'Muertes atribuibles', fmt: 'num0'},
        {id: 'conc_ponderada_ugm3', title: 'Concentración ponderada (µg/m³)', fmt: 'num1'}
    ]}
/>

<p class="text-xs text-gray-500">La EEA no da datos de Canarias por provincia. En el ozono, la concentración se mide con el indicador SOMO35 y no aparece en la ventana.</p>

## ¿Quién contamina? Emisiones por sector

Toneladas de cada contaminante que se emiten al aire en España, en **kilos por habitante**, según el inventario que el Ministerio para la Transición Ecológica comunica a la UE. Los óxidos de nitrógeno (NOx) vienen sobre todo del tráfico; el amoniaco (NH₃), de la ganadería y los abonos; los óxidos de azufre (SOx), de las centrales de carbón y las refinerías; los compuestos orgánicos volátiles (COVNM), de disolventes y pinturas. Todos contribuyen a formar partículas y ozono.

```sql opciones_emis
SELECT DISTINCT cod_contaminante, contaminante,
    CASE cod_contaminante WHEN 'NOX' THEN 1 WHEN 'PM2_5' THEN 2 WHEN 'NH3' THEN 3 WHEN 'SOX' THEN 4 ELSE 5 END AS orden
FROM mother.aire_emisiones_sectores
ORDER BY orden
```

<Dropdown data={opciones_emis} name=emis value=cod_contaminante label=contaminante order=orden title="Contaminante" defaultValue="NOX" />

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
    yAxisTitle="kg por habitante"
    title="Emisiones por sector (kg por habitante)"
/>

### Los techos de emisión: ¿cumple España?

La Directiva de techos nacionales de emisión (2016/2284) obliga a España a recortar cada contaminante un porcentaje fijo respecto a 2005, cada año desde 2020 y más desde 2030.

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
    <Column id=contaminante title="Contaminante" />
    <Column id=kg_hab title="kg/hab" fmt="num1" />
    <Column id=var_2005 title="Variación desde 2005" fmt="pct0" contentType=delta downIsGood=true />
    <Column id=compromiso_2020 title="Exigido 2020-2029" fmt="pct0" />
    <Column id=compromiso_2030 title="Exigido desde 2030" fmt="pct0" />
    <Column id=situacion title="Situación" />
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
    yAxisTitle="kg por habitante"
    title="Emisiones por habitante: España y Europa"
/>

Relacionado: [emisiones de gases de efecto invernadero](/energia-clima/emisiones), [mix eléctrico](/energia-clima/mix-electrico) y [movilidad](/movilidad).

---

## Fuentes y notas

- **Estadísticas anuales por estación**: Agencia Europea de Medio Ambiente (EEA), [servicio de estadísticas de calidad del aire (AQ e-Reporting)](https://air.discomap.eea.europa.eu/arcgis/rest/services/AirQuality/AQ_Statistics_WM/MapServer), calculadas por la EEA con los datos validados que comunican el Ministerio para la Transición Ecológica y las redes autonómicas y municipales (desde 2015), y [AirBase](https://air.discomap.eea.europa.eu/arcgis/rest/services/Airbase), la base europea anterior (hasta 2014). Solo años con al menos el 75 % de datos válidos. La EEA no publica datos de España de 2020. Visor de la EEA: [Air Quality Statistics](https://www.eea.europa.eu/data-and-maps/dashboards/air-quality-statistics). Licencia CC BY 4.0.
- **Municipio de cada estación**: las cinco primeras cifras de su código nacional son el código INE del municipio. **Población**: padrón continuo del INE.
- **Umbrales**: valores límite de la Directiva 2008/50/CE ([Real Decreto 102/2011](https://www.boe.es/eli/es/rd/2011/01/28/102/con)), de la [Directiva (UE) 2024/2881](https://eur-lex.europa.eu/eli/dir/2024/2881/oj) para 2030 y [guías de la OMS de 2021](https://www.who.int/publications/i/item/9789240034228).
- **Salud**: EEA, [carga de enfermedad de la contaminación del aire](https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.countries_and_nuts) por país y región NUTS3 y [por ciudad](https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.cities), escenario de referencia de las guías de la OMS de 2021; informe [Harm to human health from air pollution](https://www.eea.europa.eu/en/analysis/publications/harm-to-human-health-from-air-pollution). Tasas por 100.000 habitantes con la población de Eurostat (países) y del INE (provincias).
- **Emisiones**: Eurostat [env_air_emis](https://ec.europa.eu/eurostat/databrowser/view/env_air_emis/default/table) (inventario de contaminantes atmosféricos del MITECO). Compromisos de reducción: [Directiva (UE) 2016/2284](https://eur-lex.europa.eu/eli/dir/2016/2284/oj) y [Real Decreto 818/2018](https://www.boe.es/eli/es/rd/2018/07/06/818).
- **Elaboración propia**: población en municipios por encima de cada umbral y años de retraso de cada ciudad respecto al límite de 2030; método, exclusiones y limitaciones en `docs/elaboracion-propia/aire.md`.

<LastRefreshed prefix="Última sincronización de datos" />
