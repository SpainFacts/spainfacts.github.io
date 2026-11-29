---
title: Calidade do aire
description: "Contaminación do aire en España desde 2001: dióxido de nitróxeno, partículas e ozono en cada estación de medición, cidades que superan os límites de hoxe e os de 2030, poboación exposta, mortes atribuíbles por 100.000 habitantes e emisións por sector, comparado con Europa."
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

# 🌫️ Calidade do aire en España

Canto dióxido de nitróxeno (NO₂), partículas (PM10 e PM2,5) e ozono (O₃) se respira en España, medido nas estacións das redes autonómicas e municipais ({kpi_no2[0]?.n_estaciones_total} de NO₂ en {kpi_no2[0]?.anio}), cuxos datos validados recompila a Axencia Europea de Medio Ambiente (EEA). Compárase con tres referencias: os **límites legais vixentes**, os **límites que a UE aplicará desde 2030** (Directiva 2024/2881, que reduce á metade ou menos os valores actuais de NO₂ e partículas) e as **guías da Organización Mundial da Saúde de 2021**. As cifras de saúde e de emisións van **por 100.000 habitantes** e **por habitante**.

<Grid cols=4>
    <KpiCard
        title="NO₂ nas estacións de tráfico"
        value={kpi_no2[0]?.media_ugm3}
        formattedValue="{formatNumber(kpi_no2[0]?.media_ugm3, 1)} µg/m³"
        period="media anual de {kpi_no2[0]?.n_estaciones} estacións urbanas de tráfico en {kpi_no2[0]?.anio} · límite 2030: 20"
        change={kpi_no2[0]?.var_2005?.toFixed(0)}
        changePeriod="fronte a 2005"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_no2_trafico.map(d => ({...d, y: d.media_ugm3}))}
    />
    <KpiCard
        title="PM2,5 no fondo urbano"
        value={kpi_pm25[0]?.media_ugm3}
        formattedValue="{formatNumber(kpi_pm25[0]?.media_ugm3, 1)} µg/m³"
        period="media anual de {kpi_pm25[0]?.n_estaciones} estacións urbanas de fondo en {kpi_pm25[0]?.anio} · límite 2030: 10; OMS: 5"
        change={kpi_pm25[0]?.var_2010?.toFixed(0)}
        changePeriod="fronte a 2010"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_pm25_fondo.map(d => ({...d, y: d.media_ugm3}))}
    />
    <KpiCard
        title="Poboación con PM2,5 por riba do límite de 2030"
        value={kpi_pob[0]?.pm25_2030_pct}
        formattedValue="{formatNumber(kpi_pob[0]?.pm25_2030_pct, 1)} %"
        period="vive nun concello con algunha estación por riba de 10 µg/m³ en {kpi_pob[0]?.anio} ({formatNumber(kpi_pob[0]?.pm25_2030 / 1e6, 1)} millóns). Elaboración propia"
        direction="positive-down"
        source="EEA e INE"
        sparklineData={serie_pob_pm25.map(d => ({...d, y: d.poblacion_sobre_pct}))}
    />
    <KpiCard
        title="Mortes atribuíbles ás PM2,5"
        value={salud_es[0]?.muertes_por_100k_hab}
        formattedValue="{formatNumber(salud_es[0]?.muertes_por_100k_hab, 0)} por 100.000 hab."
        period="{formatNumber(salud_es[0]?.muertes, 0)} mortes en {salud_es[0]?.anio} por riba da guía da OMS · UE-27: {formatNumber(salud_es[0]?.ue_100k, 0)}"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_salud_es.map(d => ({...d, y: d.muertes_por_100k_hab}))}
    />
</Grid>

## Mellorou o aire?

Media anual das estacións de cada tipo. As de **tráfico** están xunto a rúas con moita circulación; as de **fondo** miden o aire que respira a maioría da poboación, lonxe dunha fonte concreta. A rede cambia cos anos (cada ano hai máis estacións de PM2,5), así que cada punto é a media das estacións que mediron ese ano. A EEA non ten datos de España de 2020: ese ano falta en todas as series de estacións.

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
    <ReferenceLine y={umbrales_sel[0]?.vigente} label="Límite vixente" color="#6b7280" />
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

Nas estacións urbanas de tráfico, o NO₂ pasou de {formatNumber(bajada[0]?.no2_traf_2005, 1)} µg/m³ de media en 2005 a {formatNumber(bajada[0]?.no2_traf_ult, 1)} en {ult[0]?.anio}; as PM10 do conxunto de estacións, de {formatNumber(bajada[0]?.pm10_2005, 1)} a {formatNumber(bajada[0]?.pm10_ult, 1)} µg/m³. As PM10 e PM2,5 de España inclúen po do Sáhara, que algúns anos e nalgunhas zonas (Canarias, o sueste) sobe moito a media.

## Cantas estacións superan os límites?

Porcentaxe de estacións cuxa media anual supera cada limiar. Unha estación por riba do límite vixente obriga a administración responsable a aprobar un plan de calidade do aire; cos límites de 2030, o listón baixa á metade ou máis.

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
    yAxisTitle="% de estacións"
    title="Estacións por riba de cada limiar"
    colorPalette={['#16a34a', '#f97316', '#6b7280']}
/>

En {kpi_pob[0]?.anio}, {kpi_pob[0]?.no2_vig_est} estacións superaron o límite vixente de NO₂, {kpi_pob[0]?.pm10_vig_est} o de PM10 e {kpi_pob[0]?.pm25_vig_est} o de PM2,5. O problema que queda coa lei actual é o **ozono**: {kpi_pob[0]?.o3_vig_est} de {kpi_pob[0]?.o3_est} estacións superaron o valor obxectivo (máis de 25 días ao ano cun máximo octohorario por riba de 120 µg/m³, de media en tres anos). Ninguén emite ozono directamente: fórmase co sol a partir do NO₂ e de compostos orgánicos volátiles, e é máis alto no verán e lonxe dos centros urbanos.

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
    yAxisTitle="% de estacións"
    title="Ozono: estacións por riba do valor obxectivo"
    colorPalette={['#f97316', '#6b7280']}
/>

## Canta xente vive con aire por riba dos límites?

Elaboración propia: poboación dos concellos con **polo menos unha estación** por riba de cada limiar, en porcentaxe da poboación de España (padrón do INE). É unha cota: non todo o concello respira o que mide a súa peor estación, e dos concellos sen estacións non se sabe nada (os concellos con estación de NO₂ suman o {formatNumber(kpi_pob[0]?.no2_cubierta_pct, 0)} % da poboación e os de PM2,5, o {formatNumber(kpi_pob[0]?.pm25_cubierta_pct, 0)} %). O método explícase nas notas do final.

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
    yAxisTitle="% da poboación de España"
    title="Poboación en concellos con algunha estación por riba de cada limiar"
    colorPalette={['#16a34a', '#f97316', '#6b7280']}
/>

En {kpi_pob[0]?.anio}, o {formatNumber(kpi_pob[0]?.no2_2030_pct, 1)} % da poboación ({formatNumber(kpi_pob[0]?.no2_2030 / 1e6, 1)} millóns de persoas) vivía nun concello con algunha estación por riba do límite de NO₂ de 2030 e o {formatNumber(kpi_pob[0]?.pm25_2030_pct, 1)} % nun por riba do de PM2,5. Coas guías da OMS, as cifras soben ao {formatNumber(kpi_pob[0]?.no2_oms_pct, 0)} % e ao {formatNumber(kpi_pob[0]?.pm25_oms_pct, 0)} %: case todos os concellos que miden PM2,5 superan os 5 µg/m³ que recomenda a OMS.

## Mapa de estacións

```sql opciones_mapa
SELECT * FROM (VALUES ('NO2', 'Dióxido de nitrógeno (NO₂)', 1), ('PM2.5', 'Partículas finas (PM2,5)', 2), ('PM10', 'Partículas (PM10)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_mapa} name=contaminante_mapa value=contaminante label=nombre order=orden title="Contaminante do mapa" defaultValue="NO2" />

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
        {id: 'municipio', title: 'Concello'},
        {id: 'tipo_estacion', title: 'Tipo'},
        {id: 'zona', title: 'Zona'},
        {id: 'media_ugm3', title: 'Media anual (µg/m³)', fmt: 'num1'},
        {id: 'anio', title: 'Ano', fmt: '0'}
    ]}
/>

<p class="text-xs text-gray-500">Cada punto é unha estación coa súa media anual do último ano con datos. Verde: por debaixo da guía da OMS; amarelo: entre a guía da OMS e o límite de 2030; laranxa: entre o límite de 2030 e o vixente; granate: por riba do límite vixente.</p>

## As grandes cidades

Concellos de máis de 100.000 habitantes con estacións, no último ano con datos: media das súas estacións e a súa **peor estación**, que é a que conta para cumprir a lei (o límite aplícase en cada punto de medida).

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
    <Column id=municipio title="Concello" />
    <Column id=provincia title="Provincia" />
    <Column id=no2_peor title="NO₂ peor estación" fmt="num1" contentType=colorscale colorScale={['#dcfce7', '#fef08a', '#dc2626']} colorMin={5} colorMax={40} />
    <Column id=no2_estacion_peor title="Estación" />
    <Column id=no2_media title="NO₂ media" fmt="num1" />
    <Column id=pm25_peor title="PM2,5 peor estación" fmt="num1" contentType=colorscale colorScale={['#dcfce7', '#fef08a', '#dc2626']} colorMin={3} colorMax={20} />
    <Column id=pm25_media title="PM2,5 media" fmt="num1" />
    <Column id=est_no2 title="Estacións NO₂" fmt="num0" />
    <Column id=poblacion title="Poboación" fmt="num0" />
</DataTable>

### Madrid e Barcelona: as estacións de tráfico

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

As dúas cidades máis poboadas superaron o límite anual de NO₂ (40 µg/m³) nas súas estacións de tráfico durante dúas décadas, o que levou a Comisión Europea a denunciar a España ante o Tribunal de Xustiza da UE (sentenza do 22 de decembro de 2022, asunto C-125/20). A peor estación de tráfico de {mad_bcn_ult[0]?.municipio} marcou {formatNumber(mad_bcn_ult[0]?.peor_2010, 0)} µg/m³ en 2010 e {formatNumber(mad_bcn_ult[0]?.peor, 0)} en {mad_bcn_ult[0]?.anio}; a de {mad_bcn_ult[1]?.municipio}, {formatNumber(mad_bcn_ult[1]?.peor_2010, 0)} e {formatNumber(mad_bcn_ult[1]?.peor, 0)}.

<LineChart
    data={mad_bcn}
    x=año
    y=peor_trafico
    series=municipio
    yFmt='0'
    yAxisTitle="µg/m³ (media anual)"
    title="NO₂ na peor estación de tráfico de Madrid e Barcelona"
    colorPalette={['#2563eb', '#dc2626']}
>
    <ReferenceLine y=40 label="Límite vixente" color="#6b7280" />
    <ReferenceLine y=20 label="Límite UE 2030" color="#f97316" />
</LineChart>

## Cando cumprirá cada cidade o límite de 2030?

Elaboración propia, **aproximación**: trázase a recta de tendencia da peor estación de cada concello nos últimos dez anos e calcúlase en que ano baixaría do límite de 2030 (NO₂ 20 µg/m³, PM2,5 10 µg/m³). Os «anos de atraso» son a diferenza con 2030 (negativos: chegaría antes). As concentracións non baixan en liña recta: dependen do tempo de cada ano e das medidas (zonas de baixas emisións, renovación do parque de coches), así que é unha indicación de ritmo, non unha previsión.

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

Dos {retraso_resumen[0]?.municipios} concellos de máis de 100.000 habitantes que miden NO₂, {retraso_resumen[0]?.ya_cumple} xa están por debaixo do límite de 2030 en todas as súas estacións, {retraso_resumen[0]?.a_tiempo} chegarían a tempo ao ritmo actual e {retraso_resumen[0]?.tarde} chegarían tarde. Coas PM2,5 ({retraso_resumen[1]?.municipios} concellos), {retraso_resumen[1]?.ya_cumple} xa cumpren, {retraso_resumen[1]?.a_tiempo} chegarían a tempo, {retraso_resumen[1]?.tarde} chegarían tarde e {retraso_resumen[1]?.sin_tendencia} non teñen unha tendencia clara á baixa ou non teñen serie suficiente.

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
    <Column id=municipio title="Concello" />
    <Column id=contaminante title="Contaminante" />
    <Column id=valor_ultimo title="Peor estación (µg/m³)" fmt="num1" />
    <Column id=estacion_peor title="Estación" />
    <Column id=pendiente_anual title="Tendencia (µg/m³ ao ano)" fmt="num2" />
    <Column id=anio_cumple title="Ano en que cumpriría" fmt="0" />
    <Column id=retraso_anios title="Anos de atraso" fmt="num0" contentType=delta downIsGood=true />
    <Column id=situacion title="Situación" />
</DataTable>

## España fronte a Europa

A comparación entre países usa a **concentración media ponderada por poboación** que calcula a EEA cos seus mapas (estacións e modelos): o que respira de media cada habitante, non o que mide unha estación.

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
    yAxisTitle="µg/m³ ponderados por poboación"
    title="PM2,5: concentración media ponderada por poboación"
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
    yAxisTitle="µg/m³ ponderados por poboación"
    title="NO₂: concentración media ponderada por poboación"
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
    yAxisTitle="µg/m³ ponderados por poboación"
    title="Grandes cidades españolas e capitais europeas en {ciudades_ue[0]?.anio}"
    colorPalette={['#dc2626', '#94a3b8']}
/>

## Saúde: mortes atribuíbles á contaminación

A EEA estima cantas mortes se poden atribuír a respirar PM2,5 e NO₂ por riba das guías da OMS (exposición prolongada, persoas de 30 anos ou máis) e aos picos de ozono. Son estimacións estatísticas cun intervalo de confianza amplo, non mortes certificadas por esa causa, e **non se poden sumar** entre contaminantes porque se solapan en parte.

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
    yAxisTitle="mortes por 100.000 habitantes"
    title="Mortes atribuíbles por 100.000 habitantes"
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

En {salud_resumen[0]?.anio}, a EEA atribúe ás PM2,5 {formatNumber(salud_resumen[0]?.pm25, 0)} mortes en España (entre {formatNumber(salud_resumen[0]?.pm25_min, 0)} e {formatNumber(salud_resumen[0]?.pm25_max, 0)}), fronte a {formatNumber(salud_es[0]?.muertes_2005, 0)} en 2005; ao NO₂, {formatNumber(salud_resumen[0]?.no2, 0)}, e ao ozono, {formatNumber(salud_resumen[0]?.o3, 0)}.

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
    title="Mortes atribuíbles por 100.000 habitantes en {provincias_salud[0]?.anio}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'muertes_por_100k_hab', title: 'Por 100.000 hab.', fmt: 'num0'},
        {id: 'muertes', title: 'Mortes atribuíbles', fmt: 'num0'},
        {id: 'conc_ponderada_ugm3', title: 'Concentración ponderada (µg/m³)', fmt: 'num1'}
    ]}
/>

<p class="text-xs text-gray-500">A EEA non dá datos de Canarias por provincia. No ozono, a exposición mídese co indicador SOMO35 e non aparece na xanela.</p>

## Quen contamina? Emisións por sector

Toneladas de cada contaminante que se emiten ao aire en España, en **quilos por habitante**, segundo o inventario que o Ministerio para a Transición Ecolóxica comunica á UE. Os óxidos de nitróxeno (NOx) veñen sobre todo do tráfico; o amoníaco (NH₃), da gandaría e os fertilizantes; os óxidos de xofre (SOx), das centrais de carbón e as refinarías; os compostos orgánicos volátiles non metánicos (COVNM), de disolventes e pinturas. Todos contribúen a formar partículas e ozono.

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
    title="Emisións por sector (kg por habitante)"
/>

### Os teitos de emisión: cumpre España?

A Directiva de teitos nacionais de emisión (2016/2284) obriga a España a recortar cada contaminante unha porcentaxe fixa respecto a 2005, cada ano desde 2020 e máis desde 2030.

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
    <Column id=compromiso_2020 title="Esixido 2020-2029" fmt="pct0" />
    <Column id=compromiso_2030 title="Esixido desde 2030" fmt="pct0" />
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
    title="Emisións por habitante: España e Europa"
/>

Relacionado: [emisións de gases de efecto invernadoiro](/gl/energia-clima/emisiones), [mix eléctrico](/gl/energia-clima/mix-electrico) e [mobilidade](/gl/movilidad).

---

## Fontes e notas

- **Estatísticas anuais por estación**: Axencia Europea de Medio Ambiente (EEA), [servizo de estatísticas de calidade do aire (AQ e-Reporting)](https://air.discomap.eea.europa.eu/arcgis/rest/services/AirQuality/AQ_Statistics_WM/MapServer), calculadas pola EEA cos datos validados que comunican o Ministerio para a Transición Ecolóxica e as redes autonómicas e municipais (desde 2015), e [AirBase](https://air.discomap.eea.europa.eu/arcgis/rest/services/Airbase), a base europea anterior (ata 2014). Só anos con polo menos o 75 % de datos válidos. A EEA non publica datos de España de 2020. Visor da EEA: [Air Quality Statistics](https://www.eea.europa.eu/data-and-maps/dashboards/air-quality-statistics). Licenza CC BY 4.0.
- **Concello de cada estación**: as cinco primeiras cifras do seu código nacional son o código INE do concello. **Poboación**: padrón continuo do INE.
- **Limiares**: valores límite da Directiva 2008/50/CE ([Real Decreto 102/2011](https://www.boe.es/eli/es/rd/2011/01/28/102/con)), da [Directiva (UE) 2024/2881](https://eur-lex.europa.eu/eli/dir/2024/2881/oj) para 2030 e [guías da OMS de 2021](https://www.who.int/publications/i/item/9789240034228).
- **Saúde**: EEA, [carga de enfermidade da contaminación do aire](https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.countries_and_nuts) por país e rexión NUTS3 e [por cidade](https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.cities), escenario de referencia das guías da OMS de 2021; informe [Harm to human health from air pollution](https://www.eea.europa.eu/en/analysis/publications/harm-to-human-health-from-air-pollution). Taxas por 100.000 habitantes coa poboación de Eurostat (países) e do INE (provincias).
- **Emisións**: Eurostat [env_air_emis](https://ec.europa.eu/eurostat/databrowser/view/env_air_emis/default/table) (inventario de contaminantes atmosféricos do MITECO). Compromisos de redución: [Directiva (UE) 2016/2284](https://eur-lex.europa.eu/eli/dir/2016/2284/oj) y [Real Decreto 818/2018](https://www.boe.es/eli/es/rd/2018/07/06/818).
- **Elaboración propia**: poboación en concellos por riba de cada limiar e anos de atraso de cada cidade respecto ao límite de 2030; método, exclusións e limitacións en `docs/elaboracion-propia/aire.md`.

<LastRefreshed prefix="Última sincronización de datos" />
