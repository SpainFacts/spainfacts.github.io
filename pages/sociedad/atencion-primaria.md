---
title: Atención primaria, urgencias y profesionales sanitarios
description: "La puerta de entrada a la sanidad pública: cuánto se tarda en conseguir cita con el médico de familia, cuántos médicos y enfermeras hay en los centros de salud, cuántas consultas atiende cada médico al día, urgencias, gasto en primaria y farmacia por comunidad, médicos que se jubilan y plazas MIR, comparado con Europa."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# 🏥 Atención primaria, urgencias y profesionales sanitarios

El centro de salud es la puerta de entrada a la sanidad pública: allí se atienden la mayoría de las consultas y desde allí se deriva al especialista y al hospital. Esta página reúne lo que publican el Ministerio de Sanidad, el INE y Eurostat sobre cuánto se tarda en ver al médico de familia, cuántos profesionales hay, cuánto trabajan, cuánto se gasta y quién relevará a los médicos que se jubilan. Las listas de espera para el especialista y para operarse están en [Salud](/sociedad/salud#listas-de-espera); la sanidad privada, en [Público y privado](/sociedad/publico-privado#sanidad).

<Grid cols=3>
    <KpiCard
        title="Cita con el médico de familia en 24-48 horas"
        value={ap_ultimo[0]?.cita}
        formattedValue="{formatNumber(ap_ultimo[0]?.cita, 1)} %"
        period="de quienes pidieron cita la consiguieron el mismo día o al siguiente · {ap_ultimo[0]?.anio_cita}"
        direction="positive-up"
        source="Barómetro Sanitario"
        sparklineData={cita_serie.map(d => ({...d, y: d.cita_24_48h_pct}))}
    />
    <KpiCard
        title="Consultas por médico de familia y día"
        value={ap_ultimo[0]?.presion}
        formattedValue="{formatNumber(ap_ultimo[0]?.presion, 1)}"
        period="consultas por médico y día laborable en {ap_ultimo[0]?.anio_presion} · elaboración propia"
        source="Ministerio de Sanidad (SIAP)"
        sparklineData={presion_serie.map(d => ({...d, y: d.consultas_por_medico_dia}))}
    />
    <KpiCard
        title="Gasto en atención primaria"
        value={gasto_ultimo[0]?.gasto_ap_eur_hab_real}
        formattedValue="{formatNumber(gasto_ultimo[0]?.gasto_ap_eur_hab_real, 0)} € por hab."
        period="{formatNumber(gasto_ultimo[0]?.ap_pct, 1)} % del gasto sanitario de las comunidades en {gasto_ultimo[0]?.anio} · euros de {gasto_ultimo[0]?.anio_base}"
        source="Ministerio de Sanidad (EGSP)"
        sparklineData={gasto_es.map(d => ({...d, y: d.gasto_ap_eur_hab_real}))}
    />
    <KpiCard
        title="Médicos de primaria"
        value={ap_ultimo[0]?.medicos}
        formattedValue="{formatNumber(ap_ultimo[0]?.medicos, 2)} por 1.000 hab."
        period="médicos de familia y pediatras por 1.000 personas asignadas · {formatNumber(ap_ultimo[0]?.enfermeras, 2)} enfermeras"
        source="Ministerio de Sanidad (SIAP)"
        sparklineData={ap_es.filter(d => d.medicos_ap_por_1000_asig != null).map(d => ({...d, y: d.medicos_ap_por_1000_asig}))}
    />
    <KpiCard
        title="Satisfacción con la sanidad pública"
        value={ap_ultimo[0]?.satisfaccion}
        formattedValue="{formatNumber(ap_ultimo[0]?.satisfaccion, 2)} sobre 10"
        period="{formatNumber(ap_ultimo[0]?.valoracion_ap, 1)} % valora bien o muy bien a su médico de familia"
        direction="positive-up"
        source="Barómetro Sanitario"
        sparklineData={ap_es.filter(d => d.satisfaccion_sistema != null).map(d => ({...d, y: d.satisfaccion_sistema}))}
    />
    <KpiCard
        title="Médicos de 55 años o más"
        value={colegiados_es[0]?.de_55_mas_pct}
        formattedValue="{formatNumber(colegiados_es[0]?.de_55_mas_pct, 1)} %"
        period="de los {formatNumber(colegiados_es[0]?.medicos, 0)} médicos colegiados en {colegiados_es[0]?.anio}"
        source="INE"
    />
</Grid>

## ¿Cuánto se tarda en ver al médico de familia?

El Barómetro Sanitario pregunta a quienes pidieron cita con su médico de familia de la sanidad pública cuándo la consiguieron. En {ap_ultimo[0]?.anio_cita}, el {formatNumber(ap_ultimo[0]?.cita, 1)} % la tuvo el mismo día o al día siguiente; en {ap_ultimo[0]?.anio_cita_ini} era el {formatNumber(ap_ultimo[0]?.cita_ini, 1)} %. El Barómetro no se hizo en 2020 ni en 2021.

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
    yAxisTitle="% de quienes pidieron cita"
    title="Personas que consiguieron cita con el médico de familia el mismo día o al siguiente (%)"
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
    title="Cita con el médico de familia en 24-48 horas por comunidad ({cita_ccaa[0]?.anio}, %)"
/>

Por comunidades va del {formatNumber(cita_extremos[0]?.max_cita, 1)} % en {cita_extremos[0]?.max_com} al {formatNumber(cita_extremos[0]?.min_cita, 1)} % en {cita_extremos[0]?.min_com}. Es una encuesta: en las comunidades pequeñas responden pocas personas y la cifra varía de un año a otro.

<DataTable data={cita_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidad" />
    <Column id=cita title="Cita en 24-48 h (%)" fmt='0.0' contentType=bar barColor="#99f6e4" />
    <Column id=valoracion title="Valora bien a su médico de familia (%)" fmt='0.0' />
    <Column id=satisfaccion title="Satisfacción con la sanidad pública (1-10)" fmt='0.00' />
</DataTable>

### Quien no puede esperar

Eurostat pregunta en toda la UE si en el último año la persona dejó de hacerse un examen o tratamiento médico que necesitaba y por qué. La gráfica muestra el porcentaje que lo atribuye a la lista de espera.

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
    yAxisTitle="% de 16 y más años"
    title="Necesidades de atención médica no cubiertas por la lista de espera (%)"
/>

<p class="text-xs text-gray-500">En {espera_ue_ultimo[0]?.anio}, el {formatNumber(espera_ue_ultimo[0]?.es, 1)} % de los mayores de 16 años en España dijo haberse quedado sin un examen médico que necesitaba por la lista de espera ({formatNumber(espera_ue_ultimo[0]?.es_2019, 1)} % en 2019; media de la UE: {formatNumber(espera_ue_ultimo[0]?.ue, 1)} %). Encuesta de condiciones de vida (EU-SILC), Eurostat hlth_silc_08. Incluye cualquier atención médica, no solo la primaria.</p>

Una parte de quienes pueden pagan un seguro privado: en el Barómetro Sanitario la población con seguro médico privado (individual o de empresa) pasó del {formatNumber(seguro_es[0]?.ini, 1)} % en {seguro_es[0]?.anio_ini} al {formatNumber(seguro_es[0]?.ult, 1)} % en {seguro_es[0]?.anio_ult}. El detalle por comunidad está en [Público y privado](/sociedad/publico-privado#sanidad).

```sql seguro_es
SELECT
    min(anio) AS anio_ini, max(anio) AS anio_ult,
    arg_min(seguro_privado_pct, anio) AS ini, arg_max(seguro_privado_pct, anio) AS ult
FROM mother.sanidad_privada_seguros_barometro
WHERE cod_ccaa = '00'
```

## ¿Cuántos médicos y enfermeras hay en los centros de salud?

En {ap_es.filter(d => d.medicos_ap_por_1000_asig != null).slice(-1)[0]?.anio} había {formatNumber(ap_ultimo[0]?.medicos, 2)} médicos de familia y pediatras por cada 1.000 personas con tarjeta sanitaria asignada, frente a {formatNumber(ap_ultimo[0]?.medicos_2004, 2)} en 2004, y {formatNumber(ap_ultimo[0]?.enfermeras, 2)} enfermeras. Es decir, unas {formatNumber(1000 / ap_ultimo[0]?.medicos, 0)} personas por médico de primaria.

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
    yAxisTitle="por 1.000 personas asignadas"
    title="Médicos y enfermeras de atención primaria por 1.000 personas asignadas"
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
    <Column id=comunidad title="Comunidad" />
    <Column id=medicos title="Médicos por 1.000 asignados" fmt='0.00' contentType=bar barColor="#bfdbfe" />
    <Column id=enfermeras title="Enfermeras por 1.000 asignados" fmt='0.00' contentType=bar barColor="#fde68a" />
    <Column id=enf_medico title="Enfermeras por médico" fmt='0.00' />
</DataTable>

<p class="text-xs text-gray-500">Datos de {personal_ccaa[0]?.anio}. Médicos de familia y pediatras de los equipos de atención primaria, sin residentes ni plazas solo de urgencias; la población es la que tiene tarjeta sanitaria asignada a un centro de salud. Las comunidades con mucha población rural y dispersa necesitan más profesionales por habitante para cubrir sus consultorios. Desde 2020 hay una ruptura de serie en Cataluña por la revisión de sus datos de personal.</p>

### Centros de salud y consultorios

```sql centros_es
SELECT anio, centros_salud, consultorios, zonas_basicas, habitantes_por_zona_basica FROM mother.primaria_centros WHERE nivel = 'pais'
```

El catálogo del Ministerio de Sanidad de {centros_es[0]?.anio} cuenta {formatNumber(centros_es[0]?.centros_salud, 0)} centros de salud y {formatNumber(centros_es[0]?.consultorios, 0)} consultorios locales en {formatNumber(centros_es[0]?.zonas_basicas, 0)} zonas básicas de salud, unos {formatNumber(centros_es[0]?.habitantes_por_zona_basica, 0)} habitantes por zona. Los consultorios, pequeños y casi siempre en pueblos, son el {formatNumber(centros_es[0]?.consultorios / (centros_es[0]?.consultorios + centros_es[0]?.centros_salud) / 0.01, 0)} % de los centros.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Sanidad, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'consultorios_por_100k_hab', title: 'Consultorios por 100.000 hab.', fmt: '#,##0'},
        {id: 'centros_salud_por_100k_hab', title: 'Centros de salud por 100.000 hab.', fmt: '#,##0.0'},
        {id: 'consultorios', title: 'Consultorios', fmt: '#,##0'},
        {id: 'centros_salud', title: 'Centros de salud', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Consultorios locales por 100.000 habitantes por provincia ({centros_es[0]?.anio}). Catálogo de Centros de Atención Primaria del SNS; población del padrón del INE.</p>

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

Con {formatNumber(europa_es[0]?.gen_es, 0)} médicos generalistas por 100.000 habitantes ({europa_es[0]?.anio_gen}), España ocupa el puesto {europa_es[0]?.puesto_gen} de {europa_es[0]?.n_gen} países de la UE con dato. En enfermería hay {formatNumber(europa_es[0]?.enf_es, 2)} enfermeras por cada médico en ejercicio ({europa_es[0]?.anio_enf}), puesto {europa_es[0]?.puesto_enf} de {europa_es[0]?.n_enf} países con dato.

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
    title="Médicos generalistas por 100.000 habitantes en la UE (último año con dato)"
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
    yAxisTitle="enfermeras por médico"
    title="Enfermeras por cada médico en ejercicio en la UE (último año con dato)"
/>

<p class="text-xs text-gray-500">Eurostat: médicos generalistas (general practitioners) de hlth_rs_physcat y médicos y enfermeras que ejercen de hlth_rs_prs2. Cada país clasifica a sus generalistas a su manera (en algunos países incluyen a médicos sin especialidad), así que las comparaciones son aproximadas. Eurostat no calcula la media de la UE para estos indicadores.</p>

## ¿Cuántas consultas atiende cada médico?

En {ap_ultimo[0]?.anio_consultas} cada persona asignada a un centro de salud tuvo de media {formatNumber(ap_ultimo[0]?.consultas_med, 1)} consultas con el médico de familia o el pediatra y {formatNumber(ap_ultimo[0]?.consultas_enf, 1)} con la enfermera ({formatNumber(ap_ultimo[0]?.consultas_med_2007, 1)} consultas médicas en 2007). SpainFacts calcula con esos datos la **presión asistencial**: cuántas consultas atiende de media cada médico de primaria en un día laborable. En {ap_ultimo[0]?.anio_presion} salen {formatNumber(ap_ultimo[0]?.presion, 1)}.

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
    yAxisTitle="consultas por persona y año"
    title="Consultas de atención primaria por persona asignada y año"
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
    title="Consultas por médico de primaria y día laborable por comunidad ({presion_ccaa[0]?.anio}, elaboración propia)"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir del SIAP (Indicadores Clave del SNS): consultas de medicina por persona asignada ÷ médicos de familia y pediatras por persona asignada ÷ días laborables del año (lunes a viernes menos 14 festivos). Es una media: incluye consultas en el centro y a domicilio, no separa medicina de familia y pediatría y no descuenta vacaciones, bajas ni plazas vacantes, así que cada médico en activo atiende en la práctica más consultas. La cifra de Cataluña está afectada por la ruptura de serie de su personal desde 2020. Método en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md">docs/elaboracion-propia/primaria.md</a>.</p>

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
    yAxisTitle="consultas por habitante y año"
    title="Consultas al médico (familia o especialista) por habitante y año en la UE (último año con dato desde 2015)"
/>

<p class="text-xs text-gray-500">Eurostat hlth_hc_phys (serie histórica, hasta 2021): consultas a médicos generalistas y especialistas, públicos y privados, fuera del ingreso hospitalario. No es comparable con la frecuentación del SIAP, que solo cuenta la primaria pública.</p>

## Urgencias

```sql urg_serie
SELECT anio, 'Urgencias de primaria (por 1.000 asignados)' AS serie, urgencias_ap_por_1000_hab AS valor FROM ${ap_es} WHERE urgencias_ap_por_1000_hab IS NOT NULL
UNION ALL
SELECT anio, 'Urgencias hospitalarias (por 1.000 habitantes)', urgencias_hosp_por_1000_hab FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL
ORDER BY anio, serie
```

En {ap_ultimo[0]?.anio_urg} los hospitales atendieron {formatNumber(ap_ultimo[0]?.urg_hosp, 0)} urgencias por cada 1.000 habitantes ({formatNumber(ap_ultimo[0]?.urg_hosp_2004, 0)} en 2004) y los servicios de urgencia de la primaria (puntos de atención continuada y urgencias a domicilio), {formatNumber(ap_ultimo[0]?.urg_ap, 0)} por 1.000 personas asignadas. Las dos cayeron en 2020, con la pandemia; en 2019 eran {formatNumber(ap_es.find(d => d.anio === 2019)?.urgencias_hosp_por_1000_hab, 0)} y {formatNumber(ap_es.find(d => d.anio === 2019)?.urgencias_ap_por_1000_hab, 0)}.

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
    title="Urgencias atendidas por 1.000 habitantes"
/>

```sql urg_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.urgencias_hosp_por_1000_hab AS hosp, p.urgencias_ap_por_1000_hab AS ap, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE urgencias_hosp_por_1000_hab IS NOT NULL)
ORDER BY hosp DESC
```

<DataTable data={urg_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidad" />
    <Column id=hosp title="Urgencias hospitalarias por 1.000 hab." fmt='#,##0' contentType=bar barColor="#fecaca" />
    <Column id=ap title="Urgencias de primaria por 1.000 asignados" fmt='#,##0' contentType=bar barColor="#99f6e4" />
</DataTable>

<p class="text-xs text-gray-500">Datos de {urg_ccaa[0]?.anio}. Las urgencias hospitalarias incluyen las de hospitales públicos y privados; las de primaria, las de los turnos de urgencia y atención continuada de los centros de salud y las atendidas a domicilio. Cada comunidad organiza de forma distinta sus urgencias extrahospitalarias (algunas a través del 061 o del 112), lo que explica parte de las diferencias.</p>

## ¿Cuánto se gasta en la primaria?

En {gasto_ultimo[0]?.anio} (último año con dato{#if gasto_ultimo[0]?.provisional}, provisional{/if}) las comunidades autónomas gastaron {formatNumber(gasto_ultimo[0]?.gasto_ap_eur_hab_real, 0)} euros por habitante en atención primaria (euros de {gasto_ultimo[0]?.anio_base}), el {formatNumber(gasto_ultimo[0]?.ap_pct, 1)} % de su gasto sanitario. En {gasto_ultimo[0]?.anio_ini} era el {formatNumber(gasto_ultimo[0]?.ap_pct_ini, 1)} %. El peso de los hospitales y la atención especializada subió del {formatNumber(gasto_ultimo[0]?.hospital_pct_ini, 1)} % al {formatNumber(gasto_ultimo[0]?.hospital_pct, 1)} %, y el de la farmacia de receta bajó del {formatNumber(gasto_ultimo[0]?.farmacia_pct_ini, 1)} % al {formatNumber(gasto_ultimo[0]?.farmacia_pct, 1)} %.

El Plan de Acción de Atención Primaria y Comunitaria 2022-2023, aprobado por el Consejo Interterritorial, fijó el objetivo de dedicar a la primaria el 25 % del gasto sanitario público. Con la clasificación funcional de la Estadística de Gasto Sanitario Público, el conjunto de las comunidades está a {formatNumber(gasto_ultimo[0]?.distancia_25, 1)} puntos de esa cifra.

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
    yAxisTitle="% del gasto sanitario público"
    title="Peso de la atención primaria y de la farmacia en el gasto sanitario de las comunidades (%)"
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
    title="Gasto de las comunidades en atención primaria y en farmacia por habitante (euros de {gasto_ultimo[0]?.anio_base}, descontada la inflación)"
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
    title="Peso de la atención primaria en el gasto sanitario público por comunidad ({gasto_ccaa[0]?.anio}, %)"
/>

Por comunidades, la que más dedica a la primaria es {gasto_extremos[0]?.max_com} ({formatNumber(gasto_extremos[0]?.max_pct, 1)} %) y la que menos, {gasto_extremos[0]?.min_com} ({formatNumber(gasto_extremos[0]?.min_pct, 1)} %). Por habitante, el gasto en primaria va de {formatNumber(gasto_extremos[0]?.min_hab, 0)} € en {gasto_extremos[0]?.min_hab_com} a {formatNumber(gasto_extremos[0]?.max_hab, 0)} € en {gasto_extremos[0]?.max_hab_com}.

<DataTable data={gasto_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidad" />
    <Column id=ap_pct title="Primaria, % del gasto" fmt='0.0' contentType=bar barColor="#99f6e4" />
    <Column id=ap_hab title="Primaria, € por hab." fmt='#,##0' />
    <Column id=farmacia_hab title="Farmacia, € por hab." fmt='#,##0' />
    <Column id=farmacia_pct title="Farmacia, % del gasto" fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Estadística de Gasto Sanitario Público del Ministerio de Sanidad, clasificación funcional del gasto consolidado de cada comunidad: «servicios primarios de salud» (centros de salud, consultorios y atención continuada) y «farmacia» (recetas dispensadas en oficinas de farmacia; los medicamentos de los hospitales van en el gasto hospitalario). Los dos últimos años son provisionales. Euros de {gasto_ultimo[0]?.anio_base}, descontada la inflación con el IPC del INE; población del padrón. Ceuta y Melilla no aparecen: su sanidad la gestiona el Estado (INGESA). El objetivo del 25 % se suele medir con esta misma clasificación, pero cada informe puede incluir o no partidas como la farmacia de receta o las urgencias.</p>

## ¿Quién relevará a los médicos que se jubilan?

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

En {colegiados_es[0]?.anio} había en España {formatNumber(colegiados_es[0]?.medicos, 0)} médicos colegiados, {formatNumber(colegiados_es[0]?.medicos_por_100k_hab, 0)} por cada 100.000 habitantes, el {formatNumber(colegiados_es[0]?.mujeres_pct, 1)} % mujeres. El {formatNumber(colegiados_es[0]?.de_55_mas_pct, 1)} % tiene 55 años o más y el {formatNumber(colegiados_es[0]?.de_65_mas_pct, 1)} %, 65 o más. En los colegios están también los médicos jubilados que siguen colegiados, así que la cifra es mayor que la de médicos en ejercicio.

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
    title="Médicos y enfermeros colegiados por 100.000 habitantes"
/>

<BarChart
    data={edades}
    x=edad
    y=medicos
    sort=false
    yFmt='#,##0'
    fillColor="#1d4ed8"
    title="Médicos colegiados por edad ({colegiados_es[0]?.anio})"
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
        {id: 'de_55_mas_pct', title: '% de 55 años o más', fmt: '0.0'},
        {id: 'de_65_mas_pct', title: '% de 65 años o más', fmt: '0.0'},
        {id: 'relevo_por_100', title: 'Menores de 35 por cada 100 de 55-64', fmt: '#,##0'},
        {id: 'medicos_por_100k_hab', title: 'Médicos por 100.000 hab.', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Porcentaje de médicos colegiados de 55 años o más por provincia de colegiación ({colegiados_es[0]?.anio}): del {formatNumber(relevo_extremos[0]?.max_pct, 1)} % en {relevo_extremos[0]?.max_prov} al {formatNumber(relevo_extremos[0]?.min_pct, 1)} % en {relevo_extremos[0]?.min_prov}. INE, Estadística de Profesionales Sanitarios Colegiados.</p>

Para medir el relevo, SpainFacts compara los médicos colegiados menores de 35 años con los de 55 a 64, que llegarán a la edad de jubilación en los próximos diez años. En España hay {formatNumber(colegiados_es[0]?.relevo_por_100, 0)} jóvenes por cada 100 próximos a jubilarse; en {relevo_extremos[0]?.n_bajo_100} provincias hay menos de 100. Los médicos jóvenes se colegian donde hacen la residencia, que se concentra en las provincias con grandes hospitales.

<DataTable data={relevo_prov} link=ruta rows=10 search=true>
    <Column id=provincia title="Provincia" />
    <Column id=de_55_mas_pct title="55 años o más (%)" fmt='0.0' contentType=bar barColor="#fed7aa" />
    <Column id=de_65_mas_pct title="65 años o más (%)" fmt='0.0' />
    <Column id=relevo_por_100 title="Menores de 35 por cada 100 de 55-64" fmt='#,##0' />
    <Column id=medicos_por_100k_hab title="Médicos por 100.000 hab." fmt='#,##0' />
</DataTable>

### Plazas MIR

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

La convocatoria MIR de {mir_ultimo[0]?.anio} ofrece {formatNumber(mir_ultimo[0]?.plazas, 0)} plazas de formación de médicos especialistas, frente a {formatNumber(mir_ultimo[0]?.plazas_ini, 0)} en {mir_ultimo[0]?.anio_ini}. Medicina Familiar y Comunitaria es la especialidad con más plazas: {formatNumber(mir_ultimo[0]?.mfyc, 0)} en {mir_ultimo[0]?.anio_mfyc}, el {formatNumber(mir_ultimo[0]?.mfyc_pct, 1)} % del total.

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
    title="Plazas MIR ofertadas por año de examen"
/>

Diez promociones como la de {mir_ultimo[0]?.anio} sumarían {formatNumber(mir_ultimo[0]?.plazas / 0.1, 0)} especialistas, el {formatNumber(mir_ultimo[0]?.cobertura, 0)} % de los {formatNumber(mir_ultimo[0]?.medicos_55_64, 0)} médicos colegiados de 55 a 64 años en {mir_ultimo[0]?.anio_colegiados}. Es un cálculo de elaboración propia y optimista: no descuenta a los residentes que abandonan, a los que emigran ni a los que no ejercen en la sanidad pública, ni cuenta a los médicos formados en el extranjero que llegan a España.

<p class="text-xs text-gray-500"><em>Aviso: cifras copiadas a mano.</em> Plazas: notas de prensa del Ministerio de Sanidad con la oferta de cada convocatoria de Formación Sanitaria Especializada (la de {mir_ultimo[0]?.anio} no da las plazas de Medicina Familiar y Comunitaria). Elaboración propia: plazas MIR × 10 ÷ médicos colegiados de 55 a 64 años (INE) × 100. Método en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md">docs/elaboracion-propia/primaria.md</a>.</p>

Más sobre listas de espera, médicos y gasto sanitario total en [Salud](/sociedad/salud), y sobre la sanidad privada y los conciertos en [Público y privado](/sociedad/publico-privado).

---

## Fuentes y notas

- **[Ministerio de Sanidad – Indicadores Clave del SNS (INCLASNS)](https://inclasns.sanidad.gob.es/)**: médicos y enfermeras de atención primaria por 1.000 personas asignadas, consultas por persona, urgencias de primaria y hospitalarias, y los indicadores del Barómetro Sanitario (cita en 24-48 horas, valoración de la atención, satisfacción), por comunidad y año. Los datos de primaria vienen del **[Sistema de Información de Atención Primaria (SIAP)](https://www.sanidad.gob.es/estadEstudios/sistInfSanit/atPrimariaUrgExtraH/siapActividad/home.htm)**; los del Barómetro, del **[Barómetro Sanitario](https://www.sanidad.gob.es/estadEstudios/estadisticas/BarometroSanitario/home_BS.htm)** (Ministerio de Sanidad y CIS). Si un indicador repite en todas las comunidades exactamente el valor del año anterior, ese año se descarta (pasa con los médicos de primaria en el último año).
- **[Ministerio de Sanidad – Estadística de Gasto Sanitario Público](https://www.sanidad.gob.es/estadEstudios/estadisticas/inforRecopilaciones/gastoSanitario2005/home.htm)**: gasto consolidado de cada comunidad por clasificación funcional (tablas 3.4.01 a 3.4.17).
- **[Ministerio de Sanidad – Catálogo de Centros de Atención Primaria del SNS](https://www.sanidad.gob.es/estadEstudios/estadisticas/sisInfSanSNS/ofertaRecursos/centrosSalud/home.htm)**: centros de salud, consultorios y zonas básicas.
- **[INE – Estadística de Profesionales Sanitarios Colegiados](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736176781&idp=1254735573175)**: médicos colegiados por provincia, edad y sexo (tablas [79766](https://www.ine.es/jaxi/Tabla.htm?tpx=79766) y [75013](https://www.ine.es/jaxi/Tabla.htm?tpx=75013)) y series de médicos y enfermeros colegiados ([30719](https://www.ine.es/jaxi/Tabla.htm?tpx=30719), [30726](https://www.ine.es/jaxi/Tabla.htm?tpx=30726)).
- **Ministerio de Sanidad – notas de prensa de la oferta de Formación Sanitaria Especializada** ([2021](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5277), [2022](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5642), [2023](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5995), [2024](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6165), [2025](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6484), [2026](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6723)). <em>Aviso: cifras copiadas a mano de las notas de prensa del ministerio.</em>
- **Eurostat**: [hlth_rs_physcat](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_physcat/default/table) (médicos generalistas), [hlth_rs_prs2](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_prs2/default/table) (médicos y enfermeras que ejercen), [hlth_hc_phys](https://ec.europa.eu/eurostat/databrowser/view/hlth_hc_phys/default/table) (consultas al médico) y [hlth_silc_08](https://ec.europa.eu/eurostat/databrowser/view/hlth_silc_08/default/table) (necesidades médicas no cubiertas).
- **Elaboración propia:** la presión asistencial (consultas por médico de primaria y día laborable), el índice de relevo (médicos menores de 35 por cada 100 de 55 a 64) y la cobertura del relevo por las plazas MIR; método y limitaciones en [docs/elaboracion-propia/primaria.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md). Euros deflactados con el IPC general del INE; poblaciones del padrón del INE.

<LastRefreshed prefix="Datos actualizados" />
