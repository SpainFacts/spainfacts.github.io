---
title: Riqueza, ahorro y deuda de los hogares
description: "Riqueza neta de los hogares en España descontada la inflación, brecha de riqueza entre jóvenes y mayores, qué activos tienen las familias, concentración de la riqueza frente a la zona euro, tasa de ahorro, deuda y tipos de las hipotecas."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import MapaMundo from '../../../../../../src/lib/components/MapaMundo.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# 🏦 Riqueza, ahorro y deuda de los hogares

Cuánto tienen las familias en España, en qué lo tienen, cuánto deben, cuánto ahorran y qué pagan por sus hipotecas. La **riqueza neta** es todo lo que posee un hogar (vivienda, otras propiedades, negocios, depósitos, acciones, fondos, planes de pensiones...) menos lo que debe. Las cifras en euros van **descontada la inflación**, en euros de {eff_hitos[0]?.anio_base}; las de la Encuesta Financiera de las Familias son por hogar y las de las cuentas del Banco Central Europeo, por habitante.

<Grid cols=4>
    <KpiCard
        title="Riqueza neta mediana por hogar"
        value={eff_hitos[0]?.mediana_ult}
        formattedValue="{formatNumber(eff_hitos[0]?.mediana_ult, 0)} €"
        period="EFF {eff_hitos[0]?.anio_ult}, euros de {eff_hitos[0]?.anio_base} · media: {formatNumber(eff_hitos[0]?.media_ult, 0)} €"
        source="Banco de España (EFF)"
        sparklineData={eff_total.map(d => ({...d, y: d.riqueza_mediana_eur_real}))}
    />
    <KpiCard
        title="Riqueza del 10 % más rico"
        value={conc_es.slice(-1)[0]?.riqueza_top10_pct}
        formattedValue="{formatNumber(conc_es.slice(-1)[0]?.riqueza_top10_pct, 1)} % del total"
        period="{conc_es.slice(-1)[0]?.anio}, trimestre {conc_es.slice(-1)[0]?.trimestre} · zona euro: {formatNumber(conc_hitos[0]?.ea_top10, 1)} %"
        direction="positive-down"
        source="BCE (cuentas distributivas)"
        sparklineData={conc_es.map(d => ({...d, y: d.riqueza_top10_pct}))}
    />
    <KpiCard
        title="Tasa de ahorro de los hogares"
        value={ahorro_es.slice(-1)[0]?.tasa_ahorro_pct}
        formattedValue="{formatNumber(ahorro_es.slice(-1)[0]?.tasa_ahorro_pct, 1)} % de la renta"
        period="{ahorro_es.slice(-1)[0]?.anio}, trimestre {ahorro_es.slice(-1)[0]?.trimestre}, desestacionalizada · UE-27: {formatNumber(ahorro_es.slice(-1)[0]?.ue_pct, 1)} %"
        source="Eurostat"
        sparklineData={ahorro_es.map(d => ({...d, y: d.tasa_ahorro_pct}))}
    />
    <KpiCard
        title="Tipo medio de las hipotecas nuevas"
        value={hipoteca_es.slice(-1)[0]?.tipo_pct}
        formattedValue="{formatNumber(hipoteca_es.slice(-1)[0]?.tipo_pct, 2)} %"
        period="{hipoteca_es.slice(-1)[0]?.mes_texto} · euríbor a 12 meses: {formatNumber(hipoteca_es.slice(-1)[0]?.euribor_pct, 2)} %"
        direction="positive-down"
        source="BCE"
        sparklineData={hipoteca_es.map(d => ({...d, y: d.tipo_pct}))}
    />
</Grid>

## ¿Cuánta riqueza tiene un hogar típico?

Según la Encuesta Financiera de las Familias del Banco de España, en {eff_hitos[0]?.anio_ult} la mitad de los hogares tenía una riqueza neta de menos de {formatNumber(eff_hitos[0]?.mediana_ult, 0)} € (la **mediana**) y la media era de {formatNumber(eff_hitos[0]?.media_ult, 0)} €. La media es mucho más alta porque la suben los hogares más ricos. Descontada la inflación, la mediana más alta de la serie fue la de {eff_hitos[0]?.anio_max} ({formatNumber(eff_hitos[0]?.mediana_max, 0)} €) y la más baja la de {eff_hitos[0]?.anio_min} ({formatNumber(eff_hitos[0]?.mediana_min, 0)} €).

<LineChart
    data={eff_total_largo}
    x=anio
    y=euros
    series=medida
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por hogar, euros de {eff_hitos[0]?.anio_base}"
    seriesColors={{'Riqueza neta mediana': '#0f766e', 'Riqueza neta media': '#94a3b8'}}
    title="Riqueza neta por hogar en cada oleada de la encuesta, descontada la inflación"
/>

<BarChart
    data={eff_renta}
    x=categoria
    y=riqueza_mediana_eur_real
    sort=false
    yFmt='#,##0" €"'
    xAxisTitle="Percentil de renta del hogar"
    colorPalette={['#0f766e']}
    title="Riqueza neta mediana según la renta del hogar, {eff_hitos[0]?.anio_ult}"
/>

La vivienda separa a los hogares: en {eff_hitos[0]?.anio_ult} la riqueza neta mediana de los propietarios de su vivienda era de {formatNumber(eff_tenencia_vivienda_ult[0]?.propietarios, 0)} € y la de los que viven de alquiler u otros regímenes, de {formatNumber(eff_tenencia_vivienda_ult[0]?.resto, 0)} €. Cuántos hogares son propietarios y cuántos inquilinos se cuenta en [Parque de viviendas y tenencia](/vivienda/parque-y-tenencia).

<LineChart
    data={eff_tenencia_vivienda}
    x=anio
    y=riqueza_mediana_eur_real
    series=categoria
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por hogar, euros de {eff_hitos[0]?.anio_base}"
    seriesColors={{'Propiedad': '#0f766e', 'Otros regímenes de tenencia': '#f59e0b'}}
    title="Riqueza neta mediana según la tenencia de la vivienda principal"
/>

## La brecha de riqueza entre jóvenes y mayores

**Elaboración propia** a partir de la Encuesta Financiera de las Familias. Se compara la riqueza neta mediana de los hogares cuyo cabeza de familia tiene menos de 35 años con la de los que tienen entre 65 y 74 años, uno de los grupos de edad más ricos. En {brecha_hitos[0]?.anio_ini} los mayores tenían {formatNumber(brecha_hitos[0]?.veces_ini, 1)} veces la riqueza mediana de los jóvenes; en {brecha_hitos[0]?.anio_ult}, {formatNumber(brecha_hitos[0]?.veces_ult, 1)} veces ({formatNumber(brecha_hitos[0]?.mayores_ult, 0)} € frente a {formatNumber(brecha_hitos[0]?.jovenes_ult, 0)} €). Descontada la inflación, desde {brecha_hitos[0]?.anio_ini} la riqueza mediana de los hogares jóvenes {#if brecha_hitos[0]?.jovenes_var < 0}ha bajado un {formatNumber(-brecha_hitos[0]?.jovenes_var, 0)} %{:else}ha subido un {formatNumber(brecha_hitos[0]?.jovenes_var, 0)} %{/if} y la de los mayores {#if brecha_hitos[0]?.mayores_var < 0}ha bajado un {formatNumber(-brecha_hitos[0]?.mayores_var, 0)} %{:else}ha subido un {formatNumber(brecha_hitos[0]?.mayores_var, 0)} %{/if}.

<LineChart
    data={brecha_series}
    x=anio
    y=riqueza_mediana_eur_real
    series=grupo_edad
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por hogar, euros de {eff_hitos[0]?.anio_base}"
    colorPalette={['#f59e0b', '#1d4ed8']}
    title="Riqueza neta mediana por edad del cabeza de familia, descontada la inflación"
/>

<LineChart
    data={brecha_cociente}
    x=anio
    y=veces
    series=medida
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="veces la riqueza de los menores de 35"
    seriesColors={{'Comparando la riqueza mediana': '#b91c1c', 'Comparando la riqueza media': '#94a3b8'}}
    title="Cuántas veces la riqueza de los hogares de 65 a 74 años multiplica la de los menores de 35"
/>

En las oleadas de 2014 y 2017 la riqueza neta mediana de los hogares jóvenes fue de pocos miles de euros. Con una mediana tan cerca de cero, el cociente se dispara, así que la línea gris hace la misma comparación con la riqueza media, que se mueve menos. Hay que tener en cuenta además que cada vez menos jóvenes tienen hogar propio: los hogares con cabeza de familia menor de 35 años eran el {formatNumber(brecha_hitos[0]?.jovenes_hogares_pct_ini, 1)} % del total en {brecha_hitos[0]?.anio_ini} y el {formatNumber(brecha_hitos[0]?.jovenes_hogares_pct, 1)} % en {brecha_hitos[0]?.anio_ult}. La emancipación y los sueldos de los jóvenes están en [Jóvenes](/sociedad/jovenes).

### ¿Cuántos años de renta vale la riqueza de cada edad?

Otra forma de medir la brecha: dividir la riqueza neta mediana de cada grupo de edad entre su renta bruta anual mediana. Un hogar típico de menos de 35 años tenía en {brecha_hitos[0]?.anio_ult} una riqueza equivalente a {formatNumber(anios_renta[0]?.anios_de_renta, 1)} años de su renta; uno de 65 a 74 años, a {formatNumber(anios_renta[4]?.anios_de_renta, 1)} años.

<BarChart
    data={anios_renta}
    x=grupo_edad
    y=anios_de_renta
    sort=false
    yFmt='0.0'
    yAxisTitle="años de renta"
    colorPalette={['#1d4ed8']}
    title="Riqueza neta mediana en años de renta mediana, por edad del cabeza de familia, {brecha_hitos[0]?.anio_ult}"
/>

<LineChart
    data={anios_renta_serie}
    x=anio
    y=anios_de_renta
    series=grupo_edad
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="años de renta"
    colorPalette={['#64748b', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Riqueza neta mediana en años de renta mediana, oleada a oleada"
/>

<DataTable data={brecha_tabla} rows=all>
    <Column id=anio title="Oleada" fmt='0' />
    <Column id=menores_35 title="Riqueza mediana, menores de 35 (€)" fmt='#,##0' />
    <Column id=de_65_a_74 title="Riqueza mediana, 65-74 años (€)" fmt='#,##0' />
    <Column id=veces_mediana title="Veces (mediana)" fmt='0.0' />
    <Column id=veces_media title="Veces (media)" fmt='0.0' />
    <Column id=anios_renta_menores_35 title="Años de renta, menores de 35" fmt='0.0' />
    <Column id=anios_renta_65_74 title="Años de renta, 65-74 años" fmt='0.0' />
</DataTable>

El método, las fórmulas y sus límites están en la [nota de elaboración propia](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/riqueza.md).

## ¿En qué tienen el dinero las familias?

La vivienda es el principal activo de los hogares españoles. En {tenencia_hitos[0]?.anio_ult} el {formatNumber(tenencia_hitos[0]?.vivienda_ult, 1)} % de los hogares era propietario de su vivienda principal (el {formatNumber(tenencia_hitos[0]?.vivienda_ini, 1)} % en {tenencia_hitos[0]?.anio_ini}) y el {formatNumber(tenencia_hitos[0]?.otras_ult, 1)} % tenía otras propiedades inmobiliarias. Pocos tienen activos de bolsa: el {formatNumber(tenencia_hitos[0]?.acciones_ult, 1)} % tenía acciones cotizadas, el {formatNumber(tenencia_hitos[0]?.fondos_ult, 1)} % fondos de inversión y el {formatNumber(tenencia_hitos[0]?.pensiones_ult, 1)} % planes de pensiones o seguros de vida de inversión.

<LineChart
    data={tenencia}
    x=anio
    y=hogares_pct
    series=activo
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de los hogares"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#b91c1c']}
    title="Porcentaje de hogares que tienen cada activo o alguna deuda"
/>

Las cuentas distributivas del Banco Central Europeo reparten el balance de todos los hogares entre la población. En el {balance_ult_fecha[0]?.trimestre}.º trimestre de {balance_ult_fecha[0]?.anio} la vivienda era el {formatNumber(balance_vivienda[0]?.vivienda_pct, 0)} % de los activos de los hogares españoles, frente al {formatNumber(balance_vivienda_ea[0]?.vivienda_pct, 0)} % en el conjunto de la zona euro, y los depósitos, el {formatNumber(balance_vivienda[0]?.depositos_pct, 0)} %.

<BarChart
    data={balance_es}
    x=anio
    y=eur_hab_real
    series=partida
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {neta_es[0]?.anio_base}"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#fcd34d', '#a855f7', '#94a3b8']}
    title="Activos de los hogares en España por habitante, al final de cada año, descontada la inflación"
/>

<BarChart
    data={balance_paises}
    x=pais
    y=euros
    series=partida
    type=stacked100
    swapXY=true
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#fcd34d', '#a855f7', '#94a3b8']}
    title="Reparto de los activos de los hogares, {balance_ult_fecha[0]?.trimestre}.º trimestre de {balance_ult_fecha[0]?.anio}"
/>

<LineChart
    data={neta_paises}
    x=fecha
    y=eur_hab_real
    series=pais
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {neta_es[0]?.anio_base}"
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Riqueza neta de los hogares por habitante, descontada la inflación de cada país"
/>

## ¿Está la riqueza más concentrada en España que en Europa?

En España el 10 % de hogares más ricos tiene el {formatNumber(conc_es.slice(-1)[0]?.riqueza_top10_pct, 1)} % de toda la riqueza neta de los hogares y la mitad menos rica, el {formatNumber(conc_es.slice(-1)[0]?.riqueza_mitad_inferior_pct, 1)} % ({formatNumber(conc_hitos[0]?.ea_top10, 1)} % y {formatNumber(conc_hitos[0]?.ea_mitad, 1)} % en la zona euro). Es el país número {conc_hitos[0]?.puesto} de {conc_hitos[0]?.paises} de la zona euro por la parte que se lleva el 10 % más rico. El coeficiente de Gini de la riqueza es de {formatNumber(conc_es.slice(-1)[0]?.gini_riqueza, 1)} sobre 100. La distribución de la renta se cuenta en [Renta, pobreza y desigualdad](/sociedad/desigualdad).

<LineChart
    data={conc_es_largo}
    x=fecha
    y=cuota
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% de la riqueza neta total"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Parte de la riqueza neta de los hogares en España según su posición"
/>

<LineChart
    data={conc}
    x=fecha
    y=riqueza_top10_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% de la riqueza neta total"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Parte de la riqueza neta que tiene el 10 % de hogares más ricos"
/>

<MapaMundo data={conc_mapa} vista="europa" decimales={1} unidad="% de la riqueza" sentido="negativo" title="Parte de la riqueza neta del 10 % de hogares más ricos, último trimestre publicado" height={520} />

<BarChart
    data={conc_ranking}
    x=pais
    y=riqueza_top10_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Parte de la riqueza neta del 10 % más rico por país de la zona euro"
/>

## ¿Cuánto ahorran las familias?

La tasa de ahorro es la parte de la renta disponible que los hogares no gastan en consumo. En España pasó de un mínimo del {formatNumber(ahorro_hitos[0]?.min, 1)} % en el {ahorro_hitos[0]?.trim_min}.º trimestre de {ahorro_hitos[0]?.anio_min} a un máximo del {formatNumber(ahorro_hitos[0]?.max, 1)} % en el {ahorro_hitos[0]?.trim_max}.º de {ahorro_hitos[0]?.anio_max}. En el último trimestre publicado fue del {formatNumber(ahorro_es.slice(-1)[0]?.tasa_ahorro_pct, 1)} %, frente al {formatNumber(ahorro_es.slice(-1)[0]?.ue_pct, 1)} % de la media de la UE-27.

<LineChart
    data={ahorro_trim}
    x=fecha
    y=tasa_ahorro_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% de la renta disponible bruta"
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#94a3b8'}}
    title="Tasa de ahorro de los hogares (serie desestacionalizada)"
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
    title="Tasa de ahorro de los hogares por país, {ahorro_paises[0]?.anio} (% de la renta disponible)"
/>

## ¿Cuánto deben?

La deuda de los hogares (sobre todo hipotecas) llegó en {deuda_hitos[0]?.anio_max} al {formatNumber(deuda_hitos[0]?.max, 0)} % de su renta disponible anual. Desde entonces ha bajado hasta el {formatNumber(deuda_es.slice(-1)[0]?.deuda_renta_pct, 0)} % en {deuda_es.slice(-1)[0]?.anio}, por debajo de la media de la UE ({formatNumber(deuda_es.slice(-1)[0]?.ue_pct, 0)} %). Según la Encuesta Financiera, el {formatNumber(tenencia_hitos[0]?.deuda_ult, 1)} % de los hogares tenía alguna deuda en {tenencia_hitos[0]?.anio_ult}.

<LineChart
    data={deuda}
    x=anio
    y=deuda_renta_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de la renta disponible bruta"
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#94a3b8'}}
    title="Préstamos de los hogares en % de su renta disponible"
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
    title="Préstamos de los hogares en España por habitante, descontada la inflación"
/>

## Hipotecas y euríbor

El euríbor a 12 meses es la referencia de la mayoría de las hipotecas a tipo variable en España. El tipo medio de las hipotecas nuevas bajó a un mínimo del {formatNumber(tipos_hitos[0]?.es_min, 2)} % en {tipos_hitos[0]?.es_min_mes} y, con la subida de tipos del BCE, llegó al {formatNumber(tipos_hitos[0]?.es_max, 2)} % en {tipos_hitos[0]?.es_max_mes}. En {hipoteca_es.slice(-1)[0]?.mes_texto} era del {formatNumber(hipoteca_es.slice(-1)[0]?.tipo_pct, 2)} %, frente al {formatNumber(tipos_hitos[0]?.ea_ult, 2)} % de media en la zona euro. Lo que supone la cuota sobre los ingresos de las familias está en [Esfuerzo para comprar vivienda](/vivienda/esfuerzo).

<LineChart
    data={tipos}
    x=fecha
    y=tipo_pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'Euríbor a 12 meses': '#94a3b8', 'Hipotecas nuevas: tipo medio (España)': '#b91c1c'}}
    title="Euríbor a 12 meses y tipo medio de las hipotecas nuevas en España"
/>

<LineChart
    data={tipos_paises}
    x=fecha
    y=tipo_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Tipo medio de las hipotecas nuevas por país"
/>

<LineChart
    data={tipos_es}
    x=fecha
    y=tipo_pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    colorPalette={['#0f766e', '#f59e0b']}
    title="Hipotecas nuevas en España a tipo fijo y a tipo variable"
/>

---

**Fuentes y notas.** [Banco de España, Encuesta Financiera de las Familias](https://app.bde.es/efs_www/): cuadros de los artículos de resultados de cada oleada ([2002 y 2005](https://www.bde.es/f/webbde/SES/estadis/eff/Separata_EFF_2007.pdf), [2008 a 2014](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/2017/T1/fich/beaa1701-art2.pdf), [2011 a 2017](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/19/T4/descargar/Fich/be1904-art38.pdf), [2014 a 2020](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/22/T3/Fich/be2203-art21.pdf) y [2020 a 2024](https://www.bde.es/f/webbe/SES/Secciones/Publicaciones/PublicacionesSeriadas/DocumentosOcasionales/26/Fich/do2610.pdf)); cada oleada se toma del artículo más reciente que la publica y se deflacta con el IPC del INE. La riqueza es la del momento de la entrevista y la renta, la bruta del año anterior; el cabeza de familia es la persona de referencia del hogar o su pareja según la definición del Banco de España. [BCE, cuentas distributivas de la riqueza (DWA)](https://data.ecb.europa.eu/data/datasets/DWA): reparto de la riqueza, Gini, media y mediana por hogar y balance por habitante, trimestral (España desde finales de 2011), deflactado con el IPCA de cada país (Eurostat). [Eurostat, indicadores clave de las cuentas de sectores](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_ki/default/table) (nasa_10_ki anual y [nasq_10_ki](https://ec.europa.eu/eurostat/databrowser/view/nasq_10_ki/default/table) trimestral): tasa de ahorro bruto y préstamos de los hogares e instituciones sin fines de lucro en % de su renta disponible. [BCE, tipos de interés de las entidades de crédito (MIR)](https://data.ecb.europa.eu/data/datasets/MIR) (coste de financiación de los préstamos nuevos para vivienda) y [euríbor a 12 meses](https://data.ecb.europa.eu/data/datasets/FM). Falta la oleada de 2008 en el porcentaje de hogares con cada activo.
