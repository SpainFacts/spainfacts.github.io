---
title: Internet, banda zabala eta arrakala digitala
description: "Zuntz optikoaren, 100 Mbps-en, 1 Gbps-en eta 5Garen estaldura probintzia eta udalerri bakoitzean, estaldurarik gabeko biztanleak eta landa-arrakala, internetaren erabilera adinaren, ikasketen eta erkidegoaren arabera, lineak eta operadoreak, eta enpresetan adimen artifizialaren eta hodeiaren erabilera, EBrekin alderatuta."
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

# 🌐 Internet, banda zabala eta arrakala digitala

Zenbat etxebizitzak kontrata dezaketen zuntz optikoa edo 5G, zenbat pertsona geratzen diren konexio azkarrik gabe, nola aldatzen den hori hirien eta herrien artean, nork erabiltzen duen internet eta nork ez, eta nola dauden Espainia, haren erkidegoak eta enpresak Europar Batasuneko gainerako herrialdeekin alderatuta.

<Grid cols=4>
    <KpiCard
        title="Zuntz optikoa eskura duten etxebizitzak"
        value={hitos[0]?.ftth}
        formattedValue="{formatNumber(hitos[0]?.ftth, 1)} %"
        period="FTTH estaldura, {hitos[0]?.anio}. urteko ekaina"
        change={hitos[0]?.ftth - hitos[0]?.ftth_inicio}
        changeUnit=" pp"
        changePeriod="{hitos[0]?.anio_inicio}. urteko abenduarekiko"
        direction="positive-up"
        source="Eraldaketa Digitalerako Ministerioa"
        sparklineData={ftth_serie.map(d => ({...d, y: d.cobertura_pct}))}
    />
    <KpiCard
        title="100 Mbps gabeko biztanleak"
        value={sin[0]?.sin_100}
        formattedValue={formatCompact(sin[0]?.sin_100, 1)}
        period="biztanleriaren {formatNumber(sin[0]?.sin_100_pct, 1)} %, {sin[0]?.anio}. urteko ekaina · egileen kalkulua"
        direction="positive-down"
        source="Ministerioa / INE (errolda)"
        sparklineData={sin_serie.map(d => ({...d, y: d.poblacion_sin_cobertura}))}
    />
    <KpiCard
        title="Egunero internet erabiltzen dutenak"
        value={uso_ult[0]?.es}
        formattedValue="{formatNumber(uso_ult[0]?.es, 1)} %"
        period="16 eta 74 urte bitarteko pertsonak ({uso_ult[0]?.anio}) · EB-27: {formatNumber(uso_ult[0]?.ue, 1)} %"
        direction="positive-up"
        source="Eurostat – IKT inkesta"
        sparklineData={uso_serie.filter(d => d.es != null).map(d => ({...d, y: d.es}))}
    />
    <KpiCard
        title="Internet erabiltzen duten 65-74 urtekoak"
        value={mayores_ult[0]?.es}
        formattedValue="{formatNumber(mayores_ult[0]?.es, 1)} %"
        period="azken 12 hilabeteetan ({mayores_ult[0]?.anio}) · EB-27: {formatNumber(mayores_ult[0]?.ue, 1)} %"
        change={mayores_ult[0]?.es - mayores_ult[0]?.es_2015}
        changeUnit=" pp"
        changePeriod="vs 2015"
        direction="positive-up"
        source="Eurostat – IKT inkesta"
        sparklineData={mayores_serie.filter(d => d.es != null).map(d => ({...d, y: d.es}))}
    />
</Grid>

```sql comparativa_internacional
SELECT * FROM mother.internacional_ultimo
WHERE indicador_id IN ('internet', 'competencias_digitales')
```

<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'internet')} />
<Comparativa data={comparativa_internacional.filter(d => d.indicador_id === 'competencias_digitales')} />

## Zenbat etxebizitzak kontrata dezakete zuntz optikoa?

```sql cob_grafico
SELECT CAST(anio AS INTEGER) AS anio, tecnologia_nombre AS tecnologia, cobertura_pct
FROM ${cob_es}
WHERE tecnologia IN ('ftth', 'mbps100', 'gbps1', 'movil_4g', 'movil_5g')
ORDER BY anio, tecnologia
```

{hitos[0]?.anio}. urteko ekainean, etxebizitzen {formatNumber(hitos[0]?.ftth, 1)} %-k kontrata zezakeen zuntz optikoa etxeraino; {hitos[0]?.anio_inicio}. urteko abenduan, {formatNumber(hitos[0]?.ftth_inicio, 1)} %-k. {formatNumber(hitos[0]?.mbps100, 1)} %-k zuen 100 Mbps edo gehiagorako aukera, {formatNumber(hitos[0]?.gbps1, 1)} %-k 1 Gbps-erako, {formatNumber(hitos[0]?.movil_4g, 1)} %-k 4Gerako eta {formatNumber(hitos[0]?.movil_5g, 1)} %-k 5Gerako.

<LineChart
    data={cob_grafico}
    x=anio
    y=cobertura_pct
    series=tecnologia
    xFmt="0"
    yFmt='0.0"%"'
    yMax=100
    colorPalette={['#1d4ed8', '#0f766e', '#7c3aed', '#f59e0b', '#b91c1c']}
    title="Banda zabalaren estaldura Espainian, etxebizitzen %"
/>

<p class="text-xs text-gray-500">Estaldura: etxebizitzak zerbitzu hori kontrata dezake, ez du esan nahi kontratatuta duenik. 2015era arte datuak abendukoak dira eta 2016tik aurrera ekainekoak. 2021ean ministerioa katastroko lurzatiaren arabera kalkulatzen hasi zen (lehen, biztanle-guneka), eta 2022tik abiadurak «eskari handieneko baldintzetan» neurtzen ditu; beraz, serieak metodo-jauziak ditu urte horietan. <em>Oharra: orri honetako estaldura ministerioaren fitxategi ofizialaren Internet Archiveko kopia batetik dator; ministerioak jada ez du estekatzen.</em></p>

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

Europako Batzordearen neurketa komunaren arabera, {ue_fttp_resumen[0]?.anio}. urtean zuntz optikoa etxeraino Espainiako etxeen {formatNumber(ue_fttp_resumen[0]?.es, 1)} %-ra iristen zen, eta EB-27ko etxeen {formatNumber(ue_fttp_resumen[0]?.ue, 1)} %-ra. Espainia {ue_fttp_resumen[0]?.paises} herrialdeetatik {ue_fttp_resumen[0]?.puesto}. postuan zegoen.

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
        title="Zuntz optikoa etxeraino (FTTP) eskura duten etxeak, %"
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
        title="FTTP estaldura EBn ({ue_fttp_resumen[0]?.anio}), etxeen %"
    />
</Grid>

## Herrien eta hirien arteko arrakala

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

Zuntz optikoa lehenago iritsi zen hirietara. {brecha[0]?.anio_max}. urtean, alderik handieneko urtean, 50.000 biztanle edo gehiagoko udalerrien zuntz-estaldura {formatNumber(brecha[0]?.brecha_max, 0)} puntu handiagoa zen 1.000 biztanletik beherakoena baino. {brecha[0]?.anio}. urtean aldea {formatNumber(brecha[0]?.brecha, 1)} puntukoa zen: {formatNumber(brecha[0]?.grandes, 1)} % eta {formatNumber(brecha[0]?.pequenos, 1)} %. 1.000 biztanletik beherako {formatNumber(brecha[0]?.mun_pequenos, 0)} udalerrietan {formatNumber(brecha[0]?.pob_pequenos, 0)} pertsona bizi dira, eta horietatik {formatNumber(brecha[0]?.sin_pequenos, 0)} inguruk ez dute zuntz optikorik eskura.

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
        title="Zuntz-estaldura udalerriaren tamainaren arabera, biztanleen %"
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
        title="Estaldura udalerriaren tamainaren arabera, {brecha[0]?.anio}. urteko ekaina"
    />
</Grid>

<p class="text-xs text-gray-500">Egileen kalkulua, Eraldaketa Digitalerako Ministerioaren udalerriko estalduratik eta INEren erroldatik abiatuta: tarte bakoitzeko estaldura bere udalerrien batez bestekoa da, biztanleen arabera haztatua (estaldura × biztanleak / tarteko biztanleak). Metodoa eta mugak: <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/digital.md">docs/elaboracion-propia/digital.md</a>.</p>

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

Landa-eremuetan, Europako Batzordearen arabera, {rural_ue_ult[0]?.anio}. urtean zuntz optikoa Espainiako etxeen {formatNumber(rural_ue_ult[0]?.es_fttp, 1)} %-ra iristen zen eta EB-27koen {formatNumber(rural_ue_ult[0]?.ue_fttp, 1)} %-ra; 5Ga, {formatNumber(rural_ue_ult[0]?.es_5g, 1)} %-ra eta {formatNumber(rural_ue_ult[0]?.ue_5g, 1)} %-ra.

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
    title="Zuntz optikoa etxeraino (FTTP) duten etxeak, guztira eta landa-eremuak, %"
/>

## Probintziaka

```sql prov
SELECT c.cod AS cod_prov, c.nombre AS provincia, '/eu' || t.ruta AS ruta, CAST(c.anio AS INTEGER) AS anio,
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

{prov[0]?.anio}. urteko ekainean, zuntz-estaldura {prov_extremos[0]?.menos} probintziako etxebizitzen {formatNumber(prov_extremos[0]?.min_ftth, 1)} %-tik {prov_extremos[0]?.mas} probintziako {formatNumber(prov_extremos[0]?.max_ftth, 1)} %-ra bitartekoa zen. Zuntz optikorik gabeko biztanle-zati handiena zuen probintzia {prov_extremos[0]?.mas_sin} zen: biztanleen {formatNumber(prov_extremos[0]?.max_sin_pct, 1)} %.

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
        attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Eraldaketa Digitalerako Ministerioa"
        tooltip={[
            {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'ftth_pct', title: 'Zuntz optikoa (FTTH)', fmt: '0.0"%"'},
            {id: 'mbps100_pct', title: '100 Mbps', fmt: '0.0"%"'},
            {id: 'movil_5g_pct', title: '5G', fmt: '0.0"%"'},
            {id: 'sin_ftth', title: 'Zuntzik gabeko biztanleak', fmt: '#,##0'}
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
        title="Zuntz optikorik eskura ez duten biztanleak, % ({prov[0]?.anio}, egileen kalkulua)"
    />
</Grid>

<DataTable data={prov} link=ruta rows=all showLinkCol=false>
    <Column id=provincia title="Probintzia" />
    <Column id=ftth_pct title="Zuntz optikoa (FTTH)" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=gbps1_pct title="1 Gbps" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=sin_ftth title="Zuntzik gabeko biztanleak" fmt=num0 />
    <Column id=sin_100 title="100 Mbps gabeko biztanleak" fmt=num0 />
    <Column id=mun_sin_ftth title="Zuntzik gabeko udalerriak" fmt=num0 />
</DataTable>

<p class="text-xs text-gray-500">Mapa eta estaldura-ehunekoak: etxebizitzen %, ministerioaren datu ofiziala. Estaldurarik gabeko biztanleak eta udalerriak: egileen kalkulua (erroldako biztanleak × udalerri bakoitzean estaldurarik gabeko etxebizitzen zatia).</p>

## Zure udalerria

```sql mun
SELECT municipio, provincia, poblacion, tramo, ftth_pct, mbps100_pct, gbps1_pct, movil_4g_pct, movil_5g_pct,
    ftth_inicio_pct, poblacion_sin_ftth, '/eu' || ruta AS ruta, CAST(anio AS INTEGER) AS anio, CAST(anio_inicio AS INTEGER) AS anio_inicio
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
SELECT municipio, provincia, poblacion, ftth_pct, mbps100_pct, movil_5g_pct, poblacion_sin_ftth, '/eu' || ruta AS ruta
FROM mother.digital_cobertura_municipios
WHERE poblacion >= 5000
ORDER BY ftth_pct, poblacion DESC
LIMIT 15
```

{mun[0]?.anio}. urteko ekainean, {formatNumber(mun_resumen[0]?.total, 0)} udalerrietatik {formatNumber(mun_resumen[0]?.sin_fibra, 0)} udalerritan ez zegoen zuntz optikoa eskura zuen etxebizitza bakar bat ere; horietan {formatNumber(mun_resumen[0]?.pob_sin_fibra, 0)} pertsona bizi dira. Udalerri horietatik {formatNumber(mun_resumen[0]?.sin_fibra_1000, 0)}k 1.000 biztanle edo gehiago dituzte. {formatNumber(mun_resumen[0]?.sin_5g, 0)} udalerrik ez zuten 5Grik.

<DataTable data={mun_peores} link=ruta rows=15 showLinkCol=false title="Zuntz gutxien duten 5.000 biztanle edo gehiagoko udalerriak">
    <Column id=municipio title="Udalerria" />
    <Column id=provincia title="Probintzia" />
    <Column id=poblacion title="Biztanleak" fmt=num0 />
    <Column id=ftth_pct title="Zuntz optikoa (FTTH)" fmt='0.0"%"' contentType=bar barColor="#fecaca" />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=poblacion_sin_ftth title="Zuntzik gabeko biztanleak" fmt=num0 />
</DataTable>

<DataTable data={mun} link=ruta rows=10 search=true showLinkCol=false title="Bilatu zure udalerria">
    <Column id=municipio title="Udalerria" />
    <Column id=provincia title="Probintzia" />
    <Column id=poblacion title="Biztanleak" fmt=num0 />
    <Column id=ftth_pct title="Zuntz optikoa (FTTH)" fmt='0.0"%"' />
    <Column id=mbps100_pct title="100 Mbps" fmt='0.0"%"' />
    <Column id=gbps1_pct title="1 Gbps" fmt='0.0"%"' />
    <Column id=movil_4g_pct title="4G" fmt='0.0"%"' />
    <Column id=movil_5g_pct title="5G" fmt='0.0"%"' />
    <Column id=ftth_inicio_pct title="Zuntza 2013an" fmt='0.0"%"' />
</DataTable>

<p class="text-xs text-gray-500">Udalerriko zerbitzu bakoitza kontrata dezaketen etxebizitzen %, {mun[0]?.anio}. urteko ekainean. «Zuntza 2013an»: {mun[0]?.anio_inicio}. urteko abendua, orduan biztanle-guneka kalkulatua. Bilatu edozein udalerri hemen: <a href="/eu/territorios/municipios">Zure udalerria datuetan</a>.</p>

## Nork erabiltzen du internet?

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

{uso_ult[0]?.anio}. urtean, 16 eta 74 urte bitarteko pertsonen {formatNumber(uso_ult[0]?.es, 1)} %-k egunero erabiltzen zuen internet (EB-27: {formatNumber(uso_ult[0]?.ue, 1)} %). {formatNumber(uso_nunca[0]?.es, 1)} %-k ez zuen inoiz erabili; 2006an, {formatNumber(uso_nunca[0]?.es_2006, 1)} %-k (EB-27: {formatNumber(uso_nunca[0]?.ue, 1)} %).

<LineChart
    data={uso_largo}
    x=anio
    y=valor_pct
    series=serie
    xFmt="0"
    yFmt='0"%"'
    colorPalette={['#b91c1c', '#1d4ed8', '#fca5a5', '#93c5fd']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Egunero internet erabiltzen duten eta inoiz erabili ez duten 16-74 urtekoak, %"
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

Arrakalarik handiena adinarena da: {grupos_es[0]?.anio}. urtean, 16 eta 24 urte bitarteko gazteen {formatNumber(grupos_es[0]?.jovenes, 1)} %-k erabiltzen zuen internet egunero, eta 75 eta 89 urte bitartekoen {formatNumber(grupos_es[0]?.mayores, 1)} %-k. Ikasketen arabera, ikasketa baxuak dituztenen {formatNumber(grupos_es[0]?.bajos, 1)} %-k eta goi-mailako ikasketak dituztenen {formatNumber(grupos_es[0]?.superiores, 1)} %-k; landa-eremuetan, {formatNumber(grupos_es[0]?.rural, 1)} %-k, eta hirietan, {formatNumber(grupos_es[0]?.ciudades, 1)} %-k.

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
    title="Egunero internet erabiltzen dutenak, talde bakoitzaren % ({grupos_es[0]?.anio})"
/>

<p class="text-xs text-gray-500">Eurostat, etxeetako IKTen erabilerari buruzko inkesta (Espainian INEk egiten du). 75 eta 89 urte bitarteko taldea izan ezik, 16 eta 74 urte bitarteko pertsonak. Etxeko errentaren araberako taldeak 2020ra arte baino ez dira argitaratzen Espainiarako. Taldeen izenak gaztelaniaz ageri dira.</p>

### Autonomia-erkidegoka

```sql ccaa
SELECT u.cod AS cod_ccaa, u.nombre AS comunidad, '/eu' || t.ruta AS ruta, CAST(u.anio AS INTEGER) AS anio,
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

{ccaa[0]?.anio}. urtean, Ceuta eta Melilla kontuan hartu gabe (lagin txikiak), internetaren eguneroko erabilera {ccaa_extremos[0]?.menos} erkidegoko {formatNumber(ccaa_extremos[0]?.min_uso, 1)} %-tik {ccaa_extremos[0]?.mas} erkidegoko {formatNumber(ccaa_extremos[0]?.max_uso, 1)} %-ra bitartekoa zen.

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
        attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Eurostat"
        tooltip={[
            {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'uso_diario', title: 'Eguneroko erabilera', fmt: '0.0"%"'},
            {id: 'compras', title: 'Erosketak 12 hilabetean', fmt: '0.0"%"'},
            {id: 'administracion', title: 'Administrazioa internet bidez', fmt: '0.0"%"'}
        ]}
    />
    <DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
        <Column id=comunidad title="Erkidegoa" />
        <Column id=uso_diario title="Eguneroko erabilera" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
        <Column id=nunca title="Inoiz ez" fmt='0.0"%"' />
        <Column id=compras title="Erosketak" fmt='0.0"%"' />
        <Column id=administracion title="Administrazioa" fmt='0.0"%"' />
        <Column id=hogares title="Internet duten etxeak" fmt='0.0"%"' />
    </DataTable>
</Grid>

<p class="text-xs text-gray-500">16 eta 74 urte bitarteko pertsonen % (internet duten etxeak: etxeen %). Erosketak eta administrazioa: azken 12 hilabeteetan. Ceutako eta Melillako laginak txikiak dira.</p>

## Adinekoak, gero eta konektatuago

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

{mayores_ult[0]?.anio}. urtean, 65 eta 74 urte bitarteko pertsonen {formatNumber(mayores_ult[0]?.es, 1)} %-k erabili zuen internet azken urtean (EB-27: {formatNumber(mayores_ult[0]?.ue, 1)} %). Adin handiagokoen artean, datua {mayores_75_inicio[0]?.anio}. urteko {formatNumber(mayores_75_inicio[0]?.valor_pct, 1)} %-tik {mayores_75[0]?.anio}. urteko {formatNumber(mayores_75[0]?.valor_pct, 1)} %-ra igo zen ({mayores_75[0]?.grupo_nombre}).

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
    title="Azken 12 hilabeteetan internet erabili zuten adinekoak, %"
/>

<p class="text-xs text-gray-500">2024ra arte Eurostatek 75 urte edo gehiagoko taldea argitaratzen du; 2025ean, 75 eta 89 urte bitartekoa. Biak lerro berean doaz.</p>

## Erosketak, izapideak eta gaitasun digitalak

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

{practicas_ult[0]?.anio}. urtean, 16 eta 74 urte bitarteko pertsonen {formatNumber(practicas_ult[0]?.compras_es, 1)} %-k zerbait erosi zuen internet bidez azken urtean (EB-27: {formatNumber(practicas_ult[0]?.compras_ue, 1)} %), eta {formatNumber(practicas_ult[0]?.admin_es, 1)} %-k izapideren bat egin zuen administrazioarekin internet bidez (EB-27: {formatNumber(practicas_ult[0]?.admin_ue, 1)} %). {formatNumber(practicas_ult[0]?.comp_es, 1)} %-k oinarrizko gaitasun digitalak behintzat zituen; EB-27n, {formatNumber(practicas_ult[0]?.comp_ue, 1)} %-k. 2030erako Europako helburua % 80 da.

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
        title="Erosketak eta izapideak internet bidez azken 12 hilabeteetan, 16-74 urtekoen %"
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
        title="Oinarrizko edo goragoko gaitasun digitalak ({practicas_ult[0]?.anio}), 16-74 urtekoen %"
    />
</Grid>

<p class="text-xs text-gray-500">Administrazioarekiko izapideak: 2021era arte, administrazioekin internet bidez izandako edozein harreman; 2022tik aurrera galdera aldatu egiten da (web edo aplikazio publikoen erabilera), eta horrek seriea hausten du. Gaitasun digitalak: bost arlo konbinatzen dituen Europako adierazlea (informazioa, komunikazioa, edukiak sortzea, segurtasuna eta arazoak ebaztea); 2021etik bi urtean behin neurtzen da.</p>

## Lineak, operadoreak eta sektorearen diru-sarrerak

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

{susc_ult[0]?.anio}. urtean, Espainian {formatNumber(susc_ult[0]?.fija_es, 1)} banda zabal finkoko linea zeuden 100 biztanleko (ELGAko batez bestekoa: {formatNumber(susc_ult[0]?.fija_ocde, 1)}) eta {formatNumber(susc_ult[0]?.movil_es, 1)} banda zabal mugikorrekoak. Linea finkoen {formatNumber(susc_ult[0]?.fibra_es, 1)} % zuntz optikokoak ziren; ELGAn, batez beste, {formatNumber(susc_ult[0]?.fibra_ocde, 1)} %.

<Grid cols=2>
    <LineChart
        data={suscripciones}
        x=anio
        y=suscripciones_por_100_hab
        series=pais
        xFmt="0"
        yFmt="0.0"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Banda zabal finkoko lineak 100 biztanleko"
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
        title="Zuntz optikoa, banda zabal finkoko lineen % ({susc_ult[0]?.anio})"
    />
</Grid>

```sql lineas_prov
SELECT l.cod_prov, l.provincia, '/eu' || t.ruta AS ruta, CAST(l.anio AS INTEGER) AS anio, l.lineas, l.lineas_por_100_hab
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

Probintziaka, {lineas_prov[0]?.anio}. urtean banda zabal finkoko lineak 100 biztanleko {formatNumber(lineas_prov_ext[0]?.min_l, 1)} ziren {lineas_prov_ext[0]?.menos} probintzian eta {formatNumber(lineas_prov_ext[0]?.max_l, 1)} {lineas_prov_ext[0]?.mas} probintzian. Lineak konexioa dagoen tokian zenbatzen dira; beraz, bigarren etxebizitzek eta enpresek eragina dute.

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
        attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: CNMC, INE"
        tooltip={[
            {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
            {id: 'lineas_por_100_hab', title: 'Lineak 100 biztanleko', fmt: '0.0'},
            {id: 'lineas', title: 'Lineak', fmt: '#,##0'}
        ]}
    />
    <DataTable data={cuotas_ult} rows=all title="Merkatu-kuota, lineen arabera ({cuotas_ult[0]?.mes})">
        <Column id=servicio title="Zerbitzua" />
        <Column id=operador title="Operadorea" />
        <Column id=cuota_pct title="Kuota" fmt='0.0"%"' contentType=bar barColor="#bfdbfe" />
    </DataTable>
</Grid>

<Grid cols=2>
    <LineChart
        data={cuotas.filter(d => d.servicio === 'Banda ancha fija')}
        x=fecha
        y=cuota_pct
        series=operador
        yFmt='0"%"'
        title="Banda zabal finkoko merkatu-kuota, lineen %"
    />
    <LineChart
        data={cuotas.filter(d => d.servicio === 'Telefonía móvil')}
        x=fecha
        y=cuota_pct
        series=operador
        yFmt='0"%"'
        title="Telefonia mugikorreko merkatu-kuota, lineen %"
    />
</Grid>

<p class="text-xs text-gray-500">CNMC, hileko datuak. Telefonia mugikorra, makinen lineak (M2M) kenduta. Orange eta MÁSMÓVIL 2024ko apirilean batu ziren (MasOrange). «Resto» eta «Operadores móviles virtuales» operadore txikiak biltzen dituzte. Zerbitzuen eta operadoreen izenak gaztelaniaz ageri dira.</p>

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

{port_ult[0]?.anio}. urtean, {formatNumber(port_ult[0]?.portabilidades, 0)} linea mugikorrek aldatu zuten konpainiaz zenbakia mantenduta: {formatNumber(port_ult[0]?.por_100_lineas, 1)} 100 lineako.

<BarChart
    data={portabilidades}
    x=anio
    y=por_100_lineas
    sort=false
    yFmt="0.0"
    fillColor="#7c3aed"
    title="Urteko eramangarritasun mugikorrak 100 linea mugikorreko"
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

Inflazioa kenduta, telekomunikazioen eta ikus-entzunezkoen sektoreak {formatNumber(ingresos_hitos[0]?.ultimo, 0)} € jaso zituen biztanleko {ingresos_hitos[0]?.anio}. urtean ({formatNumber(ingresos_hitos[0]?.ultimo_meur, 0)} milioi euro korronte); gehienezkoa {formatNumber(ingresos_hitos[0]?.maximo, 0)} € izan zen, {ingresos_hitos[0]?.anio_max}. urtean.

<LineChart
    data={ingresos}
    x=anio
    y=importe_eur_hab_real
    series=concepto
    xFmt="0"
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8', '#f59e0b']}
    title="Telekomunikazioak: diru-sarrerak eta inbertsioa biztanleko, {ingresos_hitos[0]?.anio_base}. urteko eurotan"
/>

<p class="text-xs text-gray-500">CNMC, urteko datu orokorrak: telekomunikazioen eta ikus-entzunezkoen txikizkako eta handizkako zerbitzu guztien diru-sarrerak, eta operadoreen azpiegitura-inbertsioa. Euro konstanteak INEren KPIarekin; biztanleko, erroldarekin.</p>

## Enpresak: adimen artifiziala, hodeia eta lineako salmenta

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

{empresas_ult[0]?.anio}. urtean, 10 pertsona edo gehiagoko enpresen {formatNumber(empresas_ult[0]?.ia_es, 1)} %-k adimen artifizialeko teknologiaren bat erabiltzen zuen (EB-27: {formatNumber(empresas_ult[0]?.ia_ue, 1)} %): enpresa txikien {formatNumber(empresas_ult[0]?.ia_peq, 1)} %-k eta handien {formatNumber(empresas_ult[0]?.ia_gran, 1)} %-k. {formatNumber(empresas_ult[0]?.nube_es, 1)} %-k hodeiko zerbitzuak ordaintzen zituen (EB-27: {formatNumber(empresas_ult[0]?.nube_ue, 1)} %), eta {formatNumber(empresas_ult[0]?.venta_es, 1)} %-k merkataritza elektronikoaren bidez saltzen zuen (EB-27: {formatNumber(empresas_ult[0]?.venta_ue, 1)} %).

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
        title="Adimen artifiziala erabiltzen duten enpresak, % tamainaren arabera ({empresas_ult[0]?.anio})"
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
        title="Hodeiko zerbitzuak ordaintzen dituzten enpresak, % tamainaren arabera ({empresas_ult[0]?.anio})"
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
    title="10 langile edo gehiagoko enpresak, %"
/>

<p class="text-xs text-gray-500">Eurostat, enpresetako IKTen eta merkataritza elektronikoaren erabilerari buruzko inkesta (Espainian INEk egiten du). 10 langile edo gehiagoko enpresak, finantza-sektorea eta lehen sektorea kanpoan utzita. Tamainak langileen arabera: txikiak 10etik 49ra, ertainak 50etik 249ra, handiak 250 edo gehiago. Adimen artifizialaren definizioa 2023an eta 2025ean aldatu zen (orain AA sortzailea barne hartzen du). Tamainen eta adierazleen izenak gaztelaniaz ageri dira.</p>

---

## Iturri ofizialak

- **[Eraldaketa Digitalerako eta Funtzio Publikoko Ministerioa – Banda zabalaren estaldura-txostena](https://digital.gob.es/telecomunicaciones-infraestructuras-digitales/areas-interes/banda-ancha/informacion-cobertura/informes-cobertura)**: [estalduraren datu-base historikoa, 2013-2024, udalerri, probintzia eta erkidegoka](https://datos.gob.es/es/catalogo/e05251701-base-de-datos-historica-desde-2013-a2020-de-cobertura-banda-ancha-fija-y-movil) (datos.gob.es). <em>Oharra: liburuak jada ez daude estekatuta ministerioaren web berrian; Internet Archive-n gordetako fitxategi ofizialaren kopia erabiltzen da.</em>
- **[Eurostat – Etxeetako IKTen erabilerari buruzko inkesta](https://ec.europa.eu/eurostat/web/digital-economy-and-society/database)**: [isoc_ci_ifp_iu](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_ifp_iu/default/table), [isoc_ci_ifp_fu](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_ifp_fu/default/table), [isoc_ec_ib20](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_ib20/default/table), [isoc_ec_ibuy](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_ibuy/default/table), [isoc_sk_dskl_i21](https://ec.europa.eu/eurostat/databrowser/view/isoc_sk_dskl_i21/default/table), [isoc_ciegi_ac](https://ec.europa.eu/eurostat/databrowser/view/isoc_ciegi_ac/default/table), [isoc_ci_in_h](https://ec.europa.eu/eurostat/databrowser/view/isoc_ci_in_h/default/table) eta, eskualdeka, [isoc_r_iuse_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_iuse_i/default/table), [isoc_r_blt12_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_blt12_i/default/table), [isoc_r_gov_i](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_gov_i/default/table) eta [isoc_r_iacc_h](https://ec.europa.eu/eurostat/databrowser/view/isoc_r_iacc_h/default/table). Espainian inkesta [INEk (TIC-H)](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176741&menu=ultiDatos&idp=1254735976608).
- **Eurostat – Enpresetako IKTen erabilerari buruzko inkesta**: [isoc_eb_ai](https://ec.europa.eu/eurostat/databrowser/view/isoc_eb_ai/default/table), [isoc_cicce_use](https://ec.europa.eu/eurostat/databrowser/view/isoc_cicce_use/default/table) eta [isoc_ec_eseln2](https://ec.europa.eu/eurostat/databrowser/view/isoc_ec_eseln2/default/table).
- **[Europako Batzordea – Hamarkada Digitala (DESI)](https://digital-decade-desi.digital-strategy.ec.europa.eu/datasets/desi/indicators)**: FTTP, VHCN eta 5G estaldura, guztira eta landa-eremuetan.
- **[ELGA – Broadband statistics](https://www.oecd.org/en/topics/sub-issues/broadband-statistics.html)**: banda zabaleko harpidetzak 100 biztanleko eta teknologiaren arabera.
- **[CNMC – CNMCData, telekomunikazioak](https://data.cnmc.es/telecomunicaciones-y-sector-audiovisual)**: hileko datuak (lineak operadoreka eta eramangarritasunak), geografikoak (lineak probintziaka) eta urtekoak (diru-sarrerak eta inbertsioa).
- **INE – Udal errolda eta KPI**: udalerri eta probintzia bakoitzeko biztanleak, eta euro konstanteak.
- **Egileen kalkulua**: estaldurarik gabeko biztanleak eta estaldura udalerriaren tamainaren arabera. Metodoa: [docs/elaboracion-propia/digital.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/digital.md).

<LastRefreshed prefix="Datuak eguneratuta" />
