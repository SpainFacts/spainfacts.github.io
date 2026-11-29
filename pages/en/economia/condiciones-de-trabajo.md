---
title: Working conditions
description: "Workplace accidents and deaths per 100,000 workers, occupational diseases, hours, working from home, collective agreements against inflation, trade unions and strikes in Spain, by region and compared with Europe."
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

# 🦺 Working conditions

How many people are injured or killed at work, how many hours people work and from where, how much the wages agreed in collective agreements rise compared with prices, and how much people go on strike. Figures are given **per 100,000 workers** or per 1,000, so that years, sectors, regions and countries of different sizes can be compared.

<Grid cols=4>
    <KpiCard
        title="Deaths at work"
        value={acc_hitos[0]?.mortales_100k_ult}
        formattedValue="{formatNumber(acc_hitos[0]?.mortales_100k_ult, 2)} per 100,000"
        period="{formatNumber(acc_hitos[0]?.mortales_ult, 0)} deaths during working hours in {acc_hitos[0]?.anio_ult} (preliminary)"
        direction="positive-down"
        source="Ministry of Labour"
        sparklineData={acc_es.filter(d => d.mortales_por_100k != null).map(d => ({...d, y: d.mortales_por_100k}))}
    />
    <KpiCard
        title="Accidents with sick leave"
        value={acc_hitos[0]?.incidencia_ult}
        formattedValue="{formatNumber(acc_hitos[0]?.incidencia_ult, 0)} per 100,000"
        period="during working hours, {acc_hitos[0]?.anio_ult} · {formatNumber(acc_hitos[0]?.accidentes_ult, 0)} accidents"
        change={(100 * (acc_hitos[0]?.incidencia_ult / acc_hitos[0]?.incidencia_prev - 1)).toFixed(1)}
        changePeriod="vs previous year (%)"
        direction="positive-down"
        source="Ministry of Labour"
        sparklineData={acc_es.map(d => ({...d, y: d.incidencia_por_100k}))}
    />
    <KpiCard
        title="Purchasing power of collective agreements"
        value={conv_hitos[0]?.indice_ult}
        formattedValue="{formatNumber(conv_hitos[0]?.indice_ult, 1)}"
        period="2008 = 100 · agreed pay rise net of CPI up to {conv_hitos[0]?.anio_ult}"
        direction="positive-up"
        source="SpainFacts calculation (Ministry of Labour, INE)"
        sparklineData={conv_indice.map(d => ({...d, y: d.indice_poder_compra}))}
    />
    <KpiCard
        title="Work from home"
        value={tiempo_ult[0]?.tele_es}
        formattedValue="{formatNumber(tiempo_ult[0]?.tele_es, 1)} %"
        period="of the employed, usually or sometimes, {tiempo_ult[0]?.anio} · EU: {formatNumber(tiempo_ult[0]?.tele_ue, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={tiempo_kpi.map(d => ({...d, y: d.teletrabajo_total_pct}))}
    />
</Grid>

## How many workplace accidents are there?

In {acc_hitos[0]?.anio_ult} there were {formatNumber(acc_hitos[0]?.incidencia_ult, 0)} accidents with sick leave during working hours for every 100,000 workers, compared with {formatNumber(acc_hitos[0]?.incidencia_2006, 0)} in 2006. In absolute numbers there were {formatNumber(acc_hitos[0]?.accidentes_ult, 0)} accidents with sick leave and {formatNumber(acc_hitos[0]?.mortales_ult, 0)} deaths during working hours, plus {formatNumber(acc_hitos[0]?.itinere_ult, 0)} on the way to or from work. The latest year is a preliminary figure and may be revised.

<LineChart
    data={acc_es}
    x=anio
    y=incidencia_por_100k
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="per 100,000 workers"
    title="Accidents with sick leave during working hours per 100,000 workers"
/>

The death rate went from {formatNumber(acc_hitos[0]?.mortales_100k_2006, 2)} deaths per 100,000 workers in 2006 to {formatNumber(acc_hitos[0]?.mortales_100k_ult, 2)} in {acc_hitos[0]?.anio_ult}. Since 2018 the Ministry no longer publishes this rate: it is our own calculation using the deaths and the insured population that the Ministry itself uses (see the methodology note). In 2019 the self-employed began paying compulsory contributions for workplace accidents and the reference population jumped, which lowers that year's rate.

<LineChart
    data={mortales_tasa}
    x=anio
    y=valor
    series=serie
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="deaths per 100,000 workers"
    title="Fatal accidents during working hours per 100,000 workers"
/>

<BarChart
    data={mortales_barras}
    x=anio_txt
    y=mortales
    series=lugar
    yFmt='#,##0'
    yAxisTitle="deaths"
    title="Deaths in workplace accidents (total; commuting since 2018)"
/>

## Which sectors are the most dangerous?

Index of the risk of dying at work in each sector compared with the total (100 = average), using the average of the last three years so that a single year does not distort it. SpainFacts calculation based on the Workplace Accident Statistics.

<DataTable data={sector_ult} rows=all>
    <Column id=sector title="Sector" />
    <Column id=incidencia_por_100k title="Accidents with leave per 100,000" fmt='#,##0' />
    <Column id=mortales_jornada title="Deaths during working hours" fmt='#,##0' />
    <Column id=mortales_por_100k_3a title="Deaths per 100,000 (3-year average)" fmt='0.00' />
    <Column id=indice_riesgo_mortal title="Risk of dying (total = 100)" fmt='0' contentType=bar barColor="#fecaca" />
</DataTable>

<LineChart
    data={sector_serie}
    x=anio
    y=mortales_por_100k
    series=sector
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="deaths per 100,000 workers"
    title="Deaths during working hours per 100,000 workers, by sector"
/>

## Where are there more accidents?

Index of the risk of dying at work in {ccaa_ult[0]?.anio} (3-year average; Spain = 100). {ccaa_ult[0]?.comunidad} comes first with {formatNumber(ccaa_ult[0]?.indice_riesgo_mortal, 0)}. This index does not correct for the economic structure: where construction, farming or industry weigh more, the average risk is higher.

<DataTable data={ccaa_ult} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region" />
    <Column id=indice_riesgo_mortal title="Risk of dying (Spain = 100)" fmt='0' contentType=bar barColor="#fecaca" />
    <Column id=mortales_por_100k_3a title="Deaths per 100,000 (3-year average)" fmt='0.00' />
    <Column id=mortales_jornada title="Deaths during working hours (latest year)" fmt='#,##0' />
    <Column id=incidencia_por_100k title="Accidents with leave per 100,000" fmt='#,##0' />
    <Column id=indice_incidencia title="Accidents (Spain = 100)" fmt='0' />
</DataTable>

Accidents with sick leave during working hours per 100,000 workers in each province, {prov_ult[0]?.anio}.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry of Labour"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'incidencia_por_100k', title: 'Accidents with leave per 100,000', fmt: '#,##0'},
        {id: 'mortales_por_100k_3a', title: 'Deaths per 100,000 (3-year average)', fmt: '0.00'},
        {id: 'indice_riesgo_mortal', title: 'Risk of dying (Spain = 100)', fmt: '0'}
    ]}
/>

<DataTable data={prov_ult} link=ruta rows=10 search=true showLinkCol=false>
    <Column id=provincia title="Province" />
    <Column id=indice_riesgo_mortal title="Risk of dying (Spain = 100)" fmt='0' contentType=bar barColor="#fecaca" />
    <Column id=mortales_por_100k_3a title="Deaths per 100,000 (3-year average)" fmt='0.00' />
    <Column id=incidencia_por_100k title="Accidents with leave per 100,000" fmt='#,##0' />
    <Column id=accidentes_jornada title="Accidents with leave" fmt='#,##0' />
</DataTable>

## Spain compared with Europe

Eurostat standardises the rates so that sectors weigh the same in every country, because a country with more construction would have more accidents even if each building site were equally safe. In {ue_es[0]?.anio} Spain had {formatNumber(ue_es[0]?.es, 2)} deaths per 100,000 workers, against an EU average of {formatNumber(ue_es[0]?.ue, 2)}, and {formatNumber(ue_es[0]?.es_nm, 0)} non-fatal accidents with more than three days of leave per 100,000, against {formatNumber(ue_es[0]?.ue_nm, 0)}. Countries do not report in the same way: where accident insurance pays more, more minor accidents are reported.

<BarChart
    data={ue_ult}
    x=pais
    y=mortales_por_100k
    swapXY=true
    yFmt='0.00'
    title="Fatal accidents per 100,000 workers in the EU, {ue_es[0]?.anio} (standardised rate)"
/>

<LineChart
    data={ue_serie}
    x=anio
    y=no_mortales_por_100k
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="per 100,000 workers"
    title="Non-fatal accidents with more than 3 days of leave per 100,000 workers (standardised)"
/>

## Occupational diseases

Occupational disease reports filed with Social Security. Most are muscle and tendon disorders caused by repetitive movements and postures. Few reports do not mean few diseases: many work-related illnesses are treated as common illnesses.

<BarChart
    data={ep_partes}
    x=anio_txt
    y=partes
    series=tipo
    yFmt='#,##0'
    yAxisTitle="reports filed"
    title="Occupational diseases reported, with and without sick leave"
/>

Reports per 100,000 workers in each region, {ep_ccaa[0]?.anio}. The differences between regions are partly due to how much each health service refers to the mutual insurers as occupational disease.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry of Labour (CEPROSS)"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'incidencia_por_100k', title: 'Reports per 100,000 workers', fmt: '#,##0'}
    ]}
/>

## Hours and working from home

An employed person in Spain worked an average of {formatNumber(tiempo_ult[0]?.horas_es, 1)} hours a week in {tiempo_ult[0]?.anio}, against {formatNumber(tiempo_ult[0]?.horas_ue, 1)} in the EU and {formatNumber(tiempo_ult[0]?.horas_de, 1)} in Germany, where there is more part-time work. {formatNumber(tiempo_ult[0]?.parcial_es, 1)} % of part-time workers in Spain work part time because they cannot find a full-time job, against {formatNumber(tiempo_ult[0]?.parcial_ue, 1)} % in the EU.

<LineChart
    data={tiempo}
    x=anio
    y=horas_semana
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="hours per week"
    startingAtZero={false}
    title="Actual weekly hours in the main job (employed aged 15 to 64)"
/>

<LineChart
    data={tiempo}
    x=anio
    y=parcial_involuntaria_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of part-time employment"
    title="Involuntary part-time: cannot find a full-time job"
/>

{formatNumber(tiempo_ult[0]?.tele_es, 1)} % of the employed in Spain work from home, usually or sometimes ({formatNumber(tiempo_ult[0]?.tele_hab_es, 1)} % usually), against {formatNumber(tiempo_ult[0]?.tele_ue, 1)} % in the EU. In 2019 it was {formatNumber(tiempo_ult[0]?.tele_es_2019, 1)} %.

<LineChart
    data={tiempo}
    x=anio
    y=teletrabajo_total_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of the employed"
    title="Employed people working from home, usually or sometimes"
/>

Hours per worker and month as reported by employers (INE): those agreed in the collective agreement or contract and those actually worked, which exclude holidays, public holidays, sick leave and other absences.

<LineChart
    data={horas_es}
    x=anio
    y=horas
    series=tipo
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="hours per worker per month"
    startingAtZero={false}
    title="Agreed and actual hours per worker per month"
/>

<DataTable data={horas_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Territory" />
    <Column id=horas_pactadas_mes title="Agreed per month" fmt='0.0' />
    <Column id=horas_efectivas_mes title="Actual per month" fmt='0.0' contentType=bar barColor="#bfdbfe" />
    <Column id=horas_no_trabajadas_mes title="Paid but not worked" fmt='0.0' />
    <Column id=horas_extra_mes title="Overtime" fmt='0.00' />
</DataTable>

## Do collective agreements rise faster than prices?

Collective agreements set the pay rise of some {formatNumber(conv_hitos[0]?.trabajadores_ult / 1e6, 1)} million workers. Using the revised rise and the average CPI of each year, the purchasing power guaranteed by agreement pay scales stood at {formatNumber(conv_hitos[0]?.indice_ult, 1)} in {conv_hitos[0]?.anio_ult} (2008 = 100). The worst year since 2008 was {conv_hitos[0]?.anio_peor}, when the rise fell {formatNumber(-conv_hitos[0]?.ganancia_peor, 1)} points short of inflation. SpainFacts calculation based on the Collective Agreements Statistics and the CPI.

<BarChart
    data={conv_barras}
    x=anio_txt
    y=variacion
    series=serie
    type=grouped
    yFmt='0.0"%"'
    yAxisTitle="% per year"
    title="Average pay rise in collective agreements compared with inflation"
/>

<LineChart
    data={conv_indice}
    x=anio
    y=indice_poder_compra
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="2008 = 100"
    startingAtZero={false}
    title="Purchasing power of collective agreement pay rises, net of CPI (2008 = 100)"
/>

Working time agreed in collective agreements went from {formatNumber(conv_hitos[0]?.jornada_ini, 0)} hours a year in {conv_hitos[0]?.anio_ini} to {formatNumber(conv_hitos[0]?.jornada_ult, 0)} in {conv_hitos[0]?.anio_conv}.

<LineChart
    data={conv}
    x=anio
    y=jornada_media_horas
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="hours per year"
    startingAtZero={false}
    title="Average working time agreed in collective agreements (hours per year)"
/>

## Trade unions and collective bargaining

{formatNumber(sind_es[0]?.afil_es, 1)} % of Spanish employees belonged to a trade union in {sind_es[0]?.anio_afil}, against an OECD average of {formatNumber(sind_es[0]?.afil_ocde, 1)} %. Even so, collective agreements cover {formatNumber(sind_es[0]?.cob_es, 1)} % of employees, because in Spain a sector agreement applies to every company and worker in its scope, whether union members or not.

<LineChart
    data={sindicatos}
    x=anio
    y=afiliacion_sindical_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of employees"
    title="Trade union density (% of employees)"
/>

<BarChart
    data={cobertura}
    x=pais
    y=cobertura_convenios_pct
    swapXY=true
    yFmt='0"%"'
    title="Employees covered by a collective agreement, latest year available (EU)"
/>

<p class="text-xs text-gray-500"><em>Caveat: ICTWSS database, compiled by the OECD with the AIAS academic institute.</em></p>

## Strikes

Days not worked because of strikes per 1,000 workers, according to the ILO: {formatNumber(huelgas_hitos[0]?.tasa_ult, 1)} in {huelgas_hitos[0]?.anio_tasa}, against an average of {formatNumber(huelgas_hitos[0]?.tasa_2000s, 0)} in 2001-2010. General strikes push the series up in the years when they took place.

<LineChart
    data={huelgas_oit}
    x=anio
    y=jornadas_por_1000_trabajadores
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="days per 1,000 workers"
    title="Days not worked because of strikes per 1,000 workers"
/>

In {huelgas_hitos[0]?.anio_ult} there were {formatNumber(huelgas_hitos[0]?.huelgas_ult, 0)} strikes and {formatNumber(huelgas_hitos[0]?.jornadas_ult, 0)} working days lost (preliminary). The peak of the series since 2001 was in {huelgas_hitos[0]?.anio_max_jornadas}, with {formatNumber(huelgas_hitos[0]?.jornadas_max / 1e6, 1)} million days.

<BarChart
    data={huelgas}
    x=anio_txt
    y=jornadas_no_trabajadas
    yFmt='#,##0'
    yAxisTitle="days"
    title="Working days lost to strikes (total)"
/>

<DataTable data={huelgas} rows=10>
    <Column id=anio_txt title="Year" />
    <Column id=huelgas title="Strikes" fmt='#,##0' />
    <Column id=participantes title="Participants" fmt='#,##0' />
    <Column id=jornadas_no_trabajadas title="Days not worked" fmt='#,##0' />
    <Column id=jornadas_por_1000_trabajadores title="Per 1,000 workers (ILO)" fmt='#,##0.0' />
</DataTable>

Wages are in [Wages](/en/economia/salarios); employment and unemployment, in [Unemployment](/en/economia/paro).

---

**Sources and notes**

- Workplace accidents: [Ministry of Labour and Social Economy, Workplace Accident Statistics](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/EAT/welcome.htm), ATR tables of the [statistical yearbooks](https://www.mites.gob.es/es/estadisticas/contenidos/anuario.htm) from 2014 to 2025 (2025 is preliminary). Counts since 2013 (commuting since 2018) and incidence rates since 2006. Accidents with sick leave reported through the Delt@ system, including heart attacks and strokes at work; the incidence rate uses as population the workers insured against workplace accidents.
- SpainFacts calculations: deaths per 100,000 workers since 2018, risk of dying at work index and purchasing power of collective agreements. Method, formulas and limitations in `docs/elaboracion-propia/condiciones.md`.
- European comparison: [Eurostat, hsw_n2_02](https://ec.europa.eu/eurostat/databrowser/view/hsw_n2_02/default/table) and [hsw_n2_01](https://ec.europa.eu/eurostat/databrowser/view/hsw_n2_01/default/table) (standardised rates, ESAW methodology).
- Occupational diseases: Ministry of Labour, EPR tables of the yearbooks, with CEPROSS data (Social Security).
- Hours and working from home: Eurostat, EU Labour Force Survey, [lfsa_ewhan2](https://ec.europa.eu/eurostat/databrowser/view/lfsa_ewhan2/default/table), [lfsa_ehomp](https://ec.europa.eu/eurostat/databrowser/view/lfsa_ehomp/default/table) and [lfsa_eppgai](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eppgai/default/table); hours per worker by region, [INE, Quarterly Labour Cost Survey, table 6063](https://www.ine.es/jaxiT3/Tabla.htm?t=6063).
- Collective agreements: Ministry of Labour, [Collective Agreements Statistics](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/CCT/welcome.htm), CCT tables of the yearbooks from 2002 to 2024 (agreements with economic effects in the year; the latest year is provisional and grows as more agreements are registered); CPI from INE.
- Trade unions: [OECD/AIAS, ICTWSS database](https://www.oecd.org/en/data/datasets/oecdaias-ictwss-database.html) (union density and collective bargaining coverage). <em>Caveat: database compiled by the OECD with the AIAS academic institute.</em>
- Strikes: Ministry of Labour, [Strikes and Lockouts Statistics](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/HUE/welcome.htm), table HUE-1 of the yearbooks from 2002 to 2025; rate per 1,000 workers and international comparison, [ILO, ILOSTAT](https://ilostat.ilo.org/data/) (indicator STR_DAYS_ECO_RT). Recent yearbooks state that general strikes are not included.
