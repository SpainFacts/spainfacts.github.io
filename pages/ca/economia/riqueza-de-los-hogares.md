---
title: Riquesa, estalvi i deute de les llars
description: "Riquesa neta de les llars a Espanya descomptada la inflació, bretxa de riquesa entre joves i grans, quins actius tenen les famílies, concentració de la riquesa davant la zona euro, taxa d'estalvi, deute i tipus de les hipoteques."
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

# 🏦 Riquesa, estalvi i deute de les llars

Quant tenen les famílies a Espanya, en què ho tenen, quant deuen, quant estalvien i què paguen per les hipoteques. La **riquesa neta** és tot el que posseeix una llar (habitatge, altres propietats, negocis, dipòsits, accions, fons, plans de pensions...) menys el que deu. Les xifres en euros van **descomptada la inflació**, en euros de {eff_hitos[0]?.anio_base}; les de l'Enquesta Financera de les Famílies són per llar i les dels comptes del Banc Central Europeu, per habitant.

<Grid cols=4>
    <KpiCard
        title="Riquesa neta mediana per llar"
        value={eff_hitos[0]?.mediana_ult}
        formattedValue="{formatNumber(eff_hitos[0]?.mediana_ult, 0)} €"
        period="EFF {eff_hitos[0]?.anio_ult}, euros de {eff_hitos[0]?.anio_base} · mitjana: {formatNumber(eff_hitos[0]?.media_ult, 0)} €"
        source="Banco de España (EFF)"
        sparklineData={eff_total.map(d => ({...d, y: d.riqueza_mediana_eur_real}))}
    />
    <KpiCard
        title="Riquesa del 10 % més ric"
        value={conc_es.slice(-1)[0]?.riqueza_top10_pct}
        formattedValue="{formatNumber(conc_es.slice(-1)[0]?.riqueza_top10_pct, 1)} % del total"
        period="{conc_es.slice(-1)[0]?.anio}, trimestre {conc_es.slice(-1)[0]?.trimestre} · zona euro: {formatNumber(conc_hitos[0]?.ea_top10, 1)} %"
        direction="positive-down"
        source="BCE (cuentas distributivas)"
        sparklineData={conc_es.map(d => ({...d, y: d.riqueza_top10_pct}))}
    />
    <KpiCard
        title="Taxa d'estalvi de les llars"
        value={ahorro_es.slice(-1)[0]?.tasa_ahorro_pct}
        formattedValue="{formatNumber(ahorro_es.slice(-1)[0]?.tasa_ahorro_pct, 1)} % de la renda"
        period="{ahorro_es.slice(-1)[0]?.anio}, trimestre {ahorro_es.slice(-1)[0]?.trimestre}, desestacionalitzada · UE-27: {formatNumber(ahorro_es.slice(-1)[0]?.ue_pct, 1)} %"
        source="Eurostat"
        sparklineData={ahorro_es.map(d => ({...d, y: d.tasa_ahorro_pct}))}
    />
    <KpiCard
        title="Tipus mitjà de les hipoteques noves"
        value={hipoteca_es.slice(-1)[0]?.tipo_pct}
        formattedValue="{formatNumber(hipoteca_es.slice(-1)[0]?.tipo_pct, 2)} %"
        period="{hipoteca_es.slice(-1)[0]?.mes_texto} · euríbor a 12 mesos: {formatNumber(hipoteca_es.slice(-1)[0]?.euribor_pct, 2)} %"
        direction="positive-down"
        source="BCE"
        sparklineData={hipoteca_es.map(d => ({...d, y: d.tipo_pct}))}
    />
</Grid>

## Quanta riquesa té una llar típica?

Segons l'Enquesta Financera de les Famílies del Banc d'Espanya, el {eff_hitos[0]?.anio_ult} la meitat de les llars tenia una riquesa neta de menys de {formatNumber(eff_hitos[0]?.mediana_ult, 0)} € (la **mediana**) i la mitjana era de {formatNumber(eff_hitos[0]?.media_ult, 0)} €. La mitjana és molt més alta perquè l'apugen les llars més riques. Descomptada la inflació, la mediana més alta de la sèrie va ser la del {eff_hitos[0]?.anio_max} ({formatNumber(eff_hitos[0]?.mediana_max, 0)} €) i la més baixa la del {eff_hitos[0]?.anio_min} ({formatNumber(eff_hitos[0]?.mediana_min, 0)} €).

<LineChart
    data={eff_total_largo}
    x=anio
    y=euros
    series=medida
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per llar, euros de {eff_hitos[0]?.anio_base}"
    seriesColors={{'Riqueza neta mediana': '#0f766e', 'Riqueza neta media': '#94a3b8'}}
    title="Riquesa neta per llar a cada onada de l'enquesta, descomptada la inflació"
/>

<BarChart
    data={eff_renta}
    x=categoria
    y=riqueza_mediana_eur_real
    sort=false
    yFmt='#,##0" €"'
    xAxisTitle="Percentil de renda de la llar"
    colorPalette={['#0f766e']}
    title="Riquesa neta mediana segons la renda de la llar, {eff_hitos[0]?.anio_ult}"
/>

L'habitatge separa les llars: el {eff_hitos[0]?.anio_ult} la riquesa neta mediana dels propietaris del seu habitatge era de {formatNumber(eff_tenencia_vivienda_ult[0]?.propietarios, 0)} € i la dels que viuen de lloguer o en altres règims, de {formatNumber(eff_tenencia_vivienda_ult[0]?.resto, 0)} €. Quantes llars són propietàries i quantes llogateres s'explica a [Parc d'habitatges i tinença](/ca/vivienda/parque-y-tenencia).

<LineChart
    data={eff_tenencia_vivienda}
    x=anio
    y=riqueza_mediana_eur_real
    series=categoria
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per llar, euros de {eff_hitos[0]?.anio_base}"
    seriesColors={{'Propiedad': '#0f766e', 'Otros regímenes de tenencia': '#f59e0b'}}
    title="Riquesa neta mediana segons la tinença de l'habitatge principal"
/>

## La bretxa de riquesa entre joves i grans

**Elaboració pròpia** a partir de l'Enquesta Financera de les Famílies. Es compara la riquesa neta mediana de les llars amb cap de família de menys de 35 anys amb la de les que el tenen d'entre 65 i 74 anys, un dels grups d'edat més rics. El {brecha_hitos[0]?.anio_ini} els grans tenien {formatNumber(brecha_hitos[0]?.veces_ini, 1)} vegades la riquesa mediana dels joves; el {brecha_hitos[0]?.anio_ult}, {formatNumber(brecha_hitos[0]?.veces_ult, 1)} vegades ({formatNumber(brecha_hitos[0]?.mayores_ult, 0)} € davant {formatNumber(brecha_hitos[0]?.jovenes_ult, 0)} €). Descomptada la inflació, des del {brecha_hitos[0]?.anio_ini} la riquesa mediana de les llars joves {#if brecha_hitos[0]?.jovenes_var < 0}ha baixat un {formatNumber(-brecha_hitos[0]?.jovenes_var, 0)} %{:else}ha pujat un {formatNumber(brecha_hitos[0]?.jovenes_var, 0)} %{/if} i la dels grans {#if brecha_hitos[0]?.mayores_var < 0}ha baixat un {formatNumber(-brecha_hitos[0]?.mayores_var, 0)} %{:else}ha pujat un {formatNumber(brecha_hitos[0]?.mayores_var, 0)} %{/if}.

<LineChart
    data={brecha_series}
    x=anio
    y=riqueza_mediana_eur_real
    series=grupo_edad
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per llar, euros de {eff_hitos[0]?.anio_base}"
    colorPalette={['#f59e0b', '#1d4ed8']}
    title="Riquesa neta mediana per edat del cap de família, descomptada la inflació"
/>

<LineChart
    data={brecha_cociente}
    x=anio
    y=veces
    series=medida
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="vegades la riquesa dels menors de 35"
    seriesColors={{'Comparando la riqueza mediana': '#b91c1c', 'Comparando la riqueza media': '#94a3b8'}}
    title="Quantes vegades la riquesa de les llars de 65 a 74 anys multiplica la dels menors de 35"
/>

A les onades del 2014 i el 2017 la riquesa neta mediana de les llars joves va ser de pocs milers d'euros. Amb una mediana tan a prop de zero, el quocient es dispara, així que la línia grisa fa la mateixa comparació amb la riquesa mitjana, que es mou menys. Cal tenir en compte, a més, que cada vegada menys joves tenen llar pròpia: les llars amb cap de família menor de 35 anys eren el {formatNumber(brecha_hitos[0]?.jovenes_hogares_pct_ini, 1)} % del total el {brecha_hitos[0]?.anio_ini} i el {formatNumber(brecha_hitos[0]?.jovenes_hogares_pct, 1)} % el {brecha_hitos[0]?.anio_ult}. L'emancipació i els sous dels joves són a [Joves](/ca/sociedad/jovenes).

### Quants anys de renda val la riquesa de cada edat?

Una altra manera de mesurar la bretxa: dividir la riquesa neta mediana de cada grup d'edat entre la seva renda bruta anual mediana. Una llar típica de menys de 35 anys tenia el {brecha_hitos[0]?.anio_ult} una riquesa equivalent a {formatNumber(anios_renta[0]?.anios_de_renta, 1)} anys de la seva renda; una de 65 a 74 anys, a {formatNumber(anios_renta[4]?.anios_de_renta, 1)} anys.

<BarChart
    data={anios_renta}
    x=grupo_edad
    y=anios_de_renta
    sort=false
    yFmt='0.0'
    yAxisTitle="anys de renda"
    colorPalette={['#1d4ed8']}
    title="Riquesa neta mediana en anys de renda mediana, per edat del cap de família, {brecha_hitos[0]?.anio_ult}"
/>

<LineChart
    data={anios_renta_serie}
    x=anio
    y=anios_de_renta
    series=grupo_edad
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="anys de renda"
    colorPalette={['#64748b', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Riquesa neta mediana en anys de renda mediana, onada a onada"
/>

<DataTable data={brecha_tabla} rows=all>
    <Column id=anio title="Onada" fmt='0' />
    <Column id=menores_35 title="Riquesa mediana, menors de 35 (€)" fmt='#,##0' />
    <Column id=de_65_a_74 title="Riquesa mediana, 65-74 anys (€)" fmt='#,##0' />
    <Column id=veces_mediana title="Vegades (mediana)" fmt='0.0' />
    <Column id=veces_media title="Vegades (mitjana)" fmt='0.0' />
    <Column id=anios_renta_menores_35 title="Anys de renda, menors de 35" fmt='0.0' />
    <Column id=anios_renta_65_74 title="Anys de renda, 65-74 anys" fmt='0.0' />
</DataTable>

El mètode, les fórmules i els seus límits són a la [nota d'elaboració pròpia](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/riqueza.md) (en castellà).

## En què tenen els diners les famílies?

L'habitatge és el principal actiu de les llars espanyoles. El {tenencia_hitos[0]?.anio_ult} el {formatNumber(tenencia_hitos[0]?.vivienda_ult, 1)} % de les llars era propietari del seu habitatge principal (el {formatNumber(tenencia_hitos[0]?.vivienda_ini, 1)} % el {tenencia_hitos[0]?.anio_ini}) i el {formatNumber(tenencia_hitos[0]?.otras_ult, 1)} % tenia altres propietats immobiliàries. Pocs tenen actius de borsa: el {formatNumber(tenencia_hitos[0]?.acciones_ult, 1)} % tenia accions cotitzades, el {formatNumber(tenencia_hitos[0]?.fondos_ult, 1)} % fons d'inversió i el {formatNumber(tenencia_hitos[0]?.pensiones_ult, 1)} % plans de pensions o assegurances de vida d'inversió.

<LineChart
    data={tenencia}
    x=anio
    y=hogares_pct
    series=activo
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de les llars"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#b91c1c']}
    title="Percentatge de llars que tenen cada actiu o algun deute"
/>

Els comptes distributius del Banc Central Europeu reparteixen el balanç de totes les llars entre la població. Al trimestre {balance_ult_fecha[0]?.trimestre} del {balance_ult_fecha[0]?.anio} l'habitatge era el {formatNumber(balance_vivienda[0]?.vivienda_pct, 0)} % dels actius de les llars espanyoles, davant el {formatNumber(balance_vivienda_ea[0]?.vivienda_pct, 0)} % al conjunt de la zona euro, i els dipòsits, el {formatNumber(balance_vivienda[0]?.depositos_pct, 0)} %.

<BarChart
    data={balance_es}
    x=anio
    y=eur_hab_real
    series=partida
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {neta_es[0]?.anio_base}"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#fcd34d', '#a855f7', '#94a3b8']}
    title="Actius de les llars a Espanya per habitant, al final de cada any, descomptada la inflació"
/>

<BarChart
    data={balance_paises}
    x=pais
    y=euros
    series=partida
    type=stacked100
    swapXY=true
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#fcd34d', '#a855f7', '#94a3b8']}
    title="Repartiment dels actius de les llars, trimestre {balance_ult_fecha[0]?.trimestre} del {balance_ult_fecha[0]?.anio}"
/>

<LineChart
    data={neta_paises}
    x=fecha
    y=eur_hab_real
    series=pais
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {neta_es[0]?.anio_base}"
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Riquesa neta de les llars per habitant, descomptada la inflació de cada país"
/>

## Està la riquesa més concentrada a Espanya que a Europa?

A Espanya el 10 % de llars més riques té el {formatNumber(conc_es.slice(-1)[0]?.riqueza_top10_pct, 1)} % de tota la riquesa neta de les llars i la meitat menys rica, el {formatNumber(conc_es.slice(-1)[0]?.riqueza_mitad_inferior_pct, 1)} % ({formatNumber(conc_hitos[0]?.ea_top10, 1)} % i {formatNumber(conc_hitos[0]?.ea_mitad, 1)} % a la zona euro). És el país número {conc_hitos[0]?.puesto} de {conc_hitos[0]?.paises} de la zona euro per la part que s'endú el 10 % més ric. El coeficient de Gini de la riquesa és de {formatNumber(conc_es.slice(-1)[0]?.gini_riqueza, 1)} sobre 100. La distribució de la renda s'explica a [Renda, pobresa i desigualtat](/ca/sociedad/desigualdad).

<LineChart
    data={conc_es_largo}
    x=fecha
    y=cuota
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% de la riquesa neta total"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Part de la riquesa neta de les llars a Espanya segons la seva posició"
/>

<LineChart
    data={conc}
    x=fecha
    y=riqueza_top10_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% de la riquesa neta total"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Part de la riquesa neta que té el 10 % de llars més riques"
/>

<MapaMundo data={conc_mapa} vista="europa" decimales={1} unidad="% de la riquesa" sentido="negativo" title="Part de la riquesa neta del 10 % de llars més riques, últim trimestre publicat" height={520} />

<BarChart
    data={conc_ranking}
    x=pais
    y=riqueza_top10_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Part de la riquesa neta del 10 % més ric per país de la zona euro"
/>

## Quant estalvien les famílies?

La taxa d'estalvi és la part de la renda disponible que les llars no gasten en consum. A Espanya va passar d'un mínim del {formatNumber(ahorro_hitos[0]?.min, 1)} % al trimestre {ahorro_hitos[0]?.trim_min} del {ahorro_hitos[0]?.anio_min} a un màxim del {formatNumber(ahorro_hitos[0]?.max, 1)} % al trimestre {ahorro_hitos[0]?.trim_max} del {ahorro_hitos[0]?.anio_max}. A l'últim trimestre publicat va ser del {formatNumber(ahorro_es.slice(-1)[0]?.tasa_ahorro_pct, 1)} %, davant el {formatNumber(ahorro_es.slice(-1)[0]?.ue_pct, 1)} % de la mitjana de la UE-27.

<LineChart
    data={ahorro_trim}
    x=fecha
    y=tasa_ahorro_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% de la renda disponible bruta"
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#94a3b8'}}
    title="Taxa d'estalvi de les llars (sèrie desestacionalitzada)"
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
    title="Taxa d'estalvi de les llars per país, {ahorro_paises[0]?.anio} (% de la renda disponible)"
/>

## Quant deuen?

El deute de les llars (sobretot hipoteques) va arribar el {deuda_hitos[0]?.anio_max} al {formatNumber(deuda_hitos[0]?.max, 0)} % de la seva renda disponible anual. Des d'aleshores ha baixat fins al {formatNumber(deuda_es.slice(-1)[0]?.deuda_renta_pct, 0)} % el {deuda_es.slice(-1)[0]?.anio}, davant la mitjana de la UE ({formatNumber(deuda_es.slice(-1)[0]?.ue_pct, 0)} %). Segons l'Enquesta Financera, el {formatNumber(tenencia_hitos[0]?.deuda_ult, 1)} % de les llars tenia algun deute el {tenencia_hitos[0]?.anio_ult}.

<LineChart
    data={deuda}
    x=anio
    y=deuda_renta_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de la renda disponible bruta"
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#94a3b8'}}
    title="Préstecs de les llars en % de la seva renda disponible"
/>

<BarChart
    data={prestamos_es}
    x=fecha
    y=eur_hab_real
    series=partida
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {neta_es[0]?.anio_base}"
    colorPalette={['#1d4ed8', '#93c5fd']}
    title="Préstecs de les llars a Espanya per habitant, descomptada la inflació"
/>

## Hipoteques i euríbor

L'euríbor a 12 mesos és la referència de la majoria de les hipoteques a tipus variable a Espanya. El tipus mitjà de les hipoteques noves va baixar a un mínim del {formatNumber(tipos_hitos[0]?.es_min, 2)} % ({tipos_hitos[0]?.es_min_mes}) i, amb la pujada de tipus del BCE, va arribar al {formatNumber(tipos_hitos[0]?.es_max, 2)} % ({tipos_hitos[0]?.es_max_mes}). Al darrer mes ({hipoteca_es.slice(-1)[0]?.mes_texto}) era del {formatNumber(hipoteca_es.slice(-1)[0]?.tipo_pct, 2)} %, davant el {formatNumber(tipos_hitos[0]?.ea_ult, 2)} % de mitjana a la zona euro. El que suposa la quota sobre els ingressos de les famílies és a [Esforç per comprar habitatge](/ca/vivienda/esfuerzo).

<LineChart
    data={tipos}
    x=fecha
    y=tipo_pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'Euríbor a 12 meses': '#94a3b8', 'Hipotecas nuevas: tipo medio (España)': '#b91c1c'}}
    title="Euríbor a 12 mesos i tipus mitjà de les hipoteques noves a Espanya"
/>

<LineChart
    data={tipos_paises}
    x=fecha
    y=tipo_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Tipus mitjà de les hipoteques noves per país"
/>

<LineChart
    data={tipos_es}
    x=fecha
    y=tipo_pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    colorPalette={['#0f766e', '#f59e0b']}
    title="Hipoteques noves a Espanya a tipus fix i a tipus variable"
/>

---

**Fonts i notes.** [Banc d'Espanya, Enquesta Financera de les Famílies](https://app.bde.es/efs_www/): quadres dels articles de resultats de cada onada ([2002 i 2005](https://www.bde.es/f/webbde/SES/estadis/eff/Separata_EFF_2007.pdf), [2008 a 2014](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/2017/T1/fich/beaa1701-art2.pdf), [2011 a 2017](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/19/T4/descargar/Fich/be1904-art38.pdf), [2014 a 2020](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/22/T3/Fich/be2203-art21.pdf) i [2020 a 2024](https://www.bde.es/f/webbe/SES/Secciones/Publicaciones/PublicacionesSeriadas/DocumentosOcasionales/26/Fich/do2610.pdf)); cada onada es pren de l'article més recent que la publica i es deflacta amb l'IPC de l'INE. La riquesa és la del moment de l'entrevista i la renda, la bruta de l'any anterior; el cap de família és la persona de referència de la llar o la seva parella segons la definició del Banc d'Espanya. [BCE, comptes distributius de la riquesa (DWA)](https://data.ecb.europa.eu/data/datasets/DWA): repartiment de la riquesa, Gini, mitjana i mediana per llar i balanç per habitant, trimestral (Espanya des de finals del 2011), deflactat amb l'IPCH de cada país (Eurostat). [Eurostat, indicadors clau dels comptes de sectors](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_ki/default/table) (nasa_10_ki anual i [nasq_10_ki](https://ec.europa.eu/eurostat/databrowser/view/nasq_10_ki/default/table) trimestral): taxa d'estalvi brut i préstecs de les llars i institucions sense ànim de lucre en % de la seva renda disponible. [BCE, tipus d'interès de les entitats de crèdit (MIR)](https://data.ecb.europa.eu/data/datasets/MIR) (cost de finançament dels préstecs nous per a habitatge) i [euríbor a 12 mesos](https://data.ecb.europa.eu/data/datasets/FM). Falta l'onada del 2008 en el percentatge de llars amb cada actiu.
