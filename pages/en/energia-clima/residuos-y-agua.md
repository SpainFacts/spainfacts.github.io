---
title: Waste, recycling and water
description: "How much rubbish each inhabitant generates and where it goes, whether Spain will meet the EU recycling targets, separate collection by region, packaging and plastics, household water use and network losses by region, the cost of water, who uses it, wastewater treatment, bathing water and protected areas, compared with Europe."
i18n_origen: faea1bf9bab2
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql kpi_mun
SELECT
    CAST(e.anio AS INTEGER) AS anio,
    e.generados_kg_hab,
    e.reciclaje_pct,
    e.vertedero_pct,
    u.generados_kg_hab AS ue_kg_hab,
    u.reciclaje_pct AS ue_reciclaje_pct,
    u.vertedero_pct AS ue_vertedero_pct,
    (SELECT reciclaje_pct FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES' AND anio = 2014) AS reciclaje_2014,
    (SELECT generados_kg_hab FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES' AND anio = 1995) AS kg_1995
FROM mother.residuos_municipales_paises e
LEFT JOIN mother.residuos_municipales_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio
WHERE e.cod_pais = 'ES'
ORDER BY e.anio DESC
LIMIT 1
```

```sql serie_mun_es
SELECT anio, generados_kg_hab, reciclaje_pct, vertedero_pct
FROM mother.residuos_municipales_paises
WHERE cod_pais = 'ES'
ORDER BY anio
```

```sql kpi_agua
SELECT
    CAST(anio AS INTEGER) AS anio,
    hogares_l_hab_dia,
    perdidas_reales_l_hab_dia,
    perdidas_aparentes_l_hab_dia,
    perdidas_reales_pct,
    no_registrada_pct,
    hogares_equivalentes_perdidas,
    perdidas_reales_miles_m3,
    coste_eur_m3,
    coste_eur_m3_real,
    anio_base,
    (SELECT hogares_l_hab_dia FROM mother.residuos_agua_ccaa WHERE cod = '00' AND anio = 2000) AS hogares_2000,
    (SELECT coste_eur_m3_real FROM mother.residuos_agua_ccaa WHERE cod = '00' AND anio = 2000) AS coste_real_2000
FROM mother.residuos_agua_ccaa
WHERE cod = '00'
ORDER BY anio DESC
LIMIT 1
```

```sql serie_agua_es
SELECT anio, hogares_l_hab_dia, perdidas_reales_l_hab_dia, coste_eur_m3_real
FROM mother.residuos_agua_ccaa
WHERE cod = '00'
ORDER BY anio
```

# ♻️ Waste, recycling and water

How much rubbish each inhabitant of Spain generates and what happens to it, whether the country will meet the recycling targets set by the European Union, how each autonomous community collects it, how much water reaches households and how much is lost on the way, what it costs and who uses it. Figures are **per inhabitant** and euros are **adjusted for inflation**. Reservoir levels have their own page: [reservoirs](/en/energia-clima/embalses).

<Grid cols=4>
    <KpiCard
        title="Municipal waste per inhabitant"
        value={kpi_mun[0]?.generados_kg_hab}
        formattedValue="{formatNumber(kpi_mun[0]?.generados_kg_hab, 0)} kg"
        period="generated in {kpi_mun[0]?.anio} · EU-27: {formatNumber(kpi_mun[0]?.ue_kg_hab, 0)} kg"
        direction="positive-down"
        source="Eurostat"
        sparklineData={serie_mun_es.map(d => ({...d, y: d.generados_kg_hab}))}
    />
    <KpiCard
        title="Recycling rate"
        value={kpi_mun[0]?.reciclaje_pct}
        formattedValue="{formatNumber(kpi_mun[0]?.reciclaje_pct, 1)} %"
        period="of municipal waste in {kpi_mun[0]?.anio} · 2025 target: 55 % · EU-27: {formatNumber(kpi_mun[0]?.ue_reciclaje_pct, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={serie_mun_es.map(d => ({...d, y: d.reciclaje_pct}))}
    />
    <KpiCard
        title="Water each inhabitant uses at home"
        value={kpi_agua[0]?.hogares_l_hab_dia}
        formattedValue="{formatNumber(kpi_agua[0]?.hogares_l_hab_dia, 0)} litres a day"
        period="supplied to households in {kpi_agua[0]?.anio} · in 2000: {formatNumber(kpi_agua[0]?.hogares_2000, 0)}"
        direction="positive-down"
        source="INE"
        sparklineData={serie_agua_es.map(d => ({...d, y: d.hogares_l_hab_dia}))}
    />
    <KpiCard
        title="Water lost through network leaks"
        value={kpi_agua[0]?.perdidas_reales_l_hab_dia}
        formattedValue="{formatNumber(kpi_agua[0]?.perdidas_reales_l_hab_dia, 0)} litres a day"
        period="per inhabitant in {kpi_agua[0]?.anio}: what {formatNumber(kpi_agua[0]?.hogares_equivalentes_perdidas / 1e6, 1)} million households use. SpainFacts calculation"
        direction="positive-down"
        source="INE"
        sparklineData={serie_agua_es.map(d => ({...d, y: d.perdidas_reales_l_hab_dia}))}
    />
</Grid>

## How much rubbish does each inhabitant generate?

Municipal waste: waste from households and similar waste from shops, offices and services collected by local councils. In {kpi_mun[0]?.anio} each inhabitant of Spain generated {formatNumber(kpi_mun[0]?.generados_kg_hab, 0)} kilos, compared with {formatNumber(kpi_mun[0]?.kg_1995, 0)} in 1995 and an EU-27 average of {formatNumber(kpi_mun[0]?.ue_kg_hab, 0)}.

```sql paises_kg
SELECT anio, pais, generados_kg_hab
FROM mother.residuos_municipales_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

<LineChart
    data={paises_kg}
    x=anio
    y=generados_kg_hab
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="kg per inhabitant per year"
    title="Municipal waste generated per inhabitant"
/>

## Where does the rubbish go?

Destination of Spain's municipal waste as a percentage of waste generated. **Recycling** is material recycling (paper, glass, metals, plastics) plus composting and digestion of organic matter; it is the rate that counts towards the EU targets. Destinations do not add up to exactly 100 because some waste is exported or kept in stock and some rejects are counted twice.

```sql destinos_es
SELECT anio, destino, pct, orden
FROM (
    SELECT anio, 'Reciclaje de materiales' AS destino, reciclaje_material_pct AS pct, 1 AS orden FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES'
    UNION ALL SELECT anio, 'Compostaje y digestión', compostaje_pct, 2 FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES'
    UNION ALL SELECT anio, 'Incineración', incineracion_pct, 3 FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES'
    UNION ALL SELECT anio, 'Vertedero', vertedero_pct, 4 FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES'
)
WHERE pct IS NOT NULL
ORDER BY anio, orden
```

<AreaChart
    data={destinos_es}
    x=anio
    y=pct
    series=destino
    xFmt='0'
    yFmt='0'
    yAxisTitle="% of waste generated"
    title="Spain: destination of municipal waste"
    colorPalette={['#16a34a', '#84cc16', '#f97316', '#78716c']}
/>

In {kpi_mun[0]?.anio}, {formatNumber(kpi_mun[0]?.vertedero_pct, 1)} % of Spain's municipal waste ended up in landfill (EU-27: {formatNumber(kpi_mun[0]?.ue_vertedero_pct, 1)} %) and {formatNumber(kpi_mun[0]?.reciclaje_pct, 1)} % was recycled or composted. The law requires that no more than 10 % goes to landfill by 2035.

```sql ue_destinos
SELECT
    pais,
    reciclaje_pct AS reciclaje,
    incineracion_pct AS incineracion,
    vertedero_pct AS vertedero,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros países' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.residuos_municipales_paises
WHERE anio = (SELECT max(anio) FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES')
  AND cod_pais IN (SELECT cod_pais FROM mother.residuos_retraso_paises)
  AND reciclaje_pct IS NOT NULL
ORDER BY reciclaje_pct DESC
```

<BarChart
    data={ue_destinos}
    x=pais
    y=reciclaje
    series=grupo
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="% recycled or composted"
    title="Municipal waste recycling rate in {ue_destinos[0]?.anio}"
    colorPalette={['#94a3b8', '#dc2626', '#2563eb']}
>
    <ReferenceLine y=55 label="2025 target" color="#16a34a" />
</BarChart>

## Will Spain meet the recycling targets?

SpainFacts calculation, **approximation**: trend line of each country's recycling rate over its last ten years with data and the year in which it would reach 55 % (2025 target), 60 % (2030) and 65 % (2035); for landfill, the year in which it would fall to 10 % (2035 target). Years of delay are the difference from the target year. Rates do not rise in a straight line: they depend on separate collection of organic waste (compulsory since 2022 in municipalities with more than 5,000 inhabitants and since 2024 elsewhere), on treatment plants and on how it is measured. It indicates pace, not a forecast.

```sql retraso_es
SELECT
    CAST(anio_ultimo AS INTEGER) AS anio_ultimo,
    reciclaje_pct,
    reciclaje_pend_puntos_anio,
    anio_reciclaje_55,
    retraso_2025_anios,
    anio_reciclaje_60,
    retraso_2030_anios,
    vertedero_pct,
    vertedero_pend_puntos_anio,
    anio_vertedero_10,
    retraso_vertedero_2035_anios
FROM mother.residuos_retraso_paises
WHERE cod_pais = 'ES'
```

```sql retraso_resumen
SELECT
    count(*) FILTER (WHERE es_ue) AS paises,
    count(*) FILTER (WHERE es_ue AND situacion_2025 = 'Ya cumple el de 2025') AS ya_cumplen,
    count(*) FILTER (WHERE es_ue AND situacion_2025 = 'Llegaría a tiempo') AS a_tiempo
FROM (
    SELECT r.situacion_2025, r.cod_pais NOT IN ('EU27_2020') AND r.cod_pais IN ('AT','BE','BG','CY','CZ','DE','DK','EE','ES','FI','FR','GR','HR','HU','IE','IT','LT','LU','LV','MT','NL','PL','PT','RO','SE','SI','SK') AS es_ue
    FROM mother.residuos_retraso_paises r
)
```

At the pace of the last ten years (+{formatNumber(retraso_es[0]?.reciclaje_pend_puntos_anio, 2)} points a year), Spain would reach 55 % recycling in {retraso_es[0]?.anio_reciclaje_55}, {retraso_es[0]?.retraso_2025_anios} years late, and 60 % in {retraso_es[0]?.anio_reciclaje_60}. Landfill would fall to 10 % in {retraso_es[0]?.anio_vertedero_10}, {retraso_es[0]?.retraso_vertedero_2035_anios} years after 2035. Of the {retraso_resumen[0]?.paises} EU countries, {retraso_resumen[0]?.ya_cumplen} already exceed 55 % and {retraso_resumen[0]?.a_tiempo} would get there on time at their current pace.

```sql reciclaje_serie
SELECT anio, pais, reciclaje_pct
FROM mother.residuos_municipales_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND reciclaje_pct IS NOT NULL
ORDER BY anio, pais
```

<LineChart
    data={reciclaje_serie}
    x=anio
    y=reciclaje_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% of waste generated"
    title="Municipal waste recycling rate"
>
    <ReferenceLine y=55 label="2025 target" color="#16a34a" />
    <ReferenceLine y=65 label="2035 target" color="#15803d" />
</LineChart>

```sql retraso_tabla
SELECT
    pais,
    reciclaje_pct,
    reciclaje_pend_puntos_anio,
    anio_reciclaje_55,
    retraso_2025_anios,
    anio_reciclaje_65,
    vertedero_pct,
    anio_vertedero_10,
    situacion_2025,
    CAST(anio_ultimo AS INTEGER) AS anio_ultimo
FROM mother.residuos_retraso_paises
ORDER BY CASE situacion_2025 WHEN 'Ya cumple el de 2025' THEN 1 WHEN 'Llegaría a tiempo' THEN 2 WHEN 'Llegaría tarde' THEN 3 WHEN 'Llegaría después de 2100' THEN 4 ELSE 5 END, retraso_2025_anios, reciclaje_pct DESC
```

<DataTable data={retraso_tabla} search=true rows=15>
    <Column id=pais title="Country" />
    <Column id=reciclaje_pct title="Recycling (%)" fmt="num1" />
    <Column id=reciclaje_pend_puntos_anio title="Trend (points a year)" fmt="num2" />
    <Column id=anio_reciclaje_55 title="Year it would reach 55 %" fmt="0" />
    <Column id=retraso_2025_anios title="Years of delay" fmt="num0" contentType=delta downIsGood=true />
    <Column id=anio_reciclaje_65 title="Year it would reach 65 %" fmt="0" />
    <Column id=vertedero_pct title="Landfill (%)" fmt="num1" />
    <Column id=anio_vertedero_10 title="Year landfill would fall to 10 %" fmt="0" />
    <Column id=situacion_2025 title="Status" />
</DataTable>

## How much does each region collect, and how much separately?

Municipal waste collected by the public services of each autonomous community (excluding building rubble), in kilos per inhabitant. Tourist regions collect more per inhabitant because their real population is larger than the registered one. **Separate collection** (paper, glass, packaging, organic and others) is the first step towards recycling; what goes into the general bin (**mixed waste**) can be sorted later at a plant, but much less is recovered.

```sql ccaa_ult
SELECT
    cod AS cod_ccaa,
    nombre AS ccaa,
    CAST(anio AS INTEGER) AS anio,
    max(kg_hab) FILTER (WHERE tipo = 'Total') AS total_kg_hab,
    max(kg_hab) FILTER (WHERE tipo = 'Recogida separada') AS separada_kg_hab,
    max(cuota_pct) FILTER (WHERE tipo = 'Recogida separada') AS separada_pct,
    max(toneladas) FILTER (WHERE tipo = 'Total') AS toneladas
FROM mother.residuos_ccaa
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.residuos_ccaa)
GROUP BY cod, nombre, anio
ORDER BY total_kg_hab DESC
```

```sql ccaa_extremos
SELECT
    (SELECT ccaa FROM ${ccaa_ult} ORDER BY total_kg_hab DESC LIMIT 1) AS mas,
    (SELECT total_kg_hab FROM ${ccaa_ult} ORDER BY total_kg_hab DESC LIMIT 1) AS mas_kg,
    (SELECT ccaa FROM ${ccaa_ult} ORDER BY total_kg_hab LIMIT 1) AS menos,
    (SELECT total_kg_hab FROM ${ccaa_ult} ORDER BY total_kg_hab LIMIT 1) AS menos_kg,
    (SELECT ccaa FROM ${ccaa_ult} ORDER BY separada_pct DESC LIMIT 1) AS mas_sep,
    (SELECT separada_pct FROM ${ccaa_ult} ORDER BY separada_pct DESC LIMIT 1) AS mas_sep_pct,
    (SELECT ccaa FROM ${ccaa_ult} ORDER BY separada_pct LIMIT 1) AS menos_sep,
    (SELECT separada_pct FROM ${ccaa_ult} ORDER BY separada_pct LIMIT 1) AS menos_sep_pct,
    (SELECT cuota_pct FROM mother.residuos_ccaa WHERE cod = '00' AND tipo = 'Recogida separada' AND anio = (SELECT max(anio) FROM mother.residuos_ccaa)) AS espana_sep_pct
```

In {ccaa_ult[0]?.anio}, {ccaa_extremos[0]?.mas} collected {formatNumber(ccaa_extremos[0]?.mas_kg, 0)} kilos per inhabitant and {ccaa_extremos[0]?.menos}, {formatNumber(ccaa_extremos[0]?.menos_kg, 0)}. Separate collection was {formatNumber(ccaa_extremos[0]?.espana_sep_pct, 1)} % in Spain, ranging from {formatNumber(ccaa_extremos[0]?.mas_sep_pct, 1)} % in {ccaa_extremos[0]?.mas_sep} to {formatNumber(ccaa_extremos[0]?.menos_sep_pct, 1)} % in {ccaa_extremos[0]?.menos_sep}.

<MapaEspana
    data={ccaa_ult}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod_ccaa"
    value="separada_pct"
    valueFmt="num1"
    colorPalette={['#fef3c7', '#86efac', '#166534']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE"
    title="Separate collection as % of municipal waste, {ccaa_ult[0]?.anio} (excluding Ceuta and Melilla)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'separada_pct', title: 'Separate collection (%)', fmt: 'num1'},
        {id: 'separada_kg_hab', title: 'Separate (kg per inhabitant)', fmt: 'num0'},
        {id: 'total_kg_hab', title: 'Total (kg per inhabitant)', fmt: 'num0'}
    ]}
/>

```sql ccaa_tipos
SELECT nombre AS ccaa, tipo, kg_hab, orden,
    (SELECT max(kg_hab) FROM mother.residuos_ccaa t WHERE t.cod = r.cod AND t.anio = r.anio AND t.tipo = 'Total') AS total
FROM mother.residuos_ccaa r
WHERE anio = (SELECT max(anio) FROM mother.residuos_ccaa)
  AND tipo IN ('Mezclados', 'Papel y cartón', 'Vidrio', 'Envases', 'Orgánica', 'Otros de recogida separada')
ORDER BY total DESC, orden
```

<BarChart
    data={ccaa_tipos}
    x=ccaa
    y=kg_hab
    series=tipo
    type=stacked
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="kg per inhabitant"
    title="Waste collected per inhabitant by type in {ccaa_ult[0]?.anio}"
    colorPalette={['#78716c', '#2563eb', '#16a34a', '#facc15', '#a16207', '#a855f7']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

### When would each region reach 55 % separate collection?

SpainFacts calculation, **approximation**: the INE does not publish the recycling rate by region, only what is collected. As an indicator of pace we use separate collection as a percentage of waste collected, its trend line over the last ten years and the year in which it would reach 55 %. The 55 % is a reference taken from Spain's 2025 recycling target, not an obligation for each region, and the two figures are not the same: some mixed waste is recycled after sorting at a plant and some separately collected waste (contaminants) is not recycled.

```sql separada_serie
SELECT anio, nombre AS territorio, cuota_pct AS separada_pct
FROM mother.residuos_ccaa
WHERE tipo = 'Recogida separada' AND cod IN ('00', '09', '13', '01', '10', '15')
ORDER BY anio, nombre
```

<LineChart
    data={separada_serie}
    x=anio
    y=separada_pct
    series=territorio
    xFmt='0'
    yFmt='0'
    yAxisTitle="% of waste collected"
    title="Separate collection: Spain, the most populous regions and the one that separates most"
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

```sql retraso_ccaa
SELECT nombre, separada_pct, separada_pct_hace_10, separada_kg_hab, pendiente_puntos_anio, anio_separada_55, situacion, CAST(anio_ultimo AS INTEGER) AS anio_ultimo
FROM mother.residuos_retraso_ccaa
ORDER BY CASE WHEN nivel = 'pais' THEN 0 ELSE 1 END, anio_separada_55 NULLS LAST, separada_pct DESC
```

<DataTable data={retraso_ccaa} rows=all>
    <Column id=nombre title="Territory" />
    <Column id=separada_pct title="Separate collection (%)" fmt="num1" />
    <Column id=separada_pct_hace_10 title="Ten years earlier (%)" fmt="num1" />
    <Column id=separada_kg_hab title="Separate (kg per inhabitant)" fmt="num0" />
    <Column id=pendiente_puntos_anio title="Trend (points a year)" fmt="num2" />
    <Column id=anio_separada_55 title="Year it would reach 55 %" fmt="0" />
    <Column id=situacion title="Status" />
</DataTable>

## Packaging and plastics

Percentage of packaging placed on the market that is recycled, by material, using the calculation method the EU has required since 2020. The packaging directive sets targets by material for 2025 and 2030; metal has two (70 % for steel and 50 % for aluminium in 2025).

```sql envases_ult
SELECT
    material,
    max(reciclado_pct) FILTER (WHERE cod_pais = 'ES') AS espana,
    max(reciclado_pct) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
    max(objetivo_2025_pct) AS objetivo_2025,
    max(objetivo_2030_pct) AS objetivo_2030,
    max(generados_kg_hab) FILTER (WHERE cod_pais = 'ES') AS generados_es,
    max(generados_kg_hab) FILTER (WHERE cod_pais = 'EU27_2020') AS generados_ue,
    max(anio) AS anio,
    orden
FROM mother.residuos_envases_paises
WHERE cod_pais IN ('ES', 'EU27_2020')
  AND anio = (SELECT max(anio) FROM mother.residuos_envases_paises WHERE cod_pais = 'ES' AND reciclado_pct IS NOT NULL)
GROUP BY material, orden
ORDER BY orden
```

<DataTable data={envases_ult} rows=all>
    <Column id=material title="Material" />
    <Column id=espana title="Spain: recycled (%)" fmt="num1" />
    <Column id=ue title="EU-27: recycled (%)" fmt="num1" />
    <Column id=objetivo_2025 title="2025 target (%)" fmt="num0" />
    <Column id=objetivo_2030 title="2030 target (%)" fmt="num0" />
    <Column id=generados_es title="Spain: packaging waste (kg per inhabitant)" fmt="num1" />
    <Column id=generados_ue title="EU-27: packaging waste (kg per inhabitant)" fmt="num1" />
</DataTable>

```sql plastico
SELECT anio, pais, reciclado_pct
FROM mother.residuos_envases_paises
WHERE cod_material = 'W150102' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND reciclado_pct IS NOT NULL
ORDER BY anio, pais
```

```sql plastico_es
SELECT CAST(anio AS INTEGER) AS anio, reciclado_pct, generados_kg_hab
FROM mother.residuos_envases_paises
WHERE cod_material = 'W150102' AND cod_pais = 'ES' AND reciclado_pct IS NOT NULL
ORDER BY anio DESC
LIMIT 1
```

Plastic is the material furthest from its target: in {plastico_es[0]?.anio}, {formatNumber(plastico_es[0]?.reciclado_pct, 1)} % of plastic packaging was recycled, against the 50 % required for 2025. Each inhabitant generated {formatNumber(plastico_es[0]?.generados_kg_hab, 1)} kilos of plastic packaging waste. The series jumps in 2020, when the calculation method changed (what enters the recycling plant is measured, not what is collected).

<LineChart
    data={plastico}
    x=anio
    y=reciclado_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% recycled"
    title="Plastic packaging: recycling rate"
>
    <ReferenceLine y=50 label="2025 target" color="#16a34a" />
    <ReferenceLine y=55 label="2030 target" color="#15803d" />
</LineChart>

## Waste from the whole economy

Besides household rubbish, waste is generated by construction (rubble and soil), industry, mining and the water and waste treatment plants themselves. Kilos per inhabitant in the latest year with data (Eurostat publishes this statistic every two years).

```sql generacion
SELECT actividad, pais, total_kg_hab, peligrosos_kg_hab, orden, CAST(anio AS INTEGER) AS anio
FROM mother.residuos_generacion_paises
WHERE cod_pais IN ('ES', 'EU27_2020')
  AND anio = (SELECT max(anio) FROM mother.residuos_generacion_paises WHERE cod_pais = 'ES')
  AND cod_actividad <> 'TOTAL_HH'
ORDER BY orden, pais
```

```sql generacion_total
SELECT
    CAST(anio AS INTEGER) AS anio,
    max(total_kg_hab) FILTER (WHERE cod_pais = 'ES') AS es_kg,
    max(total_kg_hab) FILTER (WHERE cod_pais = 'EU27_2020') AS ue_kg,
    max(peligrosos_kg_hab) FILTER (WHERE cod_pais = 'ES') AS es_pel,
    max(peligrosos_kg_hab) FILTER (WHERE cod_pais = 'EU27_2020') AS ue_pel
FROM mother.residuos_generacion_paises
WHERE cod_actividad = 'TOTAL_HH' AND anio = (SELECT max(anio) FROM mother.residuos_generacion_paises WHERE cod_pais = 'ES')
GROUP BY anio
```

In {generacion_total[0]?.anio} Spain generated {formatNumber(generacion_total[0]?.es_kg, 0)} kilos of waste of all kinds per inhabitant, compared with an EU-27 average of {formatNumber(generacion_total[0]?.ue_kg, 0)}; of these, {formatNumber(generacion_total[0]?.es_pel, 0)} kilos were hazardous (EU-27: {formatNumber(generacion_total[0]?.ue_pel, 0)}). The gap with Europe comes mainly from mining and construction.

<BarChart
    data={generacion}
    x=actividad
    y=total_kg_hab
    series=pais
    type=grouped
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="kg per inhabitant"
    title="Waste generated by activity in {generacion[0]?.anio}"
    colorPalette={['#dc2626', '#2563eb']}
/>

```sql circularidad
SELECT anio, pais, circularidad_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND circularidad_pct IS NOT NULL
ORDER BY anio, pais
```

The **circular material use rate** measures what share of all the materials used by the economy comes from recycled waste. The EU aims to double it between 2020 and 2030.

<LineChart
    data={circularidad}
    x=anio
    y=circularidad_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% of materials used"
    title="Circular material use rate"
/>

## How much water do households use and how much is lost?

Water from public supply, according to the INE survey of the companies and councils that manage it (annual until 2020 and every two years since). **Real losses** are leaks and bursts in the network; **apparent losses** are water that is consumed but not metered or billed (meters that under-record, fraud, unmetered uses).

```sql agua_serie
SELECT anio, serie, litros, orden
FROM (
    SELECT anio, 'Consumo de los hogares' AS serie, hogares_l_hab_dia AS litros, 1 AS orden FROM mother.residuos_agua_ccaa WHERE cod = '00'
    UNION ALL SELECT anio, 'Pérdidas reales (fugas)', perdidas_reales_l_hab_dia, 2 FROM mother.residuos_agua_ccaa WHERE cod = '00'
    UNION ALL SELECT anio, 'Pérdidas aparentes', perdidas_aparentes_l_hab_dia, 3 FROM mother.residuos_agua_ccaa WHERE cod = '00'
)
WHERE litros IS NOT NULL
ORDER BY anio, orden
```

<LineChart
    data={agua_serie}
    x=anio
    y=litros
    series=serie
    xFmt='0'
    yFmt='0'
    yAxisTitle="litres per inhabitant per day"
    title="Spain: household water and network losses"
    colorPalette={['#0284c7', '#dc2626', '#f97316']}
/>

Each inhabitant used {formatNumber(kpi_agua[0]?.hogares_l_hab_dia, 0)} litres a day at home in {kpi_agua[0]?.anio}, compared with {formatNumber(kpi_agua[0]?.hogares_2000, 0)} in 2000. Network leaks lost {formatNumber(kpi_agua[0]?.perdidas_reales_l_hab_dia, 0)} litres per inhabitant per day, {formatNumber(kpi_agua[0]?.perdidas_reales_pct, 1)} % of the water that entered the network ({formatNumber(kpi_agua[0]?.perdidas_reales_miles_m3 / 1000, 0)} cubic hectometres a year). Including apparent losses, {formatNumber(kpi_agua[0]?.no_registrada_pct, 1)} % of the water is never recorded. SpainFacts calculation: the water lost through leaks equals the consumption of **{formatNumber(kpi_agua[0]?.hogares_equivalentes_perdidas / 1e6, 1)} million average-sized households**.

```sql agua_ccaa
SELECT
    cod AS cod_ccaa,
    nombre AS ccaa,
    CAST(anio AS INTEGER) AS anio,
    hogares_l_hab_dia,
    perdidas_reales_l_hab_dia,
    perdidas_aparentes_l_hab_dia,
    perdidas_reales_pct,
    no_registrada_pct,
    hogares_equivalentes_perdidas,
    coste_eur_m3_real,
    coste_suministro_eur_m3_real,
    coste_saneamiento_eur_m3_real,
    desalada_pct,
    anio_base
FROM mother.residuos_agua_ccaa
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.residuos_agua_ccaa)
ORDER BY hogares_l_hab_dia DESC
```

<MapaEspana
    data={agua_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod_ccaa"
    value="hogares_l_hab_dia"
    valueFmt="num0"
    colorPalette={['#e0f2fe', '#38bdf8', '#075985']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE"
    title="Water supplied to households, litres per inhabitant per day, {agua_ccaa[0]?.anio} (excluding Ceuta and Melilla)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'hogares_l_hab_dia', title: 'Households (litres per inhabitant per day)', fmt: 'num0'},
        {id: 'perdidas_reales_l_hab_dia', title: 'Leaks (litres per inhabitant per day)', fmt: 'num0'},
        {id: 'perdidas_reales_pct', title: 'Leaks (% of water supplied)', fmt: 'num1'}
    ]}
/>

```sql perdidas_ccaa
SELECT ccaa, tipo, litros, orden, total
FROM (
    SELECT ccaa, 'Pérdidas reales (fugas)' AS tipo, perdidas_reales_l_hab_dia AS litros, 1 AS orden, perdidas_reales_l_hab_dia + coalesce(perdidas_aparentes_l_hab_dia, 0) AS total FROM ${agua_ccaa}
    UNION ALL
    SELECT ccaa, 'Pérdidas aparentes', perdidas_aparentes_l_hab_dia, 2, perdidas_reales_l_hab_dia + coalesce(perdidas_aparentes_l_hab_dia, 0) FROM ${agua_ccaa}
)
ORDER BY total DESC, orden
```

<BarChart
    data={perdidas_ccaa}
    x=ccaa
    y=litros
    series=tipo
    type=stacked
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="litres per inhabitant per day"
    title="Water lost in the network per inhabitant, {agua_ccaa[0]?.anio}"
    colorPalette={['#dc2626', '#f97316']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

<DataTable data={agua_ccaa} rows=all>
    <Column id=ccaa title="Region" />
    <Column id=hogares_l_hab_dia title="Households (l/inhab./day)" fmt="num0" />
    <Column id=perdidas_reales_l_hab_dia title="Leaks (l/inhab./day)" fmt="num0" />
    <Column id=perdidas_reales_pct title="Leaks (% supplied)" fmt="num1" />
    <Column id=no_registrada_pct title="Unrecorded (%)" fmt="num1" />
    <Column id=hogares_equivalentes_perdidas title="Households equivalent to leaks" fmt="num0" />
</DataTable>

<p class="text-xs text-gray-500">Equivalent households (SpainFacts calculation): real losses in the year divided by the annual consumption of an average household in the region (household litres per inhabitant per day times 365 times average household size).</p>

## How much does water cost?

Unit cost of water: what companies and councils bill for supply and for sewerage and treatment, divided by the cubic metres billed, in **{kpi_agua[0]?.anio_base} euros**, adjusted for inflation. It is not the bill of a specific household: it mixes domestic and business tariffs and excludes VAT.

```sql coste_serie
SELECT anio, componente, eur_m3, orden
FROM (
    SELECT anio, 'Suministro' AS componente, coste_suministro_eur_m3_real AS eur_m3, 1 AS orden FROM mother.residuos_agua_ccaa WHERE cod = '00'
    UNION ALL SELECT anio, 'Alcantarillado y depuración', coste_saneamiento_eur_m3_real, 2 FROM mother.residuos_agua_ccaa WHERE cod = '00'
)
WHERE eur_m3 IS NOT NULL
ORDER BY anio, orden
```

<AreaChart
    data={coste_serie}
    x=anio
    y=eur_m3
    series=componente
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="€ per m³ ({kpi_agua[0]?.anio_base} euros)"
    title="Spain: unit cost of water adjusted for inflation"
    colorPalette={['#0284c7', '#7c3aed']}
/>

In {kpi_agua[0]?.anio} a cubic metre cost {formatNumber(kpi_agua[0]?.coste_eur_m3, 2)} € ({formatNumber(kpi_agua[0]?.coste_eur_m3_real, 2)} € in {kpi_agua[0]?.anio_base} euros), compared with {formatNumber(kpi_agua[0]?.coste_real_2000, 2)} € in {kpi_agua[0]?.anio_base} euros in 2000. The rise comes mainly from sanitation: the wastewater treatment required by the European urban wastewater directive.

```sql coste_ccaa
SELECT ccaa, componente, eur_m3, orden, total
FROM (
    SELECT ccaa, 'Suministro' AS componente, coste_suministro_eur_m3_real AS eur_m3, 1 AS orden, coste_eur_m3_real AS total FROM ${agua_ccaa}
    UNION ALL
    SELECT ccaa, 'Alcantarillado y depuración', coste_saneamiento_eur_m3_real, 2, coste_eur_m3_real FROM ${agua_ccaa}
)
ORDER BY total DESC, orden
```

<BarChart
    data={coste_ccaa}
    x=ccaa
    y=eur_m3
    series=componente
    type=stacked
    swapXY=true
    sort=false
    yFmt='0.00'
    yAxisTitle="€ per m³"
    title="Unit cost of water by region, {agua_ccaa[0]?.anio} ({agua_ccaa[0]?.anio_base} euros)"
    colorPalette={['#0284c7', '#7c3aed']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

## Who uses the water?

Fresh water abstracted from rivers, reservoirs and aquifers by sector, according to the data Spain reports to Eurostat (latest year: {captacion_es[0]?.anio}). Irrigated agriculture is by far the largest user; cooling water for power stations is almost all returned to the river.

```sql captacion_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    max(cuota_pct) FILTER (WHERE cod_sector = 'ABS_AGR') AS agricultura_pct,
    max(cuota_pct) FILTER (WHERE cod_sector = 'ABS_PWS') AS abastecimiento_pct,
    max(m3_hab) FILTER (WHERE cod_sector = 'ABST') AS total_m3_hab
FROM mother.residuos_agua_captacion_paises
WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM mother.residuos_agua_captacion_paises WHERE cod_pais = 'ES' AND cod_sector = 'ABST')
GROUP BY anio
```

```sql captacion_serie
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, sector, hm3, orden
FROM mother.residuos_agua_captacion_paises
WHERE cod_pais = 'ES' AND cod_sector <> 'ABST' AND anio >= 2000 AND hm3 IS NOT NULL
ORDER BY anio, orden
```

<BarChart
    data={captacion_serie}
    x=año
    y=hm3
    series=sector
    type=stacked
    sort=false
    yFmt='#,##0'
    yAxisTitle="cubic hectometres a year"
    title="Spain: fresh water abstracted by sector"
    colorPalette={['#65a30d', '#0284c7', '#a16207', '#94a3b8', '#a855f7']}
/>

In {captacion_es[0]?.anio} agriculture took {formatNumber(captacion_es[0]?.agricultura_pct, 0)} % of the water abstracted and the supply of towns and cities {formatNumber(captacion_es[0]?.abastecimiento_pct, 0)} %: in total, {formatNumber(captacion_es[0]?.total_m3_hab, 0)} m³ per inhabitant per year.

### Water stress: Spain compared with Europe

The **water exploitation index (WEI+)** compares the water consumed with the water renewed each year in rivers and aquifers. Above 20 % is considered water stress and above 40 %, severe stress. A national average hides a lot: stress is concentrated in some river basins and in the dry months.

```sql wei
SELECT anio, pais, wei_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND wei_pct IS NOT NULL
ORDER BY anio, pais
```

<LineChart
    data={wei}
    x=anio
    y=wei_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% of renewable resources"
    title="Water exploitation index (WEI+), national average"
>
    <ReferenceLine y=20 label="Water stress" color="#f97316" />
</LineChart>

```sql desalada
SELECT ccaa, desalada_pct
FROM ${agua_ccaa}
WHERE desalada_pct > 0
ORDER BY desalada_pct DESC
```

<BarChart
    data={desalada}
    x=ccaa
    y=desalada_pct
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="% of water abstracted for public supply"
    title="Desalinated water in urban supply, {agua_ccaa[0]?.anio}"
    colorPalette={['#0891b2']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

## Wastewater treatment, bathing water and protected areas

```sql naturaleza_ult
SELECT
    pais,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros países' END AS grupo,
    arg_max(depuracion_secundaria_pct, anio) FILTER (WHERE depuracion_secundaria_pct IS NOT NULL) AS depuracion_secundaria,
    arg_max(banos_costa_excelente_pct, anio) FILTER (WHERE banos_costa_excelente_pct IS NOT NULL) AS banos_costa,
    arg_max(banos_interior_excelente_pct, anio) FILTER (WHERE banos_interior_excelente_pct IS NOT NULL) AS banos_interior,
    arg_max(protegida_terrestre_pct, anio) FILTER (WHERE protegida_terrestre_pct IS NOT NULL) AS protegida_terrestre,
    arg_max(protegida_marina_pct, anio) FILTER (WHERE protegida_marina_pct IS NOT NULL) AS protegida_marina,
    arg_max(nitratos_mg_l, anio) FILTER (WHERE nitratos_mg_l IS NOT NULL) AS nitratos,
    CAST(max(anio) FILTER (WHERE depuracion_secundaria_pct IS NOT NULL) AS INTEGER) AS anio_depuracion,
    CAST(max(anio) FILTER (WHERE banos_costa_excelente_pct IS NOT NULL) AS INTEGER) AS anio_banos,
    CAST(max(anio) FILTER (WHERE protegida_terrestre_pct IS NOT NULL) AS INTEGER) AS anio_protegida
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
GROUP BY pais, cod_pais
ORDER BY CASE grupo WHEN 'España' THEN 0 WHEN 'UE-27' THEN 1 ELSE 2 END, pais
```

Urban wastewater **treatment** has been compulsory in the EU since 1991 (Directive 91/271/EEC). Spain has been convicted by the Court of Justice of the EU for agglomerations that did not treat wastewater as the directive requires (case C-205/17, 2018, with periodic penalty payments). In {naturaleza_ult[0]?.anio_depuracion}, {formatNumber(naturaleza_ult[0]?.depuracion_secundaria, 1)} % of the population was connected to a treatment plant with at least secondary (biological) treatment.

<DataTable data={naturaleza_ult} rows=all>
    <Column id=pais title="Country" />
    <Column id=depuracion_secundaria title="Population with secondary treatment (%)" fmt="num1" />
    <Column id=banos_costa title="Excellent coastal bathing water (%)" fmt="num1" />
    <Column id=banos_interior title="Excellent inland bathing water (%)" fmt="num1" />
    <Column id=protegida_terrestre title="Protected land area (%)" fmt="num1" />
    <Column id=protegida_marina title="Protected marine area (%)" fmt="num1" />
    <Column id=nitratos title="Nitrates in groundwater (mg/l)" fmt="num1" />
</DataTable>

<p class="text-xs text-gray-500">Latest year with data for each indicator and country: treatment and nitrates, up to {naturaleza_ult[0]?.anio_depuracion}; bathing water, {naturaleza_ult[0]?.anio_banos}; protected areas, {naturaleza_ult[0]?.anio_protegida}. A gap means the country does not report to Eurostat. 50 mg/l of nitrates is the drinking water limit.</p>

```sql banos_serie
SELECT anio, pais, banos_interior_excelente_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND banos_interior_excelente_pct IS NOT NULL
ORDER BY anio, pais
```

Spanish beaches have excellent water quality at {formatNumber(naturaleza_ult[0]?.banos_costa, 0)} % of the bathing sites assessed, but in rivers, lakes and reservoirs the share falls to {formatNumber(naturaleza_ult[0]?.banos_interior, 0)} %, below the European average.

<LineChart
    data={banos_serie}
    x=anio
    y=banos_interior_excelente_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% of bathing sites"
    title="Inland bathing sites with excellent quality"
/>

```sql nitratos_serie
SELECT anio, pais, nitratos_mg_l
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND nitratos_mg_l IS NOT NULL
ORDER BY anio, pais
```

**Nitrates** from fertilisers and slurry pollute aquifers. The average concentration in Spain's groundwater is among the highest of the countries reporting to Eurostat.

<LineChart
    data={nitratos_serie}
    x=anio
    y=nitratos_mg_l
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="mg/l of nitrates"
    title="Nitrates in groundwater (average of monitoring points)"
/>

Related: [reservoirs](/en/energia-clima/embalses), [air quality](/en/energia-clima/calidad-del-aire), [emissions](/en/energia-clima/emisiones) and [wildfires](/en/energia-clima/incendios).

---

## Sources and notes

- **Municipal waste by country**: Eurostat, [env_wasmun](https://ec.europa.eu/eurostat/databrowser/view/env_wasmun/default/table) (generation and treatment, kg per inhabitant and tonnes, since 1995). The recycling rate is material recycling plus composting and digestion over waste generated, like indicator [sdg_11_60](https://ec.europa.eu/eurostat/databrowser/view/sdg_11_60/default/table). Targets: [Directive (EU) 2018/851](https://eur-lex.europa.eu/eli/dir/2018/851/oj) and [Law 7/2022 on waste](https://www.boe.es/eli/es/l/2022/04/08/7/con) (55 % in 2025, 60 % in 2030, 65 % in 2035); maximum 10 % landfill in 2035: [Directive (EU) 2018/850](https://eur-lex.europa.eu/eli/dir/2018/850/oj) and [Royal Decree 646/2020](https://www.boe.es/eli/es/rd/2020/07/07/646/con).
- **Waste by region**: INE, [Statistics on waste collection and treatment](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176844&menu=resultados&idp=1254735976612), [table 67547](https://www.ine.es/jaxi/Tabla.htm?tpx=67547) (tonnes collected by type and region, since 2010; excluding Ceuta and Melilla). Kilos per inhabitant with the municipal register at 1 January (the INE uses the population at 1 July, so its figures differ by a few kilos). The total excludes construction and demolition waste and the «other» category, as the INE does.
- **Packaging**: Eurostat, [cei_wm020](https://ec.europa.eu/eurostat/databrowser/view/cei_wm020/default/table) (recycling rate with the method for the 2025 targets) and [env_waspac](https://ec.europa.eu/eurostat/databrowser/view/env_waspac/default/table) (packaging waste per inhabitant). Targets: [Directive (EU) 2018/852](https://eur-lex.europa.eu/eli/dir/2018/852/oj) and [Royal Decree 1055/2022 on packaging](https://www.boe.es/eli/es/rd/2022/12/27/1055/con).
- **Waste by activity**: Eurostat, [env_wasgen](https://ec.europa.eu/eurostat/databrowser/view/env_wasgen/default/table) (every two years). **Circular material use**: [env_ac_cur](https://ec.europa.eu/eurostat/databrowser/view/env_ac_cur/default/table).
- **Urban water by region**: INE, [Statistics on water supply and sanitation](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176834&menu=resultados&idp=1254735976602), 2000-2024 series: [per-inhabitant indicators](https://www.ine.es/jaxi/Tabla.htm?tpx=53454), [unit cost](https://www.ine.es/jaxi/Tabla.htm?tpx=53456), [volumes by user](https://www.ine.es/jaxi/Tabla.htm?tpx=53448), [unrecorded water](https://www.ine.es/jaxi/Tabla.htm?tpx=53447) and [abstraction by source](https://www.ine.es/jaxi/Tabla.htm?tpx=53445). Ceuta and Melilla appear together and are not included. Constant euros with the INE consumer price index. **Average household size**: INE, Continuous Population Statistics (since 2021).
- **Water abstraction by sector**: Eurostat, [env_wat_abs](https://ec.europa.eu/eurostat/databrowser/view/env_wat_abs/default/table) (Spain, up to 2020). **WEI+**: Eurostat and European Environment Agency, [sdg_06_60](https://ec.europa.eu/eurostat/databrowser/view/sdg_06_60/default/table).
- **Wastewater treatment**: Eurostat, [env_ww_con](https://ec.europa.eu/eurostat/databrowser/view/env_ww_con/default/table). **Bathing water**: [sdg_14_40](https://ec.europa.eu/eurostat/databrowser/view/sdg_14_40/default/table) (European Environment Agency data). **Nitrates**: [sdg_06_40](https://ec.europa.eu/eurostat/databrowser/view/sdg_06_40/default/table). **Protected areas**: [env_bio4](https://ec.europa.eu/eurostat/databrowser/view/env_bio4/default/table). Judgment of the Court of Justice of the EU of 25 July 2018, [case C-205/17](https://curia.europa.eu/juris/liste.jsf?num=C-205/17).
- **SpainFacts calculations**: years of delay of each country against the recycling and landfill targets, pace of separate collection in each region and water lost through leaks in equivalent households; method, exclusions and limitations in `docs/elaboracion-propia/residuos.md`.
- Licences: Eurostat, free reuse with attribution (CC BY 4.0); INE, free reuse with attribution.

<LastRefreshed prefix="Last data sync" />
