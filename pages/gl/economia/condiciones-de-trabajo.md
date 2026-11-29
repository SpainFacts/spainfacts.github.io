---
title: Condicións de traballo
description: "Accidentes de traballo e mortes por 100.000 traballadores, enfermidades profesionais, horas, teletraballo, convenios colectivos fronte á inflación, sindicatos e folgas en España, por comunidade e fronte a Europa."
i18n_origen: 0e6651bc7576
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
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

# 🦺 Condicións de traballo

Cantas persoas se lesionan ou morren traballando, cantas horas se traballan e desde onde, canto soben os salarios que se pactan nos convenios fronte aos prezos, e canto se fai folga. As cifras van **por 100.000 traballadores** ou por 1.000, para comparar anos, sectores, comunidades e países de distinto tamaño.

<Grid cols=4>
    <KpiCard
        title="Mortes no traballo"
        value={acc_hitos[0]?.mortales_100k_ult}
        formattedValue="{formatNumber(acc_hitos[0]?.mortales_100k_ult, 2)} por 100.000"
        period="{formatNumber(acc_hitos[0]?.mortales_ult, 0)} falecidos en xornada en {acc_hitos[0]?.anio_ult} (avance)"
        direction="positive-down"
        source="Ministerio de Traballo"
        sparklineData={acc_es.filter(d => d.mortales_por_100k != null).map(d => ({...d, y: d.mortales_por_100k}))}
    />
    <KpiCard
        title="Accidentes con baixa"
        value={acc_hitos[0]?.incidencia_ult}
        formattedValue="{formatNumber(acc_hitos[0]?.incidencia_ult, 0)} por 100.000"
        period="en xornada, {acc_hitos[0]?.anio_ult} · {formatNumber(acc_hitos[0]?.accidentes_ult, 0)} accidentes"
        change={(100 * (acc_hitos[0]?.incidencia_ult / acc_hitos[0]?.incidencia_prev - 1)).toFixed(1)}
        changePeriod="vs ano anterior (%)"
        direction="positive-down"
        source="Ministerio de Traballo"
        sparklineData={acc_es.map(d => ({...d, y: d.incidencia_por_100k}))}
    />
    <KpiCard
        title="Poder de compra dos convenios"
        value={conv_hitos[0]?.indice_ult}
        formattedValue="{formatNumber(conv_hitos[0]?.indice_ult, 1)}"
        period="2008 = 100 · suba pactada descontado o IPC ata {conv_hitos[0]?.anio_ult}"
        direction="positive-up"
        source="Elaboración propia (Ministerio de Traballo, INE)"
        sparklineData={conv_indice.map(d => ({...d, y: d.indice_poder_compra}))}
    />
    <KpiCard
        title="Traballan desde casa"
        value={tiempo_ult[0]?.tele_es}
        formattedValue="{formatNumber(tiempo_ult[0]?.tele_es, 1)} %"
        period="dos ocupados, habitual ou ocasionalmente, {tiempo_ult[0]?.anio} · UE: {formatNumber(tiempo_ult[0]?.tele_ue, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={tiempo_kpi.map(d => ({...d, y: d.teletrabajo_total_pct}))}
    />
</Grid>

## Cantos accidentes de traballo hai?

En {acc_hitos[0]?.anio_ult} houbo {formatNumber(acc_hitos[0]?.incidencia_ult, 0)} accidentes con baixa en xornada por cada 100.000 traballadores, fronte a {formatNumber(acc_hitos[0]?.incidencia_2006, 0)} en 2006. En números absolutos foron {formatNumber(acc_hitos[0]?.accidentes_ult, 0)} accidentes con baixa e {formatNumber(acc_hitos[0]?.mortales_ult, 0)} mortes en xornada, ás que se suman {formatNumber(acc_hitos[0]?.itinere_ult, 0)} ao ir ou volver do traballo. A cifra do último ano é un avance e pode revisarse.

<LineChart
    data={acc_es}
    x=anio
    y=incidencia_por_100k
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="por 100.000 traballadores"
    title="Accidentes con baixa en xornada por 100.000 traballadores"
/>

A taxa de mortalidade pasou de {formatNumber(acc_hitos[0]?.mortales_100k_2006, 2)} mortes por 100.000 traballadores en 2006 a {formatNumber(acc_hitos[0]?.mortales_100k_ult, 2)} en {acc_hitos[0]?.anio_ult}. Desde 2018 o Ministerio non publica esta taxa: é un cálculo propio cos falecidos e a poboación afiliada que usa o propio Ministerio (ver a nota de método). En 2019 os autónomos pasaron a cotizar obrigatoriamente por accidente de traballo e a poboación de referencia medrou de golpe, o que rebaixa a taxa dese ano.

<LineChart
    data={mortales_tasa}
    x=anio
    y=valor
    series=serie
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="mortes por 100.000 traballadores"
    title="Accidentes mortais en xornada por 100.000 traballadores"
/>

<BarChart
    data={mortales_barras}
    x=anio_txt
    y=mortales
    series=lugar
    yFmt='#,##0'
    yAxisTitle="falecidos"
    title="Mortes en accidente de traballo (total; in itinere desde 2018)"
/>

## En que sectores é máis perigoso traballar?

Índice de risco de morrer no traballo de cada sector fronte ao total (100 = media), coa media dos tres últimos anos para que un ano solto non o distorsione. Elaboración propia a partir da Estatística de Accidentes de Traballo.

<DataTable data={sector_ult} rows=all>
    <Column id=sector title="Sector" />
    <Column id=incidencia_por_100k title="Accidentes con baixa por 100.000" fmt='#,##0' />
    <Column id=mortales_jornada title="Mortes en xornada" fmt='#,##0' />
    <Column id=mortales_por_100k_3a title="Mortes por 100.000 (media 3 anos)" fmt='0.00' />
    <Column id=indice_riesgo_mortal title="Risco de morrer (total = 100)" fmt='0' contentType=bar barColor="#fecaca" />
</DataTable>

<LineChart
    data={sector_serie}
    x=anio
    y=mortales_por_100k
    series=sector
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="mortes por 100.000 traballadores"
    title="Mortes en xornada por 100.000 traballadores, por sector"
/>

## Onde hai máis accidentes?

Índice de risco de morrer no traballo en {ccaa_ult[0]?.anio} (media de 3 anos; España = 100). Encabeza a lista {ccaa_ult[0]?.comunidad} con {formatNumber(ccaa_ult[0]?.indice_riesgo_mortal, 0)}. Este índice non corrixe a estrutura produtiva: onde pesan máis a construción, o campo ou a industria o risco medio é maior.

<DataTable data={ccaa_ult} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade" />
    <Column id=indice_riesgo_mortal title="Risco de morrer (España = 100)" fmt='0' contentType=bar barColor="#fecaca" />
    <Column id=mortales_por_100k_3a title="Mortes por 100.000 (media 3 anos)" fmt='0.00' />
    <Column id=mortales_jornada title="Mortes en xornada (último ano)" fmt='#,##0' />
    <Column id=incidencia_por_100k title="Accidentes con baixa por 100.000" fmt='#,##0' />
    <Column id=indice_incidencia title="Accidentes (España = 100)" fmt='0' />
</DataTable>

Accidentes con baixa en xornada por 100.000 traballadores en cada provincia, {prov_ult[0]?.anio}.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Traballo"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'incidencia_por_100k', title: 'Accidentes con baixa por 100.000', fmt: '#,##0'},
        {id: 'mortales_por_100k_3a', title: 'Mortes por 100.000 (media 3 anos)', fmt: '0.00'},
        {id: 'indice_riesgo_mortal', title: 'Risco de morrer (España = 100)', fmt: '0'}
    ]}
/>

<DataTable data={prov_ult} link=ruta rows=10 search=true showLinkCol=false>
    <Column id=provincia title="Provincia" />
    <Column id=indice_riesgo_mortal title="Risco de morrer (España = 100)" fmt='0' contentType=bar barColor="#fecaca" />
    <Column id=mortales_por_100k_3a title="Mortes por 100.000 (media 3 anos)" fmt='0.00' />
    <Column id=incidencia_por_100k title="Accidentes con baixa por 100.000" fmt='#,##0' />
    <Column id=accidentes_jornada title="Accidentes con baixa" fmt='#,##0' />
</DataTable>

## España fronte a Europa

Eurostat estandariza as taxas para que os sectores pesen igual en todos os países, porque un país con máis construción tería máis accidentes aínda que cada obra fose igual de segura. En {ue_es[0]?.anio} España tivo {formatNumber(ue_es[0]?.es, 2)} mortes por 100.000 traballadores, fronte a {formatNumber(ue_es[0]?.ue, 2)} de media na UE, e {formatNumber(ue_es[0]?.es_nm, 0)} accidentes non mortais con máis de tres días de baixa por 100.000, fronte a {formatNumber(ue_es[0]?.ue_nm, 0)}. Os países non declaran igual: onde o seguro de accidentes compensa máis, notifícanse máis accidentes leves.

<BarChart
    data={ue_ult}
    x=pais
    y=mortales_por_100k
    swapXY=true
    yFmt='0.00'
    title="Accidentes mortais por 100.000 traballadores na UE, {ue_es[0]?.anio} (taxa estandarizada)"
/>

<LineChart
    data={ue_serie}
    x=anio
    y=no_mortales_por_100k
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="por 100.000 traballadores"
    title="Accidentes non mortais con máis de 3 días de baixa por 100.000 traballadores (estandarizada)"
/>

## Enfermidades profesionais

Partes de enfermidade profesional comunicados á Seguridade Social. A maioría son trastornos musculares e de tendóns por movementos repetidos e posturas. Que haxa poucos partes non significa que haxa poucas enfermidades: moitas de orixe laboral trátanse como enfermidade común.

<BarChart
    data={ep_partes}
    x=anio_txt
    y=partes
    series=tipo
    yFmt='#,##0'
    yAxisTitle="partes comunicados"
    title="Enfermidades profesionais comunicadas, con e sen baixa"
/>

Partes por 100.000 traballadores en cada comunidade, {ep_ccaa[0]?.anio}. As diferenzas entre comunidades débense en parte ao que cada servizo de saúde deriva ás mutuas como enfermidade profesional.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Traballo (CEPROSS)"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'incidencia_por_100k', title: 'Partes por 100.000 traballadores', fmt: '#,##0'}
    ]}
/>

## Horas e teletraballo

Un ocupado en España traballou de media {formatNumber(tiempo_ult[0]?.horas_es, 1)} horas á semana en {tiempo_ult[0]?.anio}, fronte a {formatNumber(tiempo_ult[0]?.horas_ue, 1)} na UE e {formatNumber(tiempo_ult[0]?.horas_de, 1)} en Alemaña, onde hai máis emprego a tempo parcial. O {formatNumber(tiempo_ult[0]?.parcial_es, 1)} % de quen traballa a tempo parcial en España faino porque non atopa un emprego a xornada completa, fronte ao {formatNumber(tiempo_ult[0]?.parcial_ue, 1)} % na UE.

<LineChart
    data={tiempo}
    x=anio
    y=horas_semana
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="horas á semana"
    startingAtZero={false}
    title="Horas efectivas á semana no emprego principal (ocupados de 15 a 64 anos)"
/>

<LineChart
    data={tiempo}
    x=anio
    y=parcial_involuntaria_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% do emprego a tempo parcial"
    title="Tempo parcial involuntario: non atopan emprego a xornada completa"
/>

Traballa desde casa, habitual ou ocasionalmente, o {formatNumber(tiempo_ult[0]?.tele_es, 1)} % dos ocupados en España ({formatNumber(tiempo_ult[0]?.tele_hab_es, 1)} % de forma habitual), fronte ao {formatNumber(tiempo_ult[0]?.tele_ue, 1)} % na UE. En 2019 era o {formatNumber(tiempo_ult[0]?.tele_es_2019, 1)} %.

<LineChart
    data={tiempo}
    x=anio
    y=teletrabajo_total_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% dos ocupados"
    title="Ocupados que traballan desde casa, habitual ou ocasionalmente"
/>

Horas por traballador e mes segundo as empresas (INE): as pactadas en convenio ou contrato e as realmente traballadas, que descontan vacacións, festivos, baixas por enfermidade e outras ausencias.

<LineChart
    data={horas_es}
    x=anio
    y=horas
    series=tipo
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="horas por traballador e mes"
    startingAtZero={false}
    title="Horas pactadas e efectivas por traballador e mes"
/>

<DataTable data={horas_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Territorio" />
    <Column id=horas_pactadas_mes title="Pactadas ao mes" fmt='0.0' />
    <Column id=horas_efectivas_mes title="Efectivas ao mes" fmt='0.0' contentType=bar barColor="#bfdbfe" />
    <Column id=horas_no_trabajadas_mes title="Pagadas e non traballadas" fmt='0.0' />
    <Column id=horas_extra_mes title="Extraordinarias" fmt='0.00' />
</DataTable>

## Soben os convenios máis ca os prezos?

Os convenios colectivos fixan a suba salarial duns {formatNumber(conv_hitos[0]?.trabajadores_ult / 1e6, 1)} millóns de traballadores. Coa suba revisada e o IPC medio de cada ano, o poder de compra que garanten as táboas salariais de convenio estaba en {conv_hitos[0]?.anio_ult} en {formatNumber(conv_hitos[0]?.indice_ult, 1)} (2008 = 100). O peor ano desde 2008 foi {conv_hitos[0]?.anio_peor}, cando a suba quedou {formatNumber(-conv_hitos[0]?.ganancia_peor, 1)} puntos por baixo da inflación. Elaboración propia a partir da Estatística de Convenios Colectivos e o IPC.

<BarChart
    data={conv_barras}
    x=anio_txt
    y=variacion
    series=serie
    type=grouped
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    title="Suba salarial media dos convenios fronte á inflación"
/>

<LineChart
    data={conv_indice}
    x=anio
    y=indice_poder_compra
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="2008 = 100"
    startingAtZero={false}
    title="Poder de compra da suba de convenio, descontado o IPC (2008 = 100)"
/>

A xornada pactada en convenio pasou de {formatNumber(conv_hitos[0]?.jornada_ini, 0)} horas ao ano en {conv_hitos[0]?.anio_ini} a {formatNumber(conv_hitos[0]?.jornada_ult, 0)} en {conv_hitos[0]?.anio_conv}.

<LineChart
    data={conv}
    x=anio
    y=jornada_media_horas
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="horas ao ano"
    startingAtZero={false}
    title="Xornada media pactada en convenio (horas ao ano)"
/>

## Sindicatos e negociación colectiva

O {formatNumber(sind_es[0]?.afil_es, 1)} % dos asalariados españois estaba afiliado a un sindicato en {sind_es[0]?.anio_afil}, fronte ao {formatNumber(sind_es[0]?.afil_ocde, 1)} % de media na OCDE. Aínda así, os convenios cobren o {formatNumber(sind_es[0]?.cob_es, 1)} % dos asalariados, porque en España un convenio sectorial aplícase a todas as empresas e traballadores do seu ámbito, estean ou non afiliados.

<LineChart
    data={sindicatos}
    x=anio
    y=afiliacion_sindical_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% dos asalariados"
    title="Afiliación sindical (% dos asalariados)"
/>

<BarChart
    data={cobertura}
    x=pais
    y=cobertura_convenios_pct
    swapXY=true
    yFmt='0"%"'
    title="Asalariados cubertos por un convenio colectivo, último ano dispoñible (UE)"
/>

<p class="text-xs text-gray-500"><em>Aviso: base ICTWSS, elaborada pola OCDE co instituto académico AIAS.</em></p>

## Folgas

Días non traballados por folga por cada 1.000 traballadores, segundo a OIT: {formatNumber(huelgas_hitos[0]?.tasa_ult, 1)} en {huelgas_hitos[0]?.anio_tasa}, fronte a {formatNumber(huelgas_hitos[0]?.tasa_2000s, 0)} de media en 2001-2010. As folgas xerais disparan a serie nos anos en que as houbo.

<LineChart
    data={huelgas_oit}
    x=anio
    y=jornadas_por_1000_trabajadores
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="días por 1.000 traballadores"
    title="Días non traballados por folga por 1.000 traballadores"
/>

En {huelgas_hitos[0]?.anio_ult} rexistráronse {formatNumber(huelgas_hitos[0]?.huelgas_ult, 0)} folgas e {formatNumber(huelgas_hitos[0]?.jornadas_ult, 0)} xornadas non traballadas (avance). O máximo da serie desde 2001 é de {huelgas_hitos[0]?.anio_max_jornadas}, con {formatNumber(huelgas_hitos[0]?.jornadas_max / 1e6, 1)} millóns de xornadas.

<BarChart
    data={huelgas}
    x=anio_txt
    y=jornadas_no_trabajadas
    yFmt='#,##0'
    yAxisTitle="xornadas"
    title="Xornadas non traballadas por folga (total)"
/>

<DataTable data={huelgas} rows=10>
    <Column id=anio_txt title="Ano" />
    <Column id=huelgas title="Folgas" fmt='#,##0' />
    <Column id=participantes title="Participantes" fmt='#,##0' />
    <Column id=jornadas_no_trabajadas title="Xornadas non traballadas" fmt='#,##0' />
    <Column id=jornadas_por_1000_trabajadores title="Por 1.000 traballadores (OIT)" fmt='#,##0.0' />
</DataTable>

Os salarios están en [Salarios](/gl/economia/salarios); o emprego e o paro, en [Paro](/gl/economia/paro).

---

**Fontes e notas**

- Accidentes de traballo: [Ministerio de Traballo e Economía Social, Estatística de Accidentes de Traballo](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/EAT/welcome.htm), cadros ATR dos [anuarios de estatísticas](https://www.mites.gob.es/es/estadisticas/contenidos/anuario.htm) de 2014 a 2025 (o de 2025 é un avance). Cifras desde 2013 (in itinere desde 2018) e índices de incidencia desde 2006. Accidentes con baixa comunicados polo sistema Delt@, incluídos infartos e derrames no traballo; o índice de incidencia usa como poboación a afiliada coa continxencia de accidente de traballo cuberta.
- Elaboración propia: mortes por 100.000 traballadores desde 2018, índice de risco de morrer no traballo e poder de compra dos convenios. Método, fórmulas e limitacións en `docs/elaboracion-propia/condiciones.md`.
- Comparación europea: [Eurostat, hsw_n2_02](https://ec.europa.eu/eurostat/databrowser/view/hsw_n2_02/default/table) e [hsw_n2_01](https://ec.europa.eu/eurostat/databrowser/view/hsw_n2_01/default/table) (taxas estandarizadas, metodoloxía ESAW).
- Enfermidades profesionais: Ministerio de Traballo, cadros EPR dos anuarios, con datos de CEPROSS (Seguridade Social).
- Horas e teletraballo: Eurostat, Enquisa de Poboación Activa da UE, [lfsa_ewhan2](https://ec.europa.eu/eurostat/databrowser/view/lfsa_ewhan2/default/table), [lfsa_ehomp](https://ec.europa.eu/eurostat/databrowser/view/lfsa_ehomp/default/table) e [lfsa_eppgai](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eppgai/default/table); horas por traballador e comunidade, [INE, Enquisa Trimestral de Custo Laboral, táboa 6063](https://www.ine.es/jaxiT3/Tabla.htm?t=6063).
- Convenios: Ministerio de Traballo, [Estatística de Convenios Colectivos](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/CCT/welcome.htm), cadros CCT dos anuarios de 2002 a 2024 (convenios con efectos económicos no ano; o último ano é provisional e aumenta cando se rexistran máis convenios); IPC do INE.
- Sindicatos: [OCDE/AIAS, base ICTWSS](https://www.oecd.org/en/data/datasets/oecdaias-ictwss-database.html) (afiliación sindical e cobertura da negociación colectiva). <em>Aviso: base elaborada pola OCDE co instituto académico AIAS.</em>
- Folgas: Ministerio de Traballo, [Estatística de Folgas e Peches Patronais](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/HUE/welcome.htm), cadro HUE-1 dos anuarios de 2002 a 2025; taxa por 1.000 traballadores e comparación internacional, [OIT, ILOSTAT](https://ilostat.ilo.org/data/) (indicador STR_DAYS_ECO_RT). Os anuarios recentes advirten que non inclúen as folgas xerais.
