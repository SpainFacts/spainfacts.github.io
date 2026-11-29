---
title: Justícia, policia i presons
description: "Assumptes que entren i queden pendents als jutjats, mesos d'espera per jurisdicció i comunitat, jutges i policies per habitant, presos per 100.000 habitants des de 1993 i despesa en ordre públic, comparats amb Europa."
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

# ⚖️ Justícia, policia i presons

Quants assumptes arriben als jutjats i quants es queden esperant, quant es triga a resoldre'ls a cada comunitat, quants jutges i policies hi ha per habitant, quantes persones són a la presó i quant costa tot plegat, comparat amb Europa. Els delictes que coneix la policia i els condemnats són a [Criminalitat](/ca/sociedad/criminalidad).

<Grid cols=4>
    <KpiCard
        title="Assumptes nous als jutjats"
        value={resumen[0]?.ingresados_por_1000_hab}
        formattedValue="{formatNumber(resumen[0]?.ingresados_por_1000_hab, 0)} per 1.000 hab."
        period="{formatCompact(resumen[0]?.ingresados, 2)} assumptes el {resumen[0]?.anio}"
        change={resumen[0]?.lit_previo ? (100 * (resumen[0].ingresados_por_1000_hab / resumen[0].lit_previo - 1)).toFixed(1) : null}
        changeUnit=" %"
        changePeriod="vs. any anterior"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.ingresados_por_1000_hab}))}
    />
    <KpiCard
        title="Assumptes pendents"
        value={resumen[0]?.en_tramite_por_1000_hab}
        formattedValue="{formatNumber(resumen[0]?.en_tramite_por_1000_hab, 0)} per 1.000 hab."
        period="{formatCompact(resumen[0]?.en_tramite, 2)} en tràmit en acabar el {resumen[0]?.anio}"
        change={resumen[0]?.tramite_var_2015 != null ? resumen[0].tramite_var_2015.toFixed(0) : null}
        changeUnit=" %"
        changePeriod="vs. 2015"
        direction="positive-down"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.en_tramite_por_1000_hab}))}
    />
    <KpiCard
        title="Espera estimada"
        value={resumen[0]?.meses_espera}
        formattedValue="{formatNumber(resumen[0]?.meses_espera, 1)} mesos"
        period="el pendent al ritme de resolució del {resumen[0]?.anio} · elaboració pròpia"
        direction="positive-down"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.meses_espera}))}
    />
    <KpiCard
        title="Presos"
        value={presos_ult[0]?.presos_por_100k_hab}
        formattedValue="{formatNumber(presos_ult[0]?.presos_por_100k_hab, 0)} per 100.000 hab."
        period="{formatNumber(presos_ult[0]?.presos, 0)} el {presos_ult[0]?.anio} · mediana UE: {formatNumber(presos_ult[0]?.mediana_ue, 0)}"
        source="Eurostat"
        sparklineData={presos_es.filter(d => d.presos_por_100k_hab != null).map(d => ({...d, y: d.presos_por_100k_hab}))}
    />
</Grid>

<p class="text-xs text-gray-500">Assumptes de tots els jutjats i tribunals llevat dels òrgans centrals (Tribunal Suprem, Audiència Nacional...). L'espera estimada divideix els assumptes pendents a final d'any entre els resolts durant l'any i ho passa a mesos: és un càlcul de SpainFacts, no la durada oficial, que es compara més avall. Presos: totes les presons, també les que gestionen Catalunya i el País Basc.</p>

## Donen l'abast els jutjats?

```sql flujos
SELECT anio, 'Ingresados' AS serie, ingresados_por_1000_hab AS por_1000 FROM ${asuntos_total}
UNION ALL
SELECT anio, 'Resueltos', resueltos_por_1000_hab FROM ${asuntos_total}
UNION ALL
SELECT anio, 'Pendientes al final del año', en_tramite_por_1000_hab FROM ${asuntos_total}
ORDER BY anio, serie
```

El {resumen[0]?.anio} van entrar als jutjats {formatNumber(resumen[0]?.ingresados_por_1000_hab, 0)} assumptes per cada 1.000 habitants i se'n van resoldre {formatNumber(resumen[0]?.tasa_resolucion / 0.01, 0)} per cada 100 que van entrar. En acabar l'any en quedaven {formatCompact(resumen[0]?.en_tramite, 2)} de pendents, un {formatNumber(resumen[0]?.tramite_var_2015, 0)} % més que el 2015. Al ritme d'aquell any, els jutjats trigarien {formatNumber(resumen[0]?.meses_espera, 1)} mesos a resoldre el que tenen pendent, davant de {formatNumber(resumen[0]?.meses_2015, 1)} el 2015.

<LineChart
    data={flujos}
    x=anio
    y=por_1000
    series=serie
    xFmt="####"
    yFmt=num0
    yAxisTitle="assumptes per 1.000 habitants"
    seriesColors={{'Ingresados': '#1d4ed8', 'Resueltos': '#0f766e', 'Pendientes al final del año': '#b91c1c'}}
    title="Assumptes ingressats, resolts i pendents per 1.000 habitants, totes les jurisdiccions"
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
    yAxisTitle="mesos"
    colorPalette={['#1d4ed8', '#7c3aed', '#b91c1c', '#0f766e']}
    title="Espera estimada per jurisdicció: mesos per resoldre el pendent al ritme de cada any (elaboració pròpia)"
/>

<p class="text-xs text-gray-500">La jurisdicció penal resol de pressa perquè la majoria dels seus assumptes són diligències dels jutjats d'instrucció que s'arxiven aviat; el 2015 es van suprimir les faltes del Codi penal i va baixar molt el nombre d'assumptes penals. El social (acomiadaments, reclamacions de quantitat, Seguretat Social) i el contenciós administratiu (plets amb l'Administració) són els que més triguen.</p>

```sql tasas_jur
SELECT jurisdiccion, ingresados_por_1000_hab, tasa_resolucion, tasa_pendencia, tasa_congestion, meses_espera, en_tramite
FROM ${asuntos_es}
WHERE anio = (SELECT max(anio) FROM ${asuntos_es})
ORDER BY CASE jurisdiccion WHEN 'Total' THEN 9 ELSE 1 END, jurisdiccion
```

<DataTable data={tasas_jur} rows=all>
    <Column id=jurisdiccion title="Jurisdicció" />
    <Column id=ingresados_por_1000_hab title="Ingressats per 1.000 hab." fmt=num1 />
    <Column id=en_tramite title="Pendents a final d'any" fmt=num0 />
    <Column id=tasa_resolucion title="Taxa de resolució" fmt=num2 />
    <Column id=tasa_pendencia title="Taxa de pendència" fmt=num2 />
    <Column id=tasa_congestion title="Taxa de congestió" fmt=num2 />
    <Column id=meses_espera title="Espera estimada (mesos)" fmt=num1 contentType=bar barColor="#fecaca" />
</DataTable>

<p class="text-xs text-gray-500">Indicadors del CGPJ per al {resumen[0]?.anio}. Taxa de resolució: resolts entre ingressats (més d'1, es resol més del que entra i la pila baixa). Taxa de pendència: pendents a final d'any entre resolts. Taxa de congestió: pendents a l'inici més ingressats, entre resolts.</p>

## On s'espera més?

```sql jurisdicciones
SELECT jurisdiccion, CASE jurisdiccion WHEN 'Total' THEN 0 WHEN 'Civil' THEN 1 WHEN 'Penal' THEN 2 WHEN 'Contencioso-administrativa' THEN 3 ELSE 4 END AS orden
FROM (SELECT DISTINCT jurisdiccion FROM mother.justicia_asuntos)
ORDER BY orden
```

<Dropdown data={jurisdicciones} name=jur value=jurisdiccion order=orden title="Jurisdicció" defaultValue="Total" />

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

Amb el pendent i el resolt el {ccaa_extremos[0]?.anio} a la jurisdicció triada ({inputs.jur.value}), l'espera estimada més llarga és la de {ccaa_extremos[0]?.max_nombre} ({formatNumber(ccaa_extremos[0]?.max_meses, 1)} mesos) i la més curta la de {ccaa_extremos[0]?.min_nombre} ({formatNumber(ccaa_extremos[0]?.min_meses, 1)} mesos).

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: CGPJ"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'meses_espera', title: 'Espera estimada (mesos)', fmt: 'num1'},
        {id: 'ingresados_por_1000_hab', title: 'Ingressats per 1.000 hab.', fmt: 'num1'},
        {id: 'en_tramite', title: 'Pendents', fmt: 'num0'}
    ]}
/>

<DataTable data={ccaa_espera} rows=all link=ruta showLinkCol=false>
    <Column id=comunidad title="Comunitat (TSJ)" />
    <Column id=meses_espera title="Espera estimada (mesos)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=ingresados_por_1000_hab title="Ingressats per 1.000 hab." fmt=num1 />
    <Column id=en_tramite_por_1000_hab title="Pendents per 1.000 hab." fmt=num1 />
    <Column id=tasa_resolucion title="Taxa de resolució" fmt=num2 />
    <Column id=tasa_congestion title="Taxa de congestió" fmt=num2 />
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
    yAxisTitle="mesos"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Espera estimada per comunitat des de 2001 ({inputs.jur.value}, elaboració pròpia)"
/>

<p class="text-xs text-gray-500">Cada comunitat és el territori del seu Tribunal Superior de Justícia; el d'Andalusia inclou Ceuta i Melilla, i se'n suma la població. L'espera és una mitjana de tota la feina pendent: un acomiadament urgent es resol abans que un plet ordinari, i un jutjat amb molts assumptes antics encallats allarga la mitjana.</p>

### La durada oficial: el que van trigar els assumptes acabats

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

El CGPJ també estima quant van durar, de mitjana, els assumptes que es van acabar cada any a cada tipus de jutjat. El {contraste[0]?.anio} van ser {formatNumber(contraste[0]?.social_oficial, 1)} mesos als jutjats socials (l'estimació pròpia per a tota la jurisdicció social dona {formatNumber(contraste[0]?.social_propia, 1)}), {formatNumber(contraste[0]?.civil_oficial, 1)} a primera instància civil ({formatNumber(contraste[0]?.civil_propia, 1)} per a tota la jurisdicció civil) i {formatNumber(contraste[0]?.conten_oficial, 1)} als jutjats contenciosos administratius ({formatNumber(contraste[0]?.conten_propia, 1)}). Les dues xifres mesuren coses diferents: l'oficial, el que va trigar el que ja s'ha acabat; la pròpia, el que trigaria a sortir el que espera.

<BarChart
    data={duraciones_es}
    x=organo
    y=meses
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#1d4ed8"
    yAxisTitle="mesos"
    title="Durada mitjana estimada dels assumptes acabats el {duraciones_es[0]?.anio}, per tipus d'òrgan (Espanya)"
/>

<Dropdown data={organos} name=organo value=organo order=orden title="Tipus d'òrgan" defaultValue="Juzgados de lo social" />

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
    yAxisTitle="mesos"
    title="{inputs.organo.value}: durada mitjana estimada per comunitat el {duracion_ccaa[0]?.anio}"
/>

<LineChart
    data={duracion_serie}
    x=anio
    y=meses
    series=nombre
    xFmt="####"
    yFmt=num1
    yMin=0
    yAxisTitle="mesos"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="{inputs.organo.value}: durada mitjana estimada des de 2002 a Espanya i algunes comunitats"
/>

## Quants plets per habitant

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

La taxa de litigiositat (assumptes que entren als jutjats per cada 1.000 habitants) va ser el {provincias_extremos[0]?.anio} de {formatNumber(provincias_extremos[0]?.max_valor, 0)} a {provincias_extremos[0]?.max_nombre} i de {formatNumber(provincias_extremos[0]?.min_valor, 0)} a {provincias_extremos[0]?.min_nombre}. Hi compten tots els assumptes, també els penals que obre la policia en denunciar un delicte, de manera que les províncies amb més turisme i més delictes registrats surten més altes.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: CGPJ"
    title="Assumptes ingressats per 1.000 habitants a cada província ({provincias_extremos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'ingresados_por_1000_hab', title: 'Ingressats per 1.000 hab.', fmt: 'num0'},
        {id: 'meses_espera', title: 'Espera estimada (mesos)', fmt: 'num1'},
        {id: 'ingresados', title: 'Assumptes ingressats', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Dades provincials del CGPJ, sense Ceuta ni Melilla. Assumptes dels jutjats amb seu a la província.</p>

## Quants jutges i policies hi ha?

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

Segons el que cada país comunica a Eurostat, Espanya tenia {formatNumber(personal_resumen[0]?.policias_es, 0)} policies per cada 100.000 habitants el {personal_resumen[0]?.anio_policias} (mediana dels {personal_resumen[0]?.policias_paises} països europeus amb dada: {formatNumber(personal_resumen[0]?.policias_mediana, 0)}); {personal_resumen[0]?.policias_mas} països en tenen més. En jutges professionals, {formatNumber(personal_resumen[0]?.jueces_es, 1)} per 100.000 habitants el {personal_resumen[0]?.anio_jueces}, davant d'una mediana de {formatNumber(personal_resumen[0]?.jueces_mediana, 1)}.

<BarChart
    data={policias_paises}
    x=pais
    y=policias_por_100k_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt=num0
    seriesColors={{'España': '#b91c1c', 'Otros países': '#9ca3af'}}
    yAxisTitle="per 100.000 habitants"
    title="Policies per 100.000 habitants (darrer any de cada país)"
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
    yAxisTitle="per 100.000 habitants"
    title="Jutges professionals per 100.000 habitants (darrer any de cada país)"
/>

<p class="text-xs text-gray-500">Eurostat (crim_just_job). La xifra de jutges d'Espanya cau a la meitat entre el 2016 ({formatNumber(personal_resumen[0]?.jueces_es_2016, 1)} per 100.000) i el 2017 per un canvi en el que Espanya comunica, no perquè hi hagi menys jutges: cal comparar-la amb cautela. Els països amb jutges de carrera des de joves (Alemanya, Europa central i de l'est) en tenen molts més per habitant que els que nomenen jutges juristes veterans o fan servir jutges llecs. Els policies inclouen la Guàrdia Civil i les policies autonòmiques i locals.</p>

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
    yAxisTitle="per 100.000 habitants"
    title="Policies per 100.000 habitants: Espanya i països de referència"
/>

### Policies per comunitat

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

Amb el registre de personal de les administracions, el {policias_es[policias_es.length - 1]?.mes} hi havia {formatNumber(policias_es[policias_es.length - 1]?.efectivos, 0)} agents de la Policia Nacional, la Guàrdia Civil i les policies autonòmiques, {formatNumber(policias_es[policias_es.length - 1]?.efectivos_por_100k_hab, 0)} per cada 100.000 habitants, sense comptar les policies locals.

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
    yAxisTitle="agents per 100.000 habitants"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Policia Nacional, Guàrdia Civil i policies autonòmiques per 100.000 habitants"
/>

<p class="text-xs text-gray-500">Butlletí estadístic del personal al servei de les administracions públiques (Ministeri de Política Territorial). Policies autonòmiques: Ertzaintza, Mossos d'Esquadra, Policia Foral de Navarra i Policia Canària. Els serveis centrals de la Policia Nacional i la Guàrdia Civil compten a Madrid; Ceuta i Melilla hi tenen molta presència per la frontera. Les policies locals no se separen al butlletí.</p>

## Quantes persones hi ha a la presó?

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

Espanya va arribar a {formatNumber(presos_max[0]?.presos_por_100k_hab, 0)} presos per cada 100.000 habitants el {presos_max[0]?.anio}, una de les taxes més altes d'Europa occidental. Des d'aleshores ha baixat fins a {formatNumber(presos_ult[0]?.presos_por_100k_hab, 0)} el {presos_ult[0]?.anio}, a prop de França i Portugal i per sobre d'Alemanya i Itàlia.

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
    yAxisTitle="presos per 100.000 habitants"
    title="Presos per 100.000 habitants des de 1993"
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
    yAxisTitle="presos per 100.000 habitants"
    title="Presos per 100.000 habitants a Europa (darrer any de cada país)"
/>

### Preventius, dones i estrangers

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

A 31 de desembre de {situacion_ult[0]?.anio}, el {formatNumber(situacion_ult[0]?.pct_del_total, 0)} % dels presos ({formatNumber(situacion_ult[0]?.presos, 0)}) eren preventius, a l'espera de judici o de sentència ferma, davant del {formatNumber(situacion_ult[1]?.pct_del_total, 0)} % del 2008. El {formatNumber(presos_es[presos_es.length - 1]?.presos_extranjeros_pct, 0)} % dels presos eren estrangers i el {formatNumber(presos_es.filter(d => d.presos_mujeres_pct != null).slice(-1)[0]?.presos_mujeres_pct, 0)} % dones.

<BarChart
    data={situacion}
    x=anio
    y=presos
    series=situacion
    type=stacked100
    xFmt="####"
    seriesColors={{'Preventivos': '#f59e0b', 'Penados': '#1d4ed8', 'Medidas de seguridad y otras': '#9ca3af'}}
    title="Presos per situació processal a 31 de desembre (% del total)"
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
    yAxisTitle="% dels presos"
    title="Estrangers i dones en % dels presos (Espanya)"
/>

<p class="text-xs text-gray-500">La proporció d'estrangers a la presó no es pot comparar sense més amb el seu pes en la població: hi ha presos estrangers que no residien a Espanya i la població estrangera és més jove i amb més homes. L'ajust per edat, sexe i visitants és a <a class="underline" href="/ca/sociedad/criminalidad">Criminalitat</a>.</p>

### Per quin delicte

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
    yAxisTitle="% dels penats"
    title="Penats a la presó per delicte principal a 31 de desembre de {delitos_ult[0]?.anio} (% del total)"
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
    yAxisTitle="penats per 100.000 habitants"
    title="Penats a la presó per alguns delictes, per 100.000 habitants"
/>

<p class="text-xs text-gray-500">Delicte principal de cada penat (Codi penal de 1995). Els delictes de tràfic de drogues (contra la salut pública) han baixat a menys de la meitat des del 2009; la violència de gènere es compta a part des del 2012.</p>

### Places i ocupació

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

Les presons espanyoles no són plenes: el {ocupacion_ult[0]?.anio} els presos ocupaven el {formatNumber(ocupacion_ult[0]?.es, 0)} % de les places oficials. En {ocupacion_ult[0]?.paises_hacinados} dels {ocupacion_ult[0]?.paises} països europeus amb dada hi ha més presos que places, entre ells França i Itàlia.

<LineChart
    data={ocupacion}
    x=anio
    y=ocupacion_pct
    series=pais
    xFmt="####"
    yFmt='0"%"'
    legend=true
    yAxisTitle="presos en % de les places"
    title="Ocupació de les presons: presos en % de les places oficials"
/>

### Per comunitat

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Instituciones Penitenciarias"
    title="Presos a les presons de cada comunitat per 100.000 habitants ({presos_ccaa[0]?.anio})"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'presos_por_100k_hab', title: 'Presos per 100.000 hab.', fmt: 'num0'},
        {id: 'presos', title: 'Presos', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Presos a les presons situades a cada comunitat a 31 de desembre, no presos naturals d'aquesta: les comunitats amb grans centres penitenciaris (Castella i Lleó, Ceuta, Melilla) surten altes i les que en tenen pocs, baixes. Població a 1 de gener de l'any següent.</p>

## La paradoxa presos/delictes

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

Dins d'Espanya, presos i delictes no van a la par. Entre el 2010 i el {paradoja_es_ult[0]?.anio_presos} els presos per habitant van variar un {formatNumber(paradoja_es_ult[0]?.var_presos, 0)} %, i les infraccions penals conegudes per habitant, un {formatNumber(paradoja_es_ult[0]?.var_delitos, 0)} % fins al {paradoja_es_ult[0]?.anio_delitos}. En aquest temps van baixar els robatoris i el tràfic de drogues, que porten a la presó, i van pujar les estafes per internet, que gairebé mai no hi porten.

Entre països, la pregunta és quanta presó s'usa per a una mateixa quantitat de delictes. Amb una cistella de delictes que tots els països compten de manera semblant (homicidis, robatoris amb violència, robatoris amb força i furts), el {paradoja_resumen[0]?.anio} Espanya tenia {formatNumber(paradoja_resumen[0]?.es, 1)} presos per cada 100 d'aquests delictes registrats. És menys que la mediana dels {paradoja_resumen[0]?.paises} països europeus amb dada ({formatNumber(paradoja_resumen[0]?.mediana, 1)}), que fan pujar els països de l'est, amb molts presos i pocs delictes registrats, però bastant més que els seus veïns de l'oest: {formatNumber(paradoja_vecinos[0]?.fr, 1)} a França, {formatNumber(paradoja_vecinos[0]?.de, 1)} a Alemanya i {formatNumber(paradoja_vecinos[0]?.nl, 1)} als Països Baixos. Espanya registra {formatNumber(paradoja_resumen[0]?.cesta_es, 0)} delictes de la cistella per 100.000 habitants, davant de {formatNumber(paradoja_vecinos[0]?.cesta_fr, 0)} a França i {formatNumber(paradoja_vecinos[0]?.cesta_de, 0)} a Alemanya, i té més presos per habitant que totes dues. Amb els homicidis, la xifra que millor es compara, surt el mateix: {formatNumber(paradoja_resumen[0]?.homicidio_es, 0)} presos per cada homicidi anual per habitant, davant d'una mediana europea de {formatNumber(paradoja_resumen[0]?.homicidio_mediana, 0)}.

<LineChart
    data={paradoja_es}
    x=anio
    y=indice
    series=serie
    xFmt="####"
    yFmt=num0
    seriesColors={{'Presos por 100.000 habitantes': '#7c3aed', 'Infracciones penales conocidas por 1.000 habitantes': '#b91c1c'}}
    yAxisTitle="índex, 2010 = 100"
    title="Espanya: presos i delictes coneguts per habitant (índex 2010 = 100)"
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
    yAxisTitle="presos per cada 100 delictes registrats de la cistella"
    title="Presos per cada 100 homicidis, robatoris i furts registrats (darrer any de cada país, elaboració pròpia)"
/>

<DataTable data={paradoja_paises} rows=all search=true>
    <Column id=pais title="País" />
    <Column id=anio title="Any" fmt="####" />
    <Column id=presos_por_100k_hab title="Presos per 100.000 hab." fmt=num0 />
    <Column id=delitos_cesta_por_100k_hab title="Delictes de la cistella per 100.000 hab." fmt=num0 />
    <Column id=homicidios_por_100k_hab title="Homicidis per 100.000 hab." fmt=num2 />
    <Column id=presos_por_100_delitos title="Presos per 100 delictes" fmt=num1 contentType=bar barColor="#ddd6fe" />
</DataTable>

<div class="not-prose rounded-lg border border-gray-300 bg-gray-50 dark:bg-gray-900/40 dark:border-gray-700 p-4 my-4 text-sm text-gray-800 dark:text-gray-100">
<p class="font-semibold mb-1">Com llegir aquest indicador (elaboració pròpia)</p>
<ul class="list-disc ml-5 space-y-1">
<li>Divideix les persones preses un any entre els delictes de la cistella que la policia va registrar aquell any. No diu quants presos hi ha per cada delicte ni si les penes són justes: mesura quanta presó fa servir cada país per a un volum donat de delinqüència registrada.</li>
<li>Hi influeixen la durada de les penes (les condemnes llargues acumulen presos), la presó preventiva i quant es denuncia. Els països nòrdics i del nord registren molts furts perquè es denuncien més, i això en fa baixar el quocient.</li>
<li>Els furts de poc valor que a Espanya són delicte lleu poden no ser a la xifra que Espanya comunica a Eurostat; si fos així, la cistella d'Espanya seria una mica baixa. Per això es dona també el quocient amb els homicidis, que no té aquest problema i dona un resultat semblant.</li>
<li>Mètode complet, fórmules i exclusions a <a class="underline" href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/justicia.md">docs/elaboracion-propia/justicia.md</a>.</li>
</ul>
</div>

## Quant costa?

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

El {gasto_ult[0]?.anio} les administracions públiques espanyoles van gastar {formatNumber(gasto_ult[0]?.gasto_eur_hab_real, 0)} euros per habitant (en euros del {gasto_ult[0]?.anio_base}) en ordre públic i seguretat: policia, tribunals, presons i protecció civil. La mitjana de la UE va ser de {formatNumber(gasto_ult[0]?.ue_eur_hab_real, 0)} euros. En percentatge del PIB, Espanya gasta un {formatNumber(gasto_ult[0]?.gasto_pib_pct, 1)} % i la UE un {formatNumber(gasto_ult[0]?.ue_pib_pct, 1)} %: amb una renda per habitant més baixa, el mateix esforç dona menys euros.

<LineChart
    data={gasto_serie}
    x=anio
    y=gasto_eur_hab_real
    series=pais
    xFmt="####"
    yFmt=num0
    legend=true
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#111827', 'Alemania': '#9ca3af', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    yAxisTitle="euros per habitant, descomptada la inflació"
    title="Despesa pública en ordre públic i seguretat per habitant, en euros del {gasto_ult[0]?.anio_base}"
/>

<BarChart
    data={gasto_funciones}
    x=anio
    y=gasto_eur_hab_real
    series=funcion
    type=stacked
    xFmt="####"
    yFmt=num0
    yAxisTitle="euros per habitant, descomptada la inflació"
    title="Espanya: en què es gasta l'ordre públic, euros per habitant del {gasto_ult[0]?.anio_base}"
/>

<DataTable data={gasto_comparado} rows=all>
    <Column id=funcion title="Funció" />
    <Column id=espana title="Espanya (€/hab.)" fmt=num0 />
    <Column id=ue title="UE-27 (€/hab.)" fmt=num0 />
    <Column id=espana_pib title="Espanya (% PIB)" fmt=num2 />
    <Column id=ue_pib title="UE-27 (% PIB)" fmt=num2 />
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
    yAxisTitle="% del PIB"
    title="Despesa pública en ordre públic i seguretat el {gasto_ult[0]?.anio}, % del PIB"
/>

<p class="text-xs text-gray-500">Classificació COFOG d'Eurostat: despesa de totes les administracions (Estat, comunitats, ajuntaments), amb sous, inversions i compres. Tribunals inclou l'Administració de Justícia i la fiscalia; policia, també la Guàrdia Civil i les policies autonòmiques i locals. Euros per habitant descomptada la inflació amb l'IPCH de cada país.</p>

---

## Fonts i notes

- **[CGPJ – Sèries estadístiques de l'activitat dels òrgans judicials](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/Informes-por-territorios-sobre-la-actividad-de-los-organos-judiciales/)**: assumptes ingressats, resolts i en tràmit per Tribunal Superior de Justícia, província i jurisdicció des de 2001 (Series Asuntos i Series Asuntos por Provincias). Les dades d'Espanya no inclouen els òrgans centrals. Les taxes de resolució, pendència i congestió segueixen la definició del CGPJ; la litigiositat es calcula amb el padró de l'INE.
- **[CGPJ – Estimació dels temps mitjans dels assumptes acabats](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estadistica-por-temas/Actividad-de-los-organos-judiciales/Estimacion-de-los-tiempos-medios-de-los-asuntos-terminados/)**: durada mitjana estimada per tipus d'òrgan i comunitat des de 2002.
- **[Secretaria General d'Institucions Penitenciàries – Estadística de la població reclusa](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Plan-Nacional-de-Estadistica-Judicial/Instituciones-Penitenciarias/Estadistica-de-la-Poblacion-Reclusa)** (publicada pel CGPJ): presos a 31 de desembre per comunitat, situació processal i delicte, 2006-2023. La taula de situació processal del 2011 repeteix la del 2012 i s'ha tret.
- **[Eurostat – Delinqüència i justícia penal](https://ec.europa.eu/eurostat/databrowser/view/crim_pris_cap/default/table)**: presos i places (crim_pris_cap, i crim_pris_pop per a 1993-2007), presos per nacionalitat (crim_pris_ctz) i per sexe i edat (crim_pris_age), jutges, policies i personal de presons ([crim_just_job](https://ec.europa.eu/eurostat/databrowser/view/crim_just_job/default/table)) i delictes registrats per la policia ([crim_off_cat](https://ec.europa.eu/eurostat/databrowser/view/crim_off_cat/default/table)).
- **[Eurostat – Despesa de les administracions públiques per funció (gov_10a_exp)](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table)**: COFOG GF03 ordre públic i seguretat i les seves subfuncions. Població d'Eurostat i del Banc Mundial i IPCH d'Eurostat per als euros per habitant reals.
- **[Ministeri de Política Territorial – Butlletí estadístic del personal al servei de les administracions públiques](https://www.mptfp.gob.es/portal/funcionpublica/funcion-publica/rcp/boletin.html)**: efectius de la Policia Nacional, la Guàrdia Civil i les policies autonòmiques per comunitat.
- **[Ministeri de l'Interior – Portal Estadístic de Criminalitat](https://estadisticasdecriminalidad.ses.mir.es/)**: infraccions penals conegudes per 1.000 habitants, per a la sèrie d'Espanya de la paradoxa presos/delictes.
- Elaboració pròpia: espera estimada (pendents entre resolts, en mesos) i presos per cada 100 delictes registrats. Mètode a [docs/elaboracion-propia/justicia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/justicia.md).

<LastRefreshed prefix="Dades actualitzades" />
