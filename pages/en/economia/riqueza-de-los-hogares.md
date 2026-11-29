---
title: Household wealth, savings and debt
description: "Household net wealth in Spain adjusted for inflation, the wealth gap between young and old, what assets families own, wealth concentration compared with the euro area, saving rate, debt and mortgage rates."
i18n_origen: 83d1f2011435
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql eff_total
SELECT
    CAST(anio AS INTEGER) AS anio,
    make_date(CAST(anio AS INTEGER), 1, 1) AS fecha,
    riqueza_mediana_eur_real,
    riqueza_media_eur_real,
    renta_mediana_eur_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.riqueza_eff_hogares
WHERE dimension = 'Total'
ORDER BY anio
```

```sql eff_total_largo
SELECT anio, 'Riqueza neta mediana' AS medida, riqueza_mediana_eur_real AS euros FROM ${eff_total}
UNION ALL
SELECT anio, 'Riqueza neta media', riqueza_media_eur_real FROM ${eff_total}
ORDER BY anio, medida
```

```sql eff_hitos
SELECT
    (SELECT anio FROM ${eff_total} ORDER BY anio DESC LIMIT 1) AS anio_ult,
    (SELECT riqueza_mediana_eur_real FROM ${eff_total} ORDER BY anio DESC LIMIT 1) AS mediana_ult,
    (SELECT riqueza_media_eur_real FROM ${eff_total} ORDER BY anio DESC LIMIT 1) AS media_ult,
    (SELECT anio FROM ${eff_total} ORDER BY riqueza_mediana_eur_real DESC LIMIT 1) AS anio_max,
    (SELECT riqueza_mediana_eur_real FROM ${eff_total} ORDER BY riqueza_mediana_eur_real DESC LIMIT 1) AS mediana_max,
    (SELECT anio FROM ${eff_total} ORDER BY riqueza_mediana_eur_real LIMIT 1) AS anio_min,
    (SELECT riqueza_mediana_eur_real FROM ${eff_total} ORDER BY riqueza_mediana_eur_real LIMIT 1) AS mediana_min,
    (SELECT anio_base FROM ${eff_total} LIMIT 1) AS anio_base
```

```sql eff_renta
SELECT categoria, orden, riqueza_mediana_eur_real, riqueza_media_eur_real
FROM mother.riqueza_eff_hogares
WHERE dimension = 'Percentil de renta'
  AND anio = (SELECT max(anio) FROM mother.riqueza_eff_hogares)
ORDER BY orden
```

```sql eff_tenencia_vivienda
SELECT CAST(anio AS INTEGER) AS anio, categoria, riqueza_mediana_eur_real
FROM mother.riqueza_eff_hogares
WHERE dimension = 'Régimen de tenencia de la vivienda principal'
ORDER BY anio, orden
```

```sql eff_tenencia_vivienda_ult
SELECT
    max(CASE WHEN categoria = 'Propiedad' THEN riqueza_mediana_eur_real END) AS propietarios,
    max(CASE WHEN categoria <> 'Propiedad' THEN riqueza_mediana_eur_real END) AS resto
FROM mother.riqueza_eff_hogares
WHERE dimension = 'Régimen de tenencia de la vivienda principal'
  AND anio = (SELECT max(anio) FROM mother.riqueza_eff_hogares)
```

```sql brecha_series
SELECT CAST(anio AS INTEGER) AS anio, grupo_edad, riqueza_mediana_eur_real
FROM mother.riqueza_brecha_edad
WHERE edad_orden IN (1, 5)
ORDER BY anio, edad_orden
```

```sql brecha_cociente
SELECT CAST(anio AS INTEGER) AS anio, 'Comparando la riqueza mediana' AS medida, veces_menor_35 AS veces
FROM mother.riqueza_brecha_edad WHERE edad_orden = 5
UNION ALL
SELECT CAST(anio AS INTEGER), 'Comparando la riqueza media', veces_menor_35_media
FROM mother.riqueza_brecha_edad WHERE edad_orden = 5
ORDER BY anio, medida
```

```sql brecha_hitos
SELECT
    CAST(u.anio AS INTEGER) AS anio_ult,
    u.veces_menor_35 AS veces_ult,
    u.veces_menor_35_media AS veces_media_ult,
    j.riqueza_mediana_eur_real AS jovenes_ult,
    u.riqueza_mediana_eur_real AS mayores_ult,
    CAST(p.anio AS INTEGER) AS anio_ini,
    p.veces_menor_35 AS veces_ini,
    jp.riqueza_mediana_eur_real AS jovenes_ini,
    p.riqueza_mediana_eur_real AS mayores_ini,
    100 * (j.riqueza_mediana_eur_real / jp.riqueza_mediana_eur_real - 1) AS jovenes_var,
    100 * (u.riqueza_mediana_eur_real / p.riqueza_mediana_eur_real - 1) AS mayores_var,
    j.hogares_pct AS jovenes_hogares_pct,
    jp.hogares_pct AS jovenes_hogares_pct_ini
FROM mother.riqueza_brecha_edad u
JOIN mother.riqueza_brecha_edad j ON j.anio = u.anio AND j.edad_orden = 1
JOIN mother.riqueza_brecha_edad p ON p.edad_orden = 5 AND p.anio = (SELECT min(anio) FROM mother.riqueza_brecha_edad)
JOIN mother.riqueza_brecha_edad jp ON jp.anio = p.anio AND jp.edad_orden = 1
WHERE u.edad_orden = 5 AND u.anio = (SELECT max(anio) FROM mother.riqueza_brecha_edad)
```

```sql anios_renta
SELECT grupo_edad, edad_orden, anios_de_renta, riqueza_mediana_eur_real, renta_mediana_eur_real
FROM mother.riqueza_brecha_edad
WHERE anio = (SELECT max(anio) FROM mother.riqueza_brecha_edad) AND edad_orden >= 1
ORDER BY edad_orden
```

```sql anios_renta_serie
SELECT CAST(anio AS INTEGER) AS anio, grupo_edad, anios_de_renta
FROM mother.riqueza_brecha_edad
WHERE edad_orden IN (0, 1, 3, 5)
ORDER BY anio, edad_orden
```

```sql brecha_tabla
SELECT
    CAST(anio AS INTEGER) AS anio,
    max(CASE WHEN edad_orden = 1 THEN riqueza_mediana_eur_real END) AS menores_35,
    max(CASE WHEN edad_orden = 5 THEN riqueza_mediana_eur_real END) AS de_65_a_74,
    max(CASE WHEN edad_orden = 5 THEN veces_menor_35 END) AS veces_mediana,
    max(CASE WHEN edad_orden = 5 THEN veces_menor_35_media END) AS veces_media,
    max(CASE WHEN edad_orden = 1 THEN anios_de_renta END) AS anios_renta_menores_35,
    max(CASE WHEN edad_orden = 5 THEN anios_de_renta END) AS anios_renta_65_74
FROM mother.riqueza_brecha_edad
GROUP BY anio
ORDER BY anio
```

```sql tenencia
SELECT CAST(anio AS INTEGER) AS anio, activo, hogares_pct
FROM mother.riqueza_eff_tenencia
WHERE activo_id IN ('vivienda_principal', 'otras_propiedades', 'acciones_cotizadas', 'fondos_inversion', 'pensiones_seguros', 'alguna_deuda')
ORDER BY anio, orden
```

```sql tenencia_hitos
SELECT
    CAST(max(anio) AS INTEGER) AS anio_ult,
    CAST(min(anio) AS INTEGER) AS anio_ini,
    max(CASE WHEN activo_id = 'vivienda_principal' AND anio = (SELECT max(anio) FROM mother.riqueza_eff_tenencia) THEN hogares_pct END) AS vivienda_ult,
    max(CASE WHEN activo_id = 'vivienda_principal' AND anio = (SELECT min(anio) FROM mother.riqueza_eff_tenencia) THEN hogares_pct END) AS vivienda_ini,
    max(CASE WHEN activo_id = 'otras_propiedades' AND anio = (SELECT max(anio) FROM mother.riqueza_eff_tenencia) THEN hogares_pct END) AS otras_ult,
    max(CASE WHEN activo_id = 'acciones_cotizadas' AND anio = (SELECT max(anio) FROM mother.riqueza_eff_tenencia) THEN hogares_pct END) AS acciones_ult,
    max(CASE WHEN activo_id = 'fondos_inversion' AND anio = (SELECT max(anio) FROM mother.riqueza_eff_tenencia) THEN hogares_pct END) AS fondos_ult,
    max(CASE WHEN activo_id = 'pensiones_seguros' AND anio = (SELECT max(anio) FROM mother.riqueza_eff_tenencia) THEN hogares_pct END) AS pensiones_ult,
    max(CASE WHEN activo_id = 'alguna_deuda' AND anio = (SELECT max(anio) FROM mother.riqueza_eff_tenencia) THEN hogares_pct END) AS deuda_ult
FROM mother.riqueza_eff_tenencia
```

```sql balance_es
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, partida, orden, eur_hab_real
FROM mother.riqueza_balance_habitante
WHERE cod_pais = 'ES' AND trimestre = 4 AND lado = 'Activo' AND partida_id <> 'activos_totales'
  AND eur_hab_real IS NOT NULL
ORDER BY anio, orden
```

```sql neta_paises
SELECT fecha, pais, eur_hab_real
FROM mother.riqueza_balance_habitante
WHERE partida_id = 'riqueza_neta' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EA')
  AND eur_hab_real IS NOT NULL
ORDER BY fecha, pais
```

```sql neta_es
SELECT fecha, anio, trimestre, eur_hab, eur_hab_real, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.riqueza_balance_habitante
WHERE partida_id = 'riqueza_neta' AND cod_pais = 'ES' AND eur_hab_real IS NOT NULL
ORDER BY fecha
```

```sql balance_ult_fecha
SELECT max(fecha) AS fecha, CAST(max(anio) AS INTEGER) AS anio,
       CAST(arg_max(trimestre, fecha) AS INTEGER) AS trimestre
FROM mother.riqueza_balance_habitante
WHERE cod_pais = 'ES'
```

```sql balance_paises
SELECT b.pais, b.partida, b.orden, b.eur_hab AS euros
FROM mother.riqueza_balance_habitante b
WHERE b.fecha = (SELECT fecha FROM ${balance_ult_fecha})
  AND b.lado = 'Activo' AND b.partida_id <> 'activos_totales'
  AND b.cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'NL', 'BE', 'AT', 'EA')
ORDER BY b.pais, b.orden
```

```sql balance_vivienda
SELECT
    max(CASE WHEN partida_id = 'vivienda' THEN eur_hab END) / max(CASE WHEN partida_id = 'activos_totales' THEN eur_hab END) * 100 AS vivienda_pct,
    max(CASE WHEN partida_id = 'depositos' THEN eur_hab END) / max(CASE WHEN partida_id = 'activos_totales' THEN eur_hab END) * 100 AS depositos_pct
FROM mother.riqueza_balance_habitante
WHERE fecha = (SELECT fecha FROM ${balance_ult_fecha}) AND cod_pais = 'ES'
```

```sql balance_vivienda_ea
SELECT
    max(CASE WHEN partida_id = 'vivienda' THEN eur_hab END) / max(CASE WHEN partida_id = 'activos_totales' THEN eur_hab END) * 100 AS vivienda_pct
FROM mother.riqueza_balance_habitante
WHERE fecha = (SELECT fecha FROM ${balance_ult_fecha}) AND cod_pais = 'EA'
```

```sql conc
SELECT fecha, pais, riqueza_top10_pct, riqueza_mitad_inferior_pct, gini_riqueza
FROM mother.riqueza_concentracion
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EA')
ORDER BY fecha, pais
```

```sql conc_es
SELECT fecha, anio, trimestre, riqueza_top10_pct, riqueza_top5_pct, riqueza_mitad_inferior_pct, gini_riqueza,
       riqueza_mediana_hogar_eur, riqueza_media_hogar_eur
FROM mother.riqueza_concentracion
WHERE cod_pais = 'ES'
ORDER BY fecha
```

```sql conc_es_largo
SELECT fecha, 'El 10 % más rico' AS grupo, riqueza_top10_pct AS cuota FROM ${conc_es}
UNION ALL
SELECT fecha, 'El 5 % más rico', riqueza_top5_pct FROM ${conc_es}
UNION ALL
SELECT fecha, 'La mitad menos rica', riqueza_mitad_inferior_pct FROM ${conc_es}
ORDER BY fecha, grupo
```

```sql conc_ultimos
SELECT c.cod_pais, c.pais, c.es_agregado, CAST(c.anio AS INTEGER) AS anio, c.riqueza_top10_pct, c.riqueza_mitad_inferior_pct, c.gini_riqueza
FROM mother.riqueza_concentracion c
WHERE c.fecha = (SELECT max(c2.fecha) FROM mother.riqueza_concentracion c2 WHERE c2.cod_pais = c.cod_pais)
```

```sql conc_ranking
SELECT
    pais,
    riqueza_top10_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_agregado THEN 'Zona euro' ELSE 'Otros países' END AS grupo
FROM ${conc_ultimos}
ORDER BY riqueza_top10_pct DESC
```

```sql conc_mapa
SELECT cod_pais, pais, anio, riqueza_top10_pct AS valor FROM ${conc_ultimos} WHERE NOT es_agregado
```

```sql conc_hitos
SELECT
    (SELECT riqueza_top10_pct FROM ${conc_ultimos} WHERE cod_pais = 'EA') AS ea_top10,
    (SELECT riqueza_mitad_inferior_pct FROM ${conc_ultimos} WHERE cod_pais = 'EA') AS ea_mitad,
    (SELECT count(*) + 1 FROM ${conc_ultimos} o WHERE NOT o.es_agregado
        AND o.riqueza_top10_pct > (SELECT riqueza_top10_pct FROM ${conc_ultimos} WHERE cod_pais = 'ES')) AS puesto,
    (SELECT count(*) FROM ${conc_ultimos} WHERE NOT es_agregado) AS paises,
    (SELECT riqueza_top10_pct FROM ${conc_es} ORDER BY fecha LIMIT 1) AS es_top10_ini,
    (SELECT CAST(anio AS INTEGER) FROM ${conc_es} ORDER BY fecha LIMIT 1) AS anio_ini
```

```sql ahorro_trim
SELECT fecha, pais, tasa_ahorro_pct
FROM mother.riqueza_ahorro_trimestral
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND fecha >= '2000-01-01'
ORDER BY fecha, pais
```

```sql ahorro_es
SELECT a.fecha, a.anio, a.trimestre, a.tasa_ahorro_pct, u.tasa_ahorro_pct AS ue_pct
FROM mother.riqueza_ahorro_trimestral a
LEFT JOIN mother.riqueza_ahorro_trimestral u ON u.cod_pais = 'EU27_2020' AND u.fecha = a.fecha
WHERE a.cod_pais = 'ES' AND a.fecha >= '2000-01-01'
ORDER BY a.fecha
```

```sql ahorro_hitos
SELECT
    (SELECT CAST(anio AS INTEGER) FROM ${ahorro_es} ORDER BY tasa_ahorro_pct LIMIT 1) AS anio_min,
    (SELECT trimestre FROM ${ahorro_es} ORDER BY tasa_ahorro_pct LIMIT 1) AS trim_min,
    (SELECT tasa_ahorro_pct FROM ${ahorro_es} ORDER BY tasa_ahorro_pct LIMIT 1) AS min,
    (SELECT CAST(anio AS INTEGER) FROM ${ahorro_es} ORDER BY tasa_ahorro_pct DESC LIMIT 1) AS anio_max,
    (SELECT trimestre FROM ${ahorro_es} ORDER BY tasa_ahorro_pct DESC LIMIT 1) AS trim_max,
    (SELECT tasa_ahorro_pct FROM ${ahorro_es} ORDER BY tasa_ahorro_pct DESC LIMIT 1) AS max
```

```sql ahorro_paises
SELECT
    pais,
    tasa_ahorro_pct,
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM mother.riqueza_ahorro_deuda_paises
WHERE anio = (SELECT max(anio) FROM mother.riqueza_ahorro_deuda_paises WHERE cod_pais = 'ES' AND tasa_ahorro_pct IS NOT NULL)
  AND tasa_ahorro_pct IS NOT NULL
  AND (es_miembro_ue OR cod_pais = 'EU27_2020')
ORDER BY tasa_ahorro_pct DESC
```

```sql deuda
SELECT CAST(anio AS INTEGER) AS anio, pais, deuda_renta_pct
FROM mother.riqueza_ahorro_deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND deuda_renta_pct IS NOT NULL
ORDER BY anio, pais
```

```sql deuda_es
SELECT CAST(d.anio AS INTEGER) AS anio, make_date(CAST(d.anio AS INTEGER), 1, 1) AS fecha, d.deuda_renta_pct, u.deuda_renta_pct AS ue_pct
FROM mother.riqueza_ahorro_deuda_paises d
LEFT JOIN mother.riqueza_ahorro_deuda_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = d.anio
WHERE d.cod_pais = 'ES' AND d.deuda_renta_pct IS NOT NULL
ORDER BY d.anio
```

```sql deuda_hitos
SELECT
    (SELECT anio FROM ${deuda_es} ORDER BY deuda_renta_pct DESC LIMIT 1) AS anio_max,
    (SELECT deuda_renta_pct FROM ${deuda_es} ORDER BY deuda_renta_pct DESC LIMIT 1) AS max
```

```sql prestamos_es
SELECT fecha, partida, eur_hab_real
FROM mother.riqueza_balance_habitante
WHERE cod_pais = 'ES' AND partida_id IN ('prestamos_vivienda', 'otros_prestamos') AND eur_hab_real IS NOT NULL
ORDER BY fecha, orden
```

```sql tipos
SELECT fecha, CASE WHEN serie_id = 'euribor_12m' THEN serie ELSE serie || ' (España)' END AS serie, tipo_pct
FROM mother.riqueza_tipos_interes
WHERE (serie_id = 'euribor_12m' OR (serie_id = 'hipotecas_coste' AND cod_pais = 'ES'))
  AND fecha >= '2003-01-01'
ORDER BY fecha, serie
```

```sql tipos_paises
SELECT fecha, pais, tipo_pct
FROM mother.riqueza_tipos_interes
WHERE serie_id = 'hipotecas_coste'
ORDER BY fecha, pais
```

```sql tipos_es
SELECT fecha, serie, tipo_pct
FROM mother.riqueza_tipos_interes
WHERE cod_pais = 'ES' AND serie_id IN ('hipotecas_variable', 'hipotecas_fijo_10') AND fecha >= '2003-01-01'
ORDER BY fecha, serie
```

```sql hipoteca_es
SELECT h.fecha, h.anio, h.mes, h.tipo_pct, e.tipo_pct AS euribor_pct,
    CASE CAST(h.mes AS INTEGER) WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(CAST(h.anio AS INTEGER) AS VARCHAR) AS mes_texto
FROM mother.riqueza_tipos_interes h
LEFT JOIN mother.riqueza_tipos_interes e ON e.serie_id = 'euribor_12m' AND e.fecha = h.fecha
WHERE h.serie_id = 'hipotecas_coste' AND h.cod_pais = 'ES'
ORDER BY h.fecha
```

```sql tipos_hitos
SELECT
    (SELECT tipo_pct FROM mother.riqueza_tipos_interes WHERE serie_id = 'hipotecas_coste' AND cod_pais = 'EA' ORDER BY fecha DESC LIMIT 1) AS ea_ult,
    (SELECT min(tipo_pct) FROM ${hipoteca_es} WHERE anio >= 2019) AS es_min,
    (SELECT mes_texto FROM ${hipoteca_es} WHERE anio >= 2019 ORDER BY tipo_pct LIMIT 1) AS es_min_mes,
    (SELECT max(tipo_pct) FROM ${hipoteca_es} WHERE anio >= 2022) AS es_max,
    (SELECT mes_texto FROM ${hipoteca_es} WHERE anio >= 2022 ORDER BY tipo_pct DESC LIMIT 1) AS es_max_mes
```

# 🏦 Household wealth, savings and debt

How much families in Spain own, what they own it in, how much they owe, how much they save and what they pay on their mortgages. **Net wealth** is everything a household owns (home, other property, businesses, deposits, shares, funds, pension plans...) minus what it owes. Euro figures are **adjusted for inflation**, in {eff_hitos[0]?.anio_base} euros; those from the Survey of Household Finances are per household and those from the European Central Bank accounts, per inhabitant.

<Grid cols=4>
    <KpiCard
        title="Median net wealth per household"
        value={eff_hitos[0]?.mediana_ult}
        formattedValue="{formatNumber(eff_hitos[0]?.mediana_ult, 0)} €"
        period="EFF {eff_hitos[0]?.anio_ult}, {eff_hitos[0]?.anio_base} euros · mean: {formatNumber(eff_hitos[0]?.media_ult, 0)} €"
        source="Banco de España (EFF)"
        sparklineData={eff_total.map(d => ({...d, y: d.riqueza_mediana_eur_real}))}
    />
    <KpiCard
        title="Wealth of the richest 10%"
        value={conc_es.slice(-1)[0]?.riqueza_top10_pct}
        formattedValue="{formatNumber(conc_es.slice(-1)[0]?.riqueza_top10_pct, 1)} % of the total"
        period="{conc_es.slice(-1)[0]?.anio}, quarter {conc_es.slice(-1)[0]?.trimestre} · euro area: {formatNumber(conc_hitos[0]?.ea_top10, 1)} %"
        direction="positive-down"
        source="BCE (cuentas distributivas)"
        sparklineData={conc_es.map(d => ({...d, y: d.riqueza_top10_pct}))}
    />
    <KpiCard
        title="Household saving rate"
        value={ahorro_es.slice(-1)[0]?.tasa_ahorro_pct}
        formattedValue="{formatNumber(ahorro_es.slice(-1)[0]?.tasa_ahorro_pct, 1)} % of income"
        period="{ahorro_es.slice(-1)[0]?.anio}, quarter {ahorro_es.slice(-1)[0]?.trimestre}, seasonally adjusted · EU-27: {formatNumber(ahorro_es.slice(-1)[0]?.ue_pct, 1)} %"
        source="Eurostat"
        sparklineData={ahorro_es.map(d => ({...d, y: d.tasa_ahorro_pct}))}
    />
    <KpiCard
        title="Average rate on new mortgages"
        value={hipoteca_es.slice(-1)[0]?.tipo_pct}
        formattedValue="{formatNumber(hipoteca_es.slice(-1)[0]?.tipo_pct, 2)} %"
        period="{hipoteca_es.slice(-1)[0]?.mes_texto} · 12-month Euribor: {formatNumber(hipoteca_es.slice(-1)[0]?.euribor_pct, 2)} %"
        direction="positive-down"
        source="BCE"
        sparklineData={hipoteca_es.map(d => ({...d, y: d.tipo_pct}))}
    />
</Grid>

## How much wealth does a typical household have?

According to the Banco de España Survey of Household Finances, in {eff_hitos[0]?.anio_ult} half of households had net wealth below {formatNumber(eff_hitos[0]?.mediana_ult, 0)} € (the **median**) and the mean was {formatNumber(eff_hitos[0]?.media_ult, 0)} €. The mean is much higher because the richest households pull it up. Adjusted for inflation, the highest median in the series was in {eff_hitos[0]?.anio_max} ({formatNumber(eff_hitos[0]?.mediana_max, 0)} €) and the lowest in {eff_hitos[0]?.anio_min} ({formatNumber(eff_hitos[0]?.mediana_min, 0)} €).

<LineChart
    data={eff_total_largo}
    x=anio
    y=euros
    series=medida
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per household, {eff_hitos[0]?.anio_base} euros"
    seriesColors={{'Riqueza neta mediana': '#0f766e', 'Riqueza neta media': '#94a3b8'}}
    title="Net wealth per household in each survey wave, adjusted for inflation"
/>

<BarChart
    data={eff_renta}
    x=categoria
    y=riqueza_mediana_eur_real
    sort=false
    yFmt='#,##0" €"'
    xAxisTitle="Household income percentile"
    colorPalette={['#0f766e']}
    title="Median net wealth by household income, {eff_hitos[0]?.anio_ult}"
/>

Housing divides households: in {eff_hitos[0]?.anio_ult} the median net wealth of homeowners was {formatNumber(eff_tenencia_vivienda_ult[0]?.propietarios, 0)} € and that of renters and other tenures, {formatNumber(eff_tenencia_vivienda_ult[0]?.resto, 0)} €. How many households own and how many rent is covered in [Housing stock and tenure](/en/vivienda/parque-y-tenencia).

<LineChart
    data={eff_tenencia_vivienda}
    x=anio
    y=riqueza_mediana_eur_real
    series=categoria
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per household, {eff_hitos[0]?.anio_base} euros"
    seriesColors={{'Propiedad': '#0f766e', 'Otros regímenes de tenencia': '#f59e0b'}}
    title="Median net wealth by tenure of the main residence"
/>

## The wealth gap between young and old

**SpainFacts calculation** based on the Survey of Household Finances. It compares the median net wealth of households whose head is under 35 with that of households whose head is 65 to 74, one of the richest age groups. In {brecha_hitos[0]?.anio_ini} older households had {formatNumber(brecha_hitos[0]?.veces_ini, 1)} times the median wealth of young ones; in {brecha_hitos[0]?.anio_ult}, {formatNumber(brecha_hitos[0]?.veces_ult, 1)} times ({formatNumber(brecha_hitos[0]?.mayores_ult, 0)} € against {formatNumber(brecha_hitos[0]?.jovenes_ult, 0)} €). Adjusted for inflation, since {brecha_hitos[0]?.anio_ini} the median wealth of young households {#if brecha_hitos[0]?.jovenes_var < 0}has fallen by {formatNumber(-brecha_hitos[0]?.jovenes_var, 0)} %{:else}has risen by {formatNumber(brecha_hitos[0]?.jovenes_var, 0)} %{/if} and that of older ones {#if brecha_hitos[0]?.mayores_var < 0}has fallen by {formatNumber(-brecha_hitos[0]?.mayores_var, 0)} %{:else}has risen by {formatNumber(brecha_hitos[0]?.mayores_var, 0)} %{/if}.

<LineChart
    data={brecha_series}
    x=anio
    y=riqueza_mediana_eur_real
    series=grupo_edad
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per household, {eff_hitos[0]?.anio_base} euros"
    colorPalette={['#f59e0b', '#1d4ed8']}
    title="Median net wealth by age of the household head, adjusted for inflation"
/>

<LineChart
    data={brecha_cociente}
    x=anio
    y=veces
    series=medida
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="times the wealth of under-35s"
    seriesColors={{'Comparando la riqueza mediana': '#b91c1c', 'Comparando la riqueza media': '#94a3b8'}}
    title="How many times the wealth of households aged 65-74 is that of under-35s"
/>

In the 2014 and 2017 waves the median net wealth of young households was only a few thousand euros. With a median so close to zero the ratio shoots up, so the grey line makes the same comparison with mean wealth, which moves less. Bear in mind too that fewer and fewer young people head their own household: households with a head under 35 were {formatNumber(brecha_hitos[0]?.jovenes_hogares_pct_ini, 1)} % of the total in {brecha_hitos[0]?.anio_ini} and {formatNumber(brecha_hitos[0]?.jovenes_hogares_pct, 1)} % in {brecha_hitos[0]?.anio_ult}. Leaving home and young people's pay are covered in [Young people](/en/sociedad/jovenes).

### How many years of income is each age group's wealth worth?

Another way to measure the gap: divide each age group's median net wealth by its median gross annual income. In {brecha_hitos[0]?.anio_ult} a typical household under 35 had wealth worth {formatNumber(anios_renta[0]?.anios_de_renta, 1)} years of its income; one aged 65 to 74, {formatNumber(anios_renta[4]?.anios_de_renta, 1)} years.

<BarChart
    data={anios_renta}
    x=grupo_edad
    y=anios_de_renta
    sort=false
    yFmt='0.0'
    yAxisTitle="years of income"
    colorPalette={['#1d4ed8']}
    title="Median net wealth in years of median income, by age of the household head, {brecha_hitos[0]?.anio_ult}"
/>

<LineChart
    data={anios_renta_serie}
    x=anio
    y=anios_de_renta
    series=grupo_edad
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="years of income"
    colorPalette={['#64748b', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Median net wealth in years of median income, wave by wave"
/>

<DataTable data={brecha_tabla} rows=all>
    <Column id=anio title="Wave" fmt='0' />
    <Column id=menores_35 title="Median wealth, under 35 (€)" fmt='#,##0' />
    <Column id=de_65_a_74 title="Median wealth, aged 65-74 (€)" fmt='#,##0' />
    <Column id=veces_mediana title="Times (median)" fmt='0.0' />
    <Column id=veces_media title="Times (mean)" fmt='0.0' />
    <Column id=anios_renta_menores_35 title="Years of income, under 35" fmt='0.0' />
    <Column id=anios_renta_65_74 title="Years of income, aged 65-74" fmt='0.0' />
</DataTable>

The method, formulas and limitations are in the [methodology note](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/riqueza.md) (in Spanish).

## What do families keep their money in?

Housing is the main asset of Spanish households. In {tenencia_hitos[0]?.anio_ult} {formatNumber(tenencia_hitos[0]?.vivienda_ult, 1)} % of households owned their main residence ({formatNumber(tenencia_hitos[0]?.vivienda_ini, 1)} % in {tenencia_hitos[0]?.anio_ini}) and {formatNumber(tenencia_hitos[0]?.otras_ult, 1)} % owned other real estate. Few hold market assets: {formatNumber(tenencia_hitos[0]?.acciones_ult, 1)} % held listed shares, {formatNumber(tenencia_hitos[0]?.fondos_ult, 1)} % investment funds and {formatNumber(tenencia_hitos[0]?.pensiones_ult, 1)} % pension plans or investment life insurance.

<LineChart
    data={tenencia}
    x=anio
    y=hogares_pct
    series=activo
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of households"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#b91c1c']}
    title="Share of households holding each asset or any debt"
/>

The European Central Bank's distributional accounts spread the balance sheet of all households across the population. In quarter {balance_ult_fecha[0]?.trimestre} of {balance_ult_fecha[0]?.anio} housing was {formatNumber(balance_vivienda[0]?.vivienda_pct, 0)} % of Spanish households' assets, against {formatNumber(balance_vivienda_ea[0]?.vivienda_pct, 0)} % in the euro area as a whole, and deposits {formatNumber(balance_vivienda[0]?.depositos_pct, 0)} %.

<BarChart
    data={balance_es}
    x=anio
    y=eur_hab_real
    series=partida
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per inhabitant, {neta_es[0]?.anio_base} euros"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#fcd34d', '#a855f7', '#94a3b8']}
    title="Household assets in Spain per inhabitant, end of each year, adjusted for inflation"
/>

<BarChart
    data={balance_paises}
    x=pais
    y=euros
    series=partida
    type=stacked100
    swapXY=true
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#fcd34d', '#a855f7', '#94a3b8']}
    title="Breakdown of household assets, Q{balance_ult_fecha[0]?.trimestre} {balance_ult_fecha[0]?.anio}"
/>

<LineChart
    data={neta_paises}
    x=fecha
    y=eur_hab_real
    series=pais
    yFmt='#,##0" €"'
    yAxisTitle="€ per inhabitant, {neta_es[0]?.anio_base} euros"
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Household net wealth per inhabitant, adjusted for each country's inflation"
/>

## Is wealth more concentrated in Spain than in Europe?

In Spain the richest 10 % of households hold {formatNumber(conc_es.slice(-1)[0]?.riqueza_top10_pct, 1)} % of all household net wealth and the less wealthy half, {formatNumber(conc_es.slice(-1)[0]?.riqueza_mitad_inferior_pct, 1)} % ({formatNumber(conc_hitos[0]?.ea_top10, 1)} % and {formatNumber(conc_hitos[0]?.ea_mitad, 1)} % in the euro area). Spain ranks {conc_hitos[0]?.puesto} of {conc_hitos[0]?.paises} euro area countries by the share held by the richest 10 %. The Gini coefficient of wealth is {formatNumber(conc_es.slice(-1)[0]?.gini_riqueza, 1)} out of 100. The distribution of income is covered in [Income, poverty and inequality](/en/sociedad/desigualdad).

<LineChart
    data={conc_es_largo}
    x=fecha
    y=cuota
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% of total net wealth"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Share of household net wealth in Spain by position"
/>

<LineChart
    data={conc}
    x=fecha
    y=riqueza_top10_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% of total net wealth"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Share of net wealth held by the richest 10% of households"
/>

<MapaMundo data={conc_mapa} vista="europa" decimales={1} unidad="% of wealth" sentido="negativo" title="Share of net wealth held by the richest 10% of households, latest quarter published" height={520} />

<BarChart
    data={conc_ranking}
    x=pais
    y=riqueza_top10_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Share of net wealth held by the richest 10% by euro area country"
/>

## How much do families save?

The saving rate is the share of disposable income that households do not spend on consumption. In Spain it ranged from a low of {formatNumber(ahorro_hitos[0]?.min, 1)} % in Q{ahorro_hitos[0]?.trim_min} {ahorro_hitos[0]?.anio_min} to a high of {formatNumber(ahorro_hitos[0]?.max, 1)} % in Q{ahorro_hitos[0]?.trim_max} {ahorro_hitos[0]?.anio_max}. In the latest quarter published it was {formatNumber(ahorro_es.slice(-1)[0]?.tasa_ahorro_pct, 1)} %, against an EU-27 average of {formatNumber(ahorro_es.slice(-1)[0]?.ue_pct, 1)} %.

<LineChart
    data={ahorro_trim}
    x=fecha
    y=tasa_ahorro_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% of gross disposable income"
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#94a3b8'}}
    title="Household saving rate (seasonally adjusted)"
/>

<BarChart
    data={ahorro_paises}
    x=pais
    y=tasa_ahorro_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Household saving rate by country, {ahorro_paises[0]?.anio} (% of disposable income)"
/>

## How much do they owe?

Household debt (mostly mortgages) peaked in {deuda_hitos[0]?.anio_max} at {formatNumber(deuda_hitos[0]?.max, 0)} % of annual disposable income. Since then it has fallen to {formatNumber(deuda_es.slice(-1)[0]?.deuda_renta_pct, 0)} % in {deuda_es.slice(-1)[0]?.anio}, compared with an EU average of {formatNumber(deuda_es.slice(-1)[0]?.ue_pct, 0)} %. According to the Survey of Household Finances, {formatNumber(tenencia_hitos[0]?.deuda_ult, 1)} % of households had some debt in {tenencia_hitos[0]?.anio_ult}.

<LineChart
    data={deuda}
    x=anio
    y=deuda_renta_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of gross disposable income"
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#94a3b8'}}
    title="Household loans as % of disposable income"
/>

<BarChart
    data={prestamos_es}
    x=fecha
    y=eur_hab_real
    series=partida
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per inhabitant, {neta_es[0]?.anio_base} euros"
    colorPalette={['#1d4ed8', '#93c5fd']}
    title="Household loans in Spain per inhabitant, adjusted for inflation"
/>

## Mortgages and Euribor

The 12-month Euribor is the benchmark for most variable-rate mortgages in Spain. The average rate on new mortgages fell to a low of {formatNumber(tipos_hitos[0]?.es_min, 2)} % ({tipos_hitos[0]?.es_min_mes}) and, after the ECB rate rises, reached {formatNumber(tipos_hitos[0]?.es_max, 2)} % ({tipos_hitos[0]?.es_max_mes}). In {hipoteca_es.slice(-1)[0]?.mes_texto} it was {formatNumber(hipoteca_es.slice(-1)[0]?.tipo_pct, 2)} %, against a euro area average of {formatNumber(tipos_hitos[0]?.ea_ult, 2)} %. What the monthly payment means relative to family income is covered in [Housing affordability](/en/vivienda/esfuerzo).

<LineChart
    data={tipos}
    x=fecha
    y=tipo_pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% per year"
    seriesColors={{'Euríbor a 12 meses': '#94a3b8', 'Hipotecas nuevas: tipo medio (España)': '#b91c1c'}}
    title="12-month Euribor and average rate on new mortgages in Spain"
/>

<LineChart
    data={tipos_paises}
    x=fecha
    y=tipo_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% per year"
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Average rate on new mortgages by country"
/>

<LineChart
    data={tipos_es}
    x=fecha
    y=tipo_pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% per year"
    colorPalette={['#0f766e', '#f59e0b']}
    title="New fixed-rate and variable-rate mortgages in Spain"
/>

---

**Sources and notes.** [Banco de España, Survey of Household Finances (EFF)](https://app.bde.es/efs_www/): tables from the results articles of each wave ([2002 and 2005](https://www.bde.es/f/webbde/SES/estadis/eff/Separata_EFF_2007.pdf), [2008 to 2014](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/2017/T1/fich/beaa1701-art2.pdf), [2011 to 2017](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/19/T4/descargar/Fich/be1904-art38.pdf), [2014 to 2020](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/22/T3/Fich/be2203-art21.pdf) and [2020 to 2024](https://www.bde.es/f/webbe/SES/Secciones/Publicaciones/PublicacionesSeriadas/DocumentosOcasionales/26/Fich/do2610.pdf)); each wave is taken from the latest article that publishes it and deflated with the INE CPI. Wealth refers to the time of the interview and income is gross income for the previous year; the household head is the reference person or their partner, as defined by the Banco de España. [ECB, Distributional Wealth Accounts (DWA)](https://data.ecb.europa.eu/data/datasets/DWA): wealth distribution, Gini, mean and median per household and balance sheet per inhabitant, quarterly (Spain from late 2011), deflated with each country's HICP (Eurostat). [Eurostat, key indicators of sector accounts](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_ki/default/table) (nasa_10_ki annual and [nasq_10_ki](https://ec.europa.eu/eurostat/databrowser/view/nasq_10_ki/default/table) quarterly): gross saving rate and loans of households and non-profit institutions as % of disposable income. [ECB, MFI interest rate statistics (MIR)](https://data.ecb.europa.eu/data/datasets/MIR) (cost of borrowing for new housing loans) and [12-month Euribor](https://data.ecb.europa.eu/data/datasets/FM). The 2008 wave is missing from the share of households holding each asset.
