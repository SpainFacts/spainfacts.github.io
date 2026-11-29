---
title: Atenció primària, urgències i professionals sanitaris
description: "La porta d'entrada a la sanitat pública: quant es triga a aconseguir cita amb el metge de família, quants metges i infermeres hi ha als centres de salut, quantes consultes atén cada metge al dia, urgències, despesa en primària i farmàcia per comunitat, metges que es jubilen i places MIR, comparat amb Europa."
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

# 🏥 Atenció primària, urgències i professionals sanitaris

El centre de salut és la porta d'entrada a la sanitat pública: s'hi atenen la majoria de les consultes i des d'allà es deriva a l'especialista i a l'hospital. Aquesta pàgina recull el que publiquen el Ministeri de Sanitat, l'INE i Eurostat sobre quant es triga a veure el metge de família, quants professionals hi ha, quant treballen, quant es gasta i qui rellevarà els metges que es jubilen. Les llistes d'espera per a l'especialista i per operar-se són a [Salut](/ca/sociedad/salud#llistes-despera); la sanitat privada, a [Públic i privat](/ca/sociedad/publico-privado#sanitat).

<Grid cols=3>
    <KpiCard
        title="Cita amb el metge de família en 24-48 hores"
        value={ap_ultimo[0]?.cita}
        formattedValue="{formatNumber(ap_ultimo[0]?.cita, 1)} %"
        period="dels qui van demanar cita la van aconseguir el mateix dia o l'endemà · {ap_ultimo[0]?.anio_cita}"
        direction="positive-up"
        source="Baròmetre Sanitari"
        sparklineData={cita_serie.map(d => ({...d, y: d.cita_24_48h_pct}))}
    />
    <KpiCard
        title="Consultes per metge de família i dia"
        value={ap_ultimo[0]?.presion}
        formattedValue="{formatNumber(ap_ultimo[0]?.presion, 1)}"
        period="consultes per metge i dia feiner el {ap_ultimo[0]?.anio_presion} · elaboració pròpia"
        source="Ministeri de Sanitat (SIAP)"
        sparklineData={presion_serie.map(d => ({...d, y: d.consultas_por_medico_dia}))}
    />
    <KpiCard
        title="Despesa en atenció primària"
        value={gasto_ultimo[0]?.gasto_ap_eur_hab_real}
        formattedValue="{formatNumber(gasto_ultimo[0]?.gasto_ap_eur_hab_real, 0)} € per hab."
        period="{formatNumber(gasto_ultimo[0]?.ap_pct, 1)} % de la despesa sanitària de les comunitats el {gasto_ultimo[0]?.anio} · euros de {gasto_ultimo[0]?.anio_base}"
        source="Ministeri de Sanitat (EGSP)"
        sparklineData={gasto_es.map(d => ({...d, y: d.gasto_ap_eur_hab_real}))}
    />
    <KpiCard
        title="Metges de primària"
        value={ap_ultimo[0]?.medicos}
        formattedValue="{formatNumber(ap_ultimo[0]?.medicos, 2)} per 1.000 hab."
        period="metges de família i pediatres per 1.000 persones assignades · {formatNumber(ap_ultimo[0]?.enfermeras, 2)} infermeres"
        source="Ministeri de Sanitat (SIAP)"
        sparklineData={ap_es.filter(d => d.medicos_ap_por_1000_asig != null).map(d => ({...d, y: d.medicos_ap_por_1000_asig}))}
    />
    <KpiCard
        title="Satisfacció amb la sanitat pública"
        value={ap_ultimo[0]?.satisfaccion}
        formattedValue="{formatNumber(ap_ultimo[0]?.satisfaccion, 2)} sobre 10"
        period="{formatNumber(ap_ultimo[0]?.valoracion_ap, 1)} % valora bé o molt bé el seu metge de família"
        direction="positive-up"
        source="Baròmetre Sanitari"
        sparklineData={ap_es.filter(d => d.satisfaccion_sistema != null).map(d => ({...d, y: d.satisfaccion_sistema}))}
    />
    <KpiCard
        title="Metges de 55 anys o més"
        value={colegiados_es[0]?.de_55_mas_pct}
        formattedValue="{formatNumber(colegiados_es[0]?.de_55_mas_pct, 1)} %"
        period="dels {formatNumber(colegiados_es[0]?.medicos, 0)} metges col·legiats el {colegiados_es[0]?.anio}"
        source="INE"
    />
</Grid>

## Quant es triga a veure el metge de família?

El Baròmetre Sanitari pregunta als qui van demanar cita amb el seu metge de família de la sanitat pública quan la van aconseguir. El {ap_ultimo[0]?.anio_cita}, el {formatNumber(ap_ultimo[0]?.cita, 1)} % la va tenir el mateix dia o l'endemà; el {ap_ultimo[0]?.anio_cita_ini} era el {formatNumber(ap_ultimo[0]?.cita_ini, 1)} %. El Baròmetre no es va fer el 2020 ni el 2021.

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
    yAxisTitle="% dels qui van demanar cita"
    title="Persones que van aconseguir cita amb el metge de família el mateix dia o l'endemà (%)"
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
    title="Cita amb el metge de família en 24-48 hores per comunitat ({cita_ccaa[0]?.anio}, %)"
/>

Per comunitats va del {formatNumber(cita_extremos[0]?.max_cita, 1)} % a {cita_extremos[0]?.max_com} al {formatNumber(cita_extremos[0]?.min_cita, 1)} % a {cita_extremos[0]?.min_com}. És una enquesta: a les comunitats petites respon poca gent i la xifra varia d'un any a l'altre.

<DataTable data={cita_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat" />
    <Column id=cita title="Cita en 24-48 h (%)" fmt='0.0' contentType=bar barColor="#99f6e4" />
    <Column id=valoracion title="Valora bé el seu metge de família (%)" fmt='0.0' />
    <Column id=satisfaccion title="Satisfacció amb la sanitat pública (1-10)" fmt='0.00' />
</DataTable>

### Qui no pot esperar

Eurostat pregunta a tota la UE si en l'últim any la persona va deixar de fer-se un examen o tractament mèdic que necessitava i per què. El gràfic mostra el percentatge que ho atribueix a la llista d'espera.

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
    yAxisTitle="% de 16 anys i més"
    title="Necessitats d'atenció mèdica no cobertes per la llista d'espera (%)"
/>

<p class="text-xs text-gray-500">El {espera_ue_ultimo[0]?.anio}, el {formatNumber(espera_ue_ultimo[0]?.es, 1)} % dels majors de 16 anys a Espanya va dir que s'havia quedat sense un examen mèdic que necessitava per la llista d'espera ({formatNumber(espera_ue_ultimo[0]?.es_2019, 1)} % el 2019; mitjana de la UE: {formatNumber(espera_ue_ultimo[0]?.ue, 1)} %). Enquesta de condicions de vida (EU-SILC), Eurostat hlth_silc_08. Inclou qualsevol atenció mèdica, no només la primària.</p>

Una part dels qui poden paguen una assegurança privada: al Baròmetre Sanitari la població amb assegurança mèdica privada (individual o d'empresa) va passar del {formatNumber(seguro_es[0]?.ini, 1)} % el {seguro_es[0]?.anio_ini} al {formatNumber(seguro_es[0]?.ult, 1)} % el {seguro_es[0]?.anio_ult}. El detall per comunitat és a [Públic i privat](/ca/sociedad/publico-privado#sanitat).

```sql seguro_es
SELECT
    min(anio) AS anio_ini, max(anio) AS anio_ult,
    arg_min(seguro_privado_pct, anio) AS ini, arg_max(seguro_privado_pct, anio) AS ult
FROM mother.sanidad_privada_seguros_barometro
WHERE cod_ccaa = '00'
```

## Quants metges i infermeres hi ha als centres de salut?

El {ap_es.filter(d => d.medicos_ap_por_1000_asig != null).slice(-1)[0]?.anio} hi havia {formatNumber(ap_ultimo[0]?.medicos, 2)} metges de família i pediatres per cada 1.000 persones amb targeta sanitària assignada, davant de {formatNumber(ap_ultimo[0]?.medicos_2004, 2)} el 2004, i {formatNumber(ap_ultimo[0]?.enfermeras, 2)} infermeres. És a dir, unes {formatNumber(1000 / ap_ultimo[0]?.medicos, 0)} persones per metge de primària.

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
    yAxisTitle="per 1.000 persones assignades"
    title="Metges i infermeres d'atenció primària per 1.000 persones assignades"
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
    <Column id=comunidad title="Comunitat" />
    <Column id=medicos title="Metges per 1.000 assignats" fmt='0.00' contentType=bar barColor="#bfdbfe" />
    <Column id=enfermeras title="Infermeres per 1.000 assignats" fmt='0.00' contentType=bar barColor="#fde68a" />
    <Column id=enf_medico title="Infermeres per metge" fmt='0.00' />
</DataTable>

<p class="text-xs text-gray-500">Dades del {personal_ccaa[0]?.anio}. Metges de família i pediatres dels equips d'atenció primària, sense residents ni places només d'urgències; la població és la que té targeta sanitària assignada a un centre de salut. Les comunitats amb molta població rural i dispersa necessiten més professionals per habitant per cobrir els seus consultoris. Des del 2020 hi ha una ruptura de sèrie a Catalunya per la revisió de les seves dades de personal.</p>

### Centres de salut i consultoris

```sql centros_es
SELECT anio, centros_salud, consultorios, zonas_basicas, habitantes_por_zona_basica FROM mother.primaria_centros WHERE nivel = 'pais'
```

El catàleg del Ministeri de Sanitat del {centros_es[0]?.anio} compta {formatNumber(centros_es[0]?.centros_salud, 0)} centres de salut i {formatNumber(centros_es[0]?.consultorios, 0)} consultoris locals en {formatNumber(centros_es[0]?.zonas_basicas, 0)} zones bàsiques de salut, uns {formatNumber(centros_es[0]?.habitantes_por_zona_basica, 0)} habitants per zona. Els consultoris, petits i gairebé sempre en pobles, són el {formatNumber(centros_es[0]?.consultorios / (centros_es[0]?.consultorios + centros_es[0]?.centros_salud) / 0.01, 0)} % dels centres.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri de Sanitat, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'consultorios_por_100k_hab', title: 'Consultoris per 100.000 hab.', fmt: '#,##0'},
        {id: 'centros_salud_por_100k_hab', title: 'Centres de salut per 100.000 hab.', fmt: '#,##0.0'},
        {id: 'consultorios', title: 'Consultoris', fmt: '#,##0'},
        {id: 'centros_salud', title: 'Centres de salut', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Consultoris locals per 100.000 habitants per província ({centros_es[0]?.anio}). Catàleg de Centres d'Atenció Primària del SNS; població del padró de l'INE.</p>

### Comparat amb Europa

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

Amb {formatNumber(europa_es[0]?.gen_es, 0)} metges generalistes per 100.000 habitants ({europa_es[0]?.anio_gen}), Espanya ocupa el lloc {europa_es[0]?.puesto_gen} de {europa_es[0]?.n_gen} països de la UE amb dada. En infermeria hi ha {formatNumber(europa_es[0]?.enf_es, 2)} infermeres per cada metge en exercici ({europa_es[0]?.anio_enf}), lloc {europa_es[0]?.puesto_enf} de {europa_es[0]?.n_enf} països amb dada.

<BarChart
    data={gen_paises}
    x=pais
    y=generalistas
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#b91c1c', '#1d4ed8', '#94a3b8']}
    yAxisTitle="per 100.000 habitants"
    title="Metges generalistes per 100.000 habitants a la UE (últim any amb dada)"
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
    yAxisTitle="infermeres per metge"
    title="Infermeres per cada metge en exercici a la UE (últim any amb dada)"
/>

<p class="text-xs text-gray-500">Eurostat: metges generalistes (general practitioners) de hlth_rs_physcat i metges i infermeres que exerceixen de hlth_rs_prs2. Cada país classifica els seus generalistes a la seva manera (en alguns països inclouen metges sense especialitat), així que les comparacions són aproximades. Eurostat no calcula la mitjana de la UE per a aquests indicadors.</p>

## Quantes consultes atén cada metge?

El {ap_ultimo[0]?.anio_consultas} cada persona assignada a un centre de salut va tenir de mitjana {formatNumber(ap_ultimo[0]?.consultas_med, 1)} consultes amb el metge de família o el pediatre i {formatNumber(ap_ultimo[0]?.consultas_enf, 1)} amb la infermera ({formatNumber(ap_ultimo[0]?.consultas_med_2007, 1)} consultes mèdiques el 2007). SpainFacts calcula amb aquestes dades la **pressió assistencial**: quantes consultes atén de mitjana cada metge de primària en un dia feiner. El {ap_ultimo[0]?.anio_presion} en surten {formatNumber(ap_ultimo[0]?.presion, 1)}.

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
    yAxisTitle="consultes per persona i any"
    title="Consultes d'atenció primària per persona assignada i any"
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
    title="Consultes per metge de primària i dia feiner per comunitat ({presion_ccaa[0]?.anio}, elaboració pròpia)"
/>

<p class="text-xs text-gray-500">Elaboració pròpia a partir del SIAP (Indicadors Clau del SNS): consultes de medicina per persona assignada ÷ metges de família i pediatres per persona assignada ÷ dies feiners de l'any (dilluns a divendres menys 14 festius). És una mitjana: inclou consultes al centre i a domicili, no separa medicina de família i pediatria i no descompta vacances, baixes ni places vacants, així que cada metge en actiu atén a la pràctica més consultes. La xifra de Catalunya està afectada per la ruptura de sèrie del seu personal des del 2020. Mètode a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md">docs/elaboracion-propia/primaria.md</a> (en castellà).</p>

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
    yAxisTitle="consultes per habitant i any"
    title="Consultes al metge (família o especialista) per habitant i any a la UE (últim any amb dada des del 2015)"
/>

<p class="text-xs text-gray-500">Eurostat hlth_hc_phys (sèrie històrica, fins al 2021): consultes a metges generalistes i especialistes, públics i privats, fora de l'ingrés hospitalari. No és comparable amb la freqüentació del SIAP, que només compta la primària pública.</p>

## Urgències

```sql urg_serie
SELECT anio, 'Urgencias de primaria (por 1.000 asignados)' AS serie, urgencias_ap_por_1000_hab AS valor FROM ${ap_es} WHERE urgencias_ap_por_1000_hab IS NOT NULL
UNION ALL
SELECT anio, 'Urgencias hospitalarias (por 1.000 habitantes)', urgencias_hosp_por_1000_hab FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL
ORDER BY anio, serie
```

El {ap_ultimo[0]?.anio_urg} els hospitals van atendre {formatNumber(ap_ultimo[0]?.urg_hosp, 0)} urgències per cada 1.000 habitants ({formatNumber(ap_ultimo[0]?.urg_hosp_2004, 0)} el 2004) i els serveis d'urgència de la primària (punts d'atenció continuada i urgències a domicili), {formatNumber(ap_ultimo[0]?.urg_ap, 0)} per 1.000 persones assignades. Totes dues van caure el 2020, amb la pandèmia; el 2019 eren {formatNumber(ap_es.find(d => d.anio === 2019)?.urgencias_hosp_por_1000_hab, 0)} i {formatNumber(ap_es.find(d => d.anio === 2019)?.urgencias_ap_por_1000_hab, 0)}.

<LineChart
    data={urg_serie}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='#,##0'
    legend=true
    colorPalette={['#0f766e', '#b91c1c']}
    yAxisTitle="per 1.000"
    title="Urgències ateses per 1.000 habitants"
/>

```sql urg_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.urgencias_hosp_por_1000_hab AS hosp, p.urgencias_ap_por_1000_hab AS ap, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE urgencias_hosp_por_1000_hab IS NOT NULL)
ORDER BY hosp DESC
```

<DataTable data={urg_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat" />
    <Column id=hosp title="Urgències hospitalàries per 1.000 hab." fmt='#,##0' contentType=bar barColor="#fecaca" />
    <Column id=ap title="Urgències de primària per 1.000 assignats" fmt='#,##0' contentType=bar barColor="#99f6e4" />
</DataTable>

<p class="text-xs text-gray-500">Dades del {urg_ccaa[0]?.anio}. Les urgències hospitalàries inclouen les dels hospitals públics i privats; les de primària, les dels torns d'urgència i atenció continuada dels centres de salut i les ateses a domicili. Cada comunitat organitza de manera diferent les seves urgències extrahospitalàries (algunes a través del 061 o del 112), cosa que explica part de les diferències.</p>

## Quant es gasta en la primària?

El {gasto_ultimo[0]?.anio} (últim any amb dada{#if gasto_ultimo[0]?.provisional}, provisional{/if}) les comunitats autònomes van gastar {formatNumber(gasto_ultimo[0]?.gasto_ap_eur_hab_real, 0)} euros per habitant en atenció primària (euros de {gasto_ultimo[0]?.anio_base}), el {formatNumber(gasto_ultimo[0]?.ap_pct, 1)} % de la seva despesa sanitària. El {gasto_ultimo[0]?.anio_ini} era el {formatNumber(gasto_ultimo[0]?.ap_pct_ini, 1)} %. El pes dels hospitals i l'atenció especialitzada va pujar del {formatNumber(gasto_ultimo[0]?.hospital_pct_ini, 1)} % al {formatNumber(gasto_ultimo[0]?.hospital_pct, 1)} %, i el de la farmàcia de recepta va baixar del {formatNumber(gasto_ultimo[0]?.farmacia_pct_ini, 1)} % al {formatNumber(gasto_ultimo[0]?.farmacia_pct, 1)} %.

El Pla d'Acció d'Atenció Primària i Comunitària 2022-2023, aprovat pel Consell Interterritorial, va fixar l'objectiu de dedicar a la primària el 25 % de la despesa sanitària pública. Amb la classificació funcional de l'Estadística de Despesa Sanitària Pública, el conjunt de les comunitats està a {formatNumber(gasto_ultimo[0]?.distancia_25, 1)} punts d'aquesta xifra.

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
    yAxisTitle="% de la despesa sanitària pública"
    title="Pes de l'atenció primària i de la farmàcia en la despesa sanitària de les comunitats (%)"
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
    yAxisTitle="euros per habitant"
    title="Despesa de les comunitats en atenció primària i en farmàcia per habitant (euros de {gasto_ultimo[0]?.anio_base}, descomptada la inflació)"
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
    title="Pes de l'atenció primària en la despesa sanitària pública per comunitat ({gasto_ccaa[0]?.anio}, %)"
/>

Per comunitats, la que més dedica a la primària és {gasto_extremos[0]?.max_com} ({formatNumber(gasto_extremos[0]?.max_pct, 1)} %) i la que menys, {gasto_extremos[0]?.min_com} ({formatNumber(gasto_extremos[0]?.min_pct, 1)} %). Per habitant, la despesa en primària va de {formatNumber(gasto_extremos[0]?.min_hab, 0)} € a {gasto_extremos[0]?.min_hab_com} a {formatNumber(gasto_extremos[0]?.max_hab, 0)} € a {gasto_extremos[0]?.max_hab_com}.

<DataTable data={gasto_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat" />
    <Column id=ap_pct title="Primària, % de la despesa" fmt='0.0' contentType=bar barColor="#99f6e4" />
    <Column id=ap_hab title="Primària, € per hab." fmt='#,##0' />
    <Column id=farmacia_hab title="Farmàcia, € per hab." fmt='#,##0' />
    <Column id=farmacia_pct title="Farmàcia, % de la despesa" fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Estadística de Despesa Sanitària Pública del Ministeri de Sanitat, classificació funcional de la despesa consolidada de cada comunitat: «serveis primaris de salut» (centres de salut, consultoris i atenció continuada) i «farmàcia» (receptes dispensades a oficines de farmàcia; els medicaments dels hospitals van a la despesa hospitalària). Els dos últims anys són provisionals. Euros de {gasto_ultimo[0]?.anio_base}, descomptada la inflació amb l'IPC de l'INE; població del padró. Ceuta i Melilla no hi apareixen: la seva sanitat la gestiona l'Estat (INGESA). L'objectiu del 25 % se sol mesurar amb aquesta mateixa classificació, però cada informe pot incloure o no partides com la farmàcia de recepta o les urgències.</p>

## Qui rellevarà els metges que es jubilen?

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

El {colegiados_es[0]?.anio} hi havia a Espanya {formatNumber(colegiados_es[0]?.medicos, 0)} metges col·legiats, {formatNumber(colegiados_es[0]?.medicos_por_100k_hab, 0)} per cada 100.000 habitants, el {formatNumber(colegiados_es[0]?.mujeres_pct, 1)} % dones. El {formatNumber(colegiados_es[0]?.de_55_mas_pct, 1)} % té 55 anys o més i el {formatNumber(colegiados_es[0]?.de_65_mas_pct, 1)} %, 65 o més. Als col·legis hi ha també els metges jubilats que continuen col·legiats, així que la xifra és més alta que la de metges en exercici.

<LineChart
    data={colegiados_serie_largo}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='#,##0'
    legend=true
    colorPalette={['#b45309', '#1d4ed8']}
    yAxisTitle="per 100.000 habitants"
    title="Metges i infermers col·legiats per 100.000 habitants"
/>

<BarChart
    data={edades}
    x=edad
    y=medicos
    sort=false
    yFmt='#,##0'
    fillColor="#1d4ed8"
    title="Metges col·legiats per edat ({colegiados_es[0]?.anio})"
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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'de_55_mas_pct', title: '% de 55 anys o més', fmt: '0.0'},
        {id: 'de_65_mas_pct', title: '% de 65 anys o més', fmt: '0.0'},
        {id: 'relevo_por_100', title: 'Menors de 35 per cada 100 de 55-64', fmt: '#,##0'},
        {id: 'medicos_por_100k_hab', title: 'Metges per 100.000 hab.', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Percentatge de metges col·legiats de 55 anys o més per província de col·legiació ({colegiados_es[0]?.anio}): del {formatNumber(relevo_extremos[0]?.max_pct, 1)} % a {relevo_extremos[0]?.max_prov} al {formatNumber(relevo_extremos[0]?.min_pct, 1)} % a {relevo_extremos[0]?.min_prov}. INE, Estadística de Professionals Sanitaris Col·legiats.</p>

Per mesurar el relleu, SpainFacts compara els metges col·legiats menors de 35 anys amb els de 55 a 64, que arribaran a l'edat de jubilació en els propers deu anys. A Espanya hi ha {formatNumber(colegiados_es[0]?.relevo_por_100, 0)} joves per cada 100 a prop de jubilar-se; en {relevo_extremos[0]?.n_bajo_100} províncies n'hi ha menys de 100. Els metges joves es col·legien on fan la residència, que es concentra a les províncies amb grans hospitals.

<DataTable data={relevo_prov} link=ruta rows=10 search=true>
    <Column id=provincia title="Província" />
    <Column id=de_55_mas_pct title="55 anys o més (%)" fmt='0.0' contentType=bar barColor="#fed7aa" />
    <Column id=de_65_mas_pct title="65 anys o més (%)" fmt='0.0' />
    <Column id=relevo_por_100 title="Menors de 35 per cada 100 de 55-64" fmt='#,##0' />
    <Column id=medicos_por_100k_hab title="Metges per 100.000 hab." fmt='#,##0' />
</DataTable>

### Places MIR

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

La convocatòria MIR del {mir_ultimo[0]?.anio} ofereix {formatNumber(mir_ultimo[0]?.plazas, 0)} places de formació de metges especialistes, davant de {formatNumber(mir_ultimo[0]?.plazas_ini, 0)} el {mir_ultimo[0]?.anio_ini}. Medicina Familiar i Comunitària és l'especialitat amb més places: {formatNumber(mir_ultimo[0]?.mfyc, 0)} el {mir_ultimo[0]?.anio_mfyc}, el {formatNumber(mir_ultimo[0]?.mfyc_pct, 1)} % del total.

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
    title="Places MIR ofertes per any d'examen"
/>

Deu promocions com la del {mir_ultimo[0]?.anio} sumarien {formatNumber(mir_ultimo[0]?.plazas / 0.1, 0)} especialistes, el {formatNumber(mir_ultimo[0]?.cobertura, 0)} % dels {formatNumber(mir_ultimo[0]?.medicos_55_64, 0)} metges col·legiats de 55 a 64 anys el {mir_ultimo[0]?.anio_colegiados}. És un càlcul d'elaboració pròpia i optimista: no descompta els residents que abandonen, els que emigren ni els que no exerceixen a la sanitat pública, ni compta els metges formats a l'estranger que arriben a Espanya.

<p class="text-xs text-gray-500"><em>Avís: xifres copiades a mà.</em> Places: notes de premsa del Ministeri de Sanitat amb l'oferta de cada convocatòria de Formació Sanitària Especialitzada (la del {mir_ultimo[0]?.anio} no dona les places de Medicina Familiar i Comunitària). Elaboració pròpia: places MIR × 10 ÷ metges col·legiats de 55 a 64 anys (INE) × 100. Mètode a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md">docs/elaboracion-propia/primaria.md</a> (en castellà).</p>

Més sobre llistes d'espera, metges i despesa sanitària total a [Salut](/ca/sociedad/salud), i sobre la sanitat privada i els concerts a [Públic i privat](/ca/sociedad/publico-privado).

---

## Fonts i notes

- **[Ministeri de Sanitat – Indicadors Clau del SNS (INCLASNS)](https://inclasns.sanidad.gob.es/)**: metges i infermeres d'atenció primària per 1.000 persones assignades, consultes per persona, urgències de primària i hospitalàries, i els indicadors del Baròmetre Sanitari (cita en 24-48 hores, valoració de l'atenció, satisfacció), per comunitat i any. Les dades de primària vénen del **[Sistema d'Informació d'Atenció Primària (SIAP)](https://www.sanidad.gob.es/estadEstudios/sistInfSanit/atPrimariaUrgExtraH/siapActividad/home.htm)**; les del Baròmetre, del **[Baròmetre Sanitari](https://www.sanidad.gob.es/estadEstudios/estadisticas/BarometroSanitario/home_BS.htm)** (Ministeri de Sanitat i CIS). Si un indicador repeteix a totes les comunitats exactament el valor de l'any anterior, aquell any es descarta (passa amb els metges de primària l'últim any).
- **[Ministeri de Sanitat – Estadística de Despesa Sanitària Pública](https://www.sanidad.gob.es/estadEstudios/estadisticas/inforRecopilaciones/gastoSanitario2005/home.htm)**: despesa consolidada de cada comunitat per classificació funcional (taules 3.4.01 a 3.4.17).
- **[Ministeri de Sanitat – Catàleg de Centres d'Atenció Primària del SNS](https://www.sanidad.gob.es/estadEstudios/estadisticas/sisInfSanSNS/ofertaRecursos/centrosSalud/home.htm)**: centres de salut, consultoris i zones bàsiques.
- **[INE – Estadística de Professionals Sanitaris Col·legiats](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736176781&idp=1254735573175)**: metges col·legiats per província, edat i sexe (taules [79766](https://www.ine.es/jaxi/Tabla.htm?tpx=79766) i [75013](https://www.ine.es/jaxi/Tabla.htm?tpx=75013)) i sèries de metges i infermers col·legiats ([30719](https://www.ine.es/jaxi/Tabla.htm?tpx=30719), [30726](https://www.ine.es/jaxi/Tabla.htm?tpx=30726)).
- **Ministeri de Sanitat – notes de premsa de l'oferta de Formació Sanitària Especialitzada** ([2021](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5277), [2022](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5642), [2023](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5995), [2024](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6165), [2025](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6484), [2026](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6723)). <em>Avís: xifres copiades a mà de les notes de premsa del ministeri.</em>
- **Eurostat**: [hlth_rs_physcat](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_physcat/default/table) (metges generalistes), [hlth_rs_prs2](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_prs2/default/table) (metges i infermeres que exerceixen), [hlth_hc_phys](https://ec.europa.eu/eurostat/databrowser/view/hlth_hc_phys/default/table) (consultes al metge) i [hlth_silc_08](https://ec.europa.eu/eurostat/databrowser/view/hlth_silc_08/default/table) (necessitats mèdiques no cobertes).
- **Elaboració pròpia:** la pressió assistencial (consultes per metge de primària i dia feiner), l'índex de relleu (metges menors de 35 per cada 100 de 55 a 64) i la cobertura del relleu per les places MIR; mètode i limitacions a [docs/elaboracion-propia/primaria.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md) (en castellà). Euros deflactats amb l'IPC general de l'INE; poblacions del padró de l'INE.

<LastRefreshed prefix="Dades actualitzades" />
