---
title: Atención primaria, urxencias e profesionais sanitarios
description: "A porta de entrada á sanidade pública: canto se tarda en conseguir cita co médico de familia, cantos médicos e enfermeiras hai nos centros de saúde, cantas consultas atende cada médico ao día, urxencias, gasto en primaria e farmacia por comunidade, médicos que se xubilan e prazas MIR, comparado con Europa."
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

# 🏥 Atención primaria, urxencias e profesionais sanitarios

O centro de saúde é a porta de entrada á sanidade pública: alí atenden a maioría das consultas e desde alí derívase ao especialista e ao hospital. Esta páxina reúne o que publican o Ministerio de Sanidade, o INE e Eurostat sobre canto se tarda en ver o médico de familia, cantos profesionais hai, canto traballan, canto se gasta e quen substituirá os médicos que se xubilan. As listas de espera para o especialista e para operarse están en [Saúde](/gl/sociedad/salud#listas-de-espera); a sanidade privada, en [Público e privado](/gl/sociedad/publico-privado#sanidade).

<Grid cols=3>
    <KpiCard
        title="Cita co médico de familia en 24-48 horas"
        value={ap_ultimo[0]?.cita}
        formattedValue="{formatNumber(ap_ultimo[0]?.cita, 1)} %"
        period="dos que pediron cita conseguírona o mesmo día ou o seguinte · {ap_ultimo[0]?.anio_cita}"
        direction="positive-up"
        source="Barómetro Sanitario"
        sparklineData={cita_serie.map(d => ({...d, y: d.cita_24_48h_pct}))}
    />
    <KpiCard
        title="Consultas por médico de familia e día"
        value={ap_ultimo[0]?.presion}
        formattedValue="{formatNumber(ap_ultimo[0]?.presion, 1)}"
        period="consultas por médico e día laborable en {ap_ultimo[0]?.anio_presion} · elaboración propia"
        source="Ministerio de Sanidade (SIAP)"
        sparklineData={presion_serie.map(d => ({...d, y: d.consultas_por_medico_dia}))}
    />
    <KpiCard
        title="Gasto en atención primaria"
        value={gasto_ultimo[0]?.gasto_ap_eur_hab_real}
        formattedValue="{formatNumber(gasto_ultimo[0]?.gasto_ap_eur_hab_real, 0)} € por hab."
        period="{formatNumber(gasto_ultimo[0]?.ap_pct, 1)} % do gasto sanitario das comunidades en {gasto_ultimo[0]?.anio} · euros de {gasto_ultimo[0]?.anio_base}"
        source="Ministerio de Sanidade (EGSP)"
        sparklineData={gasto_es.map(d => ({...d, y: d.gasto_ap_eur_hab_real}))}
    />
    <KpiCard
        title="Médicos de primaria"
        value={ap_ultimo[0]?.medicos}
        formattedValue="{formatNumber(ap_ultimo[0]?.medicos, 2)} por 1.000 hab."
        period="médicos de familia e pediatras por 1.000 persoas asignadas · {formatNumber(ap_ultimo[0]?.enfermeras, 2)} enfermeiras"
        source="Ministerio de Sanidade (SIAP)"
        sparklineData={ap_es.filter(d => d.medicos_ap_por_1000_asig != null).map(d => ({...d, y: d.medicos_ap_por_1000_asig}))}
    />
    <KpiCard
        title="Satisfacción coa sanidade pública"
        value={ap_ultimo[0]?.satisfaccion}
        formattedValue="{formatNumber(ap_ultimo[0]?.satisfaccion, 2)} sobre 10"
        period="{formatNumber(ap_ultimo[0]?.valoracion_ap, 1)} % valora ben ou moi ben o seu médico de familia"
        direction="positive-up"
        source="Barómetro Sanitario"
        sparklineData={ap_es.filter(d => d.satisfaccion_sistema != null).map(d => ({...d, y: d.satisfaccion_sistema}))}
    />
    <KpiCard
        title="Médicos de 55 anos ou máis"
        value={colegiados_es[0]?.de_55_mas_pct}
        formattedValue="{formatNumber(colegiados_es[0]?.de_55_mas_pct, 1)} %"
        period="dos {formatNumber(colegiados_es[0]?.medicos, 0)} médicos colexiados en {colegiados_es[0]?.anio}"
        source="INE"
    />
</Grid>

## Canto se tarda en ver o médico de familia?

O Barómetro Sanitario pregunta a quen pediu cita co seu médico de familia da sanidade pública cando a conseguiu. En {ap_ultimo[0]?.anio_cita}, o {formatNumber(ap_ultimo[0]?.cita, 1)} % tívoa o mesmo día ou o día seguinte; en {ap_ultimo[0]?.anio_cita_ini} era o {formatNumber(ap_ultimo[0]?.cita_ini, 1)} %. O Barómetro non se fixo en 2020 nin en 2021.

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
    yAxisTitle="% dos que pediron cita"
    title="Persoas que conseguiron cita co médico de familia o mesmo día ou o seguinte (%)"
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
    title="Cita co médico de familia en 24-48 horas por comunidade ({cita_ccaa[0]?.anio}, %)"
/>

Por comunidades vai do {formatNumber(cita_extremos[0]?.max_cita, 1)} % en {cita_extremos[0]?.max_com} ao {formatNumber(cita_extremos[0]?.min_cita, 1)} % en {cita_extremos[0]?.min_com}. É unha enquisa: nas comunidades pequenas responden poucas persoas e a cifra varía dun ano a outro.

<DataTable data={cita_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade" />
    <Column id=cita title="Cita en 24-48 h (%)" fmt='0.0' contentType=bar barColor="#99f6e4" />
    <Column id=valoracion title="Valora ben o seu médico de familia (%)" fmt='0.0' />
    <Column id=satisfaccion title="Satisfacción coa sanidade pública (1-10)" fmt='0.00' />
</DataTable>

### Quen non pode esperar

Eurostat pregunta en toda a UE se no último ano a persoa deixou de facer un exame ou tratamento médico que necesitaba e por que. A gráfica mostra a porcentaxe que o atribúe á lista de espera.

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
    yAxisTitle="% de 16 e máis anos"
    title="Necesidades de atención médica non cubertas pola lista de espera (%)"
/>

<p class="text-xs text-gray-500">En {espera_ue_ultimo[0]?.anio}, o {formatNumber(espera_ue_ultimo[0]?.es, 1)} % dos maiores de 16 anos en España dixo que quedara sen un exame médico que necesitaba pola lista de espera ({formatNumber(espera_ue_ultimo[0]?.es_2019, 1)} % en 2019; media da UE: {formatNumber(espera_ue_ultimo[0]?.ue, 1)} %). Enquisa de condicións de vida (EU-SILC), Eurostat hlth_silc_08. Inclúe calquera atención médica, non só a primaria.</p>

Unha parte de quen pode paga un seguro privado: no Barómetro Sanitario a poboación con seguro médico privado (individual ou de empresa) pasou do {formatNumber(seguro_es[0]?.ini, 1)} % en {seguro_es[0]?.anio_ini} ao {formatNumber(seguro_es[0]?.ult, 1)} % en {seguro_es[0]?.anio_ult}. O detalle por comunidade está en [Público e privado](/gl/sociedad/publico-privado#sanidade).

```sql seguro_es
SELECT
    min(anio) AS anio_ini, max(anio) AS anio_ult,
    arg_min(seguro_privado_pct, anio) AS ini, arg_max(seguro_privado_pct, anio) AS ult
FROM mother.sanidad_privada_seguros_barometro
WHERE cod_ccaa = '00'
```

## Cantos médicos e enfermeiras hai nos centros de saúde?

En {ap_es.filter(d => d.medicos_ap_por_1000_asig != null).slice(-1)[0]?.anio} había {formatNumber(ap_ultimo[0]?.medicos, 2)} médicos de familia e pediatras por cada 1.000 persoas con tarxeta sanitaria asignada, fronte a {formatNumber(ap_ultimo[0]?.medicos_2004, 2)} en 2004, e {formatNumber(ap_ultimo[0]?.enfermeras, 2)} enfermeiras. É dicir, unhas {formatNumber(1000 / ap_ultimo[0]?.medicos, 0)} persoas por médico de primaria.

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
    yAxisTitle="por 1.000 persoas asignadas"
    title="Médicos e enfermeiras de atención primaria por 1.000 persoas asignadas"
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
    <Column id=comunidad title="Comunidade" />
    <Column id=medicos title="Médicos por 1.000 asignados" fmt='0.00' contentType=bar barColor="#bfdbfe" />
    <Column id=enfermeras title="Enfermeiras por 1.000 asignados" fmt='0.00' contentType=bar barColor="#fde68a" />
    <Column id=enf_medico title="Enfermeiras por médico" fmt='0.00' />
</DataTable>

<p class="text-xs text-gray-500">Datos de {personal_ccaa[0]?.anio}. Médicos de familia e pediatras dos equipos de atención primaria, sen residentes nin prazas só de urxencias; a poboación é a que ten tarxeta sanitaria asignada a un centro de saúde. As comunidades con moita poboación rural e dispersa necesitan máis profesionais por habitante para cubrir os seus consultorios. Desde 2020 hai unha ruptura de serie en Cataluña pola revisión dos seus datos de persoal.</p>

### Centros de saúde e consultorios

```sql centros_es
SELECT anio, centros_salud, consultorios, zonas_basicas, habitantes_por_zona_basica FROM mother.primaria_centros WHERE nivel = 'pais'
```

O catálogo do Ministerio de Sanidade de {centros_es[0]?.anio} conta {formatNumber(centros_es[0]?.centros_salud, 0)} centros de saúde e {formatNumber(centros_es[0]?.consultorios, 0)} consultorios locais en {formatNumber(centros_es[0]?.zonas_basicas, 0)} zonas básicas de saúde, uns {formatNumber(centros_es[0]?.habitantes_por_zona_basica, 0)} habitantes por zona. Os consultorios, pequenos e case sempre en vilas e aldeas, son o {formatNumber(centros_es[0]?.consultorios / (centros_es[0]?.consultorios + centros_es[0]?.centros_salud) / 0.01, 0)} % dos centros.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Sanidade, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'consultorios_por_100k_hab', title: 'Consultorios por 100.000 hab.', fmt: '#,##0'},
        {id: 'centros_salud_por_100k_hab', title: 'Centros de saúde por 100.000 hab.', fmt: '#,##0.0'},
        {id: 'consultorios', title: 'Consultorios', fmt: '#,##0'},
        {id: 'centros_salud', title: 'Centros de saúde', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Consultorios locais por 100.000 habitantes por provincia ({centros_es[0]?.anio}). Catálogo de Centros de Atención Primaria do SNS; poboación do padrón do INE.</p>

### Comparado con Europa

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

Con {formatNumber(europa_es[0]?.gen_es, 0)} médicos xeneralistas por 100.000 habitantes ({europa_es[0]?.anio_gen}), España ocupa o posto {europa_es[0]?.puesto_gen} de {europa_es[0]?.n_gen} países da UE con dato. En enfermaría hai {formatNumber(europa_es[0]?.enf_es, 2)} enfermeiras por cada médico en exercicio ({europa_es[0]?.anio_enf}), posto {europa_es[0]?.puesto_enf} de {europa_es[0]?.n_enf} países con dato.

<BarChart
    data={gen_paises}
    x=pais
    y=generalistas
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#b91c1c', '#1d4ed8', '#94a3b8']}
    yAxisTitle="por 100.000 habitantes"
    title="Médicos xeneralistas por 100.000 habitantes na UE (último ano con dato)"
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
    yAxisTitle="enfermeiras por médico"
    title="Enfermeiras por cada médico en exercicio na UE (último ano con dato)"
/>

<p class="text-xs text-gray-500">Eurostat: médicos xeneralistas (general practitioners) de hlth_rs_physcat e médicos e enfermeiras que exercen de hlth_rs_prs2. Cada país clasifica os seus xeneralistas á súa maneira (nalgúns países inclúen médicos sen especialidade), así que as comparacións son aproximadas. Eurostat non calcula a media da UE para estes indicadores.</p>

## Cantas consultas atende cada médico?

En {ap_ultimo[0]?.anio_consultas} cada persoa asignada a un centro de saúde tivo de media {formatNumber(ap_ultimo[0]?.consultas_med, 1)} consultas co médico de familia ou o pediatra e {formatNumber(ap_ultimo[0]?.consultas_enf, 1)} coa enfermeira ({formatNumber(ap_ultimo[0]?.consultas_med_2007, 1)} consultas médicas en 2007). SpainFacts calcula con eses datos a **presión asistencial**: cantas consultas atende de media cada médico de primaria nun día laborable. En {ap_ultimo[0]?.anio_presion} saen {formatNumber(ap_ultimo[0]?.presion, 1)}.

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
    yAxisTitle="consultas por persoa e ano"
    title="Consultas de atención primaria por persoa asignada e ano"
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
    title="Consultas por médico de primaria e día laborable por comunidade ({presion_ccaa[0]?.anio}, elaboración propia)"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir do SIAP (Indicadores Clave do SNS): consultas de medicina por persoa asignada ÷ médicos de familia e pediatras por persoa asignada ÷ días laborables do ano (luns a venres menos 14 festivos). É unha media: inclúe consultas no centro e no domicilio, non separa medicina de familia e pediatría e non desconta vacacións, baixas nin prazas vacantes, así que cada médico en activo atende na práctica máis consultas. A cifra de Cataluña está afectada pola ruptura de serie do seu persoal desde 2020. Método en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md">docs/elaboracion-propia/primaria.md</a> (en castelán).</p>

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
    yAxisTitle="consultas por habitante e ano"
    title="Consultas ao médico (familia ou especialista) por habitante e ano na UE (último ano con dato desde 2015)"
/>

<p class="text-xs text-gray-500">Eurostat hlth_hc_phys (serie histórica, ata 2021): consultas a médicos xeneralistas e especialistas, públicos e privados, fóra do ingreso hospitalario. Non é comparable coa frecuentación do SIAP, que só conta a primaria pública.</p>

## Urxencias

```sql urg_serie
SELECT anio, 'Urgencias de primaria (por 1.000 asignados)' AS serie, urgencias_ap_por_1000_hab AS valor FROM ${ap_es} WHERE urgencias_ap_por_1000_hab IS NOT NULL
UNION ALL
SELECT anio, 'Urgencias hospitalarias (por 1.000 habitantes)', urgencias_hosp_por_1000_hab FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL
ORDER BY anio, serie
```

En {ap_ultimo[0]?.anio_urg} os hospitais atenderon {formatNumber(ap_ultimo[0]?.urg_hosp, 0)} urxencias por cada 1.000 habitantes ({formatNumber(ap_ultimo[0]?.urg_hosp_2004, 0)} en 2004) e os servizos de urxencia da primaria (puntos de atención continuada e urxencias no domicilio), {formatNumber(ap_ultimo[0]?.urg_ap, 0)} por 1.000 persoas asignadas. As dúas caeron en 2020, coa pandemia; en 2019 eran {formatNumber(ap_es.find(d => d.anio === 2019)?.urgencias_hosp_por_1000_hab, 0)} e {formatNumber(ap_es.find(d => d.anio === 2019)?.urgencias_ap_por_1000_hab, 0)}.

<LineChart
    data={urg_serie}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='#,##0'
    legend=true
    colorPalette={['#0f766e', '#b91c1c']}
    yAxisTitle="por 1.000"
    title="Urxencias atendidas por 1.000 habitantes"
/>

```sql urg_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.urgencias_hosp_por_1000_hab AS hosp, p.urgencias_ap_por_1000_hab AS ap, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE urgencias_hosp_por_1000_hab IS NOT NULL)
ORDER BY hosp DESC
```

<DataTable data={urg_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade" />
    <Column id=hosp title="Urxencias hospitalarias por 1.000 hab." fmt='#,##0' contentType=bar barColor="#fecaca" />
    <Column id=ap title="Urxencias de primaria por 1.000 asignados" fmt='#,##0' contentType=bar barColor="#99f6e4" />
</DataTable>

<p class="text-xs text-gray-500">Datos de {urg_ccaa[0]?.anio}. As urxencias hospitalarias inclúen as dos hospitais públicos e privados; as de primaria, as das quendas de urxencia e atención continuada dos centros de saúde e as atendidas no domicilio. Cada comunidade organiza de forma distinta as súas urxencias extrahospitalarias (algunhas a través do 061 ou do 112), o que explica parte das diferenzas.</p>

## Canto se gasta na primaria?

En {gasto_ultimo[0]?.anio} (último ano con dato{#if gasto_ultimo[0]?.provisional}, provisional{/if}) as comunidades autónomas gastaron {formatNumber(gasto_ultimo[0]?.gasto_ap_eur_hab_real, 0)} euros por habitante en atención primaria (euros de {gasto_ultimo[0]?.anio_base}), o {formatNumber(gasto_ultimo[0]?.ap_pct, 1)} % do seu gasto sanitario. En {gasto_ultimo[0]?.anio_ini} era o {formatNumber(gasto_ultimo[0]?.ap_pct_ini, 1)} %. O peso dos hospitais e a atención especializada subiu do {formatNumber(gasto_ultimo[0]?.hospital_pct_ini, 1)} % ao {formatNumber(gasto_ultimo[0]?.hospital_pct, 1)} %, e o da farmacia de receita baixou do {formatNumber(gasto_ultimo[0]?.farmacia_pct_ini, 1)} % ao {formatNumber(gasto_ultimo[0]?.farmacia_pct, 1)} %.

O Plan de Acción de Atención Primaria e Comunitaria 2022-2023, aprobado polo Consello Interterritorial, fixou o obxectivo de dedicar á primaria o 25 % do gasto sanitario público. Coa clasificación funcional da Estatística de Gasto Sanitario Público, o conxunto das comunidades está a {formatNumber(gasto_ultimo[0]?.distancia_25, 1)} puntos desa cifra.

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
    yAxisTitle="% do gasto sanitario público"
    title="Peso da atención primaria e da farmacia no gasto sanitario das comunidades (%)"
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
    yAxisTitle="euros por habitante"
    title="Gasto das comunidades en atención primaria e en farmacia por habitante (euros de {gasto_ultimo[0]?.anio_base}, descontada a inflación)"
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
    title="Peso da atención primaria no gasto sanitario público por comunidade ({gasto_ccaa[0]?.anio}, %)"
/>

Por comunidades, a que máis dedica á primaria é {gasto_extremos[0]?.max_com} ({formatNumber(gasto_extremos[0]?.max_pct, 1)} %) e a que menos, {gasto_extremos[0]?.min_com} ({formatNumber(gasto_extremos[0]?.min_pct, 1)} %). Por habitante, o gasto en primaria vai de {formatNumber(gasto_extremos[0]?.min_hab, 0)} € en {gasto_extremos[0]?.min_hab_com} a {formatNumber(gasto_extremos[0]?.max_hab, 0)} € en {gasto_extremos[0]?.max_hab_com}.

<DataTable data={gasto_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade" />
    <Column id=ap_pct title="Primaria, % do gasto" fmt='0.0' contentType=bar barColor="#99f6e4" />
    <Column id=ap_hab title="Primaria, € por hab." fmt='#,##0' />
    <Column id=farmacia_hab title="Farmacia, € por hab." fmt='#,##0' />
    <Column id=farmacia_pct title="Farmacia, % do gasto" fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Estatística de Gasto Sanitario Público do Ministerio de Sanidade, clasificación funcional do gasto consolidado de cada comunidade: «servizos primarios de saúde» (centros de saúde, consultorios e atención continuada) e «farmacia» (receitas dispensadas en oficinas de farmacia; os medicamentos dos hospitais van no gasto hospitalario). Os dous últimos anos son provisionais. Euros de {gasto_ultimo[0]?.anio_base}, descontada a inflación co IPC do INE; poboación do padrón. Ceuta e Melilla non aparecen: a súa sanidade xestióna o Estado (INGESA). O obxectivo do 25 % adóitase medir con esta mesma clasificación, pero cada informe pode incluír ou non partidas como a farmacia de receita ou as urxencias.</p>

## Quen substituirá os médicos que se xubilan?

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

En {colegiados_es[0]?.anio} había en España {formatNumber(colegiados_es[0]?.medicos, 0)} médicos colexiados, {formatNumber(colegiados_es[0]?.medicos_por_100k_hab, 0)} por cada 100.000 habitantes, o {formatNumber(colegiados_es[0]?.mujeres_pct, 1)} % mulleres. O {formatNumber(colegiados_es[0]?.de_55_mas_pct, 1)} % ten 55 anos ou máis e o {formatNumber(colegiados_es[0]?.de_65_mas_pct, 1)} %, 65 ou máis. Nos colexios están tamén os médicos xubilados que seguen colexiados, así que a cifra é maior que a de médicos en exercicio.

<LineChart
    data={colegiados_serie_largo}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='#,##0'
    legend=true
    colorPalette={['#b45309', '#1d4ed8']}
    yAxisTitle="por 100.000 habitantes"
    title="Médicos e enfermeiros colexiados por 100.000 habitantes"
/>

<BarChart
    data={edades}
    x=edad
    y=medicos
    sort=false
    yFmt='#,##0'
    fillColor="#1d4ed8"
    title="Médicos colexiados por idade ({colegiados_es[0]?.anio})"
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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'de_55_mas_pct', title: '% de 55 anos ou máis', fmt: '0.0'},
        {id: 'de_65_mas_pct', title: '% de 65 anos ou máis', fmt: '0.0'},
        {id: 'relevo_por_100', title: 'Menores de 35 por cada 100 de 55-64', fmt: '#,##0'},
        {id: 'medicos_por_100k_hab', title: 'Médicos por 100.000 hab.', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Porcentaxe de médicos colexiados de 55 anos ou máis por provincia de colexiación ({colegiados_es[0]?.anio}): do {formatNumber(relevo_extremos[0]?.max_pct, 1)} % en {relevo_extremos[0]?.max_prov} ao {formatNumber(relevo_extremos[0]?.min_pct, 1)} % en {relevo_extremos[0]?.min_prov}. INE, Estatística de Profesionais Sanitarios Colexiados.</p>

Para medir o relevo, SpainFacts compara os médicos colexiados menores de 35 anos cos de 55 a 64, que chegarán á idade de xubilación nos próximos dez anos. En España hai {formatNumber(colegiados_es[0]?.relevo_por_100, 0)} mozos por cada 100 próximos a xubilarse; en {relevo_extremos[0]?.n_bajo_100} provincias hai menos de 100. Os médicos novos colexíanse onde fan a residencia, que se concentra nas provincias con grandes hospitais.

<DataTable data={relevo_prov} link=ruta rows=10 search=true>
    <Column id=provincia title="Provincia" />
    <Column id=de_55_mas_pct title="55 anos ou máis (%)" fmt='0.0' contentType=bar barColor="#fed7aa" />
    <Column id=de_65_mas_pct title="65 anos ou máis (%)" fmt='0.0' />
    <Column id=relevo_por_100 title="Menores de 35 por cada 100 de 55-64" fmt='#,##0' />
    <Column id=medicos_por_100k_hab title="Médicos por 100.000 hab." fmt='#,##0' />
</DataTable>

### Prazas MIR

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

A convocatoria MIR de {mir_ultimo[0]?.anio} ofrece {formatNumber(mir_ultimo[0]?.plazas, 0)} prazas de formación de médicos especialistas, fronte a {formatNumber(mir_ultimo[0]?.plazas_ini, 0)} en {mir_ultimo[0]?.anio_ini}. Medicina Familiar e Comunitaria é a especialidade con máis prazas: {formatNumber(mir_ultimo[0]?.mfyc, 0)} en {mir_ultimo[0]?.anio_mfyc}, o {formatNumber(mir_ultimo[0]?.mfyc_pct, 1)} % do total.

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
    title="Prazas MIR ofertadas por ano de exame"
/>

Dez promocións como a de {mir_ultimo[0]?.anio} sumarían {formatNumber(mir_ultimo[0]?.plazas / 0.1, 0)} especialistas, o {formatNumber(mir_ultimo[0]?.cobertura, 0)} % dos {formatNumber(mir_ultimo[0]?.medicos_55_64, 0)} médicos colexiados de 55 a 64 anos en {mir_ultimo[0]?.anio_colegiados}. É un cálculo de elaboración propia e optimista: non desconta os residentes que abandonan, os que emigran nin os que non exercen na sanidade pública, nin conta os médicos formados no estranxeiro que chegan a España.

<p class="text-xs text-gray-500"><em>Aviso: cifras copiadas a man.</em> Prazas: notas de prensa do Ministerio de Sanidade coa oferta de cada convocatoria de Formación Sanitaria Especializada (a de {mir_ultimo[0]?.anio} non dá as prazas de Medicina Familiar e Comunitaria). Elaboración propia: prazas MIR × 10 ÷ médicos colexiados de 55 a 64 anos (INE) × 100. Método en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md">docs/elaboracion-propia/primaria.md</a> (en castelán).</p>

Máis sobre listas de espera, médicos e gasto sanitario total en [Saúde](/gl/sociedad/salud), e sobre a sanidade privada e os concertos en [Público e privado](/gl/sociedad/publico-privado).

---

## Fontes e notas

- **[Ministerio de Sanidade – Indicadores Clave do SNS (INCLASNS)](https://inclasns.sanidad.gob.es/)**: médicos e enfermeiras de atención primaria por 1.000 persoas asignadas, consultas por persoa, urxencias de primaria e hospitalarias, e os indicadores do Barómetro Sanitario (cita en 24-48 horas, valoración da atención, satisfacción), por comunidade e ano. Os datos de primaria veñen do **[Sistema de Información de Atención Primaria (SIAP)](https://www.sanidad.gob.es/estadEstudios/sistInfSanit/atPrimariaUrgExtraH/siapActividad/home.htm)**; os do Barómetro, do **[Barómetro Sanitario](https://www.sanidad.gob.es/estadEstudios/estadisticas/BarometroSanitario/home_BS.htm)** (Ministerio de Sanidade e CIS). Se un indicador repite en todas as comunidades exactamente o valor do ano anterior, ese ano descártase (pasa cos médicos de primaria no último ano).
- **[Ministerio de Sanidade – Estatística de Gasto Sanitario Público](https://www.sanidad.gob.es/estadEstudios/estadisticas/inforRecopilaciones/gastoSanitario2005/home.htm)**: gasto consolidado de cada comunidade por clasificación funcional (táboas 3.4.01 a 3.4.17).
- **[Ministerio de Sanidade – Catálogo de Centros de Atención Primaria do SNS](https://www.sanidad.gob.es/estadEstudios/estadisticas/sisInfSanSNS/ofertaRecursos/centrosSalud/home.htm)**: centros de saúde, consultorios e zonas básicas.
- **[INE – Estatística de Profesionais Sanitarios Colexiados](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736176781&idp=1254735573175)**: médicos colexiados por provincia, idade e sexo (táboas [79766](https://www.ine.es/jaxi/Tabla.htm?tpx=79766) e [75013](https://www.ine.es/jaxi/Tabla.htm?tpx=75013)) e series de médicos e enfermeiros colexiados ([30719](https://www.ine.es/jaxi/Tabla.htm?tpx=30719), [30726](https://www.ine.es/jaxi/Tabla.htm?tpx=30726)).
- **Ministerio de Sanidade – notas de prensa da oferta de Formación Sanitaria Especializada** ([2021](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5277), [2022](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5642), [2023](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5995), [2024](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6165), [2025](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6484), [2026](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6723)). <em>Aviso: cifras copiadas a man das notas de prensa do ministerio.</em>
- **Eurostat**: [hlth_rs_physcat](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_physcat/default/table) (médicos xeneralistas), [hlth_rs_prs2](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_prs2/default/table) (médicos e enfermeiras que exercen), [hlth_hc_phys](https://ec.europa.eu/eurostat/databrowser/view/hlth_hc_phys/default/table) (consultas ao médico) e [hlth_silc_08](https://ec.europa.eu/eurostat/databrowser/view/hlth_silc_08/default/table) (necesidades médicas non cubertas).
- **Elaboración propia:** a presión asistencial (consultas por médico de primaria e día laborable), o índice de relevo (médicos menores de 35 por cada 100 de 55 a 64) e a cobertura do relevo polas prazas MIR; método e limitacións en [docs/elaboracion-propia/primaria.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md) (en castelán). Euros deflactados co IPC xeral do INE; poboacións do padrón do INE.

<LastRefreshed prefix="Datos actualizados" />
