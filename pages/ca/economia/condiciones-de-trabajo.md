---
title: Condicions de treball
description: "Accidents de treball i morts per 100.000 treballadors, malalties professionals, hores, teletreball, convenis col·lectius davant la inflació, sindicats i vagues a Espanya, per comunitat i davant d'Europa."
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

# 🦺 Condicions de treball

Quantes persones es lesionen o moren treballant, quantes hores es treballen i des d'on, quant pugen els salaris que es pacten als convenis davant dels preus, i quant es fa vaga. Les xifres van **per 100.000 treballadors** o per 1.000, per comparar anys, sectors, comunitats i països de mida diferent.

<Grid cols=4>
    <KpiCard
        title="Morts a la feina"
        value={acc_hitos[0]?.mortales_100k_ult}
        formattedValue="{formatNumber(acc_hitos[0]?.mortales_100k_ult, 2)} per 100.000"
        period="{formatNumber(acc_hitos[0]?.mortales_ult, 0)} morts en jornada el {acc_hitos[0]?.anio_ult} (avançament)"
        direction="positive-down"
        source="Ministeri de Treball"
        sparklineData={acc_es.filter(d => d.mortales_por_100k != null).map(d => ({...d, y: d.mortales_por_100k}))}
    />
    <KpiCard
        title="Accidents amb baixa"
        value={acc_hitos[0]?.incidencia_ult}
        formattedValue="{formatNumber(acc_hitos[0]?.incidencia_ult, 0)} per 100.000"
        period="en jornada, {acc_hitos[0]?.anio_ult} · {formatNumber(acc_hitos[0]?.accidentes_ult, 0)} accidents"
        change={(100 * (acc_hitos[0]?.incidencia_ult / acc_hitos[0]?.incidencia_prev - 1)).toFixed(1)}
        changePeriod="vs any anterior (%)"
        direction="positive-down"
        source="Ministeri de Treball"
        sparklineData={acc_es.map(d => ({...d, y: d.incidencia_por_100k}))}
    />
    <KpiCard
        title="Poder de compra dels convenis"
        value={conv_hitos[0]?.indice_ult}
        formattedValue="{formatNumber(conv_hitos[0]?.indice_ult, 1)}"
        period="2008 = 100 · pujada pactada descomptat l'IPC fins al {conv_hitos[0]?.anio_ult}"
        direction="positive-up"
        source="Elaboració pròpia (Ministeri de Treball, INE)"
        sparklineData={conv_indice.map(d => ({...d, y: d.indice_poder_compra}))}
    />
    <KpiCard
        title="Treballen des de casa"
        value={tiempo_ult[0]?.tele_es}
        formattedValue="{formatNumber(tiempo_ult[0]?.tele_es, 1)} %"
        period="dels ocupats, habitualment o ocasionalment, {tiempo_ult[0]?.anio} · UE: {formatNumber(tiempo_ult[0]?.tele_ue, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={tiempo_kpi.map(d => ({...d, y: d.teletrabajo_total_pct}))}
    />
</Grid>

## Quants accidents de treball hi ha?

El {acc_hitos[0]?.anio_ult} hi va haver {formatNumber(acc_hitos[0]?.incidencia_ult, 0)} accidents amb baixa en jornada per cada 100.000 treballadors, davant de {formatNumber(acc_hitos[0]?.incidencia_2006, 0)} el 2006. En nombres absoluts van ser {formatNumber(acc_hitos[0]?.accidentes_ult, 0)} accidents amb baixa i {formatNumber(acc_hitos[0]?.mortales_ult, 0)} morts en jornada, a les quals se sumen {formatNumber(acc_hitos[0]?.itinere_ult, 0)} en anar a la feina o en tornar-ne. La xifra de l'últim any és un avançament i es pot revisar.

<LineChart
    data={acc_es}
    x=anio
    y=incidencia_por_100k
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="per 100.000 treballadors"
    title="Accidents amb baixa en jornada per 100.000 treballadors"
/>

La taxa de mortalitat va passar de {formatNumber(acc_hitos[0]?.mortales_100k_2006, 2)} morts per 100.000 treballadors el 2006 a {formatNumber(acc_hitos[0]?.mortales_100k_ult, 2)} el {acc_hitos[0]?.anio_ult}. Des del 2018 el Ministeri no publica aquesta taxa: és un càlcul propi amb els morts i la població afiliada que fa servir el mateix Ministeri (vegeu la nota de mètode). El 2019 els autònoms van passar a cotitzar obligatòriament per accident de treball i la població de referència va créixer de cop, cosa que rebaixa la taxa d'aquell any.

<LineChart
    data={mortales_tasa}
    x=anio
    y=valor
    series=serie
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="morts per 100.000 treballadors"
    title="Accidents mortals en jornada per 100.000 treballadors"
/>

<BarChart
    data={mortales_barras}
    x=anio_txt
    y=mortales
    series=lugar
    yFmt='#,##0'
    yAxisTitle="morts"
    title="Morts en accident de treball (total; in itinere des del 2018)"
/>

## En quins sectors és més perillós treballar?

Índex de risc de morir a la feina de cada sector davant del total (100 = mitjana), amb la mitjana dels tres últims anys perquè un any solt no el distorsioni. Elaboració pròpia a partir de l'Estadística d'Accidents de Treball.

<DataTable data={sector_ult} rows=all>
    <Column id=sector title="Sector" />
    <Column id=incidencia_por_100k title="Accidents amb baixa per 100.000" fmt='#,##0' />
    <Column id=mortales_jornada title="Morts en jornada" fmt='#,##0' />
    <Column id=mortales_por_100k_3a title="Morts per 100.000 (mitjana 3 anys)" fmt='0.00' />
    <Column id=indice_riesgo_mortal title="Risc de morir (total = 100)" fmt='0' contentType=bar barColor="#fecaca" />
</DataTable>

<LineChart
    data={sector_serie}
    x=anio
    y=mortales_por_100k
    series=sector
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="morts per 100.000 treballadors"
    title="Morts en jornada per 100.000 treballadors, per sector"
/>

## On hi ha més accidents?

Índex de risc de morir a la feina el {ccaa_ult[0]?.anio} (mitjana de 3 anys; Espanya = 100). Encapçala la llista {ccaa_ult[0]?.comunidad} amb {formatNumber(ccaa_ult[0]?.indice_riesgo_mortal, 0)}. Aquest índex no corregeix l'estructura productiva: on pesen més la construcció, el camp o la indústria el risc mitjà és més alt.

<DataTable data={ccaa_ult} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat" />
    <Column id=indice_riesgo_mortal title="Risc de morir (Espanya = 100)" fmt='0' contentType=bar barColor="#fecaca" />
    <Column id=mortales_por_100k_3a title="Morts per 100.000 (mitjana 3 anys)" fmt='0.00' />
    <Column id=mortales_jornada title="Morts en jornada (últim any)" fmt='#,##0' />
    <Column id=incidencia_por_100k title="Accidents amb baixa per 100.000" fmt='#,##0' />
    <Column id=indice_incidencia title="Accidents (Espanya = 100)" fmt='0' />
</DataTable>

Accidents amb baixa en jornada per 100.000 treballadors a cada província, {prov_ult[0]?.anio}.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri de Treball"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'incidencia_por_100k', title: 'Accidents amb baixa per 100.000', fmt: '#,##0'},
        {id: 'mortales_por_100k_3a', title: 'Morts per 100.000 (mitjana 3 anys)', fmt: '0.00'},
        {id: 'indice_riesgo_mortal', title: 'Risc de morir (Espanya = 100)', fmt: '0'}
    ]}
/>

<DataTable data={prov_ult} link=ruta rows=10 search=true showLinkCol=false>
    <Column id=provincia title="Província" />
    <Column id=indice_riesgo_mortal title="Risc de morir (Espanya = 100)" fmt='0' contentType=bar barColor="#fecaca" />
    <Column id=mortales_por_100k_3a title="Morts per 100.000 (mitjana 3 anys)" fmt='0.00' />
    <Column id=incidencia_por_100k title="Accidents amb baixa per 100.000" fmt='#,##0' />
    <Column id=accidentes_jornada title="Accidents amb baixa" fmt='#,##0' />
</DataTable>

## Espanya davant d'Europa

Eurostat estandarditza les taxes perquè els sectors pesin igual a tots els països, perquè un país amb més construcció tindria més accidents encara que cada obra fos igual de segura. El {ue_es[0]?.anio} Espanya va tenir {formatNumber(ue_es[0]?.es, 2)} morts per 100.000 treballadors, davant de {formatNumber(ue_es[0]?.ue, 2)} de mitjana a la UE, i {formatNumber(ue_es[0]?.es_nm, 0)} accidents no mortals amb més de tres dies de baixa per 100.000, davant de {formatNumber(ue_es[0]?.ue_nm, 0)}. Els països no declaren igual: on l'assegurança d'accidents compensa més, es notifiquen més accidents lleus.

<BarChart
    data={ue_ult}
    x=pais
    y=mortales_por_100k
    swapXY=true
    yFmt='0.00'
    title="Accidents mortals per 100.000 treballadors a la UE, {ue_es[0]?.anio} (taxa estandarditzada)"
/>

<LineChart
    data={ue_serie}
    x=anio
    y=no_mortales_por_100k
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="per 100.000 treballadors"
    title="Accidents no mortals amb més de 3 dies de baixa per 100.000 treballadors (estandarditzada)"
/>

## Malalties professionals

Comunicats de malaltia professional enviats a la Seguretat Social. La majoria són trastorns musculars i de tendons per moviments repetits i postures. Que hi hagi pocs comunicats no vol dir que hi hagi poques malalties: moltes d'origen laboral es tracten com a malaltia comuna.

<BarChart
    data={ep_partes}
    x=anio_txt
    y=partes
    series=tipo
    yFmt='#,##0'
    yAxisTitle="comunicats"
    title="Malalties professionals comunicades, amb baixa i sense"
/>

Comunicats per 100.000 treballadors a cada comunitat, {ep_ccaa[0]?.anio}. Les diferències entre comunitats es deuen en part a allò que cada servei de salut deriva a les mútues com a malaltia professional.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri de Treball (CEPROSS)"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'incidencia_por_100k', title: 'Comunicats per 100.000 treballadors', fmt: '#,##0'}
    ]}
/>

## Hores i teletreball

Un ocupat a Espanya va treballar de mitjana {formatNumber(tiempo_ult[0]?.horas_es, 1)} hores a la setmana el {tiempo_ult[0]?.anio}, davant de {formatNumber(tiempo_ult[0]?.horas_ue, 1)} a la UE i {formatNumber(tiempo_ult[0]?.horas_de, 1)} a Alemanya, on hi ha més ocupació a temps parcial. El {formatNumber(tiempo_ult[0]?.parcial_es, 1)} % dels qui treballen a temps parcial a Espanya ho fan perquè no troben una feina a jornada completa, davant del {formatNumber(tiempo_ult[0]?.parcial_ue, 1)} % a la UE.

<LineChart
    data={tiempo}
    x=anio
    y=horas_semana
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="hores a la setmana"
    startingAtZero={false}
    title="Hores efectives a la setmana a la feina principal (ocupats de 15 a 64 anys)"
/>

<LineChart
    data={tiempo}
    x=anio
    y=parcial_involuntaria_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de l'ocupació a temps parcial"
    title="Temps parcial involuntari: no troben feina a jornada completa"
/>

Treballa des de casa, habitualment o ocasionalment, el {formatNumber(tiempo_ult[0]?.tele_es, 1)} % dels ocupats a Espanya ({formatNumber(tiempo_ult[0]?.tele_hab_es, 1)} % de manera habitual), davant del {formatNumber(tiempo_ult[0]?.tele_ue, 1)} % a la UE. El 2019 era el {formatNumber(tiempo_ult[0]?.tele_es_2019, 1)} %.

<LineChart
    data={tiempo}
    x=anio
    y=teletrabajo_total_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% dels ocupats"
    title="Ocupats que treballen des de casa, habitualment o ocasionalment"
/>

Hores per treballador i mes segons les empreses (INE): les pactades en conveni o contracte i les realment treballades, que descompten vacances, festius, baixes per malaltia i altres absències.

<LineChart
    data={horas_es}
    x=anio
    y=horas
    series=tipo
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="hores per treballador i mes"
    startingAtZero={false}
    title="Hores pactades i efectives per treballador i mes"
/>

<DataTable data={horas_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Territori" />
    <Column id=horas_pactadas_mes title="Pactades al mes" fmt='0.0' />
    <Column id=horas_efectivas_mes title="Efectives al mes" fmt='0.0' contentType=bar barColor="#bfdbfe" />
    <Column id=horas_no_trabajadas_mes title="Pagades i no treballades" fmt='0.0' />
    <Column id=horas_extra_mes title="Extraordinàries" fmt='0.00' />
</DataTable>

## Pugen els convenis més que els preus?

Els convenis col·lectius fixen la pujada salarial d'uns {formatNumber(conv_hitos[0]?.trabajadores_ult / 1e6, 1)} milions de treballadors. Amb la pujada revisada i l'IPC mitjà de cada any, el poder de compra que garanteixen les taules salarials de conveni era el {conv_hitos[0]?.anio_ult} de {formatNumber(conv_hitos[0]?.indice_ult, 1)} (2008 = 100). El pitjor any des del 2008 va ser el {conv_hitos[0]?.anio_peor}, quan la pujada va quedar {formatNumber(-conv_hitos[0]?.ganancia_peor, 1)} punts per sota de la inflació. Elaboració pròpia a partir de l'Estadística de Convenis Col·lectius i l'IPC.

<BarChart
    data={conv_barras}
    x=anio_txt
    y=variacion
    series=serie
    type=grouped
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    title="Pujada salarial mitjana dels convenis davant de la inflació"
/>

<LineChart
    data={conv_indice}
    x=anio
    y=indice_poder_compra
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="2008 = 100"
    startingAtZero={false}
    title="Poder de compra de la pujada de conveni, descomptat l'IPC (2008 = 100)"
/>

La jornada pactada en conveni va passar de {formatNumber(conv_hitos[0]?.jornada_ini, 0)} hores l'any el {conv_hitos[0]?.anio_ini} a {formatNumber(conv_hitos[0]?.jornada_ult, 0)} el {conv_hitos[0]?.anio_conv}.

<LineChart
    data={conv}
    x=anio
    y=jornada_media_horas
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="hores l'any"
    startingAtZero={false}
    title="Jornada mitjana pactada en conveni (hores l'any)"
/>

## Sindicats i negociació col·lectiva

El {formatNumber(sind_es[0]?.afil_es, 1)} % dels assalariats espanyols estava afiliat a un sindicat el {sind_es[0]?.anio_afil}, davant del {formatNumber(sind_es[0]?.afil_ocde, 1)} % de mitjana a l'OCDE. Tot i així, els convenis cobreixen el {formatNumber(sind_es[0]?.cob_es, 1)} % dels assalariats, perquè a Espanya un conveni sectorial s'aplica a totes les empreses i treballadors del seu àmbit, tant si hi estan afiliats com si no.

<LineChart
    data={sindicatos}
    x=anio
    y=afiliacion_sindical_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% dels assalariats"
    title="Afiliació sindical (% dels assalariats)"
/>

<BarChart
    data={cobertura}
    x=pais
    y=cobertura_convenios_pct
    swapXY=true
    yFmt='0"%"'
    title="Assalariats coberts per un conveni col·lectiu, últim any disponible (UE)"
/>

<p class="text-xs text-gray-500"><em>Avís: base ICTWSS, elaborada per l'OCDE amb l'institut acadèmic AIAS.</em></p>

## Vagues

Dies no treballats per vaga per cada 1.000 treballadors, segons l'OIT: {formatNumber(huelgas_hitos[0]?.tasa_ult, 1)} el {huelgas_hitos[0]?.anio_tasa}, davant de {formatNumber(huelgas_hitos[0]?.tasa_2000s, 0)} de mitjana el 2001-2010. Les vagues generals disparen la sèrie els anys en què n'hi va haver.

<LineChart
    data={huelgas_oit}
    x=anio
    y=jornadas_por_1000_trabajadores
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="dies per 1.000 treballadors"
    title="Dies no treballats per vaga per 1.000 treballadors"
/>

El {huelgas_hitos[0]?.anio_ult} es van registrar {formatNumber(huelgas_hitos[0]?.huelgas_ult, 0)} vagues i {formatNumber(huelgas_hitos[0]?.jornadas_ult, 0)} jornades no treballades (avançament). El màxim de la sèrie des del 2001 és del {huelgas_hitos[0]?.anio_max_jornadas}, amb {formatNumber(huelgas_hitos[0]?.jornadas_max / 1e6, 1)} milions de jornades.

<BarChart
    data={huelgas}
    x=anio_txt
    y=jornadas_no_trabajadas
    yFmt='#,##0'
    yAxisTitle="jornades"
    title="Jornades no treballades per vaga (total)"
/>

<DataTable data={huelgas} rows=10>
    <Column id=anio_txt title="Any" />
    <Column id=huelgas title="Vagues" fmt='#,##0' />
    <Column id=participantes title="Participants" fmt='#,##0' />
    <Column id=jornadas_no_trabajadas title="Jornades no treballades" fmt='#,##0' />
    <Column id=jornadas_por_1000_trabajadores title="Per 1.000 treballadors (OIT)" fmt='#,##0.0' />
</DataTable>

Els salaris són a [Salaris](/ca/economia/salarios); l'ocupació i l'atur, a [Atur](/ca/economia/paro).

---

**Fonts i notes**

- Accidents de treball: [Ministeri de Treball i Economia Social, Estadística d'Accidents de Treball](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/EAT/welcome.htm), quadres ATR dels [anuaris d'estadístiques](https://www.mites.gob.es/es/estadisticas/contenidos/anuario.htm) del 2014 al 2025 (el del 2025 és un avançament). Xifres des del 2013 (in itinere des del 2018) i índexs d'incidència des del 2006. Accidents amb baixa comunicats pel sistema Delt@, inclosos infarts i vessaments a la feina; l'índex d'incidència fa servir com a població l'afiliada amb la contingència d'accident de treball coberta.
- Elaboració pròpia: morts per 100.000 treballadors des del 2018, índex de risc de morir a la feina i poder de compra dels convenis. Mètode, fórmules i limitacions a `docs/elaboracion-propia/condiciones.md`.
- Comparació europea: [Eurostat, hsw_n2_02](https://ec.europa.eu/eurostat/databrowser/view/hsw_n2_02/default/table) i [hsw_n2_01](https://ec.europa.eu/eurostat/databrowser/view/hsw_n2_01/default/table) (taxes estandarditzades, metodologia ESAW).
- Malalties professionals: Ministeri de Treball, quadres EPR dels anuaris, amb dades de CEPROSS (Seguretat Social).
- Hores i teletreball: Eurostat, Enquesta de Població Activa de la UE, [lfsa_ewhan2](https://ec.europa.eu/eurostat/databrowser/view/lfsa_ewhan2/default/table), [lfsa_ehomp](https://ec.europa.eu/eurostat/databrowser/view/lfsa_ehomp/default/table) i [lfsa_eppgai](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eppgai/default/table); hores per treballador i comunitat, [INE, Enquesta Trimestral de Cost Laboral, taula 6063](https://www.ine.es/jaxiT3/Tabla.htm?t=6063).
- Convenis: Ministeri de Treball, [Estadística de Convenis Col·lectius](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/CCT/welcome.htm), quadres CCT dels anuaris del 2002 al 2024 (convenis amb efectes econòmics a l'any; l'últim any és provisional i augmenta quan es registren més convenis); IPC de l'INE.
- Sindicats: [OCDE/AIAS, base ICTWSS](https://www.oecd.org/en/data/datasets/oecdaias-ictwss-database.html) (afiliació sindical i cobertura de la negociació col·lectiva). <em>Avís: base elaborada per l'OCDE amb l'institut acadèmic AIAS.</em>
- Vagues: Ministeri de Treball, [Estadística de Vagues i Tancaments Patronals](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/HUE/welcome.htm), quadre HUE-1 dels anuaris del 2002 al 2025; taxa per 1.000 treballadors i comparació internacional, [OIT, ILOSTAT](https://ilostat.ilo.org/data/) (indicador STR_DAYS_ECO_RT). Els anuaris recents adverteixen que no inclouen les vagues generals.
