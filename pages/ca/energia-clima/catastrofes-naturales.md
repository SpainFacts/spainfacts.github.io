---
title: Inundacions, temporals i altres catàstrofes naturals
description: "Catàstrofes naturals a Espanya: danys que paga el Consorci de Compensació d'Assegurances per habitant i descomptada la inflació, pèrdues per fenòmens meteorològics davant d'Europa des de 1980, morts per inundacions, temporals, calor o allaus, i terratrèmols del catàleg de l'IGN."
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

# 🌊 Inundacions, temporals i altres catàstrofes naturals

El **{danos_kpi[0]?.anio}** el Consorci de Compensació d'Assegurances va haver de cobrir **{formatNumber(danos_kpi[0]?.danos_meur, 0)} milions d'euros** en danys per riscos extraordinaris (inundacions, vents huracanats, terratrèmols, embats de mar...): **{formatNumber(danos_kpi[0]?.danos_eur_hab_real, 0)} euros per habitant**, {formatNumber(danos_kpi[0]?.veces_media, 0)} vegades la mitjana dels anys anteriors des de {danos_kpi[0]?.anio_ini}. Aquell mateix any van morir **{formatNumber(fall_kpi[0]?.defunciones, 0)} persones** per forces de la natura, {formatNumber(fall_kpi[0]?.inundacion, 0)} d'elles en inundacions. Aquesta pàgina reuneix el cost i les víctimes de les catàstrofes naturals i el registre de terratrèmols. Els incendis forestals i la calor tenen les seves pàgines: [incendis](/ca/energia-clima/incendios) i [calor](/ca/energia-clima/calor).

<Grid cols=4>
    <KpiCard
        title="Danys pagats pel Consorci el {danos_kpi[0]?.anio}"
        value={danos_kpi[0]?.danos_eur_hab_real}
        formattedValue={formatNumber(danos_kpi[0]?.danos_eur_hab_real, 0)}
        unit=" €/hab."
        period="{formatNumber(danos_kpi[0]?.danos_meur, 0)} M€ · mitjana {danos_kpi[0]?.anio_ini}-{danos_kpi[0]?.anio - 1}: {formatNumber(danos_kpi[0]?.media_previa_hab, 1)} €/hab. (euros de {danos_kpi[0]?.anio_base})"
        direction="positive-down"
        source="INE (ODS) / Consorci"
        sparklineData={danos.map(d => ({...d, y: d.danos_eur_hab_real}))}
    />
    <KpiCard
        title="Morts per forces de la natura el {fall_kpi[0]?.anio}"
        value={fall_kpi[0]?.defunciones}
        formattedValue={formatNumber(fall_kpi[0]?.defunciones, 0)}
        period="{formatNumber(fall_kpi[0]?.por_millon, 1)} per milió d'hab. · mitjana {fall_kpi[0]?.anio_ini}-{fall_kpi[0]?.anio - 1}: {formatNumber(fall_kpi[0]?.media_previa, 0)} l'any"
        direction="positive-down"
        source="INE via OMS"
        sparklineData={fall_es.map(d => ({...d, y: d.defunciones}))}
    />
    <KpiCard
        title="Pèrdues per fenòmens meteorològics, mitjana anual"
        value={conc_es[0]?.perdidas_eur_hab_real_media_10a}
        formattedValue={formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_10a, 0)}
        unit=" €/hab."
        period="últims 10 anys · {conc_es[0]?.ini}-{conc_es[0]?.fin - 10}: {formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_antes, 0)} €/hab. (euros de {conc_es[0]?.base})"
        direction="positive-down"
        source="Eurostat / AEMA"
        sparklineData={perd_es.map(d => ({...d, y: d.perdidas_eur_hab_real}))}
    />
    <KpiCard
        title="Terratrèmols de magnitud 4 o més el {sismos_kpi[0]?.anio}"
        value={sismos_kpi[0]?.m4_ultimo}
        formattedValue={formatNumber(sismos_kpi[0]?.m4_ultimo, 0)}
        period="a Espanya i el seu mar proper · mitjana des del 2000: {formatNumber(sismos_kpi[0]?.m4_media, 0)} l'any"
        direction="neutral"
        source="IGN"
        sparklineData={sismos_serie.map(d => ({...d, y: d.terremotos_m4}))}
    />
</Grid>

---

## Quant paguen les assegurances per les catàstrofes?

A Espanya els danys per inundació, vent extraordinari, terratrèmol, tsunami, volcà o terrorisme no els paga l'asseguradora de cada pòlissa sinó el **Consorci de Compensació d'Assegurances**, una entitat pública que es finança amb un recàrrec en les assegurances de cases, comerços, cotxes i fàbriques. Les seves indemnitzacions són la millor mesura del cost assegurat de les catàstrofes. El {danos_kpi[0]?.anio}, l'any de la DANA de València, el Consorci va pagar {formatNumber(danos_kpi[0]?.veces_media, 0)} vegades la mitjana dels anys anteriors, descomptada la inflació.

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
    title="Danys per riscos extraordinaris pagats pel Consorci, euros per habitant (euros de {danos_kpi[0]?.anio_base}, descomptada la inflació)"
    colorPalette={['#1d4ed8']}
/>

<p class="text-xs text-gray-500">Danys assegurats en béns i en les persones causats per riscos extraordinaris (inundació, tempesta ciclònica atípica, terratrèmol, embat de mar, erupció volcànica, terrorisme, motí...), per any en què es produeixen. Euros constants amb l'IPC de l'INE; per habitant amb el padró a 1 de gener. L'INE només difon el total anual: el repartiment per causa i província és a l'estadística del mateix Consorci.</p>

## Quant costen els fenòmens meteorològics, assegurats o no?

Les assegurances cobreixen només una part del dany. L'Agència Europea de Medi Ambient reuneix, per a cada país des de 1980, les **pèrdues econòmiques totals** (assegurades o no) per tempestes, inundacions, onades de calor i de fred, sequeres i incendis. A Espanya, l'any amb més pèrdues de la sèrie és el **{conc_es[0]?.peor}**, que suma tot sol el **{formatNumber(conc_es[0]?.pct_peor_anio, 0)} %** de totes les pèrdues de {conc_es[0]?.ini} a {conc_es[0]?.fin}.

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
    title="Pèrdues econòmiques per fenòmens meteorològics i climàtics a Espanya, euros per habitant (euros de {conc_es[0]?.base})"
    colorPalette={['#0e7490']}
/>

<p class="text-xs text-gray-500">No inclou terratrèmols ni volcans. Eurostat publica les xifres a preus constants de 2022; aquí es passen a euros de {conc_es[0]?.base} amb l'IPCH de cada país.</p>

### Uns pocs anys concentren el dany

Elaboració pròpia a partir d'Eurostat. Els **deu pitjors anys** sumen el **{formatNumber(conc_es[0]?.pct_10_peores_anios, 0)} %** de totes les pèrdues d'Espanya des de {conc_es[0]?.ini} (en el conjunt de la UE, el {formatNumber(conc_es[0]?.pct_10_ue, 0)} %). La mitjana dels últims deu anys, **{formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_10a, 0)} euros per habitant i any**, és {formatNumber(conc_es[0]?.veces_10a, 1)} vegades la dels anys anteriors, tot i que una sèrie tan dependent d'uns pocs episodis canvia molt amb un sol any.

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
    title="Pèrdues mitjanes per any i habitant a Espanya, per dècada (euros constants)"
    colorPalette={['#0e7490']}
/>

<p class="text-xs text-gray-500">La dècada de 2020 només té els anys amb dades ({conc_es[0]?.fin - 2019} de 10). Mètode a <code>docs/elaboracion-propia/catastrofes.md</code>.</p>

## Espanya davant d'Europa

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
    title="Pèrdues per fenòmens meteorològics i climàtics, euros per habitant i any (euros constants)"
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
    title="Pèrdues per habitant cada any: Espanya i països de referència (euros constants)"
/>

<p class="text-xs text-gray-500">Les pèrdues de cada país depenen d'uns pocs episodis: les inundacions del 2021 a Alemanya i Bèlgica, les del 2023 a Eslovènia i Itàlia o la DANA del 2024 a Espanya.</p>

---

## Quantes persones moren per fenòmens naturals?

Morts que el certificat de defunció atribueix directament a una força de la natura: un cop de calor, la hipotèrmia, un llamp, una allau, una crescuda o un temporal. No inclou l'**excés de mortalitat** que causen les onades de calor (milers de morts l'any, la majoria per malalties que la calor agreuja, que es mesuren a la pàgina de [calor](/ca/energia-clima/calor)) ni els accidents de trànsit durant un temporal. Fins al {fall_kpi[0]?.anio - 1}, les inundacions havien causat {formatNumber(fall_kpi[0]?.inundacion_previa, 0)} morts des de {fall_kpi[0]?.anio_ini}; el {fall_kpi[0]?.anio}, {formatNumber(fall_kpi[0]?.inundacion, 0)}.

<em>Avís: dades de la base de mortalitat de l'OMS, amb llicència no comercial (CC BY-NC-SA 3.0 IGO); les d'Espanya procedeixen de l'INE.</em>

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
    title="Morts per forces de la natura a Espanya, per fenomen"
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
    title="Morts per forces de la natura per milió d'habitants, Espanya"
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
    <Column id=fenomeno title="Fenomen" />
    <Column id=causa_cie title="Codi CIM-10" />
    <Column id=defunciones title="Morts en tot el període" fmt=num0 contentType=bar barColor="#93c5fd" />
    <Column id=ultimos_10 title="Últims 10 anys" fmt=num0 />
    <Column id=periodo title="Període" />
</DataTable>

### Comparació amb Europa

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
    title="Morts per forces de la natura per milió d'habitants i any, mitjana 2013-2022"
    colorPalette={['#1d4ed8', '#fca5a5']}
/>

<p class="text-xs text-gray-500">Elaboració pròpia amb la base de dades de mortalitat de l'OMS i la població d'Eurostat: morts del 2013 al 2022 entre la suma de la població d'aquests anys. Alemanya només té dades fins al 2020 i alguns països no tenen tots els anys. La manera de codificar aquestes morts (sobretot les de la calor i el fred) varia entre països, així que la comparació és orientativa.</p>

---

## Terratrèmols

Espanya té una sismicitat moderada, concentrada al sud-est (Granada, Almeria, Múrcia, Alacant, Màlaga), els Pirineus, Galícia i les Canàries. El catàleg de l'Institut Geogràfic Nacional registra des de 1900 **els terratrèmols de magnitud 4 o més**, que la població sent clarament i que poden causar danys lleus; els de més de 5 poden causar danys greus si són poc profunds, com el de Llorca del {lorca[0]?.fecha_txt} (magnitud {formatNumber(lorca[0]?.magnitud, 1)}, a {formatNumber(lorca[0]?.profundidad_km, 0)} km de profunditat): aquell any l'estadística de causes de mort va registrar {formatNumber(lorca[0]?.muertos, 0)} morts per terratrèmol a Espanya.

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
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incomplet)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS año,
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
    title="Terratrèmols de magnitud 4 o més a Espanya i el seu mar proper, per any"
    colorPalette={['#fcd34d', '#f97316', '#991b1b']}
/>

<p class="text-xs text-gray-500">El catàleg és més complet com més recent: la xarxa sísmica es va densificar des dels anys vuitanta, així que la sèrie no serveix per mesurar si hi ha més o menys terratrèmols que fa dècades. El pic del 2021 és l'erupció del volcà de La Palma, i el del 2013, la crisi sismovolcànica d'El Hierro.</p>

### On són els epicentres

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
        {id: 'magnitud', title: 'Magnitud', fmt: 'num1'},
        {id: 'profundidad_km', title: 'Profunditat (km)', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Terratrèmols de magnitud 4 o més des de 1900 amb epicentre a Espanya o al mar proper (golf de Cadis, Alborán, Balears, Canàries, Cantàbric...). S'ometen els del nord d'Àfrica, Portugal, França i l'Atlàntic obert.</p>

### Les províncies més sísmiques

Elaboració pròpia: terratrèmols del catàleg de l'IGN l'epicentre dels quals l'IGN refereix a un municipi o una illa de cada província.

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
        {id: 'terremotos_m4_desde_1900', title: 'Magnitud 4 o més des de 1900', fmt: 'num0'},
        {id: 'terremotos_i6_desde_1000', title: 'Intensitat VI o més des de l\'any 1000', fmt: 'num0'},
        {id: 'magnitud_max', title: 'Magnitud màxima', fmt: 'num1'},
        {id: 'intensidad_max', title: 'Intensitat màxima'}
    ]}
/>

<DataTable data={sismos_prov} search=true rows=10>
    <Column id=provincia title="Província" />
    <Column id=terremotos_m4_desde_1900 title="Magnitud ≥ 4 des de 1900" fmt=num0 contentType=bar barColor="#fdba74" />
    <Column id=terremotos_m4_desde_1975 title="Des de 1975" fmt=num0 />
    <Column id=terremotos_i6_desde_1000 title="Intensitat ≥ VI des de l'any 1000" fmt=num0 />
    <Column id=magnitud_max title="Magnitud màxima" fmt=num1 />
    <Column id=fecha_mag title="Data" />
    <Column id=intensidad_max title="Intensitat màxima" />
    <Column id=localizacion_intensidad_max title="On" />
    <Column id=fecha_int title="Data" />
</DataTable>

<p class="text-xs text-gray-500">La intensitat mesura els efectes en un lloc (de I, no sentit, a XII, destrucció total): VI suposa danys lleus en edificis; VIII, danys greus; IX-X, destrucció de moltes cases. La magnitud mesura l'energia del terratrèmol. El de més magnitud de Granada ({formatNumber(profundo[0]?.magnitud, 1)}, el {profundo[0]?.anio}) es va produir a {formatNumber(profundo[0]?.profundidad_km, 0)} km de profunditat i amb prou feines es va sentir en superfície.</p>

### Els terratrèmols més destructius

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
    <Column id=anio title="Any" />
    <Column id=fecha title="Data" fmt="dd/mm/yyyy" />
    <Column id=localizacion title="Localització (IGN)" />
    <Column id=zona title="Província o zona" />
    <Column id=intensidad title="Intensitat màxima" />
    <Column id=magnitud title="Magnitud" fmt=num1 />
</DataTable>

<p class="text-xs text-gray-500">Terratrèmols amb intensitat VIII o més a Espanya o el seu mar proper. Les dates dels terratrèmols medievals són aproximades (l'IGN posa l'1 de gener quan només se'n coneix l'any).</p>

---

## Fonts i notes

- **[Indicadors de l'Agenda 2030 de l'INE, subindicador 1.5.2.1 / 11.5.2.1](https://www.ine.es/dyngs/ODS/es/indicador.htm?id=5094)** (sèrie ODS225, dada del Ministeri d'Economia): danys assegurats en béns i persones causats per riscos extraordinaris que indemnitza el [Consorci de Compensació d'Assegurances](https://www.consorseguros.es/), en milions d'euros, des del 2008. El Consorci publica a més una estadística per causa i província des de 1971 que aquest web no descarrega de manera automàtica perquè el seu servidor no ho permet als programes de descàrrega.
- **[Eurostat, «Climate related economic losses by type of event» (cli_iad_loss)](https://ec.europa.eu/eurostat/databrowser/view/cli_iad_loss/default/table)**, amb dades de CATDAT (RiskLayer) reunides per l'[Agència Europea de Medi Ambient](https://www.eea.europa.eu/en/analysis/indicators/economic-losses-from-climate-related): pèrdues econòmiques per fenòmens meteorològics, hidrològics i climatològics des de 1980, a preus constants.
- **[Base de dades de mortalitat de l'OMS](https://www.who.int/data/data-collection-tools/who-mortality-database)** (WHO Mortality Database), llicència no comercial (CC BY-NC-SA 3.0 IGO): defuncions per causa (CIM-10 X30-X39, «exposició a forces de la natura»). Les dades d'Espanya són les de l'[estadística de defuncions segons la causa de mort de l'INE](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176780&menu=ultiDatos&idp=1254735573175), que no publica a INEbase aquest detall de codis. Població dels països: Eurostat.
- **[Catàleg de terratrèmols de l'Institut Geogràfic Nacional](https://www.ign.es/web/ign/portal/sis-catalogo-terremotos)**: terratrèmols de magnitud 4 o més des de 1900 i d'intensitat VI o més des de l'any 1000 entre 26° i 45° N i 20° O i 6° E.

Els euros constants d'Espanya fan servir l'IPC de l'INE, i els de les comparacions entre països, l'IPCH d'Eurostat. Els mètodes dels indicadors d'elaboració pròpia (concentració del dany, comparació de morts entre països i sismicitat per província) són a `docs/elaboracion-propia/catastrofes.md`.

<LastRefreshed prefix="Dades actualitzades" />
