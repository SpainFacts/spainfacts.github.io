---
title: Inundacións, temporais e outras catástrofes naturais
description: "Catástrofes naturais en España: danos que paga o Consorcio de Compensación de Seguros por habitante e descontada a inflación, perdas por fenómenos meteorolóxicos fronte a Europa desde 1980, mortes por inundacións, temporais, calor ou aludes, e terremotos do catálogo do IGN."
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

# 🌊 Inundacións, temporais e outras catástrofes naturais

En **{danos_kpi[0]?.anio}** o Consorcio de Compensación de Seguros tivo que cubrir **{formatNumber(danos_kpi[0]?.danos_meur, 0)} millóns de euros** en danos por riscos extraordinarios (inundacións, ventos furacanados, terremotos, embates de mar...): **{formatNumber(danos_kpi[0]?.danos_eur_hab_real, 0)} euros por habitante**, {formatNumber(danos_kpi[0]?.veces_media, 0)} veces a media dos anos anteriores desde {danos_kpi[0]?.anio_ini}. Ese mesmo ano morreron **{formatNumber(fall_kpi[0]?.defunciones, 0)} persoas** por forzas da natureza, {formatNumber(fall_kpi[0]?.inundacion, 0)} delas en inundacións. Esta páxina reúne o custo e as vítimas das catástrofes naturais e o rexistro de terremotos. Os incendios forestais e a calor teñen as súas propias páxinas: [incendios](/gl/energia-clima/incendios) e [calor](/gl/energia-clima/calor).

<Grid cols=4>
    <KpiCard
        title="Danos pagados polo Consorcio en {danos_kpi[0]?.anio}"
        value={danos_kpi[0]?.danos_eur_hab_real}
        formattedValue={formatNumber(danos_kpi[0]?.danos_eur_hab_real, 0)}
        unit=" €/hab."
        period="{formatNumber(danos_kpi[0]?.danos_meur, 0)} M€ · media {danos_kpi[0]?.anio_ini}-{danos_kpi[0]?.anio - 1}: {formatNumber(danos_kpi[0]?.media_previa_hab, 1)} €/hab. (euros de {danos_kpi[0]?.anio_base})"
        direction="positive-down"
        source="INE (ODS) / Consorcio"
        sparklineData={danos.map(d => ({...d, y: d.danos_eur_hab_real}))}
    />
    <KpiCard
        title="Mortes por forzas da natureza en {fall_kpi[0]?.anio}"
        value={fall_kpi[0]?.defunciones}
        formattedValue={formatNumber(fall_kpi[0]?.defunciones, 0)}
        period="{formatNumber(fall_kpi[0]?.por_millon, 1)} por millón de hab. · media {fall_kpi[0]?.anio_ini}-{fall_kpi[0]?.anio - 1}: {formatNumber(fall_kpi[0]?.media_previa, 0)} ao ano"
        direction="positive-down"
        source="INE vía OMS"
        sparklineData={fall_es.map(d => ({...d, y: d.defunciones}))}
    />
    <KpiCard
        title="Perdas por fenómenos meteorolóxicos, media anual"
        value={conc_es[0]?.perdidas_eur_hab_real_media_10a}
        formattedValue={formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_10a, 0)}
        unit=" €/hab."
        period="últimos 10 anos · {conc_es[0]?.ini}-{conc_es[0]?.fin - 10}: {formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_antes, 0)} €/hab. (euros de {conc_es[0]?.base})"
        direction="positive-down"
        source="Eurostat / AEMA"
        sparklineData={perd_es.map(d => ({...d, y: d.perdidas_eur_hab_real}))}
    />
    <KpiCard
        title="Terremotos de magnitude 4 ou máis en {sismos_kpi[0]?.anio}"
        value={sismos_kpi[0]?.m4_ultimo}
        formattedValue={formatNumber(sismos_kpi[0]?.m4_ultimo, 0)}
        period="en España e o seu mar próximo · media desde 2000: {formatNumber(sismos_kpi[0]?.m4_media, 0)} ao ano"
        direction="neutral"
        source="IGN"
        sparklineData={sismos_serie.map(d => ({...d, y: d.terremotos_m4}))}
    />
</Grid>

---

## Canto pagan os seguros polas catástrofes?

En España os danos por inundación, vento extraordinario, terremoto, maremoto, volcán ou terrorismo non os paga a aseguradora de cada póliza senón o **Consorcio de Compensación de Seguros**, unha entidade pública que se financia cun recargo nos seguros de casas, comercios, coches e fábricas. As súas indemnizacións son a mellor medida do custo asegurado das catástrofes. En {danos_kpi[0]?.anio}, o ano da DANA de Valencia, o Consorcio pagou {formatNumber(danos_kpi[0]?.veces_media, 0)} veces a media dos anos anteriores, descontada a inflación.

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
    title="Danos por riscos extraordinarios pagados polo Consorcio, euros por habitante (euros de {danos_kpi[0]?.anio_base}, descontada a inflación)"
    colorPalette={['#1d4ed8']}
/>

<p class="text-xs text-gray-500">Danos asegurados en bens e nas persoas causados por riscos extraordinarios (inundación, tempestade ciclónica atípica, terremoto, embate de mar, erupción volcánica, terrorismo, motín...), por ano en que se producen. Euros constantes co IPC do INE; por habitante co padrón a 1 de xaneiro. O INE só difunde o total anual: o reparto por causa e provincia está na estatística do propio Consorcio.</p>

## Canto custan os fenómenos meteorolóxicos, asegurados ou non?

Os seguros cobren só unha parte do dano. A Axencia Europea de Medio Ambiente reúne, para cada país desde 1980, as **perdas económicas totais** (aseguradas ou non) por tormentas, inundacións, ondas de calor e de frío, secas e incendios. En España, o ano con máis perdas da serie é **{conc_es[0]?.peor}**, que suma por si só o **{formatNumber(conc_es[0]?.pct_peor_anio, 0)} %** de todas as perdas de {conc_es[0]?.ini} a {conc_es[0]?.fin}.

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
    title="Perdas económicas por fenómenos meteorolóxicos e climáticos en España, euros por habitante (euros de {conc_es[0]?.base})"
    colorPalette={['#0e7490']}
/>

<p class="text-xs text-gray-500">Non inclúe terremotos nin volcáns. Eurostat publica as cifras a prezos constantes de 2022; aquí pásanse a euros de {conc_es[0]?.base} co IPCH de cada país.</p>

### Uns poucos anos concentran o dano

Elaboración propia a partir de Eurostat. Os **dez peores anos** suman o **{formatNumber(conc_es[0]?.pct_10_peores_anios, 0)} %** de todas as perdas de España desde {conc_es[0]?.ini} (no conxunto da UE, o {formatNumber(conc_es[0]?.pct_10_ue, 0)} %). A media dos últimos dez anos, **{formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_10a, 0)} euros por habitante e ano**, é {formatNumber(conc_es[0]?.veces_10a, 1)} veces a dos anos anteriores, aínda que unha serie tan dependente duns poucos episodios cambia moito cun só ano.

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
    title="Perdas medias por ano e habitante en España, por década (euros constantes)"
    colorPalette={['#0e7490']}
/>

<p class="text-xs text-gray-500">A década de 2020 só ten os anos con datos ({conc_es[0]?.fin - 2019} de 10). Método en <code>docs/elaboracion-propia/catastrofes.md</code>.</p>

## España fronte a Europa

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
    title="Perdas por fenómenos meteorolóxicos e climáticos, euros por habitante e ano (euros constantes)"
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
    title="Perdas por habitante cada ano: España e países de referencia (euros constantes)"
/>

<p class="text-xs text-gray-500">As perdas de cada país dependen duns poucos episodios: as inundacións de 2021 en Alemaña e Bélxica, as de 2023 en Eslovenia e Italia ou a DANA de 2024 en España.</p>

---

## Cantas persoas morren por fenómenos naturais?

Mortes que o certificado de defunción atribúe directamente a unha forza da natureza: un golpe de calor, a hipotermia, un raio, un alude, unha enchente ou un temporal. Non inclúe o **exceso de mortalidade** que causan as ondas de calor (miles de mortes ao ano, a maioría por enfermidades que a calor agrava, que se miden na páxina de [calor](/gl/energia-clima/calor)) nin os accidentes de tráfico durante un temporal. Ata {fall_kpi[0]?.anio - 1}, as inundacións causaran {formatNumber(fall_kpi[0]?.inundacion_previa, 0)} mortes desde {fall_kpi[0]?.anio_ini}; en {fall_kpi[0]?.anio}, {formatNumber(fall_kpi[0]?.inundacion, 0)}.

<em>Aviso: datos da base de mortalidade da OMS, con licenza non comercial (CC BY-NC-SA 3.0 IGO); os de España proceden do INE.</em>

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
    title="Mortes por forzas da natureza en España, por fenómeno"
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
    title="Mortes por forzas da natureza por millón de habitantes, España"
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
    <Column id=defunciones title="Mortes en todo o período" fmt=num0 contentType=bar barColor="#93c5fd" />
    <Column id=ultimos_10 title="Últimos 10 anos" fmt=num0 />
    <Column id=periodo title="Período" />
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
    title="Mortes por forzas da natureza por millón de habitantes e ano, media 2013-2022"
    colorPalette={['#1d4ed8', '#fca5a5']}
/>

<p class="text-xs text-gray-500">Elaboración propia coa base de datos de mortalidade da OMS e a poboación de Eurostat: mortes de 2013 a 2022 entre a suma da poboación deses anos. Alemaña só ten datos ata 2020 e algúns países non teñen todos os anos. A forma de codificar estas mortes (sobre todo as da calor e o frío) varía entre países, así que a comparación é orientativa.</p>

---

## Terremotos

España ten unha sismicidade moderada, concentrada no sueste (Granada, Almería, Murcia, Alacant, Málaga), os Pireneos, Galicia e Canarias. O catálogo do Instituto Xeográfico Nacional rexistra desde 1900 **os terremotos de magnitude 4 ou máis**, que a poboación sente con claridade e que poden causar danos leves; os de máis de 5 poden causar danos graves se son pouco profundos, como o de Lorca do {lorca[0]?.fecha_txt} (magnitude {formatNumber(lorca[0]?.magnitud, 1)}, a {formatNumber(lorca[0]?.profundidad_km, 0)} km de profundidade): ese ano a estatística de causas de morte rexistrou {formatNumber(lorca[0]?.muertos, 0)} mortes por terremoto en España.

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
    title="Terremotos de magnitude 4 ou máis en España e o seu mar próximo, por ano"
    colorPalette={['#fcd34d', '#f97316', '#991b1b']}
/>

<p class="text-xs text-gray-500">O catálogo é máis completo canto máis recente: a rede sísmica densificouse desde os anos oitenta, así que a serie non serve para medir se hai máis ou menos terremotos que hai décadas. O pico de 2021 é a erupción do volcán da Palma, e o de 2013, a crise sismovolcánica do Hierro.</p>

### Onde están os epicentros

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
        {id: 'fecha_txt', title: 'Data'},
        {id: 'magnitud', title: 'Magnitude', fmt: 'num1'},
        {id: 'profundidad_km', title: 'Profundidade (km)', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Terremotos de magnitude 4 ou máis desde 1900 con epicentro en España ou no mar próximo (golfo de Cádiz, Alborán, Baleares, Canarias, Cantábrico...). Omítense os do norte de África, Portugal, Francia e o Atlántico aberto.</p>

### As provincias máis sísmicas

Elaboración propia: terremotos do catálogo do IGN cuxo epicentro o IGN refire a un municipio ou unha illa de cada provincia.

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
        {id: 'terremotos_m4_desde_1900', title: 'Magnitude 4 ou máis desde 1900', fmt: 'num0'},
        {id: 'terremotos_i6_desde_1000', title: 'Intensidade VI ou máis desde o ano 1000', fmt: 'num0'},
        {id: 'magnitud_max', title: 'Maior magnitude', fmt: 'num1'},
        {id: 'intensidad_max', title: 'Maior intensidade'}
    ]}
/>

<DataTable data={sismos_prov} search=true rows=10>
    <Column id=provincia title="Provincia" />
    <Column id=terremotos_m4_desde_1900 title="Magnitude ≥ 4 desde 1900" fmt=num0 contentType=bar barColor="#fdba74" />
    <Column id=terremotos_m4_desde_1975 title="Desde 1975" fmt=num0 />
    <Column id=terremotos_i6_desde_1000 title="Intensidade ≥ VI desde o ano 1000" fmt=num0 />
    <Column id=magnitud_max title="Maior magnitude" fmt=num1 />
    <Column id=fecha_mag title="Data" />
    <Column id=intensidad_max title="Maior intensidade" />
    <Column id=localizacion_intensidad_max title="Onde" />
    <Column id=fecha_int title="Data" />
</DataTable>

<p class="text-xs text-gray-500">A intensidade mide os efectos nun lugar (de I, non sentido, a XII, destrución total): VI supón danos leves en edificios; VIII, danos graves; IX-X, destrución de moitas casas. A magnitude mide a enerxía do terremoto. O de maior magnitude de Granada ({formatNumber(profundo[0]?.magnitud, 1)}, en {profundo[0]?.anio}) produciuse a {formatNumber(profundo[0]?.profundidad_km, 0)} km de profundidade e apenas se sentiu en superficie.</p>

### Os terremotos máis destrutivos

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
    <Column id=anio title="Ano" />
    <Column id=fecha title="Data" fmt="dd/mm/yyyy" />
    <Column id=localizacion title="Localización (IGN)" />
    <Column id=zona title="Provincia ou zona" />
    <Column id=intensidad title="Intensidade máxima" />
    <Column id=magnitud title="Magnitude" fmt=num1 />
</DataTable>

<p class="text-xs text-gray-500">Terremotos con intensidade VIII ou máis en España ou o seu mar próximo. As datas dos terremotos medievais son aproximadas (o IGN pon o 1 de xaneiro cando só se coñece o ano).</p>

---

## Fontes e notas

- **[Indicadores da Axenda 2030 do INE, subindicador 1.5.2.1 / 11.5.2.1](https://www.ine.es/dyngs/ODS/es/indicador.htm?id=5094)** (serie ODS225, dato do Ministerio de Economía): danos asegurados en bens e persoas causados por riscos extraordinarios que indemniza o [Consorcio de Compensación de Seguros](https://www.consorseguros.es/), en millóns de euros, desde 2008. O Consorcio publica ademais unha estatística por causa e provincia desde 1971 que esta web non descarga de forma automática porque o seu servidor non o permite aos programas de descarga.
- **[Eurostat, «Climate related economic losses by type of event» (cli_iad_loss)](https://ec.europa.eu/eurostat/databrowser/view/cli_iad_loss/default/table)**, con datos de CATDAT (RiskLayer) reunidos pola [Axencia Europea de Medio Ambiente](https://www.eea.europa.eu/en/analysis/indicators/economic-losses-from-climate-related): perdas económicas por fenómenos meteorolóxicos, hidrolóxicos e climatolóxicos desde 1980, a prezos constantes.
- **[Base de datos de mortalidade da OMS](https://www.who.int/data/data-collection-tools/who-mortality-database)** (WHO Mortality Database), licenza non comercial (CC BY-NC-SA 3.0 IGO): defuncións por causa (CIE-10 X30-X39, «exposición a forzas da natureza»). Os datos de España son os da [estatística de defuncións segundo a causa de morte do INE](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176780&menu=ultiDatos&idp=1254735573175), que non publica en INEbase ese detalle de códigos. Poboación dos países: Eurostat.
- **[Catálogo de terremotos do Instituto Xeográfico Nacional](https://www.ign.es/web/ign/portal/sis-catalogo-terremotos)**: terremotos de magnitude 4 ou máis desde 1900 e de intensidade VI ou máis desde o ano 1000 entre 26° e 45° N e 20° O e 6° L.

Os euros constantes de España usan o IPC do INE e os das comparacións entre países, o IPCH de Eurostat. Os métodos dos indicadores de elaboración propia (concentración do dano, comparación de mortes entre países e sismicidade por provincia) están en `docs/elaboracion-propia/catastrofes.md`.

<LastRefreshed prefix="Datos actualizados" />
