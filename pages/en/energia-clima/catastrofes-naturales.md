---
title: Floods, storms and other natural disasters
description: "Natural disasters in Spain: damage paid by the Insurance Compensation Consortium per inhabitant and adjusted for inflation, losses from weather events compared with Europe since 1980, deaths from floods, storms, heat or avalanches, and earthquakes from the IGN catalogue."
i18n_origen: 6c79c5ecc932
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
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

# 🌊 Floods, storms and other natural disasters

In **{danos_kpi[0]?.anio}** the Insurance Compensation Consortium (Consorcio de Compensación de Seguros) had to cover **{formatNumber(danos_kpi[0]?.danos_meur, 0)} million euros** in damage from extraordinary risks (floods, hurricane-force winds, earthquakes, storm surges...): **{formatNumber(danos_kpi[0]?.danos_eur_hab_real, 0)} euros per inhabitant**, {formatNumber(danos_kpi[0]?.veces_media, 0)} times the average of the previous years since {danos_kpi[0]?.anio_ini}. That same year **{formatNumber(fall_kpi[0]?.defunciones, 0)} people** died from forces of nature, {formatNumber(fall_kpi[0]?.inundacion, 0)} of them in floods. This page brings together the cost and the victims of natural disasters and the record of earthquakes. Wildfires and heat have their own pages: [wildfires](/en/energia-clima/incendios) and [heat](/en/energia-clima/calor).

<Grid cols=4>
    <KpiCard
        title="Damage paid by the Consortium in {danos_kpi[0]?.anio}"
        value={danos_kpi[0]?.danos_eur_hab_real}
        formattedValue={formatNumber(danos_kpi[0]?.danos_eur_hab_real, 0)}
        unit=" €/inhab."
        period="{formatNumber(danos_kpi[0]?.danos_meur, 0)} M€ · average {danos_kpi[0]?.anio_ini}-{danos_kpi[0]?.anio - 1}: {formatNumber(danos_kpi[0]?.media_previa_hab, 1)} €/inhab. ({danos_kpi[0]?.anio_base} euros)"
        direction="positive-down"
        source="INE (SDG) / Consortium"
        sparklineData={danos.map(d => ({...d, y: d.danos_eur_hab_real}))}
    />
    <KpiCard
        title="Deaths from forces of nature in {fall_kpi[0]?.anio}"
        value={fall_kpi[0]?.defunciones}
        formattedValue={formatNumber(fall_kpi[0]?.defunciones, 0)}
        period="{formatNumber(fall_kpi[0]?.por_millon, 1)} per million inhab. · average {fall_kpi[0]?.anio_ini}-{fall_kpi[0]?.anio - 1}: {formatNumber(fall_kpi[0]?.media_previa, 0)} a year"
        direction="positive-down"
        source="INE via WHO"
        sparklineData={fall_es.map(d => ({...d, y: d.defunciones}))}
    />
    <KpiCard
        title="Losses from weather events, annual average"
        value={conc_es[0]?.perdidas_eur_hab_real_media_10a}
        formattedValue={formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_10a, 0)}
        unit=" €/inhab."
        period="last 10 years · {conc_es[0]?.ini}-{conc_es[0]?.fin - 10}: {formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_antes, 0)} €/inhab. ({conc_es[0]?.base} euros)"
        direction="positive-down"
        source="Eurostat / EEA"
        sparklineData={perd_es.map(d => ({...d, y: d.perdidas_eur_hab_real}))}
    />
    <KpiCard
        title="Earthquakes of magnitude 4 or more in {sismos_kpi[0]?.anio}"
        value={sismos_kpi[0]?.m4_ultimo}
        formattedValue={formatNumber(sismos_kpi[0]?.m4_ultimo, 0)}
        period="in Spain and nearby waters · average since 2000: {formatNumber(sismos_kpi[0]?.m4_media, 0)} a year"
        direction="neutral"
        source="IGN"
        sparklineData={sismos_serie.map(d => ({...d, y: d.terremotos_m4}))}
    />
</Grid>

---

## How much does insurance pay for disasters?

In Spain, damage from floods, extraordinary winds, earthquakes, tsunamis, volcanoes or terrorism is not paid by the insurer of each policy but by the **Insurance Compensation Consortium**, a public body funded by a surcharge on home, business, car and factory insurance. Its payouts are the best measure of the insured cost of disasters. In {danos_kpi[0]?.anio}, the year of the Valencia DANA (cut-off low), the Consortium paid {formatNumber(danos_kpi[0]?.veces_media, 0)} times the average of the previous years, adjusted for inflation.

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
    title="Extraordinary-risk damage paid by the Consortium, euros per inhabitant ({danos_kpi[0]?.anio_base} euros, adjusted for inflation)"
    colorPalette={['#1d4ed8']}
/>

<p class="text-xs text-gray-500">Insured damage to property and people caused by extraordinary risks (flood, atypical cyclonic storm, earthquake, storm surge, volcanic eruption, terrorism, riot...), by year of occurrence. Constant euros with the INE consumer price index; per inhabitant with the population register on 1 January. The INE only publishes the annual total: the breakdown by cause and province is in the Consortium's own statistics.</p>

## How much do weather events cost, insured or not?

Insurance covers only part of the damage. The European Environment Agency compiles, for each country since 1980, the **total economic losses** (insured or not) from storms, floods, heatwaves and cold spells, droughts and wildfires. In Spain, the year with the largest losses in the series is **{conc_es[0]?.peor}**, which alone accounts for **{formatNumber(conc_es[0]?.pct_peor_anio, 0)} %** of all losses from {conc_es[0]?.ini} to {conc_es[0]?.fin}.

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
    title="Economic losses from weather and climate events in Spain, euros per inhabitant ({conc_es[0]?.base} euros)"
    colorPalette={['#0e7490']}
/>

<p class="text-xs text-gray-500">Excludes earthquakes and volcanoes. Eurostat publishes the figures at constant 2022 prices; here they are converted to {conc_es[0]?.base} euros with each country's HICP.</p>

### A few years account for most of the damage

Own calculation based on Eurostat. The **ten worst years** account for **{formatNumber(conc_es[0]?.pct_10_peores_anios, 0)} %** of all losses in Spain since {conc_es[0]?.ini} (in the EU as a whole, {formatNumber(conc_es[0]?.pct_10_ue, 0)} %). The average of the last ten years, **{formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_10a, 0)} euros per inhabitant per year**, is {formatNumber(conc_es[0]?.veces_10a, 1)} times that of earlier years, although a series that depends so much on a few episodes changes a lot with a single year.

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
    title="Average losses per year and inhabitant in Spain, by decade (constant euros)"
    colorPalette={['#0e7490']}
/>

<p class="text-xs text-gray-500">The 2020s only include the years with data ({conc_es[0]?.fin - 2019} of 10). Method in <code>docs/elaboracion-propia/catastrofes.md</code>.</p>

## Spain compared with Europe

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
    title="Losses from weather and climate events, euros per inhabitant per year (constant euros)"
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
    title="Losses per inhabitant each year: Spain and reference countries (constant euros)"
/>

<p class="text-xs text-gray-500">Each country's losses depend on a few episodes: the 2021 floods in Germany and Belgium, those of 2023 in Slovenia and Italy or the 2024 DANA in Spain.</p>

---

## How many people die from natural hazards?

Deaths that the death certificate attributes directly to a force of nature: heatstroke, hypothermia, lightning, an avalanche, a flood or a storm. It does not include the **excess mortality** caused by heatwaves (thousands of deaths a year, most from illnesses aggravated by heat, measured on the [heat](/en/energia-clima/calor) page) or road accidents during a storm. Up to {fall_kpi[0]?.anio - 1}, floods had caused {formatNumber(fall_kpi[0]?.inundacion_previa, 0)} deaths since {fall_kpi[0]?.anio_ini}; in {fall_kpi[0]?.anio}, {formatNumber(fall_kpi[0]?.inundacion, 0)}.

<em>Caveat: data from the WHO Mortality Database, under a non-commercial licence (CC BY-NC-SA 3.0 IGO); the figures for Spain come from the INE.</em>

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
    title="Deaths from forces of nature in Spain, by hazard"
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
    title="Deaths from forces of nature per million inhabitants, Spain"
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
    <Column id=fenomeno title="Hazard" />
    <Column id=causa_cie title="ICD-10 code" />
    <Column id=defunciones title="Deaths over the whole period" fmt=num0 contentType=bar barColor="#93c5fd" />
    <Column id=ultimos_10 title="Last 10 years" fmt=num0 />
    <Column id=periodo title="Period" />
</DataTable>

### Comparison with Europe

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
    title="Deaths from forces of nature per million inhabitants per year, 2013-2022 average"
    colorPalette={['#1d4ed8', '#fca5a5']}
/>

<p class="text-xs text-gray-500">Own calculation with the WHO mortality database and Eurostat population: deaths from 2013 to 2022 divided by the sum of the population of those years. Germany only has data up to 2020 and some countries do not have every year. The way these deaths are coded (especially those from heat and cold) varies between countries, so the comparison is only indicative.</p>

---

## Earthquakes

Spain has moderate seismic activity, concentrated in the south-east (Granada, Almería, Murcia, Alicante, Málaga), the Pyrenees, Galicia and the Canary Islands. Since 1900 the National Geographic Institute catalogue records **earthquakes of magnitude 4 or more**, which people clearly feel and which can cause slight damage; those above 5 can cause serious damage if they are shallow, like the Lorca earthquake of {lorca[0]?.fecha_txt} (magnitude {formatNumber(lorca[0]?.magnitud, 1)}, {formatNumber(lorca[0]?.profundidad_km, 0)} km deep): that year the cause-of-death statistics recorded {formatNumber(lorca[0]?.muertos, 0)} deaths from earthquakes in Spain.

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
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incomplete)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS año,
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
    title="Earthquakes of magnitude 4 or more in Spain and nearby waters, by year"
    colorPalette={['#fcd34d', '#f97316', '#991b1b']}
/>

<p class="text-xs text-gray-500">The more recent, the more complete the catalogue: the seismic network became denser from the 1980s, so the series cannot measure whether there are more or fewer earthquakes than decades ago. The 2021 peak is the La Palma volcanic eruption, and the 2013 one, the El Hierro seismic-volcanic crisis.</p>

### Where the epicentres are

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
        {id: 'fecha_txt', title: 'Date'},
        {id: 'magnitud', title: 'Magnitude', fmt: 'num1'},
        {id: 'profundidad_km', title: 'Depth (km)', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Earthquakes of magnitude 4 or more since 1900 with their epicentre in Spain or nearby waters (Gulf of Cádiz, Alboran Sea, Balearic Islands, Canary Islands, Bay of Biscay...). Those in North Africa, Portugal, France and the open Atlantic are omitted.</p>

### The most seismic provinces

Own calculation: earthquakes in the IGN catalogue whose epicentre the IGN assigns to a municipality or island in each province.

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
        {id: 'terremotos_m4_desde_1900', title: 'Magnitude 4 or more since 1900', fmt: 'num0'},
        {id: 'terremotos_i6_desde_1000', title: 'Intensity VI or more since the year 1000', fmt: 'num0'},
        {id: 'magnitud_max', title: 'Largest magnitude', fmt: 'num1'},
        {id: 'intensidad_max', title: 'Highest intensity'}
    ]}
/>

<DataTable data={sismos_prov} search=true rows=10>
    <Column id=provincia title="Province" />
    <Column id=terremotos_m4_desde_1900 title="Magnitude ≥ 4 since 1900" fmt=num0 contentType=bar barColor="#fdba74" />
    <Column id=terremotos_m4_desde_1975 title="Since 1975" fmt=num0 />
    <Column id=terremotos_i6_desde_1000 title="Intensity ≥ VI since the year 1000" fmt=num0 />
    <Column id=magnitud_max title="Largest magnitude" fmt=num1 />
    <Column id=fecha_mag title="Date" />
    <Column id=intensidad_max title="Highest intensity" />
    <Column id=localizacion_intensidad_max title="Where" />
    <Column id=fecha_int title="Date" />
</DataTable>

<p class="text-xs text-gray-500">Intensity measures the effects at a place (from I, not felt, to XII, total destruction): VI means slight damage to buildings; VIII, serious damage; IX-X, destruction of many houses. Magnitude measures the energy of the earthquake. The largest-magnitude earthquake in Granada ({formatNumber(profundo[0]?.magnitud, 1)}, in {profundo[0]?.anio}) occurred {formatNumber(profundo[0]?.profundidad_km, 0)} km deep and was barely felt at the surface.</p>

### The most destructive earthquakes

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
    <Column id=anio title="Year" />
    <Column id=fecha title="Date" fmt="dd/mm/yyyy" />
    <Column id=localizacion title="Location (IGN)" />
    <Column id=zona title="Province or area" />
    <Column id=intensidad title="Maximum intensity" />
    <Column id=magnitud title="Magnitude" fmt=num1 />
</DataTable>

<p class="text-xs text-gray-500">Earthquakes with intensity VIII or more in Spain or nearby waters. Dates of medieval earthquakes are approximate (the IGN uses 1 January when only the year is known).</p>

---

## Sources and notes

- **[INE 2030 Agenda indicators, sub-indicator 1.5.2.1 / 11.5.2.1](https://www.ine.es/dyngs/ODS/es/indicador.htm?id=5094)** (series ODS225, figure from the Ministry of Economy): insured damage to property and people caused by extraordinary risks compensated by the [Insurance Compensation Consortium](https://www.consorseguros.es/), in millions of euros, since 2008. The Consortium also publishes statistics by cause and province since 1971, which this website does not download automatically because its server does not allow it for download programs.
- **[Eurostat, «Climate related economic losses by type of event» (cli_iad_loss)](https://ec.europa.eu/eurostat/databrowser/view/cli_iad_loss/default/table)**, with CATDAT (RiskLayer) data compiled by the [European Environment Agency](https://www.eea.europa.eu/en/analysis/indicators/economic-losses-from-climate-related): economic losses from meteorological, hydrological and climatological events since 1980, at constant prices.
- **[WHO Mortality Database](https://www.who.int/data/data-collection-tools/who-mortality-database)**, non-commercial licence (CC BY-NC-SA 3.0 IGO): deaths by cause (ICD-10 X30-X39, «exposure to forces of nature»). Spain's data are those of the [INE statistics on deaths by cause](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176780&menu=ultiDatos&idp=1254735573175), which does not publish this code detail in INEbase. Population of the countries: Eurostat.
- **[National Geographic Institute earthquake catalogue](https://www.ign.es/web/ign/portal/sis-catalogo-terremotos)**: earthquakes of magnitude 4 or more since 1900 and of intensity VI or more since the year 1000 between 26° and 45° N and 20° W and 6° E.

Constant euros for Spain use the INE consumer price index, and those for comparisons between countries, Eurostat's HICP. The methods of the indicators calculated by SpainFacts (concentration of damage, comparison of deaths between countries and seismicity by province) are in `docs/elaboracion-propia/catastrofes.md`.

<LastRefreshed prefix="Data updated" />
