---
title: Internet, banda ampla i bretxa digital
description: "Cobertura de fibra, 100 Mbps, 1 Gbps i 5G per província i municipi, habitants sense cobertura i bretxa rural, ús d'internet per edat, estudis i comunitat, línies i operadors, i ús de la intel·ligència artificial i el núvol a les empreses, amb la comparació amb la UE."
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

# 🌐 Internet, banda ampla i bretxa digital

Quants habitatges poden contractar fibra o 5G, quantes persones es queden sense una connexió ràpida, com canvia això entre les ciutats i els pobles, qui fa servir internet i qui no, i com estan Espanya, les seves comunitats i les seves empreses davant la resta de la Unió Europea.

<Grid cols=4>
    <KpiCard
        title="Habitatges amb fibra disponible"
        value={hitos[0]?.ftth}
        formattedValue="{formatNumber(hitos[0]?.ftth, 1)} %"
        period="cobertura FTTH, juny de {hitos[0]?.anio}"
        change={hitos[0]?.ftth - hitos[0]?.ftth_inicio}
        changeUnit=" pp"
        changePeriod="vs desembre de {hitos[0]?.anio_inicio}"
        direction="positive-up"
        source="Ministeri per a la Transformació Digital"
        sparklineData={ftth_serie.map(d => ({...d, y: d.cobertura_pct}))}
    />
    <KpiCard
        title="Habitants sense 100 Mbps"
        value={sin[0]?.sin_100}
        formattedValue={formatCompact(sin[0]?.sin_100, 1)}
        period="{formatNumber(sin[0]?.sin_100_pct, 1)} % de la població, juny de {sin[0]?.anio} · elaboració pròpia"
        direction="positive-down"
        source="Ministeri / INE (padró)"
        sparklineData={sin_serie.map(d => ({...d, y: d.poblacion_sin_cobertura}))}
    />
    <KpiCard
        title="Fan servir internet cada dia"
        value={uso_ult[0]?.es}
        formattedValue="{formatNumber(uso_ult[0]?.es, 1)} %"
        period="de les persones de 16 a 74 anys ({uso_ult[0]?.anio}) · UE-27: {formatNumber(uso_ult[0]?.ue, 1)} %"
        direction="positive-up"
        source="Eurostat – enquesta TIC"
        sparklineData={uso_serie.filter(d => d.es != null).map(d => ({...d, y: d.es}))}
    />
    <KpiCard
        title="Persones de 65 a 74 anys que fan servir internet"
        value={mayores_ult[0]?.es}
        formattedValue="{formatNumber(mayores_ult[0]?.es, 1)} %"
        period="en els últims 12 mesos ({mayores_ult[0]?.anio}) · UE-27: {formatNumber(mayores_ult[0]?.ue, 1)} %"
        change={mayores_ult[0]?.es - mayores_ult[0]?.es_2015}
        changeUnit=" pp"
        changePeriod="vs 2015"
        direction="positive-up"
        source="Eurostat – enquesta TIC"
        sparklineData={mayores_serie.filter(d => d.es != null).map(d => ({...d, y: d.es}))}
    />
</Grid>

```sql comparativa_internacional
SELECT * FROM mother.internacional_ultimo
WHERE indicador_id IN ('internet', 'competencias_digitales')
```

<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'internet')} />
<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'competencias_digitales')} />

## Quants habitatges poden contractar fibra?

```sql cob_grafico
SELECT CAST(anio AS INTEGER) AS anio, tecnologia_nombre AS tecnologia, cobertura_pct
FROM ${cob_es}
WHERE tecnologia IN ('ftth', 'mbps100', 'gbps1', 'movil_4g', 'movil_5g')
ORDER BY anio, tecnologia
```

El juny de {hitos[0]?.anio}, el {formatNumber(hitos[0]?.ftth, 1)} % dels habitatges podia contractar fibra fins a la llar, davant el {formatNumber(hitos[0]?.ftth_inicio, 1)} % del desembre de {hitos[0]?.anio_inicio}. El {formatNumber(hitos[0]?.mbps100, 1)} % tenia accés a 100 Mbps o més, el {formatNumber(hitos[0]?.gbps1, 1)} % a 1 Gbps, el {formatNumber(hitos[0]?.movil_4g, 1)} % a 4G i el {formatNumber(hitos[0]?.movil_5g, 1)} % a 5G.

<LineChart
    data={cob_grafico}
    x=anio
    y=cobertura_pct
    series=tecnologia
    xFmt="0"
    yFmt='0.0"%"'
    yMax=100
    colorPalette={['#1d4ed8', '#0f766e', '#7c3aed', '#f59e0b', '#b91c1c']}
    title="Cobertura de banda ampla a Espanya, % d'habitatges"
/>

<p class="text-xs text-gray-500">Cobertura: l'habitatge pot contractar aquest servei, no que el tingui contractat. Fins al 2015 les dades són de desembre i des del 2016 de juny. El 2021 el ministeri va passar a calcular per parcel·la cadastral (abans per nucli de població), i des del 2022 mesura les velocitats «en condicions de màxima demanda», així que la sèrie té salts de mètode en aquests anys. <em>Avís: la cobertura d'aquesta pàgina surt d'una còpia de l'Internet Archive del fitxer oficial del ministeri, que ja no l'enllaça.</em></p>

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

Amb la mesura comuna de la Comissió Europea, la fibra fins a la llar arribava el {ue_fttp_resumen[0]?.anio} al {formatNumber(ue_fttp_resumen[0]?.es, 1)} % de les llars d'Espanya i al {formatNumber(ue_fttp_resumen[0]?.ue, 1)} % de les de la UE-27. Espanya ocupava el lloc {ue_fttp_resumen[0]?.puesto} de {ue_fttp_resumen[0]?.paises} països.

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
        title="Llars amb fibra fins a la llar (FTTP) disponible, %"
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
        title="Cobertura FTTP a la UE ({ue_fttp_resumen[0]?.anio}), % de llars"
    />
</Grid>

## La bretxa entre pobles i ciutats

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

La fibra va arribar abans a les ciutats. El {brecha[0]?.anio_max}, any de més diferència, la cobertura de fibra dels municipis de 50.000 habitants o més superava en {formatNumber(brecha[0]?.brecha_max, 0)} punts la dels municipis de menys de 1.000. El {brecha[0]?.anio} la diferència era de {formatNumber(brecha[0]?.brecha, 1)} punts: {formatNumber(brecha[0]?.grandes, 1)} % davant {formatNumber(brecha[0]?.pequenos, 1)} %. Als {formatNumber(brecha[0]?.mun_pequenos, 0)} municipis de menys de 1.000 habitants hi viuen {formatNumber(brecha[0]?.pob_pequenos, 0)} persones, i unes {formatNumber(brecha[0]?.sin_pequenos, 0)} no tenen fibra disponible.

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
        title="Cobertura de fibra per mida del municipi, % dels habitants"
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
        title="Cobertura per mida del municipi, juny de {brecha[0]?.anio}"
    />
</Grid>

<p class="text-xs text-gray-500">Elaboració pròpia a partir de la cobertura municipal del Ministeri per a la Transformació Digital i del padró de l'INE: la cobertura de cada tram és la mitjana de la dels seus municipis ponderada per habitants (cobertura × habitants / habitants del tram). Mètode i limitacions a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/digital.md">docs/elaboracion-propia/digital.md</a>.</p>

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

A les zones rurals, segons la Comissió Europea, la fibra arribava el {rural_ue_ult[0]?.anio} al {formatNumber(rural_ue_ult[0]?.es_fttp, 1)} % de les llars d'Espanya i al {formatNumber(rural_ue_ult[0]?.ue_fttp, 1)} % de les de la UE-27; el 5G, al {formatNumber(rural_ue_ult[0]?.es_5g, 1)} % i al {formatNumber(rural_ue_ult[0]?.ue_5g, 1)} %.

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
    title="Llars amb fibra fins a la llar (FTTP), total i zones rurals, %"
/>

## Per província

```sql prov
SELECT c.cod AS cod_prov, c.nombre AS provincia, '/ca' || t.ruta AS ruta, CAST(c.anio AS INTEGER) AS anio,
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

El juny de {prov[0]?.anio}, la cobertura de fibra anava del {formatNumber(prov_extremos[0]?.min_ftth, 1)} % dels habitatges de {prov_extremos[0]?.menos} al {formatNumber(prov_extremos[0]?.max_ftth, 1)} % de {prov_extremos[0]?.mas}. La província amb més part de la població sense fibra disponible era {prov_extremos[0]?.mas_sin}: el {formatNumber(prov_extremos[0]?.max_sin_pct, 1)} % dels seus habitants.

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
        attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri per a la Transformació Digital"
        tooltip={[
            {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'ftth_pct', title: 'Fibra (FTTH)', fmt: '0.0"%"'},
            {id: 'mbps100_pct', title: '100 Mbps', fmt: '0.0"%"'},
            {id: 'movil_5g_pct', title: '5G', fmt: '0.0"%"'},
            {id: 'sin_ftth', title: 'Habitants sense fibra', fmt: '#,##0'}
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
        title="% dels habitants sense fibra disponible ({prov[0]?.anio}, elaboració pròpia)"
    />
</Grid>

<DataTable data={prov} link=ruta rows=all showLinkCol=false>
    <Column id=provincia title="Província" />
    <Column id=ftth_pct title="Fibra (FTTH)" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=gbps1_pct title="1 Gbps" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=sin_ftth title="Habitants sense fibra" fmt=num0 />
    <Column id=sin_100 title="Habitants sense 100 Mbps" fmt=num0 />
    <Column id=mun_sin_ftth title="Municipis sense fibra" fmt=num0 />
</DataTable>

<p class="text-xs text-gray-500">Mapa i percentatges de cobertura: % d'habitatges, dada oficial del ministeri. Habitants i municipis sense cobertura: elaboració pròpia (habitants del padró × part dels habitatges sense cobertura a cada municipi).</p>

## El teu municipi

```sql mun
SELECT municipio, provincia, poblacion, tramo, ftth_pct, mbps100_pct, gbps1_pct, movil_4g_pct, movil_5g_pct,
    ftth_inicio_pct, poblacion_sin_ftth, '/ca' || ruta AS ruta, CAST(anio AS INTEGER) AS anio, CAST(anio_inicio AS INTEGER) AS anio_inicio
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
SELECT municipio, provincia, poblacion, ftth_pct, mbps100_pct, movil_5g_pct, poblacion_sin_ftth, '/ca' || ruta AS ruta
FROM mother.digital_cobertura_municipios
WHERE poblacion >= 5000
ORDER BY ftth_pct, poblacion DESC
LIMIT 15
```

El juny de {mun[0]?.anio}, {formatNumber(mun_resumen[0]?.sin_fibra, 0)} dels {formatNumber(mun_resumen[0]?.total, 0)} municipis no tenien cap habitatge amb fibra disponible; hi viuen {formatNumber(mun_resumen[0]?.pob_sin_fibra, 0)} persones. {formatNumber(mun_resumen[0]?.sin_fibra_1000, 0)} d'aquests municipis tenen 1.000 habitants o més. {formatNumber(mun_resumen[0]?.sin_5g, 0)} municipis no tenien 5G.

<DataTable data={mun_peores} link=ruta rows=15 showLinkCol=false title="Municipis de 5.000 habitants o més amb menys fibra">
    <Column id=municipio title="Municipi" />
    <Column id=provincia title="Província" />
    <Column id=poblacion title="Habitants" fmt=num0 />
    <Column id=ftth_pct title="Fibra (FTTH)" fmt='0.0"%"' contentType=bar barColor="#fecaca" />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=poblacion_sin_ftth title="Habitants sense fibra" fmt=num0 />
</DataTable>

<DataTable data={mun} link=ruta rows=10 search=true showLinkCol=false title="Cerca el teu municipi">
    <Column id=municipio title="Municipi" />
    <Column id=provincia title="Província" />
    <Column id=poblacion title="Habitants" fmt=num0 />
    <Column id=ftth_pct title="Fibra (FTTH)" fmt='0.0"%"' />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=gbps1_pct title="1 Gbps" fmt='0.0"%"' />
    <Column id=movil_4g_pct title="4G" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=ftth_inicio_pct title="Fibra el 2013" fmt='0.0"%"' />
</DataTable>

<p class="text-xs text-gray-500">% d'habitatges del municipi que poden contractar cada servei el juny de {mun[0]?.anio}. «Fibra el 2013»: desembre de {mun[0]?.anio_inicio}, calculat llavors per nucli de població. Cerca qualsevol municipi a <a href="/ca/territorios/municipios">El teu municipi en dades</a>.</p>

## Qui fa servir internet?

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

El {uso_ult[0]?.anio}, el {formatNumber(uso_ult[0]?.es, 1)} % de les persones de 16 a 74 anys feia servir internet cada dia (UE-27: {formatNumber(uso_ult[0]?.ue, 1)} %). El {formatNumber(uso_nunca[0]?.es, 1)} % no l'havia fet servir mai, davant el {formatNumber(uso_nunca[0]?.es_2006, 1)} % del 2006 (UE-27: {formatNumber(uso_nunca[0]?.ue, 1)} %).

<LineChart
    data={uso_largo}
    x=anio
    y=valor_pct
    series=serie
    xFmt="0"
    yFmt='0"%"'
    colorPalette={['#b91c1c', '#1d4ed8', '#fca5a5', '#93c5fd']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Persones de 16 a 74 anys que fan servir internet cada dia i que no l'han fet servir mai, %"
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

La bretxa més gran és la de l'edat: el {grupos_es[0]?.anio} feia servir internet cada dia el {formatNumber(grupos_es[0]?.jovenes, 1)} % dels joves de 16 a 24 anys i el {formatNumber(grupos_es[0]?.mayores, 1)} % de les persones de 75 a 89. Per estudis, el {formatNumber(grupos_es[0]?.bajos, 1)} % de qui té estudis baixos davant el {formatNumber(grupos_es[0]?.superiores, 1)} % de qui té estudis superiors; a les zones rurals, el {formatNumber(grupos_es[0]?.rural, 1)} %, i a les ciutats, el {formatNumber(grupos_es[0]?.ciudades, 1)} %.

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
    title="Fan servir internet cada dia, % de cada grup ({grupos_es[0]?.anio})"
/>

<p class="text-xs text-gray-500">Eurostat, enquesta sobre l'ús de les TIC a les llars (a Espanya la fa l'INE). Excepte el grup de 75 a 89 anys, persones de 16 a 74 anys. Els grups per renda de la llar només es publiquen per a Espanya fins al 2020. Els noms dels grups es mostren en castellà.</p>

### Per comunitat autònoma

```sql ccaa
SELECT u.cod AS cod_ccaa, u.nombre AS comunidad, '/ca' || t.ruta AS ruta, CAST(u.anio AS INTEGER) AS anio,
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

El {ccaa[0]?.anio}, sense comptar Ceuta i Melilla (amb mostres petites), l'ús diari d'internet anava del {formatNumber(ccaa_extremos[0]?.min_uso, 1)} % de {ccaa_extremos[0]?.menos} al {formatNumber(ccaa_extremos[0]?.max_uso, 1)} % de {ccaa_extremos[0]?.mas}.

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
        attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Eurostat"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'uso_diario', title: 'Ús diari', fmt: '0.0"%"'},
            {id: 'compras', title: 'Compres en 12 mesos', fmt: '0.0"%"'},
            {id: 'administracion', title: 'Administració per internet', fmt: '0.0"%"'}
        ]}
    />
    <DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
        <Column id=comunidad title="Comunitat" />
        <Column id=uso_diario title="Ús diari" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
        <Column id=nunca title="Mai" fmt='0.0"%"' />
        <Column id=compras title="Compres" fmt='0.0"%"' />
        <Column id=administracion title="Administració" fmt='0.0"%"' />
        <Column id=hogares title="Llars amb internet" fmt='0.0"%"' />
    </DataTable>
</Grid>

<p class="text-xs text-gray-500">% de les persones de 16 a 74 anys (llars amb internet: % de les llars). Compres i administració: en els últims 12 mesos. Les mostres de Ceuta i Melilla són petites.</p>

## La gent gran, cada vegada més connectada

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

El {mayores_ult[0]?.anio}, el {formatNumber(mayores_ult[0]?.es, 1)} % de les persones de 65 a 74 anys havia fet servir internet l'últim any (UE-27: {formatNumber(mayores_ult[0]?.ue, 1)} %). Entre les més grans, la dada va passar del {formatNumber(mayores_75_inicio[0]?.valor_pct, 1)} % el {mayores_75_inicio[0]?.anio} al {formatNumber(mayores_75[0]?.valor_pct, 1)} % el {mayores_75[0]?.anio} ({mayores_75[0]?.grupo_nombre}).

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
    title="Persones grans que van fer servir internet en els últims 12 mesos, %"
/>

<p class="text-xs text-gray-500">Fins al 2024 Eurostat publica el grup de 75 anys o més; el 2025, el de 75 a 89 anys. Tots dos van a la mateixa línia.</p>

## Compres, tràmits i competències digitals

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

El {practicas_ult[0]?.anio}, el {formatNumber(practicas_ult[0]?.compras_es, 1)} % de les persones de 16 a 74 anys havia comprat alguna cosa per internet l'últim any (UE-27: {formatNumber(practicas_ult[0]?.compras_ue, 1)} %) i el {formatNumber(practicas_ult[0]?.admin_es, 1)} % havia fet algun tràmit amb l'administració per internet (UE-27: {formatNumber(practicas_ult[0]?.admin_ue, 1)} %). El {formatNumber(practicas_ult[0]?.comp_es, 1)} % tenia almenys competències digitals bàsiques, davant el {formatNumber(practicas_ult[0]?.comp_ue, 1)} % de la UE-27; l'objectiu europeu per al 2030 és el 80 %.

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
        title="Compres i tràmits per internet en els últims 12 mesos, % de 16 a 74 anys"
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
        title="Competències digitals bàsiques o superiors ({practicas_ult[0]?.anio}), % de 16 a 74 anys"
    />
</Grid>

<p class="text-xs text-gray-500">Tràmits amb l'administració: fins al 2021, qualsevol relació amb les administracions per internet; des del 2022, la pregunta canvia (ús de webs o aplicacions públiques), cosa que trenca la sèrie. Competències digitals: indicador europeu que combina cinc àrees (informació, comunicació, creació de continguts, seguretat i resolució de problemes); es mesura cada dos anys des del 2021.</p>

## Línies, operadors i el que ingressa el sector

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

El {susc_ult[0]?.anio} hi havia a Espanya {formatNumber(susc_ult[0]?.fija_es, 1)} línies de banda ampla fixa per cada 100 habitants (mitjana de l'OCDE: {formatNumber(susc_ult[0]?.fija_ocde, 1)}) i {formatNumber(susc_ult[0]?.movil_es, 1)} de banda ampla mòbil. El {formatNumber(susc_ult[0]?.fibra_es, 1)} % de les línies fixes eren de fibra, davant el {formatNumber(susc_ult[0]?.fibra_ocde, 1)} % de mitjana a l'OCDE.

<Grid cols=2>
    <LineChart
        data={suscripciones}
        x=anio
        y=suscripciones_por_100_hab
        series=pais
        xFmt="0"
        yFmt="0.0"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Línies de banda ampla fixa per 100 habitants"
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
        title="Fibra, % de les línies de banda ampla fixa ({susc_ult[0]?.anio})"
    />
</Grid>

```sql lineas_prov
SELECT l.cod_prov, l.provincia, '/ca' || t.ruta AS ruta, CAST(l.anio AS INTEGER) AS anio, l.lineas, l.lineas_por_100_hab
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

Per províncies, el {lineas_prov[0]?.anio} les línies de banda ampla fixa anaven de {formatNumber(lineas_prov_ext[0]?.min_l, 1)} per 100 habitants a {lineas_prov_ext[0]?.menos} a {formatNumber(lineas_prov_ext[0]?.max_l, 1)} a {lineas_prov_ext[0]?.mas}. Les línies es compten on és la connexió, així que hi pesen les segones residències i les empreses.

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
        attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: CNMC, INE"
        tooltip={[
            {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'lineas_por_100_hab', title: 'Línies per 100 habitants', fmt: '0.0'},
            {id: 'lineas', title: 'Línies', fmt: '#,##0'}
        ]}
    />
    <DataTable data={cuotas_ult} rows=all title="Quota de mercat per línies ({cuotas_ult[0]?.mes})">
        <Column id=servicio title="Servei" />
        <Column id=operador title="Operador" />
        <Column id=cuota_pct title="Quota" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
    </DataTable>
</Grid>

<Grid cols=2>
    <LineChart
        data={cuotas.filter(d => d.servicio === 'Banda ancha fija')}
        x=fecha
        y=cuota_pct
        series=operador
        yFmt='0"%"'
        title="Quota de mercat en banda ampla fixa, % de les línies"
    />
    <LineChart
        data={cuotas.filter(d => d.servicio === 'Telefonía móvil')}
        x=fecha
        y=cuota_pct
        series=operador
        yFmt='0"%"'
        title="Quota de mercat en telefonia mòbil, % de les línies"
    />
</Grid>

<p class="text-xs text-gray-500">CNMC, dades mensuals. Telefonia mòbil sense les línies de màquines (M2M). Orange i MÁSMÓVIL es van fusionar l'abril del 2024 (MasOrange). «Resto» i «Operadores móviles virtuales» agrupen els operadors petits. Els noms dels serveis i operadors es mostren en castellà.</p>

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

El {port_ult[0]?.anio} van canviar de companyia conservant el número {formatNumber(port_ult[0]?.portabilidades, 0)} línies mòbils: {formatNumber(port_ult[0]?.por_100_lineas, 1)} per cada 100 línies.

<BarChart
    data={portabilidades}
    x=anio
    y=por_100_lineas
    sort=false
    yFmt="0.0"
    fillColor="#7c3aed"
    title="Portabilitats mòbils a l'any per cada 100 línies mòbils"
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

Descomptada la inflació, el sector de telecomunicacions i audiovisual va ingressar {formatNumber(ingresos_hitos[0]?.ultimo, 0)} € per habitant el {ingresos_hitos[0]?.anio} ({formatNumber(ingresos_hitos[0]?.ultimo_meur, 0)} milions d'euros corrents), davant el màxim de {formatNumber(ingresos_hitos[0]?.maximo, 0)} € del {ingresos_hitos[0]?.anio_max}.

<LineChart
    data={ingresos}
    x=anio
    y=importe_eur_hab_real
    series=concepto
    xFmt="0"
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8', '#f59e0b']}
    title="Telecomunicacions: ingressos i inversió per habitant, en euros de {ingresos_hitos[0]?.anio_base}"
/>

<p class="text-xs text-gray-500">CNMC, dades generals anuals: ingressos de tots els serveis minoristes i majoristes de telecomunicacions i audiovisual, i inversió en infraestructures dels operadors. Euros constants amb l'IPC de l'INE; per habitant amb el padró.</p>

## Les empreses: intel·ligència artificial, núvol i venda en línia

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

El {empresas_ult[0]?.anio}, el {formatNumber(empresas_ult[0]?.ia_es, 1)} % de les empreses de 10 o més persones feia servir alguna tecnologia d'intel·ligència artificial (UE-27: {formatNumber(empresas_ult[0]?.ia_ue, 1)} %): el {formatNumber(empresas_ult[0]?.ia_peq, 1)} % de les petites i el {formatNumber(empresas_ult[0]?.ia_gran, 1)} % de les grans. El {formatNumber(empresas_ult[0]?.nube_es, 1)} % pagava serveis al núvol (UE-27: {formatNumber(empresas_ult[0]?.nube_ue, 1)} %) i el {formatNumber(empresas_ult[0]?.venta_es, 1)} % venia per comerç electrònic (UE-27: {formatNumber(empresas_ult[0]?.venta_ue, 1)} %).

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
        title="Empreses que fan servir intel·ligència artificial, % per mida ({empresas_ult[0]?.anio})"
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
        title="Empreses que paguen serveis al núvol, % per mida ({empresas_ult[0]?.anio})"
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
    title="Empreses de 10 o més persones ocupades, %"
/>

<p class="text-xs text-gray-500">Eurostat, enquesta sobre l'ús de les TIC i del comerç electrònic a les empreses (a Espanya la fa l'INE). Empreses de 10 o més persones ocupades, sense el sector financer ni el primari. Mides per persones ocupades: petites de 10 a 49, mitjanes de 50 a 249, grans de 250 o més. La definició d'intel·ligència artificial va canviar el 2023 i el 2025 (ara inclou la IA generativa). Els noms de mides i indicadors es mostren en castellà.</p>

---

## Fonts oficials

- **[Ministeri per a la Transformació Digital i de la Funció Pública – Informe de cobertura de banda ampla](https://digital.gob.es/telecomunicaciones-infraestructuras-digitales/areas-interes/banda-ancha/informacion-cobertura/informes-cobertura)**: [base de dades històrica de cobertura 2013-2024 per municipi, província i comunitat](https://datos.gob.es/es/catalogo/e05251701-base-de-datos-historica-desde-2013-a2020-de-cobertura-banda-ancha-fija-y-movil) (datos.gob.es). <em>Avís: els llibres ja no estan enllaçats al web nou del ministeri; es fa servir la còpia del fitxer oficial desada a l'Internet Archive.</em>
- **[Eurostat – Enquesta sobre l'ús de les TIC a les llars](https://ec.europa.eu/eurostat/web/digital-economy-and-society/database)**: [isoc_ci_ifp_iu](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_ifp_iu/default/table), [isoc_ci_ifp_fu](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_ifp_fu/default/table), [isoc_ec_ib20](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_ib20/default/table), [isoc_ec_ibuy](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_ibuy/default/table), [isoc_sk_dskl_i21](https://ec.europa.eu/eurostat/databrowser/view/isoc_sk_dskl_i21/default/table), [isoc_ciegi_ac](https://ec.europa.eu/eurostat/databrowser/view/isoc_ciegi_ac/default/table), [isoc_ci_in_h](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_in_h/default/table) i, per regions, [isoc_r_iuse_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_iuse_i/default/table), [isoc_r_blt12_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_blt12_i/default/table), [isoc_r_gov_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_gov_i/default/table) i [isoc_r_iacc_h](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_iacc_h/default/table). A Espanya l'enquesta la fa l'[INE (TIC-H)](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176741&menu=ultiDatos&idp=1254735976608).
- **Eurostat – Enquesta sobre l'ús de les TIC a les empreses**: [isoc_eb_ai](https://ec.europa.eu/eurostat/databrowser/view/isoc_eb_ai/default/table), [isoc_cicce_use](https://ec.europa.eu/eurostat/databrowser/view/isoc_cicce_use/default/table) i [isoc_ec_eseln2](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_eseln2/default/table).
- **[Comissió Europea – Dècada Digital (DESI)](https://digital-decade-desi.digital-strategy.ec.europa.eu/datasets/desi/indicators)**: cobertura FTTP, VHCN i 5G, total i zones rurals.
- **[OCDE – Broadband statistics](https://www.oecd.org/en/topics/sub-issues/broadband-statistics.html)**: subscripcions de banda ampla per 100 habitants i per tecnologia.
- **[CNMC – CNMCData, telecomunicacions](https://data.cnmc.es/telecomunicaciones-y-sector-audiovisual)**: dades mensuals (línies per operador i portabilitats), geogràfiques (línies per província) i anuals (ingressos i inversió).
- **INE – Padró municipal i IPC**: habitants de cada municipi i província, i euros constants.
- **Elaboració pròpia**: habitants sense cobertura i cobertura per mida de municipi. Mètode a [docs/elaboracion-propia/digital.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/digital.md).

<LastRefreshed prefix="Dades actualitzades" />
