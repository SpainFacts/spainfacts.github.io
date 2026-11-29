---
title: "A escola por dentro: aulas, profesorado e resultados"
description: "Resultados de PISA por comunidade autónoma, repetición e idoneidade, alumnado por aula e por profesor, idade e salario do profesorado, escola infantil de 0 a 2 anos e gasto por alumno da pública, con España fronte a Europa e a OCDE."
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
SELECT p.cod, p.nombre AS comunidad, '/gl' || t.ruta AS ruta, p.anio, p.competencia, p.grupo, p.puntuacion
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

# 🏫 A escola por dentro: aulas, profesorado e resultados

Que aprende o alumnado de 15 anos en cada comunidade, cantos repiten, cantos comparten aula e profesor, quen lles dá clase, canto cobra, cantos nenos pequenos van á escola infantil e canto gasta cada comunidade por alumno da pública. As cifras xerais da educación (abandono, nivel de estudos, gasto total, alumnado de FP) están en [Educación](/gl/sociedad/educacion) e a comparación entre pública e concertada, en [Público e privado](/gl/sociedad/publico-privado).

<Grid cols=4>
    <KpiCard
        title="PISA, matemáticas"
        value={pisa_kpi[0]?.mat_es}
        formattedValue="{formatNumber(pisa_kpi[0]?.mat_es, 0)} puntos"
        period="España en PISA 2022 · en 2018: {formatNumber(pisa_kpi[0]?.mat_es_2018, 0)} (OCDE: {formatNumber(pisa_kpi[0]?.mat_ocde_2018, 0)})"
        change={pisa_kpi[0]?.mat_es - pisa_kpi[0]?.mat_es_2018}
        changeUnit=" puntos"
        changePeriod="respecto a 2018"
        direction="positive-up"
        source="INEE / OCDE"
    />
    <KpiCard
        title="Alumnado no seu curso aos 15 anos"
        value={idoneidad_es.slice(-1)[0]?.idoneidad_pct}
        formattedValue="{formatNumber(idoneidad_es.slice(-1)[0]?.idoneidad_pct, 1)} %"
        period="taxa de idoneidade, curso {idoneidad_es.slice(-1)[0]?.curso}"
        change={(idoneidad_es.slice(-1)[0]?.idoneidad_pct - idoneidad_es.slice(-2)[0]?.idoneidad_pct)?.toFixed(1)}
        changeUnit="pp"
        changePeriod="respecto ao curso anterior"
        direction="positive-up"
        source="Ministerio de Educación"
        sparklineData={idoneidad_es.map(d => ({...d, y: d.idoneidad_pct}))}
    />
    <KpiCard
        title="Alumnado por profesor na pública"
        value={profesor_es.slice(-1)[0]?.alumnos_por_profesor}
        formattedValue="{formatNumber(profesor_es.slice(-1)[0]?.alumnos_por_profesor, 1)}"
        period="réxime xeral, curso {profesor_es.slice(-1)[0]?.curso} · {formatNumber(profesor_es.slice(-1)[0]?.profesores, 0)} profesores"
        change={(profesor_es.slice(-1)[0]?.alumnos_por_profesor - profesor_es.slice(-2)[0]?.alumnos_por_profesor)?.toFixed(1)}
        changeUnit=""
        changePeriod="respecto ao curso anterior"
        direction="positive-down"
        source="Ministerio de Educación"
        sparklineData={profesor_es.map(d => ({...d, y: d.alumnos_por_profesor}))}
    />
    <KpiCard
        title="Nenos de 0 a 2 anos escolarizados"
        value={infantil_es.slice(-1)[0]?.escolarizacion_pct}
        formattedValue="{formatNumber(infantil_es.slice(-1)[0]?.escolarizacion_pct, 1)} %"
        period="taxa neta de escolarización, curso {infantil_es.slice(-1)[0]?.curso}"
        change={(infantil_es.slice(-1)[0]?.escolarizacion_pct - infantil_es.slice(-2)[0]?.escolarizacion_pct)?.toFixed(1)}
        changeUnit="pp"
        changePeriod="respecto ao curso anterior"
        direction="positive-up"
        source="Ministerio de Educación"
        sparklineData={infantil_es.map(d => ({...d, y: d.escolarizacion_pct}))}
    />
</Grid>

<p class="text-xs text-gray-500">As taxas e o alumnado por profesor xa están axustados por poboación ou por alumnado; o gasto dáse por alumno e en euros constantes, descontada a inflación co IPC. PISA mide o alumnado de 15 anos e a súa escala ten media OCDE de 500 puntos na primeira edición; uns 20 puntos equivalen, segundo a OCDE, a preto dun curso escolar de aprendizaxe.</p>

## Que nota saca cada comunidade en PISA?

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

En PISA 2022, a media de matemáticas de España foi de {formatNumber(pisa_extremos[0]?.espana, 0)} puntos. Entre comunidades, a máis alta foi {pisa_extremos[0]?.mejor} ({formatNumber(pisa_extremos[0]?.mejor_v, 0)}) e a máis baixa {pisa_extremos[0]?.peor} ({formatNumber(pisa_extremos[0]?.peor_v, 0)}): {formatNumber(pisa_extremos[0]?.rango, 0)} puntos de distancia, sen contar Ceuta e Melilla, que quedan por debaixo de todas.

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

Entre 2018 e 2022, pandemia incluída, a media de matemáticas baixou en {pisa_cambio[0]?.bajan} das {pisa_cambio[0]?.total} comunidades con dato nas dúas edicións; a maior caída foi a de {pisa_cambio[0]?.mas_baja} ({formatNumber(pisa_cambio[0]?.mas_baja_v, 0)} puntos).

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
    title="Media en matemáticas de PISA por comunidade, 2018 e 2022"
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
    title="Media en matemáticas de PISA: España e outros países, 2018 e 2022"
/>

<p class="text-xs text-gray-500">En PISA 2018 a lectura de España non se publicou por anomalías nas respostas e no informe español de 2022 só a media de matemáticas vén en táboa por comunidade; a de lectura e ciencias está en figuras que non se poden ler como datos. A media OCDE de 2022 non figura nese cadro. A media de matemáticas de 2018 da Comunidade de Madrid deixouse fóra porque o cadro do informe a sitúa fóra da súa propia orde e non se puido confirmar.</p>

## Canto separa a pública da privada, os rapaces das rapazas e os nativos dos inmigrantes?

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

En matemáticas, o alumnado de centros privados (concertados e non concertados) de España sacou {formatNumber(pisa_grupos_es[0]?.brecha_titularidad, 0)} puntos máis ca o da pública; os rapaces, {formatNumber(pisa_grupos_es[0]?.brecha_sexo, 0)} máis ca as rapazas; e os nativos, {formatNumber(pisa_grupos_es[0]?.brecha_inmigrante, 0)} máis ca o alumnado inmigrante. Estas diferenzas son brutas: o propio informe do INEE mostra que a distancia entre pública e privada se reduce moito ao descontar o nivel social, económico e cultural das familias e dos centros.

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
    title="Matemáticas en PISA 2022 por titularidade do centro (sen descontar o nivel socioeconómico)"
/>

<DataTable data={pisa_grupos} rows=all>
    <Column id=comunidad title="Territorio"/>
    <Column id=brecha_titularidad title="Privada − pública" fmt='+#,##0;-#,##0'/>
    <Column id=brecha_sexo title="Rapaces − rapazas" fmt='+#,##0;-#,##0'/>
    <Column id=brecha_inmigrante title="Nativos − inmigrantes" fmt='+#,##0;-#,##0'/>
</DataTable>

## Cantos alumnos repiten curso?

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

A taxa de idoneidade é a porcentaxe de alumnos dunha idade que están no curso que lles toca, é dicir, que non repetiron. Aos 15 anos tocou fondo en {idoneidad_hitos[0]?.anio_min - 1}-{String(idoneidad_hitos[0]?.anio_min).slice(2)} co {formatNumber(idoneidad_hitos[0]?.v_min, 1)} % e en {idoneidad_hitos[0]?.curso_ult} chegou ao {formatNumber(idoneidad_hitos[0]?.v_ult, 1)} %: a repetición baixou moito, en parte polas normas de promoción aprobadas desde a pandemia.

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
        title="Taxa de idoneidade por idade en España"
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
        title="Alumnado de 15 anos no curso que lle toca, curso {idoneidad_ccaa[0]?.curso}"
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
        title="Alumnado que repite curso na ESO, por tipo de centro"
    />
    <LineChart
        data={graduado_es}
        x=anio
        y=graduado
        series=sexo
        yFmt=pct0
        xFmt="####"
        colorPalette={['#0f766e', '#be185d']}
        title="Taxa bruta de graduado en ESO, por sexo"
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
    title="Taxa bruta de graduado en ESO por comunidade, curso {graduado_ccaa[0]?.curso}"
/>

<p class="text-xs text-gray-500">Taxa bruta de graduado: titulados en ESO pola vía ordinaria sobre a poboación da idade teórica de rematar. Non equivale á «porcentaxe de alumnos que aproban» e pode verse afectada pola chegada de alumnado doutras comunidades ou países.</p>

## Cantos alumnos hai en cada aula?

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

No curso {aulas_hitos[0]?.curso}, un grupo de ESO da pública tiña de media {formatNumber(aulas_hitos[0]?.eso_publica, 1)} alumnos, fronte a {formatNumber(aulas_hitos[0]?.eso_concertada, 1)} na concertada; en primaria pública, {formatNumber(aulas_hitos[0]?.primaria_publica, 1)}.

<Grid cols=2>
    <LineChart
        data={aulas_es}
        x=anio
        y=alumnos_por_grupo
        series=serie
        yFmt='#,##0.0'
        xFmt="####"
        colorPalette={['#0369a1', '#f59e0b', '#7dd3fc', '#fcd34d']}
        title="Alumnado por grupo en España"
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
        title="Alumnado por grupo na ESO pública, curso {aulas_ccaa[0]?.curso}"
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
    title="Alumnado por clase en {aulas_ocde[0]?.anio}: España e outros países"
/>

<p class="text-xs text-gray-500">«Unidade» é o grupo de alumnos que recibe clase xunto (Ministerio de Educación). A OCDE calcula o alumnado por clase coa súa propia metodoloxía, por iso as súas cifras non coinciden exactamente coas do Ministerio.</p>

## Quen dá clase?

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

No curso {prof_hitos[0]?.curso} daban clase en ensinanzas de réxime xeral {formatNumber(prof_hitos[0]?.profesores, 0)} profesores. O {formatNumber(prof_hitos[0]?.mujeres, 1)} % son mulleres e, en {prof_hitos[0]?.curso_edad}, o {formatNumber(prof_hitos[0]?.mayores_50, 1)} % tiña 50 anos ou máis. A pública ten {formatNumber(prof_hitos[0]?.app_publica, 1)} alumnos por profesor e a privada {formatNumber(prof_hitos[0]?.app_privada, 1)}.

<Grid cols=2>
    <LineChart
        data={prof_tit}
        x=anio
        y=alumnos_por_profesor
        series=titularidad
        yFmt='#,##0.0'
        xFmt="####"
        colorPalette={['#f59e0b', '#0369a1']}
        title="Alumnado por profesor en España"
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
        title="Alumnado por profesor na pública, curso {prof_ccaa[0]?.curso}"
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
        title="Mestres de primaria de 50 anos ou máis, {prof_ue[0]?.anio}"
    />
    <BarChart
        data={prof_ue}
        x=territorio
        y=alumnos_por_docente
        swapXY=true
        yFmt='#,##0.0'
        fillColor="#0369a1"
        title="Alumnado por docente en primaria, {prof_ue[0]?.anio}"
    />
</Grid>

<p class="text-xs text-gray-500">Alumnado por profesor do Ministerio: alumnado de réxime xeral entre profesorado (persoas). Eurostat calcúlaos en equivalentes a tempo completo. O Ministerio non publica en EDUCAbase a temporalidade (interinidade) do profesorado por comunidade, polo que non se inclúe.</p>

## Canto cobra un profesor?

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

Segundo a OCDE, o soldo regulamentario dun profesor de ESO da pública en España ({salarios_es[0]?.anio}) é de {formatNumber(salarios_es[0]?.ini_es, 0)} dólares ao ano ao comezar, convertidos en paridade de poder de compra, fronte a {formatNumber(salarios_es[0]?.ini_ocde, 0)} de media na OCDE. No máis alto da escala chega a {formatNumber(salarios_es[0]?.max_es, 0)} (OCDE: {formatNumber(salarios_es[0]?.max_ocde, 0)}). As horas lectivas regulamentarias son {formatNumber(salarios_es[0]?.horas_es, 0)} ao ano (OCDE: {formatNumber(salarios_es[0]?.horas_ocde, 0)}).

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
    title="Soldo regulamentario anual do profesorado de ESO na pública (dólares en paridade de poder de compra)"
/>

<p class="text-xs text-gray-500">Salario regulamentario bruto anual coa cualificación máis habitual, incluídas as pagas extraordinarias e complementos xerais, segundo a OCDE (Education at a Glance). En España varía entre comunidades polos complementos autonómicos; o Ministerio non publica unha serie oficial de retribucións do profesorado por comunidade.</p>

## A escola infantil de 0 a 2 anos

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

No curso {infantil_hitos[0]?.curso_ult}, o {formatNumber(infantil_hitos[0]?.v_ult, 1)} % dos nenos de 0 a 2 anos estaba matriculado nunha escola infantil autorizada; en 2005-06 era o {formatNumber(infantil_hitos[0]?.v2006, 1)} %. A cifra cambia moito entre comunidades e coa idade: aos 2 anos está escolarizada a maioría, e por debaixo de 1 ano, moi poucos.

<Grid cols=2>
    <LineChart
        data={infantil_edades}
        x=anio
        y=escolarizacion
        series=edad
        yFmt=pct0
        xFmt="####"
        colorPalette={['#1e3a8a', '#3b82f6', '#bfdbfe']}
        title="Taxa neta de escolarización por idade en España"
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
        title="Nenos de 0 a 2 anos escolarizados, curso {infantil_ccaa[0]?.curso}"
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
    title="Menores de 3 anos en educación infantil formal: España e Europa"
/>

<p class="text-xs text-gray-500">A serie europea sae dunha enquisa a fogares (EU-SILC) e conta calquera asistencia semanal a gardarías ou escolas infantís; a do Ministerio conta matrículas en centros autorizados. Por iso non coinciden.</p>

## Gasto por alumno e resultados: van da man?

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

Elaboración propia: a consellería de educación de cada comunidade gastou, de media entre 2013 e 2022, desde {formatNumber(gasto_hitos[0]?.menos_v, 0)} € por alumno da pública en {gasto_hitos[0]?.menos} ata {formatNumber(gasto_hitos[0]?.mas_v, 0)} € en {gasto_hitos[0]?.mas} (euros de {gasto_hitos[0]?.anio_base}). A correlación entre ese gasto e a media de matemáticas de PISA 2022 é de {formatNumber(gasto_hitos[0]?.correlacion, 2)}: gastar máis vai acompañado de mellores resultados só en parte. Respecto á recta que mellor resume esa relación, {gasto_hitos[0]?.sobre} saca {formatNumber(gasto_hitos[0]?.sobre_v, 0)} puntos máis do que «tocaría» polo seu gasto e {gasto_hitos[0]?.bajo}, {formatNumber(-gasto_hitos[0]?.bajo_v, 0)} menos. Non é unha relación causal: inflúen o nivel socioeconómico das familias, a proporción de alumnado na concertada, o custo da vida e a dispersión da poboación.

<ScatterPlot
    data={resumen.filter(d => d.gasto_alumno_medio_eur_real)}
    x=gasto_alumno_medio_eur_real
    y=pisa_matematicas_2022
    series=comunidad
    xFmt='#,##0" €"'
    yFmt='#,##0'
    xAxisTitle="Gasto medio por alumno da pública, 2013-2022 (euros constantes)"
    yAxisTitle="Matemáticas, PISA 2022"
    title="Gasto por alumno e resultados en PISA por comunidade"
/>

<LineChart
    data={gasto_ccaa}
    x=anio
    y=gasto_por_alumno_eur_real
    series=comunidad
    yFmt='#,##0" €"'
    xFmt="####"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Gasto da consellería por alumno da pública (euros de {gasto_ccaa[0]?.anio_base})"
/>

<DataTable data={resumen} rows=all>
    <Column id=comunidad title="Comunidade"/>
    <Column id=pisa_matematicas_2022 title="PISA mat. 2022" fmt='#,##0'/>
    <Column id=pisa_cambio_matematicas title="Cambio desde 2018" fmt='+#,##0;-#,##0'/>
    <Column id=gasto_alumno_medio_eur_real title="Gasto por alumno (€ reais)" fmt='#,##0'/>
    <Column id=pisa_diferencia_esperada title="Sobre o esperado polo gasto" fmt='+#,##0;-#,##0'/>
    <Column id=alumnos_por_profesor_publica title="Alumnado por profesor (pública)" fmt='#,##0.0'/>
    <Column id=alumnos_por_grupo_eso_publica title="Alumnado por grupo ESO (pública)" fmt='#,##0.0'/>
    <Column id=idoneidad_15 title="Idoneidade aos 15" fmt=pct0/>
    <Column id=repetidores_eso title="Repetidores ESO" fmt=pct1/>
</DataTable>

<p class="text-xs text-gray-500">Gasto por alumno: gasto da consellería en ensino non universitario menos o que paga en concertos e subvencións á privada, dividido entre o alumnado de centros públicos (elaboración propia a partir da Estatística do Gasto Público en Educación e da Estatística das Ensinanzas non universitarias do Ministerio). Non inclúe o que gastan os concellos nin o Ministerio. Ceuta e Melilla non teñen consellería e quedan fóra. A recta axústase coas 17 comunidades. Recursos e traxectoria escolar do curso 2021-22, o da proba. Método completo no repositorio (docs/elaboracion-propia/escuela.md).</p>

---

**Fontes:** Ministerio de Educación, Formación Profesional e Deportes, EDUCAbase: [taxas de idoneidade](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-idoneidad&file=pcaxis&l=s0), [alumnado repetidor](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-repetidores&file=pcaxis&l=s0), [graduados en ESO](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/resultados/series/alumnado&file=pcaxis&l=s0), [taxas de escolarización](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-escolar&file=pcaxis&l=s0), [alumnado por unidade](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/centros/centrosyunid/series/unidades&file=pcaxis&l=s0), [profesorado](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/profesorado/estadistica/series&file=pcaxis&l=s0), [alumnado matriculado](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/AlumnadoGen&file=pcaxis&l=s0) e [gasto público en educación](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/economicas/gasto/series&file=pcaxis&l=s0). Instituto Nacional de Avaliación Educativa: [PISA 2022, informe español](https://www.libreria.educacion.gob.es/ebook/184935/free_download) e [PISA 2018, informe español](https://www.libreria.educacion.gob.es/ebook/173777/free_download). Eurostat: [alumnado por docente, educ_uoe_perp04](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_perp04/default/table), [docentes por idade, educ_uoe_perp01](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_perp01/default/table) e [educación infantil formal, ilc_caindformal](https://ec.europa.eu/eurostat/databrowser/view/ilc_caindformal/default/table). OCDE, Education at a Glance: [salarios regulamentarios, horas lectivas e alumnado por clase](https://data-explorer.oecd.org/).

**Notas:** os cursos identifícanse polo ano en que rematan (2024-25 = 2025). Os avances provisionais do último curso non se usan nas cifras do texto. As puntuacións de PISA das comunidades son estimacións con marxe de erro (uns ±5 puntos); diferenzas pequenas entre comunidades non son significativas. O gasto por alumno e a súa relación con PISA son elaboración propia de SpainFacts.
