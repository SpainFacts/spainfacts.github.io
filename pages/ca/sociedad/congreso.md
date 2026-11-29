---
title: "El Congrés en dades"
description: "Qui forma el Congrés dels Diputats, què vota i què aprova: dones, edat i renovació dels diputats des del 1979, habitants per escó, votacions del Ple des del 2011, amb qui vota cada grup i amb qui guanya el Govern, lleis aprovades, termini de resposta del Govern a les preguntes escrites i pressupost de les Corts."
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

# 🏛️ El Congrés en dades: qui el forma, què vota i què aprova

El **Congrés dels Diputats** té 350 escons, elegeix el president del Govern, aprova les lleis juntament amb el Senat i controla el Govern amb preguntes, interpel·lacions i comissions. Aquesta pàgina recull el que diuen les seves pròpies dades obertes: qui hi seu des del 1979, què es vota al Ple des del 2011, qui vota amb qui, quantes lleis tiren endavant i si el Govern contesta a temps les preguntes escrites. La XV Legislatura es va dissoldre el 6 d'octubre de 2026.

<Grid cols=4>
    <KpiCard
        title="Dones al Congrés"
        value={ultima[0]?.mujeres_pct}
        formattedValue="{formatNumber(ultima[0]?.mujeres_pct, 1)} %"
        period="{ultima[0]?.legislatura_romano} Legislatura · {formatNumber(primera[0]?.mujeres_pct, 1)} % a la I (1979) · mitjana UE-27: {formatNumber(mujeres_resumen[0]?.ue, 1)} %"
        source="Congrés dels Diputats; Banc Mundial (UIP)"
        sparklineData={legislaturas.map(d => ({...d, y: d.mujeres_pct}))}
    />
    <KpiCard
        title="Votacions al Ple"
        value={ultima[0]?.votaciones_por_anio}
        formattedValue={formatNumber(ultima[0]?.votaciones_por_anio, 0)}
        unit="l'any"
        period="{formatNumber(ultima[0]?.votaciones, 0)} a la {ultima[0]?.legislatura_romano} Legislatura"
        source="Congrés, dades obertes de votacions"
    />
    <KpiCard
        title="Votacions que perd el Govern"
        value={derrotas_ult[0]?.derrotas_pct}
        formattedValue="{formatNumber(derrotas_ult[0]?.derrotas_pct, 1)} %"
        period="{formatNumber(derrotas_ult[0]?.derrotas, 0)} de {formatNumber(derrotas_ult[0]?.con_posicion, 0)} a la {ultima[0]?.legislatura_romano} Legislatura · elaboració pròpia"
        source="Congrés, dades obertes de votacions"
        sparklineData={votaciones_leg.map(d => ({...d, y: d.derrotas_pct}))}
    />
    <KpiCard
        title="Preguntes escrites contestades fora de termini"
        value={plazo_ult[0]?.fuera_plazo_pct}
        formattedValue="{formatNumber(plazo_ult[0]?.fuera_plazo_pct, 1)} %"
        period="{ultima[0]?.legislatura_romano} Legislatura · el {formatNumber(plazo_ult[0]?.al_limite_pct, 0)} % arriba els últims 6 dies del termini · mostra, elaboració pròpia"
        source="Congrés, fitxes d'iniciatives"
    />
</Grid>

## Qui seu al Congrés?

A la {ultima[0]?.legislatura_romano} Legislatura, el {formatNumber(ultima[0]?.mujeres_pct, 1)} % dels diputats que van prendre possessió en començar eren dones, davant del {formatNumber(primera[0]?.mujeres_pct, 1)} % de la I Legislatura (1979). L'edat mitjana en prendre possessió va ser de {formatNumber(ultima[0]?.edad_media, 1)} anys i el {formatNumber(ultima[0]?.nuevos_pct, 0)} % no havia estat mai diputat. Durant la legislatura van entrar {formatNumber(ultima[0]?.sustitutos, 0)} substituts per cobrir vacants.

<LineChart
    data={legislaturas}
    x=etiqueta
    y={['mujeres_pct', 'nuevos_pct']}
    yFmt='0'
    sort=false
    yAxisTitle="%"
    title="Dones i diputats nous entre els diputats inicials de cada legislatura (%)"
/>

<p class="text-xs text-gray-500">Diputats inicials: els elegits que van prendre possessió en constituir-se la cambra (alta fins a 7 dies després). Nous: no havien estat diputats en cap legislatura anterior des de la I (comparant el nom; sense dada a la I).</p>

<BarChart
    data={legislaturas.filter(d => d.edad_media != null)}
    x=etiqueta
    y=edad_media
    yFmt='0.0'
    sort=false
    yMin=40
    title="Edat mitjana dels diputats en prendre possessió (anys)"
/>

Per grup parlamentari, a l'última legislatura:

<DataTable data={grupos_xv} rows=all>
    <Column id=grupo_corto title="Grup"/>
    <Column id=diputados title="Diputats inicials" fmt='0'/>
    <Column id=sustitutos title="Substituts" fmt='0'/>
    <Column id=mujeres_pct title="% dones" fmt='0' contentType=bar barColor="#c4b5fd"/>
    <Column id=nuevos_pct title="% nous" fmt='0'/>
    <Column id=edad_media title="Edat mitjana" fmt='0.0'/>
</DataTable>

<p class="text-xs text-gray-500">Cada diputat compta en l'últim grup al qual va pertànyer (la font no dona el grup d'inici): qui va passar al Mixt durant la legislatura compta al Mixt.</p>

## Dones al parlament: Espanya davant d'Europa

Espanya és entre els parlaments amb més dones de la Unió Europea: {formatNumber(mujeres_resumen[0]?.es, 1)} % dels escons de la cambra baixa el {mujeres_resumen[0]?.anio}, davant d'una mitjana de la UE-27 del {formatNumber(mujeres_resumen[0]?.ue, 1)} % (lloc {mujeres_resumen[0]?.puesto_ue} de 27). La llei d'igualtat del 2007 obliga que les llistes electorals tinguin almenys un 40 % de cada sexe.

<LineChart
    data={mujeres_paises}
    x=anio
    y=mujeres_pct
    series=territorio
    xFmt='0'
    yFmt='0'
    yAxisTitle="% d'escons"
    title="Dones al parlament nacional (cambra baixa), % dels escons"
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
    title="Dones al parlament, última dada (%)"
/>

## Quants habitants representa cada diputat?

La llei electoral dona a cada província un mínim de dos escons (un a Ceuta i un altre a Melilla) i reparteix la resta segons la població. Per això un escó costa molts menys habitants a les províncies petites: a l'última legislatura, de {formatNumber(circ_resumen[0]?.min_hab, 0)} habitants per diputat a {circ_resumen[0]?.min_prov} a {formatNumber(circ_resumen[0]?.max_hab, 0)} a {circ_resumen[0]?.max_prov} (mitjana d'Espanya: {formatNumber(circ_resumen[0]?.media_hab, 0)}; sense comptar Ceuta i Melilla). Elaboració pròpia amb la població de l'INE.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Congrés, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'habitantes_por_escano', title: 'Habitants per diputat', fmt: '#,##0'},
        {id: 'escanos', title: 'Diputats', fmt: '0'},
        {id: 'indice_representacion', title: 'Índex de representació (1 = proporcional)', fmt: '0.00'}
    ]}
/>

<DataTable data={circ} rows=10 search=true link=ruta showLinkCol=false>
    <Column id=provincia title="Circumscripció"/>
    <Column id=escanos title="Diputats" fmt='0'/>
    <Column id=poblacion title="Població" fmt='#,##0'/>
    <Column id=habitantes_por_escano title="Habitants per diputat" fmt='#,##0' contentType=bar barColor="#fcd34d"/>
    <Column id=indice_representacion title="Índex de representació" fmt='0.00'/>
    <Column id=mujeres_pct title="% dones" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Índex de representació: part dels 350 escons que elegeix la província dividida per la seva part de la població d'Espanya. 1 = proporcional; 2 = el doble d'escons dels que li tocarien per població.</p>

## Què es vota al Ple?

Cada votació del Ple queda a les dades obertes del Congrés amb el vot de cada diputat. La majoria són proposicions no de llei i mocions (textos que demanen alguna cosa al Govern sense obligar-lo), esmenes i votacions de lleis. El 2026 inclou només fins a la dissolució.

<BarChart
    data={votaciones_anual}
    x=anio_txt
    y=votaciones
    series=tipo
    sort=false
    title="Votacions del Ple del Congrés per any i tipus"
/>

<DataTable data={votaciones_leg} rows=all>
    <Column id=etiqueta title="Legislatura"/>
    <Column id=votaciones title="Votacions" fmt='#,##0'/>
    <Column id=aprobadas_pct title="% aprovades" fmt='0'/>
    <Column id=derrotas title="Derrotes del Govern" fmt='0'/>
    <Column id=derrotas_pct title="% derrotes del Govern" fmt='0.0' contentType=bar barColor="#fca5a5"/>
</DataTable>

## Amb qui tira endavant el Govern les seves votacions?

Un Govern amb majoria absoluta gairebé mai no perd una votació; un en minoria depèn d'altres grups. La taula compta, per Govern, les votacions en què el grup del president va votar Sí i va sortir No, o va votar No i va sortir Sí. Elaboració pròpia: a la {ultima[0]?.legislatura_romano} Legislatura el Govern va perdre el {formatNumber(derrotas_ult[0]?.derrotas_pct, 1)} % de les votacions en què el seu grup va votar Sí o No.

<BarChart
    data={derrotas_gobierno}
    x=gobierno_txt
    y=derrotas_pct
    series=partido
    sort=false
    swapXY=true
    yFmt='0.0'
    seriesColors={{'PSOE': '#e30613', 'PP': '#1d84ce'}}
    title="Votacions que perd el Govern, % de les que el seu grup va votar Sí o No"
/>

A l'última legislatura, per tipus de votació:

<DataTable data={derrotas_tipo} rows=all>
    <Column id=tipo title="Tipus"/>
    <Column id=votaciones title="Votacions" fmt='#,##0'/>
    <Column id=derrotas title="Derrotes" fmt='0'/>
    <Column id=derrotas_pct title="% derrotes" fmt='0.0' contentType=bar barColor="#fca5a5"/>
</DataTable>

Tria una legislatura per veure quins grups van acompanyar el Govern en les votacions que va guanyar amb el seu Sí. **Suport**: part d'aquestes votacions en què el grup també va votar Sí. **Decisiu**: part en què, sense els sís d'aquest grup, la votació no hauria sortit.

<Dropdown data={lista_leg} name=leg_coinc value=leg label=etiqueta title="Legislatura" defaultValue="15" />

<BarChart
    data={apoyos}
    x=grupo
    y={['apoyo_pct', 'decisivo_pct']}
    type=grouped
    swapXY=true
    sort=false
    yFmt='0'
    title="Suport de cada grup a les votacions que el Govern guanya amb el seu Sí (%)"
/>

<DataTable data={apoyos} rows=all>
    <Column id=presidente title="Govern de"/>
    <Column id=grupo title="Grup"/>
    <Column id=votaciones title="Votacions" fmt='#,##0'/>
    <Column id=apoyo_pct title="Suport (%)" fmt='0' contentType=bar barColor="#86efac"/>
    <Column id=decisivo_pct title="Decisiu (%)" fmt='0'/>
</DataTable>

## Qui vota amb qui?

Coincidència de vot entre grups a la legislatura triada a dalt: part de les votacions en què la majoria dels dos grups va votar el mateix (Sí, No o Abstenció). Com que al Ple es vota Sí a moltes coses, dos grups coincideixen força encara que no pactin; la columna **esperada** diu quant coincidirien si cadascun votés a l'atzar amb les seves pròpies freqüències, i la **diferència** és el que separa l'observada d'aquesta referència. A l'última legislatura, els que més van coincidir van ser {coincidencia_extremos[0]?.mas_par} ({formatNumber(coincidencia_extremos[0]?.mas_pct, 0)} %) i els que menys, {coincidencia_extremos[0]?.menos_par} ({formatNumber(coincidencia_extremos[0]?.menos_pct, 0)} %). Elaboració pròpia; sense el Grup Mixt, que reuneix partits que voten diferent.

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
    title="Coincidència de vot de cada grup amb els dos grups més grans (%)"
/>

<DataTable data={coincidencia} rows=15 search=true>
    <Column id=grupo title="Grup"/>
    <Column id=con title="Amb"/>
    <Column id=coincidencia_pct title="Coincidència (%)" fmt='0' contentType=colorscale colorScale=positive/>
    <Column id=coincidencia_esperada_pct title="Esperada (%)" fmt='0'/>
    <Column id=diferencia title="Diferència (punts)" fmt='+0;-0;0'/>
    <Column id=votaciones_comunes title="Votacions" fmt='#,##0'/>
</DataTable>

Com vota cada grup en aquesta legislatura: quina part de les votacions recolza, rebutja o s'absté, quants dels seus diputats voten (participació), quants ho fan com la majoria del seu grup (disciplina) i en quina part de les votacions acaba al costat guanyador.

<DataTable data={grupos_voto} rows=all>
    <Column id=grupo title="Grup"/>
    <Column id=diputados_mediana title="Diputats" fmt='0'/>
    <Column id=si_pct title="% Sí" fmt='0'/>
    <Column id=no_pct title="% No" fmt='0'/>
    <Column id=abstencion_pct title="% Abst." fmt='0'/>
    <Column id=participacion_pct title="Participació (%)" fmt='0.0'/>
    <Column id=disciplina_pct title="Disciplina (%)" fmt='0.0'/>
    <Column id=lado_ganador_pct title="Costat guanyador (%)" fmt='0'/>
    <Column id=coincide_gobierno_pct title="Vota com el Govern (%)" fmt='0'/>
</DataTable>

## Quantes lleis aprova el Congrés?

A la {leyes_ult[0]?.etiqueta} es van aprovar {formatNumber(leyes_ult[0]?.aprobadas, 0)} lleis ({formatNumber(leyes_ult[0]?.organicas, 0)} orgàniques), {formatNumber(leyes_ult[0]?.leyes_por_anio, 1)} per any de legislatura. La majoria neixen com a projectes del Govern; les proposicions dels grups són moltes més, però poques tiren endavant. Les que no s'aproven abans de la dissolució caduquen. Els decrets llei del Govern es compten a part a [Decrets llei](/ca/transparencia/decretos-ley).

<BarChart
    data={leyes_leg}
    x=etiqueta
    y=aprobadas
    series=origen
    sort=false
    title="Lleis aprovades per legislatura segons el seu origen"
/>

<DataTable data={leyes_tramitacion} rows=all>
    <Column id=etiqueta title="Legislatura"/>
    <Column id=aprobadas title="Lleis aprovades" fmt='0'/>
    <Column id=organicas title="Orgàniques" fmt='0'/>
    <Column id=leyes_por_anio title="Per any" fmt='0.0'/>
    <Column id=proyectos_aprobados_pct title="% projectes del Govern aprovats" fmt='0'/>
    <Column id=mediana_dias title="Mediana de dies de tramitació" fmt='0'/>
</DataTable>

Què passa amb cada tipus d'iniciativa (legislatures X a XV):

<DataTable data={leyes_origen} rows=all>
    <Column id=origen title="Origen"/>
    <Column id=presentadas title="Presentades" fmt='#,##0'/>
    <Column id=aprobadas title="Aprovades" fmt='#,##0'/>
    <Column id=aprobadas_pct title="% aprovades" fmt='0' contentType=bar barColor="#86efac"/>
    <Column id=caducadas_pct title="% caducades" fmt='0'/>
    <Column id=rechazadas_pct title="% rebutjades" fmt='0'/>
    <Column id=mediana_dias title="Mediana de dies (aprovades)" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Dies de tramitació: del registre al Congrés al tancament (aprovació definitiva després del pas pel Senat). El tancament es coneix per mesos: error de ±15 dies.</p>

## Contesta el Govern a temps?

Els diputats poden fer preguntes per escrit al Govern, que segons el Reglament del Congrés (art. 190) les ha de contestar en 20 dies des que es publiquen al Butlletí Oficial de les Corts Generals (dies hàbils, sense comptar gener, juliol i agost). La fitxa de cada pregunta porta la data en què es va publicar i la data en què va arribar la resposta; SpainFacts ha llegit una mostra a l'atzar de {formatNumber(plazo_ult[0]?.muestra, 0)} fitxes de la {ultima[0]?.legislatura_romano} Legislatura. Resultat: el Govern de {plazo_ult[0]?.presidente} va contestar fora de termini el {formatNumber(plazo_ult[0]?.fuera_plazo_pct, 1)} % de les preguntes (marge d'error de ±{formatNumber(plazo_ult[0]?.ic95_pp, 1)} punts), però gairebé sempre al límit: la mediana és de {formatNumber(plazo_ult[0]?.mediana_dias_habiles, 0)} dies hàbils ({formatNumber(plazo_ult[0]?.mediana_dias_naturales, 0)} naturals) i el {formatNumber(plazo_ult[0]?.al_limite_pct, 0)} % de les respostes arriba entre el dia 15 i el 20. No sempre va ser així: amb el Govern de {plazo_primero[0]?.presidente}, a la {plazo_primero[0]?.legislatura_romano} Legislatura, va arribar fora de termini el {formatNumber(plazo_primero[0]?.fuera_plazo_pct, 0)} % de les respostes. Elaboració pròpia.

<BarChart
    data={plazo_dias}
    x=dias
    y=preguntas
    series=plazo
    sort=false
    yFmt='0'
    yAxisTitle="% de les contestades"
    seriesColors={{'Dentro de plazo': '#93c5fd', 'Fuera de plazo': '#ef4444'}}
    title="Dies hàbils des de la publicació de la pregunta fins a la resposta ({ultima[0]?.legislatura_romano} Legislatura, mostra; 30 = 30 o més)"
/>

<DataTable data={plazo} rows=all>
    <Column id=gobierno title="Legislatura i Govern"/>
    <Column id=contestadas title="Contestades a la mostra" fmt='#,##0'/>
    <Column id=fuera_plazo_pct title="% fora de termini" fmt='0.0' contentType=bar barColor="#fca5a5"/>
    <Column id=ic95_pp title="Marge d'error (± punts)" fmt='0.0'/>
    <Column id=al_limite_pct title="% els dies 15 a 20" fmt='0'/>
    <Column id=mediana_dias_habiles title="Mediana de dies hàbils" fmt='0'/>
    <Column id=fuera_plazo_cierre_pct title="% que sortiria comptant fins al tancament" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Mostra aleatòria de preguntes de cada legislatura llegida a la fitxa del cercador del Congrés. El termini es compta de dilluns a divendres, sense gener, juliol ni agost i sense descomptar festius: si de cas, sobreestima els dies. L'última columna mostra l'error que es comet si s'usa la data de tancament del cercador, que és la de publicació de la resposta al butlletí: la pregunta triga uns {formatNumber(plazo_ult[0]?.mediana_dias_calificacion_publicacion, 0)} dies a publicar-se després de ser admesa i la resposta uns altres {formatNumber(plazo_ult[0]?.mediana_dias_publicacion_respuesta, 0)} dies després d'arribar.</p>

Totes les preguntes, de l'admissió a tràmit fins que el butlletí publica la resposta: a la {ultima[0]?.legislatura_romano} Legislatura es van registrar {formatNumber(preguntas_ult[0]?.preguntas, 0)} preguntes escrites i se'n va contestar el {formatNumber(preguntas_ult[0]?.contestadas_pct, 0)} %; les altres van caducar amb la dissolució, es van retirar o no es van admetre.

<DataTable data={preguntas_gob} rows=all>
    <Column id=gobierno title="Legislatura i Govern"/>
    <Column id=preguntas title="Preguntes" fmt='#,##0'/>
    <Column id=contestadas_pct title="% contestades" fmt='0'/>
    <Column id=mediana_dias_cierre title="Mediana de dies fins a publicar la resposta" fmt='0'/>
</DataTable>

<BarChart
    data={preguntas_mes}
    x=fecha
    y=preguntas
    title="Preguntes escrites qualificades per mes"
/>

Qui pregunta, a l'última legislatura: l'oposició fa gairebé totes les preguntes.

<DataTable data={preguntas_grupo} rows=all>
    <Column id=grupo title="Grup"/>
    <Column id=preguntas title="Preguntes" fmt='#,##0' contentType=bar barColor="#93c5fd"/>
    <Column id=contestadas_pct title="% contestades" fmt='0'/>
    <Column id=mediana_dias_cierre title="Mediana de dies fins a publicar la resposta" fmt='0'/>
</DataTable>

## Quant costen les Corts?

El pressupost de la secció «Corts Generals» (Congrés, Senat i òrgans que en depenen) va ser de {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 0)} milions d'euros el {presupuesto_ult[0]?.anio}: {formatNumber(presupuesto_ult[0]?.obligaciones_eur_hab_real, 2)} euros per habitant, davant de {formatNumber(presupuesto_ult[0]?.eur_hab_2008, 2)} euros del {presupuesto_ult[0]?.anio_base} el 2008, descomptada la inflació.

<BarChart
    data={presupuesto}
    x=anio_txt
    y=obligaciones_eur_hab_real
    yFmt='0.00'
    sort=false
    title="Despesa de les Corts Generals per habitant (euros del {presupuesto_ult[0]?.anio_base}, descomptada la inflació)"
/>

<p class="text-xs text-gray-500">Obligacions reconegudes de la secció 02 del Pressupost de l'Estat. Falten el 2017 i el 2020 (no es va localitzar al BOE la resolució de tancament d'aquests anys). Total en milions d'euros corrents: {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 1)} el {presupuesto_ult[0]?.anio}.</p>

## Fonts i notes

- **Diputats**: Congrés dels Diputats, [cercador de diputats](https://www.congreso.es/es/busqueda-de-diputados) (sexe, grup, circumscripció, dates d'alta i baixa de cada legislatura des de la I) i fitxa de cada diputat (data de naixement, legislatures X a XV). Són les mateixes dades que els fitxers de [dades obertes de diputats](https://www.congreso.es/es/opendata/diputados). El grup de cada diputat és l'últim en què va estar.
- **Votacions**: [dades obertes de votacions](https://www.congreso.es/es/opendata/votaciones) del Ple, legislatures X a XV (des de desembre de 2011): vot de cada diputat. SpainFacts l'agrega per grup i no publica el vot individual. Resultat calculat amb els totals (majoria simple; 176 sís en votacions de conjunt de lleis orgàniques i investidures en primera votació). La posició d'un grup és el que va votar la majoria dels seus diputats. Les votacions per crida (investidures i moció de censura) no es publiquen amb vot electrònic i no hi són.
- **Iniciatives i preguntes**: [cercador d'iniciatives](https://www.congreso.es/es/busqueda-de-iniciativas) del Congrés (exportació JSON): projectes i proposicions de llei i iniciatives legislatives populars (X-XV) i preguntes al Govern amb resposta escrita (XII-XV), amb les dates de registre, qualificació i tancament; i la fitxa de cada iniciativa (dates de publicació i de contestació) per a una mostra aleatòria de preguntes.
- **Dones en altres parlaments**: Unió Interparlamentària, a través del [Banc Mundial](https://data.worldbank.org/indicator/SG.GEN.PARL.ZS) (SG.GEN.PARL.ZS): % d'escons de la cambra baixa o única ocupats per dones.
- **Pressupost**: Intervenció General de l'Administració de l'Estat, execució del Pressupost de l'Estat de desembre publicada al [BOE](https://www.boe.es/datosabiertos/); deflactor i població de l'INE.
- **Elaboració pròpia**: derrotes del Govern, suports i coincidència de vot entre grups, termini de resposta a les preguntes escrites i habitants per escó. Mètode, fórmules i limitacions a [docs/elaboracion-propia/congreso.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/congreso.md).
- Relacionat: [Eleccions](/ca/sociedad/elecciones), [Decrets llei](/ca/transparencia/decretos-ley), [Indults](/ca/transparencia/indultos).

<DownloadCsvButton data={legislaturas} filename="congreso_legislaturas" />
