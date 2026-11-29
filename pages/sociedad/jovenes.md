---
title: "Jóvenes: la brecha entre generaciones"
description: "Lo que separa a los jóvenes de los mayores en España frente a la UE: edad de emancipación, paro y temporalidad por edad, salarios reales por edad, renta y pobreza, vivienda, gasto público por edad, emigración, peso electoral e índice de brecha generacional."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# 🧑‍🎓 Jóvenes: la brecha entre generaciones

Qué separa hoy a los jóvenes de los mayores en España y cómo ha cambiado desde la crisis de 2008: a qué edad se van de casa, cuánto paro y cuánta temporalidad tienen, cuánto cobran, cuánta renta les queda, si pueden comprar una vivienda, cuánto gasto público va a cada edad, cuántos emigran y cuánto pesan en las urnas. Cada dato se compara con la media de la UE y con Alemania, Francia, Italia y Portugal. Los euros van **descontada la inflación**. Al final, un **índice de brecha generacional** de elaboración propia resume en una cifra cuánto mejor están los mayores de 65 años que los jóvenes.

<Grid cols=4>
    <KpiCard
        title="Edad media de emancipación"
        value={emancipacion_ult[0]?.es_edad}
        formattedValue="{formatNumber(emancipacion_ult[0]?.es_edad, 1)} años"
        period="{emancipacion_ult[0]?.anio} · media UE-27: {formatNumber(emancipacion_ult[0]?.ue_edad, 1)} años"
        direction="positive-down"
        source="Eurostat"
        sparklineData={emancipacion_es.map(d => ({...d, y: d.edad_emancipacion_anios}))}
    />
    <KpiCard
        title="Paro de los menores de 25 años"
        value={paro_ult[0]?.es_15_24}
        formattedValue="{formatNumber(paro_ult[0]?.es_15_24, 1)} %"
        period="{paro_ult[0]?.anio} · 15 a 24 años · media UE-27: {formatNumber(paro_ult[0]?.ue_15_24, 1)} %"
        direction="positive-down"
        source="Eurostat (EPA)"
        sparklineData={paro_es_menor25.map(d => ({...d, y: d.valor_pct}))}
    />
    <KpiCard
        title="Salario real a los 25-29 años"
        value={salarios_ult[0]?.indice_ult}
        formattedValue="{formatNumber(salarios_ult[0]?.indice_ult, 1)}"
        period="{salarios_ult[0]?.anio}, índice 2008 = 100 · {formatNumber(salarios_ult[0]?.real_ult, 0)} € al año en euros de {salarios_ult[0]?.anio_base}"
        direction="positive-up"
        source="INE (elaboración propia)"
        sparklineData={salarios_25_29.map(d => ({...d, y: d.indice_real_2008}))}
    />
    <KpiCard
        title="Índice de brecha generacional"
        value={brecha_ult[0]?.es}
        formattedValue="{formatNumber(brecha_ult[0]?.es, 2)}"
        period="{brecha_ult[0]?.anio} · 1 = igualdad · media UE-27: {formatNumber(brecha_ult[0]?.ue, 2)}"
        direction="positive-down"
        source="Elaboración propia (Eurostat)"
        sparklineData={brecha_es.map(d => ({...d, y: d.ventaja_mayores}))}
    />
</Grid>

## ¿A qué edad se van de casa?

En {emancipacion_ult[0]?.anio} los jóvenes españoles dejaban el hogar de sus padres, de media, a los **{formatNumber(emancipacion_ult[0]?.es_edad, 1)} años**, frente a {formatNumber(emancipacion_ult[0]?.ue_edad, 1)} de media en la UE-27; en 2008 lo hacían a los {formatNumber(emancipacion_ult[0]?.es_edad_2008, 1)}. España es el país número {emancipacion_ult[0]?.puesto} de {emancipacion_ult[0]?.paises} de la UE con la emancipación más tardía. Es una edad estimada por Eurostat a partir de la Encuesta de Población Activa: la edad a la que la mitad de los jóvenes ya no vive con sus padres.

<LineChart
    data={emancipacion}
    x=anio_txt
    y=edad_emancipacion_anios
    series=territorio
    yFmt='0.0'
    yAxisTitle="años"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Edad media a la que los jóvenes dejan el hogar familiar"
/>

En {padres_ult[0]?.anio}, el **{formatNumber(padres_ult[0]?.es_25_29, 0)} %** de los españoles de 25 a 29 años vivía con sus padres ({formatNumber(padres_ult[0]?.es_25_29_2008, 0)} % en 2008), frente al {formatNumber(padres_ult[0]?.ue_25_29, 0)} % en la UE-27. Entre los de 18 a 34 años, el {formatNumber(padres_ult[0]?.es_18_34, 0)} % ({formatNumber(padres_ult[0]?.ue_18_34, 0)} % en la UE).

<BarChart
    data={padres_paises}
    x=pais
    y=viven_padres_25_29_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Jóvenes de 25 a 29 años que viven con sus padres en {padres_ult[0]?.anio} (%)"
/>

<LineChart
    data={emancipacion}
    x=anio_txt
    y=viven_padres_25_29_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de los de 25 a 29 años"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Jóvenes de 25 a 29 años que viven con sus padres (%)"
/>

Los nacimientos y la edad a la que se tiene el primer hijo están en [Natalidad](/demografia/natalidad) y la estructura de la población en [Estructura por edades](/demografia/estructura-edades).

## ¿Encuentran trabajo?

En {paro_ult[0]?.anio} la tasa de paro de los menores de 25 años fue del **{formatNumber(paro_ult[0]?.es_15_24, 1)} %**, {formatNumber(paro_ult[0]?.es_15_24 / paro_ult[0]?.es_total, 1)} veces la del conjunto de la población activa ({formatNumber(paro_ult[0]?.es_total, 1)} %), frente al {formatNumber(paro_ult[0]?.ue_15_24, 1)} % de media en la UE-27. El máximo de la serie fue del {formatNumber(paro_ult[0]?.es_max, 1)} % en {paro_ult[0]?.anio_max}. Entre los 15 y los 29 años, el paro era del {formatNumber(paro_ult[0]?.es_15_29, 1)} %. La tasa de paro se calcula sobre los que trabajan o buscan empleo: muchos jóvenes estudian y no cuentan como activos.

<LineChart
    data={paro_es}
    x=anio_txt
    y=valor_pct
    series=grupo_edad
    yFmt='0.0"%"'
    yAxisTitle="% de la población activa"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8', '#64748b']}
    title="Tasa de paro por edad en España"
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
    title="Paro de los menores de 25 años en {paro_ult[0]?.anio} (%)"
/>

Además de más paro, los jóvenes que trabajan lo hacen con más contratos temporales, más jornadas parciales que no han elegido y, si tienen título universitario, más a menudo en puestos que no lo requieren. La reforma laboral de 2022 redujo la temporalidad en todas las edades.

<LineChart
    data={temporalidad}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="% de los asalariados"
    seriesColors={{'España, 15 a 29 años': '#b91c1c', 'España, 25 a 54 años': '#fca5a5', 'Media UE-27, 15 a 29 años': '#1d4ed8', 'Media UE-27, 25 a 54 años': '#93c5fd'}}
    title="Asalariados con contrato temporal por edad (%)"
/>

<DataTable data={empleo_tabla} rows=all>
    <Column id=indicador title="Indicador"/>
    <Column id=jovenes title="Jóvenes"/>
    <Column id=espana_jovenes title="España, jóvenes" fmt='0.0"%"'/>
    <Column id=ue_jovenes title="UE-27, jóvenes" fmt='0.0"%"'/>
    <Column id=referencia title="Comparación"/>
    <Column id=espana_referencia title="España" fmt='0.0"%"'/>
    <Column id=ue_referencia title="UE-27" fmt='0.0"%"'/>
    <Column id=anio title="Año" fmt='0'/>
</DataTable>

Parcialidad involuntaria: % de quienes trabajan a tiempo parcial porque no encuentran un empleo a jornada completa. Sobrecualificación: % de titulados superiores ocupados en empleos que no requieren ese nivel. Más sobre el mercado de trabajo en [Paro](/economia/paro).

## ¿Cuánto cobran según la edad?

Ganancia media anual por trabajador según la Encuesta anual de estructura salarial del INE, en euros de {salarios_ult[0]?.anio_base}. En {salarios_ult[0]?.anio} un trabajador de 25 a 29 años ganó de media **{formatNumber(salarios_ult[0]?.real_ult, 0)} €** ({formatNumber(salarios_ult[0]?.nominal_ult, 0)} € corrientes), el {formatNumber(salarios_ult[0]?.rel_ult, 0)} % de lo que ganaba uno de 50 a 54 años; en 2008 era el {formatNumber(salarios_ult[0]?.rel_2008, 0)} %.

<LineChart
    data={salarios_series}
    x=anio_txt
    y=salario_medio_eur_real
    series=grupo_edad
    yFmt='#,##0" €"'
    yAxisTitle="€ al año, euros de {salarios_ult[0]?.anio_base}"
    colorPalette={['#64748b', '#f59e0b', '#b91c1c', '#0f766e', '#1d4ed8']}
    title="Ganancia media anual real por edad"
/>

**Elaboración propia: el salario con que empieza cada generación.** Cada año, el grupo de 25 a 29 años lo forman personas distintas: en 2008, los nacidos hacia {salarios_25_29[0]?.nacidos_hacia}; en {salarios_ult[0]?.anio}, los nacidos hacia {salarios_25_29.slice(-1)[0]?.nacidos_hacia}. El índice compara su salario real con el del mismo grupo en 2008 (= 100). Tocó fondo en {salarios_ult[0]?.anio_min}, con {formatNumber(salarios_ult[0]?.indice_min, 1)}: quien tenía esa edad aquel año cobraba en términos reales un {formatNumber(100 - salarios_ult[0]?.indice_min, 0)} % menos que quien la tenía en 2008. En {salarios_ult[0]?.anio} el índice estaba en {formatNumber(salarios_ult[0]?.indice_ult, 1)}, y el del conjunto de los trabajadores, en {formatNumber(salarios_ult[0]?.indice_total_ult, 1)}.

<LineChart
    data={salarios_indices}
    x=anio_txt
    y=indice_real_2008
    series=grupo_edad
    yFmt='0'
    yAxisTitle="índice, 2008 = 100"
    startingAtZero={false}
    colorPalette={['#64748b', '#f59e0b', '#b91c1c', '#1d4ed8']}
    title="Salario real de cada grupo de edad frente al mismo grupo en 2008 (2008 = 100)"
/>

La encuesta mide lo que cobra quien trabaja, no lo que deja de cobrar quien está en paro. La evolución general de los sueldos está en [Salarios](/economia/salarios).

## Renta y pobreza: los mayores han adelantado a los jóvenes

La renta disponible equivalente tiene en cuenta todos los ingresos del hogar (sueldos, pensiones, prestaciones) y su tamaño. En 2008 un joven de 18 a 24 años tenía una renta mediana del {formatNumber(renta_ult[0]?.joven_2008, 0)} % de la mediana nacional y un mayor de 65, del {formatNumber(renta_ult[0]?.mayor_2008, 0)} %. En {renta_ult[0]?.anio} las posiciones se habían invertido: **{formatNumber(renta_ult[0]?.joven_ult, 0)} % los jóvenes y {formatNumber(renta_ult[0]?.mayor_ult, 0)} % los mayores** ({formatNumber(renta_ult[0]?.joven_eur, 0)} € y {formatNumber(renta_ult[0]?.mayor_eur, 0)} € al año en euros de {renta_ult[0]?.anio_base}).

<LineChart
    data={renta_es}
    x=anio_txt
    y=renta_relativa_pct
    series=grupo_edad
    yFmt='0'
    yAxisTitle="% de la renta mediana de toda la población"
    startingAtZero={false}
    colorPalette={['#b91c1c', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Renta mediana de cada edad frente a la de toda la población en España (100 = igual)"
/>

En {pobreza_ult[0]?.anio} el {formatNumber(pobreza_ult[0]?.es_joven, 1)} % de los jóvenes de 16 a 29 años estaba en riesgo de pobreza, frente al {formatNumber(pobreza_ult[0]?.es_mayor, 1)} % de los mayores de 65. En 2008 era al revés: {formatNumber(pobreza_ult[0]?.es_joven_2008, 1)} % de los jóvenes y {formatNumber(pobreza_ult[0]?.es_mayor_2008, 1)} % de los mayores. En la UE-27, {formatNumber(pobreza_ult[0]?.ue_joven, 1)} % y {formatNumber(pobreza_ult[0]?.ue_mayor, 1)} %.

<LineChart
    data={pobreza}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="% en riesgo de pobreza"
    seriesColors={{'España, 16 a 29 años': '#b91c1c', 'España, 65 años o más': '#1d4ed8', 'Media UE-27, 16 a 29 años': '#fca5a5', 'Media UE-27, 65 años o más': '#93c5fd'}}
    title="Tasa de riesgo de pobreza de jóvenes y mayores (%)"
/>

La tasa de pobreza es relativa: cuenta a quienes tienen menos del 60 % de la renta mediana de cada año. Cuando en la crisis bajaron los sueldos y las pensiones se mantuvieron, el umbral bajó y muchos pensionistas quedaron por encima. Más datos de renta por edad y por comunidad en [Renta, pobreza y desigualdad](/sociedad/desigualdad).

## Vivienda: de propietarios a inquilinos

Régimen de tenencia de la vivienda según la edad de la persona de referencia del hogar (Encuesta de condiciones de vida del INE). En {propiedad_ult[0]?.anio} el **{formatNumber(propiedad_ult[0]?.joven_ult, 0)} %** de los hogares encabezados por alguien de 16 a 29 años era propietario de su vivienda, frente al {formatNumber(propiedad_ult[0]?.joven_hace15, 0)} % en {propiedad_ult[0]?.anio_hace15}; el {formatNumber(propiedad_ult[0]?.alquiler_joven, 0)} % vivía de alquiler a precio de mercado. Entre los hogares de mayores de 65 años, el {formatNumber(propiedad_ult[0]?.mayor_ult, 0)} % era propietario.

<BarChart
    data={tenencia_ult}
    x=grupo_edad
    y=hogares
    series=regimen
    type=stacked100
    sort=false
    swapXY=true
    colorPalette={['#1d4ed8', '#93c5fd', '#b91c1c', '#fca5a5', '#94a3b8']}
    title="Hogares por régimen de tenencia y edad de la persona de referencia en {propiedad_ult[0]?.anio}"
/>

<LineChart
    data={propiedad}
    x=anio_txt
    y=hogares_pct
    series=grupo_edad
    yFmt='0"%"'
    yAxisTitle="% de hogares propietarios"
    colorPalette={['#64748b', '#b91c1c', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Hogares propietarios de su vivienda según la edad de la persona de referencia (%)"
/>

La sobrecarga del coste de la vivienda mide cuántas personas viven en hogares que dedican más del 40 % de su renta disponible a la vivienda (alquiler o hipoteca, suministros, comunidad).

<LineChart
    data={sobrecarga}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="% de la población"
    seriesColors={{'España, 15 a 29 años': '#b91c1c', 'España, 65 años o más': '#1d4ed8', 'Media UE-27, 15 a 29 años': '#fca5a5', 'Media UE-27, 65 años o más': '#93c5fd'}}
    title="Sobrecarga del coste de la vivienda en jóvenes y mayores (%)"
/>

Precios, alquileres y esfuerzo de compra en [Vivienda](/vivienda) y en el análisis [La brecha entre vivienda y salarios](/analisis/brecha-vivienda-salarios).

## ¿A qué edades va el gasto público?

Gasto de todas las administraciones públicas por funciones (clasificación COFOG de Eurostat) en {gasto_es_ult[0]?.anio}. España dedicó a vejez el {formatNumber(gasto_es_ult[0]?.vejez_pib_pct, 1)} % del PIB (UE-27: {formatNumber(gasto_es_ult[0]?.ue_vejez, 1)} %) y a educación, familia e hijos y vivienda, el {formatNumber(gasto_es_ult[0]?.es_jovenes_pib, 1)} % (UE-27: {formatNumber(gasto_es_ult[0]?.ue_jovenes_pib, 1)} %).

<BarChart
    data={gasto_funciones}
    x=funcion
    y=pib
    series=territorio
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Gasto público por función en {gasto_es_ult[0]?.anio} (% del PIB)"
/>

**Elaboración propia: gasto por persona de cada edad.** Si se divide el gasto en vejez entre la población de 65 años o más, y el de educación, familia y vivienda entre la población menor de 30, en {gasto_es_ult[0]?.anio} el sector público español gastó {formatNumber(gasto_es_ult[0]?.gasto_mayores_eur_hab_real, 0)} € por cada mayor y {formatNumber(gasto_es_ult[0]?.gasto_jovenes_eur_hab_real, 0)} € por cada joven (euros de {gasto_es_ult[0]?.anio_base}): **{formatNumber(gasto_es_ult[0]?.gasto_mayores_jovenes_ratio, 1)} veces más** por mayor, frente a {formatNumber(gasto_es_ult[0]?.ue_ratio, 1)} veces en la media de la UE-27. Es una aproximación: parte del gasto en educación va a adultos y parte del gasto en vejez a jubilados menores de 65 años. No incluye la sanidad, que se reparte entre todas las edades.

<LineChart
    data={gasto_ratio}
    x=anio_txt
    y=gasto_mayores_jovenes_ratio
    series=territorio
    yFmt='0.0'
    yAxisTitle="veces"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Gasto público por mayor de 65 años / gasto por menor de 30 (veces)"
/>

El detalle de las pensiones está en [Pensiones](/cuentas-publicas/pensiones) y el de la educación en [Educación](/sociedad/educacion).

## ¿Se van al extranjero?

Emigraciones de españoles con destino al extranjero por edad, por cada 1.000 españoles de esa edad residentes en España (Estadística de migraciones del INE, recogida por Eurostat). En {migra_ult[0]?.anio} se fueron {formatNumber(migra_ult[0]?.emig_20_34, 0)} españoles de 20 a 34 años; entre los de 25 a 29, la tasa fue de {formatNumber(migra_ult[0]?.tasa_25_29, 1)} por 1.000. Es un mínimo: solo cuenta a quienes se dan de baja en el padrón.

<LineChart
    data={migra_es}
    x=anio_txt
    y=emigraciones_por_1000_hab
    series=grupo_edad
    yFmt='0.0'
    yAxisTitle="emigraciones por 1.000 españoles de esa edad"
    colorPalette={['#f59e0b', '#b91c1c', '#1d4ed8', '#0f766e', '#64748b']}
    title="Emigración de españoles al extranjero por edad (por 1.000 habitantes de esa edad)"
/>

<LineChart
    data={migra_paises}
    x=anio_txt
    y=emigraciones_por_1000_hab
    series=pais
    yFmt='0.0'
    yAxisTitle="por 1.000 nacionales de 25 a 29 años"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e', 'Grecia': '#a855f7', 'Irlanda': '#22c55e'}}
    title="Emigración de nacionales de 25 a 29 años: España y países de comparación (por 1.000)"
/>

Cada país registra la emigración a su manera (registros de población, encuestas), así que la comparación entre países es orientativa. La inmigración y la población extranjera están en [Inmigración](/sociedad/inmigracion).

## ¿Cuánto pesan en las urnas?

Peso de cada generación entre los adultos de 20 años o más. En {electoral_ult[0]?.anio_ini} los españoles de 20 a 29 años eran el {formatNumber(electoral_ult[0]?.jov_ini, 1)} % y los de 65 o más, el {formatNumber(electoral_ult[0]?.may_ini, 1)} %. En {electoral_ult[0]?.anio}, **{formatNumber(electoral_ult[0]?.jov_ult, 1)} % frente a {formatNumber(electoral_ult[0]?.may_ult, 1)} %**. Según las proyecciones del INE, en 2050 los mayores de 65 serán el {formatNumber(electoral_ult[0]?.may_2050, 1)} % de los residentes adultos y los de 20 a 29 años, el {formatNumber(electoral_ult[0]?.jov_2050, 1)} %.

<LineChart
    data={electoral}
    x=anio_txt
    y=cuota_pct
    series=linea
    yFmt='0"%"'
    yAxisTitle="% de la población de 20 años o más"
    seriesColors={{'Españoles, 20 a 29 años': '#b91c1c', 'Españoles, 65 años o más': '#1d4ed8', 'Residentes, 20 a 29 años': '#fca5a5', 'Residentes, 65 años o más': '#93c5fd', 'Residentes (proyección), 20 a 29 años': '#f59e0b', 'Residentes (proyección), 65 años o más': '#0f766e'}}
    title="Jóvenes de 20 a 29 años y mayores de 65 entre los adultos (%)"
/>

Los españoles residentes en España son una aproximación al censo electoral de las elecciones generales, que incluye también a los españoles que viven fuera (CERA). Se parte de 20 años porque la estadística por nacionalidad solo da grupos de cinco años. Los resultados electorales están en [Elecciones](/sociedad/elecciones).

## Índice de brecha generacional

**Elaboración propia a partir de Eurostat.** Para cada país y año, el índice compara a los mayores de 65 años con los jóvenes en cuatro cosas: renta mediana, riesgo de pobreza, sobrecarga del coste de la vivienda y gasto público por persona. Cada componente se expresa como cuántas veces mejor están los mayores (1 = igualdad), y el índice es su media geométrica. En {brecha_ult[0]?.anio} el índice de España fue de **{formatNumber(brecha_ult[0]?.es, 2)}**, frente a {formatNumber(brecha_ult[0]?.ue, 2)} de media en la UE-27 (puesto {brecha_ult[0]?.puesto} de {brecha_ult[0]?.paises} países, de más a menos brecha). El máximo de España fue {formatNumber(brecha_ult[0]?.es_max, 2)} en {brecha_ult[0]?.anio_max}. El método está en [docs/elaboracion-propia/jovenes.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/jovenes.md).

<LineChart
    data={brecha_indice}
    x=anio_txt
    y=ventaja_mayores
    series=territorio
    yFmt='0.00'
    yAxisTitle="veces (1 = igualdad)"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Índice de brecha generacional: ventaja de los mayores de 65 sobre los jóvenes"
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
    title="Índice de brecha generacional por país en {brecha_ult[0]?.anio}"
/>

Componentes del índice en España en {brecha_ult[0]?.anio}. La propiedad de la vivienda solo está para España (INE) y no entra en el índice.

<DataTable data={brecha_componentes} rows=all>
    <Column id=componente title="Componente"/>
    <Column id=grupo_jovenes title="Jóvenes"/>
    <Column id=valor_jovenes title="Valor, jóvenes" fmt='#,##0.0'/>
    <Column id=valor_mayores title="Valor, mayores de 65" fmt='#,##0.0'/>
    <Column id=espana title="Ventaja de los mayores, España" fmt='0.00'/>
    <Column id=media_ue title="Media UE-27" fmt='0.00'/>
    <Column id=espana_2008 title="España en 2008" fmt='0.00'/>
</DataTable>

Valores: renta en euros al año, pobreza y sobrecarga en %, gasto en euros por persona y propiedad en % de hogares. La riqueza acumulada por edad está en la página de riqueza de los hogares.

---

**Fuentes:** Eurostat: [edad media de emancipación, yth_demo_030](https://ec.europa.eu/eurostat/databrowser/view/yth_demo_030/default/table); [jóvenes que viven con sus padres, ilc_lvps08](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvps08/default/table); [paro por edad, une_rt_a](https://ec.europa.eu/eurostat/databrowser/view/une_rt_a/default/table); [temporalidad por edad, lfsa_etpgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_etpgan/default/table); [parcialidad involuntaria, lfsa_eppgai](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eppgai/default/table); [sobrecualificación, lfsa_eoqgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eoqgan/default/table); [riesgo de pobreza por edad, ilc_li02](https://ec.europa.eu/eurostat/databrowser/view/ilc_li02/default/table); [renta mediana por edad, ilc_di03](https://ec.europa.eu/eurostat/databrowser/view/ilc_di03/default/table); [sobrecarga del coste de la vivienda, ilc_lvho07a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07a/default/table); [gasto público por funciones, gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table); [población por edad, demo_pjangroup](https://ec.europa.eu/eurostat/databrowser/view/demo_pjangroup/default/table); emigración, inmigración y población por nacionalidad y edad ([migr_emi1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_emi1ctz/default/table), [migr_imm1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_imm1ctz/default/table), [migr_pop1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_pop1ctz/default/table)). INE: [Encuesta anual de estructura salarial, ganancia por edad](https://www.ine.es/jaxiT3/Tabla.htm?t=28189); [Encuesta de condiciones de vida, tenencia de la vivienda por edad](https://www.ine.es/jaxiT3/Tabla.htm?t=9994); [Estadística continua de población por nacionalidad y edad](https://www.ine.es/jaxiT3/Tabla.htm?t=59585); [Proyecciones de población](https://www.ine.es/jaxiT3/Tabla.htm?t=36643).

**Notas:** euros constantes con el IPC del INE (salarios) o con el IPCA de cada país (renta y gasto). En las encuestas de ingresos (EU-SILC, ECV) el año es el de la encuesta y la renta, la del año anterior. Las series de Eurostat tienen roturas por cambios de metodología (EPA de 2021, SILC de 2004 y 2008); se enseñan sin empalmar. Los grupos de edad de los jóvenes cambian de una tabla a otra porque cada estadística publica los suyos. El índice de brecha generacional y el gasto por persona de cada edad son elaboración propia de SpainFacts.
