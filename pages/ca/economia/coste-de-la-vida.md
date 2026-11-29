---
title: Cost de la vida i poder adquisitiu
description: "Quant han pujat els ous, l'oli, la llum o el lloguer des del 2019, quant costen en euros i en minuts de feina, la inflació segons els ingressos de la llar, en què gasten les llars i si Espanya és cara o barata respecte a Europa."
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

# 🧺 Cost de la vida i poder adquisitiu

Quant han pujat els productes que es compren cada dia, quant costen en euros i en minuts de feina, si la inflació és igual per a totes les llars, en què es gasta els diners i si Espanya és cara o barata respecte a Europa. La inflació general i per grups és a [Inflació (IPC)](/ca/economia/ipc) i l'evolució dels sous a [Salaris](/ca/economia/salarios). Darrer mes amb preus per producte: **{subida_resumen[0]?.mes_txt}**.

<Grid cols=4>
    <KpiCard
        title="Preus des del 2019"
        value={subida_resumen[0]?.general_2019}
        formattedValue="+{formatNumber(subida_resumen[0]?.general_2019, 1)} %"
        period="IPC general, {subida_resumen[0]?.mes_txt} respecte a la mitjana del 2019"
        direction="positive-down"
        source="INE / IPC"
        sparklineData={general.map(d => ({...d, y: d.indice_2019}))}
    />
    <KpiCard
        title="El que més ha pujat"
        value={subida_resumen[0]?.s_max}
        formattedValue="+{formatNumber(subida_resumen[0]?.s_max, 0)} %"
        period="{subida_resumen[0]?.p_max}, des de la mitjana del 2019 (de {subida_resumen[0]?.con_dato} productes destacats)"
        direction="positive-down"
        source="INE / IPC por subclases"
    />
    <KpiCard
        title="La compra d'una setmana"
        value={minutos_resumen[0]?.cesta}
        formattedValue="{formatNumber(minutos_resumen[0]?.cesta, 0)} min"
        period="de feina amb el salari mitjà per hora per als aliments d'una persona el {minutos_resumen[0]?.anio} ({formatNumber(minutos_resumen[0]?.cesta_inicio, 0)} min el {minutos_resumen[0]?.cesta_anio_inicio})"
        direction="positive-down"
        source="Elaboració pròpia (INE: EPF i ETCL)"
        sparklineData={minutos_cesta.map(d => ({...d, y: d.minutos_trabajo}))}
    />
    <KpiCard
        title="Salari net mitjà respecte a la UE"
        value={neto_resumen[0]?.es_frente_ue}
        formattedValue="{formatNumber(neto_resumen[0]?.es_frente_ue, 0)} %"
        period="de la mitjana de la UE-27 en poder de compra (PPS), persona soltera amb el salari mitjà, {neto_resumen[0]?.anio}"
        direction="positive-up"
        source="Eurostat (earn_nt_net)"
        sparklineData={neto_es.map(d => ({...d, y: d.frente_ue}))}
    />
</Grid>

## Què ha pujat més des del 2019?

Pujada del preu de cada producte des de la mitjana del 2019 fins al {subida_resumen[0]?.mes_txt}, segons l'IPC de l'INE per subclasses. En aquest temps l'IPC general ha pujat un {formatNumber(subida_resumen[0]?.general_2019, 1)} %. El que més s'ha encarit és {subida_resumen[0]?.p_max} (+{formatNumber(subida_resumen[0]?.s_max, 1)} %) i el que menys {subida_resumen[0]?.p_min} ({formatNumber(subida_resumen[0]?.s_min, 1)} %). Dels {subida_resumen[0]?.con_dato} productes de la llista, {subida_resumen[0]?.mas_que_ipc} han pujat més que la mitjana. L'oli ha pujat un {formatNumber(subida_resumen[0]?.aceite, 1)} %, els ous un {formatNumber(subida_resumen[0]?.huevos, 1)} %, l'electricitat un {formatNumber(subida_resumen[0]?.luz, 1)} %, el lloguer un {formatNumber(subida_resumen[0]?.alquiler, 1)} % i els restaurants i bars un {formatNumber(subida_resumen[0]?.restaurantes, 1)} %.

<BarChart
    data={subida_alimentos}
    x=producto
    y=subida_2019_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    title="Alimentació: pujada de preus des de la mitjana del 2019"
/>

<BarChart
    data={subida_resto}
    x=producto
    y=subida_2019_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    title="Habitatge, transport, serveis i béns: pujada des de la mitjana del 2019"
/>

<DataTable data={subida} rows=all search=true>
    <Column id=producto title="Producte" />
    <Column id=categoria title="Categoria" />
    <Column id=var_anual_pct title="Darrer any (%)" fmt=num1 />
    <Column id=subida_2021_pct title="Des del 2021 (%)" fmt=num1 />
    <Column id=subida_2019_pct title="Des del 2019 (%)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=ponderacion_por_mil title="Pes a la cistella (‰)" fmt=num1 />
</DataTable>

<p class="text-xs text-gray-500">L'IPC no dona preus en euros, sinó quant canvia el preu de cada producte amb la qualitat constant. «Aceite» (oli) és la subclasse d'olis vegetals de l'INE, en què pesa sobretot el d'oliva. El lloguer de l'IPC és el que paguen tots els llogaters, també els de contractes antics; els preus dels contractes nous són a <a href="/ca/vivienda/alquiler">Habitatge</a>. Els noms dels productes surten de les dades i es mostren en castellà.</p>

### La sèrie de cada producte

<Dropdown name=producto data={lista_productos} value=producto title="Producte" defaultValue="Aceite (de oliva y otros)" order="orden" />

<LineChart
    data={serie_producto}
    x=fecha
    y=indice_2019
    series=serie
    yFmt='0'
    yAxisTitle="índex, mitjana del 2019 = 100"
    startingAtZero={false}
    title="{inputs.producto.value} respecte a l'IPC general (mitjana del 2019 = 100)"
/>

<BarChart
    data={serie_producto_var}
    x=fecha
    y=var_anual_pct
    yFmt='0.0"%"'
    yAxisTitle="% respecte al mateix mes de l'any anterior"
    title="{inputs.producto.value}: variació anual del preu"
/>

## Quant costen en euros?

Preu mitjà que van pagar les llars el {euros_resumen[0]?.anio}, segons l'Enquesta de Pressupostos Familiars de l'INE (el que s'ha gastat en cada producte entre la quantitat comprada). Un litre d'oli d'oliva va costar de mitjana {formatNumber(euros_resumen[0]?.aceite, 2)} €, respecte a {formatNumber(euros_resumen[0]?.aceite_inicio, 2)} € el {euros_resumen[0]?.anio_inicio} en euros del {euros_resumen[0]?.anio_base}; una dotzena d'ous {formatNumber(euros_resumen[0]?.huevos, 2)} € (abans {formatNumber(euros_resumen[0]?.huevos_inicio, 2)} €) i un quilo de cafè {formatNumber(euros_resumen[0]?.cafe, 2)} € (abans {formatNumber(euros_resumen[0]?.cafe_inicio, 2)} €). Les xifres de la taula i del gràfic són **descomptada la inflació** (euros del {euros_resumen[0]?.anio_base}).

<DataTable data={euros_ult} rows=all>
    <Column id=producto title="Producte" />
    <Column id=unidad title="Unitat" />
    <Column id=precio_eur title="Preu {euros_resumen[0]?.anio} (€)" fmt=num2 />
    <Column id=precio_real_inicio title="Preu {euros_resumen[0]?.anio_inicio} (€ del {euros_resumen[0]?.anio_base})" fmt=num2 />
    <Column id=cambio_real_pct title="Canvi real (%)" fmt=num1 contentType=delta />
</DataTable>

<LineChart
    data={euros_serie}
    x=anio
    y=precio_eur_real
    series=serie
    xFmt='0'
    yFmt='0.00" €"'
    yAxisTitle="euros del {euros_resumen[0]?.anio_base}"
    title="Preu mitjà real pagat per les llars"
/>

<p class="text-xs text-gray-500">El valor unitari de l'EPF és un preu mitjà: barreja marques, formats i qualitats, i canvia també si les llars compren productes més cars o més barats. Els preus dels carburants, la llum i el gas són a <a href="/ca/economia/ipc">Inflació (IPC)</a>.</p>

## Quants minuts de feina costa?

**Elaboració pròpia.** Minuts que cal treballar amb el salari brut mitjà per hora (cost salarial per hora efectiva de l'INE: {formatNumber(minutos_resumen[0]?.salario_hora, 2)} € el {minutos_resumen[0]?.anio}) per pagar cada cosa. Com que el salari i el preu són del mateix any, la xifra ja descompta la inflació: si baixa, el producte és més assequible. La compra d'aliments d'una persona per a una setmana va costar {formatNumber(minutos_resumen[0]?.cesta_eur, 2)} € el {minutos_resumen[0]?.anio}: {formatNumber(minutos_resumen[0]?.cesta, 0)} minuts de feina, respecte a {formatNumber(minutos_resumen[0]?.cesta_inicio, 0)} el {minutos_resumen[0]?.cesta_anio_inicio}. Un dipòsit de 50 litres de gasolina costa {formatNumber(minutos_resumen[0]?.gasolina, 0)} minuts (eren {formatNumber(minutos_resumen[0]?.gasolina_inicio, 0)} el {minutos_resumen[0]?.gasolina_anio_inicio}) i la factura de llum d'un mes de 250 kWh {formatNumber(minutos_resumen[0]?.luz, 0)} minuts ({formatNumber(minutos_resumen[0]?.luz_inicio, 0)} el {minutos_resumen[0]?.luz_anio_inicio}). El lloguer medià d'un pis demanava {formatNumber(minutos_resumen[0]?.alquiler_horas, 0)} hores de feina al mes el {minutos_resumen[0]?.alquiler_anio}, respecte a {formatNumber(minutos_resumen[0]?.alquiler_horas_inicio, 0)} el {minutos_resumen[0]?.alquiler_anio_inicio}.

<DataTable data={minutos_ult} rows=all>
    <Column id=concepto title="Què" />
    <Column id=anio title="Any" fmt='0' />
    <Column id=precio_eur title="Preu (€)" fmt=num2 />
    <Column id=minutos_trabajo title="Minuts de feina" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=minutos_inicio title="Minuts el primer any" fmt=num0 />
    <Column id=anio_inicio title="Primer any" fmt='0' />
</DataTable>

<LineChart
    data={minutos_energia}
    x=anio
    y=minutos_trabajo
    series=concepto
    xFmt='0'
    yFmt='0'
    yAxisTitle="minuts de feina"
    title="Minuts de feina: gasolina, llum i compra setmanal"
/>

<BarChart
    data={minutos_alimentos}
    x=anio_txt
    y=minutos_trabajo
    series=concepto
    type=grouped
    yFmt='0'
    yAxisTitle="minuts de feina"
    title="Minuts de feina per comprar cada producte"
/>

<BarChart
    data={alquiler_horas}
    x=anio_txt
    y=horas_trabajo
    yFmt='0'
    yAxisTitle="hores de feina"
    title="Hores de feina per pagar un mes de lloguer (mediana dels pisos)"
/>

<p class="text-xs text-gray-500">Salari: cost salarial total per hora efectiva de l'Enquesta Trimestral de Cost Laboral (INE), mitjana dels quatre trimestres, brut (abans d'impostos i cotitzacions del treballador) i amb les pagues extra. Amb el salari net caldrien més minuts. Mètode complet a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/costevida.md">docs/elaboracion-propia/costevida.md</a> (en castellà).</p>

## Puja igual per a tothom? La inflació segons els ingressos de la llar

**Elaboració pròpia.** L'IPC fa servir la cistella d'una llar mitjana, però cada llar gasta diferent: les de menys ingressos dediquen més part a aliments, llum i gas, i les de més ingressos a restaurants, viatges i cotxe. Aquí es recalcula l'IPC amb la cistella de cada tram d'ingressos mensuals nets de la llar (Enquesta de Pressupostos Familiars) i els preus de cada subgrup de l'IPC. Des de la mitjana del 2019, els preus de la cistella de les llars que ingressen de 500 a 999 euros al mes han pujat un {formatNumber(bolsillo_resumen[0]?.bajo_2019, 1)} % i els de les que ingressen 5.000 euros o més un {formatNumber(bolsillo_resumen[0]?.alto_2019, 1)} %, respecte al {formatNumber(bolsillo_resumen[0]?.ipc_2019, 1)} % de l'IPC oficial. El 2022, l'any de la crisi energètica, la inflació mitjana de les primeres va ser del {formatNumber(bolsillo_resumen[0]?.bajo_2022, 1)} % i la de les segones del {formatNumber(bolsillo_resumen[0]?.alto_2022, 1)} %. El {bolsillo_resumen[0]?.mes_txt}: {formatNumber(bolsillo_resumen[0]?.bajo_anual, 1)} % i {formatNumber(bolsillo_resumen[0]?.alto_anual, 1)} %.

<LineChart
    data={bolsillo_lineas}
    x=fecha
    y=var_anual_pct
    series=nivel_ingresos
    yFmt='0.0"%"'
    yAxisTitle="% respecte al mateix mes de l'any anterior"
    title="Inflació segons els ingressos mensuals nets de la llar"
/>

<DataTable data={bolsillo_ult} rows=all>
    <Column id=nivel_ingresos title="Ingressos de la llar al mes" />
    <Column id=subida_2019 title="Pujada des del 2019 (%)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=var_anual_pct title="Inflació del darrer any (%)" fmt=num1 />
</DataTable>

<BarChart
    data={bolsillo_2022}
    x=nivel_ingresos
    y=inflacion_2022
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Inflació mitjana del 2022 segons els ingressos de la llar"
/>

<p class="text-xs text-gray-500">Pesos: despesa per subgrups de l'EPF de cada tram d'ingressos de l'any anterior, sense el lloguer imputat dels habitatges en propietat (l'IPC tampoc no l'inclou). Índex encadenat cada desembre, com l'IPC. Els ingressos són de la llar, no per persona: als trams baixos hi ha moltes llars d'una persona i de pensionistes. «Todos los hogares» (totes les llars) replica l'IPC amb la cistella de l'EPF; la diferència amb l'IPC oficial es deu al fet que l'INE pondera amb la Comptabilitat Nacional i amb més detall.</p>

## En què gasten les llars?

Segons l'Enquesta de Pressupostos Familiars, la despesa mitjana per persona va ser de {formatNumber(gasto_ult[0]?.persona, 0)} € el {gasto_ult[0]?.anio}, respecte a {formatNumber(gasto_ult[0]?.persona_2019, 0)} € el 2019, en euros del {gasto_ult[0]?.anio_base} (descomptada la inflació). L'enquesta va canviar de mètode el 2016 i les dues sèries no es poden empalmar: la base 2016 mesura més despesa (sobretot en habitatge).

<LineChart
    data={gasto_serie}
    x=anio
    y=gasto_persona_eur_real
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="euros del {gasto_ult[0]?.anio_base} per persona i any"
    title="Despesa mitjana per persona, descomptada la inflació"
/>

<DataTable data={grupos_cambio} rows=all>
    <Column id=grupo_corto title="Grup" />
    <Column id=peso_pct title="Pes en la despesa (%)" fmt=num1 />
    <Column id=ultimo title="Despesa per persona {gasto_ult[0]?.anio} (€ del {gasto_ult[0]?.anio_base})" fmt=num0 />
    <Column id=en_2019 title="El 2019 (€ del {gasto_ult[0]?.anio_base})" fmt=num0 />
    <Column id=diferencia title="Diferència (€)" fmt=num0 contentType=delta />
</DataTable>

### Les llars que més i menys gasten

Repartiment de la despesa de cada cinquena part de llars, ordenades de menys a més despesa. El 20 % que menys gasta dedica a aliments i begudes el {formatNumber(estructura_resumen[0]?.q1_alim, 1)} % de la seva despesa i el 20 % que més gasta el {formatNumber(estructura_resumen[0]?.q5_alim, 1)} %; a habitatge, aigua i energia, el {formatNumber(estructura_resumen[0]?.q1_viv, 1)} % i el {formatNumber(estructura_resumen[0]?.q5_viv, 1)} %; a restaurants i hotels, el {formatNumber(estructura_resumen[0]?.q1_rest, 1)} % i el {formatNumber(estructura_resumen[0]?.q5_rest, 1)} %.

<BarChart
    data={estructura}
    x=quintil
    y=peso
    series=grupo_corto
    type=stacked100
    swapXY=true
    sort=false
    title="En què gasten les llars, per quintil de despesa"
/>

<p class="text-xs text-gray-500">Habitatge inclou el lloguer imputat: el que pagarien els propietaris si lloguessin casa seva, que l'EPF compta com a despesa encara que no es pagui. Els noms dels grups surten de les dades i es mostren en castellà.</p>

### Per comunitat autònoma

Despesa mitjana per persona el {ccaa[0]?.anio}, en euros del {ccaa[0]?.anio_base}. La més alta és la de {ccaa_resumen[0]?.cmax} ({formatNumber(ccaa_resumen[0]?.gmax, 0)} €) i la més baixa la de {ccaa_resumen[0]?.cmin} ({formatNumber(ccaa_resumen[0]?.gmin, 0)} €), amb una mitjana a Espanya de {formatNumber(ccaa_resumen[0]?.espana, 0)} €. Gastar més no sempre és viure millor: els preus, sobretot els de l'habitatge, també són diferents a cada comunitat.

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
        {id: 'gasto_persona', title: 'Despesa per persona (€)', fmt: 'num0'},
        {id: 'peso_alimentos', title: 'Pes dels aliments', fmt: 'pct1'},
        {id: 'peso_vivienda', title: "Pes de l'habitatge i l'energia", fmt: 'pct1'}
    ]}
/>

<DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat" />
    <Column id=gasto_persona title="Despesa per persona (€)" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=gasto_hogar title="Despesa per llar (€)" fmt=num0 />
    <Column id=peso_alimentos title="Aliments i begudes" fmt=pct1 />
    <Column id=peso_vivienda title="Habitatge i energia" fmt=pct1 />
</DataTable>

## És Espanya cara o barata respecte a Europa?

L'índex de nivell de preus d'Eurostat compara quant costa la mateixa cistella a cada país amb la mitjana de la UE-27 = 100. El {pli_resumen[0]?.anio}, el consum de les llars a Espanya costava un {formatNumber(pli_resumen[0]?.total, 1)} % de la mitjana europea: els aliments un {formatNumber(pli_resumen[0]?.alimentos, 1)} %, els restaurants i hotels un {formatNumber(pli_resumen[0]?.restaurantes, 1)} % i l'electricitat i el gas un {formatNumber(pli_resumen[0]?.energia, 1)} %. El relativament més car és {pli_resumen[0]?.cat_max} ({formatNumber(pli_resumen[0]?.pli_max, 1)}) i el més barat {pli_resumen[0]?.cat_min} ({formatNumber(pli_resumen[0]?.pli_min, 1)}).

<BarChart
    data={pli_es}
    x=categoria
    y=nivel_precios
    swapXY=true
    sort=false
    yFmt='0'
    title="Nivell de preus a Espanya per grup, {pli_resumen[0]?.anio} (UE-27 = 100)"
/>

<MapaMundo data={pli_mapa} vista="europa" decimales={0} unidad="UE-27 = 100" sentido="neutro" title="Nivell de preus del consum de les llars, {pli_resumen[0]?.anio} (UE-27 = 100)" height={520} />

<LineChart
    data={pli_serie}
    x=anio
    y=nivel_precios
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="UE-27 = 100"
    startingAtZero={false}
    title="Nivell de preus del consum de les llars (UE-27 = 100)"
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
    title="Nivell de preus dels aliments i begudes no alcohòliques (UE-27 = 100)"
/>

<DataTable data={pli_paises} rows=all search=true>
    <Column id=pais title="País" />
    <Column id=consumo title="Consum de les llars" fmt=num1 contentType=bar barColor="#fde68a" />
    <Column id=alimentos title="Aliments" fmt=num1 />
    <Column id=restaurantes title="Restaurants i hotels" fmt=num1 />
</DataTable>

## Quant compra un sou a Europa?

Per comparar sous entre països cal descomptar que els preus no són iguals: Eurostat els expressa en estàndard de poder adquisitiu (PPS), una moneda fictícia que compra el mateix a tots els països. El {neto_resumen[0]?.anio}, una persona soltera sense fills amb el salari mitjà cobrava a Espanya {formatNumber(neto_resumen[0]?.es, 0)} PPS nets l'any, el {formatNumber(neto_resumen[0]?.es_frente_ue, 0)} % de la mitjana de la UE ({formatNumber(neto_resumen[0]?.ue, 0)} PPS): posició {neto_resumen[0]?.puesto} de {neto_resumen[0]?.paises} països amb dades. El salari mínim espanyol equival a {formatNumber(smi_ult[0]?.smi_es, 0)} PPS al mes el {smi_ult[0]?.anio_smi} (Alemanya {formatNumber(smi_ult[0]?.smi_de, 0)}, França {formatNumber(smi_ult[0]?.smi_fr, 0)}, Portugal {formatNumber(smi_ult[0]?.smi_pt, 0)}). La renda mediana per persona, que inclou els qui no treballen, va ser de {formatNumber(smi_ult[0]?.renta_es, 0)} PPS el {smi_ult[0]?.anio_renta} respecte a {formatNumber(smi_ult[0]?.renta_ue, 0)} a la UE.

<BarChart
    data={neto_ultimo}
    x=pais
    y=salario_neto_pps
    swapXY=true
    sort=false
    yFmt='#,##0'
    title="Salari net anual d'una persona soltera amb el salari mitjà, en PPS ({neto_resumen[0]?.anio})"
/>

<LineChart
    data={neto_serie}
    x=anio
    y=salario_neto_pps
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="PPS l'any"
    title="Salari net amb el salari mitjà, en poder de compra"
/>

<LineChart
    data={smi_renta}
    x=anio
    y=pps_mes
    series=serie
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="PPS al mes"
    title="Salari mínim i renda mediana en poder de compra"
/>

<p class="text-xs text-gray-500">Salari net: el brut menys l'IRPF i les cotitzacions del treballador, segons el model d'impostos i prestacions de l'OCDE i la Comissió Europea. La renda mediana és la renda disponible equivalent de l'Enquesta de Condicions de Vida (ilc_di03). Més indicadors europeus a <a href="/ca/varios/espana-en-europa">Espanya a Europa</a>.</p>

---

**Fonts:** INE, Índex de Preus de Consum base 2025: [índexs de subclasses (76128)](https://www.ine.es/jaxiT3/Tabla.htm?t=76128), [ponderacions de subclasses (76159)](https://www.ine.es/jaxiT3/Tabla.htm?t=76159) i [índexs de subgrups (76126)](https://www.ine.es/jaxiT3/Tabla.htm?t=76126). INE, Enquesta de Pressupostos Familiars: [despesa per quintils (73828)](https://www.ine.es/jaxiT3/Tabla.htm?t=73828), [per comunitat (73991)](https://www.ine.es/jaxiT3/Tabla.htm?t=73991), [per nivell d'ingressos i subgrups (73823)](https://www.ine.es/jaxiT3/Tabla.htm?t=73823), [quantitats i valors unitaris (73844)](https://www.ine.es/jaxiT3/Tabla.htm?t=73844) i [base 2006 (10627)](https://www.ine.es/jaxiT3/Tabla.htm?t=10627). INE, [Enquesta Trimestral de Cost Laboral, cost salarial per hora (6040)](https://www.ine.es/jaxiT3/Tabla.htm?t=6040). INE, Estadística d'Habitatge en Lloguer (lloguer medià). [Comissió Europea, Weekly Oil Bulletin](https://energy.ec.europa.eu/data-and-analysis/weekly-oil-bulletin_en). Eurostat: [preu de l'electricitat de les llars (nrg_pc_204)](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204/default/table), [índexs de nivell de preus (prc_ppp_ind)](https://ec.europa.eu/eurostat/databrowser/view/prc_ppp_ind/default/table), [salari net (earn_nt_net)](https://ec.europa.eu/eurostat/databrowser/view/earn_nt_net/default/table), [salari mínim (earn_mw_cur)](https://ec.europa.eu/eurostat/databrowser/view/earn_mw_cur/default/table) i [renda mediana (ilc_di03)](https://ec.europa.eu/eurostat/databrowser/view/ilc_di03/default/table). Els minuts de feina i la inflació per nivell d'ingressos són elaboració pròpia a partir d'aquestes fonts. Euros constants amb l'IPC general de l'INE.
