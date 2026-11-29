---
title: "Kongresua datuetan"
description: "Nork osatzen duen Diputatuen Kongresua, zer bozkatzen duen eta zer onartzen duen: emakumeak, adina eta diputatuen berritzea 1979tik, biztanleak eserleku bakoitzeko, Osoko Bilkurako bozketak 2011tik, nork bozkatzen duen norekin eta norekin irabazten duen Gobernuak, onartutako legeak, Gobernuak galdera idatziei erantzuteko epea eta Gorteen aurrekontua."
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

# 🏛️ Kongresua datuetan: nork osatzen duen, zer bozkatzen duen eta zer onartzen duen

**Diputatuen Kongresuak** 350 eserleku ditu, Gobernuko presidentea aukeratzen du, legeak onartzen ditu Senatuarekin batera eta Gobernua kontrolatzen du galdera, interpelazio eta batzordeen bidez. Orri honek bere datu irekiek diotena biltzen du: nor eseri den bertan 1979tik, zer bozkatu den Osoko Bilkuran 2011tik, nork bozkatzen duen norekin, zenbat lege ateratzen diren aurrera eta Gobernuak galdera idatziak garaiz erantzuten dituen. XV. Legegintzaldia 2026ko urriaren 6an desegin zen.

<Grid cols=4>
    <KpiCard
        title="Emakumeak Kongresuan"
        value={ultima[0]?.mujeres_pct}
        formattedValue="{formatNumber(ultima[0]?.mujeres_pct, 1)} %"
        period="{ultima[0]?.legislatura_romano}. Legegintzaldia · % {formatNumber(primera[0]?.mujeres_pct, 1)} I.ean (1979) · EB-27ko batez bestekoa: % {formatNumber(mujeres_resumen[0]?.ue, 1)}"
        source="Diputatuen Kongresua; Munduko Bankua (UIP)"
        sparklineData={legislaturas.map(d => ({...d, y: d.mujeres_pct}))}
    />
    <KpiCard
        title="Osoko Bilkurako bozketak"
        value={ultima[0]?.votaciones_por_anio}
        formattedValue={formatNumber(ultima[0]?.votaciones_por_anio, 0)}
        unit="urtean"
        period="{formatNumber(ultima[0]?.votaciones, 0)} {ultima[0]?.legislatura_romano}. Legegintzaldian"
        source="Kongresua, bozketen datu irekiak"
    />
    <KpiCard
        title="Gobernuak galtzen dituen bozketak"
        value={derrotas_ult[0]?.derrotas_pct}
        formattedValue="{formatNumber(derrotas_ult[0]?.derrotas_pct, 1)} %"
        period="{formatNumber(derrotas_ult[0]?.con_posicion, 0)} bozketatik {formatNumber(derrotas_ult[0]?.derrotas, 0)} {ultima[0]?.legislatura_romano}. Legegintzaldian · egileen lana"
        source="Kongresua, bozketen datu irekiak"
        sparklineData={votaciones_leg.map(d => ({...d, y: d.derrotas_pct}))}
    />
    <KpiCard
        title="Epez kanpo erantzundako galdera idatziak"
        value={plazo_ult[0]?.fuera_plazo_pct}
        formattedValue="{formatNumber(plazo_ult[0]?.fuera_plazo_pct, 1)} %"
        period="{ultima[0]?.legislatura_romano}. Legegintzaldia · % {formatNumber(plazo_ult[0]?.al_limite_pct, 0)} epearen azken 6 egunetan iristen da · lagina, egileen lana"
        source="Kongresua, ekimenen fitxak"
    />
</Grid>

## Nor esertzen da Kongresuan?

Azken legegintzaldian ({ultima[0]?.legislatura_romano}.), hasieran kargua hartu zuten diputatuen % {formatNumber(ultima[0]?.mujeres_pct, 1)} emakumeak ziren, I. Legegintzaldiko (1979) % {formatNumber(primera[0]?.mujeres_pct, 1)}aren aldean. Kargua hartzean batez besteko adina {formatNumber(ultima[0]?.edad_media, 1)} urtekoa izan zen, eta % {formatNumber(ultima[0]?.nuevos_pct, 0)} ez zen inoiz diputatu izan. Legegintzaldian zehar {formatNumber(ultima[0]?.sustitutos, 0)} ordezko sartu ziren hutsuneak betetzeko.

<LineChart
    data={legislaturas}
    x=etiqueta
    y={['mujeres_pct', 'nuevos_pct']}
    yFmt='0'
    sort=false
    yAxisTitle="%"
    title="Emakumeak eta diputatu berriak legegintzaldi bakoitzeko hasierako diputatuen artean (%)"
/>

<p class="text-xs text-gray-500">Hasierako diputatuak: ganbera eratzean kargua hartu zuten hautetsiak (handik 7 egunera arteko alta). Berriak: I.etik aurreko inongo legegintzaldian diputatu izan ez zirenak (izena alderatuta; I.ean daturik gabe).</p>

<BarChart
    data={legislaturas.filter(d => d.edad_media != null)}
    x=etiqueta
    y=edad_media
    yFmt='0.0'
    sort=false
    yMin=40
    title="Diputatuen batez besteko adina kargua hartzean (urteak)"
/>

Talde parlamentarioka, azken legegintzaldian:

<DataTable data={grupos_xv} rows=all>
    <Column id=grupo_corto title="Taldea"/>
    <Column id=diputados title="Hasierako diputatuak" fmt='0'/>
    <Column id=sustitutos title="Ordezkoak" fmt='0'/>
    <Column id=mujeres_pct title="% emakumeak" fmt='0' contentType=bar barColor="#c4b5fd"/>
    <Column id=nuevos_pct title="% berriak" fmt='0'/>
    <Column id=edad_media title="Batez besteko adina" fmt='0.0'/>
</DataTable>

<p class="text-xs text-gray-500">Diputatu bakoitza azkenik egon zen taldean zenbatzen da (iturriak ez du hasierako taldea ematen): legegintzaldian zehar Talde Mistora igaro zena Mistoan zenbatzen da.</p>

## Emakumeak parlamentuan: Espainia Europaren aldean

Espainia Europar Batasuneko emakume gehien dituzten parlamentuen artean dago: behe-ganberako eserlekuen % {formatNumber(mujeres_resumen[0]?.es, 1)} {mujeres_resumen[0]?.anio}an, EB-27ko % {formatNumber(mujeres_resumen[0]?.ue, 1)}eko batez bestekoaren aldean ({mujeres_resumen[0]?.puesto_ue}. postua 27tik). 2007ko berdintasun legeak hauteskunde-zerrendetan sexu bakoitzaren % 40 gutxienez izatea eskatzen du.

<LineChart
    data={mujeres_paises}
    x=anio
    y=mujeres_pct
    series=territorio
    xFmt='0'
    yFmt='0'
    yAxisTitle="eserlekuen %"
    title="Emakumeak parlamentu nazionalean (behe-ganbera), eserlekuen %"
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
    title="Emakumeak parlamentuan, azken datua (%)"
/>

## Zenbat biztanle ordezkatzen ditu diputatu bakoitzak?

Hauteskunde-legeak gutxienez bi eserleku ematen dizkio probintzia bakoitzari (bat Ceutari eta beste bat Melillari) eta gainerakoak biztanleriaren arabera banatzen ditu. Horregatik, eserleku batek biztanle askoz gutxiago behar ditu probintzia txikietan: azken legegintzaldian, {circ_resumen[0]?.min_prov}ko {formatNumber(circ_resumen[0]?.min_hab, 0)} biztanletik diputatu bakoitzeko {circ_resumen[0]?.max_prov}ko {formatNumber(circ_resumen[0]?.max_hab, 0)}era (Espainiako batez bestekoa: {formatNumber(circ_resumen[0]?.media_hab, 0)}; Ceuta eta Melilla kontatu gabe). Egileen lana, INEren biztanleriarekin.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Kongresua, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'habitantes_por_escano', title: 'Biztanleak diputatu bakoitzeko', fmt: '#,##0'},
        {id: 'escanos', title: 'Diputatuak', fmt: '0'},
        {id: 'indice_representacion', title: 'Ordezkaritza-indizea (1 = proportzionala)', fmt: '0.00'}
    ]}
/>

<DataTable data={circ} rows=10 search=true link=ruta showLinkCol=false>
    <Column id=provincia title="Barrutia"/>
    <Column id=escanos title="Diputatuak" fmt='0'/>
    <Column id=poblacion title="Biztanleria" fmt='#,##0'/>
    <Column id=habitantes_por_escano title="Biztanleak diputatu bakoitzeko" fmt='#,##0' contentType=bar barColor="#fcd34d"/>
    <Column id=indice_representacion title="Ordezkaritza-indizea" fmt='0.00'/>
    <Column id=mujeres_pct title="% emakumeak" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Ordezkaritza-indizea: probintziak aukeratzen dituen 350 eserlekuen zatia zati Espainiako biztanleriaren gainean duen zatia. 1 = proportzionala; 2 = biztanleriagatik dagozkionen bikoitza.</p>

## Zer bozkatzen da Osoko Bilkuran?

Osoko Bilkurako bozketa bakoitza Kongresuaren datu irekietan geratzen da, diputatu bakoitzaren botoarekin. Gehienak legez besteko proposamenak eta mozioak dira (Gobernuari zerbait eskatzen dioten testuak, hura behartu gabe), zuzenketak eta legeen bozketak. 2026ak desegitera arte bakarrik hartzen du.

<BarChart
    data={votaciones_anual}
    x=anio_txt
    y=votaciones
    series=tipo
    sort=false
    title="Kongresuko Osoko Bilkurako bozketak, urtearen eta motaren arabera"
/>

<DataTable data={votaciones_leg} rows=all>
    <Column id=etiqueta title="Legegintzaldia"/>
    <Column id=votaciones title="Bozketak" fmt='#,##0'/>
    <Column id=aprobadas_pct title="% onartuak" fmt='0'/>
    <Column id=derrotas title="Gobernuaren porrotak" fmt='0'/>
    <Column id=derrotas_pct title="% Gobernuaren porrotak" fmt='0.0' contentType=bar barColor="#fca5a5"/>
</DataTable>

## Norekin ateratzen ditu aurrera Gobernuak bere bozketak?

Gehiengo osoa duen Gobernu batek ia ez du inoiz bozketarik galtzen; gutxiengoan dagoenak beste talde batzuen mende dago. Taulak Gobernu bakoitzeko kontatzen ditu presidentearen taldeak Bai bozkatu eta Ez atera zen bozketak, edo Ez bozkatu eta Bai atera zenak. Egileen lana: {ultima[0]?.legislatura_romano}. Legegintzaldian Gobernuak bere taldeak Bai edo Ez bozkatu zuen bozketen % {formatNumber(derrotas_ult[0]?.derrotas_pct, 1)} galdu zuen.

<BarChart
    data={derrotas_gobierno}
    x=gobierno_txt
    y=derrotas_pct
    series=partido
    sort=false
    swapXY=true
    yFmt='0.0'
    seriesColors={{'PSOE': '#e30613', 'PP': '#1d84ce'}}
    title="Gobernuak galtzen dituen bozketak, bere taldeak Bai edo Ez bozkatu zituenen %"
/>

Azken legegintzaldian, bozketa motaren arabera:

<DataTable data={derrotas_tipo} rows=all>
    <Column id=tipo title="Mota"/>
    <Column id=votaciones title="Bozketak" fmt='#,##0'/>
    <Column id=derrotas title="Porrotak" fmt='0'/>
    <Column id=derrotas_pct title="% porrotak" fmt='0.0' contentType=bar barColor="#fca5a5"/>
</DataTable>

Aukeratu legegintzaldi bat ikusteko zein taldek lagundu zioten Gobernuari bere Baiarekin irabazi zituen bozketetan. **Babesa**: bozketa horietatik taldeak ere Bai bozkatu zuen zatia. **Erabakigarria**: talde horren baiezkorik gabe bozketa aterako ez zen zatia.

<Dropdown data={lista_leg} name=leg_coinc value=leg label=etiqueta title="Legegintzaldia" defaultValue="15" />

<BarChart
    data={apoyos}
    x=grupo
    y={['apoyo_pct', 'decisivo_pct']}
    type=grouped
    swapXY=true
    sort=false
    yFmt='0'
    title="Talde bakoitzaren babesa Gobernuak bere Baiarekin irabazten dituen bozketei (%)"
/>

<DataTable data={apoyos} rows=all>
    <Column id=presidente title="Gobernua"/>
    <Column id=grupo title="Taldea"/>
    <Column id=votaciones title="Bozketak" fmt='#,##0'/>
    <Column id=apoyo_pct title="Babesa (%)" fmt='0' contentType=bar barColor="#86efac"/>
    <Column id=decisivo_pct title="Erabakigarria (%)" fmt='0'/>
</DataTable>

## Nork bozkatzen du norekin?

Taldeen arteko boto-bat-etortzea goian aukeratutako legegintzaldian: bi taldeen gehiengoak gauza bera bozkatu zuen bozketen zatia (Bai, Ez edo Abstentzioa). Osoko Bilkuran gauza askori Bai bozkatzen zaionez, bi talde nahiko bat datoz itunik egin gabe ere; **espero zena** zutabeak dio zenbat etorriko liratekeen bat bakoitzak bere maiztasunekin ausaz bozkatuko balu, eta **aldea** behatutakoa erreferentzia horretatik bereizten duena da. Azken legegintzaldian, gehien bat etorri zirenak {coincidencia_extremos[0]?.mas_par} izan ziren (% {formatNumber(coincidencia_extremos[0]?.mas_pct, 0)}) eta gutxien, {coincidencia_extremos[0]?.menos_par} (% {formatNumber(coincidencia_extremos[0]?.menos_pct, 0)}). Egileen lana; Talde Mistorik gabe, desberdin bozkatzen duten alderdiak biltzen baititu.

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
    title="Talde bakoitzaren boto-bat-etortzea bi talde handienekin (%)"
/>

<DataTable data={coincidencia} rows=15 search=true>
    <Column id=grupo title="Taldea"/>
    <Column id=con title="Norekin"/>
    <Column id=coincidencia_pct title="Bat-etortzea (%)" fmt='0' contentType=colorscale colorScale=positive/>
    <Column id=coincidencia_esperada_pct title="Espero zena (%)" fmt='0'/>
    <Column id=diferencia title="Aldea (puntuak)" fmt='+0;-0;0'/>
    <Column id=votaciones_comunes title="Bozketak" fmt='#,##0'/>
</DataTable>

Nola bozkatzen duen talde bakoitzak legegintzaldi horretan: bozketen zer zati babesten, baztertzen edo abstenitzen duen, bere diputatuetatik zenbatek bozkatzen duten (parte-hartzea), zenbatek egiten duten taldearen gehiengoak bezala (diziplina) eta bozketen zer zatitan amaitzen duen alde irabazlean.

<DataTable data={grupos_voto} rows=all>
    <Column id=grupo title="Taldea"/>
    <Column id=diputados_mediana title="Diputatuak" fmt='0'/>
    <Column id=si_pct title="% Bai" fmt='0'/>
    <Column id=no_pct title="% Ez" fmt='0'/>
    <Column id=abstencion_pct title="% Abst." fmt='0'/>
    <Column id=participacion_pct title="Parte-hartzea (%)" fmt='0.0'/>
    <Column id=disciplina_pct title="Diziplina (%)" fmt='0.0'/>
    <Column id=lado_ganador_pct title="Alde irabazlea (%)" fmt='0'/>
    <Column id=coincide_gobierno_pct title="Gobernuak bezala bozkatzen du (%)" fmt='0'/>
</DataTable>

## Zenbat lege onartzen ditu Kongresuak?

Azken legegintzaldian, {leyes_ult[0]?.etiqueta}, {formatNumber(leyes_ult[0]?.aprobadas, 0)} lege onartu ziren ({formatNumber(leyes_ult[0]?.organicas, 0)} organiko), {formatNumber(leyes_ult[0]?.leyes_por_anio, 1)} legegintzaldiko urte bakoitzeko. Gehienak Gobernuaren proiektu gisa jaiotzen dira; taldeen proposamenak askoz gehiago dira, baina gutxi ateratzen dira aurrera. Desegin aurretik onartzen ez direnak iraungi egiten dira. Gobernuaren lege-dekretuak bereiz zenbatzen dira [Lege-dekretuak](/eu/transparencia/decretos-ley) orrian.

<BarChart
    data={leyes_leg}
    x=etiqueta
    y=aprobadas
    series=origen
    sort=false
    title="Onartutako legeak legegintzaldika, jatorriaren arabera"
/>

<DataTable data={leyes_tramitacion} rows=all>
    <Column id=etiqueta title="Legegintzaldia"/>
    <Column id=aprobadas title="Onartutako legeak" fmt='0'/>
    <Column id=organicas title="Organikoak" fmt='0'/>
    <Column id=leyes_por_anio title="Urteko" fmt='0.0'/>
    <Column id=proyectos_aprobados_pct title="% onartutako Gobernuaren proiektuak" fmt='0'/>
    <Column id=mediana_dias title="Izapidetze-egunen mediana" fmt='0'/>
</DataTable>

Zer gertatzen den ekimen mota bakoitzarekin (X.etik XV.era arteko legegintzaldiak):

<DataTable data={leyes_origen} rows=all>
    <Column id=origen title="Jatorria"/>
    <Column id=presentadas title="Aurkeztuak" fmt='#,##0'/>
    <Column id=aprobadas title="Onartuak" fmt='#,##0'/>
    <Column id=aprobadas_pct title="% onartuak" fmt='0' contentType=bar barColor="#86efac"/>
    <Column id=caducadas_pct title="% iraungiak" fmt='0'/>
    <Column id=rechazadas_pct title="% baztertuak" fmt='0'/>
    <Column id=mediana_dias title="Egunen mediana (onartuak)" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Izapidetze-egunak: Kongresuko erregistrotik itxiera arte (behin betiko onarpena Senatutik igaro ondoren). Itxiera hilabeteka ezagutzen da: ±15 eguneko errorea.</p>

## Garaiz erantzuten al du Gobernuak?

Diputatuek galderak egin diezazkiokete Gobernuari idatziz, eta Kongresuaren Erregelamenduaren arabera (190. art.) 20 egunean erantzun behar ditu Gorte Nagusien Aldizkari Ofizialean argitaratzen direnetik (egun baliodunak, urtarrila, uztaila eta abuztua kontatu gabe). Galdera bakoitzaren fitxak argitaratu zen eguna eta erantzuna iritsi zen eguna ematen ditu; SpainFactsek {ultima[0]?.legislatura_romano}. Legegintzaldiko {formatNumber(plazo_ult[0]?.muestra, 0)} fitxako ausazko lagin bat irakurri du. Emaitza: {plazo_ult[0]?.presidente}ren Gobernuak galderen % {formatNumber(plazo_ult[0]?.fuera_plazo_pct, 1)} erantzun zuen epez kanpo (±{formatNumber(plazo_ult[0]?.ic95_pp, 1)} puntuko errore-tartea), baina ia beti mugan: mediana {formatNumber(plazo_ult[0]?.mediana_dias_habiles, 0)} egun baliodun da ({formatNumber(plazo_ult[0]?.mediana_dias_naturales, 0)} egun natural) eta erantzunen % {formatNumber(plazo_ult[0]?.al_limite_pct, 0)} 15. eta 20. egunen artean iristen da. Ez zen beti horrela izan: {plazo_primero[0]?.presidente}ren Gobernuarekin, {plazo_primero[0]?.legislatura_romano}. Legegintzaldian, erantzunen % {formatNumber(plazo_primero[0]?.fuera_plazo_pct, 0)} iritsi zen epez kanpo. Egileen lana.

<BarChart
    data={plazo_dias}
    x=dias
    y=preguntas
    series=plazo
    sort=false
    yFmt='0'
    yAxisTitle="erantzundakoen %"
    seriesColors={{'Dentro de plazo': '#93c5fd', 'Fuera de plazo': '#ef4444'}}
    title="Egun baliodunak galdera argitaratzen denetik erantzunera arte ({ultima[0]?.legislatura_romano}. Legegintzaldia, lagina; 30 = 30 edo gehiago)"
/>

<DataTable data={plazo} rows=all>
    <Column id=gobierno title="Legegintzaldia eta Gobernua"/>
    <Column id=contestadas title="Laginean erantzundakoak" fmt='#,##0'/>
    <Column id=fuera_plazo_pct title="% epez kanpo" fmt='0.0' contentType=bar barColor="#fca5a5"/>
    <Column id=ic95_pp title="Errore-tartea (± puntu)" fmt='0.0'/>
    <Column id=al_limite_pct title="% 15.etik 20. egunera" fmt='0'/>
    <Column id=mediana_dias_habiles title="Egun baliodunen mediana" fmt='0'/>
    <Column id=fuera_plazo_cierre_pct title="% itxiera arte kontatuz aterako litzatekeena" fmt='0'/>
</DataTable>

<p class="text-xs text-gray-500">Legegintzaldi bakoitzeko galderen ausazko lagina, Kongresuaren bilatzaileko fitxan irakurria. Epea astelehenetik ostiralera kontatzen da, urtarrila, uztaila eta abuztua kanpo eta jaiegunak kendu gabe: hala bada, egunak gehiegi zenbatzen ditu. Azken zutabeak erakusten du zer errore egiten den bilatzaileko itxiera-data erabiliz gero, erantzuna aldizkarian argitaratzen den eguna baita: galderak {formatNumber(plazo_ult[0]?.mediana_dias_calificacion_publicacion, 0)} egun inguru behar ditu onartu ondoren argitaratzeko, eta erantzunak beste {formatNumber(plazo_ult[0]?.mediana_dias_publicacion_respuesta, 0)} egun iritsi ondoren.</p>

Galdera guztiak, izapidetzeko onartzen direnetik aldizkariak erantzuna argitaratu arte: {ultima[0]?.legislatura_romano}. Legegintzaldian {formatNumber(preguntas_ult[0]?.preguntas, 0)} galdera idatzi erregistratu ziren eta % {formatNumber(preguntas_ult[0]?.contestadas_pct, 0)} erantzun zen; gainerakoak desegitearekin iraungi ziren, erretiratu ziren edo ez ziren onartu.

<DataTable data={preguntas_gob} rows=all>
    <Column id=gobierno title="Legegintzaldia eta Gobernua"/>
    <Column id=preguntas title="Galderak" fmt='#,##0'/>
    <Column id=contestadas_pct title="% erantzunak" fmt='0'/>
    <Column id=mediana_dias_cierre title="Erantzuna argitaratu arteko egunen mediana" fmt='0'/>
</DataTable>

<BarChart
    data={preguntas_mes}
    x=fecha
    y=preguntas
    title="Hilean kalifikatutako galdera idatziak"
/>

Nork galdetzen du, azken legegintzaldian: oposizioak egiten ditu ia galdera guztiak.

<DataTable data={preguntas_grupo} rows=all>
    <Column id=grupo title="Taldea"/>
    <Column id=preguntas title="Galderak" fmt='#,##0' contentType=bar barColor="#93c5fd"/>
    <Column id=contestadas_pct title="% erantzunak" fmt='0'/>
    <Column id=mediana_dias_cierre title="Erantzuna argitaratu arteko egunen mediana" fmt='0'/>
</DataTable>

## Zenbat kostatzen dira Gorteak?

«Gorte Nagusiak» atalaren aurrekontua (Kongresua, Senatua eta haien mendeko organoak) {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 0)} milioi eurokoa izan zen {presupuesto_ult[0]?.anio}an: {formatNumber(presupuesto_ult[0]?.obligaciones_eur_hab_real, 2)} euro biztanleko, 2008ko {formatNumber(presupuesto_ult[0]?.eur_hab_2008, 2)} euroren aldean ({presupuesto_ult[0]?.anio_base}ko eurotan, inflazioa kenduta).

<BarChart
    data={presupuesto}
    x=anio_txt
    y=obligaciones_eur_hab_real
    yFmt='0.00'
    sort=false
    title="Gorte Nagusien gastua biztanleko ({presupuesto_ult[0]?.anio_base}ko eurotan, inflazioa kenduta)"
/>

<p class="text-xs text-gray-500">Estatuko Aurrekontuaren 02 ataleko aitortutako obligazioak. 2017 eta 2020 falta dira (urte horietako itxiera-ebazpena ez zen BOEn aurkitu). Guztira, uneko milioi eurotan: {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 1)} {presupuesto_ult[0]?.anio}an.</p>

## Iturriak eta oharrak

- **Diputatuak**: Diputatuen Kongresua, [diputatuen bilatzailea](https://www.congreso.es/es/busqueda-de-diputados) (sexua, taldea, barrutia, legegintzaldi bakoitzeko alta eta baja datak I.etik) eta diputatu bakoitzaren fitxa (jaiotze-data, X.etik XV.era arteko legegintzaldiak). [Diputatuen datu irekien](https://www.congreso.es/es/opendata/diputados) fitxategien datu berberak dira. Diputatu bakoitzaren taldea egon zen azkena da.
- **Bozketak**: Osoko Bilkurako [bozketen datu irekiak](https://www.congreso.es/es/opendata/votaciones), X.etik XV.era arteko legegintzaldiak (2011ko abendutik): diputatu bakoitzaren botoa. SpainFactsek taldeka batzen du eta ez du banakako botoa argitaratzen. Emaitza guztizkoekin kalkulatua (gehiengo soila; 176 baiezko lege organikoen multzoko bozketetan eta lehen bozketako inbestiduretan). Talde baten jarrera bere diputatuen gehiengoak bozkatu zuena da. Deialdi bidezko bozketak (inbestidurak eta zentsura-mozioa) ez dira boto elektronikoarekin argitaratzen eta ez daude.
- **Ekimenak eta galderak**: Kongresuko [ekimenen bilatzailea](https://www.congreso.es/es/busqueda-de-iniciativas) (JSON esportazioa): lege-proiektuak eta lege-proposamenak eta herri-ekimen legegileak (X-XV) eta Gobernuari idatzizko erantzuna eskatzen dioten galderak (XII-XV), erregistro-, kalifikazio- eta itxiera-datekin; eta ekimen bakoitzaren fitxa (argitalpen- eta erantzun-datak) galderen ausazko lagin baterako.
- **Emakumeak beste parlamentu batzuetan**: Parlamentuen arteko Batasuna, [Munduko Bankuaren](https://data.worldbank.org/indicator/SG.GEN.PARL.ZS) bidez (SG.GEN.PARL.ZS): emakumeek betetako behe-ganberako edo ganbera bakarreko eserlekuen %.
- **Aurrekontua**: Estatuko Administrazioaren Kontu-hartzailetza Nagusia, Estatuko Aurrekontuaren abenduko betearazpena [BOEn](https://www.boe.es/datosabiertos/) argitaratua; INEren deflatorea eta biztanleria.
- **Egileen lana**: Gobernuaren porrotak, taldeen arteko babesak eta boto-bat-etortzea, galdera idatziei erantzuteko epea eta biztanleak eserleku bakoitzeko. Metodoa, formulak eta mugak: [docs/elaboracion-propia/congreso.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/congreso.md).
- Lotuta: [Hauteskundeak](/eu/sociedad/elecciones), [Lege-dekretuak](/eu/transparencia/decretos-ley), [Indultuak](/eu/transparencia/indultos).

<DownloadCsvButton data={legislaturas} filename="congreso_legislaturas" />
