---
title: "Hábitos de vida, drogas y salud mental"
description: "Tabaco, obesidad, alcohol, ejercicio y dieta de los españoles por comunidad y nivel de estudios desde 2006, consumo de drogas desde 1995, muertes por drogas, depresión, suicidio, interrupción voluntaria del embarazo y vacunación, con la comparación europea."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
</script>

```sql factores_es
SELECT
    anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    encuesta,
    sexo,
    fumadores_diarios_pct,
    obesidad_pct,
    sobrepeso_pct,
    exceso_peso_pct
FROM mother.habitos_factores_ccaa
WHERE nivel = 'pais'
ORDER BY anio, sexo
```

```sql factores_es_total
SELECT * FROM ${factores_es} WHERE sexo = 'Ambos sexos' ORDER BY anio
```

```sql factores_ult
SELECT
    u.anio,
    u.fumadores_diarios_pct AS fum,
    u.obesidad_pct AS obe,
    u.exceso_peso_pct AS exceso,
    p.fumadores_diarios_pct AS fum_2006,
    p.obesidad_pct AS obe_2006,
    h.fumadores_diarios_pct AS fum_h,
    m.fumadores_diarios_pct AS fum_m,
    h.obesidad_pct AS obe_h,
    m.obesidad_pct AS obe_m
FROM ${factores_es_total} u
LEFT JOIN ${factores_es_total} p ON p.anio = 2006
LEFT JOIN ${factores_es} h ON h.anio = u.anio AND h.sexo = 'Hombres'
LEFT JOIN ${factores_es} m ON m.anio = u.anio AND m.sexo = 'Mujeres'
ORDER BY u.anio DESC
LIMIT 1
```

```sql factores_series
SELECT anio_txt, 'Fumadores diarios' AS indicador, fumadores_diarios_pct AS pct FROM ${factores_es_total}
UNION ALL
SELECT anio_txt, 'Obesidad', obesidad_pct FROM ${factores_es_total}
UNION ALL
SELECT anio_txt, 'Sobrepeso (sin obesidad)', sobrepeso_pct FROM ${factores_es_total}
ORDER BY anio_txt, indicador
```

```sql fumadores_sexo
SELECT anio_txt, sexo, fumadores_diarios_pct FROM ${factores_es} WHERE sexo <> 'Ambos sexos' ORDER BY anio_txt, sexo
```

```sql ue_2019
SELECT
    cod_pais,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo,
    indicador,
    cod_edad,
    nivel_estudios,
    valor_pct
FROM mother.habitos_factores_ue
WHERE anio = 2019 AND sexo = 'Ambos sexos'
```

```sql fumadores_paises
SELECT territorio, grupo, valor_pct
FROM ${ue_2019}
WHERE indicador = 'fumadores_diarios' AND cod_edad = 'TOTAL' AND nivel_estudios = 'Total'
ORDER BY valor_pct DESC
```

```sql obesidad_serie
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    valor_pct
FROM mother.habitos_factores_ue
WHERE indicador = 'obesidad_serie' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, territorio
```

```sql obesidad_ue_ult
SELECT
    max(anio) AS anio,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM mother.habitos_factores_ue WHERE indicador = 'obesidad_serie' AND cod_pais = 'EU27_2020')) AS es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND anio = (SELECT max(anio) FROM mother.habitos_factores_ue WHERE indicador = 'obesidad_serie' AND cod_pais = 'EU27_2020')) AS ue
FROM mother.habitos_factores_ue
WHERE indicador = 'obesidad_serie' AND cod_pais = 'EU27_2020'
```

```sql comparativa_2019
SELECT
    k.orden,
    k.nombre AS indicador,
    max(u.valor_pct) FILTER (WHERE u.cod_pais = 'ES') AS espana,
    max(u.valor_pct) FILTER (WHERE u.cod_pais = 'EU27_2020') AS media_ue,
    max(u.valor_pct) FILTER (WHERE u.cod_pais = 'DE') AS alemania,
    max(u.valor_pct) FILTER (WHERE u.cod_pais = 'FR') AS francia,
    max(u.valor_pct) FILTER (WHERE u.cod_pais = 'IT') AS italia,
    max(u.valor_pct) FILTER (WHERE u.cod_pais = 'PT') AS portugal
FROM (VALUES
    ('fumadores_diarios', 'TOTAL', 1, 'Fuman a diario (15 años o más)'),
    ('obesidad', 'Y_GE18', 2, 'Obesidad (18 años o más)'),
    ('exceso_peso', 'Y_GE18', 3, 'Sobrepeso u obesidad (18 años o más)'),
    ('alcohol_diario', 'TOTAL', 4, 'Beben alcohol a diario'),
    ('alcohol_semanal', 'TOTAL', 5, 'Beben alcohol cada semana, no a diario'),
    ('actividad_aerobica', 'TOTAL', 6, 'Hacen al menos 150 minutos de ejercicio aeróbico a la semana'),
    ('fruta_verdura_5', 'TOTAL', 7, 'Comen 5 raciones de fruta y verdura al día'),
    ('sintomas_depresivos', 'TOTAL', 8, 'Tienen síntomas depresivos'),
    ('depresion_cronica', 'TOTAL', 9, 'Declaran depresión crónica')
) AS k(indicador, edad, orden, nombre)
JOIN mother.habitos_factores_ue u
  ON u.indicador = k.indicador AND u.cod_edad = k.edad AND u.anio = 2019 AND u.sexo = 'Ambos sexos' AND u.nivel_estudios = 'Total'
GROUP BY k.orden, k.nombre
ORDER BY k.orden
```

```sql ccaa_ult
SELECT
    f.cod,
    f.nombre AS comunidad,
    t.ruta,
    f.anio,
    f.fumadores_diarios_pct,
    f.obesidad_pct,
    f.exceso_peso_pct
FROM mother.habitos_factores_ccaa f
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = f.cod
WHERE f.nivel = 'ccaa' AND f.sexo = 'Ambos sexos'
  AND f.anio = (SELECT max(anio) FROM mother.habitos_factores_ccaa)
ORDER BY f.fumadores_diarios_pct DESC
```

```sql ccaa_extremos
SELECT
    (SELECT comunidad FROM ${ccaa_ult} ORDER BY fumadores_diarios_pct DESC LIMIT 1) AS fum_max_nombre,
    (SELECT fumadores_diarios_pct FROM ${ccaa_ult} ORDER BY fumadores_diarios_pct DESC LIMIT 1) AS fum_max,
    (SELECT comunidad FROM ${ccaa_ult} ORDER BY fumadores_diarios_pct LIMIT 1) AS fum_min_nombre,
    (SELECT fumadores_diarios_pct FROM ${ccaa_ult} ORDER BY fumadores_diarios_pct LIMIT 1) AS fum_min,
    (SELECT comunidad FROM ${ccaa_ult} ORDER BY obesidad_pct DESC LIMIT 1) AS obe_max_nombre,
    (SELECT obesidad_pct FROM ${ccaa_ult} ORDER BY obesidad_pct DESC LIMIT 1) AS obe_max,
    (SELECT comunidad FROM ${ccaa_ult} ORDER BY obesidad_pct LIMIT 1) AS obe_min_nombre,
    (SELECT obesidad_pct FROM ${ccaa_ult} ORDER BY obesidad_pct LIMIT 1) AS obe_min
```

```sql lista_ccaa
SELECT cod AS cod_ccaa, nombre AS ccaa FROM mother.territorios WHERE nivel = 'ccaa' ORDER BY nombre
```

<Dropdown name=ccaa data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunidad" defaultValue="01" />

```sql una_ccaa
SELECT
    CAST(CAST(f.anio AS INTEGER) AS VARCHAR) AS anio_txt,
    f.nombre || ', fumadores diarios' AS serie,
    f.fumadores_diarios_pct AS pct
FROM mother.habitos_factores_ccaa f
WHERE f.cod IN ('${inputs.ccaa.value}', '00') AND f.sexo = 'Ambos sexos'
UNION ALL
SELECT
    CAST(CAST(f.anio AS INTEGER) AS VARCHAR),
    f.nombre || ', obesidad',
    f.obesidad_pct
FROM mother.habitos_factores_ccaa f
WHERE f.cod IN ('${inputs.ccaa.value}', '00') AND f.sexo = 'Ambos sexos'
ORDER BY 1, 2
```

```sql estudios_ult
SELECT
    nivel_estudios,
    estudios_orden,
    fumadores_diarios_pct,
    obesidad_pct
FROM mother.habitos_factores_estudios
WHERE sexo = 'Ambos sexos' AND edad = 'De 25 a 64 años'
  AND anio = (SELECT max(anio) FROM mother.habitos_factores_estudios)
  AND nivel_estudios <> 'Total'
ORDER BY estudios_orden
```

```sql estudios_graf
SELECT nivel_estudios, estudios_orden, 'Fumadores diarios' AS indicador, fumadores_diarios_pct AS pct FROM ${estudios_ult}
UNION ALL
SELECT nivel_estudios, estudios_orden, 'Obesidad', obesidad_pct FROM ${estudios_ult}
ORDER BY estudios_orden, indicador
```

```sql gradiente
SELECT
    anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    indicador,
    indicador_nombre,
    basico_pct,
    superior_pct,
    cociente_basico_superior,
    diferencia_pp
FROM mother.habitos_gradiente_social
WHERE sexo = 'Ambos sexos' AND edad = 'De 25 a 64 años'
ORDER BY anio, indicador
```

```sql gradiente_tabaco
SELECT * FROM ${gradiente} WHERE indicador = 'tabaco' ORDER BY anio
```

```sql gradiente_ult
SELECT
    t.anio,
    t.basico_pct AS tab_basico,
    t.superior_pct AS tab_superior,
    t.cociente_basico_superior AS tab_coc,
    t0.cociente_basico_superior AS tab_coc_ini,
    t0.anio AS anio_ini,
    o.basico_pct AS obe_basico,
    o.superior_pct AS obe_superior,
    o.cociente_basico_superior AS obe_coc,
    o0.cociente_basico_superior AS obe_coc_ini
FROM ${gradiente} t
LEFT JOIN ${gradiente} o ON o.anio = t.anio AND o.indicador = 'obesidad'
LEFT JOIN ${gradiente} t0 ON t0.indicador = 'tabaco' AND t0.anio = (SELECT min(anio) FROM ${gradiente})
LEFT JOIN ${gradiente} o0 ON o0.indicador = 'obesidad' AND o0.anio = (SELECT min(anio) FROM ${gradiente})
WHERE t.indicador = 'tabaco'
ORDER BY t.anio DESC
LIMIT 1
```

```sql gradiente_ue
SELECT
    CASE WHEN b.cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE b.pais END AS territorio,
    CASE b.indicador WHEN 'fumadores_diarios' THEN 'Fumadores diarios' ELSE 'Obesidad' END AS indicador,
    round(b.valor_pct / s.valor_pct, 2) AS cociente
FROM mother.habitos_factores_ue b
JOIN mother.habitos_factores_ue s
  ON s.cod_pais = b.cod_pais AND s.anio = b.anio AND s.indicador = b.indicador AND s.sexo = b.sexo
 AND s.cod_edad = b.cod_edad AND s.nivel_estudios = 'Superior'
WHERE b.anio = 2019 AND b.sexo = 'Ambos sexos' AND b.cod_edad = 'Y15-64' AND b.nivel_estudios = 'Básico e inferior'
  AND b.indicador IN ('fumadores_diarios', 'obesidad')
  AND b.cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY indicador, territorio
```

```sql drogas
SELECT
    anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    sustancia,
    periodo,
    tipo,
    prevalencia_pct
FROM mother.habitos_drogas_consumo
ORDER BY anio, sustancia
```

```sql drogas_series
SELECT anio_txt, sustancia, prevalencia_pct
FROM ${drogas}
WHERE periodo = 'Últimos 12 meses' AND sustancia IN ('Tabaco', 'Alcohol', 'Cannabis', 'Hipnosedantes con o sin receta', 'Cocaína en polvo')
ORDER BY anio_txt, sustancia
```

```sql drogas_ilegales_series
SELECT anio_txt, sustancia, prevalencia_pct
FROM ${drogas}
WHERE periodo = 'Últimos 12 meses' AND sustancia IN ('Cannabis', 'Cocaína en polvo', 'Éxtasis', 'Anfetaminas', 'Heroína')
ORDER BY anio_txt, sustancia
```

```sql drogas_ult
SELECT sustancia, tipo, prevalencia_pct
FROM ${drogas}
WHERE periodo = 'Últimos 12 meses' AND anio = (SELECT max(anio) FROM ${drogas})
  AND sustancia NOT IN ('Cocaína polvo y/o base')
ORDER BY prevalencia_pct DESC
```

```sql drogas_resumen
SELECT
    max(anio) AS anio,
    max(prevalencia_pct) FILTER (WHERE sustancia = 'Cannabis' AND periodo = 'Últimos 12 meses' AND anio = (SELECT max(anio) FROM ${drogas})) AS cannabis,
    max(prevalencia_pct) FILTER (WHERE sustancia = 'Cannabis' AND periodo = 'Últimos 12 meses' AND anio = 1995) AS cannabis_1995,
    max(prevalencia_pct) FILTER (WHERE sustancia = 'Cocaína en polvo' AND periodo = 'Últimos 12 meses' AND anio = (SELECT max(anio) FROM ${drogas})) AS cocaina,
    max(prevalencia_pct) FILTER (WHERE sustancia = 'Hipnosedantes con o sin receta' AND periodo = 'Últimos 12 meses' AND anio = (SELECT max(anio) FROM ${drogas})) AS hipnos,
    max(prevalencia_pct) FILTER (WHERE sustancia = 'Hipnosedantes con o sin receta' AND periodo = 'Últimos 12 meses' AND anio = 2005) AS hipnos_2005,
    max(prevalencia_pct) FILTER (WHERE sustancia = 'Tabaco' AND periodo = 'A diario' AND anio = (SELECT max(anio) FROM ${drogas})) AS tabaco_diario,
    max(prevalencia_pct) FILTER (WHERE sustancia = 'Alcohol' AND periodo = 'Últimos 30 días' AND anio = (SELECT max(anio) FROM ${drogas})) AS alcohol_30
FROM ${drogas}
```

```sql muertes
SELECT
    anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    fuente,
    defunciones,
    defunciones_por_100k_hab
FROM mother.habitos_drogas_muertes
ORDER BY anio, fuente
```

```sql muertes_oeda
SELECT * FROM ${muertes} WHERE fuente = 'Estimación nacional (OEDA)' AND defunciones_por_100k_hab IS NOT NULL ORDER BY anio
```

```sql muertes_ult
SELECT
    u.anio,
    u.defunciones,
    u.defunciones_por_100k_hab AS tasa,
    m.anio AS anio_max,
    m.defunciones AS def_max,
    m.defunciones_por_100k_hab AS tasa_max,
    n.anio AS anio_min,
    n.defunciones_por_100k_hab AS tasa_min
FROM ${muertes_oeda} u
CROSS JOIN (SELECT anio, defunciones, defunciones_por_100k_hab FROM ${muertes_oeda} ORDER BY defunciones_por_100k_hab DESC LIMIT 1) m
CROSS JOIN (SELECT anio, defunciones_por_100k_hab FROM ${muertes_oeda} ORDER BY defunciones_por_100k_hab LIMIT 1) n
ORDER BY u.anio DESC
LIMIT 1
```

```sql admisiones
SELECT droga, admisiones, admisiones_por_100k_hab
FROM mother.habitos_drogas_admisiones
WHERE anio = (SELECT max(anio) FROM mother.habitos_drogas_admisiones)
  AND droga IN ('Alcohol', 'Cocaína', 'Cannabis', 'Opioides', 'Estimulantes', 'Hipnosedantes')
ORDER BY admisiones_por_100k_hab DESC
```

```sql admisiones_tot
SELECT
    anio,
    max(admisiones) FILTER (WHERE droga = 'Total drogas ilegales y alcohol') AS total,
    max(admisiones_por_100k_hab) FILTER (WHERE droga = 'Total drogas ilegales y alcohol') AS tasa
FROM mother.habitos_drogas_admisiones
WHERE anio = (SELECT max(anio) FROM mother.habitos_drogas_admisiones)
GROUP BY anio
```

```sql mortalidad_ue
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    anio,
    cod_pais,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    causa,
    sexo,
    tasa_estandarizada_por_100k_hab
FROM mother.habitos_mortalidad_ue
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, territorio
```

```sql mort_drogas_ue
SELECT
    max(anio) AS anio,
    max(tasa_estandarizada_por_100k_hab) FILTER (WHERE cod_pais = 'ES' AND causa = 'drogas') AS es_drogas,
    max(tasa_estandarizada_por_100k_hab) FILTER (WHERE cod_pais = 'EU27_2020' AND causa = 'drogas') AS ue_drogas,
    max(tasa_estandarizada_por_100k_hab) FILTER (WHERE cod_pais = 'ES' AND causa = 'alcohol') AS es_alcohol,
    max(tasa_estandarizada_por_100k_hab) FILTER (WHERE cod_pais = 'EU27_2020' AND causa = 'alcohol') AS ue_alcohol
FROM ${mortalidad_ue}
WHERE sexo = 'Ambos sexos' AND anio = (SELECT max(anio) FROM ${mortalidad_ue} WHERE cod_pais = 'EU27_2020')
```

```sql suicidio_ue
SELECT anio_txt, territorio, tasa_estandarizada_por_100k_hab
FROM ${mortalidad_ue}
WHERE causa = 'suicidio' AND sexo = 'Ambos sexos'
ORDER BY anio_txt, territorio
```

```sql suicidio_ue_ult
SELECT
    max(anio) AS anio,
    max(tasa_estandarizada_por_100k_hab) FILTER (WHERE cod_pais = 'ES' AND sexo = 'Ambos sexos') AS es,
    max(tasa_estandarizada_por_100k_hab) FILTER (WHERE cod_pais = 'EU27_2020' AND sexo = 'Ambos sexos') AS ue,
    max(tasa_estandarizada_por_100k_hab) FILTER (WHERE cod_pais = 'ES' AND sexo = 'Hombres') AS es_h,
    max(tasa_estandarizada_por_100k_hab) FILTER (WHERE cod_pais = 'ES' AND sexo = 'Mujeres') AS es_m
FROM ${mortalidad_ue}
WHERE causa = 'suicidio' AND anio = (SELECT max(anio) FROM ${mortalidad_ue} WHERE cod_pais = 'EU27_2020' AND causa = 'suicidio')
```

```sql suicidio_es
SELECT
    anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    sexo,
    defunciones,
    tasa_100k
FROM mother.salud_causas_muerte
WHERE codigo_causa = '098' AND nivel = 'pais'
ORDER BY anio, sexo
```

```sql suicidio_es_total
SELECT * FROM ${suicidio_es} WHERE sexo = 'Total' ORDER BY anio
```

```sql suicidio_es_ult
SELECT anio, defunciones, tasa_100k FROM ${suicidio_es_total} ORDER BY anio DESC LIMIT 1
```

```sql suicidio_ccaa
SELECT
    s.nombre AS comunidad,
    s.tasa_100k,
    s.defunciones
FROM mother.salud_causas_muerte s
WHERE s.codigo_causa = '098' AND s.nivel = 'ccaa' AND s.sexo = 'Total'
  AND s.anio = (SELECT max(anio) FROM mother.salud_causas_muerte WHERE codigo_causa = '098')
ORDER BY s.tasa_100k DESC
```

```sql depresion_ue
SELECT territorio, grupo, valor_pct
FROM ${ue_2019}
WHERE indicador = 'sintomas_depresivos' AND cod_edad = 'TOTAL' AND nivel_estudios = 'Total'
ORDER BY valor_pct DESC
```

```sql depresion_es
SELECT
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND sexo = 'Ambos sexos' AND cod_edad = 'TOTAL') AS es,
    max(valor_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND sexo = 'Ambos sexos' AND cod_edad = 'TOTAL') AS ue,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND sexo = 'Mujeres' AND cod_edad = 'TOTAL') AS es_m,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND sexo = 'Hombres' AND cod_edad = 'TOTAL') AS es_h,
    max(valor_pct) FILTER (WHERE cod_pais = 'ES' AND sexo = 'Ambos sexos' AND cod_edad = 'Y_GE65') AS es_65
FROM mother.habitos_factores_ue
WHERE indicador = 'sintomas_depresivos' AND anio = 2019 AND nivel_estudios = 'Total'
```

```sql psiquiatras
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    pais,
    valor_por_100k_hab
FROM mother.habitos_salud_mental_ue
WHERE indicador = 'psiquiatras' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT') AND anio >= 2000
ORDER BY anio, pais
```

```sql psiquiatras_ult
SELECT
    e.anio,
    e.valor_por_100k_hab AS es,
    (SELECT valor_por_100k_hab FROM mother.habitos_salud_mental_ue WHERE indicador = 'psiquiatras' AND cod_pais = 'DE' AND anio = e.anio) AS de,
    (SELECT valor_por_100k_hab FROM mother.habitos_salud_mental_ue WHERE indicador = 'psiquiatras' AND cod_pais = 'FR' AND anio = e.anio) AS fr
FROM mother.habitos_salud_mental_ue e
WHERE e.indicador = 'psiquiatras' AND e.cod_pais = 'ES'
ORDER BY e.anio DESC
LIMIT 1
```

```sql altas_mentales
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    pais,
    valor_por_100k_hab
FROM mother.habitos_salud_mental_ue
WHERE indicador = 'altas_trastornos_mentales' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT') AND anio >= 2000
ORDER BY anio, pais
```

```sql ive_es
SELECT
    anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    ive,
    ive_por_1000_mujeres_15_44,
    centro_publico_pct
FROM mother.habitos_ive_ccaa
WHERE nivel = 'pais'
ORDER BY anio
```

```sql ive_ult
SELECT
    u.anio,
    u.ive,
    u.ive_por_1000_mujeres_15_44 AS tasa,
    u.centro_publico_pct AS publico,
    p.ive_por_1000_mujeres_15_44 AS tasa_ini,
    p.centro_publico_pct AS publico_ini,
    p.anio AS anio_ini
FROM ${ive_es} u
LEFT JOIN ${ive_es} p ON p.anio = (SELECT min(anio) FROM ${ive_es})
ORDER BY u.anio DESC
LIMIT 1
```

```sql ive_ue
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    pais,
    ive_por_1000_mujeres_15_44
FROM mother.habitos_ive_ue
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT') AND ive_por_1000_mujeres_15_44 IS NOT NULL
ORDER BY anio, pais
```

```sql ive_ue_ult
SELECT
    max(anio) AS anio,
    max(ive_por_1000_mujeres_15_44) FILTER (WHERE cod_pais = 'ES' AND anio = 1990) AS es_1990
FROM mother.habitos_ive_ue
WHERE cod_pais = 'ES'
```

```sql ive_ccaa
SELECT
    i.cod,
    i.nombre AS comunidad,
    t.ruta,
    i.ive_por_1000_mujeres_15_44,
    i.ive,
    i.ive_centro_publico,
    i.centro_publico_pct
FROM mother.habitos_ive_ccaa i
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = i.cod
WHERE i.nivel = 'ccaa' AND i.anio = (SELECT max(anio) FROM mother.habitos_ive_ccaa)
ORDER BY i.centro_publico_pct DESC
```

```sql ive_ccaa_tasa
SELECT comunidad, ive_por_1000_mujeres_15_44
FROM ${ive_ccaa}
WHERE ive_por_1000_mujeres_15_44 IS NOT NULL
ORDER BY ive_por_1000_mujeres_15_44 DESC
```

```sql ive_publico_extremos
SELECT
    (SELECT count(*) FROM ${ive_ccaa} WHERE centro_publico_pct < 5) AS n_menos_5,
    (SELECT comunidad FROM ${ive_ccaa} ORDER BY centro_publico_pct DESC LIMIT 1) AS max_nombre,
    (SELECT centro_publico_pct FROM ${ive_ccaa} ORDER BY centro_publico_pct DESC LIMIT 1) AS max_pct
```

```sql ive_una_ccaa
SELECT
    CAST(CAST(i.anio AS INTEGER) AS VARCHAR) AS anio_txt,
    i.nombre AS territorio,
    i.ive_por_1000_mujeres_15_44
FROM mother.habitos_ive_ccaa i
WHERE i.cod IN ('${inputs.ccaa.value}', '00') AND i.ive_por_1000_mujeres_15_44 IS NOT NULL
ORDER BY i.anio, i.nombre
```

```sql vacunacion
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    vacunados_gripe_65_pct
FROM mother.habitos_vacunacion_ue
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, territorio
```

```sql vacunacion_ult
SELECT
    e.anio,
    e.vacunados_gripe_65_pct AS es,
    u.vacunados_gripe_65_pct AS ue,
    u.anio AS anio_ue
FROM mother.habitos_vacunacion_ue e
LEFT JOIN mother.habitos_vacunacion_ue u
  ON u.cod_pais = 'EU27_2020' AND u.anio = (SELECT max(anio) FROM mother.habitos_vacunacion_ue WHERE cod_pais = 'EU27_2020')
WHERE e.cod_pais = 'ES'
ORDER BY e.anio DESC
LIMIT 1
```

# 🚭 Hábitos de vida, drogas y salud mental

Cuánto fuman, beben, se mueven y pesan los españoles, cómo cambia según el nivel de estudios y la comunidad, qué drogas se consumen y cuántas muertes causan, cuánta depresión y cuántos suicidios hay, y cuántos embarazos se interrumpen. Cada dato se compara con la media de la UE y con Alemania, Francia, Italia y Portugal. Las cifras por persona van en **porcentaje de la población** o **por 100.000 habitantes**. La esperanza de vida, las causas de muerte y el sistema sanitario están en [Salud](/sociedad/salud).

<Grid cols=4>
    <KpiCard
        title="Fumadores diarios"
        value={factores_ult[0]?.fum}
        formattedValue="{formatNumber(factores_ult[0]?.fum, 1)} %"
        period="{factores_ult[0]?.anio} · 15 años o más · {formatNumber(factores_ult[0]?.fum_2006, 1)} % en 2006"
        direction="positive-down"
        source="INE (encuestas de salud)"
        sparklineData={factores_es_total.map(d => ({...d, y: d.fumadores_diarios_pct}))}
    />
    <KpiCard
        title="Adultos con obesidad"
        value={factores_ult[0]?.obe}
        formattedValue="{formatNumber(factores_ult[0]?.obe, 1)} %"
        period="{factores_ult[0]?.anio} · 18 años o más · con sobrepeso, {formatNumber(factores_ult[0]?.exceso, 0)} %"
        direction="positive-down"
        source="INE (encuestas de salud)"
        sparklineData={factores_es_total.map(d => ({...d, y: d.obesidad_pct}))}
    />
    <KpiCard
        title="Muertes por drogas"
        value={muertes_ult[0]?.tasa}
        formattedValue="{formatNumber(muertes_ult[0]?.tasa, 1)} por 100.000 hab."
        period="{muertes_ult[0]?.anio} · {formatNumber(muertes_ult[0]?.defunciones, 0)} muertes por reacción aguda"
        direction="positive-down"
        source="OEDA (Ministerio de Sanidad)"
        sparklineData={muertes_oeda.map(d => ({...d, y: d.defunciones_por_100k_hab}))}
    />
    <KpiCard
        title="Interrupciones voluntarias del embarazo"
        value={ive_ult[0]?.tasa}
        formattedValue="{formatNumber(ive_ult[0]?.tasa, 2)} por 1.000 mujeres"
        period="{ive_ult[0]?.anio} · 15 a 44 años · {formatNumber(ive_ult[0]?.ive, 0)} IVE"
        direction="positive-down"
        source="Ministerio de Sanidad"
        sparklineData={ive_es.map(d => ({...d, y: d.ive_por_1000_mujeres_15_44}))}
    />
</Grid>

## ¿Cuántos fuman y cuántos tienen obesidad?

Las encuestas de salud del INE (Encuesta Nacional de Salud y Encuesta Europea de Salud en España, cada dos o tres años) preguntan a una muestra de la población por sus hábitos. En {factores_ult[0]?.anio} fumaba a diario el **{formatNumber(factores_ult[0]?.fum, 1)} %** de la población de 15 años o más, frente al {formatNumber(factores_ult[0]?.fum_2006, 1)} % en 2006: el {formatNumber(factores_ult[0]?.fum_h, 1)} % de los hombres y el {formatNumber(factores_ult[0]?.fum_m, 1)} % de las mujeres. La obesidad apenas ha cambiado: el {formatNumber(factores_ult[0]?.obe, 1)} % de los adultos ({formatNumber(factores_ult[0]?.obe_2006, 1)} % en 2006), y el {formatNumber(factores_ult[0]?.exceso, 0)} % tiene sobrepeso u obesidad.

<LineChart
    data={factores_series}
    x=anio_txt
    y=pct
    series=indicador
    yFmt='0.0"%"'
    yAxisTitle="% de la población"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Fumadores diarios, obesidad y sobrepeso en España (%)"
/>

<LineChart
    data={fumadores_sexo}
    x=anio_txt
    y=fumadores_diarios_pct
    series=sexo
    yFmt='0.0"%"'
    yAxisTitle="% que fuma a diario"
    seriesColors={{'Hombres': '#1d4ed8', 'Mujeres': '#b91c1c'}}
    title="Fumadores diarios por sexo (%)"
/>

En la última Encuesta Europea de Salud (2019), España estaba cerca de la media de la UE en tabaco y obesidad. La serie de obesidad de Eurostat incluye ediciones posteriores: en {obesidad_ue_ult[0]?.anio}, el {formatNumber(obesidad_ue_ult[0]?.es, 1)} % de los adultos españoles tenía obesidad, frente al {formatNumber(obesidad_ue_ult[0]?.ue, 1)} % de media en la UE-27.

<BarChart
    data={fumadores_paises}
    x=territorio
    y=valor_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Fumadores diarios en la UE en 2019 (% de 15 años o más)"
/>

<LineChart
    data={obesidad_serie}
    x=anio_txt
    y=valor_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% de los adultos"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Adultos con obesidad (%)"
/>

## Alcohol, ejercicio y dieta frente a Europa

La Encuesta Europea de Salud de 2019 permite comparar otros hábitos. En España bebía alcohol a diario el {formatNumber(comparativa_2019[3]?.espana, 1)} % de la población de 15 años o más (media de la UE-27: {formatNumber(comparativa_2019[3]?.media_ue, 1)} %) y cada semana sin llegar a diario, el {formatNumber(comparativa_2019[4]?.espana, 1)} % ({formatNumber(comparativa_2019[4]?.media_ue, 1)} % en la UE-27). El {formatNumber(comparativa_2019[5]?.espana, 1)} % hacía el ejercicio aeróbico que recomienda la OMS, 150 minutos a la semana ({formatNumber(comparativa_2019[5]?.media_ue, 1)} % en la UE-27).

<DataTable data={comparativa_2019} rows=all>
    <Column id=indicador title="Porcentaje de la población que..."/>
    <Column id=espana title="España" fmt='0.0"%"'/>
    <Column id=media_ue title="Media UE-27" fmt='0.0"%"'/>
    <Column id=alemania title="Alemania" fmt='0.0"%"'/>
    <Column id=francia title="Francia" fmt='0.0"%"'/>
    <Column id=italia title="Italia" fmt='0.0"%"'/>
    <Column id=portugal title="Portugal" fmt='0.0"%"'/>
</DataTable>

Datos de 2019, población de 15 años o más salvo que se indique. La próxima oleada de la encuesta europea es de 2025.

## ¿Hay diferencias por comunidad?

En {ccaa_ult[0]?.anio} el porcentaje de fumadores diarios iba del {formatNumber(ccaa_extremos[0]?.fum_max, 1)} % de {ccaa_extremos[0]?.fum_max_nombre} al {formatNumber(ccaa_extremos[0]?.fum_min, 1)} % de {ccaa_extremos[0]?.fum_min_nombre}. La obesidad, del {formatNumber(ccaa_extremos[0]?.obe_max, 1)} % de {ccaa_extremos[0]?.obe_max_nombre} al {formatNumber(ccaa_extremos[0]?.obe_min, 1)} % de {ccaa_extremos[0]?.obe_min_nombre}. Las muestras de Ceuta y Melilla son pequeñas y sus cifras tienen mucho error.

<MapaEspana
    data={ccaa_ult}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="fumadores_diarios_pct"
    valueFmt='0.0"%"'
    link="ruta"
    colorPalette={['#fef2f2', '#f87171', '#991b1b']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'fumadores_diarios_pct', title: 'Fumadores diarios', fmt: '0.0"%"'},
        {id: 'obesidad_pct', title: 'Obesidad', fmt: '0.0"%"'},
        {id: 'exceso_peso_pct', title: 'Sobrepeso u obesidad', fmt: '0.0"%"'}
    ]}
/>

<DataTable data={ccaa_ult} rows=all link=ruta>
    <Column id=comunidad title="Comunidad"/>
    <Column id=fumadores_diarios_pct title="Fumadores diarios" fmt='0.0"%"' contentType=colorscale colorScale=negative/>
    <Column id=obesidad_pct title="Obesidad" fmt='0.0"%"' contentType=colorscale colorScale=negative/>
    <Column id=exceso_peso_pct title="Sobrepeso u obesidad" fmt='0.0"%"'/>
</DataTable>

Elige una comunidad para ver su serie desde 2006 frente a la de España, con los cambios de gobierno autonómico.

<LineChart
    data={una_ccaa}
    x=anio_txt
    y=pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% de la población"
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="Fumadores diarios y obesidad: la comunidad elegida y España (%)"
/>

## El gradiente social: más tabaco y más obesidad con menos estudios

**Elaboración propia a partir de las encuestas de salud del INE.** Entre los adultos de 25 a 64 años, en {gradiente_ult[0]?.anio} fumaba a diario el **{formatNumber(gradiente_ult[0]?.tab_basico, 1)} %** de quienes tienen estudios básicos o inferiores y el {formatNumber(gradiente_ult[0]?.tab_superior, 1)} % de quienes tienen estudios superiores: {formatNumber(gradiente_ult[0]?.tab_coc, 2)} veces más. En {gradiente_ult[0]?.anio_ini} la proporción era de {formatNumber(gradiente_ult[0]?.tab_coc_ini, 2)}: el tabaco ha bajado más entre los que tienen más estudios. En obesidad la proporción es de {formatNumber(gradiente_ult[0]?.obe_coc, 2)} ({formatNumber(gradiente_ult[0]?.obe_basico, 1)} % frente a {formatNumber(gradiente_ult[0]?.obe_superior, 1)} %), y era de {formatNumber(gradiente_ult[0]?.obe_coc_ini, 2)} en {gradiente_ult[0]?.anio_ini}. Se usa el grupo de 25 a 64 años porque los mayores tienen menos estudios y fuman menos, y eso deformaría la comparación. El método está en [docs/elaboracion-propia/habitos.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/habitos.md).

<BarChart
    data={estudios_graf}
    x=nivel_estudios
    y=pct
    series=indicador
    type=grouped
    sort=false
    yFmt='0.0"%"'
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Fumadores diarios y obesidad por nivel de estudios, 25 a 64 años, {gradiente_ult[0]?.anio} (%)"
/>

<LineChart
    data={gradiente}
    x=anio_txt
    y=cociente_basico_superior
    series=indicador_nombre
    yFmt='0.00'
    yAxisTitle="veces (1 = sin diferencia)"
    startingAtZero={false}
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Prevalencia con estudios básicos / prevalencia con estudios superiores, 25 a 64 años"
/>

Con la misma cuenta en la Encuesta Europea de Salud de 2019 (estudios por la clasificación internacional ISCED; en 2019 Eurostat no publica el grupo de 25 a 64 años y se usa el de 15 a 64), España se puede comparar con otros países.

<BarChart
    data={gradiente_ue}
    x=territorio
    y=cociente
    series=indicador
    type=grouped
    sort=false
    yFmt='0.00'
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Gradiente social en 2019: prevalencia con estudios básicos / con estudios superiores (15 a 64 años)"
/>

## Drogas: ¿cuántos consumen?

La Encuesta sobre Alcohol y Drogas en España (EDADES, del Plan Nacional sobre Drogas) pregunta cada dos años a la población de 15 a 64 años. En {drogas_resumen[0]?.anio}, el **{formatNumber(drogas_resumen[0]?.cannabis, 1)} %** había consumido cannabis en el último año ({formatNumber(drogas_resumen[0]?.cannabis_1995, 1)} % en 1995) y el {formatNumber(drogas_resumen[0]?.cocaina, 1)} %, cocaína en polvo. El {formatNumber(drogas_resumen[0]?.hipnos, 1)} % había tomado hipnosedantes (tranquilizantes o somníferos), con o sin receta, frente al {formatNumber(drogas_resumen[0]?.hipnos_2005, 1)} % en 2005. El {formatNumber(drogas_resumen[0]?.alcohol_30, 1)} % había bebido alcohol en el último mes y el {formatNumber(drogas_resumen[0]?.tabaco_diario, 1)} % fumaba a diario.

<LineChart
    data={drogas_series}
    x=anio_txt
    y=prevalencia_pct
    series=sustancia
    yFmt='0.0"%"'
    yAxisTitle="% de 15 a 64 años, últimos 12 meses"
    colorPalette={['#f59e0b', '#0f766e', '#b91c1c', '#1d4ed8', '#64748b']}
    title="Consumo en los últimos 12 meses de las sustancias más extendidas (%)"
/>

<LineChart
    data={drogas_ilegales_series}
    x=anio_txt
    y=prevalencia_pct
    series=sustancia
    yFmt='0.0"%"'
    yAxisTitle="% de 15 a 64 años, últimos 12 meses"
    colorPalette={['#64748b', '#0f766e', '#b91c1c', '#a855f7', '#1d4ed8']}
    title="Consumo de drogas ilegales en los últimos 12 meses (%)"
/>

<BarChart
    data={drogas_ult}
    x=sustancia
    y=prevalencia_pct
    series=tipo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'Legal': '#f59e0b', 'Medicamento': '#1d4ed8', 'Ilegal': '#b91c1c'}}
    title="Consumo en los últimos 12 meses por sustancia en {drogas_resumen[0]?.anio} (% de 15 a 64 años)"
/>

## Tratamientos y muertes por drogas

En {admisiones_tot[0]?.anio} hubo {formatNumber(admisiones_tot[0]?.total, 0)} admisiones a tratamiento por alcohol u otras drogas en los centros públicos y concertados, {formatNumber(admisiones_tot[0]?.tasa, 0)} por cada 100.000 habitantes. El alcohol y la cocaína son las dos drogas que más tratamientos motivan.

<BarChart
    data={admisiones}
    x=droga
    y=admisiones_por_100k_hab
    swapXY=true
    sort=false
    yFmt='0.0'
    colorPalette={['#b91c1c']}
    title="Admisiones a tratamiento por droga principal en {admisiones_tot[0]?.anio} (por 100.000 habitantes)"
/>

El Observatorio Español de las Drogas y las Adicciones estima que en {muertes_ult[0]?.anio} murieron **{formatNumber(muertes_ult[0]?.defunciones, 0)} personas** por reacción aguda tras consumir drogas ({formatNumber(muertes_ult[0]?.tasa, 1)} por 100.000 habitantes). El máximo de la serie fue en {muertes_ult[0]?.anio_max}, en plena epidemia de heroína: {formatNumber(muertes_ult[0]?.def_max, 0)} muertes, {formatNumber(muertes_ult[0]?.tasa_max, 1)} por 100.000. El mínimo, {formatNumber(muertes_ult[0]?.tasa_min, 1)} en {muertes_ult[0]?.anio_min}. El registro de defunciones del INE cuenta menos casos porque muchas muertes se codifican con otra causa.

<LineChart
    data={muertes}
    x=anio_txt
    y=defunciones_por_100k_hab
    series=fuente
    yFmt='0.0'
    yAxisTitle="muertes por 100.000 habitantes"
    seriesColors={{'Estimación nacional (OEDA)': '#b91c1c', 'Registro de defunciones del INE': '#64748b'}}
    title="Muertes por reacción aguda a drogas (por 100.000 habitantes)"
/>

Frente a Europa, con las tasas estandarizadas por edad de Eurostat, en {mort_drogas_ue[0]?.anio} murieron en España {formatNumber(mort_drogas_ue[0]?.es_drogas, 2)} personas por cada 100.000 por dependencia de drogas ({formatNumber(mort_drogas_ue[0]?.ue_drogas, 2)} de media en la UE-27) y {formatNumber(mort_drogas_ue[0]?.es_alcohol, 2)} por trastornos debidos al alcohol ({formatNumber(mort_drogas_ue[0]?.ue_alcohol, 2)} en la UE-27). Cada país codifica estas muertes de forma distinta, así que la comparación es orientativa.

## Depresión y salud mental

En la Encuesta Europea de Salud de 2019, el **{formatNumber(depresion_es[0]?.es, 1)} %** de la población española de 15 años o más tenía síntomas depresivos, frente al {formatNumber(depresion_es[0]?.ue, 1)} % de media en la UE-27. Entre las mujeres, el {formatNumber(depresion_es[0]?.es_m, 1)} %, y entre los hombres, el {formatNumber(depresion_es[0]?.es_h, 1)} %; entre los mayores de 65 años, el {formatNumber(depresion_es[0]?.es_65, 1)} %.

<BarChart
    data={depresion_ue}
    x=territorio
    y=valor_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Población con síntomas depresivos en 2019 (% de 15 años o más)"
/>

España tenía en {psiquiatras_ult[0]?.anio} **{formatNumber(psiquiatras_ult[0]?.es, 1)} psiquiatras por cada 100.000 habitantes**, frente a {formatNumber(psiquiatras_ult[0]?.de, 1)} en Alemania y {formatNumber(psiquiatras_ult[0]?.fr, 1)} en Francia. Cada país cuenta a los médicos de una forma (en ejercicio, profesionalmente activos o colegiados).

<LineChart
    data={psiquiatras}
    x=anio_txt
    y=valor_por_100k_hab
    series=pais
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Psiquiatras por 100.000 habitantes"
/>

<LineChart
    data={altas_mentales}
    x=anio_txt
    y=valor_por_100k_hab
    series=pais
    yFmt='#,##0'
    yAxisTitle="altas por 100.000 habitantes"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Altas hospitalarias por trastornos mentales (por 100.000 habitantes)"
/>

## Suicidio

En {suicidio_es_ult[0]?.anio} se suicidaron en España **{formatNumber(suicidio_es_ult[0]?.defunciones, 0)} personas**, {formatNumber(suicidio_es_ult[0]?.tasa_100k, 1)} por cada 100.000 habitantes (tasa bruta, INE). Con la tasa estandarizada por edad de Eurostat, que permite comparar países con poblaciones de distinta edad, España tenía en {suicidio_ue_ult[0]?.anio} una tasa de {formatNumber(suicidio_ue_ult[0]?.es, 1)} por 100.000, frente a {formatNumber(suicidio_ue_ult[0]?.ue, 1)} de media en la UE-27. La de los hombres ({formatNumber(suicidio_ue_ult[0]?.es_h, 1)}) es {formatNumber(suicidio_ue_ult[0]?.es_h / suicidio_ue_ult[0]?.es_m, 1)} veces la de las mujeres ({formatNumber(suicidio_ue_ult[0]?.es_m, 1)}).

<LineChart
    data={suicidio_es_total}
    x=anio_txt
    y=tasa_100k
    yFmt='0.0'
    yAxisTitle="suicidios por 100.000 habitantes"
    colorPalette={['#b91c1c']}
    title="Suicidios por 100.000 habitantes en España (tasa bruta)"
/>

<LineChart
    data={suicidio_ue}
    x=anio_txt
    y=tasa_estandarizada_por_100k_hab
    series=territorio
    yFmt='0.0'
    yAxisTitle="por 100.000, estandarizada por edad"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Tasa de suicidio estandarizada por edad: España y Europa"
/>

<BarChart
    data={suicidio_ccaa}
    x=comunidad
    y=tasa_100k
    swapXY=true
    sort=false
    yFmt='0.0'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Suicidios por 100.000 habitantes por comunidad, {suicidio_es_ult[0]?.anio} (tasa bruta)"
/>

Las comunidades más envejecidas tienen tasas brutas más altas en parte por la edad de su población. Si necesitas ayuda o conoces a alguien que pueda necesitarla, llama al **024**, la línea de atención a la conducta suicida (gratuita, confidencial, 24 horas).

## Interrupción voluntaria del embarazo

En {ive_ult[0]?.anio} se notificaron **{formatNumber(ive_ult[0]?.ive, 0)} interrupciones voluntarias del embarazo**, {formatNumber(ive_ult[0]?.tasa, 2)} por cada 1.000 mujeres de 15 a 44 años ({formatNumber(ive_ult[0]?.tasa_ini, 2)} en {ive_ult[0]?.anio_ini}). Solo el **{formatNumber(ive_ult[0]?.publico, 1)} %** se hizo en centros públicos ({formatNumber(ive_ult[0]?.publico_ini, 1)} % en {ive_ult[0]?.anio_ini}); el resto, en clínicas privadas, en su mayoría concertadas con la sanidad pública.

<LineChart
    data={ive_es}
    x=anio_txt
    y=centro_publico_pct
    yFmt='0.0"%"'
    yAxisTitle="% de las IVE"
    colorPalette={['#1d4ed8']}
    title="IVE realizadas en centros públicos en España (%)"
/>

Con los datos de Eurostat se puede seguir la tasa desde 1990 y compararla con otros países (elaboración propia: abortos registrados entre las mujeres de 15 a 44 años). En 1990 era de {formatNumber(ive_ue_ult[0]?.es_1990, 1)} por 1.000 en España. Cada país registra los abortos a su manera, así que la comparación es orientativa.

<LineChart
    data={ive_ue}
    x=anio_txt
    y=ive_por_1000_mujeres_15_44
    series=pais
    yFmt='0.0'
    yAxisTitle="por 1.000 mujeres de 15 a 44 años"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Interrupciones voluntarias del embarazo por 1.000 mujeres de 15 a 44 años"
/>

<BarChart
    data={ive_ccaa_tasa}
    x=comunidad
    y=ive_por_1000_mujeres_15_44
    swapXY=true
    sort=false
    yFmt='0.00'
    colorPalette={['#64748b']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="IVE por 1.000 mujeres de 15 a 44 años según la comunidad de residencia, {ive_ult[0]?.anio}"
/>

**Elaboración propia: ¿quién hace los abortos en cada comunidad?** La prestación es competencia de cada comunidad, que puede hacerla en sus hospitales y centros o derivarla a clínicas privadas. Con las tablas del Ministerio por comunidad de residencia de la mujer, en {ive_ult[0]?.anio} hubo {ive_publico_extremos[0]?.n_menos_5} comunidades o ciudades autónomas donde menos del 5 % de las IVE se hizo en un centro público; en el otro extremo, {ive_publico_extremos[0]?.max_nombre}, con el {formatNumber(ive_publico_extremos[0]?.max_pct, 1)} %. Una mujer puede abortar en una comunidad distinta de la suya; aquí cuenta la de residencia.

<BarChart
    data={ive_ccaa}
    x=comunidad
    y=centro_publico_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="IVE realizadas en centros públicos por comunidad de residencia, {ive_ult[0]?.anio} (%)"
/>

<LineChart
    data={ive_una_ccaa}
    x=anio_txt
    y=ive_por_1000_mujeres_15_44
    series=territorio
    yFmt='0.00'
    yAxisTitle="por 1.000 mujeres de 15 a 44 años"
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="IVE por 1.000 mujeres de 15 a 44 años: la comunidad elegida arriba y España"
/>

## Vacunación de la gripe en los mayores

En la campaña de {vacunacion_ult[0]?.anio} se vacunó contra la gripe el **{formatNumber(vacunacion_ult[0]?.es, 1)} %** de los mayores de 65 años, frente al {formatNumber(vacunacion_ult[0]?.ue, 1)} % de media en la UE-27 en {vacunacion_ult[0]?.anio_ue}. El objetivo de la OMS y de la UE es el 75 %.

<LineChart
    data={vacunacion}
    x=anio_txt
    y=vacunados_gripe_65_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de 65 años o más vacunados"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Vacunación contra la gripe de los mayores de 65 años (%)"
/>

---

**Fuentes:** INE: Encuesta Nacional de Salud [2006](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2006/p03/&file=pcaxis), [2011](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2011/p03/&file=pcaxis) y [2017](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2017/p03/&file=pcaxis); Encuesta Europea de Salud en España [2009](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2009/p03/&file=pcaxis), [2014](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2014/p03/&file=pcaxis) y [2020](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2019/p03/&file=pcaxis); [Encuesta de Salud de España 2023](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736177114&menu=resultados&idp=1254735573175); [defunciones según la causa de muerte](https://www.ine.es/jaxiT3/Tabla.htm?t=9936). Eurostat: [fumadores, hlth_ehis_sk1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_sk1e/default/table); [índice de masa corporal, hlth_ehis_bm1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_bm1e/default/table); [alcohol, hlth_ehis_al1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_al1e/default/table); [actividad física, hlth_ehis_pe9e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_pe9e/default/table); [fruta y verdura, hlth_ehis_fv3e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_fv3e/default/table); [síntomas depresivos, hlth_ehis_mh1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_mh1e/default/table); [depresión crónica, hlth_ehis_cd1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_cd1e/default/table); [obesidad, sdg_02_10](https://ec.europa.eu/eurostat/databrowser/view/sdg_02_10/default/table); [mortalidad estandarizada por causa, hlth_cd_asdr2](https://ec.europa.eu/eurostat/databrowser/view/hlth_cd_asdr2/default/table); [psiquiatras, hlth_rs_spec](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_spec/default/table); [altas hospitalarias, hlth_co_disch2](https://ec.europa.eu/eurostat/databrowser/view/hlth_co_disch2/default/table); [vacunación de la gripe, hlth_ps_immu](https://ec.europa.eu/eurostat/databrowser/view/hlth_ps_immu/default/table); [abortos, demo_fabort](https://ec.europa.eu/eurostat/databrowser/view/demo_fabort/default/table) y [población, demo_pjangroup](https://ec.europa.eu/eurostat/databrowser/view/demo_pjangroup/default/table). Ministerio de Sanidad: Observatorio Español de las Drogas y las Adicciones, [Estadísticas 2025](https://pnsd.sanidad.gob.es/profesionales/sistemasInformacion/informesEstadisticas/pdf/2025_OEDA_Estadisticas.pdf) (EDADES, admisiones a tratamiento y mortalidad por reacción aguda); Interrupción voluntaria del embarazo, datos definitivos [2023](https://www.sanidad.gob.es/areas/promocionPrevencion/embarazo/docs/IVE_2023.pdf) y [2024](https://www.sanidad.gob.es/areas/promocionPrevencion/embarazo/docs/IVE_2024.pdf).

**Notas:** las encuestas de salud recogen lo que declaran los entrevistados; el peso y la talla declarados suelen dar menos obesidad que la medida. El tabaco se preguntó a mayores de 16 años en 2006 y 2009 y a mayores de 15 desde 2011. La Encuesta de Salud de España de 2023 se hizo entre septiembre de 2023 y agosto de 2024. Los grupos de estudios de 2009 y 2011 se han agrupado en los tres que usa el INE desde 2014. La definición de muerte por reacción aguda a drogas del OEDA cambió en 1996, 2003 y 2020 (edades y sustancias incluidas). La tasa de IVE de Eurostat (elaboración propia) difiere algo de la del Ministerio porque usa otra población. El gradiente social, el porcentaje de IVE en centros públicos por comunidad y la tasa europea de IVE son elaboración propia de SpainFacts.
