---
title: Custo da vida e poder adquisitivo
description: "Canto subiron os ovos, o aceite, a luz ou o aluguer desde 2019, canto custan en euros e en minutos de traballo, a inflación segundo os ingresos do fogar, en que gastan os fogares e se España é cara ou barata fronte a Europa."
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

# 🧺 Custo da vida e poder adquisitivo

Canto subiron os produtos que se mercan a diario, canto custan en euros e en minutos de traballo, se a inflación é igual para todos os fogares, en que se gasta o diñeiro e se España é cara ou barata fronte a Europa. A inflación xeral e por grupos está en [Inflación (IPC)](/gl/economia/ipc) e a evolución dos soldos en [Salarios](/gl/economia/salarios). Último mes con prezos por produto: **{subida_resumen[0]?.mes_txt}**.

<Grid cols=4>
    <KpiCard
        title="Prezos desde 2019"
        value={subida_resumen[0]?.general_2019}
        formattedValue="+{formatNumber(subida_resumen[0]?.general_2019, 1)} %"
        period="IPC xeral, {subida_resumen[0]?.mes_txt} fronte á media de 2019"
        direction="positive-down"
        source="INE / IPC"
        sparklineData={general.map(d => ({...d, y: d.indice_2019}))}
    />
    <KpiCard
        title="O que máis subiu"
        value={subida_resumen[0]?.s_max}
        formattedValue="+{formatNumber(subida_resumen[0]?.s_max, 0)} %"
        period="{subida_resumen[0]?.p_max}, desde a media de 2019 (de {subida_resumen[0]?.con_dato} produtos destacados)"
        direction="positive-down"
        source="INE / IPC por subclases"
    />
    <KpiCard
        title="A compra dunha semana"
        value={minutos_resumen[0]?.cesta}
        formattedValue="{formatNumber(minutos_resumen[0]?.cesta, 0)} min"
        period="de traballo co salario medio por hora para os alimentos dunha persoa en {minutos_resumen[0]?.anio} ({formatNumber(minutos_resumen[0]?.cesta_inicio, 0)} min en {minutos_resumen[0]?.cesta_anio_inicio})"
        direction="positive-down"
        source="Elaboración propia (INE: EOF e ETCL)"
        sparklineData={minutos_cesta.map(d => ({...d, y: d.minutos_trabajo}))}
    />
    <KpiCard
        title="Salario neto medio fronte á UE"
        value={neto_resumen[0]?.es_frente_ue}
        formattedValue="{formatNumber(neto_resumen[0]?.es_frente_ue, 0)} %"
        period="da media da UE-27 en poder de compra (PPS), persoa solteira co salario medio, {neto_resumen[0]?.anio}"
        direction="positive-up"
        source="Eurostat (earn_nt_net)"
        sparklineData={neto_es.map(d => ({...d, y: d.frente_ue}))}
    />
</Grid>

## Que subiu máis desde 2019?

Suba do prezo de cada produto desde a media de 2019 ata {subida_resumen[0]?.mes_txt}, segundo o IPC do INE por subclases. Nese tempo o IPC xeral subiu un {formatNumber(subida_resumen[0]?.general_2019, 1)} %. O que máis se encareceu é {subida_resumen[0]?.p_max} (+{formatNumber(subida_resumen[0]?.s_max, 1)} %) e o que menos {subida_resumen[0]?.p_min} ({formatNumber(subida_resumen[0]?.s_min, 1)} %). Dos {subida_resumen[0]?.con_dato} produtos da lista, {subida_resumen[0]?.mas_que_ipc} subiron máis ca media. O aceite subiu un {formatNumber(subida_resumen[0]?.aceite, 1)} %, os ovos un {formatNumber(subida_resumen[0]?.huevos, 1)} %, a electricidade un {formatNumber(subida_resumen[0]?.luz, 1)} %, o aluguer un {formatNumber(subida_resumen[0]?.alquiler, 1)} % e os restaurantes e bares un {formatNumber(subida_resumen[0]?.restaurantes, 1)} %.

<BarChart
    data={subida_alimentos}
    x=producto
    y=subida_2019_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    title="Alimentación: suba de prezos desde a media de 2019"
/>

<BarChart
    data={subida_resto}
    x=producto
    y=subida_2019_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    title="Vivenda, transporte, servizos e bens: suba desde a media de 2019"
/>

<DataTable data={subida} rows=all search=true>
    <Column id=producto title="Produto" />
    <Column id=categoria title="Categoría" />
    <Column id=var_anual_pct title="Último ano (%)" fmt=num1 />
    <Column id=subida_2021_pct title="Desde 2021 (%)" fmt=num1 />
    <Column id=subida_2019_pct title="Desde 2019 (%)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=ponderacion_por_mil title="Peso na cesta (‰)" fmt=num1 />
</DataTable>

<p class="text-xs text-gray-500">O IPC non dá prezos en euros, senón canto cambia o prezo de cada produto coa calidade constante. «Aceite» é a subclase de aceites vexetais do INE, na que pesa sobre todo o de oliva. O aluguer do IPC é o que pagan todos os inquilinos, tamén os de contratos antigos; os prezos dos contratos novos están en <a href="/gl/vivienda/alquiler">Vivenda</a>. Os nomes dos produtos saen dos datos e móstranse en castelán.</p>

### A serie de cada produto

<Dropdown name=producto data={lista_productos} value=producto title="Produto" defaultValue="Aceite (de oliva y otros)" order="orden" />

<LineChart
    data={serie_producto}
    x=fecha
    y=indice_2019
    series=serie
    yFmt='0'
    yAxisTitle="índice, media de 2019 = 100"
    startingAtZero={false}
    title="{inputs.producto.value} fronte ao IPC xeral (media de 2019 = 100)"
/>

<BarChart
    data={serie_producto_var}
    x=fecha
    y=var_anual_pct
    yFmt='0.0"%"'
    yAxisTitle="% fronte ao mesmo mes do ano anterior"
    title="{inputs.producto.value}: variación anual do prezo"
/>

## Canto custan en euros?

Prezo medio que pagaron os fogares en {euros_resumen[0]?.anio}, segundo a Enquisa de Orzamentos Familiares do INE (o gastado en cada produto entre a cantidade mercada). Un litro de aceite de oliva custou de media {formatNumber(euros_resumen[0]?.aceite, 2)} €, fronte a {formatNumber(euros_resumen[0]?.aceite_inicio, 2)} € en {euros_resumen[0]?.anio_inicio} en euros de {euros_resumen[0]?.anio_base}; unha ducia de ovos {formatNumber(euros_resumen[0]?.huevos, 2)} € (antes {formatNumber(euros_resumen[0]?.huevos_inicio, 2)} €) e un quilo de café {formatNumber(euros_resumen[0]?.cafe, 2)} € (antes {formatNumber(euros_resumen[0]?.cafe_inicio, 2)} €). As cifras da táboa e da gráfica están **descontada a inflación** (euros de {euros_resumen[0]?.anio_base}).

<DataTable data={euros_ult} rows=all>
    <Column id=producto title="Produto" />
    <Column id=unidad title="Unidade" />
    <Column id=precio_eur title="Prezo {euros_resumen[0]?.anio} (€)" fmt=num2 />
    <Column id=precio_real_inicio title="Prezo {euros_resumen[0]?.anio_inicio} (€ de {euros_resumen[0]?.anio_base})" fmt=num2 />
    <Column id=cambio_real_pct title="Cambio real (%)" fmt=num1 contentType=delta />
</DataTable>

<LineChart
    data={euros_serie}
    x=anio
    y=precio_eur_real
    series=serie
    xFmt='0'
    yFmt='0.00" €"'
    yAxisTitle="euros de {euros_resumen[0]?.anio_base}"
    title="Prezo medio real pagado polos fogares"
/>

<p class="text-xs text-gray-500">O valor unitario da EOF é un prezo medio: mestura marcas, formatos e calidades, e cambia tamén se os fogares mercan produtos máis caros ou máis baratos. Os prezos dos carburantes, a luz e o gas están en <a href="/gl/economia/ipc">Inflación (IPC)</a>.</p>

## Cantos minutos de traballo custa?

**Elaboración propia.** Minutos que hai que traballar co salario bruto medio por hora (custo salarial por hora efectiva do INE: {formatNumber(minutos_resumen[0]?.salario_hora, 2)} € en {minutos_resumen[0]?.anio}) para pagar cada cousa. Como o salario e o prezo son do mesmo ano, a cifra xa desconta a inflación: se baixa, o produto é máis accesible. A compra de alimentos dunha persoa para unha semana custou {formatNumber(minutos_resumen[0]?.cesta_eur, 2)} € en {minutos_resumen[0]?.anio}: {formatNumber(minutos_resumen[0]?.cesta, 0)} minutos de traballo, fronte a {formatNumber(minutos_resumen[0]?.cesta_inicio, 0)} en {minutos_resumen[0]?.cesta_anio_inicio}. Un depósito de 50 litros de gasolina custa {formatNumber(minutos_resumen[0]?.gasolina, 0)} minutos (eran {formatNumber(minutos_resumen[0]?.gasolina_inicio, 0)} en {minutos_resumen[0]?.gasolina_anio_inicio}) e a factura da luz dun mes de 250 kWh {formatNumber(minutos_resumen[0]?.luz, 0)} minutos ({formatNumber(minutos_resumen[0]?.luz_inicio, 0)} en {minutos_resumen[0]?.luz_anio_inicio}). O aluguer mediano dun piso pedía {formatNumber(minutos_resumen[0]?.alquiler_horas, 0)} horas de traballo ao mes en {minutos_resumen[0]?.alquiler_anio}, fronte a {formatNumber(minutos_resumen[0]?.alquiler_horas_inicio, 0)} en {minutos_resumen[0]?.alquiler_anio_inicio}.

<DataTable data={minutos_ult} rows=all>
    <Column id=concepto title="Que" />
    <Column id=anio title="Ano" fmt='0' />
    <Column id=precio_eur title="Prezo (€)" fmt=num2 />
    <Column id=minutos_trabajo title="Minutos de traballo" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=minutos_inicio title="Minutos no primeiro ano" fmt=num0 />
    <Column id=anio_inicio title="Primeiro ano" fmt='0' />
</DataTable>

<LineChart
    data={minutos_energia}
    x=anio
    y=minutos_trabajo
    series=concepto
    xFmt='0'
    yFmt='0'
    yAxisTitle="minutos de traballo"
    title="Minutos de traballo: gasolina, luz e compra semanal"
/>

<BarChart
    data={minutos_alimentos}
    x=anio_txt
    y=minutos_trabajo
    series=concepto
    type=grouped
    yFmt='0'
    yAxisTitle="minutos de traballo"
    title="Minutos de traballo para mercar cada produto"
/>

<BarChart
    data={alquiler_horas}
    x=anio_txt
    y=horas_trabajo
    yFmt='0'
    yAxisTitle="horas de traballo"
    title="Horas de traballo para pagar un mes de aluguer (mediana dos pisos)"
/>

<p class="text-xs text-gray-500">Salario: custo salarial total por hora efectiva da Enquisa Trimestral de Custo Laboral (INE), media dos catro trimestres, bruto (antes de impostos e cotizacións do traballador) e incluídas as pagas extra. Co salario neto farían falta máis minutos. Método completo en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/costevida.md">docs/elaboracion-propia/costevida.md</a> (en castelán).</p>

## Sobe igual para todos? A inflación segundo os ingresos do fogar

**Elaboración propia.** O IPC usa a cesta dun fogar medio, pero cada fogar gasta distinto: os de menos ingresos dedican máis parte a alimentos, luz e gas, e os de máis ingresos a restaurantes, viaxes e coche. Aquí recalcúlase o IPC coa cesta de cada tramo de ingresos mensuais netos do fogar (Enquisa de Orzamentos Familiares) e os prezos de cada subgrupo do IPC. Desde a media de 2019, os prezos da cesta dos fogares que ingresan de 500 a 999 euros ao mes subiron un {formatNumber(bolsillo_resumen[0]?.bajo_2019, 1)} % e os dos que ingresan 5.000 euros ou máis un {formatNumber(bolsillo_resumen[0]?.alto_2019, 1)} %, fronte ao {formatNumber(bolsillo_resumen[0]?.ipc_2019, 1)} % do IPC oficial. En 2022, o ano da crise enerxética, a inflación media dos primeiros foi do {formatNumber(bolsillo_resumen[0]?.bajo_2022, 1)} % e a dos segundos do {formatNumber(bolsillo_resumen[0]?.alto_2022, 1)} %. En {bolsillo_resumen[0]?.mes_txt}: {formatNumber(bolsillo_resumen[0]?.bajo_anual, 1)} % e {formatNumber(bolsillo_resumen[0]?.alto_anual, 1)} %.

<LineChart
    data={bolsillo_lineas}
    x=fecha
    y=var_anual_pct
    series=nivel_ingresos
    yFmt='0.0"%"'
    yAxisTitle="% fronte ao mesmo mes do ano anterior"
    title="Inflación segundo os ingresos mensuais netos do fogar"
/>

<DataTable data={bolsillo_ult} rows=all>
    <Column id=nivel_ingresos title="Ingresos do fogar ao mes" />
    <Column id=subida_2019 title="Suba desde 2019 (%)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=var_anual_pct title="Inflación do último ano (%)" fmt=num1 />
</DataTable>

<BarChart
    data={bolsillo_2022}
    x=nivel_ingresos
    y=inflacion_2022
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Inflación media de 2022 segundo os ingresos do fogar"
/>

<p class="text-xs text-gray-500">Pesos: gasto por subgrupos da EOF de cada tramo de ingresos do ano anterior, sen o aluguer imputado das vivendas en propiedade (o IPC tampouco o inclúe). Índice encadeado cada decembro, como o IPC. Os ingresos son do fogar, non por persoa: nos tramos baixos hai moitos fogares dunha persoa e de pensionistas. «Todos los hogares» (todos os fogares) replica o IPC coa cesta da EOF; a diferenza co IPC oficial débese a que o INE pondera coa Contabilidade Nacional e con máis detalle.</p>

## En que gastan os fogares?

Segundo a Enquisa de Orzamentos Familiares, o gasto medio por persoa foi de {formatNumber(gasto_ult[0]?.persona, 0)} € en {gasto_ult[0]?.anio}, fronte a {formatNumber(gasto_ult[0]?.persona_2019, 0)} € en 2019, en euros de {gasto_ult[0]?.anio_base} (descontada a inflación). A enquisa cambiou de método en 2016 e as dúas series non se poden empalmar: a base 2016 mide máis gasto (sobre todo en vivenda).

<LineChart
    data={gasto_serie}
    x=anio
    y=gasto_persona_eur_real
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="euros de {gasto_ult[0]?.anio_base} por persoa e ano"
    title="Gasto medio por persoa, descontada a inflación"
/>

<DataTable data={grupos_cambio} rows=all>
    <Column id=grupo_corto title="Grupo" />
    <Column id=peso_pct title="Peso no gasto (%)" fmt=num1 />
    <Column id=ultimo title="Gasto por persoa {gasto_ult[0]?.anio} (€ de {gasto_ult[0]?.anio_base})" fmt=num0 />
    <Column id=en_2019 title="En 2019 (€ de {gasto_ult[0]?.anio_base})" fmt=num0 />
    <Column id=diferencia title="Diferenza (€)" fmt=num0 contentType=delta />
</DataTable>

### Os fogares que máis e menos gastan

Reparto do gasto de cada quinto de fogares, ordenados de menos a máis gasto. O 20 % que menos gasta dedica a alimentos e bebidas o {formatNumber(estructura_resumen[0]?.q1_alim, 1)} % do seu gasto e o 20 % que máis gasta o {formatNumber(estructura_resumen[0]?.q5_alim, 1)} %; a vivenda, auga e enerxía, o {formatNumber(estructura_resumen[0]?.q1_viv, 1)} % e o {formatNumber(estructura_resumen[0]?.q5_viv, 1)} %; a restaurantes e hoteis, o {formatNumber(estructura_resumen[0]?.q1_rest, 1)} % e o {formatNumber(estructura_resumen[0]?.q5_rest, 1)} %.

<BarChart
    data={estructura}
    x=quintil
    y=peso
    series=grupo_corto
    type=stacked100
    swapXY=true
    sort=false
    title="En que gastan os fogares, por quintil de gasto"
/>

<p class="text-xs text-gray-500">Vivenda inclúe o aluguer imputado: o que pagarían os propietarios se alugasen a súa casa, que a EOF conta como gasto aínda que non se pague. Os nomes dos grupos saen dos datos e móstranse en castelán.</p>

### Por comunidade autónoma

Gasto medio por persoa en {ccaa[0]?.anio}, en euros de {ccaa[0]?.anio_base}. O máis alto é o de {ccaa_resumen[0]?.cmax} ({formatNumber(ccaa_resumen[0]?.gmax, 0)} €) e o máis baixo o de {ccaa_resumen[0]?.cmin} ({formatNumber(ccaa_resumen[0]?.gmin, 0)} €), cunha media en España de {formatNumber(ccaa_resumen[0]?.espana, 0)} €. Gastar máis non sempre é vivir mellor: os prezos, sobre todo os da vivenda, tamén son distintos en cada comunidade.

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
        {id: 'gasto_persona', title: 'Gasto por persoa (€)', fmt: 'num0'},
        {id: 'peso_alimentos', title: 'Peso dos alimentos', fmt: 'pct1'},
        {id: 'peso_vivienda', title: 'Peso da vivenda e a enerxía', fmt: 'pct1'}
    ]}
/>

<DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade" />
    <Column id=gasto_persona title="Gasto por persoa (€)" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=gasto_hogar title="Gasto por fogar (€)" fmt=num0 />
    <Column id=peso_alimentos title="Alimentos e bebidas" fmt=pct1 />
    <Column id=peso_vivienda title="Vivenda e enerxía" fmt=pct1 />
</DataTable>

## É España cara ou barata fronte a Europa?

O índice de nivel de prezos de Eurostat compara canto custa a mesma cesta en cada país coa media da UE-27 = 100. En {pli_resumen[0]?.anio}, o consumo dos fogares en España custaba un {formatNumber(pli_resumen[0]?.total, 1)} % da media europea: os alimentos un {formatNumber(pli_resumen[0]?.alimentos, 1)} %, os restaurantes e hoteis un {formatNumber(pli_resumen[0]?.restaurantes, 1)} % e a electricidade e o gas un {formatNumber(pli_resumen[0]?.energia, 1)} %. O relativamente máis caro é {pli_resumen[0]?.cat_max} ({formatNumber(pli_resumen[0]?.pli_max, 1)}) e o máis barato {pli_resumen[0]?.cat_min} ({formatNumber(pli_resumen[0]?.pli_min, 1)}).

<BarChart
    data={pli_es}
    x=categoria
    y=nivel_precios
    swapXY=true
    sort=false
    yFmt='0'
    title="Nivel de prezos en España por grupo, {pli_resumen[0]?.anio} (UE-27 = 100)"
/>

<MapaMundo data={pli_mapa} vista="europa" decimales={0} unidad="UE-27 = 100" sentido="neutro" title="Nivel de prezos do consumo dos fogares, {pli_resumen[0]?.anio} (UE-27 = 100)" height={520} />

<LineChart
    data={pli_serie}
    x=anio
    y=nivel_precios
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="UE-27 = 100"
    startingAtZero={false}
    title="Nivel de prezos do consumo dos fogares (UE-27 = 100)"
/>

<LineChart
    data={pli_alimentos_serie}
    x=anio
    y=nivel_precios
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="UE-27 = 100"
    startingAtZero={false}
    title="Nivel de prezos dos alimentos e bebidas non alcohólicas (UE-27 = 100)"
/>

<DataTable data={pli_paises} rows=all search=true>
    <Column id=pais title="País" />
    <Column id=consumo title="Consumo dos fogares" fmt=num1 contentType=bar barColor="#fde68a" />
    <Column id=alimentos title="Alimentos" fmt=num1 />
    <Column id=restaurantes title="Restaurantes e hoteis" fmt=num1 />
</DataTable>

## Canto merca un soldo en Europa?

Para comparar soldos entre países hai que descontar que os prezos non son iguais: Eurostat exprésaos en estándar de poder adquisitivo (PPS), unha moeda ficticia que merca o mesmo en todos os países. En {neto_resumen[0]?.anio}, unha persoa solteira sen fillos co salario medio cobraba en España {formatNumber(neto_resumen[0]?.es, 0)} PPS netos ao ano, o {formatNumber(neto_resumen[0]?.es_frente_ue, 0)} % da media da UE ({formatNumber(neto_resumen[0]?.ue, 0)} PPS): posto {neto_resumen[0]?.puesto} de {neto_resumen[0]?.paises} países con datos. O salario mínimo español equivale a {formatNumber(smi_ult[0]?.smi_es, 0)} PPS ao mes en {smi_ult[0]?.anio_smi} (Alemaña {formatNumber(smi_ult[0]?.smi_de, 0)}, Francia {formatNumber(smi_ult[0]?.smi_fr, 0)}, Portugal {formatNumber(smi_ult[0]?.smi_pt, 0)}). A renda mediana por persoa, que inclúe a quen non traballa, foi de {formatNumber(smi_ult[0]?.renta_es, 0)} PPS en {smi_ult[0]?.anio_renta} fronte a {formatNumber(smi_ult[0]?.renta_ue, 0)} na UE.

<BarChart
    data={neto_ultimo}
    x=pais
    y=salario_neto_pps
    swapXY=true
    sort=false
    yFmt='#,##0'
    title="Salario neto anual dunha persoa solteira co salario medio, en PPS ({neto_resumen[0]?.anio})"
/>

<LineChart
    data={neto_serie}
    x=anio
    y=salario_neto_pps
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="PPS ao ano"
    title="Salario neto co salario medio, en poder de compra"
/>

<LineChart
    data={smi_renta}
    x=anio
    y=pps_mes
    series=serie
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="PPS ao mes"
    title="Salario mínimo e renda mediana en poder de compra"
/>

<p class="text-xs text-gray-500">Salario neto: o bruto menos o IRPF e as cotizacións do traballador, segundo o modelo de impostos e prestacións da OCDE e a Comisión Europea. A renda mediana é a renda dispoñible equivalente da Enquisa de Condicións de Vida (ilc_di03). Máis indicadores europeos en <a href="/gl/varios/espana-en-europa">España en Europa</a>.</p>

---

**Fontes:** INE, Índice de Prezos de Consumo base 2025: [índices de subclases (76128)](https://www.ine.es/jaxiT3/Tabla.htm?t=76128), [ponderacións de subclases (76159)](https://www.ine.es/jaxiT3/Tabla.htm?t=76159) e [índices de subgrupos (76126)](https://www.ine.es/jaxiT3/Tabla.htm?t=76126). INE, Enquisa de Orzamentos Familiares: [gasto por quintís (73828)](https://www.ine.es/jaxiT3/Tabla.htm?t=73828), [por comunidade (73991)](https://www.ine.es/jaxiT3/Tabla.htm?t=73991), [por nivel de ingresos e subgrupos (73823)](https://www.ine.es/jaxiT3/Tabla.htm?t=73823), [cantidades e valores unitarios (73844)](https://www.ine.es/jaxiT3/Tabla.htm?t=73844) e [base 2006 (10627)](https://www.ine.es/jaxiT3/Tabla.htm?t=10627). INE, [Enquisa Trimestral de Custo Laboral, custo salarial por hora (6040)](https://www.ine.es/jaxiT3/Tabla.htm?t=6040). INE, Estatística de Vivenda en Aluguer (aluguer mediano). [Comisión Europea, Weekly Oil Bulletin](https://energy.ec.europa.eu/data-and-analysis/weekly-oil-bulletin_en). Eurostat: [prezo da electricidade dos fogares (nrg_pc_204)](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204/default/table), [índices de nivel de prezos (prc_ppp_ind)](https://ec.europa.eu/eurostat/databrowser/view/prc_ppp_ind/default/table), [salario neto (earn_nt_net)](https://ec.europa.eu/eurostat/databrowser/view/earn_nt_net/default/table), [salario mínimo (earn_mw_cur)](https://ec.europa.eu/eurostat/databrowser/view/earn_mw_cur/default/table) e [renda mediana (ilc_di03)](https://ec.europa.eu/eurostat/databrowser/view/ilc_di03/default/table). Os minutos de traballo e a inflación por nivel de ingresos son elaboración propia a partir destas fontes. Euros constantes co IPC xeral do INE.
