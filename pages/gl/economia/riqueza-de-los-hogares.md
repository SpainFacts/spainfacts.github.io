---
title: Riqueza, aforro e débeda dos fogares
description: "Riqueza neta dos fogares en España descontada a inflación, fenda de riqueza entre mozos e maiores, que activos teñen as familias, concentración da riqueza fronte á zona euro, taxa de aforro, débeda e tipos das hipotecas."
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

# 🏦 Riqueza, aforro e débeda dos fogares

Canto teñen as familias en España, en que o teñen, canto deben, canto aforran e que pagan polas súas hipotecas. A **riqueza neta** é todo o que posúe un fogar (vivenda, outras propiedades, negocios, depósitos, accións, fondos, plans de pensións...) menos o que debe. As cifras en euros van **descontada a inflación**, en euros de {eff_hitos[0]?.anio_base}; as da Enquisa Financeira das Familias son por fogar e as das contas do Banco Central Europeo, por habitante.

<Grid cols=4>
    <KpiCard
        title="Riqueza neta mediana por fogar"
        value={eff_hitos[0]?.mediana_ult}
        formattedValue="{formatNumber(eff_hitos[0]?.mediana_ult, 0)} €"
        period="EFF {eff_hitos[0]?.anio_ult}, euros de {eff_hitos[0]?.anio_base} · media: {formatNumber(eff_hitos[0]?.media_ult, 0)} €"
        source="Banco de España (EFF)"
        sparklineData={eff_total.map(d => ({...d, y: d.riqueza_mediana_eur_real}))}
    />
    <KpiCard
        title="Riqueza do 10 % máis rico"
        value={conc_es.slice(-1)[0]?.riqueza_top10_pct}
        formattedValue="{formatNumber(conc_es.slice(-1)[0]?.riqueza_top10_pct, 1)} % do total"
        period="{conc_es.slice(-1)[0]?.anio}, trimestre {conc_es.slice(-1)[0]?.trimestre} · zona euro: {formatNumber(conc_hitos[0]?.ea_top10, 1)} %"
        direction="positive-down"
        source="BCE (cuentas distributivas)"
        sparklineData={conc_es.map(d => ({...d, y: d.riqueza_top10_pct}))}
    />
    <KpiCard
        title="Taxa de aforro dos fogares"
        value={ahorro_es.slice(-1)[0]?.tasa_ahorro_pct}
        formattedValue="{formatNumber(ahorro_es.slice(-1)[0]?.tasa_ahorro_pct, 1)} % da renda"
        period="{ahorro_es.slice(-1)[0]?.anio}, trimestre {ahorro_es.slice(-1)[0]?.trimestre}, desestacionalizada · UE-27: {formatNumber(ahorro_es.slice(-1)[0]?.ue_pct, 1)} %"
        source="Eurostat"
        sparklineData={ahorro_es.map(d => ({...d, y: d.tasa_ahorro_pct}))}
    />
    <KpiCard
        title="Tipo medio das hipotecas novas"
        value={hipoteca_es.slice(-1)[0]?.tipo_pct}
        formattedValue="{formatNumber(hipoteca_es.slice(-1)[0]?.tipo_pct, 2)} %"
        period="{hipoteca_es.slice(-1)[0]?.mes_texto} · euríbor a 12 meses: {formatNumber(hipoteca_es.slice(-1)[0]?.euribor_pct, 2)} %"
        direction="positive-down"
        source="BCE"
        sparklineData={hipoteca_es.map(d => ({...d, y: d.tipo_pct}))}
    />
</Grid>

## Canta riqueza ten un fogar típico?

Segundo a Enquisa Financeira das Familias do Banco de España, en {eff_hitos[0]?.anio_ult} a metade dos fogares tiña unha riqueza neta de menos de {formatNumber(eff_hitos[0]?.mediana_ult, 0)} € (a **mediana**) e a media era de {formatNumber(eff_hitos[0]?.media_ult, 0)} €. A media é moito máis alta porque a soben os fogares máis ricos. Descontada a inflación, a mediana máis alta da serie foi a de {eff_hitos[0]?.anio_max} ({formatNumber(eff_hitos[0]?.mediana_max, 0)} €) e a máis baixa a de {eff_hitos[0]?.anio_min} ({formatNumber(eff_hitos[0]?.mediana_min, 0)} €).

<LineChart
    data={eff_total_largo}
    x=anio
    y=euros
    series=medida
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por fogar, euros de {eff_hitos[0]?.anio_base}"
    seriesColors={{'Riqueza neta mediana': '#0f766e', 'Riqueza neta media': '#94a3b8'}}
    title="Riqueza neta por fogar en cada onda da enquisa, descontada a inflación"
/>

<BarChart
    data={eff_renta}
    x=categoria
    y=riqueza_mediana_eur_real
    sort=false
    yFmt='#,##0" €"'
    xAxisTitle="Percentil de renda do fogar"
    colorPalette={['#0f766e']}
    title="Riqueza neta mediana segundo a renda do fogar, {eff_hitos[0]?.anio_ult}"
/>

A vivenda separa os fogares: en {eff_hitos[0]?.anio_ult} a riqueza neta mediana dos propietarios da súa vivenda era de {formatNumber(eff_tenencia_vivienda_ult[0]?.propietarios, 0)} € e a dos que viven de aluguer ou noutros réximes, de {formatNumber(eff_tenencia_vivienda_ult[0]?.resto, 0)} €. Cantos fogares son propietarios e cantos inquilinos cóntase en [Parque de vivendas e tenza](/gl/vivienda/parque-y-tenencia).

<LineChart
    data={eff_tenencia_vivienda}
    x=anio
    y=riqueza_mediana_eur_real
    series=categoria
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por fogar, euros de {eff_hitos[0]?.anio_base}"
    seriesColors={{'Propiedad': '#0f766e', 'Otros regímenes de tenencia': '#f59e0b'}}
    title="Riqueza neta mediana segundo a tenza da vivenda principal"
/>

## A fenda de riqueza entre mozos e maiores

**Elaboración propia** a partir da Enquisa Financeira das Familias. Compárase a riqueza neta mediana dos fogares cuxo cabeza de familia ten menos de 35 anos coa dos que teñen entre 65 e 74 anos, un dos grupos de idade máis ricos. En {brecha_hitos[0]?.anio_ini} os maiores tiñan {formatNumber(brecha_hitos[0]?.veces_ini, 1)} veces a riqueza mediana dos mozos; en {brecha_hitos[0]?.anio_ult}, {formatNumber(brecha_hitos[0]?.veces_ult, 1)} veces ({formatNumber(brecha_hitos[0]?.mayores_ult, 0)} € fronte a {formatNumber(brecha_hitos[0]?.jovenes_ult, 0)} €). Descontada a inflación, desde {brecha_hitos[0]?.anio_ini} a riqueza mediana dos fogares mozos {#if brecha_hitos[0]?.jovenes_var < 0}baixou un {formatNumber(-brecha_hitos[0]?.jovenes_var, 0)} %{:else}subiu un {formatNumber(brecha_hitos[0]?.jovenes_var, 0)} %{/if} e a dos maiores {#if brecha_hitos[0]?.mayores_var < 0}baixou un {formatNumber(-brecha_hitos[0]?.mayores_var, 0)} %{:else}subiu un {formatNumber(brecha_hitos[0]?.mayores_var, 0)} %{/if}.

<LineChart
    data={brecha_series}
    x=anio
    y=riqueza_mediana_eur_real
    series=grupo_edad
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por fogar, euros de {eff_hitos[0]?.anio_base}"
    colorPalette={['#f59e0b', '#1d4ed8']}
    title="Riqueza neta mediana por idade do cabeza de familia, descontada a inflación"
/>

<LineChart
    data={brecha_cociente}
    x=anio
    y=veces
    series=medida
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="veces a riqueza dos menores de 35"
    seriesColors={{'Comparando la riqueza mediana': '#b91c1c', 'Comparando la riqueza media': '#94a3b8'}}
    title="Cantas veces a riqueza dos fogares de 65 a 74 anos multiplica a dos menores de 35"
/>

Nas ondas de 2014 e 2017 a riqueza neta mediana dos fogares mozos foi de poucos miles de euros. Cunha mediana tan preto de cero, o cociente dispárase, así que a liña gris fai a mesma comparación coa riqueza media, que se move menos. Hai que ter en conta ademais que cada vez menos mozos teñen fogar propio: os fogares con cabeza de familia menor de 35 anos eran o {formatNumber(brecha_hitos[0]?.jovenes_hogares_pct_ini, 1)} % do total en {brecha_hitos[0]?.anio_ini} e o {formatNumber(brecha_hitos[0]?.jovenes_hogares_pct, 1)} % en {brecha_hitos[0]?.anio_ult}. A emancipación e os soldos dos mozos están en [Mocidade](/gl/sociedad/jovenes).

### Cantos anos de renda vale a riqueza de cada idade?

Outra forma de medir a fenda: dividir a riqueza neta mediana de cada grupo de idade entre a súa renda bruta anual mediana. Un fogar típico de menos de 35 anos tiña en {brecha_hitos[0]?.anio_ult} unha riqueza equivalente a {formatNumber(anios_renta[0]?.anios_de_renta, 1)} anos da súa renda; un de 65 a 74 anos, a {formatNumber(anios_renta[4]?.anios_de_renta, 1)} anos.

<BarChart
    data={anios_renta}
    x=grupo_edad
    y=anios_de_renta
    sort=false
    yFmt='0.0'
    yAxisTitle="anos de renda"
    colorPalette={['#1d4ed8']}
    title="Riqueza neta mediana en anos de renda mediana, por idade do cabeza de familia, {brecha_hitos[0]?.anio_ult}"
/>

<LineChart
    data={anios_renta_serie}
    x=anio
    y=anios_de_renta
    series=grupo_edad
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="anos de renda"
    colorPalette={['#64748b', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Riqueza neta mediana en anos de renda mediana, onda a onda"
/>

<DataTable data={brecha_tabla} rows=all>
    <Column id=anio title="Onda" fmt='0' />
    <Column id=menores_35 title="Riqueza mediana, menores de 35 (€)" fmt='#,##0' />
    <Column id=de_65_a_74 title="Riqueza mediana, 65-74 anos (€)" fmt='#,##0' />
    <Column id=veces_mediana title="Veces (mediana)" fmt='0.0' />
    <Column id=veces_media title="Veces (media)" fmt='0.0' />
    <Column id=anios_renta_menores_35 title="Anos de renda, menores de 35" fmt='0.0' />
    <Column id=anios_renta_65_74 title="Anos de renda, 65-74 anos" fmt='0.0' />
</DataTable>

O método, as fórmulas e os seus límites están na [nota de elaboración propia](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/riqueza.md) (en castelán).

## En que teñen os cartos as familias?

A vivenda é o principal activo dos fogares españois. En {tenencia_hitos[0]?.anio_ult} o {formatNumber(tenencia_hitos[0]?.vivienda_ult, 1)} % dos fogares era propietario da súa vivenda principal (o {formatNumber(tenencia_hitos[0]?.vivienda_ini, 1)} % en {tenencia_hitos[0]?.anio_ini}) e o {formatNumber(tenencia_hitos[0]?.otras_ult, 1)} % tiña outras propiedades inmobiliarias. Poucos teñen activos de bolsa: o {formatNumber(tenencia_hitos[0]?.acciones_ult, 1)} % tiña accións cotizadas, o {formatNumber(tenencia_hitos[0]?.fondos_ult, 1)} % fondos de investimento e o {formatNumber(tenencia_hitos[0]?.pensiones_ult, 1)} % plans de pensións ou seguros de vida de investimento.

<LineChart
    data={tenencia}
    x=anio
    y=hogares_pct
    series=activo
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% dos fogares"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#b91c1c']}
    title="Porcentaxe de fogares que teñen cada activo ou algunha débeda"
/>

As contas distributivas do Banco Central Europeo reparten o balance de todos os fogares entre a poboación. No {balance_ult_fecha[0]?.trimestre}.º trimestre de {balance_ult_fecha[0]?.anio} a vivenda era o {formatNumber(balance_vivienda[0]?.vivienda_pct, 0)} % dos activos dos fogares españois, fronte ao {formatNumber(balance_vivienda_ea[0]?.vivienda_pct, 0)} % no conxunto da zona euro, e os depósitos, o {formatNumber(balance_vivienda[0]?.depositos_pct, 0)} %.

<BarChart
    data={balance_es}
    x=anio
    y=eur_hab_real
    series=partida
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {neta_es[0]?.anio_base}"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#fcd34d', '#a855f7', '#94a3b8']}
    title="Activos dos fogares en España por habitante, ao final de cada ano, descontada a inflación"
/>

<BarChart
    data={balance_paises}
    x=pais
    y=euros
    series=partida
    type=stacked100
    swapXY=true
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#fcd34d', '#a855f7', '#94a3b8']}
    title="Reparto dos activos dos fogares, {balance_ult_fecha[0]?.trimestre}.º trimestre de {balance_ult_fecha[0]?.anio}"
/>

<LineChart
    data={neta_paises}
    x=fecha
    y=eur_hab_real
    series=pais
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {neta_es[0]?.anio_base}"
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Riqueza neta dos fogares por habitante, descontada a inflación de cada país"
/>

## Está a riqueza máis concentrada en España que en Europa?

En España o 10 % de fogares máis ricos ten o {formatNumber(conc_es.slice(-1)[0]?.riqueza_top10_pct, 1)} % de toda a riqueza neta dos fogares e a metade menos rica, o {formatNumber(conc_es.slice(-1)[0]?.riqueza_mitad_inferior_pct, 1)} % ({formatNumber(conc_hitos[0]?.ea_top10, 1)} % e {formatNumber(conc_hitos[0]?.ea_mitad, 1)} % na zona euro). É o país número {conc_hitos[0]?.puesto} de {conc_hitos[0]?.paises} da zona euro pola parte que leva o 10 % máis rico. O coeficiente de Gini da riqueza é de {formatNumber(conc_es.slice(-1)[0]?.gini_riqueza, 1)} sobre 100. A distribución da renda cóntase en [Renda, pobreza e desigualdade](/gl/sociedad/desigualdad).

<LineChart
    data={conc_es_largo}
    x=fecha
    y=cuota
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% da riqueza neta total"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Parte da riqueza neta dos fogares en España segundo a súa posición"
/>

<LineChart
    data={conc}
    x=fecha
    y=riqueza_top10_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% da riqueza neta total"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Parte da riqueza neta que ten o 10 % de fogares máis ricos"
/>

<MapaMundo data={conc_mapa} vista="europa" decimales={1} unidad="% da riqueza" sentido="negativo" title="Parte da riqueza neta do 10 % de fogares máis ricos, último trimestre publicado" height={520} />

<BarChart
    data={conc_ranking}
    x=pais
    y=riqueza_top10_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Parte da riqueza neta do 10 % máis rico por país da zona euro"
/>

## Canto aforran as familias?

A taxa de aforro é a parte da renda dispoñible que os fogares non gastan en consumo. En España pasou dun mínimo do {formatNumber(ahorro_hitos[0]?.min, 1)} % no {ahorro_hitos[0]?.trim_min}.º trimestre de {ahorro_hitos[0]?.anio_min} a un máximo do {formatNumber(ahorro_hitos[0]?.max, 1)} % no {ahorro_hitos[0]?.trim_max}.º de {ahorro_hitos[0]?.anio_max}. No último trimestre publicado foi do {formatNumber(ahorro_es.slice(-1)[0]?.tasa_ahorro_pct, 1)} %, fronte ao {formatNumber(ahorro_es.slice(-1)[0]?.ue_pct, 1)} % da media da UE-27.

<LineChart
    data={ahorro_trim}
    x=fecha
    y=tasa_ahorro_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% da renda dispoñible bruta"
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#94a3b8'}}
    title="Taxa de aforro dos fogares (serie desestacionalizada)"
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
    title="Taxa de aforro dos fogares por país, {ahorro_paises[0]?.anio} (% da renda dispoñible)"
/>

## Canto deben?

A débeda dos fogares (sobre todo hipotecas) chegou en {deuda_hitos[0]?.anio_max} ao {formatNumber(deuda_hitos[0]?.max, 0)} % da súa renda dispoñible anual. Desde entón baixou ata o {formatNumber(deuda_es.slice(-1)[0]?.deuda_renta_pct, 0)} % en {deuda_es.slice(-1)[0]?.anio}, fronte á media da UE ({formatNumber(deuda_es.slice(-1)[0]?.ue_pct, 0)} %). Segundo a Enquisa Financeira, o {formatNumber(tenencia_hitos[0]?.deuda_ult, 1)} % dos fogares tiña algunha débeda en {tenencia_hitos[0]?.anio_ult}.

<LineChart
    data={deuda}
    x=anio
    y=deuda_renta_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% da renda dispoñible bruta"
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#94a3b8'}}
    title="Préstamos dos fogares en % da súa renda dispoñible"
/>

<BarChart
    data={prestamos_es}
    x=fecha
    y=eur_hab_real
    series=partida
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {neta_es[0]?.anio_base}"
    colorPalette={['#1d4ed8', '#93c5fd']}
    title="Préstamos dos fogares en España por habitante, descontada a inflación"
/>

## Hipotecas e euríbor

O euríbor a 12 meses é a referencia da maioría das hipotecas a tipo variable en España. O tipo medio das hipotecas novas baixou a un mínimo do {formatNumber(tipos_hitos[0]?.es_min, 2)} % ({tipos_hitos[0]?.es_min_mes}) e, coa subida de tipos do BCE, chegou ao {formatNumber(tipos_hitos[0]?.es_max, 2)} % ({tipos_hitos[0]?.es_max_mes}). No último mes ({hipoteca_es.slice(-1)[0]?.mes_texto}) era do {formatNumber(hipoteca_es.slice(-1)[0]?.tipo_pct, 2)} %, fronte ao {formatNumber(tipos_hitos[0]?.ea_ult, 2)} % de media na zona euro. O que supón a cota sobre os ingresos das familias está en [Esforzo para mercar vivenda](/gl/vivienda/esfuerzo).

<LineChart
    data={tipos}
    x=fecha
    y=tipo_pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'Euríbor a 12 meses': '#94a3b8', 'Hipotecas nuevas: tipo medio (España)': '#b91c1c'}}
    title="Euríbor a 12 meses e tipo medio das hipotecas novas en España"
/>

<LineChart
    data={tipos_paises}
    x=fecha
    y=tipo_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Tipo medio das hipotecas novas por país"
/>

<LineChart
    data={tipos_es}
    x=fecha
    y=tipo_pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    colorPalette={['#0f766e', '#f59e0b']}
    title="Hipotecas novas en España a tipo fixo e a tipo variable"
/>

---

**Fontes e notas.** [Banco de España, Enquisa Financeira das Familias](https://app.bde.es/efs_www/): cadros dos artigos de resultados de cada onda ([2002 e 2005](https://www.bde.es/f/webbde/SES/estadis/eff/Separata_EFF_2007.pdf), [2008 a 2014](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/2017/T1/fich/beaa1701-art2.pdf), [2011 a 2017](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/19/T4/descargar/Fich/be1904-art38.pdf), [2014 a 2020](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/22/T3/Fich/be2203-art21.pdf) e [2020 a 2024](https://www.bde.es/f/webbe/SES/Secciones/Publicaciones/PublicacionesSeriadas/DocumentosOcasionales/26/Fich/do2610.pdf)); cada onda tómase do artigo máis recente que a publica e defláctase co IPC do INE. A riqueza é a do momento da entrevista e a renda, a bruta do ano anterior; o cabeza de familia é a persoa de referencia do fogar ou a súa parella segundo a definición do Banco de España. [BCE, contas distributivas da riqueza (DWA)](https://data.ecb.europa.eu/data/datasets/DWA): reparto da riqueza, Gini, media e mediana por fogar e balance por habitante, trimestral (España desde finais de 2011), deflactado co IPCH de cada país (Eurostat). [Eurostat, indicadores clave das contas de sectores](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_ki/default/table) (nasa_10_ki anual e [nasq_10_ki](https://ec.europa.eu/eurostat/databrowser/view/nasq_10_ki/default/table) trimestral): taxa de aforro bruto e préstamos dos fogares e institucións sen fins de lucro en % da súa renda dispoñible. [BCE, tipos de xuro das entidades de crédito (MIR)](https://data.ecb.europa.eu/data/datasets/MIR) (custo de financiamento dos préstamos novos para vivenda) e [euríbor a 12 meses](https://data.ecb.europa.eu/data/datasets/FM). Falta a onda de 2008 na porcentaxe de fogares con cada activo.
