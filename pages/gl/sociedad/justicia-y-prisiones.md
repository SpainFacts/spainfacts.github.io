---
title: Xustiza, policía e prisións
description: "Asuntos que entran e quedan pendentes nos xulgados, meses de espera por xurisdición e comunidade, xuíces e policías por habitante, presos por 100.000 habitantes desde 1993 e gasto en orde pública, comparados con Europa."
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

# ⚖️ Xustiza, policía e prisións

Cantos asuntos chegan aos xulgados e cantos quedan esperando, canto se tarda en resolvelos en cada comunidade, cantos xuíces e policías hai por habitante, cantas persoas están en prisión e canto custa todo iso, comparado con Europa. Os delitos que coñece a policía e os condenados están en [Criminalidade](/gl/sociedad/criminalidad).

<Grid cols=4>
    <KpiCard
        title="Asuntos novos nos xulgados"
        value={resumen[0]?.ingresados_por_1000_hab}
        formattedValue="{formatNumber(resumen[0]?.ingresados_por_1000_hab, 0)} por 1.000 hab."
        period="{formatCompact(resumen[0]?.ingresados, 2)} asuntos en {resumen[0]?.anio}"
        change={resumen[0]?.lit_previo ? (100 * (resumen[0].ingresados_por_1000_hab / resumen[0].lit_previo - 1)).toFixed(1) : null}
        changeUnit=" %"
        changePeriod="vs. ano anterior"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.ingresados_por_1000_hab}))}
    />
    <KpiCard
        title="Asuntos pendentes"
        value={resumen[0]?.en_tramite_por_1000_hab}
        formattedValue="{formatNumber(resumen[0]?.en_tramite_por_1000_hab, 0)} por 1.000 hab."
        period="{formatCompact(resumen[0]?.en_tramite, 2)} en trámite ao remate de {resumen[0]?.anio}"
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
        formattedValue="{formatNumber(resumen[0]?.meses_espera, 1)} meses"
        period="o pendente ao ritmo de resolución de {resumen[0]?.anio} · elaboración propia"
        direction="positive-down"
        source="CGPJ"
        sparklineData={asuntos_total.map(d => ({...d, y: d.meses_espera}))}
    />
    <KpiCard
        title="Presos"
        value={presos_ult[0]?.presos_por_100k_hab}
        formattedValue="{formatNumber(presos_ult[0]?.presos_por_100k_hab, 0)} por 100.000 hab."
        period="{formatNumber(presos_ult[0]?.presos, 0)} en {presos_ult[0]?.anio} · mediana UE: {formatNumber(presos_ult[0]?.mediana_ue, 0)}"
        source="Eurostat"
        sparklineData={presos_es.filter(d => d.presos_por_100k_hab != null).map(d => ({...d, y: d.presos_por_100k_hab}))}
    />
</Grid>

<p class="text-xs text-gray-500">Asuntos de todos os xulgados e tribunais agás os órganos centrais (Tribunal Supremo, Audiencia Nacional...). A espera estimada divide os asuntos pendentes a fin de ano entre os resoltos durante o ano e pásao a meses: é un cálculo de SpainFacts, non a duración oficial, que se compara máis abaixo. Presos: todas as prisións, tamén as que xestionan Cataluña e o País Vasco.</p>

## Dan abasto os xulgados?

```sql flujos
SELECT anio, 'Ingresados' AS serie, ingresados_por_1000_hab AS por_1000 FROM ${asuntos_total}
UNION ALL
SELECT anio, 'Resueltos', resueltos_por_1000_hab FROM ${asuntos_total}
UNION ALL
SELECT anio, 'Pendientes al final del año', en_tramite_por_1000_hab FROM ${asuntos_total}
ORDER BY anio, serie
```

En {resumen[0]?.anio} entraron nos xulgados {formatNumber(resumen[0]?.ingresados_por_1000_hab, 0)} asuntos por cada 1.000 habitantes e resolvéronse {formatNumber(resumen[0]?.tasa_resolucion / 0.01, 0)} por cada 100 que entraron. Ao rematar o ano quedaban {formatCompact(resumen[0]?.en_tramite, 2)} pendentes, un {formatNumber(resumen[0]?.tramite_var_2015, 0)} % máis que en 2015. Ao ritmo dese ano, os xulgados tardarían {formatNumber(resumen[0]?.meses_espera, 1)} meses en resolver o que teñen pendente, fronte a {formatNumber(resumen[0]?.meses_2015, 1)} en 2015.

<LineChart
    data={flujos}
    x=anio
    y=por_1000
    series=serie
    xFmt="####"
    yFmt=num0
    yAxisTitle="asuntos por 1.000 habitantes"
    seriesColors={{'Ingresados': '#1d4ed8', 'Resueltos': '#0f766e', 'Pendientes al final del año': '#b91c1c'}}
    title="Asuntos ingresados, resoltos e pendentes por 1.000 habitantes, todas as xurisdicións"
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
    yAxisTitle="meses"
    colorPalette={['#1d4ed8', '#7c3aed', '#b91c1c', '#0f766e']}
    title="Espera estimada por xurisdición: meses para resolver o pendente ao ritmo de cada ano (elaboración propia)"
/>

<p class="text-xs text-gray-500">A xurisdición penal resolve rápido porque a maioría dos seus asuntos son dilixencias dos xulgados de instrución que se arquivan pronto; en 2015 suprimíronse as faltas do Código Penal e baixou moito o número de asuntos penais. O social (despedimentos, reclamacións de cantidade, Seguridade Social) e o contencioso-administrativo (preitos coa Administración) son os que máis tardan.</p>

```sql tasas_jur
SELECT jurisdiccion, ingresados_por_1000_hab, tasa_resolucion, tasa_pendencia, tasa_congestion, meses_espera, en_tramite
FROM ${asuntos_es}
WHERE anio = (SELECT max(anio) FROM ${asuntos_es})
ORDER BY CASE jurisdiccion WHEN 'Total' THEN 9 ELSE 1 END, jurisdiccion
```

<DataTable data={tasas_jur} rows=all>
    <Column id=jurisdiccion title="Xurisdición" />
    <Column id=ingresados_por_1000_hab title="Ingresados por 1.000 hab." fmt=num1 />
    <Column id=en_tramite title="Pendentes a fin de ano" fmt=num0 />
    <Column id=tasa_resolucion title="Taxa de resolución" fmt=num2 />
    <Column id=tasa_pendencia title="Taxa de pendencia" fmt=num2 />
    <Column id=tasa_congestion title="Taxa de conxestión" fmt=num2 />
    <Column id=meses_espera title="Espera estimada (meses)" fmt=num1 contentType=bar barColor="#fecaca" />
</DataTable>

<p class="text-xs text-gray-500">Indicadores do CGPJ para {resumen[0]?.anio}. Taxa de resolución: resoltos entre ingresados (máis de 1, resólvese máis do que entra e a pila baixa). Taxa de pendencia: pendentes a fin de ano entre resoltos. Taxa de conxestión: pendentes ao inicio máis ingresados, entre resoltos.</p>

## Onde se espera máis?

```sql jurisdicciones
SELECT jurisdiccion, CASE jurisdiccion WHEN 'Total' THEN 0 WHEN 'Civil' THEN 1 WHEN 'Penal' THEN 2 WHEN 'Contencioso-administrativa' THEN 3 ELSE 4 END AS orden
FROM (SELECT DISTINCT jurisdiccion FROM mother.justicia_asuntos)
ORDER BY orden
```

<Dropdown data={jurisdicciones} name=jur value=jurisdiccion order=orden title="Xurisdición" defaultValue="Total" />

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

Co pendente e o resolto en {ccaa_extremos[0]?.anio} na xurisdición escollida ({inputs.jur.value}), a espera estimada máis longa é a de {ccaa_extremos[0]?.max_nombre} ({formatNumber(ccaa_extremos[0]?.max_meses, 1)} meses) e a máis curta a de {ccaa_extremos[0]?.min_nombre} ({formatNumber(ccaa_extremos[0]?.min_meses, 1)} meses).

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: CGPJ"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'meses_espera', title: 'Espera estimada (meses)', fmt: 'num1'},
        {id: 'ingresados_por_1000_hab', title: 'Ingresados por 1.000 hab.', fmt: 'num1'},
        {id: 'en_tramite', title: 'Pendentes', fmt: 'num0'}
    ]}
/>

<DataTable data={ccaa_espera} rows=all link=ruta showLinkCol=false>
    <Column id=comunidad title="Comunidade (TSX)" />
    <Column id=meses_espera title="Espera estimada (meses)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=ingresados_por_1000_hab title="Ingresados por 1.000 hab." fmt=num1 />
    <Column id=en_tramite_por_1000_hab title="Pendentes por 1.000 hab." fmt=num1 />
    <Column id=tasa_resolucion title="Taxa de resolución" fmt=num2 />
    <Column id=tasa_congestion title="Taxa de conxestión" fmt=num2 />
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
    yAxisTitle="meses"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Espera estimada por comunidade desde 2001 ({inputs.jur.value}, elaboración propia)"
/>

<p class="text-xs text-gray-500">Cada comunidade é o territorio do seu Tribunal Superior de Xustiza; o de Andalucía inclúe Ceuta e Melilla, e súmase a súa poboación. A espera é unha media de todo o traballo pendente: un despedimento urxente resólvese antes ca un preito ordinario, e un xulgado con moitos asuntos antigos atascados alonga a media.</p>

### A duración oficial: o que tardaron os asuntos rematados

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

O CGPJ tamén estima canto duraron, de media, os asuntos que se remataron cada ano en cada tipo de xulgado. En {contraste[0]?.anio} foron {formatNumber(contraste[0]?.social_oficial, 1)} meses nos xulgados do social (a estimación propia para toda a xurisdición social dá {formatNumber(contraste[0]?.social_propia, 1)}), {formatNumber(contraste[0]?.civil_oficial, 1)} en primeira instancia civil ({formatNumber(contraste[0]?.civil_propia, 1)} para toda a xurisdición civil) e {formatNumber(contraste[0]?.conten_oficial, 1)} nos xulgados do contencioso-administrativo ({formatNumber(contraste[0]?.conten_propia, 1)}). As dúas cifras miden cousas distintas: a oficial, o que tardou o que xa rematou; a propia, o que tardaría en saír o que espera.

<BarChart
    data={duraciones_es}
    x=organo
    y=meses
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#1d4ed8"
    yAxisTitle="meses"
    title="Duración media estimada dos asuntos rematados en {duraciones_es[0]?.anio}, por tipo de órgano (España)"
/>

<Dropdown data={organos} name=organo value=organo order=orden title="Tipo de órgano" defaultValue="Juzgados de lo social" />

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
    yAxisTitle="meses"
    title="{inputs.organo.value}: duración media estimada por comunidade en {duracion_ccaa[0]?.anio}"
/>

<LineChart
    data={duracion_serie}
    x=anio
    y=meses
    series=nombre
    xFmt="####"
    yFmt=num1
    yMin=0
    yAxisTitle="meses"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="{inputs.organo.value}: duración media estimada desde 2002 en España e algunhas comunidades"
/>

## Cantos preitos por habitante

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

A taxa de litixiosidade (asuntos que entran nos xulgados por cada 1.000 habitantes) foi en {provincias_extremos[0]?.anio} de {formatNumber(provincias_extremos[0]?.max_valor, 0)} en {provincias_extremos[0]?.max_nombre} e de {formatNumber(provincias_extremos[0]?.min_valor, 0)} en {provincias_extremos[0]?.min_nombre}. Contan todos os asuntos, tamén os penais que abre a policía ao denunciar un delito, así que as provincias con máis turismo e máis delitos rexistrados saen máis altas.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: CGPJ"
    title="Asuntos ingresados por 1.000 habitantes en cada provincia ({provincias_extremos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'ingresados_por_1000_hab', title: 'Ingresados por 1.000 hab.', fmt: 'num0'},
        {id: 'meses_espera', title: 'Espera estimada (meses)', fmt: 'num1'},
        {id: 'ingresados', title: 'Asuntos ingresados', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Datos provinciais do CGPJ, sen Ceuta nin Melilla. Asuntos dos xulgados con sede na provincia.</p>

## Cantos xuíces e policías hai?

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

Segundo o que cada país comunica a Eurostat, España tiña {formatNumber(personal_resumen[0]?.policias_es, 0)} policías por cada 100.000 habitantes en {personal_resumen[0]?.anio_policias} (mediana dos {personal_resumen[0]?.policias_paises} países europeos con dato: {formatNumber(personal_resumen[0]?.policias_mediana, 0)}); {personal_resumen[0]?.policias_mas} países teñen máis. En xuíces profesionais, {formatNumber(personal_resumen[0]?.jueces_es, 1)} por 100.000 habitantes en {personal_resumen[0]?.anio_jueces}, fronte a unha mediana de {formatNumber(personal_resumen[0]?.jueces_mediana, 1)}.

<BarChart
    data={policias_paises}
    x=pais
    y=policias_por_100k_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt=num0
    seriesColors={{'España': '#b91c1c', 'Otros países': '#9ca3af'}}
    yAxisTitle="por 100.000 habitantes"
    title="Policías por 100.000 habitantes (último ano de cada país)"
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
    yAxisTitle="por 100.000 habitantes"
    title="Xuíces profesionais por 100.000 habitantes (último ano de cada país)"
/>

<p class="text-xs text-gray-500">Eurostat (crim_just_job). A cifra de xuíces de España cae á metade entre 2016 ({formatNumber(personal_resumen[0]?.jueces_es_2016, 1)} por 100.000) e 2017 por un cambio no que España comunica, non porque haxa menos xuíces: compárese con cautela. Os países con xuíces de carreira desde novos (Alemaña, Europa central e do leste) teñen moitos máis por habitante que os que nomean xuíces a xuristas veteranos ou usan xuíces leigos. Os policías inclúen a Garda Civil e as policías autonómicas e locais.</p>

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
    yAxisTitle="por 100.000 habitantes"
    title="Policías por 100.000 habitantes: España e países de referencia"
/>

### Policías por comunidade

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

Co rexistro de persoal das administracións, en {policias_es[policias_es.length - 1]?.mes} había {formatNumber(policias_es[policias_es.length - 1]?.efectivos, 0)} axentes da Policía Nacional, a Garda Civil e as policías autonómicas, {formatNumber(policias_es[policias_es.length - 1]?.efectivos_por_100k_hab, 0)} por cada 100.000 habitantes, sen contar as policías locais.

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
    yAxisTitle="axentes por 100.000 habitantes"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Policía Nacional, Garda Civil e policías autonómicas por 100.000 habitantes"
/>

<p class="text-xs text-gray-500">Boletín estatístico do persoal ao servizo das administracións públicas (Ministerio de Política Territorial). Policías autonómicas: Ertzaintza, Mossos d'Esquadra, Policía Foral de Navarra e Policía Canaria. Os servizos centrais da Policía Nacional e a Garda Civil contan en Madrid; Ceuta e Melilla teñen moita presenza pola fronteira. As policías locais non se separan no boletín.</p>

## Cantas persoas hai en prisión?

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

España chegou a {formatNumber(presos_max[0]?.presos_por_100k_hab, 0)} presos por cada 100.000 habitantes en {presos_max[0]?.anio}, unha das taxas máis altas de Europa occidental. Desde entón baixou ata {formatNumber(presos_ult[0]?.presos_por_100k_hab, 0)} en {presos_ult[0]?.anio}, preto de Francia e Portugal e por riba de Alemaña e Italia.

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
    yAxisTitle="presos por 100.000 habitantes"
    title="Presos por 100.000 habitantes desde 1993"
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
    yAxisTitle="presos por 100.000 habitantes"
    title="Presos por 100.000 habitantes en Europa (último ano de cada país)"
/>

### Preventivos, mulleres e estranxeiros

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

A 31 de decembro de {situacion_ult[0]?.anio}, o {formatNumber(situacion_ult[0]?.pct_del_total, 0)} % dos presos ({formatNumber(situacion_ult[0]?.presos, 0)}) eran preventivos, á espera de xuízo ou de sentenza firme, fronte ao {formatNumber(situacion_ult[1]?.pct_del_total, 0)} % de 2008. O {formatNumber(presos_es[presos_es.length - 1]?.presos_extranjeros_pct, 0)} % dos presos eran estranxeiros e o {formatNumber(presos_es.filter(d => d.presos_mujeres_pct != null).slice(-1)[0]?.presos_mujeres_pct, 0)} % mulleres.

<BarChart
    data={situacion}
    x=anio
    y=presos
    series=situacion
    type=stacked100
    xFmt="####"
    seriesColors={{'Preventivos': '#f59e0b', 'Penados': '#1d4ed8', 'Medidas de seguridad y otras': '#9ca3af'}}
    title="Presos por situación procesual a 31 de decembro (% do total)"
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
    yAxisTitle="% dos presos"
    title="Estranxeiros e mulleres en % dos presos (España)"
/>

<p class="text-xs text-gray-500">A proporción de estranxeiros en prisión non se pode comparar sen máis co seu peso na poboación: hai presos estranxeiros que non residían en España e a poboación estranxeira é máis nova e con máis homes. O axuste por idade, sexo e visitantes está en <a class="underline" href="/gl/sociedad/criminalidad">Criminalidade</a>.</p>

### Por que delito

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
    yAxisTitle="% dos penados"
    title="Penados en prisión por delito principal a 31 de decembro de {delitos_ult[0]?.anio} (% do total)"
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
    yAxisTitle="penados por 100.000 habitantes"
    title="Penados en prisión por algúns delitos, por 100.000 habitantes"
/>

<p class="text-xs text-gray-500">Delito principal de cada penado (Código Penal de 1995). Os delitos de tráfico de drogas (contra a saúde pública) baixaron a menos da metade desde 2009; a violencia de xénero cóntase á parte desde 2012.</p>

### Prazas e ocupación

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

As prisións españolas non están cheas: en {ocupacion_ult[0]?.anio} os presos ocupaban o {formatNumber(ocupacion_ult[0]?.es, 0)} % das prazas oficiais. En {ocupacion_ult[0]?.paises_hacinados} dos {ocupacion_ult[0]?.paises} países europeos con dato hai máis presos que prazas, entre eles Francia e Italia.

<LineChart
    data={ocupacion}
    x=anio
    y=ocupacion_pct
    series=pais
    xFmt="####"
    yFmt='0"%"'
    legend=true
    yAxisTitle="presos en % das prazas"
    title="Ocupación das prisións: presos en % das prazas oficiais"
/>

### Por comunidade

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Instituciones Penitenciarias"
    title="Presos nas prisións de cada comunidade por 100.000 habitantes ({presos_ccaa[0]?.anio})"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'presos_por_100k_hab', title: 'Presos por 100.000 hab.', fmt: 'num0'},
        {id: 'presos', title: 'Presos', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Presos nas prisións situadas en cada comunidade a 31 de decembro, non presos naturais dela: as comunidades con grandes centros penitenciarios (Castela e León, Ceuta, Melilla) saen altas e as que teñen poucos, baixas. Poboación a 1 de xaneiro do ano seguinte.</p>

## O paradoxo presos/delitos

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

Dentro de España, presos e delitos non van á par. Entre 2010 e {paradoja_es_ult[0]?.anio_presos} os presos por habitante variaron un {formatNumber(paradoja_es_ult[0]?.var_presos, 0)} %, e as infraccións penais coñecidas por habitante, un {formatNumber(paradoja_es_ult[0]?.var_delitos, 0)} % ata {paradoja_es_ult[0]?.anio_delitos}. Nese tempo baixaron os roubos e o tráfico de drogas, que levan á prisión, e subiron as estafas por internet, que case nunca levan a ela.

Entre países, a pregunta é canta prisión se usa para unha mesma cantidade de delitos. Cunha cesta de delitos que todos os países contan de forma parecida (homicidios, roubos con violencia, roubos con forza e furtos), en {paradoja_resumen[0]?.anio} España tiña {formatNumber(paradoja_resumen[0]?.es, 1)} presos por cada 100 deses delitos rexistrados. É menos que a mediana dos {paradoja_resumen[0]?.paises} países europeos con dato ({formatNumber(paradoja_resumen[0]?.mediana, 1)}), que soben os países do leste, con moitos presos e poucos delitos rexistrados, pero bastante máis que os seus veciños do oeste: {formatNumber(paradoja_vecinos[0]?.fr, 1)} en Francia, {formatNumber(paradoja_vecinos[0]?.de, 1)} en Alemaña e {formatNumber(paradoja_vecinos[0]?.nl, 1)} nos Países Baixos. España rexistra {formatNumber(paradoja_resumen[0]?.cesta_es, 0)} delitos da cesta por 100.000 habitantes, fronte a {formatNumber(paradoja_vecinos[0]?.cesta_fr, 0)} en Francia e {formatNumber(paradoja_vecinos[0]?.cesta_de, 0)} en Alemaña, e ten máis presos por habitante ca ambas. Cos homicidios, a cifra que mellor se compara, sae o mesmo: {formatNumber(paradoja_resumen[0]?.homicidio_es, 0)} presos por cada homicidio anual por habitante, fronte a unha mediana europea de {formatNumber(paradoja_resumen[0]?.homicidio_mediana, 0)}.

<LineChart
    data={paradoja_es}
    x=anio
    y=indice
    series=serie
    xFmt="####"
    yFmt=num0
    seriesColors={{'Presos por 100.000 habitantes': '#7c3aed', 'Infracciones penales conocidas por 1.000 habitantes': '#b91c1c'}}
    yAxisTitle="índice, 2010 = 100"
    title="España: presos e delitos coñecidos por habitante (índice 2010 = 100)"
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
    yAxisTitle="presos por cada 100 delitos rexistrados da cesta"
    title="Presos por cada 100 homicidios, roubos e furtos rexistrados (último ano de cada país, elaboración propia)"
/>

<DataTable data={paradoja_paises} rows=all search=true>
    <Column id=pais title="País" />
    <Column id=anio title="Ano" fmt="####" />
    <Column id=presos_por_100k_hab title="Presos por 100.000 hab." fmt=num0 />
    <Column id=delitos_cesta_por_100k_hab title="Delitos da cesta por 100.000 hab." fmt=num0 />
    <Column id=homicidios_por_100k_hab title="Homicidios por 100.000 hab." fmt=num2 />
    <Column id=presos_por_100_delitos title="Presos por 100 delitos" fmt=num1 contentType=bar barColor="#ddd6fe" />
</DataTable>

<div class="not-prose rounded-lg border border-gray-300 bg-gray-50 dark:bg-gray-900/40 dark:border-gray-700 p-4 my-4 text-sm text-gray-800 dark:text-gray-100">
<p class="font-semibold mb-1">Como ler este indicador (elaboración propia)</p>
<ul class="list-disc ml-5 space-y-1">
<li>Divide as persoas presas un ano entre os delitos da cesta que a policía rexistrou ese ano. Non di cantos presos hai por cada delito nin se as penas son xustas: mide canta prisión emprega cada país para un volume dado de delincuencia rexistrada.</li>
<li>Inflúen a duración das penas (as condenas longas acumulan presos), a prisión preventiva e canto se denuncia. Os países nórdicos e do norte rexistran moitos furtos porque se denuncian máis, e iso baixa o seu cociente.</li>
<li>Os furtos de pouco valor que en España son delito leve poden non estar na cifra que España comunica a Eurostat; se fose así, a cesta de España sería algo baixa. Por iso dáse tamén o cociente cos homicidios, que non ten ese problema e dá un resultado parecido.</li>
<li>Método completo, fórmulas e exclusións en <a class="underline" href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/justicia.md">docs/elaboracion-propia/justicia.md</a>.</li>
</ul>
</div>

## Canto custa?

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

En {gasto_ult[0]?.anio} as administracións públicas españolas gastaron {formatNumber(gasto_ult[0]?.gasto_eur_hab_real, 0)} euros por habitante (en euros de {gasto_ult[0]?.anio_base}) en orde pública e seguridade: policía, tribunais, prisións e protección civil. A media da UE foi de {formatNumber(gasto_ult[0]?.ue_eur_hab_real, 0)} euros. En porcentaxe do PIB, España gasta un {formatNumber(gasto_ult[0]?.gasto_pib_pct, 1)} % e a UE un {formatNumber(gasto_ult[0]?.ue_pib_pct, 1)} %: cunha renda por habitante máis baixa, o mesmo esforzo dá menos euros.

<LineChart
    data={gasto_serie}
    x=anio
    y=gasto_eur_hab_real
    series=pais
    xFmt="####"
    yFmt=num0
    legend=true
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#111827', 'Alemania': '#9ca3af', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    yAxisTitle="euros por habitante, descontada a inflación"
    title="Gasto público en orde pública e seguridade por habitante, en euros de {gasto_ult[0]?.anio_base}"
/>

<BarChart
    data={gasto_funciones}
    x=anio
    y=gasto_eur_hab_real
    series=funcion
    type=stacked
    xFmt="####"
    yFmt=num0
    yAxisTitle="euros por habitante, descontada a inflación"
    title="España: en que se gasta a orde pública, euros por habitante de {gasto_ult[0]?.anio_base}"
/>

<DataTable data={gasto_comparado} rows=all>
    <Column id=funcion title="Función" />
    <Column id=espana title="España (€/hab.)" fmt=num0 />
    <Column id=ue title="UE-27 (€/hab.)" fmt=num0 />
    <Column id=espana_pib title="España (% PIB)" fmt=num2 />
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
    yAxisTitle="% do PIB"
    title="Gasto público en orde pública e seguridade en {gasto_ult[0]?.anio}, % do PIB"
/>

<p class="text-xs text-gray-500">Clasificación COFOG de Eurostat: gasto de todas as administracións (Estado, comunidades, concellos), con soldos, investimentos e compras. Tribunais inclúe a Administración de Xustiza e a fiscalía; policía, tamén a Garda Civil e as policías autonómicas e locais. Euros por habitante descontada a inflación co IPCH de cada país.</p>

---

## Fontes e notas

- **[CGPJ – Series estatísticas da actividade dos órganos xudiciais](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/Informes-por-territorios-sobre-la-actividad-de-los-organos-judiciales/)**: asuntos ingresados, resoltos e en trámite por Tribunal Superior de Xustiza, provincia e xurisdición desde 2001 (Series Asuntos e Series Asuntos por Provincias). Os datos de España non inclúen os órganos centrais. As taxas de resolución, pendencia e conxestión seguen a definición do CGPJ; a litixiosidade calcúlase co padrón do INE.
- **[CGPJ – Estimación dos tempos medios dos asuntos rematados](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estadistica-por-temas/Actividad-de-los-organos-judiciales/Estimacion-de-los-tiempos-medios-de-los-asuntos-terminados/)**: duración media estimada por tipo de órgano e comunidade desde 2002.
- **[Secretaría Xeral de Institucións Penitenciarias – Estatística da poboación reclusa](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Plan-Nacional-de-Estadistica-Judicial/Instituciones-Penitenciarias/Estadistica-de-la-Poblacion-Reclusa)** (publicada polo CGPJ): presos a 31 de decembro por comunidade, situación procesual e delito, 2006-2023. A táboa de situación procesual de 2011 repite a de 2012 e quitouse.
- **[Eurostat – Delincuencia e xustiza penal](https://ec.europa.eu/eurostat/databrowser/view/crim_pris_cap/default/table)**: presos e prazas (crim_pris_cap, e crim_pris_pop para 1993-2007), presos por nacionalidade (crim_pris_ctz) e por sexo e idade (crim_pris_age), xuíces, policías e persoal de prisións ([crim_just_job](https://ec.europa.eu/eurostat/databrowser/view/crim_just_job/default/table)) e delitos rexistrados pola policía ([crim_off_cat](https://ec.europa.eu/eurostat/databrowser/view/crim_off_cat/default/table)).
- **[Eurostat – Gasto das administracións públicas por función (gov_10a_exp)](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table)**: COFOG GF03 orde pública e seguridade e as súas subfuncións. Poboación de Eurostat e do Banco Mundial e IPCH de Eurostat para os euros por habitante reais.
- **[Ministerio de Política Territorial – Boletín estatístico do persoal ao servizo das administracións públicas](https://www.mptfp.gob.es/portal/funcionpublica/funcion-publica/rcp/boletin.html)**: efectivos da Policía Nacional, a Garda Civil e as policías autonómicas por comunidade.
- **[Ministerio do Interior – Portal Estatístico de Criminalidade](https://estadisticasdecriminalidad.ses.mir.es/)**: infraccións penais coñecidas por 1.000 habitantes, para a serie de España do paradoxo presos/delitos.
- Elaboración propia: espera estimada (pendentes entre resoltos, en meses) e presos por cada 100 delitos rexistrados. Método en [docs/elaboracion-propia/justicia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/justicia.md).

<LastRefreshed prefix="Datos actualizados" />
