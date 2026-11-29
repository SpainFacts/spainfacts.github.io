---
title: "La escuela por dentro: aulas, profesores y resultados"
description: "Resultados de PISA por comunidad autónoma, repetición e idoneidad, alumnos por aula y por profesor, edad y salario del profesorado, escuela infantil de 0 a 2 años y gasto por alumno de la pública, con España frente a Europa y la OCDE."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
</script>

```sql pisa_ccaa
SELECT p.cod, p.nombre AS comunidad, t.ruta, p.anio, p.competencia, p.grupo, p.puntuacion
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

# 🏫 La escuela por dentro: aulas, profesores y resultados

Qué aprenden los alumnos de 15 años en cada comunidad, cuántos repiten, cuántos comparten aula y profesor, quién les da clase, cuánto cobra, cuántos niños pequeños van a la escuela infantil y cuánto gasta cada comunidad por alumno de la pública. Las cifras generales de la educación (abandono, nivel de estudios, gasto total, alumnado de FP) están en [Educación](/sociedad/educacion) y la comparación entre pública y concertada, en [Público y privado](/sociedad/publico-privado).

<Grid cols=4>
    <KpiCard
        title="PISA, matemáticas"
        value={pisa_kpi[0]?.mat_es}
        formattedValue="{formatNumber(pisa_kpi[0]?.mat_es, 0)} puntos"
        period="España en PISA 2022 · en 2018: {formatNumber(pisa_kpi[0]?.mat_es_2018, 0)} (OCDE: {formatNumber(pisa_kpi[0]?.mat_ocde_2018, 0)})"
        change={pisa_kpi[0]?.mat_es - pisa_kpi[0]?.mat_es_2018}
        changeUnit=" puntos"
        changePeriod="vs 2018"
        direction="positive-up"
        source="INEE / OCDE"
    />
    <KpiCard
        title="Alumnos en su curso a los 15 años"
        value={idoneidad_es.slice(-1)[0]?.idoneidad_pct}
        formattedValue="{formatNumber(idoneidad_es.slice(-1)[0]?.idoneidad_pct, 1)} %"
        period="tasa de idoneidad, curso {idoneidad_es.slice(-1)[0]?.curso}"
        change={(idoneidad_es.slice(-1)[0]?.idoneidad_pct - idoneidad_es.slice(-2)[0]?.idoneidad_pct)?.toFixed(1)}
        changeUnit="pp"
        changePeriod="vs curso anterior"
        direction="positive-up"
        source="Ministerio de Educación"
        sparklineData={idoneidad_es.map(d => ({...d, y: d.idoneidad_pct}))}
    />
    <KpiCard
        title="Alumnos por profesor en la pública"
        value={profesor_es.slice(-1)[0]?.alumnos_por_profesor}
        formattedValue="{formatNumber(profesor_es.slice(-1)[0]?.alumnos_por_profesor, 1)}"
        period="régimen general, curso {profesor_es.slice(-1)[0]?.curso} · {formatNumber(profesor_es.slice(-1)[0]?.profesores, 0)} profesores"
        change={(profesor_es.slice(-1)[0]?.alumnos_por_profesor - profesor_es.slice(-2)[0]?.alumnos_por_profesor)?.toFixed(1)}
        changeUnit=""
        changePeriod="vs curso anterior"
        direction="positive-down"
        source="Ministerio de Educación"
        sparklineData={profesor_es.map(d => ({...d, y: d.alumnos_por_profesor}))}
    />
    <KpiCard
        title="Niños de 0 a 2 años escolarizados"
        value={infantil_es.slice(-1)[0]?.escolarizacion_pct}
        formattedValue="{formatNumber(infantil_es.slice(-1)[0]?.escolarizacion_pct, 1)} %"
        period="tasa neta de escolarización, curso {infantil_es.slice(-1)[0]?.curso}"
        change={(infantil_es.slice(-1)[0]?.escolarizacion_pct - infantil_es.slice(-2)[0]?.escolarizacion_pct)?.toFixed(1)}
        changeUnit="pp"
        changePeriod="vs curso anterior"
        direction="positive-up"
        source="Ministerio de Educación"
        sparklineData={infantil_es.map(d => ({...d, y: d.escolarizacion_pct}))}
    />
</Grid>

<p class="text-xs text-gray-500">Las tasas y los alumnos por profesor ya están ajustados por población o por alumnado; el gasto se da por alumno y en euros constantes, descontada la inflación con el IPC. PISA mide a los alumnos de 15 años y su escala tiene media OCDE de 500 puntos en su primera edición; unos 20 puntos equivalen, según la OCDE, a cerca de un curso escolar de aprendizaje.</p>

## ¿Qué nota saca cada comunidad en PISA?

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

En PISA 2022, la media de matemáticas de España fue de {formatNumber(pisa_extremos[0]?.espana, 0)} puntos. Entre comunidades, la más alta fue {pisa_extremos[0]?.mejor} ({formatNumber(pisa_extremos[0]?.mejor_v, 0)}) y la más baja {pisa_extremos[0]?.peor} ({formatNumber(pisa_extremos[0]?.peor_v, 0)}): {formatNumber(pisa_extremos[0]?.rango, 0)} puntos de distancia, sin contar Ceuta y Melilla, que quedan por debajo de todas.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INEE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'matematicas', title: 'Matemáticas, PISA 2022', fmt: '#,##0'}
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

Entre 2018 y 2022, la pandemia incluida, la media de matemáticas bajó en {pisa_cambio[0]?.bajan} de las {pisa_cambio[0]?.total} comunidades con dato en las dos ediciones; la mayor caída fue la de {pisa_cambio[0]?.mas_baja} ({formatNumber(pisa_cambio[0]?.mas_baja_v, 0)} puntos).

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
    title="Media en matemáticas de PISA por comunidad, 2018 y 2022"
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
    title="Media en matemáticas de PISA: España y otros países, 2018 y 2022"
/>

<p class="text-xs text-gray-500">En PISA 2018 la lectura de España no se publicó por anomalías en las respuestas y en el informe español de 2022 solo la media de matemáticas viene en tabla por comunidad; la de lectura y ciencias está en figuras que no se pueden leer como datos. La media OCDE de 2022 no figura en ese cuadro. La media de matemáticas de 2018 de la Comunidad de Madrid se ha dejado fuera porque el cuadro del informe la sitúa fuera de su propio orden y no se ha podido confirmar.</p>

## ¿Cuánto separa a la pública de la privada, a chicos de chicas y a nativos de inmigrantes?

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

En matemáticas, el alumnado de centros privados (concertados y no concertados) de España sacó {formatNumber(pisa_grupos_es[0]?.brecha_titularidad, 0)} puntos más que el de la pública; los chicos, {formatNumber(pisa_grupos_es[0]?.brecha_sexo, 0)} más que las chicas; y los nativos, {formatNumber(pisa_grupos_es[0]?.brecha_inmigrante, 0)} más que los alumnos inmigrantes. Estas diferencias son brutas: el propio informe del INEE muestra que la distancia entre pública y privada se reduce mucho al descontar el nivel social, económico y cultural de las familias y de los centros.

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
    title="Matemáticas en PISA 2022 por titularidad del centro (sin descontar el nivel socioeconómico)"
/>

<DataTable data={pisa_grupos} rows=all>
    <Column id=comunidad title="Territorio"/>
    <Column id=brecha_titularidad title="Privada − pública" fmt='+#,##0;-#,##0'/>
    <Column id=brecha_sexo title="Chicos − chicas" fmt='+#,##0;-#,##0'/>
    <Column id=brecha_inmigrante title="Nativos − inmigrantes" fmt='+#,##0;-#,##0'/>
</DataTable>

## ¿Cuántos alumnos repiten curso?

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

La tasa de idoneidad es el porcentaje de alumnos de una edad que están en el curso que les toca, es decir, que no han repetido. A los 15 años tocó fondo en {idoneidad_hitos[0]?.anio_min - 1}-{String(idoneidad_hitos[0]?.anio_min).slice(2)} con el {formatNumber(idoneidad_hitos[0]?.v_min, 1)} % y en {idoneidad_hitos[0]?.curso_ult} llegó al {formatNumber(idoneidad_hitos[0]?.v_ult, 1)} %: la repetición ha bajado mucho, en parte por las normas de promoción aprobadas desde la pandemia.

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
        title="Tasa de idoneidad por edad en España"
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
        title="Alumnos de 15 años en el curso que les toca, curso {idoneidad_ccaa[0]?.curso}"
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
        title="Alumnos que repiten curso en la ESO, por tipo de centro"
    />
    <LineChart
        data={graduado_es}
        x=anio
        y=graduado
        series=sexo
        yFmt=pct0
        xFmt="####"
        colorPalette={['#0f766e', '#be185d']}
        title="Tasa bruta de graduado en ESO, por sexo"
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
    title="Tasa bruta de graduado en ESO por comunidad, curso {graduado_ccaa[0]?.curso}"
/>

<p class="text-xs text-gray-500">Tasa bruta de graduado: titulados en ESO por la vía ordinaria sobre la población de la edad teórica de terminar. No equivale a «porcentaje de alumnos que aprueban» y puede verse afectada por la llegada de alumnado de otras comunidades o países.</p>

## ¿Cuántos alumnos hay en cada aula?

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

En el curso {aulas_hitos[0]?.curso}, un grupo de ESO de la pública tenía de media {formatNumber(aulas_hitos[0]?.eso_publica, 1)} alumnos, frente a {formatNumber(aulas_hitos[0]?.eso_concertada, 1)} en la concertada; en primaria pública, {formatNumber(aulas_hitos[0]?.primaria_publica, 1)}.

<Grid cols=2>
    <LineChart
        data={aulas_es}
        x=anio
        y=alumnos_por_grupo
        series=serie
        yFmt='#,##0.0'
        xFmt="####"
        colorPalette={['#0369a1', '#f59e0b', '#7dd3fc', '#fcd34d']}
        title="Alumnos por grupo en España"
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
        title="Alumnos por grupo en la ESO pública, curso {aulas_ccaa[0]?.curso}"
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
    title="Alumnos por clase en {aulas_ocde[0]?.anio}: España y otros países"
/>

<p class="text-xs text-gray-500">«Unidad» es el grupo de alumnos que recibe clase junto (Ministerio de Educación). La OCDE calcula los alumnos por clase con su propia metodología, por eso sus cifras no coinciden exactamente con las del Ministerio.</p>

## ¿Quién da clase?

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

En el curso {prof_hitos[0]?.curso} daban clase en enseñanzas de régimen general {formatNumber(prof_hitos[0]?.profesores, 0)} profesores. El {formatNumber(prof_hitos[0]?.mujeres, 1)} % son mujeres y, en {prof_hitos[0]?.curso_edad}, el {formatNumber(prof_hitos[0]?.mayores_50, 1)} % tenía 50 años o más. La pública tiene {formatNumber(prof_hitos[0]?.app_publica, 1)} alumnos por profesor y la privada {formatNumber(prof_hitos[0]?.app_privada, 1)}.

<Grid cols=2>
    <LineChart
        data={prof_tit}
        x=anio
        y=alumnos_por_profesor
        series=titularidad
        yFmt='#,##0.0'
        xFmt="####"
        colorPalette={['#f59e0b', '#0369a1']}
        title="Alumnos por profesor en España"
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
        title="Alumnos por profesor en la pública, curso {prof_ccaa[0]?.curso}"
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
        title="Maestros de primaria de 50 años o más, {prof_ue[0]?.anio}"
    />
    <BarChart
        data={prof_ue}
        x=territorio
        y=alumnos_por_docente
        swapXY=true
        yFmt='#,##0.0'
        fillColor="#0369a1"
        title="Alumnos por docente en primaria, {prof_ue[0]?.anio}"
    />
</Grid>

<p class="text-xs text-gray-500">Alumnos por profesor del Ministerio: alumnado de régimen general entre profesorado (personas). Eurostat los calcula en equivalentes a tiempo completo. El Ministerio no publica en EDUCAbase la temporalidad (interinidad) del profesorado por comunidad, por lo que no se incluye.</p>

## ¿Cuánto cobra un profesor?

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

Según la OCDE, el sueldo reglamentario de un profesor de ESO de la pública en España ({salarios_es[0]?.anio}) es de {formatNumber(salarios_es[0]?.ini_es, 0)} dólares al año al empezar, convertidos en paridad de poder de compra, frente a {formatNumber(salarios_es[0]?.ini_ocde, 0)} de media en la OCDE. En lo más alto de la escala llega a {formatNumber(salarios_es[0]?.max_es, 0)} (OCDE: {formatNumber(salarios_es[0]?.max_ocde, 0)}). Las horas lectivas reglamentarias son {formatNumber(salarios_es[0]?.horas_es, 0)} al año (OCDE: {formatNumber(salarios_es[0]?.horas_ocde, 0)}).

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
    title="Sueldo reglamentario anual del profesorado de ESO en la pública (dólares en paridad de poder de compra)"
/>

<p class="text-xs text-gray-500">Salario reglamentario bruto anual con la cualificación más habitual, incluidas las pagas extraordinarias y complementos generales, según la OCDE (Education at a Glance). En España varía entre comunidades por los complementos autonómicos; el Ministerio no publica una serie oficial de retribuciones del profesorado por comunidad.</p>

## La escuela infantil de 0 a 2 años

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

En el curso {infantil_hitos[0]?.curso_ult}, el {formatNumber(infantil_hitos[0]?.v_ult, 1)} % de los niños de 0 a 2 años estaba matriculado en una escuela infantil autorizada; en 2005-06 era el {formatNumber(infantil_hitos[0]?.v2006, 1)} %. La cifra cambia mucho entre comunidades y con la edad: a los 2 años está escolarizada la mayoría, y por debajo de 1 año, muy pocos.

<Grid cols=2>
    <LineChart
        data={infantil_edades}
        x=anio
        y=escolarizacion
        series=edad
        yFmt=pct0
        xFmt="####"
        colorPalette={['#1e3a8a', '#3b82f6', '#bfdbfe']}
        title="Tasa neta de escolarización por edad en España"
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
        title="Niños de 0 a 2 años escolarizados, curso {infantil_ccaa[0]?.curso}"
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
    title="Menores de 3 años en educación infantil formal: España y Europa"
/>

<p class="text-xs text-gray-500">La serie europea sale de una encuesta a hogares (EU-SILC) y cuenta cualquier asistencia semanal a guarderías o escuelas infantiles; la del Ministerio cuenta matrículas en centros autorizados. Por eso no coinciden.</p>

## Gasto por alumno y resultados: ¿van de la mano?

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

Elaboración propia: la consejería de educación de cada comunidad gastó, de media entre 2013 y 2022, desde {formatNumber(gasto_hitos[0]?.menos_v, 0)} € por alumno de la pública en {gasto_hitos[0]?.menos} hasta {formatNumber(gasto_hitos[0]?.mas_v, 0)} € en {gasto_hitos[0]?.mas} (euros de {gasto_hitos[0]?.anio_base}). La correlación entre ese gasto y la media de matemáticas de PISA 2022 es de {formatNumber(gasto_hitos[0]?.correlacion, 2)}: gastar más va acompañado de mejores resultados solo en parte. Respecto a la recta que mejor resume esa relación, {gasto_hitos[0]?.sobre} saca {formatNumber(gasto_hitos[0]?.sobre_v, 0)} puntos más de lo que «tocaría» por su gasto y {gasto_hitos[0]?.bajo}, {formatNumber(-gasto_hitos[0]?.bajo_v, 0)} menos. No es una relación causal: influyen el nivel socioeconómico de las familias, la proporción de alumnado en la concertada, el coste de vida y la dispersión de la población.

<ScatterPlot
    data={resumen.filter(d => d.gasto_alumno_medio_eur_real)}
    x=gasto_alumno_medio_eur_real
    y=pisa_matematicas_2022
    series=comunidad
    xFmt='#,##0" €"'
    yFmt='#,##0'
    xAxisTitle="Gasto medio por alumno de la pública, 2013-2022 (euros constantes)"
    yAxisTitle="Matemáticas, PISA 2022"
    title="Gasto por alumno y resultados en PISA por comunidad"
/>

<LineChart
    data={gasto_ccaa}
    x=anio
    y=gasto_por_alumno_eur_real
    series=comunidad
    yFmt='#,##0" €"'
    xFmt="####"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Gasto de la consejería por alumno de la pública (euros de {gasto_ccaa[0]?.anio_base})"
/>

<DataTable data={resumen} rows=all>
    <Column id=comunidad title="Comunidad"/>
    <Column id=pisa_matematicas_2022 title="PISA mat. 2022" fmt='#,##0'/>
    <Column id=pisa_cambio_matematicas title="Cambio desde 2018" fmt='+#,##0;-#,##0'/>
    <Column id=gasto_alumno_medio_eur_real title="Gasto por alumno (€ reales)" fmt='#,##0'/>
    <Column id=pisa_diferencia_esperada title="Sobre lo esperado por gasto" fmt='+#,##0;-#,##0'/>
    <Column id=alumnos_por_profesor_publica title="Alumnos por profesor (pública)" fmt='#,##0.0'/>
    <Column id=alumnos_por_grupo_eso_publica title="Alumnos por grupo ESO (pública)" fmt='#,##0.0'/>
    <Column id=idoneidad_15 title="Idoneidad a los 15" fmt=pct0/>
    <Column id=repetidores_eso title="Repetidores ESO" fmt=pct1/>
</DataTable>

<p class="text-xs text-gray-500">Gasto por alumno: gasto de la consejería en enseñanza no universitaria menos lo que paga en conciertos y subvenciones a la privada, dividido entre el alumnado de centros públicos (elaboración propia a partir de la Estadística del Gasto Público en Educación y de la Estadística de las Enseñanzas no universitarias del Ministerio). No incluye lo que gastan ayuntamientos ni el Ministerio. Ceuta y Melilla no tienen consejería y quedan fuera. La recta se ajusta con las 17 comunidades. Recursos y trayectoria escolar del curso 2021-22, el de la prueba. Método completo en el repositorio (docs/elaboracion-propia/escuela.md).</p>

---

**Fuentes:** Ministerio de Educación, Formación Profesional y Deportes, EDUCAbase: [tasas de idoneidad](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-idoneidad&file=pcaxis&l=s0), [alumnado repetidor](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-repetidores&file=pcaxis&l=s0), [graduados en ESO](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/resultados/series/alumnado&file=pcaxis&l=s0), [tasas de escolarización](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-escolar&file=pcaxis&l=s0), [alumnado por unidad](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/centros/centrosyunid/series/unidades&file=pcaxis&l=s0), [profesorado](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/profesorado/estadistica/series&file=pcaxis&l=s0), [alumnado matriculado](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/AlumnadoGen&file=pcaxis&l=s0) y [gasto público en educación](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/economicas/gasto/series&file=pcaxis&l=s0). Instituto Nacional de Evaluación Educativa: [PISA 2022, informe español](https://www.libreria.educacion.gob.es/ebook/184935/free_download) y [PISA 2018, informe español](https://www.libreria.educacion.gob.es/ebook/173777/free_download). Eurostat: [alumnos por docente, educ_uoe_perp04](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_perp04/default/table), [docentes por edad, educ_uoe_perp01](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_perp01/default/table) y [educación infantil formal, ilc_caindformal](https://ec.europa.eu/eurostat/databrowser/view/ilc_caindformal/default/table). OCDE, Education at a Glance: [salarios reglamentarios, horas lectivas y alumnos por clase](https://data-explorer.oecd.org/).

**Notas:** los cursos se identifican por el año en que acaban (2024-25 = 2025). Los avances provisionales del último curso no se usan en las cifras del texto. Las puntuaciones de PISA de las comunidades son estimaciones con margen de error (unos ±5 puntos); diferencias pequeñas entre comunidades no son significativas. El gasto por alumno y su relación con PISA son elaboración propia de SpainFacts.
