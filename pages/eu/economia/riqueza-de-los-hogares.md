---
title: Etxeen aberastasuna, aurrezkia eta zorra
description: "Espainiako etxeen aberastasun garbia inflazioa kenduta, gazteen eta adinekoen arteko aberastasun-arrakala, familiek zer aktibo dituzten, aberastasunaren kontzentrazioa eurogunearen aldean, aurrezki-tasa, zorra eta hipoteken interes-tasak."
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

# 🏦 Etxeen aberastasuna, aurrezkia eta zorra

Zenbat duten Espainiako familiek, zertan duten, zenbat zor duten, zenbat aurrezten duten eta zer ordaintzen duten hipotekengatik. **Aberastasun garbia** etxe batek duen guztia da (etxebizitza, beste jabetza batzuk, negozioak, gordailuak, akzioak, funtsak, pentsio-planak...) zor duena kenduta. Euroko zifrak **inflazioa kenduta** daude, {eff_hitos[0]?.anio_base}ko eurotan; Familien Finantza Inkestakoak etxeko dira, eta Europako Banku Zentralaren kontuetakoak, biztanleko.

<Grid cols=4>
    <KpiCard
        title="Etxeko aberastasun garbiaren mediana"
        value={eff_hitos[0]?.mediana_ult}
        formattedValue="{formatNumber(eff_hitos[0]?.mediana_ult, 0)} €"
        period="FFI {eff_hitos[0]?.anio_ult}, {eff_hitos[0]?.anio_base}ko euroak · batez bestekoa: {formatNumber(eff_hitos[0]?.media_ult, 0)} €"
        source="Banco de España (EFF)"
        sparklineData={eff_total.map(d => ({...d, y: d.riqueza_mediana_eur_real}))}
    />
    <KpiCard
        title="% 10 aberatsenaren aberastasuna"
        value={conc_es.slice(-1)[0]?.riqueza_top10_pct}
        formattedValue="{formatNumber(conc_es.slice(-1)[0]?.riqueza_top10_pct, 1)} % guztizkoaren"
        period="{conc_es.slice(-1)[0]?.anio}, {conc_es.slice(-1)[0]?.trimestre}. hiruhilekoa · eurogunea: % {formatNumber(conc_hitos[0]?.ea_top10, 1)}"
        direction="positive-down"
        source="BCE (cuentas distributivas)"
        sparklineData={conc_es.map(d => ({...d, y: d.riqueza_top10_pct}))}
    />
    <KpiCard
        title="Etxeen aurrezki-tasa"
        value={ahorro_es.slice(-1)[0]?.tasa_ahorro_pct}
        formattedValue="{formatNumber(ahorro_es.slice(-1)[0]?.tasa_ahorro_pct, 1)} % errentaren"
        period="{ahorro_es.slice(-1)[0]?.anio}, {ahorro_es.slice(-1)[0]?.trimestre}. hiruhilekoa, desestazionalizatua · EB-27: % {formatNumber(ahorro_es.slice(-1)[0]?.ue_pct, 1)}"
        source="Eurostat"
        sparklineData={ahorro_es.map(d => ({...d, y: d.tasa_ahorro_pct}))}
    />
    <KpiCard
        title="Hipoteka berrien batez besteko interes-tasa"
        value={hipoteca_es.slice(-1)[0]?.tipo_pct}
        formattedValue="{formatNumber(hipoteca_es.slice(-1)[0]?.tipo_pct, 2)} %"
        period="{hipoteca_es.slice(-1)[0]?.mes_texto} · 12 hilabeteko euriborra: {formatNumber(hipoteca_es.slice(-1)[0]?.euribor_pct, 2)} %"
        direction="positive-down"
        source="BCE"
        sparklineData={hipoteca_es.map(d => ({...d, y: d.tipo_pct}))}
    />
</Grid>

## Zenbat aberastasun du ohiko etxe batek?

Espainiako Bankuaren Familien Finantza Inkestaren arabera, {eff_hitos[0]?.anio_ult}(e)an etxeen erdiek {formatNumber(eff_hitos[0]?.mediana_ult, 0)} € baino aberastasun garbi txikiagoa zuten (**mediana**), eta batez bestekoa {formatNumber(eff_hitos[0]?.media_ult, 0)} € zen. Batez bestekoa askoz handiagoa da etxe aberatsenek igotzen dutelako. Inflazioa kenduta, serieko medianarik handiena {eff_hitos[0]?.anio_max}koa izan zen ({formatNumber(eff_hitos[0]?.mediana_max, 0)} €), eta txikiena {eff_hitos[0]?.anio_min}koa ({formatNumber(eff_hitos[0]?.mediana_min, 0)} €).

<LineChart
    data={eff_total_largo}
    x=anio
    y=euros
    series=medida
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ etxeko, {eff_hitos[0]?.anio_base}ko euroak"
    seriesColors={{'Riqueza neta mediana': '#0f766e', 'Riqueza neta media': '#94a3b8'}}
    title="Etxeko aberastasun garbia inkestaren olatu bakoitzean, inflazioa kenduta"
/>

<BarChart
    data={eff_renta}
    x=categoria
    y=riqueza_mediana_eur_real
    sort=false
    yFmt='#,##0" €"'
    xAxisTitle="Etxearen errenta-pertzentila"
    colorPalette={['#0f766e']}
    title="Aberastasun garbiaren mediana etxearen errentaren arabera, {eff_hitos[0]?.anio_ult}"
/>

Etxebizitzak bereizten ditu etxeak: {eff_hitos[0]?.anio_ult}(e)an etxebizitzaren jabeen aberastasun garbiaren mediana {formatNumber(eff_tenencia_vivienda_ult[0]?.propietarios, 0)} € zen, eta alokairuan edo beste erregimen batzuetan bizi direnena, {formatNumber(eff_tenencia_vivienda_ult[0]?.resto, 0)} €. Zenbat etxe diren jabe eta zenbat maizter [Etxebizitza-parkea eta edukitza](/eu/vivienda/parque-y-tenencia) orrian kontatzen da.

<LineChart
    data={eff_tenencia_vivienda}
    x=anio
    y=riqueza_mediana_eur_real
    series=categoria
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ etxeko, {eff_hitos[0]?.anio_base}ko euroak"
    seriesColors={{'Propiedad': '#0f766e', 'Otros regímenes de tenencia': '#f59e0b'}}
    title="Aberastasun garbiaren mediana etxebizitza nagusiaren edukitzaren arabera"
/>

## Gazteen eta adinekoen arteko aberastasun-arrakala

**Elaborazio propioa**, Familien Finantza Inkestatik abiatuta. Familiaburua 35 urtetik beherakoa duten etxeen aberastasun garbiaren mediana alderatzen da 65 eta 74 urte artekoa dutenenarekin, adin-talde aberatsenetako batekin. {brecha_hitos[0]?.anio_ini}(e)an adinekoek gazteen aberastasun-medianaren {formatNumber(brecha_hitos[0]?.veces_ini, 1)} aldiz zuten; {brecha_hitos[0]?.anio_ult}(e)an, {formatNumber(brecha_hitos[0]?.veces_ult, 1)} aldiz ({formatNumber(brecha_hitos[0]?.mayores_ult, 0)} € eta {formatNumber(brecha_hitos[0]?.jovenes_ult, 0)} €). Inflazioa kenduta, {brecha_hitos[0]?.anio_ini}(e)tik etxe gazteen aberastasun-mediana {#if brecha_hitos[0]?.jovenes_var < 0}% {formatNumber(-brecha_hitos[0]?.jovenes_var, 0)} jaitsi da{:else}% {formatNumber(brecha_hitos[0]?.jovenes_var, 0)} igo da{/if}, eta adinekoena {#if brecha_hitos[0]?.mayores_var < 0}% {formatNumber(-brecha_hitos[0]?.mayores_var, 0)} jaitsi da{:else}% {formatNumber(brecha_hitos[0]?.mayores_var, 0)} igo da{/if}.

<LineChart
    data={brecha_series}
    x=anio
    y=riqueza_mediana_eur_real
    series=grupo_edad
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ etxeko, {eff_hitos[0]?.anio_base}ko euroak"
    colorPalette={['#f59e0b', '#1d4ed8']}
    title="Aberastasun garbiaren mediana familiaburuaren adinaren arabera, inflazioa kenduta"
/>

<LineChart
    data={brecha_cociente}
    x=anio
    y=veces
    series=medida
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="35 urtetik beherakoen aberastasunaren aldiz"
    seriesColors={{'Comparando la riqueza mediana': '#b91c1c', 'Comparando la riqueza media': '#94a3b8'}}
    title="65-74 urteko etxeen aberastasunak zenbat aldiz biderkatzen duen 35 urtetik beherakoena"
/>

2014ko eta 2017ko olatuetan etxe gazteen aberastasun garbiaren mediana euro mila gutxi batzuk izan zen. Mediana zerotik hain hurbil egonda, zatidura izugarri igotzen da; horregatik, lerro grisak konparazio bera egiten du batez besteko aberastasunarekin, gutxiago mugitzen baita. Gainera, kontuan hartu behar da gero eta gazte gutxiagok dutela etxe propioa: familiaburua 35 urtetik beherakoa zuten etxeak guztizkoaren % {formatNumber(brecha_hitos[0]?.jovenes_hogares_pct_ini, 1)} ziren {brecha_hitos[0]?.anio_ini}(e)an, eta % {formatNumber(brecha_hitos[0]?.jovenes_hogares_pct, 1)} {brecha_hitos[0]?.anio_ult}(e)an. Gazteen emantzipazioa eta soldatak [Gazteak](/eu/sociedad/jovenes) orrian daude.

### Adin bakoitzeko aberastasunak zenbat urteko errenta balio du?

Arrakala neurtzeko beste modu bat: adin-talde bakoitzaren aberastasun garbiaren mediana bere urteko errenta gordinaren medianaz zatitzea. 35 urtetik beherako ohiko etxe batek {brecha_hitos[0]?.anio_ult}(e)an bere errentaren {formatNumber(anios_renta[0]?.anios_de_renta, 1)} urteren pareko aberastasuna zuen; 65-74 urteko batek, {formatNumber(anios_renta[4]?.anios_de_renta, 1)} urterena.

<BarChart
    data={anios_renta}
    x=grupo_edad
    y=anios_de_renta
    sort=false
    yFmt='0.0'
    yAxisTitle="errenta-urteak"
    colorPalette={['#1d4ed8']}
    title="Aberastasun garbiaren mediana errenta medianaren urteetan, familiaburuaren adinaren arabera, {brecha_hitos[0]?.anio_ult}"
/>

<LineChart
    data={anios_renta_serie}
    x=anio
    y=anios_de_renta
    series=grupo_edad
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="errenta-urteak"
    colorPalette={['#64748b', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Aberastasun garbiaren mediana errenta medianaren urteetan, olatuz olatu"
/>

<DataTable data={brecha_tabla} rows=all>
    <Column id=anio title="Olatua" fmt='0' />
    <Column id=menores_35 title="Aberastasun-mediana, 35 urtetik behera (€)" fmt='#,##0' />
    <Column id=de_65_a_74 title="Aberastasun-mediana, 65-74 urte (€)" fmt='#,##0' />
    <Column id=veces_mediana title="Aldiz (mediana)" fmt='0.0' />
    <Column id=veces_media title="Aldiz (batez bestekoa)" fmt='0.0' />
    <Column id=anios_renta_menores_35 title="Errenta-urteak, 35 urtetik behera" fmt='0.0' />
    <Column id=anios_renta_65_74 title="Errenta-urteak, 65-74 urte" fmt='0.0' />
</DataTable>

Metodoa, formulak eta haien mugak [elaborazio propioaren oharrean](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/riqueza.md) daude (gaztelaniaz).

## Zertan dute dirua familiek?

Etxebizitza da Espainiako etxeen aktibo nagusia. {tenencia_hitos[0]?.anio_ult}(e)an etxeen % {formatNumber(tenencia_hitos[0]?.vivienda_ult, 1)} zen bere etxebizitza nagusiaren jabe (% {formatNumber(tenencia_hitos[0]?.vivienda_ini, 1)} {tenencia_hitos[0]?.anio_ini}(e)an), eta % {formatNumber(tenencia_hitos[0]?.otras_ult, 1)}(e)k beste higiezin batzuk zituen. Gutxik dute burtsa-aktiborik: % {formatNumber(tenencia_hitos[0]?.acciones_ult, 1)}(e)k akzio kotizatuak zituen, % {formatNumber(tenencia_hitos[0]?.fondos_ult, 1)}(e)k inbertsio-funtsak eta % {formatNumber(tenencia_hitos[0]?.pensiones_ult, 1)}(e)k pentsio-planak edo inbertsiozko bizi-aseguruak.

<LineChart
    data={tenencia}
    x=anio
    y=hogares_pct
    series=activo
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="etxeen %"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#b91c1c']}
    title="Aktibo bakoitza edo zorren bat duten etxeen ehunekoa"
/>

Europako Banku Zentralaren banaketa-kontuek etxe guztien balantzea biztanleen artean banatzen dute. {balance_ult_fecha[0]?.anio}ko {balance_ult_fecha[0]?.trimestre}. hiruhilekoan etxebizitza Espainiako etxeen aktiboen % {formatNumber(balance_vivienda[0]?.vivienda_pct, 0)} zen, eurogune osoko % {formatNumber(balance_vivienda_ea[0]?.vivienda_pct, 0)}(r)en aldean, eta gordailuak, % {formatNumber(balance_vivienda[0]?.depositos_pct, 0)}.

<BarChart
    data={balance_es}
    x=anio
    y=eur_hab_real
    series=partida
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {neta_es[0]?.anio_base}ko euroak"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#fcd34d', '#a855f7', '#94a3b8']}
    title="Espainiako etxeen aktiboak biztanleko, urte bakoitzaren amaieran, inflazioa kenduta"
/>

<BarChart
    data={balance_paises}
    x=pais
    y=euros
    series=partida
    type=stacked100
    swapXY=true
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#93c5fd', '#f59e0b', '#fcd34d', '#a855f7', '#94a3b8']}
    title="Etxeen aktiboen banaketa, {balance_ult_fecha[0]?.anio}ko {balance_ult_fecha[0]?.trimestre}. hiruhilekoa"
/>

<LineChart
    data={neta_paises}
    x=fecha
    y=eur_hab_real
    series=pais
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {neta_es[0]?.anio_base}ko euroak"
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Etxeen aberastasun garbia biztanleko, herrialde bakoitzeko inflazioa kenduta"
/>

## Aberastasuna kontzentratuago dago Espainian Europan baino?

Espainian etxe aberatsenen % 10ak etxeen aberastasun garbi osoaren % {formatNumber(conc_es.slice(-1)[0]?.riqueza_top10_pct, 1)} du, eta erdi ez hain aberatsak, % {formatNumber(conc_es.slice(-1)[0]?.riqueza_mitad_inferior_pct, 1)} (% {formatNumber(conc_hitos[0]?.ea_top10, 1)} eta % {formatNumber(conc_hitos[0]?.ea_mitad, 1)} euroguneak). Euroguneko {conc_hitos[0]?.paises} herrialdeetatik {conc_hitos[0]?.puesto}. da % 10 aberatsenak daraman zatiari dagokionez. Aberastasunaren Gini koefizientea {formatNumber(conc_es.slice(-1)[0]?.gini_riqueza, 1)} da 100etik. Errentaren banaketa [Errenta, pobrezia eta desberdintasuna](/eu/sociedad/desigualdad) orrian kontatzen da.

<LineChart
    data={conc_es_largo}
    x=fecha
    y=cuota
    series=grupo
    yFmt='0"%"'
    yAxisTitle="aberastasun garbi osoaren %"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Espainiako etxeen aberastasun garbiaren zatia, haien posizioaren arabera"
/>

<LineChart
    data={conc}
    x=fecha
    y=riqueza_top10_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="aberastasun garbi osoaren %"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Etxe aberatsenen % 10ak duen aberastasun garbiaren zatia"
/>

<MapaMundo data={conc_mapa} vista="europa" decimales={1} unidad="aberastasunaren %" sentido="negativo" title="Etxe aberatsenen % 10aren aberastasun garbiaren zatia, argitaratutako azken hiruhilekoa" height={520} />

<BarChart
    data={conc_ranking}
    x=pais
    y=riqueza_top10_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="% 10 aberatsenaren aberastasun garbiaren zatia euroguneko herrialdeka"
/>

## Zenbat aurrezten dute familiek?

Aurrezki-tasa etxeek kontsumoan gastatzen ez duten errenta erabilgarriaren zatia da. Espainian, {ahorro_hitos[0]?.anio_min}ko {ahorro_hitos[0]?.trim_min}. hiruhilekoko % {formatNumber(ahorro_hitos[0]?.min, 1)}eko gutxienekotik {ahorro_hitos[0]?.anio_max}ko {ahorro_hitos[0]?.trim_max}. hiruhilekoko % {formatNumber(ahorro_hitos[0]?.max, 1)}eko gehienekora igaro zen. Argitaratutako azken hiruhilekoan % {formatNumber(ahorro_es.slice(-1)[0]?.tasa_ahorro_pct, 1)} izan zen, EB-27ko batez besteko % {formatNumber(ahorro_es.slice(-1)[0]?.ue_pct, 1)}(r)en aldean.

<LineChart
    data={ahorro_trim}
    x=fecha
    y=tasa_ahorro_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="errenta erabilgarri gordinaren %"
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#94a3b8'}}
    title="Etxeen aurrezki-tasa (serie desestazionalizatua)"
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
    title="Etxeen aurrezki-tasa herrialdeka, {ahorro_paises[0]?.anio} (errenta erabilgarriaren %)"
/>

## Zenbat zor dute?

Etxeen zorra (batez ere hipotekak) urteko errenta erabilgarriaren % {formatNumber(deuda_hitos[0]?.max, 0)}(e)ra iritsi zen {deuda_hitos[0]?.anio_max}(e)an. Harrezkero % {formatNumber(deuda_es.slice(-1)[0]?.deuda_renta_pct, 0)}(e)ra jaitsi da {deuda_es.slice(-1)[0]?.anio}(e)an; EBko batez bestekoa % {formatNumber(deuda_es.slice(-1)[0]?.ue_pct, 0)} da. Finantza Inkestaren arabera, etxeen % {formatNumber(tenencia_hitos[0]?.deuda_ult, 1)}(e)k zorren bat zuen {tenencia_hitos[0]?.anio_ult}(e)an.

<LineChart
    data={deuda}
    x=anio
    y=deuda_renta_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="errenta erabilgarri gordinaren %"
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#94a3b8'}}
    title="Etxeen maileguak, errenta erabilgarriaren %"
/>

<BarChart
    data={prestamos_es}
    x=fecha
    y=eur_hab_real
    series=partida
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {neta_es[0]?.anio_base}ko euroak"
    colorPalette={['#1d4ed8', '#93c5fd']}
    title="Espainiako etxeen maileguak biztanleko, inflazioa kenduta"
/>

## Hipotekak eta euriborra

12 hilabeteko euriborra da Espainiako interes aldakorreko hipoteka gehienen erreferentzia. Hipoteka berrien batez besteko interes-tasa % {formatNumber(tipos_hitos[0]?.es_min, 2)}(e)ra jaitsi zen gutxienez ({tipos_hitos[0]?.es_min_mes}) eta, EBZren tasa-igoerarekin, % {formatNumber(tipos_hitos[0]?.es_max, 2)}(e)ra iritsi zen ({tipos_hitos[0]?.es_max_mes}). Azken hilabetean ({hipoteca_es.slice(-1)[0]?.mes_texto}) % {formatNumber(hipoteca_es.slice(-1)[0]?.tipo_pct, 2)} zen; euroguneko batez bestekoa, % {formatNumber(tipos_hitos[0]?.ea_ult, 2)}. Kuotak familien diru-sarreretan duen pisua [Etxebizitza erosteko ahalegina](/eu/vivienda/esfuerzo) orrian dago.

<LineChart
    data={tipos}
    x=fecha
    y=tipo_pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="urteko %"
    seriesColors={{'Euríbor a 12 meses': '#94a3b8', 'Hipotecas nuevas: tipo medio (España)': '#b91c1c'}}
    title="12 hilabeteko euriborra eta Espainiako hipoteka berrien batez besteko interes-tasa"
/>

<LineChart
    data={tipos_paises}
    x=fecha
    y=tipo_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="urteko %"
    seriesColors={{'España': '#b91c1c', 'Zona euro': '#94a3b8'}}
    title="Hipoteka berrien batez besteko interes-tasa herrialdeka"
/>

<LineChart
    data={tipos_es}
    x=fecha
    y=tipo_pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="urteko %"
    colorPalette={['#0f766e', '#f59e0b']}
    title="Espainiako hipoteka berriak, interes finkoan eta aldakorrean"
/>

---

**Iturriak eta oharrak.** [Espainiako Bankua, Familien Finantza Inkesta](https://app.bde.es/efs_www/): olatu bakoitzaren emaitzen artikuluetako taulak ([2002 eta 2005](https://www.bde.es/f/webbde/SES/estadis/eff/Separata_EFF_2007.pdf), [2008tik 2014ra](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/2017/T1/fich/beaa1701-art2.pdf), [2011tik 2017ra](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/19/T4/descargar/Fich/be1904-art38.pdf), [2014tik 2020ra](https://www.bde.es/f/webbde/SES/Secciones/Publicaciones/InformesBoletinesRevistas/ArticulosAnaliticos/22/T3/Fich/be2203-art21.pdf) eta [2020tik 2024ra](https://www.bde.es/f/webbe/SES/Secciones/Publicaciones/PublicacionesSeriadas/DocumentosOcasionales/26/Fich/do2610.pdf)); olatu bakoitza argitaratzen duen artikulurik berrienetik hartzen da, eta INEren KPIarekin deflaktatzen da. Aberastasuna elkarrizketaren unekoa da, eta errenta, aurreko urteko errenta gordina; familiaburua etxeko erreferentziako pertsona edo haren bikotekidea da, Espainiako Bankuaren definizioaren arabera. [EBZ, aberastasunaren banaketa-kontuak (DWA)](https://data.ecb.europa.eu/data/datasets/DWA): aberastasunaren banaketa, Gini, etxeko batez bestekoa eta mediana eta biztanleko balantzea, hiruhilekoka (Espainia 2011 amaieratik), herrialde bakoitzeko KPIHarekin deflaktatua (Eurostat). [Eurostat, sektore-kontuen adierazle nagusiak](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_ki/default/table) (nasa_10_ki urtekoa eta [nasq_10_ki](https://ec.europa.eu/eurostat/databrowser/view/nasq_10_ki/default/table) hiruhilekokoa): etxeen eta irabazi-asmorik gabeko erakundeen aurrezki-tasa gordina eta maileguak, errenta erabilgarriaren %. [EBZ, kreditu-erakundeen interes-tasak (MIR)](https://data.ecb.europa.eu/data/datasets/MIR) (etxebizitzarako mailegu berrien finantzaketa-kostua) eta [12 hilabeteko euriborra](https://data.ecb.europa.eu/data/datasets/FM). Aktibo bakoitza duten etxeen ehunekoan 2008ko olatua falta da.
