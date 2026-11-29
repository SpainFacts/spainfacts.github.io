---
title: "Gazteak: belaunaldien arteko arrakala"
description: "Gazteak eta adinekoak zerk bereizten dituen Espainian EBrekin alderatuta: emantzipazio-adina, langabezia eta behin-behinekotasuna adinaren arabera, soldata errealak adinaren arabera, errenta eta pobrezia, etxebizitza, gastu publikoa adinaren arabera, emigrazioa, hauteskunde-pisua eta belaunaldien arteko arrakalaren indizea."
i18n_origen: 7b64836600fd
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    // Urteen atzizkiak (euskara): 2021ean, 2022an, 2011n · 2021eko, 2022ko · 2010etik, 2020tik
    const urteK = (y) => { const n = Number(y) % 100, k = n < 20 ? n : n % 20; return [1, 5, 10, 15].includes(k); };
    const urteN = (y) => { const n = Number(y) % 100, k = n < 20 ? n : n % 20; return k === 11 || (n === 0 && Number(y) % 1000 === 0); };
    const urtean = (y) => (y == null ? String() : `${y}${urteN(y) ? 'n' : urteK(y) ? 'ean' : 'an'}`);
    const urteko = (y) => (y == null ? String() : `${y}${urteK(y) ? 'eko' : 'ko'}`);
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

# 🧑‍🎓 Gazteak: belaunaldien arteko arrakala

Zerk bereizten ditu gaur egun gazteak eta adinekoak Espainian, eta nola aldatu da hori 2008ko krisitik: zein adinetan joaten diren etxetik, zenbat langabezia eta behin-behinekotasun duten, zenbat kobratzen duten, zenbat errenta geratzen zaien, etxebizitza erosteko aukerarik duten, gastu publikoaren zenbat doan adin bakoitzera, zenbat emigratzen duten eta zenbat pisatzen duten hauteskundeetan. Datu bakoitza EBko batez bestekoarekin eta Alemania, Frantzia, Italia eta Portugalekin alderatzen da. Euroak **inflazioa kenduta** daude. Amaieran, **belaunaldien arteko arrakalaren indize** batek (lan propioa) zifra bakar batean laburtzen du 65 urtetik gorakoak gazteak baino zenbat hobeto dauden.

<Grid cols=4>
    <KpiCard
        title="Emantzipazioaren batez besteko adina"
        value={emancipacion_ult[0]?.es_edad}
        formattedValue="{formatNumber(emancipacion_ult[0]?.es_edad, 1)} urte"
        period="{emancipacion_ult[0]?.anio} · EB-27ko batez bestekoa: {formatNumber(emancipacion_ult[0]?.ue_edad, 1)} urte"
        direction="positive-down"
        source="Eurostat"
        sparklineData={emancipacion_es.map(d => ({...d, y: d.edad_emancipacion_anios}))}
    />
    <KpiCard
        title="25 urtetik beherakoen langabezia"
        value={paro_ult[0]?.es_15_24}
        formattedValue="% {formatNumber(paro_ult[0]?.es_15_24, 1)}"
        period="{paro_ult[0]?.anio} · 15-24 urte · EB-27ko batez bestekoa: % {formatNumber(paro_ult[0]?.ue_15_24, 1)}"
        direction="positive-down"
        source="Eurostat (BJA)"
        sparklineData={paro_es_menor25.map(d => ({...d, y: d.valor_pct}))}
    />
    <KpiCard
        title="Soldata erreala 25-29 urterekin"
        value={salarios_ult[0]?.indice_ult}
        formattedValue="{formatNumber(salarios_ult[0]?.indice_ult, 1)}"
        period="{salarios_ult[0]?.anio}, indizea 2008 = 100 · {formatNumber(salarios_ult[0]?.real_ult, 0)} € urtean, {urteko(salarios_ult[0]?.anio_base)} eurotan"
        direction="positive-up"
        source="INE (lan propioa)"
        sparklineData={salarios_25_29.map(d => ({...d, y: d.indice_real_2008}))}
    />
    <KpiCard
        title="Belaunaldien arteko arrakalaren indizea"
        value={brecha_ult[0]?.es}
        formattedValue="{formatNumber(brecha_ult[0]?.es, 2)}"
        period="{brecha_ult[0]?.anio} · 1 = berdintasuna · EB-27ko batez bestekoa: {formatNumber(brecha_ult[0]?.ue, 2)}"
        direction="positive-down"
        source="Lan propioa (Eurostat)"
        sparklineData={brecha_es.map(d => ({...d, y: d.ventaja_mayores}))}
    />
</Grid>

## Zein adinetan joaten dira etxetik?

{urtean(emancipacion_ult[0]?.anio)} gazte espainiarrek, batez beste, **{formatNumber(emancipacion_ult[0]?.es_edad, 1)} urterekin** uzten zuten gurasoen etxea, EB-27ko {formatNumber(emancipacion_ult[0]?.ue_edad, 1)} urteko batez bestekoaren aldean; 2008an {formatNumber(emancipacion_ult[0]?.es_edad_2008, 1)} urterekin egiten zuten. Espainia EBko {emancipacion_ult[0]?.paises} herrialdeetatik {emancipacion_ult[0]?.puesto}. da emantzipazio berantiarrenari dagokionez. Eurostatek Biztanleria Aktiboaren Inkestatik abiatuta kalkulatutako adina da: gazteen erdiak gurasoekin bizitzeari uzten dion adina.

<LineChart
    data={emancipacion}
    x=anio_txt
    y=edad_emancipacion_anios
    series=territorio
    yFmt='0.0'
    yAxisTitle="urte"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Gazteek familia-etxea uzteko batez besteko adina"
/>

{urtean(padres_ult[0]?.anio)}, 25 eta 29 urte bitarteko espainiarren **% {formatNumber(padres_ult[0]?.es_25_29, 0)}** gurasoekin bizi zen (% {formatNumber(padres_ult[0]?.es_25_29_2008, 0)} 2008an), EB-27ko % {formatNumber(padres_ult[0]?.ue_25_29, 0)}ren aldean. 18 eta 34 urte bitartekoen artean, % {formatNumber(padres_ult[0]?.es_18_34, 0)} (% {formatNumber(padres_ult[0]?.ue_18_34, 0)} EBn).

<BarChart
    data={padres_paises}
    x=pais
    y=viven_padres_25_29_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Gurasoekin bizi diren 25-29 urteko gazteak, {padres_ult[0]?.anio} (%)"
/>

<LineChart
    data={emancipacion}
    x=anio_txt
    y=viven_padres_25_29_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="25-29 urtekoen %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Gurasoekin bizi diren 25-29 urteko gazteak (%)"
/>

Jaiotzak eta lehen seme-alaba izateko adina [Jaiotza-tasa](/eu/demografia/natalidad) atalean daude, eta biztanleriaren egitura [Adin-egitura](/eu/demografia/estructura-edades) atalean.

## Lana aurkitzen dute?

{urtean(paro_ult[0]?.anio)} 25 urtetik beherakoen langabezia-tasa **% {formatNumber(paro_ult[0]?.es_15_24, 1)}** izan zen, biztanleria aktibo osoarena baino {formatNumber(paro_ult[0]?.es_15_24 / paro_ult[0]?.es_total, 1)} aldiz handiagoa (% {formatNumber(paro_ult[0]?.es_total, 1)}), EB-27ko % {formatNumber(paro_ult[0]?.ue_15_24, 1)}eko batez bestekoaren aldean. Serieko maximoa % {formatNumber(paro_ult[0]?.es_max, 1)} izan zen, {urtean(paro_ult[0]?.anio_max)}. 15 eta 29 urte bitartekoen artean, langabezia % {formatNumber(paro_ult[0]?.es_15_29, 1)} zen. Langabezia-tasa lan egiten edo lana bilatzen dutenen gainean kalkulatzen da: gazte asko ikasten ari dira eta ez dira aktibotzat hartzen.

<LineChart
    data={paro_es}
    x=anio_txt
    y=valor_pct
    series=grupo_edad
    yFmt='0.0"%"'
    yAxisTitle="biztanleria aktiboaren %"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8', '#64748b']}
    title="Langabezia-tasa adinaren arabera Espainian"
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
    title="25 urtetik beherakoen langabezia, {paro_ult[0]?.anio} (%)"
/>

Langabezia gehiago izateaz gain, lan egiten duten gazteek behin-behineko kontratu gehiago dituzte, aukeratu ez dituzten lanaldi partzial gehiago eta, unibertsitate-titulua badute, maizago aritzen dira hura eskatzen ez duten lanpostuetan. 2022ko lan-erreformak behin-behinekotasuna murriztu zuen adin guztietan.

<LineChart
    data={temporalidad}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="soldatapekoen %"
    seriesColors={{'España, 15 a 29 años': '#b91c1c', 'España, 25 a 54 años': '#fca5a5', 'Media UE-27, 15 a 29 años': '#1d4ed8', 'Media UE-27, 25 a 54 años': '#93c5fd'}}
    title="Behin-behineko kontratua duten soldatapekoak adinaren arabera (%)"
/>

<DataTable data={empleo_tabla} rows=all>
    <Column id=indicador title="Adierazlea"/>
    <Column id=jovenes title="Gazteak"/>
    <Column id=espana_jovenes title="Espainia, gazteak" fmt='0.0"%"'/>
    <Column id=ue_jovenes title="EB-27, gazteak" fmt='0.0"%"'/>
    <Column id=referencia title="Konparazioa"/>
    <Column id=espana_referencia title="Espainia" fmt='0.0"%"'/>
    <Column id=ue_referencia title="EB-27" fmt='0.0"%"'/>
    <Column id=anio title="Urtea" fmt='0'/>
</DataTable>

Nahi gabeko lanaldi partziala: lanaldi partzialean lan egiten dutenen %, lanaldi osoko lanik aurkitzen ez dutelako. Gainkualifikazioa: maila hori eskatzen ez duten lanpostuetan ari diren goi-mailako tituludunen %. Lan-merkatuari buruz gehiago [Langabezia](/eu/economia/paro) atalean.

## Zenbat kobratzen dute adinaren arabera?

Langile bakoitzaren urteko batez besteko irabazia, INEren Soldata Egituraren Urteko Inkestaren arabera, {urteko(salarios_ult[0]?.anio_base)} eurotan. {urtean(salarios_ult[0]?.anio)} 25 eta 29 urte bitarteko langile batek batez beste **{formatNumber(salarios_ult[0]?.real_ult, 0)} €** irabazi zituen ({formatNumber(salarios_ult[0]?.nominal_ult, 0)} € korronte), 50-54 urteko batek irabazten zuenaren % {formatNumber(salarios_ult[0]?.rel_ult, 0)}; 2008an % {formatNumber(salarios_ult[0]?.rel_2008, 0)} zen.

<LineChart
    data={salarios_series}
    x=anio_txt
    y=salario_medio_eur_real
    series=grupo_edad
    yFmt='#,##0" €"'
    yAxisTitle="€ urtean, {urteko(salarios_ult[0]?.anio_base)} eurotan"
    colorPalette={['#64748b', '#f59e0b', '#b91c1c', '#0f766e', '#1d4ed8']}
    title="Urteko batez besteko irabazi erreala adinaren arabera"
/>

**Lan propioa: belaunaldi bakoitzak zein soldatarekin hasten duen.** Urtero, 25-29 urteko taldea pertsona desberdinek osatzen dute: 2008an, {salarios_25_29[0]?.nacidos_hacia} inguruan jaiotakoek; {urtean(salarios_ult[0]?.anio)}, {salarios_25_29.slice(-1)[0]?.nacidos_hacia} inguruan jaiotakoek. Indizeak haien soldata erreala 2008ko talde berarenarekin alderatzen du (= 100). Hondoa {urtean(salarios_ult[0]?.anio_min)} jo zuen, {formatNumber(salarios_ult[0]?.indice_min, 1)}rekin: urte hartan adin hori zutenek, termino errealetan, 2008an adin bera zutenek baino % {formatNumber(100 - salarios_ult[0]?.indice_min, 0)} gutxiago kobratzen zuten. {urtean(salarios_ult[0]?.anio)} indizea {formatNumber(salarios_ult[0]?.indice_ult, 1)} zen, eta langile guztiena, {formatNumber(salarios_ult[0]?.indice_total_ult, 1)}.

<LineChart
    data={salarios_indices}
    x=anio_txt
    y=indice_real_2008
    series=grupo_edad
    yFmt='0'
    yAxisTitle="indizea, 2008 = 100"
    startingAtZero={false}
    colorPalette={['#64748b', '#f59e0b', '#b91c1c', '#1d4ed8']}
    title="Adin-talde bakoitzaren soldata erreala 2008ko talde berarekin alderatuta (2008 = 100)"
/>

Inkestak lan egiten duenak kobratzen duena neurtzen du, ez langabezian dagoenak kobratzen ez duena. Soldaten bilakaera orokorra [Soldatak](/eu/economia/salarios) atalean dago.

## Errenta eta pobrezia: adinekoek gazteak gainditu dituzte

Errenta erabilgarri baliokideak etxeko diru-sarrera guztiak (soldatak, pentsioak, prestazioak) eta etxearen tamaina hartzen ditu kontuan. 2008an 18-24 urteko gazte batek errenta nazionalaren medianaren % {formatNumber(renta_ult[0]?.joven_2008, 0)}eko errenta mediana zuen, eta 65 urtetik gorako batek, % {formatNumber(renta_ult[0]?.mayor_2008, 0)}. {urtean(renta_ult[0]?.anio)} posizioak alderantzikatuta zeuden: **% {formatNumber(renta_ult[0]?.joven_ult, 0)} gazteek eta % {formatNumber(renta_ult[0]?.mayor_ult, 0)} adinekoek** ({formatNumber(renta_ult[0]?.joven_eur, 0)} € eta {formatNumber(renta_ult[0]?.mayor_eur, 0)} € urtean, {urteko(renta_ult[0]?.anio_base)} eurotan).

<LineChart
    data={renta_es}
    x=anio_txt
    y=renta_relativa_pct
    series=grupo_edad
    yFmt='0'
    yAxisTitle="biztanleria osoaren errenta medianaren %"
    startingAtZero={false}
    colorPalette={['#b91c1c', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Adin bakoitzaren errenta mediana biztanleria osoarenarekin alderatuta Espainian (100 = berdin)"
/>

{urtean(pobreza_ult[0]?.anio)} 16-29 urteko gazteen % {formatNumber(pobreza_ult[0]?.es_joven, 1)} pobrezia-arriskuan zegoen, 65 urtetik gorakoen % {formatNumber(pobreza_ult[0]?.es_mayor, 1)}ren aldean. 2008an alderantziz zen: gazteen % {formatNumber(pobreza_ult[0]?.es_joven_2008, 1)} eta adinekoen % {formatNumber(pobreza_ult[0]?.es_mayor_2008, 1)}. EB-27n, % {formatNumber(pobreza_ult[0]?.ue_joven, 1)} eta % {formatNumber(pobreza_ult[0]?.ue_mayor, 1)}.

<LineChart
    data={pobreza}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="pobrezia-arriskuan dagoen %"
    seriesColors={{'España, 16 a 29 años': '#b91c1c', 'España, 65 años o más': '#1d4ed8', 'Media UE-27, 16 a 29 años': '#fca5a5', 'Media UE-27, 65 años o más': '#93c5fd'}}
    title="Gazteen eta adinekoen pobrezia-arriskuko tasa (%)"
/>

Pobrezia-tasa erlatiboa da: urte bakoitzeko errenta medianaren % 60 baino gutxiago dutenak zenbatzen ditu. Krisian soldatak jaitsi eta pentsioak mantendu zirenean, atalasea jaitsi zen eta pentsiodun asko haren gainetik geratu ziren. Adinaren eta erkidegoaren araberako errenta-datu gehiago [Errenta, pobrezia eta desberdintasuna](/eu/sociedad/desigualdad) atalean.

## Etxebizitza: jabeak izatetik maizter izatera

Etxebizitzaren edukitza-erregimena etxeko erreferentziazko pertsonaren adinaren arabera (INEren Bizi Baldintzen Inkesta). {urtean(propiedad_ult[0]?.anio)} 16-29 urteko norbaitek gidatutako etxeen **% {formatNumber(propiedad_ult[0]?.joven_ult, 0)}** zen bere etxebizitzaren jabe, {urtean(propiedad_ult[0]?.anio_hace15)} % {formatNumber(propiedad_ult[0]?.joven_hace15, 0)}; % {formatNumber(propiedad_ult[0]?.alquiler_joven, 0)} merkatu-prezioko alokairuan bizi zen. 65 urtetik gorakoen etxeen artean, % {formatNumber(propiedad_ult[0]?.mayor_ult, 0)} zen jabe.

<BarChart
    data={tenencia_ult}
    x=grupo_edad
    y=hogares
    series=regimen
    type=stacked100
    sort=false
    swapXY=true
    colorPalette={['#1d4ed8', '#93c5fd', '#b91c1c', '#fca5a5', '#94a3b8']}
    title="Etxeak edukitza-erregimenaren eta erreferentziazko pertsonaren adinaren arabera, {propiedad_ult[0]?.anio}"
/>

<LineChart
    data={propiedad}
    x=anio_txt
    y=hogares_pct
    series=grupo_edad
    yFmt='0"%"'
    yAxisTitle="jabe diren etxeen %"
    colorPalette={['#64748b', '#b91c1c', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Beren etxebizitzaren jabe diren etxeak erreferentziazko pertsonaren adinaren arabera (%)"
/>

Etxebizitzaren kostuaren gainkargak neurtzen du zenbat pertsona bizi diren beren errenta erabilgarriaren % 40 baino gehiago etxebizitzara bideratzen duten etxeetan (alokairua edo hipoteka, hornidurak, komunitatea).

<LineChart
    data={sobrecarga}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="biztanleriaren %"
    seriesColors={{'España, 15 a 29 años': '#b91c1c', 'España, 65 años o más': '#1d4ed8', 'Media UE-27, 15 a 29 años': '#fca5a5', 'Media UE-27, 65 años o más': '#93c5fd'}}
    title="Etxebizitzaren kostuaren gainkarga gazteetan eta adinekoetan (%)"
/>

Prezioak, alokairuak eta erosteko ahalegina [Etxebizitza](/eu/vivienda) atalean eta [Etxebizitzaren eta soldaten arteko arrakala](/eu/analisis/brecha-vivienda-salarios) analisian.

## Zein adinetara doa gastu publikoa?

Administrazio publiko guztien gastua funtzioen arabera (Eurostaten COFOG sailkapena), {urtean(gasto_es_ult[0]?.anio)}. Espainiak BPGaren % {formatNumber(gasto_es_ult[0]?.vejez_pib_pct, 1)} bideratu zuen zahartzarora (EB-27: % {formatNumber(gasto_es_ult[0]?.ue_vejez, 1)}) eta % {formatNumber(gasto_es_ult[0]?.es_jovenes_pib, 1)} hezkuntzara, familia eta seme-alabetara eta etxebizitzara (EB-27: % {formatNumber(gasto_es_ult[0]?.ue_jovenes_pib, 1)}).

<BarChart
    data={gasto_funciones}
    x=funcion
    y=pib
    series=territorio
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="BPGaren %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Gastu publikoa funtzioaren arabera, {gasto_es_ult[0]?.anio} (BPGaren %)"
/>

**Lan propioa: adin bakoitzeko pertsona bakoitzeko gastua.** Zahartzaroko gastua 65 urteko edo gehiagoko biztanleriaz zatituz gero, eta hezkuntza, familia eta etxebizitzakoa 30 urtetik beherako biztanleriaz, {urtean(gasto_es_ult[0]?.anio)} sektore publiko espainiarrak {formatNumber(gasto_es_ult[0]?.gasto_mayores_eur_hab_real, 0)} € gastatu zituen adineko bakoitzeko eta {formatNumber(gasto_es_ult[0]?.gasto_jovenes_eur_hab_real, 0)} € gazte bakoitzeko ({urteko(gasto_es_ult[0]?.anio_base)} eurotan): **{formatNumber(gasto_es_ult[0]?.gasto_mayores_jovenes_ratio, 1)} aldiz gehiago** adineko bakoitzeko, EB-27ko batez bestekoaren {formatNumber(gasto_es_ult[0]?.ue_ratio, 1)} aldiz aldean. Hurbilketa bat da: hezkuntza-gastuaren zati bat helduetara doa eta zahartzaroko gastuaren zati bat 65 urtetik beherako erretiratuetara. Ez du osasuna barne hartzen, adin guztien artean banatzen baita.

<LineChart
    data={gasto_ratio}
    x=anio_txt
    y=gasto_mayores_jovenes_ratio
    series=territorio
    yFmt='0.0'
    yAxisTitle="aldiz"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Gastu publikoa 65 urtetik gorako bakoitzeko / 30 urtetik beherako bakoitzeko (aldiz)"
/>

Pentsioen xehetasuna [Pentsioak](/eu/cuentas-publicas/pensiones) atalean dago eta hezkuntzarena [Hezkuntza](/eu/sociedad/educacion) atalean.

## Atzerrira joaten dira?

Espainiarren emigrazioak atzerrira adinaren arabera, Espainian bizi diren adin horretako 1.000 espainiar bakoitzeko (INEren Migrazio Estatistika, Eurostatek jasoa). {urtean(migra_ult[0]?.anio)} 20-34 urteko {formatNumber(migra_ult[0]?.emig_20_34, 0)} espainiar joan ziren; 25-29 urtekoen artean, tasa 1.000ko {formatNumber(migra_ult[0]?.tasa_25_29, 1)} izan zen. Gutxieneko bat da: erroldan baja ematen dutenak baino ez ditu zenbatzen.

<LineChart
    data={migra_es}
    x=anio_txt
    y=emigraciones_por_1000_hab
    series=grupo_edad
    yFmt='0.0'
    yAxisTitle="emigrazioak adin horretako 1.000 espainiarreko"
    colorPalette={['#f59e0b', '#b91c1c', '#1d4ed8', '#0f766e', '#64748b']}
    title="Espainiarren emigrazioa atzerrira adinaren arabera (adin horretako 1.000 biztanleko)"
/>

<LineChart
    data={migra_paises}
    x=anio_txt
    y=emigraciones_por_1000_hab
    series=pais
    yFmt='0.0'
    yAxisTitle="25-29 urteko 1.000 herritarreko"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e', 'Grecia': '#a855f7', 'Irlanda': '#22c55e'}}
    title="25-29 urteko herritarren emigrazioa: Espainia eta konparazio-herrialdeak (1.000ko)"
/>

Herrialde bakoitzak bere erara erregistratzen du emigrazioa (biztanle-erregistroak, inkestak); beraz, herrialdeen arteko konparazioa orientagarria da. Immigrazioa eta atzerriko biztanleria [Immigrazioa](/eu/sociedad/inmigracion) atalean daude.

## Zenbat pisatzen dute hauteskundeetan?

Belaunaldi bakoitzaren pisua 20 urteko edo gehiagoko helduen artean. {urtean(electoral_ult[0]?.anio_ini)} 20-29 urteko espainiarrak % {formatNumber(electoral_ult[0]?.jov_ini, 1)} ziren eta 65 urtekoak edo gehiagokoak, % {formatNumber(electoral_ult[0]?.may_ini, 1)}. {urtean(electoral_ult[0]?.anio)}, **% {formatNumber(electoral_ult[0]?.jov_ult, 1)} % {formatNumber(electoral_ult[0]?.may_ult, 1)}ren aldean**. INEren proiekzioen arabera, 2050ean 65 urtetik gorakoak bizilagun helduen % {formatNumber(electoral_ult[0]?.may_2050, 1)} izango dira eta 20-29 urtekoak, % {formatNumber(electoral_ult[0]?.jov_2050, 1)}.

<LineChart
    data={electoral}
    x=anio_txt
    y=cuota_pct
    series=linea
    yFmt='0"%"'
    yAxisTitle="20 urteko edo gehiagoko biztanleriaren %"
    seriesColors={{'Españoles, 20 a 29 años': '#b91c1c', 'Españoles, 65 años o más': '#1d4ed8', 'Residentes, 20 a 29 años': '#fca5a5', 'Residentes, 65 años o más': '#93c5fd', 'Residentes (proyección), 20 a 29 años': '#f59e0b', 'Residentes (proyección), 65 años o más': '#0f766e'}}
    title="20-29 urteko gazteak eta 65 urtetik gorakoak helduen artean (%)"
/>

Espainian bizi diren espainiarrak hauteskunde orokorretako hautesle-erroldaren hurbilketa dira; erroldak atzerrian bizi diren espainiarrak ere (CERA) hartzen ditu. 20 urtetik abiatzen da, nazionalitatearen araberako estatistikak bost urteko taldeak baino ez dituelako ematen. Hauteskundeen emaitzak [Hauteskundeak](/eu/sociedad/elecciones) atalean daude.

## Belaunaldien arteko arrakalaren indizea

**Lan propioa, Eurostaten datuetatik abiatuta.** Herrialde eta urte bakoitzerako, indizeak 65 urtetik gorakoak eta gazteak alderatzen ditu lau gauzatan: errenta mediana, pobrezia-arriskua, etxebizitzaren kostuaren gainkarga eta pertsona bakoitzeko gastu publikoa. Osagai bakoitza adinekoak zenbat aldiz hobeto dauden adierazten da (1 = berdintasuna), eta indizea horien batez besteko geometrikoa da. {urtean(brecha_ult[0]?.anio)} Espainiako indizea **{formatNumber(brecha_ult[0]?.es, 2)}** izan zen, EB-27ko {formatNumber(brecha_ult[0]?.ue, 2)}ko batez bestekoaren aldean ({brecha_ult[0]?.paises} herrialdetatik {brecha_ult[0]?.puesto}. postua, arrakala handienetik txikienera). Espainiako maximoa {formatNumber(brecha_ult[0]?.es_max, 2)} izan zen, {urtean(brecha_ult[0]?.anio_max)}. Metodoa [docs/elaboracion-propia/jovenes.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/jovenes.md) fitxategian dago.

<LineChart
    data={brecha_indice}
    x=anio_txt
    y=ventaja_mayores
    series=territorio
    yFmt='0.00'
    yAxisTitle="aldiz (1 = berdintasuna)"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Belaunaldien arteko arrakalaren indizea: 65 urtetik gorakoen abantaila gazteen gainean"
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
    title="Belaunaldien arteko arrakalaren indizea herrialdeka, {brecha_ult[0]?.anio}"
/>

Indizearen osagaiak Espainian, {urtean(brecha_ult[0]?.anio)}. Etxebizitzaren jabetza Espainiarako baino ez dago (INE) eta ez da indizean sartzen.

<DataTable data={brecha_componentes} rows=all>
    <Column id=componente title="Osagaia"/>
    <Column id=grupo_jovenes title="Gazteak"/>
    <Column id=valor_jovenes title="Balioa, gazteak" fmt='#,##0.0'/>
    <Column id=valor_mayores title="Balioa, 65 urtetik gorakoak" fmt='#,##0.0'/>
    <Column id=espana title="Adinekoen abantaila, Espainia" fmt='0.00'/>
    <Column id=media_ue title="EB-27ko batez bestekoa" fmt='0.00'/>
    <Column id=espana_2008 title="Espainia 2008an" fmt='0.00'/>
</DataTable>

Balioak: errenta eurotan urtean, pobrezia eta gainkarga %-tan, gastua eurotan pertsona bakoitzeko eta jabetza etxeen %-tan. Adinaren araberako aberastasun metatua etxeen aberastasunaren orrian dago.

---

**Iturriak:** Eurostat: [emantzipazioaren batez besteko adina, yth_demo_030](https://ec.europa.eu/eurostat/databrowser/view/yth_demo_030/default/table); [gurasoekin bizi diren gazteak, ilc_lvps08](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvps08/default/table); [langabezia adinaren arabera, une_rt_a](https://ec.europa.eu/eurostat/databrowser/view/une_rt_a/default/table); [behin-behinekotasuna adinaren arabera, lfsa_etpgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_etpgan/default/table); [nahi gabeko lanaldi partziala, lfsa_eppgai](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eppgai/default/table); [gainkualifikazioa, lfsa_eoqgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eoqgan/default/table); [pobrezia-arriskua adinaren arabera, ilc_li02](https://ec.europa.eu/eurostat/databrowser/view/ilc_li02/default/table); [errenta mediana adinaren arabera, ilc_di03](https://ec.europa.eu/eurostat/databrowser/view/ilc_di03/default/table); [etxebizitzaren kostuaren gainkarga, ilc_lvho07a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07a/default/table); [gastu publikoa funtzioen arabera, gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table); [biztanleria adinaren arabera, demo_pjangroup](https://ec.europa.eu/eurostat/databrowser/view/demo_pjangroup/default/table); emigrazioa, immigrazioa eta biztanleria nazionalitatearen eta adinaren arabera ([migr_emi1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_emi1ctz/default/table), [migr_imm1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_imm1ctz/default/table), [migr_pop1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_pop1ctz/default/table)). INE: [Soldata Egituraren Urteko Inkesta, irabazia adinaren arabera](https://www.ine.es/jaxiT3/Tabla.htm?t=28189); [Bizi Baldintzen Inkesta, etxebizitzaren edukitza adinaren arabera](https://www.ine.es/jaxiT3/Tabla.htm?t=9994); [Biztanleriaren Estatistika Jarraitua nazionalitatearen eta adinaren arabera](https://www.ine.es/jaxiT3/Tabla.htm?t=59585); [Biztanleria-proiekzioak](https://www.ine.es/jaxiT3/Tabla.htm?t=36643).

**Oharrak:** euro konstanteak INEren KPIarekin (soldatak) edo herrialde bakoitzaren KPIHarekin (errenta eta gastua). Diru-sarreren inkestetan (EU-SILC, ECV) urtea inkestarena da eta errenta, aurreko urtekoa. Eurostaten serieek etenak dituzte metodologia-aldaketengatik (2021eko BJA, 2004ko eta 2008ko SILC); lotu gabe erakusten dira. Gazteen adin-taldeak taula batetik bestera aldatzen dira, estatistika bakoitzak bereak argitaratzen dituelako. Belaunaldien arteko arrakalaren indizea eta adin bakoitzeko pertsona bakoitzeko gastua SpainFactsen lan propioa dira.
