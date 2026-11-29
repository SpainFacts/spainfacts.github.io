---
title: "Joves: la bretxa entre generacions"
description: "El que separa els joves dels grans a Espanya davant la UE: edat d'emancipació, atur i temporalitat per edat, salaris reals per edat, renda i pobresa, habitatge, despesa pública per edat, emigració, pes electoral i índex de bretxa generacional."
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

# 🧑‍🎓 Joves: la bretxa entre generacions

Què separa avui els joves dels grans a Espanya i com ha canviat des de la crisi del 2008: a quina edat se'n van de casa, quant d'atur i quanta temporalitat tenen, quant cobren, quanta renda els queda, si poden comprar un habitatge, quanta despesa pública va a cada edat, quants emigren i quant pesen a les urnes. Cada dada es compara amb la mitjana de la UE i amb Alemanya, França, Itàlia i Portugal. Els euros van **descomptada la inflació**. Al final, un **índex de bretxa generacional** d'elaboració pròpia resumeix en una xifra quant millor estan els majors de 65 anys que els joves.

<Grid cols=4>
    <KpiCard
        title="Edat mitjana d'emancipació"
        value={emancipacion_ult[0]?.es_edad}
        formattedValue="{formatNumber(emancipacion_ult[0]?.es_edad, 1)} anys"
        period="{emancipacion_ult[0]?.anio} · mitjana UE-27: {formatNumber(emancipacion_ult[0]?.ue_edad, 1)} anys"
        direction="positive-down"
        source="Eurostat"
        sparklineData={emancipacion_es.map(d => ({...d, y: d.edad_emancipacion_anios}))}
    />
    <KpiCard
        title="Atur dels menors de 25 anys"
        value={paro_ult[0]?.es_15_24}
        formattedValue="{formatNumber(paro_ult[0]?.es_15_24, 1)} %"
        period="{paro_ult[0]?.anio} · 15 a 24 anys · mitjana UE-27: {formatNumber(paro_ult[0]?.ue_15_24, 1)} %"
        direction="positive-down"
        source="Eurostat (EPA)"
        sparklineData={paro_es_menor25.map(d => ({...d, y: d.valor_pct}))}
    />
    <KpiCard
        title="Salari real als 25-29 anys"
        value={salarios_ult[0]?.indice_ult}
        formattedValue="{formatNumber(salarios_ult[0]?.indice_ult, 1)}"
        period="{salarios_ult[0]?.anio}, índex 2008 = 100 · {formatNumber(salarios_ult[0]?.real_ult, 0)} € l'any en euros de {salarios_ult[0]?.anio_base}"
        direction="positive-up"
        source="INE (elaboració pròpia)"
        sparklineData={salarios_25_29.map(d => ({...d, y: d.indice_real_2008}))}
    />
    <KpiCard
        title="Índex de bretxa generacional"
        value={brecha_ult[0]?.es}
        formattedValue="{formatNumber(brecha_ult[0]?.es, 2)}"
        period="{brecha_ult[0]?.anio} · 1 = igualtat · mitjana UE-27: {formatNumber(brecha_ult[0]?.ue, 2)}"
        direction="positive-down"
        source="Elaboració pròpia (Eurostat)"
        sparklineData={brecha_es.map(d => ({...d, y: d.ventaja_mayores}))}
    />
</Grid>

## A quina edat se'n van de casa?

El {emancipacion_ult[0]?.anio} els joves espanyols deixaven la llar dels pares, de mitjana, als **{formatNumber(emancipacion_ult[0]?.es_edad, 1)} anys**, davant de {formatNumber(emancipacion_ult[0]?.ue_edad, 1)} de mitjana a la UE-27; el 2008 ho feien als {formatNumber(emancipacion_ult[0]?.es_edad_2008, 1)}. Espanya és el país número {emancipacion_ult[0]?.puesto} de {emancipacion_ult[0]?.paises} de la UE amb l'emancipació més tardana. És una edat estimada per Eurostat a partir de l'Enquesta de Població Activa: l'edat a la qual la meitat dels joves ja no viu amb els pares.

<LineChart
    data={emancipacion}
    x=anio_txt
    y=edad_emancipacion_anios
    series=territorio
    yFmt='0.0'
    yAxisTitle="anys"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Edat mitjana a la qual els joves deixen la llar familiar"
/>

El {padres_ult[0]?.anio}, el **{formatNumber(padres_ult[0]?.es_25_29, 0)} %** dels espanyols de 25 a 29 anys vivia amb els pares ({formatNumber(padres_ult[0]?.es_25_29_2008, 0)} % el 2008), davant del {formatNumber(padres_ult[0]?.ue_25_29, 0)} % a la UE-27. Entre els de 18 a 34 anys, el {formatNumber(padres_ult[0]?.es_18_34, 0)} % ({formatNumber(padres_ult[0]?.ue_18_34, 0)} % a la UE).

<BarChart
    data={padres_paises}
    x=pais
    y=viven_padres_25_29_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Joves de 25 a 29 anys que viuen amb els pares el {padres_ult[0]?.anio} (%)"
/>

<LineChart
    data={emancipacion}
    x=anio_txt
    y=viven_padres_25_29_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% dels de 25 a 29 anys"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Joves de 25 a 29 anys que viuen amb els pares (%)"
/>

Els naixements i l'edat a la qual es té el primer fill són a [Natalitat](/ca/demografia/natalidad) i l'estructura de la població a [Estructura per edats](/ca/demografia/estructura-edades).

## Troben feina?

El {paro_ult[0]?.anio} la taxa d'atur dels menors de 25 anys va ser del **{formatNumber(paro_ult[0]?.es_15_24, 1)} %**, {formatNumber(paro_ult[0]?.es_15_24 / paro_ult[0]?.es_total, 1)} vegades la del conjunt de la població activa ({formatNumber(paro_ult[0]?.es_total, 1)} %), davant del {formatNumber(paro_ult[0]?.ue_15_24, 1)} % de mitjana a la UE-27. El màxim de la sèrie va ser del {formatNumber(paro_ult[0]?.es_max, 1)} % el {paro_ult[0]?.anio_max}. Entre els 15 i els 29 anys, l'atur era del {formatNumber(paro_ult[0]?.es_15_29, 1)} %. La taxa d'atur es calcula sobre els qui treballen o busquen feina: molts joves estudien i no compten com a actius.

<LineChart
    data={paro_es}
    x=anio_txt
    y=valor_pct
    series=grupo_edad
    yFmt='0.0"%"'
    yAxisTitle="% de la població activa"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8', '#64748b']}
    title="Taxa d'atur per edat a Espanya"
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
    title="Atur dels menors de 25 anys el {paro_ult[0]?.anio} (%)"
/>

A més de més atur, els joves que treballen ho fan amb més contractes temporals, més jornades parcials que no han triat i, si tenen títol universitari, més sovint en llocs que no el requereixen. La reforma laboral del 2022 va reduir la temporalitat en totes les edats.

<LineChart
    data={temporalidad}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="% dels assalariats"
    seriesColors={{'España, 15 a 29 años': '#b91c1c', 'España, 25 a 54 años': '#fca5a5', 'Media UE-27, 15 a 29 años': '#1d4ed8', 'Media UE-27, 25 a 54 años': '#93c5fd'}}
    title="Assalariats amb contracte temporal per edat (%)"
/>

<DataTable data={empleo_tabla} rows=all>
    <Column id=indicador title="Indicador"/>
    <Column id=jovenes title="Joves"/>
    <Column id=espana_jovenes title="Espanya, joves" fmt='0.0"%"'/>
    <Column id=ue_jovenes title="UE-27, joves" fmt='0.0"%"'/>
    <Column id=referencia title="Comparació"/>
    <Column id=espana_referencia title="Espanya" fmt='0.0"%"'/>
    <Column id=ue_referencia title="UE-27" fmt='0.0"%"'/>
    <Column id=anio title="Any" fmt='0'/>
</DataTable>

Parcialitat involuntària: % dels qui treballen a temps parcial perquè no troben una feina a jornada completa. Sobrequalificació: % de titulats superiors ocupats en feines que no requereixen aquest nivell. Més sobre el mercat de treball a [Atur](/ca/economia/paro).

## Quant cobren segons l'edat?

Guany mitjà anual per treballador segons l'Enquesta anual d'estructura salarial de l'INE, en euros de {salarios_ult[0]?.anio_base}. El {salarios_ult[0]?.anio} un treballador de 25 a 29 anys va guanyar de mitjana **{formatNumber(salarios_ult[0]?.real_ult, 0)} €** ({formatNumber(salarios_ult[0]?.nominal_ult, 0)} € corrents), el {formatNumber(salarios_ult[0]?.rel_ult, 0)} % del que guanyava un de 50 a 54 anys; el 2008 era el {formatNumber(salarios_ult[0]?.rel_2008, 0)} %.

<LineChart
    data={salarios_series}
    x=anio_txt
    y=salario_medio_eur_real
    series=grupo_edad
    yFmt='#,##0" €"'
    yAxisTitle="€ l'any, euros de {salarios_ult[0]?.anio_base}"
    colorPalette={['#64748b', '#f59e0b', '#b91c1c', '#0f766e', '#1d4ed8']}
    title="Guany mitjà anual real per edat"
/>

**Elaboració pròpia: el salari amb què comença cada generació.** Cada any, el grup de 25 a 29 anys el formen persones diferents: el 2008, els nascuts cap al {salarios_25_29[0]?.nacidos_hacia}; el {salarios_ult[0]?.anio}, els nascuts cap al {salarios_25_29.slice(-1)[0]?.nacidos_hacia}. L'índex compara el seu salari real amb el del mateix grup el 2008 (= 100). Va tocar fons el {salarios_ult[0]?.anio_min}, amb {formatNumber(salarios_ult[0]?.indice_min, 1)}: qui tenia aquesta edat aquell any cobrava en termes reals un {formatNumber(100 - salarios_ult[0]?.indice_min, 0)} % menys que qui la tenia el 2008. El {salarios_ult[0]?.anio} l'índex era a {formatNumber(salarios_ult[0]?.indice_ult, 1)}, i el del conjunt dels treballadors, a {formatNumber(salarios_ult[0]?.indice_total_ult, 1)}.

<LineChart
    data={salarios_indices}
    x=anio_txt
    y=indice_real_2008
    series=grupo_edad
    yFmt='0'
    yAxisTitle="índex, 2008 = 100"
    startingAtZero={false}
    colorPalette={['#64748b', '#f59e0b', '#b91c1c', '#1d4ed8']}
    title="Salari real de cada grup d'edat davant del mateix grup el 2008 (2008 = 100)"
/>

L'enquesta mesura el que cobra qui treballa, no el que deixa de cobrar qui està a l'atur. L'evolució general dels sous és a [Salaris](/ca/economia/salarios).

## Renda i pobresa: els grans han avançat els joves

La renda disponible equivalent té en compte tots els ingressos de la llar (sous, pensions, prestacions) i la seva mida. El 2008 un jove de 18 a 24 anys tenia una renda mediana del {formatNumber(renta_ult[0]?.joven_2008, 0)} % de la mediana nacional i un major de 65, del {formatNumber(renta_ult[0]?.mayor_2008, 0)} %. El {renta_ult[0]?.anio} les posicions s'havien invertit: **{formatNumber(renta_ult[0]?.joven_ult, 0)} % els joves i {formatNumber(renta_ult[0]?.mayor_ult, 0)} % els grans** ({formatNumber(renta_ult[0]?.joven_eur, 0)} € i {formatNumber(renta_ult[0]?.mayor_eur, 0)} € l'any en euros de {renta_ult[0]?.anio_base}).

<LineChart
    data={renta_es}
    x=anio_txt
    y=renta_relativa_pct
    series=grupo_edad
    yFmt='0'
    yAxisTitle="% de la renda mediana de tota la població"
    startingAtZero={false}
    colorPalette={['#b91c1c', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Renda mediana de cada edat davant la de tota la població a Espanya (100 = igual)"
/>

El {pobreza_ult[0]?.anio} el {formatNumber(pobreza_ult[0]?.es_joven, 1)} % dels joves de 16 a 29 anys era en risc de pobresa, davant del {formatNumber(pobreza_ult[0]?.es_mayor, 1)} % dels majors de 65. El 2008 era al revés: {formatNumber(pobreza_ult[0]?.es_joven_2008, 1)} % dels joves i {formatNumber(pobreza_ult[0]?.es_mayor_2008, 1)} % dels grans. A la UE-27, {formatNumber(pobreza_ult[0]?.ue_joven, 1)} % i {formatNumber(pobreza_ult[0]?.ue_mayor, 1)} %.

<LineChart
    data={pobreza}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="% en risc de pobresa"
    seriesColors={{'España, 16 a 29 años': '#b91c1c', 'España, 65 años o más': '#1d4ed8', 'Media UE-27, 16 a 29 años': '#fca5a5', 'Media UE-27, 65 años o más': '#93c5fd'}}
    title="Taxa de risc de pobresa de joves i grans (%)"
/>

La taxa de pobresa és relativa: compta els qui tenen menys del 60 % de la renda mediana de cada any. Quan durant la crisi van baixar els sous i les pensions es van mantenir, el llindar va baixar i molts pensionistes van quedar per sobre. Més dades de renda per edat i per comunitat a [Renda, pobresa i desigualtat](/ca/sociedad/desigualdad).

## Habitatge: de propietaris a llogaters

Règim de tinença de l'habitatge segons l'edat de la persona de referència de la llar (Enquesta de condicions de vida de l'INE). El {propiedad_ult[0]?.anio} el **{formatNumber(propiedad_ult[0]?.joven_ult, 0)} %** de les llars encapçalades per algú de 16 a 29 anys era propietari del seu habitatge, davant del {formatNumber(propiedad_ult[0]?.joven_hace15, 0)} % el {propiedad_ult[0]?.anio_hace15}; el {formatNumber(propiedad_ult[0]?.alquiler_joven, 0)} % vivia de lloguer a preu de mercat. Entre les llars de majors de 65 anys, el {formatNumber(propiedad_ult[0]?.mayor_ult, 0)} % era propietari.

<BarChart
    data={tenencia_ult}
    x=grupo_edad
    y=hogares
    series=regimen
    type=stacked100
    sort=false
    swapXY=true
    colorPalette={['#1d4ed8', '#93c5fd', '#b91c1c', '#fca5a5', '#94a3b8']}
    title="Llars per règim de tinença i edat de la persona de referència el {propiedad_ult[0]?.anio}"
/>

<LineChart
    data={propiedad}
    x=anio_txt
    y=hogares_pct
    series=grupo_edad
    yFmt='0"%"'
    yAxisTitle="% de llars propietàries"
    colorPalette={['#64748b', '#b91c1c', '#f59e0b', '#0f766e', '#1d4ed8']}
    title="Llars propietàries del seu habitatge segons l'edat de la persona de referència (%)"
/>

La sobrecàrrega del cost de l'habitatge mesura quantes persones viuen en llars que dediquen més del 40 % de la seva renda disponible a l'habitatge (lloguer o hipoteca, subministraments, comunitat).

<LineChart
    data={sobrecarga}
    x=anio_txt
    y=valor_pct
    series=serie
    yFmt='0"%"'
    yAxisTitle="% de la població"
    seriesColors={{'España, 15 a 29 años': '#b91c1c', 'España, 65 años o más': '#1d4ed8', 'Media UE-27, 15 a 29 años': '#fca5a5', 'Media UE-27, 65 años o más': '#93c5fd'}}
    title="Sobrecàrrega del cost de l'habitatge en joves i grans (%)"
/>

Preus, lloguers i esforç de compra a [Habitatge](/ca/vivienda) i a l'anàlisi [La bretxa entre habitatge i salaris](/ca/analisis/brecha-vivienda-salarios).

## A quines edats va la despesa pública?

Despesa de totes les administracions públiques per funcions (classificació COFOG d'Eurostat) el {gasto_es_ult[0]?.anio}. Espanya va dedicar a vellesa el {formatNumber(gasto_es_ult[0]?.vejez_pib_pct, 1)} % del PIB (UE-27: {formatNumber(gasto_es_ult[0]?.ue_vejez, 1)} %) i a educació, família i fills i habitatge, el {formatNumber(gasto_es_ult[0]?.es_jovenes_pib, 1)} % (UE-27: {formatNumber(gasto_es_ult[0]?.ue_jovenes_pib, 1)} %).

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
    title="Despesa pública per funció el {gasto_es_ult[0]?.anio} (% del PIB)"
/>

**Elaboració pròpia: despesa per persona de cada edat.** Si es divideix la despesa en vellesa entre la població de 65 anys o més, i la d'educació, família i habitatge entre la població menor de 30, el {gasto_es_ult[0]?.anio} el sector públic espanyol va gastar {formatNumber(gasto_es_ult[0]?.gasto_mayores_eur_hab_real, 0)} € per cada gran i {formatNumber(gasto_es_ult[0]?.gasto_jovenes_eur_hab_real, 0)} € per cada jove (euros de {gasto_es_ult[0]?.anio_base}): **{formatNumber(gasto_es_ult[0]?.gasto_mayores_jovenes_ratio, 1)} vegades més** per gran, davant de {formatNumber(gasto_es_ult[0]?.ue_ratio, 1)} vegades a la mitjana de la UE-27. És una aproximació: part de la despesa en educació va a adults i part de la despesa en vellesa a jubilats menors de 65 anys. No inclou la sanitat, que es reparteix entre totes les edats.

<LineChart
    data={gasto_ratio}
    x=anio_txt
    y=gasto_mayores_jovenes_ratio
    series=territorio
    yFmt='0.0'
    yAxisTitle="vegades"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Despesa pública per major de 65 anys / despesa per menor de 30 (vegades)"
/>

El detall de les pensions és a [Pensions](/ca/cuentas-publicas/pensiones) i el de l'educació a [Educació](/ca/sociedad/educacion).

## Se'n van a l'estranger?

Emigracions d'espanyols cap a l'estranger per edat, per cada 1.000 espanyols d'aquesta edat residents a Espanya (Estadística de migracions de l'INE, recollida per Eurostat). El {migra_ult[0]?.anio} van marxar {formatNumber(migra_ult[0]?.emig_20_34, 0)} espanyols de 20 a 34 anys; entre els de 25 a 29, la taxa va ser de {formatNumber(migra_ult[0]?.tasa_25_29, 1)} per 1.000. És un mínim: només compta els qui es donen de baixa del padró.

<LineChart
    data={migra_es}
    x=anio_txt
    y=emigraciones_por_1000_hab
    series=grupo_edad
    yFmt='0.0'
    yAxisTitle="emigracions per 1.000 espanyols d'aquesta edat"
    colorPalette={['#f59e0b', '#b91c1c', '#1d4ed8', '#0f766e', '#64748b']}
    title="Emigració d'espanyols a l'estranger per edat (per 1.000 habitants d'aquesta edat)"
/>

<LineChart
    data={migra_paises}
    x=anio_txt
    y=emigraciones_por_1000_hab
    series=pais
    yFmt='0.0'
    yAxisTitle="per 1.000 nacionals de 25 a 29 anys"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e', 'Grecia': '#a855f7', 'Irlanda': '#22c55e'}}
    title="Emigració de nacionals de 25 a 29 anys: Espanya i països de comparació (per 1.000)"
/>

Cada país registra l'emigració a la seva manera (registres de població, enquestes), així que la comparació entre països és orientativa. La immigració i la població estrangera són a [Immigració](/ca/sociedad/inmigracion).

## Quant pesen a les urnes?

Pes de cada generació entre els adults de 20 anys o més. El {electoral_ult[0]?.anio_ini} els espanyols de 20 a 29 anys eren el {formatNumber(electoral_ult[0]?.jov_ini, 1)} % i els de 65 o més, el {formatNumber(electoral_ult[0]?.may_ini, 1)} %. El {electoral_ult[0]?.anio}, **{formatNumber(electoral_ult[0]?.jov_ult, 1)} % davant de {formatNumber(electoral_ult[0]?.may_ult, 1)} %**. Segons les projeccions de l'INE, el 2050 els majors de 65 seran el {formatNumber(electoral_ult[0]?.may_2050, 1)} % dels residents adults i els de 20 a 29 anys, el {formatNumber(electoral_ult[0]?.jov_2050, 1)} %.

<LineChart
    data={electoral}
    x=anio_txt
    y=cuota_pct
    series=linea
    yFmt='0"%"'
    yAxisTitle="% de la població de 20 anys o més"
    seriesColors={{'Españoles, 20 a 29 años': '#b91c1c', 'Españoles, 65 años o más': '#1d4ed8', 'Residentes, 20 a 29 años': '#fca5a5', 'Residentes, 65 años o más': '#93c5fd', 'Residentes (proyección), 20 a 29 años': '#f59e0b', 'Residentes (proyección), 65 años o más': '#0f766e'}}
    title="Joves de 20 a 29 anys i majors de 65 entre els adults (%)"
/>

Els espanyols residents a Espanya són una aproximació al cens electoral de les eleccions generals, que inclou també els espanyols que viuen fora (CERA). Es parteix de 20 anys perquè l'estadística per nacionalitat només dona grups de cinc anys. Els resultats electorals són a [Eleccions](/ca/sociedad/elecciones).

## Índex de bretxa generacional

**Elaboració pròpia a partir d'Eurostat.** Per a cada país i any, l'índex compara els majors de 65 anys amb els joves en quatre coses: renda mediana, risc de pobresa, sobrecàrrega del cost de l'habitatge i despesa pública per persona. Cada component s'expressa com quantes vegades millor estan els grans (1 = igualtat), i l'índex és la seva mitjana geomètrica. El {brecha_ult[0]?.anio} l'índex d'Espanya va ser de **{formatNumber(brecha_ult[0]?.es, 2)}**, davant de {formatNumber(brecha_ult[0]?.ue, 2)} de mitjana a la UE-27 (lloc {brecha_ult[0]?.puesto} de {brecha_ult[0]?.paises} països, de més a menys bretxa). El màxim d'Espanya va ser {formatNumber(brecha_ult[0]?.es_max, 2)} el {brecha_ult[0]?.anio_max}. El mètode és a [docs/elaboracion-propia/jovenes.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/jovenes.md).

<LineChart
    data={brecha_indice}
    x=anio_txt
    y=ventaja_mayores
    series=territorio
    yFmt='0.00'
    yAxisTitle="vegades (1 = igualtat)"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Índex de bretxa generacional: avantatge dels majors de 65 sobre els joves"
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
    title="Índex de bretxa generacional per país el {brecha_ult[0]?.anio}"
/>

Components de l'índex a Espanya el {brecha_ult[0]?.anio}. La propietat de l'habitatge només hi és per a Espanya (INE) i no entra a l'índex.

<DataTable data={brecha_componentes} rows=all>
    <Column id=componente title="Component"/>
    <Column id=grupo_jovenes title="Joves"/>
    <Column id=valor_jovenes title="Valor, joves" fmt='#,##0.0'/>
    <Column id=valor_mayores title="Valor, majors de 65" fmt='#,##0.0'/>
    <Column id=espana title="Avantatge dels grans, Espanya" fmt='0.00'/>
    <Column id=media_ue title="Mitjana UE-27" fmt='0.00'/>
    <Column id=espana_2008 title="Espanya el 2008" fmt='0.00'/>
</DataTable>

Valors: renda en euros l'any, pobresa i sobrecàrrega en %, despesa en euros per persona i propietat en % de llars. La riquesa acumulada per edat és a la pàgina de riquesa de les llars.

---

**Fonts:** Eurostat: [edat mitjana d'emancipació, yth_demo_030](https://ec.europa.eu/eurostat/databrowser/view/yth_demo_030/default/table); [joves que viuen amb els pares, ilc_lvps08](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvps08/default/table); [atur per edat, une_rt_a](https://ec.europa.eu/eurostat/databrowser/view/une_rt_a/default/table); [temporalitat per edat, lfsa_etpgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_etpgan/default/table); [parcialitat involuntària, lfsa_eppgai](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eppgai/default/table); [sobrequalificació, lfsa_eoqgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eoqgan/default/table); [risc de pobresa per edat, ilc_li02](https://ec.europa.eu/eurostat/databrowser/view/ilc_li02/default/table); [renda mediana per edat, ilc_di03](https://ec.europa.eu/eurostat/databrowser/view/ilc_di03/default/table); [sobrecàrrega del cost de l'habitatge, ilc_lvho07a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07a/default/table); [despesa pública per funcions, gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table); [població per edat, demo_pjangroup](https://ec.europa.eu/eurostat/databrowser/view/demo_pjangroup/default/table); emigració, immigració i població per nacionalitat i edat ([migr_emi1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_emi1ctz/default/table), [migr_imm1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_imm1ctz/default/table), [migr_pop1ctz](https://ec.europa.eu/eurostat/databrowser/view/migr_pop1ctz/default/table)). INE: [Enquesta anual d'estructura salarial, guany per edat](https://www.ine.es/jaxiT3/Tabla.htm?t=28189); [Enquesta de condicions de vida, tinença de l'habitatge per edat](https://www.ine.es/jaxiT3/Tabla.htm?t=9994); [Estadística contínua de població per nacionalitat i edat](https://www.ine.es/jaxiT3/Tabla.htm?t=59585); [Projeccions de població](https://www.ine.es/jaxiT3/Tabla.htm?t=36643).

**Notes:** euros constants amb l'IPC de l'INE (salaris) o amb l'IPCA de cada país (renda i despesa). A les enquestes d'ingressos (EU-SILC, ECV) l'any és el de l'enquesta i la renda, la de l'any anterior. Les sèries d'Eurostat tenen trencaments per canvis de metodologia (EPA del 2021, SILC del 2004 i el 2008); s'ensenyen sense empalmar. Els grups d'edat dels joves canvien d'una taula a una altra perquè cada estadística publica els seus. L'índex de bretxa generacional i la despesa per persona de cada edat són elaboració pròpia de SpainFacts.
