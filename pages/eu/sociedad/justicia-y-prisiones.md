---
title: Justizia, polizia eta espetxeak
description: "Epaitegietan sartzen eta zain geratzen diren gaiak, jurisdikzio eta erkidego bakoitzeko itxaron-hilabeteak, biztanleko epaile eta poliziak, 100.000 biztanleko presoak 1993tik eta ordena publikoko gastua, Europarekin alderatuta."
i18n_origen: c7285687aaa0
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../../../src/lib/utils.js';
</script>

```sql asuntos_es
SELECT anio, jurisdiccion, ingresados, resueltos, en_tramite, poblacion,
       ingresados_por_1000_hab, en_tramite_por_1000_hab, 1000.0 * resueltos / poblacion AS resueltos_por_1000_hab,
       tasa_resolucion, tasa_pendencia, tasa_congestion, meses_espera
FROM mother.justicia_asuntos
WHERE nivel = 'pais'
ORDER BY anio
```

```sql asuntos_total
SELECT * FROM ${asuntos_es} WHERE jurisdiccion = 'Total' ORDER BY anio
```

```sql resumen
SELECT
    u.anio,
    u.ingresados, u.ingresados_por_1000_hab, u.en_tramite, u.en_tramite_por_1000_hab, u.meses_espera, u.tasa_resolucion,
    p.ingresados_por_1000_hab AS lit_previo, p.meses_espera AS meses_previo,
    d.en_tramite AS tramite_2015, d.meses_espera AS meses_2015,
    100.0 * (u.en_tramite / d.en_tramite - 1) AS tramite_var_2015
FROM ${asuntos_total} u
LEFT JOIN ${asuntos_total} p ON p.anio = u.anio - 1
LEFT JOIN ${asuntos_total} d ON d.anio = 2015
WHERE u.anio = (SELECT max(anio) FROM ${asuntos_total})
```

```sql presos_es
SELECT anio, presos, presos_por_100k_hab, ocupacion_pct, presos_extranjeros_pct, presos_mujeres_pct,
       policias_por_100k_hab, jueces_por_100k_hab
FROM mother.justicia_europa
WHERE cod_pais = 'ES'
ORDER BY anio
```

```sql presos_ult
SELECT
    e.anio, e.presos, e.presos_por_100k_hab,
    (SELECT median(presos_por_100k_hab) FROM mother.justicia_europa x WHERE x.es_ue AND x.anio = e.anio) AS mediana_ue,
    (SELECT presos_por_100k_hab FROM mother.justicia_europa x WHERE x.cod_pais = 'ES' AND x.anio = 2009) AS presos_2009
FROM mother.justicia_europa e
WHERE e.cod_pais = 'ES' AND e.presos_por_100k_hab IS NOT NULL
ORDER BY e.anio DESC
LIMIT 1
```

```sql gasto_es
SELECT anio, gasto_eur_hab_real, gasto_eur_hab, gasto_pib_pct, anio_base
FROM mother.justicia_gasto_europa
WHERE cod_pais = 'ES' AND cofog = 'GF03' AND gasto_eur_hab_real IS NOT NULL
ORDER BY anio
```

```sql gasto_ult
SELECT
    e.anio, e.gasto_eur_hab_real, e.gasto_eur_hab, e.gasto_pib_pct, e.anio_base,
    u.gasto_eur_hab_real AS ue_eur_hab_real, u.gasto_pib_pct AS ue_pib_pct
FROM ${gasto_es} e
LEFT JOIN mother.justicia_gasto_europa u ON u.cod_pais = 'EU27_2020' AND u.cofog = 'GF03' AND u.anio = e.anio
ORDER BY e.anio DESC
LIMIT 1
```

# ⚖️ Justizia, polizia eta espetxeak

Zenbat gai iristen diren epaitegietara eta zenbat geratzen diren zain, zenbat behar den erkidego bakoitzean ebazteko, zenbat epaile eta polizia dauden biztanleko, zenbat pertsona dauden espetxean eta zenbat kostatzen den hori guztia, Europarekin alderatuta. Poliziak ezagutzen dituen delituak eta kondenatuak [Kriminalitatea](/eu/sociedad/criminalidad) orrian daude.

<Grid cols=4>
    <KpiCard
        title="Gai berriak epaitegietan"
        value={resumen[0]?.ingresados_por_1000_hab}
        formattedValue="{formatNumber(resumen[0]?.ingresados_por_1000_hab, 0)} 1.000 biz. bakoitzeko"
        period="{formatCompact(resumen[0]?.ingresados, 2)} gai {resumen[0]?.anio}an"
        change={resumen[0]?.lit_previo ? (100 * (resumen[0].ingresados_por_1000_hab / resumen[0].lit_previo - 1)).toFixed(1) : null}
        changeUnit=" %"
        changePeriod="aurreko urtearekiko"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.ingresados_por_1000_hab}))}
    />
    <KpiCard
        title="Gai zain daudenak"
        value={resumen[0]?.en_tramite_por_1000_hab}
        formattedValue="{formatNumber(resumen[0]?.en_tramite_por_1000_hab, 0)} 1.000 biz. bakoitzeko"
        period="{formatCompact(resumen[0]?.en_tramite, 2)} izapidetzen {resumen[0]?.anio} amaieran"
        change={resumen[0]?.tramite_var_2015 != null ? resumen[0].tramite_var_2015.toFixed(0) : null}
        changeUnit=" %"
        changePeriod="vs. 2015"
        direction="positive-down"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.en_tramite_por_1000_hab}))}
    />
    <KpiCard
        title="Itxaron estimatua"
        value={resumen[0]?.meses_espera}
        formattedValue="{formatNumber(resumen[0]?.meses_espera, 1)} hilabete"
        period="zain dagoena {resumen[0]?.anio}ko ebazpen-erritmoan · lan propioa"
        direction="positive-down"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.meses_espera}))}
    />
    <KpiCard
        title="Presoak"
        value={presos_ult[0]?.presos_por_100k_hab}
        formattedValue="{formatNumber(presos_ult[0]?.presos_por_100k_hab, 0)} 100.000 biz. bakoitzeko"
        period="{formatNumber(presos_ult[0]?.presos, 0)} {presos_ult[0]?.anio}an · EBko mediana: {formatNumber(presos_ult[0]?.mediana_ue, 0)}"
        source="Eurostat"
        sparklineData={presos_es.filter(d => d.presos_por_100k_hab != null).map(d => ({...d, y: d.presos_por_100k_hab}))}
    />
</Grid>

<p class="text-xs text-gray-500">Epaitegi eta auzitegi guztietako gaiak, organo zentralak izan ezik (Auzitegi Gorena, Auzitegi Nazionala...). Itxaron estimatuak urte amaierako gai zain daudenak urtean ebatzitakoekin zatitzen ditu eta hilabetetara pasatzen du: SpainFactsen kalkulua da, ez iraupen ofiziala, beherago alderatzen dena. Presoak: espetxe guztiak, baita Kataluniak eta Euskadik kudeatzen dituztenak ere.</p>

## Epaitegiak gai dira?

```sql flujos
SELECT anio, 'Ingresados' AS serie, ingresados_por_1000_hab AS por_1000 FROM ${asuntos_total}
UNION ALL
SELECT anio, 'Resueltos', resueltos_por_1000_hab FROM ${asuntos_total}
UNION ALL
SELECT anio, 'Pendientes al final del año', en_tramite_por_1000_hab FROM ${asuntos_total}
ORDER BY anio, serie
```

{resumen[0]?.anio}an {formatNumber(resumen[0]?.ingresados_por_1000_hab, 0)} gai sartu ziren epaitegietan 1.000 biztanleko, eta sartutako 100 bakoitzeko {formatNumber(resumen[0]?.tasa_resolucion / 0.01, 0)} ebatzi ziren. Urtea amaitzean {formatCompact(resumen[0]?.en_tramite, 2)} zeuden zain, 2015ean baino % {formatNumber(resumen[0]?.tramite_var_2015, 0)} gehiago. Urte horretako erritmoan, epaitegiek {formatNumber(resumen[0]?.meses_espera, 1)} hilabete beharko lituzkete zain dutena ebazteko; 2015ean, {formatNumber(resumen[0]?.meses_2015, 1)}.

<LineChart
    data={flujos}
    x=anio
    y=por_1000
    series=serie
    xFmt="####"
    yFmt=num0
    yAxisTitle="gaiak 1.000 biztanleko"
    seriesColors={{'Ingresados': '#1d4ed8', 'Resueltos': '#0f766e', 'Pendientes al final del año': '#b91c1c'}}
    title="Sartutako, ebatzitako eta zain dauden gaiak 1.000 biztanleko, jurisdikzio guztiak"
/>

```sql espera_jur
SELECT anio, jurisdiccion, meses_espera
FROM ${asuntos_es}
WHERE jurisdiccion <> 'Total'
ORDER BY anio, jurisdiccion
```

<LineChart
    data={espera_jur}
    x=anio
    y=meses_espera
    series=jurisdiccion
    xFmt="####"
    yFmt=num1
    yMin=0
    yAxisTitle="hilabeteak"
    colorPalette={['#1d4ed8', '#7c3aed', '#b91c1c', '#0f766e']}
    title="Itxaron estimatua jurisdikzioka: zain dagoena urte bakoitzeko erritmoan ebazteko hilabeteak (lan propioa)"
/>

<p class="text-xs text-gray-500">Zigor-jurisdikzioak azkar ebazten du, bere gai gehienak laster artxibatzen diren instrukzio-epaitegien eginbideak direlako; 2015ean Zigor Kodeko faltak kendu ziren eta asko jaitsi zen zigor-gaien kopurua. Lan-arloa (kaleratzeak, kopuru-erreklamazioak, Gizarte Segurantza) eta administrazioarekiko auzibidea (Administrazioarekiko auziak) dira gehien luzatzen direnak.</p>

```sql tasas_jur
SELECT jurisdiccion, ingresados_por_1000_hab, tasa_resolucion, tasa_pendencia, tasa_congestion, meses_espera, en_tramite
FROM ${asuntos_es}
WHERE anio = (SELECT max(anio) FROM ${asuntos_es})
ORDER BY CASE jurisdiccion WHEN 'Total' THEN 9 ELSE 1 END, jurisdiccion
```

<DataTable data={tasas_jur} rows=all>
    <Column id=jurisdiccion title="Jurisdikzioa" />
    <Column id=ingresados_por_1000_hab title="Sartuak 1.000 biz. bakoitzeko" fmt=num1 />
    <Column id=en_tramite title="Zain urte amaieran" fmt=num0 />
    <Column id=tasa_resolucion title="Ebazpen-tasa" fmt=num2 />
    <Column id=tasa_pendencia title="Zain-tasa" fmt=num2 />
    <Column id=tasa_congestion title="Kongestio-tasa" fmt=num2 />
    <Column id=meses_espera title="Itxaron estimatua (hilabete)" fmt=num1 contentType=bar barColor="#fecaca" />
</DataTable>

<p class="text-xs text-gray-500">CGPJren adierazleak, {resumen[0]?.anio}. Ebazpen-tasa: ebatziak zati sartuak (1etik gora, sartzen dena baino gehiago ebazten da eta pila jaisten da). Zain-tasa: urte amaieran zain daudenak zati ebatziak. Kongestio-tasa: hasieran zain zeudenak gehi sartuak, zati ebatziak.</p>

## Non itxaroten da gehiago?

```sql jurisdicciones
SELECT jurisdiccion, CASE jurisdiccion WHEN 'Total' THEN 0 WHEN 'Civil' THEN 1 WHEN 'Penal' THEN 2 WHEN 'Contencioso-administrativa' THEN 3 ELSE 4 END AS orden
FROM (SELECT DISTINCT jurisdiccion FROM mother.justicia_asuntos)
ORDER BY orden
```

<Dropdown data={jurisdicciones} name=jur value=jurisdiccion order=orden title="Jurisdikzioa" defaultValue="Total" />

```sql ccaa_espera
SELECT a.cod, a.nombre AS comunidad, t.ruta, a.anio, a.meses_espera, a.ingresados_por_1000_hab, a.en_tramite_por_1000_hab,
       a.tasa_resolucion, a.tasa_congestion, a.en_tramite
FROM mother.justicia_asuntos a
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = a.cod
WHERE a.nivel = 'ccaa' AND a.jurisdiccion = '${inputs.jur.value}'
  AND a.anio = (SELECT max(anio) FROM mother.justicia_asuntos)
ORDER BY a.meses_espera DESC
```

```sql ccaa_extremos
SELECT
    (SELECT comunidad FROM ${ccaa_espera} ORDER BY meses_espera DESC LIMIT 1) AS max_nombre,
    (SELECT meses_espera FROM ${ccaa_espera} ORDER BY meses_espera DESC LIMIT 1) AS max_meses,
    (SELECT comunidad FROM ${ccaa_espera} ORDER BY meses_espera LIMIT 1) AS min_nombre,
    (SELECT meses_espera FROM ${ccaa_espera} ORDER BY meses_espera LIMIT 1) AS min_meses,
    (SELECT max(anio) FROM ${ccaa_espera}) AS anio
```

{ccaa_extremos[0]?.anio}an aukeratutako jurisdikzioan ({inputs.jur.value}) zain zegoenarekin eta ebatzitakoarekin, itxaron estimatu luzeena {ccaa_extremos[0]?.max_nombre}koa da ({formatNumber(ccaa_extremos[0]?.max_meses, 1)} hilabete) eta laburrena {ccaa_extremos[0]?.min_nombre}koa ({formatNumber(ccaa_extremos[0]?.min_meses, 1)} hilabete).

<MapaEspana
    data={ccaa_espera}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="meses_espera"
    valueFmt="num1"
    link="ruta"
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: CGPJ"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'meses_espera', title: 'Itxaron estimatua (hilabete)', fmt: 'num1'},
        {id: 'ingresados_por_1000_hab', title: 'Sartuak 1.000 biz. bakoitzeko', fmt: 'num1'},
        {id: 'en_tramite', title: 'Zain', fmt: 'num0'}
    ]}
/>

<DataTable data={ccaa_espera} rows=all link=ruta showLinkCol=false>
    <Column id=comunidad title="Erkidegoa (AJN)" />
    <Column id=meses_espera title="Itxaron estimatua (hilabete)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=ingresados_por_1000_hab title="Sartuak 1.000 biz. bakoitzeko" fmt=num1 />
    <Column id=en_tramite_por_1000_hab title="Zain 1.000 biz. bakoitzeko" fmt=num1 />
    <Column id=tasa_resolucion title="Ebazpen-tasa" fmt=num2 />
    <Column id=tasa_congestion title="Kongestio-tasa" fmt=num2 />
</DataTable>

```sql ccaa_serie
SELECT anio, nombre AS comunidad, meses_espera
FROM mother.justicia_asuntos
WHERE nivel = 'ccaa' AND jurisdiccion = '${inputs.jur.value}'
ORDER BY anio
```

<LineChart
    data={ccaa_serie}
    x=anio
    y=meses_espera
    series=comunidad
    xFmt="####"
    yFmt=num1
    yMin=0
    yAxisTitle="hilabeteak"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Itxaron estimatua erkidegoka 2001etik ({inputs.jur.value}, lan propioa)"
/>

<p class="text-xs text-gray-500">Erkidego bakoitza bere Justizia Auzitegi Nagusiaren lurraldea da; Andaluziakoak Ceuta eta Melilla barne hartzen ditu, eta haien biztanleria batzen da. Itxarona zain dagoen lan guztiaren batez bestekoa da: kaleratze premiazko bat auzi arrunt bat baino lehenago ebazten da, eta gai zahar trabatu asko dituen epaitegi batek batez bestekoa luzatzen du.</p>

### Iraupen ofiziala: amaitutako gaiek behar izan zutena

```sql organos
SELECT DISTINCT organo, CASE WHEN organo = 'Juzgados de lo social' THEN 0 ELSE 1 END AS orden
FROM mother.justicia_duraciones
ORDER BY orden, organo
```

```sql duraciones_es
SELECT organo, meses, anio
FROM mother.justicia_duraciones
WHERE cod = '00' AND anio = (SELECT max(anio) FROM mother.justicia_duraciones)
ORDER BY meses DESC
```

```sql contraste
SELECT
    max(d.anio) AS anio,
    max(d.meses) FILTER (WHERE d.organo = 'Juzgados de lo social') AS social_oficial,
    max(a.meses_espera) FILTER (WHERE a.jurisdiccion = 'Social') AS social_propia,
    max(d.meses) FILTER (WHERE d.organo = 'Primera instancia (civil)') AS civil_oficial,
    max(a.meses_espera) FILTER (WHERE a.jurisdiccion = 'Civil') AS civil_propia,
    max(d.meses) FILTER (WHERE d.organo = 'Juzgados de lo contencioso-administrativo') AS conten_oficial,
    max(a.meses_espera) FILTER (WHERE a.jurisdiccion = 'Contencioso-administrativa') AS conten_propia
FROM mother.justicia_duraciones d
JOIN mother.justicia_asuntos a ON a.nivel = 'pais' AND a.anio = d.anio
WHERE d.cod = '00' AND d.anio = (SELECT max(anio) FROM mother.justicia_duraciones)
```

CGPJk ere kalkulatzen du, batez beste, zenbat iraun zuten urte bakoitzean epaitegi mota bakoitzean amaitutako gaiek. {contraste[0]?.anio}an {formatNumber(contraste[0]?.social_oficial, 1)} hilabete izan ziren lan-arloko epaitegietan (lan-jurisdikzio osorako estimazio propioak {formatNumber(contraste[0]?.social_propia, 1)} ematen du), {formatNumber(contraste[0]?.civil_oficial, 1)} lehen auzialdi zibilean ({formatNumber(contraste[0]?.civil_propia, 1)} jurisdikzio zibil osorako) eta {formatNumber(contraste[0]?.conten_oficial, 1)} administrazioarekiko auzien epaitegietan ({formatNumber(contraste[0]?.conten_propia, 1)}). Bi zifrek gauza desberdinak neurtzen dituzte: ofizialak, amaitu denak behar izan zuena; propioak, zain dagoenak irteteko beharko lukeena.

<BarChart
    data={duraciones_es}
    x=organo
    y=meses
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#1d4ed8"
    yAxisTitle="hilabeteak"
    title="{duraciones_es[0]?.anio}an amaitutako gaien batez besteko iraupen estimatua, organo motaren arabera (Espainia)"
/>

<Dropdown data={organos} name=organo value=organo order=orden title="Organo mota" defaultValue="Juzgados de lo social" />

```sql duracion_ccaa
SELECT nombre AS comunidad, meses, anio
FROM mother.justicia_duraciones
WHERE organo = '${inputs.organo.value}' AND anio = (SELECT max(anio) FROM mother.justicia_duraciones)
ORDER BY meses DESC
```

```sql duracion_serie
SELECT anio, nombre, meses
FROM mother.justicia_duraciones
WHERE organo = '${inputs.organo.value}' AND cod IN ('00', '13', '09', '01', '14', '10')
ORDER BY anio
```

<BarChart
    data={duracion_ccaa}
    x=comunidad
    y=meses
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#7c3aed"
    yAxisTitle="hilabeteak"
    title="{inputs.organo.value}: batez besteko iraupen estimatua erkidegoka, {duracion_ccaa[0]?.anio}"
/>

<LineChart
    data={duracion_serie}
    x=anio
    y=meses
    series=nombre
    xFmt="####"
    yFmt=num1
    yMin=0
    yAxisTitle="hilabeteak"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="{inputs.organo.value}: batez besteko iraupen estimatua 2002tik Espainian eta erkidego batzuetan"
/>

## Zenbat auzi biztanleko

```sql provincias
SELECT a.cod AS cod_prov, a.nombre AS provincia, t.ruta, a.anio, a.ingresados_por_1000_hab, a.meses_espera, a.ingresados
FROM mother.justicia_asuntos a
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = a.cod
WHERE a.nivel = 'provincia' AND a.jurisdiccion = 'Total'
  AND a.anio = (SELECT max(anio) FROM mother.justicia_asuntos WHERE nivel = 'provincia')
ORDER BY a.ingresados_por_1000_hab DESC
```

```sql provincias_extremos
SELECT
    (SELECT provincia FROM ${provincias} ORDER BY ingresados_por_1000_hab DESC LIMIT 1) AS max_nombre,
    (SELECT ingresados_por_1000_hab FROM ${provincias} ORDER BY ingresados_por_1000_hab DESC LIMIT 1) AS max_valor,
    (SELECT provincia FROM ${provincias} ORDER BY ingresados_por_1000_hab LIMIT 1) AS min_nombre,
    (SELECT ingresados_por_1000_hab FROM ${provincias} ORDER BY ingresados_por_1000_hab LIMIT 1) AS min_valor,
    (SELECT max(anio) FROM ${provincias}) AS anio
```

Auzi-tasa (1.000 biztanleko epaitegietara sartzen diren gaiak) {provincias_extremos[0]?.anio}an {formatNumber(provincias_extremos[0]?.max_valor, 0)} izan zen {provincias_extremos[0]?.max_nombre}n eta {formatNumber(provincias_extremos[0]?.min_valor, 0)} {provincias_extremos[0]?.min_nombre}n. Gai guztiak zenbatzen dira, baita poliziak delitu bat salatzean irekitzen dituen zigor-gaiak ere; beraz, turismo eta erregistratutako delitu gehiago dituzten probintziak altuago ateratzen dira.

<MapaEspana
    data={provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="ingresados_por_1000_hab"
    valueFmt="num0"
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: CGPJ"
    title="Sartutako gaiak 1.000 biztanleko probintzia bakoitzean ({provincias_extremos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'ingresados_por_1000_hab', title: 'Sartuak 1.000 biz. bakoitzeko', fmt: 'num0'},
        {id: 'meses_espera', title: 'Itxaron estimatua (hilabete)', fmt: 'num1'},
        {id: 'ingresados', title: 'Sartutako gaiak', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">CGPJren probintziako datuak, Ceuta eta Melilla gabe. Probintzian egoitza duten epaitegietako gaiak.</p>

## Zenbat epaile eta polizia daude?

```sql jueces_paises
WITH u AS (
    SELECT cod_pais, max(anio) AS anio FROM mother.justicia_europa
    WHERE jueces_por_100k_hab IS NOT NULL GROUP BY cod_pais
)
SELECT e.pais, e.anio, e.jueces_por_100k_hab,
       CASE WHEN e.cod_pais = 'ES' THEN 'España' ELSE 'Otros países' END AS grupo
FROM mother.justicia_europa e
JOIN u USING (cod_pais, anio)
WHERE e.anio >= (SELECT max(anio) FROM mother.justicia_europa WHERE jueces_por_100k_hab IS NOT NULL) - 4
ORDER BY e.jueces_por_100k_hab DESC
```

```sql policias_paises
WITH u AS (
    SELECT cod_pais, max(anio) AS anio FROM mother.justicia_europa
    WHERE policias_por_100k_hab IS NOT NULL GROUP BY cod_pais
)
SELECT e.pais, e.anio, e.policias_por_100k_hab,
       CASE WHEN e.cod_pais = 'ES' THEN 'España' ELSE 'Otros países' END AS grupo
FROM mother.justicia_europa e
JOIN u USING (cod_pais, anio)
WHERE e.anio >= (SELECT max(anio) FROM mother.justicia_europa WHERE policias_por_100k_hab IS NOT NULL) - 4
ORDER BY e.policias_por_100k_hab DESC
```

```sql personal_resumen
SELECT
    (SELECT anio FROM ${jueces_paises} WHERE grupo = 'España') AS anio_jueces,
    (SELECT jueces_por_100k_hab FROM ${jueces_paises} WHERE grupo = 'España') AS jueces_es,
    (SELECT median(jueces_por_100k_hab) FROM ${jueces_paises}) AS jueces_mediana,
    (SELECT count(*) FROM ${jueces_paises}) AS jueces_paises,
    (SELECT count(*) FROM ${jueces_paises} WHERE jueces_por_100k_hab < (SELECT jueces_por_100k_hab FROM ${jueces_paises} WHERE grupo = 'España')) AS jueces_menos,
    (SELECT jueces_por_100k_hab FROM mother.justicia_europa WHERE cod_pais = 'ES' AND anio = 2016) AS jueces_es_2016,
    (SELECT anio FROM ${policias_paises} WHERE grupo = 'España') AS anio_policias,
    (SELECT policias_por_100k_hab FROM ${policias_paises} WHERE grupo = 'España') AS policias_es,
    (SELECT median(policias_por_100k_hab) FROM ${policias_paises}) AS policias_mediana,
    (SELECT count(*) FROM ${policias_paises}) AS policias_paises,
    (SELECT count(*) FROM ${policias_paises} WHERE policias_por_100k_hab > (SELECT policias_por_100k_hab FROM ${policias_paises} WHERE grupo = 'España')) AS policias_mas
```

Herrialde bakoitzak Eurostati jakinarazten dionaren arabera, Espainiak {formatNumber(personal_resumen[0]?.policias_es, 0)} polizia zituen 100.000 biztanleko {personal_resumen[0]?.anio_policias}an (daturik duten {personal_resumen[0]?.policias_paises} Europako herrialdeen mediana: {formatNumber(personal_resumen[0]?.policias_mediana, 0)}); {personal_resumen[0]?.policias_mas} herrialdek dituzte gehiago. Epaile profesionaletan, {formatNumber(personal_resumen[0]?.jueces_es, 1)} 100.000 biztanleko {personal_resumen[0]?.anio_jueces}an, {formatNumber(personal_resumen[0]?.jueces_mediana, 1)}ko medianaren aurrean.

<BarChart
    data={policias_paises}
    x=pais
    y=policias_por_100k_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt=num0
    seriesColors={{'España': '#b91c1c', 'Otros países': '#9ca3af'}}
    yAxisTitle="100.000 biztanleko"
    title="Poliziak 100.000 biztanleko (herrialde bakoitzaren azken urtea)"
/>

<BarChart
    data={jueces_paises}
    x=pais
    y=jueces_por_100k_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt=num1
    seriesColors={{'España': '#b91c1c', 'Otros países': '#9ca3af'}}
    yAxisTitle="100.000 biztanleko"
    title="Epaile profesionalak 100.000 biztanleko (herrialde bakoitzaren azken urtea)"
/>

<p class="text-xs text-gray-500">Eurostat (crim_just_job). Espainiako epaileen zifra erdira jaisten da 2016tik ({formatNumber(personal_resumen[0]?.jueces_es_2016, 1)} 100.000ko) 2017ra, Espainiak jakinarazten duenaren aldaketa batengatik, ez epaile gutxiago daudelako: kontuz alderatu. Gaztetatik karrerako epaileak dituzten herrialdeek (Alemania, Erdialdeko eta Ekialdeko Europa) askoz gehiago dituzte biztanleko, legelari beteranoak epaile izendatzen dituztenek edo epaile laikoak erabiltzen dituztenek baino. Polizien artean daude Guardia Zibila eta polizia autonomikoak eta lokalak.</p>

```sql personal_serie
SELECT pais, anio, policias_por_100k_hab
FROM mother.justicia_europa
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT') AND policias_por_100k_hab IS NOT NULL
ORDER BY anio
```

<LineChart
    data={personal_serie}
    x=anio
    y=policias_por_100k_hab
    series=pais
    xFmt="####"
    yFmt=num0
    legend=true
    yAxisTitle="100.000 biztanleko"
    title="Poliziak 100.000 biztanleko: Espainia eta erreferentziazko herrialdeak"
/>

### Poliziak erkidegoka

```sql policias_ccaa
SELECT p.cod, p.nombre AS comunidad, p.cuerpo, p.efectivos, p.efectivos_por_100k_hab, p.fecha, tot.efectivos_por_100k_hab AS total_100k
FROM mother.justicia_policias_ccaa p
JOIN mother.justicia_policias_ccaa tot ON tot.fecha = p.fecha AND tot.nivel = p.nivel AND tot.cod = p.cod AND tot.cuerpo = 'Total'
WHERE p.nivel = 'ccaa' AND p.cuerpo <> 'Total'
  AND p.fecha = (SELECT max(fecha) FROM mother.justicia_policias_ccaa)
ORDER BY tot.efectivos_por_100k_hab DESC, p.cuerpo
```

```sql policias_es
SELECT fecha, efectivos, efectivos_por_100k_hab,
       strftime(fecha, '%m/%Y') AS mes
FROM mother.justicia_policias_ccaa
WHERE nivel = 'pais' AND cuerpo = 'Total'
ORDER BY fecha
```

Administrazioetako langileen erregistroaren arabera, {policias_es[policias_es.length - 1]?.mes}an {formatNumber(policias_es[policias_es.length - 1]?.efectivos, 0)} agente zeuden Polizia Nazionalean, Guardia Zibilean eta polizia autonomikoetan, {formatNumber(policias_es[policias_es.length - 1]?.efectivos_por_100k_hab, 0)} 100.000 biztanleko, polizia lokalak kontatu gabe.

<BarChart
    data={policias_ccaa}
    x=comunidad
    y=efectivos_por_100k_hab
    series=cuerpo
    type=stacked
    swapXY=true
    sort=false
    yFmt=num0
    seriesColors={{'Policía Nacional y Guardia Civil': '#1d4ed8', 'Policías autonómicas': '#f59e0b'}}
    yAxisTitle="agenteak 100.000 biztanleko"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Polizia Nazionala, Guardia Zibila eta polizia autonomikoak 100.000 biztanleko"
/>

<p class="text-xs text-gray-500">Administrazio publikoen zerbitzuko langileen buletin estatistikoa (Lurralde Politikako Ministerioa). Polizia autonomikoak: Ertzaintza, Mossos d'Esquadra, Nafarroako Foruzaingoa eta Kanarietako Polizia. Polizia Nazionalaren eta Guardia Zibilaren zerbitzu zentralak Madrilen zenbatzen dira; Ceutak eta Melillak presentzia handia dute mugagatik. Polizia lokalak ez dira buletinean bereizten.</p>

## Zenbat pertsona daude espetxean?

```sql presos_serie
SELECT pais, anio, presos_por_100k_hab
FROM mother.justicia_europa
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT') AND presos_por_100k_hab IS NOT NULL
UNION ALL
SELECT 'Mediana UE', anio, median(presos_por_100k_hab)
FROM mother.justicia_europa
WHERE es_ue AND presos_por_100k_hab IS NOT NULL
GROUP BY anio
HAVING count(*) >= 20
ORDER BY anio
```

```sql presos_max
SELECT anio, presos_por_100k_hab, presos FROM ${presos_es} WHERE presos_por_100k_hab IS NOT NULL ORDER BY presos_por_100k_hab DESC LIMIT 1
```

Espainiak {formatNumber(presos_max[0]?.presos_por_100k_hab, 0)} preso izatera iritsi zen 100.000 biztanleko {presos_max[0]?.anio}an, Mendebaldeko Europako tasa altuenetako bat. Ordutik {formatNumber(presos_ult[0]?.presos_por_100k_hab, 0)}ra jaitsi da {presos_ult[0]?.anio}an, Frantziatik eta Portugaletik gertu eta Alemaniaren eta Italiaren gainetik.

<LineChart
    data={presos_serie}
    x=anio
    y=presos_por_100k_hab
    series=pais
    xFmt="####"
    yFmt=num0
    legend=true
    yMin=0
    seriesColors={{'España': '#b91c1c', 'Mediana UE': '#111827', 'Alemania': '#9ca3af', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    yAxisTitle="presoak 100.000 biztanleko"
    title="Presoak 100.000 biztanleko 1993tik"
/>

```sql presos_paises
WITH u AS (
    SELECT cod_pais, max(anio) AS anio FROM mother.justicia_europa
    WHERE presos_por_100k_hab IS NOT NULL AND anio >= (SELECT max(anio) FROM mother.justicia_europa) - 4
    GROUP BY cod_pais
)
SELECT e.pais, e.anio, e.presos_por_100k_hab, e.ocupacion_pct, e.presos_extranjeros_pct,
       CASE WHEN e.cod_pais = 'ES' THEN 'España' ELSE 'Otros países' END AS grupo
FROM mother.justicia_europa e
JOIN u USING (cod_pais, anio)
ORDER BY e.presos_por_100k_hab DESC
```

<BarChart
    data={presos_paises}
    x=pais
    y=presos_por_100k_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt=num0
    seriesColors={{'España': '#b91c1c', 'Otros países': '#9ca3af'}}
    yAxisTitle="presoak 100.000 biztanleko"
    title="Presoak 100.000 biztanleko Europan (herrialde bakoitzaren azken urtea)"
/>

### Prebentiboak, emakumeak eta atzerritarrak

```sql situacion
SELECT anio, CASE WHEN situacion = 'Penados con preventivas' THEN 'Penados' WHEN situacion = 'Otras' THEN 'Medidas de seguridad y otras' WHEN situacion = 'Medidas de seguridad' THEN 'Medidas de seguridad y otras' ELSE situacion END AS situacion,
       sum(presos) AS presos
FROM mother.justicia_presos_situacion
WHERE situacion <> 'Total'
GROUP BY 1, 2
ORDER BY anio, situacion
```

```sql situacion_ult
SELECT anio, pct_del_total, presos FROM mother.justicia_presos_situacion
WHERE situacion = 'Preventivos' AND anio IN ((SELECT max(anio) FROM mother.justicia_presos_situacion), 2008)
ORDER BY anio DESC
```

{situacion_ult[0]?.anio}ko abenduaren 31n, presoen % {formatNumber(situacion_ult[0]?.pct_del_total, 0)} ({formatNumber(situacion_ult[0]?.presos, 0)}) prebentiboak ziren, epaiketaren edo epai irmoaren zain; 2008an, % {formatNumber(situacion_ult[1]?.pct_del_total, 0)}. Presoen % {formatNumber(presos_es[presos_es.length - 1]?.presos_extranjeros_pct, 0)} atzerritarrak ziren eta % {formatNumber(presos_es.filter(d => d.presos_mujeres_pct != null).slice(-1)[0]?.presos_mujeres_pct, 0)} emakumeak.

<BarChart
    data={situacion}
    x=anio
    y=presos
    series=situacion
    type=stacked100
    xFmt="####"
    seriesColors={{'Preventivos': '#f59e0b', 'Penados': '#1d4ed8', 'Medidas de seguridad y otras': '#9ca3af'}}
    title="Presoak egoera prozesalaren arabera abenduaren 31n (guztizkoaren %)"
/>

```sql perfil
SELECT anio, 'Extranjeros' AS grupo, presos_extranjeros_pct AS pct FROM ${presos_es} WHERE presos_extranjeros_pct IS NOT NULL
UNION ALL
SELECT anio, 'Mujeres', presos_mujeres_pct FROM ${presos_es} WHERE presos_mujeres_pct IS NOT NULL
ORDER BY anio, grupo
```

<LineChart
    data={perfil}
    x=anio
    y=pct
    series=grupo
    xFmt="####"
    yFmt='0"%"'
    yMin=0
    seriesColors={{'Extranjeros': '#7c3aed', 'Mujeres': '#db2777'}}
    yAxisTitle="presoen %"
    title="Atzerritarrak eta emakumeak presoen %tan (Espainia)"
/>

<p class="text-xs text-gray-500">Espetxeko atzerritarren proportzioa ezin da besterik gabe alderatu biztanlerian duten pisuarekin: Espainian bizi ez ziren preso atzerritarrak daude eta biztanleria atzerritarra gazteagoa da eta gizon gehiago ditu. Adinaren, sexuaren eta bisitarien araberako doikuntza <a class="underline" href="/eu/sociedad/criminalidad">Kriminalitatea</a> orrian dago.</p>

### Zer delitugatik

```sql delitos_ult
SELECT delito, penados, pct_del_total, mujeres_pct, anio
FROM mother.justicia_presos_delito
WHERE anio = (SELECT max(anio) FROM mother.justicia_presos_delito) AND delito NOT IN ('Total', 'No consta el delito', 'Por faltas')
ORDER BY penados DESC
```

```sql delitos_serie
SELECT d.anio, d.delito, 100000.0 * d.penados / p.poblacion AS penados_por_100k_hab
FROM mother.justicia_presos_delito d
JOIN mother.justicia_presos_ccaa p ON p.nivel = 'pais' AND p.anio = d.anio
WHERE d.delito IN ('Contra el patrimonio y el orden socioeconómico', 'Contra la salud pública', 'Contra la libertad sexual', 'Violencia de género', 'Homicidio y sus formas', 'Lesiones')
ORDER BY d.anio, d.delito
```

<BarChart
    data={delitos_ult}
    x=delito
    y=pct_del_total
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#1d4ed8"
    yAxisTitle="zigortuen %"
    title="Espetxeko zigortuak delitu nagusiaren arabera {delitos_ult[0]?.anio}ko abenduaren 31n (guztizkoaren %)"
/>

<LineChart
    data={delitos_serie}
    x=anio
    y=penados_por_100k_hab
    series=delito
    xFmt="####"
    yFmt=num1
    legend=true
    yMin=0
    yAxisTitle="zigortuak 100.000 biztanleko"
    title="Espetxeko zigortuak delitu batzuengatik, 100.000 biztanleko"
/>

<p class="text-xs text-gray-500">Zigortu bakoitzaren delitu nagusia (1995eko Zigor Kodea). Droga-trafikoko delituak (osasun publikoaren aurkakoak) erdira baino gutxiagora jaitsi dira 2009tik; genero-indarkeria aparte zenbatzen da 2012tik.</p>

### Plazak eta okupazioa

```sql ocupacion
SELECT pais, anio, ocupacion_pct
FROM mother.justicia_europa
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT') AND ocupacion_pct IS NOT NULL
ORDER BY anio
```

```sql ocupacion_ult
SELECT
    (SELECT ocupacion_pct FROM mother.justicia_europa WHERE cod_pais = 'ES' AND ocupacion_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS es,
    (SELECT anio FROM mother.justicia_europa WHERE cod_pais = 'ES' AND ocupacion_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS anio,
    (SELECT count(*) FROM ${presos_paises} WHERE ocupacion_pct > 100) AS paises_hacinados,
    (SELECT count(*) FROM ${presos_paises} WHERE ocupacion_pct IS NOT NULL) AS paises
```

Espainiako espetxeak ez daude beteta: {ocupacion_ult[0]?.anio}an presoek plaza ofizialen % {formatNumber(ocupacion_ult[0]?.es, 0)} betetzen zuten. Daturik duten {ocupacion_ult[0]?.paises} Europako herrialdeetatik {ocupacion_ult[0]?.paises_hacinados}tan plazak baino preso gehiago daude, besteak beste Frantzian eta Italian.

<LineChart
    data={ocupacion}
    x=anio
    y=ocupacion_pct
    series=pais
    xFmt="####"
    yFmt='0"%"'
    legend=true
    yAxisTitle="presoak plazen %tan"
    title="Espetxeen okupazioa: presoak plaza ofizialen %tan"
/>

### Erkidegoka

```sql presos_ccaa
SELECT p.cod, p.nombre AS comunidad, t.ruta, p.anio, p.presos, p.presos_por_100k_hab, p.mujeres_pct
FROM mother.justicia_presos_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod
WHERE p.nivel = 'ccaa' AND p.anio = (SELECT max(anio) FROM mother.justicia_presos_ccaa)
ORDER BY p.presos_por_100k_hab DESC
```

<MapaEspana
    data={presos_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="presos_por_100k_hab"
    valueFmt="num0"
    link="ruta"
    colorPalette={['#f5f3ff', '#a78bfa', '#4c1d95']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Instituciones Penitenciarias"
    title="Erkidego bakoitzeko espetxeetako presoak 100.000 biztanleko ({presos_ccaa[0]?.anio})"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'presos_por_100k_hab', title: 'Presoak 100.000 biz. bakoitzeko', fmt: 'num0'},
        {id: 'presos', title: 'Presoak', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Erkidego bakoitzean dauden espetxeetako presoak abenduaren 31n, ez handik jatorrizkoak: espetxe handiak dituzten erkidegoak (Gaztela eta Leon, Ceuta, Melilla) altu ateratzen dira eta gutxi dituztenak baxu. Hurrengo urteko urtarrilaren 1eko biztanleria.</p>

## Preso/delitu paradoxa

```sql paradoja_es
WITH p AS (
    SELECT anio, presos_por_100k_hab FROM mother.justicia_europa WHERE cod_pais = 'ES' AND anio >= 2010 AND presos_por_100k_hab IS NOT NULL
),
d AS (
    SELECT anio, max(tasa_1000) AS tasa_1000 FROM mother.crimen_serie_larga
    WHERE nivel = 'pais' AND tipologia = 'TOTAL INFRACCIONES PENALES' GROUP BY anio
),
b AS (
    SELECT (SELECT presos_por_100k_hab FROM p WHERE anio = 2010) AS p0, (SELECT tasa_1000 FROM d WHERE anio = 2010) AS d0
)
SELECT p.anio, 'Presos por 100.000 habitantes' AS serie, 100 * p.presos_por_100k_hab / b.p0 AS indice FROM p, b
UNION ALL
SELECT d.anio, 'Infracciones penales conocidas por 1.000 habitantes', 100 * d.tasa_1000 / b.d0 FROM d, b
ORDER BY anio, serie
```

```sql paradoja_paises
WITH u AS (
    SELECT cod_pais, max(anio) AS anio FROM mother.justicia_europa
    WHERE presos_por_100_delitos IS NOT NULL AND anio >= (SELECT max(anio) FROM mother.justicia_europa) - 4
    GROUP BY cod_pais
)
SELECT e.pais, e.cod_pais, e.anio, e.presos_por_100k_hab, e.homicidios_por_100k_hab, e.delitos_cesta_por_100k_hab, e.presos_por_100_delitos,
       e.presos_por_100k_hab / nullif(e.homicidios_por_100k_hab, 0) AS presos_por_homicidio,
       CASE WHEN e.cod_pais = 'ES' THEN 'España' ELSE 'Otros países' END AS grupo
FROM mother.justicia_europa e
JOIN u USING (cod_pais, anio)
ORDER BY e.presos_por_100_delitos DESC
```

```sql paradoja_es_ult
SELECT
    (SELECT max(anio) FROM ${paradoja_es} WHERE serie LIKE 'Presos%') AS anio_presos,
    (SELECT indice FROM ${paradoja_es} WHERE serie LIKE 'Presos%' ORDER BY anio DESC LIMIT 1) - 100 AS var_presos,
    (SELECT max(anio) FROM ${paradoja_es} WHERE serie LIKE 'Infracciones%') AS anio_delitos,
    (SELECT indice FROM ${paradoja_es} WHERE serie LIKE 'Infracciones%' ORDER BY anio DESC LIMIT 1) - 100 AS var_delitos
```

```sql paradoja_vecinos
SELECT
    max(presos_por_100_delitos) FILTER (WHERE cod_pais = 'FR') AS fr,
    max(presos_por_100_delitos) FILTER (WHERE cod_pais = 'DE') AS de,
    max(presos_por_100_delitos) FILTER (WHERE cod_pais = 'NL') AS nl,
    max(delitos_cesta_por_100k_hab) FILTER (WHERE cod_pais = 'FR') AS cesta_fr,
    max(delitos_cesta_por_100k_hab) FILTER (WHERE cod_pais = 'DE') AS cesta_de
FROM ${paradoja_paises}
```

```sql paradoja_resumen
SELECT
    (SELECT presos_por_100_delitos FROM ${paradoja_paises} WHERE cod_pais = 'ES') AS es,
    (SELECT anio FROM ${paradoja_paises} WHERE cod_pais = 'ES') AS anio,
    (SELECT median(presos_por_100_delitos) FROM ${paradoja_paises}) AS mediana,
    (SELECT count(*) FROM ${paradoja_paises}) AS paises,
    (SELECT count(*) FROM ${paradoja_paises} WHERE presos_por_100_delitos > (SELECT presos_por_100_delitos FROM ${paradoja_paises} WHERE cod_pais = 'ES')) AS por_encima,
    (SELECT delitos_cesta_por_100k_hab FROM ${paradoja_paises} WHERE cod_pais = 'ES') AS cesta_es,
    (SELECT median(delitos_cesta_por_100k_hab) FROM ${paradoja_paises}) AS cesta_mediana,
    (SELECT presos_por_homicidio FROM ${paradoja_paises} WHERE cod_pais = 'ES') AS homicidio_es,
    (SELECT median(presos_por_homicidio) FROM ${paradoja_paises}) AS homicidio_mediana
```

Espainia barruan, presoak eta delituak ez doaz batera. 2010etik {paradoja_es_ult[0]?.anio_presos}ra biztanleko presoak % {formatNumber(paradoja_es_ult[0]?.var_presos, 0)} aldatu ziren, eta biztanleko arau-hauste penal ezagunak, % {formatNumber(paradoja_es_ult[0]?.var_delitos, 0)} {paradoja_es_ult[0]?.anio_delitos}ra arte. Denbora horretan espetxera eramaten duten lapurretak eta droga-trafikoa jaitsi ziren, eta ia inoiz eramaten ez duten interneteko iruzurrak igo.

Herrialdeen artean, galdera da zenbat espetxe erabiltzen den delitu kopuru berberarentzat. Herrialde guztiek antzera zenbatzen dituzten delituen saski batekin (hilketak, indarkeriazko lapurretak, indarrezko lapurretak eta ebasketak), {paradoja_resumen[0]?.anio}an Espainiak {formatNumber(paradoja_resumen[0]?.es, 1)} preso zituen erregistratutako delitu horietako 100 bakoitzeko. Daturik duten {paradoja_resumen[0]?.paises} Europako herrialdeen medianaren azpitik dago ({formatNumber(paradoja_resumen[0]?.mediana, 1)}), preso asko eta erregistratutako delitu gutxi dituzten ekialdeko herrialdeek igotzen dutena, baina mendebaldeko bizilagunen gainetik nabarmen: {formatNumber(paradoja_vecinos[0]?.fr, 1)} Frantzian, {formatNumber(paradoja_vecinos[0]?.de, 1)} Alemanian eta {formatNumber(paradoja_vecinos[0]?.nl, 1)} Herbehereetan. Espainiak saskiko {formatNumber(paradoja_resumen[0]?.cesta_es, 0)} delitu erregistratzen ditu 100.000 biztanleko, Frantziako {formatNumber(paradoja_vecinos[0]?.cesta_fr, 0)} eta Alemaniako {formatNumber(paradoja_vecinos[0]?.cesta_de, 0)}en aurrean, eta biek baino preso gehiago ditu biztanleko. Hilketekin, hobekien alderatzen den zifrarekin, gauza bera ateratzen da: {formatNumber(paradoja_resumen[0]?.homicidio_es, 0)} preso biztanleko urteko hilketa bakoitzeko, {formatNumber(paradoja_resumen[0]?.homicidio_mediana, 0)}ko Europako medianaren aurrean.

<LineChart
    data={paradoja_es}
    x=anio
    y=indice
    series=serie
    xFmt="####"
    yFmt=num0
    seriesColors={{'Presos por 100.000 habitantes': '#7c3aed', 'Infracciones penales conocidas por 1.000 habitantes': '#b91c1c'}}
    yAxisTitle="indizea, 2010 = 100"
    title="Espainia: presoak eta delitu ezagunak biztanleko (indizea 2010 = 100)"
/>

<BarChart
    data={paradoja_paises}
    x=pais
    y=presos_por_100_delitos
    series=grupo
    swapXY=true
    sort=false
    yFmt=num1
    seriesColors={{'España': '#b91c1c', 'Otros países': '#9ca3af'}}
    yAxisTitle="presoak saskiko erregistratutako 100 delituko"
    title="Presoak erregistratutako 100 hilketa, lapurreta eta ebasketa bakoitzeko (herrialde bakoitzaren azken urtea, lan propioa)"
/>

<DataTable data={paradoja_paises} rows=all search=true>
    <Column id=pais title="Herrialdea" />
    <Column id=anio title="Urtea" fmt="####" />
    <Column id=presos_por_100k_hab title="Presoak 100.000 biz. bakoitzeko" fmt=num0 />
    <Column id=delitos_cesta_por_100k_hab title="Saskiko delituak 100.000 biz. bakoitzeko" fmt=num0 />
    <Column id=homicidios_por_100k_hab title="Hilketak 100.000 biz. bakoitzeko" fmt=num2 />
    <Column id=presos_por_100_delitos title="Presoak 100 delituko" fmt=num1 contentType=bar barColor="#ddd6fe" />
</DataTable>

<div class="not-prose rounded-lg border border-gray-300 bg-gray-50 dark:bg-gray-900/40 dark:border-gray-700 p-4 my-4 text-sm text-gray-800 dark:text-gray-100">
<p class="font-semibold mb-1">Nola irakurri adierazle hau (lan propioa)</p>
<ul class="list-disc ml-5 space-y-1">
<li>Urte bateko pertsona presoak poliziak urte horretan erregistratutako saskiko delituekin zatitzen ditu. Ez du esaten zenbat preso dagoen delitu bakoitzeko, ezta zigorrak bidezkoak diren ere: herrialde bakoitzak erregistratutako delinkuentzia-bolumen jakin baterako zenbat espetxe erabiltzen duen neurtzen du.</li>
<li>Eragina dute zigorren iraupenak (zigor luzeek presoak metatzen dituzte), behin-behineko espetxealdiak eta zenbat salatzen den. Herrialde nordikoek eta iparraldekoek ebasketa asko erregistratzen dituzte gehiago salatzen direlako, eta horrek haien zatidura jaisten du.</li>
<li>Espainian delitu arina diren balio txikiko ebasketak agian ez daude Espainiak Eurostati jakinarazten dion zifran; hala balitz, Espainiako saskia apur bat baxua litzateke. Horregatik ematen da hilketekiko zatidura ere, arazo hori ez duena eta antzeko emaitza ematen duena.</li>
<li>Metodo osoa, formulak eta salbuespenak: <a class="underline" href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/justicia.md">docs/elaboracion-propia/justicia.md</a>.</li>
</ul>
</div>

## Zenbat kostatzen da?

```sql gasto_serie
SELECT pais, anio, gasto_eur_hab_real
FROM mother.justicia_gasto_europa
WHERE cofog = 'GF03' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND gasto_eur_hab_real IS NOT NULL
ORDER BY anio
```

```sql gasto_funciones
SELECT anio, funcion, orden, gasto_eur_hab_real
FROM mother.justicia_gasto_europa
WHERE cod_pais = 'ES' AND cofog IN ('GF0301', 'GF0302', 'GF0303', 'GF0304', 'GF0305', 'GF0306') AND gasto_eur_hab_real IS NOT NULL
ORDER BY anio, orden
```

```sql gasto_comparado
SELECT funcion, orden,
       max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'ES') AS espana,
       max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
       max(gasto_pib_pct) FILTER (WHERE cod_pais = 'ES') AS espana_pib,
       max(gasto_pib_pct) FILTER (WHERE cod_pais = 'EU27_2020') AS ue_pib
FROM mother.justicia_gasto_europa
WHERE anio = (SELECT max(anio) FROM ${gasto_es}) AND cofog IN ('GF0301', 'GF0303', 'GF0304', 'GF0302')
GROUP BY funcion, orden
ORDER BY orden
```

```sql gasto_paises
SELECT pais, gasto_pib_pct,
       CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros países' END AS grupo
FROM mother.justicia_gasto_europa
WHERE cofog = 'GF03' AND anio = (SELECT max(anio) FROM ${gasto_es}) AND (es_ue OR cod_pais = 'EU27_2020') AND gasto_pib_pct IS NOT NULL
ORDER BY gasto_pib_pct DESC
```

{gasto_ult[0]?.anio}an Espainiako administrazio publikoek {formatNumber(gasto_ult[0]?.gasto_eur_hab_real, 0)} euro gastatu zituzten biztanleko ({gasto_ult[0]?.anio_base}ko eurotan) ordena publikoan eta segurtasunean: polizia, auzitegiak, espetxeak eta babes zibila. EBko batez bestekoa {formatNumber(gasto_ult[0]?.ue_eur_hab_real, 0)} euro izan zen. BPGaren ehunekotan, Espainiak % {formatNumber(gasto_ult[0]?.gasto_pib_pct, 1)} gastatzen du eta EBk % {formatNumber(gasto_ult[0]?.ue_pib_pct, 1)}: biztanleko errenta baxuagoarekin, ahalegin berak euro gutxiago ematen ditu.

<LineChart
    data={gasto_serie}
    x=anio
    y=gasto_eur_hab_real
    series=pais
    xFmt="####"
    yFmt=num0
    legend=true
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#111827', 'Alemania': '#9ca3af', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    yAxisTitle="euroak biztanleko, inflazioa kenduta"
    title="Ordena publikoko eta segurtasuneko gastu publikoa biztanleko, {gasto_ult[0]?.anio_base}ko eurotan"
/>

<BarChart
    data={gasto_funciones}
    x=anio
    y=gasto_eur_hab_real
    series=funcion
    type=stacked
    xFmt="####"
    yFmt=num0
    yAxisTitle="euroak biztanleko, inflazioa kenduta"
    title="Espainia: zertan gastatzen den ordena publikoa, {gasto_ult[0]?.anio_base}ko euroak biztanleko"
/>

<DataTable data={gasto_comparado} rows=all>
    <Column id=funcion title="Funtzioa" />
    <Column id=espana title="Espainia (€/biz.)" fmt=num0 />
    <Column id=ue title="EB-27 (€/biz.)" fmt=num0 />
    <Column id=espana_pib title="Espainia (BPGaren %)" fmt=num2 />
    <Column id=ue_pib title="EB-27 (BPGaren %)" fmt=num2 />
</DataTable>

<BarChart
    data={gasto_paises}
    x=pais
    y=gasto_pib_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.00"%"'
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Otros países': '#9ca3af'}}
    yAxisTitle="BPGaren %"
    title="Ordena publikoko eta segurtasuneko gastu publikoa {gasto_ult[0]?.anio}an, BPGaren %"
/>

<p class="text-xs text-gray-500">Eurostaten COFOG sailkapena: administrazio guztien gastua (Estatua, erkidegoak, udalak), soldata, inbertsio eta erosketekin. Auzitegien barruan daude Justizia Administrazioa eta fiskaltza; polizian, Guardia Zibila eta polizia autonomikoak eta lokalak ere bai. Euroak biztanleko, inflazioa kenduta herrialde bakoitzeko KPIHarekin.</p>

---

## Iturriak eta oharrak

- **[CGPJ – Organo judizialen jardueraren serie estatistikoak](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/Informes-por-territorios-sobre-la-actividad-de-los-organos-judiciales/)**: sartutako, ebatzitako eta izapidetzen dauden gaiak Justizia Auzitegi Nagusiaren, probintziaren eta jurisdikzioaren arabera 2001etik (Series Asuntos eta Series Asuntos por Provincias). Espainiako datuek ez dituzte organo zentralak barne hartzen. Ebazpen-, zain- eta kongestio-tasek CGPJren definizioa jarraitzen dute; auzi-tasa INEren erroldarekin kalkulatzen da.
- **[CGPJ – Amaitutako gaien batez besteko denboren estimazioa](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estadistica-por-temas/Actividad-de-los-organos-judiciales/Estimacion-de-los-tiempos-medios-de-los-asuntos-terminados/)**: batez besteko iraupen estimatua organo motaren eta erkidegoaren arabera 2002tik.
- **[Espetxe Erakundeetako Idazkaritza Nagusia – Biztanleria presoaren estatistika](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Plan-Nacional-de-Estadistica-Judicial/Instituciones-Penitenciarias/Estadistica-de-la-Poblacion-Reclusa)** (CGPJk argitaratua): presoak abenduaren 31n erkidegoaren, egoera prozesalaren eta delituaren arabera, 2006-2023. 2011ko egoera prozesalaren taulak 2012koa errepikatzen du eta kendu egin da.
- **[Eurostat – Delinkuentzia eta zigor-justizia](https://ec.europa.eu/eurostat/databrowser/view/crim_pris_cap/default/table)**: presoak eta plazak (crim_pris_cap, eta crim_pris_pop 1993-2007rako), presoak nazionalitatearen arabera (crim_pris_ctz) eta sexuaren eta adinaren arabera (crim_pris_age), epaileak, poliziak eta espetxeetako langileak ([crim_just_job](https://ec.europa.eu/eurostat/databrowser/view/crim_just_job/default/table)) eta poliziak erregistratutako delituak ([crim_off_cat](https://ec.europa.eu/eurostat/databrowser/view/crim_off_cat/default/table)).
- **[Eurostat – Administrazio publikoen gastua funtzioaren arabera (gov_10a_exp)](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table)**: COFOG GF03 ordena publikoa eta segurtasuna eta bere azpifuntzioak. Eurostaten eta Munduko Bankuaren biztanleria eta Eurostaten KPIHa biztanleko euro errealetarako.
- **[Lurralde Politikako Ministerioa – Administrazio publikoen zerbitzuko langileen buletin estatistikoa](https://www.mptfp.gob.es/portal/funcionpublica/funcion-publica/rcp/boletin.html)**: Polizia Nazionaleko, Guardia Zibileko eta polizia autonomikoetako langileak erkidegoka.
- **[Barne Ministerioa – Kriminalitatearen Ataria Estatistikoa](https://estadisticasdecriminalidad.ses.mir.es/)**: arau-hauste penal ezagunak 1.000 biztanleko, preso/delitu paradoxaren Espainiako seriearentzat.
- Lan propioa: itxaron estimatua (zain daudenak zati ebatziak, hilabetetan) eta presoak erregistratutako 100 delituko. Metodoa: [docs/elaboracion-propia/justicia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/justicia.md).

<LastRefreshed prefix="Datuak eguneratuta" />
