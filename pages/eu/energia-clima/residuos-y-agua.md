---
title: Hondakinak, birziklapena eta ura
description: "Biztanle bakoitzak zenbat zabor sortzen duen eta nora doan, Espainiak EBko birziklapen-helburuak beteko dituen, gaikako bilketa erkidegoka, ontziak eta plastikoak, uraren kontsumoa eta galerak erkidegoka, uraren kostua, nork erabiltzen duen, araztegiak, bainurako urak eta babestutako guneak, Europarekin alderatuta."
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

# ♻️ Hondakinak, birziklapena eta ura

Espainiako biztanle bakoitzak zenbat zabor sortzen duen eta zer egiten den harekin, herrialdeak Europar Batasunak finkatutako birziklapen-helburuak beteko dituen, autonomia-erkidego bakoitzak nola biltzen duen, etxeetara zenbat ur iristen den eta bidean zenbat galtzen den, zenbat kostatzen den eta nork erabiltzen duen. Zifrak **biztanleko** daude eta euroak, **inflazioa kenduta**. Urtegien erreserbek beren orrialdea dute: [urtegiak](/eu/energia-clima/embalses).

<Grid cols=4>
    <KpiCard
        title="Udal-hondakinak biztanleko"
        value={kpi_mun[0]?.generados_kg_hab}
        formattedValue="{formatNumber(kpi_mun[0]?.generados_kg_hab, 0)} kg"
        period="sortuak {kpi_mun[0]?.anio}. urtean · EB-27: {formatNumber(kpi_mun[0]?.ue_kg_hab, 0)} kg"
        direction="positive-down"
        source="Eurostat"
        sparklineData={serie_mun_es.map(d => ({...d, y: d.generados_kg_hab}))}
    />
    <KpiCard
        title="Birziklapen-tasa"
        value={kpi_mun[0]?.reciclaje_pct}
        formattedValue="{formatNumber(kpi_mun[0]?.reciclaje_pct, 1)} %"
        period="udal-hondakinena {kpi_mun[0]?.anio}. urtean · 2025eko helburua: % 55 · EB-27: % {formatNumber(kpi_mun[0]?.ue_reciclaje_pct, 1)}"
        direction="positive-up"
        source="Eurostat"
        sparklineData={serie_mun_es.map(d => ({...d, y: d.reciclaje_pct}))}
    />
    <KpiCard
        title="Biztanle bakoitzak etxean kontsumitzen duen ura"
        value={kpi_agua[0]?.hogares_l_hab_dia}
        formattedValue="{formatNumber(kpi_agua[0]?.hogares_l_hab_dia, 0)} litro egunean"
        period="etxeetara banatua {kpi_agua[0]?.anio}. urtean · 2000. urtean: {formatNumber(kpi_agua[0]?.hogares_2000, 0)}"
        direction="positive-down"
        source="INE"
        sparklineData={serie_agua_es.map(d => ({...d, y: d.hogares_l_hab_dia}))}
    />
    <KpiCard
        title="Sareko ihesetan galdutako ura"
        value={kpi_agua[0]?.perdidas_reales_l_hab_dia}
        formattedValue="{formatNumber(kpi_agua[0]?.perdidas_reales_l_hab_dia, 0)} litro egunean"
        period="biztanleko {kpi_agua[0]?.anio}. urtean: {formatNumber(kpi_agua[0]?.hogares_equivalentes_perdidas / 1e6, 1)} milioi etxek gastatzen dutena. Lan propioa"
        direction="positive-down"
        source="INE"
        sparklineData={serie_agua_es.map(d => ({...d, y: d.perdidas_reales_l_hab_dia}))}
    />
</Grid>

## Zenbat zabor sortzen du biztanle bakoitzak?

Udal-hondakinak: etxeetakoak eta udalek biltzen dituzten merkataritzako, bulegoetako eta zerbitzuetako antzekoak. {kpi_mun[0]?.anio}. urtean Espainiako biztanle bakoitzak {formatNumber(kpi_mun[0]?.generados_kg_hab, 0)} kilo sortu zituen; 1995ean {formatNumber(kpi_mun[0]?.kg_1995, 0)} ziren, eta EB-27ko batez bestekoa {formatNumber(kpi_mun[0]?.ue_kg_hab, 0)} da.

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
    yAxisTitle="kg biztanleko eta urteko"
    title="Biztanleko sortutako udal-hondakinak"
/>

## Nora doa zaborra?

Espainiako udal-hondakinen helmuga, sortutakoaren ehunekotan. **Birziklapena** materialen birziklapena (papera, beira, metalak, plastikoak) gehi materia organikoaren konpostatzea eta digestioa da; EBko helburuetarako zenbatzen den tasa da. Helmugek ez dute zehazki 100 ematen, hondakinen zati bat esportatu edo izakinetan geratzen delako eta errefus batzuk bi aldiz zenbatzen direlako.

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
    yAxisTitle="sortutako hondakinen %"
    title="Espainia: udal-hondakinen helmuga"
    colorPalette={['#16a34a', '#84cc16', '#f97316', '#78716c']}
/>

{kpi_mun[0]?.anio}. urtean, Espainiako udal-hondakinen % {formatNumber(kpi_mun[0]?.vertedero_pct, 1)} zabortegian amaitu zen (EB-27: % {formatNumber(kpi_mun[0]?.ue_vertedero_pct, 1)}) eta % {formatNumber(kpi_mun[0]?.reciclaje_pct, 1)} birziklatu edo konpostatu zen. Legeak agintzen du 2035ean % 10 baino gehiago ez joatea zabortegira.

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
    yAxisTitle="birziklatutako edo konpostatutako %"
    title="Udal-hondakinen birziklapen-tasa {ue_destinos[0]?.anio}. urtean"
    colorPalette={['#94a3b8', '#dc2626', '#2563eb']}
>
    <ReferenceLine y=55 label="2025eko helburua" color="#16a34a" />
</BarChart>

## Iritsiko al da Espainia birziklapen-helburuetara?

Lan propioa, **hurbilketa**: herrialde bakoitzaren birziklapen-tasaren joera-zuzena, datuak dituen azken hamar urteetan, eta % 55era (2025eko helburua), % 60ra (2030) eta % 65era (2035) iritsiko litzatekeen urtea; zabortegirako, % 10era jaitsiko litzatekeen urtea (2035eko helburua). Atzerapen-urteak helburuaren urtearekiko aldea dira. Tasak ez dira lerro zuzenean igotzen: materia organikoaren gaikako bilketaren mende daude (derrigorrezkoa 2022tik 5.000 biztanletik gorako udalerrietan eta 2024tik gainerakoetan), baita tratamendu-planten eta neurtzeko moduaren mende ere. Erritmoaren adierazle bat da, ez aurreikuspen bat.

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

Azken hamar urteetako erritmoan (+{formatNumber(retraso_es[0]?.reciclaje_pend_puntos_anio, 2)} puntu urtean), Espainia birziklapenaren % 55era {retraso_es[0]?.anio_reciclaje_55}. urtean iritsiko litzateke, {retraso_es[0]?.retraso_2025_anios} urte berandu, eta % 60ra {retraso_es[0]?.anio_reciclaje_60}. urtean. Zabortegia % 10era {retraso_es[0]?.anio_vertedero_10}. urtean jaitsiko litzateke, 2035etik {retraso_es[0]?.retraso_vertedero_2035_anios} urtera. EBko {retraso_resumen[0]?.paises} herrialdeetatik {retraso_resumen[0]?.ya_cumplen} herrialdek gainditzen dute dagoeneko % 55 eta {retraso_resumen[0]?.a_tiempo} herrialde garaiz iritsiko lirateke egungo erritmoan.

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
    yAxisTitle="sortutako hondakinen %"
    title="Udal-hondakinen birziklapen-tasa"
>
    <ReferenceLine y=55 label="2025eko helburua" color="#16a34a" />
    <ReferenceLine y=65 label="2035eko helburua" color="#15803d" />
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
    <Column id=pais title="Herrialdea" />
    <Column id=reciclaje_pct title="Birziklapena (%)" fmt="num1" />
    <Column id=reciclaje_pend_puntos_anio title="Joera (puntu urtean)" fmt="num2" />
    <Column id=anio_reciclaje_55 title="% 55era iritsiko litzatekeen urtea" fmt="0" />
    <Column id=retraso_2025_anios title="Atzerapen-urteak" fmt="num0" contentType=delta downIsGood=true />
    <Column id=anio_reciclaje_65 title="% 65era iritsiko litzatekeen urtea" fmt="0" />
    <Column id=vertedero_pct title="Zabortegia (%)" fmt="num1" />
    <Column id=anio_vertedero_10 title="Zabortegia % 10era jaitsiko litzatekeen urtea" fmt="0" />
    <Column id=situacion_2025 title="Egoera" />
</DataTable>

## Zenbat biltzen du erkidego bakoitzak, eta zenbat gaika?

Erkidego bakoitzeko zerbitzu publikoek bildutako udal-hondakinak (obra-hondakinik gabe), kilotan biztanleko. Erkidego turistikoek gehiago biltzen dute biztanleko, haien benetako biztanleria erroldatua baino handiagoa delako. **Gaikako bilketa** (papera, beira, ontziak, organikoa eta beste batzuk) birziklatzeko lehen urratsa da; errefus-edukiontzira doana (**nahasiak**) gero plantan sailka daiteke, baina askoz gutxiago berreskuratzen da.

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

{ccaa_ult[0]?.anio}. urtean, {ccaa_extremos[0]?.mas} erkidegoak {formatNumber(ccaa_extremos[0]?.mas_kg, 0)} kilo bildu zituen biztanleko eta {ccaa_extremos[0]?.menos} erkidegoak, {formatNumber(ccaa_extremos[0]?.menos_kg, 0)}. Gaikako bilketa % {formatNumber(ccaa_extremos[0]?.espana_sep_pct, 1)} izan zen Espainian: % {formatNumber(ccaa_extremos[0]?.mas_sep_pct, 1)} ({ccaa_extremos[0]?.mas_sep}) eta % {formatNumber(ccaa_extremos[0]?.menos_sep_pct, 1)} ({ccaa_extremos[0]?.menos_sep}) artean.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE"
    title="Gaikako bilketa udal-hondakinen %-tan, {ccaa_ult[0]?.anio} (Ceuta eta Melilla gabe)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'separada_pct', title: 'Gaikako bilketa (%)', fmt: 'num1'},
        {id: 'separada_kg_hab', title: 'Gaika (kg biztanleko)', fmt: 'num0'},
        {id: 'total_kg_hab', title: 'Guztira (kg biztanleko)', fmt: 'num0'}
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
    yAxisTitle="kg biztanleko"
    title="Bildutako hondakinak biztanleko eta motaka, {ccaa_ult[0]?.anio}"
    colorPalette={['#78716c', '#2563eb', '#16a34a', '#facc15', '#a16207', '#a855f7']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

### Noiz iritsiko litzateke erkidego bakoitza gaikako bilketaren % 55era?

Lan propioa, **hurbilketa**: INEk ez du argitaratzen birziklapen-tasa erkidegoka, bildutakoa bakarrik. Erritmoaren adierazle gisa gaikako bilketa erabiltzen da, bildutakoaren ehunekotan, azken hamar urteetako joera-zuzena eta % 55era iritsiko litzatekeen urtea. % 55 Espainiaren 2025eko birziklapen-helburutik hartutako erreferentzia bat da, ez erkidego bakoitzaren betebehar bat, eta bi zifrak ez dira berdinak: nahasitakoaren zati bat birziklatu egiten da plantan sailkatu ondoren, eta gaika bildutakoaren zati bat (desegokiak) ez da birziklatzen.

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
    yAxisTitle="bildutako hondakinen %"
    title="Gaikako bilketa: Espainia, erkidego populatuenak eta gehien bereizten duena"
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

```sql retraso_ccaa
SELECT nombre, separada_pct, separada_pct_hace_10, separada_kg_hab, pendiente_puntos_anio, anio_separada_55, situacion, CAST(anio_ultimo AS INTEGER) AS anio_ultimo
FROM mother.residuos_retraso_ccaa
ORDER BY CASE WHEN nivel = 'pais' THEN 0 ELSE 1 END, anio_separada_55 NULLS LAST, separada_pct DESC
```

<DataTable data={retraso_ccaa} rows=all>
    <Column id=nombre title="Lurraldea" />
    <Column id=separada_pct title="Gaikako bilketa (%)" fmt="num1" />
    <Column id=separada_pct_hace_10 title="Duela hamar urte (%)" fmt="num1" />
    <Column id=separada_kg_hab title="Gaika (kg biztanleko)" fmt="num0" />
    <Column id=pendiente_puntos_anio title="Joera (puntu urtean)" fmt="num2" />
    <Column id=anio_separada_55 title="% 55era iritsiko litzatekeen urtea" fmt="0" />
    <Column id=situacion title="Egoera" />
</DataTable>

## Ontziak eta plastikoak

Merkaturatutako ontzien zer ehuneko birziklatzen den, materialaren arabera, EBk 2020tik eskatzen duen kalkulu-metodoarekin. Ontzien zuzentarauak helburuak finkatzen ditu materialka 2025erako eta 2030erako; metalak bi ditu (% 70 altzairuarentzat eta % 50 aluminioarentzat 2025ean).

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
    <Column id=material title="Materiala" />
    <Column id=espana title="Espainia: birziklatua (%)" fmt="num1" />
    <Column id=ue title="EB-27: birziklatua (%)" fmt="num1" />
    <Column id=objetivo_2025 title="2025eko helburua (%)" fmt="num0" />
    <Column id=objetivo_2030 title="2030eko helburua (%)" fmt="num0" />
    <Column id=generados_es title="Espainia: sortutako ontziak (kg biztanleko)" fmt="num1" />
    <Column id=generados_ue title="EB-27: sortutako ontziak (kg biztanleko)" fmt="num1" />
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

Plastikoa da bere helburutik urrunen dagoen materiala: {plastico_es[0]?.anio}. urtean plastikozko ontzien % {formatNumber(plastico_es[0]?.reciclado_pct, 1)} birziklatu zen, 2025erako eskatutako % 50aren aurrean. Biztanle bakoitzak {formatNumber(plastico_es[0]?.generados_kg_hab, 1)} kilo plastikozko ontzi-hondakin sortu zituen. Serieak jauzi bat egiten du 2020an, kalkulu-metodoa aldatu zenean (birziklatze-plantan sartzen dena neurtzen da, ez biltzen dena).

<LineChart
    data={plastico}
    x=anio
    y=reciclado_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="birziklatutako %"
    title="Plastikozko ontziak: birziklapen-tasa"
>
    <ReferenceLine y=50 label="2025eko helburua" color="#16a34a" />
    <ReferenceLine y=55 label="2030eko helburua" color="#15803d" />
</LineChart>

## Ekonomia osoaren hondakinak

Etxeetako zaborraz gain, eraikuntzak (obra-hondakinak eta lurrak), industriak, meatzaritzak eta ur eta hondakinen tratamendu-plantek berek ere sortzen dituzte hondakinak. Kiloak biztanleko, datuak dituen azken urtean (Eurostatek bi urtean behin argitaratzen du estatistika hau).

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

{generacion_total[0]?.anio}. urtean Espainian mota guztietako {formatNumber(generacion_total[0]?.es_kg, 0)} kilo hondakin sortu ziren biztanleko, EB-27ko batez besteko {formatNumber(generacion_total[0]?.ue_kg, 0)} kiloen aurrean; horietatik {formatNumber(generacion_total[0]?.es_pel, 0)} kilo arriskutsuak ziren (EB-27: {formatNumber(generacion_total[0]?.ue_pel, 0)}). Europarekiko aldea batez ere meatzaritzatik eta eraikuntzatik dator.

<BarChart
    data={generacion}
    x=actividad
    y=total_kg_hab
    series=pais
    type=grouped
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="kg biztanleko"
    title="Jardueraka sortutako hondakinak, {generacion[0]?.anio}"
    colorPalette={['#dc2626', '#2563eb']}
/>

```sql circularidad
SELECT anio, pais, circularidad_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND circularidad_pct IS NOT NULL
ORDER BY anio, pais
```

**Materialen erabilera zirkularraren tasak** neurtzen du ekonomiak erabiltzen dituen material guztien zer zati datorren birziklatutako hondakinetatik. EBk 2020 eta 2030 artean bikoiztu nahi du.

<LineChart
    data={circularidad}
    x=anio
    y=circularidad_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="erabilitako materialen %"
    title="Materialen erabilera zirkularraren tasa"
/>

## Zenbat ur gastatzen dute etxeek eta zenbat galtzen da?

Hornidura publikoko ura, INEk ura kudeatzen duten enpresei eta udalei egiten dien inkestaren arabera (urtero 2020ra arte eta bi urtean behin harrezkero). **Benetako galerak** sareko ihesak eta hausturak dira; **itxurazkoak**, kontsumitzen den baina neurtzen eta kobratzen ez den ura (gutxiago markatzen duten kontagailuak, iruzurrak, kontagailurik gabeko erabilerak).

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
    yAxisTitle="litro biztanleko eta eguneko"
    title="Espainia: etxeetako ura eta sareko galerak"
    colorPalette={['#0284c7', '#dc2626', '#f97316']}
/>

Biztanle bakoitzak {formatNumber(kpi_agua[0]?.hogares_l_hab_dia, 0)} litro kontsumitu zituen egunean etxean {kpi_agua[0]?.anio}. urtean; 2000. urtean {formatNumber(kpi_agua[0]?.hogares_2000, 0)} ziren. Sareko ihesengatik {formatNumber(kpi_agua[0]?.perdidas_reales_l_hab_dia, 0)} litro galdu ziren biztanleko eta eguneko, sarean sartutako uraren % {formatNumber(kpi_agua[0]?.perdidas_reales_pct, 1)} ({formatNumber(kpi_agua[0]?.perdidas_reales_miles_m3 / 1000, 0)} hektometro kubiko urtean). Itxurazko galerak ere kontuan hartuta, uraren % {formatNumber(kpi_agua[0]?.no_registrada_pct, 1)} ez da erregistratzera iristen. Lan propioa: ihesetan galdutako ura batez besteko tamainako **{formatNumber(kpi_agua[0]?.hogares_equivalentes_perdidas / 1e6, 1)} milioi etxeren** kontsumoaren baliokidea da.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE"
    title="Etxeetara banatutako ura, litro biztanleko eta eguneko, {agua_ccaa[0]?.anio} (Ceuta eta Melilla gabe)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'hogares_l_hab_dia', title: 'Etxeak (litro biztanleko eta eguneko)', fmt: 'num0'},
        {id: 'perdidas_reales_l_hab_dia', title: 'Ihesak (litro biztanleko eta eguneko)', fmt: 'num0'},
        {id: 'perdidas_reales_pct', title: 'Ihesak (hornitutako uraren %)', fmt: 'num1'}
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
    yAxisTitle="litro biztanleko eta eguneko"
    title="Sarean galtzen den ura biztanleko, {agua_ccaa[0]?.anio}"
    colorPalette={['#dc2626', '#f97316']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

<DataTable data={agua_ccaa} rows=all>
    <Column id=ccaa title="Erkidegoa" />
    <Column id=hogares_l_hab_dia title="Etxeak (l/biz./egun)" fmt="num0" />
    <Column id=perdidas_reales_l_hab_dia title="Ihesak (l/biz./egun)" fmt="num0" />
    <Column id=perdidas_reales_pct title="Ihesak (hornitutakoaren %)" fmt="num1" />
    <Column id=no_registrada_pct title="Erregistratu gabea (%)" fmt="num1" />
    <Column id=hogares_equivalentes_perdidas title="Ihesen baliokide diren etxeak" fmt="num0" />
</DataTable>

<p class="text-xs text-gray-500">Etxe baliokideak (lan propioa): urteko benetako galerak zati erkidegoko batez besteko etxe baten urteko kontsumoa (etxeetako litroak biztanleko eta eguneko bider 365 bider etxearen batez besteko tamaina).</p>

## Zenbat kostatzen da ura?

Uraren kostu unitarioa: enpresek eta udalek horniduragatik eta estolderia eta arazketagatik fakturatzen dutena, fakturatutako metro kubikoekin zatituta, **{kpi_agua[0]?.anio_base}ko eurotan**, inflazioa kenduta. Ez da etxe jakin baten faktura: etxeetako eta enpresetako tarifak nahasten ditu eta ez du BEZa barne hartzen.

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
    yAxisTitle="€ m³ bakoitzeko ({kpi_agua[0]?.anio_base}ko euroak)"
    title="Espainia: uraren kostu unitarioa inflazioa kenduta"
    colorPalette={['#0284c7', '#7c3aed']}
/>

{kpi_agua[0]?.anio}. urtean metro kubikoak {formatNumber(kpi_agua[0]?.coste_eur_m3, 2)} € kostatu zuen ({kpi_agua[0]?.anio_base}ko {formatNumber(kpi_agua[0]?.coste_eur_m3_real, 2)} €); 2000. urtean, {kpi_agua[0]?.anio_base}ko {formatNumber(kpi_agua[0]?.coste_real_2000, 2)} €. Igoera batez ere saneamendutik dator: hondakin-uren Europako zuzentarauak eskatzen duen arazketatik.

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
    yAxisTitle="€ m³ bakoitzeko"
    title="Uraren kostu unitarioa erkidegoka, {agua_ccaa[0]?.anio} ({agua_ccaa[0]?.anio_base}ko euroak)"
    colorPalette={['#0284c7', '#7c3aed']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

## Nork erabiltzen du ura?

Ibaietatik, urtegietatik eta akuiferoetatik hartutako ur geza sektoreka, Espainiak Eurostati jakinarazten dizkion datuen arabera (azken urtea: {captacion_es[0]?.anio}). Ureztatzeko nekazaritza da, alde handiz, erabiltzaile nagusia; zentral elektrikoen hozte-ura ia osorik itzultzen da ibaira.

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
    yAxisTitle="hektometro kubiko urtean"
    title="Espainia: sektoreka hartutako ur geza"
    colorPalette={['#65a30d', '#0284c7', '#a16207', '#94a3b8', '#a855f7']}
/>

{captacion_es[0]?.anio}. urtean nekazaritzak hartutako uraren % {formatNumber(captacion_es[0]?.agricultura_pct, 0)} eraman zuen eta herri eta hirien horniduraak, % {formatNumber(captacion_es[0]?.abastecimiento_pct, 0)}: guztira, {formatNumber(captacion_es[0]?.total_m3_hab, 0)} m³ biztanleko eta urteko.

### Ur-estresa: Espainia Europaren aurrean

**Ur-ustiapenaren indizeak (WEI+)** kontsumitzen den ura alderatzen du ibaietan eta akuiferoetan urtero berritzen denarekin. % 20tik gora ur-estresaz hitz egiten da eta % 40tik gora, estres larriaz. Herrialde baten batez bestekoak asko ezkutatzen du: estresa arro batzuetan eta hilabete lehorretan pilatzen da.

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
    yAxisTitle="baliabide berriztagarrien %"
    title="Ur-ustiapenaren indizea (WEI+), herrialde bakoitzeko batez bestekoa"
>
    <ReferenceLine y=20 label="Ur-estresa" color="#f97316" />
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
    yAxisTitle="hornidurarako hartutako uraren %"
    title="Ur gezatua hiri-hornidurak, {agua_ccaa[0]?.anio}"
    colorPalette={['#0891b2']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

## Arazketa, bainurako urak eta babestutako guneak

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

Hiriko hondakin-uren **arazketa** derrigorrezkoa da EBn 1991tik (91/271/EEE Zuzentaraua). EBko Justizia Auzitegiak Espainia zigortu du zuzentarauak eskatzen duen bezala arazten ez zuten aglomerazioengatik (C-205/17 auzia, 2018, hertsatze-isunekin). {naturaleza_ult[0]?.anio_depuracion}. urtean biztanleriaren % {formatNumber(naturaleza_ult[0]?.depuracion_secundaria, 1)} gutxienez bigarren mailako tratamendua (biologikoa) duen araztegi bati konektatuta zegoen.

<DataTable data={naturaleza_ult} rows=all>
    <Column id=pais title="Herrialdea" />
    <Column id=depuracion_secundaria title="Bigarren mailako arazketa duen biztanleria (%)" fmt="num1" />
    <Column id=banos_costa title="Bikainak diren kostaldeko bainurako urak (%)" fmt="num1" />
    <Column id=banos_interior title="Bikainak diren barnealdeko bainurako urak (%)" fmt="num1" />
    <Column id=protegida_terrestre title="Lurreko azalera babestua (%)" fmt="num1" />
    <Column id=protegida_marina title="Itsasoko azalera babestua (%)" fmt="num1" />
    <Column id=nitratos title="Nitratoak lurpeko uretan (mg/l)" fmt="num1" />
</DataTable>

<p class="text-xs text-gray-500">Adierazle eta herrialde bakoitzaren datudun azken urtea: arazketa eta nitratoak, {naturaleza_ult[0]?.anio_depuracion} arte; bainurako urak, {naturaleza_ult[0]?.anio_banos}; babestutako guneak, {naturaleza_ult[0]?.anio_protegida}. Hutsune batek esan nahi du herrialdeak ez diola Eurostati jakinarazten. Edateko uraren muga 50 mg/l nitrato da.</p>

```sql banos_serie
SELECT anio, pais, banos_interior_excelente_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND banos_interior_excelente_pct IS NOT NULL
ORDER BY anio, pais
```

Espainiako hondartzek kalitate bikaineko ura dute ebaluatutako bainu-guneen % {formatNumber(naturaleza_ult[0]?.banos_costa, 0)}etan, baina ibai, laku eta urtegietan proportzioa % {formatNumber(naturaleza_ult[0]?.banos_interior, 0)}ra jaisten da, Europako batez bestekoaren azpitik.

<LineChart
    data={banos_serie}
    x=anio
    y=banos_interior_excelente_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="bainu-guneen %"
    title="Kalitate bikaineko barnealdeko bainu-guneak"
/>

```sql nitratos_serie
SELECT anio, pais, nitratos_mg_l
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND nitratos_mg_l IS NOT NULL
ORDER BY anio, pais
```

Ongarrien eta minden **nitratoek** akuiferoak kutsatzen dituzte. Espainiako lurpeko uretako batez besteko kontzentrazioa Eurostati informatzen dioten herrialdeetako altuenen artean dago.

<LineChart
    data={nitratos_serie}
    x=anio
    y=nitratos_mg_l
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="nitratoen mg/l"
    title="Nitratoak lurpeko uretan (kontrol-puntuen batez bestekoa)"
/>

Lotutakoak: [urtegiak](/eu/energia-clima/embalses), [airearen kalitatea](/eu/energia-clima/calidad-del-aire), [isurketak](/eu/energia-clima/emisiones) eta [suteak](/eu/energia-clima/incendios).

---

## Iturriak

- **Udal-hondakinak herrialdeka**: Eurostat, [env_wasmun](https://ec.europa.eu/eurostat/databrowser/view/env_wasmun/default/table) (sorrera eta tratamendua, kg biztanleko eta tonak, 1995etik). Birziklapen-tasa materialen birziklapena gehi konpostatzea eta digestioa da sortutakoaren gainean, [sdg_11_60](https://ec.europa.eu/eurostat/databrowser/view/sdg_11_60/default/table) adierazlearen antzera. Helburuak: [(EB) 2018/851 Zuzentaraua](https://eur-lex.europa.eu/eli/dir/2018/851/oj) eta [hondakinei buruzko 7/2022 Legea](https://www.boe.es/eli/es/l/2022/04/08/7/con) (% 55 2025ean, % 60 2030ean, % 65 2035ean); gehienez % 10 zabortegira 2035ean: [(EB) 2018/850 Zuzentaraua](https://eur-lex.europa.eu/eli/dir/2018/850/oj) eta [646/2020 Errege Dekretua](https://www.boe.es/eli/es/rd/2020/07/07/646/con).
- **Hondakinak erkidegoka**: INE, [Hondakinen bilketari eta tratamenduari buruzko estatistikak](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176844&menu=resultados&idp=1254735976612), [67547 taula](https://www.ine.es/jaxi/Tabla.htm?tpx=67547) (motaka eta erkidegoka bildutako tonak, 2010etik; Ceuta eta Melilla gabe). Kiloak biztanleko, urtarrilaren 1eko erroldarekin (INEk uztailaren 1eko biztanleria erabiltzen du; horregatik bere zifrak kilo gutxi batzuetan aldatzen dira). Guztizkoak ez ditu barne hartzen eraikuntza- eta eraispen-hondakinak eta «beste batzuk» kategoria, INEk egiten duen bezala.
- **Ontziak**: Eurostat, [cei_wm020](https://ec.europa.eu/eurostat/databrowser/view/cei_wm020/default/table) (birziklapen-tasa 2025eko helburuen metodoarekin) eta [env_waspac](https://ec.europa.eu/eurostat/databrowser/view/env_waspac/default/table) (biztanleko sortutako ontziak). Helburuak: [(EB) 2018/852 Zuzentaraua](https://eur-lex.europa.eu/eli/dir/2018/852/oj) eta [ontziei buruzko 1055/2022 Errege Dekretua](https://www.boe.es/eli/es/rd/2022/12/27/1055/con).
- **Hondakinak jardueraka**: Eurostat, [env_wasgen](https://ec.europa.eu/eurostat/databrowser/view/env_wasgen/default/table) (bi urtean behin). **Materialen erabilera zirkularra**: [env_ac_cur](https://ec.europa.eu/eurostat/databrowser/view/env_ac_cur/default/table).
- **Hiriko ura erkidegoka**: INE, [Uraren hornidurari eta saneamenduari buruzko estatistika](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176834&menu=resultados&idp=1254735976602), 2000-2024 serieak: [biztanleko adierazleak](https://www.ine.es/jaxi/Tabla.htm?tpx=53454), [kostu unitarioa](https://www.ine.es/jaxi/Tabla.htm?tpx=53456), [bolumenak erabiltzaileka](https://www.ine.es/jaxi/Tabla.htm?tpx=53448), [erregistratu gabeko ura](https://www.ine.es/jaxi/Tabla.htm?tpx=53447) eta [hartzea jatorriaren arabera](https://www.ine.es/jaxi/Tabla.htm?tpx=53445). Ceuta eta Melilla elkarrekin agertzen dira eta ez dira sartzen. Euro konstanteak INEren KPIarekin. **Etxearen batez besteko tamaina**: INE, Biztanleriaren Estatistika Jarraitua (2021etik).
- **Ur-hartzea sektoreka**: Eurostat, [env_wat_abs](https://ec.europa.eu/eurostat/databrowser/view/env_wat_abs/default/table) (Espainia, 2020 arte). **WEI+**: Eurostat eta Ingurumenaren Europako Agentzia, [sdg_06_60](https://ec.europa.eu/eurostat/databrowser/view/sdg_06_60/default/table).
- **Arazketa**: Eurostat, [env_ww_con](https://ec.europa.eu/eurostat/databrowser/view/env_ww_con/default/table). **Bainurako urak**: [sdg_14_40](https://ec.europa.eu/eurostat/databrowser/view/sdg_14_40/default/table) (Ingurumenaren Europako Agentziaren datuak). **Nitratoak**: [sdg_06_40](https://ec.europa.eu/eurostat/databrowser/view/sdg_06_40/default/table). **Babestutako guneak**: [env_bio4](https://ec.europa.eu/eurostat/databrowser/view/env_bio4/default/table). EBko Justizia Auzitegiaren 2018ko uztailaren 25eko epaia, [C-205/17 auzia](https://curia.europa.eu/juris/liste.jsf?num=C-205/17).
- **Lan propioa**: herrialde bakoitzaren atzerapen-urteak birziklapen- eta zabortegi-helburuekiko, erkidego bakoitzaren gaikako bilketaren erritmoa eta ihesetan galdutako ura etxe baliokidetan; metodoa, salbuespenak eta mugak `docs/elaboracion-propia/residuos.md` fitxategian.
- Lizentziak: Eurostat, berrerabilpen librea iturria aipatuta (CC BY 4.0); INE, berrerabilpen librea iturria aipatuta.

<LastRefreshed prefix="Datuen azken sinkronizazioa" />
