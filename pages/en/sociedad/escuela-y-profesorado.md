---
title: "Inside the school: classrooms, teachers and results"
description: "PISA results by region, grade repetition and age-appropriate enrolment, pupils per class and per teacher, teacher age and pay, early childhood education from 0 to 2 and spending per state-school pupil, comparing Spain with Europe and the OECD."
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
SELECT p.cod, p.nombre AS comunidad, '/en' || t.ruta AS ruta, p.anio, p.competencia, p.grupo, p.puntuacion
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

# 🏫 Inside the school: classrooms, teachers and results

What 15-year-olds learn in each region, how many repeat a year, how many share a classroom and a teacher, who teaches them, how much teachers earn, how many young children attend early childhood education and how much each region spends per state-school pupil. General education figures (early leaving, attainment, total spending, vocational training enrolment) are in [Education](/en/sociedad/educacion) and the comparison between state and publicly funded private schools is in [Public and private](/en/sociedad/publico-privado).

<Grid cols=4>
    <KpiCard
        title="PISA, mathematics"
        value={pisa_kpi[0]?.mat_es}
        formattedValue="{formatNumber(pisa_kpi[0]?.mat_es, 0)} points"
        period="Spain in PISA 2022 · in 2018: {formatNumber(pisa_kpi[0]?.mat_es_2018, 0)} (OECD: {formatNumber(pisa_kpi[0]?.mat_ocde_2018, 0)})"
        change={pisa_kpi[0]?.mat_es - pisa_kpi[0]?.mat_es_2018}
        changeUnit=" points"
        changePeriod="vs 2018"
        direction="positive-up"
        source="INEE / OECD"
    />
    <KpiCard
        title="15-year-olds in the right grade"
        value={idoneidad_es.slice(-1)[0]?.idoneidad_pct}
        formattedValue="{formatNumber(idoneidad_es.slice(-1)[0]?.idoneidad_pct, 1)} %"
        period="age-appropriate enrolment rate, school year {idoneidad_es.slice(-1)[0]?.curso}"
        change={(idoneidad_es.slice(-1)[0]?.idoneidad_pct - idoneidad_es.slice(-2)[0]?.idoneidad_pct)?.toFixed(1)}
        changeUnit="pp"
        changePeriod="vs previous year"
        direction="positive-up"
        source="Ministry of Education"
        sparklineData={idoneidad_es.map(d => ({...d, y: d.idoneidad_pct}))}
    />
    <KpiCard
        title="Pupils per teacher in state schools"
        value={profesor_es.slice(-1)[0]?.alumnos_por_profesor}
        formattedValue="{formatNumber(profesor_es.slice(-1)[0]?.alumnos_por_profesor, 1)}"
        period="general education, school year {profesor_es.slice(-1)[0]?.curso} · {formatNumber(profesor_es.slice(-1)[0]?.profesores, 0)} teachers"
        change={(profesor_es.slice(-1)[0]?.alumnos_por_profesor - profesor_es.slice(-2)[0]?.alumnos_por_profesor)?.toFixed(1)}
        changeUnit=""
        changePeriod="vs previous year"
        direction="positive-down"
        source="Ministry of Education"
        sparklineData={profesor_es.map(d => ({...d, y: d.alumnos_por_profesor}))}
    />
    <KpiCard
        title="Children aged 0 to 2 enrolled"
        value={infantil_es.slice(-1)[0]?.escolarizacion_pct}
        formattedValue="{formatNumber(infantil_es.slice(-1)[0]?.escolarizacion_pct, 1)} %"
        period="net enrolment rate, school year {infantil_es.slice(-1)[0]?.curso}"
        change={(infantil_es.slice(-1)[0]?.escolarizacion_pct - infantil_es.slice(-2)[0]?.escolarizacion_pct)?.toFixed(1)}
        changeUnit="pp"
        changePeriod="vs previous year"
        direction="positive-up"
        source="Ministry of Education"
        sparklineData={infantil_es.map(d => ({...d, y: d.escolarizacion_pct}))}
    />
</Grid>

<p class="text-xs text-gray-500">Rates and pupils per teacher are already adjusted for population or enrolment; spending is shown per pupil and in constant euros, with inflation removed using the CPI. PISA tests 15-year-olds and its scale was set to an OECD mean of 500 points in its first edition; according to the OECD, about 20 points are roughly equivalent to one school year of learning.</p>

## What score does each region get in PISA?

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

In PISA 2022, Spain's mean mathematics score was {formatNumber(pisa_extremos[0]?.espana, 0)} points. Among the regions, the highest was {pisa_extremos[0]?.mejor} ({formatNumber(pisa_extremos[0]?.mejor_v, 0)}) and the lowest {pisa_extremos[0]?.peor} ({formatNumber(pisa_extremos[0]?.peor_v, 0)}): a gap of {formatNumber(pisa_extremos[0]?.rango, 0)} points, leaving aside Ceuta and Melilla, which score below all of them.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INEE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'matematicas', title: 'Mathematics, PISA 2022', fmt: '#,##0'}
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

Between 2018 and 2022, a period that includes the pandemic, the mean mathematics score fell in {pisa_cambio[0]?.bajan} of the {pisa_cambio[0]?.total} regions with data for both editions; the largest drop was in {pisa_cambio[0]?.mas_baja} ({formatNumber(pisa_cambio[0]?.mas_baja_v, 0)} points).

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
    title="PISA mean mathematics score by region, 2018 and 2022"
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
    title="PISA mean mathematics score: Spain and other countries, 2018 and 2022"
/>

<p class="text-xs text-gray-500">In PISA 2018 Spain's reading results were not published because of anomalies in the responses, and in the 2022 Spanish report only the mathematics mean is given in a table by region; reading and science are only in figures that cannot be read as data. The 2022 OECD mean does not appear in that table. The Community of Madrid's 2018 mathematics mean has been left out because the report's table places it out of its own order and it could not be confirmed.</p>

## How far apart are state and private schools, boys and girls, natives and immigrants?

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

In mathematics, pupils at private schools in Spain (publicly funded and independent) scored {formatNumber(pisa_grupos_es[0]?.brecha_titularidad, 0)} points more than those at state schools; boys, {formatNumber(pisa_grupos_es[0]?.brecha_sexo, 0)} more than girls; and natives, {formatNumber(pisa_grupos_es[0]?.brecha_inmigrante, 0)} more than immigrant pupils. These are raw differences: the INEE report itself shows that the gap between state and private schools narrows a great deal once the social, economic and cultural background of families and schools is taken into account.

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
    title="Mathematics in PISA 2022 by school ownership (not adjusted for socioeconomic background)"
/>

<DataTable data={pisa_grupos} rows=all>
    <Column id=comunidad title="Area"/>
    <Column id=brecha_titularidad title="Private − state" fmt='+#,##0;-#,##0'/>
    <Column id=brecha_sexo title="Boys − girls" fmt='+#,##0;-#,##0'/>
    <Column id=brecha_inmigrante title="Natives − immigrants" fmt='+#,##0;-#,##0'/>
</DataTable>

## How many pupils repeat a year?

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

The age-appropriate enrolment rate is the share of pupils of a given age who are in the grade that corresponds to their age, that is, who have not repeated a year. At age 15 it bottomed out in {idoneidad_hitos[0]?.anio_min - 1}-{String(idoneidad_hitos[0]?.anio_min).slice(2)} at {formatNumber(idoneidad_hitos[0]?.v_min, 1)} % and in {idoneidad_hitos[0]?.curso_ult} it reached {formatNumber(idoneidad_hitos[0]?.v_ult, 1)} %: repetition has fallen sharply, partly because of the promotion rules adopted since the pandemic.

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
        title="Age-appropriate enrolment rate by age in Spain"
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
        title="15-year-olds in the right grade, school year {idoneidad_ccaa[0]?.curso}"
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
        title="Pupils repeating a year in lower secondary (ESO), by type of school"
    />
    <LineChart
        data={graduado_es}
        x=anio
        y=graduado
        series=sexo
        yFmt=pct0
        xFmt="####"
        colorPalette={['#0f766e', '#be185d']}
        title="Gross lower secondary (ESO) graduation rate, by sex"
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
    title="Gross lower secondary (ESO) graduation rate by region, school year {graduado_ccaa[0]?.curso}"
/>

<p class="text-xs text-gray-500">Gross graduation rate: ESO graduates through the ordinary route divided by the population at the theoretical completion age. It is not the same as the share of pupils who pass, and it can be affected by pupils arriving from other regions or countries.</p>

## How many pupils are there in each class?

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

In the {aulas_hitos[0]?.curso} school year, a lower secondary (ESO) group in state schools had {formatNumber(aulas_hitos[0]?.eso_publica, 1)} pupils on average, compared with {formatNumber(aulas_hitos[0]?.eso_concertada, 1)} in publicly funded private schools; in state primary schools, {formatNumber(aulas_hitos[0]?.primaria_publica, 1)}.

<Grid cols=2>
    <LineChart
        data={aulas_es}
        x=anio
        y=alumnos_por_grupo
        series=serie
        yFmt='#,##0.0'
        xFmt="####"
        colorPalette={['#0369a1', '#f59e0b', '#7dd3fc', '#fcd34d']}
        title="Pupils per group in Spain"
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
        title="Pupils per group in state lower secondary (ESO), school year {aulas_ccaa[0]?.curso}"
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
    title="Pupils per class in {aulas_ocde[0]?.anio}: Spain and other countries"
/>

<p class="text-xs text-gray-500">A «unit» is a group of pupils taught together (Ministry of Education). The OECD calculates pupils per class with its own methodology, so its figures do not match the Ministry's exactly.</p>

## Who teaches?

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

In the {prof_hitos[0]?.curso} school year, {formatNumber(prof_hitos[0]?.profesores, 0)} teachers taught in general (non-university) education. {formatNumber(prof_hitos[0]?.mujeres, 1)} % are women and, in {prof_hitos[0]?.curso_edad}, {formatNumber(prof_hitos[0]?.mayores_50, 1)} % were 50 or older. State schools have {formatNumber(prof_hitos[0]?.app_publica, 1)} pupils per teacher and private schools {formatNumber(prof_hitos[0]?.app_privada, 1)}.

<Grid cols=2>
    <LineChart
        data={prof_tit}
        x=anio
        y=alumnos_por_profesor
        series=titularidad
        yFmt='#,##0.0'
        xFmt="####"
        colorPalette={['#f59e0b', '#0369a1']}
        title="Pupils per teacher in Spain"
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
        title="Pupils per teacher in state schools, school year {prof_ccaa[0]?.curso}"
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
        title="Primary teachers aged 50 or over, {prof_ue[0]?.anio}"
    />
    <BarChart
        data={prof_ue}
        x=territorio
        y=alumnos_por_docente
        swapXY=true
        yFmt='#,##0.0'
        fillColor="#0369a1"
        title="Pupils per teacher in primary education, {prof_ue[0]?.anio}"
    />
</Grid>

<p class="text-xs text-gray-500">Ministry pupils per teacher: general-education pupils divided by teachers (headcount). Eurostat calculates them in full-time equivalents. The Ministry does not publish teacher temporary employment (interim posts) by region in EDUCAbase, so it is not included.</p>

## How much does a teacher earn?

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

According to the OECD, the statutory salary of a state lower secondary (ESO) teacher in Spain ({salarios_es[0]?.anio}) is {formatNumber(salarios_es[0]?.ini_es, 0)} dollars a year at the start of their career, converted at purchasing power parity, compared with an OECD average of {formatNumber(salarios_es[0]?.ini_ocde, 0)}. At the top of the scale it reaches {formatNumber(salarios_es[0]?.max_es, 0)} (OECD: {formatNumber(salarios_es[0]?.max_ocde, 0)}). Statutory teaching time is {formatNumber(salarios_es[0]?.horas_es, 0)} hours a year (OECD: {formatNumber(salarios_es[0]?.horas_ocde, 0)}).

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
    title="Annual statutory salary of state lower secondary (ESO) teachers (US dollars at purchasing power parity)"
/>

<p class="text-xs text-gray-500">Gross annual statutory salary with the most common qualification, including extra payments and general allowances, according to the OECD (Education at a Glance). In Spain it varies between regions because of regional allowances; the Ministry does not publish an official series of teacher pay by region.</p>

## Early childhood education from 0 to 2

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

In the {infantil_hitos[0]?.curso_ult} school year, {formatNumber(infantil_hitos[0]?.v_ult, 1)} % of children aged 0 to 2 were enrolled in an authorised early childhood centre; in 2005-06 the figure was {formatNumber(infantil_hitos[0]?.v2006, 1)} %. It varies widely between regions and with age: most 2-year-olds are enrolled, but very few children under 1.

<Grid cols=2>
    <LineChart
        data={infantil_edades}
        x=anio
        y=escolarizacion
        series=edad
        yFmt=pct0
        xFmt="####"
        colorPalette={['#1e3a8a', '#3b82f6', '#bfdbfe']}
        title="Net enrolment rate by age in Spain"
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
        title="Children aged 0 to 2 enrolled, school year {infantil_ccaa[0]?.curso}"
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
    title="Children under 3 in formal childcare: Spain and Europe"
/>

<p class="text-xs text-gray-500">The European series comes from a household survey (EU-SILC) and counts any weekly attendance at nurseries or early childhood centres; the Ministry series counts enrolments in authorised centres. That is why they do not match.</p>

## Spending per pupil and results: do they go hand in hand?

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

SpainFacts' own calculation: on average between 2013 and 2022, each region's education department spent from {formatNumber(gasto_hitos[0]?.menos_v, 0)} € per state-school pupil in {gasto_hitos[0]?.menos} to {formatNumber(gasto_hitos[0]?.mas_v, 0)} € in {gasto_hitos[0]?.mas} ({gasto_hitos[0]?.anio_base} euros). The correlation between that spending and the PISA 2022 mathematics mean is {formatNumber(gasto_hitos[0]?.correlacion, 2)}: spending more goes with better results only in part. Relative to the line that best summarises that relationship, {gasto_hitos[0]?.sobre} scores {formatNumber(gasto_hitos[0]?.sobre_v, 0)} points more than its spending would «predict» and {gasto_hitos[0]?.bajo} {formatNumber(-gasto_hitos[0]?.bajo_v, 0)} fewer. It is not a causal relationship: family socioeconomic background, the share of pupils in publicly funded private schools, the cost of living and population dispersion all play a part.

<ScatterPlot
    data={resumen.filter(d => d.gasto_alumno_medio_eur_real)}
    x=gasto_alumno_medio_eur_real
    y=pisa_matematicas_2022
    series=comunidad
    xFmt='#,##0" €"'
    yFmt='#,##0'
    xAxisTitle="Average spending per state-school pupil, 2013-2022 (constant euros)"
    yAxisTitle="Mathematics, PISA 2022"
    title="Spending per pupil and PISA results by region"
/>

<LineChart
    data={gasto_ccaa}
    x=anio
    y=gasto_por_alumno_eur_real
    series=comunidad
    yFmt='#,##0" €"'
    xFmt="####"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Education department spending per state-school pupil ({gasto_ccaa[0]?.anio_base} euros)"
/>

<DataTable data={resumen} rows=all>
    <Column id=comunidad title="Region"/>
    <Column id=pisa_matematicas_2022 title="PISA maths 2022" fmt='#,##0'/>
    <Column id=pisa_cambio_matematicas title="Change since 2018" fmt='+#,##0;-#,##0'/>
    <Column id=gasto_alumno_medio_eur_real title="Spending per pupil (real €)" fmt='#,##0'/>
    <Column id=pisa_diferencia_esperada title="Above expected given spending" fmt='+#,##0;-#,##0'/>
    <Column id=alumnos_por_profesor_publica title="Pupils per teacher (state)" fmt='#,##0.0'/>
    <Column id=alumnos_por_grupo_eso_publica title="Pupils per ESO group (state)" fmt='#,##0.0'/>
    <Column id=idoneidad_15 title="Right grade at 15" fmt=pct0/>
    <Column id=repetidores_eso title="ESO repeaters" fmt=pct1/>
</DataTable>

<p class="text-xs text-gray-500">Spending per pupil: education department spending on non-university education minus what it pays to publicly funded private schools and in subsidies to private schools, divided by state-school enrolment (SpainFacts' own calculation from the Ministry's Public Education Spending Statistics and Non-University Education Statistics). It does not include spending by municipalities or the Ministry. Ceuta and Melilla have no education department and are excluded. The line is fitted with the 17 regions. Resources and school progression refer to 2021-22, the year of the test. Full method in the repository (docs/elaboracion-propia/escuela.md).</p>

---

**Sources:** Ministry of Education, Vocational Training and Sport, EDUCAbase: [age-appropriate enrolment rates](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-idoneidad&file=pcaxis&l=s0), [pupils repeating a year](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-repetidores&file=pcaxis&l=s0), [ESO graduates](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/resultados/series/alumnado&file=pcaxis&l=s0), [enrolment rates](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-escolar&file=pcaxis&l=s0), [pupils per unit](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/centros/centrosyunid/series/unidades&file=pcaxis&l=s0), [teachers](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/profesorado/estadistica/series&file=pcaxis&l=s0), [enrolled pupils](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/AlumnadoGen&file=pcaxis&l=s0) and [public education spending](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/economicas/gasto/series&file=pcaxis&l=s0). National Institute for Educational Evaluation (INEE): [PISA 2022, Spanish report](https://www.libreria.educacion.gob.es/ebook/184935/free_download) and [PISA 2018, Spanish report](https://www.libreria.educacion.gob.es/ebook/173777/free_download). Eurostat: [pupils per teacher, educ_uoe_perp04](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_perp04/default/table), [teachers by age, educ_uoe_perp01](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_perp01/default/table) and [formal childcare, ilc_caindformal](https://ec.europa.eu/eurostat/databrowser/view/ilc_caindformal/default/table). OECD, Education at a Glance: [statutory salaries, teaching hours and pupils per class](https://data-explorer.oecd.org/).

**Notes:** school years are identified by the year in which they end (2024-25 = 2025). Provisional figures for the latest school year are not used in the text. Regional PISA scores are estimates with a margin of error (around ±5 points); small differences between regions are not significant. Spending per pupil and its relationship with PISA are SpainFacts' own calculations.
