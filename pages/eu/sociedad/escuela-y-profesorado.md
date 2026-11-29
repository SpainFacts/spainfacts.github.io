---
title: "Eskola barrutik: ikasgelak, irakasleak eta emaitzak"
description: "PISAren emaitzak autonomia-erkidegoka, errepikapena eta egokitasuna, ikasleak gelako eta irakasleko, irakasleen adina eta soldata, 0-2 urteko haur-eskola eta ikastetxe publikoetako ikasleko gastua, Espainia Europarekin eta ELGArekin alderatuta."
i18n_origen: 1dbe42fd3e97
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql pisa_ccaa
SELECT p.cod, p.nombre AS comunidad, '/eu' || t.ruta AS ruta, p.anio, p.competencia, p.grupo, p.puntuacion
FROM mother.escuela_pisa_ccaa p
LEFT JOIN mother.territorios t ON t.nivel = p.nivel AND t.cod = p.cod
```

```sql pisa_kpi
SELECT
    max(puntuacion) FILTER (WHERE cod_pais = 'ES' AND competencia = 'Matemáticas' AND grupo = 'Total' AND anio = 2022) AS mat_es,
    max(puntuacion) FILTER (WHERE cod_pais = 'ES' AND competencia = 'Matemáticas' AND grupo = 'Total' AND anio = 2018) AS mat_es_2018,
    max(puntuacion) FILTER (WHERE cod_pais = 'OECD' AND competencia = 'Matemáticas' AND grupo = 'Total' AND anio = 2018) AS mat_ocde_2018,
    max(puntuacion) FILTER (WHERE cod_pais = 'ES' AND competencia = 'Matemáticas' AND grupo = 'Chicas' AND anio = 2022) AS mat_chicas,
    max(puntuacion) FILTER (WHERE cod_pais = 'OECD' AND competencia = 'Matemáticas' AND grupo = 'Chicas' AND anio = 2022) AS mat_ocde_chicas
FROM mother.escuela_pisa_paises
```

```sql idoneidad_es
SELECT anio, curso, idoneidad_pct
FROM mother.escuela_idoneidad
WHERE cod = '00' AND edad = 15 AND sexo = 'Total' AND NOT es_avance
ORDER BY anio
```

```sql profesor_es
SELECT anio, curso, es_avance, alumnos_por_profesor, profesores, mujeres_pct, mayores_50_pct
FROM mother.escuela_profesorado
WHERE cod = '00' AND titularidad = 'Pública' AND NOT es_avance
ORDER BY anio
```

```sql infantil_es
SELECT anio, curso, escolarizacion_pct
FROM mother.escuela_infantil
WHERE cod = '00' AND edad = '0 a 2 años' AND sexo = 'Total' AND NOT es_avance
ORDER BY anio
```

# 🏫 Eskola barrutik: ikasgelak, irakasleak eta emaitzak

Zer ikasten duten 15 urteko ikasleek erkidego bakoitzean, zenbatek errepikatzen duten, zenbatek partekatzen duten ikasgela eta irakaslea, nork ematen dien eskola, zenbat kobratzen duen, zenbat haur txiki doazen haur-eskolara eta zenbat gastatzen duen erkidego bakoitzak ikastetxe publikoetako ikasle bakoitzeko. Hezkuntzaren datu orokorrak (eskola-uztea, ikasketa-maila, gastu osoa, LHko ikasleak) [Hezkuntza](/eu/sociedad/educacion) orrian daude, eta publikoaren eta itunpekoaren arteko alderaketa, [Publikoa eta pribatua](/eu/sociedad/publico-privado) orrian.

<Grid cols=4>
    <KpiCard
        title="PISA, matematika"
        value={pisa_kpi[0]?.mat_es}
        formattedValue="{formatNumber(pisa_kpi[0]?.mat_es, 0)} puntu"
        period="Espainia PISA 2022n · 2018an: {formatNumber(pisa_kpi[0]?.mat_es_2018, 0)} (ELGA: {formatNumber(pisa_kpi[0]?.mat_ocde_2018, 0)})"
        change={pisa_kpi[0]?.mat_es - pisa_kpi[0]?.mat_es_2018}
        changeUnit=" puntu"
        changePeriod="2018rekin alderatuta"
        direction="positive-up"
        source="INEE / ELGA"
    />
    <KpiCard
        title="Bere mailan dauden 15 urteko ikasleak"
        value={idoneidad_es.slice(-1)[0]?.idoneidad_pct}
        formattedValue="{formatNumber(idoneidad_es.slice(-1)[0]?.idoneidad_pct, 1)} %"
        period="egokitasun-tasa, {idoneidad_es.slice(-1)[0]?.curso} ikasturtea"
        change={(idoneidad_es.slice(-1)[0]?.idoneidad_pct - idoneidad_es.slice(-2)[0]?.idoneidad_pct)?.toFixed(1)}
        changeUnit="pp"
        changePeriod="aurreko ikasturtearekin alderatuta"
        direction="positive-up"
        source="Hezkuntza Ministerioa"
        sparklineData={idoneidad_es.map(d => ({...d, y: d.idoneidad_pct}))}
    />
    <KpiCard
        title="Ikasleak irakasleko publikoan"
        value={profesor_es.slice(-1)[0]?.alumnos_por_profesor}
        formattedValue="{formatNumber(profesor_es.slice(-1)[0]?.alumnos_por_profesor, 1)}"
        period="araubide orokorra, {profesor_es.slice(-1)[0]?.curso} ikasturtea · {formatNumber(profesor_es.slice(-1)[0]?.profesores, 0)} irakasle"
        change={(profesor_es.slice(-1)[0]?.alumnos_por_profesor - profesor_es.slice(-2)[0]?.alumnos_por_profesor)?.toFixed(1)}
        changeUnit=""
        changePeriod="aurreko ikasturtearekin alderatuta"
        direction="positive-down"
        source="Hezkuntza Ministerioa"
        sparklineData={profesor_es.map(d => ({...d, y: d.alumnos_por_profesor}))}
    />
    <KpiCard
        title="Eskolatutako 0-2 urteko haurrak"
        value={infantil_es.slice(-1)[0]?.escolarizacion_pct}
        formattedValue="{formatNumber(infantil_es.slice(-1)[0]?.escolarizacion_pct, 1)} %"
        period="eskolatze-tasa garbia, {infantil_es.slice(-1)[0]?.curso} ikasturtea"
        change={(infantil_es.slice(-1)[0]?.escolarizacion_pct - infantil_es.slice(-2)[0]?.escolarizacion_pct)?.toFixed(1)}
        changeUnit="pp"
        changePeriod="aurreko ikasturtearekin alderatuta"
        direction="positive-up"
        source="Hezkuntza Ministerioa"
        sparklineData={infantil_es.map(d => ({...d, y: d.escolarizacion_pct}))}
    />
</Grid>

<p class="text-xs text-gray-500">Tasak eta irakasleko ikasleak biztanleriaren edo ikasleen arabera doituta daude jada; gastua ikasleko ematen da eta euro konstantetan, inflazioa KPIarekin kenduta. PISAk 15 urteko ikasleak neurtzen ditu eta bere eskalak 500 puntuko ELGAko batez bestekoa zuen lehen edizioan; ELGAren arabera, 20 puntu inguru ikasturte bateko ikaskuntzaren parekoak dira.</p>

## Zer nota ateratzen du erkidego bakoitzak PISAn?

```sql pisa_mat_2022
SELECT cod, comunidad, ruta, puntuacion AS matematicas
FROM ${pisa_ccaa}
WHERE anio = 2022 AND competencia = 'Matemáticas' AND grupo = 'Total' AND cod <> '00'
ORDER BY matematicas DESC
```

```sql pisa_extremos
SELECT
    arg_max(comunidad, matematicas) AS mejor, max(matematicas) AS mejor_v,
    arg_min(comunidad, matematicas) AS peor, min(matematicas) AS peor_v,
    max(matematicas) - min(matematicas) AS rango,
    (SELECT max(puntuacion) FROM ${pisa_ccaa} WHERE anio = 2022 AND competencia = 'Matemáticas' AND grupo = 'Total' AND cod = '00') AS espana
FROM ${pisa_mat_2022}
WHERE cod NOT IN ('18', '19')
```

PISA 2022n, Espainiako matematikako batez bestekoa {formatNumber(pisa_extremos[0]?.espana, 0)} puntukoa izan zen. Erkidegoen artean, altuena {pisa_extremos[0]?.mejor} izan zen ({formatNumber(pisa_extremos[0]?.mejor_v, 0)}) eta baxuena {pisa_extremos[0]?.peor} ({formatNumber(pisa_extremos[0]?.peor_v, 0)}): {formatNumber(pisa_extremos[0]?.rango, 0)} puntuko aldea, Ceuta eta Melilla kontuan hartu gabe, guztien azpitik baitaude.

<MapaEspana
    data={pisa_mat_2022}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="matematicas"
    valueFmt="#,##0"
    link="ruta"
    colorPalette={['#fef3c7', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INEE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'matematicas', title: 'Matematika, PISA 2022', fmt: '#,##0'}
    ]}
/>

```sql pisa_evol
WITH m AS (
    SELECT cod, comunidad, anio, puntuacion
    FROM ${pisa_ccaa}
    WHERE competencia = 'Matemáticas' AND grupo = 'Total'
),
orden AS (
    SELECT cod, max(puntuacion) FILTER (WHERE anio = 2022) AS p2022, count(*) AS ediciones
    FROM m GROUP BY cod
)
SELECT m.comunidad, CAST(CAST(m.anio AS INTEGER) AS VARCHAR) AS edicion, m.puntuacion
FROM m JOIN orden o ON o.cod = m.cod
WHERE o.ediciones = 2
ORDER BY o.p2022 DESC, edicion
```

```sql pisa_cambio
SELECT
    count(*) FILTER (WHERE pisa_cambio_matematicas < 0) AS bajan,
    count(*) AS total,
    arg_min(nombre, pisa_cambio_matematicas) AS mas_baja, min(pisa_cambio_matematicas) AS mas_baja_v
FROM mother.escuela_ccaa_resumen
WHERE nivel = 'ccaa' AND pisa_cambio_matematicas IS NOT NULL
```

2018tik 2022ra, pandemia barne, matematikako batez bestekoa jaitsi egin zen bi edizioetan daturik duten {pisa_cambio[0]?.total} erkidegoetatik {pisa_cambio[0]?.bajan}etan; jaitsierarik handiena {pisa_cambio[0]?.mas_baja} erkidegoarena izan zen ({formatNumber(pisa_cambio[0]?.mas_baja_v, 0)} puntu).

<BarChart
    data={pisa_evol}
    x=comunidad
    y=puntuacion
    series=edicion
    type=grouped
    swapXY=true
    sort=false
    yMin=380
    yFmt='#,##0'
    colorPalette={['#93c5fd', '#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="PISAko matematikako batez bestekoa erkidegoka, 2018 eta 2022"
/>

```sql pisa_paises
SELECT
    CASE WHEN cod_pais = 'OECD' THEN 'Media OCDE' ELSE pais END AS territorio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS edicion,
    puntuacion
FROM mother.escuela_pisa_paises
WHERE competencia = 'Matemáticas' AND grupo = 'Total'
  AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'OECD', 'FI', 'NL', 'PL', 'EE', 'IE')
ORDER BY edicion, puntuacion DESC
```

<BarChart
    data={pisa_paises}
    x=territorio
    y=puntuacion
    series=edicion
    type=grouped
    swapXY=true
    sort=false
    yMin=380
    yFmt='#,##0'
    colorPalette={['#cbd5e1', '#0f766e']}
    title="PISAko matematikako batez bestekoa: Espainia eta beste herrialde batzuk, 2018 eta 2022"
/>

<p class="text-xs text-gray-500">PISA 2018n Espainiako irakurmena ez zen argitaratu erantzunetan anomaliak zeudelako, eta 2022ko txosten espainiarrean matematikako batez bestekoa baino ez dator taulan erkidegoka; irakurmenekoa eta zientzietakoa datu gisa irakur ezin diren irudietan daude. 2022ko ELGAko batez bestekoa ez dago taula horretan. Madrilgo Erkidegoaren 2018ko matematikako batez bestekoa kanpoan utzi da, txostenaren taulak bere ordenatik kanpo jartzen duelako eta ezin izan delako egiaztatu.</p>

## Zenbateko aldea dago publikoaren eta pribatuaren, mutilen eta nesken eta bertakoen eta etorkinen artean?

```sql pisa_grupos
SELECT
    comunidad,
    max(puntuacion) FILTER (WHERE grupo = 'Pública') AS publica,
    max(puntuacion) FILTER (WHERE grupo = 'Privada') AS privada,
    max(puntuacion) FILTER (WHERE grupo = 'Privada') - max(puntuacion) FILTER (WHERE grupo = 'Pública') AS brecha_titularidad,
    max(puntuacion) FILTER (WHERE grupo = 'Chicos') - max(puntuacion) FILTER (WHERE grupo = 'Chicas') AS brecha_sexo,
    max(puntuacion) FILTER (WHERE grupo = 'Nativos') - max(puntuacion) FILTER (WHERE grupo = 'Inmigrantes') AS brecha_inmigrante
FROM ${pisa_ccaa}
WHERE anio = 2022 AND competencia = 'Matemáticas'
GROUP BY comunidad
ORDER BY brecha_titularidad DESC
```

```sql pisa_grupos_es
SELECT * FROM ${pisa_grupos} WHERE comunidad = 'España'
```

```sql pisa_titularidad_graf
SELECT comunidad, 'Pública' AS titularidad, publica AS puntuacion, brecha_titularidad FROM ${pisa_grupos}
UNION ALL
SELECT comunidad, 'Privada', privada, brecha_titularidad FROM ${pisa_grupos}
ORDER BY brecha_titularidad DESC, titularidad DESC
```

Matematikan, Espainiako ikastetxe pribatuetako ikasleek (itunpekoak eta itunik gabekoak) {formatNumber(pisa_grupos_es[0]?.brecha_titularidad, 0)} puntu gehiago atera zituzten publikokoek baino; mutilek, {formatNumber(pisa_grupos_es[0]?.brecha_sexo, 0)} gehiago neskek baino; eta bertakoek, {formatNumber(pisa_grupos_es[0]?.brecha_inmigrante, 0)} gehiago ikasle etorkinek baino. Alde gordinak dira: INEEren txostenak berak erakusten du publikoaren eta pribatuaren arteko aldea asko murrizten dela familien eta ikastetxeen maila sozial, ekonomiko eta kulturala kenduta.

<BarChart
    data={pisa_titularidad_graf}
    x=comunidad
    y=puntuacion
    series=titularidad
    type=grouped
    swapXY=true
    sort=false
    yMin=360
    yFmt='#,##0'
    colorPalette={['#0369a1', '#f59e0b']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Matematika PISA 2022n ikastetxearen titulartasunaren arabera (maila sozioekonomikoa kendu gabe)"
/>

<DataTable data={pisa_grupos} rows=all>
    <Column id=comunidad title="Lurraldea"/>
    <Column id=brecha_titularidad title="Pribatua − publikoa" fmt='+#,##0;-#,##0'/>
    <Column id=brecha_sexo title="Mutilak − neskak" fmt='+#,##0;-#,##0'/>
    <Column id=brecha_inmigrante title="Bertakoak − etorkinak" fmt='+#,##0;-#,##0'/>
</DataTable>

## Zenbat ikaslek errepikatzen dute ikasturtea?

```sql idoneidad_ccaa
SELECT nombre AS comunidad, curso, idoneidad_pct / 100 AS idoneidad
FROM mother.escuela_idoneidad
WHERE nivel = 'ccaa' AND edad = 15 AND sexo = 'Total'
  AND anio = (SELECT max(anio) FROM mother.escuela_idoneidad WHERE NOT es_avance)
ORDER BY idoneidad DESC
```

```sql idoneidad_hitos
SELECT
    arg_min(idoneidad_pct, anio) FILTER (WHERE anio >= 2000) AS v_min,
    CAST(arg_min(anio, idoneidad_pct) FILTER (WHERE anio >= 2000) AS INTEGER) AS anio_min,
    arg_max(idoneidad_pct, anio) AS v_ult,
    arg_max(curso, anio) AS curso_ult
FROM ${idoneidad_es}
```

Egokitasun-tasa adin jakin bateko ikasleetatik dagokien mailan daudenen ehunekoa da, hau da, errepikatu ez dutenena. 15 urterekin {idoneidad_hitos[0]?.anio_min - 1}-{String(idoneidad_hitos[0]?.anio_min).slice(2)} ikasturtean jo zuen hondoa, % {formatNumber(idoneidad_hitos[0]?.v_min, 1)}ekin, eta {idoneidad_hitos[0]?.curso_ult} ikasturtean % {formatNumber(idoneidad_hitos[0]?.v_ult, 1)}ra iritsi zen: errepikapena asko jaitsi da, neurri batean pandemiaz geroztik onartutako mailaz igotzeko arauengatik.

```sql idoneidad_edades
SELECT anio, CAST(CAST(edad AS INTEGER) AS VARCHAR) || ' años' AS edad, idoneidad_pct / 100 AS idoneidad
FROM mother.escuela_idoneidad
WHERE cod = '00' AND sexo = 'Total' AND NOT es_avance
ORDER BY anio, edad
```

<Grid cols=2>
    <LineChart
        data={idoneidad_edades}
        x=anio
        y=idoneidad
        series=edad
        yFmt=pct0
        xFmt="####"
        colorPalette={['#bfdbfe', '#93c5fd', '#3b82f6', '#1d4ed8', '#1e3a8a']}
        title="Egokitasun-tasa adinaren arabera Espainian"
    />
    <BarChart
        data={idoneidad_ccaa}
        x=comunidad
        y=idoneidad
        swapXY=true
        sort=false
        yFmt=pct0
        fillColor="#1d4ed8"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Dagokien mailan dauden 15 urteko ikasleak, {idoneidad_ccaa[0]?.curso} ikasturtea"
    />
</Grid>

```sql repetidores_eso
SELECT anio, titularidad, repetidores_pct / 100 AS repetidores
FROM mother.escuela_repetidores
WHERE cod = '00' AND etapa = 'ESO' AND curso_grado = 'Todos'
  AND titularidad IN ('Pública', 'Privada concertada', 'Privada no concertada')
  AND NOT es_avance
ORDER BY anio, titularidad
```

```sql graduado_ccaa
SELECT nombre AS comunidad, curso, graduado_eso_pct / 100 AS graduado
FROM mother.escuela_graduado_eso
WHERE nivel = 'ccaa' AND sexo = 'Total'
  AND anio = (SELECT max(anio) FROM mother.escuela_graduado_eso)
ORDER BY graduado DESC
```

```sql graduado_es
SELECT anio, sexo, graduado_eso_pct / 100 AS graduado
FROM mother.escuela_graduado_eso
WHERE cod = '00' AND sexo IN ('Hombres', 'Mujeres')
ORDER BY anio, sexo
```

<Grid cols=2>
    <LineChart
        data={repetidores_eso}
        x=anio
        y=repetidores
        series=titularidad
        yFmt=pct1
        xFmt="####"
        colorPalette={['#0369a1', '#f59e0b', '#a855f7']}
        title="DBHn ikasturtea errepikatzen duten ikasleak, ikastetxe motaren arabera"
    />
    <LineChart
        data={graduado_es}
        x=anio
        y=graduado
        series=sexo
        yFmt=pct0
        xFmt="####"
        colorPalette={['#0f766e', '#be185d']}
        title="DBHko graduatu-tasa gordina, sexuaren arabera"
    />
</Grid>

<BarChart
    data={graduado_ccaa}
    x=comunidad
    y=graduado
    swapXY=true
    sort=false
    yFmt=pct0
    fillColor="#0f766e"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="DBHko graduatu-tasa gordina erkidegoka, {graduado_ccaa[0]?.curso} ikasturtea"
/>

<p class="text-xs text-gray-500">Graduatu-tasa gordina: bide arruntetik DBHko titulua lortu dutenak, amaitzeko adin teorikoko biztanleriarekiko. Ez da «gainditzen duten ikasleen ehunekoa», eta beste erkidego edo herrialde batzuetatik datozen ikasleek eragina izan dezakete.</p>

## Zenbat ikasle daude ikasgela bakoitzean?

```sql aulas_es
SELECT anio, etapa || ' · ' || titularidad AS serie, alumnos_por_grupo
FROM mother.escuela_aulas
WHERE cod = '00' AND etapa IN ('Primaria', 'ESO') AND titularidad IN ('Pública', 'Privada concertada')
  AND NOT es_avance
ORDER BY anio, serie
```

```sql aulas_ccaa
SELECT nombre AS comunidad, curso, alumnos_por_grupo
FROM mother.escuela_aulas
WHERE nivel = 'ccaa' AND etapa = 'ESO' AND titularidad = 'Pública'
  AND anio = (SELECT max(anio) FROM mother.escuela_aulas WHERE NOT es_avance)
ORDER BY alumnos_por_grupo DESC
```

```sql aulas_hitos
SELECT
    max(alumnos_por_grupo) FILTER (WHERE etapa = 'ESO' AND titularidad = 'Pública' AND anio = (SELECT max(anio) FROM mother.escuela_aulas WHERE NOT es_avance)) AS eso_publica,
    max(alumnos_por_grupo) FILTER (WHERE etapa = 'ESO' AND titularidad = 'Privada concertada' AND anio = (SELECT max(anio) FROM mother.escuela_aulas WHERE NOT es_avance)) AS eso_concertada,
    max(alumnos_por_grupo) FILTER (WHERE etapa = 'Primaria' AND titularidad = 'Pública' AND anio = (SELECT max(anio) FROM mother.escuela_aulas WHERE NOT es_avance)) AS primaria_publica,
    max(curso) FILTER (WHERE anio = (SELECT max(anio) FROM mother.escuela_aulas WHERE NOT es_avance)) AS curso
FROM mother.escuela_aulas
WHERE cod = '00'
```

{aulas_hitos[0]?.curso} ikasturtean, ikastetxe publikoko DBHko talde batek {formatNumber(aulas_hitos[0]?.eso_publica, 1)} ikasle zituen batez beste, itunpekoan {formatNumber(aulas_hitos[0]?.eso_concertada, 1)} zeuden bitartean; lehen hezkuntza publikoan, {formatNumber(aulas_hitos[0]?.primaria_publica, 1)}.

<Grid cols=2>
    <LineChart
        data={aulas_es}
        x=anio
        y=alumnos_por_grupo
        series=serie
        yFmt='#,##0.0'
        xFmt="####"
        colorPalette={['#0369a1', '#f59e0b', '#7dd3fc', '#fcd34d']}
        title="Ikasleak taldeko Espainian"
    />
    <BarChart
        data={aulas_ccaa}
        x=comunidad
        y=alumnos_por_grupo
        swapXY=true
        sort=false
        yFmt='#,##0.0'
        fillColor="#0369a1"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Ikasleak taldeko DBH publikoan, {aulas_ccaa[0]?.curso} ikasturtea"
    />
</Grid>

```sql aulas_ocde
SELECT
    CASE WHEN cod_pais = 'OECD' THEN 'Media OCDE' ELSE pais END AS territorio,
    nivel_educativo,
    alumnos_por_clase,
    CAST(anio AS INTEGER) AS anio
FROM mother.escuela_ocde_aulas
WHERE titularidad = 'Todos'
  AND anio = (SELECT max(anio) FROM mother.escuela_ocde_aulas WHERE cod_pais = 'ES')
ORDER BY nivel_educativo, alumnos_por_clase DESC
```

<BarChart
    data={aulas_ocde}
    x=territorio
    y=alumnos_por_clase
    series=nivel_educativo
    type=grouped
    swapXY=true
    sort=false
    yFmt='#,##0.0'
    colorPalette={['#0369a1', '#7dd3fc']}
    title="Ikasleak gelako {aulas_ocde[0]?.anio}an: Espainia eta beste herrialde batzuk"
/>

<p class="text-xs text-gray-500">«Unitatea» elkarrekin eskola jasotzen duen ikasle taldea da (Hezkuntza Ministerioa). ELGAk bere metodologiarekin kalkulatzen ditu gelako ikasleak; horregatik, haren zifrak ez datoz bat zehatz-mehatz Ministerioarenekin.</p>

## Nork ematen du eskola?

```sql prof_tit
SELECT anio, titularidad, alumnos_por_profesor, mujeres_pct / 100 AS mujeres
FROM mother.escuela_profesorado
WHERE cod = '00' AND titularidad IN ('Pública', 'Privada') AND NOT es_avance
ORDER BY anio, titularidad
```

```sql prof_ccaa
SELECT nombre AS comunidad, curso, alumnos_por_profesor, mujeres_pct / 100 AS mujeres, mayores_50_pct / 100 AS mayores_50
FROM mother.escuela_profesorado
WHERE nivel = 'ccaa' AND titularidad = 'Pública'
  AND anio = (SELECT max(anio) FROM mother.escuela_profesorado WHERE mayores_50_pct IS NOT NULL)
ORDER BY alumnos_por_profesor DESC
```

```sql prof_hitos
SELECT
    arg_max(profesores, anio) FILTER (WHERE titularidad = 'Todos') AS profesores,
    arg_max(curso, anio) FILTER (WHERE titularidad = 'Todos') AS curso,
    arg_max(mujeres_pct, anio) FILTER (WHERE titularidad = 'Todos' AND mujeres_pct IS NOT NULL) AS mujeres,
    arg_max(mayores_50_pct, anio) FILTER (WHERE titularidad = 'Todos' AND mayores_50_pct IS NOT NULL) AS mayores_50,
    arg_max(curso, anio) FILTER (WHERE titularidad = 'Todos' AND mayores_50_pct IS NOT NULL) AS curso_edad,
    arg_max(alumnos_por_profesor, anio) FILTER (WHERE titularidad = 'Pública') AS app_publica,
    arg_max(alumnos_por_profesor, anio) FILTER (WHERE titularidad = 'Privada') AS app_privada
FROM mother.escuela_profesorado
WHERE cod = '00' AND NOT es_avance
```

{prof_hitos[0]?.curso} ikasturtean {formatNumber(prof_hitos[0]?.profesores, 0)} irakaslek ematen zuten eskola araubide orokorreko irakaskuntzetan. % {formatNumber(prof_hitos[0]?.mujeres, 1)} emakumeak dira eta, {prof_hitos[0]?.curso_edad} ikasturtean, % {formatNumber(prof_hitos[0]?.mayores_50, 1)}k 50 urte edo gehiago zituen. Publikoak {formatNumber(prof_hitos[0]?.app_publica, 1)} ikasle ditu irakasleko, eta pribatuak {formatNumber(prof_hitos[0]?.app_privada, 1)}.

<Grid cols=2>
    <LineChart
        data={prof_tit}
        x=anio
        y=alumnos_por_profesor
        series=titularidad
        yFmt='#,##0.0'
        xFmt="####"
        colorPalette={['#f59e0b', '#0369a1']}
        title="Ikasleak irakasleko Espainian"
    />
    <BarChart
        data={prof_ccaa}
        x=comunidad
        y=alumnos_por_profesor
        swapXY=true
        sort=false
        yFmt='#,##0.0'
        fillColor="#0369a1"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Ikasleak irakasleko publikoan, {prof_ccaa[0]?.curso} ikasturtea"
    />
</Grid>

```sql prof_ue
SELECT
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    CAST(anio AS INTEGER) AS anio,
    alumnos_por_docente,
    mayores_50_pct / 100 AS mayores_50
FROM mother.escuela_ue_profesorado
WHERE isced11 = 'ED1'
  AND anio = (SELECT max(anio) FROM mother.escuela_ue_profesorado WHERE cod_pais = 'ES' AND isced11 = 'ED1' AND mayores_50_pct IS NOT NULL)
ORDER BY mayores_50 DESC
```

<Grid cols=2>
    <BarChart
        data={prof_ue}
        x=territorio
        y=mayores_50
        swapXY=true
        sort=false
        yFmt=pct0
        fillColor="#7c3aed"
        title="50 urte edo gehiagoko lehen hezkuntzako irakasleak, {prof_ue[0]?.anio}"
    />
    <BarChart
        data={prof_ue}
        x=territorio
        y=alumnos_por_docente
        swapXY=true
        yFmt='#,##0.0'
        fillColor="#0369a1"
        title="Ikasleak irakasleko lehen hezkuntzan, {prof_ue[0]?.anio}"
    />
</Grid>

<p class="text-xs text-gray-500">Ministerioaren irakasleko ikasleak: araubide orokorreko ikasleak irakasleen artean (pertsonak). Eurostatek lanaldi osoko baliokideetan kalkulatzen ditu. Ministerioak ez du EDUCAbasen argitaratzen irakasleen behin-behinekotasuna erkidegoka; horregatik, ez da sartzen.</p>

## Zenbat kobratzen du irakasle batek?

```sql salarios
SELECT
    CASE WHEN cod_pais = 'OECD' THEN 'Media OCDE' ELSE pais END AS territorio,
    CAST(anio AS INTEGER) AS anio,
    salario_inicial_usd_ppa,
    salario_15_anios_usd_ppa,
    salario_maximo_usd_ppa,
    horas_lectivas_anio
FROM mother.escuela_ocde_docentes
WHERE nivel_educativo = 'Secundaria inferior (ESO)' AND salario_15_anios_usd_ppa IS NOT NULL
ORDER BY salario_15_anios_usd_ppa DESC
```

```sql salarios_graf
SELECT territorio, '1. Al empezar' AS momento, salario_inicial_usd_ppa AS salario, salario_15_anios_usd_ppa AS orden FROM ${salarios}
UNION ALL SELECT territorio, '2. Con 15 años de experiencia', salario_15_anios_usd_ppa, salario_15_anios_usd_ppa FROM ${salarios}
UNION ALL SELECT territorio, '3. Máximo de la escala', salario_maximo_usd_ppa, salario_15_anios_usd_ppa FROM ${salarios}
ORDER BY orden DESC, momento
```

```sql salarios_es
SELECT
    max(salario_inicial_usd_ppa) FILTER (WHERE territorio = 'España') AS ini_es,
    max(salario_inicial_usd_ppa) FILTER (WHERE territorio = 'Media OCDE') AS ini_ocde,
    max(salario_maximo_usd_ppa) FILTER (WHERE territorio = 'España') AS max_es,
    max(salario_maximo_usd_ppa) FILTER (WHERE territorio = 'Media OCDE') AS max_ocde,
    max(horas_lectivas_anio) FILTER (WHERE territorio = 'España') AS horas_es,
    max(horas_lectivas_anio) FILTER (WHERE territorio = 'Media OCDE') AS horas_ocde,
    max(anio) AS anio
FROM ${salarios}
```

ELGAren arabera, Espainiako ikastetxe publikoko DBHko irakasle baten araudiko soldata ({salarios_es[0]?.anio}) {formatNumber(salarios_es[0]?.ini_es, 0)} dolarrekoa da urtean hasieran, erosahalmenaren parekotasunean bihurtuta, ELGAko {formatNumber(salarios_es[0]?.ini_ocde, 0)}eko batez bestekoaren aldean. Eskalaren goienean {formatNumber(salarios_es[0]?.max_es, 0)}ra iristen da (ELGA: {formatNumber(salarios_es[0]?.max_ocde, 0)}). Araudiko eskola-orduak {formatNumber(salarios_es[0]?.horas_es, 0)} dira urtean (ELGA: {formatNumber(salarios_es[0]?.horas_ocde, 0)}).

<BarChart
    data={salarios_graf}
    x=territorio
    y=salario
    series=momento
    type=grouped
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#bfdbfe', '#3b82f6', '#1e3a8a']}
    title="DBHko irakasleen urteko araudiko soldata publikoan (dolarrak erosahalmenaren parekotasunean)"
/>

<p class="text-xs text-gray-500">Urteko araudiko soldata gordina, kualifikazio ohikoenarekin, aparteko ordainsariak eta osagarri orokorrak barne, ELGAren arabera (Education at a Glance). Espainian erkidegoen artean aldatzen da osagarri autonomikoengatik; Ministerioak ez du argitaratzen irakasleen ordainsarien serie ofizialik erkidegoka.</p>

## 0-2 urteko haur-eskola

```sql infantil_ccaa
SELECT cod, nombre AS comunidad, curso, escolarizacion_pct / 100 AS escolarizacion
FROM mother.escuela_infantil
WHERE nivel = 'ccaa' AND edad = '0 a 2 años' AND sexo = 'Total'
  AND anio = (SELECT max(anio) FROM mother.escuela_infantil WHERE NOT es_avance)
ORDER BY escolarizacion DESC
```

```sql infantil_edades
SELECT anio, edad, escolarizacion_pct / 100 AS escolarizacion
FROM mother.escuela_infantil
WHERE cod = '00' AND sexo = 'Total' AND edad <> '0 a 2 años' AND NOT es_avance
ORDER BY anio, edad
```

```sql infantil_hitos
SELECT
    arg_max(escolarizacion_pct, anio) AS v_ult, arg_max(curso, anio) AS curso_ult,
    max(escolarizacion_pct) FILTER (WHERE anio = 2006) AS v2006
FROM ${infantil_es}
```

{infantil_hitos[0]?.curso_ult} ikasturtean, 0-2 urteko haurren % {formatNumber(infantil_hitos[0]?.v_ult, 1)} baimendutako haur-eskola batean zegoen matrikulatuta; 2005-06an % {formatNumber(infantil_hitos[0]?.v2006, 1)} zen. Zifra asko aldatzen da erkidegoen artean eta adinarekin: 2 urterekin gehienak eskolatuta daude, eta urtebetetik behera, oso gutxi.

<Grid cols=2>
    <LineChart
        data={infantil_edades}
        x=anio
        y=escolarizacion
        series=edad
        yFmt=pct0
        xFmt="####"
        colorPalette={['#1e3a8a', '#3b82f6', '#bfdbfe']}
        title="Eskolatze-tasa garbia adinaren arabera Espainian"
    />
    <BarChart
        data={infantil_ccaa}
        x=comunidad
        y=escolarizacion
        swapXY=true
        sort=false
        yFmt=pct0
        fillColor="#db2777"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Eskolatutako 0-2 urteko haurrak, {infantil_ccaa[0]?.curso} ikasturtea"
    />
</Grid>

```sql infantil_ue
SELECT
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    anio,
    en_infantil_pct / 100 AS en_infantil
FROM mother.escuela_ue_infantil
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, territorio
```

<LineChart
    data={infantil_ue}
    x=anio
    y=en_infantil
    series=territorio
    yFmt=pct0
    xFmt="####"
    colorPalette={['#64748b', '#0ea5e9', '#16a34a', '#b91c1c', '#1d4ed8', '#a855f7']}
    title="3 urtetik beherakoak haur-hezkuntza formalean: Espainia eta Europa"
/>

<p class="text-xs text-gray-500">Europako seriea etxeei egindako inkesta batetik dator (EU-SILC) eta haurtzaindegietara edo haur-eskoletara asteko edozein joan-etorri zenbatzen du; Ministerioarenak baimendutako ikastetxeetako matrikulak zenbatzen ditu. Horregatik ez datoz bat.</p>

## Ikasleko gastua eta emaitzak: elkarrekin doaz?

```sql gasto_ccaa
SELECT ccaa AS comunidad, anio, gasto_por_alumno_eur_real, anio_base
FROM mother.escuela_gasto_ccaa
WHERE gasto_por_alumno_eur_real IS NOT NULL AND anio >= 2008
ORDER BY anio, comunidad
```

```sql resumen
SELECT
    nombre AS comunidad,
    pisa_matematicas_2022,
    pisa_matematicas_2018,
    pisa_cambio_matematicas,
    gasto_alumno_medio_eur_real,
    anio_base,
    alumnos_por_profesor_publica,
    alumnos_por_grupo_eso_publica,
    idoneidad_15_pct / 100 AS idoneidad_15,
    repetidores_eso_pct / 100 AS repetidores_eso,
    pisa_esperada_por_gasto,
    pisa_diferencia_esperada
FROM mother.escuela_ccaa_resumen
WHERE nivel = 'ccaa'
ORDER BY pisa_matematicas_2022 DESC
```

```sql gasto_hitos
SELECT
    arg_max(comunidad, gasto_alumno_medio_eur_real) AS mas, max(gasto_alumno_medio_eur_real) AS mas_v,
    arg_min(comunidad, gasto_alumno_medio_eur_real) AS menos, min(gasto_alumno_medio_eur_real) AS menos_v,
    max(anio_base) AS anio_base,
    corr(gasto_alumno_medio_eur_real, pisa_matematicas_2022) AS correlacion,
    arg_max(comunidad, pisa_diferencia_esperada) AS sobre, max(pisa_diferencia_esperada) AS sobre_v,
    arg_min(comunidad, pisa_diferencia_esperada) AS bajo, min(pisa_diferencia_esperada) AS bajo_v
FROM ${resumen}
WHERE gasto_alumno_medio_eur_real IS NOT NULL
```

Egileak egina: erkidego bakoitzeko hezkuntza-sailak, 2013 eta 2022 artean batez beste, ikastetxe publikoko ikasleko {formatNumber(gasto_hitos[0]?.menos_v, 0)} € gastatu zituen {gasto_hitos[0]?.menos} erkidegoan, eta {formatNumber(gasto_hitos[0]?.mas_v, 0)} € {gasto_hitos[0]?.mas} erkidegoan ({gasto_hitos[0]?.anio_base}ko eurotan). Gastu horren eta PISA 2022ko matematikako batez bestekoaren arteko korrelazioa {formatNumber(gasto_hitos[0]?.correlacion, 2)} da: gehiago gastatzeak emaitza hobeak dakartza, baina neurri batean bakarrik. Erlazio hori hobekien laburtzen duen zuzenarekiko, {gasto_hitos[0]?.sobre} erkidegoak bere gastuagatik «legokiokeena» baino {formatNumber(gasto_hitos[0]?.sobre_v, 0)} puntu gehiago ateratzen ditu, eta {gasto_hitos[0]?.bajo} erkidegoak {formatNumber(-gasto_hitos[0]?.bajo_v, 0)} gutxiago. Ez da kausa-erlazioa: eragina dute familien maila sozioekonomikoak, itunpekoko ikasleen proportzioak, bizi-kostuak eta biztanleriaren sakabanaketak.

<ScatterPlot
    data={resumen.filter(d => d.gasto_alumno_medio_eur_real)}
    x=gasto_alumno_medio_eur_real
    y=pisa_matematicas_2022
    series=comunidad
    xFmt='#,##0" €"'
    yFmt='#,##0'
    xAxisTitle="Ikastetxe publikoko ikasleko batez besteko gastua, 2013-2022 (euro konstanteak)"
    yAxisTitle="Matematika, PISA 2022"
    title="Ikasleko gastua eta PISAko emaitzak erkidegoka"
/>

<LineChart
    data={gasto_ccaa}
    x=anio
    y=gasto_por_alumno_eur_real
    series=comunidad
    yFmt='#,##0" €"'
    xFmt="####"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Hezkuntza-sailaren gastua ikastetxe publikoko ikasleko ({gasto_ccaa[0]?.anio_base}ko euroak)"
/>

<DataTable data={resumen} rows=all>
    <Column id=comunidad title="Erkidegoa"/>
    <Column id=pisa_matematicas_2022 title="PISA mat. 2022" fmt='#,##0'/>
    <Column id=pisa_cambio_matematicas title="Aldaketa 2018tik" fmt='+#,##0;-#,##0'/>
    <Column id=gasto_alumno_medio_eur_real title="Ikasleko gastua (€ errealak)" fmt='#,##0'/>
    <Column id=pisa_diferencia_esperada title="Gastuagatik espero zenaren gainetik" fmt='+#,##0;-#,##0'/>
    <Column id=alumnos_por_profesor_publica title="Ikasleak irakasleko (publikoa)" fmt='#,##0.0'/>
    <Column id=alumnos_por_grupo_eso_publica title="Ikasleak DBHko taldeko (publikoa)" fmt='#,##0.0'/>
    <Column id=idoneidad_15 title="Egokitasuna 15 urterekin" fmt=pct0/>
    <Column id=repetidores_eso title="DBHko errepikatzaileak" fmt=pct1/>
</DataTable>

<p class="text-xs text-gray-500">Ikasleko gastua: hezkuntza-sailak unibertsitatez kanpoko irakaskuntzan gastatzen duena, itunengatik eta pribatuari emandako diru-laguntzengatik ordaintzen duena kenduta, ikastetxe publikoetako ikasleen artean zatituta (egileak egina, Ministerioaren Hezkuntzako Gastu Publikoaren Estatistikatik eta Unibertsitatez kanpoko Irakaskuntzen Estatistikatik abiatuta). Ez ditu barne hartzen udalek eta Ministerioak gastatzen dutena. Ceutak eta Melillak ez dute hezkuntza-sailik eta kanpoan geratzen dira. Zuzena 17 erkidegoekin doitzen da. Baliabideak eta eskola-ibilbidea 2021-22 ikasturtekoak dira, probarena. Metodo osoa biltegian (docs/elaboracion-propia/escuela.md).</p>

---

**Iturriak:** Hezkuntza, Lanbide Heziketa eta Kirol Ministerioa, EDUCAbase: [egokitasun-tasak](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-idoneidad&file=pcaxis&l=s0), [ikasle errepikatzaileak](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-repetidores&file=pcaxis&l=s0), [DBHko graduatuak](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/resultados/series/alumnado&file=pcaxis&l=s0), [eskolatze-tasak](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-escolar&file=pcaxis&l=s0), [ikasleak unitateko](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/centros/centrosyunid/series/unidades&file=pcaxis&l=s0), [irakasleak](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/profesorado/estadistica/series&file=pcaxis&l=s0), [matrikulatutako ikasleak](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/AlumnadoGen&file=pcaxis&l=s0) eta [hezkuntzako gastu publikoa](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/economicas/gasto/series&file=pcaxis&l=s0). Hezkuntza Ebaluatzeko Institutu Nazionala (INEE): [PISA 2022, txosten espainiarra](https://www.libreria.educacion.gob.es/ebook/184935/free_download) eta [PISA 2018, txosten espainiarra](https://www.libreria.educacion.gob.es/ebook/173777/free_download). Eurostat: [ikasleak irakasleko, educ_uoe_perp04](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_perp04/default/table), [irakasleak adinaren arabera, educ_uoe_perp01](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_perp01/default/table) eta [haur-hezkuntza formala, ilc_caindformal](https://ec.europa.eu/eurostat/databrowser/view/ilc_caindformal/default/table). ELGA, Education at a Glance: [araudiko soldatak, eskola-orduak eta ikasleak gelako](https://data-explorer.oecd.org/).

**Oharrak:** ikasturteak amaitzen diren urtearen arabera identifikatzen dira (2024-25 = 2025). Azken ikasturteko behin-behineko aurrerapenak ez dira erabiltzen testuko zifretan. Erkidegoetako PISA puntuazioak errore-tarteko estimazioak dira (±5 puntu inguru); erkidegoen arteko alde txikiak ez dira esanguratsuak. Ikasleko gastua eta PISArekiko erlazioa SpainFactsek eginak dira.
