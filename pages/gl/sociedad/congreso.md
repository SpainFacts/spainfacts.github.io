---
title: "O Congreso en datos"
description: "Quen forma o Congreso dos Deputados, que vota e que aproba: mulleres, idade e renovación dos deputados desde 1979, habitantes por escano, votacións do Pleno desde 2011, con quen vota cada grupo e con quen gaña o Goberno, leis aprobadas, prazo de resposta do Goberno ás preguntas escritas e orzamento das Cortes."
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

# 🏛️ O Congreso en datos: quen o forma, que vota e que aproba

O **Congreso dos Deputados** ten 350 escanos, elixe o presidente do Goberno, aproba as leis xunto co Senado e controla o Goberno con preguntas, interpelacións e comisións. Esta páxina reúne o que din os seus propios datos abertos: quen se senta nel desde 1979, que se vota no Pleno desde 2011, quen vota con quen, cantas leis saen adiante e se o Goberno contesta a tempo as preguntas escritas. A XV Lexislatura disolveuse o 6 de outubro de 2026.

<Grid cols=4>
    <KpiCard
        title="Mulleres no Congreso"
        value={ultima[0]?.mujeres_pct}
        formattedValue="{formatNumber(ultima[0]?.mujeres_pct, 1)} %"
        period="{ultima[0]?.legislatura_romano} Lexislatura · {formatNumber(primera[0]?.mujeres_pct, 1)} % na I (1979) · media UE-27: {formatNumber(mujeres_resumen[0]?.ue, 1)} %"
        source="Congreso dos Deputados; Banco Mundial (UIP)"
        sparklineData={legislaturas.map(d => ({...d, y: d.mujeres_pct}))}
    />
    <KpiCard
        title="Votacións no Pleno"
        value={ultima[0]?.votaciones_por_anio}
        formattedValue={formatNumber(ultima[0]?.votaciones_por_anio, 0)}
        unit="ao ano"
        period="{formatNumber(ultima[0]?.votaciones, 0)} na {ultima[0]?.legislatura_romano} Lexislatura"
        source="Congreso, datos abertos de votacións"
    />
    <KpiCard
        title="Votacións que perde o Goberno"
        value={derrotas_ult[0]?.derrotas_pct}
        formattedValue="{formatNumber(derrotas_ult[0]?.derrotas_pct, 1)} %"
        period="{formatNumber(derrotas_ult[0]?.derrotas, 0)} de {formatNumber(derrotas_ult[0]?.con_posicion, 0)} na {ultima[0]?.legislatura_romano} Lexislatura · elaboración propia"
        source="Congreso, datos abertos de votacións"
        sparklineData={votaciones_leg.map(d => ({...d, y: d.derrotas_pct}))}
    />
    <KpiCard
        title="Preguntas escritas contestadas fóra de prazo"
        value={plazo_ult[0]?.fuera_plazo_pct}
        formattedValue="{formatNumber(plazo_ult[0]?.fuera_plazo_pct, 1)} %"
        period="{ultima[0]?.legislatura_romano} Lexislatura · o {formatNumber(plazo_ult[0]?.al_limite_pct, 0)} % chega nos últimos 6 días do prazo · mostra, elaboración propia"
        source="Congreso, fichas de iniciativas"
    />
</Grid>

## Quen se senta no Congreso?

Na {ultima[0]?.legislatura_romano} Lexislatura, o {formatNumber(ultima[0]?.mujeres_pct, 1)} % dos deputados que tomaron posesión ao comezar eran mulleres, fronte ao {formatNumber(primera[0]?.mujeres_pct, 1)} % da I Lexislatura (1979). A idade media ao tomar posesión foi de {formatNumber(ultima[0]?.edad_media, 1)} anos e o {formatNumber(ultima[0]?.nuevos_pct, 0)} % nunca fora deputado. Durante a lexislatura entraron {formatNumber(ultima[0]?.sustitutos, 0)} substitutos para cubrir vacantes.

<LineChart
    data={legislaturas}
    x=etiqueta
    y={['mujeres_pct', 'nuevos_pct']}
    yFmt='0'
    sort=false
    yAxisTitle="%"
    title="Mulleres e deputados novos entre os deputados iniciais de cada lexislatura (%)"
/>

<p class="text-xs text-gray-500">Deputados iniciais: os elixidos que tomaron posesión ao constituírse a cámara (alta ata 7 días despois). Novos: non foran deputados en ningunha lexislatura anterior desde a I (comparando o nome; sen dato na I).</p>

<BarChart
    data={legislaturas.filter(d => d.edad_media != null)}
    x=etiqueta
    y=edad_media
    yFmt='0.0'
    sort=false
    yMin=40
    title="Idade media dos deputados ao tomar posesión (anos)"
/>

Por grupo parlamentario, na última lexislatura:

<DataTable data={grupos_xv} rows=all>
    <Column id=grupo_corto title="Grupo"/>
    <Column id=diputados title="Deputados iniciais" fmt='0'/>
    <Column id=sustitutos title="Substitutos" fmt='0'/>
    <Column id=mujeres_pct title="% mulleres" fmt='0' contentType=bar barColor="#c4b5fd"/>
    <Column id=nuevos_pct title="% novos" fmt='0'/>
    <Column id=edad_media title="Idade media" fmt='0.0'/>
</DataTable>

<p class="text-xs text-gray-500">Cada deputado conta no último grupo ao que pertenceu (a fonte non dá o grupo de inicio): quen pasou ao Mixto durante a lexislatura conta no Mixto.</p>

## Mulleres no parlamento: España fronte a Europa

España está entre os parlamentos con máis mulleres da Unión Europea: {formatNumber(mujeres_resumen[0]?.es, 1)} % dos escanos da cámara baixa en {mujeres_resumen[0]?.anio}, fronte a unha media da UE-27 do {formatNumber(mujeres_resumen[0]?.ue, 1)} % (posto {mujeres_resumen[0]?.puesto_ue} de 27). A lei de igualdade de 2007 obriga a que as listas electorais teñan polo menos un 40 % de cada sexo.

<LineChart
    data={mujeres_paises}
    x=anio
    y=mujeres_pct
    series=territorio
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de escanos"
    title="Mulleres no parlamento nacional (cámara baixa), % dos escanos"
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
    title="Mulleres no parlamento, último dato (%)"
/>

## Cantos habitantes representa cada deputado?

A lei electoral dá a cada provincia un mínimo de dous escanos (un a Ceuta e outro a Melilla) e reparte o resto segundo a poboación. Por iso un escano custa moitos menos habitantes nas provincias pequenas: na última lexislatura, de {formatNumber(circ_resumen[0]?.min_hab, 0)} habitantes por deputado en {circ_resumen[0]?.min_prov} a {formatNumber(circ_resumen[0]?.max_hab, 0)} en {circ_resumen[0]?.max_prov} (media de España: {formatNumber(circ_resumen[0]?.media_hab, 0)}; sen contar Ceuta e Melilla). Elaboración propia coa poboación do INE.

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
        {id: 'habitantes_por_escano', title: 'Habitantes por deputado', fmt: '#,##0'},
        {id: 'escanos', title: 'Deputados', fmt: '0'},
        {id: 'indice_representacion', title: 'Índice de representación (1 = proporcional)', fmt: '0.00'}
    ]}
/>

<DataTable data={circ} rows=10 search=true link=ruta showLinkCol=false>
    <Column id=provincia title="Circunscrición"/>
    <Column id=escanos title="Deputados" fmt='0'/>
    <Column id=poblacion title="Poboación" fmt='#,##0'/>
    <Column id=habitantes_por_escano title="Habitantes por deputado" fmt='#,##0' contentType=bar barColor="#fcd34d"/>
    <Column id=indice_representacion title="Índice de representación" fmt='0.00'/>
    <Column id=mujeres_pct title="% mulleres" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Índice de representación: parte dos 350 escanos que elixe a provincia dividida entre a súa parte da poboación de España. 1 = proporcional; 2 = o dobre de escanos dos que lle tocarían por poboación.</p>

## Que se vota no Pleno?

Cada votación do Pleno queda nos datos abertos do Congreso co voto de cada deputado. A maioría son proposicións non de lei e mocións (textos que lle piden algo ao Goberno sen obrigalo), emendas e votacións de leis. 2026 inclúe só ata a disolución.

<BarChart
    data={votaciones_anual}
    x=anio_txt
    y=votaciones
    series=tipo
    sort=false
    title="Votacións do Pleno do Congreso por ano e tipo"
/>

<DataTable data={votaciones_leg} rows=all>
    <Column id=etiqueta title="Lexislatura"/>
    <Column id=votaciones title="Votacións" fmt='#,##0'/>
    <Column id=aprobadas_pct title="% aprobadas" fmt='0'/>
    <Column id=derrotas title="Derrotas do Goberno" fmt='0'/>
    <Column id=derrotas_pct title="% derrotas do Goberno" fmt='0.0' contentType=bar barColor="#fca5a5"/>
</DataTable>

## Con quen saca adiante o Goberno as súas votacións?

Un Goberno con maioría absoluta case nunca perde unha votación; un en minoría depende doutros grupos. A táboa conta, por Goberno, as votacións en que o grupo do presidente votou Si e saíu Non, ou votou Non e saíu Si. Elaboración propia: na {ultima[0]?.legislatura_romano} Lexislatura o Goberno perdeu o {formatNumber(derrotas_ult[0]?.derrotas_pct, 1)} % das votacións en que o seu grupo votou Si ou Non.

<BarChart
    data={derrotas_gobierno}
    x=gobierno_txt
    y=derrotas_pct
    series=partido
    sort=false
    swapXY=true
    yFmt='0.0'
    seriesColors={{'PSOE': '#e30613', 'PP': '#1d84ce'}}
    title="Votacións que perde o Goberno, % das que o seu grupo votou Si ou Non"
/>

Na última lexislatura, por tipo de votación:

<DataTable data={derrotas_tipo} rows=all>
    <Column id=tipo title="Tipo"/>
    <Column id=votaciones title="Votacións" fmt='#,##0'/>
    <Column id=derrotas title="Derrotas" fmt='0'/>
    <Column id=derrotas_pct title="% derrotas" fmt='0.0' contentType=bar barColor="#fca5a5"/>
</DataTable>

Escolle unha lexislatura para ver que grupos acompañaron o Goberno nas votacións que gañou co seu Si. **Apoio**: parte desas votacións en que o grupo tamén votou Si. **Decisivo**: parte en que, sen os sis dese grupo, a votación non saíría.

<Dropdown data={lista_leg} name=leg_coinc value=leg label=etiqueta title="Lexislatura" defaultValue="15" />

<BarChart
    data={apoyos}
    x=grupo
    y={['apoyo_pct', 'decisivo_pct']}
    type=grouped
    swapXY=true
    sort=false
    yFmt='0'
    title="Apoio de cada grupo ás votacións que o Goberno gaña co seu Si (%)"
/>

<DataTable data={apoyos} rows=all>
    <Column id=presidente title="Goberno de"/>
    <Column id=grupo title="Grupo"/>
    <Column id=votaciones title="Votacións" fmt='#,##0'/>
    <Column id=apoyo_pct title="Apoio (%)" fmt='0' contentType=bar barColor="#86efac"/>
    <Column id=decisivo_pct title="Decisivo (%)" fmt='0'/>
</DataTable>

## Quen vota con quen?

Coincidencia de voto entre grupos na lexislatura escollida arriba: parte das votacións en que a maioría dos dous grupos votou o mesmo (Si, Non ou Abstención). Como no Pleno se vota Si a moitas cousas, dous grupos coinciden bastante aínda que non pacten; a columna **esperada** di canto coincidirían se cada un votase ao chou coas súas propias frecuencias, e a **diferenza** é o que separa a observada desa referencia. Na última lexislatura, os que máis coincidiron foron {coincidencia_extremos[0]?.mas_par} ({formatNumber(coincidencia_extremos[0]?.mas_pct, 0)} %) e os que menos, {coincidencia_extremos[0]?.menos_par} ({formatNumber(coincidencia_extremos[0]?.menos_pct, 0)} %). Elaboración propia; sen o Grupo Mixto, que reúne partidos que votan distinto.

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
    title="Coincidencia de voto de cada grupo cos dous grupos maiores (%)"
/>

<DataTable data={coincidencia} rows=15 search=true>
    <Column id=grupo title="Grupo"/>
    <Column id=con title="Con"/>
    <Column id=coincidencia_pct title="Coincidencia (%)" fmt='0' contentType=colorscale colorScale=positive/>
    <Column id=coincidencia_esperada_pct title="Esperada (%)" fmt='0'/>
    <Column id=diferencia title="Diferenza (puntos)" fmt='+0;-0;0'/>
    <Column id=votaciones_comunes title="Votacións" fmt='#,##0'/>
</DataTable>

Como vota cada grupo nesa lexislatura: que parte das votacións apoia, rexeita ou se abstén, cantos dos seus deputados votan (participación), cantos o fan como a maioría do seu grupo (disciplina) e en que parte das votacións acaba no lado gañador.

<DataTable data={grupos_voto} rows=all>
    <Column id=grupo title="Grupo"/>
    <Column id=diputados_mediana title="Deputados" fmt='0'/>
    <Column id=si_pct title="% Si" fmt='0'/>
    <Column id=no_pct title="% Non" fmt='0'/>
    <Column id=abstencion_pct title="% Abst." fmt='0'/>
    <Column id=participacion_pct title="Participación (%)" fmt='0.0'/>
    <Column id=disciplina_pct title="Disciplina (%)" fmt='0.0'/>
    <Column id=lado_ganador_pct title="Lado gañador (%)" fmt='0'/>
    <Column id=coincide_gobierno_pct title="Vota coma o Goberno (%)" fmt='0'/>
</DataTable>

## Cantas leis aproba o Congreso?

Na {leyes_ult[0]?.etiqueta} aprobáronse {formatNumber(leyes_ult[0]?.aprobadas, 0)} leis ({formatNumber(leyes_ult[0]?.organicas, 0)} orgánicas), {formatNumber(leyes_ult[0]?.leyes_por_anio, 1)} por ano de lexislatura. A maioría nacen como proxectos do Goberno; as proposicións dos grupos son moitas máis, pero poucas saen adiante. As que non se aproban antes da disolución caducan. Os decretos lei do Goberno cóntanse á parte en [Decretos lei](/gl/transparencia/decretos-ley).

<BarChart
    data={leyes_leg}
    x=etiqueta
    y=aprobadas
    series=origen
    sort=false
    title="Leis aprobadas por lexislatura segundo a súa orixe"
/>

<DataTable data={leyes_tramitacion} rows=all>
    <Column id=etiqueta title="Lexislatura"/>
    <Column id=aprobadas title="Leis aprobadas" fmt='0'/>
    <Column id=organicas title="Orgánicas" fmt='0'/>
    <Column id=leyes_por_anio title="Por ano" fmt='0.0'/>
    <Column id=proyectos_aprobados_pct title="% proxectos do Goberno aprobados" fmt='0'/>
    <Column id=mediana_dias title="Mediana de días de tramitación" fmt='0'/>
</DataTable>

Que pasa con cada tipo de iniciativa (lexislaturas X a XV):

<DataTable data={leyes_origen} rows=all>
    <Column id=origen title="Orixe"/>
    <Column id=presentadas title="Presentadas" fmt='#,##0'/>
    <Column id=aprobadas title="Aprobadas" fmt='#,##0'/>
    <Column id=aprobadas_pct title="% aprobadas" fmt='0' contentType=bar barColor="#86efac"/>
    <Column id=caducadas_pct title="% caducadas" fmt='0'/>
    <Column id=rechazadas_pct title="% rexeitadas" fmt='0'/>
    <Column id=mediana_dias title="Mediana de días (aprobadas)" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Días de tramitación: do rexistro no Congreso ao peche (aprobación definitiva despois do paso polo Senado). O peche coñécese por meses: erro de ±15 días.</p>

## Contesta o Goberno a tempo?

Os deputados poden facer preguntas por escrito ao Goberno, que segundo o Regulamento do Congreso (art. 190) debe contestalas en 20 días desde que se publican no Boletín Oficial das Cortes Xerais (días hábiles, sen contar xaneiro, xullo e agosto). A ficha de cada pregunta trae a data en que se publicou e a data en que chegou a resposta; SpainFacts leu unha mostra ao chou de {formatNumber(plazo_ult[0]?.muestra, 0)} fichas da {ultima[0]?.legislatura_romano} Lexislatura. Resultado: o Goberno de {plazo_ult[0]?.presidente} contestou fóra de prazo o {formatNumber(plazo_ult[0]?.fuera_plazo_pct, 1)} % das preguntas (marxe de erro de ±{formatNumber(plazo_ult[0]?.ic95_pp, 1)} puntos), pero case sempre ao límite: a mediana é de {formatNumber(plazo_ult[0]?.mediana_dias_habiles, 0)} días hábiles ({formatNumber(plazo_ult[0]?.mediana_dias_naturales, 0)} naturais) e o {formatNumber(plazo_ult[0]?.al_limite_pct, 0)} % das respostas chega entre o día 15 e o 20. Non sempre foi así: co Goberno de {plazo_primero[0]?.presidente}, na {plazo_primero[0]?.legislatura_romano} Lexislatura, chegou fóra de prazo o {formatNumber(plazo_primero[0]?.fuera_plazo_pct, 0)} % das respostas. Elaboración propia.

<BarChart
    data={plazo_dias}
    x=dias
    y=preguntas
    series=plazo
    sort=false
    yFmt='0'
    yAxisTitle="% das contestadas"
    seriesColors={{'Dentro de plazo': '#93c5fd', 'Fuera de plazo': '#ef4444'}}
    title="Días hábiles desde a publicación da pregunta ata a resposta ({ultima[0]?.legislatura_romano} Lexislatura, mostra; 30 = 30 ou máis)"
/>

<DataTable data={plazo} rows=all>
    <Column id=gobierno title="Lexislatura e Goberno"/>
    <Column id=contestadas title="Contestadas na mostra" fmt='#,##0'/>
    <Column id=fuera_plazo_pct title="% fóra de prazo" fmt='0.0' contentType=bar barColor="#fca5a5"/>
    <Column id=ic95_pp title="Marxe de erro (± puntos)" fmt='0.0'/>
    <Column id=al_limite_pct title="% nos días 15 a 20" fmt='0'/>
    <Column id=mediana_dias_habiles title="Mediana de días hábiles" fmt='0'/>
    <Column id=fuera_plazo_cierre_pct title="% que sairía contando ata o peche" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Mostra aleatoria de preguntas de cada lexislatura lida na ficha do buscador do Congreso. O prazo cóntase de luns a venres, sen xaneiro, xullo nin agosto e sen descontar festivos: se acaso, sobreestima os días. A última columna mostra o erro que se comete se se usa a data de peche do buscador, que é a de publicación da resposta no boletín: a pregunta tarda uns {formatNumber(plazo_ult[0]?.mediana_dias_calificacion_publicacion, 0)} días en publicarse tras a súa admisión e a resposta outros {formatNumber(plazo_ult[0]?.mediana_dias_publicacion_respuesta, 0)} días tras chegar.</p>

Todas as preguntas, da admisión a trámite ata que o boletín publica a resposta: na {ultima[0]?.legislatura_romano} Lexislatura rexistráronse {formatNumber(preguntas_ult[0]?.preguntas, 0)} preguntas escritas e contestouse o {formatNumber(preguntas_ult[0]?.contestadas_pct, 0)} %; as demais caducaron coa disolución, retiráronse ou non se admitiron.

<DataTable data={preguntas_gob} rows=all>
    <Column id=gobierno title="Lexislatura e Goberno"/>
    <Column id=preguntas title="Preguntas" fmt='#,##0'/>
    <Column id=contestadas_pct title="% contestadas" fmt='0'/>
    <Column id=mediana_dias_cierre title="Mediana de días ata publicar a resposta" fmt='0'/>
</DataTable>

<BarChart
    data={preguntas_mes}
    x=fecha
    y=preguntas
    title="Preguntas escritas cualificadas por mes"
/>

Quen pregunta, na última lexislatura: a oposición fai case todas as preguntas.

<DataTable data={preguntas_grupo} rows=all>
    <Column id=grupo title="Grupo"/>
    <Column id=preguntas title="Preguntas" fmt='#,##0' contentType=bar barColor="#93c5fd"/>
    <Column id=contestadas_pct title="% contestadas" fmt='0'/>
    <Column id=mediana_dias_cierre title="Mediana de días ata publicar a resposta" fmt='0'/>
</DataTable>

## Canto custan as Cortes?

O orzamento da sección «Cortes Xerais» (Congreso, Senado e órganos que dependen deles) foi de {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 0)} millóns de euros en {presupuesto_ult[0]?.anio}: {formatNumber(presupuesto_ult[0]?.obligaciones_eur_hab_real, 2)} euros por habitante, fronte a {formatNumber(presupuesto_ult[0]?.eur_hab_2008, 2)} euros de {presupuesto_ult[0]?.anio_base} en 2008, descontada a inflación.

<BarChart
    data={presupuesto}
    x=anio_txt
    y=obligaciones_eur_hab_real
    yFmt='0.00'
    sort=false
    title="Gasto das Cortes Xerais por habitante (euros de {presupuesto_ult[0]?.anio_base}, descontada a inflación)"
/>

<p class="text-xs text-gray-500">Obrigas recoñecidas da sección 02 do Orzamento do Estado. Faltan 2017 e 2020 (non se localizou no BOE a resolución de peche deses anos). Total en millóns de euros correntes: {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 1)} en {presupuesto_ult[0]?.anio}.</p>

## Fontes e notas

- **Deputados**: Congreso dos Deputados, [buscador de deputados](https://www.congreso.es/es/busqueda-de-diputados) (sexo, grupo, circunscrición, datas de alta e baixa de cada lexislatura desde a I) e ficha de cada deputado (data de nacemento, lexislaturas X a XV). Son os mesmos datos que os ficheiros de [datos abertos de deputados](https://www.congreso.es/es/opendata/diputados). O grupo de cada deputado é o último en que estivo.
- **Votacións**: [datos abertos de votacións](https://www.congreso.es/es/opendata/votaciones) do Pleno, lexislaturas X a XV (desde decembro de 2011): voto de cada deputado. SpainFacts agrégao por grupo e non publica o voto individual. Resultado calculado cos totais (maioría simple; 176 sis en votacións de conxunto de leis orgánicas e investiduras en primeira votación). A posición dun grupo é o que votou a maioría dos seus deputados. As votacións por chamamento (investiduras e moción de censura) non se publican con voto electrónico e non están.
- **Iniciativas e preguntas**: [buscador de iniciativas](https://www.congreso.es/es/busqueda-de-iniciativas) do Congreso (exportación JSON): proxectos e proposicións de lei e iniciativas lexislativas populares (X-XV) e preguntas ao Goberno con resposta escrita (XII-XV), coas súas datas de rexistro, cualificación e peche; e a ficha de cada iniciativa (datas de publicación e de contestación) para unha mostra aleatoria de preguntas.
- **Mulleres noutros parlamentos**: Unión Interparlamentaria, a través do [Banco Mundial](https://data.worldbank.org/indicator/SG.GEN.PARL.ZS) (SG.GEN.PARL.ZS): % de escanos da cámara baixa ou única ocupados por mulleres.
- **Orzamento**: Intervención Xeral da Administración do Estado, execución do Orzamento do Estado de decembro publicada no [BOE](https://www.boe.es/datosabiertos/); deflactor e poboación do INE.
- **Elaboración propia**: derrotas do Goberno, apoios e coincidencia de voto entre grupos, prazo de resposta ás preguntas escritas e habitantes por escano. Método, fórmulas e limitacións en [docs/elaboracion-propia/congreso.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/congreso.md).
- Relacionado: [Eleccións](/gl/sociedad/elecciones), [Decretos lei](/gl/transparencia/decretos-ley), [Indultos](/gl/transparencia/indultos).

<DownloadCsvButton data={legislaturas} filename="congreso_legislaturas" />
