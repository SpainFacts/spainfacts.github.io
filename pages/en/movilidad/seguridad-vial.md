---
title: Road safety
description: "Deaths and injuries in road traffic accidents in Spain since 1970: per inhabitant, per vehicle and per kilometre driven; who dies (pedestrians, motorcyclists, cyclists, drivers), on which roads and at what times, alcohol and drugs in drivers killed, provinces and regions, and the comparison with Europe and the 2030 target."
i18n_origen: 2443b162e1c2
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import Comparativa from '../../../../../../../src/lib/components/Comparativa.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Etiquetas visibles: aquí y no en el SQL, que es idéntico en todas las traducciones
    const TIPO_DIA = { laborable: 'Monday to Thursday', viernes: 'Friday', finde: 'Saturday and Sunday' };
    const VEHICULO = { turismo: 'Cars', moto: 'Motorcycles and mopeds' };
    const SUSTANCIA = { alcohol: 'Alcohol', drogas: 'Drugs', psicofarmacos: 'Psychoactive medicines' };
    const COMPUTO = { '24 horas': 'Within 24 hours', '30 días': 'Within 30 days' };
    const USUARIO = {
        peaton: 'Pedestrians', bicicleta: 'Bicycles', vmp: 'E-scooters and other PMVs', ciclomotor: 'Mopeds',
        motocicleta: 'Motorcycles', turismo: 'Cars', furgoneta: 'Vans and light trucks',
        camion: 'Trucks over 3,500 kg', autobus: 'Buses', otro: 'Other'
    };
    const DIA = { 1: 'Monday', 2: 'Tuesday', 3: 'Wednesday', 4: 'Thursday', 5: 'Friday', 6: 'Saturday', 7: 'Sunday' };
    const DIA_ART = DIA;
    const SERIE = {
        por_habitante: 'Per inhabitant', por_vehiculo: 'Per vehicle', por_km: 'Per km driven',
        fallecidos_esperados_tasa_2003: 'At the 2003 rate', fallecidos: 'Recorded',
        interurbanas: 'Interurban roads', urbanas: 'Urban roads', hombres: 'Men', mujeres: 'Women',
        ES: 'Spain', EU27_2020: 'EU-27'
    };
    const TIPO_VIA = {
        autopista: 'Motorways', convencional: 'Conventional roads',
        enlace: 'Slip roads and service roads', calle: 'Streets', ciclista: 'Cycle lanes and paths',
        otra: 'Other (tracks, private grounds...)'
    };
    // Grupos de edad tal como salen del SQL: la clave es el texto del SQL
    const EDAD = {
        '0 a 14': '0 to 14', '15 a 24': '15 to 24', '25 a 34': '25 to 34', '35 a 44': '35 to 44', '45 a 54': '45 to 54',
        '55 a 64': '55 to 64', '65 y más': '65 and over', 'Menos de 15': 'Under 15', '15 a 17': '15 to 17',
        '18 a 24': '18 to 24', '25 a 49': '25 to 49', '50 a 64': '50 to 64'
    };
    const edadTexto = (g) => EDAD[g] ?? g;
    const etiquetar = (filas, columna, f) => Array.from(filas ?? []).map((d) => ({ ...d, [columna]: f(d) }));
    // De ancho a largo, con el nombre visible de cada serie
    const alargar = (filas, columnas) => Array.from(filas ?? []).flatMap((d) =>
        columnas.map((c) => ({ anio: d.anio, serie: SERIE[c], valor: d[c] })));
</script>

```sql espana
SELECT * FROM mother.vial_espana ORDER BY anio
```

```sql ultimo
SELECT e.*,
    lag_f.fallecidos AS fallecidos_anterior,
    100.0 * (e.fallecidos / lag_f.fallecidos - 1) AS variacion_pct,
    (SELECT fallecidos FROM mother.vial_espana WHERE anio = 1993) AS fallecidos_1993,
    (SELECT max(fallecidos) FROM mother.vial_espana) AS fallecidos_max,
    (SELECT arg_max(anio, fallecidos) FROM mother.vial_espana) AS anio_max,
    (SELECT sum(vidas_ahorradas_2003) FROM mother.vial_espana WHERE anio > 2003) AS vidas_ahorradas_total,
    (SELECT min(anio) FROM mother.vial_espana WHERE anio > 2003) AS vidas_desde
FROM mother.vial_espana e
LEFT JOIN mother.vial_espana lag_f ON lag_f.anio = e.anio - 1
WHERE e.anio = (SELECT max(anio) FROM mother.vial_espana)
```

```sql serie_30d
SELECT anio, fallecidos, fallecidos_por_millon_hab, heridos_hospitalizados_por_100k_hab
FROM mother.vial_espana
WHERE computo = '30 días'
ORDER BY anio
```

```sql ue_ultimo
SELECT e.anio, e.fallecidos_por_millon_hab AS espana, u.fallecidos_por_millon_hab AS ue,
    (SELECT count(*) + 1 FROM mother.vial_europa x
        WHERE x.anio = e.anio AND x.cod_pais <> 'EU27_2020' AND x.fallecidos_por_millon_hab < e.fallecidos_por_millon_hab
        AND x.cod_pais IN ('AT','BE','BG','CY','CZ','DE','DK','EE','GR','ES','FI','FR','HR','HU','IE','IT','LT','LU','LV','MT','NL','PL','PT','RO','SE','SI','SK')) AS puesto
FROM mother.vial_europa e
JOIN mother.vial_europa u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020'
WHERE e.cod_pais = 'ES' AND e.fallecidos_por_millon_hab IS NOT NULL
ORDER BY e.anio DESC
LIMIT 1
```

# 🚦 Road safety: traffic accidents

In {ultimo[0]?.anio}, {formatNumber(ultimo[0]?.fallecidos, 0)} people died on Spain’s roads and streets, counting those who died within 30 days of the accident: {formatNumber(ultimo[0]?.fallecidos_por_millon_hab, 0)} per million inhabitants. In {ultimo[0]?.anio_max} there were {formatNumber(ultimo[0]?.fallecidos_max, 0)} counting only the first 24 hours. This page shows how many die and how many end up in hospital, who they are, where and when it happens, the role of alcohol and drugs, and how Spain compares with Europe.

<Grid cols=4>
    <KpiCard
        title="Road traffic deaths"
        value={ultimo[0]?.fallecidos_por_millon_hab}
        formattedValue="{formatNumber(ultimo[0]?.fallecidos_por_millon_hab, 1)} per million inhabitants"
        period="{formatNumber(ultimo[0]?.fallecidos, 0)} deaths within 30 days in {ultimo[0]?.anio} ({formatNumber(ultimo[0]?.variacion_pct, 1)}% on the previous year)"
        direction="positive-down"
        source="DGT"
        sparklineData={serie_30d.map(d => ({...d, y: d.fallecidos_por_millon_hab}))}
    />
    <KpiCard
        title="Hospitalised injured"
        value={ultimo[0]?.heridos_hospitalizados_por_100k_hab}
        formattedValue="{formatNumber(ultimo[0]?.heridos_hospitalizados_por_100k_hab, 1)} per 100,000 inhabitants"
        period="{formatNumber(ultimo[0]?.heridos_hospitalizados, 0)} injured people admitted for more than 24 hours in {ultimo[0]?.anio}"
        direction="positive-down"
        source="DGT"
        sparklineData={serie_30d.map(d => ({...d, y: d.heridos_hospitalizados_por_100k_hab}))}
    />
    <KpiCard
        title="Compared with the EU"
        value={ue_ultimo[0]?.espana}
        formattedValue="{formatNumber(ue_ultimo[0]?.espana, 0)} vs {formatNumber(ue_ultimo[0]?.ue, 0)}"
        period="deaths per million inhabitants in Spain and the EU-27 in {ue_ultimo[0]?.anio}; ranked {ue_ultimo[0]?.puesto} of 27 (1 = fewest deaths)"
        direction="positive-down"
        source="Eurostat"
    />
    <KpiCard
        title="Lives saved compared with 2003"
        value={ultimo[0]?.vidas_ahorradas_total}
        formattedValue={formatNumber(ultimo[0]?.vidas_ahorradas_total, 0)}
        period="fewer deaths between {ultimo[0]?.vidas_desde} and {ultimo[0]?.anio} than if the risk per inhabitant had stayed at its 2003 level · own calculation"
        direction="positive-up"
        source="DGT and INE"
        sparklineData={espana.filter(d => d.vidas_ahorradas_2003 != null).map(d => ({...d, y: d.vidas_ahorradas_2003}))}
    />
</Grid>

## How many die each year?

<LineChart
    data={espana}
    x=anio
    y=fallecidos_por_millon_hab
    xFmt="0"
    yFmt=num0
    colorPalette={['#dc2626']}
    title="Road traffic deaths per million inhabitants since 1970"
/>

<p class="text-xs text-gray-500">Until 1992 only deaths in the first 24 hours were counted (OECD / International Transport Forum, with DGT data); since 1993, those who die within the following 30 days. The DGT estimates that at 30 days the deaths of the 1980s would be 30% higher (about 9,344 in 1989). Population: INE municipal register since 1996, Eurostat before.</p>

```sql serie_barras
SELECT anio, fallecidos, computo FROM mother.vial_espana ORDER BY anio
```

<BarChart
    data={etiquetar(serie_barras, 'computo_texto', (d) => COMPUTO[d.computo])}
    x=anio
    y=fallecidos
    series=computo_texto
    xFmt="0"
    yFmt=num0
    colorPalette={['#fca5a5', '#dc2626']}
    seriesOrder={[COMPUTO['24 horas'], COMPUTO['30 días']]}
    title="Deaths (total number), by counting period"
/>

Some dates for context, though the fall cannot be attributed to any single one of them: the penalty-points driving licence came into force on 1 July 2006; the Criminal Code reform that made it an offence to drive more than 60 km/h over the limit in town or 80 on the open road, or with more than 1.2 g/l of alcohol in the blood, on 2 December 2007; the 90 km/h limit on all conventional roads, on 29 January 2019; and the 30 km/h limit on streets with one lane in each direction, on 11 May 2021. In 2020 the lockdown cut traffic.

```sql heridos
SELECT anio, heridos_hospitalizados_por_100k_hab, 1e5 * heridos_no_hospitalizados / poblacion AS heridos_no_hospitalizados_por_100k_hab
FROM mother.vial_espana
WHERE heridos_hospitalizados IS NOT NULL AND poblacion IS NOT NULL
ORDER BY anio
```

<LineChart
    data={heridos}
    x=anio
    y=heridos_hospitalizados_por_100k_hab
    xFmt="0"
    yFmt=num0
    colorPalette={['#f97316']}
    title="Hospitalised injured per 100,000 inhabitants since 1993"
/>

<p class="text-xs text-gray-500">Hospitalised injured: admitted for more than 24 hours (until 2013, “seriously injured”). Recorded slight injuries have risen rather than fallen ({formatNumber(ultimo[0]?.heridos_no_hospitalizados, 0)} in {ultimo[0]?.anio}), partly because more of them are recorded than before.</p>

## Per inhabitant, per vehicle and per kilometre

```sql tasas
SELECT anio,
    100.0 * fallecidos_por_millon_hab / first_value(fallecidos_por_millon_hab) OVER (ORDER BY anio) AS por_habitante,
    100.0 * fallecidos_por_100k_vehiculos / first_value(fallecidos_por_100k_vehiculos) OVER (ORDER BY anio) AS por_vehiculo,
    100.0 * fallecidos_por_1000m_vehkm / first_value(fallecidos_por_1000m_vehkm) OVER (ORDER BY anio) AS por_km
FROM mother.vial_espana
WHERE anio >= 1995 AND fallecidos_por_1000m_vehkm IS NOT NULL
ORDER BY anio
```

```sql tasas_ultimo
SELECT anio, fallecidos_por_100k_vehiculos, fallecidos_por_1000m_vehkm, parque_vehiculos
FROM mother.vial_espana
WHERE fallecidos_por_1000m_vehkm IS NOT NULL
ORDER BY anio DESC
LIMIT 1
```

Deaths have fallen much faster than population, vehicles and kilometres driven have grown. In {tasas_ultimo[0]?.anio}, {formatNumber(tasas_ultimo[0]?.fallecidos_por_100k_vehiculos, 1)} people died per 100,000 registered vehicles and {formatNumber(tasas_ultimo[0]?.fallecidos_por_1000m_vehkm, 1)} per billion vehicle-kilometres.

<LineChart
    data={alargar(tasas, ['por_habitante', 'por_vehiculo', 'por_km'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.por_habitante, SERIE.por_vehiculo, SERIE.por_km]}
    yFmt=num0
    xFmt="0"
    colorPalette={['#dc2626', '#2563eb', '#16a34a']}
    title="Risk of dying on the road: per inhabitant, per vehicle and per km driven (1995 = 100)"
/>

<p class="text-xs text-gray-500">Per inhabitant: INE municipal register. Per vehicle: DGT vehicle fleet. Per km: deaths per billion vehicle-km according to the OECD / International Transport Forum, which uses the vehicle-km estimated by the Ministry of Transport.</p>

## Lives saved compared with 2003

```sql vidas
SELECT anio, fallecidos, fallecidos_esperados_tasa_2003, vidas_ahorradas_2003
FROM mother.vial_espana
WHERE anio >= 2003
ORDER BY anio
```

If the same share of the population had died every year as in 2003, between {ultimo[0]?.vidas_desde} and {ultimo[0]?.anio} {formatNumber(ultimo[0]?.vidas_ahorradas_total, 0)} more people would have died than actually did. In {ultimo[0]?.anio}, at the 2003 rate, {formatNumber(ultimo[0]?.fallecidos_esperados_tasa_2003, 0)} people would have died; {formatNumber(ultimo[0]?.fallecidos, 0)} did.

<LineChart
    data={alargar(vidas, ['fallecidos_esperados_tasa_2003', 'fallecidos'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.fallecidos_esperados_tasa_2003, SERIE.fallecidos]}
    xFmt="0"
    yFmt=num0
    colorPalette={['#a3a3a3', '#dc2626']}
    title="Recorded deaths and deaths at the 2003 per-inhabitant rate"
/>

<p class="text-xs text-gray-500">Own calculation from DGT data and the INE municipal register. It is not the causal effect of any measure: it reflects safer cars, motorways, more enforcement, better medical care, economic crises and the pandemic all at once. Method and limitations in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/vial.md">docs/elaboracion-propia/vial.md</a>.</p>

## Who dies?

```sql usuarios_ultimo
SELECT anio, usuario, usuario_nombre, usuario_orden, vulnerable, fallecidos, heridos_hospitalizados,
    100.0 * fallecidos / sum(fallecidos) OVER () AS fallecidos_pct
FROM mother.vial_usuarios
WHERE zona = 'todas' AND anio = (SELECT max(anio) FROM mother.vial_usuarios)
ORDER BY usuario_orden
```

```sql vulnerables
SELECT anio,
    100.0 * sum(fallecidos) FILTER (WHERE vulnerable) / sum(fallecidos) AS vulnerables_pct,
    sum(fallecidos) FILTER (WHERE vulnerable) AS vulnerables
FROM mother.vial_usuarios
WHERE zona = 'todas'
GROUP BY anio
ORDER BY anio
```

In {usuarios_ultimo[0]?.anio}, {formatNumber(vulnerables[vulnerables.length - 1]?.vulnerables, 0)} of those killed ({formatNumber(vulnerables[vulnerables.length - 1]?.vulnerables_pct, 0)}%) were pedestrians, cyclists, e-scooter riders or motorcyclists: those with no bodywork to protect them. In 1993 they were {formatNumber(vulnerables[0]?.vulnerables_pct, 0)}%.

<BarChart
    data={etiquetar(usuarios_ultimo, 'usuario_texto', (d) => USUARIO[d.usuario])}
    x=usuario_texto
    y=fallecidos
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Deaths by type of road user, {usuarios_ultimo[0]?.anio}"
/>

```sql usuarios_serie
SELECT anio, usuario, usuario_orden, fallecidos
FROM mother.vial_usuarios
WHERE zona = 'todas' AND fallecidos IS NOT NULL
ORDER BY anio, usuario_orden
```

<BarChart
    data={etiquetar(usuarios_serie, 'usuario_texto', (d) => USUARIO[d.usuario])}
    x=anio
    y=fallecidos
    series=usuario_texto
    seriesOrder={Object.values(USUARIO)}
    type=stacked
    xFmt="0"
    yFmt=num0
    title="Deaths by type of road user since 1993"
/>

<LineChart
    data={vulnerables}
    x=anio
    y=vulnerables_pct
    xFmt="0"
    yFmt=num0
    colorPalette={['#7c3aed']}
    title="Pedestrians, cyclists, e-scooter riders and motorcyclists: % of deaths"
/>

<p class="text-xs text-gray-500">Drivers and passengers of each vehicle, and pedestrians. E-scooters and other personal mobility vehicles (PMVs) are counted separately since 2020; before that they were in “Other”.</p>

### On a motorcycle, per km travelled

```sql riesgo
SELECT anio, vehiculo, fallecidos, mio_vehkm, fallecidos_por_1000m_vehkm, riesgo_relativo_turismo
FROM mother.vial_riesgo_vehiculo
ORDER BY anio, vehiculo
```

```sql riesgo_ultimo
SELECT anio, max(riesgo_relativo_turismo) AS veces,
    max(fallecidos_por_1000m_vehkm) FILTER (WHERE vehiculo = 'moto') AS moto,
    max(fallecidos_por_1000m_vehkm) FILTER (WHERE vehiculo = 'turismo') AS turismo
FROM mother.vial_riesgo_vehiculo
WHERE anio = (SELECT max(anio) FROM mother.vial_riesgo_vehiculo)
GROUP BY anio
```

Per billion kilometres travelled, in {riesgo_ultimo[0]?.anio} {formatNumber(riesgo_ultimo[0]?.moto, 0)} people riding a motorcycle or moped died, against {formatNumber(riesgo_ultimo[0]?.turismo, 1)} travelling by car: the risk per km on a motorcycle was {formatNumber(riesgo_ultimo[0]?.veces, 0)} times that of a car.

<LineChart
    data={etiquetar(riesgo, 'vehiculo_texto', (d) => VEHICULO[d.vehiculo])}
    x=anio
    y=fallecidos_por_1000m_vehkm
    series=vehiculo_texto
    xFmt="0"
    yFmt=num1
    colorPalette={['#2563eb', '#dc2626']}
    seriesOrder={[VEHICULO.turismo, VEHICULO.moto]}
    title="Deaths per billion vehicle-km, by car and by motorcycle"
/>

<p class="text-xs text-gray-500">Own calculation: drivers and passengers killed (DGT) divided by the vehicle-km driven in Spain by each type of vehicle (Eurostat, road_tf_vehmov, Ministry of Transport estimate). From 2016 onwards: before that, motorcycle km were calculated differently. There is no official denominator for pedestrians, cyclists or e-scooters.</p>

### By age and sex

```sql edad
SELECT anio, grupo, grupo_orden, fallecidos, heridos_hospitalizados
FROM mother.vial_edad_sexo
WHERE dimension = 'edad' AND grupo <> 'No especifica'
    AND anio = (SELECT max(anio) FROM mother.vial_edad_sexo)
ORDER BY grupo_orden
```

```sql sexo
SELECT anio,
    sum(fallecidos) FILTER (WHERE grupo = 'Hombres') AS hombres,
    sum(fallecidos) FILTER (WHERE grupo = 'Mujeres') AS mujeres,
    100.0 * sum(fallecidos) FILTER (WHERE grupo = 'Hombres') / sum(fallecidos) AS hombres_pct
FROM mother.vial_edad_sexo
WHERE dimension = 'sexo'
GROUP BY anio
ORDER BY anio
```

```sql edad_europa
SELECT cod_pais, pais, edad, edad_orden, fallecidos_por_millon_hab
FROM mother.vial_europa_edad
WHERE cod_pais IN ('ES', 'EU27_2020') AND sexo = 'Total' AND edad_orden BETWEEN 1 AND 6
    AND anio = (SELECT max(anio) FROM mother.vial_europa_edad WHERE cod_pais = 'ES' AND fallecidos_por_millon_hab IS NOT NULL)
ORDER BY edad_orden, pais
```

```sql edad_max
SELECT arg_max(grupo, fallecidos) AS grupo, max(fallecidos) AS fallecidos FROM ${edad}
```

```sql edad_europa_max
SELECT arg_max(edad, fallecidos_por_millon_hab) AS edad, max(fallecidos_por_millon_hab) AS fallecidos_por_millon_hab
FROM ${edad_europa}
WHERE cod_pais = 'ES'
```

Out of every 100 people killed in {sexo[sexo.length - 1]?.anio}, {formatNumber(sexo[sexo.length - 1]?.hombres_pct, 0)} were men. By age, the group with the most deaths in {edad[0]?.anio} was {edadTexto(edad_max[0]?.grupo)} years ({formatNumber(edad_max[0]?.fallecidos, 0)}); per inhabitant of each age, according to Eurostat, it was {edadTexto(edad_europa_max[0]?.edad)} years ({formatNumber(edad_europa_max[0]?.fallecidos_por_millon_hab, 0)} per million).

<BarChart
    data={etiquetar(edad, 'grupo_texto', (d) => edadTexto(d.grupo))}
    x=grupo_texto
    y=fallecidos
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Deaths by age group, {edad[0]?.anio}"
/>

<BarChart
    data={etiquetar(etiquetar(edad_europa, 'edad_texto', (d) => edadTexto(d.edad)), 'pais_texto', (d) => SERIE[d.cod_pais])}
    x=edad_texto
    y=fallecidos_por_millon_hab
    series=pais_texto
    seriesOrder={[SERIE.ES, SERIE.EU27_2020]}
    type=grouped
    sort=false
    yFmt=num0
    colorPalette={['#dc2626', '#a3a3a3']}
    title="Deaths per million inhabitants of each age: Spain and EU-27"
/>

<LineChart
    data={alargar(sexo, ['hombres', 'mujeres'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.hombres, SERIE.mujeres]}
    xFmt="0"
    yFmt=num0
    colorPalette={['#2563eb', '#db2777']}
    title="Deaths by sex since 1993"
/>

<p class="text-xs text-gray-500">Number of deaths by age and sex: DGT. Rate by age: Eurostat (tran_sf_roadus), with its own age groups.</p>

## Where?

```sql zonas
SELECT anio, fallecidos_interurbanas AS interurbanas, fallecidos_urbanas AS urbanas,
    100.0 * fallecidos_urbanas / fallecidos AS urbanas_pct
FROM mother.vial_espana
WHERE fallecidos_urbanas IS NOT NULL
ORDER BY anio
```

Most deaths happen outside towns and cities: in {zonas[zonas.length - 1]?.anio}, {formatNumber(100 - zonas[zonas.length - 1]?.urbanas_pct, 0)}% of those killed died on interurban roads and {formatNumber(zonas[zonas.length - 1]?.urbanas_pct, 0)}% on urban roads.

<BarChart
    data={alargar(zonas, ['interurbanas', 'urbanas'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.interurbanas, SERIE.urbanas]}
    type=stacked
    xFmt="0"
    yFmt=num0
    colorPalette={['#dc2626', '#fca5a5']}
    title="Deaths on interurban and urban roads since 1993"
/>

```sql vias
SELECT tipo_via, tipo_via_orden, sum(accidentes) AS accidentes, sum(fallecidos) AS fallecidos,
    100.0 * sum(fallecidos) / sum(accidentes) AS fallecidos_por_100_accidentes, max(anio) AS anio
FROM mother.vial_tipo_via
WHERE anio = (SELECT max(anio) FROM mother.vial_tipo_via)
GROUP BY tipo_via, tipo_via_orden
ORDER BY tipo_via_orden
```

In {vias[0]?.anio}, {formatNumber(vias.find(d => d.tipo_via === 'convencional')?.fallecidos, 0)} people died on conventional roads ({formatNumber(vias.find(d => d.tipo_via === 'convencional')?.fallecidos_por_100_accidentes, 1)} per 100 injury accidents); {formatNumber(vias.find(d => d.tipo_via === 'autopista')?.fallecidos, 0)} on motorways ({formatNumber(vias.find(d => d.tipo_via === 'autopista')?.fallecidos_por_100_accidentes, 1)} per 100); and {formatNumber(vias.find(d => d.tipo_via === 'calle')?.fallecidos, 0)} on streets ({formatNumber(vias.find(d => d.tipo_via === 'calle')?.fallecidos_por_100_accidentes, 1)} per 100).

<BarChart
    data={etiquetar(vias, 'tipo_via_texto', (d) => TIPO_VIA[d.tipo_via])}
    x=tipo_via_texto
    y=fallecidos
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Deaths by type of road, {vias[0]?.anio}"
/>

<BarChart
    data={etiquetar(vias, 'tipo_via_texto', (d) => TIPO_VIA[d.tipo_via])}
    x=tipo_via_texto
    y=fallecidos_por_100_accidentes
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#7f1d1d"
    title="Deaths per 100 injury accidents, by type of road, {vias[0]?.anio}"
/>

<p class="text-xs text-gray-500">DGT microdata on injury accidents. Conventional roads: those with one lane in each direction (or with an extra lane), with no physical separation between directions. There are no km-driven figures by type of road for the whole network, so the risk per km of each cannot be calculated.</p>

## When?

```sql horas
SELECT hora,
    CASE WHEN dia_semana <= 4 THEN 'laborable' WHEN dia_semana = 5 THEN 'viernes' ELSE 'finde' END AS tipo_dia,
    sum(fallecidos) / count(DISTINCT anio) / 52.18 / (CASE WHEN dia_semana <= 4 THEN 4 WHEN dia_semana = 5 THEN 1 ELSE 2 END) AS fallecidos_dia,
    min(anio) AS desde, max(anio) AS hasta
FROM mother.vial_horario
WHERE anio >= (SELECT max(anio) - 2 FROM mother.vial_horario)
GROUP BY hora, 2, CASE WHEN dia_semana <= 4 THEN 4 WHEN dia_semana = 5 THEN 1 ELSE 2 END
ORDER BY hora
```

```sql dias
SELECT dia_semana, sum(fallecidos) AS fallecidos, sum(accidentes) AS accidentes,
    100.0 * sum(fallecidos) / sum(accidentes) AS fallecidos_por_100_accidentes
FROM mother.vial_horario
WHERE anio >= (SELECT max(anio) - 2 FROM mother.vial_horario)
GROUP BY dia_semana
ORDER BY dia_semana
```

```sql horas_pico
SELECT tipo_dia, arg_max(hora, fallecidos_dia) AS hora
FROM ${horas}
GROUP BY tipo_dia
```

```sql dia_max
SELECT arg_max(dia_semana, fallecidos_por_100_accidentes) AS dia, max(fallecidos_por_100_accidentes) AS letalidad,
    arg_min(dia_semana, fallecidos_por_100_accidentes) AS dia_min, min(fallecidos_por_100_accidentes) AS letalidad_min
FROM ${dias}
```

On a Monday-to-Thursday day, the hour with the most deaths starts at {horas_pico.find(d => d.tipo_dia === 'laborable')?.hora}:00; on a Saturday or Sunday, at {horas_pico.find(d => d.tipo_dia === 'finde')?.hora}:00. Accidents on {DIA_ART[dia_max[0]?.dia]} are the most serious ({formatNumber(dia_max[0]?.letalidad, 1)} deaths per 100) and those on {DIA_ART[dia_max[0]?.dia_min]} the least ({formatNumber(dia_max[0]?.letalidad_min, 1)}).

<BarChart
    data={etiquetar(horas, 'tipo_dia_texto', (d) => TIPO_DIA[d.tipo_dia])}
    x=hora
    y=fallecidos_dia
    series=tipo_dia_texto
    type=grouped
    xFmt="0"
    yFmt=num2
    seriesOrder={[TIPO_DIA.laborable, TIPO_DIA.viernes, TIPO_DIA.finde]}
    colorPalette={['#a3a3a3', '#f97316', '#dc2626']}
    title="Deaths by hour of the accident: average day of each type ({horas[0]?.desde}-{horas[0]?.hasta})"
/>

<BarChart
    data={etiquetar(dias, 'dia_texto', (d) => DIA[d.dia_semana])}
    x=dia_texto
    y=fallecidos_por_100_accidentes
    sort=false
    yFmt=num2
    fillColor="#7f1d1d"
    title="Deaths per 100 accidents, by day of the week ({horas[0]?.desde}-{horas[0]?.hasta})"
/>

<p class="text-xs text-gray-500">DGT microdata on injury accidents, sum of the last three years published. Average day: deaths in that hour divided by the approximate number of days of that type (52.18 weeks a year). Hour 0 = from 0:00 to 0:59.</p>

## Alcohol and drugs

```sql toxicologia
SELECT * FROM mother.vial_toxicologia ORDER BY anio
```

```sql toxicologia_largo
SELECT anio, 'alcohol' AS sustancia, alcohol_pct AS porcentaje FROM mother.vial_toxicologia
UNION ALL
SELECT anio, 'drogas', drogas_pct FROM mother.vial_toxicologia
UNION ALL
SELECT anio, 'psicofarmacos', psicofarmacos_pct FROM mother.vial_toxicologia
ORDER BY anio
```

Of the {formatNumber(toxicologia[toxicologia.length - 1]?.conductores_analizados, 0)} drivers killed who were tested by the National Institute of Toxicology in {toxicologia[toxicologia.length - 1]?.anio}, {formatNumber(toxicologia[toxicologia.length - 1]?.positivos_pct, 1)}% had taken alcohol, drugs or psychoactive medicines: {formatNumber(toxicologia[toxicologia.length - 1]?.alcohol_pct, 1)}% alcohol, {formatNumber(toxicologia[toxicologia.length - 1]?.drogas_pct, 1)}% drugs and {formatNumber(toxicologia[toxicologia.length - 1]?.psicofarmacos_pct, 1)}% psychoactive medicines.

<LineChart
    data={toxicologia}
    x=anio
    y=positivos_pct
    xFmt="0"
    yFmt=num1
    colorPalette={['#7c3aed']}
    title="Drivers killed with alcohol, drugs or psychoactive medicines in their blood (% of those tested)"
/>

<BarChart
    data={etiquetar(toxicologia_largo, 'sustancia_texto', (d) => SUSTANCIA[d.sustancia])}
    x=anio
    y=porcentaje
    series=sustancia_texto
    type=grouped
    xFmt="0"
    yFmt=num1
    seriesOrder={[SUSTANCIA.alcohol, SUSTANCIA.drogas, SUSTANCIA.psicofarmacos]}
    colorPalette={['#dc2626', '#7c3aed', '#2563eb']}
    title="Drivers killed testing positive for each substance (% of those tested)"
/>

<p class="text-xs text-gray-500">Annual reports “Hallazgos toxicológicos en víctimas mortales de accidentes de tráfico” by the National Institute of Toxicology and Forensic Sciences. A driver with alcohol and cocaine counts in both bars. Until 2021 alcohol was counted from 0.3 g/l in blood; since 2022, from 0.1 g/l, so the 2022 jump is partly due to the change of criterion. Not all drivers killed are tested: Catalonia and the Basque Country have their own services. From 2016 to 2019 the percentage of the total is calculated from what the report publishes. The DGT does not publish seat-belt or helmet use, or the speed of those killed, in downloadable tables.</p>

## By region and province

```sql provincias_mapa
SELECT cod AS cod_prov, nombre AS provincia, anio, fallecidos, fallecidos_por_millon_hab,
    fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM mother.vial_provincias
WHERE nivel = 'provincia' AND anio = (SELECT max(anio) FROM mother.vial_provincias)
```

```sql ccaa
SELECT cod AS cod_ccaa, nombre AS comunidad, anio, fallecidos, fallecidos_por_millon_hab,
    fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM mother.vial_provincias
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.vial_provincias)
ORDER BY fallecidos_por_millon_hab_3_anios DESC
```

<MapaEspana
    data={provincias_mapa}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="fallecidos_por_millon_hab_3_anios"
    valueFmt="num0"
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={460}
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'fallecidos_por_millon_hab_3_anios', title: 'Deaths per million inhabitants (3 years)', fmt: 'num0'},
        {id: 'fallecidos_por_millon_hab', title: 'Per million inhabitants (latest year)', fmt: 'num0'},
        {id: 'fallecidos', title: 'Deaths (latest year)', fmt: 'num0'},
        {id: 'heridos_hospitalizados_por_100k_hab', title: 'Hospitalised injured per 100,000 inhabitants', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Deaths per million inhabitants over the last three years ({provincias_mapa[0]?.anio - 2}-{provincias_mapa[0]?.anio}), by province of the accident (not of residence). Provinces with many roads and few inhabitants, and transit provinces, come out higher: people from other provinces also die there.</p>

<BarChart
    data={ccaa}
    x=comunidad
    y=fallecidos_por_millon_hab_3_anios
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Deaths per million inhabitants by autonomous community ({ccaa[0]?.anio - 2}-{ccaa[0]?.anio})"
/>

```sql ccaa_serie
SELECT anio, nombre AS comunidad, fallecidos_por_millon_hab_3_anios
FROM mother.vial_provincias
WHERE nivel = 'ccaa' AND fallecidos_por_millon_hab_3_anios IS NOT NULL AND cod NOT IN ('18', '19')
ORDER BY anio, comunidad
```

<LineChart
    data={ccaa_serie}
    x=anio
    y=fallecidos_por_millon_hab_3_anios
    series=comunidad
    xFmt="0"
    yFmt=num0
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Deaths per million inhabitants by region (three-year average)"
/>

```sql provincias_tabla
SELECT provincia, fallecidos, fallecidos_por_millon_hab, fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM ${provincias_mapa}
ORDER BY fallecidos_por_millon_hab_3_anios DESC
```

<DataTable data={provincias_tabla} rows=10 search=true>
    <Column id=provincia title="Province" />
    <Column id=fallecidos title="Deaths" fmt=num0 />
    <Column id=fallecidos_por_millon_hab title="Per million inhabitants" fmt=num0 />
    <Column id=fallecidos_por_millon_hab_3_anios title="Per million (3 years)" fmt=num0 contentType=bar barColor="#fecaca" />
    <Column id=heridos_hospitalizados_por_100k_hab title="Hospitalised per 100,000 inhabitants" fmt=num0 />
</DataTable>

<p class="text-xs text-gray-500">Ceuta and Melilla, with few accidents and little road, are left out of the regional series. Population: INE municipal register (since 1996).</p>

## Spain in Europe

```sql comparativa_internacional
SELECT * FROM mother.internacional_ultimo
WHERE indicador_id = 'muertes_trafico'
```

{#if Array.from(comparativa_internacional ?? []).length > 0}

<Comparativa data={comparativa_internacional} decimales={1} />

{/if}

```sql europa_mapa
SELECT cod_pais, pais, anio, fallecidos_por_millon_hab AS valor
FROM mother.vial_europa
WHERE cod_pais <> 'EU27_2020' AND fallecidos_por_millon_hab IS NOT NULL
    AND anio = (SELECT max(anio) FROM mother.vial_europa WHERE cod_pais = 'ES' AND fallecidos_por_millon_hab IS NOT NULL)
```

<MapaMundo data={europa_mapa} vista="europa" decimales={0} unidad="deaths per million inhabitants" sentido="negativo" title="Road traffic deaths per million inhabitants, {europa_mapa[0]?.anio}" height={520} />

```sql europa_serie
SELECT anio, pais, fallecidos_por_millon_hab
FROM mother.vial_europa
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND fallecidos_por_millon_hab IS NOT NULL
ORDER BY anio, pais
```

<LineChart
    data={europa_serie}
    x=anio
    y=fallecidos_por_millon_hab
    series=pais
    xFmt="0"
    yFmt=num0
    title="Deaths per million inhabitants since 2000"
/>

```sql objetivo
SELECT cod_pais, pais, anio, fallecidos, objetivo_2030, variacion_desde_2019_pct
FROM mother.vial_europa
WHERE anio = (SELECT max(anio) FROM mother.vial_europa WHERE cod_pais = 'ES' AND fallecidos IS NOT NULL)
    AND variacion_desde_2019_pct IS NOT NULL
    AND cod_pais IN ('EU27_2020','AT','BE','BG','CY','CZ','DE','DK','EE','GR','ES','FI','FR','HR','HU','IE','IT','LT','LU','LV','MT','NL','PL','PT','RO','SE','SI','SK')
ORDER BY variacion_desde_2019_pct
```

```sql objetivo_es
SELECT * FROM ${objetivo} WHERE cod_pais = 'ES'
```

The European Union has set itself the goal of halving road deaths between 2019 and 2030. In {objetivo_es[0]?.anio} Spain had {formatNumber(objetivo_es[0]?.fallecidos, 0)} deaths according to Eurostat, {formatNumber(Math.abs(objetivo_es[0]?.variacion_desde_2019_pct), 1)}% {objetivo_es[0]?.variacion_desde_2019_pct > 0 ? 'more' : 'fewer'} than in 2019; the 2030 target is {formatNumber(objetivo_es[0]?.objetivo_2030, 0)}. In the EU-27 as a whole the change was {formatNumber(objetivo.find(d => d.cod_pais === 'EU27_2020')?.variacion_desde_2019_pct, 1)}%.

<BarChart
    data={objetivo}
    x=pais
    y=variacion_desde_2019_pct
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#2563eb"
    title="Change in deaths since 2019, in % (2030 target: −50%), {objetivo[0]?.anio}"
/>

```sql distancia
SELECT anio, pais, fallecidos_por_1000m_vehkm
FROM mother.vial_riesgo_distancia
WHERE cod_pais IN ('ES', 'DE', 'FR', 'GB', 'SE', 'US') AND anio >= 2000
ORDER BY anio, pais
```

<LineChart
    data={distancia}
    x=anio
    y=fallecidos_por_1000m_vehkm
    series=pais
    xFmt="0"
    yFmt=num1
    title="Deaths per billion vehicle-km: Spain, other countries and the United States"
/>

<p class="text-xs text-gray-500">Eurostat (sdg_11_40, based on the European Commission’s CARE database) for European countries; OECD / International Transport Forum for the risk per km driven, which each country estimates in its own way. Italy and Portugal do not publish vehicle-km in the OECD data.</p>

---

## Sources and notes

- **Deaths, injuries and accidents since 1993: [DGT, historical series of the Statistical Yearbook of accidents](https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Series-historicas-de-accidentes-con-victimas-fallecidos-30-dias-heridos-hospitalizados-y-heridos-no-hospitalizados-2024/)** (by province, type of road user, age, sex and area; vehicle fleet). Deaths within 30 days; until 2010, estimated by the DGT with correction factors. Data for Catalonia and the Basque Country come from their own traffic services.
- **Type of road, day and hour: [DGT, microdata on injury accidents](https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Ficheros-de-microdatos-de-accidentes-con-victimas-2024/)** (one row per accident, since 2016), aggregated by SpainFacts.
- **Deaths from 1970 to 1992 and risk per km: [OECD / International Transport Forum](https://data-explorer.oecd.org/)** (Annual road fatalities and Transport safety indicators).
- **Alcohol and drugs: [National Institute of Toxicology and Forensic Sciences](https://www.mjusticia.gob.es/es/institucional/organismos/instituto-nacional/documentacion/memorias)**, annual reports “Hallazgos toxicológicos en víctimas mortales de accidentes de tráfico”.
- **Europe: [Eurostat](https://ec.europa.eu/eurostat/databrowser/view/sdg_11_40/default/table)** (sdg_11_40, tran_sf_roadus and road_tf_vehmov). 2030 target: [EU Road Safety Policy Framework 2021-2030](https://transport.ec.europa.eu/transport-themes/road-safety_en).
- **Population: INE continuous municipal register** (since 1996) and Eurostat (before).
- Own calculations: lives saved compared with 2003 and risk per km by motorcycle and by car ([method](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/vial.md)). Traffic deaths according to INE death certificates (residents, with no 30-day limit) are on [Health](/en/sociedad/salud).

<LastRefreshed prefix="Data updated" />
