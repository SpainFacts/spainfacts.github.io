---
title: Inundaciones, temporales y otras catástrofes naturales
description: "Catástrofes naturales en España: daños que paga el Consorcio de Compensación de Seguros por habitante y descontada la inflación, pérdidas por fenómenos meteorológicos frente a Europa desde 1980, muertes por inundaciones, temporales, calor o aludes, y terremotos del catálogo del IGN."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
</script>

```sql danos
SELECT
    anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año,
    danos_meur,
    danos_meur_real,
    danos_eur_hab_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.catastrofes_danos_asegurados
ORDER BY anio
```

```sql danos_kpi
SELECT
    d.anio,
    d.danos_meur,
    d.danos_meur_real,
    d.danos_eur_hab_real,
    CAST(d.anio_base AS INTEGER) AS anio_base,
    (SELECT min(anio) FROM mother.catastrofes_danos_asegurados) AS anio_ini,
    (SELECT avg(x.danos_eur_hab_real) FROM mother.catastrofes_danos_asegurados x WHERE x.anio < d.anio) AS media_previa_hab,
    (SELECT avg(x.danos_meur_real) FROM mother.catastrofes_danos_asegurados x WHERE x.anio < d.anio) AS media_previa_meur,
    d.danos_meur_real / (SELECT avg(x.danos_meur_real) FROM mother.catastrofes_danos_asegurados x WHERE x.anio < d.anio) AS veces_media
FROM mother.catastrofes_danos_asegurados d
WHERE d.anio = (SELECT max(anio) FROM mother.catastrofes_danos_asegurados)
```

```sql fall_es
SELECT
    anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año,
    sum(defunciones) AS defunciones,
    sum(defunciones) * 1e6 / max(poblacion) AS por_millon,
    sum(CASE WHEN causa_cie = 'X38' THEN defunciones ELSE 0 END) AS inundacion,
    sum(CASE WHEN causa_cie = 'X30' THEN defunciones ELSE 0 END) AS calor
FROM mother.catastrofes_fallecidos
WHERE cod_pais = 'ES'
GROUP BY anio
ORDER BY anio
```

```sql fall_kpi
SELECT
    f.anio,
    f.defunciones,
    f.por_millon,
    f.inundacion,
    (SELECT avg(x.defunciones) FROM ${fall_es} x WHERE x.anio < f.anio) AS media_previa,
    (SELECT min(anio) FROM ${fall_es}) AS anio_ini,
    (SELECT sum(inundacion) FROM ${fall_es} x WHERE x.anio < f.anio) AS inundacion_previa
FROM ${fall_es} f
WHERE f.anio = (SELECT max(anio) FROM ${fall_es})
```

```sql perd_es
SELECT
    anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año,
    perdidas_meur_real,
    perdidas_eur_hab_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.catastrofes_perdidas_paises
WHERE cod_pais = 'ES'
ORDER BY anio
```

```sql conc_es
SELECT
    c.*,
    CAST(c.anio_inicio AS INTEGER) AS ini,
    CAST(c.anio_fin AS INTEGER) AS fin,
    CAST(c.peor_anio AS INTEGER) AS peor,
    CAST(c.anio_base AS INTEGER) AS base,
    c.perdidas_eur_hab_real_media_10a / c.perdidas_eur_hab_real_media_antes AS veces_10a,
    (SELECT pct_10_peores_anios FROM mother.catastrofes_concentracion_paises WHERE cod_pais = 'EU27_2020') AS pct_10_ue
FROM mother.catastrofes_concentracion_paises c
WHERE c.cod_pais = 'ES'
```

```sql sismos_kpi
SELECT
    max(anio) FILTER (WHERE NOT es_parcial) AS anio,
    (SELECT terremotos_m4 FROM mother.catastrofes_terremotos_anual WHERE anio = (SELECT max(anio) FROM mother.catastrofes_terremotos_anual WHERE NOT es_parcial)) AS m4_ultimo,
    avg(terremotos_m4) FILTER (WHERE anio >= 2000 AND NOT es_parcial) AS m4_media,
    max(terremotos_m4) FILTER (WHERE anio >= 2000) AS m4_max
FROM mother.catastrofes_terremotos_anual
```

```sql sismos_serie
SELECT anio, terremotos_m4
FROM mother.catastrofes_terremotos_anual
WHERE anio >= 2000 AND NOT es_parcial
ORDER BY anio
```

# 🌊 Inundaciones, temporales y otras catástrofes naturales

En **{danos_kpi[0]?.anio}** el Consorcio de Compensación de Seguros tuvo que cubrir **{formatNumber(danos_kpi[0]?.danos_meur, 0)} millones de euros** en daños por riesgos extraordinarios (inundaciones, vientos huracanados, terremotos, embates de mar...): **{formatNumber(danos_kpi[0]?.danos_eur_hab_real, 0)} euros por habitante**, {formatNumber(danos_kpi[0]?.veces_media, 0)} veces la media de los años anteriores desde {danos_kpi[0]?.anio_ini}. Ese mismo año murieron **{formatNumber(fall_kpi[0]?.defunciones, 0)} personas** por fuerzas de la naturaleza, {formatNumber(fall_kpi[0]?.inundacion, 0)} de ellas en inundaciones. Esta página reúne el coste y las víctimas de las catástrofes naturales y el registro de terremotos. Los incendios forestales y el calor tienen sus propias páginas: [incendios](/energia-clima/incendios) y [calor](/energia-clima/calor).

<Grid cols=4>
    <KpiCard
        title="Daños pagados por el Consorcio en {danos_kpi[0]?.anio}"
        value={danos_kpi[0]?.danos_eur_hab_real}
        formattedValue={formatNumber(danos_kpi[0]?.danos_eur_hab_real, 0)}
        unit=" €/hab."
        period="{formatNumber(danos_kpi[0]?.danos_meur, 0)} M€ · media {danos_kpi[0]?.anio_ini}-{danos_kpi[0]?.anio - 1}: {formatNumber(danos_kpi[0]?.media_previa_hab, 1)} €/hab. (euros de {danos_kpi[0]?.anio_base})"
        direction="positive-down"
        source="INE (ODS) / Consorcio"
        sparklineData={danos.map(d => ({...d, y: d.danos_eur_hab_real}))}
    />
    <KpiCard
        title="Muertes por fuerzas de la naturaleza en {fall_kpi[0]?.anio}"
        value={fall_kpi[0]?.defunciones}
        formattedValue={formatNumber(fall_kpi[0]?.defunciones, 0)}
        period="{formatNumber(fall_kpi[0]?.por_millon, 1)} por millón de hab. · media {fall_kpi[0]?.anio_ini}-{fall_kpi[0]?.anio - 1}: {formatNumber(fall_kpi[0]?.media_previa, 0)} al año"
        direction="positive-down"
        source="INE vía OMS"
        sparklineData={fall_es.map(d => ({...d, y: d.defunciones}))}
    />
    <KpiCard
        title="Pérdidas por fenómenos meteorológicos, media anual"
        value={conc_es[0]?.perdidas_eur_hab_real_media_10a}
        formattedValue={formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_10a, 0)}
        unit=" €/hab."
        period="últimos 10 años · {conc_es[0]?.ini}-{conc_es[0]?.fin - 10}: {formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_antes, 0)} €/hab. (euros de {conc_es[0]?.base})"
        direction="positive-down"
        source="Eurostat / AEMA"
        sparklineData={perd_es.map(d => ({...d, y: d.perdidas_eur_hab_real}))}
    />
    <KpiCard
        title="Terremotos de magnitud 4 o más en {sismos_kpi[0]?.anio}"
        value={sismos_kpi[0]?.m4_ultimo}
        formattedValue={formatNumber(sismos_kpi[0]?.m4_ultimo, 0)}
        period="en España y su mar próximo · media desde 2000: {formatNumber(sismos_kpi[0]?.m4_media, 0)} al año"
        direction="neutral"
        source="IGN"
        sparklineData={sismos_serie.map(d => ({...d, y: d.terremotos_m4}))}
    />
</Grid>

---

## ¿Cuánto pagan los seguros por las catástrofes?

En España los daños por inundación, viento extraordinario, terremoto, maremoto, volcán o terrorismo no los paga la aseguradora de cada póliza sino el **Consorcio de Compensación de Seguros**, una entidad pública que se financia con un recargo en los seguros de casas, comercios, coches y fábricas. Sus indemnizaciones son la mejor medida del coste asegurado de las catástrofes. En {danos_kpi[0]?.anio}, el año de la DANA de Valencia, el Consorcio pagó {formatNumber(danos_kpi[0]?.veces_media, 0)} veces la media de los años anteriores, descontada la inflación.

```sql danos_grafico
SELECT año, danos_eur_hab_real AS "Euros por habitante", danos_meur AS millones_corrientes
FROM ${danos}
ORDER BY año
```

<BarChart
    data={danos_grafico}
    x=año
    y="Euros por habitante"
    yFmt=num0
    title="Daños por riesgos extraordinarios pagados por el Consorcio, euros por habitante (euros de {danos_kpi[0]?.anio_base}, descontada la inflación)"
    colorPalette={['#1d4ed8']}
/>

<p class="text-xs text-gray-500">Daños asegurados en bienes y en las personas causados por riesgos extraordinarios (inundación, tempestad ciclónica atípica, terremoto, embate de mar, erupción volcánica, terrorismo, motín...), por año de ocurrencia. Euros constantes con el IPC del INE; por habitante con el padrón a 1 de enero. El INE solo difunde el total anual: el reparto por causa y provincia está en la estadística del propio Consorcio.</p>

## ¿Cuánto cuestan los fenómenos meteorológicos, asegurados o no?

Los seguros cubren solo una parte del daño. La Agencia Europea de Medio Ambiente reúne, para cada país desde 1980, las **pérdidas económicas totales** (aseguradas o no) por tormentas, inundaciones, olas de calor y de frío, sequías e incendios. En España, el año con más pérdidas de la serie es **{conc_es[0]?.peor}**, que suma por sí solo el **{formatNumber(conc_es[0]?.pct_peor_anio, 0)} %** de todas las pérdidas de {conc_es[0]?.ini} a {conc_es[0]?.fin}.

```sql perd_es_grafico
SELECT año, perdidas_eur_hab_real AS "Euros por habitante"
FROM ${perd_es}
ORDER BY año
```

<BarChart
    data={perd_es_grafico}
    x=año
    y="Euros por habitante"
    yFmt=num0
    title="Pérdidas económicas por fenómenos meteorológicos y climáticos en España, euros por habitante (euros de {conc_es[0]?.base})"
    colorPalette={['#0e7490']}
/>

<p class="text-xs text-gray-500">No incluye terremotos ni volcanes. Eurostat publica las cifras a precios constantes de 2022; aquí se pasan a euros de {conc_es[0]?.base} con el IPCA de cada país.</p>

### Unos pocos años concentran el daño

Elaboración propia a partir de Eurostat. Los **diez peores años** suman el **{formatNumber(conc_es[0]?.pct_10_peores_anios, 0)} %** de todas las pérdidas de España desde {conc_es[0]?.ini} (en el conjunto de la UE, el {formatNumber(conc_es[0]?.pct_10_ue, 0)} %). La media de los últimos diez años, **{formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_10a, 0)} euros por habitante y año**, es {formatNumber(conc_es[0]?.veces_10a, 1)} veces la de los años anteriores, aunque una serie tan dependiente de unos pocos episodios cambia mucho con un solo año.

```sql decadas
SELECT
    CAST(CAST(floor(anio / 10) * 10 AS INTEGER) AS VARCHAR) || 's' AS decada,
    avg(perdidas_eur_hab_real) AS "Media anual por habitante",
    count(*) AS anios
FROM ${perd_es}
GROUP BY 1
ORDER BY 1
```

<BarChart
    data={decadas}
    x=decada
    y="Media anual por habitante"
    yFmt=num0
    title="Pérdidas medias por año y habitante en España, por década (euros constantes)"
    colorPalette={['#0e7490']}
/>

<p class="text-xs text-gray-500">La década de 2020 solo tiene los años con datos ({conc_es[0]?.fin - 2019} de 10). Método en <code>docs/elaboracion-propia/catastrofes.md</code>.</p>

## España frente a Europa

```sql comparacion
SELECT
    pais,
    perdidas_eur_hab_real_media AS "Media 1980-hoy",
    perdidas_eur_hab_real_media_10a AS "Últimos 10 años",
    pct_10_peores_anios
FROM mother.catastrofes_concentracion_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020', 'GR', 'AT', 'BE', 'NL', 'PL', 'SE', 'CZ', 'SI', 'RO', 'IE')
ORDER BY "Media 1980-hoy" DESC
```

```sql comparacion_largo
SELECT pais, 'Media de toda la serie' AS periodo, "Media 1980-hoy" AS eur_hab FROM ${comparacion}
UNION ALL
SELECT pais, 'Últimos 10 años', "Últimos 10 años" FROM ${comparacion}
```

<BarChart
    data={comparacion_largo}
    x=pais
    y=eur_hab
    series=periodo
    type=grouped
    swapXY=true
    yFmt=num0
    sort=false
    title="Pérdidas por fenómenos meteorológicos y climáticos, euros por habitante y año (euros constantes)"
    colorPalette={['#94a3b8', '#0e7490']}
/>

```sql comp_series
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, pais, perdidas_eur_hab_real AS eur_hab
FROM mother.catastrofes_perdidas_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY año, pais
```

<LineChart
    data={comp_series}
    x=año
    y=eur_hab
    series=pais
    yFmt=num0
    title="Pérdidas por habitante cada año: España y países de referencia (euros constantes)"
/>

<p class="text-xs text-gray-500">Las pérdidas de cada país dependen de unos pocos episodios: las inundaciones de 2021 en Alemania y Bélgica, las de 2023 en Eslovenia e Italia o la DANA de 2024 en España.</p>

---

## ¿Cuántas personas mueren por fenómenos naturales?

Muertes que el certificado de defunción atribuye directamente a una fuerza de la naturaleza: un golpe de calor, la hipotermia, un rayo, un alud, una crecida o un temporal. No incluye el **exceso de mortalidad** que causan las olas de calor (miles de muertes al año, la mayoría por enfermedades que el calor agrava, que se miden en la página de [calor](/energia-clima/calor)) ni los accidentes de tráfico durante un temporal. Hasta {fall_kpi[0]?.anio - 1}, las inundaciones habían causado {formatNumber(fall_kpi[0]?.inundacion_previa, 0)} muertes desde {fall_kpi[0]?.anio_ini}; en {fall_kpi[0]?.anio}, {formatNumber(fall_kpi[0]?.inundacion, 0)}.

<em>Aviso: datos de la base de mortalidad de la OMS, con licencia no comercial (CC BY-NC-SA 3.0 IGO); los de España proceden del INE.</em>

```sql fall_tipo
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año,
    CASE
        WHEN causa_cie = 'X30' THEN 'Calor excesivo'
        WHEN causa_cie = 'X31' THEN 'Frío excesivo'
        WHEN causa_cie = 'X38' THEN 'Inundación'
        WHEN causa_cie = 'X37' THEN 'Tormenta y temporal'
        WHEN causa_cie = 'X36' THEN 'Alud y desprendimiento'
        ELSE 'Rayo, terremoto y otras'
    END AS fenomeno,
    sum(defunciones) AS defunciones
FROM mother.catastrofes_fallecidos
WHERE cod_pais = 'ES'
GROUP BY 1, 2
ORDER BY 1, 2
```

<BarChart
    data={fall_tipo}
    x=año
    y=defunciones
    series=fenomeno
    yFmt=num0
    title="Muertes por fuerzas de la naturaleza en España, por fenómeno"
    colorPalette={['#dc2626', '#60a5fa', '#1d4ed8', '#7c3aed', '#a16207', '#9ca3af']}
/>

```sql fall_tasa
SELECT año, por_millon AS "Por millón de habitantes" FROM ${fall_es} ORDER BY año
```

<LineChart
    data={fall_tasa}
    x=año
    y="Por millón de habitantes"
    yFmt=num1
    markers=true
    title="Muertes por fuerzas de la naturaleza por millón de habitantes, España"
    lineColor="#1d4ed8"
/>

```sql fall_tabla
SELECT
    fenomeno,
    causa_cie,
    sum(defunciones) AS defunciones,
    sum(defunciones) FILTER (WHERE anio >= (SELECT max(anio) FROM mother.catastrofes_fallecidos WHERE cod_pais = 'ES') - 9) AS ultimos_10,
    CAST(min(anio) AS INTEGER) || '-' || CAST(max(anio) AS INTEGER) AS periodo
FROM mother.catastrofes_fallecidos
WHERE cod_pais = 'ES'
GROUP BY fenomeno, causa_cie, orden
ORDER BY orden
```

<DataTable data={fall_tabla} rows=10>
    <Column id=fenomeno title="Fenómeno" />
    <Column id=causa_cie title="Código CIE-10" />
    <Column id=defunciones title="Muertes en todo el periodo" fmt=num0 contentType=bar barColor="#93c5fd" />
    <Column id=ultimos_10 title="Últimos 10 años" fmt=num0 />
    <Column id=periodo title="Periodo" />
</DataTable>

### Comparación con Europa

```sql fall_paises
SELECT
    pais,
    sum(CASE WHEN causa_cie IN ('X30', 'X31') THEN defunciones ELSE 0 END) * 1e6 / (sum(poblacion) / 10) AS "Calor y frío",
    sum(CASE WHEN causa_cie NOT IN ('X30', 'X31') THEN defunciones ELSE 0 END) * 1e6 / (sum(poblacion) / 10) AS "Inundaciones, tormentas, aludes y otras",
    count(DISTINCT anio) AS anios
FROM mother.catastrofes_fallecidos
WHERE anio BETWEEN 2013 AND 2022
  AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'AT', 'BE', 'NL', 'PL', 'SE', 'GR', 'CZ', 'RO', 'SI', 'IE', 'HR', 'GB', 'CH')
GROUP BY pais
ORDER BY "Inundaciones, tormentas, aludes y otras" DESC
```

```sql fall_paises_largo
SELECT pais, 'Inundaciones, tormentas, aludes y otras' AS grupo, "Inundaciones, tormentas, aludes y otras" AS tasa FROM ${fall_paises}
UNION ALL
SELECT pais, 'Calor y frío', "Calor y frío" FROM ${fall_paises}
```

<BarChart
    data={fall_paises_largo}
    x=pais
    y=tasa
    series=grupo
    swapXY=true
    yFmt=num1
    sort=false
    title="Muertes por fuerzas de la naturaleza por millón de habitantes y año, media 2013-2022"
    colorPalette={['#1d4ed8', '#fca5a5']}
/>

<p class="text-xs text-gray-500">Elaboración propia con la base de datos de mortalidad de la OMS y la población de Eurostat: muertes de 2013 a 2022 entre la suma de la población de esos años. Alemania solo tiene datos hasta 2020 y algunos países no tienen todos los años. La forma de codificar estas muertes (sobre todo las del calor y el frío) varía entre países, así que la comparación es orientativa.</p>

---

## Terremotos

España tiene una sismicidad moderada, concentrada en el sureste (Granada, Almería, Murcia, Alicante, Málaga), los Pirineos, Galicia y Canarias. El catálogo del Instituto Geográfico Nacional registra desde 1900 **los terremotos de magnitud 4 o más**, que la población siente con claridad y que pueden causar daños leves; los de más de 5 pueden causar daños graves si son poco profundos, como el de Lorca del {lorca[0]?.fecha_txt} (magnitud {formatNumber(lorca[0]?.magnitud, 1)}, a {formatNumber(lorca[0]?.profundidad_km, 0)} km de profundidad): ese año la estadística de causas de muerte registró {formatNumber(lorca[0]?.muertos, 0)} muertes por terremoto en España.

```sql lorca
SELECT
    strftime(t.fecha, '%d/%m/%Y') AS fecha_txt,
    t.magnitud,
    t.profundidad_km,
    (SELECT sum(defunciones) FROM mother.catastrofes_fallecidos f
      WHERE f.cod_pais = 'ES' AND f.causa_cie = 'X34' AND f.anio = t.anio) AS muertos
FROM mother.catastrofes_terremotos t
WHERE t.cod_prov = '30' AND t.anio = 2011
ORDER BY t.magnitud DESC
LIMIT 1
```

```sql profundo
SELECT CAST(anio AS INTEGER) AS anio, magnitud, profundidad_km
FROM mother.catastrofes_terremotos
WHERE cod_prov = '18' AND magnitud IS NOT NULL
ORDER BY magnitud DESC
LIMIT 1
```

```sql sismos_anual
SELECT
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS año,
    terremotos_m4_49 AS "Magnitud 4 a 4,9",
    terremotos_m5_59 AS "Magnitud 5 a 5,9",
    terremotos_m6 AS "Magnitud 6 o más"
FROM mother.catastrofes_terremotos_anual
WHERE anio >= 1960
ORDER BY anio
```

<BarChart
    data={sismos_anual}
    x=año
    y={['Magnitud 4 a 4,9', 'Magnitud 5 a 5,9', 'Magnitud 6 o más']}
    yFmt=num0
    title="Terremotos de magnitud 4 o más en España y su mar próximo, por año"
    colorPalette={['#fcd34d', '#f97316', '#991b1b']}
/>

<p class="text-xs text-gray-500">El catálogo es más completo cuanto más reciente: la red sísmica se densificó desde los años ochenta, así que la serie no sirve para medir si hay más o menos terremotos que hace décadas. El pico de 2021 es la erupción del volcán de La Palma, y el de 2013, la crisis sismovolcánica de El Hierro.</p>

### Dónde están los epicentros

```sql epicentros
SELECT
    strftime(fecha, '%d/%m/%Y') AS fecha_txt,
    latitud,
    longitud,
    magnitud,
    profundidad_km,
    localizacion,
    coalesce(provincia, ambito) AS zona
FROM mother.catastrofes_terremotos
WHERE magnitud >= 4 AND anio >= 1900 AND ambito IN ('España', 'Mar próximo a España')
ORDER BY magnitud
```

<MapaEspana
    data={epicentros}
    lat=latitud
    long=longitud
    size=magnitud
    maxSize={14}
    value=magnitud
    valueFmt=num1
    colorPalette={['#fde68a', '#f97316', '#7f1d1d']}
    pointName=localizacion
    height={520}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri — Esri, HERE, Garmin, © OpenStreetMap contributors"
    tooltip={[
        {id: 'localizacion', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'zona', showColumnName: false},
        {id: 'fecha_txt', title: 'Fecha'},
        {id: 'magnitud', title: 'Magnitud', fmt: 'num1'},
        {id: 'profundidad_km', title: 'Profundidad (km)', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Terremotos de magnitud 4 o más desde 1900 con epicentro en España o en el mar próximo (golfo de Cádiz, Alborán, Baleares, Canarias, Cantábrico...). Se omiten los del norte de África, Portugal, Francia y el Atlántico abierto.</p>

### Las provincias más sísmicas

Elaboración propia: terremotos del catálogo del IGN cuyo epicentro el IGN refiere a un municipio o una isla de cada provincia.

```sql sismos_prov
SELECT
    cod_prov,
    provincia,
    terremotos_m4_desde_1900,
    terremotos_m4_desde_1975,
    terremotos_i6_desde_1000,
    magnitud_max,
    strftime(fecha_magnitud_max, '%d/%m/%Y') AS fecha_mag,
    intensidad_max,
    strftime(fecha_intensidad_max, '%d/%m/%Y') AS fecha_int,
    localizacion_intensidad_max
FROM mother.catastrofes_terremotos_provincia
ORDER BY terremotos_m4_desde_1900 DESC
```

<MapaEspana
    data={sismos_prov}
    geoJsonUrl="/spain-provinces.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="terremotos_m4_desde_1900"
    valueFmt="num0"
    colorPalette={['#fef3c7', '#f97316', '#7f1d1d']}
    height={480}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri — Esri, HERE, Garmin, © OpenStreetMap contributors"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'terremotos_m4_desde_1900', title: 'Magnitud 4 o más desde 1900', fmt: 'num0'},
        {id: 'terremotos_i6_desde_1000', title: 'Intensidad VI o más desde el año 1000', fmt: 'num0'},
        {id: 'magnitud_max', title: 'Mayor magnitud', fmt: 'num1'},
        {id: 'intensidad_max', title: 'Mayor intensidad'}
    ]}
/>

<DataTable data={sismos_prov} search=true rows=10>
    <Column id=provincia title="Provincia" />
    <Column id=terremotos_m4_desde_1900 title="Magnitud ≥ 4 desde 1900" fmt=num0 contentType=bar barColor="#fdba74" />
    <Column id=terremotos_m4_desde_1975 title="Desde 1975" fmt=num0 />
    <Column id=terremotos_i6_desde_1000 title="Intensidad ≥ VI desde el año 1000" fmt=num0 />
    <Column id=magnitud_max title="Mayor magnitud" fmt=num1 />
    <Column id=fecha_mag title="Fecha" />
    <Column id=intensidad_max title="Mayor intensidad" />
    <Column id=localizacion_intensidad_max title="Dónde" />
    <Column id=fecha_int title="Fecha" />
</DataTable>

<p class="text-xs text-gray-500">La intensidad mide los efectos en un lugar (de I, no sentido, a XII, destrucción total): VI supone daños leves en edificios; VIII, daños graves; IX-X, destrucción de muchas casas. La magnitud mide la energía del terremoto. El de mayor magnitud de Granada ({formatNumber(profundo[0]?.magnitud, 1)}, en {profundo[0]?.anio}) se produjo a {formatNumber(profundo[0]?.profundidad_km, 0)} km de profundidad y apenas se sintió en superficie.</p>

### Los terremotos más destructivos

```sql historicos
SELECT
    fecha,
    CAST(anio AS INTEGER) AS anio,
    localizacion,
    coalesce(provincia, ambito) AS zona,
    intensidad,
    magnitud
FROM mother.catastrofes_terremotos
WHERE intensidad_num >= 8 AND ambito IN ('España', 'Mar próximo a España')
ORDER BY intensidad_num DESC, fecha
```

<DataTable data={historicos} search=true rows=15>
    <Column id=anio title="Año" />
    <Column id=fecha title="Fecha" fmt="dd/mm/yyyy" />
    <Column id=localizacion title="Localización (IGN)" />
    <Column id=zona title="Provincia o zona" />
    <Column id=intensidad title="Intensidad máxima" />
    <Column id=magnitud title="Magnitud" fmt=num1 />
</DataTable>

<p class="text-xs text-gray-500">Terremotos con intensidad VIII o más en España o su mar próximo. Las fechas de los terremotos medievales son aproximadas (el IGN pone el 1 de enero cuando solo se conoce el año).</p>

---

## Fuentes y notas

- **[Indicadores de la Agenda 2030 del INE, subindicador 1.5.2.1 / 11.5.2.1](https://www.ine.es/dyngs/ODS/es/indicador.htm?id=5094)** (serie ODS225, dato del Ministerio de Economía): daños asegurados en bienes y personas causados por riesgos extraordinarios que indemniza el [Consorcio de Compensación de Seguros](https://www.consorseguros.es/), en millones de euros, desde 2008. El Consorcio publica además una estadística por causa y provincia desde 1971 que esta web no descarga de forma automática porque su servidor no lo permite a los programas de descarga.
- **[Eurostat, «Climate related economic losses by type of event» (cli_iad_loss)](https://ec.europa.eu/eurostat/databrowser/view/cli_iad_loss/default/table)**, con datos de CATDAT (RiskLayer) reunidos por la [Agencia Europea de Medio Ambiente](https://www.eea.europa.eu/en/analysis/indicators/economic-losses-from-climate-related): pérdidas económicas por fenómenos meteorológicos, hidrológicos y climatológicos desde 1980, a precios constantes.
- **[Base de datos de mortalidad de la OMS](https://www.who.int/data/data-collection-tools/who-mortality-database)** (WHO Mortality Database), licencia no comercial (CC BY-NC-SA 3.0 IGO): defunciones por causa (CIE-10 X30-X39, «exposición a fuerzas de la naturaleza»). Los datos de España son los de la [estadística de defunciones según la causa de muerte del INE](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176780&menu=ultiDatos&idp=1254735573175), que no publica en INEbase ese detalle de códigos. Población de los países: Eurostat.
- **[Catálogo de terremotos del Instituto Geográfico Nacional](https://www.ign.es/web/ign/portal/sis-catalogo-terremotos)**: terremotos de magnitud 4 o más desde 1900 y de intensidad VI o más desde el año 1000 entre 26° y 45° N y 20° O y 6° E.

Los euros constantes de España usan el IPC del INE y los de las comparaciones entre países, el IPCA de Eurostat. Los métodos de los indicadores de elaboración propia (concentración del daño, comparación de muertes entre países y sismicidad por provincia) están en `docs/elaboracion-propia/catastrofes.md`.

<LastRefreshed prefix="Datos actualizados" />
