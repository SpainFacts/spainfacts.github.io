---
title: Lan-baldintzak
description: "Lan-istripuak eta heriotzak 100.000 langileko, lanbide-gaixotasunak, orduak, telelana, hitzarmen kolektiboak inflazioaren aldean, sindikatuak eta grebak Espainian, erkidegoka eta Europaren aldean."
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

# 🦺 Lan-baldintzak

Zenbat pertsona lesionatzen edo hiltzen diren lanean, zenbat ordu lan egiten den eta nondik, zenbat igotzen diren hitzarmenetan itundutako soldatak prezioen aldean, eta zenbat greba egiten den. Zifrak **100.000 langileko** edo 1.000ko ematen dira, tamaina desberdineko urteak, sektoreak, erkidegoak eta herrialdeak alderatzeko.

<Grid cols=4>
    <KpiCard
        title="Heriotzak lanean"
        value={acc_hitos[0]?.mortales_100k_ult}
        formattedValue="{formatNumber(acc_hitos[0]?.mortales_100k_ult, 2)} 100.000ko"
        period="{formatNumber(acc_hitos[0]?.mortales_ult, 0)} hildako lanaldian, {acc_hitos[0]?.anio_ult} (aurrerapena)"
        direction="positive-down"
        source="Lan Ministerioa"
        sparklineData={acc_es.filter(d => d.mortales_por_100k != null).map(d => ({...d, y: d.mortales_por_100k}))}
    />
    <KpiCard
        title="Bajadun istripuak"
        value={acc_hitos[0]?.incidencia_ult}
        formattedValue="{formatNumber(acc_hitos[0]?.incidencia_ult, 0)} 100.000ko"
        period="lanaldian, {acc_hitos[0]?.anio_ult} · {formatNumber(acc_hitos[0]?.accidentes_ult, 0)} istripu"
        change={(100 * (acc_hitos[0]?.incidencia_ult / acc_hitos[0]?.incidencia_prev - 1)).toFixed(1)}
        changePeriod="aurreko urtearen aldean (%)"
        direction="positive-down"
        source="Lan Ministerioa"
        sparklineData={acc_es.map(d => ({...d, y: d.incidencia_por_100k}))}
    />
    <KpiCard
        title="Hitzarmenen erosahalmena"
        value={conv_hitos[0]?.indice_ult}
        formattedValue="{formatNumber(conv_hitos[0]?.indice_ult, 1)}"
        period="2008 = 100 · itundutako igoera, KPIa kenduta, {conv_hitos[0]?.anio_ult} arte"
        direction="positive-up"
        source="Lanketa propioa (Lan Ministerioa, INE)"
        sparklineData={conv_indice.map(d => ({...d, y: d.indice_poder_compra}))}
    />
    <KpiCard
        title="Etxetik lan egiten dute"
        value={tiempo_ult[0]?.tele_es}
        formattedValue="{formatNumber(tiempo_ult[0]?.tele_es, 1)} %"
        period="landunen artean, ohiz edo noizean behin, {tiempo_ult[0]?.anio} · EB: {formatNumber(tiempo_ult[0]?.tele_ue, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={tiempo_kpi.map(d => ({...d, y: d.teletrabajo_total_pct}))}
    />
</Grid>

## Zenbat lan-istripu daude?

{acc_hitos[0]?.anio_ult} urtean {formatNumber(acc_hitos[0]?.incidencia_ult, 0)} bajadun istripu izan ziren lanaldian 100.000 langileko, 2006an {formatNumber(acc_hitos[0]?.incidencia_2006, 0)} izan zirenean. Zenbaki absolututan, {formatNumber(acc_hitos[0]?.accidentes_ult, 0)} bajadun istripu eta {formatNumber(acc_hitos[0]?.mortales_ult, 0)} heriotza izan ziren lanaldian, eta horiei lanera joan edo itzultzean izandako {formatNumber(acc_hitos[0]?.itinere_ult, 0)} gehitu behar zaizkie. Azken urteko zifra aurrerapena da, eta berrikus daiteke.

<LineChart
    data={acc_es}
    x=anio
    y=incidencia_por_100k
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="100.000 langileko"
    title="Bajadun istripuak lanaldian 100.000 langileko"
/>

Heriotza-tasa 100.000 langileko {formatNumber(acc_hitos[0]?.mortales_100k_2006, 2)} heriotzatik (2006) {formatNumber(acc_hitos[0]?.mortales_100k_ult, 2)} heriotzara ({acc_hitos[0]?.anio_ult}) jaitsi zen. 2018az geroztik Ministerioak ez du tasa hori argitaratzen: kalkulu propioa da, hildakoekin eta Ministerioak berak erabiltzen duen afiliatutako biztanleriarekin (ikus metodo-oharra). 2019an autonomoak lan-istripuagatik derrigorrez kotizatzen hasi ziren eta erreferentziako biztanleria bat-batean hazi zen; horrek urte horretako tasa jaisten du.

<LineChart
    data={mortales_tasa}
    x=anio
    y=valor
    series=serie
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="heriotzak 100.000 langileko"
    title="Istripu hilgarriak lanaldian 100.000 langileko"
/>

<BarChart
    data={mortales_barras}
    x=anio_txt
    y=mortales
    series=lugar
    yFmt='#,##0'
    yAxisTitle="hildakoak"
    title="Lan-istripuetan hildakoak (guztira; in itinere 2018tik)"
/>

## Zein sektoretan da arriskutsuagoa lan egitea?

Sektore bakoitzean lanean hiltzeko arriskuaren indizea guztizkoaren aldean (100 = batez bestekoa), azken hiru urteetako batez bestekoarekin, urte bakar batek ez dezan desitxuratu. Lanketa propioa, Lan Istripuen Estatistikatik abiatuta.

<DataTable data={sector_ult} rows=all>
    <Column id=sector title="Sektorea" />
    <Column id=incidencia_por_100k title="Bajadun istripuak 100.000ko" fmt='#,##0' />
    <Column id=mortales_jornada title="Heriotzak lanaldian" fmt='#,##0' />
    <Column id=mortales_por_100k_3a title="Heriotzak 100.000ko (3 urteko batez bestekoa)" fmt='0.00' />
    <Column id=indice_riesgo_mortal title="Hiltzeko arriskua (guztira = 100)" fmt='0' contentType=bar barColor="#fecaca" />
</DataTable>

<LineChart
    data={sector_serie}
    x=anio
    y=mortales_por_100k
    series=sector
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="heriotzak 100.000 langileko"
    title="Heriotzak lanaldian 100.000 langileko, sektoreka"
/>

## Non daude istripu gehiago?

Lanean hiltzeko arriskuaren indizea, {ccaa_ult[0]?.anio} (3 urteko batez bestekoa; Espainia = 100). Lehena {ccaa_ult[0]?.comunidad} da, {formatNumber(ccaa_ult[0]?.indice_riesgo_mortal, 0)} puntuarekin. Indize honek ez du egitura ekonomikoa zuzentzen: eraikuntzak, nekazaritzak edo industriak pisu handiagoa duten lekuetan, batez besteko arriskua handiagoa da.

<DataTable data={ccaa_ult} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=indice_riesgo_mortal title="Hiltzeko arriskua (Espainia = 100)" fmt='0' contentType=bar barColor="#fecaca" />
    <Column id=mortales_por_100k_3a title="Heriotzak 100.000ko (3 urteko batez bestekoa)" fmt='0.00' />
    <Column id=mortales_jornada title="Heriotzak lanaldian (azken urtea)" fmt='#,##0' />
    <Column id=incidencia_por_100k title="Bajadun istripuak 100.000ko" fmt='#,##0' />
    <Column id=indice_incidencia title="Istripuak (Espainia = 100)" fmt='0' />
</DataTable>

Bajadun istripuak lanaldian 100.000 langileko probintzia bakoitzean, {prov_ult[0]?.anio}.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Lan Ministerioa"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'incidencia_por_100k', title: 'Bajadun istripuak 100.000ko', fmt: '#,##0'},
        {id: 'mortales_por_100k_3a', title: 'Heriotzak 100.000ko (3 urteko batez bestekoa)', fmt: '0.00'},
        {id: 'indice_riesgo_mortal', title: 'Hiltzeko arriskua (Espainia = 100)', fmt: '0'}
    ]}
/>

<DataTable data={prov_ult} link=ruta rows=10 search=true showLinkCol=false>
    <Column id=provincia title="Probintzia" />
    <Column id=indice_riesgo_mortal title="Hiltzeko arriskua (Espainia = 100)" fmt='0' contentType=bar barColor="#fecaca" />
    <Column id=mortales_por_100k_3a title="Heriotzak 100.000ko (3 urteko batez bestekoa)" fmt='0.00' />
    <Column id=incidencia_por_100k title="Bajadun istripuak 100.000ko" fmt='#,##0' />
    <Column id=accidentes_jornada title="Bajadun istripuak" fmt='#,##0' />
</DataTable>

## Espainia Europaren aldean

Eurostatek tasak estandarizatzen ditu, sektoreek herrialde guztietan pisu bera izan dezaten; izan ere, eraikuntza gehiago duen herrialde batek istripu gehiago izango lituzke, obra bakoitza berdin segurua izanda ere. {ue_es[0]?.anio} urtean Espainiak {formatNumber(ue_es[0]?.es, 2)} heriotza izan zituen 100.000 langileko, EBko batez bestekoa {formatNumber(ue_es[0]?.ue, 2)} izan zenean, eta hiru egun baino gehiagoko bajadun {formatNumber(ue_es[0]?.es_nm, 0)} istripu ez-hilgarri 100.000ko, EBko {formatNumber(ue_es[0]?.ue_nm, 0)}en aldean. Herrialdeek ez dute berdin jakinarazten: istripu-aseguruak gehiago konpentsatzen duen lekuetan, istripu arin gehiago jakinarazten dira.

<BarChart
    data={ue_ult}
    x=pais
    y=mortales_por_100k
    swapXY=true
    yFmt='0.00'
    title="Istripu hilgarriak 100.000 langileko EBn, {ue_es[0]?.anio} (tasa estandarizatua)"
/>

<LineChart
    data={ue_serie}
    x=anio
    y=no_mortales_por_100k
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="100.000 langileko"
    title="3 egun baino gehiagoko bajadun istripu ez-hilgarriak 100.000 langileko (estandarizatua)"
/>

## Lanbide-gaixotasunak

Gizarte Segurantzari jakinarazitako lanbide-gaixotasunen parteak. Gehienak mugimendu errepikatuek eta jarrerek eragindako gihar- eta tendoi-nahasmenduak dira. Parte gutxi egoteak ez du esan nahi gaixotasun gutxi daudenik: lan-jatorriko asko gaixotasun arrunt gisa tratatzen dira.

<BarChart
    data={ep_partes}
    x=anio_txt
    y=partes
    series=tipo
    yFmt='#,##0'
    yAxisTitle="jakinarazitako parteak"
    title="Jakinarazitako lanbide-gaixotasunak, bajarekin eta bajarik gabe"
/>

Parteak 100.000 langileko erkidego bakoitzean, {ep_ccaa[0]?.anio}. Erkidegoen arteko aldeak, neurri batean, osasun-zerbitzu bakoitzak mutuetara lanbide-gaixotasun gisa bideratzen duenaren ondorio dira.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Lan Ministerioa (CEPROSS)"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'incidencia_por_100k', title: 'Parteak 100.000 langileko', fmt: '#,##0'}
    ]}
/>

## Orduak eta telelana

Espainian landun batek {formatNumber(tiempo_ult[0]?.horas_es, 1)} ordu egin zituen lan astean batez beste {tiempo_ult[0]?.anio} urtean; EBn {formatNumber(tiempo_ult[0]?.horas_ue, 1)} eta Alemanian {formatNumber(tiempo_ult[0]?.horas_de, 1)}, lanaldi partzialeko enplegu gehiago dagoen herrialdean. Espainian lanaldi partzialean lan egiten dutenen {formatNumber(tiempo_ult[0]?.parcial_es, 1)} %-k lanaldi osoko lanik aurkitzen ez duelako egiten du, EBko {formatNumber(tiempo_ult[0]?.parcial_ue, 1)} %-aren aldean.

<LineChart
    data={tiempo}
    x=anio
    y=horas_semana
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="ordu astean"
    startingAtZero={false}
    title="Asteko benetako orduak lan nagusian (15 eta 64 urte bitarteko landunak)"
/>

<LineChart
    data={tiempo}
    x=anio
    y=parcial_involuntaria_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="lanaldi partzialeko enpleguaren %"
    title="Nahi gabeko lanaldi partziala: ez dute lanaldi osoko lanik aurkitzen"
/>

Espainiako landunen {formatNumber(tiempo_ult[0]?.tele_es, 1)} %-k etxetik egiten du lan, ohiz edo noizean behin (% {formatNumber(tiempo_ult[0]?.tele_hab_es, 1)} ohiz), EBko {formatNumber(tiempo_ult[0]?.tele_ue, 1)} %-aren aldean. 2019an {formatNumber(tiempo_ult[0]?.tele_es_2019, 1)} % zen.

<LineChart
    data={tiempo}
    x=anio
    y=teletrabajo_total_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="landunen %"
    title="Etxetik lan egiten duten landunak, ohiz edo noizean behin"
/>

Langile eta hilabeteko orduak, enpresen arabera (INE): hitzarmenean edo kontratuan itundutakoak eta benetan egindakoak, oporrak, jaiegunak, gaixotasun-bajak eta bestelako absentziak kenduta.

<LineChart
    data={horas_es}
    x=anio
    y=horas
    series=tipo
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="ordu langile eta hilabeteko"
    startingAtZero={false}
    title="Itundutako eta benetako orduak langile eta hilabeteko"
/>

<DataTable data={horas_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Lurraldea" />
    <Column id=horas_pactadas_mes title="Itunduak hilean" fmt='0.0' />
    <Column id=horas_efectivas_mes title="Benetakoak hilean" fmt='0.0' contentType=bar barColor="#bfdbfe" />
    <Column id=horas_no_trabajadas_mes title="Ordainduak eta egin gabeak" fmt='0.0' />
    <Column id=horas_extra_mes title="Aparteko orduak" fmt='0.00' />
</DataTable>

## Hitzarmenak prezioak baino gehiago igotzen dira?

Hitzarmen kolektiboek {formatNumber(conv_hitos[0]?.trabajadores_ult / 1e6, 1)} milioi langile inguruko soldata-igoera finkatzen dute. Berrikusitako igoerarekin eta urte bakoitzeko batez besteko KPIarekin, hitzarmeneko soldata-taulek bermatzen duten erosahalmena {formatNumber(conv_hitos[0]?.indice_ult, 1)} zen {conv_hitos[0]?.anio_ult} urtean (2008 = 100). 2008az geroztiko urterik txarrena {conv_hitos[0]?.anio_peor} izan zen, igoera inflazioa baino {formatNumber(-conv_hitos[0]?.ganancia_peor, 1)} puntu beherago geratu baitzen. Lanketa propioa, Hitzarmen Kolektiboen Estatistikatik eta KPItik abiatuta.

<BarChart
    data={conv_barras}
    x=anio_txt
    y=variacion
    series=serie
    type=grouped
    yFmt='0.0"%"'
    yAxisTitle="urteko %"
    title="Hitzarmenen batez besteko soldata-igoera inflazioaren aldean"
/>

<LineChart
    data={conv_indice}
    x=anio
    y=indice_poder_compra
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="2008 = 100"
    startingAtZero={false}
    title="Hitzarmeneko igoeraren erosahalmena, KPIa kenduta (2008 = 100)"
/>

Hitzarmenean itundutako lanaldia urteko {formatNumber(conv_hitos[0]?.jornada_ini, 0)} ordutik ({conv_hitos[0]?.anio_ini}) {formatNumber(conv_hitos[0]?.jornada_ult, 0)} ordura ({conv_hitos[0]?.anio_conv}) aldatu zen.

<LineChart
    data={conv}
    x=anio
    y=jornada_media_horas
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="ordu urtean"
    startingAtZero={false}
    title="Hitzarmenean itundutako batez besteko lanaldia (ordu urtean)"
/>

## Sindikatuak eta negoziazio kolektiboa

Espainiako soldatapekoen {formatNumber(sind_es[0]?.afil_es, 1)} % sindikatu bateko afiliatua zen {sind_es[0]?.anio_afil} urtean, ELGAko batez besteko {formatNumber(sind_es[0]?.afil_ocde, 1)} %-aren aldean. Hala ere, hitzarmenek soldatapekoen {formatNumber(sind_es[0]?.cob_es, 1)} % hartzen dute, Espainian sektore-hitzarmen bat bere eremuko enpresa eta langile guztiei aplikatzen zaielako, afiliatuta egon ala ez.

<LineChart
    data={sindicatos}
    x=anio
    y=afiliacion_sindical_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="soldatapekoen %"
    title="Sindikatu-afiliazioa (soldatapekoen %)"
/>

<BarChart
    data={cobertura}
    x=pais
    y=cobertura_convenios_pct
    swapXY=true
    yFmt='0"%"'
    title="Hitzarmen kolektibo batek babestutako soldatapekoak, eskuragarri dagoen azken urtea (EB)"
/>

<p class="text-xs text-gray-500"><em>Oharra: ICTWSS datu-basea, ELGAk AIAS institutu akademikoarekin batera egina.</em></p>

## Grebak

Grebagatik lan egin gabeko egunak 1.000 langileko, LANEren arabera: {formatNumber(huelgas_hitos[0]?.tasa_ult, 1)} {huelgas_hitos[0]?.anio_tasa} urtean, 2001-2010 aldiko batez besteko {formatNumber(huelgas_hitos[0]?.tasa_2000s, 0)}en aldean. Greba orokorrek seriea gora bultzatzen dute izan ziren urteetan.

<LineChart
    data={huelgas_oit}
    x=anio
    y=jornadas_por_1000_trabajadores
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="egun 1.000 langileko"
    title="Grebagatik lan egin gabeko egunak 1.000 langileko"
/>

{huelgas_hitos[0]?.anio_ult} urtean {formatNumber(huelgas_hitos[0]?.huelgas_ult, 0)} greba eta lan egin gabeko {formatNumber(huelgas_hitos[0]?.jornadas_ult, 0)} lanaldi erregistratu ziren (aurrerapena). 2001etik serieko maximoa {huelgas_hitos[0]?.anio_max_jornadas} urtekoa da, {formatNumber(huelgas_hitos[0]?.jornadas_max / 1e6, 1)} milioi lanaldirekin.

<BarChart
    data={huelgas}
    x=anio_txt
    y=jornadas_no_trabajadas
    yFmt='#,##0'
    yAxisTitle="lanaldiak"
    title="Grebagatik lan egin gabeko lanaldiak (guztira)"
/>

<DataTable data={huelgas} rows=10>
    <Column id=anio_txt title="Urtea" />
    <Column id=huelgas title="Grebak" fmt='#,##0' />
    <Column id=participantes title="Parte-hartzaileak" fmt='#,##0' />
    <Column id=jornadas_no_trabajadas title="Lan egin gabeko lanaldiak" fmt='#,##0' />
    <Column id=jornadas_por_1000_trabajadores title="1.000 langileko (LANE)" fmt='#,##0.0' />
</DataTable>

Soldatak [Soldatak](/eu/economia/salarios) atalean daude; enplegua eta langabezia, [Langabezia](/eu/economia/paro) atalean.

---

**Iturriak eta oharrak**

- Lan-istripuak: [Lan eta Gizarte Ekonomia Ministerioa, Lan Istripuen Estatistika](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/EAT/welcome.htm), 2014tik 2025era arteko [estatistika-urtekarien](https://www.mites.gob.es/es/estadisticas/contenidos/anuario.htm) ATR taulak (2025ekoa aurrerapena da). Zifrak 2013tik (in itinere 2018tik) eta intzidentzia-indizeak 2006tik. Delt@ sistemaren bidez jakinarazitako bajadun istripuak, lanean izandako infartuak eta isuriak barne; intzidentzia-indizeak biztanleria gisa lan-istripuaren kontingentzia estalita duten afiliatuak hartzen ditu.
- Lanketa propioa: heriotzak 100.000 langileko 2018tik, lanean hiltzeko arriskuaren indizea eta hitzarmenen erosahalmena. Metodoa, formulak eta mugak: `docs/elaboracion-propia/condiciones.md`.
- Europako alderaketa: [Eurostat, hsw_n2_02](https://ec.europa.eu/eurostat/databrowser/view/hsw_n2_02/default/table) eta [hsw_n2_01](https://ec.europa.eu/eurostat/databrowser/view/hsw_n2_01/default/table) (tasa estandarizatuak, ESAW metodologia).
- Lanbide-gaixotasunak: Lan Ministerioa, urtekarien EPR taulak, CEPROSSen datuekin (Gizarte Segurantza).
- Orduak eta telelana: Eurostat, EBko Biztanleria Aktiboaren Inkesta, [lfsa_ewhan2](https://ec.europa.eu/eurostat/databrowser/view/lfsa_ewhan2/default/table), [lfsa_ehomp](https://ec.europa.eu/eurostat/databrowser/view/lfsa_ehomp/default/table) eta [lfsa_eppgai](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eppgai/default/table); orduak langile eta erkidegoko, [INE, Lan Kostuaren Hiruhileko Inkesta, 6063 taula](https://www.ine.es/jaxiT3/Tabla.htm?t=6063).
- Hitzarmenak: Lan Ministerioa, [Hitzarmen Kolektiboen Estatistika](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/CCT/welcome.htm), 2002tik 2024ra arteko urtekarien CCT taulak (urtean ondorio ekonomikoak dituzten hitzarmenak; azken urtea behin-behinekoa da eta hitzarmen gehiago erregistratu ahala hazten da); INEren KPIa.
- Sindikatuak: [ELGA/AIAS, ICTWSS datu-basea](https://www.oecd.org/en/data/datasets/oecdaias-ictwss-database.html) (sindikatu-afiliazioa eta negoziazio kolektiboaren estaldura). <em>Oharra: ELGAk AIAS institutu akademikoarekin batera egindako datu-basea.</em>
- Grebak: Lan Ministerioa, [Greben eta Patronal Itxieren Estatistika](https://www.mites.gob.es/es/estadisticas/condiciones_trabajo_relac_laborales/HUE/welcome.htm), 2002tik 2025era arteko urtekarien HUE-1 taula; 1.000 langileko tasa eta nazioarteko alderaketa, [LANE, ILOSTAT](https://ilostat.ilo.org/data/) (STR_DAYS_ECO_RT adierazlea). Azken urtekariek ohartarazten dute ez dituztela greba orokorrak barne hartzen.
