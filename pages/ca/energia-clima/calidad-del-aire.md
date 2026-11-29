---
title: Qualitat de l'aire
description: "Contaminació de l'aire a Espanya des del 2001: diòxid de nitrogen, partícules i ozó a cada estació de mesura, ciutats que superen els límits d'avui i els del 2030, població exposada, morts atribuïbles per 100.000 habitants i emissions per sector, comparat amb Europa."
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

# 🌫️ Qualitat de l'aire a Espanya

Quant diòxid de nitrogen (NO₂), partícules (PM10 i PM2,5) i ozó (O₃) es respira a Espanya, mesurat a les estacions de les xarxes autonòmiques i municipals ({kpi_no2[0]?.n_estaciones_total} de NO₂ el {kpi_no2[0]?.anio}), les dades validades de les quals recopila l'Agència Europea de Medi Ambient (EEA). Es compara amb tres referències: els **límits legals vigents**, els **límits que la UE aplicarà des del 2030** (Directiva 2024/2881, que redueix a la meitat o menys els valors actuals de NO₂ i partícules) i les **guies de l'Organització Mundial de la Salut del 2021**. Les xifres de salut i d'emissions van **per 100.000 habitants** i **per habitant**.

<Grid cols=4>
    <KpiCard
        title="NO₂ a les estacions de trànsit"
        value={kpi_no2[0]?.media_ugm3}
        formattedValue="{formatNumber(kpi_no2[0]?.media_ugm3, 1)} µg/m³"
        period="mitjana anual de {kpi_no2[0]?.n_estaciones} estacions urbanes de trànsit el {kpi_no2[0]?.anio} · límit 2030: 20"
        change={kpi_no2[0]?.var_2005?.toFixed(0)}
        changePeriod="respecte al 2005"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_no2_trafico.map(d => ({...d, y: d.media_ugm3}))}
    />
    <KpiCard
        title="PM2,5 al fons urbà"
        value={kpi_pm25[0]?.media_ugm3}
        formattedValue="{formatNumber(kpi_pm25[0]?.media_ugm3, 1)} µg/m³"
        period="mitjana anual de {kpi_pm25[0]?.n_estaciones} estacions urbanes de fons el {kpi_pm25[0]?.anio} · límit 2030: 10; OMS: 5"
        change={kpi_pm25[0]?.var_2010?.toFixed(0)}
        changePeriod="respecte al 2010"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_pm25_fondo.map(d => ({...d, y: d.media_ugm3}))}
    />
    <KpiCard
        title="Població amb PM2,5 per sobre del límit del 2030"
        value={kpi_pob[0]?.pm25_2030_pct}
        formattedValue="{formatNumber(kpi_pob[0]?.pm25_2030_pct, 1)} %"
        period="viu en un municipi amb alguna estació per sobre de 10 µg/m³ el {kpi_pob[0]?.anio} ({formatNumber(kpi_pob[0]?.pm25_2030 / 1e6, 1)} milions). Elaboració pròpia"
        direction="positive-down"
        source="EEA i INE"
        sparklineData={serie_pob_pm25.map(d => ({...d, y: d.poblacion_sobre_pct}))}
    />
    <KpiCard
        title="Morts atribuïbles a les PM2,5"
        value={salud_es[0]?.muertes_por_100k_hab}
        formattedValue="{formatNumber(salud_es[0]?.muertes_por_100k_hab, 0)} per 100.000 hab."
        period="{formatNumber(salud_es[0]?.muertes, 0)} morts el {salud_es[0]?.anio} per sobre de la guia de l'OMS · UE-27: {formatNumber(salud_es[0]?.ue_100k, 0)}"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_salud_es.map(d => ({...d, y: d.muertes_por_100k_hab}))}
    />
</Grid>

## Ha millorat l'aire?

Mitjana anual de les estacions de cada tipus. Les de **trànsit** són al costat de carrers amb molta circulació; les de **fons** mesuren l'aire que respira la majoria de la població, lluny d'una font concreta. La xarxa canvia amb els anys (cada any hi ha més estacions de PM2,5), de manera que cada punt és la mitjana de les estacions que van mesurar aquell any. L'EEA no té dades d'Espanya del 2020: aquest any falta en totes les sèries d'estacions.

```sql opciones_contaminante
SELECT * FROM (VALUES ('NO2', 'Dióxido de nitrógeno (NO₂)', 1), ('PM2.5', 'Partículas finas (PM2,5)', 2), ('PM10', 'Partículas (PM10)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_contaminante} name=contaminante value=contaminante label=nombre order=orden title="Contaminant" defaultValue="NO2" />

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
    yAxisTitle="µg/m³ (mitjana anual)"
    title="Concentració mitjana anual per tipus d'estació"
    colorPalette={['#dc2626', '#2563eb', '#60a5fa', '#16a34a', '#a16207']}
>
    <ReferenceLine y={umbrales_sel[0]?.vigente} label="Límit vigent" color="#6b7280" />
    <ReferenceLine y={umbrales_sel[0]?.ue2030} label="Límit UE 2030" color="#f97316" />
    <ReferenceLine y={umbrales_sel[0]?.oms} label="Guia OMS 2021" color="#16a34a" />
</LineChart>

```sql bajada
SELECT
    max(media_ugm3) FILTER (WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio = 2005) AS no2_traf_2005,
    max(media_ugm3) FILTER (WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio = (SELECT max(anio) FROM mother.aire_espana_anual)) AS no2_traf_ult,
    max(media_ugm3) FILTER (WHERE contaminante = 'PM10' AND grupo_estaciones = 'Todas' AND anio = 2005) AS pm10_2005,
    max(media_ugm3) FILTER (WHERE contaminante = 'PM10' AND grupo_estaciones = 'Todas' AND anio = (SELECT max(anio) FROM mother.aire_espana_anual)) AS pm10_ult
FROM mother.aire_espana_anual
```

A les estacions urbanes de trànsit, el NO₂ ha passat de {formatNumber(bajada[0]?.no2_traf_2005, 1)} µg/m³ de mitjana el 2005 a {formatNumber(bajada[0]?.no2_traf_ult, 1)} el {ult[0]?.anio}; les PM10 del conjunt d'estacions, de {formatNumber(bajada[0]?.pm10_2005, 1)} a {formatNumber(bajada[0]?.pm10_ult, 1)} µg/m³. Les PM10 i PM2,5 d'Espanya inclouen pols del Sàhara, que alguns anys i en algunes zones (Canàries, el sud-est) fa pujar molt la mitjana.

## Quantes estacions superen els límits?

Percentatge d'estacions la mitjana anual de les quals supera cada llindar. Una estació per sobre del límit vigent obliga l'administració responsable a aprovar un pla de qualitat de l'aire; amb els límits del 2030, el llistó baixa a la meitat o més.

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
    yAxisTitle="% d'estacions"
    title="Estacions per sobre de cada llindar"
    colorPalette={['#16a34a', '#f97316', '#6b7280']}
/>

El {kpi_pob[0]?.anio}, {kpi_pob[0]?.no2_vig_est} estacions van superar el límit vigent de NO₂, {kpi_pob[0]?.pm10_vig_est} el de PM10 i {kpi_pob[0]?.pm25_vig_est} el de PM2,5. El problema que queda amb la llei actual és l'**ozó**: {kpi_pob[0]?.o3_vig_est} de {kpi_pob[0]?.o3_est} estacions van superar el valor objectiu (més de 25 dies l'any amb un màxim octohorari per sobre de 120 µg/m³, de mitjana en tres anys). Ningú no emet ozó directament: es forma amb el sol a partir del NO₂ i de compostos orgànics volàtils, i és més alt a l'estiu i lluny dels centres urbans.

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
    yAxisTitle="% d'estacions"
    title="Ozó: estacions per sobre del valor objectiu"
    colorPalette={['#f97316', '#6b7280']}
/>

## Quanta gent viu amb aire per sobre dels límits?

Elaboració pròpia: població dels municipis amb **almenys una estació** per sobre de cada llindar, en percentatge de la població d'Espanya (padró de l'INE). És una cota: no tot el municipi respira el que mesura la seva pitjor estació, i dels municipis sense estacions no se'n sap res (els municipis amb estació de NO₂ sumen el {formatNumber(kpi_pob[0]?.no2_cubierta_pct, 0)} % de la població i els de PM2,5, el {formatNumber(kpi_pob[0]?.pm25_cubierta_pct, 0)} %). El mètode s'explica a les notes del final.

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
    yAxisTitle="% de la població d'Espanya"
    title="Població en municipis amb alguna estació per sobre de cada llindar"
    colorPalette={['#16a34a', '#f97316', '#6b7280']}
/>

El {kpi_pob[0]?.anio}, el {formatNumber(kpi_pob[0]?.no2_2030_pct, 1)} % de la població ({formatNumber(kpi_pob[0]?.no2_2030 / 1e6, 1)} milions de persones) vivia en un municipi amb alguna estació per sobre del límit de NO₂ del 2030 i el {formatNumber(kpi_pob[0]?.pm25_2030_pct, 1)} % en un per sobre del de PM2,5. Amb les guies de l'OMS, les xifres pugen al {formatNumber(kpi_pob[0]?.no2_oms_pct, 0)} % i al {formatNumber(kpi_pob[0]?.pm25_oms_pct, 0)} %: gairebé tots els municipis que mesuren PM2,5 superen els 5 µg/m³ que recomana l'OMS.

## Mapa d'estacions

```sql opciones_mapa
SELECT * FROM (VALUES ('NO2', 'Dióxido de nitrógeno (NO₂)', 1), ('PM2.5', 'Partículas finas (PM2,5)', 2), ('PM10', 'Partículas (PM10)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_mapa} name=contaminante_mapa value=contaminante label=nombre order=orden title="Contaminant del mapa" defaultValue="NO2" />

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
        {id: 'municipio', title: 'Municipi'},
        {id: 'tipo_estacion', title: 'Tipus'},
        {id: 'zona', title: 'Zona'},
        {id: 'media_ugm3', title: 'Mitjana anual (µg/m³)', fmt: 'num1'},
        {id: 'anio', title: 'Any', fmt: '0'}
    ]}
/>

<p class="text-xs text-gray-500">Cada punt és una estació amb la seva mitjana anual de l'últim any amb dades. Verd: per sota de la guia de l'OMS; groc: entre la guia de l'OMS i el límit del 2030; taronja: entre el límit del 2030 i el vigent; granat: per sobre del límit vigent.</p>

## Les grans ciutats

Municipis de més de 100.000 habitants amb estacions, l'últim any amb dades: mitjana de les seves estacions i la seva **pitjor estació**, que és la que compta per complir la llei (el límit s'aplica a cada punt de mesura).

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
    <Column id=municipio title="Municipi" />
    <Column id=provincia title="Província" />
    <Column id=no2_peor title="NO₂ pitjor estació" fmt="num1" contentType=colorscale colorScale={['#dcfce7', '#fef08a', '#dc2626']} colorMin={5} colorMax={40} />
    <Column id=no2_estacion_peor title="Estació" />
    <Column id=no2_media title="NO₂ mitjana" fmt="num1" />
    <Column id=pm25_peor title="PM2,5 pitjor estació" fmt="num1" contentType=colorscale colorScale={['#dcfce7', '#fef08a', '#dc2626']} colorMin={3} colorMax={20} />
    <Column id=pm25_media title="PM2,5 mitjana" fmt="num1" />
    <Column id=est_no2 title="Estacions NO₂" fmt="num0" />
    <Column id=poblacion title="Població" fmt="num0" />
</DataTable>

### Madrid i Barcelona: les estacions de trànsit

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

Les dues ciutats més poblades van superar el límit anual de NO₂ (40 µg/m³) a les seves estacions de trànsit durant dues dècades, cosa que va portar la Comissió Europea a denunciar Espanya davant el Tribunal de Justícia de la UE (sentència de 22 de desembre de 2022, assumpte C-125/20). La pitjor estació de trànsit de {mad_bcn_ult[0]?.municipio} va marcar {formatNumber(mad_bcn_ult[0]?.peor_2010, 0)} µg/m³ el 2010 i {formatNumber(mad_bcn_ult[0]?.peor, 0)} el {mad_bcn_ult[0]?.anio}; la de {mad_bcn_ult[1]?.municipio}, {formatNumber(mad_bcn_ult[1]?.peor_2010, 0)} i {formatNumber(mad_bcn_ult[1]?.peor, 0)}.

<LineChart
    data={mad_bcn}
    x=año
    y=peor_trafico
    series=municipio
    yFmt='0'
    yAxisTitle="µg/m³ (mitjana anual)"
    title="NO₂ a la pitjor estació de trànsit de Madrid i Barcelona"
    colorPalette={['#2563eb', '#dc2626']}
>
    <ReferenceLine y=40 label="Límit vigent" color="#6b7280" />
    <ReferenceLine y=20 label="Límit UE 2030" color="#f97316" />
</LineChart>

## Quan complirà cada ciutat el límit del 2030?

Elaboració pròpia, **aproximació**: es traça la recta de tendència de la pitjor estació de cada municipi en els últims deu anys i es calcula en quin any baixaria del límit del 2030 (NO₂ 20 µg/m³, PM2,5 10 µg/m³). Els «anys de retard» són la diferència amb el 2030 (negatius: hi arribaria abans). Les concentracions no baixen en línia recta: depenen del temps de cada any i de les mesures (zones de baixes emissions, renovació del parc de cotxes), de manera que és una indicació de ritme, no una previsió.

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

Dels {retraso_resumen[0]?.municipios} municipis de més de 100.000 habitants que mesuren NO₂, {retraso_resumen[0]?.ya_cumple} ja són per sota del límit del 2030 a totes les seves estacions, {retraso_resumen[0]?.a_tiempo} hi arribarien a temps al ritme actual i {retraso_resumen[0]?.tarde} hi arribarien tard. Amb les PM2,5 ({retraso_resumen[1]?.municipios} municipis), {retraso_resumen[1]?.ya_cumple} ja compleixen, {retraso_resumen[1]?.a_tiempo} hi arribarien a temps, {retraso_resumen[1]?.tarde} hi arribarien tard i {retraso_resumen[1]?.sin_tendencia} no tenen una tendència clara a la baixa o no tenen prou sèrie.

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
    <Column id=municipio title="Municipi" />
    <Column id=contaminante title="Contaminant" />
    <Column id=valor_ultimo title="Pitjor estació (µg/m³)" fmt="num1" />
    <Column id=estacion_peor title="Estació" />
    <Column id=pendiente_anual title="Tendència (µg/m³ l'any)" fmt="num2" />
    <Column id=anio_cumple title="Any en què compliria" fmt="0" />
    <Column id=retraso_anios title="Anys de retard" fmt="num0" contentType=delta downIsGood=true />
    <Column id=situacion title="Situació" />
</DataTable>

## Espanya davant d'Europa

La comparació entre països fa servir la **concentració mitjana ponderada per població** que calcula l'EEA amb els seus mapes (estacions i models): el que respira de mitjana cada habitant, no el que mesura una estació.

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
    yAxisTitle="µg/m³ ponderats per població"
    title="PM2,5: concentració mitjana ponderada per població"
>
    <ReferenceLine y=10 label="Límit UE 2030" color="#f97316" />
    <ReferenceLine y=5 label="Guia OMS 2021" color="#16a34a" />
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
    yAxisTitle="µg/m³ ponderats per població"
    title="NO₂: concentració mitjana ponderada per població"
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

<Dropdown data={opciones_ue} name=contaminante_ue value=contaminante label=nombre order=orden title="Contaminant" defaultValue="PM2.5" />

<BarChart
    data={ciudades_ue}
    x=ciudad
    y=conc_ponderada_ugm3
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="µg/m³ ponderats per població"
    title="Grans ciutats espanyoles i capitals europees el {ciudades_ue[0]?.anio}"
    colorPalette={['#dc2626', '#94a3b8']}
/>

## Salut: morts atribuïbles a la contaminació

L'EEA estima quantes morts es poden atribuir a respirar PM2,5 i NO₂ per sobre de les guies de l'OMS (exposició prolongada, persones de 30 anys o més) i als pics d'ozó. Són estimacions estadístiques amb un interval de confiança ampli, no morts certificades per aquesta causa, i **no es poden sumar** entre contaminants perquè es solapen en part.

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

<Dropdown data={opciones_salud} name=contaminante_salud value=contaminante label=nombre order=orden title="Contaminant" defaultValue="PM2.5" />

<LineChart
    data={salud_serie}
    x=anio
    y=muertes_por_100k_hab
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="morts per 100.000 habitants"
    title="Morts atribuïbles per 100.000 habitants"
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

El {salud_resumen[0]?.anio}, l'EEA atribueix a les PM2,5 {formatNumber(salud_resumen[0]?.pm25, 0)} morts a Espanya (entre {formatNumber(salud_resumen[0]?.pm25_min, 0)} i {formatNumber(salud_resumen[0]?.pm25_max, 0)}), davant de {formatNumber(salud_es[0]?.muertes_2005, 0)} el 2005; al NO₂, {formatNumber(salud_resumen[0]?.no2, 0)}, i a l'ozó, {formatNumber(salud_resumen[0]?.o3, 0)}.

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
    title="Morts atribuïbles per 100.000 habitants el {provincias_salud[0]?.anio}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'muertes_por_100k_hab', title: 'Per 100.000 hab.', fmt: 'num0'},
        {id: 'muertes', title: 'Morts atribuïbles', fmt: 'num0'},
        {id: 'conc_ponderada_ugm3', title: 'Concentració ponderada (µg/m³)', fmt: 'num1'}
    ]}
/>

<p class="text-xs text-gray-500">L'EEA no dona dades de Canàries per província. En l'ozó, l'exposició es mesura amb l'indicador SOMO35 i no apareix a la finestra.</p>

## Qui contamina? Emissions per sector

Tones de cada contaminant que s'emeten a l'aire a Espanya, en **quilos per habitant**, segons l'inventari que el Ministeri per a la Transició Ecològica comunica a la UE. Els òxids de nitrogen (NOx) provenen sobretot del trànsit; l'amoníac (NH₃), de la ramaderia i els adobs; els òxids de sofre (SOx), de les centrals de carbó i les refineries; els compostos orgànics volàtils no metànics (COVNM), de dissolvents i pintures. Tots contribueixen a formar partícules i ozó.

```sql opciones_emis
SELECT DISTINCT cod_contaminante, contaminante,
    CASE cod_contaminante WHEN 'NOX' THEN 1 WHEN 'PM2_5' THEN 2 WHEN 'NH3' THEN 3 WHEN 'SOX' THEN 4 ELSE 5 END AS orden
FROM mother.aire_emisiones_sectores
ORDER BY orden
```

<Dropdown data={opciones_emis} name=emis value=cod_contaminante label=contaminante order=orden title="Contaminant" defaultValue="NOX" />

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
    yAxisTitle="kg per habitant"
    title="Emissions per sector (kg per habitant)"
/>

### Els sostres d'emissió: compleix Espanya?

La Directiva de sostres nacionals d'emissió (2016/2284) obliga Espanya a retallar cada contaminant un percentatge fix respecte al 2005, cada any des del 2020 i més des del 2030.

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
    <Column id=contaminante title="Contaminant" />
    <Column id=kg_hab title="kg/hab" fmt="num1" />
    <Column id=var_2005 title="Variació des del 2005" fmt="pct0" contentType=delta downIsGood=true />
    <Column id=compromiso_2020 title="Exigit 2020-2029" fmt="pct0" />
    <Column id=compromiso_2030 title="Exigit des del 2030" fmt="pct0" />
    <Column id=situacion title="Situació" />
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
    yAxisTitle="kg per habitant"
    title="Emissions per habitant: Espanya i Europa"
/>

Relacionat: [emissions de gasos d'efecte d'hivernacle](/ca/energia-clima/emisiones), [mix elèctric](/ca/energia-clima/mix-electrico) i [mobilitat](/ca/movilidad).

---

## Fonts i notes

- **Estadístiques anuals per estació**: Agència Europea de Medi Ambient (EEA), [servei d'estadístiques de qualitat de l'aire (AQ e-Reporting)](https://air.discomap.eea.europa.eu/arcgis/rest/services/AirQuality/AQ_Statistics_WM/MapServer), calculades per l'EEA amb les dades validades que comuniquen el Ministeri per a la Transició Ecològica i les xarxes autonòmiques i municipals (des del 2015), i [AirBase](https://air.discomap.eea.europa.eu/arcgis/rest/services/Airbase), la base europea anterior (fins al 2014). Només anys amb almenys el 75 % de dades vàlides. L'EEA no publica dades d'Espanya del 2020. Visor de l'EEA: [Air Quality Statistics](https://www.eea.europa.eu/data-and-maps/dashboards/air-quality-statistics). Llicència CC BY 4.0.
- **Municipi de cada estació**: les cinc primeres xifres del seu codi nacional són el codi INE del municipi. **Població**: padró continu de l'INE.
- **Llindars**: valors límit de la Directiva 2008/50/CE ([Real Decreto 102/2011](https://www.boe.es/eli/es/rd/2011/01/28/102/con)), de la [Directiva (UE) 2024/2881](https://eur-lex.europa.eu/eli/dir/2024/2881/oj) per al 2030 i [guies de l'OMS del 2021](https://www.who.int/publications/i/item/9789240034228).
- **Salut**: EEA, [càrrega de malaltia de la contaminació de l'aire](https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.countries_and_nuts) per país i regió NUTS3 i [per ciutat](https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.cities), escenari de referència de les guies de l'OMS del 2021; informe [Harm to human health from air pollution](https://www.eea.europa.eu/en/analysis/publications/harm-to-human-health-from-air-pollution). Taxes per 100.000 habitants amb la població d'Eurostat (països) i de l'INE (províncies).
- **Emissions**: Eurostat [env_air_emis](https://ec.europa.eu/eurostat/databrowser/view/env_air_emis/default/table) (inventari de contaminants atmosfèrics del MITECO). Compromisos de reducció: [Directiva (UE) 2016/2284](https://eur-lex.europa.eu/eli/dir/2016/2284/oj) y [Real Decreto 818/2018](https://www.boe.es/eli/es/rd/2018/07/06/818).
- **Elaboració pròpia**: població en municipis per sobre de cada llindar i anys de retard de cada ciutat respecte al límit del 2030; mètode, exclusions i limitacions a `docs/elaboracion-propia/aire.md`.

<LastRefreshed prefix="Última sincronització de dades" />
