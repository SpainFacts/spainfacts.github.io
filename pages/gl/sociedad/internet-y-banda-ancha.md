---
title: Internet, banda larga e fenda dixital
description: "Cobertura de fibra, 100 Mbps, 1 Gbps e 5G por provincia e municipio, habitantes sen cobertura e fenda rural, uso de internet por idade, estudos e comunidade, liñas e operadores, e uso da intelixencia artificial e a nube nas empresas, coa comparación coa UE."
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

# 🌐 Internet, banda larga e fenda dixital

Cantas vivendas poden contratar fibra ou 5G, cantas persoas quedan sen unha conexión rápida, como cambia iso entre as cidades e as vilas, quen usa internet e quen non, e como están España, as súas comunidades e as súas empresas fronte ao resto da Unión Europea.

<Grid cols=4>
    <KpiCard
        title="Vivendas con fibra dispoñible"
        value={hitos[0]?.ftth}
        formattedValue="{formatNumber(hitos[0]?.ftth, 1)} %"
        period="cobertura FTTH, xuño de {hitos[0]?.anio}"
        change={hitos[0]?.ftth - hitos[0]?.ftth_inicio}
        changeUnit=" pp"
        changePeriod="vs decembro de {hitos[0]?.anio_inicio}"
        direction="positive-up"
        source="Ministerio para a Transformación Dixital"
        sparklineData={ftth_serie.map(d => ({...d, y: d.cobertura_pct}))}
    />
    <KpiCard
        title="Habitantes sen 100 Mbps"
        value={sin[0]?.sin_100}
        formattedValue={formatCompact(sin[0]?.sin_100, 1)}
        period="{formatNumber(sin[0]?.sin_100_pct, 1)} % da poboación, xuño de {sin[0]?.anio} · elaboración propia"
        direction="positive-down"
        source="Ministerio / INE (padrón)"
        sparklineData={sin_serie.map(d => ({...d, y: d.poblacion_sin_cobertura}))}
    />
    <KpiCard
        title="Usan internet a diario"
        value={uso_ult[0]?.es}
        formattedValue="{formatNumber(uso_ult[0]?.es, 1)} %"
        period="das persoas de 16 a 74 anos ({uso_ult[0]?.anio}) · UE-27: {formatNumber(uso_ult[0]?.ue, 1)} %"
        direction="positive-up"
        source="Eurostat – enquisa TIC"
        sparklineData={uso_serie.filter(d => d.es != null).map(d => ({...d, y: d.es}))}
    />
    <KpiCard
        title="Persoas de 65 a 74 anos que usan internet"
        value={mayores_ult[0]?.es}
        formattedValue="{formatNumber(mayores_ult[0]?.es, 1)} %"
        period="nos últimos 12 meses ({mayores_ult[0]?.anio}) · UE-27: {formatNumber(mayores_ult[0]?.ue, 1)} %"
        change={mayores_ult[0]?.es - mayores_ult[0]?.es_2015}
        changeUnit=" pp"
        changePeriod="vs 2015"
        direction="positive-up"
        source="Eurostat – enquisa TIC"
        sparklineData={mayores_serie.filter(d => d.es != null).map(d => ({...d, y: d.es}))}
    />
</Grid>

```sql comparativa_internacional
SELECT * FROM mother.internacional_ultimo
WHERE indicador_id IN ('internet', 'competencias_digitales')
```

<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'internet')} />
<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'competencias_digitales')} />

## Cantas vivendas poden contratar fibra?

```sql cob_grafico
SELECT CAST(anio AS INTEGER) AS anio, tecnologia_nombre AS tecnologia, cobertura_pct
FROM ${cob_es}
WHERE tecnologia IN ('ftth', 'mbps100', 'gbps1', 'movil_4g', 'movil_5g')
ORDER BY anio, tecnologia
```

En xuño de {hitos[0]?.anio}, o {formatNumber(hitos[0]?.ftth, 1)} % das vivendas podía contratar fibra ata o fogar, fronte ao {formatNumber(hitos[0]?.ftth_inicio, 1)} % de decembro de {hitos[0]?.anio_inicio}. O {formatNumber(hitos[0]?.mbps100, 1)} % tiña acceso a 100 Mbps ou máis, o {formatNumber(hitos[0]?.gbps1, 1)} % a 1 Gbps, o {formatNumber(hitos[0]?.movil_4g, 1)} % a 4G e o {formatNumber(hitos[0]?.movil_5g, 1)} % a 5G.

<LineChart
    data={cob_grafico}
    x=anio
    y=cobertura_pct
    series=tecnologia
    xFmt="0"
    yFmt='0.0"%"'
    yMax=100
    colorPalette={['#1d4ed8', '#0f766e', '#7c3aed', '#f59e0b', '#b91c1c']}
    title="Cobertura de banda larga en España, % de vivendas"
/>

<p class="text-xs text-gray-500">Cobertura: a vivenda pode contratar ese servizo, non que o teña contratado. Ata 2015 os datos son de decembro e desde 2016 de xuño. En 2021 o ministerio pasou a calcular por parcela catastral (antes por núcleo de poboación), e desde 2022 mide as velocidades «en condicións de máxima demanda», así que a serie ten saltos de método neses anos. <em>Aviso: a cobertura desta páxina sae dunha copia do Internet Archive do ficheiro oficial do ministerio, que xa non o liga.</em></p>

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

Coa medición común da Comisión Europea, a fibra ata o fogar chegaba en {ue_fttp_resumen[0]?.anio} ao {formatNumber(ue_fttp_resumen[0]?.es, 1)} % dos fogares de España e ao {formatNumber(ue_fttp_resumen[0]?.ue, 1)} % dos da UE-27. España ocupaba o posto {ue_fttp_resumen[0]?.puesto} de {ue_fttp_resumen[0]?.paises} países.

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
        title="Fogares con fibra ata o fogar (FTTP) dispoñible, %"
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
        title="Cobertura FTTP na UE ({ue_fttp_resumen[0]?.anio}), % de fogares"
    />
</Grid>

## A fenda entre vilas e cidades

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

A fibra chegou antes ás cidades. En {brecha[0]?.anio_max}, ano de maior diferenza, a cobertura de fibra dos municipios de 50.000 habitantes ou máis superaba en {formatNumber(brecha[0]?.brecha_max, 0)} puntos a dos municipios de menos de 1.000. En {brecha[0]?.anio} a diferenza era de {formatNumber(brecha[0]?.brecha, 1)} puntos: {formatNumber(brecha[0]?.grandes, 1)} % fronte a {formatNumber(brecha[0]?.pequenos, 1)} %. Nos {formatNumber(brecha[0]?.mun_pequenos, 0)} municipios de menos de 1.000 habitantes viven {formatNumber(brecha[0]?.pob_pequenos, 0)} persoas, e unhas {formatNumber(brecha[0]?.sin_pequenos, 0)} non teñen fibra dispoñible.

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
        title="Cobertura de fibra por tamaño do municipio, % dos habitantes"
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
        title="Cobertura por tamaño do municipio, xuño de {brecha[0]?.anio}"
    />
</Grid>

<p class="text-xs text-gray-500">Elaboración propia a partir da cobertura municipal do Ministerio para a Transformación Dixital e do padrón do INE: a cobertura de cada tramo é a media da dos seus municipios ponderada por habitantes (cobertura × habitantes / habitantes do tramo). Método e limitacións en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/digital.md">docs/elaboracion-propia/digital.md</a>.</p>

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

Nas zonas rurais, segundo a Comisión Europea, a fibra chegaba en {rural_ue_ult[0]?.anio} ao {formatNumber(rural_ue_ult[0]?.es_fttp, 1)} % dos fogares de España e ao {formatNumber(rural_ue_ult[0]?.ue_fttp, 1)} % dos da UE-27; o 5G, ao {formatNumber(rural_ue_ult[0]?.es_5g, 1)} % e ao {formatNumber(rural_ue_ult[0]?.ue_5g, 1)} %.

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
    title="Fogares con fibra ata o fogar (FTTP), total e zonas rurais, %"
/>

## Por provincia

```sql prov
SELECT c.cod AS cod_prov, c.nombre AS provincia, '/gl' || t.ruta AS ruta, CAST(c.anio AS INTEGER) AS anio,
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

En xuño de {prov[0]?.anio}, a cobertura de fibra ía do {formatNumber(prov_extremos[0]?.min_ftth, 1)} % das vivendas de {prov_extremos[0]?.menos} ao {formatNumber(prov_extremos[0]?.max_ftth, 1)} % de {prov_extremos[0]?.mas}. A provincia con máis parte da súa poboación sen fibra dispoñible era {prov_extremos[0]?.mas_sin}: o {formatNumber(prov_extremos[0]?.max_sin_pct, 1)} % dos seus habitantes.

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
        attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio para a Transformación Dixital"
        tooltip={[
            {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'ftth_pct', title: 'Fibra (FTTH)', fmt: '0.0"%"'},
            {id: 'mbps100_pct', title: '100 Mbps', fmt: '0.0"%"'},
            {id: 'movil_5g_pct', title: '5G', fmt: '0.0"%"'},
            {id: 'sin_ftth', title: 'Habitantes sen fibra', fmt: '#,##0'}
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
        title="% dos habitantes sen fibra dispoñible ({prov[0]?.anio}, elaboración propia)"
    />
</Grid>

<DataTable data={prov} link=ruta rows=all showLinkCol=false>
    <Column id=provincia title="Provincia" />
    <Column id=ftth_pct title="Fibra (FTTH)" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=gbps1_pct title="1 Gbps" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=sin_ftth title="Habitantes sen fibra" fmt=num0 />
    <Column id=sin_100 title="Habitantes sen 100 Mbps" fmt=num0 />
    <Column id=mun_sin_ftth title="Municipios sen fibra" fmt=num0 />
</DataTable>

<p class="text-xs text-gray-500">Mapa e porcentaxes de cobertura: % de vivendas, dato oficial do ministerio. Habitantes e municipios sen cobertura: elaboración propia (habitantes do padrón × parte das vivendas sen cobertura en cada municipio).</p>

## O teu municipio

```sql mun
SELECT municipio, provincia, poblacion, tramo, ftth_pct, mbps100_pct, gbps1_pct, movil_4g_pct, movil_5g_pct,
    ftth_inicio_pct, poblacion_sin_ftth, '/gl' || ruta AS ruta, CAST(anio AS INTEGER) AS anio, CAST(anio_inicio AS INTEGER) AS anio_inicio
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
SELECT municipio, provincia, poblacion, ftth_pct, mbps100_pct, movil_5g_pct, poblacion_sin_ftth, '/gl' || ruta AS ruta
FROM mother.digital_cobertura_municipios
WHERE poblacion >= 5000
ORDER BY ftth_pct, poblacion DESC
LIMIT 15
```

En xuño de {mun[0]?.anio}, {formatNumber(mun_resumen[0]?.sin_fibra, 0)} dos {formatNumber(mun_resumen[0]?.total, 0)} municipios non tiñan ningunha vivenda con fibra dispoñible; neles viven {formatNumber(mun_resumen[0]?.pob_sin_fibra, 0)} persoas. {formatNumber(mun_resumen[0]?.sin_fibra_1000, 0)} deses municipios teñen 1.000 habitantes ou máis. {formatNumber(mun_resumen[0]?.sin_5g, 0)} municipios non tiñan 5G.

<DataTable data={mun_peores} link=ruta rows=15 showLinkCol=false title="Municipios de 5.000 habitantes ou máis con menos fibra">
    <Column id=municipio title="Municipio" />
    <Column id=provincia title="Provincia" />
    <Column id=poblacion title="Habitantes" fmt=num0 />
    <Column id=ftth_pct title="Fibra (FTTH)" fmt='0.0"%"' contentType=bar barColor="#fecaca" />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=poblacion_sin_ftth title="Habitantes sen fibra" fmt=num0 />
</DataTable>

<DataTable data={mun} link=ruta rows=10 search=true showLinkCol=false title="Busca o teu municipio">
    <Column id=municipio title="Municipio" />
    <Column id=provincia title="Provincia" />
    <Column id=poblacion title="Habitantes" fmt=num0 />
    <Column id=ftth_pct title="Fibra (FTTH)" fmt='0.0"%"' />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=gbps1_pct title="1 Gbps" fmt='0.0"%"' />
    <Column id=movil_4g_pct title="4G" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=ftth_inicio_pct title="Fibra en 2013" fmt='0.0"%"' />
</DataTable>

<p class="text-xs text-gray-500">% de vivendas do municipio que poden contratar cada servizo en xuño de {mun[0]?.anio}. «Fibra en 2013»: decembro de {mun[0]?.anio_inicio}, calculado daquela por núcleo de poboación. Busca calquera municipio en <a href="/gl/territorios/municipios">O teu municipio en datos</a>.</p>

## Quen usa internet?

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

En {uso_ult[0]?.anio}, o {formatNumber(uso_ult[0]?.es, 1)} % das persoas de 16 a 74 anos usaba internet todos os días (UE-27: {formatNumber(uso_ult[0]?.ue, 1)} %). O {formatNumber(uso_nunca[0]?.es, 1)} % non o usara nunca, fronte ao {formatNumber(uso_nunca[0]?.es_2006, 1)} % de 2006 (UE-27: {formatNumber(uso_nunca[0]?.ue, 1)} %).

<LineChart
    data={uso_largo}
    x=anio
    y=valor_pct
    series=serie
    xFmt="0"
    yFmt='0"%"'
    colorPalette={['#b91c1c', '#1d4ed8', '#fca5a5', '#93c5fd']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Persoas de 16 a 74 anos que usan internet a diario e que nunca o usaron, %"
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

A fenda máis grande é a da idade: en {grupos_es[0]?.anio} usaba internet a diario o {formatNumber(grupos_es[0]?.jovenes, 1)} % dos mozos de 16 a 24 anos e o {formatNumber(grupos_es[0]?.mayores, 1)} % das persoas de 75 a 89. Por estudos, o {formatNumber(grupos_es[0]?.bajos, 1)} % de quen ten estudos baixos fronte ao {formatNumber(grupos_es[0]?.superiores, 1)} % de quen ten estudos superiores; nas zonas rurais, o {formatNumber(grupos_es[0]?.rural, 1)} %, e nas cidades, o {formatNumber(grupos_es[0]?.ciudades, 1)} %.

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
    title="Usan internet a diario, % de cada grupo ({grupos_es[0]?.anio})"
/>

<p class="text-xs text-gray-500">Eurostat, enquisa sobre o uso das TIC nos fogares (en España faina o INE). Agás o grupo de 75 a 89 anos, persoas de 16 a 74 anos. Os grupos por renda do fogar só se publican para España ata 2020. Os nomes dos grupos móstranse en castelán.</p>

### Por comunidade autónoma

```sql ccaa
SELECT u.cod AS cod_ccaa, u.nombre AS comunidad, '/gl' || t.ruta AS ruta, CAST(u.anio AS INTEGER) AS anio,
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

En {ccaa[0]?.anio}, sen contar Ceuta e Melilla (con mostras pequenas), o uso diario de internet ía do {formatNumber(ccaa_extremos[0]?.min_uso, 1)} % de {ccaa_extremos[0]?.menos} ao {formatNumber(ccaa_extremos[0]?.max_uso, 1)} % de {ccaa_extremos[0]?.mas}.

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
        attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Eurostat"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'uso_diario', title: 'Uso diario', fmt: '0.0"%"'},
            {id: 'compras', title: 'Compras en 12 meses', fmt: '0.0"%"'},
            {id: 'administracion', title: 'Administración por internet', fmt: '0.0"%"'}
        ]}
    />
    <DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
        <Column id=comunidad title="Comunidade" />
        <Column id=uso_diario title="Uso diario" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
        <Column id=nunca title="Nunca" fmt='0.0"%"' />
        <Column id=compras title="Compras" fmt='0.0"%"' />
        <Column id=administracion title="Administración" fmt='0.0"%"' />
        <Column id=hogares title="Fogares con internet" fmt='0.0"%"' />
    </DataTable>
</Grid>

<p class="text-xs text-gray-500">% das persoas de 16 a 74 anos (fogares con internet: % dos fogares). Compras e administración: nos últimos 12 meses. As mostras de Ceuta e Melilla son pequenas.</p>

## As persoas maiores, cada vez máis conectadas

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

En {mayores_ult[0]?.anio}, o {formatNumber(mayores_ult[0]?.es, 1)} % das persoas de 65 a 74 anos usara internet no último ano (UE-27: {formatNumber(mayores_ult[0]?.ue, 1)} %). Entre as de máis idade, o dato pasou do {formatNumber(mayores_75_inicio[0]?.valor_pct, 1)} % en {mayores_75_inicio[0]?.anio} ao {formatNumber(mayores_75[0]?.valor_pct, 1)} % en {mayores_75[0]?.anio} ({mayores_75[0]?.grupo_nombre}).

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
    title="Persoas maiores que usaron internet nos últimos 12 meses, %"
/>

<p class="text-xs text-gray-500">Ata 2024 Eurostat publica o grupo de 75 anos ou máis; en 2025, o de 75 a 89 anos. Os dous van na mesma liña.</p>

## Compras, trámites e competencias dixitais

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

En {practicas_ult[0]?.anio}, o {formatNumber(practicas_ult[0]?.compras_es, 1)} % das persoas de 16 a 74 anos comprara algo por internet no último ano (UE-27: {formatNumber(practicas_ult[0]?.compras_ue, 1)} %) e o {formatNumber(practicas_ult[0]?.admin_es, 1)} % fixera algún trámite coa administración por internet (UE-27: {formatNumber(practicas_ult[0]?.admin_ue, 1)} %). O {formatNumber(practicas_ult[0]?.comp_es, 1)} % tiña polo menos competencias dixitais básicas, fronte ao {formatNumber(practicas_ult[0]?.comp_ue, 1)} % da UE-27; o obxectivo europeo para 2030 é o 80 %.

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
        title="Compras e trámites por internet nos últimos 12 meses, % de 16 a 74 anos"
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
        title="Competencias dixitais básicas ou superiores ({practicas_ult[0]?.anio}), % de 16 a 74 anos"
    />
</Grid>

<p class="text-xs text-gray-500">Trámites coa administración: ata 2021, calquera relación coas administracións por internet; desde 2022, a pregunta cambia (uso de webs ou aplicacións públicas), o que rompe a serie. Competencias dixitais: indicador europeo que combina cinco áreas (información, comunicación, creación de contidos, seguridade e resolución de problemas); mídese cada dous anos desde 2021.</p>

## Liñas, operadores e o que ingresa o sector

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

En {susc_ult[0]?.anio} había en España {formatNumber(susc_ult[0]?.fija_es, 1)} liñas de banda larga fixa por cada 100 habitantes (media da OCDE: {formatNumber(susc_ult[0]?.fija_ocde, 1)}) e {formatNumber(susc_ult[0]?.movil_es, 1)} de banda larga móbil. O {formatNumber(susc_ult[0]?.fibra_es, 1)} % das liñas fixas eran de fibra, fronte ao {formatNumber(susc_ult[0]?.fibra_ocde, 1)} % de media na ELGA.

<Grid cols=2>
    <LineChart
        data={suscripciones}
        x=anio
        y=suscripciones_por_100_hab
        series=pais
        xFmt="0"
        yFmt="0.0"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Liñas de banda larga fixa por 100 habitantes"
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
        title="Fibra, % das liñas de banda larga fixa ({susc_ult[0]?.anio})"
    />
</Grid>

```sql lineas_prov
SELECT l.cod_prov, l.provincia, '/gl' || t.ruta AS ruta, CAST(l.anio AS INTEGER) AS anio, l.lineas, l.lineas_por_100_hab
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

Por provincias, en {lineas_prov[0]?.anio} as liñas de banda larga fixa ían de {formatNumber(lineas_prov_ext[0]?.min_l, 1)} por 100 habitantes en {lineas_prov_ext[0]?.menos} a {formatNumber(lineas_prov_ext[0]?.max_l, 1)} en {lineas_prov_ext[0]?.mas}. As liñas cóntanse onde está a conexión, así que pesan as segundas residencias e as empresas.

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
        attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: CNMC, INE"
        tooltip={[
            {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'lineas_por_100_hab', title: 'Liñas por 100 habitantes', fmt: '0.0'},
            {id: 'lineas', title: 'Liñas', fmt: '#,##0'}
        ]}
    />
    <DataTable data={cuotas_ult} rows=all title="Cota de mercado por liñas ({cuotas_ult[0]?.mes})">
        <Column id=servicio title="Servizo" />
        <Column id=operador title="Operador" />
        <Column id=cuota_pct title="Cota" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
    </DataTable>
</Grid>

<Grid cols=2>
    <LineChart
        data={cuotas.filter(d => d.servicio === 'Banda ancha fija')}
        x=fecha
        y=cuota_pct
        series=operador
        yFmt='0"%"'
        title="Cota de mercado en banda larga fixa, % das liñas"
    />
    <LineChart
        data={cuotas.filter(d => d.servicio === 'Telefonía móvil')}
        x=fecha
        y=cuota_pct
        series=operador
        yFmt='0"%"'
        title="Cota de mercado en telefonía móbil, % das liñas"
    />
</Grid>

<p class="text-xs text-gray-500">CNMC, datos mensuais. Telefonía móbil sen as liñas de máquinas (M2M). Orange e MÁSMÓVIL fusionáronse en abril de 2024 (MasOrange). «Resto» e «Operadores móviles virtuales» agrupan os operadores pequenos. Os nomes dos servizos e operadores móstranse en castelán.</p>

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

En {port_ult[0]?.anio} cambiaron de compañía conservando o número {formatNumber(port_ult[0]?.portabilidades, 0)} liñas móbiles: {formatNumber(port_ult[0]?.por_100_lineas, 1)} por cada 100 liñas.

<BarChart
    data={portabilidades}
    x=anio
    y=por_100_lineas
    sort=false
    yFmt="0.0"
    fillColor="#7c3aed"
    title="Portabilidades móbiles ao ano por cada 100 liñas móbiles"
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

Descontada a inflación, o sector de telecomunicacións e audiovisual ingresou {formatNumber(ingresos_hitos[0]?.ultimo, 0)} € por habitante en {ingresos_hitos[0]?.anio} ({formatNumber(ingresos_hitos[0]?.ultimo_meur, 0)} millóns de euros correntes), fronte ao máximo de {formatNumber(ingresos_hitos[0]?.maximo, 0)} € de {ingresos_hitos[0]?.anio_max}.

<LineChart
    data={ingresos}
    x=anio
    y=importe_eur_hab_real
    series=concepto
    xFmt="0"
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8', '#f59e0b']}
    title="Telecomunicacións: ingresos e investimento por habitante, en euros de {ingresos_hitos[0]?.anio_base}"
/>

<p class="text-xs text-gray-500">CNMC, datos xerais anuais: ingresos de todos os servizos polo miúdo e por xunto de telecomunicacións e audiovisual, e investimento en infraestruturas dos operadores. Euros constantes co IPC do INE; por habitante co padrón.</p>

## As empresas: intelixencia artificial, nube e venda en liña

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

En {empresas_ult[0]?.anio}, o {formatNumber(empresas_ult[0]?.ia_es, 1)} % das empresas de 10 ou máis persoas usaba algunha tecnoloxía de intelixencia artificial (UE-27: {formatNumber(empresas_ult[0]?.ia_ue, 1)} %): o {formatNumber(empresas_ult[0]?.ia_peq, 1)} % das pequenas e o {formatNumber(empresas_ult[0]?.ia_gran, 1)} % das grandes. O {formatNumber(empresas_ult[0]?.nube_es, 1)} % pagaba servizos na nube (UE-27: {formatNumber(empresas_ult[0]?.nube_ue, 1)} %) e o {formatNumber(empresas_ult[0]?.venta_es, 1)} % vendía por comercio electrónico (UE-27: {formatNumber(empresas_ult[0]?.venta_ue, 1)} %).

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
        title="Empresas que usan intelixencia artificial, % por tamaño ({empresas_ult[0]?.anio})"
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
        title="Empresas que pagan servizos na nube, % por tamaño ({empresas_ult[0]?.anio})"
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
    title="Empresas de 10 ou máis persoas ocupadas, %"
/>

<p class="text-xs text-gray-500">Eurostat, enquisa sobre o uso das TIC e do comercio electrónico nas empresas (en España faina o INE). Empresas de 10 ou máis persoas ocupadas, sen o sector financeiro nin o primario. Tamaños por persoas ocupadas: pequenas de 10 a 49, medianas de 50 a 249, grandes de 250 ou máis. A definición de intelixencia artificial cambiou en 2023 e 2025 (agora inclúe a IA xerativa). Os nomes de tamaños e indicadores móstranse en castelán.</p>

---

## Fontes oficiais

- **[Ministerio para a Transformación Dixital e da Función Pública – Informe de cobertura de banda larga](https://digital.gob.es/telecomunicaciones-infraestructuras-digitales/areas-interes/banda-ancha/informacion-cobertura/informes-cobertura)**: [base de datos histórica de cobertura 2013-2024 por municipio, provincia e comunidade](https://datos.gob.es/es/catalogo/e05251701-base-de-datos-historica-desde-2013-a2020-de-cobertura-banda-ancha-fija-y-movil) (datos.gob.es). <em>Aviso: os libros xa non están ligados na web nova do ministerio; úsase a copia do ficheiro oficial gardada no Internet Archive.</em>
- **[Eurostat – Enquisa sobre o uso das TIC nos fogares](https://ec.europa.eu/eurostat/web/digital-economy-and-society/database)**: [isoc_ci_ifp_iu](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_ifp_iu/default/table), [isoc_ci_ifp_fu](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_ifp_fu/default/table), [isoc_ec_ib20](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_ib20/default/table), [isoc_ec_ibuy](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_ibuy/default/table), [isoc_sk_dskl_i21](https://ec.europa.eu/eurostat/databrowser/view/isoc_sk_dskl_i21/default/table), [isoc_ciegi_ac](https://ec.europa.eu/eurostat/databrowser/view/isoc_ciegi_ac/default/table), [isoc_ci_in_h](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_in_h/default/table) e, por rexións, [isoc_r_iuse_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_iuse_i/default/table), [isoc_r_blt12_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_blt12_i/default/table), [isoc_r_gov_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_gov_i/default/table) e [isoc_r_iacc_h](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_iacc_h/default/table). En España a enquisa faina o [INE (TIC-H)](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176741&menu=ultiDatos&idp=1254735976608).
- **Eurostat – Enquisa sobre o uso das TIC nas empresas**: [isoc_eb_ai](https://ec.europa.eu/eurostat/databrowser/view/isoc_eb_ai/default/table), [isoc_cicce_use](https://ec.europa.eu/eurostat/databrowser/view/isoc_cicce_use/default/table) e [isoc_ec_eseln2](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_eseln2/default/table).
- **[Comisión Europea – Década Dixital (DESI)](https://digital-decade-desi.digital-strategy.ec.europa.eu/datasets/desi/indicators)**: cobertura FTTP, VHCN e 5G, total e zonas rurais.
- **[OCDE – Broadband statistics](https://www.oecd.org/en/topics/sub-issues/broadband-statistics.html)**: subscricións de banda larga por 100 habitantes e por tecnoloxía.
- **[CNMC – CNMCData, telecomunicacións](https://data.cnmc.es/telecomunicaciones-y-sector-audiovisual)**: datos mensuais (liñas por operador e portabilidades), xeográficos (liñas por provincia) e anuais (ingresos e investimento).
- **INE – Padrón municipal e IPC**: habitantes de cada municipio e provincia, e euros constantes.
- **Elaboración propia**: habitantes sen cobertura e cobertura por tamaño de municipio. Método en [docs/elaboracion-propia/digital.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/digital.md).

<LastRefreshed prefix="Datos actualizados" />
