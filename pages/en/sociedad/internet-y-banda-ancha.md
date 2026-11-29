---
title: Internet, broadband and the digital divide
description: "Fibre, 100 Mbps, 1 Gbps and 5G coverage by province and municipality, people without coverage and the rural gap, internet use by age, education and region, lines and operators, and use of artificial intelligence and the cloud by businesses, compared with the EU."
i18n_origen: e9781612885e
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import Comparativa from '../../../../../../../src/lib/components/Comparativa.svelte';
    import { formatNumber, formatCompact } from '../../../../../../../src/lib/utils.js';
</script>

```sql cob_es
SELECT anio, tecnologia, tecnologia_nombre, cobertura_pct
FROM mother.digital_cobertura_territorios
WHERE nivel = 'pais'
ORDER BY anio, tecnologia
```

```sql hitos
WITH c AS (SELECT * FROM mother.digital_cobertura_territorios WHERE nivel = 'pais')
SELECT
    CAST(max(anio) AS INTEGER) AS anio,
    CAST(min(anio) AS INTEGER) AS anio_inicio,
    max(cobertura_pct) FILTER (WHERE tecnologia = 'ftth' AND anio = (SELECT max(anio) FROM c)) AS ftth,
    max(cobertura_pct) FILTER (WHERE tecnologia = 'ftth' AND anio = (SELECT min(anio) FROM c)) AS ftth_inicio,
    max(cobertura_pct) FILTER (WHERE tecnologia = 'mbps100' AND anio = (SELECT max(anio) FROM c)) AS mbps100,
    max(cobertura_pct) FILTER (WHERE tecnologia = 'gbps1' AND anio = (SELECT max(anio) FROM c)) AS gbps1,
    max(cobertura_pct) FILTER (WHERE tecnologia = 'movil_4g' AND anio = (SELECT max(anio) FROM c)) AS movil_4g,
    max(cobertura_pct) FILTER (WHERE tecnologia = 'movil_5g' AND anio = (SELECT max(anio) FROM c)) AS movil_5g
FROM c
```

```sql ftth_serie
SELECT anio, cobertura_pct FROM ${cob_es} WHERE tecnologia = 'ftth' ORDER BY anio
```

```sql sin
SELECT
    CAST(max(anio) AS INTEGER) AS anio,
    max(poblacion_sin_cobertura) FILTER (WHERE tecnologia = 'ftth') AS sin_ftth,
    max(poblacion_sin_cobertura) FILTER (WHERE tecnologia = 'mbps100') AS sin_100,
    max(poblacion_sin_cobertura) FILTER (WHERE tecnologia = 'gbps1') AS sin_1g,
    max(poblacion_sin_cobertura) FILTER (WHERE tecnologia = 'movil_5g') AS sin_5g,
    max(sin_cobertura_pct) FILTER (WHERE tecnologia = 'mbps100') AS sin_100_pct,
    max(sin_cobertura_pct) FILTER (WHERE tecnologia = 'ftth') AS sin_ftth_pct,
    max(municipios_sin_cobertura) FILTER (WHERE tecnologia = 'ftth') AS mun_sin_ftth,
    max(municipios) FILTER (WHERE tecnologia = 'ftth') AS municipios
FROM mother.digital_sin_cobertura
WHERE nivel = 'pais' AND anio = (SELECT max(anio) FROM mother.digital_sin_cobertura)
```

```sql sin_serie
SELECT anio, poblacion_sin_cobertura FROM mother.digital_sin_cobertura
WHERE nivel = 'pais' AND tecnologia = 'mbps100'
ORDER BY anio
```

```sql uso_serie
SELECT anio,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES') AS es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020') AS ue
FROM mother.digital_uso_paises
WHERE indicador = 'uso_diario' AND grupo = 'IND_TOTAL' AND cod_pais IN ('ES', 'EU27_2020')
GROUP BY anio
ORDER BY anio
```

```sql uso_ult
SELECT CAST(anio AS INTEGER) AS anio, es, ue FROM ${uso_serie} WHERE es IS NOT NULL ORDER BY anio DESC LIMIT 1
```

```sql mayores_serie
SELECT anio,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES') AS es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020') AS ue
FROM mother.digital_uso_paises
WHERE indicador = 'uso_12m' AND grupo = 'Y65_74' AND cod_pais IN ('ES', 'EU27_2020')
GROUP BY anio
ORDER BY anio
```

```sql mayores_ult
SELECT CAST(anio AS INTEGER) AS anio, es, ue,
    (SELECT es FROM ${mayores_serie} WHERE anio = 2015) AS es_2015
FROM ${mayores_serie} WHERE es IS NOT NULL ORDER BY anio DESC LIMIT 1
```

# 🌐 Internet, broadband and the digital divide

How many homes can get fibre or 5G, how many people are left without a fast connection, how that differs between cities and villages, who uses the internet and who does not, and how Spain, its regions and its businesses compare with the rest of the European Union.

<Grid cols=4>
    <KpiCard
        title="Homes with fibre available"
        value={hitos[0]?.ftth}
        formattedValue="{formatNumber(hitos[0]?.ftth, 1)} %"
        period="FTTH coverage, June {hitos[0]?.anio}"
        change={hitos[0]?.ftth - hitos[0]?.ftth_inicio}
        changeUnit=" pp"
        changePeriod="vs December {hitos[0]?.anio_inicio}"
        direction="positive-up"
        source="Ministry for Digital Transformation"
        sparklineData={ftth_serie.map(d => ({...d, y: d.cobertura_pct}))}
    />
    <KpiCard
        title="People without 100 Mbps"
        value={sin[0]?.sin_100}
        formattedValue={formatCompact(sin[0]?.sin_100, 1)}
        period="{formatNumber(sin[0]?.sin_100_pct, 1)} % of the population, June {sin[0]?.anio} · own calculation"
        direction="positive-down"
        source="Ministry / INE (municipal register)"
        sparklineData={sin_serie.map(d => ({...d, y: d.poblacion_sin_cobertura}))}
    />
    <KpiCard
        title="Use the internet every day"
        value={uso_ult[0]?.es}
        formattedValue="{formatNumber(uso_ult[0]?.es, 1)} %"
        period="of people aged 16 to 74 ({uso_ult[0]?.anio}) · EU-27: {formatNumber(uso_ult[0]?.ue, 1)} %"
        direction="positive-up"
        source="Eurostat – ICT survey"
        sparklineData={uso_serie.filter(d => d.es != null).map(d => ({...d, y: d.es}))}
    />
    <KpiCard
        title="People aged 65 to 74 who use the internet"
        value={mayores_ult[0]?.es}
        formattedValue="{formatNumber(mayores_ult[0]?.es, 1)} %"
        period="in the last 12 months ({mayores_ult[0]?.anio}) · EU-27: {formatNumber(mayores_ult[0]?.ue, 1)} %"
        change={mayores_ult[0]?.es - mayores_ult[0]?.es_2015}
        changeUnit=" pp"
        changePeriod="vs 2015"
        direction="positive-up"
        source="Eurostat – ICT survey"
        sparklineData={mayores_serie.filter(d => d.es != null).map(d => ({...d, y: d.es}))}
    />
</Grid>

```sql comparativa_internacional
SELECT * FROM mother.internacional_ultimo
WHERE indicador_id IN ('internet', 'competencias_digitales')
```

<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'internet')} />
<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'competencias_digitales')} />

## How many homes can get fibre?

```sql cob_grafico
SELECT CAST(anio AS INTEGER) AS anio, tecnologia_nombre AS tecnologia, cobertura_pct
FROM ${cob_es}
WHERE tecnologia IN ('ftth', 'mbps100', 'gbps1', 'movil_4g', 'movil_5g')
ORDER BY anio, tecnologia
```

In June {hitos[0]?.anio}, {formatNumber(hitos[0]?.ftth, 1)} % of homes could get fibre to the home, up from {formatNumber(hitos[0]?.ftth_inicio, 1)} % in December {hitos[0]?.anio_inicio}. {formatNumber(hitos[0]?.mbps100, 1)} % had access to 100 Mbps or more, {formatNumber(hitos[0]?.gbps1, 1)} % to 1 Gbps, {formatNumber(hitos[0]?.movil_4g, 1)} % to 4G and {formatNumber(hitos[0]?.movil_5g, 1)} % to 5G.

<LineChart
    data={cob_grafico}
    x=anio
    y=cobertura_pct
    series=tecnologia
    xFmt="0"
    yFmt='0.0"%"'
    yMax=100
    colorPalette={['#1d4ed8', '#0f766e', '#7c3aed', '#f59e0b', '#b91c1c']}
    title="Broadband coverage in Spain, % of homes"
/>

<p class="text-xs text-gray-500">Coverage: the home can sign up for that service, not that it has it. Until 2015 the data are for December and from 2016 for June. In 2021 the ministry began calculating by cadastral parcel (previously by population centre), and since 2022 it measures speeds "under peak demand conditions", so the series has method breaks in those years. <em>Caveat: the coverage figures on this page come from an Internet Archive copy of the ministry's official file, which the ministry no longer links.</em></p>

```sql ue_fttp
SELECT CAST(anio AS INTEGER) AS anio, pais, cobertura_pct
FROM mother.digital_cobertura_ue
WHERE indicador = 'desi_fttp' AND zona = 'Total' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql ue_fttp_ult
SELECT pais, cobertura_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.digital_cobertura_ue
WHERE indicador = 'desi_fttp' AND zona = 'Total'
  AND anio = (SELECT max(anio) FROM mother.digital_cobertura_ue WHERE indicador = 'desi_fttp' AND cod_pais = 'ES')
ORDER BY cobertura_pct DESC
```

```sql ue_fttp_resumen
SELECT
    max(cobertura_pct) FILTER (WHERE cod_pais = 'ES') AS es,
    max(cobertura_pct) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
    CAST(max(anio) AS INTEGER) AS anio,
    1 + (SELECT count(*) FROM ${ue_fttp_ult} WHERE grupo = 'Otros' AND cobertura_pct > (SELECT cobertura_pct FROM ${ue_fttp_ult} WHERE grupo = 'España')) AS puesto,
    (SELECT count(*) FROM ${ue_fttp_ult} WHERE grupo <> 'UE-27') AS paises
FROM mother.digital_cobertura_ue
WHERE indicador = 'desi_fttp' AND zona = 'Total'
  AND anio = (SELECT max(anio) FROM mother.digital_cobertura_ue WHERE indicador = 'desi_fttp' AND cod_pais = 'ES')
```

Using the European Commission's common measure, fibre to the home reached {formatNumber(ue_fttp_resumen[0]?.es, 1)} % of households in Spain in {ue_fttp_resumen[0]?.anio} and {formatNumber(ue_fttp_resumen[0]?.ue, 1)} % in the EU-27. Spain ranked {ue_fttp_resumen[0]?.puesto} out of {ue_fttp_resumen[0]?.paises} countries.

<Grid cols=2>
    <LineChart
        data={ue_fttp}
        x=anio
        y=cobertura_pct
        series=pais
        xFmt="0"
        yFmt='0"%"'
        yMax=100
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Households with fibre to the home (FTTP) available, %"
    />
    <BarChart
        data={ue_fttp_ult}
        x=pais
        y=cobertura_pct
        series=grupo
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="FTTP coverage in the EU ({ue_fttp_resumen[0]?.anio}), % of households"
    />
</Grid>

## The gap between villages and cities

```sql tamano
SELECT CAST(anio AS INTEGER) AS anio, tramo, orden, tecnologia, cobertura_pct, poblacion, poblacion_sin_cobertura, municipios
FROM mother.digital_cobertura_tamano
ORDER BY anio, orden
```

```sql tamano_ftth
SELECT anio, tramo, orden, cobertura_pct FROM ${tamano} WHERE tecnologia = 'ftth' ORDER BY anio, orden
```

```sql tamano_ult
SELECT tramo, orden,
    CASE tecnologia WHEN 'ftth' THEN 'Fibra (FTTH)' WHEN 'mbps100' THEN '100 Mbps' WHEN 'gbps1' THEN '1 Gbps' ELSE '5G' END AS tecnologia,
    cobertura_pct, poblacion_sin_cobertura
FROM ${tamano}
WHERE anio = (SELECT max(anio) FROM ${tamano}) AND tecnologia IN ('ftth', 'mbps100', 'gbps1', 'movil_5g')
ORDER BY orden, tecnologia
```

```sql brecha
WITH b AS (
    SELECT anio,
        max(cobertura_pct) FILTER (WHERE orden = 1) AS pequenos,
        max(cobertura_pct) FILTER (WHERE orden = 5) AS grandes,
        max(poblacion_sin_cobertura) FILTER (WHERE orden = 1) AS sin_pequenos,
        max(poblacion) FILTER (WHERE orden = 1) AS pob_pequenos,
        max(municipios) FILTER (WHERE orden = 1) AS mun_pequenos
    FROM ${tamano}
    WHERE tecnologia = 'ftth'
    GROUP BY anio
)
SELECT CAST(u.anio AS INTEGER) AS anio, u.pequenos, u.grandes, u.grandes - u.pequenos AS brecha,
    u.sin_pequenos, u.pob_pequenos, u.mun_pequenos,
    CAST(m.anio AS INTEGER) AS anio_max, m.grandes - m.pequenos AS brecha_max
FROM (SELECT * FROM b ORDER BY anio DESC LIMIT 1) u,
     (SELECT * FROM b ORDER BY grandes - pequenos DESC LIMIT 1) m
```

Fibre reached the cities first. In {brecha[0]?.anio_max}, the year with the widest difference, fibre coverage in municipalities of 50,000 inhabitants or more was {formatNumber(brecha[0]?.brecha_max, 0)} points higher than in municipalities of fewer than 1,000. In {brecha[0]?.anio} the difference was {formatNumber(brecha[0]?.brecha, 1)} points: {formatNumber(brecha[0]?.grandes, 1)} % against {formatNumber(brecha[0]?.pequenos, 1)} %. The {formatNumber(brecha[0]?.mun_pequenos, 0)} municipalities with fewer than 1,000 inhabitants are home to {formatNumber(brecha[0]?.pob_pequenos, 0)} people, and about {formatNumber(brecha[0]?.sin_pequenos, 0)} of them have no fibre available.

<Grid cols=2>
    <LineChart
        data={tamano_ftth}
        x=anio
        y=cobertura_pct
        series=tramo
        xFmt="0"
        yFmt='0"%"'
        yMax=100
        colorPalette={['#b91c1c', '#f59e0b', '#0f766e', '#1d4ed8', '#1e293b']}
        title="Fibre coverage by municipality size, % of inhabitants"
    />
    <BarChart
        data={tamano_ult}
        x=tramo
        y=cobertura_pct
        series=tecnologia
        type=grouped
        sort=false
        yFmt='0"%"'
        colorPalette={['#1d4ed8', '#0f766e', '#7c3aed', '#b91c1c']}
        title="Coverage by municipality size, June {brecha[0]?.anio}"
    />
</Grid>

<p class="text-xs text-gray-500">Own calculation from the municipal coverage published by the Ministry for Digital Transformation and the INE municipal register: the coverage of each size band is the average of its municipalities weighted by inhabitants (coverage × inhabitants / inhabitants of the band). Method and limitations in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/digital.md">docs/elaboracion-propia/digital.md</a>.</p>

```sql rural_ue
SELECT CAST(anio AS INTEGER) AS anio, pais || ' · ' || lower(zona) AS serie, cobertura_pct
FROM mother.digital_cobertura_ue
WHERE indicador = 'desi_fttp' AND cod_pais IN ('ES', 'EU27_2020')
ORDER BY anio, serie
```

```sql rural_ue_ult
SELECT CAST(anio AS INTEGER) AS anio,
    max(cobertura_pct) FILTER (WHERE cod_pais = 'ES' AND indicador = 'desi_fttp') AS es_fttp,
    max(cobertura_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'desi_fttp') AS ue_fttp,
    max(cobertura_pct) FILTER (WHERE cod_pais = 'ES' AND indicador = 'desi_5gcov') AS es_5g,
    max(cobertura_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'desi_5gcov') AS ue_5g
FROM mother.digital_cobertura_ue
WHERE zona = 'Zonas rurales' AND anio = (SELECT max(anio) FROM mother.digital_cobertura_ue WHERE zona = 'Zonas rurales' AND cod_pais = 'ES')
GROUP BY anio
```

In rural areas, according to the European Commission, fibre reached {formatNumber(rural_ue_ult[0]?.es_fttp, 1)} % of households in Spain in {rural_ue_ult[0]?.anio} and {formatNumber(rural_ue_ult[0]?.ue_fttp, 1)} % in the EU-27; 5G reached {formatNumber(rural_ue_ult[0]?.es_5g, 1)} % and {formatNumber(rural_ue_ult[0]?.ue_5g, 1)} %.

<LineChart
    data={rural_ue}
    x=anio
    y=cobertura_pct
    series=serie
    xFmt="0"
    yFmt='0"%"'
    yMax=100
    colorPalette={['#1d4ed8', '#93c5fd', '#b91c1c', '#fca5a5']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Households with fibre to the home (FTTP), total and rural areas, %"
/>

## By province

```sql prov
SELECT c.cod AS cod_prov, c.nombre AS provincia, '/en' || t.ruta AS ruta, CAST(c.anio AS INTEGER) AS anio,
    max(c.cobertura_pct) FILTER (WHERE c.tecnologia = 'ftth') AS ftth_pct,
    max(c.cobertura_pct) FILTER (WHERE c.tecnologia = 'mbps100') AS mbps100_pct,
    max(c.cobertura_pct) FILTER (WHERE c.tecnologia = 'gbps1') AS gbps1_pct,
    max(c.cobertura_pct) FILTER (WHERE c.tecnologia = 'movil_5g') AS movil_5g_pct,
    max(s.poblacion_sin_cobertura) FILTER (WHERE s.tecnologia = 'ftth') AS sin_ftth,
    max(s.sin_cobertura_pct) FILTER (WHERE s.tecnologia = 'ftth') AS sin_ftth_pct,
    max(s.poblacion_sin_cobertura) FILTER (WHERE s.tecnologia = 'mbps100') AS sin_100,
    max(s.municipios_sin_cobertura) FILTER (WHERE s.tecnologia = 'ftth') AS mun_sin_ftth
FROM mother.digital_cobertura_territorios c
JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = c.cod
LEFT JOIN mother.digital_sin_cobertura s ON s.nivel = 'provincia' AND s.cod = c.cod AND s.anio = c.anio AND s.tecnologia = c.tecnologia
WHERE c.nivel = 'provincia' AND c.anio = (SELECT max(anio) FROM mother.digital_cobertura_territorios)
GROUP BY c.cod, c.nombre, t.ruta, c.anio
ORDER BY ftth_pct
```

```sql prov_extremos
SELECT
    arg_min(provincia, ftth_pct) AS menos, min(ftth_pct) AS min_ftth,
    arg_max(provincia, ftth_pct) AS mas, max(ftth_pct) AS max_ftth,
    arg_max(provincia, sin_ftth_pct) AS mas_sin, max(sin_ftth_pct) AS max_sin_pct
FROM ${prov}
```

In June {prov[0]?.anio}, fibre coverage ranged from {formatNumber(prov_extremos[0]?.min_ftth, 1)} % of homes in {prov_extremos[0]?.menos} to {formatNumber(prov_extremos[0]?.max_ftth, 1)} % in {prov_extremos[0]?.mas}. The province with the largest share of its population without fibre available was {prov_extremos[0]?.mas_sin}: {formatNumber(prov_extremos[0]?.max_sin_pct, 1)} % of its inhabitants.

<Grid cols=2>
    <MapaEspana
        data={prov}
        geoJsonUrl="/geo/provincias.geojson"
        geoId="cod_prov"
        areaCol="cod_prov"
        value="ftth_pct"
        valueFmt='0.0"%"'
        link="ruta"
        colorPalette={['#fef2f2', '#93c5fd', '#1e3a8a']}
        height={420}
        basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
        attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry for Digital Transformation"
        tooltip={[
            {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'ftth_pct', title: 'Fibre (FTTH)', fmt: '0.0"%"'},
            {id: 'mbps100_pct', title: '100 Mbps', fmt: '0.0"%"'},
            {id: 'movil_5g_pct', title: '5G', fmt: '0.0"%"'},
            {id: 'sin_ftth', title: 'People without fibre', fmt: '#,##0'}
        ]}
    />
    <BarChart
        data={prov}
        x=provincia
        y=sin_ftth_pct
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        fillColor="#b91c1c"
        height={420}
        title="% of inhabitants without fibre available ({prov[0]?.anio}, own calculation)"
    />
</Grid>

<DataTable data={prov} link=ruta rows=all showLinkCol=false>
    <Column id=provincia title="Province" />
    <Column id=ftth_pct title="Fibre (FTTH)" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=gbps1_pct title="1 Gbps" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=sin_ftth title="People without fibre" fmt=num0 />
    <Column id=sin_100 title="People without 100 Mbps" fmt=num0 />
    <Column id=mun_sin_ftth title="Municipalities without fibre" fmt=num0 />
</DataTable>

<p class="text-xs text-gray-500">Map and coverage percentages: % of homes, official ministry figure. People and municipalities without coverage: own calculation (inhabitants in the municipal register × share of homes without coverage in each municipality).</p>

## Your municipality

```sql mun
SELECT municipio, provincia, poblacion, tramo, ftth_pct, mbps100_pct, gbps1_pct, movil_4g_pct, movil_5g_pct,
    ftth_inicio_pct, poblacion_sin_ftth, '/en' || ruta AS ruta, CAST(anio AS INTEGER) AS anio, CAST(anio_inicio AS INTEGER) AS anio_inicio
FROM mother.digital_cobertura_municipios
ORDER BY poblacion DESC
```

```sql mun_resumen
SELECT
    count(*) FILTER (WHERE ftth_pct = 0) AS sin_fibra,
    sum(poblacion) FILTER (WHERE ftth_pct = 0) AS pob_sin_fibra,
    count(*) FILTER (WHERE ftth_pct = 0 AND poblacion >= 1000) AS sin_fibra_1000,
    count(*) FILTER (WHERE movil_5g_pct = 0) AS sin_5g,
    count(*) AS total
FROM mother.digital_cobertura_municipios
```

```sql mun_peores
SELECT municipio, provincia, poblacion, ftth_pct, mbps100_pct, movil_5g_pct, poblacion_sin_ftth, '/en' || ruta AS ruta
FROM mother.digital_cobertura_municipios
WHERE poblacion >= 5000
ORDER BY ftth_pct, poblacion DESC
LIMIT 15
```

In June {mun[0]?.anio}, {formatNumber(mun_resumen[0]?.sin_fibra, 0)} of the {formatNumber(mun_resumen[0]?.total, 0)} municipalities had no home with fibre available; {formatNumber(mun_resumen[0]?.pob_sin_fibra, 0)} people live in them. {formatNumber(mun_resumen[0]?.sin_fibra_1000, 0)} of those municipalities have 1,000 inhabitants or more. {formatNumber(mun_resumen[0]?.sin_5g, 0)} municipalities had no 5G.

<DataTable data={mun_peores} link=ruta rows=15 showLinkCol=false title="Municipalities of 5,000 inhabitants or more with least fibre">
    <Column id=municipio title="Municipality" />
    <Column id=provincia title="Province" />
    <Column id=poblacion title="Inhabitants" fmt=num0 />
    <Column id=ftth_pct title="Fibre (FTTH)" fmt='0.0"%"' contentType=bar barColor="#fecaca" />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=poblacion_sin_ftth title="People without fibre" fmt=num0 />
</DataTable>

<DataTable data={mun} link=ruta rows=10 search=true showLinkCol=false title="Find your municipality">
    <Column id=municipio title="Municipality" />
    <Column id=provincia title="Province" />
    <Column id=poblacion title="Inhabitants" fmt=num0 />
    <Column id=ftth_pct title="Fibre (FTTH)" fmt='0.0"%"' />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=gbps1_pct title="1 Gbps" fmt='0.0"%"' />
    <Column id=movil_4g_pct title="4G" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=ftth_inicio_pct title="Fibre in 2013" fmt='0.0"%"' />
</DataTable>

<p class="text-xs text-gray-500">% of homes in the municipality that can sign up for each service in June {mun[0]?.anio}. "Fibre in 2013": December {mun[0]?.anio_inicio}, calculated at the time by population centre. Look up any municipality in <a href="/en/territorios/municipios">Your municipality in data</a>.</p>

## Who uses the internet?

```sql uso_largo
SELECT CAST(anio AS INTEGER) AS anio,
    CASE cod_pais WHEN 'ES' THEN 'España' ELSE 'UE-27' END || ' · ' || lower(indicador_nombre) AS serie,
    valor_pct
FROM mother.digital_uso_paises
WHERE grupo = 'IND_TOTAL' AND cod_pais IN ('ES', 'EU27_2020') AND indicador IN ('uso_diario', 'nunca')
ORDER BY anio, serie
```

```sql uso_nunca
SELECT CAST(anio AS INTEGER) AS anio,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES') AS es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
    (SELECT max(valor_pct) FROM mother.digital_uso_paises WHERE cod_pais = 'ES' AND grupo = 'IND_TOTAL' AND indicador = 'nunca' AND anio = 2006) AS es_2006
FROM mother.digital_uso_paises
WHERE grupo = 'IND_TOTAL' AND indicador = 'nunca' AND cod_pais IN ('ES', 'EU27_2020')
  AND anio = (SELECT max(anio) FROM mother.digital_uso_paises WHERE indicador = 'nunca' AND cod_pais = 'ES')
GROUP BY anio
```

In {uso_ult[0]?.anio}, {formatNumber(uso_ult[0]?.es, 1)} % of people aged 16 to 74 used the internet every day (EU-27: {formatNumber(uso_ult[0]?.ue, 1)} %). {formatNumber(uso_nunca[0]?.es, 1)} % had never used it, down from {formatNumber(uso_nunca[0]?.es_2006, 1)} % in 2006 (EU-27: {formatNumber(uso_nunca[0]?.ue, 1)} %).

<LineChart
    data={uso_largo}
    x=anio
    y=valor_pct
    series=serie
    xFmt="0"
    yFmt='0"%"'
    colorPalette={['#b91c1c', '#1d4ed8', '#fca5a5', '#93c5fd']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="People aged 16 to 74 who use the internet daily and who have never used it, %"
/>

```sql grupos
SELECT grupo_tipo, grupo_nombre, CASE cod_pais WHEN 'ES' THEN 'España' ELSE 'UE-27' END AS territorio, valor_pct,
    CAST(anio AS INTEGER) AS anio,
    CASE grupo WHEN 'Y16_24' THEN 1 WHEN 'Y25_54' THEN 2 WHEN 'Y55_74' THEN 3 WHEN 'Y65_74' THEN 4 WHEN 'Y75_89' THEN 5
        WHEN 'I0_2' THEN 6 WHEN 'I3_4' THEN 7 WHEN 'I5_8' THEN 8 WHEN 'IND_DEG3' THEN 9 WHEN 'IND_DEG2' THEN 10
        WHEN 'IND_DEG1' THEN 11 WHEN 'F_Y16_74' THEN 12 ELSE 13 END AS orden
FROM mother.digital_uso_paises
WHERE indicador = 'uso_diario' AND cod_pais IN ('ES', 'EU27_2020')
  AND grupo IN ('Y16_24', 'Y25_54', 'Y55_74', 'Y65_74', 'Y75_89', 'I0_2', 'I3_4', 'I5_8', 'IND_DEG1', 'IND_DEG2', 'IND_DEG3', 'M_Y16_74', 'F_Y16_74')
  AND anio = (SELECT max(anio) FROM mother.digital_uso_paises WHERE indicador = 'uso_diario' AND cod_pais = 'ES' AND grupo = 'IND_TOTAL')
ORDER BY orden, territorio
```

```sql grupos_es
SELECT
    max(valor_pct) FILTER (WHERE grupo_nombre = '16 a 24 años') AS jovenes,
    max(valor_pct) FILTER (WHERE grupo_nombre = '75 a 89 años') AS mayores,
    max(valor_pct) FILTER (WHERE grupo_nombre = 'Estudios bajos') AS bajos,
    max(valor_pct) FILTER (WHERE grupo_nombre = 'Estudios superiores') AS superiores,
    max(valor_pct) FILTER (WHERE grupo_nombre = 'Zonas rurales') AS rural,
    max(valor_pct) FILTER (WHERE grupo_nombre = 'Ciudades') AS ciudades,
    max(anio) AS anio
FROM ${grupos}
WHERE territorio = 'España'
```

The biggest gap is age: in {grupos_es[0]?.anio}, {formatNumber(grupos_es[0]?.jovenes, 1)} % of young people aged 16 to 24 used the internet daily, against {formatNumber(grupos_es[0]?.mayores, 1)} % of people aged 75 to 89. By education, {formatNumber(grupos_es[0]?.bajos, 1)} % of those with low education against {formatNumber(grupos_es[0]?.superiores, 1)} % of those with higher education; in rural areas, {formatNumber(grupos_es[0]?.rural, 1)} %, and in cities, {formatNumber(grupos_es[0]?.ciudades, 1)} %.

<BarChart
    data={grupos}
    x=grupo_nombre
    y=valor_pct
    series=territorio
    type=grouped
    sort=false
    swapXY=true
    yFmt='0"%"'
    colorPalette={['#b91c1c', '#94a3b8']}
    height={520}
    title="Use the internet daily, % of each group ({grupos_es[0]?.anio})"
/>

<p class="text-xs text-gray-500">Eurostat, survey on ICT usage in households (carried out in Spain by INE). Except for the 75 to 89 age group, people aged 16 to 74. Groups by household income are only published for Spain up to 2020. Group names are shown in Spanish.</p>

### By autonomous community

```sql ccaa
SELECT u.cod AS cod_ccaa, u.nombre AS comunidad, '/en' || t.ruta AS ruta, CAST(u.anio AS INTEGER) AS anio,
    max(u.valor_pct) FILTER (WHERE u.indicador = 'uso_diario') AS uso_diario,
    max(u.valor_pct) FILTER (WHERE u.indicador = 'nunca') AS nunca,
    max(u.valor_pct) FILTER (WHERE u.indicador = 'compras_12m') AS compras,
    max(u.valor_pct) FILTER (WHERE u.indicador = 'administracion') AS administracion,
    max(u.valor_pct) FILTER (WHERE u.indicador = 'hogares_internet') AS hogares
FROM mother.digital_uso_ccaa u
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = u.cod
WHERE u.nivel = 'ccaa' AND u.anio = (SELECT max(anio) FROM mother.digital_uso_ccaa WHERE indicador = 'uso_diario')
GROUP BY u.cod, u.nombre, t.ruta, u.anio
ORDER BY uso_diario DESC
```

```sql ccaa_extremos
SELECT arg_max(comunidad, uso_diario) AS mas, max(uso_diario) AS max_uso,
    arg_min(comunidad, uso_diario) AS menos, min(uso_diario) AS min_uso
FROM ${ccaa}
WHERE cod_ccaa NOT IN ('18', '19')
```

In {ccaa[0]?.anio}, leaving aside Ceuta and Melilla (small samples), daily internet use ranged from {formatNumber(ccaa_extremos[0]?.min_uso, 1)} % in {ccaa_extremos[0]?.menos} to {formatNumber(ccaa_extremos[0]?.max_uso, 1)} % in {ccaa_extremos[0]?.mas}.

<Grid cols=2>
    <MapaEspana
        data={ccaa}
        geoJsonUrl="/geo/ccaa.geojson"
        geoId="cod_ccaa"
        areaCol="cod_ccaa"
        value="uso_diario"
        valueFmt='0.0"%"'
        link="ruta"
        colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
        height={420}
        basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
        attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Eurostat"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'uso_diario', title: 'Daily use', fmt: '0.0"%"'},
            {id: 'compras', title: 'Purchases in 12 months', fmt: '0.0"%"'},
            {id: 'administracion', title: 'Online public services', fmt: '0.0"%"'}
        ]}
    />
    <DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
        <Column id=comunidad title="Region" />
        <Column id=uso_diario title="Daily use" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
        <Column id=nunca title="Never" fmt='0.0"%"' />
        <Column id=compras title="Purchases" fmt='0.0"%"' />
        <Column id=administracion title="Public services" fmt='0.0"%"' />
        <Column id=hogares title="Households with internet" fmt='0.0"%"' />
    </DataTable>
</Grid>

<p class="text-xs text-gray-500">% of people aged 16 to 74 (households with internet: % of households). Purchases and public services: in the last 12 months. The samples for Ceuta and Melilla are small.</p>

## Older people, increasingly connected

```sql mayores
SELECT CAST(anio AS INTEGER) AS anio,
    CASE cod_pais WHEN 'ES' THEN 'España' ELSE 'UE-27' END || ' · ' ||
    CASE grupo WHEN 'Y65_74' THEN '65 a 74 años' ELSE '75 años o más' END AS serie,
    valor_pct
FROM mother.digital_uso_paises
WHERE indicador = 'uso_12m' AND cod_pais IN ('ES', 'EU27_2020') AND grupo IN ('Y65_74', 'Y75_MAX', 'Y75_89')
ORDER BY anio, serie
```

```sql mayores_75
SELECT CAST(anio AS INTEGER) AS anio, valor_pct, grupo_nombre
FROM mother.digital_uso_paises
WHERE indicador = 'uso_12m' AND cod_pais = 'ES' AND grupo IN ('Y75_MAX', 'Y75_89')
ORDER BY anio DESC
LIMIT 1
```

```sql mayores_75_inicio
SELECT CAST(anio AS INTEGER) AS anio, valor_pct
FROM mother.digital_uso_paises
WHERE indicador = 'uso_12m' AND cod_pais = 'ES' AND grupo = 'Y75_MAX'
ORDER BY anio
LIMIT 1
```

In {mayores_ult[0]?.anio}, {formatNumber(mayores_ult[0]?.es, 1)} % of people aged 65 to 74 had used the internet in the last year (EU-27: {formatNumber(mayores_ult[0]?.ue, 1)} %). Among the oldest, the figure rose from {formatNumber(mayores_75_inicio[0]?.valor_pct, 1)} % in {mayores_75_inicio[0]?.anio} to {formatNumber(mayores_75[0]?.valor_pct, 1)} % in {mayores_75[0]?.anio} ({mayores_75[0]?.grupo_nombre}).

<LineChart
    data={mayores}
    x=anio
    y=valor_pct
    series=serie
    xFmt="0"
    yFmt='0"%"'
    yMax=100
    colorPalette={['#b91c1c', '#f59e0b', '#94a3b8', '#cbd5e1']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Older people who used the internet in the last 12 months, %"
/>

<p class="text-xs text-gray-500">Until 2024 Eurostat publishes the 75 and over group; in 2025, the 75 to 89 group. Both are shown on the same line.</p>

## Shopping, public services and digital skills

```sql practicas
SELECT CAST(anio AS INTEGER) AS anio,
    CASE cod_pais WHEN 'ES' THEN 'España' ELSE 'UE-27' END || ' · ' || CASE indicador WHEN 'compras_12m' THEN 'compró por internet' ELSE 'trámites con la administración' END AS serie,
    valor_pct
FROM mother.digital_uso_paises
WHERE grupo = 'IND_TOTAL' AND cod_pais IN ('ES', 'EU27_2020') AND indicador IN ('compras_12m', 'administracion')
ORDER BY anio, serie
```

```sql practicas_ult
SELECT CAST(max(anio) AS INTEGER) AS anio,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND indicador = 'compras_12m') AS compras_es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'compras_12m') AS compras_ue,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND indicador = 'administracion') AS admin_es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'administracion') AS admin_ue,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND indicador = 'competencias_basicas') AS comp_es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'competencias_basicas') AS comp_ue
FROM mother.digital_uso_paises
WHERE grupo = 'IND_TOTAL' AND anio = (SELECT max(anio) FROM mother.digital_uso_paises WHERE indicador = 'competencias_basicas' AND cod_pais = 'ES')
```

```sql competencias
SELECT pais, valor_pct, CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.digital_uso_paises
WHERE indicador = 'competencias_basicas' AND grupo = 'IND_TOTAL'
  AND anio = (SELECT max(anio) FROM mother.digital_uso_paises WHERE indicador = 'competencias_basicas' AND cod_pais = 'ES')
ORDER BY valor_pct DESC
```

In {practicas_ult[0]?.anio}, {formatNumber(practicas_ult[0]?.compras_es, 1)} % of people aged 16 to 74 had bought something online in the last year (EU-27: {formatNumber(practicas_ult[0]?.compras_ue, 1)} %) and {formatNumber(practicas_ult[0]?.admin_es, 1)} % had dealt with the public administration online (EU-27: {formatNumber(practicas_ult[0]?.admin_ue, 1)} %). {formatNumber(practicas_ult[0]?.comp_es, 1)} % had at least basic digital skills, against {formatNumber(practicas_ult[0]?.comp_ue, 1)} % in the EU-27; the European target for 2030 is 80 %.

<Grid cols=2>
    <LineChart
        data={practicas}
        x=anio
        y=valor_pct
        series=serie
        xFmt="0"
        yFmt='0"%"'
        colorPalette={['#1d4ed8', '#0f766e', '#93c5fd', '#99f6e4']}
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Online shopping and public services in the last 12 months, % of people aged 16 to 74"
    />
    <BarChart
        data={competencias}
        x=pais
        y=valor_pct
        series=grupo
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="Basic or above basic digital skills ({practicas_ult[0]?.anio}), % of people aged 16 to 74"
    />
</Grid>

<p class="text-xs text-gray-500">Dealings with the public administration: until 2021, any online interaction with public authorities; from 2022 the question changes (use of public websites or apps), which breaks the series. Digital skills: European indicator combining five areas (information, communication, content creation, safety and problem solving); measured every two years since 2021.</p>

## Lines, operators and sector revenue

```sql suscripciones
SELECT CAST(anio AS INTEGER) AS anio, pais, suscripciones_por_100_hab
FROM mother.digital_suscripciones_paises
WHERE red = 'Fija' AND tecnologia = '_T' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'OECD')
ORDER BY anio, pais
```

```sql fibra_cuota
SELECT pais, cuota_fija_pct, CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'OECD' THEN 'OCDE' ELSE 'Otros' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.digital_suscripciones_paises
WHERE red = 'Fija' AND tecnologia = 'FIB' AND cuota_fija_pct IS NOT NULL
  AND anio = (SELECT max(anio) FROM mother.digital_suscripciones_paises WHERE cod_pais = 'ES' AND tecnologia = 'FIB' AND cuota_fija_pct IS NOT NULL)
ORDER BY cuota_fija_pct DESC
```

```sql susc_ult
SELECT CAST(anio AS INTEGER) AS anio,
    max(suscripciones_por_100_hab) FILTER (WHERE cod_pais = 'ES' AND red = 'Fija' AND tecnologia = '_T') AS fija_es,
    max(suscripciones_por_100_hab) FILTER (WHERE cod_pais = 'OECD' AND red = 'Fija' AND tecnologia = '_T') AS fija_ocde,
    max(suscripciones_por_100_hab) FILTER (WHERE cod_pais = 'ES' AND red = 'Móvil' AND tecnologia = '_T') AS movil_es,
    max(cuota_fija_pct) FILTER (WHERE cod_pais = 'ES' AND tecnologia = 'FIB') AS fibra_es,
    max(cuota_fija_pct) FILTER (WHERE cod_pais = 'OECD' AND tecnologia = 'FIB') AS fibra_ocde
FROM mother.digital_suscripciones_paises
WHERE anio = (SELECT max(anio) FROM mother.digital_suscripciones_paises WHERE cod_pais = 'ES' AND tecnologia = 'FIB' AND cuota_fija_pct IS NOT NULL)
GROUP BY anio
```

In {susc_ult[0]?.anio} Spain had {formatNumber(susc_ult[0]?.fija_es, 1)} fixed broadband lines per 100 inhabitants (OECD average: {formatNumber(susc_ult[0]?.fija_ocde, 1)}) and {formatNumber(susc_ult[0]?.movil_es, 1)} mobile broadband subscriptions. {formatNumber(susc_ult[0]?.fibra_es, 1)} % of fixed lines were fibre, against an OECD average of {formatNumber(susc_ult[0]?.fibra_ocde, 1)} %.

<Grid cols=2>
    <LineChart
        data={suscripciones}
        x=anio
        y=suscripciones_por_100_hab
        series=pais
        xFmt="0"
        yFmt="0.0"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Fixed broadband lines per 100 inhabitants"
    />
    <BarChart
        data={fibra_cuota}
        x=pais
        y=cuota_fija_pct
        series=grupo
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="Fibre, % of fixed broadband lines ({susc_ult[0]?.anio})"
    />
</Grid>

```sql lineas_prov
SELECT l.cod_prov, l.provincia, '/en' || t.ruta AS ruta, CAST(l.anio AS INTEGER) AS anio, l.lineas, l.lineas_por_100_hab
FROM mother.digital_lineas_provincias l
JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = l.cod_prov
WHERE l.tecnologia = 'Total' AND l.anio = (SELECT max(anio) FROM mother.digital_lineas_provincias)
ORDER BY l.lineas_por_100_hab DESC
```

```sql lineas_prov_ext
SELECT arg_max(provincia, lineas_por_100_hab) AS mas, max(lineas_por_100_hab) AS max_l,
    arg_min(provincia, lineas_por_100_hab) AS menos, min(lineas_por_100_hab) AS min_l
FROM ${lineas_prov}
```

```sql cuotas
SELECT fecha, servicio, operador, cuota_pct
FROM mother.digital_telecom_operadores
WHERE fecha >= '2015-01-01'
ORDER BY fecha, operador
```

```sql cuotas_ult
SELECT servicio, operador, cuota_pct, strftime(fecha, '%m/%Y') AS mes
FROM mother.digital_telecom_operadores
WHERE fecha = (SELECT max(fecha) FROM mother.digital_telecom_operadores)
ORDER BY servicio, cuota_pct DESC
```

By province, in {lineas_prov[0]?.anio} fixed broadband lines ranged from {formatNumber(lineas_prov_ext[0]?.min_l, 1)} per 100 inhabitants in {lineas_prov_ext[0]?.menos} to {formatNumber(lineas_prov_ext[0]?.max_l, 1)} in {lineas_prov_ext[0]?.mas}. Lines are counted where the connection is, so second homes and businesses weigh in.

<Grid cols=2>
    <MapaEspana
        data={lineas_prov}
        geoJsonUrl="/geo/provincias.geojson"
        geoId="cod_prov"
        areaCol="cod_prov"
        value="lineas_por_100_hab"
        valueFmt="0.0"
        link="ruta"
        colorPalette={['#f0fdf4', '#4ade80', '#14532d']}
        height={420}
        basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
        attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: CNMC, INE"
        tooltip={[
            {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'lineas_por_100_hab', title: 'Lines per 100 inhabitants', fmt: '0.0'},
            {id: 'lineas', title: 'Lines', fmt: '#,##0'}
        ]}
    />
    <DataTable data={cuotas_ult} rows=all title="Market share by lines ({cuotas_ult[0]?.mes})">
        <Column id=servicio title="Service" />
        <Column id=operador title="Operator" />
        <Column id=cuota_pct title="Share" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
    </DataTable>
</Grid>

<Grid cols=2>
    <LineChart
        data={cuotas.filter(d => d.servicio === 'Banda ancha fija')}
        x=fecha
        y=cuota_pct
        series=operador
        yFmt='0"%"'
        title="Fixed broadband market share, % of lines"
    />
    <LineChart
        data={cuotas.filter(d => d.servicio === 'Telefonía móvil')}
        x=fecha
        y=cuota_pct
        series=operador
        yFmt='0"%"'
        title="Mobile market share, % of lines"
    />
</Grid>

<p class="text-xs text-gray-500">CNMC, monthly data. Mobile excludes machine lines (M2M). Orange and MÁSMÓVIL merged in April 2024 (MasOrange). "Resto" (others) and "Operadores móviles virtuales" (virtual mobile operators) group the small operators. Service and operator names are shown in Spanish.</p>

```sql portabilidades
WITH p AS (
    SELECT anio, sum(portabilidades_entrada) AS portabilidades, count(DISTINCT fecha) AS meses
    FROM mother.digital_telecom_operadores
    WHERE servicio = 'Telefonía móvil' AND portabilidades_entrada IS NOT NULL
    GROUP BY anio
),
l AS (
    SELECT anio, sum(lineas) / count(DISTINCT fecha) AS lineas_medias
    FROM mother.digital_telecom_operadores
    WHERE servicio = 'Telefonía móvil'
    GROUP BY anio
)
SELECT
    CASE WHEN p.meses < 12 THEN CAST(CAST(p.anio AS INTEGER) AS VARCHAR) || ' (incompleto)' ELSE CAST(CAST(p.anio AS INTEGER) AS VARCHAR) END AS anio,
    p.portabilidades,
    100.0 * p.portabilidades / l.lineas_medias AS por_100_lineas,
    p.meses
FROM p JOIN l ON l.anio = p.anio
ORDER BY p.anio
```

```sql port_ult
SELECT anio, portabilidades, por_100_lineas FROM ${portabilidades} WHERE meses = 12 ORDER BY anio DESC LIMIT 1
```

In {port_ult[0]?.anio}, {formatNumber(port_ult[0]?.portabilidades, 0)} mobile lines switched operator keeping their number: {formatNumber(port_ult[0]?.por_100_lineas, 1)} per 100 lines.

<BarChart
    data={portabilidades}
    x=anio
    y=por_100_lineas
    sort=false
    yFmt="0.0"
    fillColor="#7c3aed"
    title="Mobile number portings per year per 100 mobile lines"
/>

```sql ingresos
SELECT CAST(anio AS INTEGER) AS anio,
    CASE concepto WHEN 'Ingresos' THEN 'Ingresos del sector' ELSE 'Inversión en infraestructuras' END AS concepto,
    importe_eur_hab_real, importe_meur, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.digital_telecom_anual
WHERE (concepto = 'Ingresos' AND servicio = 'Total') OR concepto = 'Inversión'
ORDER BY anio, concepto
```

```sql ingresos_hitos
WITH i AS (SELECT * FROM mother.digital_telecom_anual WHERE concepto = 'Ingresos' AND servicio = 'Total' AND importe_eur_hab_real IS NOT NULL)
SELECT
    CAST((SELECT max(anio) FROM i) AS INTEGER) AS anio,
    (SELECT importe_eur_hab_real FROM i ORDER BY anio DESC LIMIT 1) AS ultimo,
    (SELECT importe_meur FROM i ORDER BY anio DESC LIMIT 1) AS ultimo_meur,
    (SELECT max(importe_eur_hab_real) FROM i) AS maximo,
    (SELECT CAST(arg_max(anio, importe_eur_hab_real) AS INTEGER) FROM i) AS anio_max,
    (SELECT CAST(max(anio_base) AS INTEGER) FROM i) AS anio_base
```

Adjusted for inflation, the telecoms and audiovisual sector took in {formatNumber(ingresos_hitos[0]?.ultimo, 0)} € per inhabitant in {ingresos_hitos[0]?.anio} ({formatNumber(ingresos_hitos[0]?.ultimo_meur, 0)} million current euros), against a peak of {formatNumber(ingresos_hitos[0]?.maximo, 0)} € in {ingresos_hitos[0]?.anio_max}.

<LineChart
    data={ingresos}
    x=anio
    y=importe_eur_hab_real
    series=concepto
    xFmt="0"
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8', '#f59e0b']}
    title="Telecoms: revenue and investment per inhabitant, in {ingresos_hitos[0]?.anio_base} euros"
/>

<p class="text-xs text-gray-500">CNMC, annual general data: revenue from all retail and wholesale telecoms and audiovisual services, and operators' investment in infrastructure. Constant euros using the INE CPI; per inhabitant using the municipal register.</p>

## Businesses: artificial intelligence, cloud and online sales

```sql empresas
SELECT indicador_nombre, tamano_nombre, orden, CASE cod_pais WHEN 'ES' THEN 'España' ELSE 'UE-27' END AS territorio,
    valor_pct, CAST(anio AS INTEGER) AS anio
FROM mother.digital_empresas_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND indicador IN ('inteligencia_artificial', 'nube')
  AND anio = (SELECT max(anio) FROM mother.digital_empresas_paises WHERE indicador = 'inteligencia_artificial' AND cod_pais = 'ES')
ORDER BY indicador_nombre, orden, territorio
```

```sql empresas_serie
SELECT CAST(anio AS INTEGER) AS anio,
    CASE cod_pais WHEN 'ES' THEN 'España' ELSE 'UE-27' END || ' · ' || lower(indicador_nombre) AS serie,
    valor_pct
FROM mother.digital_empresas_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND tamano = 'GE10'
ORDER BY anio, serie
```

```sql empresas_ult
SELECT CAST(max(anio) AS INTEGER) AS anio,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND indicador = 'inteligencia_artificial' AND tamano = 'GE10') AS ia_es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'inteligencia_artificial' AND tamano = 'GE10') AS ia_ue,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND indicador = 'inteligencia_artificial' AND tamano = '10-49') AS ia_peq,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND indicador = 'inteligencia_artificial' AND tamano = 'GE250') AS ia_gran,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND indicador = 'nube' AND tamano = 'GE10') AS nube_es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'nube' AND tamano = 'GE10') AS nube_ue,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND indicador = 'venta_online' AND tamano = 'GE10') AS venta_es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'venta_online' AND tamano = 'GE10') AS venta_ue
FROM mother.digital_empresas_paises
WHERE anio = (SELECT max(anio) FROM mother.digital_empresas_paises WHERE indicador = 'inteligencia_artificial' AND cod_pais = 'ES')
```

In {empresas_ult[0]?.anio}, {formatNumber(empresas_ult[0]?.ia_es, 1)} % of businesses with 10 or more employees used some artificial intelligence technology (EU-27: {formatNumber(empresas_ult[0]?.ia_ue, 1)} %): {formatNumber(empresas_ult[0]?.ia_peq, 1)} % of small ones and {formatNumber(empresas_ult[0]?.ia_gran, 1)} % of large ones. {formatNumber(empresas_ult[0]?.nube_es, 1)} % paid for cloud services (EU-27: {formatNumber(empresas_ult[0]?.nube_ue, 1)} %) and {formatNumber(empresas_ult[0]?.venta_es, 1)} % sold through e-commerce (EU-27: {formatNumber(empresas_ult[0]?.venta_ue, 1)} %).

<Grid cols=2>
    <BarChart
        data={empresas.filter(d => d.indicador_nombre === 'Usan alguna tecnología de inteligencia artificial')}
        x=tamano_nombre
        y=valor_pct
        series=territorio
        type=grouped
        sort=false
        yFmt='0"%"'
        colorPalette={['#b91c1c', '#94a3b8']}
        title="Businesses using artificial intelligence, % by size ({empresas_ult[0]?.anio})"
    />
    <BarChart
        data={empresas.filter(d => d.indicador_nombre === 'Usan servicios de nube de pago')}
        x=tamano_nombre
        y=valor_pct
        series=territorio
        type=grouped
        sort=false
        yFmt='0"%"'
        colorPalette={['#b91c1c', '#94a3b8']}
        title="Businesses paying for cloud services, % by size ({empresas_ult[0]?.anio})"
    />
</Grid>

<LineChart
    data={empresas_serie}
    x=anio
    y=valor_pct
    series=serie
    xFmt="0"
    yFmt='0"%"'
    colorPalette={['#b91c1c', '#1d4ed8', '#0f766e', '#fca5a5', '#93c5fd', '#99f6e4']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Businesses with 10 or more employees, %"
/>

<p class="text-xs text-gray-500">Eurostat, survey on ICT usage and e-commerce in enterprises (carried out in Spain by INE). Businesses with 10 or more employees, excluding the financial and primary sectors. Sizes by employees: small 10 to 49, medium 50 to 249, large 250 or more. The definition of artificial intelligence changed in 2023 and 2025 (it now includes generative AI). Size and indicator names are shown in Spanish.</p>

---

## Official sources

- **[Ministry for Digital Transformation and Civil Service – Broadband coverage report](https://digital.gob.es/telecomunicaciones-infraestructuras-digitales/areas-interes/banda-ancha/informacion-cobertura/informes-cobertura)**: [historical coverage database 2013-2024 by municipality, province and region](https://datos.gob.es/es/catalogo/e05251701-base-de-datos-historica-desde-2013-a2020-de-cobertura-banda-ancha-fija-y-movil) (datos.gob.es). <em>Caveat: the workbooks are no longer linked from the ministry's new website; the copy of the official file saved in the Internet Archive is used.</em>
- **[Eurostat – Survey on ICT usage in households](https://ec.europa.eu/eurostat/web/digital-economy-and-society/database)**: [isoc_ci_ifp_iu](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_ifp_iu/default/table), [isoc_ci_ifp_fu](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_ifp_fu/default/table), [isoc_ec_ib20](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_ib20/default/table), [isoc_ec_ibuy](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_ibuy/default/table), [isoc_sk_dskl_i21](https://ec.europa.eu/eurostat/databrowser/view/isoc_sk_dskl_i21/default/table), [isoc_ciegi_ac](https://ec.europa.eu/eurostat/databrowser/view/isoc_ciegi_ac/default/table), [isoc_ci_in_h](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_in_h/default/table) and, by region, [isoc_r_iuse_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_iuse_i/default/table), [isoc_r_blt12_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_blt12_i/default/table), [isoc_r_gov_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_gov_i/default/table) and [isoc_r_iacc_h](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_iacc_h/default/table). In Spain the survey is carried out by [INE (TIC-H)](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176741&menu=ultiDatos&idp=1254735976608).
- **Eurostat – Survey on ICT usage in enterprises**: [isoc_eb_ai](https://ec.europa.eu/eurostat/databrowser/view/isoc_eb_ai/default/table), [isoc_cicce_use](https://ec.europa.eu/eurostat/databrowser/view/isoc_cicce_use/default/table) and [isoc_ec_eseln2](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_eseln2/default/table).
- **[European Commission – Digital Decade (DESI)](https://digital-decade-desi.digital-strategy.ec.europa.eu/datasets/desi/indicators)**: FTTP, VHCN and 5G coverage, total and rural areas.
- **[OECD – Broadband statistics](https://www.oecd.org/en/topics/sub-issues/broadband-statistics.html)**: broadband subscriptions per 100 inhabitants and by technology.
- **[CNMC – CNMCData, telecommunications](https://data.cnmc.es/telecomunicaciones-y-sector-audiovisual)**: monthly data (lines by operator and number portings), geographic data (lines by province) and annual data (revenue and investment).
- **INE – Municipal register and CPI**: inhabitants of each municipality and province, and constant euros.
- **Own calculation**: people without coverage and coverage by municipality size. Method in [docs/elaboracion-propia/digital.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/digital.md).

<LastRefreshed prefix="Data updated" />
