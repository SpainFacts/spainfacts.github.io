---
title: Condiciones de trabajo
description: "Accidentes de trabajo y muertes por 100.000 trabajadores, enfermedades profesionales, horas, teletrabajo, convenios colectivos frente a la inflación, sindicatos y huelgas en España, por comunidad y frente a Europa."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
</script>

```sql acc_es
SELECT
    anio,
    accidentes_jornada,
    graves_jornada,
    mortales_jornada,
    mortales_itinere,
    incidencia_por_100k,
    graves_por_100k,
    mortales_por_100k,
    mortales_por_100k_3a,
    trabajadores_cubiertos,
    es_avance
FROM mother.condiciones_accidentes_territorio
WHERE nivel = 'pais'
ORDER BY anio
```

```sql acc_hitos
SELECT
    max(anio) AS anio_ult,
    max(mortales_jornada) FILTER (WHERE anio = (SELECT max(anio) FROM ${acc_es})) AS mortales_ult,
    max(mortales_itinere) FILTER (WHERE anio = (SELECT max(anio) FROM ${acc_es})) AS itinere_ult,
    max(accidentes_jornada) FILTER (WHERE anio = (SELECT max(anio) FROM ${acc_es})) AS accidentes_ult,
    max(incidencia_por_100k) FILTER (WHERE anio = (SELECT max(anio) FROM ${acc_es})) AS incidencia_ult,
    max(incidencia_por_100k) FILTER (WHERE anio = (SELECT max(anio) FROM ${acc_es}) - 1) AS incidencia_prev,
    max(incidencia_por_100k) FILTER (WHERE anio = 2006) AS incidencia_2006,
    max(mortales_por_100k) FILTER (WHERE anio = (SELECT max(anio) FROM ${acc_es})) AS mortales_100k_ult,
    max(mortales_por_100k) FILTER (WHERE anio = 2006) AS mortales_100k_2006,
    max(mortales_jornada / 365.0) FILTER (WHERE anio = (SELECT max(anio) FROM ${acc_es})) AS muertes_dia,
    bool_or(es_avance) AS hay_avance
FROM ${acc_es}
```

```sql mortales_tasa
SELECT anio, 'Mortales por 100.000 trabajadores' AS serie, mortales_por_100k AS valor FROM ${acc_es} WHERE mortales_por_100k IS NOT NULL
UNION ALL
SELECT anio, 'Media de 3 años' AS serie, mortales_por_100k_3a AS valor FROM ${acc_es} WHERE mortales_por_100k_3a IS NOT NULL
ORDER BY anio, serie
```

```sql mortales_barras
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) || CASE WHEN es_avance THEN ' (avance)' ELSE '' END AS anio_txt, anio, 'En jornada' AS lugar, mortales_jornada AS mortales
FROM ${acc_es} WHERE mortales_jornada IS NOT NULL
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) || CASE WHEN es_avance THEN ' (avance)' ELSE '' END AS anio_txt, anio, 'Al ir o volver del trabajo (in itinere)' AS lugar, mortales_itinere AS mortales
FROM ${acc_es} WHERE mortales_itinere IS NOT NULL
ORDER BY anio, lugar
```

```sql sector_serie
SELECT anio, sector, orden, mortales_por_100k, incidencia_por_100k
FROM mother.condiciones_accidentes_sector
WHERE mortales_por_100k IS NOT NULL
ORDER BY anio, orden
```

```sql sector_ult
SELECT sector, anio, accidentes_jornada, mortales_jornada, incidencia_por_100k, mortales_por_100k, mortales_por_100k_3a, indice_riesgo_mortal, indice_incidencia
FROM mother.condiciones_accidentes_sector
WHERE anio = (SELECT max(anio) FROM mother.condiciones_accidentes_sector)
ORDER BY orden
```

```sql ccaa_ult
SELECT
    a.cod,
    a.nombre AS comunidad,
    t.ruta,
    a.anio,
    a.accidentes_jornada,
    a.mortales_jornada,
    a.incidencia_por_100k,
    a.indice_incidencia,
    a.mortales_por_100k_3a,
    a.indice_riesgo_mortal
FROM mother.condiciones_accidentes_territorio a
JOIN mother.territorios t ON t.nivel = a.nivel AND t.cod = a.cod
WHERE a.nivel = 'ccaa' AND a.anio = (SELECT max(anio) FROM mother.condiciones_accidentes_territorio)
ORDER BY a.indice_riesgo_mortal DESC
```

```sql prov_ult
SELECT
    a.cod AS cod_prov,
    a.nombre AS provincia,
    t.ruta,
    a.anio,
    a.accidentes_jornada,
    a.mortales_jornada,
    a.incidencia_por_100k,
    a.mortales_por_100k_3a,
    a.indice_riesgo_mortal
FROM mother.condiciones_accidentes_territorio a
JOIN mother.territorios t ON t.nivel = a.nivel AND t.cod = a.cod
WHERE a.nivel = 'provincia' AND a.anio = (SELECT max(anio) FROM mother.condiciones_accidentes_territorio)
ORDER BY a.indice_riesgo_mortal DESC
```

```sql ue_ult
SELECT a.cod_pais, a.pais, a.anio, a.mortales_por_100k, a.no_mortales_por_100k
FROM mother.condiciones_accidentes_paises a
JOIN mother.paises_iso p ON p.cod_pais = a.cod_pais
WHERE (p.es_ue OR a.cod_pais = 'EU27_2020')
  AND a.mortales_por_100k IS NOT NULL
  AND a.anio = (SELECT max(anio) FROM mother.condiciones_accidentes_paises WHERE cod_pais = 'ES' AND mortales_por_100k IS NOT NULL)
ORDER BY a.mortales_por_100k DESC
```

```sql ue_serie
SELECT anio, pais, mortales_por_100k, no_mortales_por_100k
FROM mother.condiciones_accidentes_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND mortales_por_100k IS NOT NULL
ORDER BY anio, pais
```

```sql ue_es
SELECT
    max(mortales_por_100k) FILTER (WHERE cod_pais = 'ES') AS es,
    max(mortales_por_100k) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
    max(no_mortales_por_100k) FILTER (WHERE cod_pais = 'ES') AS es_nm,
    max(no_mortales_por_100k) FILTER (WHERE cod_pais = 'EU27_2020') AS ue_nm,
    max(anio) AS anio
FROM ${ue_ult}
```

```sql ep_partes
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, anio, 'Con baja' AS tipo, partes_con_baja AS partes FROM mother.condiciones_enfermedades WHERE nivel = 'pais' AND partes_con_baja IS NOT NULL
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, anio, 'Sin baja' AS tipo, partes_sin_baja AS partes FROM mother.condiciones_enfermedades WHERE nivel = 'pais' AND partes_sin_baja IS NOT NULL
ORDER BY anio, tipo
```

```sql ep_es
SELECT anio, incidencia_por_100k, partes
FROM mother.condiciones_enfermedades
WHERE nivel = 'pais'
ORDER BY anio
```

```sql ep_ccaa
SELECT e.cod, e.nombre AS comunidad, t.ruta, e.anio, e.incidencia_por_100k
FROM mother.condiciones_enfermedades e
JOIN mother.territorios t ON t.nivel = e.nivel AND t.cod = e.cod
WHERE e.nivel = 'ccaa' AND e.anio = (SELECT max(anio) FROM mother.condiciones_enfermedades)
ORDER BY e.incidencia_por_100k DESC
```

```sql tiempo
SELECT cod_pais, pais, anio, horas_semana, horas_semana_completa, teletrabajo_habitual_pct, teletrabajo_ocasional_pct, teletrabajo_total_pct, parcial_involuntaria_pct
FROM mother.condiciones_tiempo_trabajo_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql tiempo_ult
SELECT
    max(anio) FILTER (WHERE teletrabajo_total_pct IS NOT NULL) AS anio,
    arg_max(teletrabajo_total_pct, anio) FILTER (WHERE cod_pais = 'ES' AND teletrabajo_total_pct IS NOT NULL) AS tele_es,
    arg_max(teletrabajo_total_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND teletrabajo_total_pct IS NOT NULL) AS tele_ue,
    arg_max(teletrabajo_habitual_pct, anio) FILTER (WHERE cod_pais = 'ES' AND teletrabajo_habitual_pct IS NOT NULL) AS tele_hab_es,
    max(teletrabajo_total_pct) FILTER (WHERE cod_pais = 'ES' AND anio = 2019) AS tele_es_2019,
    arg_max(horas_semana, anio) FILTER (WHERE cod_pais = 'ES' AND horas_semana IS NOT NULL) AS horas_es,
    arg_max(horas_semana, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND horas_semana IS NOT NULL) AS horas_ue,
    arg_max(horas_semana, anio) FILTER (WHERE cod_pais = 'DE' AND horas_semana IS NOT NULL) AS horas_de,
    arg_max(parcial_involuntaria_pct, anio) FILTER (WHERE cod_pais = 'ES' AND parcial_involuntaria_pct IS NOT NULL) AS parcial_es,
    arg_max(parcial_involuntaria_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND parcial_involuntaria_pct IS NOT NULL) AS parcial_ue
FROM ${tiempo}
```

```sql tiempo_kpi
SELECT anio, teletrabajo_total_pct FROM ${tiempo} WHERE cod_pais = 'ES' AND teletrabajo_total_pct IS NOT NULL ORDER BY anio
```

```sql horas_es
SELECT anio, 'Pactadas' AS tipo, horas_pactadas_mes AS horas FROM mother.condiciones_horas_ccaa WHERE nivel = 'pais' AND NOT es_parcial
UNION ALL
SELECT anio, 'Efectivas (realmente trabajadas)' AS tipo, horas_efectivas_mes AS horas FROM mother.condiciones_horas_ccaa WHERE nivel = 'pais' AND NOT es_parcial
ORDER BY anio, tipo
```

```sql horas_ccaa
SELECT h.cod, h.nombre AS comunidad, t.ruta, h.anio, h.horas_pactadas_mes, h.horas_efectivas_mes, h.horas_no_trabajadas_mes, h.horas_extra_mes
FROM mother.condiciones_horas_ccaa h
JOIN mother.territorios t ON t.nivel = h.nivel AND t.cod = h.cod
WHERE h.anio = (SELECT max(anio) FROM mother.condiciones_horas_ccaa WHERE NOT es_parcial)
ORDER BY h.nivel DESC, h.horas_efectivas_mes DESC
```

```sql conv
SELECT anio, convenios, trabajadores, variacion_pactada_pct, variacion_salarial_pct, ipc_variacion_pct, ganancia_real_pct, indice_poder_compra, jornada_media_horas, es_provisional
FROM mother.condiciones_convenios
ORDER BY anio
```

```sql conv_barras
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) || CASE WHEN es_provisional THEN ' (provisional)' ELSE '' END AS anio_txt, anio, 'Subida salarial de convenio' AS serie, variacion_salarial_pct AS variacion FROM ${conv} WHERE anio >= 2008 AND ipc_variacion_pct IS NOT NULL
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) || CASE WHEN es_provisional THEN ' (provisional)' ELSE '' END AS anio_txt, anio, 'IPC (media anual)' AS serie, ipc_variacion_pct AS variacion FROM ${conv} WHERE anio >= 2008 AND ipc_variacion_pct IS NOT NULL
ORDER BY anio, serie
```

```sql conv_hitos
SELECT
    arg_max(anio, anio) FILTER (WHERE indice_poder_compra IS NOT NULL) AS anio_ult,
    arg_max(indice_poder_compra, anio) FILTER (WHERE indice_poder_compra IS NOT NULL) AS indice_ult,
    min(indice_poder_compra) AS indice_min,
    arg_min(anio, indice_poder_compra) AS anio_min,
    min(ganancia_real_pct) FILTER (WHERE anio >= 2008) AS ganancia_peor,
    arg_min(anio, ganancia_real_pct) FILTER (WHERE anio >= 2008) AS anio_peor,
    arg_max(trabajadores, anio) AS trabajadores_ult,
    arg_max(variacion_salarial_pct, anio) AS subida_ult,
    max(anio) AS anio_conv,
    arg_max(jornada_media_horas, anio) AS jornada_ult,
    max(jornada_media_horas) FILTER (WHERE anio = (SELECT min(anio) FROM ${conv})) AS jornada_ini,
    min(anio) AS anio_ini
FROM ${conv}
```

```sql conv_indice
SELECT anio, indice_poder_compra FROM ${conv} WHERE indice_poder_compra IS NOT NULL ORDER BY anio
```

```sql sindicatos
SELECT anio, pais, afiliacion_sindical_pct
FROM mother.condiciones_sindicatos_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'OECD') AND afiliacion_sindical_pct IS NOT NULL AND anio >= 1980
ORDER BY anio, pais
```

```sql cobertura
SELECT s.pais, s.cod_pais, max(s.anio) AS anio, arg_max(s.cobertura_convenios_pct, s.anio) AS cobertura_convenios_pct, arg_max(s.afiliacion_sindical_pct, s.anio) FILTER (WHERE s.afiliacion_sindical_pct IS NOT NULL) AS afiliacion_sindical_pct
FROM mother.condiciones_sindicatos_paises s
JOIN mother.paises_iso p ON p.cod_pais = s.cod_pais
WHERE p.es_ue AND s.cobertura_convenios_pct IS NOT NULL AND s.anio >= 2018
GROUP BY s.pais, s.cod_pais
ORDER BY cobertura_convenios_pct DESC
```

```sql sind_es
SELECT
    arg_max(afiliacion_sindical_pct, anio) FILTER (WHERE cod_pais = 'ES' AND afiliacion_sindical_pct IS NOT NULL) AS afil_es,
    max(anio) FILTER (WHERE cod_pais = 'ES' AND afiliacion_sindical_pct IS NOT NULL) AS anio_afil,
    arg_max(cobertura_convenios_pct, anio) FILTER (WHERE cod_pais = 'ES' AND cobertura_convenios_pct IS NOT NULL) AS cob_es,
    arg_max(afiliacion_sindical_pct, anio) FILTER (WHERE cod_pais = 'OECD' AND afiliacion_sindical_pct IS NOT NULL) AS afil_ocde
FROM mother.condiciones_sindicatos_paises
```

```sql huelgas_oit
SELECT anio, pais, jornadas_por_1000_trabajadores
FROM mother.condiciones_huelgas_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'GB') AND anio >= 1988
ORDER BY anio, pais
```

```sql huelgas
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) || CASE WHEN es_avance THEN ' (avance)' ELSE '' END AS anio_txt, anio, huelgas, participantes, jornadas_no_trabajadas, jornadas_por_1000_trabajadores
FROM mother.condiciones_huelgas
ORDER BY anio
```

```sql huelgas_hitos
SELECT
    arg_max(jornadas_por_1000_trabajadores, anio) FILTER (WHERE jornadas_por_1000_trabajadores IS NOT NULL) AS tasa_ult,
    max(anio) FILTER (WHERE jornadas_por_1000_trabajadores IS NOT NULL) AS anio_tasa,
    avg(jornadas_por_1000_trabajadores) FILTER (WHERE anio BETWEEN 2001 AND 2010) AS tasa_2000s,
    avg(jornadas_por_1000_trabajadores) FILTER (WHERE anio BETWEEN 2015 AND 2024) AS tasa_reciente,
    arg_max(jornadas_no_trabajadas, anio) AS jornadas_ult,
    arg_max(huelgas, anio) AS huelgas_ult,
    max(anio) AS anio_ult,
    arg_max(anio, jornadas_no_trabajadas) AS anio_max_jornadas,
    max(jornadas_no_trabajadas) AS jornadas_max
FROM mother.condiciones_huelgas
```

# 🦺 Condiciones de trabajo

Cuántas personas se lesionan o mueren trabajando, cuántas horas se trabajan y desde dónde, cuánto suben los salarios que se pactan en los convenios frente a los precios, y cuánto se hace huelga. Las cifras van **por 100.000 trabajadores** o por 1.000, para comparar años, sectores, comunidades y países de distinto tamaño.

<Grid cols=4>
    <KpiCard
        title="Muertes en el trabajo"
        value={acc_hitos[0]?.mortales_100k_ult}
        formattedValue="{formatNumber(acc_hitos[0]?.mortales_100k_ult, 2)} por 100.000"
        period="{formatNumber(acc_hitos[0]?.mortales_ult, 0)} fallecidos en jornada en {acc_hitos[0]?.anio_ult} (avance)"
        direction="positive-down"
        source="Ministerio de Trabajo"
        sparklineData={acc_es.filter(d => d.mortales_por_100k != null).map(d => ({...d, y: d.mortales_por_100k}))}
    />
    <KpiCard
        title="Accidentes con baja"
        value={acc_hitos[0]?.incidencia_ult}
        formattedValue="{formatNumber(acc_hitos[0]?.incidencia_ult, 0)} por 100.000"
        period="en jornada, {acc_hitos[0]?.anio_ult} · {formatNumber(acc_hitos[0]?.accidentes_ult, 0)} accidentes"
        change={(100 * (acc_hitos[0]?.incidencia_ult / acc_hitos[0]?.incidencia_prev - 1)).toFixed(1)}
        changePeriod="vs año anterior (%)"
        direction="positive-down"
        source="Ministerio de Trabajo"
        sparklineData={acc_es.map(d => ({...d, y: d.incidencia_por_100k}))}
    />
    <KpiCard
        title="Poder de compra de los convenios"
        value={conv_hitos[0]?.indice_ult}
        formattedValue="{formatNumber(conv_hitos[0]?.indice_ult, 1)}"
        period="2008 = 100 · subida pactada descontado el IPC hasta {conv_hitos[0]?.anio_ult}"
        direction="positive-up"
        source="Elaboración propia (Ministerio de Trabajo, INE)"
        sparklineData={conv_indice.map(d => ({...d, y: d.indice_poder_compra}))}
    />
    <KpiCard
        title="Trabajan desde casa"
        value={tiempo_ult[0]?.tele_es}
        formattedValue="{formatNumber(tiempo_ult[0]?.tele_es, 1)} %"
        period="de los ocupados, habitual u ocasionalmente, {tiempo_ult[0]?.anio} · UE: {formatNumber(tiempo_ult[0]?.tele_ue, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={tiempo_kpi.map(d => ({...d, y: d.teletrabajo_total_pct}))}
    />
</Grid>

## ¿Cuántos accidentes de trabajo hay?

En {acc_hitos[0]?.anio_ult} hubo {formatNumber(acc_hitos[0]?.incidencia_ult, 0)} accidentes con baja en jornada por cada 100.000 trabajadores, frente a {formatNumber(acc_hitos[0]?.incidencia_2006, 0)} en 2006. En números absolutos fueron {formatNumber(acc_hitos[0]?.accidentes_ult, 0)} accidentes con baja y {formatNumber(acc_hitos[0]?.mortales_ult, 0)} muertes en jornada, a las que se suman {formatNumber(acc_hitos[0]?.itinere_ult, 0)} al ir o volver del trabajo. La cifra del último año es un avance y puede revisarse.

<LineChart
    data={acc_es}
    x=anio
    y=incidencia_por_100k
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="por 100.000 trabajadores"
    title="Accidentes con baja en jornada por 100.000 trabajadores"
/>

La tasa de mortalidad pasó de {formatNumber(acc_hitos[0]?.mortales_100k_2006, 2)} muertes por 100.000 trabajadores en 2006 a {formatNumber(acc_hitos[0]?.mortales_100k_ult, 2)} en {acc_hitos[0]?.anio_ult}. Desde 2018 el Ministerio no publica esta tasa: es un cálculo propio con los fallecidos y la población afiliada que usa el propio Ministerio (ver la nota de método). En 2019 los autónomos pasaron a cotizar obligatoriamente por accidente de trabajo y la población de referencia creció de golpe, lo que rebaja la tasa de ese año.

<LineChart
    data={mortales_tasa}
    x=anio
    y=valor
    series=serie
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="muertes por 100.000 trabajadores"
    title="Accidentes mortales en jornada por 100.000 trabajadores"
/>

<BarChart
    data={mortales_barras}
    x=anio_txt
    y=mortales
    series=lugar
    yFmt='#,##0'
    yAxisTitle="fallecidos"
    title="Muertes en accidente de trabajo (total; in itinere desde 2018)"
/>

## ¿En qué sectores es más peligroso trabajar?

Índice de riesgo de morir en el trabajo de cada sector frente al total (100 = media), con la media de los tres últimos años para que un año suelto no lo distorsione. Elaboración propia a partir de la Estadística de Accidentes de Trabajo.

<DataTable data={sector_ult} rows=all>
    <Column id=sector title="Sector" />
    <Column id=incidencia_por_100k title="Accidentes con baja por 100.000" fmt='#,##0' />
    <Column id=mortales_jornada title="Muertes en jornada" fmt='#,##0' />
    <Column id=mortales_por_100k_3a title="Muertes por 100.000 (media 3 años)" fmt='0.00' />
    <Column id=indice_riesgo_mortal title="Riesgo de morir (total = 100)" fmt='0' contentType=bar barColor="#fecaca" />
</DataTable>

<LineChart
    data={sector_serie}
    x=anio
    y=mortales_por_100k
    series=sector
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="muertes por 100.000 trabajadores"
    title="Muertes en jornada por 100.000 trabajadores, por sector"
/>

## ¿Dónde hay más accidentes?

Índice de riesgo de morir en el trabajo en {ccaa_ult[0]?.anio} (media de 3 años; España = 100). Encabeza {ccaa_ult[0]?.comunidad} con {formatNumber(ccaa_ult[0]?.indice_riesgo_mortal, 0)}. Este índice no corrige la estructura productiva: donde pesan más la construcción, el campo o la industria el riesgo medio es mayor.

<DataTable data={ccaa_ult} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidad" />
    <Column id=indice_riesgo_mortal title="Riesgo de morir (España = 100)" fmt='0' contentType=bar barColor="#fecaca" />
    <Column id=mortales_por_100k_3a title="Muertes por 100.000 (media 3 años)" fmt='0.00' />
    <Column id=mortales_jornada title="Muertes en jornada (último año)" fmt='#,##0' />
    <Column id=incidencia_por_100k title="Accidentes con baja por 100.000" fmt='#,##0' />
    <Column id=indice_incidencia title="Accidentes (España = 100)" fmt='0' />
</DataTable>

Accidentes con baja en jornada por 100.000 trabajadores en cada provincia, {prov_ult[0]?.anio}.

<MapaEspana
    data={prov_ult}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="incidencia_por_100k"
    valueFmt='#,##0'
    link="ruta"
    colorPalette={['#fef3c7', '#f97316', '#7f1d1d']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Trabajo"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'incidencia_por_100k', title: 'Accidentes con baja por 100.000', fmt: '#,##0'},
        {id: 'mortales_por_100k_3a', title: 'Muertes por 100.000 (media 3 años)', fmt: '0.00'},
        {id: 'indice_riesgo_mortal', title: 'Riesgo de morir (España = 100)', fmt: '0'}
    ]}
/>

<DataTable data={prov_ult} link=ruta rows=10 search=true showLinkCol=false>
    <Column id=provincia title="Provincia" />
    <Column id=indice_riesgo_mortal title="Riesgo de morir (España = 100)" fmt='0' contentType=bar barColor="#fecaca" />
    <Column id=mortales_por_100k_3a title="Muertes por 100.000 (media 3 años)" fmt='0.00' />
    <Column id=incidencia_por_100k title="Accidentes con baja por 100.000" fmt='#,##0' />
    <Column id=accidentes_jornada title="Accidentes con baja" fmt='#,##0' />
</DataTable>

## España frente a Europa

Eurostat estandariza las tasas para que pesen igual los sectores en todos los países, porque un país con más construcción tendría más accidentes aunque cada obra fuera igual de segura. En {ue_es[0]?.anio} España tuvo {formatNumber(ue_es[0]?.es, 2)} muertes por 100.000 trabajadores, frente a {formatNumber(ue_es[0]?.ue, 2)} de media en la UE, y {formatNumber(ue_es[0]?.es_nm, 0)} accidentes no mortales con más de tres días de baja por 100.000, frente a {formatNumber(ue_es[0]?.ue_nm, 0)}. Los países no declaran igual: donde el seguro de accidentes compensa más, se notifican más accidentes leves.

<BarChart
    data={ue_ult}
    x=pais
    y=mortales_por_100k
    swapXY=true
    yFmt='0.00'
    title="Accidentes mortales por 100.000 trabajadores en la UE, {ue_es[0]?.anio} (tasa estandarizada)"
/>

<LineChart
    data={ue_serie}
    x=anio
    y=no_mortales_por_100k
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="por 100.000 trabajadores"
    title="Accidentes no mortales con más de 3 días de baja por 100.000 trabajadores (estandarizada)"
/>

## Enfermedades profesionales

Partes de enfermedad profesional comunicados a la Seguridad Social. La mayoría son trastornos musculares y de tendones por movimientos repetidos y posturas. Que haya pocos partes no significa que haya pocas enfermedades: muchas de origen laboral se tratan como enfermedad común.

<BarChart
    data={ep_partes}
    x=anio_txt
    y=partes
    series=tipo
    yFmt='#,##0'
    yAxisTitle="partes comunicados"
    title="Enfermedades profesionales comunicadas, con y sin baja"
/>

Partes por 100.000 trabajadores en cada comunidad, {ep_ccaa[0]?.anio}. Las diferencias entre comunidades se deben en parte a lo que cada servicio de salud deriva a las mutuas como enfermedad profesional.

<MapaEspana
    data={ep_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="incidencia_por_100k"
    valueFmt='#,##0'
    link="ruta"
    colorPalette={['#ecfeff', '#06b6d4', '#164e63']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Trabajo (CEPROSS)"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'incidencia_por_100k', title: 'Partes por 100.000 trabajadores', fmt: '#,##0'}
    ]}
/>

## Horas y teletrabajo

Un ocupado en España trabajó de media {formatNumber(tiempo_ult[0]?.horas_es, 1)} horas a la semana en {tiempo_ult[0]?.anio}, frente a {formatNumber(tiempo_ult[0]?.horas_ue, 1)} en la UE y {formatNumber(tiempo_ult[0]?.horas_de, 1)} en Alemania, donde hay más empleo a tiempo parcial. El {formatNumber(tiempo_ult[0]?.parcial_es, 1)} % de quienes trabajan a tiempo parcial en España lo hacen porque no encuentran un empleo a jornada completa, frente al {formatNumber(tiempo_ult[0]?.parcial_ue, 1)} % en la UE.

<LineChart
    data={tiempo}
    x=anio
    y=horas_semana
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="horas a la semana"
    startingAtZero={false}
    title="Horas efectivas a la semana en el empleo principal (ocupados de 15 a 64 años)"
/>

<LineChart
    data={tiempo}
    x=anio
    y=parcial_involuntaria_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del empleo a tiempo parcial"
    title="Tiempo parcial involuntario: no encuentran empleo a jornada completa"
/>

Trabaja desde casa, habitual u ocasionalmente, el {formatNumber(tiempo_ult[0]?.tele_es, 1)} % de los ocupados en España ({formatNumber(tiempo_ult[0]?.tele_hab_es, 1)} % de forma habitual), frente al {formatNumber(tiempo_ult[0]?.tele_ue, 1)} % en la UE. En 2019 era el {formatNumber(tiempo_ult[0]?.tele_es_2019, 1)} %.

<LineChart
    data={tiempo}
    x=anio
    y=teletrabajo_total_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de los ocupados"
    title="Ocupados que trabajan desde casa, habitual u ocasionalmente"
/>

Horas por trabajador y mes según las empresas (INE): las pactadas en convenio o contrato y las realmente trabajadas, que descuentan vacaciones, festivos, bajas por enfermedad y otras ausencias.

<LineChart
    data={horas_es}
    x=anio
    y=horas
    series=tipo
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="horas por trabajador y mes"
    startingAtZero={false}
    title="Horas pactadas y efectivas por trabajador y mes"
/>

<DataTable data={horas_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Territorio" />
    <Column id=horas_pactadas_mes title="Pactadas al mes" fmt='0.0' />
    <Column id=horas_efectivas_mes title="Efectivas al mes" fmt='0.0' contentType=bar barColor="#bfdbfe" />
    <Column id=horas_no_trabajadas_mes title="Pagadas y no trabajadas" fmt='0.0' />
    <Column id=horas_extra_mes title="Extraordinarias" fmt='0.00' />
</DataTable>

## ¿Suben los convenios más que los precios?

Los convenios colectivos fijan la subida salarial de unos {formatNumber(conv_hitos[0]?.trabajadores_ult / 1e6, 1)} millones de trabajadores. Con la subida revisada y el IPC medio de cada año, el poder de compra que garantizan las tablas salariales de convenio estaba en {conv_hitos[0]?.anio_ult} en {formatNumber(conv_hitos[0]?.indice_ult, 1)} (2008 = 100). El peor año desde 2008 fue {conv_hitos[0]?.anio_peor}, cuando la subida quedó {formatNumber(-conv_hitos[0]?.ganancia_peor, 1)} puntos por debajo de la inflación. Elaboración propia a partir de la Estadística de Convenios Colectivos y el IPC.

<BarChart
    data={conv_barras}
    x=anio_txt
    y=variacion
    series=serie
    type=grouped
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    title="Subida salarial media de los convenios frente a la inflación"
/>

<LineChart
    data={conv_indice}
    x=anio
    y=indice_poder_compra
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="2008 = 100"
    startingAtZero={false}
    title="Poder de compra de la subida de convenio, descontado el IPC (2008 = 100)"
/>

La jornada pactada en convenio pasó de {formatNumber(conv_hitos[0]?.jornada_ini, 0)} horas al año en {conv_hitos[0]?.anio_ini} a {formatNumber(conv_hitos[0]?.jornada_ult, 0)} en {conv_hitos[0]?.anio_conv}.

<LineChart
    data={conv}
    x=anio
    y=jornada_media_horas
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="horas al año"
    startingAtZero={false}
    title="Jornada media pactada en convenio (horas al año)"
/>

## Sindicatos y negociación colectiva

El {formatNumber(sind_es[0]?.afil_es, 1)} % de los asalariados españoles estaba afiliado a un sindicato en {sind_es[0]?.anio_afil}, frente al {formatNumber(sind_es[0]?.afil_ocde, 1)} % de media en la OCDE. Aun así, los convenios cubren al {formatNumber(sind_es[0]?.cob_es, 1)} % de los asalariados, porque en España un convenio sectorial se aplica a todas las empresas y trabajadores de su ámbito, estén o no afiliados.

<LineChart
    data={sindicatos}
    x=anio
    y=afiliacion_sindical_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de los asalariados"
    title="Afiliación sindical (% de los asalariados)"
/>

<BarChart
    data={cobertura}
    x=pais
    y=cobertura_convenios_pct
    swapXY=true
    yFmt='0"%"'
    title="Asalariados cubiertos por un convenio colectivo, último año disponible (UE)"
/>

<p class="text-xs text-gray-500"><em>Aviso: base ICTWSS, elaborada por la OCDE con el instituto académico AIAS.</em></p>

## Huelgas

Días no trabajados por huelga por cada 1.000 trabajadores, según la OIT: {formatNumber(huelgas_hitos[0]?.tasa_ult, 1)} en {huelgas_hitos[0]?.anio_tasa}, frente a {formatNumber(huelgas_hitos[0]?.tasa_2000s, 0)} de media en 2001-2010. Las huelgas generales disparan la serie en los años en que las hubo.

<LineChart
    data={huelgas_oit}
    x=anio
    y=jornadas_por_1000_trabajadores
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="días por 1.000 trabajadores"
    title="Días no trabajados por huelga por 1.000 trabajadores"
/>

En {huelgas_hitos[0]?.anio_ult} se registraron {formatNumber(huelgas_hitos[0]?.huelgas_ult, 0)} huelgas y {formatNumber(huelgas_hitos[0]?.jornadas_ult, 0)} jornadas no trabajadas (avance). El máximo de la serie desde 2001 es de {huelgas_hitos[0]?.anio_max_jornadas}, con {formatNumber(huelgas_hitos[0]?.jornadas_max / 1e6, 1)} millones de jornadas.

<BarChart
    data={huelgas}
    x=anio_txt
    y=jornadas_no_trabajadas
    yFmt='#,##0'
    yAxisTitle="jornadas"
    title="Jornadas no trabajadas por huelga (total)"
/>

<DataTable data={huelgas} rows=10>
    <Column id=anio_txt title="Año" />
    <Column id=huelgas title="Huelgas" fmt='#,##0' />
    <Column id=participantes title="Participantes" fmt='#,##0' />
    <Column id=jornadas_no_trabajadas title="Jornadas no trabajadas" fmt='#,##0' />
    <Column id=jornadas_por_1000_trabajadores title="Por 1.000 trabajadores (OIT)" fmt='#,##0.0' />
</DataTable>

Los salarios están en [Salarios](/economia/salarios); el empleo y el paro, en [Paro](/economia/paro).

---

**Fuentes y notas**

- Accidentes de trabajo: [Ministerio de Trabajo y Economía Social, Estadística de Accidentes de Trabajo](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/EAT/welcome.htm), cuadros ATR de los [anuarios de estadísticas](https://www.mites.gob.es/es/estadisticas/contenidos/anuario.htm) de 2014 a 2025 (el de 2025 es un avance). Cifras desde 2013 (in itinere desde 2018) e índices de incidencia desde 2006. Accidentes con baja comunicados por el sistema Delt@, incluidos infartos y derrames en el trabajo; el índice de incidencia usa como población la afiliada con la contingencia de accidente de trabajo cubierta.
- Elaboración propia: muertes por 100.000 trabajadores desde 2018, índice de riesgo de morir en el trabajo y poder de compra de los convenios. Método, fórmulas y limitaciones en `docs/elaboracion-propia/condiciones.md`.
- Comparación europea: [Eurostat, hsw_n2_02](https://ec.europa.eu/eurostat/databrowser/view/hsw_n2_02/default/table) y [hsw_n2_01](https://ec.europa.eu/eurostat/databrowser/view/hsw_n2_01/default/table) (tasas estandarizadas, metodología ESAW).
- Enfermedades profesionales: Ministerio de Trabajo, cuadros EPR de los anuarios, con datos de CEPROSS (Seguridad Social).
- Horas y teletrabajo: Eurostat, Encuesta de Población Activa de la UE, [lfsa_ewhan2](https://ec.europa.eu/eurostat/databrowser/view/lfsa_ewhan2/default/table), [lfsa_ehomp](https://ec.europa.eu/eurostat/databrowser/view/lfsa_ehomp/default/table) y [lfsa_eppgai](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eppgai/default/table); horas por trabajador y comunidad, [INE, Encuesta Trimestral de Coste Laboral, tabla 6063](https://www.ine.es/jaxiT3/Tabla.htm?t=6063).
- Convenios: Ministerio de Trabajo, [Estadística de Convenios Colectivos](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/CCT/welcome.htm), cuadros CCT de los anuarios de 2002 a 2024 (convenios con efectos económicos en el año; el último año es provisional y aumenta cuando se registran más convenios); IPC del INE.
- Sindicatos: [OCDE/AIAS, base ICTWSS](https://www.oecd.org/en/data/datasets/oecdaias-ictwss-database.html) (afiliación sindical y cobertura de la negociación colectiva). <em>Aviso: base elaborada por la OCDE con el instituto académico AIAS.</em>
- Huelgas: Ministerio de Trabajo, [Estadística de Huelgas y Cierres Patronales](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/HUE/welcome.htm), cuadro HUE-1 de los anuarios de 2002 a 2025; tasa por 1.000 trabajadores y comparación internacional, [OIT, ILOSTAT](https://ilostat.ilo.org/data/) (indicador STR_DAYS_ECO_RT). Los anuarios recientes advierten que no incluyen las huelgas generales.
