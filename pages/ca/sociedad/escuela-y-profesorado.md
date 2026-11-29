---
title: "L'escola per dins: aules, professorat i resultats"
description: "Resultats de PISA per comunitat autònoma, repetició i idoneïtat, alumnes per aula i per professor, edat i salari del professorat, escola bressol de 0 a 2 anys i despesa per alumne de la pública, amb Espanya davant d'Europa i l'OCDE."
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
SELECT p.cod, p.nombre AS comunidad, '/ca' || t.ruta AS ruta, p.anio, p.competencia, p.grupo, p.puntuacion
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

# 🏫 L'escola per dins: aules, professorat i resultats

Què aprenen els alumnes de 15 anys a cada comunitat, quants repeteixen, quants comparteixen aula i professor, qui els fa classe, quant cobra, quants infants petits van a l'escola bressol i quant gasta cada comunitat per alumne de la pública. Les xifres generals de l'educació (abandonament, nivell d'estudis, despesa total, alumnat d'FP) són a [Educació](/ca/sociedad/educacion) i la comparació entre pública i concertada, a [Públic i privat](/ca/sociedad/publico-privado).

<Grid cols=4>
    <KpiCard
        title="PISA, matemàtiques"
        value={pisa_kpi[0]?.mat_es}
        formattedValue="{formatNumber(pisa_kpi[0]?.mat_es, 0)} punts"
        period="Espanya a PISA 2022 · el 2018: {formatNumber(pisa_kpi[0]?.mat_es_2018, 0)} (OCDE: {formatNumber(pisa_kpi[0]?.mat_ocde_2018, 0)})"
        change={pisa_kpi[0]?.mat_es - pisa_kpi[0]?.mat_es_2018}
        changeUnit=" punts"
        changePeriod="respecte a 2018"
        direction="positive-up"
        source="INEE / OCDE"
    />
    <KpiCard
        title="Alumnes al seu curs als 15 anys"
        value={idoneidad_es.slice(-1)[0]?.idoneidad_pct}
        formattedValue="{formatNumber(idoneidad_es.slice(-1)[0]?.idoneidad_pct, 1)} %"
        period="taxa d'idoneïtat, curs {idoneidad_es.slice(-1)[0]?.curso}"
        change={(idoneidad_es.slice(-1)[0]?.idoneidad_pct - idoneidad_es.slice(-2)[0]?.idoneidad_pct)?.toFixed(1)}
        changeUnit="pp"
        changePeriod="respecte al curs anterior"
        direction="positive-up"
        source="Ministeri d'Educació"
        sparklineData={idoneidad_es.map(d => ({...d, y: d.idoneidad_pct}))}
    />
    <KpiCard
        title="Alumnes per professor a la pública"
        value={profesor_es.slice(-1)[0]?.alumnos_por_profesor}
        formattedValue="{formatNumber(profesor_es.slice(-1)[0]?.alumnos_por_profesor, 1)}"
        period="règim general, curs {profesor_es.slice(-1)[0]?.curso} · {formatNumber(profesor_es.slice(-1)[0]?.profesores, 0)} professors"
        change={(profesor_es.slice(-1)[0]?.alumnos_por_profesor - profesor_es.slice(-2)[0]?.alumnos_por_profesor)?.toFixed(1)}
        changeUnit=""
        changePeriod="respecte al curs anterior"
        direction="positive-down"
        source="Ministeri d'Educació"
        sparklineData={profesor_es.map(d => ({...d, y: d.alumnos_por_profesor}))}
    />
    <KpiCard
        title="Infants de 0 a 2 anys escolaritzats"
        value={infantil_es.slice(-1)[0]?.escolarizacion_pct}
        formattedValue="{formatNumber(infantil_es.slice(-1)[0]?.escolarizacion_pct, 1)} %"
        period="taxa neta d'escolarització, curs {infantil_es.slice(-1)[0]?.curso}"
        change={(infantil_es.slice(-1)[0]?.escolarizacion_pct - infantil_es.slice(-2)[0]?.escolarizacion_pct)?.toFixed(1)}
        changeUnit="pp"
        changePeriod="respecte al curs anterior"
        direction="positive-up"
        source="Ministeri d'Educació"
        sparklineData={infantil_es.map(d => ({...d, y: d.escolarizacion_pct}))}
    />
</Grid>

<p class="text-xs text-gray-500">Les taxes i els alumnes per professor ja estan ajustats per població o per alumnat; la despesa es dona per alumne i en euros constants, descomptada la inflació amb l'IPC. PISA mesura els alumnes de 15 anys i la seva escala té una mitjana OCDE de 500 punts en la primera edició; uns 20 punts equivalen, segons l'OCDE, a prop d'un curs escolar d'aprenentatge.</p>

## Quina nota treu cada comunitat a PISA?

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

A PISA 2022, la mitjana de matemàtiques d'Espanya va ser de {formatNumber(pisa_extremos[0]?.espana, 0)} punts. Entre comunitats, la més alta va ser {pisa_extremos[0]?.mejor} ({formatNumber(pisa_extremos[0]?.mejor_v, 0)}) i la més baixa {pisa_extremos[0]?.peor} ({formatNumber(pisa_extremos[0]?.peor_v, 0)}): {formatNumber(pisa_extremos[0]?.rango, 0)} punts de distància, sense comptar Ceuta i Melilla, que queden per sota de totes.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INEE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'matematicas', title: 'Matemàtiques, PISA 2022', fmt: '#,##0'}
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

Entre 2018 i 2022, amb la pandèmia inclosa, la mitjana de matemàtiques va baixar en {pisa_cambio[0]?.bajan} de les {pisa_cambio[0]?.total} comunitats amb dada a les dues edicions; la caiguda més gran va ser la de {pisa_cambio[0]?.mas_baja} ({formatNumber(pisa_cambio[0]?.mas_baja_v, 0)} punts).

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
    title="Mitjana de matemàtiques de PISA per comunitat, 2018 i 2022"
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
    title="Mitjana de matemàtiques de PISA: Espanya i altres països, 2018 i 2022"
/>

<p class="text-xs text-gray-500">A PISA 2018 la lectura d'Espanya no es va publicar per anomalies en les respostes i a l'informe espanyol de 2022 només la mitjana de matemàtiques ve en taula per comunitat; la de lectura i ciències és en figures que no es poden llegir com a dades. La mitjana OCDE de 2022 no figura en aquest quadre. La mitjana de matemàtiques de 2018 de la Comunitat de Madrid s'ha deixat fora perquè el quadre de l'informe la situa fora del seu propi ordre i no s'ha pogut confirmar.</p>

## Quant separa la pública de la privada, els nois de les noies i els nadius dels immigrants?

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

En matemàtiques, l'alumnat de centres privats (concertats i no concertats) d'Espanya va treure {formatNumber(pisa_grupos_es[0]?.brecha_titularidad, 0)} punts més que el de la pública; els nois, {formatNumber(pisa_grupos_es[0]?.brecha_sexo, 0)} més que les noies; i els nadius, {formatNumber(pisa_grupos_es[0]?.brecha_inmigrante, 0)} més que els alumnes immigrants. Aquestes diferències són brutes: el mateix informe de l'INEE mostra que la distància entre pública i privada es redueix molt en descomptar el nivell social, econòmic i cultural de les famílies i dels centres.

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
    title="Matemàtiques a PISA 2022 per titularitat del centre (sense descomptar el nivell socioeconòmic)"
/>

<DataTable data={pisa_grupos} rows=all>
    <Column id=comunidad title="Territori"/>
    <Column id=brecha_titularidad title="Privada − pública" fmt='+#,##0;-#,##0'/>
    <Column id=brecha_sexo title="Nois − noies" fmt='+#,##0;-#,##0'/>
    <Column id=brecha_inmigrante title="Nadius − immigrants" fmt='+#,##0;-#,##0'/>
</DataTable>

## Quants alumnes repeteixen curs?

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

La taxa d'idoneïtat és el percentatge d'alumnes d'una edat que són al curs que els toca, és a dir, que no han repetit. Als 15 anys va tocar fons el {idoneidad_hitos[0]?.anio_min - 1}-{String(idoneidad_hitos[0]?.anio_min).slice(2)} amb el {formatNumber(idoneidad_hitos[0]?.v_min, 1)} % i el {idoneidad_hitos[0]?.curso_ult} va arribar al {formatNumber(idoneidad_hitos[0]?.v_ult, 1)} %: la repetició ha baixat molt, en part per les normes de promoció aprovades des de la pandèmia.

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
        title="Taxa d'idoneïtat per edat a Espanya"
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
        title="Alumnes de 15 anys al curs que els toca, curs {idoneidad_ccaa[0]?.curso}"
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
        title="Alumnes que repeteixen curs a l'ESO, per tipus de centre"
    />
    <LineChart
        data={graduado_es}
        x=anio
        y=graduado
        series=sexo
        yFmt=pct0
        xFmt="####"
        colorPalette={['#0f766e', '#be185d']}
        title="Taxa bruta de graduat en ESO, per sexe"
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
    title="Taxa bruta de graduat en ESO per comunitat, curs {graduado_ccaa[0]?.curso}"
/>

<p class="text-xs text-gray-500">Taxa bruta de graduat: titulats en ESO per la via ordinària sobre la població de l'edat teòrica d'acabar. No equival al «percentatge d'alumnes que aproven» i es pot veure afectada per l'arribada d'alumnat d'altres comunitats o països.</p>

## Quants alumnes hi ha a cada aula?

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

El curs {aulas_hitos[0]?.curso}, un grup d'ESO de la pública tenia de mitjana {formatNumber(aulas_hitos[0]?.eso_publica, 1)} alumnes, davant de {formatNumber(aulas_hitos[0]?.eso_concertada, 1)} a la concertada; a primària pública, {formatNumber(aulas_hitos[0]?.primaria_publica, 1)}.

<Grid cols=2>
    <LineChart
        data={aulas_es}
        x=anio
        y=alumnos_por_grupo
        series=serie
        yFmt='#,##0.0'
        xFmt="####"
        colorPalette={['#0369a1', '#f59e0b', '#7dd3fc', '#fcd34d']}
        title="Alumnes per grup a Espanya"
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
        title="Alumnes per grup a l'ESO pública, curs {aulas_ccaa[0]?.curso}"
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
    title="Alumnes per classe el {aulas_ocde[0]?.anio}: Espanya i altres països"
/>

<p class="text-xs text-gray-500">«Unitat» és el grup d'alumnes que rep classe junt (Ministeri d'Educació). L'OCDE calcula els alumnes per classe amb la seva pròpia metodologia, per això les seves xifres no coincideixen exactament amb les del Ministeri.</p>

## Qui fa classe?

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

El curs {prof_hitos[0]?.curso} feien classe en ensenyaments de règim general {formatNumber(prof_hitos[0]?.profesores, 0)} professors. El {formatNumber(prof_hitos[0]?.mujeres, 1)} % són dones i, el {prof_hitos[0]?.curso_edad}, el {formatNumber(prof_hitos[0]?.mayores_50, 1)} % tenia 50 anys o més. La pública té {formatNumber(prof_hitos[0]?.app_publica, 1)} alumnes per professor i la privada {formatNumber(prof_hitos[0]?.app_privada, 1)}.

<Grid cols=2>
    <LineChart
        data={prof_tit}
        x=anio
        y=alumnos_por_profesor
        series=titularidad
        yFmt='#,##0.0'
        xFmt="####"
        colorPalette={['#f59e0b', '#0369a1']}
        title="Alumnes per professor a Espanya"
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
        title="Alumnes per professor a la pública, curs {prof_ccaa[0]?.curso}"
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
        title="Mestres de primària de 50 anys o més, {prof_ue[0]?.anio}"
    />
    <BarChart
        data={prof_ue}
        x=territorio
        y=alumnos_por_docente
        swapXY=true
        yFmt='#,##0.0'
        fillColor="#0369a1"
        title="Alumnes per docent a primària, {prof_ue[0]?.anio}"
    />
</Grid>

<p class="text-xs text-gray-500">Alumnes per professor del Ministeri: alumnat de règim general entre professorat (persones). Eurostat els calcula en equivalents a temps complet. El Ministeri no publica a EDUCAbase la temporalitat (interinitat) del professorat per comunitat, per la qual cosa no s'inclou.</p>

## Quant cobra un professor?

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

Segons l'OCDE, el sou reglamentari d'un professor d'ESO de la pública a Espanya ({salarios_es[0]?.anio}) és de {formatNumber(salarios_es[0]?.ini_es, 0)} dòlars l'any en començar, convertits en paritat de poder de compra, davant de {formatNumber(salarios_es[0]?.ini_ocde, 0)} de mitjana a l'OCDE. Al capdamunt de l'escala arriba a {formatNumber(salarios_es[0]?.max_es, 0)} (OCDE: {formatNumber(salarios_es[0]?.max_ocde, 0)}). Les hores lectives reglamentàries són {formatNumber(salarios_es[0]?.horas_es, 0)} l'any (OCDE: {formatNumber(salarios_es[0]?.horas_ocde, 0)}).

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
    title="Sou reglamentari anual del professorat d'ESO a la pública (dòlars en paritat de poder de compra)"
/>

<p class="text-xs text-gray-500">Salari reglamentari brut anual amb la qualificació més habitual, incloses les pagues extraordinàries i els complements generals, segons l'OCDE (Education at a Glance). A Espanya varia entre comunitats pels complements autonòmics; el Ministeri no publica una sèrie oficial de retribucions del professorat per comunitat.</p>

## L'escola bressol de 0 a 2 anys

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

El curs {infantil_hitos[0]?.curso_ult}, el {formatNumber(infantil_hitos[0]?.v_ult, 1)} % dels infants de 0 a 2 anys estava matriculat en una escola bressol autoritzada; el 2005-06 era el {formatNumber(infantil_hitos[0]?.v2006, 1)} %. La xifra canvia molt entre comunitats i amb l'edat: als 2 anys n'està escolaritzada la majoria, i per sota d'1 any, molt pocs.

<Grid cols=2>
    <LineChart
        data={infantil_edades}
        x=anio
        y=escolarizacion
        series=edad
        yFmt=pct0
        xFmt="####"
        colorPalette={['#1e3a8a', '#3b82f6', '#bfdbfe']}
        title="Taxa neta d'escolarització per edat a Espanya"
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
        title="Infants de 0 a 2 anys escolaritzats, curs {infantil_ccaa[0]?.curso}"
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
    title="Menors de 3 anys en educació infantil formal: Espanya i Europa"
/>

<p class="text-xs text-gray-500">La sèrie europea surt d'una enquesta a llars (EU-SILC) i compta qualsevol assistència setmanal a llars d'infants o escoles bressol; la del Ministeri compta matrícules en centres autoritzats. Per això no coincideixen.</p>

## Despesa per alumne i resultats: van de bracet?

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

Elaboració pròpia: la conselleria d'educació de cada comunitat va gastar, de mitjana entre 2013 i 2022, des de {formatNumber(gasto_hitos[0]?.menos_v, 0)} € per alumne de la pública a {gasto_hitos[0]?.menos} fins a {formatNumber(gasto_hitos[0]?.mas_v, 0)} € a {gasto_hitos[0]?.mas} (euros de {gasto_hitos[0]?.anio_base}). La correlació entre aquesta despesa i la mitjana de matemàtiques de PISA 2022 és de {formatNumber(gasto_hitos[0]?.correlacion, 2)}: gastar més va acompanyat de millors resultats només en part. Respecte a la recta que millor resumeix aquesta relació, {gasto_hitos[0]?.sobre} treu {formatNumber(gasto_hitos[0]?.sobre_v, 0)} punts més del que «tocaria» per la seva despesa i {gasto_hitos[0]?.bajo}, {formatNumber(-gasto_hitos[0]?.bajo_v, 0)} menys. No és una relació causal: hi influeixen el nivell socioeconòmic de les famílies, la proporció d'alumnat a la concertada, el cost de la vida i la dispersió de la població.

<ScatterPlot
    data={resumen.filter(d => d.gasto_alumno_medio_eur_real)}
    x=gasto_alumno_medio_eur_real
    y=pisa_matematicas_2022
    series=comunidad
    xFmt='#,##0" €"'
    yFmt='#,##0'
    xAxisTitle="Despesa mitjana per alumne de la pública, 2013-2022 (euros constants)"
    yAxisTitle="Matemàtiques, PISA 2022"
    title="Despesa per alumne i resultats a PISA per comunitat"
/>

<LineChart
    data={gasto_ccaa}
    x=anio
    y=gasto_por_alumno_eur_real
    series=comunidad
    yFmt='#,##0" €"'
    xFmt="####"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Despesa de la conselleria per alumne de la pública (euros de {gasto_ccaa[0]?.anio_base})"
/>

<DataTable data={resumen} rows=all>
    <Column id=comunidad title="Comunitat"/>
    <Column id=pisa_matematicas_2022 title="PISA mat. 2022" fmt='#,##0'/>
    <Column id=pisa_cambio_matematicas title="Canvi des de 2018" fmt='+#,##0;-#,##0'/>
    <Column id=gasto_alumno_medio_eur_real title="Despesa per alumne (€ reals)" fmt='#,##0'/>
    <Column id=pisa_diferencia_esperada title="Sobre l'esperat per despesa" fmt='+#,##0;-#,##0'/>
    <Column id=alumnos_por_profesor_publica title="Alumnes per professor (pública)" fmt='#,##0.0'/>
    <Column id=alumnos_por_grupo_eso_publica title="Alumnes per grup ESO (pública)" fmt='#,##0.0'/>
    <Column id=idoneidad_15 title="Idoneïtat als 15" fmt=pct0/>
    <Column id=repetidores_eso title="Repetidors ESO" fmt=pct1/>
</DataTable>

<p class="text-xs text-gray-500">Despesa per alumne: despesa de la conselleria en ensenyament no universitari menys el que paga en concerts i subvencions a la privada, dividit entre l'alumnat de centres públics (elaboració pròpia a partir de l'Estadística de la Despesa Pública en Educació i de l'Estadística dels Ensenyaments no universitaris del Ministeri). No inclou el que gasten els ajuntaments ni el Ministeri. Ceuta i Melilla no tenen conselleria i queden fora. La recta s'ajusta amb les 17 comunitats. Recursos i trajectòria escolar del curs 2021-22, el de la prova. Mètode complet al repositori (docs/elaboracion-propia/escuela.md).</p>

---

**Fonts:** Ministeri d'Educació, Formació Professional i Esports, EDUCAbase: [taxes d'idoneïtat](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-idoneidad&file=pcaxis&l=s0), [alumnat repetidor](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-repetidores&file=pcaxis&l=s0), [graduats en ESO](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/resultados/series/alumnado&file=pcaxis&l=s0), [taxes d'escolarització](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/gen-escolar&file=pcaxis&l=s0), [alumnat per unitat](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/centros/centrosyunid/series/unidades&file=pcaxis&l=s0), [professorat](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/profesorado/estadistica/series&file=pcaxis&l=s0), [alumnat matriculat](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/no-universitaria/alumnado/matriculado/series/AlumnadoGen&file=pcaxis&l=s0) i [despesa pública en educació](https://estadisticas.educacion.gob.es/EducaDynPx/educabase/index.htm?type=pcaxis&path=/economicas/gasto/series&file=pcaxis&l=s0). Institut Nacional d'Avaluació Educativa: [PISA 2022, informe espanyol](https://www.libreria.educacion.gob.es/ebook/184935/free_download) i [PISA 2018, informe espanyol](https://www.libreria.educacion.gob.es/ebook/173777/free_download). Eurostat: [alumnes per docent, educ_uoe_perp04](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_perp04/default/table), [docents per edat, educ_uoe_perp01](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_perp01/default/table) i [educació infantil formal, ilc_caindformal](https://ec.europa.eu/eurostat/databrowser/view/ilc_caindformal/default/table). OCDE, Education at a Glance: [salaris reglamentaris, hores lectives i alumnes per classe](https://data-explorer.oecd.org/).

**Notes:** els cursos s'identifiquen per l'any en què acaben (2024-25 = 2025). Els avanços provisionals de l'últim curs no es fan servir a les xifres del text. Les puntuacions de PISA de les comunitats són estimacions amb marge d'error (uns ±5 punts); les diferències petites entre comunitats no són significatives. La despesa per alumne i la seva relació amb PISA són elaboració pròpia de SpainFacts.
