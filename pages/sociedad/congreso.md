---
title: "El Congreso en datos"
description: "Quién forma el Congreso de los Diputados, qué vota y qué aprueba: mujeres, edad y renovación de los diputados desde 1979, habitantes por escaño, votaciones del Pleno desde 2011, con quién vota cada grupo y con quién gana el Gobierno, leyes aprobadas, plazo de respuesta del Gobierno a las preguntas escritas y presupuesto de las Cortes."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import DownloadCsvButton from '../../../../../../src/lib/components/DownloadCsvButton.svelte';
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
</script>

```sql legislaturas
SELECT
    legislatura,
    legislatura_romano,
    legislatura_romano || ' (' || CAST(CAST(anio_inicio AS INTEGER) AS VARCHAR) || ')' AS etiqueta,
    anio_inicio,
    anio_fin,
    duracion_anios,
    diputados_iniciales,
    sustitutos,
    mujeres_pct,
    nuevos_pct,
    edad_media,
    votaciones,
    votaciones_por_anio,
    preguntas_escritas,
    preguntas_por_anio,
    leyes_aprobadas,
    leyes_por_anio
FROM mother.congreso_legislaturas
ORDER BY legislatura
```

```sql ultima
SELECT * FROM ${legislaturas} WHERE legislatura = (SELECT max(legislatura) FROM ${legislaturas})
```

```sql primera
SELECT * FROM ${legislaturas} WHERE legislatura = 1
```

```sql lista_leg
-- CAST(CAST(x AS INTEGER) AS VARCHAR): Evidence guarda los números como decimales y sin el entero saldría «15.0», que no casa con el valor por defecto
SELECT CAST(CAST(legislatura AS INTEGER) AS VARCHAR) AS leg, legislatura_romano || ' (' || CAST(CAST(anio_inicio AS INTEGER) AS VARCHAR) || ')' AS etiqueta
FROM mother.congreso_legislaturas
WHERE votaciones IS NOT NULL
ORDER BY legislatura DESC
```

```sql mujeres_paises
SELECT
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    valor AS mujeres_pct
FROM mother.internacional_mundo
WHERE indicador_id = 'mujeres_parlamento'
  AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, territorio
```

```sql mujeres_europa_ult
WITH u AS (
    SELECT cod_pais, pais, arg_max(valor, anio) AS mujeres_pct, max(anio) AS anio
    FROM mother.internacional_mundo
    WHERE indicador_id = 'mujeres_parlamento' AND (es_ue OR cod_pais IN ('EU27_2020', 'GB', 'NO', 'CH', 'US'))
      AND anio >= (SELECT max(anio) - 2 FROM mother.internacional_mundo WHERE indicador_id = 'mujeres_parlamento')
    GROUP BY cod_pais, pais
)
SELECT
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS pais,
    mujeres_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE 'Otros países' END AS grupo
FROM u
ORDER BY mujeres_pct DESC
```

```sql mujeres_resumen
SELECT
    max(mujeres_pct) FILTER (WHERE territorio = 'España' AND anio = (SELECT max(anio) FROM ${mujeres_paises})) AS es,
    max(mujeres_pct) FILTER (WHERE territorio = 'Media UE-27' AND anio = (SELECT max(anio) FROM ${mujeres_paises} WHERE territorio = 'Media UE-27')) AS ue,
    (SELECT count(*) + 1 FROM ${mujeres_europa_ult} e WHERE e.mujeres_pct > (SELECT mujeres_pct FROM ${mujeres_europa_ult} WHERE pais = 'España') AND e.pais NOT IN ('Media UE-27', 'Reino Unido', 'Noruega', 'Suiza', 'Estados Unidos')) AS puesto_ue,
    max(anio) AS anio
FROM ${mujeres_paises}
```

```sql grupos_xv
SELECT
    grupo_corto,
    diputados,
    sustitutos,
    mujeres_pct,
    nuevos_pct,
    edad_media,
    color
FROM mother.congreso_grupos_composicion
WHERE legislatura = (SELECT max(legislatura) FROM mother.congreso_grupos_composicion)
ORDER BY diputados DESC
```

```sql circ
SELECT
    c.cod_prov,
    c.provincia,
    t.ruta,
    c.escanos,
    c.mujeres_pct,
    c.poblacion,
    c.habitantes_por_escano,
    c.indice_representacion
FROM mother.congreso_circunscripciones c
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = c.cod_prov
WHERE c.legislatura = (SELECT max(legislatura) FROM mother.congreso_circunscripciones)
ORDER BY c.habitantes_por_escano
```

```sql circ_resumen
SELECT
    min(habitantes_por_escano) AS min_hab,
    arg_min(provincia, habitantes_por_escano) AS min_prov,
    max(habitantes_por_escano) AS max_hab,
    arg_max(provincia, habitantes_por_escano) AS max_prov,
    sum(poblacion) / sum(escanos) AS media_hab
FROM ${circ}
WHERE cod_prov NOT IN ('51', '52')
```

```sql votaciones_anual
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) || CASE WHEN anio = 2026 THEN ' (incompleto)' ELSE '' END AS anio_txt,
    anio,
    tipo,
    count(*) AS votaciones
FROM mother.congreso_votaciones
GROUP BY anio, tipo
ORDER BY anio, tipo
```

```sql votaciones_leg
SELECT
    v.legislatura,
    l.legislatura_romano || ' (' || CAST(CAST(l.anio_inicio AS INTEGER) AS VARCHAR) || ')' AS etiqueta,
    count(*) AS votaciones,
    100.0 * count(*) FILTER (WHERE v.aprobada) / count(*) AS aprobadas_pct,
    100.0 * count(*) FILTER (WHERE v.gobierno_pierde) / nullif(count(*) FILTER (WHERE v.posicion_gobierno IN ('Sí', 'No')), 0) AS derrotas_pct,
    count(*) FILTER (WHERE v.gobierno_pierde) AS derrotas,
    count(*) FILTER (WHERE v.posicion_gobierno IN ('Sí', 'No')) AS con_posicion
FROM mother.congreso_votaciones v
JOIN mother.congreso_legislaturas l ON l.legislatura = v.legislatura
GROUP BY v.legislatura, l.legislatura_romano, l.anio_inicio
ORDER BY v.legislatura
```

```sql derrotas_gobierno
SELECT
    presidente || CASE WHEN en_funciones THEN ' (en funciones)' ELSE '' END || ', ' || CAST(min(legislatura) AS VARCHAR) AS gobierno_txt,
    presidente,
    partido_presidente AS partido,
    min(fecha) AS desde,
    count(*) FILTER (WHERE posicion_gobierno IN ('Sí', 'No')) AS votaciones,
    count(*) FILTER (WHERE gobierno_pierde) AS derrotas,
    100.0 * count(*) FILTER (WHERE gobierno_pierde) / nullif(count(*) FILTER (WHERE posicion_gobierno IN ('Sí', 'No')), 0) AS derrotas_pct
FROM mother.congreso_votaciones
WHERE presidente IS NOT NULL
GROUP BY presidente, partido_presidente, en_funciones, legislatura
HAVING count(*) FILTER (WHERE posicion_gobierno IN ('Sí', 'No')) >= 50
ORDER BY desde
```

```sql derrotas_tipo
SELECT
    tipo,
    count(*) FILTER (WHERE posicion_gobierno IN ('Sí', 'No')) AS votaciones,
    count(*) FILTER (WHERE gobierno_pierde) AS derrotas,
    100.0 * count(*) FILTER (WHERE gobierno_pierde) / nullif(count(*) FILTER (WHERE posicion_gobierno IN ('Sí', 'No')), 0) AS derrotas_pct
FROM mother.congreso_votaciones
WHERE legislatura = (SELECT max(legislatura) FROM mother.congreso_votaciones)
GROUP BY tipo
HAVING count(*) FILTER (WHERE posicion_gobierno IN ('Sí', 'No')) >= 20
ORDER BY derrotas_pct DESC
```

```sql derrotas_ult
SELECT * FROM ${votaciones_leg} WHERE legislatura = (SELECT max(legislatura) FROM ${votaciones_leg})
```

```sql coincidencia
SELECT
    grupo_a_nombre AS grupo,
    grupo_b_nombre AS con,
    coincidencia_pct,
    coincidencia_esperada_pct,
    coincidencia_pct - coincidencia_esperada_pct AS diferencia,
    votaciones_comunes,
    orden_a,
    orden_b
FROM mother.congreso_coincidencia
WHERE CAST(CAST(legislatura AS INTEGER) AS VARCHAR) = '${inputs.leg_coinc.value}'
ORDER BY orden_a, orden_b
```

```sql coincidencia_grandes
-- coincidencia de cada grupo con los dos grupos mayores de la legislatura
WITH grandes AS (
    SELECT grupo_siglas
    FROM mother.congreso_grupos_voto
    WHERE CAST(CAST(legislatura AS INTEGER) AS VARCHAR) = '${inputs.leg_coinc.value}' AND NOT coalesce(es_mixto, false)
    ORDER BY diputados_mediana DESC
    LIMIT 2
)
SELECT
    c.grupo_a_nombre AS grupo,
    'Con ' || c.grupo_b_nombre AS con,
    c.coincidencia_pct,
    c.orden_a
FROM mother.congreso_coincidencia c
WHERE CAST(CAST(c.legislatura AS INTEGER) AS VARCHAR) = '${inputs.leg_coinc.value}'
  AND c.grupo_b IN (SELECT grupo_siglas FROM grandes)
ORDER BY c.orden_a, c.orden_b
```

```sql coincidencia_extremos
SELECT
    arg_max(grupo_a_nombre || ' y ' || grupo_b_nombre, coincidencia_pct) AS mas_par,
    max(coincidencia_pct) AS mas_pct,
    arg_min(grupo_a_nombre || ' y ' || grupo_b_nombre, coincidencia_pct) AS menos_par,
    min(coincidencia_pct) AS menos_pct
FROM mother.congreso_coincidencia
WHERE legislatura = (SELECT max(legislatura) FROM mother.congreso_coincidencia)
  AND orden_a < orden_b
```

```sql apoyos
SELECT
    grupo_corto AS grupo,
    presidente,
    votaciones,
    apoyo_pct,
    decisivo_pct,
    color
FROM mother.congreso_apoyos_gobierno
WHERE CAST(CAST(legislatura AS INTEGER) AS VARCHAR) = '${inputs.leg_coinc.value}'
ORDER BY presidente, apoyo_pct DESC
```

```sql grupos_voto
SELECT
    grupo_corto AS grupo,
    diputados_mediana,
    votaciones,
    si_pct,
    no_pct,
    abstencion_pct,
    participacion_pct,
    disciplina_pct,
    lado_ganador_pct,
    coincide_gobierno_pct
FROM mother.congreso_grupos_voto
WHERE CAST(CAST(legislatura AS INTEGER) AS VARCHAR) = '${inputs.leg_coinc.value}'
ORDER BY diputados_mediana DESC
```

```sql leyes_leg
SELECT
    i.legislatura,
    l.legislatura_romano || ' (' || CAST(CAST(l.anio_inicio AS INTEGER) AS VARCHAR) || ')' AS etiqueta,
    i.origen,
    count(*) FILTER (WHERE i.aprobada) AS aprobadas
FROM mother.congreso_iniciativas_legislativas i
JOIN mother.congreso_legislaturas l ON l.legislatura = i.legislatura
GROUP BY i.legislatura, l.legislatura_romano, l.anio_inicio, i.origen
ORDER BY i.legislatura, i.origen
```

```sql leyes_origen
SELECT
    origen,
    count(*) AS presentadas,
    count(*) FILTER (WHERE aprobada) AS aprobadas,
    100.0 * count(*) FILTER (WHERE aprobada) / count(*) AS aprobadas_pct,
    100.0 * count(*) FILTER (WHERE estado = 'Caducada') / count(*) AS caducadas_pct,
    100.0 * count(*) FILTER (WHERE estado = 'Rechazada') / count(*) AS rechazadas_pct,
    median(dias_tramitacion) AS mediana_dias
FROM mother.congreso_iniciativas_legislativas
GROUP BY origen
ORDER BY presentadas DESC
```

```sql leyes_tramitacion
SELECT
    i.legislatura,
    l.legislatura_romano || ' (' || CAST(CAST(l.anio_inicio AS INTEGER) AS VARCHAR) || ')' AS etiqueta,
    count(*) FILTER (WHERE i.aprobada) AS aprobadas,
    count(*) FILTER (WHERE i.aprobada AND i.es_organica) AS organicas,
    median(i.dias_tramitacion) AS mediana_dias,
    100.0 * count(*) FILTER (WHERE i.origen = 'Proyecto de ley del Gobierno' AND i.aprobada)
        / nullif(count(*) FILTER (WHERE i.origen = 'Proyecto de ley del Gobierno'), 0) AS proyectos_aprobados_pct,
    l.leyes_por_anio
FROM mother.congreso_iniciativas_legislativas i
JOIN mother.congreso_legislaturas l ON l.legislatura = i.legislatura
GROUP BY i.legislatura, l.legislatura_romano, l.anio_inicio, l.leyes_por_anio
ORDER BY i.legislatura
```

```sql leyes_ult
SELECT * FROM ${leyes_tramitacion} WHERE legislatura = (SELECT max(legislatura) FROM ${leyes_tramitacion})
```

```sql preguntas_gob
SELECT
    legislatura_romano || ' · ' || presidente AS gobierno,
    legislatura,
    presidente,
    preguntas,
    contestadas_pct,
    mediana_dias_cierre
FROM mother.congreso_preguntas_resumen
WHERE grupo_siglas = 'Total'
ORDER BY legislatura, presidente
```

```sql preguntas_ult
SELECT * FROM ${preguntas_gob} WHERE legislatura = (SELECT max(legislatura) FROM ${preguntas_gob})
ORDER BY preguntas DESC LIMIT 1
```

```sql plazo
SELECT
    legislatura_romano,
    legislatura_romano || ' · ' || presidente AS gobierno,
    legislatura,
    presidente,
    muestra,
    contestadas,
    fuera_plazo_pct,
    ic95_pp,
    al_limite_pct,
    mediana_dias_habiles,
    mediana_dias_naturales,
    mediana_dias_calificacion_publicacion,
    mediana_dias_publicacion_respuesta,
    fuera_plazo_cierre_pct
FROM mother.congreso_preguntas_plazo
ORDER BY legislatura, presidente
```

```sql plazo_ult
SELECT * FROM ${plazo} WHERE legislatura = (SELECT max(legislatura) FROM ${plazo})
ORDER BY contestadas DESC LIMIT 1
```

```sql plazo_primero
SELECT * FROM ${plazo} ORDER BY legislatura, contestadas DESC LIMIT 1
```

```sql plazo_dias
SELECT
    CAST(CAST(dias_habiles AS INTEGER) AS VARCHAR) AS dias,
    dias_habiles,
    preguntas_pct AS preguntas,
    CASE WHEN dias_habiles > 20 THEN 'Fuera de plazo' ELSE 'Dentro de plazo' END AS plazo
FROM mother.congreso_preguntas_plazo_dias
WHERE legislatura = (SELECT max(legislatura) FROM mother.congreso_preguntas_plazo_dias)
ORDER BY dias_habiles
```

```sql preguntas_grupo
SELECT
    grupo_corto AS grupo,
    preguntas,
    contestadas_pct,
    mediana_dias_cierre
FROM mother.congreso_preguntas_resumen
WHERE grupo_siglas <> 'Total'
  AND legislatura = (SELECT max(legislatura) FROM mother.congreso_preguntas_resumen)
ORDER BY preguntas DESC
```

```sql preguntas_mes
SELECT
    fecha,
    preguntas,
    mediana_dias_cierre
FROM mother.congreso_preguntas_mensual
ORDER BY fecha
```

```sql presupuesto
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    anio,
    obligaciones_meur,
    obligaciones_meur_real,
    obligaciones_eur_hab_real,
    anio_base
FROM mother.congreso_presupuesto_cortes
ORDER BY anio
```

```sql presupuesto_ult
SELECT
    p.*,
    (SELECT obligaciones_eur_hab_real FROM ${presupuesto} WHERE anio = 2008) AS eur_hab_2008
FROM ${presupuesto} p
WHERE anio = (SELECT max(anio) FROM ${presupuesto})
```

# 🏛️ El Congreso en datos: quién lo forma, qué vota y qué aprueba

El **Congreso de los Diputados** tiene 350 escaños, elige al presidente del Gobierno, aprueba las leyes junto con el Senado y controla al Gobierno con preguntas, interpelaciones y comisiones. Esta página reúne lo que dicen sus propios datos abiertos: quién se sienta en él desde 1979, qué se vota en el Pleno desde 2011, quién vota con quién, cuántas leyes salen adelante y si el Gobierno contesta a tiempo las preguntas escritas. La XV Legislatura se disolvió el 6 de octubre de 2026.

<Grid cols=4>
    <KpiCard
        title="Mujeres en el Congreso"
        value={ultima[0]?.mujeres_pct}
        formattedValue="{formatNumber(ultima[0]?.mujeres_pct, 1)} %"
        period="{ultima[0]?.legislatura_romano} Legislatura · {formatNumber(primera[0]?.mujeres_pct, 1)} % en la I (1979) · media UE-27: {formatNumber(mujeres_resumen[0]?.ue, 1)} %"
        source="Congreso de los Diputados; Banco Mundial (UIP)"
        sparklineData={legislaturas.map(d => ({...d, y: d.mujeres_pct}))}
    />
    <KpiCard
        title="Votaciones en el Pleno"
        value={ultima[0]?.votaciones_por_anio}
        formattedValue={formatNumber(ultima[0]?.votaciones_por_anio, 0)}
        unit="al año"
        period="{formatNumber(ultima[0]?.votaciones, 0)} en la {ultima[0]?.legislatura_romano} Legislatura"
        source="Congreso, datos abiertos de votaciones"
    />
    <KpiCard
        title="Votaciones que pierde el Gobierno"
        value={derrotas_ult[0]?.derrotas_pct}
        formattedValue="{formatNumber(derrotas_ult[0]?.derrotas_pct, 1)} %"
        period="{formatNumber(derrotas_ult[0]?.derrotas, 0)} de {formatNumber(derrotas_ult[0]?.con_posicion, 0)} en la {ultima[0]?.legislatura_romano} Legislatura · elaboración propia"
        source="Congreso, datos abiertos de votaciones"
        sparklineData={votaciones_leg.map(d => ({...d, y: d.derrotas_pct}))}
    />
    <KpiCard
        title="Preguntas escritas contestadas fuera de plazo"
        value={plazo_ult[0]?.fuera_plazo_pct}
        formattedValue="{formatNumber(plazo_ult[0]?.fuera_plazo_pct, 1)} %"
        period="{ultima[0]?.legislatura_romano} Legislatura · el {formatNumber(plazo_ult[0]?.al_limite_pct, 0)} % llega en los últimos 6 días del plazo · muestra, elaboración propia"
        source="Congreso, fichas de iniciativas"
    />
</Grid>

## ¿Quién se sienta en el Congreso?

En la {ultima[0]?.legislatura_romano} Legislatura, el {formatNumber(ultima[0]?.mujeres_pct, 1)} % de los diputados que tomaron posesión al empezar eran mujeres, frente al {formatNumber(primera[0]?.mujeres_pct, 1)} % de la I Legislatura (1979). La edad media al tomar posesión fue de {formatNumber(ultima[0]?.edad_media, 1)} años y el {formatNumber(ultima[0]?.nuevos_pct, 0)} % no había sido diputado antes. Durante la legislatura entraron {formatNumber(ultima[0]?.sustitutos, 0)} sustitutos para cubrir vacantes.

<LineChart
    data={legislaturas}
    x=etiqueta
    y={['mujeres_pct', 'nuevos_pct']}
    yFmt='0'
    sort=false
    yAxisTitle="%"
    title="Mujeres y diputados nuevos entre los diputados iniciales de cada legislatura (%)"
/>

<p class="text-xs text-gray-500">Diputados iniciales: los elegidos que tomaron posesión al constituirse la cámara (alta hasta 7 días después). Nuevos: no habían sido diputados en ninguna legislatura anterior desde la I (comparando el nombre; sin dato en la I).</p>

<BarChart
    data={legislaturas.filter(d => d.edad_media != null)}
    x=etiqueta
    y=edad_media
    yFmt='0.0'
    sort=false
    yMin=40
    title="Edad media de los diputados al tomar posesión (años)"
/>

Por grupo parlamentario, en la última legislatura:

<DataTable data={grupos_xv} rows=all>
    <Column id=grupo_corto title="Grupo"/>
    <Column id=diputados title="Diputados iniciales" fmt='0'/>
    <Column id=sustitutos title="Sustitutos" fmt='0'/>
    <Column id=mujeres_pct title="% mujeres" fmt='0' contentType=bar barColor="#c4b5fd"/>
    <Column id=nuevos_pct title="% nuevos" fmt='0'/>
    <Column id=edad_media title="Edad media" fmt='0.0'/>
</DataTable>

<p class="text-xs text-gray-500">Cada diputado cuenta en el último grupo al que perteneció (la fuente no da el grupo de inicio): quien pasó al Mixto durante la legislatura cuenta en el Mixto.</p>

## Mujeres en el parlamento: España frente a Europa

España está entre los parlamentos con más mujeres de la Unión Europea: {formatNumber(mujeres_resumen[0]?.es, 1)} % de los escaños de la cámara baja en {mujeres_resumen[0]?.anio}, frente a una media de la UE-27 del {formatNumber(mujeres_resumen[0]?.ue, 1)} % (puesto {mujeres_resumen[0]?.puesto_ue} de 27). La ley de igualdad de 2007 obliga a que las listas electorales tengan al menos un 40 % de cada sexo.

<LineChart
    data={mujeres_paises}
    x=anio
    y=mujeres_pct
    series=territorio
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de escaños"
    title="Mujeres en el parlamento nacional (cámara baja), % de los escaños"
/>

<BarChart
    data={mujeres_europa_ult}
    x=pais
    y=mujeres_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0'
    seriesColors={{'España': '#c2410c', 'Media UE-27': '#1e3a8a', 'Otros países': '#94a3b8'}}
    title="Mujeres en el parlamento, último dato (%)"
/>

## ¿Cuántos habitantes representa cada diputado?

La ley electoral da a cada provincia un mínimo de dos escaños (uno a Ceuta y otro a Melilla) y reparte el resto según la población. Por eso un escaño cuesta muchos menos habitantes en las provincias pequeñas: en la última legislatura, de {formatNumber(circ_resumen[0]?.min_hab, 0)} habitantes por diputado en {circ_resumen[0]?.min_prov} a {formatNumber(circ_resumen[0]?.max_hab, 0)} en {circ_resumen[0]?.max_prov} (media de España: {formatNumber(circ_resumen[0]?.media_hab, 0)}; sin contar Ceuta y Melilla). Elaboración propia con la población del INE.

<MapaEspana
    data={circ}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="habitantes_por_escano"
    valueFmt='#,##0'
    link="ruta"
    colorPalette={['#fef3c7', '#f59e0b', '#7c2d12']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Congreso, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'habitantes_por_escano', title: 'Habitantes por diputado', fmt: '#,##0'},
        {id: 'escanos', title: 'Diputados', fmt: '0'},
        {id: 'indice_representacion', title: 'Índice de representación (1 = proporcional)', fmt: '0.00'}
    ]}
/>

<DataTable data={circ} rows=10 search=true link=ruta showLinkCol=false>
    <Column id=provincia title="Circunscripción"/>
    <Column id=escanos title="Diputados" fmt='0'/>
    <Column id=poblacion title="Población" fmt='#,##0'/>
    <Column id=habitantes_por_escano title="Habitantes por diputado" fmt='#,##0' contentType=bar barColor="#fcd34d"/>
    <Column id=indice_representacion title="Índice de representación" fmt='0.00'/>
    <Column id=mujeres_pct title="% mujeres" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Índice de representación: parte de los 350 escaños que elige la provincia dividida entre su parte de la población de España. 1 = proporcional; 2 = el doble de escaños de los que le tocarían por población.</p>

## ¿Qué se vota en el Pleno?

Cada votación del Pleno queda en los datos abiertos del Congreso con el voto de cada diputado. La mayoría son proposiciones no de ley y mociones (textos que piden algo al Gobierno sin obligarle), enmiendas y votaciones de leyes. 2026 incluye solo hasta la disolución.

<BarChart
    data={votaciones_anual}
    x=anio_txt
    y=votaciones
    series=tipo
    sort=false
    title="Votaciones del Pleno del Congreso por año y tipo"
/>

<DataTable data={votaciones_leg} rows=all>
    <Column id=etiqueta title="Legislatura"/>
    <Column id=votaciones title="Votaciones" fmt='#,##0'/>
    <Column id=aprobadas_pct title="% aprobadas" fmt='0'/>
    <Column id=derrotas title="Derrotas del Gobierno" fmt='0'/>
    <Column id=derrotas_pct title="% derrotas del Gobierno" fmt='0.0' contentType=bar barColor="#fca5a5"/>
</DataTable>

## ¿Con quién saca adelante el Gobierno sus votaciones?

Un Gobierno con mayoría absoluta casi nunca pierde una votación; uno en minoría depende de otros grupos. La tabla cuenta, por Gobierno, las votaciones en que el grupo del presidente votó Sí y salió No, o votó No y salió Sí. Elaboración propia: en la {ultima[0]?.legislatura_romano} Legislatura el Gobierno perdió el {formatNumber(derrotas_ult[0]?.derrotas_pct, 1)} % de las votaciones en que su grupo votó Sí o No.

<BarChart
    data={derrotas_gobierno}
    x=gobierno_txt
    y=derrotas_pct
    series=partido
    sort=false
    swapXY=true
    yFmt='0.0'
    seriesColors={{'PSOE': '#e30613', 'PP': '#1d84ce'}}
    title="Votaciones que pierde el Gobierno, % de las que su grupo votó Sí o No"
/>

En la última legislatura, por tipo de votación:

<DataTable data={derrotas_tipo} rows=all>
    <Column id=tipo title="Tipo"/>
    <Column id=votaciones title="Votaciones" fmt='#,##0'/>
    <Column id=derrotas title="Derrotas" fmt='0'/>
    <Column id=derrotas_pct title="% derrotas" fmt='0.0' contentType=bar barColor="#fca5a5"/>
</DataTable>

Elige una legislatura para ver qué grupos acompañaron al Gobierno en las votaciones que ganó con su Sí. **Apoyo**: parte de esas votaciones en que el grupo también votó Sí. **Decisivo**: parte en que, sin los síes de ese grupo, la votación no habría salido.

<Dropdown data={lista_leg} name=leg_coinc value=leg label=etiqueta title="Legislatura" defaultValue="15" />

<BarChart
    data={apoyos}
    x=grupo
    y={['apoyo_pct', 'decisivo_pct']}
    type=grouped
    swapXY=true
    sort=false
    yFmt='0'
    title="Apoyo de cada grupo a las votaciones que el Gobierno gana con su Sí (%)"
/>

<DataTable data={apoyos} rows=all>
    <Column id=presidente title="Gobierno de"/>
    <Column id=grupo title="Grupo"/>
    <Column id=votaciones title="Votaciones" fmt='#,##0'/>
    <Column id=apoyo_pct title="Apoyo (%)" fmt='0' contentType=bar barColor="#86efac"/>
    <Column id=decisivo_pct title="Decisivo (%)" fmt='0'/>
</DataTable>

## ¿Quién vota con quién?

Coincidencia de voto entre grupos en la legislatura elegida arriba: parte de las votaciones en que la mayoría de los dos grupos votó lo mismo (Sí, No o Abstención). Como en el Pleno se vota Sí a muchas cosas, dos grupos coinciden bastante aunque no pacten; la columna **esperada** dice cuánto coincidirían si cada uno votara al azar con sus propias frecuencias, y la **diferencia** es lo que separa la observada de esa referencia. En la última legislatura, los que más coincidieron fueron {coincidencia_extremos[0]?.mas_par} ({formatNumber(coincidencia_extremos[0]?.mas_pct, 0)} %) y los que menos, {coincidencia_extremos[0]?.menos_par} ({formatNumber(coincidencia_extremos[0]?.menos_pct, 0)} %). Elaboración propia; sin el Grupo Mixto, que reúne partidos que votan distinto.

<BarChart
    data={coincidencia_grandes}
    x=grupo
    y=coincidencia_pct
    series=con
    type=grouped
    swapXY=true
    sort=false
    yFmt='0'
    yMax=100
    title="Coincidencia de voto de cada grupo con los dos grupos mayores (%)"
/>

<DataTable data={coincidencia} rows=15 search=true>
    <Column id=grupo title="Grupo"/>
    <Column id=con title="Con"/>
    <Column id=coincidencia_pct title="Coincidencia (%)" fmt='0' contentType=colorscale colorScale=positive/>
    <Column id=coincidencia_esperada_pct title="Esperada (%)" fmt='0'/>
    <Column id=diferencia title="Diferencia (puntos)" fmt='+0;-0;0'/>
    <Column id=votaciones_comunes title="Votaciones" fmt='#,##0'/>
</DataTable>

Cómo vota cada grupo en esa legislatura: qué parte de las votaciones apoya, rechaza o se abstiene, cuántos de sus diputados votan (participación), cuántos lo hacen como la mayoría de su grupo (disciplina) y en qué parte de las votaciones acaba en el lado ganador.

<DataTable data={grupos_voto} rows=all>
    <Column id=grupo title="Grupo"/>
    <Column id=diputados_mediana title="Diputados" fmt='0'/>
    <Column id=si_pct title="% Sí" fmt='0'/>
    <Column id=no_pct title="% No" fmt='0'/>
    <Column id=abstencion_pct title="% Abst." fmt='0'/>
    <Column id=participacion_pct title="Participación (%)" fmt='0.0'/>
    <Column id=disciplina_pct title="Disciplina (%)" fmt='0.0'/>
    <Column id=lado_ganador_pct title="Lado ganador (%)" fmt='0'/>
    <Column id=coincide_gobierno_pct title="Vota como el Gobierno (%)" fmt='0'/>
</DataTable>

## ¿Cuántas leyes aprueba el Congreso?

En la {leyes_ult[0]?.etiqueta} se aprobaron {formatNumber(leyes_ult[0]?.aprobadas, 0)} leyes ({formatNumber(leyes_ult[0]?.organicas, 0)} orgánicas), {formatNumber(leyes_ult[0]?.leyes_por_anio, 1)} por año de legislatura. La mayoría nacen como proyectos del Gobierno; las proposiciones de los grupos son muchas más, pero pocas salen adelante. Las que no se aprueban antes de la disolución caducan. Los decretos-ley del Gobierno se cuentan aparte en [Decretos-ley](/transparencia/decretos-ley).

<BarChart
    data={leyes_leg}
    x=etiqueta
    y=aprobadas
    series=origen
    sort=false
    title="Leyes aprobadas por legislatura según su origen"
/>

<DataTable data={leyes_tramitacion} rows=all>
    <Column id=etiqueta title="Legislatura"/>
    <Column id=aprobadas title="Leyes aprobadas" fmt='0'/>
    <Column id=organicas title="Orgánicas" fmt='0'/>
    <Column id=leyes_por_anio title="Por año" fmt='0.0'/>
    <Column id=proyectos_aprobados_pct title="% proyectos del Gobierno aprobados" fmt='0'/>
    <Column id=mediana_dias title="Mediana de días de tramitación" fmt='0'/>
</DataTable>

Qué pasa con cada tipo de iniciativa (legislaturas X a XV):

<DataTable data={leyes_origen} rows=all>
    <Column id=origen title="Origen"/>
    <Column id=presentadas title="Presentadas" fmt='#,##0'/>
    <Column id=aprobadas title="Aprobadas" fmt='#,##0'/>
    <Column id=aprobadas_pct title="% aprobadas" fmt='0' contentType=bar barColor="#86efac"/>
    <Column id=caducadas_pct title="% caducadas" fmt='0'/>
    <Column id=rechazadas_pct title="% rechazadas" fmt='0'/>
    <Column id=mediana_dias title="Mediana de días (aprobadas)" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Días de tramitación: del registro en el Congreso al cierre (aprobación definitiva tras el paso por el Senado). El cierre se conoce por meses: error de ±15 días.</p>

## ¿Contesta el Gobierno a tiempo?

Los diputados pueden hacer preguntas por escrito al Gobierno, que según el Reglamento del Congreso (art. 190) debe contestarlas en 20 días desde que se publican en el Boletín Oficial de las Cortes Generales (días hábiles, sin contar enero, julio y agosto). La ficha de cada pregunta trae la fecha en que se publicó y la fecha en que llegó la respuesta; SpainFacts ha leído una muestra al azar de {formatNumber(plazo_ult[0]?.muestra, 0)} fichas de la {ultima[0]?.legislatura_romano} Legislatura. Resultado: el Gobierno de {plazo_ult[0]?.presidente} contestó fuera de plazo el {formatNumber(plazo_ult[0]?.fuera_plazo_pct, 1)} % de las preguntas (margen de error de ±{formatNumber(plazo_ult[0]?.ic95_pp, 1)} puntos), pero casi siempre al límite: la mediana es de {formatNumber(plazo_ult[0]?.mediana_dias_habiles, 0)} días hábiles ({formatNumber(plazo_ult[0]?.mediana_dias_naturales, 0)} naturales) y el {formatNumber(plazo_ult[0]?.al_limite_pct, 0)} % de las respuestas llega entre el día 15 y el 20. No siempre fue así: con el Gobierno de {plazo_primero[0]?.presidente}, en la {plazo_primero[0]?.legislatura_romano} Legislatura, llegó fuera de plazo el {formatNumber(plazo_primero[0]?.fuera_plazo_pct, 0)} % de las respuestas. Elaboración propia.

<BarChart
    data={plazo_dias}
    x=dias
    y=preguntas
    series=plazo
    sort=false
    yFmt='0'
    yAxisTitle="% de las contestadas"
    seriesColors={{'Dentro de plazo': '#93c5fd', 'Fuera de plazo': '#ef4444'}}
    title="Días hábiles desde la publicación de la pregunta hasta la respuesta ({ultima[0]?.legislatura_romano} Legislatura, muestra; 30 = 30 o más)"
/>

<DataTable data={plazo} rows=all>
    <Column id=gobierno title="Legislatura y Gobierno"/>
    <Column id=contestadas title="Contestadas en la muestra" fmt='#,##0'/>
    <Column id=fuera_plazo_pct title="% fuera de plazo" fmt='0.0' contentType=bar barColor="#fca5a5"/>
    <Column id=ic95_pp title="Margen de error (± puntos)" fmt='0.0'/>
    <Column id=al_limite_pct title="% en los días 15 a 20" fmt='0'/>
    <Column id=mediana_dias_habiles title="Mediana de días hábiles" fmt='0'/>
    <Column id=fuera_plazo_cierre_pct title="% que saldría contando hasta el cierre" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Muestra aleatoria de preguntas de cada legislatura leída en la ficha del buscador del Congreso. El plazo se cuenta de lunes a viernes, sin enero, julio ni agosto y sin descontar festivos: si acaso, sobrestima los días. La última columna muestra el error que se comete si se usa la fecha de cierre del buscador, que es la de publicación de la respuesta en el boletín: la pregunta tarda unos {formatNumber(plazo_ult[0]?.mediana_dias_calificacion_publicacion, 0)} días en publicarse tras su admisión y la respuesta otros {formatNumber(plazo_ult[0]?.mediana_dias_publicacion_respuesta, 0)} días tras llegar.</p>

Todas las preguntas, de la admisión a trámite hasta que el boletín publica la respuesta: en la {ultima[0]?.legislatura_romano} Legislatura se registraron {formatNumber(preguntas_ult[0]?.preguntas, 0)} preguntas escritas y se contestó el {formatNumber(preguntas_ult[0]?.contestadas_pct, 0)} %; las demás caducaron con la disolución, se retiraron o no se admitieron.

<DataTable data={preguntas_gob} rows=all>
    <Column id=gobierno title="Legislatura y Gobierno"/>
    <Column id=preguntas title="Preguntas" fmt='#,##0'/>
    <Column id=contestadas_pct title="% contestadas" fmt='0'/>
    <Column id=mediana_dias_cierre title="Mediana de días hasta publicar la respuesta" fmt='0'/>
</DataTable>

<BarChart
    data={preguntas_mes}
    x=fecha
    y=preguntas
    title="Preguntas escritas calificadas por mes"
/>

Quién pregunta, en la última legislatura: la oposición hace casi todas las preguntas.

<DataTable data={preguntas_grupo} rows=all>
    <Column id=grupo title="Grupo"/>
    <Column id=preguntas title="Preguntas" fmt='#,##0' contentType=bar barColor="#93c5fd"/>
    <Column id=contestadas_pct title="% contestadas" fmt='0'/>
    <Column id=mediana_dias_cierre title="Mediana de días hasta publicar la respuesta" fmt='0'/>
</DataTable>

## ¿Cuánto cuestan las Cortes?

El presupuesto de la sección «Cortes Generales» (Congreso, Senado y órganos que dependen de ellos) fue de {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 0)} millones de euros en {presupuesto_ult[0]?.anio}: {formatNumber(presupuesto_ult[0]?.obligaciones_eur_hab_real, 2)} euros por habitante, frente a {formatNumber(presupuesto_ult[0]?.eur_hab_2008, 2)} euros de {presupuesto_ult[0]?.anio_base} en 2008, descontada la inflación.

<BarChart
    data={presupuesto}
    x=anio_txt
    y=obligaciones_eur_hab_real
    yFmt='0.00'
    sort=false
    title="Gasto de las Cortes Generales por habitante (euros de {presupuesto_ult[0]?.anio_base}, descontada la inflación)"
/>

<p class="text-xs text-gray-500">Obligaciones reconocidas de la sección 02 del Presupuesto del Estado. Faltan 2017 y 2020 (no se localizó en el BOE la resolución de cierre de esos años). Total en millones de euros corrientes: {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 1)} en {presupuesto_ult[0]?.anio}.</p>

## Fuentes y notas

- **Diputados**: Congreso de los Diputados, [buscador de diputados](https://www.congreso.es/es/busqueda-de-diputados) (género, grupo, circunscripción, fechas de alta y baja de cada legislatura desde la I) y ficha de cada diputado (fecha de nacimiento, legislaturas X a XV). Son los mismos datos que los ficheros de [datos abiertos de diputados](https://www.congreso.es/es/opendata/diputados). El grupo de cada diputado es el último en que estuvo.
- **Votaciones**: [datos abiertos de votaciones](https://www.congreso.es/es/opendata/votaciones) del Pleno, legislaturas X a XV (desde diciembre de 2011): voto de cada diputado. SpainFacts lo agrega por grupo y no publica el voto individual. Resultado calculado con los totales (mayoría simple; 176 síes en votaciones de conjunto de leyes orgánicas e investiduras en primera votación). La posición de un grupo es lo que votó la mayoría de sus diputados. Las votaciones por llamamiento (investiduras y moción de censura) no se publican con voto electrónico y no están.
- **Iniciativas y preguntas**: [buscador de iniciativas](https://www.congreso.es/es/busqueda-de-iniciativas) del Congreso (exportación JSON): proyectos y proposiciones de ley e iniciativas legislativas populares (X-XV) y preguntas al Gobierno con respuesta escrita (XII-XV), con sus fechas de registro, calificación y cierre; y la ficha de cada iniciativa (fechas de publicación y de contestación) para una muestra aleatoria de preguntas.
- **Mujeres en otros parlamentos**: Unión Interparlamentaria, a través del [Banco Mundial](https://data.worldbank.org/indicator/SG.GEN.PARL.ZS) (SG.GEN.PARL.ZS): % de escaños de la cámara baja o única ocupados por mujeres.
- **Presupuesto**: Intervención General de la Administración del Estado, ejecución del Presupuesto del Estado de diciembre publicada en el [BOE](https://www.boe.es/datosabiertos/); deflactor y población del INE.
- **Elaboración propia**: derrotas del Gobierno, apoyos y coincidencia de voto entre grupos, plazo de respuesta a las preguntas escritas y habitantes por escaño. Método, fórmulas y limitaciones en [docs/elaboracion-propia/congreso.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/congreso.md).
- Relacionado: [Elecciones](/sociedad/elecciones), [Decretos-ley](/transparencia/decretos-ley), [Indultos](/transparencia/indultos).

<DownloadCsvButton data={legislaturas} filename="congreso_legislaturas" />
