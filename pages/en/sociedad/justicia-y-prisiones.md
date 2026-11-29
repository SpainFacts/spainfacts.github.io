---
title: Justice, police and prisons
description: "Cases filed and pending in Spanish courts, waiting time by jurisdiction and region, judges and police officers per inhabitant, prisoners per 100,000 inhabitants since 1993 and public order spending, compared with Europe."
i18n_origen: c7285687aaa0
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../../../src/lib/utils.js';
</script>

```sql asuntos_es
SELECT anio, jurisdiccion, ingresados, resueltos, en_tramite, poblacion,
       ingresados_por_1000_hab, en_tramite_por_1000_hab, 1000.0 * resueltos / poblacion AS resueltos_por_1000_hab,
       tasa_resolucion, tasa_pendencia, tasa_congestion, meses_espera
FROM mother.justicia_asuntos
WHERE nivel = 'pais'
ORDER BY anio
```

```sql asuntos_total
SELECT * FROM ${asuntos_es} WHERE jurisdiccion = 'Total' ORDER BY anio
```

```sql resumen
SELECT
    u.anio,
    u.ingresados, u.ingresados_por_1000_hab, u.en_tramite, u.en_tramite_por_1000_hab, u.meses_espera, u.tasa_resolucion,
    p.ingresados_por_1000_hab AS lit_previo, p.meses_espera AS meses_previo,
    d.en_tramite AS tramite_2015, d.meses_espera AS meses_2015,
    100.0 * (u.en_tramite / d.en_tramite - 1) AS tramite_var_2015
FROM ${asuntos_total} u
LEFT JOIN ${asuntos_total} p ON p.anio = u.anio - 1
LEFT JOIN ${asuntos_total} d ON d.anio = 2015
WHERE u.anio = (SELECT max(anio) FROM ${asuntos_total})
```

```sql presos_es
SELECT anio, presos, presos_por_100k_hab, ocupacion_pct, presos_extranjeros_pct, presos_mujeres_pct,
       policias_por_100k_hab, jueces_por_100k_hab
FROM mother.justicia_europa
WHERE cod_pais = 'ES'
ORDER BY anio
```

```sql presos_ult
SELECT
    e.anio, e.presos, e.presos_por_100k_hab,
    (SELECT median(presos_por_100k_hab) FROM mother.justicia_europa x WHERE x.es_ue AND x.anio = e.anio) AS mediana_ue,
    (SELECT presos_por_100k_hab FROM mother.justicia_europa x WHERE x.cod_pais = 'ES' AND x.anio = 2009) AS presos_2009
FROM mother.justicia_europa e
WHERE e.cod_pais = 'ES' AND e.presos_por_100k_hab IS NOT NULL
ORDER BY e.anio DESC
LIMIT 1
```

```sql gasto_es
SELECT anio, gasto_eur_hab_real, gasto_eur_hab, gasto_pib_pct, anio_base
FROM mother.justicia_gasto_europa
WHERE cod_pais = 'ES' AND cofog = 'GF03' AND gasto_eur_hab_real IS NOT NULL
ORDER BY anio
```

```sql gasto_ult
SELECT
    e.anio, e.gasto_eur_hab_real, e.gasto_eur_hab, e.gasto_pib_pct, e.anio_base,
    u.gasto_eur_hab_real AS ue_eur_hab_real, u.gasto_pib_pct AS ue_pib_pct
FROM ${gasto_es} e
LEFT JOIN mother.justicia_gasto_europa u ON u.cod_pais = 'EU27_2020' AND u.cofog = 'GF03' AND u.anio = e.anio
ORDER BY e.anio DESC
LIMIT 1
```

# ⚖️ Justice, police and prisons

How many cases reach the courts and how many are left waiting, how long they take to resolve in each region, how many judges and police officers there are per inhabitant, how many people are in prison and how much it all costs, compared with Europe. Crimes known to the police and convictions are in [Crime](/en/sociedad/criminalidad).

<Grid cols=4>
    <KpiCard
        title="New cases in the courts"
        value={resumen[0]?.ingresados_por_1000_hab}
        formattedValue="{formatNumber(resumen[0]?.ingresados_por_1000_hab, 0)} per 1,000 inhab."
        period="{formatCompact(resumen[0]?.ingresados, 2)} cases in {resumen[0]?.anio}"
        change={resumen[0]?.lit_previo ? (100 * (resumen[0].ingresados_por_1000_hab / resumen[0].lit_previo - 1)).toFixed(1) : null}
        changeUnit=" %"
        changePeriod="vs. previous year"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.ingresados_por_1000_hab}))}
    />
    <KpiCard
        title="Pending cases"
        value={resumen[0]?.en_tramite_por_1000_hab}
        formattedValue="{formatNumber(resumen[0]?.en_tramite_por_1000_hab, 0)} per 1,000 inhab."
        period="{formatCompact(resumen[0]?.en_tramite, 2)} pending at the end of {resumen[0]?.anio}"
        change={resumen[0]?.tramite_var_2015 != null ? resumen[0].tramite_var_2015.toFixed(0) : null}
        changeUnit=" %"
        changePeriod="vs. 2015"
        direction="positive-down"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.en_tramite_por_1000_hab}))}
    />
    <KpiCard
        title="Estimated wait"
        value={resumen[0]?.meses_espera}
        formattedValue="{formatNumber(resumen[0]?.meses_espera, 1)} months"
        period="backlog at the {resumen[0]?.anio} resolution pace · own calculation"
        direction="positive-down"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.meses_espera}))}
    />
    <KpiCard
        title="Prisoners"
        value={presos_ult[0]?.presos_por_100k_hab}
        formattedValue="{formatNumber(presos_ult[0]?.presos_por_100k_hab, 0)} per 100,000 inhab."
        period="{formatNumber(presos_ult[0]?.presos, 0)} in {presos_ult[0]?.anio} · EU median: {formatNumber(presos_ult[0]?.mediana_ue, 0)}"
        source="Eurostat"
        sparklineData={presos_es.filter(d => d.presos_por_100k_hab != null).map(d => ({...d, y: d.presos_por_100k_hab}))}
    />
</Grid>

<p class="text-xs text-gray-500">Cases in all courts except the central bodies (Supreme Court, National High Court...). The estimated wait divides the cases pending at year end by those resolved during the year and converts it to months: it is a SpainFacts calculation, not the official duration, which is compared below. Prisoners: all prisons, including those run by Catalonia and the Basque Country.</p>

## Can the courts keep up?

```sql flujos
SELECT anio, 'Ingresados' AS serie, ingresados_por_1000_hab AS por_1000 FROM ${asuntos_total}
UNION ALL
SELECT anio, 'Resueltos', resueltos_por_1000_hab FROM ${asuntos_total}
UNION ALL
SELECT anio, 'Pendientes al final del año', en_tramite_por_1000_hab FROM ${asuntos_total}
ORDER BY anio, serie
```

In {resumen[0]?.anio} the courts received {formatNumber(resumen[0]?.ingresados_por_1000_hab, 0)} cases per 1,000 inhabitants and resolved {formatNumber(resumen[0]?.tasa_resolucion / 0.01, 0)} for every 100 that came in. At year end {formatCompact(resumen[0]?.en_tramite, 2)} cases were pending, {formatNumber(resumen[0]?.tramite_var_2015, 0)} % more than in 2015. At that year's pace, the courts would need {formatNumber(resumen[0]?.meses_espera, 1)} months to clear the backlog, compared with {formatNumber(resumen[0]?.meses_2015, 1)} in 2015.

<LineChart
    data={flujos}
    x=anio
    y=por_1000
    series=serie
    xFmt="####"
    yFmt=num0
    yAxisTitle="cases per 1,000 inhabitants"
    seriesColors={{'Ingresados': '#1d4ed8', 'Resueltos': '#0f766e', 'Pendientes al final del año': '#b91c1c'}}
    title="Cases filed, resolved and pending per 1,000 inhabitants, all jurisdictions"
/>

```sql espera_jur
SELECT anio, jurisdiccion, meses_espera
FROM ${asuntos_es}
WHERE jurisdiccion <> 'Total'
ORDER BY anio, jurisdiccion
```

<LineChart
    data={espera_jur}
    x=anio
    y=meses_espera
    series=jurisdiccion
    xFmt="####"
    yFmt=num1
    yMin=0
    yAxisTitle="months"
    colorPalette={['#1d4ed8', '#7c3aed', '#b91c1c', '#0f766e']}
    title="Estimated wait by jurisdiction: months to clear the backlog at each year's pace (own calculation)"
/>

<p class="text-xs text-gray-500">Criminal courts resolve quickly because most of their cases are investigating-court proceedings that are dismissed early; in 2015 minor offences (faltas) were removed from the Criminal Code and the number of criminal cases fell sharply. Labour cases (dismissals, wage claims, Social Security) and administrative litigation (lawsuits against the Administration) take the longest.</p>

```sql tasas_jur
SELECT jurisdiccion, ingresados_por_1000_hab, tasa_resolucion, tasa_pendencia, tasa_congestion, meses_espera, en_tramite
FROM ${asuntos_es}
WHERE anio = (SELECT max(anio) FROM ${asuntos_es})
ORDER BY CASE jurisdiccion WHEN 'Total' THEN 9 ELSE 1 END, jurisdiccion
```

<DataTable data={tasas_jur} rows=all>
    <Column id=jurisdiccion title="Jurisdiction" />
    <Column id=ingresados_por_1000_hab title="Filed per 1,000 inhab." fmt=num1 />
    <Column id=en_tramite title="Pending at year end" fmt=num0 />
    <Column id=tasa_resolucion title="Clearance rate" fmt=num2 />
    <Column id=tasa_pendencia title="Pending rate" fmt=num2 />
    <Column id=tasa_congestion title="Congestion rate" fmt=num2 />
    <Column id=meses_espera title="Estimated wait (months)" fmt=num1 contentType=bar barColor="#fecaca" />
</DataTable>

<p class="text-xs text-gray-500">CGPJ indicators for {resumen[0]?.anio}. Clearance rate: resolved divided by filed (above 1, more is resolved than comes in and the backlog shrinks). Pending rate: pending at year end divided by resolved. Congestion rate: pending at the start plus filed, divided by resolved.</p>

## Where is the wait longest?

```sql jurisdicciones
SELECT jurisdiccion, CASE jurisdiccion WHEN 'Total' THEN 0 WHEN 'Civil' THEN 1 WHEN 'Penal' THEN 2 WHEN 'Contencioso-administrativa' THEN 3 ELSE 4 END AS orden
FROM (SELECT DISTINCT jurisdiccion FROM mother.justicia_asuntos)
ORDER BY orden
```

<Dropdown data={jurisdicciones} name=jur value=jurisdiccion order=orden title="Jurisdiction" defaultValue="Total" />

```sql ccaa_espera
SELECT a.cod, a.nombre AS comunidad, t.ruta, a.anio, a.meses_espera, a.ingresados_por_1000_hab, a.en_tramite_por_1000_hab,
       a.tasa_resolucion, a.tasa_congestion, a.en_tramite
FROM mother.justicia_asuntos a
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = a.cod
WHERE a.nivel = 'ccaa' AND a.jurisdiccion = '${inputs.jur.value}'
  AND a.anio = (SELECT max(anio) FROM mother.justicia_asuntos)
ORDER BY a.meses_espera DESC
```

```sql ccaa_extremos
SELECT
    (SELECT comunidad FROM ${ccaa_espera} ORDER BY meses_espera DESC LIMIT 1) AS max_nombre,
    (SELECT meses_espera FROM ${ccaa_espera} ORDER BY meses_espera DESC LIMIT 1) AS max_meses,
    (SELECT comunidad FROM ${ccaa_espera} ORDER BY meses_espera LIMIT 1) AS min_nombre,
    (SELECT meses_espera FROM ${ccaa_espera} ORDER BY meses_espera LIMIT 1) AS min_meses,
    (SELECT max(anio) FROM ${ccaa_espera}) AS anio
```

With the cases pending and resolved in {ccaa_extremos[0]?.anio} in the selected jurisdiction ({inputs.jur.value}), the longest estimated wait is in {ccaa_extremos[0]?.max_nombre} ({formatNumber(ccaa_extremos[0]?.max_meses, 1)} months) and the shortest in {ccaa_extremos[0]?.min_nombre} ({formatNumber(ccaa_extremos[0]?.min_meses, 1)} months).

<MapaEspana
    data={ccaa_espera}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="meses_espera"
    valueFmt="num1"
    link="ruta"
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: CGPJ"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'meses_espera', title: 'Estimated wait (months)', fmt: 'num1'},
        {id: 'ingresados_por_1000_hab', title: 'Filed per 1,000 inhab.', fmt: 'num1'},
        {id: 'en_tramite', title: 'Pending', fmt: 'num0'}
    ]}
/>

<DataTable data={ccaa_espera} rows=all link=ruta showLinkCol=false>
    <Column id=comunidad title="Region (High Court)" />
    <Column id=meses_espera title="Estimated wait (months)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=ingresados_por_1000_hab title="Filed per 1,000 inhab." fmt=num1 />
    <Column id=en_tramite_por_1000_hab title="Pending per 1,000 inhab." fmt=num1 />
    <Column id=tasa_resolucion title="Clearance rate" fmt=num2 />
    <Column id=tasa_congestion title="Congestion rate" fmt=num2 />
</DataTable>

```sql ccaa_serie
SELECT anio, nombre AS comunidad, meses_espera
FROM mother.justicia_asuntos
WHERE nivel = 'ccaa' AND jurisdiccion = '${inputs.jur.value}'
ORDER BY anio
```

<LineChart
    data={ccaa_serie}
    x=anio
    y=meses_espera
    series=comunidad
    xFmt="####"
    yFmt=num1
    yMin=0
    yAxisTitle="months"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Estimated wait by region since 2001 ({inputs.jur.value}, own calculation)"
/>

<p class="text-xs text-gray-500">Each region is the territory of its High Court of Justice (TSJ); Andalusia's includes Ceuta and Melilla, whose population is added. The wait is an average of all pending work: an urgent dismissal case is resolved sooner than an ordinary lawsuit, and a court with many old stalled cases lengthens the average.</p>

### The official duration: how long finished cases took

```sql organos
SELECT DISTINCT organo, CASE WHEN organo = 'Juzgados de lo social' THEN 0 ELSE 1 END AS orden
FROM mother.justicia_duraciones
ORDER BY orden, organo
```

```sql duraciones_es
SELECT organo, meses, anio
FROM mother.justicia_duraciones
WHERE cod = '00' AND anio = (SELECT max(anio) FROM mother.justicia_duraciones)
ORDER BY meses DESC
```

```sql contraste
SELECT
    max(d.anio) AS anio,
    max(d.meses) FILTER (WHERE d.organo = 'Juzgados de lo social') AS social_oficial,
    max(a.meses_espera) FILTER (WHERE a.jurisdiccion = 'Social') AS social_propia,
    max(d.meses) FILTER (WHERE d.organo = 'Primera instancia (civil)') AS civil_oficial,
    max(a.meses_espera) FILTER (WHERE a.jurisdiccion = 'Civil') AS civil_propia,
    max(d.meses) FILTER (WHERE d.organo = 'Juzgados de lo contencioso-administrativo') AS conten_oficial,
    max(a.meses_espera) FILTER (WHERE a.jurisdiccion = 'Contencioso-administrativa') AS conten_propia
FROM mother.justicia_duraciones d
JOIN mother.justicia_asuntos a ON a.nivel = 'pais' AND a.anio = d.anio
WHERE d.cod = '00' AND d.anio = (SELECT max(anio) FROM mother.justicia_duraciones)
```

The CGPJ also estimates how long, on average, the cases finished each year lasted in each type of court. In {contraste[0]?.anio} it was {formatNumber(contraste[0]?.social_oficial, 1)} months in the labour courts (the own estimate for the whole labour jurisdiction gives {formatNumber(contraste[0]?.social_propia, 1)}), {formatNumber(contraste[0]?.civil_oficial, 1)} in civil first-instance courts ({formatNumber(contraste[0]?.civil_propia, 1)} for the whole civil jurisdiction) and {formatNumber(contraste[0]?.conten_oficial, 1)} in the administrative courts ({formatNumber(contraste[0]?.conten_propia, 1)}). The two figures measure different things: the official one, how long finished cases took; the own one, how long it would take to clear what is waiting.

<BarChart
    data={duraciones_es}
    x=organo
    y=meses
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#1d4ed8"
    yAxisTitle="months"
    title="Average estimated duration of cases finished in {duraciones_es[0]?.anio}, by type of court (Spain)"
/>

<Dropdown data={organos} name=organo value=organo order=orden title="Type of court" defaultValue="Juzgados de lo social" />

```sql duracion_ccaa
SELECT nombre AS comunidad, meses, anio
FROM mother.justicia_duraciones
WHERE organo = '${inputs.organo.value}' AND anio = (SELECT max(anio) FROM mother.justicia_duraciones)
ORDER BY meses DESC
```

```sql duracion_serie
SELECT anio, nombre, meses
FROM mother.justicia_duraciones
WHERE organo = '${inputs.organo.value}' AND cod IN ('00', '13', '09', '01', '14', '10')
ORDER BY anio
```

<BarChart
    data={duracion_ccaa}
    x=comunidad
    y=meses
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#7c3aed"
    yAxisTitle="months"
    title="{inputs.organo.value}: average estimated duration by region in {duracion_ccaa[0]?.anio}"
/>

<LineChart
    data={duracion_serie}
    x=anio
    y=meses
    series=nombre
    xFmt="####"
    yFmt=num1
    yMin=0
    yAxisTitle="months"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="{inputs.organo.value}: average estimated duration since 2002 in Spain and some regions"
/>

## How many lawsuits per inhabitant

```sql provincias
SELECT a.cod AS cod_prov, a.nombre AS provincia, t.ruta, a.anio, a.ingresados_por_1000_hab, a.meses_espera, a.ingresados
FROM mother.justicia_asuntos a
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = a.cod
WHERE a.nivel = 'provincia' AND a.jurisdiccion = 'Total'
  AND a.anio = (SELECT max(anio) FROM mother.justicia_asuntos WHERE nivel = 'provincia')
ORDER BY a.ingresados_por_1000_hab DESC
```

```sql provincias_extremos
SELECT
    (SELECT provincia FROM ${provincias} ORDER BY ingresados_por_1000_hab DESC LIMIT 1) AS max_nombre,
    (SELECT ingresados_por_1000_hab FROM ${provincias} ORDER BY ingresados_por_1000_hab DESC LIMIT 1) AS max_valor,
    (SELECT provincia FROM ${provincias} ORDER BY ingresados_por_1000_hab LIMIT 1) AS min_nombre,
    (SELECT ingresados_por_1000_hab FROM ${provincias} ORDER BY ingresados_por_1000_hab LIMIT 1) AS min_valor,
    (SELECT max(anio) FROM ${provincias}) AS anio
```

The litigation rate (cases filed in the courts per 1,000 inhabitants) in {provincias_extremos[0]?.anio} was {formatNumber(provincias_extremos[0]?.max_valor, 0)} in {provincias_extremos[0]?.max_nombre} and {formatNumber(provincias_extremos[0]?.min_valor, 0)} in {provincias_extremos[0]?.min_nombre}. All cases count, including the criminal ones opened when the police report a crime, so provinces with more tourism and more recorded crime come out higher.

<MapaEspana
    data={provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="ingresados_por_1000_hab"
    valueFmt="num0"
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: CGPJ"
    title="Cases filed per 1,000 inhabitants in each province ({provincias_extremos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'ingresados_por_1000_hab', title: 'Filed per 1,000 inhab.', fmt: 'num0'},
        {id: 'meses_espera', title: 'Estimated wait (months)', fmt: 'num1'},
        {id: 'ingresados', title: 'Cases filed', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">CGPJ provincial data, without Ceuta or Melilla. Cases in the courts based in the province.</p>

## How many judges and police officers are there?

```sql jueces_paises
WITH u AS (
    SELECT cod_pais, max(anio) AS anio FROM mother.justicia_europa
    WHERE jueces_por_100k_hab IS NOT NULL GROUP BY cod_pais
)
SELECT e.pais, e.anio, e.jueces_por_100k_hab,
       CASE WHEN e.cod_pais = 'ES' THEN 'España' ELSE 'Otros países' END AS grupo
FROM mother.justicia_europa e
JOIN u USING (cod_pais, anio)
WHERE e.anio >= (SELECT max(anio) FROM mother.justicia_europa WHERE jueces_por_100k_hab IS NOT NULL) - 4
ORDER BY e.jueces_por_100k_hab DESC
```

```sql policias_paises
WITH u AS (
    SELECT cod_pais, max(anio) AS anio FROM mother.justicia_europa
    WHERE policias_por_100k_hab IS NOT NULL GROUP BY cod_pais
)
SELECT e.pais, e.anio, e.policias_por_100k_hab,
       CASE WHEN e.cod_pais = 'ES' THEN 'España' ELSE 'Otros países' END AS grupo
FROM mother.justicia_europa e
JOIN u USING (cod_pais, anio)
WHERE e.anio >= (SELECT max(anio) FROM mother.justicia_europa WHERE policias_por_100k_hab IS NOT NULL) - 4
ORDER BY e.policias_por_100k_hab DESC
```

```sql personal_resumen
SELECT
    (SELECT anio FROM ${jueces_paises} WHERE grupo = 'España') AS anio_jueces,
    (SELECT jueces_por_100k_hab FROM ${jueces_paises} WHERE grupo = 'España') AS jueces_es,
    (SELECT median(jueces_por_100k_hab) FROM ${jueces_paises}) AS jueces_mediana,
    (SELECT count(*) FROM ${jueces_paises}) AS jueces_paises,
    (SELECT count(*) FROM ${jueces_paises} WHERE jueces_por_100k_hab < (SELECT jueces_por_100k_hab FROM ${jueces_paises} WHERE grupo = 'España')) AS jueces_menos,
    (SELECT jueces_por_100k_hab FROM mother.justicia_europa WHERE cod_pais = 'ES' AND anio = 2016) AS jueces_es_2016,
    (SELECT anio FROM ${policias_paises} WHERE grupo = 'España') AS anio_policias,
    (SELECT policias_por_100k_hab FROM ${policias_paises} WHERE grupo = 'España') AS policias_es,
    (SELECT median(policias_por_100k_hab) FROM ${policias_paises}) AS policias_mediana,
    (SELECT count(*) FROM ${policias_paises}) AS policias_paises,
    (SELECT count(*) FROM ${policias_paises} WHERE policias_por_100k_hab > (SELECT policias_por_100k_hab FROM ${policias_paises} WHERE grupo = 'España')) AS policias_mas
```

According to what each country reports to Eurostat, Spain had {formatNumber(personal_resumen[0]?.policias_es, 0)} police officers per 100,000 inhabitants in {personal_resumen[0]?.anio_policias} (median of the {personal_resumen[0]?.policias_paises} European countries with data: {formatNumber(personal_resumen[0]?.policias_mediana, 0)}); {personal_resumen[0]?.policias_mas} countries have more. In professional judges, {formatNumber(personal_resumen[0]?.jueces_es, 1)} per 100,000 inhabitants in {personal_resumen[0]?.anio_jueces}, against a median of {formatNumber(personal_resumen[0]?.jueces_mediana, 1)}.

<BarChart
    data={policias_paises}
    x=pais
    y=policias_por_100k_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt=num0
    seriesColors={{'España': '#b91c1c', 'Otros países': '#9ca3af'}}
    yAxisTitle="per 100,000 inhabitants"
    title="Police officers per 100,000 inhabitants (latest year for each country)"
/>

<BarChart
    data={jueces_paises}
    x=pais
    y=jueces_por_100k_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt=num1
    seriesColors={{'España': '#b91c1c', 'Otros países': '#9ca3af'}}
    yAxisTitle="per 100,000 inhabitants"
    title="Professional judges per 100,000 inhabitants (latest year for each country)"
/>

<p class="text-xs text-gray-500">Eurostat (crim_just_job). Spain's number of judges halves between 2016 ({formatNumber(personal_resumen[0]?.jueces_es_2016, 1)} per 100,000) and 2017 because of a change in what Spain reports, not because there are fewer judges: compare with caution. Countries with career judges recruited young (Germany, Central and Eastern Europe) have many more per inhabitant than those that appoint senior lawyers as judges or use lay judges. Police officers include the Guardia Civil and regional and local police forces.</p>

```sql personal_serie
SELECT pais, anio, policias_por_100k_hab
FROM mother.justicia_europa
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT') AND policias_por_100k_hab IS NOT NULL
ORDER BY anio
```

<LineChart
    data={personal_serie}
    x=anio
    y=policias_por_100k_hab
    series=pais
    xFmt="####"
    yFmt=num0
    legend=true
    yAxisTitle="per 100,000 inhabitants"
    title="Police officers per 100,000 inhabitants: Spain and reference countries"
/>

### Police officers by region

```sql policias_ccaa
SELECT p.cod, p.nombre AS comunidad, p.cuerpo, p.efectivos, p.efectivos_por_100k_hab, p.fecha, tot.efectivos_por_100k_hab AS total_100k
FROM mother.justicia_policias_ccaa p
JOIN mother.justicia_policias_ccaa tot ON tot.fecha = p.fecha AND tot.nivel = p.nivel AND tot.cod = p.cod AND tot.cuerpo = 'Total'
WHERE p.nivel = 'ccaa' AND p.cuerpo <> 'Total'
  AND p.fecha = (SELECT max(fecha) FROM mother.justicia_policias_ccaa)
ORDER BY tot.efectivos_por_100k_hab DESC, p.cuerpo
```

```sql policias_es
SELECT fecha, efectivos, efectivos_por_100k_hab,
       strftime(fecha, '%m/%Y') AS mes
FROM mother.justicia_policias_ccaa
WHERE nivel = 'pais' AND cuerpo = 'Total'
ORDER BY fecha
```

According to the public employment register, in {policias_es[policias_es.length - 1]?.mes} there were {formatNumber(policias_es[policias_es.length - 1]?.efectivos, 0)} officers of the Policía Nacional, the Guardia Civil and the regional police forces, {formatNumber(policias_es[policias_es.length - 1]?.efectivos_por_100k_hab, 0)} per 100,000 inhabitants, not counting local police.

<BarChart
    data={policias_ccaa}
    x=comunidad
    y=efectivos_por_100k_hab
    series=cuerpo
    type=stacked
    swapXY=true
    sort=false
    yFmt=num0
    seriesColors={{'Policía Nacional y Guardia Civil': '#1d4ed8', 'Policías autonómicas': '#f59e0b'}}
    yAxisTitle="officers per 100,000 inhabitants"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Policía Nacional, Guardia Civil and regional police per 100,000 inhabitants"
/>

<p class="text-xs text-gray-500">Statistical bulletin of public sector staff (Ministry of Territorial Policy). Regional police: Ertzaintza, Mossos d'Esquadra, Policía Foral de Navarra and Policía Canaria. The headquarters of the Policía Nacional and the Guardia Civil count in Madrid; Ceuta and Melilla have a large presence because of the border. Local police are not shown separately in the bulletin.</p>

## How many people are in prison?

```sql presos_serie
SELECT pais, anio, presos_por_100k_hab
FROM mother.justicia_europa
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT') AND presos_por_100k_hab IS NOT NULL
UNION ALL
SELECT 'Mediana UE', anio, median(presos_por_100k_hab)
FROM mother.justicia_europa
WHERE es_ue AND presos_por_100k_hab IS NOT NULL
GROUP BY anio
HAVING count(*) >= 20
ORDER BY anio
```

```sql presos_max
SELECT anio, presos_por_100k_hab, presos FROM ${presos_es} WHERE presos_por_100k_hab IS NOT NULL ORDER BY presos_por_100k_hab DESC LIMIT 1
```

Spain reached {formatNumber(presos_max[0]?.presos_por_100k_hab, 0)} prisoners per 100,000 inhabitants in {presos_max[0]?.anio}, one of the highest rates in Western Europe. Since then it has fallen to {formatNumber(presos_ult[0]?.presos_por_100k_hab, 0)} in {presos_ult[0]?.anio}, close to France and Portugal and above Germany and Italy.

<LineChart
    data={presos_serie}
    x=anio
    y=presos_por_100k_hab
    series=pais
    xFmt="####"
    yFmt=num0
    legend=true
    yMin=0
    seriesColors={{'España': '#b91c1c', 'Mediana UE': '#111827', 'Alemania': '#9ca3af', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    yAxisTitle="prisoners per 100,000 inhabitants"
    title="Prisoners per 100,000 inhabitants since 1993"
/>

```sql presos_paises
WITH u AS (
    SELECT cod_pais, max(anio) AS anio FROM mother.justicia_europa
    WHERE presos_por_100k_hab IS NOT NULL AND anio >= (SELECT max(anio) FROM mother.justicia_europa) - 4
    GROUP BY cod_pais
)
SELECT e.pais, e.anio, e.presos_por_100k_hab, e.ocupacion_pct, e.presos_extranjeros_pct,
       CASE WHEN e.cod_pais = 'ES' THEN 'España' ELSE 'Otros países' END AS grupo
FROM mother.justicia_europa e
JOIN u USING (cod_pais, anio)
ORDER BY e.presos_por_100k_hab DESC
```

<BarChart
    data={presos_paises}
    x=pais
    y=presos_por_100k_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt=num0
    seriesColors={{'España': '#b91c1c', 'Otros países': '#9ca3af'}}
    yAxisTitle="prisoners per 100,000 inhabitants"
    title="Prisoners per 100,000 inhabitants in Europe (latest year for each country)"
/>

### Pre-trial detainees, women and foreigners

```sql situacion
SELECT anio, CASE WHEN situacion = 'Penados con preventivas' THEN 'Penados' WHEN situacion = 'Otras' THEN 'Medidas de seguridad y otras' WHEN situacion = 'Medidas de seguridad' THEN 'Medidas de seguridad y otras' ELSE situacion END AS situacion,
       sum(presos) AS presos
FROM mother.justicia_presos_situacion
WHERE situacion <> 'Total'
GROUP BY 1, 2
ORDER BY anio, situacion
```

```sql situacion_ult
SELECT anio, pct_del_total, presos FROM mother.justicia_presos_situacion
WHERE situacion = 'Preventivos' AND anio IN ((SELECT max(anio) FROM mother.justicia_presos_situacion), 2008)
ORDER BY anio DESC
```

On 31 December {situacion_ult[0]?.anio}, {formatNumber(situacion_ult[0]?.pct_del_total, 0)} % of prisoners ({formatNumber(situacion_ult[0]?.presos, 0)}) were on remand, awaiting trial or a final sentence, compared with {formatNumber(situacion_ult[1]?.pct_del_total, 0)} % in 2008. {formatNumber(presos_es[presos_es.length - 1]?.presos_extranjeros_pct, 0)} % of prisoners were foreign nationals and {formatNumber(presos_es.filter(d => d.presos_mujeres_pct != null).slice(-1)[0]?.presos_mujeres_pct, 0)} % women.

<BarChart
    data={situacion}
    x=anio
    y=presos
    series=situacion
    type=stacked100
    xFmt="####"
    seriesColors={{'Preventivos': '#f59e0b', 'Penados': '#1d4ed8', 'Medidas de seguridad y otras': '#9ca3af'}}
    title="Prisoners by legal status on 31 December (% of total)"
/>

```sql perfil
SELECT anio, 'Extranjeros' AS grupo, presos_extranjeros_pct AS pct FROM ${presos_es} WHERE presos_extranjeros_pct IS NOT NULL
UNION ALL
SELECT anio, 'Mujeres', presos_mujeres_pct FROM ${presos_es} WHERE presos_mujeres_pct IS NOT NULL
ORDER BY anio, grupo
```

<LineChart
    data={perfil}
    x=anio
    y=pct
    series=grupo
    xFmt="####"
    yFmt='0"%"'
    yMin=0
    seriesColors={{'Extranjeros': '#7c3aed', 'Mujeres': '#db2777'}}
    yAxisTitle="% of prisoners"
    title="Foreigners and women as % of prisoners (Spain)"
/>

<p class="text-xs text-gray-500">The share of foreigners in prison cannot simply be compared with their weight in the population: some foreign prisoners did not live in Spain, and the foreign population is younger and has more men. The adjustment for age, sex and visitors is in <a class="underline" href="/en/sociedad/criminalidad">Crime</a>.</p>

### For which offence

```sql delitos_ult
SELECT delito, penados, pct_del_total, mujeres_pct, anio
FROM mother.justicia_presos_delito
WHERE anio = (SELECT max(anio) FROM mother.justicia_presos_delito) AND delito NOT IN ('Total', 'No consta el delito', 'Por faltas')
ORDER BY penados DESC
```

```sql delitos_serie
SELECT d.anio, d.delito, 100000.0 * d.penados / p.poblacion AS penados_por_100k_hab
FROM mother.justicia_presos_delito d
JOIN mother.justicia_presos_ccaa p ON p.nivel = 'pais' AND p.anio = d.anio
WHERE d.delito IN ('Contra el patrimonio y el orden socioeconómico', 'Contra la salud pública', 'Contra la libertad sexual', 'Violencia de género', 'Homicidio y sus formas', 'Lesiones')
ORDER BY d.anio, d.delito
```

<BarChart
    data={delitos_ult}
    x=delito
    y=pct_del_total
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#1d4ed8"
    yAxisTitle="% of sentenced prisoners"
    title="Sentenced prisoners by main offence on 31 December {delitos_ult[0]?.anio} (% of total)"
/>

<LineChart
    data={delitos_serie}
    x=anio
    y=penados_por_100k_hab
    series=delito
    xFmt="####"
    yFmt=num1
    legend=true
    yMin=0
    yAxisTitle="sentenced prisoners per 100,000 inhabitants"
    title="Sentenced prisoners for some offences, per 100,000 inhabitants"
/>

<p class="text-xs text-gray-500">Main offence of each sentenced prisoner (1995 Criminal Code). Drug trafficking offences (against public health) have fallen to less than half since 2009; gender violence is counted separately since 2012.</p>

### Places and occupancy

```sql ocupacion
SELECT pais, anio, ocupacion_pct
FROM mother.justicia_europa
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT') AND ocupacion_pct IS NOT NULL
ORDER BY anio
```

```sql ocupacion_ult
SELECT
    (SELECT ocupacion_pct FROM mother.justicia_europa WHERE cod_pais = 'ES' AND ocupacion_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS es,
    (SELECT anio FROM mother.justicia_europa WHERE cod_pais = 'ES' AND ocupacion_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS anio,
    (SELECT count(*) FROM ${presos_paises} WHERE ocupacion_pct > 100) AS paises_hacinados,
    (SELECT count(*) FROM ${presos_paises} WHERE ocupacion_pct IS NOT NULL) AS paises
```

Spanish prisons are not full: in {ocupacion_ult[0]?.anio} prisoners occupied {formatNumber(ocupacion_ult[0]?.es, 0)} % of the official places. In {ocupacion_ult[0]?.paises_hacinados} of the {ocupacion_ult[0]?.paises} European countries with data there are more prisoners than places, among them France and Italy.

<LineChart
    data={ocupacion}
    x=anio
    y=ocupacion_pct
    series=pais
    xFmt="####"
    yFmt='0"%"'
    legend=true
    yAxisTitle="prisoners as % of places"
    title="Prison occupancy: prisoners as % of official places"
/>

### By region

```sql presos_ccaa
SELECT p.cod, p.nombre AS comunidad, t.ruta, p.anio, p.presos, p.presos_por_100k_hab, p.mujeres_pct
FROM mother.justicia_presos_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod
WHERE p.nivel = 'ccaa' AND p.anio = (SELECT max(anio) FROM mother.justicia_presos_ccaa)
ORDER BY p.presos_por_100k_hab DESC
```

<MapaEspana
    data={presos_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="presos_por_100k_hab"
    valueFmt="num0"
    link="ruta"
    colorPalette={['#f5f3ff', '#a78bfa', '#4c1d95']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Instituciones Penitenciarias"
    title="Prisoners in each region's prisons per 100,000 inhabitants ({presos_ccaa[0]?.anio})"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'presos_por_100k_hab', title: 'Prisoners per 100,000 inhab.', fmt: 'num0'},
        {id: 'presos', title: 'Prisoners', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Prisoners held in the prisons located in each region on 31 December, not prisoners from that region: regions with large prisons (Castile and León, Ceuta, Melilla) come out high and those with few, low. Population on 1 January of the following year.</p>

## The prisoners/crime paradox

```sql paradoja_es
WITH p AS (
    SELECT anio, presos_por_100k_hab FROM mother.justicia_europa WHERE cod_pais = 'ES' AND anio >= 2010 AND presos_por_100k_hab IS NOT NULL
),
d AS (
    SELECT anio, max(tasa_1000) AS tasa_1000 FROM mother.crimen_serie_larga
    WHERE nivel = 'pais' AND tipologia = 'TOTAL INFRACCIONES PENALES' GROUP BY anio
),
b AS (
    SELECT (SELECT presos_por_100k_hab FROM p WHERE anio = 2010) AS p0, (SELECT tasa_1000 FROM d WHERE anio = 2010) AS d0
)
SELECT p.anio, 'Presos por 100.000 habitantes' AS serie, 100 * p.presos_por_100k_hab / b.p0 AS indice FROM p, b
UNION ALL
SELECT d.anio, 'Infracciones penales conocidas por 1.000 habitantes', 100 * d.tasa_1000 / b.d0 FROM d, b
ORDER BY anio, serie
```

```sql paradoja_paises
WITH u AS (
    SELECT cod_pais, max(anio) AS anio FROM mother.justicia_europa
    WHERE presos_por_100_delitos IS NOT NULL AND anio >= (SELECT max(anio) FROM mother.justicia_europa) - 4
    GROUP BY cod_pais
)
SELECT e.pais, e.cod_pais, e.anio, e.presos_por_100k_hab, e.homicidios_por_100k_hab, e.delitos_cesta_por_100k_hab, e.presos_por_100_delitos,
       e.presos_por_100k_hab / nullif(e.homicidios_por_100k_hab, 0) AS presos_por_homicidio,
       CASE WHEN e.cod_pais = 'ES' THEN 'España' ELSE 'Otros países' END AS grupo
FROM mother.justicia_europa e
JOIN u USING (cod_pais, anio)
ORDER BY e.presos_por_100_delitos DESC
```

```sql paradoja_es_ult
SELECT
    (SELECT max(anio) FROM ${paradoja_es} WHERE serie LIKE 'Presos%') AS anio_presos,
    (SELECT indice FROM ${paradoja_es} WHERE serie LIKE 'Presos%' ORDER BY anio DESC LIMIT 1) - 100 AS var_presos,
    (SELECT max(anio) FROM ${paradoja_es} WHERE serie LIKE 'Infracciones%') AS anio_delitos,
    (SELECT indice FROM ${paradoja_es} WHERE serie LIKE 'Infracciones%' ORDER BY anio DESC LIMIT 1) - 100 AS var_delitos
```

```sql paradoja_vecinos
SELECT
    max(presos_por_100_delitos) FILTER (WHERE cod_pais = 'FR') AS fr,
    max(presos_por_100_delitos) FILTER (WHERE cod_pais = 'DE') AS de,
    max(presos_por_100_delitos) FILTER (WHERE cod_pais = 'NL') AS nl,
    max(delitos_cesta_por_100k_hab) FILTER (WHERE cod_pais = 'FR') AS cesta_fr,
    max(delitos_cesta_por_100k_hab) FILTER (WHERE cod_pais = 'DE') AS cesta_de
FROM ${paradoja_paises}
```

```sql paradoja_resumen
SELECT
    (SELECT presos_por_100_delitos FROM ${paradoja_paises} WHERE cod_pais = 'ES') AS es,
    (SELECT anio FROM ${paradoja_paises} WHERE cod_pais = 'ES') AS anio,
    (SELECT median(presos_por_100_delitos) FROM ${paradoja_paises}) AS mediana,
    (SELECT count(*) FROM ${paradoja_paises}) AS paises,
    (SELECT count(*) FROM ${paradoja_paises} WHERE presos_por_100_delitos > (SELECT presos_por_100_delitos FROM ${paradoja_paises} WHERE cod_pais = 'ES')) AS por_encima,
    (SELECT delitos_cesta_por_100k_hab FROM ${paradoja_paises} WHERE cod_pais = 'ES') AS cesta_es,
    (SELECT median(delitos_cesta_por_100k_hab) FROM ${paradoja_paises}) AS cesta_mediana,
    (SELECT presos_por_homicidio FROM ${paradoja_paises} WHERE cod_pais = 'ES') AS homicidio_es,
    (SELECT median(presos_por_homicidio) FROM ${paradoja_paises}) AS homicidio_mediana
```

Within Spain, prisoners and crime do not move together. Between 2010 and {paradoja_es_ult[0]?.anio_presos} prisoners per inhabitant changed by {formatNumber(paradoja_es_ult[0]?.var_presos, 0)} %, and criminal offences known per inhabitant by {formatNumber(paradoja_es_ult[0]?.var_delitos, 0)} % up to {paradoja_es_ult[0]?.anio_delitos}. Over that time robberies and drug trafficking, which lead to prison, fell, while online fraud, which almost never does, rose.

Across countries, the question is how much prison is used for the same amount of crime. With a basket of offences that all countries count in a similar way (homicides, robberies, burglaries and thefts), in {paradoja_resumen[0]?.anio} Spain had {formatNumber(paradoja_resumen[0]?.es, 1)} prisoners for every 100 of those recorded offences. That is below the median of the {paradoja_resumen[0]?.paises} European countries with data ({formatNumber(paradoja_resumen[0]?.mediana, 1)}), pushed up by Eastern countries with many prisoners and little recorded crime, but well above its Western neighbours: {formatNumber(paradoja_vecinos[0]?.fr, 1)} in France, {formatNumber(paradoja_vecinos[0]?.de, 1)} in Germany and {formatNumber(paradoja_vecinos[0]?.nl, 1)} in the Netherlands. Spain records {formatNumber(paradoja_resumen[0]?.cesta_es, 0)} basket offences per 100,000 inhabitants, against {formatNumber(paradoja_vecinos[0]?.cesta_fr, 0)} in France and {formatNumber(paradoja_vecinos[0]?.cesta_de, 0)} in Germany, and has more prisoners per inhabitant than both. With homicides, the most comparable figure, the result is the same: {formatNumber(paradoja_resumen[0]?.homicidio_es, 0)} prisoners per annual homicide per inhabitant, against a European median of {formatNumber(paradoja_resumen[0]?.homicidio_mediana, 0)}.

<LineChart
    data={paradoja_es}
    x=anio
    y=indice
    series=serie
    xFmt="####"
    yFmt=num0
    seriesColors={{'Presos por 100.000 habitantes': '#7c3aed', 'Infracciones penales conocidas por 1.000 habitantes': '#b91c1c'}}
    yAxisTitle="index, 2010 = 100"
    title="Spain: prisoners and known crime per inhabitant (index 2010 = 100)"
/>

<BarChart
    data={paradoja_paises}
    x=pais
    y=presos_por_100_delitos
    series=grupo
    swapXY=true
    sort=false
    yFmt=num1
    seriesColors={{'España': '#b91c1c', 'Otros países': '#9ca3af'}}
    yAxisTitle="prisoners per 100 recorded basket offences"
    title="Prisoners per 100 recorded homicides, robberies and thefts (latest year for each country, own calculation)"
/>

<DataTable data={paradoja_paises} rows=all search=true>
    <Column id=pais title="Country" />
    <Column id=anio title="Year" fmt="####" />
    <Column id=presos_por_100k_hab title="Prisoners per 100,000 inhab." fmt=num0 />
    <Column id=delitos_cesta_por_100k_hab title="Basket offences per 100,000 inhab." fmt=num0 />
    <Column id=homicidios_por_100k_hab title="Homicides per 100,000 inhab." fmt=num2 />
    <Column id=presos_por_100_delitos title="Prisoners per 100 offences" fmt=num1 contentType=bar barColor="#ddd6fe" />
</DataTable>

<div class="not-prose rounded-lg border border-gray-300 bg-gray-50 dark:bg-gray-900/40 dark:border-gray-700 p-4 my-4 text-sm text-gray-800 dark:text-gray-100">
<p class="font-semibold mb-1">How to read this indicator (own calculation)</p>
<ul class="list-disc ml-5 space-y-1">
<li>It divides the people in prison in a year by the basket offences the police recorded that year. It does not say how many prisoners there are per offence or whether sentences are fair: it measures how much prison each country uses for a given volume of recorded crime.</li>
<li>Sentence length (long sentences accumulate prisoners), pre-trial detention and how much crime is reported all matter. Nordic and northern countries record many thefts because more are reported, which lowers their ratio.</li>
<li>Low-value thefts, a minor offence in Spain, may be missing from the figure Spain reports to Eurostat; if so, Spain's basket would be somewhat low. That is why the ratio with homicides, which does not have that problem and gives a similar result, is also shown.</li>
<li>Full method, formulas and exclusions in <a class="underline" href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/justicia.md">docs/elaboracion-propia/justicia.md</a>.</li>
</ul>
</div>

## How much does it cost?

```sql gasto_serie
SELECT pais, anio, gasto_eur_hab_real
FROM mother.justicia_gasto_europa
WHERE cofog = 'GF03' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND gasto_eur_hab_real IS NOT NULL
ORDER BY anio
```

```sql gasto_funciones
SELECT anio, funcion, orden, gasto_eur_hab_real
FROM mother.justicia_gasto_europa
WHERE cod_pais = 'ES' AND cofog IN ('GF0301', 'GF0302', 'GF0303', 'GF0304', 'GF0305', 'GF0306') AND gasto_eur_hab_real IS NOT NULL
ORDER BY anio, orden
```

```sql gasto_comparado
SELECT funcion, orden,
       max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'ES') AS espana,
       max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
       max(gasto_pib_pct) FILTER (WHERE cod_pais = 'ES') AS espana_pib,
       max(gasto_pib_pct) FILTER (WHERE cod_pais = 'EU27_2020') AS ue_pib
FROM mother.justicia_gasto_europa
WHERE anio = (SELECT max(anio) FROM ${gasto_es}) AND cofog IN ('GF0301', 'GF0303', 'GF0304', 'GF0302')
GROUP BY funcion, orden
ORDER BY orden
```

```sql gasto_paises
SELECT pais, gasto_pib_pct,
       CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros países' END AS grupo
FROM mother.justicia_gasto_europa
WHERE cofog = 'GF03' AND anio = (SELECT max(anio) FROM ${gasto_es}) AND (es_ue OR cod_pais = 'EU27_2020') AND gasto_pib_pct IS NOT NULL
ORDER BY gasto_pib_pct DESC
```

In {gasto_ult[0]?.anio} Spanish public administrations spent {formatNumber(gasto_ult[0]?.gasto_eur_hab_real, 0)} euros per inhabitant (in {gasto_ult[0]?.anio_base} euros) on public order and safety: police, courts, prisons and civil protection. The EU average was {formatNumber(gasto_ult[0]?.ue_eur_hab_real, 0)} euros. As a share of GDP, Spain spends {formatNumber(gasto_ult[0]?.gasto_pib_pct, 1)} % and the EU {formatNumber(gasto_ult[0]?.ue_pib_pct, 1)} %: with a lower income per inhabitant, the same effort buys fewer euros.

<LineChart
    data={gasto_serie}
    x=anio
    y=gasto_eur_hab_real
    series=pais
    xFmt="####"
    yFmt=num0
    legend=true
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#111827', 'Alemania': '#9ca3af', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    yAxisTitle="euros per inhabitant, adjusted for inflation"
    title="Public spending on public order and safety per inhabitant, in {gasto_ult[0]?.anio_base} euros"
/>

<BarChart
    data={gasto_funciones}
    x=anio
    y=gasto_eur_hab_real
    series=funcion
    type=stacked
    xFmt="####"
    yFmt=num0
    yAxisTitle="euros per inhabitant, adjusted for inflation"
    title="Spain: what public order spending goes on, euros per inhabitant ({gasto_ult[0]?.anio_base})"
/>

<DataTable data={gasto_comparado} rows=all>
    <Column id=funcion title="Function" />
    <Column id=espana title="Spain (€/inhab.)" fmt=num0 />
    <Column id=ue title="EU-27 (€/inhab.)" fmt=num0 />
    <Column id=espana_pib title="Spain (% GDP)" fmt=num2 />
    <Column id=ue_pib title="EU-27 (% GDP)" fmt=num2 />
</DataTable>

<BarChart
    data={gasto_paises}
    x=pais
    y=gasto_pib_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.00"%"'
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Otros países': '#9ca3af'}}
    yAxisTitle="% of GDP"
    title="Public spending on public order and safety in {gasto_ult[0]?.anio}, % of GDP"
/>

<p class="text-xs text-gray-500">Eurostat COFOG classification: spending by all administrations (central, regional and local), including wages, investment and purchases. Courts include the Administration of Justice and the public prosecutor's office; police also include the Guardia Civil and the regional and local police. Euros per inhabitant adjusted for inflation with each country's HICP.</p>

---

## Sources and notes

- **[CGPJ – Statistical series on court activity](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/Informes-por-territorios-sobre-la-actividad-de-los-organos-judiciales/)**: cases filed, resolved and pending by High Court of Justice, province and jurisdiction since 2001 (Series Asuntos and Series Asuntos por Provincias). Spain's figures exclude the central bodies. Clearance, pending and congestion rates follow the CGPJ definition; the litigation rate uses the INE population register.
- **[CGPJ – Estimated average time of finished cases](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estadistica-por-temas/Actividad-de-los-organos-judiciales/Estimacion-de-los-tiempos-medios-de-los-asuntos-terminados/)**: average estimated duration by type of court and region since 2002.
- **[General Secretariat of Penitentiary Institutions – Prison population statistics](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Plan-Nacional-de-Estadistica-Judicial/Instituciones-Penitenciarias/Estadistica-de-la-Poblacion-Reclusa)** (published by the CGPJ): prisoners on 31 December by region, legal status and offence, 2006-2023. The 2011 legal-status table repeats the 2012 one and has been removed.
- **[Eurostat – Crime and criminal justice](https://ec.europa.eu/eurostat/databrowser/view/crim_pris_cap/default/table)**: prisoners and places (crim_pris_cap, and crim_pris_pop for 1993-2007), prisoners by citizenship (crim_pris_ctz) and by sex and age (crim_pris_age), judges, police officers and prison staff ([crim_just_job](https://ec.europa.eu/eurostat/databrowser/view/crim_just_job/default/table)) and offences recorded by the police ([crim_off_cat](https://ec.europa.eu/eurostat/databrowser/view/crim_off_cat/default/table)).
- **[Eurostat – General government expenditure by function (gov_10a_exp)](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table)**: COFOG GF03 public order and safety and its sub-functions. Eurostat and World Bank population and Eurostat HICP for real euros per inhabitant.
- **[Ministry of Territorial Policy – Statistical bulletin of public sector staff](https://www.mptfp.gob.es/portal/funcionpublica/funcion-publica/rcp/boletin.html)**: officers of the Policía Nacional, the Guardia Civil and the regional police by region.
- **[Ministry of the Interior – Crime Statistics Portal](https://estadisticasdecriminalidad.ses.mir.es/)**: criminal offences known per 1,000 inhabitants, for Spain's series in the prisoners/crime paradox.
- Own calculation: estimated wait (pending divided by resolved, in months) and prisoners per 100 recorded offences. Method in [docs/elaboracion-propia/justicia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/justicia.md).

<LastRefreshed prefix="Data updated" />
