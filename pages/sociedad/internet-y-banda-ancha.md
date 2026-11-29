---
title: Internet, banda ancha y brecha digital
description: "Cobertura de fibra, 100 Mbps, 1 Gbps y 5G por provincia y municipio, habitantes sin cobertura y brecha rural, uso de internet por edad, estudios y comunidad, líneas y operadores, y uso de la inteligencia artificial y la nube en las empresas, con la comparación con la UE."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import Comparativa from '../../../../../../src/lib/components/Comparativa.svelte';
    import { formatNumber, formatCompact } from '../../../../../../src/lib/utils.js';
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

# 🌐 Internet, banda ancha y brecha digital

Cuántas viviendas pueden contratar fibra o 5G, cuántas personas se quedan sin una conexión rápida, cómo cambia eso entre las ciudades y los pueblos, quién usa internet y quién no, y cómo están España, sus comunidades y sus empresas frente al resto de la Unión Europea.

<Grid cols=4>
    <KpiCard
        title="Viviendas con fibra disponible"
        value={hitos[0]?.ftth}
        formattedValue="{formatNumber(hitos[0]?.ftth, 1)} %"
        period="cobertura FTTH, junio de {hitos[0]?.anio}"
        change={hitos[0]?.ftth - hitos[0]?.ftth_inicio}
        changeUnit=" pp"
        changePeriod="vs diciembre de {hitos[0]?.anio_inicio}"
        direction="positive-up"
        source="Ministerio para la Transformación Digital"
        sparklineData={ftth_serie.map(d => ({...d, y: d.cobertura_pct}))}
    />
    <KpiCard
        title="Habitantes sin 100 Mbps"
        value={sin[0]?.sin_100}
        formattedValue={formatCompact(sin[0]?.sin_100, 1)}
        period="{formatNumber(sin[0]?.sin_100_pct, 1)} % de la población, junio de {sin[0]?.anio} · elaboración propia"
        direction="positive-down"
        source="Ministerio / INE (padrón)"
        sparklineData={sin_serie.map(d => ({...d, y: d.poblacion_sin_cobertura}))}
    />
    <KpiCard
        title="Usan internet a diario"
        value={uso_ult[0]?.es}
        formattedValue="{formatNumber(uso_ult[0]?.es, 1)} %"
        period="de las personas de 16 a 74 años ({uso_ult[0]?.anio}) · UE-27: {formatNumber(uso_ult[0]?.ue, 1)} %"
        direction="positive-up"
        source="Eurostat – encuesta TIC"
        sparklineData={uso_serie.filter(d => d.es != null).map(d => ({...d, y: d.es}))}
    />
    <KpiCard
        title="Personas de 65 a 74 años que usan internet"
        value={mayores_ult[0]?.es}
        formattedValue="{formatNumber(mayores_ult[0]?.es, 1)} %"
        period="en los últimos 12 meses ({mayores_ult[0]?.anio}) · UE-27: {formatNumber(mayores_ult[0]?.ue, 1)} %"
        change={mayores_ult[0]?.es - mayores_ult[0]?.es_2015}
        changeUnit=" pp"
        changePeriod="vs 2015"
        direction="positive-up"
        source="Eurostat – encuesta TIC"
        sparklineData={mayores_serie.filter(d => d.es != null).map(d => ({...d, y: d.es}))}
    />
</Grid>

```sql comparativa_internacional
SELECT * FROM mother.internacional_ultimo
WHERE indicador_id IN ('internet', 'competencias_digitales')
```

<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'internet')} />
<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'competencias_digitales')} />

## ¿Cuántas viviendas pueden contratar fibra?

```sql cob_grafico
SELECT CAST(anio AS INTEGER) AS anio, tecnologia_nombre AS tecnologia, cobertura_pct
FROM ${cob_es}
WHERE tecnologia IN ('ftth', 'mbps100', 'gbps1', 'movil_4g', 'movil_5g')
ORDER BY anio, tecnologia
```

En junio de {hitos[0]?.anio}, el {formatNumber(hitos[0]?.ftth, 1)} % de las viviendas podía contratar fibra hasta el hogar, frente al {formatNumber(hitos[0]?.ftth_inicio, 1)} % de diciembre de {hitos[0]?.anio_inicio}. El {formatNumber(hitos[0]?.mbps100, 1)} % tenía acceso a 100 Mbps o más, el {formatNumber(hitos[0]?.gbps1, 1)} % a 1 Gbps, el {formatNumber(hitos[0]?.movil_4g, 1)} % a 4G y el {formatNumber(hitos[0]?.movil_5g, 1)} % a 5G.

<LineChart
    data={cob_grafico}
    x=anio
    y=cobertura_pct
    series=tecnologia
    xFmt="0"
    yFmt='0.0"%"'
    yMax=100
    colorPalette={['#1d4ed8', '#0f766e', '#7c3aed', '#f59e0b', '#b91c1c']}
    title="Cobertura de banda ancha en España, % de viviendas"
/>

<p class="text-xs text-gray-500">Cobertura: la vivienda puede contratar ese servicio, no que lo tenga contratado. Hasta 2015 los datos son de diciembre y desde 2016 de junio. En 2021 el ministerio pasó a calcular por parcela catastral (antes por núcleo de población), y desde 2022 mide las velocidades «en condiciones de máxima demanda», así que la serie tiene saltos de método en esos años. <em>Aviso: la cobertura de esta página sale de una copia del Internet Archive del fichero oficial del ministerio, que ya no lo enlaza.</em></p>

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

Con la medición común de la Comisión Europea, la fibra hasta el hogar llegaba en {ue_fttp_resumen[0]?.anio} al {formatNumber(ue_fttp_resumen[0]?.es, 1)} % de los hogares de España y al {formatNumber(ue_fttp_resumen[0]?.ue, 1)} % de los de la UE-27. España ocupaba el puesto {ue_fttp_resumen[0]?.puesto} de {ue_fttp_resumen[0]?.paises} países.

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
        title="Hogares con fibra hasta el hogar (FTTP) disponible, %"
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
        title="Cobertura FTTP en la UE ({ue_fttp_resumen[0]?.anio}), % de hogares"
    />
</Grid>

## La brecha entre pueblos y ciudades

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

La fibra llegó antes a las ciudades. En {brecha[0]?.anio_max}, año de mayor diferencia, la cobertura de fibra de los municipios de 50.000 habitantes o más superaba en {formatNumber(brecha[0]?.brecha_max, 0)} puntos a la de los municipios de menos de 1.000. En {brecha[0]?.anio} la diferencia era de {formatNumber(brecha[0]?.brecha, 1)} puntos: {formatNumber(brecha[0]?.grandes, 1)} % frente a {formatNumber(brecha[0]?.pequenos, 1)} %. En los {formatNumber(brecha[0]?.mun_pequenos, 0)} municipios de menos de 1.000 habitantes viven {formatNumber(brecha[0]?.pob_pequenos, 0)} personas, y unas {formatNumber(brecha[0]?.sin_pequenos, 0)} no tienen fibra disponible.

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
        title="Cobertura de fibra por tamaño del municipio, % de los habitantes"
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
        title="Cobertura por tamaño del municipio, junio de {brecha[0]?.anio}"
    />
</Grid>

<p class="text-xs text-gray-500">Elaboración propia a partir de la cobertura municipal del Ministerio para la Transformación Digital y del padrón del INE: la cobertura de cada tramo es la media de la de sus municipios ponderada por habitantes (cobertura × habitantes / habitantes del tramo). Método y limitaciones en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/digital.md">docs/elaboracion-propia/digital.md</a>.</p>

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

En las zonas rurales, según la Comisión Europea, la fibra llegaba en {rural_ue_ult[0]?.anio} al {formatNumber(rural_ue_ult[0]?.es_fttp, 1)} % de los hogares de España y al {formatNumber(rural_ue_ult[0]?.ue_fttp, 1)} % de los de la UE-27; el 5G, al {formatNumber(rural_ue_ult[0]?.es_5g, 1)} % y al {formatNumber(rural_ue_ult[0]?.ue_5g, 1)} %.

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
    title="Hogares con fibra hasta el hogar (FTTP), total y zonas rurales, %"
/>

## Por provincia

```sql prov
SELECT c.cod AS cod_prov, c.nombre AS provincia, t.ruta, CAST(c.anio AS INTEGER) AS anio,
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

En junio de {prov[0]?.anio}, la cobertura de fibra iba del {formatNumber(prov_extremos[0]?.min_ftth, 1)} % de las viviendas de {prov_extremos[0]?.menos} al {formatNumber(prov_extremos[0]?.max_ftth, 1)} % de {prov_extremos[0]?.mas}. La provincia con más parte de su población sin fibra disponible era {prov_extremos[0]?.mas_sin}: el {formatNumber(prov_extremos[0]?.max_sin_pct, 1)} % de sus habitantes.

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
        attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio para la Transformación Digital"
        tooltip={[
            {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'ftth_pct', title: 'Fibra (FTTH)', fmt: '0.0"%"'},
            {id: 'mbps100_pct', title: '100 Mbps', fmt: '0.0"%"'},
            {id: 'movil_5g_pct', title: '5G', fmt: '0.0"%"'},
            {id: 'sin_ftth', title: 'Habitantes sin fibra', fmt: '#,##0'}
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
        title="% de los habitantes sin fibra disponible ({prov[0]?.anio}, elaboración propia)"
    />
</Grid>

<DataTable data={prov} link=ruta rows=all showLinkCol=false>
    <Column id=provincia title="Provincia" />
    <Column id=ftth_pct title="Fibra (FTTH)" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=gbps1_pct title="1 Gbps" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=sin_ftth title="Habitantes sin fibra" fmt=num0 />
    <Column id=sin_100 title="Habitantes sin 100 Mbps" fmt=num0 />
    <Column id=mun_sin_ftth title="Municipios sin fibra" fmt=num0 />
</DataTable>

<p class="text-xs text-gray-500">Mapa y porcentajes de cobertura: % de viviendas, dato oficial del ministerio. Habitantes y municipios sin cobertura: elaboración propia (habitantes del padrón × parte de las viviendas sin cobertura en cada municipio).</p>

## Tu municipio

```sql mun
SELECT municipio, provincia, poblacion, tramo, ftth_pct, mbps100_pct, gbps1_pct, movil_4g_pct, movil_5g_pct,
    ftth_inicio_pct, poblacion_sin_ftth, ruta, CAST(anio AS INTEGER) AS anio, CAST(anio_inicio AS INTEGER) AS anio_inicio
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
SELECT municipio, provincia, poblacion, ftth_pct, mbps100_pct, movil_5g_pct, poblacion_sin_ftth, ruta
FROM mother.digital_cobertura_municipios
WHERE poblacion >= 5000
ORDER BY ftth_pct, poblacion DESC
LIMIT 15
```

En junio de {mun[0]?.anio}, {formatNumber(mun_resumen[0]?.sin_fibra, 0)} de los {formatNumber(mun_resumen[0]?.total, 0)} municipios no tenían ninguna vivienda con fibra disponible; en ellos viven {formatNumber(mun_resumen[0]?.pob_sin_fibra, 0)} personas. {formatNumber(mun_resumen[0]?.sin_fibra_1000, 0)} de esos municipios tienen 1.000 habitantes o más. {formatNumber(mun_resumen[0]?.sin_5g, 0)} municipios no tenían 5G.

<DataTable data={mun_peores} link=ruta rows=15 showLinkCol=false title="Municipios de 5.000 habitantes o más con menos fibra">
    <Column id=municipio title="Municipio" />
    <Column id=provincia title="Provincia" />
    <Column id=poblacion title="Habitantes" fmt=num0 />
    <Column id=ftth_pct title="Fibra (FTTH)" fmt='0.0"%"' contentType=bar barColor="#fecaca" />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=poblacion_sin_ftth title="Habitantes sin fibra" fmt=num0 />
</DataTable>

<DataTable data={mun} link=ruta rows=10 search=true showLinkCol=false title="Busca tu municipio">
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

<p class="text-xs text-gray-500">% de viviendas del municipio que pueden contratar cada servicio en junio de {mun[0]?.anio}. «Fibra en 2013»: diciembre de {mun[0]?.anio_inicio}, calculado entonces por núcleo de población. Busca cualquier municipio en <a href="/territorios/municipios">Tu municipio en datos</a>.</p>

## ¿Quién usa internet?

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

En {uso_ult[0]?.anio}, el {formatNumber(uso_ult[0]?.es, 1)} % de las personas de 16 a 74 años usaba internet todos los días (UE-27: {formatNumber(uso_ult[0]?.ue, 1)} %). El {formatNumber(uso_nunca[0]?.es, 1)} % no lo había usado nunca, frente al {formatNumber(uso_nunca[0]?.es_2006, 1)} % de 2006 (UE-27: {formatNumber(uso_nunca[0]?.ue, 1)} %).

<LineChart
    data={uso_largo}
    x=anio
    y=valor_pct
    series=serie
    xFmt="0"
    yFmt='0"%"'
    colorPalette={['#b91c1c', '#1d4ed8', '#fca5a5', '#93c5fd']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Personas de 16 a 74 años que usan internet a diario y que nunca lo han usado, %"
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

La brecha más grande es la de la edad: en {grupos_es[0]?.anio} usaba internet a diario el {formatNumber(grupos_es[0]?.jovenes, 1)} % de los jóvenes de 16 a 24 años y el {formatNumber(grupos_es[0]?.mayores, 1)} % de las personas de 75 a 89. Por estudios, el {formatNumber(grupos_es[0]?.bajos, 1)} % de quienes tienen estudios bajos frente al {formatNumber(grupos_es[0]?.superiores, 1)} % de quienes tienen estudios superiores; en las zonas rurales, el {formatNumber(grupos_es[0]?.rural, 1)} %, y en las ciudades, el {formatNumber(grupos_es[0]?.ciudades, 1)} %.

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

<p class="text-xs text-gray-500">Eurostat, encuesta sobre el uso de las TIC en los hogares (en España la hace el INE). Salvo los grupos de 75 a 89 años, personas de 16 a 74 años. Los grupos por renta del hogar solo se publican para España hasta 2020.</p>

### Por comunidad autónoma

```sql ccaa
SELECT u.cod AS cod_ccaa, u.nombre AS comunidad, t.ruta, CAST(u.anio AS INTEGER) AS anio,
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

En {ccaa[0]?.anio}, sin contar Ceuta y Melilla (con muestras pequeñas), el uso diario de internet iba del {formatNumber(ccaa_extremos[0]?.min_uso, 1)} % de {ccaa_extremos[0]?.menos} al {formatNumber(ccaa_extremos[0]?.max_uso, 1)} % de {ccaa_extremos[0]?.mas}.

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
        <Column id=comunidad title="Comunidad" />
        <Column id=uso_diario title="Uso diario" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
        <Column id=nunca title="Nunca" fmt='0.0"%"' />
        <Column id=compras title="Compras" fmt='0.0"%"' />
        <Column id=administracion title="Administración" fmt='0.0"%"' />
        <Column id=hogares title="Hogares con internet" fmt='0.0"%"' />
    </DataTable>
</Grid>

<p class="text-xs text-gray-500">% de las personas de 16 a 74 años (hogares con internet: % de los hogares). Compras y administración: en los últimos 12 meses. Las muestras de Ceuta y Melilla son pequeñas.</p>

## Los mayores, cada vez más conectados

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

En {mayores_ult[0]?.anio}, el {formatNumber(mayores_ult[0]?.es, 1)} % de las personas de 65 a 74 años había usado internet en el último año (UE-27: {formatNumber(mayores_ult[0]?.ue, 1)} %). Entre los de más edad, el dato pasó del {formatNumber(mayores_75_inicio[0]?.valor_pct, 1)} % en {mayores_75_inicio[0]?.anio} al {formatNumber(mayores_75[0]?.valor_pct, 1)} % en {mayores_75[0]?.anio} ({mayores_75[0]?.grupo_nombre}).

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
    title="Personas mayores que usaron internet en los últimos 12 meses, %"
/>

<p class="text-xs text-gray-500">Hasta 2024 Eurostat publica el grupo de 75 años o más; en 2025, el de 75 a 89 años. Los dos van en la misma línea.</p>

## Compras, trámites y competencias digitales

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

En {practicas_ult[0]?.anio}, el {formatNumber(practicas_ult[0]?.compras_es, 1)} % de las personas de 16 a 74 años había comprado algo por internet en el último año (UE-27: {formatNumber(practicas_ult[0]?.compras_ue, 1)} %) y el {formatNumber(practicas_ult[0]?.admin_es, 1)} % había hecho algún trámite con la administración por internet (UE-27: {formatNumber(practicas_ult[0]?.admin_ue, 1)} %). El {formatNumber(practicas_ult[0]?.comp_es, 1)} % tenía al menos competencias digitales básicas, frente al {formatNumber(practicas_ult[0]?.comp_ue, 1)} % de la UE-27; el objetivo europeo para 2030 es el 80 %.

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
        title="Compras y trámites por internet en los últimos 12 meses, % de 16 a 74 años"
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
        title="Competencias digitales básicas o superiores ({practicas_ult[0]?.anio}), % de 16 a 74 años"
    />
</Grid>

<p class="text-xs text-gray-500">Trámites con la administración: hasta 2021, cualquier relación con las administraciones por internet; desde 2022, la pregunta cambia (uso de webs o aplicaciones públicas), lo que rompe la serie. Competencias digitales: indicador europeo que combina cinco áreas (información, comunicación, creación de contenidos, seguridad y resolución de problemas); se mide cada dos años desde 2021.</p>

## Líneas, operadores y lo que ingresa el sector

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

En {susc_ult[0]?.anio} había en España {formatNumber(susc_ult[0]?.fija_es, 1)} líneas de banda ancha fija por cada 100 habitantes (media de la OCDE: {formatNumber(susc_ult[0]?.fija_ocde, 1)}) y {formatNumber(susc_ult[0]?.movil_es, 1)} de banda ancha móvil. El {formatNumber(susc_ult[0]?.fibra_es, 1)} % de las líneas fijas eran de fibra, frente al {formatNumber(susc_ult[0]?.fibra_ocde, 1)} % de media en la OCDE.

<Grid cols=2>
    <LineChart
        data={suscripciones}
        x=anio
        y=suscripciones_por_100_hab
        series=pais
        xFmt="0"
        yFmt="0.0"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Líneas de banda ancha fija por 100 habitantes"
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
        title="Fibra, % de las líneas de banda ancha fija ({susc_ult[0]?.anio})"
    />
</Grid>

```sql lineas_prov
SELECT l.cod_prov, l.provincia, t.ruta, CAST(l.anio AS INTEGER) AS anio, l.lineas, l.lineas_por_100_hab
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

Por provincias, en {lineas_prov[0]?.anio} las líneas de banda ancha fija iban de {formatNumber(lineas_prov_ext[0]?.min_l, 1)} por 100 habitantes en {lineas_prov_ext[0]?.menos} a {formatNumber(lineas_prov_ext[0]?.max_l, 1)} en {lineas_prov_ext[0]?.mas}. Las líneas se cuentan donde está la conexión, así que pesan las segundas residencias y las empresas.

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
            {id: 'lineas_por_100_hab', title: 'Líneas por 100 habitantes', fmt: '0.0'},
            {id: 'lineas', title: 'Líneas', fmt: '#,##0'}
        ]}
    />
    <DataTable data={cuotas_ult} rows=all title="Cuota de mercado por líneas ({cuotas_ult[0]?.mes})">
        <Column id=servicio title="Servicio" />
        <Column id=operador title="Operador" />
        <Column id=cuota_pct title="Cuota" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
    </DataTable>
</Grid>

<Grid cols=2>
    <LineChart
        data={cuotas.filter(d => d.servicio === 'Banda ancha fija')}
        x=fecha
        y=cuota_pct
        series=operador
        yFmt='0"%"'
        title="Cuota de mercado en banda ancha fija, % de las líneas"
    />
    <LineChart
        data={cuotas.filter(d => d.servicio === 'Telefonía móvil')}
        x=fecha
        y=cuota_pct
        series=operador
        yFmt='0"%"'
        title="Cuota de mercado en telefonía móvil, % de las líneas"
    />
</Grid>

<p class="text-xs text-gray-500">CNMC, datos mensuales. Telefonía móvil sin las líneas de máquinas (M2M). Orange y MÁSMÓVIL se fusionaron en abril de 2024 (MasOrange). «Resto» y «Operadores móviles virtuales» agrupan a los operadores pequeños.</p>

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

En {port_ult[0]?.anio} se cambiaron de compañía conservando el número {formatNumber(port_ult[0]?.portabilidades, 0)} líneas móviles: {formatNumber(port_ult[0]?.por_100_lineas, 1)} por cada 100 líneas.

<BarChart
    data={portabilidades}
    x=anio
    y=por_100_lineas
    sort=false
    yFmt="0.0"
    fillColor="#7c3aed"
    title="Portabilidades móviles al año por cada 100 líneas móviles"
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

Descontada la inflación, el sector de telecomunicaciones y audiovisual ingresó {formatNumber(ingresos_hitos[0]?.ultimo, 0)} € por habitante en {ingresos_hitos[0]?.anio} ({formatNumber(ingresos_hitos[0]?.ultimo_meur, 0)} millones de euros corrientes), frente al máximo de {formatNumber(ingresos_hitos[0]?.maximo, 0)} € de {ingresos_hitos[0]?.anio_max}.

<LineChart
    data={ingresos}
    x=anio
    y=importe_eur_hab_real
    series=concepto
    xFmt="0"
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8', '#f59e0b']}
    title="Telecomunicaciones: ingresos e inversión por habitante, en euros de {ingresos_hitos[0]?.anio_base}"
/>

<p class="text-xs text-gray-500">CNMC, datos generales anuales: ingresos de todos los servicios minoristas y mayoristas de telecomunicaciones y audiovisual, e inversión en infraestructuras de los operadores. Euros constantes con el IPC del INE; por habitante con el padrón.</p>

## Las empresas: inteligencia artificial, nube y venta en línea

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

En {empresas_ult[0]?.anio}, el {formatNumber(empresas_ult[0]?.ia_es, 1)} % de las empresas de 10 o más personas usaba alguna tecnología de inteligencia artificial (UE-27: {formatNumber(empresas_ult[0]?.ia_ue, 1)} %): el {formatNumber(empresas_ult[0]?.ia_peq, 1)} % de las pequeñas y el {formatNumber(empresas_ult[0]?.ia_gran, 1)} % de las grandes. El {formatNumber(empresas_ult[0]?.nube_es, 1)} % pagaba servicios en la nube (UE-27: {formatNumber(empresas_ult[0]?.nube_ue, 1)} %) y el {formatNumber(empresas_ult[0]?.venta_es, 1)} % vendía por comercio electrónico (UE-27: {formatNumber(empresas_ult[0]?.venta_ue, 1)} %).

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
        title="Empresas que usan inteligencia artificial, % por tamaño ({empresas_ult[0]?.anio})"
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
        title="Empresas que pagan servicios en la nube, % por tamaño ({empresas_ult[0]?.anio})"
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
    title="Empresas de 10 o más personas ocupadas, %"
/>

<p class="text-xs text-gray-500">Eurostat, encuesta sobre el uso de las TIC y del comercio electrónico en las empresas (en España la hace el INE). Empresas de 10 o más personas ocupadas, sin el sector financiero ni el primario. Tamaños por personas ocupadas: pequeñas de 10 a 49, medianas de 50 a 249, grandes de 250 o más. La definición de inteligencia artificial cambió en 2023 y 2025 (ahora incluye la IA generativa).</p>

---

## Fuentes oficiales

- **[Ministerio para la Transformación Digital y de la Función Pública – Informe de cobertura de banda ancha](https://digital.gob.es/telecomunicaciones-infraestructuras-digitales/areas-interes/banda-ancha/informacion-cobertura/informes-cobertura)**: [base de datos histórica de cobertura 2013-2024 por municipio, provincia y comunidad](https://datos.gob.es/es/catalogo/e05251701-base-de-datos-historica-desde-2013-a2020-de-cobertura-banda-ancha-fija-y-movil) (datos.gob.es). <em>Aviso: los libros ya no están enlazados en la web nueva del ministerio; se usa la copia del fichero oficial guardada en el Internet Archive.</em>
- **[Eurostat – Encuesta sobre el uso de las TIC en los hogares](https://ec.europa.eu/eurostat/web/digital-economy-and-society/database)**: [isoc_ci_ifp_iu](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_ifp_iu/default/table), [isoc_ci_ifp_fu](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_ifp_fu/default/table), [isoc_ec_ib20](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_ib20/default/table), [isoc_ec_ibuy](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_ibuy/default/table), [isoc_sk_dskl_i21](https://ec.europa.eu/eurostat/databrowser/view/isoc_sk_dskl_i21/default/table), [isoc_ciegi_ac](https://ec.europa.eu/eurostat/databrowser/view/isoc_ciegi_ac/default/table), [isoc_ci_in_h](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_in_h/default/table) y, por regiones, [isoc_r_iuse_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_iuse_i/default/table), [isoc_r_blt12_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_blt12_i/default/table), [isoc_r_gov_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_gov_i/default/table) e [isoc_r_iacc_h](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_iacc_h/default/table). En España la encuesta la hace el [INE (TIC-H)](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176741&menu=ultiDatos&idp=1254735976608).
- **Eurostat – Encuesta sobre el uso de las TIC en las empresas**: [isoc_eb_ai](https://ec.europa.eu/eurostat/databrowser/view/isoc_eb_ai/default/table), [isoc_cicce_use](https://ec.europa.eu/eurostat/databrowser/view/isoc_cicce_use/default/table) e [isoc_ec_eseln2](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_eseln2/default/table).
- **[Comisión Europea – Década Digital (DESI)](https://digital-decade-desi.digital-strategy.ec.europa.eu/datasets/desi/indicators)**: cobertura FTTP, VHCN y 5G, total y zonas rurales.
- **[OCDE – Broadband statistics](https://www.oecd.org/en/topics/sub-issues/broadband-statistics.html)**: suscripciones de banda ancha por 100 habitantes y por tecnología.
- **[CNMC – CNMCData, telecomunicaciones](https://data.cnmc.es/telecomunicaciones-y-sector-audiovisual)**: datos mensuales (líneas por operador y portabilidades), geográficos (líneas por provincia) y anuales (ingresos e inversión).
- **INE – Padrón municipal e IPC**: habitantes de cada municipio y provincia, y euros constantes.
- **Elaboración propia**: habitantes sin cobertura y cobertura por tamaño de municipio. Método en [docs/elaboracion-propia/digital.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/digital.md).

<LastRefreshed prefix="Datos actualizados" />
