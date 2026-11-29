---
title: "The Congress in data"
description: "Who sits in the Spanish Congress of Deputies, what it votes on and what it passes: women, age and turnover of deputies since 1979, inhabitants per seat, plenary votes since 2011, who votes with whom and who helps the Government win, laws passed, how fast the Government answers written questions and the budget of the Cortes."
i18n_origen: 27ed146d7dfc
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import DownloadCsvButton from '../../../../../../../src/lib/components/DownloadCsvButton.svelte';
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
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

# 🏛️ The Congress in data: who sits in it, what it votes on and what it passes

The **Congress of Deputies** has 350 seats, elects the Prime Minister, passes laws together with the Senate and holds the Government to account with questions, interpellations and committees. This page brings together what its own open data say: who has sat in it since 1979, what has been voted on in the plenary since 2011, who votes with whom, how many laws get through and whether the Government answers written questions on time. The 15th Legislature was dissolved on 6 October 2026.

<Grid cols=4>
    <KpiCard
        title="Women in Congress"
        value={ultima[0]?.mujeres_pct}
        formattedValue="{formatNumber(ultima[0]?.mujeres_pct, 1)} %"
        period="Legislature {ultima[0]?.legislatura_romano} · {formatNumber(primera[0]?.mujeres_pct, 1)} % in the 1st (1979) · EU-27 average: {formatNumber(mujeres_resumen[0]?.ue, 1)} %"
        source="Congress of Deputies; World Bank (IPU)"
        sparklineData={legislaturas.map(d => ({...d, y: d.mujeres_pct}))}
    />
    <KpiCard
        title="Plenary votes"
        value={ultima[0]?.votaciones_por_anio}
        formattedValue={formatNumber(ultima[0]?.votaciones_por_anio, 0)}
        unit="per year"
        period="{formatNumber(ultima[0]?.votaciones, 0)} in Legislature {ultima[0]?.legislatura_romano}"
        source="Congress, open voting data"
    />
    <KpiCard
        title="Votes the Government loses"
        value={derrotas_ult[0]?.derrotas_pct}
        formattedValue="{formatNumber(derrotas_ult[0]?.derrotas_pct, 1)} %"
        period="{formatNumber(derrotas_ult[0]?.derrotas, 0)} of {formatNumber(derrotas_ult[0]?.con_posicion, 0)} in Legislature {ultima[0]?.legislatura_romano} · SpainFacts calculation"
        source="Congress, open voting data"
        sparklineData={votaciones_leg.map(d => ({...d, y: d.derrotas_pct}))}
    />
    <KpiCard
        title="Written questions answered late"
        value={plazo_ult[0]?.fuera_plazo_pct}
        formattedValue="{formatNumber(plazo_ult[0]?.fuera_plazo_pct, 1)} %"
        period="Legislature {ultima[0]?.legislatura_romano} · {formatNumber(plazo_ult[0]?.al_limite_pct, 0)} % arrive in the last 6 days of the deadline · sample, SpainFacts calculation"
        source="Congress, initiative records"
    />
</Grid>

## Who sits in Congress?

In Legislature {ultima[0]?.legislatura_romano}, {formatNumber(ultima[0]?.mujeres_pct, 1)} % of the deputies who took their seats at the start were women, compared with {formatNumber(primera[0]?.mujeres_pct, 1)} % in the 1st Legislature (1979). Their average age on taking their seat was {formatNumber(ultima[0]?.edad_media, 1)} and {formatNumber(ultima[0]?.nuevos_pct, 0)} % had never been deputies before. During the legislature, {formatNumber(ultima[0]?.sustitutos, 0)} substitutes came in to fill vacancies.

<LineChart
    data={legislaturas}
    x=etiqueta
    y={['mujeres_pct', 'nuevos_pct']}
    yFmt='0'
    sort=false
    yAxisTitle="%"
    title="Women and first-time deputies among the initial deputies of each legislature (%)"
/>

<p class="text-xs text-gray-500">Initial deputies: those elected who took their seats when the chamber was constituted (sworn in up to 7 days later). First-time: not deputies in any earlier legislature since the 1st (matched by name; no data for the 1st).</p>

<BarChart
    data={legislaturas.filter(d => d.edad_media != null)}
    x=etiqueta
    y=edad_media
    yFmt='0.0'
    sort=false
    yMin=40
    title="Average age of deputies on taking their seat (years)"
/>

By parliamentary group, in the latest legislature:

<DataTable data={grupos_xv} rows=all>
    <Column id=grupo_corto title="Group"/>
    <Column id=diputados title="Initial deputies" fmt='0'/>
    <Column id=sustitutos title="Substitutes" fmt='0'/>
    <Column id=mujeres_pct title="% women" fmt='0' contentType=bar barColor="#c4b5fd"/>
    <Column id=nuevos_pct title="% first-time" fmt='0'/>
    <Column id=edad_media title="Average age" fmt='0.0'/>
</DataTable>

<p class="text-xs text-gray-500">Each deputy counts in the last group they belonged to (the source does not give the starting group): anyone who moved to the Mixed Group during the legislature counts in the Mixed Group.</p>

## Women in parliament: Spain compared with Europe

Spain has one of the parliaments with most women in the European Union: {formatNumber(mujeres_resumen[0]?.es, 1)} % of the seats in the lower house in {mujeres_resumen[0]?.anio}, against an EU-27 average of {formatNumber(mujeres_resumen[0]?.ue, 1)} % (ranked {mujeres_resumen[0]?.puesto_ue} out of 27). The 2007 equality law requires electoral lists to include at least 40 % of each sex.

<LineChart
    data={mujeres_paises}
    x=anio
    y=mujeres_pct
    series=territorio
    xFmt='0'
    yFmt='0'
    yAxisTitle="% of seats"
    title="Women in the national parliament (lower house), % of seats"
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
    title="Women in parliament, latest figure (%)"
/>

## How many inhabitants does each deputy represent?

Electoral law gives each province a minimum of two seats (one each to Ceuta and Melilla) and shares out the rest by population. That is why a seat takes far fewer inhabitants in small provinces: in the latest legislature, from {formatNumber(circ_resumen[0]?.min_hab, 0)} inhabitants per deputy in {circ_resumen[0]?.min_prov} to {formatNumber(circ_resumen[0]?.max_hab, 0)} in {circ_resumen[0]?.max_prov} (Spanish average: {formatNumber(circ_resumen[0]?.media_hab, 0)}; excluding Ceuta and Melilla). SpainFacts calculation with INE population figures.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Congress, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'habitantes_por_escano', title: 'Inhabitants per deputy', fmt: '#,##0'},
        {id: 'escanos', title: 'Deputies', fmt: '0'},
        {id: 'indice_representacion', title: 'Representation index (1 = proportional)', fmt: '0.00'}
    ]}
/>

<DataTable data={circ} rows=10 search=true link=ruta showLinkCol=false>
    <Column id=provincia title="Constituency"/>
    <Column id=escanos title="Deputies" fmt='0'/>
    <Column id=poblacion title="Population" fmt='#,##0'/>
    <Column id=habitantes_por_escano title="Inhabitants per deputy" fmt='#,##0' contentType=bar barColor="#fcd34d"/>
    <Column id=indice_representacion title="Representation index" fmt='0.00'/>
    <Column id=mujeres_pct title="% women" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Representation index: the province's share of the 350 seats divided by its share of Spain's population. 1 = proportional; 2 = twice the seats its population would give it.</p>

## What is voted on in the plenary?

Every plenary vote is recorded in the Congress open data with each deputy's vote. Most are non-legislative motions and motions (texts that ask the Government to do something without binding it), amendments and votes on bills. 2026 only runs until the dissolution.

<BarChart
    data={votaciones_anual}
    x=anio_txt
    y=votaciones
    series=tipo
    sort=false
    title="Plenary votes in the Congress by year and type"
/>

<DataTable data={votaciones_leg} rows=all>
    <Column id=etiqueta title="Legislature"/>
    <Column id=votaciones title="Votes" fmt='#,##0'/>
    <Column id=aprobadas_pct title="% passed" fmt='0'/>
    <Column id=derrotas title="Government defeats" fmt='0'/>
    <Column id=derrotas_pct title="% Government defeats" fmt='0.0' contentType=bar barColor="#fca5a5"/>
</DataTable>

## Who helps the Government win its votes?

A Government with an absolute majority hardly ever loses a vote; a minority one depends on other groups. The table counts, for each Government, the votes in which the Prime Minister's group voted Yes and the result was No, or voted No and the result was Yes. SpainFacts calculation: in Legislature {ultima[0]?.legislatura_romano} the Government lost {formatNumber(derrotas_ult[0]?.derrotas_pct, 1)} % of the votes in which its group voted Yes or No.

<BarChart
    data={derrotas_gobierno}
    x=gobierno_txt
    y=derrotas_pct
    series=partido
    sort=false
    swapXY=true
    yFmt='0.0'
    seriesColors={{'PSOE': '#e30613', 'PP': '#1d84ce'}}
    title="Votes the Government loses, % of those in which its group voted Yes or No"
/>

In the latest legislature, by type of vote:

<DataTable data={derrotas_tipo} rows=all>
    <Column id=tipo title="Type"/>
    <Column id=votaciones title="Votes" fmt='#,##0'/>
    <Column id=derrotas title="Defeats" fmt='0'/>
    <Column id=derrotas_pct title="% defeats" fmt='0.0' contentType=bar barColor="#fca5a5"/>
</DataTable>

Choose a legislature to see which groups backed the Government in the votes it won with its Yes. **Support**: share of those votes in which the group also voted Yes. **Decisive**: share in which, without that group's Yes votes, the vote would not have passed.

<Dropdown data={lista_leg} name=leg_coinc value=leg label=etiqueta title="Legislature" defaultValue="15" />

<BarChart
    data={apoyos}
    x=grupo
    y={['apoyo_pct', 'decisivo_pct']}
    type=grouped
    swapXY=true
    sort=false
    yFmt='0'
    title="Support from each group for the votes the Government wins with its Yes (%)"
/>

<DataTable data={apoyos} rows=all>
    <Column id=presidente title="Government of"/>
    <Column id=grupo title="Group"/>
    <Column id=votaciones title="Votes" fmt='#,##0'/>
    <Column id=apoyo_pct title="Support (%)" fmt='0' contentType=bar barColor="#86efac"/>
    <Column id=decisivo_pct title="Decisive (%)" fmt='0'/>
</DataTable>

## Who votes with whom?

Voting agreement between groups in the legislature chosen above: share of the votes in which the majority of both groups voted the same way (Yes, No or Abstain). Since the plenary votes Yes on many things, two groups agree quite often even without a deal; the **expected** column says how often they would agree if each voted at random with its own frequencies, and the **difference** is the gap between the observed figure and that benchmark. In the latest legislature, the pair that agreed most was {coincidencia_extremos[0]?.mas_par} ({formatNumber(coincidencia_extremos[0]?.mas_pct, 0)} %) and the pair that agreed least, {coincidencia_extremos[0]?.menos_par} ({formatNumber(coincidencia_extremos[0]?.menos_pct, 0)} %). SpainFacts calculation; excluding the Mixed Group, which brings together parties that vote differently.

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
    title="Voting agreement of each group with the two largest groups (%)"
/>

<DataTable data={coincidencia} rows=15 search=true>
    <Column id=grupo title="Group"/>
    <Column id=con title="With"/>
    <Column id=coincidencia_pct title="Agreement (%)" fmt='0' contentType=colorscale colorScale=positive/>
    <Column id=coincidencia_esperada_pct title="Expected (%)" fmt='0'/>
    <Column id=diferencia title="Difference (points)" fmt='+0;-0;0'/>
    <Column id=votaciones_comunes title="Votes" fmt='#,##0'/>
</DataTable>

How each group votes in that legislature: what share of votes it supports, opposes or abstains on, how many of its deputies vote (turnout), how many vote with the majority of their group (discipline) and how often it ends up on the winning side.

<DataTable data={grupos_voto} rows=all>
    <Column id=grupo title="Group"/>
    <Column id=diputados_mediana title="Deputies" fmt='0'/>
    <Column id=si_pct title="% Yes" fmt='0'/>
    <Column id=no_pct title="% No" fmt='0'/>
    <Column id=abstencion_pct title="% Abst." fmt='0'/>
    <Column id=participacion_pct title="Turnout (%)" fmt='0.0'/>
    <Column id=disciplina_pct title="Discipline (%)" fmt='0.0'/>
    <Column id=lado_ganador_pct title="Winning side (%)" fmt='0'/>
    <Column id=coincide_gobierno_pct title="Votes like the Government (%)" fmt='0'/>
</DataTable>

## How many laws does Congress pass?

In Legislature {leyes_ult[0]?.etiqueta}, {formatNumber(leyes_ult[0]?.aprobadas, 0)} laws were passed ({formatNumber(leyes_ult[0]?.organicas, 0)} organic laws), {formatNumber(leyes_ult[0]?.leyes_por_anio, 1)} per year of legislature. Most start as Government bills; bills from parliamentary groups are far more numerous, but few get through. Those not passed before the dissolution lapse. Government decree-laws are counted separately in [Decree-laws](/en/transparencia/decretos-ley).

<BarChart
    data={leyes_leg}
    x=etiqueta
    y=aprobadas
    series=origen
    sort=false
    title="Laws passed per legislature by origin"
/>

<DataTable data={leyes_tramitacion} rows=all>
    <Column id=etiqueta title="Legislature"/>
    <Column id=aprobadas title="Laws passed" fmt='0'/>
    <Column id=organicas title="Organic" fmt='0'/>
    <Column id=leyes_por_anio title="Per year" fmt='0.0'/>
    <Column id=proyectos_aprobados_pct title="% Government bills passed" fmt='0'/>
    <Column id=mediana_dias title="Median days in passage" fmt='0'/>
</DataTable>

What happens to each type of initiative (Legislatures 10 to 15):

<DataTable data={leyes_origen} rows=all>
    <Column id=origen title="Origin"/>
    <Column id=presentadas title="Introduced" fmt='#,##0'/>
    <Column id=aprobadas title="Passed" fmt='#,##0'/>
    <Column id=aprobadas_pct title="% passed" fmt='0' contentType=bar barColor="#86efac"/>
    <Column id=caducadas_pct title="% lapsed" fmt='0'/>
    <Column id=rechazadas_pct title="% rejected" fmt='0'/>
    <Column id=mediana_dias title="Median days (passed)" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Days in passage: from registration in Congress to closure (final approval after going through the Senate). The closure is known by month: error of ±15 days.</p>

## Does the Government answer on time?

Deputies can put written questions to the Government, which under the Rules of the Congress (art. 190) must answer within 20 days of their publication in the Official Gazette of the Cortes Generales (working days, not counting January, July and August). Each question's record gives the date it was published and the date the answer arrived; SpainFacts has read a random sample of {formatNumber(plazo_ult[0]?.muestra, 0)} records from Legislature {ultima[0]?.legislatura_romano}. Result: the Government of {plazo_ult[0]?.presidente} answered {formatNumber(plazo_ult[0]?.fuera_plazo_pct, 1)} % of the questions late (margin of error ±{formatNumber(plazo_ult[0]?.ic95_pp, 1)} points), but almost always at the last moment: the median is {formatNumber(plazo_ult[0]?.mediana_dias_habiles, 0)} working days ({formatNumber(plazo_ult[0]?.mediana_dias_naturales, 0)} calendar days) and {formatNumber(plazo_ult[0]?.al_limite_pct, 0)} % of the answers arrive between day 15 and day 20. It was not always like this: under the Government of {plazo_primero[0]?.presidente}, in Legislature {plazo_primero[0]?.legislatura_romano}, {formatNumber(plazo_primero[0]?.fuera_plazo_pct, 0)} % of the answers arrived late. SpainFacts calculation.

<BarChart
    data={plazo_dias}
    x=dias
    y=preguntas
    series=plazo
    sort=false
    yFmt='0'
    yAxisTitle="% of answered"
    seriesColors={{'Dentro de plazo': '#93c5fd', 'Fuera de plazo': '#ef4444'}}
    title="Working days from publication of the question to the answer (Legislature {ultima[0]?.legislatura_romano}, sample; 30 = 30 or more)"
/>

<DataTable data={plazo} rows=all>
    <Column id=gobierno title="Legislature and Government"/>
    <Column id=contestadas title="Answered in the sample" fmt='#,##0'/>
    <Column id=fuera_plazo_pct title="% late" fmt='0.0' contentType=bar barColor="#fca5a5"/>
    <Column id=ic95_pp title="Margin of error (± points)" fmt='0.0'/>
    <Column id=al_limite_pct title="% on days 15 to 20" fmt='0'/>
    <Column id=mediana_dias_habiles title="Median working days" fmt='0'/>
    <Column id=fuera_plazo_cierre_pct title="% late if counted to closure" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Random sample of questions from each legislature, read from the record in the Congress search engine. The deadline is counted Monday to Friday, excluding January, July and August and without deducting public holidays: if anything, it overstates the days. The last column shows the error made by using the closure date from the search engine, which is when the answer is published in the gazette: a question takes about {formatNumber(plazo_ult[0]?.mediana_dias_calificacion_publicacion, 0)} days to be published after admission and the answer another {formatNumber(plazo_ult[0]?.mediana_dias_publicacion_respuesta, 0)} days after it arrives.</p>

All questions, from admission until the gazette publishes the answer: in Legislature {ultima[0]?.legislatura_romano}, {formatNumber(preguntas_ult[0]?.preguntas, 0)} written questions were registered and {formatNumber(preguntas_ult[0]?.contestadas_pct, 0)} % were answered; the rest lapsed with the dissolution, were withdrawn or were not admitted.

<DataTable data={preguntas_gob} rows=all>
    <Column id=gobierno title="Legislature and Government"/>
    <Column id=preguntas title="Questions" fmt='#,##0'/>
    <Column id=contestadas_pct title="% answered" fmt='0'/>
    <Column id=mediana_dias_cierre title="Median days until the answer is published" fmt='0'/>
</DataTable>

<BarChart
    data={preguntas_mes}
    x=fecha
    y=preguntas
    title="Written questions admitted per month"
/>

Who asks, in the latest legislature: the opposition asks almost all the questions.

<DataTable data={preguntas_grupo} rows=all>
    <Column id=grupo title="Group"/>
    <Column id=preguntas title="Questions" fmt='#,##0' contentType=bar barColor="#93c5fd"/>
    <Column id=contestadas_pct title="% answered" fmt='0'/>
    <Column id=mediana_dias_cierre title="Median days until the answer is published" fmt='0'/>
</DataTable>

## How much do the Cortes cost?

The budget of the «Cortes Generales» section (Congress, Senate and the bodies that depend on them) was {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 0)} million euros in {presupuesto_ult[0]?.anio}: {formatNumber(presupuesto_ult[0]?.obligaciones_eur_hab_real, 2)} euros per inhabitant, compared with {formatNumber(presupuesto_ult[0]?.eur_hab_2008, 2)} euros of {presupuesto_ult[0]?.anio_base} in 2008, after adjusting for inflation.

<BarChart
    data={presupuesto}
    x=anio_txt
    y=obligaciones_eur_hab_real
    yFmt='0.00'
    sort=false
    title="Spending of the Cortes Generales per inhabitant (euros of {presupuesto_ult[0]?.anio_base}, adjusted for inflation)"
/>

<p class="text-xs text-gray-500">Recognised obligations of section 02 of the State Budget. 2017 and 2020 are missing (the year-end resolution for those years could not be found in the BOE). Total in current million euros: {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 1)} in {presupuesto_ult[0]?.anio}.</p>

## Sources and notes

- **Deputies**: Congress of Deputies, [deputy search](https://www.congreso.es/es/busqueda-de-diputados) (sex, group, constituency, start and end dates in each legislature since the 1st) and each deputy's record (date of birth, Legislatures 10 to 15). These are the same data as the [open data on deputies](https://www.congreso.es/es/opendata/diputados) files. Each deputy's group is the last one they were in.
- **Votes**: [open voting data](https://www.congreso.es/es/opendata/votaciones) of the plenary, Legislatures 10 to 15 (since December 2011): each deputy's vote. SpainFacts aggregates it by group and does not publish individual votes. Result calculated from the totals (simple majority; 176 Yes votes in final votes on organic laws and first-round investiture votes). A group's position is how most of its deputies voted. Roll-call votes (investitures and motions of no confidence) are not published as electronic votes and are not included.
- **Initiatives and questions**: Congress [initiative search](https://www.congreso.es/es/busqueda-de-iniciativas) (JSON export): Government and group bills and popular legislative initiatives (10-15) and questions to the Government for written answer (12-15), with their registration, admission and closure dates; and the record of each initiative (publication and answer dates) for a random sample of questions.
- **Women in other parliaments**: Inter-Parliamentary Union, via the [World Bank](https://data.worldbank.org/indicator/SG.GEN.PARL.ZS) (SG.GEN.PARL.ZS): % of seats in the lower or single house held by women.
- **Budget**: General Comptroller of the State Administration (IGAE), December execution of the State Budget published in the [BOE](https://www.boe.es/datosabiertos/); INE deflator and population.
- **SpainFacts calculations**: Government defeats, support and voting agreement between groups, answer times for written questions and inhabitants per seat. Method, formulas and limitations in [docs/elaboracion-propia/congreso.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/congreso.md).
- Related: [Elections](/en/sociedad/elecciones), [Decree-laws](/en/transparencia/decretos-ley), [Pardons](/en/transparencia/indultos).

<DownloadCsvButton data={legislaturas} filename="congreso_legislaturas" />
