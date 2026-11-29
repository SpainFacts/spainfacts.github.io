---
title: "Young people: the generation gap"
description: "What separates young and old in Spain compared with the EU: age of leaving home, unemployment and temporary contracts by age, real wages by age, income and poverty, housing, public spending by age, emigration, electoral weight and a generation gap index."
i18n_origen: 7b64836600fd
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql emancipacion
SELECT
    cod_pais,
    pais,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    edad_emancipacion_anios,
    viven_padres_18_34_pct,
    viven_padres_25_29_pct
FROM mother.jovenes_emancipacion
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, cod_pais
```

```sql emancipacion_es
SELECT * FROM ${emancipacion} WHERE cod_pais = 'ES' AND edad_emancipacion_anios IS NOT NULL ORDER BY anio
```

```sql emancipacion_padres_es
SELECT * FROM ${emancipacion} WHERE cod_pais = 'ES' AND viven_padres_25_29_pct IS NOT NULL ORDER BY anio
```

```sql emancipacion_ult
SELECT
    e.anio,
    e.edad_emancipacion_anios AS es_edad,
    u.edad_emancipacion_anios AS ue_edad,
    p.edad_emancipacion_anios AS es_edad_2008,
    (SELECT count(*) + 1 FROM mother.jovenes_emancipacion g JOIN mother.paises_iso i ON i.cod_pais = g.cod_pais AND i.es_ue
        WHERE g.anio = e.anio AND g.edad_emancipacion_anios > e.edad_emancipacion_anios) AS puesto,
    (SELECT count(*) FROM mother.jovenes_emancipacion g JOIN mother.paises_iso i ON i.cod_pais = g.cod_pais AND i.es_ue
        WHERE g.anio = e.anio AND g.edad_emancipacion_anios IS NOT NULL) AS paises
FROM ${emancipacion_es} e
LEFT JOIN ${emancipacion} u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020'
LEFT JOIN ${emancipacion_es} p ON p.anio = 2008
ORDER BY e.anio DESC
LIMIT 1
```

```sql padres_ult
SELECT
    e.anio,
    e.viven_padres_25_29_pct AS es_25_29,
    u.viven_padres_25_29_pct AS ue_25_29,
    e.viven_padres_18_34_pct AS es_18_34,
    u.viven_padres_18_34_pct AS ue_18_34,
    p.viven_padres_25_29_pct AS es_25_29_2008
FROM ${emancipacion_padres_es} e
LEFT JOIN ${emancipacion} u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020'
LEFT JOIN ${emancipacion_padres_es} p ON p.anio = 2008
ORDER BY e.anio DESC
LIMIT 1
```

```sql padres_paises
SELECT
    pais,
    viven_padres_25_29_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM mother.jovenes_emancipacion
WHERE anio = (SELECT max(anio) FROM ${emancipacion_padres_es})
  AND viven_padres_25_29_pct IS NOT NULL
ORDER BY viven_padres_25_29_pct DESC
```

```sql indicadores
SELECT
    cod_pais,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    indicador,
    cod_edad,
    grupo_edad,
    edad_orden,
    valor_pct
FROM mother.jovenes_indicadores_ue
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, edad_orden
```

```sql paro_es
SELECT anio, anio_txt, grupo_edad, edad_orden, valor_pct
FROM ${indicadores}
WHERE cod_pais = 'ES' AND indicador = 'paro' AND cod_edad IN ('Y15-24', 'Y15-29', 'Y15-74', 'Y55-74')
ORDER BY anio, edad_orden
```

```sql paro_es_menor25
SELECT * FROM ${paro_es} WHERE grupo_edad = '15 a 24 años' ORDER BY anio
```

```sql paro_ult
SELECT
    e.anio,
    e.valor_pct AS es_15_24,
    u.valor_pct AS ue_15_24,
    t.valor_pct AS es_total,
    j.valor_pct AS es_15_29,
    m.valor_pct AS es_max,
    m.anio AS anio_max
FROM ${indicadores} e
LEFT JOIN ${indicadores} u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020' AND u.indicador = 'paro' AND u.cod_edad = 'Y15-24'
LEFT JOIN ${indicadores} t ON t.anio = e.anio AND t.cod_pais = 'ES' AND t.indicador = 'paro' AND t.cod_edad = 'Y15-74'
LEFT JOIN ${indicadores} j ON j.anio = e.anio AND j.cod_pais = 'ES' AND j.indicador = 'paro' AND j.cod_edad = 'Y15-29'
CROSS JOIN (SELECT anio, valor_pct FROM ${indicadores} WHERE cod_pais = 'ES' AND indicador = 'paro' AND cod_edad = 'Y15-24' ORDER BY valor_pct DESC LIMIT 1) m
WHERE e.cod_pais = 'ES' AND e.indicador = 'paro' AND e.cod_edad = 'Y15-24'
ORDER BY e.anio DESC
LIMIT 1
```

```sql paro_paises
SELECT
    territorio,
    valor_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE 'Otros países' END AS grupo
FROM ${indicadores}
WHERE indicador = 'paro' AND cod_edad = 'Y15-24' AND anio = (SELECT max(anio) FROM ${paro_es})
ORDER BY valor_pct DESC
```

```sql temporalidad
SELECT anio, anio_txt, territorio || ', ' || grupo_edad AS serie, valor_pct
FROM ${indicadores}
WHERE indicador = 'temporalidad' AND cod_pais IN ('ES', 'EU27_2020') AND cod_edad IN ('Y15-29', 'Y25-54')
ORDER BY anio, serie
```

```sql empleo_tabla
SELECT
    i.indicador_nombre AS indicador,
    i.grupo_edad AS jovenes,
    e.valor_pct AS espana_jovenes,
    ue.valor_pct AS ue_jovenes,
    r.grupo_edad AS referencia,
    er.valor_pct AS espana_referencia,
    uer.valor_pct AS ue_referencia,
    e.anio AS anio
FROM (VALUES
    ('paro', 'Y15-24', 'Y25-54', 1),
    ('temporalidad', 'Y15-29', 'Y25-54', 2),
    ('parcialidad_involuntaria', 'Y15-29', 'Y25-49', 3),
    ('sobrecualificacion', 'Y25-34', 'Y35-64', 4)
) AS k(indicador, joven, ref, orden)
JOIN (SELECT DISTINCT indicador, indicador_nombre, cod_edad, grupo_edad FROM mother.jovenes_indicadores_ue) i
    ON i.indicador = k.indicador AND i.cod_edad = k.joven
JOIN (SELECT DISTINCT indicador, cod_edad, grupo_edad FROM mother.jovenes_indicadores_ue) r
    ON r.indicador = k.indicador AND r.cod_edad = k.ref
JOIN mother.jovenes_indicadores_ue e
    ON e.cod_pais = 'ES' AND e.indicador = k.indicador AND e.cod_edad = k.joven
   AND e.anio = (SELECT max(anio) FROM mother.jovenes_indicadores_ue x WHERE x.cod_pais = 'ES' AND x.indicador = k.indicador)
LEFT JOIN mother.jovenes_indicadores_ue ue ON ue.cod_pais = 'EU27_2020' AND ue.indicador = k.indicador AND ue.cod_edad = k.joven AND ue.anio = e.anio
LEFT JOIN mother.jovenes_indicadores_ue er ON er.cod_pais = 'ES' AND er.indicador = k.indicador AND er.cod_edad = k.ref AND er.anio = e.anio
LEFT JOIN mother.jovenes_indicadores_ue uer ON uer.cod_pais = 'EU27_2020' AND uer.indicador = k.indicador AND uer.cod_edad = k.ref AND uer.anio = e.anio
ORDER BY k.orden
```

```sql salarios
SELECT
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    grupo_edad,
    edad_orden,
    salario_medio_eur,
    salario_medio_eur_real,
    CAST(anio_base AS INTEGER) AS anio_base,
    salario_relativo_total_pct,
    salario_relativo_50_54_pct,
    indice_real_2008,
    baja_fiabilidad
FROM mother.jovenes_salarios_edad
WHERE sexo = 'Ambos sexos'
ORDER BY anio, edad_orden
```

```sql salarios_series
SELECT anio_txt, grupo_edad, edad_orden, salario_medio_eur_real
FROM ${salarios}
WHERE edad_orden IN (0, 20, 25, 35, 50)
ORDER BY anio_txt, edad_orden
```

```sql salarios_25_29
SELECT *, CAST(anio - 27 AS INTEGER) AS nacidos_hacia
FROM ${salarios}
WHERE edad_orden = 25
ORDER BY anio
```

```sql salarios_indices
SELECT anio_txt, grupo_edad, edad_orden, indice_real_2008
FROM ${salarios}
WHERE edad_orden IN (0, 20, 25, 50) AND indice_real_2008 IS NOT NULL
ORDER BY anio_txt, edad_orden
```

```sql salarios_ult
SELECT
    u.anio,
    u.anio_base,
    u.salario_medio_eur_real AS real_ult,
    u.salario_medio_eur AS nominal_ult,
    u.indice_real_2008 AS indice_ult,
    u.salario_relativo_50_54_pct AS rel_ult,
    p.salario_medio_eur_real AS real_2008,
    p.salario_relativo_50_54_pct AS rel_2008,
    m.anio AS anio_min,
    m.indice_real_2008 AS indice_min,
    t.indice_real_2008 AS indice_total_ult
FROM ${salarios_25_29} u
LEFT JOIN ${salarios_25_29} p ON p.anio = 2008
LEFT JOIN ${salarios} t ON t.anio = u.anio AND t.edad_orden = 0
CROSS JOIN (SELECT anio, indice_real_2008 FROM ${salarios_25_29} ORDER BY indice_real_2008 LIMIT 1) m
ORDER BY u.anio DESC
LIMIT 1
```

```sql renta_es
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    grupo_edad,
    edad_orden,
    renta_relativa_pct,
    renta_mediana_eur_real
FROM mother.jovenes_renta_ue
WHERE cod_pais = 'ES' AND cod_edad IN ('Y18-24', 'Y25-49', 'Y50-64', 'Y_GE65') AND anio >= 2004
ORDER BY anio, edad_orden
```

```sql renta_ult
SELECT
    max(CASE WHEN cod_edad = 'Y18-24' AND anio = a.ult THEN renta_relativa_pct END) AS joven_ult,
    max(CASE WHEN cod_edad = 'Y_GE65' AND anio = a.ult THEN renta_relativa_pct END) AS mayor_ult,
    max(CASE WHEN cod_edad = 'Y18-24' AND anio = 2008 THEN renta_relativa_pct END) AS joven_2008,
    max(CASE WHEN cod_edad = 'Y_GE65' AND anio = 2008 THEN renta_relativa_pct END) AS mayor_2008,
    max(CASE WHEN cod_edad = 'Y18-24' AND anio = a.ult THEN renta_mediana_eur_real END) AS joven_eur,
    max(CASE WHEN cod_edad = 'Y_GE65' AND anio = a.ult THEN renta_mediana_eur_real END) AS mayor_eur,
    max(CAST(anio_base AS INTEGER)) AS anio_base,
    max(a.ult) AS anio
FROM mother.jovenes_renta_ue
CROSS JOIN (SELECT max(anio) AS ult FROM mother.jovenes_renta_ue WHERE cod_pais = 'ES') a
WHERE cod_pais = 'ES'
```

```sql pobreza
SELECT anio_txt, territorio || ', ' || grupo_edad AS serie, valor_pct
FROM ${indicadores}
WHERE indicador = 'riesgo_pobreza' AND cod_pais IN ('ES', 'EU27_2020') AND cod_edad IN ('Y16-29', 'Y_GE65') AND anio >= 2004
ORDER BY anio, serie
```

```sql pobreza_ult
SELECT
    e.anio,
    e.valor_pct AS es_joven,
    m.valor_pct AS es_mayor,
    u.valor_pct AS ue_joven,
    um.valor_pct AS ue_mayor,
    j8.valor_pct AS es_joven_2008,
    m8.valor_pct AS es_mayor_2008
FROM ${indicadores} e
LEFT JOIN ${indicadores} m ON m.anio = e.anio AND m.cod_pais = 'ES' AND m.indicador = 'riesgo_pobreza' AND m.cod_edad = 'Y_GE65'
LEFT JOIN ${indicadores} u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020' AND u.indicador = 'riesgo_pobreza' AND u.cod_edad = 'Y16-29'
LEFT JOIN ${indicadores} um ON um.anio = e.anio AND um.cod_pais = 'EU27_2020' AND um.indicador = 'riesgo_pobreza' AND um.cod_edad = 'Y_GE65'
LEFT JOIN ${indicadores} j8 ON j8.anio = 2008 AND j8.cod_pais = 'ES' AND j8.indicador = 'riesgo_pobreza' AND j8.cod_edad = 'Y16-29'
LEFT JOIN ${indicadores} m8 ON m8.anio = 2008 AND m8.cod_pais = 'ES' AND m8.indicador = 'riesgo_pobreza' AND m8.cod_edad = 'Y_GE65'
WHERE e.cod_pais = 'ES' AND e.indicador = 'riesgo_pobreza' AND e.cod_edad = 'Y16-29'
ORDER BY e.anio DESC
LIMIT 1
```

```sql tenencia_ult
SELECT
    grupo_edad,
    edad_orden,
    regimen,
    regimen_orden,
    hogares_pct AS hogares
FROM mother.jovenes_tenencia_edad
WHERE anio = (SELECT max(anio) FROM mother.jovenes_tenencia_edad) AND es_desglose
ORDER BY edad_orden, regimen_orden
```

```sql propiedad
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    CAST(anio AS INTEGER) AS anio,
    grupo_edad,
    edad_orden,
    hogares_pct
FROM mother.jovenes_tenencia_edad
WHERE regimen = 'Propiedad'
ORDER BY anio, edad_orden
```

```sql propiedad_ult
SELECT
    u.anio,
    u.hogares_pct AS joven_ult,
    p.hogares_pct AS joven_hace15,
    p.anio AS anio_hace15,
    m.hogares_pct AS mayor_ult,
    a.hogares_pct AS alquiler_joven
FROM ${propiedad} u
LEFT JOIN ${propiedad} p ON p.edad_orden = 16 AND p.anio = u.anio - 15
LEFT JOIN ${propiedad} m ON m.edad_orden = 65 AND m.anio = u.anio
LEFT JOIN mother.jovenes_tenencia_edad a ON a.anio = u.anio AND a.edad_orden = 16 AND a.regimen = 'Alquiler a precio de mercado'
WHERE u.edad_orden = 16
ORDER BY u.anio DESC
LIMIT 1
```

```sql sobrecarga
SELECT anio_txt, territorio || ', ' || grupo_edad AS serie, valor_pct
FROM ${indicadores}
WHERE indicador = 'sobrecarga_vivienda' AND cod_pais IN ('ES', 'EU27_2020') AND cod_edad IN ('Y15-29', 'Y_GE65') AND anio >= 2004
ORDER BY anio, serie
```

```sql gasto
SELECT
    cod_pais,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    vejez_pib_pct,
    supervivientes_pib_pct,
    educacion_pib_pct,
    familia_pib_pct,
    vivienda_pib_pct,
    gasto_mayores_eur_hab_real,
    gasto_jovenes_eur_hab_real,
    gasto_mayores_jovenes_ratio,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.jovenes_gasto_edad_ue
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, cod_pais
```

```sql gasto_ult_anio
SELECT max(anio) AS anio FROM ${gasto} WHERE cod_pais = 'ES' AND gasto_mayores_jovenes_ratio IS NOT NULL
```

```sql gasto_funciones
SELECT g.territorio, f.funcion, f.orden,
    CASE f.funcion
        WHEN 'Vejez' THEN g.vejez_pib_pct
        WHEN 'Supervivientes' THEN g.supervivientes_pib_pct
        WHEN 'Educación' THEN g.educacion_pib_pct
        WHEN 'Familia e hijos' THEN g.familia_pib_pct
        WHEN 'Vivienda' THEN g.vivienda_pib_pct
    END AS pib
FROM ${gasto} g
CROSS JOIN (VALUES ('Vejez', 1), ('Supervivientes', 2), ('Educación', 3), ('Familia e hijos', 4), ('Vivienda', 5)) AS f(funcion, orden)
WHERE g.anio = (SELECT anio FROM ${gasto_ult_anio})
ORDER BY f.orden, g.territorio
```

```sql gasto_ratio
SELECT anio_txt, territorio, gasto_mayores_jovenes_ratio
FROM ${gasto}
WHERE gasto_mayores_jovenes_ratio IS NOT NULL AND anio >= 2000
ORDER BY anio, territorio
```

```sql gasto_es_ult
SELECT
    e.*,
    u.gasto_mayores_jovenes_ratio AS ue_ratio,
    u.vejez_pib_pct AS ue_vejez,
    e.educacion_pib_pct + e.familia_pib_pct + e.vivienda_pib_pct AS es_jovenes_pib,
    u.educacion_pib_pct + u.familia_pib_pct + u.vivienda_pib_pct AS ue_jovenes_pib
FROM ${gasto} e
LEFT JOIN ${gasto} u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020'
WHERE e.cod_pais = 'ES' AND e.anio = (SELECT anio FROM ${gasto_ult_anio})
```

```sql migra_es
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    CAST(anio AS INTEGER) AS anio,
    grupo_edad,
    edad_orden,
    emigraciones,
    emigraciones_por_1000_hab,
    saldo_por_1000_hab
FROM mother.jovenes_migraciones
WHERE cod_pais = 'ES' AND nacionalidad = 'Nacionales' AND edad_orden IN (20, 25, 30, 45, 65)
ORDER BY anio, edad_orden
```

```sql migra_ult
SELECT
    max(anio) AS anio,
    sum(CASE WHEN edad_orden IN (20, 25, 30) THEN emigraciones END) AS emig_20_34,
    max(CASE WHEN edad_orden = 25 THEN emigraciones_por_1000_hab END) AS tasa_25_29
FROM mother.jovenes_migraciones
WHERE cod_pais = 'ES' AND nacionalidad = 'Nacionales'
  AND anio = (SELECT max(anio) FROM mother.jovenes_migraciones WHERE cod_pais = 'ES')
```

```sql migra_paises
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    pais,
    emigraciones_por_1000_hab
FROM mother.jovenes_migraciones
WHERE nacionalidad = 'Nacionales' AND edad_orden = 25 AND emigraciones_por_1000_hab IS NOT NULL AND anio >= 2008
ORDER BY anio, pais
```

```sql electoral
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    CAST(anio AS INTEGER) AS anio,
    serie,
    grupo_edad,
    edad_orden,
    serie || ', ' || grupo_edad AS linea,
    cuota_pct
FROM mother.jovenes_peso_electoral
WHERE edad_orden IN (1, 4)
ORDER BY anio, linea
```

```sql electoral_ult
SELECT
    (SELECT max(anio) FROM ${electoral} WHERE serie = 'Españoles') AS anio,
    (SELECT cuota_pct FROM ${electoral} WHERE serie = 'Españoles' AND edad_orden = 1 ORDER BY anio DESC LIMIT 1) AS jov_ult,
    (SELECT cuota_pct FROM ${electoral} WHERE serie = 'Españoles' AND edad_orden = 4 ORDER BY anio DESC LIMIT 1) AS may_ult,
    (SELECT min(anio) FROM ${electoral} WHERE serie = 'Españoles') AS anio_ini,
    (SELECT cuota_pct FROM ${electoral} WHERE serie = 'Españoles' AND edad_orden = 1 ORDER BY anio LIMIT 1) AS jov_ini,
    (SELECT cuota_pct FROM ${electoral} WHERE serie = 'Españoles' AND edad_orden = 4 ORDER BY anio LIMIT 1) AS may_ini,
    (SELECT cuota_pct FROM ${electoral} WHERE serie = 'Residentes (proyección)' AND edad_orden = 4 AND anio = 2050) AS may_2050,
    (SELECT cuota_pct FROM ${electoral} WHERE serie = 'Residentes (proyección)' AND edad_orden = 1 AND anio = 2050) AS jov_2050
```

```sql brecha
SELECT
    cod_pais,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    componente,
    componente_nombre,
    grupo_jovenes,
    valor_jovenes,
    valor_mayores,
    ventaja_mayores
FROM mother.jovenes_brecha_generacional
ORDER BY anio, cod_pais
```

```sql brecha_indice
SELECT anio_txt, territorio, ventaja_mayores
FROM ${brecha}
WHERE componente = 'indice' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, territorio
```

```sql brecha_es
SELECT * FROM ${brecha} WHERE componente = 'indice' AND cod_pais = 'ES' ORDER BY anio
```

```sql brecha_ult
SELECT
    e.anio,
    e.ventaja_mayores AS es,
    u.ventaja_mayores AS ue,
    p.ventaja_mayores AS es_2008,
    mx.anio AS anio_max,
    mx.ventaja_mayores AS es_max,
    (SELECT count(*) + 1 FROM ${brecha} b WHERE b.componente = 'indice' AND b.anio = e.anio AND b.cod_pais <> 'EU27_2020' AND b.ventaja_mayores > e.ventaja_mayores) AS puesto,
    (SELECT count(*) FROM ${brecha} b WHERE b.componente = 'indice' AND b.anio = e.anio AND b.cod_pais <> 'EU27_2020') AS paises
FROM ${brecha_es} e
LEFT JOIN ${brecha} u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020' AND u.componente = 'indice'
LEFT JOIN ${brecha_es} p ON p.anio = 2008
CROSS JOIN (SELECT anio, ventaja_mayores FROM ${brecha_es} ORDER BY ventaja_mayores DESC LIMIT 1) mx
ORDER BY e.anio DESC
LIMIT 1
```

```sql brecha_paises
SELECT
    territorio,
    ventaja_mayores,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM ${brecha}
WHERE componente = 'indice' AND anio = (SELECT anio FROM ${brecha_ult})
ORDER BY ventaja_mayores DESC
```

```sql brecha_componentes
SELECT
    e.componente_nombre AS componente,
    e.grupo_jovenes,
    e.valor_jovenes,
    e.valor_mayores,
    e.ventaja_mayores AS espana,
    u.ventaja_mayores AS media_ue,
    p.ventaja_mayores AS espana_2008
FROM ${brecha} e
LEFT JOIN ${brecha} u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.componente = e.componente
LEFT JOIN ${brecha} p ON p.cod_pais = 'ES' AND p.anio = 2008 AND p.componente = e.componente
WHERE e.cod_pais = 'ES' AND e.anio = (SELECT anio FROM ${brecha_ult}) AND e.componente <> 'indice'
ORDER BY CASE e.componente WHEN 'renta_mediana' THEN 1 WHEN 'riesgo_pobreza' THEN 2 WHEN 'sobrecarga_vivienda' THEN 3 WHEN 'gasto_publico' THEN 4 ELSE 5 END
```

# 🧑‍🎓 Young people: the generation gap

What separates young people from older people in Spain today and how it has changed since the 2008 crisis: when they leave home, how much unemployment and temporary work they face, how much they earn, how much income they have, whether they can buy a home, how much public spending goes to each age, how many emigrate and how much they weigh at the ballot box. Each figure is compared with the EU average and with Germany, France, Italy and Portugal. Euro amounts are **adjusted for inflation**. At the end, a **generation gap index** compiled by SpainFacts sums up in one figure how much better off people aged 65 and over are than young people.

<Grid cols=4>
    <KpiCard
        title="Average age of leaving home"
        value={emancipacion_ult[0]?.es_edad}
        formattedValue="{formatNumber(emancipacion_ult[0]?.es_edad, 1)} years"
        period="{emancipacion_ult[0]?.anio} · EU-27 average: {formatNumber(emancipacion_ult[0]?.ue_edad, 1)} years"
        direction="positive-down"
        source="Eurostat"
        sparklineData={emancipacion_es.map(d => ({...d, y: d.edad_emancipacion_anios}))}
    />
    <KpiCard
        title="Unemployment among under-25s"
        value={paro_ult[0]?.es_15_24}
        formattedValue="{formatNumber(paro_ult[0]?.es_15_24, 1)}%"
        period="{paro_ult[0]?.anio} · aged 15 to 24 · EU-27 average: {formatNumber(paro_ult[0]?.ue_15_24, 1)}%"
        direction="positive-down"
        source="Eurostat (LFS)"
        sparklineData={paro_es_menor25.map(d => ({...d, y: d.valor_pct}))}
    />
    <KpiCard
        title="Real wage at age 25-29"
        value={salarios_ult[0]?.indice_ult}
        formattedValue="{formatNumber(salarios_ult[0]?.indice_ult, 1)}"
        period="{salarios_ult[0]?.anio}, index 2008 = 100 · {formatNumber(salarios_ult[0]?.real_ult, 0)} € a year in {salarios_ult[0]?.anio_base} euros"
        direction="positive-up"
        source="INE (SpainFacts calculation)"
        sparklineData={salarios_25_29.map(d => ({...d, y: d.indice_real_2008}))}
    />
    <KpiCard
        title="Generation gap index"
        value={brecha_ult[0]?.es}
        formattedValue="{formatNumber(brecha_ult[0]?.es, 2)}"
        period="{brecha_ult[0]?.anio} · 1 = equality · EU-27 average: {formatNumber(brecha_ult[0]?.ue, 2)}"
        direction="positive-down"
        source="SpainFacts calculation (Eurostat)"
        sparklineData={brecha_es.map(d => ({...d, y: d.ventaja_mayores}))}
    />
</Grid>

## At what age do they leave home?

In {emancipacion_ult[0]?.anio} young Spaniards left their parents' home at an average age of **{formatNumber(emancipacion_ult[0]?.es_edad, 1)}**, compared with {formatNumber(emancipacion_ult[0]?.ue_edad, 1)} on average in the EU-27; in 2008 they left at {formatNumber(emancipacion_ult[0]?.es_edad_2008, 1)}. Spain ranks number {emancipacion_ult[0]?.puesto} of {emancipacion_ult[0]?.paises} EU countries for the latest age of leaving home. It is an age estimated by Eurostat from the Labour Force Survey: the age at which half of young people no longer live with their parents.

<LineChart
    data={emancipacion}
    x=anio_txt
    y=edad_emancipacion_anios
    series=territorio
    yFmt='0.0'
    yAxisTitle="years"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Average age at which young people leave the parental home"
/>

In {padres_ult[0]?.anio}, **{formatNumber(padres_ult[0]?.es_25_29, 0)}%** of Spaniards aged 25 to 29 lived with their parents ({formatNumber(padres_ult[0]?.es_25_29_2008, 0)}% in 2008), compared with {formatNumber(padres_ult[0]?.ue_25_29, 0)}% in the EU-27. Among those aged 18 to 34, {formatNumber(padres_ult[0]?.es_18_34, 0)}% ({formatNumber(padres_ult[0]?.ue_18_34, 0)}% in the EU).

<BarChart
    data={padres_paises}
    x=pais
    y=viven_padres_25_29_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Young people aged 25 to 29 living with their parents in {padres_ult[0]?.anio} (%)"
/>

<LineChart
    data={emancipacion}
    x=anio_txt
    y=viven_padres_25_29_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% of those aged 25 to 29"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Young people aged 25 to 29 living with their parents (%)"
/>

Births and the age at first child are covered in [Births](/en/demografia/natalidad) and the population structure in [Age structure](/en/demografia/estructura-edades).

## Do they find work?

In {paro_ult[0]?.anio} the unemployment rate among under-25s was **{formatNumber(paro_ult[0]?.es_15_24, 1)}%**, {formatNumber(paro_ult[0]?.es_15_24 / paro_ult[0]?.es_total, 1)} times that of the whole labour force ({formatNumber(paro_ult[0]?.es_total, 1)}%), compared with an EU-27 average of {formatNumber(paro_ult[0]?.ue_15_24, 1)}%. The highest point in the series was {formatNumber(paro_ult[0]?.es_max, 1)}% in {paro_ult[0]?.anio_max}. Among those aged 15 to 29, unemployment was {formatNumber(paro_ult[0]?.es_15_29, 1)}%. The unemployment rate is calculated over those who work or are looking for work: many young people are studying and do not count as active.

<LineChart
    data={paro_es}
    x=anio_txt
    y=valor_pct
    series=grupo_edad
    yFmt='0.0"%"'
    yAxisTitle="% of the labour force"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8', '#64748b']}
    title="Unemployment rate by age in Spain"
/>

<BarChart
    data={paro_paises}
    x=territorio
    y=valor_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Unemployment among under-25s in {paro_ult[0]?.anio} (%)"
/>

Besides more unemployment, young people who work do so with more temporary contracts, more part-time jobs they have not chosen and, if they have a university degree, more often in jobs that do not require it. The 2022 labour reform reduced temporary employment at all ages.

<LineChart
    data={temporalidad}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="% of employees"
    seriesColors={{'España, 15 a 29 años': '#b91c1c', 'España, 25 a 54 años': '#fca5a5', 'Media UE-27, 15 a 29 años': '#1d4ed8', 'Media UE-27, 25 a 54 años': '#93c5fd'}}
    title="Employees on temporary contracts by age (%)"
/>

<DataTable data={empleo_tabla} rows=all>
    <Column id=indicador title="Indicator"/>
    <Column id=jovenes title="Young people"/>
    <Column id=espana_jovenes title="Spain, young" fmt='0.0"%"'/>
    <Column id=ue_jovenes title="EU-27, young" fmt='0.0"%"'/>
    <Column id=referencia title="Comparison group"/>
    <Column id=espana_referencia title="Spain" fmt='0.0"%"'/>
    <Column id=ue_referencia title="EU-27" fmt='0.0"%"'/>
    <Column id=anio title="Year" fmt='0'/>
</DataTable>

Involuntary part-time: % of part-time workers who work part-time because they cannot find a full-time job. Over-qualification: % of tertiary graduates employed in jobs that do not require that level. More on the labour market in [Unemployment](/en/economia/paro).

## How much do they earn by age?

Average annual earnings per worker according to the INE Annual Wage Structure Survey, in {salarios_ult[0]?.anio_base} euros. In {salarios_ult[0]?.anio} a worker aged 25 to 29 earned on average **{formatNumber(salarios_ult[0]?.real_ult, 0)} €** ({formatNumber(salarios_ult[0]?.nominal_ult, 0)} € in current euros), {formatNumber(salarios_ult[0]?.rel_ult, 0)}% of what a worker aged 50 to 54 earned; in 2008 it was {formatNumber(salarios_ult[0]?.rel_2008, 0)}%.

<LineChart
    data={salarios_series}
    x=anio_txt
    y=salario_medio_eur_real
    series=grupo_edad
    yFmt='#,##0" €"'
    yAxisTitle="€ a year, {salarios_ult[0]?.anio_base} euros"
    colorPalette={['#64748b', '#f59e0b', '#b91c1c', '#0f766e', '#1d4ed8']}
    title="Real average annual earnings by age"
/>

**SpainFacts calculation: the starting wage of each generation.** Each year the 25 to 29 age group is made up of different people: in 2008, those born around {salarios_25_29[0]?.nacidos_hacia}; in {salarios_ult[0]?.anio}, those born around {salarios_25_29.slice(-1)[0]?.nacidos_hacia}. The index compares their real wage with that of the same group in 2008 (= 100). It bottomed out in {salarios_ult[0]?.anio_min} at {formatNumber(salarios_ult[0]?.indice_min, 1)}: those of that age that year earned, in real terms, {formatNumber(100 - salarios_ult[0]?.indice_min, 0)}% less than those of the same age in 2008. In {salarios_ult[0]?.anio} the index stood at {formatNumber(salarios_ult[0]?.indice_ult, 1)}, and that of all workers at {formatNumber(salarios_ult[0]?.indice_total_ult, 1)}.

<LineChart
    data={salarios_indices}
    x=anio_txt
    y=indice_real_2008
    series=grupo_edad
    yFmt='0'
    yAxisTitle="index, 2008 = 100"
    startingAtZero={false}
    colorPalette={['#64748b', '#f59e0b', '#b91c1c', '#1d4ed8']}
    title="Real wage of each age group compared with the same group in 2008 (2008 = 100)"
/>

The survey measures what people in work earn, not what the unemployed fail to earn. The general trend in wages is in [Wages](/en/economia/salarios).

## Income and poverty: older people have overtaken the young

Equivalised disposable income takes into account all household income (wages, pensions, benefits) and household size. In 2008 a young person aged 18 to 24 had a median income of {formatNumber(renta_ult[0]?.joven_2008, 0)}% of the national median and a person aged 65 or over, {formatNumber(renta_ult[0]?.mayor_2008, 0)}%. By {renta_ult[0]?.anio} the positions had reversed: **{formatNumber(renta_ult[0]?.joven_ult, 0)}% for the young and {formatNumber(renta_ult[0]?.mayor_ult, 0)}% for the old** ({formatNumber(renta_ult[0]?.joven_eur, 0)} € and {formatNumber(renta_ult[0]?.mayor_eur, 0)} € a year in {renta_ult[0]?.anio_base} euros).

<LineChart
    data={renta_es}
    x=anio_txt
    y=renta_relativa_pct
    series=grupo_edad
    yFmt='0'
    yAxisTitle="% of the median income of the whole population"
    startingAtZero={false}
    colorPalette={['#b91c1c', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Median income of each age group compared with the whole population in Spain (100 = equal)"
/>

In {pobreza_ult[0]?.anio}, {formatNumber(pobreza_ult[0]?.es_joven, 1)}% of young people aged 16 to 29 were at risk of poverty, compared with {formatNumber(pobreza_ult[0]?.es_mayor, 1)}% of those aged 65 and over. In 2008 it was the other way round: {formatNumber(pobreza_ult[0]?.es_joven_2008, 1)}% of the young and {formatNumber(pobreza_ult[0]?.es_mayor_2008, 1)}% of the old. In the EU-27, {formatNumber(pobreza_ult[0]?.ue_joven, 1)}% and {formatNumber(pobreza_ult[0]?.ue_mayor, 1)}%.

<LineChart
    data={pobreza}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="% at risk of poverty"
    seriesColors={{'España, 16 a 29 años': '#b91c1c', 'España, 65 años o más': '#1d4ed8', 'Media UE-27, 16 a 29 años': '#fca5a5', 'Media UE-27, 65 años o más': '#93c5fd'}}
    title="At-risk-of-poverty rate of young and old (%)"
/>

The poverty rate is relative: it counts those with less than 60% of each year's median income. When wages fell during the crisis while pensions held, the threshold fell and many pensioners ended up above it. More on income by age and by region in [Income, poverty and inequality](/en/sociedad/desigualdad).

## Housing: from owners to tenants

Housing tenure by age of the household's reference person (INE Living Conditions Survey). In {propiedad_ult[0]?.anio}, **{formatNumber(propiedad_ult[0]?.joven_ult, 0)}%** of households headed by someone aged 16 to 29 owned their home, compared with {formatNumber(propiedad_ult[0]?.joven_hace15, 0)}% in {propiedad_ult[0]?.anio_hace15}; {formatNumber(propiedad_ult[0]?.alquiler_joven, 0)}% rented at market price. Among households of people aged 65 and over, {formatNumber(propiedad_ult[0]?.mayor_ult, 0)}% were owners.

<BarChart
    data={tenencia_ult}
    x=grupo_edad
    y=hogares
    series=regimen
    type=stacked100
    sort=false
    swapXY=true
    colorPalette={['#1d4ed8', '#93c5fd', '#b91c1c', '#fca5a5', '#94a3b8']}
    title="Households by tenure and age of the reference person in {propiedad_ult[0]?.anio}"
/>

<LineChart
    data={propiedad}
    x=anio_txt
    y=hogares_pct
    series=grupo_edad
    yFmt='0"%"'
    yAxisTitle="% of households that own their home"
    colorPalette={['#64748b', '#b91c1c', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Households that own their home by age of the reference person (%)"
/>

The housing cost overburden rate measures how many people live in households that spend more than 40% of their disposable income on housing (rent or mortgage, utilities, service charges).

<LineChart
    data={sobrecarga}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="% of the population"
    seriesColors={{'España, 15 a 29 años': '#b91c1c', 'España, 65 años o más': '#1d4ed8', 'Media UE-27, 15 a 29 años': '#fca5a5', 'Media UE-27, 65 años o más': '#93c5fd'}}
    title="Housing cost overburden among young and old (%)"
/>

Prices, rents and affordability are in [Housing](/en/vivienda) and in the analysis [The gap between housing and wages](/en/analisis/brecha-vivienda-salarios).

## Which ages does public spending go to?

Spending by all levels of government by function (Eurostat COFOG classification) in {gasto_es_ult[0]?.anio}. Spain devoted {formatNumber(gasto_es_ult[0]?.vejez_pib_pct, 1)}% of GDP to old age (EU-27: {formatNumber(gasto_es_ult[0]?.ue_vejez, 1)}%) and {formatNumber(gasto_es_ult[0]?.es_jovenes_pib, 1)}% to education, family and children and housing (EU-27: {formatNumber(gasto_es_ult[0]?.ue_jovenes_pib, 1)}%).

<BarChart
    data={gasto_funciones}
    x=funcion
    y=pib
    series=territorio
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% of GDP"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Public spending by function in {gasto_es_ult[0]?.anio} (% of GDP)"
/>

**SpainFacts calculation: spending per person of each age.** Dividing old-age spending by the population aged 65 and over, and spending on education, family and housing by the population under 30, in {gasto_es_ult[0]?.anio} Spain's public sector spent {formatNumber(gasto_es_ult[0]?.gasto_mayores_eur_hab_real, 0)} € per older person and {formatNumber(gasto_es_ult[0]?.gasto_jovenes_eur_hab_real, 0)} € per young person ({gasto_es_ult[0]?.anio_base} euros): **{formatNumber(gasto_es_ult[0]?.gasto_mayores_jovenes_ratio, 1)} times more** per older person, compared with {formatNumber(gasto_es_ult[0]?.ue_ratio, 1)} times on the EU-27 average. It is an approximation: part of education spending goes to adults and part of old-age spending to retirees under 65. It does not include health care, which is spread across all ages.

<LineChart
    data={gasto_ratio}
    x=anio_txt
    y=gasto_mayores_jovenes_ratio
    series=territorio
    yFmt='0.0'
    yAxisTitle="times"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Public spending per person aged 65+ / spending per person under 30 (times)"
/>

Details on pensions are in [Pensions](/en/cuentas-publicas/pensiones) and on education in [Education](/en/sociedad/educacion).

## Do they move abroad?

Emigration of Spaniards abroad by age, per 1,000 Spaniards of that age living in Spain (INE Migration Statistics, as reported to Eurostat). In {migra_ult[0]?.anio}, {formatNumber(migra_ult[0]?.emig_20_34, 0)} Spaniards aged 20 to 34 left; among those aged 25 to 29, the rate was {formatNumber(migra_ult[0]?.tasa_25_29, 1)} per 1,000. It is a minimum: it only counts those who deregister from the municipal register.

<LineChart
    data={migra_es}
    x=anio_txt
    y=emigraciones_por_1000_hab
    series=grupo_edad
    yFmt='0.0'
    yAxisTitle="emigrants per 1,000 Spaniards of that age"
    colorPalette={['#f59e0b', '#b91c1c', '#1d4ed8', '#0f766e', '#64748b']}
    title="Emigration of Spaniards abroad by age (per 1,000 inhabitants of that age)"
/>

<LineChart
    data={migra_paises}
    x=anio_txt
    y=emigraciones_por_1000_hab
    series=pais
    yFmt='0.0'
    yAxisTitle="per 1,000 nationals aged 25 to 29"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e', 'Grecia': '#a855f7', 'Irlanda': '#22c55e'}}
    title="Emigration of nationals aged 25 to 29: Spain and comparison countries (per 1,000)"
/>

Each country records emigration in its own way (population registers, surveys), so the comparison between countries is only indicative. Immigration and the foreign population are covered in [Immigration](/en/sociedad/inmigracion).

## How much do they weigh at the ballot box?

Weight of each generation among adults aged 20 and over. In {electoral_ult[0]?.anio_ini} Spaniards aged 20 to 29 were {formatNumber(electoral_ult[0]?.jov_ini, 1)}% and those aged 65 and over {formatNumber(electoral_ult[0]?.may_ini, 1)}%. In {electoral_ult[0]?.anio}, **{formatNumber(electoral_ult[0]?.jov_ult, 1)}% compared with {formatNumber(electoral_ult[0]?.may_ult, 1)}%**. According to INE projections, in 2050 people aged 65 and over will be {formatNumber(electoral_ult[0]?.may_2050, 1)}% of adult residents and those aged 20 to 29, {formatNumber(electoral_ult[0]?.jov_2050, 1)}%.

<LineChart
    data={electoral}
    x=anio_txt
    y=cuota_pct
    series=linea
    yFmt='0"%"'
    yAxisTitle="% of the population aged 20 and over"
    seriesColors={{'Españoles, 20 a 29 años': '#b91c1c', 'Españoles, 65 años o más': '#1d4ed8', 'Residentes, 20 a 29 años': '#fca5a5', 'Residentes, 65 años o más': '#93c5fd', 'Residentes (proyección), 20 a 29 años': '#f59e0b', 'Residentes (proyección), 65 años o más': '#0f766e'}}
    title="Young people aged 20 to 29 and people aged 65+ among adults (%)"
/>

Spaniards living in Spain are an approximation of the electoral roll for general elections, which also includes Spaniards living abroad (CERA). The figures start at age 20 because the statistics by nationality only give five-year age groups. Election results are in [Elections](/en/sociedad/elecciones).

## Generation gap index

**SpainFacts calculation based on Eurostat.** For each country and year, the index compares people aged 65 and over with young people on four counts: median income, risk of poverty, housing cost overburden and public spending per person. Each component is expressed as how many times better off older people are (1 = equality), and the index is their geometric mean. In {brecha_ult[0]?.anio} Spain's index was **{formatNumber(brecha_ult[0]?.es, 2)}**, compared with an EU-27 average of {formatNumber(brecha_ult[0]?.ue, 2)} (rank {brecha_ult[0]?.puesto} of {brecha_ult[0]?.paises} countries, from largest to smallest gap). Spain's peak was {formatNumber(brecha_ult[0]?.es_max, 2)} in {brecha_ult[0]?.anio_max}. The method is in [docs/elaboracion-propia/jovenes.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/jovenes.md).

<LineChart
    data={brecha_indice}
    x=anio_txt
    y=ventaja_mayores
    series=territorio
    yFmt='0.00'
    yAxisTitle="times (1 = equality)"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Generation gap index: advantage of people aged 65+ over the young"
/>

<BarChart
    data={brecha_paises}
    x=territorio
    y=ventaja_mayores
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.00'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Generation gap index by country in {brecha_ult[0]?.anio}"
/>

Components of the index in Spain in {brecha_ult[0]?.anio}. Home ownership is only available for Spain (INE) and is not part of the index.

<DataTable data={brecha_componentes} rows=all>
    <Column id=componente title="Component"/>
    <Column id=grupo_jovenes title="Young people"/>
    <Column id=valor_jovenes title="Value, young" fmt='#,##0.0'/>
    <Column id=valor_mayores title="Value, aged 65+" fmt='#,##0.0'/>
    <Column id=espana title="Advantage of the old, Spain" fmt='0.00'/>
    <Column id=media_ue title="EU-27 average" fmt='0.00'/>
    <Column id=espana_2008 title="Spain in 2008" fmt='0.00'/>
</DataTable>

Values: income in euros a year, poverty and overburden in %, spending in euros per person and ownership in % of households. Accumulated wealth by age is on the household wealth page.

---

**Sources:** Eurostat: [average age of leaving the parental home, yth_demo_030](https://ec.europa.eu/eurostat/databrowser/view/yth_demo_030/default/table); [young people living with their parents, ilc_lvps08](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvps08/default/table); [unemployment by age, une_rt_a](https://ec.europa.eu/eurostat/databrowser/view/une_rt_a/default/table); [temporary employment by age, lfsa_etpgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_etpgan/default/table); [involuntary part-time, lfsa_eppgai](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eppgai/default/table); [over-qualification, lfsa_eoqgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eoqgan/default/table); [at-risk-of-poverty rate by age, ilc_li02](https://ec.europa.eu/eurostat/databrowser/view/ilc_li02/default/table); [median income by age, ilc_di03](https://ec.europa.eu/eurostat/databrowser/view/ilc_di03/default/table); [housing cost overburden, ilc_lvho07a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07a/default/table); [government expenditure by function, gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table); [population by age, demo_pjangroup](https://ec.europa.eu/eurostat/databrowser/view/demo_pjangroup/default/table); emigration, immigration and population by citizenship and age ([migr_emi1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_emi1ctz/default/table), [migr_imm1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_imm1ctz/default/table), [migr_pop1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_pop1ctz/default/table)). INE: [Annual Wage Structure Survey, earnings by age](https://www.ine.es/jaxiT3/Tabla.htm?t=28189); [Living Conditions Survey, housing tenure by age](https://www.ine.es/jaxiT3/Tabla.htm?t=9994); [Continuous Population Statistics by nationality and age](https://www.ine.es/jaxiT3/Tabla.htm?t=59585); [Population projections](https://www.ine.es/jaxiT3/Tabla.htm?t=36643).

**Notes:** constant euros using the INE CPI (wages) or each country's HICP (income and spending). In the income surveys (EU-SILC, ECV) the year is the survey year and income refers to the previous year. Eurostat series have breaks due to methodological changes (LFS 2021, SILC 2004 and 2008); they are shown without splicing. The age groups used for young people vary from table to table because each statistic publishes its own. The generation gap index and spending per person of each age are SpainFacts calculations.
