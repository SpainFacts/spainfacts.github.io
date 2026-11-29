---
title: Uholdeak, ekaitzak eta beste hondamendi natural batzuk
description: "Hondamendi naturalak Espainian: Aseguru Konpentsazio Partzuergoak ordaintzen dituen kalteak biztanleko eta inflazioa kenduta, fenomeno meteorologikoen galerak Europarekin alderatuta 1980az geroztik, uholde, ekaitz, bero edo elur-jausien ondoriozko heriotzak, eta IGNren katalogoko lurrikarak."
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

# 🌊 Uholdeak, ekaitzak eta beste hondamendi natural batzuk

**{danos_kpi[0]?.anio}**. urtean Aseguru Konpentsazio Partzuergoak **{formatNumber(danos_kpi[0]?.danos_meur, 0)} milioi euro** estali behar izan zituen arrisku apartekoek eragindako kalteetan (uholdeak, urakan-haizeak, lurrikarak, itsas-erasoak...): **{formatNumber(danos_kpi[0]?.danos_eur_hab_real, 0)} euro biztanleko**, {danos_kpi[0]?.anio_ini}az geroztiko aurreko urteetako batez bestekoa baino {formatNumber(danos_kpi[0]?.veces_media, 0)} aldiz gehiago. Urte berean **{formatNumber(fall_kpi[0]?.defunciones, 0)} pertsona** hil ziren naturaren indarren ondorioz, horietatik {formatNumber(fall_kpi[0]?.inundacion, 0)} uholdeetan. Orri honek hondamendi naturalen kostua eta biktimak eta lurrikaren erregistroa biltzen ditu. Baso-suteek eta beroak beren orriak dituzte: [baso-suteak](/eu/energia-clima/incendios) eta [beroa](/eu/energia-clima/calor).

<Grid cols=4>
    <KpiCard
        title="Partzuergoak ordaindutako kalteak ({danos_kpi[0]?.anio})"
        value={danos_kpi[0]?.danos_eur_hab_real}
        formattedValue={formatNumber(danos_kpi[0]?.danos_eur_hab_real, 0)}
        unit=" €/biz."
        period="{formatNumber(danos_kpi[0]?.danos_meur, 0)} M€ · batez bestekoa {danos_kpi[0]?.anio_ini}-{danos_kpi[0]?.anio - 1}: {formatNumber(danos_kpi[0]?.media_previa_hab, 1)} €/biz. ({danos_kpi[0]?.anio_base}ko euroak)"
        direction="positive-down"
        source="INE (GIH) / Partzuergoa"
        sparklineData={danos.map(d => ({...d, y: d.danos_eur_hab_real}))}
    />
    <KpiCard
        title="Naturaren indarrek eragindako heriotzak ({fall_kpi[0]?.anio})"
        value={fall_kpi[0]?.defunciones}
        formattedValue={formatNumber(fall_kpi[0]?.defunciones, 0)}
        period="{formatNumber(fall_kpi[0]?.por_millon, 1)} milioi biztanleko · batez bestekoa {fall_kpi[0]?.anio_ini}-{fall_kpi[0]?.anio - 1}: {formatNumber(fall_kpi[0]?.media_previa, 0)} urtean"
        direction="positive-down"
        source="INE, OMEren bidez"
        sparklineData={fall_es.map(d => ({...d, y: d.defunciones}))}
    />
    <KpiCard
        title="Fenomeno meteorologikoen galerak, urteko batez bestekoa"
        value={conc_es[0]?.perdidas_eur_hab_real_media_10a}
        formattedValue={formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_10a, 0)}
        unit=" €/biz."
        period="azken 10 urteak · {conc_es[0]?.ini}-{conc_es[0]?.fin - 10}: {formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_antes, 0)} €/biz. ({conc_es[0]?.base}ko euroak)"
        direction="positive-down"
        source="Eurostat / EIA"
        sparklineData={perd_es.map(d => ({...d, y: d.perdidas_eur_hab_real}))}
    />
    <KpiCard
        title="4 magnitudeko edo gehiagoko lurrikarak ({sismos_kpi[0]?.anio})"
        value={sismos_kpi[0]?.m4_ultimo}
        formattedValue={formatNumber(sismos_kpi[0]?.m4_ultimo, 0)}
        period="Espainian eta inguruko itsasoan · batez bestekoa 2000tik: {formatNumber(sismos_kpi[0]?.m4_media, 0)} urtean"
        direction="neutral"
        source="IGN"
        sparklineData={sismos_serie.map(d => ({...d, y: d.terremotos_m4}))}
    />
</Grid>

---

## Zenbat ordaintzen dute aseguruek hondamendiengatik?

Espainian uholde, aparteko haize, lurrikara, tsunami, sumendi edo terrorismoaren kalteak ez ditu poliza bakoitzaren aseguratzaileak ordaintzen, baizik eta **Aseguru Konpentsazio Partzuergoak**, etxe, merkataritza, auto eta fabriken aseguruetan ezarritako errekargu batekin finantzatzen den erakunde publikoak. Haren kalte-ordainak dira hondamendien kostu aseguratuaren neurririk onena. {danos_kpi[0]?.anio}. urtean, Valentziako DANAren urtean, Partzuergoak aurreko urteetako batez bestekoa baino {formatNumber(danos_kpi[0]?.veces_media, 0)} aldiz gehiago ordaindu zuen, inflazioa kenduta.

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
    title="Partzuergoak ordaindutako arrisku apartekoen kalteak, euro biztanleko ({danos_kpi[0]?.anio_base}ko euroak, inflazioa kenduta)"
    colorPalette={['#1d4ed8']}
/>

<p class="text-xs text-gray-500">Arrisku apartekoek (uholdea, ohiz kanpoko ekaitz ziklonikoa, lurrikara, itsas-erasoa, sumendi-erupzioa, terrorismoa, matxinada...) ondasunetan eta pertsonetan eragindako kalte aseguratuak, gertatu ziren urtearen arabera. Euro konstanteak INEren KPIarekin; biztanleko, urtarrilaren 1eko erroldarekin. INEk urteko guztizkoa baino ez du zabaltzen: kausaren eta probintziaren araberako banaketa Partzuergoaren beraren estatistikan dago.</p>

## Zenbat kostatzen dira fenomeno meteorologikoak, aseguratuak izan ala ez?

Aseguruek kaltearen zati bat baino ez dute estaltzen. Ingurumenaren Europako Agentziak herrialde bakoitzeko **galera ekonomiko osoak** (aseguratuak izan ala ez) biltzen ditu 1980az geroztik: ekaitzak, uholdeak, bero- eta hotz-boladak, lehorteak eta suteak. Espainian, serieko galera handienen urtea **{conc_es[0]?.peor}** da, eta berak bakarrik hartzen du {conc_es[0]?.ini}tik {conc_es[0]?.fin}era bitarteko galera guztien **% {formatNumber(conc_es[0]?.pct_peor_anio, 0)}**.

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
    title="Fenomeno meteorologiko eta klimatikoen galera ekonomikoak Espainian, euro biztanleko ({conc_es[0]?.base}ko euroak)"
    colorPalette={['#0e7490']}
/>

<p class="text-xs text-gray-500">Ez ditu lurrikarak ez sumendiak barne hartzen. Eurostatek 2022ko prezio konstanteetan argitaratzen ditu zifrak; hemen {conc_es[0]?.base}ko eurotara pasatzen dira herrialde bakoitzaren KPHarekin.</p>

### Urte gutxi batzuetan pilatzen da kaltea

Eurostaten datuetatik abiatutako lan propioa. **Hamar urte txarrenek** Espainiak {conc_es[0]?.ini}az geroztik izandako galera guztien **% {formatNumber(conc_es[0]?.pct_10_peores_anios, 0)}** hartzen dute (EB osoan, % {formatNumber(conc_es[0]?.pct_10_ue, 0)}). Azken hamar urteetako batez bestekoa, **{formatNumber(conc_es[0]?.perdidas_eur_hab_real_media_10a, 0)} euro biztanleko eta urteko**, aurreko urteetakoa baino {formatNumber(conc_es[0]?.veces_10a, 1)} aldiz handiagoa da, nahiz eta gertaera gutxi batzuen mende dagoen serie bat asko aldatzen den urte bakar batekin.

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
    title="Urteko eta biztanleko batez besteko galerak Espainian, hamarkadaka (euro konstanteak)"
    colorPalette={['#0e7490']}
/>

<p class="text-xs text-gray-500">2020ko hamarkadak datuak dituzten urteak baino ez ditu ({conc_es[0]?.fin - 2019} 10etik). Metodoa: <code>docs/elaboracion-propia/catastrofes.md</code>.</p>

## Espainia Europarekin alderatuta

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
    title="Fenomeno meteorologiko eta klimatikoen galerak, euro biztanleko eta urteko (euro konstanteak)"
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
    title="Biztanleko galerak urtez urte: Espainia eta erreferentziako herrialdeak (euro konstanteak)"
/>

<p class="text-xs text-gray-500">Herrialde bakoitzaren galerak gertaera gutxi batzuen mende daude: 2021eko uholdeak Alemanian eta Belgikan, 2023koak Eslovenian eta Italian edo 2024ko DANA Espainian.</p>

---

## Zenbat pertsona hiltzen dira fenomeno naturalengatik?

Heriotza-ziurtagiriak zuzenean naturaren indar bati egozten dizkion heriotzak: bero-kolpea, hipotermia, tximista, elur-jausia, uholdea edo ekaitza. Ez ditu barne hartzen bero-boladek eragindako **gehiegizko hilkortasuna** (urtean milaka heriotza, gehienak beroak larriagotzen dituen gaixotasunengatik, [beroa](/eu/energia-clima/calor) orrian neurtzen direnak) ez ekaitz batean izandako trafiko-istripuak. {fall_kpi[0]?.anio - 1}era arte, uholdeek {formatNumber(fall_kpi[0]?.inundacion_previa, 0)} heriotza eragin zituzten {fall_kpi[0]?.anio_ini}az geroztik; {fall_kpi[0]?.anio}an, {formatNumber(fall_kpi[0]?.inundacion, 0)}.

<em>Oharra: OMEren hilkortasun-datu baseko datuak, lizentzia ez-komertzialarekin (CC BY-NC-SA 3.0 IGO); Espainiakoak INEtik datoz.</em>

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
    title="Naturaren indarrek eragindako heriotzak Espainian, fenomenoaren arabera"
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
    title="Naturaren indarrek eragindako heriotzak milioi biztanleko, Espainia"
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
    <Column id=fenomeno title="Fenomenoa" />
    <Column id=causa_cie title="GNS-10 kodea" />
    <Column id=defunciones title="Heriotzak aldi osoan" fmt=num0 contentType=bar barColor="#93c5fd" />
    <Column id=ultimos_10 title="Azken 10 urteak" fmt=num0 />
    <Column id=periodo title="Aldia" />
</DataTable>

### Europarekiko alderaketa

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
    title="Naturaren indarrek eragindako heriotzak milioi biztanleko eta urteko, 2013-2022ko batez bestekoa"
    colorPalette={['#1d4ed8', '#fca5a5']}
/>

<p class="text-xs text-gray-500">Lan propioa, OMEren hilkortasun-datu basearekin eta Eurostaten biztanleriarekin: 2013tik 2022ra bitarteko heriotzak urte horietako biztanleriaren baturaz zatituta. Alemaniak 2020ra arteko datuak baino ez ditu, eta herrialde batzuek ez dituzte urte guztiak. Heriotza horiek kodetzeko modua (batez ere beroarenak eta hotzarenak) herrialdeen artean aldatzen da; beraz, alderaketa orientagarria da.</p>

---

## Lurrikarak

Espainiak sismikotasun moderatua du, hego-ekialdean (Granada, Almeria, Murtzia, Alacant, Malaga), Pirinioetan, Galizian eta Kanarietan pilatua. Institutu Geografiko Nazionalaren katalogoak 1900etik erregistratzen ditu **4 magnitudeko edo gehiagoko lurrikarak**, biztanleek argi sentitzen dituztenak eta kalte arinak eragin ditzaketenak; 5etik gorakoek kalte larriak eragin ditzakete sakonera txikikoak badira, Lorcakoak bezala ({lorca[0]?.fecha_txt}; {formatNumber(lorca[0]?.magnitud, 1)} magnitudea, {formatNumber(lorca[0]?.profundidad_km, 0)} km-ko sakoneran): urte hartan heriotza-kausen estatistikak {formatNumber(lorca[0]?.muertos, 0)} heriotza erregistratu zituen lurrikarengatik Espainian.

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
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (osatu gabea)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS año,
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
    title="4 magnitudeko edo gehiagoko lurrikarak Espainian eta inguruko itsasoan, urtez urte"
    colorPalette={['#fcd34d', '#f97316', '#991b1b']}
/>

<p class="text-xs text-gray-500">Katalogoa osoagoa da zenbat eta berriagoa izan: sare sismikoa laurogeiko hamarkadatik aurrera trinkotu zen; beraz, serieak ez du balio duela hamarkada batzuk baino lurrikara gehiago edo gutxiago dauden neurtzeko. 2021eko gailurra La Palmako sumendiaren erupzioa da, eta 2013koa, El Hierroko krisi sismobolkanikoa.</p>

### Non dauden epizentroak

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
        {id: 'magnitud', title: 'Magnitudea', fmt: 'num1'},
        {id: 'profundidad_km', title: 'Sakonera (km)', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">1900etik aurrerako 4 magnitudeko edo gehiagoko lurrikarak, epizentroa Espainian edo inguruko itsasoan dutenak (Cádizko golkoa, Alborán, Balearrak, Kanariak, Kantauri itsasoa...). Ez dira sartzen Afrika iparraldekoak, Portugalgoak, Frantziakoak eta Atlantiko zabalekoak.</p>

### Probintzia sismikoenak

Lan propioa: IGNren katalogoko lurrikarak, IGNk epizentroa probintzia bakoitzeko udalerri edo uharte bati egozten dionean.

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
        {id: 'terremotos_m4_desde_1900', title: '4 magnitudekoak edo gehiago 1900etik', fmt: 'num0'},
        {id: 'terremotos_i6_desde_1000', title: 'VI intentsitatekoak edo gehiago 1000. urtetik', fmt: 'num0'},
        {id: 'magnitud_max', title: 'Magnitude handiena', fmt: 'num1'},
        {id: 'intensidad_max', title: 'Intentsitate handiena'}
    ]}
/>

<DataTable data={sismos_prov} search=true rows=10>
    <Column id=provincia title="Probintzia" />
    <Column id=terremotos_m4_desde_1900 title="Magnitudea ≥ 4, 1900etik" fmt=num0 contentType=bar barColor="#fdba74" />
    <Column id=terremotos_m4_desde_1975 title="1975etik" fmt=num0 />
    <Column id=terremotos_i6_desde_1000 title="Intentsitatea ≥ VI, 1000. urtetik" fmt=num0 />
    <Column id=magnitud_max title="Magnitude handiena" fmt=num1 />
    <Column id=fecha_mag title="Data" />
    <Column id=intensidad_max title="Intentsitate handiena" />
    <Column id=localizacion_intensidad_max title="Non" />
    <Column id=fecha_int title="Data" />
</DataTable>

<p class="text-xs text-gray-500">Intentsitateak leku bateko ondorioak neurtzen ditu (I, sentitzen ez dena, eta XII, suntsipen osoa, bitartean): VI, eraikinetan kalte arinak; VIII, kalte larriak; IX-X, etxe asko suntsituta. Magnitudeak lurrikararen energia neurtzen du. Granadako magnitude handieneko lurrikara ({formatNumber(profundo[0]?.magnitud, 1)}, {profundo[0]?.anio}) {formatNumber(profundo[0]?.profundidad_km, 0)} km-ko sakoneran gertatu zen, eta ia ez zen azalean sentitu.</p>

### Lurrikara suntsitzaileenak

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
    <Column id=anio title="Urtea" />
    <Column id=fecha title="Data" fmt="dd/mm/yyyy" />
    <Column id=localizacion title="Kokapena (IGN)" />
    <Column id=zona title="Probintzia edo eremua" />
    <Column id=intensidad title="Gehieneko intentsitatea" />
    <Column id=magnitud title="Magnitudea" fmt=num1 />
</DataTable>

<p class="text-xs text-gray-500">VIII intentsitateko edo gehiagoko lurrikarak Espainian edo inguruko itsasoan. Erdi Aroko lurrikaren datak gutxi gorabeherakoak dira (IGNk urtarrilaren 1a jartzen du urtea baino ez denean ezagutzen).</p>

---

## Iturriak eta oharrak

- **[INEren 2030 Agendako adierazleak, 1.5.2.1 / 11.5.2.1 azpiadierazlea](https://www.ine.es/dyngs/ODS/es/indicador.htm?id=5094)** (ODS225 seriea, Ekonomia Ministerioaren datua): [Aseguru Konpentsazio Partzuergoak](https://www.consorseguros.es/) kalte-ordaintzen dituen arrisku apartekoek ondasunetan eta pertsonetan eragindako kalte aseguratuak, milioi eurotan, 2008tik. Partzuergoak 1971tik aurrerako kausaren eta probintziaren araberako estatistika ere argitaratzen du; webgune honek ez du automatikoki deskargatzen, haren zerbitzariak ez baitie uzten deskarga-programei.
- **[Eurostat, «Climate related economic losses by type of event» (cli_iad_loss)](https://ec.europa.eu/eurostat/databrowser/view/cli_iad_loss/default/table)**, [Ingurumenaren Europako Agentziak](https://www.eea.europa.eu/en/analysis/indicators/economic-losses-from-climate-related) bildutako CATDAT (RiskLayer) datuekin: fenomeno meteorologiko, hidrologiko eta klimatologikoen galera ekonomikoak 1980tik, prezio konstanteetan.
- **[OMEren hilkortasun-datu basea](https://www.who.int/data/data-collection-tools/who-mortality-database)** (WHO Mortality Database), lizentzia ez-komertziala (CC BY-NC-SA 3.0 IGO): heriotzak kausaren arabera (GNS-10 X30-X39, «naturaren indarren eraginpean egotea»). Espainiako datuak [INEren heriotza-kausen araberako heriotzen estatistikakoak](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176780&menu=ultiDatos&idp=1254735573175) dira; INEk ez du kode-xehetasun hori INEbasen argitaratzen. Herrialdeen biztanleria: Eurostat.
- **[Institutu Geografiko Nazionalaren lurrikara-katalogoa](https://www.ign.es/web/ign/portal/sis-catalogo-terremotos)**: 4 magnitudeko edo gehiagoko lurrikarak 1900etik eta VI intentsitateko edo gehiagokoak 1000. urtetik, 26° eta 45° N eta 20° W eta 6° E artean.

Espainiako euro konstanteek INEren KPIa erabiltzen dute, eta herrialdeen arteko alderaketetakoek, Eurostaten KPHa. Lan propioko adierazleen metodoak (kaltearen kontzentrazioa, herrialdeen arteko heriotzen alderaketa eta probintziako sismikotasuna) `docs/elaboracion-propia/catastrofes.md` fitxategian daude.

<LastRefreshed prefix="Datuak eguneratuta" />
