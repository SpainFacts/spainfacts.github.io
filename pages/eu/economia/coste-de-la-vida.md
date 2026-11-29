---
title: Bizi-kostua eta erosteko ahalmena
description: "Zenbat igo diren arrautzak, olioa, argindarra edo alokairua 2019tik, zenbat balio duten eurotan eta lan-minututan, inflazioa etxeko diru-sarreren arabera, zertan gastatzen duten etxeek eta Espainia garestia ala merkea den Europarekin alderatuta."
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

# 🧺 Bizi-kostua eta erosteko ahalmena

Egunero erosten diren produktuak zenbat igo diren, zenbat balio duten eurotan eta lan-minututan, inflazioa etxe guztientzat berdina den, dirua zertan gastatzen den eta Espainia garestia ala merkea den Europarekin alderatuta. Inflazio orokorra eta taldekakoa [Inflazioa (KPI)](/eu/economia/ipc) orrian daude eta soldaten bilakaera [Soldatak](/eu/economia/salarios) orrian. Produktuen prezioak dituen azken hilabetea: **{subida_resumen[0]?.mes_txt}**.

<Grid cols=4>
    <KpiCard
        title="Prezioak 2019tik"
        value={subida_resumen[0]?.general_2019}
        formattedValue="+{formatNumber(subida_resumen[0]?.general_2019, 1)} %"
        period="KPI orokorra, {subida_resumen[0]?.mes_txt} 2019ko batez bestekoarekin alderatuta"
        direction="positive-down"
        source="INE / IPC"
        sparklineData={general.map(d => ({...d, y: d.indice_2019}))}
    />
    <KpiCard
        title="Gehien igo dena"
        value={subida_resumen[0]?.s_max}
        formattedValue="+{formatNumber(subida_resumen[0]?.s_max, 0)} %"
        period="{subida_resumen[0]?.p_max}, 2019ko batez bestekotik ({subida_resumen[0]?.con_dato} produktu nabarmenetatik)"
        direction="positive-down"
        source="INE / IPC por subclases"
    />
    <KpiCard
        title="Aste bateko erosketa"
        value={minutos_resumen[0]?.cesta}
        formattedValue="{formatNumber(minutos_resumen[0]?.cesta, 0)} min"
        period="lan, orduko batez besteko soldatarekin, pertsona baten elikagaietarako {minutos_resumen[0]?.anio}an ({formatNumber(minutos_resumen[0]?.cesta_inicio, 0)} min {minutos_resumen[0]?.cesta_anio_inicio}an)"
        direction="positive-down"
        source="Elaborazio propioa (INE: EPF eta ETCL)"
        sparklineData={minutos_cesta.map(d => ({...d, y: d.minutos_trabajo}))}
    />
    <KpiCard
        title="Batez besteko soldata garbia EBrekin alderatuta"
        value={neto_resumen[0]?.es_frente_ue}
        formattedValue="{formatNumber(neto_resumen[0]?.es_frente_ue, 0)} %"
        period="EB-27ko batez bestekoarena erosteko ahalmenean (PPS), batez besteko soldata duen ezkongabea, {neto_resumen[0]?.anio}"
        direction="positive-up"
        source="Eurostat (earn_nt_net)"
        sparklineData={neto_es.map(d => ({...d, y: d.frente_ue}))}
    />
</Grid>

## Zer igo da gehien 2019tik?

Produktu bakoitzaren prezioaren igoera 2019ko batez bestekotik {subida_resumen[0]?.mes_txt} arte, INEren azpiklaseko KPIaren arabera. Epe horretan KPI orokorra % {formatNumber(subida_resumen[0]?.general_2019, 1)} igo da. Gehien garestitu dena {subida_resumen[0]?.p_max} da (+% {formatNumber(subida_resumen[0]?.s_max, 1)}) eta gutxien {subida_resumen[0]?.p_min} (% {formatNumber(subida_resumen[0]?.s_min, 1)}). Zerrendako {subida_resumen[0]?.con_dato} produktuetatik {subida_resumen[0]?.mas_que_ipc} batez bestekoa baino gehiago igo dira. Olioa % {formatNumber(subida_resumen[0]?.aceite, 1)} igo da, arrautzak % {formatNumber(subida_resumen[0]?.huevos, 1)}, argindarra % {formatNumber(subida_resumen[0]?.luz, 1)}, alokairua % {formatNumber(subida_resumen[0]?.alquiler, 1)} eta jatetxeak eta tabernak % {formatNumber(subida_resumen[0]?.restaurantes, 1)}.

<BarChart
    data={subida_alimentos}
    x=producto
    y=subida_2019_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    title="Elikadura: prezioen igoera 2019ko batez bestekotik"
/>

<BarChart
    data={subida_resto}
    x=producto
    y=subida_2019_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    title="Etxebizitza, garraioa, zerbitzuak eta ondasunak: igoera 2019ko batez bestekotik"
/>

<DataTable data={subida} rows=all search=true>
    <Column id=producto title="Produktua" />
    <Column id=categoria title="Kategoria" />
    <Column id=var_anual_pct title="Azken urtea (%)" fmt=num1 />
    <Column id=subida_2021_pct title="2021etik (%)" fmt=num1 />
    <Column id=subida_2019_pct title="2019tik (%)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=ponderacion_por_mil title="Pisua saskian (‰)" fmt=num1 />
</DataTable>

<p class="text-xs text-gray-500">KPIak ez ditu prezioak eurotan ematen, kalitate berarekin produktu bakoitzaren prezioa zenbat aldatzen den baizik. «Aceite» (olioa) INEren landare-olioen azpiklasea da, eta oliba-olioak pisatzen du gehien. KPIko alokairua maizter guztiek ordaintzen dutena da, kontratu zaharrak dituztenek ere bai; kontratu berrien prezioak <a href="/eu/vivienda/alquiler">Etxebizitza</a> orrian daude. Produktuen izenak datuetatik datoz eta gaztelaniaz agertzen dira.</p>

### Produktu bakoitzaren seriea

<Dropdown name=producto data={lista_productos} value=producto title="Produktua" defaultValue="Aceite (de oliva y otros)" order="orden" />

<LineChart
    data={serie_producto}
    x=fecha
    y=indice_2019
    series=serie
    yFmt='0'
    yAxisTitle="indizea, 2019ko batez bestekoa = 100"
    startingAtZero={false}
    title="{inputs.producto.value} KPI orokorrarekin alderatuta (2019ko batez bestekoa = 100)"
/>

<BarChart
    data={serie_producto_var}
    x=fecha
    y=var_anual_pct
    yFmt='0.0"%"'
    yAxisTitle="% aurreko urteko hilabete berarekin alderatuta"
    title="{inputs.producto.value}: prezioaren urteko aldaketa"
/>

## Zenbat balio dute eurotan?

Etxeek {euros_resumen[0]?.anio}an ordaindutako batez besteko prezioa, INEren Familia Aurrekontuen Inkestaren arabera (produktu bakoitzean gastatutakoa erositako kantitatearekin zatituta). Oliba-olio litro batek batez beste {formatNumber(euros_resumen[0]?.aceite, 2)} € balio izan zuen, {euros_resumen[0]?.anio_inicio}an {formatNumber(euros_resumen[0]?.aceite_inicio, 2)} €-ren aldean, {euros_resumen[0]?.anio_base}ko eurotan; dozena bat arrautzak {formatNumber(euros_resumen[0]?.huevos, 2)} € (lehen {formatNumber(euros_resumen[0]?.huevos_inicio, 2)} €) eta kafe kilo batek {formatNumber(euros_resumen[0]?.cafe, 2)} € (lehen {formatNumber(euros_resumen[0]?.cafe_inicio, 2)} €). Taulako eta grafikoko zifrak **inflazioa kenduta** daude ({euros_resumen[0]?.anio_base}ko euroak).

<DataTable data={euros_ult} rows=all>
    <Column id=producto title="Produktua" />
    <Column id=unidad title="Unitatea" />
    <Column id=precio_eur title="Prezioa {euros_resumen[0]?.anio} (€)" fmt=num2 />
    <Column id=precio_real_inicio title="Prezioa {euros_resumen[0]?.anio_inicio} ({euros_resumen[0]?.anio_base}ko €)" fmt=num2 />
    <Column id=cambio_real_pct title="Aldaketa erreala (%)" fmt=num1 contentType=delta />
</DataTable>

<LineChart
    data={euros_serie}
    x=anio
    y=precio_eur_real
    series=serie
    xFmt='0'
    yFmt='0.00" €"'
    yAxisTitle="{euros_resumen[0]?.anio_base}ko euroak"
    title="Etxeek ordaindutako batez besteko prezio erreala"
/>

<p class="text-xs text-gray-500">EPFko balio unitarioa batez besteko prezioa da: markak, formatuak eta kalitateak nahasten ditu, eta etxeek produktu garestiagoak edo merkeagoak erosten badituzte ere aldatzen da. Erregaien, argindarraren eta gasaren prezioak <a href="/eu/economia/ipc">Inflazioa (KPI)</a> orrian daude.</p>

## Zenbat lan-minutu kostatzen da?

**Elaborazio propioa.** Orduko batez besteko soldata gordinarekin (INEren benetan lan egindako orduko soldata-kostua: {formatNumber(minutos_resumen[0]?.salario_hora, 2)} € {minutos_resumen[0]?.anio}an) gauza bakoitza ordaintzeko lan egin behar diren minutuak. Soldata eta prezioa urte berekoak direnez, zifrak inflazioa kenduta dago jada: jaisten bada, produktua eskuragarriagoa da. Pertsona baten aste bateko elikagai-erosketak {formatNumber(minutos_resumen[0]?.cesta_eur, 2)} € balio izan zuen {minutos_resumen[0]?.anio}an: {formatNumber(minutos_resumen[0]?.cesta, 0)} lan-minutu, {minutos_resumen[0]?.cesta_anio_inicio}an {formatNumber(minutos_resumen[0]?.cesta_inicio, 0)}. 50 litroko gasolina-depositu batek {formatNumber(minutos_resumen[0]?.gasolina, 0)} minutu balio ditu ({minutos_resumen[0]?.gasolina_anio_inicio}an {formatNumber(minutos_resumen[0]?.gasolina_inicio, 0)}) eta 250 kWh-ko hilabeteko argindar-fakturak {formatNumber(minutos_resumen[0]?.luz, 0)} minutu ({minutos_resumen[0]?.luz_anio_inicio}an {formatNumber(minutos_resumen[0]?.luz_inicio, 0)}). Pisu baten alokairu medianak {formatNumber(minutos_resumen[0]?.alquiler_horas, 0)} lan-ordu eskatzen zituen hilean {minutos_resumen[0]?.alquiler_anio}an, {minutos_resumen[0]?.alquiler_anio_inicio}an {formatNumber(minutos_resumen[0]?.alquiler_horas_inicio, 0)}.

<DataTable data={minutos_ult} rows=all>
    <Column id=concepto title="Zer" />
    <Column id=anio title="Urtea" fmt='0' />
    <Column id=precio_eur title="Prezioa (€)" fmt=num2 />
    <Column id=minutos_trabajo title="Lan-minutuak" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=minutos_inicio title="Minutuak lehen urtean" fmt=num0 />
    <Column id=anio_inicio title="Lehen urtea" fmt='0' />
</DataTable>

<LineChart
    data={minutos_energia}
    x=anio
    y=minutos_trabajo
    series=concepto
    xFmt='0'
    yFmt='0'
    yAxisTitle="lan-minutuak"
    title="Lan-minutuak: gasolina, argindarra eta asteko erosketa"
/>

<BarChart
    data={minutos_alimentos}
    x=anio_txt
    y=minutos_trabajo
    series=concepto
    type=grouped
    yFmt='0'
    yAxisTitle="lan-minutuak"
    title="Produktu bakoitza erosteko lan-minutuak"
/>

<BarChart
    data={alquiler_horas}
    x=anio_txt
    y=horas_trabajo
    yFmt='0'
    yAxisTitle="lan-orduak"
    title="Hilabete bateko alokairua ordaintzeko lan-orduak (pisuen mediana)"
/>

<p class="text-xs text-gray-500">Soldata: Lan Kostuaren Hiruhileko Inkestako (INE) benetan lan egindako orduko soldata-kostu osoa, lau hiruhilekoen batez bestekoa, gordina (langilearen zergen eta kotizazioen aurretik) eta aparteko ordainsariak barne. Soldata garbiarekin minutu gehiago beharko lirateke. Metodo osoa: <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/costevida.md">docs/elaboracion-propia/costevida.md</a> (gaztelaniaz).</p>

## Berdin igotzen da guztientzat? Inflazioa etxeko diru-sarreren arabera

**Elaborazio propioa.** KPIak batez besteko etxe baten saskia erabiltzen du, baina etxe bakoitzak modu desberdinean gastatzen du: diru-sarrera txikienekoek zati handiagoa ematen diete elikagaiei, argindarrari eta gasari, eta handienekoek jatetxeei, bidaiei eta autoari. Hemen KPIa berriro kalkulatzen da etxeko hileko diru-sarrera garbien tarte bakoitzaren saskiarekin (Familia Aurrekontuen Inkesta) eta KPIko azpitalde bakoitzaren prezioekin. 2019ko batez bestekotik, hilean 500 eta 999 euro artean sartzen dituzten etxeen saskiaren prezioak % {formatNumber(bolsillo_resumen[0]?.bajo_2019, 1)} igo dira eta 5.000 euro edo gehiago sartzen dituztenenak % {formatNumber(bolsillo_resumen[0]?.alto_2019, 1)}, KPI ofizialaren % {formatNumber(bolsillo_resumen[0]?.ipc_2019, 1)}aren aldean. 2022an, energia-krisiaren urtean, lehenengoen batez besteko inflazioa % {formatNumber(bolsillo_resumen[0]?.bajo_2022, 1)} izan zen eta bigarrenena % {formatNumber(bolsillo_resumen[0]?.alto_2022, 1)}. {bolsillo_resumen[0]?.mes_txt}: % {formatNumber(bolsillo_resumen[0]?.bajo_anual, 1)} eta % {formatNumber(bolsillo_resumen[0]?.alto_anual, 1)}.

<LineChart
    data={bolsillo_lineas}
    x=fecha
    y=var_anual_pct
    series=nivel_ingresos
    yFmt='0.0"%"'
    yAxisTitle="% aurreko urteko hilabete berarekin alderatuta"
    title="Inflazioa etxeko hileko diru-sarrera garbien arabera"
/>

<DataTable data={bolsillo_ult} rows=all>
    <Column id=nivel_ingresos title="Etxeko diru-sarrerak hilean" />
    <Column id=subida_2019 title="Igoera 2019tik (%)" fmt=num1 contentType=bar barColor="#fecaca" />
    <Column id=var_anual_pct title="Azken urteko inflazioa (%)" fmt=num1 />
</DataTable>

<BarChart
    data={bolsillo_2022}
    x=nivel_ingresos
    y=inflacion_2022
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="2022ko batez besteko inflazioa etxeko diru-sarreren arabera"
/>

<p class="text-xs text-gray-500">Pisuak: aurreko urteko diru-sarrera tarte bakoitzaren EPFko azpitaldekako gastua, jabetzako etxebizitzen alokairu egotzia kenduta (KPIak ere ez du sartzen). Abenduero kateatutako indizea, KPIa bezala. Diru-sarrerak etxekoak dira, ez pertsonakoak: tarte baxuetan pertsona bakarreko eta pentsiodunen etxe asko daude. «Todos los hogares» (etxe guztiak) saskiak KPIa EPFko saskiarekin errepikatzen du; KPI ofizialarekiko aldea INEk Kontabilitate Nazionalarekin eta xehetasun handiagoz haztatzen duelako da.</p>

## Zertan gastatzen dute etxeek?

Familia Aurrekontuen Inkestaren arabera, pertsona bakoitzeko batez besteko gastua {formatNumber(gasto_ult[0]?.persona, 0)} € izan zen {gasto_ult[0]?.anio}an, 2019an {formatNumber(gasto_ult[0]?.persona_2019, 0)} €, {gasto_ult[0]?.anio_base}ko eurotan (inflazioa kenduta). Inkestak metodoa aldatu zuen 2016an eta bi serieak ezin dira lotu: 2016ko oinarriak gastu gehiago neurtzen du (batez ere etxebizitzan).

<LineChart
    data={gasto_serie}
    x=anio
    y=gasto_persona_eur_real
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="{gasto_ult[0]?.anio_base}ko euroak pertsonako eta urteko"
    title="Pertsonako batez besteko gastua, inflazioa kenduta"
/>

<DataTable data={grupos_cambio} rows=all>
    <Column id=grupo_corto title="Taldea" />
    <Column id=peso_pct title="Gastuaren pisua (%)" fmt=num1 />
    <Column id=ultimo title="Gastua pertsonako {gasto_ult[0]?.anio} ({gasto_ult[0]?.anio_base}ko €)" fmt=num0 />
    <Column id=en_2019 title="2019an ({gasto_ult[0]?.anio_base}ko €)" fmt=num0 />
    <Column id=diferencia title="Aldea (€)" fmt=num0 contentType=delta />
</DataTable>

### Gehien eta gutxien gastatzen duten etxeak

Etxeen bosten bakoitzaren gastuaren banaketa, gastu gutxienetik gehienera ordenatuta. Gutxien gastatzen duen % 20ak bere gastuaren % {formatNumber(estructura_resumen[0]?.q1_alim, 1)} ematen die elikagaiei eta edariei, eta gehien gastatzen duen % 20ak % {formatNumber(estructura_resumen[0]?.q5_alim, 1)}; etxebizitzari, urari eta energiari, % {formatNumber(estructura_resumen[0]?.q1_viv, 1)} eta % {formatNumber(estructura_resumen[0]?.q5_viv, 1)}; jatetxeei eta hotelei, % {formatNumber(estructura_resumen[0]?.q1_rest, 1)} eta % {formatNumber(estructura_resumen[0]?.q5_rest, 1)}.

<BarChart
    data={estructura}
    x=quintil
    y=peso
    series=grupo_corto
    type=stacked100
    swapXY=true
    sort=false
    title="Zertan gastatzen duten etxeek, gastu-kintilen arabera"
/>

<p class="text-xs text-gray-500">Etxebizitzak alokairu egotzia barne hartzen du: jabeek beren etxea alokatuko balute ordainduko luketena, EPFk gastutzat hartzen duena ordaintzen ez bada ere. Taldeen izenak datuetatik datoz eta gaztelaniaz agertzen dira.</p>

### Autonomia-erkidegoka

Pertsonako batez besteko gastua {ccaa[0]?.anio}an, {ccaa[0]?.anio_base}ko eurotan. Handiena {ccaa_resumen[0]?.cmax} erkidegokoa da ({formatNumber(ccaa_resumen[0]?.gmax, 0)} €) eta txikiena {ccaa_resumen[0]?.cmin}koa ({formatNumber(ccaa_resumen[0]?.gmin, 0)} €), Espainiako batez bestekoa {formatNumber(ccaa_resumen[0]?.espana, 0)} € izanik. Gehiago gastatzea ez da beti hobeto bizitzea: prezioak, batez ere etxebizitzarenak, desberdinak dira erkidego bakoitzean.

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
        {id: 'gasto_persona', title: 'Gastua pertsonako (€)', fmt: 'num0'},
        {id: 'peso_alimentos', title: 'Elikagaien pisua', fmt: 'pct1'},
        {id: 'peso_vivienda', title: 'Etxebizitzaren eta energiaren pisua', fmt: 'pct1'}
    ]}
/>

<DataTable data={ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=gasto_persona title="Gastua pertsonako (€)" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=gasto_hogar title="Gastua etxeko (€)" fmt=num0 />
    <Column id=peso_alimentos title="Elikagaiak eta edariak" fmt=pct1 />
    <Column id=peso_vivienda title="Etxebizitza eta energia" fmt=pct1 />
</DataTable>

## Espainia garestia ala merkea da Europarekin alderatuta?

Eurostaten prezio-mailaren indizeak saski berak herrialde bakoitzean zenbat balio duen alderatzen du, EB-27ko batez bestekoa = 100 hartuta. {pli_resumen[0]?.anio}an, Espainiako etxeen kontsumoak Europako batez bestekoaren % {formatNumber(pli_resumen[0]?.total, 1)} balio zuen: elikagaiek % {formatNumber(pli_resumen[0]?.alimentos, 1)}, jatetxeek eta hotelek % {formatNumber(pli_resumen[0]?.restaurantes, 1)} eta argindarrak eta gasak % {formatNumber(pli_resumen[0]?.energia, 1)}. Erlatiboki garestiena {pli_resumen[0]?.cat_max} da ({formatNumber(pli_resumen[0]?.pli_max, 1)}) eta merkeena {pli_resumen[0]?.cat_min} ({formatNumber(pli_resumen[0]?.pli_min, 1)}).

<BarChart
    data={pli_es}
    x=categoria
    y=nivel_precios
    swapXY=true
    sort=false
    yFmt='0'
    title="Prezio-maila Espainian taldeka, {pli_resumen[0]?.anio} (EB-27 = 100)"
/>

<MapaMundo data={pli_mapa} vista="europa" decimales={0} unidad="EB-27 = 100" sentido="neutro" title="Etxeen kontsumoaren prezio-maila, {pli_resumen[0]?.anio} (EB-27 = 100)" height={520} />

<LineChart
    data={pli_serie}
    x=anio
    y=nivel_precios
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="EB-27 = 100"
    startingAtZero={false}
    title="Etxeen kontsumoaren prezio-maila (EB-27 = 100)"
/>

<LineChart
    data={pli_alimentos_serie}
    x=anio
    y=nivel_precios
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="EB-27 = 100"
    startingAtZero={false}
    title="Elikagaien eta alkoholik gabeko edarien prezio-maila (EB-27 = 100)"
/>

<DataTable data={pli_paises} rows=all search=true>
    <Column id=pais title="Herrialdea" />
    <Column id=consumo title="Etxeen kontsumoa" fmt=num1 contentType=bar barColor="#fde68a" />
    <Column id=alimentos title="Elikagaiak" fmt=num1 />
    <Column id=restaurantes title="Jatetxeak eta hotelak" fmt=num1 />
</DataTable>

## Zenbat erosten du soldata batek Europan?

Herrialdeen arteko soldatak alderatzeko kontuan hartu behar da prezioak ez direla berdinak: Eurostatek erosteko ahalmenaren estandarrean (PPS) adierazten ditu, herrialde guztietan gauza bera erosten duen moneta fikzio batean. {neto_resumen[0]?.anio}an, batez besteko soldata zuen seme-alabarik gabeko ezkongabe batek {formatNumber(neto_resumen[0]?.es, 0)} PPS garbi kobratzen zituen urtean Espainian, EBko batez bestekoaren % {formatNumber(neto_resumen[0]?.es_frente_ue, 0)} ({formatNumber(neto_resumen[0]?.ue, 0)} PPS): {neto_resumen[0]?.puesto}. postua datuak dituzten {neto_resumen[0]?.paises} herrialdeen artean. Espainiako gutxieneko soldata {formatNumber(smi_ult[0]?.smi_es, 0)} PPS da hilean {smi_ult[0]?.anio_smi}an (Alemania {formatNumber(smi_ult[0]?.smi_de, 0)}, Frantzia {formatNumber(smi_ult[0]?.smi_fr, 0)}, Portugal {formatNumber(smi_ult[0]?.smi_pt, 0)}). Pertsonako errenta mediana, lan egiten ez dutenak barne, {formatNumber(smi_ult[0]?.renta_es, 0)} PPS izan zen {smi_ult[0]?.anio_renta}an, EBn {formatNumber(smi_ult[0]?.renta_ue, 0)}.

<BarChart
    data={neto_ultimo}
    x=pais
    y=salario_neto_pps
    swapXY=true
    sort=false
    yFmt='#,##0'
    title="Batez besteko soldata duen ezkongabe baten urteko soldata garbia, PPStan ({neto_resumen[0]?.anio})"
/>

<LineChart
    data={neto_serie}
    x=anio
    y=salario_neto_pps
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="PPS urtean"
    title="Soldata garbia batez besteko soldatarekin, erosteko ahalmenean"
/>

<LineChart
    data={smi_renta}
    x=anio
    y=pps_mes
    series=serie
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="PPS hilean"
    title="Gutxieneko soldata eta errenta mediana erosteko ahalmenean"
/>

<p class="text-xs text-gray-500">Soldata garbia: gordina ken PFEZa eta langilearen kotizazioak, ELGAren eta Europako Batzordearen zerga eta prestazioen ereduaren arabera. Errenta mediana Bizi Baldintzen Inkestako errenta erabilgarri baliokidea da (ilc_di03). Europako adierazle gehiago <a href="/eu/varios/espana-en-europa">Espainia Europan</a> orrian.</p>

---

**Iturriak:** INE, Kontsumo Prezioen Indizea 2025 oinarria: [azpiklaseen indizeak (76128)](https://www.ine.es/jaxiT3/Tabla.htm?t=76128), [azpiklaseen haztapenak (76159)](https://www.ine.es/jaxiT3/Tabla.htm?t=76159) eta [azpitaldeen indizeak (76126)](https://www.ine.es/jaxiT3/Tabla.htm?t=76126). INE, Familia Aurrekontuen Inkesta: [gastua kintilka (73828)](https://www.ine.es/jaxiT3/Tabla.htm?t=73828), [erkidegoka (73991)](https://www.ine.es/jaxiT3/Tabla.htm?t=73991), [diru-sarrera mailaren eta azpitaldeen arabera (73823)](https://www.ine.es/jaxiT3/Tabla.htm?t=73823), [kantitateak eta balio unitarioak (73844)](https://www.ine.es/jaxiT3/Tabla.htm?t=73844) eta [2006 oinarria (10627)](https://www.ine.es/jaxiT3/Tabla.htm?t=10627). INE, [Lan Kostuaren Hiruhileko Inkesta, orduko soldata-kostua (6040)](https://www.ine.es/jaxiT3/Tabla.htm?t=6040). INE, Alokairuko Etxebizitzen Estatistika (alokairu mediana). [Europako Batzordea, Weekly Oil Bulletin](https://energy.ec.europa.eu/data-and-analysis/weekly-oil-bulletin_en). Eurostat: [etxeetako argindarraren prezioa (nrg_pc_204)](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204/default/table), [prezio-mailaren indizeak (prc_ppp_ind)](https://ec.europa.eu/eurostat/databrowser/view/prc_ppp_ind/default/table), [soldata garbia (earn_nt_net)](https://ec.europa.eu/eurostat/databrowser/view/earn_nt_net/default/table), [gutxieneko soldata (earn_mw_cur)](https://ec.europa.eu/eurostat/databrowser/view/earn_mw_cur/default/table) eta [errenta mediana (ilc_di03)](https://ec.europa.eu/eurostat/databrowser/view/ilc_di03/default/table). Lan-minutuak eta diru-sarrera mailaren araberako inflazioa iturri horietatik abiatutako elaborazio propioa dira. Euro konstanteak INEren KPI orokorrarekin.
