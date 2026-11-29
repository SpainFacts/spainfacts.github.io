---
title: Cost of living and purchasing power
description: "How much eggs, olive oil, electricity or rent have risen since 2019, what they cost in euros and in minutes of work, inflation by household income, what households spend on and whether Spain is expensive or cheap compared with Europe."
i18n_origen: 748c057a3111
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql general
SELECT fecha, indice_2019, var_anual_pct, strftime(fecha, '%m/%Y') AS mes_txt
FROM mother.costevida_precios_ipc
WHERE es_general AND fecha >= DATE '2019-01-01'
ORDER BY fecha
```

```sql subida
SELECT *, strftime(fecha, '%m/%Y') AS mes_txt
FROM mother.costevida_productos_subida
WHERE destacado OR es_general
ORDER BY subida_2019_pct DESC NULLS LAST
```

```sql subida_resumen
SELECT
    max(mes_txt) AS mes_txt,
    max(subida_2019_pct) FILTER (WHERE es_general) AS general_2019,
    max(subida_2021_pct) FILTER (WHERE es_general) AS general_2021,
    max(var_anual_pct) FILTER (WHERE es_general) AS general_anual,
    arg_max(producto, subida_2019_pct) FILTER (WHERE NOT es_general) AS p_max,
    max(subida_2019_pct) FILTER (WHERE NOT es_general) AS s_max,
    arg_min(producto, subida_2019_pct) FILTER (WHERE NOT es_general) AS p_min,
    min(subida_2019_pct) FILTER (WHERE NOT es_general) AS s_min,
    count(*) FILTER (WHERE NOT es_general AND dif_general_2019_pp > 0) AS mas_que_ipc,
    count(*) FILTER (WHERE NOT es_general AND subida_2019_pct IS NOT NULL) AS con_dato,
    max(subida_2019_pct) FILTER (WHERE producto = 'Aceite (de oliva y otros)') AS aceite,
    max(subida_2019_pct) FILTER (WHERE producto = 'Huevos') AS huevos,
    max(subida_2019_pct) FILTER (WHERE producto = 'Electricidad') AS luz,
    max(subida_2019_pct) FILTER (WHERE producto = 'Alquiler de la vivienda') AS alquiler,
    max(subida_2019_pct) FILTER (WHERE producto = 'Restaurantes, bares y cafeterías') AS restaurantes
FROM ${subida}
```

```sql subida_alimentos
SELECT producto, subida_2019_pct, subida_2021_pct
FROM ${subida}
WHERE categoria IN ('Alimentación', 'General') AND subida_2019_pct IS NOT NULL
ORDER BY subida_2019_pct DESC
```

```sql subida_resto
SELECT producto, subida_2019_pct, subida_2021_pct
FROM ${subida}
WHERE categoria NOT IN ('Alimentación') AND subida_2019_pct IS NOT NULL
ORDER BY subida_2019_pct DESC
```

```sql lista_productos
SELECT DISTINCT producto, orden
FROM mother.costevida_precios_ipc
WHERE destacado AND indice_2019 IS NOT NULL
ORDER BY orden
```

<!-- consultas del producto elegido: el desplegable tiene valor por defecto -->

```sql serie_producto
SELECT fecha, producto AS serie, indice_2019
FROM mother.costevida_precios_ipc
WHERE (producto = '${inputs.producto.value}' OR es_general) AND fecha >= DATE '2017-01-01' AND indice_2019 IS NOT NULL
ORDER BY fecha, serie
```

```sql serie_producto_var
SELECT fecha, var_anual_pct
FROM mother.costevida_precios_ipc
WHERE producto = '${inputs.producto.value}' AND var_anual_pct IS NOT NULL AND fecha >= DATE '2015-01-01'
ORDER BY fecha
```

```sql euros
SELECT *
FROM mother.costevida_precios_euros
WHERE destacado
ORDER BY orden, anio
```

```sql euros_ult
SELECT
    u.producto,
    u.unidad,
    u.precio_eur,
    p.precio_eur_real AS precio_real_inicio,
    u.precio_eur_real AS precio_real_fin,
    100 * (u.precio_eur_real / p.precio_eur_real - 1) AS cambio_real_pct,
    u.anio,
    p.anio AS anio_inicio,
    u.anio_base
FROM ${euros} u
JOIN ${euros} p ON p.producto = u.producto AND p.anio = (SELECT min(anio) FROM ${euros})
WHERE u.anio = (SELECT max(anio) FROM ${euros})
ORDER BY u.orden
```

```sql euros_resumen
SELECT
    max(anio) AS anio,
    max(anio_inicio) AS anio_inicio,
    max(anio_base) AS anio_base,
    max(precio_eur) FILTER (WHERE producto = 'Aceite de oliva') AS aceite,
    max(precio_real_inicio) FILTER (WHERE producto = 'Aceite de oliva') AS aceite_inicio,
    max(precio_eur) FILTER (WHERE producto = 'Huevos') AS huevos,
    max(precio_real_inicio) FILTER (WHERE producto = 'Huevos') AS huevos_inicio,
    max(precio_eur) FILTER (WHERE producto = 'Café') AS cafe,
    max(precio_real_inicio) FILTER (WHERE producto = 'Café') AS cafe_inicio
FROM ${euros_ult}
```

```sql euros_serie
SELECT anio, producto || ' (€/' || unidad || ')' AS serie, precio_eur_real
FROM ${euros}
WHERE producto IN ('Aceite de oliva', 'Huevos', 'Queso', 'Pollo y otras aves', 'Pescado fresco', 'Café')
ORDER BY anio, serie
```

```sql minutos
SELECT *, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt
FROM mother.costevida_minutos_trabajo
ORDER BY orden, anio
```

```sql minutos_ult
SELECT
    m.concepto,
    m.orden,
    m.anio,
    m.precio_eur,
    m.minutos_trabajo,
    m.horas_trabajo,
    p.anio AS anio_inicio,
    p.minutos_trabajo AS minutos_inicio,
    m.minutos_trabajo - p.minutos_trabajo AS dif_minutos,
    m.salario_hora_eur,
    m.fuente_precio
FROM ${minutos} m
JOIN (SELECT concepto, max(anio) AS anio_fin, min(anio) AS anio_ini FROM ${minutos} GROUP BY concepto) r
    ON r.concepto = m.concepto AND r.anio_fin = m.anio
JOIN ${minutos} p ON p.concepto = m.concepto AND p.anio = r.anio_ini
ORDER BY m.orden
```

```sql minutos_resumen
SELECT
    max(anio) FILTER (WHERE orden = 8) AS anio,
    max(salario_hora_eur) FILTER (WHERE orden = 8) AS salario_hora,
    max(minutos_trabajo) FILTER (WHERE orden = 8) AS cesta,
    max(minutos_inicio) FILTER (WHERE orden = 8) AS cesta_inicio,
    max(anio_inicio) FILTER (WHERE orden = 8) AS cesta_anio_inicio,
    max(precio_eur) FILTER (WHERE orden = 8) AS cesta_eur,
    max(minutos_trabajo) FILTER (WHERE orden = 1) AS aceite,
    max(minutos_trabajo) FILTER (WHERE orden = 9) AS gasolina,
    max(minutos_inicio) FILTER (WHERE orden = 9) AS gasolina_inicio,
    max(anio_inicio) FILTER (WHERE orden = 9) AS gasolina_anio_inicio,
    max(minutos_trabajo) FILTER (WHERE orden = 10) AS luz,
    max(minutos_inicio) FILTER (WHERE orden = 10) AS luz_inicio,
    max(anio_inicio) FILTER (WHERE orden = 10) AS luz_anio_inicio,
    max(horas_trabajo) FILTER (WHERE orden = 11) AS alquiler_horas,
    max(anio) FILTER (WHERE orden = 11) AS alquiler_anio,
    max(minutos_inicio) FILTER (WHERE orden = 11) / 60 AS alquiler_horas_inicio,
    max(anio_inicio) FILTER (WHERE orden = 11) AS alquiler_anio_inicio
FROM ${minutos_ult}
```

```sql minutos_aceite
SELECT anio, max(minutos_trabajo) FILTER (WHERE orden = 1) AS minutos
FROM ${minutos}
GROUP BY anio
HAVING max(minutos_trabajo) FILTER (WHERE orden = 1) IS NOT NULL
ORDER BY anio
```

```sql minutos_cesta
SELECT anio, minutos_trabajo FROM ${minutos} WHERE orden = 8 ORDER BY anio
```

```sql minutos_energia
SELECT anio, concepto, minutos_trabajo
FROM ${minutos}
WHERE orden IN (8, 9, 10)
ORDER BY anio, concepto
```

```sql minutos_alimentos
SELECT anio_txt, concepto, minutos_trabajo
FROM ${minutos}
WHERE orden BETWEEN 1 AND 7
ORDER BY anio_txt, concepto
```

```sql alquiler_horas
SELECT anio_txt, horas_trabajo FROM ${minutos} WHERE orden = 11 ORDER BY anio_txt
```

```sql bolsillo
SELECT fecha, nivel_ingresos, orden, var_anual_pct, indice_2019
FROM mother.costevida_inflacion_ingresos
ORDER BY fecha, orden
```

```sql bolsillo_lineas
SELECT fecha, nivel_ingresos, var_anual_pct
FROM ${bolsillo}
WHERE nivel_ingresos IN ('De 500 a 999 euros', '5.000 euros o más', 'IPC general (INE)') AND var_anual_pct IS NOT NULL
ORDER BY fecha, nivel_ingresos
```

```sql bolsillo_ult
SELECT
    nivel_ingresos,
    orden,
    indice_2019 - 100 AS subida_2019,
    var_anual_pct,
    strftime(fecha, '%m/%Y') AS mes_txt
FROM ${bolsillo}
WHERE fecha = (SELECT max(fecha) FROM ${bolsillo})
ORDER BY orden
```

```sql bolsillo_2022
SELECT
    nivel_ingresos,
    orden,
    avg(var_anual_pct) AS inflacion_2022
FROM ${bolsillo}
WHERE year(fecha) = 2022
GROUP BY nivel_ingresos, orden
ORDER BY orden
```

```sql bolsillo_resumen
SELECT
    max(mes_txt) AS mes_txt,
    max(subida_2019) FILTER (WHERE nivel_ingresos = 'De 500 a 999 euros') AS bajo_2019,
    max(subida_2019) FILTER (WHERE nivel_ingresos = '5.000 euros o más') AS alto_2019,
    max(subida_2019) FILTER (WHERE nivel_ingresos = 'IPC general (INE)') AS ipc_2019,
    max(subida_2019) FILTER (WHERE nivel_ingresos = 'Todos los hogares (cesta de la EPF)') AS epf_2019,
    max(var_anual_pct) FILTER (WHERE nivel_ingresos = 'De 500 a 999 euros') AS bajo_anual,
    max(var_anual_pct) FILTER (WHERE nivel_ingresos = '5.000 euros o más') AS alto_anual,
    (SELECT max(inflacion_2022) FROM ${bolsillo_2022} WHERE nivel_ingresos = 'De 500 a 999 euros') AS bajo_2022,
    (SELECT max(inflacion_2022) FROM ${bolsillo_2022} WHERE nivel_ingresos = '5.000 euros o más') AS alto_2022
FROM ${bolsillo_ult}
```

```sql gasto_serie
SELECT
    anio,
    CASE base_epf WHEN 2006 THEN 'EPF base 2006' ELSE 'EPF base 2016' END AS serie,
    gasto_persona_eur_real,
    anio_base
FROM mother.costevida_gasto_hogares
WHERE quintil = 'Total' AND grupo = 'Índice general'
ORDER BY anio, serie
```

```sql gasto_ult
SELECT
    max(anio) AS anio,
    max(anio_base) AS anio_base,
    max(gasto_persona_eur_real) FILTER (WHERE anio = (SELECT max(anio) FROM ${gasto_serie})) AS persona,
    max(gasto_persona_eur_real) FILTER (WHERE anio = 2019) AS persona_2019,
    max(gasto_persona_eur_real) FILTER (WHERE anio = 2016) AS persona_2016
FROM ${gasto_serie}
```

```sql estructura
SELECT quintil, orden_quintil, grupo_corto, orden, peso_pct AS peso
FROM mother.costevida_gasto_hogares
WHERE base_epf = 2016 AND anio = (SELECT max(anio) FROM mother.costevida_gasto_hogares) AND grupo_corto <> 'Total'
ORDER BY orden_quintil, orden
```

```sql estructura_resumen
SELECT
    max(peso) FILTER (WHERE quintil = 'Quintil 1' AND grupo_corto = 'Alimentos y bebidas') AS q1_alim,
    max(peso) FILTER (WHERE quintil = 'Quintil 5' AND grupo_corto = 'Alimentos y bebidas') AS q5_alim,
    max(peso) FILTER (WHERE quintil = 'Quintil 1' AND grupo_corto = 'Vivienda y energía') AS q1_viv,
    max(peso) FILTER (WHERE quintil = 'Quintil 5' AND grupo_corto = 'Vivienda y energía') AS q5_viv,
    max(peso) FILTER (WHERE quintil = 'Quintil 1' AND grupo_corto = 'Restaurantes y hoteles') AS q1_rest,
    max(peso) FILTER (WHERE quintil = 'Quintil 5' AND grupo_corto = 'Restaurantes y hoteles') AS q5_rest
FROM ${estructura}
```

```sql grupos_cambio
SELECT
    u.grupo_corto,
    u.orden,
    u.gasto_persona_eur_real AS ultimo,
    p.gasto_persona_eur_real AS en_2019,
    u.gasto_persona_eur_real - p.gasto_persona_eur_real AS diferencia,
    u.peso_pct
FROM mother.costevida_gasto_hogares u
JOIN mother.costevida_gasto_hogares p ON p.grupo = u.grupo AND p.quintil = u.quintil AND p.anio = 2019 AND p.base_epf = 2016
WHERE u.quintil = 'Total' AND u.base_epf = 2016 AND u.grupo_corto <> 'Total'
  AND u.anio = (SELECT max(anio) FROM mother.costevida_gasto_hogares)
ORDER BY u.orden
```

```sql ccaa
SELECT
    g.cod AS cod_ccaa,
    g.nombre AS comunidad,
    t.ruta,
    g.gasto_persona_eur_real AS gasto_persona,
    g.gasto_hogar_eur_real AS gasto_hogar,
    g.anio,
    g.anio_base,
    (SELECT peso_pct FROM mother.costevida_gasto_ccaa a WHERE a.cod = g.cod AND a.anio = g.anio AND a.grupo_corto = 'Alimentos y bebidas') / 100 AS peso_alimentos,
    (SELECT peso_pct FROM mother.costevida_gasto_ccaa a WHERE a.cod = g.cod AND a.anio = g.anio AND a.grupo_corto = 'Vivienda y energía') / 100 AS peso_vivienda
FROM mother.costevida_gasto_ccaa g
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = g.cod
WHERE g.nivel = 'ccaa' AND g.grupo_corto = 'Total'
  AND g.anio = (SELECT max(anio) FROM mother.costevida_gasto_ccaa)
ORDER BY gasto_persona DESC
```

```sql ccaa_resumen
SELECT
    (SELECT comunidad FROM ${ccaa} ORDER BY gasto_persona DESC LIMIT 1) AS cmax,
    (SELECT gasto_persona FROM ${ccaa} ORDER BY gasto_persona DESC LIMIT 1) AS gmax,
    (SELECT comunidad FROM ${ccaa} ORDER BY gasto_persona ASC LIMIT 1) AS cmin,
    (SELECT gasto_persona FROM ${ccaa} ORDER BY gasto_persona ASC LIMIT 1) AS gmin,
    (SELECT gasto_persona_eur_real FROM mother.costevida_gasto_ccaa WHERE nivel = 'pais' AND grupo_corto = 'Total' AND anio = (SELECT max(anio) FROM ${ccaa})) AS espana
```

```sql pli_ultimo_anio
SELECT max(anio) AS anio FROM mother.costevida_nivel_precios_ue WHERE cod_pais = 'ES'
```

```sql pli_es
SELECT
    c.categoria,
    c.orden,
    c.nivel_precios
FROM mother.costevida_nivel_precios_ue c
WHERE c.cod_pais = 'ES' AND c.anio = (SELECT anio FROM ${pli_ultimo_anio}) AND c.orden <= 26
ORDER BY c.nivel_precios
```

```sql pli_resumen
SELECT
    (SELECT anio FROM ${pli_ultimo_anio}) AS anio,
    max(nivel_precios) FILTER (WHERE categoria = 'Consumo de los hogares (total)') AS total,
    max(nivel_precios) FILTER (WHERE categoria = 'Alimentos y bebidas no alcohólicas') AS alimentos,
    max(nivel_precios) FILTER (WHERE categoria = 'Restaurantes y hoteles') AS restaurantes,
    max(nivel_precios) FILTER (WHERE categoria = 'Electricidad, gas y otros combustibles') AS energia,
    arg_max(categoria, nivel_precios) AS cat_max,
    max(nivel_precios) AS pli_max,
    arg_min(categoria, nivel_precios) AS cat_min,
    min(nivel_precios) AS pli_min
FROM ${pli_es}
```

```sql pli_paises
SELECT
    cod_pais,
    pais,
    anio,
    max(nivel_precios) FILTER (WHERE cod_categoria = 'A01') AS consumo,
    max(nivel_precios) FILTER (WHERE cod_categoria = 'A0101') AS alimentos,
    max(nivel_precios) FILTER (WHERE cod_categoria = 'A0111') AS restaurantes
FROM mother.costevida_nivel_precios_ue
WHERE anio = (SELECT anio FROM ${pli_ultimo_anio}) AND (es_ue OR cod_pais = 'EU27_2020')
GROUP BY cod_pais, pais, anio
ORDER BY consumo DESC
```

```sql pli_mapa
SELECT cod_pais, pais, anio, consumo AS valor FROM ${pli_paises} WHERE cod_pais <> 'EU27_2020'
```

```sql pli_serie
SELECT anio, pais, nivel_precios
FROM mother.costevida_nivel_precios_ue
WHERE cod_categoria = 'A01' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql pli_alimentos_serie
SELECT anio, pais, nivel_precios
FROM mother.costevida_nivel_precios_ue
WHERE cod_categoria = 'A0101' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql neto
SELECT cod_pais, pais, anio, salario_neto_pps
FROM mother.costevida_salario_neto_ue
WHERE pct_salario_medio = 100
ORDER BY anio, pais
```

```sql neto_ultimo
SELECT
    n.cod_pais,
    n.pais,
    n.anio,
    n.salario_neto_pps,
    100 * n.salario_neto_pps / ue.salario_neto_pps AS frente_ue
FROM ${neto} n
JOIN ${neto} ue ON ue.cod_pais = 'EU27_2020' AND ue.anio = n.anio
WHERE n.anio = (SELECT max(anio) FROM ${neto} WHERE cod_pais = 'ES')
  AND n.cod_pais IN (SELECT cod_pais FROM mother.costevida_nivel_precios_ue WHERE es_ue OR cod_pais = 'EU27_2020')
ORDER BY n.salario_neto_pps DESC
```

```sql neto_es
SELECT
    n.anio,
    n.salario_neto_pps,
    100 * n.salario_neto_pps / ue.salario_neto_pps AS frente_ue
FROM ${neto} n
JOIN ${neto} ue ON ue.cod_pais = 'EU27_2020' AND ue.anio = n.anio
WHERE n.cod_pais = 'ES'
ORDER BY n.anio
```

```sql neto_serie
SELECT anio, pais, salario_neto_pps
FROM ${neto}
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql neto_resumen
SELECT
    max(anio) AS anio,
    max(salario_neto_pps) FILTER (WHERE cod_pais = 'ES') AS es,
    max(salario_neto_pps) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
    max(frente_ue) FILTER (WHERE cod_pais = 'ES') AS es_frente_ue,
    (SELECT count(*) FROM ${neto_ultimo} WHERE cod_pais <> 'EU27_2020') AS paises,
    (SELECT count(*) FROM ${neto_ultimo} x WHERE x.cod_pais <> 'EU27_2020' AND x.salario_neto_pps > (SELECT salario_neto_pps FROM ${neto_ultimo} WHERE cod_pais = 'ES')) + 1 AS puesto
FROM ${neto_ultimo}
```

```sql smi_renta
SELECT anio, pais || ': ' || CASE indicador_id WHEN 'salario_minimo_pps' THEN 'salario mínimo (PPS al mes)' ELSE 'renta mediana (PPS al año, dividida entre 12)' END AS serie,
    CASE indicador_id WHEN 'salario_minimo_pps' THEN valor ELSE valor / 12 END AS pps_mes
FROM mother.internacional_europa
WHERE indicador_id IN ('salario_minimo_pps', 'renta_mediana_pps') AND cod_pais IN ('ES', 'DE', 'FR', 'PT')
  AND anio >= 2005
ORDER BY anio, serie
```

```sql smi_ult
SELECT
    max(anio) FILTER (WHERE indicador_id = 'salario_minimo_pps' AND cod_pais = 'ES') AS anio_smi,
    arg_max(valor, anio) FILTER (WHERE indicador_id = 'salario_minimo_pps' AND cod_pais = 'ES') AS smi_es,
    arg_max(valor, anio) FILTER (WHERE indicador_id = 'salario_minimo_pps' AND cod_pais = 'DE') AS smi_de,
    arg_max(valor, anio) FILTER (WHERE indicador_id = 'salario_minimo_pps' AND cod_pais = 'FR') AS smi_fr,
    arg_max(valor, anio) FILTER (WHERE indicador_id = 'salario_minimo_pps' AND cod_pais = 'PT') AS smi_pt,
    max(anio) FILTER (WHERE indicador_id = 'renta_mediana_pps' AND cod_pais = 'ES') AS anio_renta,
    arg_max(valor, anio) FILTER (WHERE indicador_id = 'renta_mediana_pps' AND cod_pais = 'ES') AS renta_es,
    arg_max(valor, anio) FILTER (WHERE indicador_id = 'renta_mediana_pps' AND cod_pais = 'EU27_2020') AS renta_ue
FROM mother.internacional_europa
WHERE indicador_id IN ('salario_minimo_pps', 'renta_mediana_pps')
```

# 🧺 Cost of living and purchasing power

How much everyday products have risen, what they cost in euros and in minutes of work, whether inflation is the same for every household, what money is spent on and whether Spain is expensive or cheap compared with Europe. Headline inflation and inflation by group are in [Inflation (CPI)](/en/economia/ipc) and the evolution of wages in [Wages](/en/economia/salarios). Latest month with prices by product: **{subida_resumen[0]?.mes_txt}**.

<Grid cols=4>
    <KpiCard
        title="Prices since 2019"
        value={subida_resumen[0]?.general_2019}
        formattedValue="+{formatNumber(subida_resumen[0]?.general_2019, 1)} %"
        period="headline CPI, {subida_resumen[0]?.mes_txt} vs the 2019 average"
        direction="positive-down"
        source="INE / IPC"
        sparklineData={general.map(d => ({...d, y: d.indice_2019}))}
    />
    <KpiCard
        title="Biggest rise"
        value={subida_resumen[0]?.s_max}
        formattedValue="+{formatNumber(subida_resumen[0]?.s_max, 0)} %"
        period="{subida_resumen[0]?.p_max}, since the 2019 average (out of {subida_resumen[0]?.con_dato} featured products)"
        direction="positive-down"
        source="INE / IPC por subclases"
    />
    <KpiCard
        title="A week's groceries"
        value={minutos_resumen[0]?.cesta}
        formattedValue="{formatNumber(minutos_resumen[0]?.cesta, 0)} min"
        period="of work at the average hourly wage for one person's food in {minutos_resumen[0]?.anio} ({formatNumber(minutos_resumen[0]?.cesta_inicio, 0)} min in {minutos_resumen[0]?.cesta_anio_inicio})"
        direction="positive-down"
        source="Own calculation (INE: HBS and QLCS)"
        sparklineData={minutos_cesta.map(d => ({...d, y: d.minutos_trabajo}))}
    />
    <KpiCard
        title="Average net wage vs the EU"
        value={neto_resumen[0]?.es_frente_ue}
        formattedValue="{formatNumber(neto_resumen[0]?.es_frente_ue, 0)} %"
        period="of the EU-27 average in purchasing power (PPS), single person on the average wage, {neto_resumen[0]?.anio}"
        direction="positive-up"
        source="Eurostat (earn_nt_net)"
        sparklineData={neto_es.map(d => ({...d, y: d.frente_ue}))}
    />
</Grid>

## What has risen most since 2019?

Price rise of each product from the 2019 average to {subida_resumen[0]?.mes_txt}, according to the INE CPI by subclass. Over that period the headline CPI has risen {formatNumber(subida_resumen[0]?.general_2019, 1)} %. The biggest rise is in {subida_resumen[0]?.p_max} (+{formatNumber(subida_resumen[0]?.s_max, 1)} %) and the smallest in {subida_resumen[0]?.p_min} ({formatNumber(subida_resumen[0]?.s_min, 1)} %). Of the {subida_resumen[0]?.con_dato} products on the list, {subida_resumen[0]?.mas_que_ipc} have risen more than the average. Cooking oil is up {formatNumber(subida_resumen[0]?.aceite, 1)} %, eggs {formatNumber(subida_resumen[0]?.huevos, 1)} %, electricity {formatNumber(subida_resumen[0]?.luz, 1)} %, rent {formatNumber(subida_resumen[0]?.alquiler, 1)} % and restaurants and bars {formatNumber(subida_resumen[0]?.restaurantes, 1)} %.

<BarChart
    data={subida_alimentos}
    x=producto
    y=subida_2019_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    title="Food: price rise since the 2019 average"
/>

<BarChart
    data={subida_resto}
    x=producto
    y=subida_2019_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    title="Housing, transport, services and goods: rise since the 2019 average"
/>

<DataTable data={subida} rows=all search=true>
    <Column id=producto title="Product" />
    <Column id=categoria title="Category" />
    <Column id=var_anual_pct title="Last year (%)" fmt=num1 />
    <Column id=subida_2021_pct title="Since 2021 (%)" fmt=num1 />
    <Column id=subida_2019_pct title="Since 2019 (%)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=ponderacion_por_mil title="Weight in the basket (‰)" fmt=num1 />
</DataTable>

<p class="text-xs text-gray-500">The CPI does not give prices in euros, but how much the price of each product changes at constant quality. «Aceite» (oil) is the INE subclass of vegetable oils, dominated by olive oil. CPI rent is what all tenants pay, including those on old contracts; prices of new contracts are in <a href="/en/vivienda/alquiler">Housing</a>. Product names come from the data and are shown in Spanish.</p>

### The series for each product

<Dropdown name=producto data={lista_productos} value=producto title="Product" defaultValue="Aceite (de oliva y otros)" order="orden" />

<LineChart
    data={serie_producto}
    x=fecha
    y=indice_2019
    series=serie
    yFmt='0'
    yAxisTitle="index, 2019 average = 100"
    startingAtZero={false}
    title="{inputs.producto.value} vs headline CPI (2019 average = 100)"
/>

<BarChart
    data={serie_producto_var}
    x=fecha
    y=var_anual_pct
    yFmt='0.0"%"'
    yAxisTitle="% vs the same month a year earlier"
    title="{inputs.producto.value}: annual price change"
/>

## What do they cost in euros?

Average price paid by households in {euros_resumen[0]?.anio}, according to the INE Household Budget Survey (spending on each product divided by the quantity bought). A litre of olive oil cost {formatNumber(euros_resumen[0]?.aceite, 2)} € on average, against {formatNumber(euros_resumen[0]?.aceite_inicio, 2)} € in {euros_resumen[0]?.anio_inicio} in {euros_resumen[0]?.anio_base} euros; a dozen eggs {formatNumber(euros_resumen[0]?.huevos, 2)} € (previously {formatNumber(euros_resumen[0]?.huevos_inicio, 2)} €) and a kilo of coffee {formatNumber(euros_resumen[0]?.cafe, 2)} € (previously {formatNumber(euros_resumen[0]?.cafe_inicio, 2)} €). The figures in the table and the chart are **adjusted for inflation** ({euros_resumen[0]?.anio_base} euros).

<DataTable data={euros_ult} rows=all>
    <Column id=producto title="Product" />
    <Column id=unidad title="Unit" />
    <Column id=precio_eur title="Price {euros_resumen[0]?.anio} (€)" fmt=num2 />
    <Column id=precio_real_inicio title="Price {euros_resumen[0]?.anio_inicio} ({euros_resumen[0]?.anio_base} €)" fmt=num2 />
    <Column id=cambio_real_pct title="Real change (%)" fmt=num1 contentType=delta />
</DataTable>

<LineChart
    data={euros_serie}
    x=anio
    y=precio_eur_real
    series=serie
    xFmt='0'
    yFmt='0.00" €"'
    yAxisTitle="{euros_resumen[0]?.anio_base} euros"
    title="Real average price paid by households"
/>

<p class="text-xs text-gray-500">The HBS unit value is an average price: it mixes brands, pack sizes and qualities, and it also changes if households buy dearer or cheaper products. Motor fuel, electricity and gas prices are in <a href="/en/economia/ipc">Inflation (CPI)</a>.</p>

## How many minutes of work does it cost?

**Own calculation.** Minutes of work at the average gross hourly wage (INE wage cost per hour actually worked: {formatNumber(minutos_resumen[0]?.salario_hora, 2)} € in {minutos_resumen[0]?.anio}) needed to pay for each item. As the wage and the price are from the same year, the figure already discounts inflation: if it falls, the product is more affordable. One person's food shopping for a week cost {formatNumber(minutos_resumen[0]?.cesta_eur, 2)} € in {minutos_resumen[0]?.anio}: {formatNumber(minutos_resumen[0]?.cesta, 0)} minutes of work, against {formatNumber(minutos_resumen[0]?.cesta_inicio, 0)} in {minutos_resumen[0]?.cesta_anio_inicio}. A 50-litre tank of petrol costs {formatNumber(minutos_resumen[0]?.gasolina, 0)} minutes ({formatNumber(minutos_resumen[0]?.gasolina_inicio, 0)} in {minutos_resumen[0]?.gasolina_anio_inicio}) and a month's electricity bill for 250 kWh {formatNumber(minutos_resumen[0]?.luz, 0)} minutes ({formatNumber(minutos_resumen[0]?.luz_inicio, 0)} in {minutos_resumen[0]?.luz_anio_inicio}). The median rent of a flat took {formatNumber(minutos_resumen[0]?.alquiler_horas, 0)} hours of work a month in {minutos_resumen[0]?.alquiler_anio}, against {formatNumber(minutos_resumen[0]?.alquiler_horas_inicio, 0)} in {minutos_resumen[0]?.alquiler_anio_inicio}.

<DataTable data={minutos_ult} rows=all>
    <Column id=concepto title="Item" />
    <Column id=anio title="Year" fmt='0' />
    <Column id=precio_eur title="Price (€)" fmt=num2 />
    <Column id=minutos_trabajo title="Minutes of work" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=minutos_inicio title="Minutes in the first year" fmt=num0 />
    <Column id=anio_inicio title="First year" fmt='0' />
</DataTable>

<LineChart
    data={minutos_energia}
    x=anio
    y=minutos_trabajo
    series=concepto
    xFmt='0'
    yFmt='0'
    yAxisTitle="minutes of work"
    title="Minutes of work: petrol, electricity and weekly groceries"
/>

<BarChart
    data={minutos_alimentos}
    x=anio_txt
    y=minutos_trabajo
    series=concepto
    type=grouped
    yFmt='0'
    yAxisTitle="minutes of work"
    title="Minutes of work to buy each product"
/>

<BarChart
    data={alquiler_horas}
    x=anio_txt
    y=horas_trabajo
    yFmt='0'
    yAxisTitle="hours of work"
    title="Hours of work to pay a month's rent (median flat)"
/>

<p class="text-xs text-gray-500">Wage: total wage cost per hour actually worked from the Quarterly Labour Cost Survey (INE), average of the four quarters, gross (before the worker's taxes and social contributions) and including bonus payments. At the net wage more minutes would be needed. The concepts in the charts come from the data and are shown in Spanish. Full method in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/costevida.md">docs/elaboracion-propia/costevida.md</a> (in Spanish).</p>

## Does it rise the same for everyone? Inflation by household income

**Own calculation.** The CPI uses the basket of an average household, but each household spends differently: those with lower incomes devote a larger share to food, electricity and gas, and those with higher incomes to restaurants, travel and cars. Here the CPI is recalculated with the basket of each band of net monthly household income (Household Budget Survey) and the prices of each CPI subgroup. Since the 2019 average, the prices of the basket of households with 500 to 999 euros a month have risen {formatNumber(bolsillo_resumen[0]?.bajo_2019, 1)} % and those of households with 5,000 euros or more {formatNumber(bolsillo_resumen[0]?.alto_2019, 1)} %, against {formatNumber(bolsillo_resumen[0]?.ipc_2019, 1)} % for the official CPI. In 2022, the year of the energy crisis, average inflation was {formatNumber(bolsillo_resumen[0]?.bajo_2022, 1)} % for the former and {formatNumber(bolsillo_resumen[0]?.alto_2022, 1)} % for the latter. In {bolsillo_resumen[0]?.mes_txt}: {formatNumber(bolsillo_resumen[0]?.bajo_anual, 1)} % and {formatNumber(bolsillo_resumen[0]?.alto_anual, 1)} %.

<LineChart
    data={bolsillo_lineas}
    x=fecha
    y=var_anual_pct
    series=nivel_ingresos
    yFmt='0.0"%"'
    yAxisTitle="% vs the same month a year earlier"
    title="Inflation by net monthly household income"
/>

<DataTable data={bolsillo_ult} rows=all>
    <Column id=nivel_ingresos title="Household income per month" />
    <Column id=subida_2019 title="Rise since 2019 (%)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=var_anual_pct title="Inflation over the last year (%)" fmt=num1 />
</DataTable>

<BarChart
    data={bolsillo_2022}
    x=nivel_ingresos
    y=inflacion_2022
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Average 2022 inflation by household income"
/>

<p class="text-xs text-gray-500">Weights: spending by HBS subgroup of each income band in the previous year, excluding imputed rent of owner-occupied homes (the CPI does not include it either). Index chain-linked every December, like the CPI. Incomes are per household, not per person: the low bands include many single-person and pensioner households. «Todos los hogares» (all households) replicates the CPI with the HBS basket; the difference from the official CPI arises because the INE weights with the National Accounts and in more detail.</p>

## What do households spend on?

According to the Household Budget Survey, average spending per person was {formatNumber(gasto_ult[0]?.persona, 0)} € in {gasto_ult[0]?.anio}, against {formatNumber(gasto_ult[0]?.persona_2019, 0)} € in 2019, in {gasto_ult[0]?.anio_base} euros (adjusted for inflation). The survey changed its method in 2016 and the two series cannot be spliced: the 2016 base measures more spending (above all on housing).

<LineChart
    data={gasto_serie}
    x=anio
    y=gasto_persona_eur_real
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="{gasto_ult[0]?.anio_base} euros per person per year"
    title="Average spending per person, adjusted for inflation"
/>

<DataTable data={grupos_cambio} rows=all>
    <Column id=grupo_corto title="Group" />
    <Column id=peso_pct title="Share of spending (%)" fmt=num1 />
    <Column id=ultimo title="Spending per person {gasto_ult[0]?.anio} ({gasto_ult[0]?.anio_base} €)" fmt=num0 />
    <Column id=en_2019 title="In 2019 ({gasto_ult[0]?.anio_base} €)" fmt=num0 />
    <Column id=diferencia title="Difference (€)" fmt=num0 contentType=delta />
</DataTable>

### The households that spend most and least

Breakdown of the spending of each fifth of households, ordered from lowest to highest spending. The 20 % that spends least devotes {formatNumber(estructura_resumen[0]?.q1_alim, 1)} % of its spending to food and drink and the 20 % that spends most {formatNumber(estructura_resumen[0]?.q5_alim, 1)} %; to housing, water and energy, {formatNumber(estructura_resumen[0]?.q1_viv, 1)} % and {formatNumber(estructura_resumen[0]?.q5_viv, 1)} %; to restaurants and hotels, {formatNumber(estructura_resumen[0]?.q1_rest, 1)} % and {formatNumber(estructura_resumen[0]?.q5_rest, 1)} %.

<BarChart
    data={estructura}
    x=quintil
    y=peso
    series=grupo_corto
    type=stacked100
    swapXY=true
    sort=false
    title="What households spend on, by spending quintile"
/>

<p class="text-xs text-gray-500">Housing includes imputed rent: what owners would pay if they rented their home, which the HBS counts as spending even though it is not paid. Group and quintile names come from the data and are shown in Spanish.</p>

### By autonomous community

Average spending per person in {ccaa[0]?.anio}, in {ccaa[0]?.anio_base} euros. The highest is in {ccaa_resumen[0]?.cmax} ({formatNumber(ccaa_resumen[0]?.gmax, 0)} €) and the lowest in {ccaa_resumen[0]?.cmin} ({formatNumber(ccaa_resumen[0]?.gmin, 0)} €), with a Spanish average of {formatNumber(ccaa_resumen[0]?.espana, 0)} €. Spending more does not always mean living better: prices, above all housing prices, also differ from one region to another.

<MapaEspana
    data={ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod_ccaa"
    value="gasto_persona"
    valueFmt="num0"
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE (EPF)"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'gasto_persona', title: 'Spending per person (€)', fmt: 'num0'},
        {id: 'peso_alimentos', title: 'Share on food', fmt: 'pct1'},
        {id: 'peso_vivienda', title: 'Share on housing and energy', fmt: 'pct1'}
    ]}
/>

<DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region" />
    <Column id=gasto_persona title="Spending per person (€)" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=gasto_hogar title="Spending per household (€)" fmt=num0 />
    <Column id=peso_alimentos title="Food and drink" fmt=pct1 />
    <Column id=peso_vivienda title="Housing and energy" fmt=pct1 />
</DataTable>

## Is Spain expensive or cheap compared with Europe?

Eurostat's price level index compares what the same basket costs in each country with the EU-27 average = 100. In {pli_resumen[0]?.anio}, household consumption in Spain cost {formatNumber(pli_resumen[0]?.total, 1)} % of the European average: food {formatNumber(pli_resumen[0]?.alimentos, 1)} %, restaurants and hotels {formatNumber(pli_resumen[0]?.restaurantes, 1)} % and electricity and gas {formatNumber(pli_resumen[0]?.energia, 1)} %. The relatively most expensive group is {pli_resumen[0]?.cat_max} ({formatNumber(pli_resumen[0]?.pli_max, 1)}) and the cheapest {pli_resumen[0]?.cat_min} ({formatNumber(pli_resumen[0]?.pli_min, 1)}).

<BarChart
    data={pli_es}
    x=categoria
    y=nivel_precios
    swapXY=true
    sort=false
    yFmt='0'
    title="Price level in Spain by group, {pli_resumen[0]?.anio} (EU-27 = 100)"
/>

<MapaMundo data={pli_mapa} vista="europa" decimales={0} unidad="EU-27 = 100" sentido="neutro" title="Price level of household consumption, {pli_resumen[0]?.anio} (EU-27 = 100)" height={520} />

<LineChart
    data={pli_serie}
    x=anio
    y=nivel_precios
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="EU-27 = 100"
    startingAtZero={false}
    title="Price level of household consumption (EU-27 = 100)"
/>

<LineChart
    data={pli_alimentos_serie}
    x=anio
    y=nivel_precios
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="EU-27 = 100"
    startingAtZero={false}
    title="Price level of food and non-alcoholic drinks (EU-27 = 100)"
/>

<DataTable data={pli_paises} rows=all search=true>
    <Column id=pais title="Country" />
    <Column id=consumo title="Household consumption" fmt=num1 contentType=bar barColor="#fde68a" />
    <Column id=alimentos title="Food" fmt=num1 />
    <Column id=restaurantes title="Restaurants and hotels" fmt=num1 />
</DataTable>

## How much does a wage buy in Europe?

To compare wages between countries, the fact that prices differ has to be taken into account: Eurostat expresses them in purchasing power standards (PPS), an artificial currency that buys the same in every country. In {neto_resumen[0]?.anio}, a single person without children on the average wage earned {formatNumber(neto_resumen[0]?.es, 0)} PPS net a year in Spain, {formatNumber(neto_resumen[0]?.es_frente_ue, 0)} % of the EU average ({formatNumber(neto_resumen[0]?.ue, 0)} PPS): position {neto_resumen[0]?.puesto} of {neto_resumen[0]?.paises} countries with data. The Spanish minimum wage is equivalent to {formatNumber(smi_ult[0]?.smi_es, 0)} PPS a month in {smi_ult[0]?.anio_smi} (Germany {formatNumber(smi_ult[0]?.smi_de, 0)}, France {formatNumber(smi_ult[0]?.smi_fr, 0)}, Portugal {formatNumber(smi_ult[0]?.smi_pt, 0)}). Median income per person, which includes those who do not work, was {formatNumber(smi_ult[0]?.renta_es, 0)} PPS in {smi_ult[0]?.anio_renta} against {formatNumber(smi_ult[0]?.renta_ue, 0)} in the EU.

<BarChart
    data={neto_ultimo}
    x=pais
    y=salario_neto_pps
    swapXY=true
    sort=false
    yFmt='#,##0'
    title="Annual net wage of a single person on the average wage, in PPS ({neto_resumen[0]?.anio})"
/>

<LineChart
    data={neto_serie}
    x=anio
    y=salario_neto_pps
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="PPS per year"
    title="Net wage on the average wage, in purchasing power"
/>

<LineChart
    data={smi_renta}
    x=anio
    y=pps_mes
    series=serie
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="PPS per month"
    title="Minimum wage and median income in purchasing power"
/>

<p class="text-xs text-gray-500">Net wage: gross wage minus income tax and the worker's social contributions, according to the OECD and European Commission tax-benefit model. Median income is the equivalised disposable income from the Survey on Income and Living Conditions (ilc_di03). More European indicators in <a href="/en/varios/espana-en-europa">Spain in Europe</a>.</p>

---

**Sources:** INE, Consumer Price Index base 2025: [subclass indices (76128)](https://www.ine.es/jaxiT3/Tabla.htm?t=76128), [subclass weights (76159)](https://www.ine.es/jaxiT3/Tabla.htm?t=76159) and [subgroup indices (76126)](https://www.ine.es/jaxiT3/Tabla.htm?t=76126). INE, Household Budget Survey: [spending by quintile (73828)](https://www.ine.es/jaxiT3/Tabla.htm?t=73828), [by region (73991)](https://www.ine.es/jaxiT3/Tabla.htm?t=73991), [by income level and subgroup (73823)](https://www.ine.es/jaxiT3/Tabla.htm?t=73823), [quantities and unit values (73844)](https://www.ine.es/jaxiT3/Tabla.htm?t=73844) and [2006 base (10627)](https://www.ine.es/jaxiT3/Tabla.htm?t=10627). INE, [Quarterly Labour Cost Survey, wage cost per hour (6040)](https://www.ine.es/jaxiT3/Tabla.htm?t=6040). INE, Rental Housing Statistics (median rent). [European Commission, Weekly Oil Bulletin](https://energy.ec.europa.eu/data-and-analysis/weekly-oil-bulletin_en). Eurostat: [household electricity prices (nrg_pc_204)](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204/default/table), [price level indices (prc_ppp_ind)](https://ec.europa.eu/eurostat/databrowser/view/prc_ppp_ind/default/table), [net earnings (earn_nt_net)](https://ec.europa.eu/eurostat/databrowser/view/earn_nt_net/default/table), [minimum wages (earn_mw_cur)](https://ec.europa.eu/eurostat/databrowser/view/earn_mw_cur/default/table) and [median income (ilc_di03)](https://ec.europa.eu/eurostat/databrowser/view/ilc_di03/default/table). Minutes of work and inflation by income level are SpainFacts' own calculations from these sources. Constant euros with the INE headline CPI.
