---
title: Primary care, emergencies and health professionals
description: "The front door to public healthcare: how long it takes to get an appointment with the family doctor, how many doctors and nurses work in health centres, how many consultations each doctor handles per day, emergencies, spending on primary care and pharmacy by region, doctors about to retire and MIR residency places, compared with Europe."
i18n_origen: 0d1e46ae4067
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql ap_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    medicos_ap_por_1000_asig, enfermeras_ap_por_1000_asig, enfermeras_por_medico_ap,
    consultas_medicina_por_hab, consultas_enfermeria_por_hab,
    urgencias_ap_por_1000_hab, urgencias_hosp_por_1000_hab,
    cita_24_48h_pct, valoracion_ap_pct, valoracion_ae_pct, satisfaccion_sistema,
    consultas_por_medico_dia
FROM mother.primaria_ccaa
WHERE cod_ccaa = '00'
ORDER BY anio
```

```sql ap_ultimo
SELECT
    (SELECT max(anio) FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL) AS anio_cita,
    (SELECT cita_24_48h_pct FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS cita,
    (SELECT cita_24_48h_pct FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL ORDER BY anio LIMIT 1) AS cita_ini,
    (SELECT min(anio) FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL) AS anio_cita_ini,
    (SELECT valoracion_ap_pct FROM ${ap_es} WHERE valoracion_ap_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS valoracion_ap,
    (SELECT satisfaccion_sistema FROM ${ap_es} WHERE satisfaccion_sistema IS NOT NULL ORDER BY anio DESC LIMIT 1) AS satisfaccion,
    (SELECT max(anio) FROM ${ap_es} WHERE consultas_por_medico_dia IS NOT NULL) AS anio_presion,
    (SELECT consultas_por_medico_dia FROM ${ap_es} WHERE consultas_por_medico_dia IS NOT NULL ORDER BY anio DESC LIMIT 1) AS presion,
    (SELECT medicos_ap_por_1000_asig FROM ${ap_es} WHERE medicos_ap_por_1000_asig IS NOT NULL ORDER BY anio DESC LIMIT 1) AS medicos,
    (SELECT enfermeras_ap_por_1000_asig FROM ${ap_es} WHERE enfermeras_ap_por_1000_asig IS NOT NULL ORDER BY anio DESC LIMIT 1) AS enfermeras,
    (SELECT medicos_ap_por_1000_asig FROM ${ap_es} WHERE anio = 2004) AS medicos_2004,
    (SELECT max(anio) FROM ${ap_es} WHERE consultas_medicina_por_hab IS NOT NULL) AS anio_consultas,
    (SELECT consultas_medicina_por_hab FROM ${ap_es} WHERE consultas_medicina_por_hab IS NOT NULL ORDER BY anio DESC LIMIT 1) AS consultas_med,
    (SELECT consultas_enfermeria_por_hab FROM ${ap_es} WHERE consultas_enfermeria_por_hab IS NOT NULL ORDER BY anio DESC LIMIT 1) AS consultas_enf,
    (SELECT consultas_medicina_por_hab FROM ${ap_es} WHERE anio = 2007) AS consultas_med_2007,
    (SELECT max(anio) FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL) AS anio_urg,
    (SELECT urgencias_hosp_por_1000_hab FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL ORDER BY anio DESC LIMIT 1) AS urg_hosp,
    (SELECT urgencias_ap_por_1000_hab FROM ${ap_es} WHERE anio = (SELECT max(anio) FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL)) AS urg_ap,
    (SELECT urgencias_hosp_por_1000_hab FROM ${ap_es} WHERE anio = 2004) AS urg_hosp_2004
```

```sql cita_serie
SELECT anio, cita_24_48h_pct FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL ORDER BY anio
```

```sql presion_serie
SELECT anio, consultas_por_medico_dia FROM ${ap_es} WHERE consultas_por_medico_dia IS NOT NULL ORDER BY anio
```

```sql gasto_es
SELECT
    CAST(anio AS INTEGER) AS anio, provisional, gasto_ap_eur_hab_real, gasto_farmacia_eur_hab_real,
    gasto_hospital_eur_hab_real, gasto_total_eur_hab_real, ap_pct, farmacia_pct, hospital_pct,
    gasto_ap_meur, anio_base,
    CASE WHEN provisional THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (provisional)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt
FROM mother.primaria_gasto_ccaa
WHERE cod_ccaa = '00'
ORDER BY anio
```

```sql gasto_ultimo
SELECT
    u.anio, u.provisional, u.gasto_ap_eur_hab_real, u.ap_pct, u.farmacia_pct, u.hospital_pct,
    u.gasto_farmacia_eur_hab_real, u.gasto_ap_meur, u.anio_base,
    i.anio AS anio_ini, i.ap_pct AS ap_pct_ini, i.farmacia_pct AS farmacia_pct_ini, i.hospital_pct AS hospital_pct_ini,
    i.gasto_ap_eur_hab_real AS gasto_ap_ini,
    25 - u.ap_pct AS distancia_25
FROM ${gasto_es} u, ${gasto_es} i
WHERE u.anio = (SELECT max(anio) FROM ${gasto_es}) AND i.anio = (SELECT min(anio) FROM ${gasto_es})
```

```sql colegiados_es
SELECT anio, nombre, medicos, de_55_64, de_65_69, de_70_mas, menores_35, de_55_mas_pct, de_65_mas_pct, relevo_por_100, medicos_por_100k_hab, mujeres_pct
FROM mother.primaria_colegiados
WHERE nivel = 'pais' AND anio = (SELECT max(anio) FROM mother.primaria_colegiados)
```

# 🏥 Primary care, emergencies and health professionals

The health centre is the front door to public healthcare: most consultations take place there, and from there patients are referred to specialists and hospitals. This page brings together what the Ministry of Health, INE and Eurostat publish on how long it takes to see the family doctor, how many professionals there are, how much they work, how much is spent and who will replace the doctors who are retiring. Waiting lists for specialists and surgery are in [Health](/en/sociedad/salud#waiting-lists); private healthcare, in [Public and private](/en/sociedad/publico-privado#healthcare).

<Grid cols=3>
    <KpiCard
        title="Appointment with the family doctor within 24-48 hours"
        value={ap_ultimo[0]?.cita}
        formattedValue="{formatNumber(ap_ultimo[0]?.cita, 1)} %"
        period="of those who asked for an appointment got it the same or the next day · {ap_ultimo[0]?.anio_cita}"
        direction="positive-up"
        source="Health Barometer"
        sparklineData={cita_serie.map(d => ({...d, y: d.cita_24_48h_pct}))}
    />
    <KpiCard
        title="Consultations per family doctor per day"
        value={ap_ultimo[0]?.presion}
        formattedValue="{formatNumber(ap_ultimo[0]?.presion, 1)}"
        period="consultations per doctor per working day in {ap_ultimo[0]?.anio_presion} · own calculation"
        source="Ministry of Health (SIAP)"
        sparklineData={presion_serie.map(d => ({...d, y: d.consultas_por_medico_dia}))}
    />
    <KpiCard
        title="Spending on primary care"
        value={gasto_ultimo[0]?.gasto_ap_eur_hab_real}
        formattedValue="€{formatNumber(gasto_ultimo[0]?.gasto_ap_eur_hab_real, 0)} per inhabitant"
        period="{formatNumber(gasto_ultimo[0]?.ap_pct, 1)} % of regional health spending in {gasto_ultimo[0]?.anio} · {gasto_ultimo[0]?.anio_base} euros"
        source="Ministry of Health (EGSP)"
        sparklineData={gasto_es.map(d => ({...d, y: d.gasto_ap_eur_hab_real}))}
    />
    <KpiCard
        title="Primary care doctors"
        value={ap_ultimo[0]?.medicos}
        formattedValue="{formatNumber(ap_ultimo[0]?.medicos, 2)} per 1,000 people"
        period="family doctors and paediatricians per 1,000 assigned people · {formatNumber(ap_ultimo[0]?.enfermeras, 2)} nurses"
        source="Ministry of Health (SIAP)"
        sparklineData={ap_es.filter(d => d.medicos_ap_por_1000_asig != null).map(d => ({...d, y: d.medicos_ap_por_1000_asig}))}
    />
    <KpiCard
        title="Satisfaction with public healthcare"
        value={ap_ultimo[0]?.satisfaccion}
        formattedValue="{formatNumber(ap_ultimo[0]?.satisfaccion, 2)} out of 10"
        period="{formatNumber(ap_ultimo[0]?.valoracion_ap, 1)} % rate their family doctor good or very good"
        direction="positive-up"
        source="Health Barometer"
        sparklineData={ap_es.filter(d => d.satisfaccion_sistema != null).map(d => ({...d, y: d.satisfaccion_sistema}))}
    />
    <KpiCard
        title="Doctors aged 55 or over"
        value={colegiados_es[0]?.de_55_mas_pct}
        formattedValue="{formatNumber(colegiados_es[0]?.de_55_mas_pct, 1)} %"
        period="of the {formatNumber(colegiados_es[0]?.medicos, 0)} registered doctors in {colegiados_es[0]?.anio}"
        source="INE"
    />
</Grid>

## How long does it take to see the family doctor?

The Health Barometer asks people who requested an appointment with their public-system family doctor when they got it. In {ap_ultimo[0]?.anio_cita}, {formatNumber(ap_ultimo[0]?.cita, 1)} % got it the same or the next day; in {ap_ultimo[0]?.anio_cita_ini} the figure was {formatNumber(ap_ultimo[0]?.cita_ini, 1)} %. The Barometer was not carried out in 2020 or 2021.

```sql cita_bar
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, cita_24_48h_pct AS cita
FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL ORDER BY anio
```

<BarChart
    data={cita_bar}
    x=anio_txt
    y=cita
    sort=false
    yFmt='0.0"%"'
    fillColor="#0f766e"
    yAxisTitle="% of those who asked for an appointment"
    title="People who got an appointment with the family doctor the same or the next day (%)"
/>

```sql cita_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.cita_24_48h_pct AS cita, p.valoracion_ap_pct AS valoracion, p.satisfaccion_sistema AS satisfaccion, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE cita_24_48h_pct IS NOT NULL)
ORDER BY cita DESC
```

```sql cita_extremos
SELECT
    arg_max(comunidad, cita) AS max_com, max(cita) AS max_cita,
    arg_min(comunidad, cita) AS min_com, min(cita) AS min_cita
FROM ${cita_ccaa}
```

<BarChart
    data={cita_ccaa}
    x=comunidad
    y=cita
    swapXY=true
    yFmt='0.0"%"'
    fillColor="#0f766e"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Appointment with the family doctor within 24-48 hours by region ({cita_ccaa[0]?.anio}, %)"
/>

By region, it ranges from {formatNumber(cita_extremos[0]?.max_cita, 1)} % in {cita_extremos[0]?.max_com} to {formatNumber(cita_extremos[0]?.min_cita, 1)} % in {cita_extremos[0]?.min_com}. It is a survey: in small regions few people answer and the figure varies from one year to the next.

<DataTable data={cita_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region" />
    <Column id=cita title="Appointment within 24-48 h (%)" fmt='0.0' contentType=bar barColor="#99f6e4" />
    <Column id=valoracion title="Rate their family doctor well (%)" fmt='0.0' />
    <Column id=satisfaccion title="Satisfaction with public healthcare (1-10)" fmt='0.00' />
</DataTable>

### Those who cannot wait

Eurostat asks people across the EU whether in the last year they went without a medical examination or treatment they needed, and why. The chart shows the percentage who attribute it to the waiting list.

```sql espera_ue
SELECT CAST(anio AS INTEGER) AS anio, cod_pais, pais, necesidades_no_cubiertas_espera_pct AS pct
FROM mother.primaria_europa
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND necesidades_no_cubiertas_espera_pct IS NOT NULL AND anio >= 2008
ORDER BY anio, pais
```

```sql espera_ue_ultimo
SELECT
    max(anio) AS anio,
    max(pct) FILTER (WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM ${espera_ue})) AS es,
    max(pct) FILTER (WHERE cod_pais = 'ES' AND anio = 2019) AS es_2019,
    max(pct) FILTER (WHERE cod_pais = 'EU27_2020' AND anio = (SELECT max(anio) FROM ${espera_ue})) AS ue
FROM ${espera_ue}
```

<LineChart
    data={espera_ue}
    x=anio
    y=pct
    series=pais
    xFmt="####"
    yFmt='0.0"%"'
    legend=true
    yAxisTitle="% of people aged 16 and over"
    title="Unmet needs for medical care due to waiting lists (%)"
/>

<p class="text-xs text-gray-500">In {espera_ue_ultimo[0]?.anio}, {formatNumber(espera_ue_ultimo[0]?.es, 1)} % of people aged 16 and over in Spain said they went without a medical examination they needed because of the waiting list ({formatNumber(espera_ue_ultimo[0]?.es_2019, 1)} % in 2019; EU average: {formatNumber(espera_ue_ultimo[0]?.ue, 1)} %). EU Statistics on Income and Living Conditions (EU-SILC), Eurostat hlth_silc_08. Covers any medical care, not only primary care.</p>

Some of those who can afford it pay for private insurance: in the Health Barometer, the share of the population with private health insurance (individual or through an employer) rose from {formatNumber(seguro_es[0]?.ini, 1)} % in {seguro_es[0]?.anio_ini} to {formatNumber(seguro_es[0]?.ult, 1)} % in {seguro_es[0]?.anio_ult}. The breakdown by region is in [Public and private](/en/sociedad/publico-privado#healthcare).

```sql seguro_es
SELECT
    min(anio) AS anio_ini, max(anio) AS anio_ult,
    arg_min(seguro_privado_pct, anio) AS ini, arg_max(seguro_privado_pct, anio) AS ult
FROM mother.sanidad_privada_seguros_barometro
WHERE cod_ccaa = '00'
```

## How many doctors and nurses work in health centres?

In {ap_es.filter(d => d.medicos_ap_por_1000_asig != null).slice(-1)[0]?.anio} there were {formatNumber(ap_ultimo[0]?.medicos, 2)} family doctors and paediatricians per 1,000 people with an assigned health card, compared with {formatNumber(ap_ultimo[0]?.medicos_2004, 2)} in 2004, and {formatNumber(ap_ultimo[0]?.enfermeras, 2)} nurses. That is, about {formatNumber(1000 / ap_ultimo[0]?.medicos, 0)} people per primary care doctor.

```sql personal_serie
SELECT anio, 'Médicos (familia y pediatría)' AS serie, medicos_ap_por_1000_asig AS valor FROM ${ap_es} WHERE medicos_ap_por_1000_asig IS NOT NULL
UNION ALL
SELECT anio, 'Enfermeras', enfermeras_ap_por_1000_asig FROM ${ap_es} WHERE enfermeras_ap_por_1000_asig IS NOT NULL
ORDER BY anio, serie
```

<LineChart
    data={personal_serie}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='0.00'
    legend=true
    colorPalette={['#1d4ed8', '#b45309']}
    yAxisTitle="per 1,000 assigned people"
    title="Primary care doctors and nurses per 1,000 assigned people"
/>

```sql personal_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.medicos_ap_por_1000_asig AS medicos, p.enfermeras_ap_por_1000_asig AS enfermeras,
       p.enfermeras_por_medico_ap AS enf_medico, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE medicos_ap_por_1000_asig IS NOT NULL)
ORDER BY medicos DESC
```

<DataTable data={personal_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region" />
    <Column id=medicos title="Doctors per 1,000 assigned" fmt='0.00' contentType=bar barColor="#bfdbfe" />
    <Column id=enfermeras title="Nurses per 1,000 assigned" fmt='0.00' contentType=bar barColor="#fde68a" />
    <Column id=enf_medico title="Nurses per doctor" fmt='0.00' />
</DataTable>

<p class="text-xs text-gray-500">Data for {personal_ccaa[0]?.anio}. Family doctors and paediatricians in primary care teams, excluding residents and emergency-only posts; the population is that with a health card assigned to a health centre. Regions with a large, scattered rural population need more professionals per inhabitant to staff their local surgeries. Since 2020 there is a break in the series for Catalonia due to the revision of its staff data.</p>

### Health centres and local surgeries

```sql centros_es
SELECT anio, centros_salud, consultorios, zonas_basicas, habitantes_por_zona_basica FROM mother.primaria_centros WHERE nivel = 'pais'
```

The Ministry of Health catalogue for {centros_es[0]?.anio} lists {formatNumber(centros_es[0]?.centros_salud, 0)} health centres and {formatNumber(centros_es[0]?.consultorios, 0)} local surgeries in {formatNumber(centros_es[0]?.zonas_basicas, 0)} basic health areas, about {formatNumber(centros_es[0]?.habitantes_por_zona_basica, 0)} inhabitants per area. Local surgeries, small and almost always in villages, account for {formatNumber(centros_es[0]?.consultorios / (centros_es[0]?.consultorios + centros_es[0]?.centros_salud) / 0.01, 0)} % of all centres.

```sql centros_prov
SELECT c.cod AS cod_prov, c.nombre AS provincia, t.ruta, c.centros_salud, c.consultorios, c.consultorios_por_100k_hab, c.centros_salud_por_100k_hab
FROM mother.primaria_centros c
JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = c.cod
WHERE c.nivel = 'provincia'
ORDER BY c.consultorios_por_100k_hab DESC
```

<MapaEspana
    data={centros_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="consultorios_por_100k_hab"
    valueFmt='#,##0'
    link="ruta"
    colorPalette={['#f0fdfa', '#2dd4bf', '#115e59']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry of Health, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'consultorios_por_100k_hab', title: 'Local surgeries per 100,000 inhabitants', fmt: '#,##0'},
        {id: 'centros_salud_por_100k_hab', title: 'Health centres per 100,000 inhabitants', fmt: '#,##0.0'},
        {id: 'consultorios', title: 'Local surgeries', fmt: '#,##0'},
        {id: 'centros_salud', title: 'Health centres', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Local surgeries per 100,000 inhabitants by province ({centros_es[0]?.anio}). Catalogue of Primary Care Centres of the National Health System; population from the INE municipal register.</p>

### Compared with Europe

```sql europa_ultimo
SELECT
    e.pais,
    CASE WHEN e.cod_pais = 'ES' THEN 'España' WHEN e.cod_pais IN ('DE', 'FR', 'IT', 'PT') THEN 'Referencia' ELSE 'Otros países de la UE' END AS grupo,
    arg_max(e.generalistas_por_100k_hab, e.anio) FILTER (WHERE e.generalistas_por_100k_hab IS NOT NULL) AS generalistas,
    arg_max(e.enfermeras_por_medico, e.anio) FILTER (WHERE e.enfermeras_por_medico IS NOT NULL) AS enfermeras_por_medico,
    max(e.anio) FILTER (WHERE e.generalistas_por_100k_hab IS NOT NULL) AS anio_gen,
    max(e.anio) FILTER (WHERE e.enfermeras_por_medico IS NOT NULL) AS anio_enf
FROM mother.primaria_europa e
WHERE e.cod_pais <> 'EU27_2020' AND e.anio >= 2018
GROUP BY e.pais, e.cod_pais
```

```sql gen_paises
SELECT pais, grupo, generalistas, anio_gen FROM ${europa_ultimo} WHERE generalistas IS NOT NULL ORDER BY generalistas DESC
```

```sql enf_paises
SELECT pais, grupo, enfermeras_por_medico, anio_enf FROM ${europa_ultimo} WHERE enfermeras_por_medico IS NOT NULL ORDER BY enfermeras_por_medico DESC
```

```sql europa_es
SELECT
    max(generalistas) FILTER (WHERE pais = 'España') AS gen_es,
    max(anio_gen) FILTER (WHERE pais = 'España') AS anio_gen,
    max(enfermeras_por_medico) FILTER (WHERE pais = 'España') AS enf_es,
    max(anio_enf) FILTER (WHERE pais = 'España') AS anio_enf,
    count(*) FILTER (WHERE enfermeras_por_medico IS NOT NULL) AS n_enf,
    1 + count(*) FILTER (WHERE enfermeras_por_medico > (SELECT max(enfermeras_por_medico) FROM ${europa_ultimo} WHERE pais = 'España')) AS puesto_enf,
    count(*) FILTER (WHERE generalistas IS NOT NULL) AS n_gen,
    1 + count(*) FILTER (WHERE generalistas > (SELECT max(generalistas) FROM ${europa_ultimo} WHERE pais = 'España')) AS puesto_gen
FROM ${europa_ultimo}
```

With {formatNumber(europa_es[0]?.gen_es, 0)} general practitioners per 100,000 inhabitants ({europa_es[0]?.anio_gen}), Spain ranks {europa_es[0]?.puesto_gen} out of {europa_es[0]?.n_gen} EU countries with data. In nursing there are {formatNumber(europa_es[0]?.enf_es, 2)} nurses per practising doctor ({europa_es[0]?.anio_enf}), rank {europa_es[0]?.puesto_enf} out of {europa_es[0]?.n_enf} countries with data.

<BarChart
    data={gen_paises}
    x=pais
    y=generalistas
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#b91c1c', '#1d4ed8', '#94a3b8']}
    yAxisTitle="per 100,000 inhabitants"
    title="General practitioners per 100,000 inhabitants in the EU (latest year with data)"
/>

<BarChart
    data={enf_paises}
    x=pais
    y=enfermeras_por_medico
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.00'
    colorPalette={['#b91c1c', '#1d4ed8', '#94a3b8']}
    yAxisTitle="nurses per doctor"
    title="Nurses per practising doctor in the EU (latest year with data)"
/>

<p class="text-xs text-gray-500">Eurostat: general practitioners from hlth_rs_physcat and practising doctors and nurses from hlth_rs_prs2. Each country classifies its general practitioners in its own way (some include doctors without a specialty), so comparisons are approximate. Eurostat does not compute an EU average for these indicators.</p>

## How many consultations does each doctor handle?

In {ap_ultimo[0]?.anio_consultas} each person assigned to a health centre had on average {formatNumber(ap_ultimo[0]?.consultas_med, 1)} consultations with the family doctor or paediatrician and {formatNumber(ap_ultimo[0]?.consultas_enf, 1)} with the nurse ({formatNumber(ap_ultimo[0]?.consultas_med_2007, 1)} medical consultations in 2007). From these data SpainFacts calculates the **workload**: how many consultations each primary care doctor handles on average per working day. In {ap_ultimo[0]?.anio_presion} the result is {formatNumber(ap_ultimo[0]?.presion, 1)}.

```sql consultas_serie
SELECT anio, 'Medicina (familia y pediatría)' AS serie, consultas_medicina_por_hab AS valor FROM ${ap_es} WHERE consultas_medicina_por_hab IS NOT NULL
UNION ALL
SELECT anio, 'Enfermería', consultas_enfermeria_por_hab FROM ${ap_es} WHERE consultas_enfermeria_por_hab IS NOT NULL
ORDER BY anio, serie
```

<LineChart
    data={consultas_serie}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='0.0'
    legend=true
    colorPalette={['#1d4ed8', '#b45309']}
    yAxisTitle="consultations per person per year"
    title="Primary care consultations per assigned person per year"
/>

```sql presion_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.consultas_por_medico_dia AS presion, p.consultas_medicina_por_hab AS consultas, p.medicos_ap_por_1000_asig AS medicos, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE consultas_por_medico_dia IS NOT NULL)
ORDER BY presion DESC
```

<BarChart
    data={presion_ccaa}
    x=comunidad
    y=presion
    swapXY=true
    yFmt='0.0'
    fillColor="#1d4ed8"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Consultations per primary care doctor per working day by region ({presion_ccaa[0]?.anio}, own calculation)"
/>

<p class="text-xs text-gray-500">Own calculation from SIAP (Key Indicators of the National Health System): medical consultations per assigned person ÷ family doctors and paediatricians per assigned person ÷ working days in the year (Monday to Friday minus 14 public holidays). It is an average: it includes consultations at the centre and at home, does not separate family medicine from paediatrics and does not discount holidays, sick leave or vacant posts, so in practice each working doctor handles more consultations. The Catalonia figure is affected by the break in its staff series since 2020. Method in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md">docs/elaboracion-propia/primaria.md</a> (Spanish).</p>

```sql consultas_ue
SELECT pais, CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais IN ('DE', 'FR', 'IT', 'PT') THEN 'Referencia' ELSE 'Otros países de la UE' END AS grupo,
       arg_max(consultas_medico_por_hab, anio) AS consultas, max(anio) AS anio
FROM mother.primaria_europa
WHERE consultas_medico_por_hab IS NOT NULL AND anio >= 2015 AND cod_pais <> 'EU27_2020'
GROUP BY pais, cod_pais
ORDER BY consultas DESC
```

<BarChart
    data={consultas_ue}
    x=pais
    y=consultas
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c']}
    yAxisTitle="consultations per inhabitant per year"
    title="Doctor consultations (GP or specialist) per inhabitant per year in the EU (latest year with data since 2015)"
/>

<p class="text-xs text-gray-500">Eurostat hlth_hc_phys (historical series, up to 2021): consultations with general practitioners and specialists, public and private, outside hospital stays. Not comparable with SIAP attendance figures, which only count public primary care.</p>

## Emergencies

```sql urg_serie
SELECT anio, 'Urgencias de primaria (por 1.000 asignados)' AS serie, urgencias_ap_por_1000_hab AS valor FROM ${ap_es} WHERE urgencias_ap_por_1000_hab IS NOT NULL
UNION ALL
SELECT anio, 'Urgencias hospitalarias (por 1.000 habitantes)', urgencias_hosp_por_1000_hab FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL
ORDER BY anio, serie
```

In {ap_ultimo[0]?.anio_urg} hospitals handled {formatNumber(ap_ultimo[0]?.urg_hosp, 0)} emergencies per 1,000 inhabitants ({formatNumber(ap_ultimo[0]?.urg_hosp_2004, 0)} in 2004) and primary care emergency services (out-of-hours care points and home emergencies), {formatNumber(ap_ultimo[0]?.urg_ap, 0)} per 1,000 assigned people. Both fell in 2020, with the pandemic; in 2019 they were {formatNumber(ap_es.find(d => d.anio === 2019)?.urgencias_hosp_por_1000_hab, 0)} and {formatNumber(ap_es.find(d => d.anio === 2019)?.urgencias_ap_por_1000_hab, 0)}.

<LineChart
    data={urg_serie}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='#,##0'
    legend=true
    colorPalette={['#0f766e', '#b91c1c']}
    yAxisTitle="per 1,000"
    title="Emergencies handled per 1,000 inhabitants"
/>

```sql urg_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.urgencias_hosp_por_1000_hab AS hosp, p.urgencias_ap_por_1000_hab AS ap, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE urgencias_hosp_por_1000_hab IS NOT NULL)
ORDER BY hosp DESC
```

<DataTable data={urg_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region" />
    <Column id=hosp title="Hospital emergencies per 1,000 inhabitants" fmt='#,##0' contentType=bar barColor="#fecaca" />
    <Column id=ap title="Primary care emergencies per 1,000 assigned" fmt='#,##0' contentType=bar barColor="#99f6e4" />
</DataTable>

<p class="text-xs text-gray-500">Data for {urg_ccaa[0]?.anio}. Hospital emergencies include those in public and private hospitals; primary care emergencies, those handled by the emergency and out-of-hours shifts of health centres and those attended at home. Each region organises its out-of-hospital emergencies differently (some through 061 or 112), which explains part of the differences.</p>

## How much is spent on primary care?

In {gasto_ultimo[0]?.anio} (latest year with data{#if gasto_ultimo[0]?.provisional}, provisional{/if}) the autonomous communities spent €{formatNumber(gasto_ultimo[0]?.gasto_ap_eur_hab_real, 0)} per inhabitant on primary care ({gasto_ultimo[0]?.anio_base} euros), {formatNumber(gasto_ultimo[0]?.ap_pct, 1)} % of their health spending. In {gasto_ultimo[0]?.anio_ini} it was {formatNumber(gasto_ultimo[0]?.ap_pct_ini, 1)} %. The share of hospitals and specialised care rose from {formatNumber(gasto_ultimo[0]?.hospital_pct_ini, 1)} % to {formatNumber(gasto_ultimo[0]?.hospital_pct, 1)} %, and that of prescription pharmacy fell from {formatNumber(gasto_ultimo[0]?.farmacia_pct_ini, 1)} % to {formatNumber(gasto_ultimo[0]?.farmacia_pct, 1)} %.

The Primary and Community Care Action Plan 2022-2023, approved by the Interterritorial Council, set the goal of devoting 25 % of public health spending to primary care. Using the functional classification of the Public Health Expenditure Statistics, the regions as a whole are {formatNumber(gasto_ultimo[0]?.distancia_25, 1)} points away from that figure.

```sql gasto_peso
SELECT anio, 'Atención primaria' AS partida, ap_pct AS valor FROM ${gasto_es}
UNION ALL SELECT anio, 'Farmacia (recetas)', farmacia_pct FROM ${gasto_es}
UNION ALL SELECT anio, 'Objetivo de primaria (25 %)', 25 FROM ${gasto_es}
ORDER BY anio, partida
```

<LineChart
    data={gasto_peso}
    x=anio
    y=valor
    series=partida
    xFmt="####"
    yFmt='0.0"%"'
    legend=true
    colorPalette={['#0f766e', '#7c3aed', '#94a3b8']}
    yAxisTitle="% of public health spending"
    title="Share of primary care and pharmacy in regional health spending (%)"
/>

```sql gasto_hab
SELECT anio_txt, anio, 'Atención primaria' AS partida, gasto_ap_eur_hab_real AS eur FROM ${gasto_es}
UNION ALL SELECT anio_txt, anio, 'Farmacia (recetas)', gasto_farmacia_eur_hab_real FROM ${gasto_es}
ORDER BY anio, partida
```

<BarChart
    data={gasto_hab}
    x=anio_txt
    y=eur
    series=partida
    type=grouped
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#0f766e', '#7c3aed']}
    legend=true
    yAxisTitle="euros per inhabitant"
    title="Regional spending on primary care and pharmacy per inhabitant ({gasto_ultimo[0]?.anio_base} euros, adjusted for inflation)"
/>

```sql gasto_ccaa
SELECT g.ccaa AS comunidad, t.ruta, g.ap_pct, g.gasto_ap_eur_hab_real AS ap_hab, g.gasto_farmacia_eur_hab_real AS farmacia_hab, g.farmacia_pct, CAST(g.anio AS INTEGER) AS anio
FROM mother.primaria_gasto_ccaa g
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = g.cod_ccaa
WHERE g.cod_ccaa <> '00' AND g.anio = (SELECT max(anio) FROM mother.primaria_gasto_ccaa)
ORDER BY g.ap_pct DESC
```

```sql gasto_extremos
SELECT arg_max(comunidad, ap_pct) AS max_com, max(ap_pct) AS max_pct, arg_min(comunidad, ap_pct) AS min_com, min(ap_pct) AS min_pct,
       arg_max(comunidad, ap_hab) AS max_hab_com, max(ap_hab) AS max_hab, arg_min(comunidad, ap_hab) AS min_hab_com, min(ap_hab) AS min_hab
FROM ${gasto_ccaa}
```

<BarChart
    data={gasto_ccaa}
    x=comunidad
    y=ap_pct
    swapXY=true
    yFmt='0.0"%"'
    fillColor="#0f766e"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Share of primary care in public health spending by region ({gasto_ccaa[0]?.anio}, %)"
/>

By region, the one devoting most to primary care is {gasto_extremos[0]?.max_com} ({formatNumber(gasto_extremos[0]?.max_pct, 1)} %) and the one devoting least, {gasto_extremos[0]?.min_com} ({formatNumber(gasto_extremos[0]?.min_pct, 1)} %). Per inhabitant, primary care spending ranges from €{formatNumber(gasto_extremos[0]?.min_hab, 0)} in {gasto_extremos[0]?.min_hab_com} to €{formatNumber(gasto_extremos[0]?.max_hab, 0)} in {gasto_extremos[0]?.max_hab_com}.

<DataTable data={gasto_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region" />
    <Column id=ap_pct title="Primary care, % of spending" fmt='0.0' contentType=bar barColor="#99f6e4" />
    <Column id=ap_hab title="Primary care, € per inhabitant" fmt='#,##0' />
    <Column id=farmacia_hab title="Pharmacy, € per inhabitant" fmt='#,##0' />
    <Column id=farmacia_pct title="Pharmacy, % of spending" fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Public Health Expenditure Statistics of the Ministry of Health, functional classification of each region's consolidated spending: «primary health services» (health centres, local surgeries and out-of-hours care) and «pharmacy» (prescriptions dispensed in community pharmacies; hospital medicines are part of hospital spending). The last two years are provisional. {gasto_ultimo[0]?.anio_base} euros, adjusted for inflation with the INE CPI; population from the municipal register. Ceuta and Melilla are not included: their healthcare is managed by the State (INGESA). The 25 % goal is usually measured with this same classification, but each report may or may not include items such as prescription pharmacy or emergencies.</p>

## Who will replace the doctors who are retiring?

```sql colegiados_serie
SELECT CAST(anio AS INTEGER) AS anio, medicos_por_100k_hab, enfermeros_por_100k_hab, medicos_mujeres_pct
FROM mother.primaria_colegiados_serie
WHERE anio >= 1996
ORDER BY anio
```

```sql colegiados_serie_largo
SELECT anio, 'Médicos' AS serie, medicos_por_100k_hab AS valor FROM ${colegiados_serie}
UNION ALL SELECT anio, 'Enfermeros', enfermeros_por_100k_hab FROM ${colegiados_serie}
ORDER BY anio, serie
```

```sql edades
SELECT 'Menores de 35' AS edad, 1 AS orden, menores_35 AS medicos FROM ${colegiados_es}
UNION ALL SELECT '35 a 44', 2, (SELECT de_35_44 FROM mother.primaria_colegiados WHERE nivel = 'pais' AND anio = (SELECT max(anio) FROM mother.primaria_colegiados))
UNION ALL SELECT '45 a 54', 3, (SELECT de_45_54 FROM mother.primaria_colegiados WHERE nivel = 'pais' AND anio = (SELECT max(anio) FROM mother.primaria_colegiados))
UNION ALL SELECT '55 a 64', 4, de_55_64 FROM ${colegiados_es}
UNION ALL SELECT '65 a 69', 5, de_65_69 FROM ${colegiados_es}
UNION ALL SELECT '70 y más', 6, de_70_mas FROM ${colegiados_es}
ORDER BY orden
```

In {colegiados_es[0]?.anio} Spain had {formatNumber(colegiados_es[0]?.medicos, 0)} registered doctors, {formatNumber(colegiados_es[0]?.medicos_por_100k_hab, 0)} per 100,000 inhabitants, {formatNumber(colegiados_es[0]?.mujeres_pct, 1)} % of them women. {formatNumber(colegiados_es[0]?.de_55_mas_pct, 1)} % are aged 55 or over and {formatNumber(colegiados_es[0]?.de_65_mas_pct, 1)} % are 65 or over. Medical associations also include retired doctors who remain registered, so the figure is higher than that of practising doctors.

<LineChart
    data={colegiados_serie_largo}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='#,##0'
    legend=true
    colorPalette={['#b45309', '#1d4ed8']}
    yAxisTitle="per 100,000 inhabitants"
    title="Registered doctors and nurses per 100,000 inhabitants"
/>

<BarChart
    data={edades}
    x=edad
    y=medicos
    sort=false
    yFmt='#,##0'
    fillColor="#1d4ed8"
    title="Registered doctors by age ({colegiados_es[0]?.anio})"
/>

```sql relevo_prov
SELECT c.cod AS cod_prov, c.nombre AS provincia, t.ruta, c.de_55_mas_pct, c.de_65_mas_pct, c.relevo_por_100, c.medicos, c.medicos_por_100k_hab
FROM mother.primaria_colegiados c
JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = c.cod
WHERE c.nivel = 'provincia' AND c.anio = (SELECT max(anio) FROM mother.primaria_colegiados)
ORDER BY c.de_55_mas_pct DESC
```

```sql relevo_extremos
SELECT arg_max(provincia, de_55_mas_pct) AS max_prov, max(de_55_mas_pct) AS max_pct,
       arg_min(provincia, de_55_mas_pct) AS min_prov, min(de_55_mas_pct) AS min_pct,
       count(*) FILTER (WHERE relevo_por_100 < 100) AS n_bajo_100
FROM ${relevo_prov}
```

<MapaEspana
    data={relevo_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="de_55_mas_pct"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fff7ed', '#fb923c', '#9a3412']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'de_55_mas_pct', title: '% aged 55 or over', fmt: '0.0'},
        {id: 'de_65_mas_pct', title: '% aged 65 or over', fmt: '0.0'},
        {id: 'relevo_por_100', title: 'Under 35 per 100 aged 55-64', fmt: '#,##0'},
        {id: 'medicos_por_100k_hab', title: 'Doctors per 100,000 inhabitants', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Share of registered doctors aged 55 or over by province of registration ({colegiados_es[0]?.anio}): from {formatNumber(relevo_extremos[0]?.max_pct, 1)} % in {relevo_extremos[0]?.max_prov} to {formatNumber(relevo_extremos[0]?.min_pct, 1)} % in {relevo_extremos[0]?.min_prov}. INE, Statistics on Registered Health Professionals.</p>

To measure generational replacement, SpainFacts compares registered doctors under 35 with those aged 55 to 64, who will reach retirement age in the next ten years. In Spain there are {formatNumber(colegiados_es[0]?.relevo_por_100, 0)} young doctors for every 100 close to retirement; in {relevo_extremos[0]?.n_bajo_100} provinces there are fewer than 100. Young doctors register where they do their residency, which is concentrated in provinces with large hospitals.

<DataTable data={relevo_prov} link=ruta rows=10 search=true>
    <Column id=provincia title="Province" />
    <Column id=de_55_mas_pct title="Aged 55 or over (%)" fmt='0.0' contentType=bar barColor="#fed7aa" />
    <Column id=de_65_mas_pct title="Aged 65 or over (%)" fmt='0.0' />
    <Column id=relevo_por_100 title="Under 35 per 100 aged 55-64" fmt='#,##0' />
    <Column id=medicos_por_100k_hab title="Doctors per 100,000 inhabitants" fmt='#,##0' />
</DataTable>

### MIR residency places

```sql mir
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, CAST(anio AS INTEGER) AS anio, convocatoria, plazas_medicina, plazas_mfyc, mfyc_pct,
       medicos_55_64, plazas_mir_10_anios, cobertura_relevo_pct, anio_colegiados
FROM mother.primaria_mir
ORDER BY anio
```

```sql mir_ultimo
SELECT
    (SELECT anio FROM ${mir} ORDER BY anio DESC LIMIT 1) AS anio,
    (SELECT plazas_medicina FROM ${mir} ORDER BY anio DESC LIMIT 1) AS plazas,
    (SELECT cobertura_relevo_pct FROM ${mir} ORDER BY anio DESC LIMIT 1) AS cobertura,
    (SELECT medicos_55_64 FROM ${mir} ORDER BY anio DESC LIMIT 1) AS medicos_55_64,
    (SELECT anio_colegiados FROM ${mir} ORDER BY anio DESC LIMIT 1) AS anio_colegiados,
    (SELECT anio FROM ${mir} WHERE plazas_mfyc IS NOT NULL ORDER BY anio DESC LIMIT 1) AS anio_mfyc,
    (SELECT plazas_mfyc FROM ${mir} WHERE plazas_mfyc IS NOT NULL ORDER BY anio DESC LIMIT 1) AS mfyc,
    (SELECT mfyc_pct FROM ${mir} WHERE plazas_mfyc IS NOT NULL ORDER BY anio DESC LIMIT 1) AS mfyc_pct,
    (SELECT plazas_medicina FROM ${mir} ORDER BY anio LIMIT 1) AS plazas_ini,
    (SELECT anio FROM ${mir} ORDER BY anio LIMIT 1) AS anio_ini
```

```sql mir_largo
SELECT anio_txt, anio, 'Medicina Familiar y Comunitaria' AS especialidad, plazas_mfyc AS plazas FROM ${mir} WHERE plazas_mfyc IS NOT NULL
UNION ALL
SELECT anio_txt, anio, 'Otras especialidades', plazas_medicina - plazas_mfyc FROM ${mir} WHERE plazas_mfyc IS NOT NULL
UNION ALL
SELECT anio_txt, anio, 'Sin desglose', plazas_medicina FROM ${mir} WHERE plazas_mfyc IS NULL
ORDER BY anio, especialidad
```

The {mir_ultimo[0]?.anio} MIR call offers {formatNumber(mir_ultimo[0]?.plazas, 0)} specialist medical training places, compared with {formatNumber(mir_ultimo[0]?.plazas_ini, 0)} in {mir_ultimo[0]?.anio_ini}. Family and Community Medicine is the specialty with the most places: {formatNumber(mir_ultimo[0]?.mfyc, 0)} in {mir_ultimo[0]?.anio_mfyc}, {formatNumber(mir_ultimo[0]?.mfyc_pct, 1)} % of the total.

<BarChart
    data={mir_largo}
    x=anio_txt
    y=plazas
    series=especialidad
    type=stacked
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e', '#94a3b8', '#cbd5e1']}
    legend=true
    title="MIR places offered by exam year"
/>

Ten cohorts like that of {mir_ultimo[0]?.anio} would add up to {formatNumber(mir_ultimo[0]?.plazas / 0.1, 0)} specialists, {formatNumber(mir_ultimo[0]?.cobertura, 0)} % of the {formatNumber(mir_ultimo[0]?.medicos_55_64, 0)} registered doctors aged 55 to 64 in {mir_ultimo[0]?.anio_colegiados}. This is an optimistic own calculation: it does not discount residents who drop out, emigrate or do not work in public healthcare, nor does it count doctors trained abroad who come to Spain.

<p class="text-xs text-gray-500"><em>Caveat: figures copied by hand.</em> Places: Ministry of Health press releases with the offer of each Specialised Health Training call (the {mir_ultimo[0]?.anio} release does not give the places for Family and Community Medicine). Own calculation: MIR places × 10 ÷ registered doctors aged 55 to 64 (INE) × 100. Method in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md">docs/elaboracion-propia/primaria.md</a> (Spanish).</p>

More on waiting lists, doctors and total health spending in [Health](/en/sociedad/salud), and on private healthcare and outsourcing in [Public and private](/en/sociedad/publico-privado).

---

## Sources and notes

- **[Ministry of Health – Key Indicators of the National Health System (INCLASNS)](https://inclasns.sanidad.gob.es/)**: primary care doctors and nurses per 1,000 assigned people, consultations per person, primary care and hospital emergencies, and Health Barometer indicators (appointment within 24-48 hours, rating of care, satisfaction), by region and year. Primary care data come from the **[Primary Care Information System (SIAP)](https://www.sanidad.gob.es/estadEstudios/sistInfSanit/atPrimariaUrgExtraH/siapActividad/home.htm)**; Barometer data, from the **[Health Barometer](https://www.sanidad.gob.es/estadEstudios/estadisticas/BarometroSanitario/home_BS.htm)** (Ministry of Health and CIS). If an indicator repeats in every region exactly the value of the previous year, that year is discarded (this happens with primary care doctors in the latest year).
- **[Ministry of Health – Public Health Expenditure Statistics](https://www.sanidad.gob.es/estadEstudios/estadisticas/inforRecopilaciones/gastoSanitario2005/home.htm)**: consolidated spending of each region by functional classification (tables 3.4.01 to 3.4.17).
- **[Ministry of Health – Catalogue of Primary Care Centres of the National Health System](https://www.sanidad.gob.es/estadEstudios/estadisticas/sisInfSanSNS/ofertaRecursos/centrosSalud/home.htm)**: health centres, local surgeries and basic health areas.
- **[INE – Statistics on Registered Health Professionals](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736176781&idp=1254735573175)**: registered doctors by province, age and sex (tables [79766](https://www.ine.es/jaxi/Tabla.htm?tpx=79766) and [75013](https://www.ine.es/jaxi/Tabla.htm?tpx=75013)) and series of registered doctors and nurses ([30719](https://www.ine.es/jaxi/Tabla.htm?tpx=30719), [30726](https://www.ine.es/jaxi/Tabla.htm?tpx=30726)).
- **Ministry of Health – press releases on the Specialised Health Training offer** ([2021](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5277), [2022](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5642), [2023](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5995), [2024](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6165), [2025](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6484), [2026](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6723)). <em>Caveat: figures copied by hand from the ministry's press releases.</em>
- **Eurostat**: [hlth_rs_physcat](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_physcat/default/table) (general practitioners), [hlth_rs_prs2](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_prs2/default/table) (practising doctors and nurses), [hlth_hc_phys](https://ec.europa.eu/eurostat/databrowser/view/hlth_hc_phys/default/table) (doctor consultations) and [hlth_silc_08](https://ec.europa.eu/eurostat/databrowser/view/hlth_silc_08/default/table) (unmet medical needs).
- **Own calculation:** workload (consultations per primary care doctor per working day), the replacement index (doctors under 35 per 100 aged 55 to 64) and the coverage of replacement by MIR places; method and limitations in [docs/elaboracion-propia/primaria.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md) (Spanish). Euros deflated with the INE general CPI; populations from the INE municipal register.

<LastRefreshed prefix="Data updated" />
