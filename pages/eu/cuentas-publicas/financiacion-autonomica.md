---
title: Autonomia-erkidegoen finantzaketa eta balantza fiskalak
description: "Autonomia-erkidego bakoitzak finantzaketa-sistematik zenbat jasotzen duen biztanle doituko eta inflazioa kenduta, funts bakoitzak zer jartzen duen, erkidegoen ordena nola aldatzen den, urteko konturako entregak, balantza fiskal ofizialak eta Euskadiren eta Nafarroaren kasua."
i18n_origen: dc2ecd455d69
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql fin
SELECT
    CAST(f.anio AS INTEGER) AS anio,
    f.cod_ccaa,
    f.ccaa,
    t.ruta,
    f.poblacion,
    poblacion_ajustada,
    poblacion_ajustada_pct,
    financiacion_total_meur,
    financiacion_homogenea_meur,
    financiacion_homogenea_eur_hab_aj_real,
    financiacion_homogenea_eur_hab_real,
    capacidad_tributaria_eur_hab_aj_real,
    fondo_garantia_eur_hab_aj_real,
    fondo_suficiencia_eur_hab_aj_real,
    competencias_no_homogeneas_eur_hab_aj_real,
    fondos_convergencia_eur_hab_aj_real,
    capacidad_fiscal_eur_hab_aj_real,
    diferencia_financiacion_capacidad_eur_hab_aj_real,
    indice_hab_ajustado,
    indice_hab,
    indice_capacidad_fiscal,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.financiacion_ccaa f
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = f.cod_ccaa
ORDER BY f.anio, f.cod_ccaa
```

```sql ult
SELECT * FROM ${fin} WHERE anio = (SELECT max(anio) FROM ${fin}) ORDER BY financiacion_homogenea_eur_hab_aj_real DESC
```

```sql media
SELECT
    anio,
    sum(financiacion_homogenea_eur_hab_aj_real * poblacion_ajustada) / sum(poblacion_ajustada) AS media_eur_hab_aj_real,
    sum(financiacion_total_meur) AS total_meur,
    any_value(anio_base) AS anio_base
FROM ${fin}
GROUP BY anio
ORDER BY anio
```

```sql brecha
SELECT
    CAST(anio AS INTEGER) AS anio,
    ccaa_max, max_eur_hab_aj_real, ccaa_min, min_eur_hab_aj_real,
    diferencia_eur_hab_aj_real, diferencia_pct, dispersion_indice,
    capacidad_ccaa_max, capacidad_ccaa_min, capacidad_diferencia_eur_hab_aj_real, capacidad_diferencia_pct,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.financiacion_brecha
ORDER BY anio
```

```sql brecha_lineas
SELECT anio, 'Al final del sistema (con todos los fondos)' AS serie, diferencia_eur_hab_aj_real AS diferencia FROM ${brecha}
UNION ALL
SELECT anio, 'Antes de transferencias (capacidad tributaria)', capacidad_diferencia_eur_hab_aj_real FROM ${brecha}
ORDER BY anio, serie
```

```sql hitos
SELECT
    (SELECT min(anio) FROM ${fin}) AS anio_ini,
    (SELECT max(anio) FROM ${fin}) AS anio_ult,
    (SELECT ccaa_max FROM ${brecha} ORDER BY anio DESC LIMIT 1) AS mejor,
    (SELECT indice_hab_ajustado FROM ${ult} ORDER BY indice_hab_ajustado DESC LIMIT 1) AS mejor_indice,
    (SELECT ccaa_min FROM ${brecha} ORDER BY anio DESC LIMIT 1) AS peor,
    (SELECT indice_hab_ajustado FROM ${ult} ORDER BY indice_hab_ajustado LIMIT 1) AS peor_indice,
    (SELECT financiacion_homogenea_eur_hab_aj_real FROM ${ult} ORDER BY indice_hab_ajustado LIMIT 1) AS peor_eur,
    (SELECT media_eur_hab_aj_real FROM ${media} ORDER BY anio DESC LIMIT 1) AS media_ult,
    (SELECT media_eur_hab_aj_real FROM ${media} ORDER BY anio LIMIT 1) AS media_ini,
    (SELECT total_meur FROM ${media} ORDER BY anio DESC LIMIT 1) AS total_ult,
    (SELECT diferencia_eur_hab_aj_real FROM ${brecha} ORDER BY anio DESC LIMIT 1) AS brecha_ult,
    (SELECT diferencia_pct FROM ${brecha} ORDER BY anio DESC LIMIT 1) AS brecha_pct_ult,
    (SELECT capacidad_diferencia_eur_hab_aj_real FROM ${brecha} ORDER BY anio DESC LIMIT 1) AS cap_brecha_ult,
    (SELECT max(diferencia_eur_hab_aj_real) FROM ${brecha}) AS brecha_max,
    (SELECT anio FROM ${brecha} ORDER BY diferencia_eur_hab_aj_real DESC LIMIT 1) AS brecha_max_anio,
    (SELECT min(diferencia_eur_hab_aj_real) FROM ${brecha}) AS brecha_min,
    (SELECT anio FROM ${brecha} ORDER BY diferencia_eur_hab_aj_real LIMIT 1) AS brecha_min_anio,
    (SELECT anio_base FROM ${fin} LIMIT 1) AS anio_base
```

```sql piezas
SELECT ccaa, 'Capacidad tributaria' AS pieza, 1 AS orden, capacidad_tributaria_eur_hab_aj_real AS eur FROM ${ult}
UNION ALL
SELECT ccaa, 'Fondo de Garantía', 2, fondo_garantia_eur_hab_aj_real FROM ${ult}
UNION ALL
SELECT ccaa, 'Fondo de Suficiencia (sin competencias no homogéneas)', 3, fondo_suficiencia_eur_hab_aj_real - competencias_no_homogeneas_eur_hab_aj_real FROM ${ult}
UNION ALL
SELECT ccaa, 'Fondos de convergencia', 4, fondos_convergencia_eur_hab_aj_real FROM ${ult}
ORDER BY orden, eur DESC
```

```sql etapas_ult
SELECT
    e1.ccaa,
    e1.puesto AS puesto_capacidad,
    e2.puesto AS puesto_garantia,
    e3.puesto AS puesto_suficiencia,
    e4.puesto AS puesto_final,
    e1.puesto - e4.puesto AS puestos_ganados,
    e1.indice AS indice_capacidad,
    e4.indice AS indice_final,
    e4.eur_hab_aj_real AS eur_final
FROM mother.financiacion_etapas e1
JOIN mother.financiacion_etapas e2 ON e2.anio = e1.anio AND e2.cod_ccaa = e1.cod_ccaa AND e2.etapa_orden = 2
JOIN mother.financiacion_etapas e3 ON e3.anio = e1.anio AND e3.cod_ccaa = e1.cod_ccaa AND e3.etapa_orden = 3
JOIN mother.financiacion_etapas e4 ON e4.anio = e1.anio AND e4.cod_ccaa = e1.cod_ccaa AND e4.etapa_orden = 4
WHERE e1.etapa_orden = 1 AND e1.anio = (SELECT max(anio) FROM mother.financiacion_etapas)
ORDER BY e4.puesto
```

```sql etapas_indice
SELECT ccaa, etapa, etapa_orden, indice
FROM mother.financiacion_etapas
WHERE anio = (SELECT max(anio) FROM mother.financiacion_etapas)
ORDER BY etapa_orden, ccaa
```

```sql etapas_extremos
SELECT
    (SELECT ccaa FROM ${etapas_ult} ORDER BY puestos_ganados DESC LIMIT 1) AS gana,
    (SELECT puestos_ganados FROM ${etapas_ult} ORDER BY puestos_ganados DESC LIMIT 1) AS gana_n,
    (SELECT ccaa FROM ${etapas_ult} ORDER BY puestos_ganados LIMIT 1) AS pierde,
    (SELECT -puestos_ganados FROM ${etapas_ult} ORDER BY puestos_ganados LIMIT 1) AS pierde_n,
    (SELECT ccaa FROM ${etapas_ult} ORDER BY puesto_capacidad LIMIT 1) AS cap_primera,
    (SELECT puesto_final FROM ${etapas_ult} ORDER BY puesto_capacidad LIMIT 1) AS cap_primera_final
```

```sql indices_serie
SELECT anio, ccaa, indice_hab_ajustado FROM ${fin} ORDER BY anio, ccaa
```

```sql lista_ccaa
SELECT DISTINCT cod_ccaa, ccaa FROM ${fin} ORDER BY ccaa
```

<Dropdown name=ccaa data={lista_ccaa} value=cod_ccaa label=ccaa title="Erkidegoa" defaultValue="10" />

```sql una_ccaa
SELECT anio, 'Esta comunidad' AS serie, financiacion_homogenea_eur_hab_aj_real AS eur FROM ${fin} WHERE cod_ccaa = '${inputs.ccaa.value}'
UNION ALL
SELECT anio, 'Media de las 15 comunidades', media_eur_hab_aj_real FROM ${media}
ORDER BY anio, serie
```

```sql una_ccaa_nombre
SELECT ccaa, indice_hab_ajustado, financiacion_homogenea_eur_hab_aj_real AS eur, anio
FROM ${fin} WHERE cod_ccaa = '${inputs.ccaa.value}' ORDER BY anio DESC LIMIT 1
```

```sql aporta
SELECT ccaa, 'Capacidad fiscal (lo que recaudan sus tributos cedidos)' AS serie, capacidad_fiscal_eur_hab_aj_real AS eur FROM ${ult}
UNION ALL
SELECT ccaa, 'Financiación recibida', financiacion_homogenea_eur_hab_aj_real FROM ${ult}
ORDER BY serie, eur DESC
```

```sql aporta_extremos
SELECT
    (SELECT ccaa FROM ${ult} ORDER BY diferencia_financiacion_capacidad_eur_hab_aj_real LIMIT 1) AS menos,
    (SELECT diferencia_financiacion_capacidad_eur_hab_aj_real FROM ${ult} ORDER BY diferencia_financiacion_capacidad_eur_hab_aj_real LIMIT 1) AS menos_eur,
    (SELECT ccaa FROM ${ult} ORDER BY diferencia_financiacion_capacidad_eur_hab_aj_real DESC LIMIT 1) AS mas,
    (SELECT diferencia_financiacion_capacidad_eur_hab_aj_real FROM ${ult} ORDER BY diferencia_financiacion_capacidad_eur_hab_aj_real DESC LIMIT 1) AS mas_eur,
    (SELECT count(*) FROM ${ult} WHERE diferencia_financiacion_capacidad_eur_hab_aj_real < 0) AS n_negativas
```

```sql entregas
SELECT
    CAST(anio AS INTEGER) AS anio,
    cod_ccaa,
    ccaa,
    total_meur,
    poblacion,
    total_eur_hab_real,
    impuestos_cedidos_eur_hab_real,
    fondo_garantia_eur_hab_real,
    fondo_suficiencia_eur_hab_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.financiacion_entregas_cuenta
ORDER BY anio, cod_ccaa
```

```sql entregas_ult
SELECT * FROM ${entregas} WHERE anio = (SELECT max(anio) FROM ${entregas}) ORDER BY total_eur_hab_real DESC
```

```sql entregas_serie
SELECT
    anio,
    sum(total_eur_hab_real * poblacion) / sum(poblacion) AS media_eur_hab_real,
    sum(total_meur) AS total_meur
FROM ${entregas}
GROUP BY anio
ORDER BY anio
```

```sql balanzas
SELECT
    CAST(anio AS INTEGER) AS anio,
    cod_ccaa,
    ccaa,
    saldo_meur,
    saldo_pct_pib,
    saldo_eur_hab,
    saldo_eur_hab_real,
    saldo_ingresos_eur_hab,
    saldo_gasto_eur_hab,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.financiacion_balanzas
ORDER BY anio, cod_ccaa
```

```sql balanzas_ult
SELECT * FROM ${balanzas} WHERE anio = (SELECT max(anio) FROM ${balanzas}) ORDER BY saldo_eur_hab_real
```

```sql balanzas_comp
SELECT ccaa, 'Por los impuestos que paga' AS componente, saldo_ingresos_eur_hab AS eur FROM ${balanzas_ult}
UNION ALL
SELECT ccaa, 'Por el gasto público que recibe', saldo_gasto_eur_hab FROM ${balanzas_ult}
ORDER BY componente, eur
```

```sql balanzas_serie
SELECT anio, ccaa, saldo_pct_pib FROM ${balanzas} ORDER BY anio, ccaa
```

```sql balanzas_hitos
SELECT
    (SELECT max(anio) FROM ${balanzas}) AS anio,
    (SELECT ccaa FROM ${balanzas_ult} ORDER BY saldo_eur_hab LIMIT 1) AS mas_aporta,
    (SELECT saldo_eur_hab FROM ${balanzas_ult} ORDER BY saldo_eur_hab LIMIT 1) AS mas_aporta_eur,
    (SELECT saldo_pct_pib FROM ${balanzas_ult} ORDER BY saldo_eur_hab LIMIT 1) AS mas_aporta_pib,
    (SELECT ccaa FROM ${balanzas_ult} ORDER BY saldo_eur_hab DESC LIMIT 1) AS mas_recibe,
    (SELECT saldo_eur_hab FROM ${balanzas_ult} ORDER BY saldo_eur_hab DESC LIMIT 1) AS mas_recibe_eur,
    (SELECT saldo_pct_pib FROM ${balanzas_ult} ORDER BY saldo_eur_hab DESC LIMIT 1) AS mas_recibe_pib,
    (SELECT count(*) FROM ${balanzas_ult} WHERE saldo_meur < 0) AS n_aportan,
    (SELECT saldo_eur_hab FROM ${balanzas_ult} WHERE cod_ccaa = '16') AS pv_eur
```

```sql forales
SELECT
    CAST(anio AS INTEGER) AS anio,
    cod_ccaa,
    ccaa,
    es_foral,
    CASE WHEN es_foral THEN 'Régimen foral' ELSE 'Régimen común' END AS regimen,
    cupo_aportacion_eur_hab,
    cupo_aportacion_eur_hab_real,
    financiacion_igual_esfuerzo_eur_hab,
    financiacion_igual_esfuerzo_eur_hab_real,
    financiacion_observada_eur_hab,
    indice_hab_ajustado_igual_esfuerzo,
    indice_hab_ajustado_observada,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.financiacion_homogenea_scpt
ORDER BY anio, cod_ccaa
```

```sql forales_ult
SELECT * FROM ${forales} WHERE anio = (SELECT max(anio) FROM ${forales}) ORDER BY indice_hab_ajustado_igual_esfuerzo DESC
```

```sql forales_cupo
SELECT anio, ccaa, -cupo_aportacion_eur_hab_real AS cupo_eur_hab_real FROM ${forales} WHERE es_foral ORDER BY anio, ccaa
```

```sql forales_hitos
SELECT
    (SELECT max(anio) FROM ${forales}) AS anio,
    (SELECT indice_hab_ajustado_igual_esfuerzo FROM ${forales_ult} WHERE cod_ccaa = '16') AS pv_indice,
    (SELECT indice_hab_ajustado_igual_esfuerzo FROM ${forales_ult} WHERE cod_ccaa = '15') AS na_indice,
    (SELECT -cupo_aportacion_eur_hab FROM ${forales_ult} WHERE cod_ccaa = '16') AS pv_cupo,
    (SELECT -cupo_aportacion_eur_hab FROM ${forales_ult} WHERE cod_ccaa = '15') AS na_aportacion
```

# 💶 Autonomia-erkidegoen finantzaketa eta balantza fiskalak

Autonomia-erkidegoek osasuna, hezkuntza eta gizarte-zerbitzuak kudeatzen dituzte, eta beren diru gehiena ez dute haiek erabakitzen: **autonomia-erkidegoen finantzaketa-sistematik** dator, zeinak lagatako zergak eta Estatuaren hainbat funts banatzen dituen. Orrialde honek erakusten du **erregimen erkideko** 15 erkidegoetako bakoitzak zenbat jasotzen duen (Euskadi eta Nafarroa izan ezik, beren zergak biltzen baitituzte eta Estatuari kupoa edo ekarpena ordaintzen baitiote) **biztanle doituko**: zerbitzuak ematea zenbat kostatzen den neurtzeko legeak erabiltzen duen biztanleria, adinaren, sakabanatzearen eta azaleraren arabera zuzendua. Zifrak **{hitos[0]?.anio_base}ko eurotan daude, inflazioa kenduta**.

<Grid cols=4>
    <KpiCard
        title="Batez besteko finantzaketa biztanle doituko"
        value={hitos[0]?.media_ult}
        formattedValue="{formatNumber(hitos[0]?.media_ult, 0)} €"
        period="{hitos[0]?.anio_ult}, azken likidazioa · {hitos[0]?.anio_base}ko euroak · guztira {formatNumber(hitos[0]?.total_ult / 1000, 1)} mila milioi"
        direction="positive-up"
        source="Ogasun Ministerioa"
        sparklineData={media.map(d => ({...d, y: d.media_eur_hab_aj_real}))}
    />
    <KpiCard
        title="Finantzaketa txarrena"
        value={hitos[0]?.peor_indice}
        formattedValue="{hitos[0]?.peor}"
        period="{hitos[0]?.anio_ult} · indizea {formatNumber(hitos[0]?.peor_indice, 1)} (batez bestekoa = 100) · {formatNumber(hitos[0]?.peor_eur, 0)} € biztanle doituko"
        source="Ogasun Ministerioa"
    />
    <KpiCard
        title="Onenaren eta txarrenaren arteko aldea"
        value={hitos[0]?.brecha_ult}
        formattedValue="{formatNumber(hitos[0]?.brecha_ult, 0)} €"
        period="{hitos[0]?.anio_ult} · biztanle doituko, {hitos[0]?.mejor} eta {hitos[0]?.peor} · egileen lana"
        direction="positive-down"
        source="Egileen lana, Ogasunaren datuekin"
        sparklineData={brecha.map(d => ({...d, y: d.diferencia_eur_hab_aj_real}))}
    />
    <KpiCard
        title="{entregas_ult[0]?.anio}ko konturako entregak"
        value={entregas_serie.slice(-1)[0]?.media_eur_hab_real}
        formattedValue="{formatNumber(entregas_serie.slice(-1)[0]?.media_eur_hab_real, 0)} € biztanleko"
        period="{formatNumber(entregas_serie.slice(-1)[0]?.total_meur / 1000, 1)} mila milioi aurreratuak 15 erkidegoei · {entregas_ult[0]?.anio_base}ko euroak"
        source="Ogasun Ministerioa"
        sparklineData={entregas_serie.map(d => ({...d, y: d.media_eur_hab_real}))}
    />
</Grid>

## Zein erkidegok jasotzen du gehien biztanle doituko?

{hitos[0]?.anio_ult}an, likidatutako azken urtean, finantzaketa onena izan zuen erkidegoa {hitos[0]?.mejor} izan zen, {formatNumber(hitos[0]?.mejor_indice, 1)} indizearekin (15en batez bestekoa = 100). Azken postuan: {hitos[0]?.peor}, {formatNumber(hitos[0]?.peor_indice, 1)}rekin. Batzuk berdinduta daudenean, Lehiakortasun Funtsak maila berera igotzen dituelako da. Zifra **eskumen homogeneoetarako finantzaketa** da: erkidego batzuek besteek ez dituzten zerbitzuengatik jasotzen dutena kentzen da (polizia autonomikoa, espetxeak, trafikoa), gauza bera gauza berarekin alderatzeko. Urte bakoitzeko likidazioa bi urte eta erdi geroago argitaratzen da.

<BarChart
    data={ult}
    x=ccaa
    y=financiacion_homogenea_eur_hab_aj_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#0f766e']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Finantzaketa biztanle doituko {hitos[0]?.anio_ult}an ({hitos[0]?.anio_base}ko euroak)"
/>

<MapaEspana
    data={ult}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod_ccaa"
    value="indice_hab_ajustado"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fef3c7', '#5eead4', '#0f766e']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Ogasun Ministerioa"
    title="Finantzaketa-indizea biztanle doituko, {hitos[0]?.anio_ult} (batez bestekoa = 100; Euskadi eta Nafarroa gabe)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'indice_hab_ajustado', title: 'Indizea (batez bestekoa = 100)', fmt: 'num1'},
        {id: 'financiacion_homogenea_eur_hab_aj_real', title: '€ biztanle doituko', fmt: '#,##0" €"'},
        {id: 'indice_hab', title: 'Indizea biztanleko, doitu gabe', fmt: 'num1'}
    ]}
/>

Biztanleko, doitu gabe, ordena pixka bat aldatzen da: adineko gehiago, azalera handiagoa edo biztanleria sakabanatuagoa duten erkidegoek erroldakoa baino biztanleria doitu handiagoa dute, eta hobeto ateratzen dira biztanleko biztanle doituko baino.

<DataTable data={ult} rows=all link=ruta>
    <Column id=ccaa title="Erkidegoa" />
    <Column id=financiacion_homogenea_eur_hab_aj_real title="€ biztanle doituko" fmt='#,##0' />
    <Column id=indice_hab_ajustado title="Indizea biztanle doituko" fmt='0.0' contentType=colorscale colorScale=positive />
    <Column id=financiacion_homogenea_eur_hab_real title="€ biztanleko" fmt='#,##0' />
    <Column id=indice_hab title="Indizea biztanleko" fmt='0.0' />
    <Column id=poblacion_ajustada_pct title="Biztanleria doitua / errolda (%)" fmt='0.0' />
    <Column id=financiacion_total_meur title="Guztira (milioi €)" fmt='#,##0' />
</DataTable>

## Nondik dator dirua?

Erkidego bakoitzak lau pieza jasotzen ditu. **Zerga-gaitasuna** lagatako zergak dira (PFEZaren eta BEZaren erdia, zerga berezien zati bat, Ondarea, Oinordetzak, Eskualdaketak...), Estatuko arauekin kalkulatuak, autonomia-gobernu bakoitzak onartutako igoera edo jaitsierarik gabe. **Berme Funtsak** berdintzen du: guztiek zerga horien % 75 jartzen dute, Estatuak zati bat gehitzen du, eta biztanleria doituaren arabera banatzen da; beraz, bilketa handiagoa duten erkidegoek negatiboa dute. **Nahikotasun Funtsak** 2009 aurretik bakoitzak jasotzen zuenarekiko aldea ixten du eta batzuek bakarrik dituzten eskumenak ordaintzen ditu. **Konbergentzia-funtsak** (Lehiakortasuna eta Lankidetza) gero gehitzen dira.

<BarChart
    data={piezas}
    x=ccaa
    y=eur
    series=pieza
    type=stacked
    swapXY=true
    yFmt='#,##0" €"'
    seriesColors={{'Capacidad tributaria': '#1d4ed8', 'Fondo de Garantía': '#0f766e', 'Fondo de Suficiencia (sin competencias no homogéneas)': '#f59e0b', 'Fondos de convergencia': '#a855f7'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Finantzaketaren piezak biztanle doituko, {hitos[0]?.anio_ult} ({hitos[0]?.anio_base}ko euroak)"
/>

Kanariak du zerga-gaitasun txikiena, IGIC eta bere zerga-erregimen propioaren baliabideak sistematik kanpo geratzen direlako; Berme Funts handiagoarekin konpentsatzen du.

## Nola aldatzen den ordena funts bakoitzarekin

**Egileen lana.** Erkidego bakoitzaren postua (1 = biztanle doituko gehien jasotzen duena) sistemaren piezak batu ahala, {hitos[0]?.anio_ult}an. {etapas_extremos[0]?.cap_primera} da lehena zerga-gaitasunean, eta {etapas_extremos[0]?.cap_primera_final}. postuan amaitzen du. {etapas_extremos[0]?.gana} da hasieratik amaierara postu gehien irabazten dituena ({etapas_extremos[0]?.gana_n}) eta {etapas_extremos[0]?.pierde} gehien galtzen dituena ({etapas_extremos[0]?.pierde_n}). Metodoa hemen dago: [docs/elaboracion-propia/financiacion.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/financiacion.md) (gaztelaniaz).

<DataTable data={etapas_ult} rows=all>
    <Column id=ccaa title="Erkidegoa" />
    <Column id=puesto_capacidad title="1. Zerga-gaitasuna" fmt='0' />
    <Column id=puesto_garantia title="2. + Berme Funtsa" fmt='0' />
    <Column id=puesto_suficiencia title="3. + Nahikotasun Funtsa" fmt='0' />
    <Column id=puesto_final title="4. + Konbergentzia (azkena)" fmt='0' />
    <Column id=puestos_ganados title="Irabazitako postuak" fmt='0' contentType=colorscale colorScale=positive />
    <Column id=indice_capacidad title="Hasierako indizea" fmt='0.0' />
    <Column id=indice_final title="Azken indizea" fmt='0.0' />
</DataTable>

<LineChart
    data={etapas_indice}
    x=etapa
    y=indice
    series=ccaa
    sort=false
    yFmt='0'
    yAxisTitle="indizea (batez bestekoa = 100)"
    startingAtZero={false}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Erkidego bakoitzaren indizea sistemaren etapa bakoitzean, {hitos[0]?.anio_ult}"
/>

## Finantzaketa onena eta txarrena dutenen arteko aldea

**Egileen lana.** Edozein transferentziaren aurretik, biztanle doituko zerga-gaitasun handiena eta txikiena zituzten erkidegoen artean {formatNumber(hitos[0]?.cap_brecha_ult, 0)} €-ko aldea zegoen {hitos[0]?.anio_ult}an. Sistemaren amaieran, finantzaketa onena eta txarrena dutenen artean {formatNumber(hitos[0]?.brecha_ult, 0)} € geratzen dira (% {formatNumber(hitos[0]?.brecha_pct_ult, 0)} gehiago). {hitos[0]?.anio_ini}tik, azken alde handiena {formatNumber(hitos[0]?.brecha_max, 0)} €-koa izan zen {hitos[0]?.brecha_max_anio}an eta txikiena {formatNumber(hitos[0]?.brecha_min, 0)} €-koa {hitos[0]?.brecha_min_anio}an, dena {hitos[0]?.anio_base}ko eurotan.

<LineChart
    data={brecha_lineas}
    x=anio
    y=diferencia
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanle doituko"
    seriesColors={{'Al final del sistema (con todos los fondos)': '#0f766e', 'Antes de transferencias (capacidad tributaria)': '#94a3b8'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Biztanle doituko gehien eta gutxien jasotzen duen erkidegoen arteko aldea ({hitos[0]?.anio_base}ko euroak)"
/>

<DataTable data={brecha} rows=all>
    <Column id=anio title="Urtea" fmt='0' />
    <Column id=ccaa_max title="Finantzaketa onena" />
    <Column id=max_eur_hab_aj_real title="€ biztanle doituko" fmt='#,##0' />
    <Column id=ccaa_min title="Finantzaketa txarrena" />
    <Column id=min_eur_hab_aj_real title="€ biztanle doituko" fmt='#,##0' />
    <Column id=diferencia_eur_hab_aj_real title="Aldea (€)" fmt='#,##0' />
    <Column id=diferencia_pct title="Aldea (%)" fmt='0.0' />
</DataTable>

## Erkidego bakoitzaren seriea

15 erkidegoen finantzaketa-indizea biztanle doituko {hitos[0]?.anio_ini}tik (urte bakoitzeko batez bestekoa = 100). 2009tik 2014ra arteko urteak Ogasunaren PDF tauletatik datoz, eta 2009 ereduaren trantsizio-urtea izan zen.

<LineChart
    data={indices_serie}
    x=anio
    y=indice_hab_ajustado
    series=ccaa
    xFmt='0'
    yFmt='0'
    yAxisTitle="indizea (batez bestekoa = 100)"
    startingAtZero={false}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Finantzaketa-indizea biztanle doituko (15en batez bestekoa = 100)"
/>

Aukeratu erkidego bat haren finantzaketa biztanle doituko batez bestekoarekin alderatuta ikusteko, autonomia-gobernuaren aldaketekin. {una_ccaa_nombre[0]?.anio}an, {una_ccaa_nombre[0]?.ccaa}k {formatNumber(una_ccaa_nombre[0]?.eur, 0)} € jaso zituen biztanle doituko, {formatNumber(una_ccaa_nombre[0]?.indice_hab_ajustado, 1)} indizea.

<LineChart
    data={una_ccaa}
    x=anio
    y=eur
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanle doituko"
    startingAtZero={false}
    seriesColors={{'Esta comunidad': '#0f766e', 'Media de las 15 comunidades': '#94a3b8'}}
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="{una_ccaa_nombre[0]?.ccaa}: finantzaketa biztanle doituko ({hitos[0]?.anio_base}ko euroak)"
/>

## Bere zergek biltzen dutena baino gehiago edo gutxiago jasotzen du?

**Gaitasun fiskala** erkidego bakoitzaren lagatako zergek Estatuko arauekin bilduko luketena da: sistemari ekartzen diona. Haren aurrean, azkenean jasotzen duen finantzaketa. Estatuak baliabide propioak jartzen ditu; horregatik, ia guztiek ekartzen dutena baino gehiago jasotzen dute. {hitos[0]?.anio_ult}an, {aporta_extremos[0]?.n_negativas}k gutxiago jaso zuten. Alde negatibo handiena {aporta_extremos[0]?.menos}rena da ({formatNumber(aporta_extremos[0]?.menos_eur, 0)} € biztanle doituko) eta positibo handiena {aporta_extremos[0]?.mas}rena ({formatNumber(aporta_extremos[0]?.mas_eur, 0)} €).

<BarChart
    data={aporta}
    x=ccaa
    y=eur
    series=serie
    type=grouped
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{'Capacidad fiscal (lo que recaudan sus tributos cedidos)': '#94a3b8', 'Financiación recibida': '#0f766e'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Gaitasun fiskala eta finantzaketa biztanle doituko, {hitos[0]?.anio_ult} ({hitos[0]?.anio_base}ko euroak)"
/>

## {entregas_ult[0]?.anio}ko konturako entregak

Likidazioa iritsi bitartean, Estatuak hilero **konturako entrega** bat aurreratzen die erkidegoei, bilketa-aurreikuspenekin kalkulatua; bi urte geroago aldea likidatzen da. {entregas_ult[0]?.anio}rako {formatNumber(entregas_serie.slice(-1)[0]?.total_meur / 1000, 1)} mila milioi euro dira, batez beste {formatNumber(entregas_serie.slice(-1)[0]?.media_eur_hab_real, 0)} € biztanleko. Erroldako biztanleko, doitu gabe. Ez dira aurreko ataletako finantzaketarekin alderatzen: konturako entregek likidatzen diren zergak (PFEZ, BEZ eta zerga bereziak) eta Berme eta Nahikotasun funtsak bakarrik hartzen dituzte, erkidego bakoitzak zuzenean kobratzen dituen zergak eta konbergentzia-funtsak gabe.

<BarChart
    data={entregas_ult}
    x=ccaa
    y=total_eur_hab_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="{entregas_ult[0]?.anio}ko konturako entregak biztanleko ({entregas_ult[0]?.anio_base}ko euroak)"
/>

<BarChart
    data={entregas_serie}
    x=anio
    y=media_eur_hab_real
    xFmt='0'
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8']}
    title="Konturako entregak biztanleko, 15 erkidegoen batez bestekoa ({entregas_ult[0]?.anio_base}ko euroak)"
/>

## Balantza fiskalak: erkidego bakoitzak ekartzen eta jasotzen duena

Balantza fiskalek administrazio guztientzat batera (Estatua, Gizarte Segurantza, erkidegoak, udalak eta Europar Batasuna) neurtzen dute erkidego bakoitzeko egoiliarrek zergetan zer ordaintzen duten eta gastu publikoan zer jasotzen duten. Ofizial bakarrak Ogasun Ministerioaren **Lurraldekako Kontu Publikoen Sistemarenak** (SCPT) dira, **2011tik 2014ra** bakarrik argitaratuak, **karga-onura** ikuspegiarekin (Ministerioak ez du diru-fluxuarena kalkulatzen). Saldoa **erlatiboa** da: erkidego bakoitza Espainiako batez bestekoarekin alderatzen du, beraz, Estatuaren defizitak ez du kontatzen eta batura zero da. Positiboa: batez bestekoak baino gehiago jasotzen du; negatiboa: gehiago ekartzen du.

{balanzas_hitos[0]?.anio}an, {balanzas_hitos[0]?.n_aportan} erkidegok jasotzen zutena baino gehiago ekartzen zuten. Gehien ekartzen zuena, {balanzas_hitos[0]?.mas_aporta}: {formatNumber(balanzas_hitos[0]?.mas_aporta_eur, 0)} € biztanleko, bere BPGaren % {formatNumber(balanzas_hitos[0]?.mas_aporta_pib, 1)}. Gehien jasotzen zuena, {balanzas_hitos[0]?.mas_recibe}: {formatNumber(balanzas_hitos[0]?.mas_recibe_eur, 0)} € biztanleko (BPGaren % {formatNumber(balanzas_hitos[0]?.mas_recibe_pib, 1)}). Euskadik, errenta handia izan arren, saldo positiboa zuen ({formatNumber(balanzas_hitos[0]?.pv_eur, 0)} € biztanleko).

<BarChart
    data={balanzas_ult}
    x=ccaa
    y=saldo_eur_hab_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Saldo fiskal erlatiboa biztanleko {balanzas_hitos[0]?.anio}an ({balanzas_ult[0]?.anio_base}ko euroak; positiboa = ekartzen duena baino gehiago jasotzen du)"
/>

<BarChart
    data={balanzas_comp}
    x=ccaa
    y=eur
    series=componente
    type=stacked
    swapXY=true
    yFmt='#,##0" €"'
    seriesColors={{'Por los impuestos que paga': '#94a3b8', 'Por el gasto público que recibe': '#0f766e'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Nondik datorren erkidego bakoitzaren saldoa {balanzas_hitos[0]?.anio}an (euro korronteak biztanleko)"
/>

<LineChart
    data={balanzas_serie}
    x=anio
    y=saldo_pct_pib
    series=ccaa
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="eskualdeko BPGaren %"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Saldo fiskal erlatiboa erkidego bakoitzaren BPGaren %tan, 2011-2014"
/>

## Euskadi eta Nafarroa

Foru-erkidegoek ia zerga guztiak biltzen dituzte beren lurraldean, eta Estatuari **kupoa** (Euskadi) edo **ekarpena** (Nafarroa) ordaintzen diote Estatuak han ematen dituen zerbitzuengatik. Ogasunak ez du ordainketa horien urteko seriea argitaratzen biztanleko; gainerakoekin dagoen konparazio ofizial bakarra Lurraldekako Kontu Publikoen Sistemarena da, kupoa kentzen baitu eta eskumenak homogeneizatzen baititu. {forales_hitos[0]?.anio}an, Euskadik {formatNumber(forales_hitos[0]?.pv_indice, 0)}ko finantzaketa-indizea zuen biztanle doituko, ahalegin fiskal berdinarekin, eta Nafarroak {formatNumber(forales_hitos[0]?.na_indice, 0)}koa, erregimen erkidearen batez bestekoa 100 izanik. Euskal kupoa {formatNumber(forales_hitos[0]?.pv_cupo, 0)} €-koa zen biztanleko eta Nafarroako ekarpena {formatNumber(forales_hitos[0]?.na_aportacion, 0)} €-koa.

<BarChart
    data={forales_ult}
    x=ccaa
    y=indice_hab_ajustado_igual_esfuerzo
    series=regimen
    swapXY=true
    sort=false
    yFmt='0'
    seriesColors={{'Régimen foral': '#b91c1c', 'Régimen común': '#94a3b8'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Finantzaketa-indizea biztanle doituko, {forales_hitos[0]?.anio} (erregimen erkidea = 100), lurraldekako kontuen arabera"
/>

<BarChart
    data={forales_cupo}
    x=anio
    y=cupo_eur_hab_real
    series=ccaa
    type=grouped
    xFmt='0'
    yFmt='#,##0" €"'
    colorPalette={['#b91c1c', '#f59e0b']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Kupoa eta ekarpena Estatuari biztanleko ({forales[0]?.anio_base}ko euroak); datu ofiziala duten urteak"
/>

SCPTren zifra hauek kutxa-irizpidea erabiltzen dute eta ez dituzte xedatutako tasak barne hartzen; beraz, ez datoz guztiz bat aurreko ataletako sistemaren likidazioarekin. 2013 ez da erakusten, urte horretako grafiko bat bakarrik argitaratu zelako.

Erkidego bakoitzaren kontuei buruz gehiago: [Gastuak](/eu/cuentas-publicas/gastos) eta [Diru-sarrerak](/eu/cuentas-publicas/ingresos).

---

**Iturriak:** [Ogasun Ministerioa, autonomia-erkidegoen behin betiko finantzaketari buruzko txostenak](https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas2.aspx) (likidazioaren taulak, Excel 2015etik eta PDF 2009tik 2014ra: biztanleria doitua, zerga-baliabideak termino normatiboetan, Berme Funtsa, Nahikotasun Funtsa, konbergentzia-funtsak, eskumen ez-homogeneoak eta gaitasun fiskala); [Ogasun Ministerioa, konturako entregak](https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas1.aspx) (2020tik; aurtengoa azken eguneratzearekin); Ogasun Ministerioa, Lurraldekako Kontu Publikoen Sistema: [2011](https://www.hacienda.gob.es/CDI/Cuentas%20Territorializadas/SCPT%202011%20Informe.pdf), [2012](https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/scpt%202012%20informe.pdf), [2013 (aurkezpena)](https://www.hacienda.gob.es/CDI/Cuentas%20Territorializadas/Presentaci%C3%B3n%20SCPT%202013.pdf) eta [2014](https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/informe_ministerio_scpt_2014.pdf)ko txostenak; [INE, udal-errolda](https://www.ine.es/jaxiT3/Tabla.htm?t=2853) konturako entregak biztanleko kalkulatzeko. Euroak INEren KPI orokorrarekin deflaktatuak. **Egileen lana:** sistemaren etapak eta finantzaketa onena eta txarrena dutenen arteko aldea ([metodoa](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/financiacion.md)). Euskadi, Nafarroa, Ceuta eta Melilla ez daude sistemaren likidazioan; Ceuta eta Melilla balantzetan ere ez, SCPTk batera ematen dituelako.
