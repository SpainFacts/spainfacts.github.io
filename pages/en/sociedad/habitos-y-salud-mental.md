---
title: "Lifestyle, drugs and mental health"
description: "Smoking, obesity, alcohol, exercise and diet in Spain by autonomous community and level of education since 2006, drug use since 1995, drug-related deaths, depression, suicide, voluntary termination of pregnancy and vaccination, compared with Europe."
i18n_origen: 3edd9a746993
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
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

<Dropdown name=ccaa data={lista_ccaa} value=cod_ccaa label=ccaa title="Autonomous community" defaultValue="01" />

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

# 🚭 Lifestyle, drugs and mental health

How much people in Spain smoke, drink, exercise and weigh, how this varies with level of education and autonomous community, which drugs are used and how many deaths they cause, how much depression and suicide there is, and how many pregnancies are terminated. Each figure is compared with the EU average and with Germany, France, Italy and Portugal. Per-person figures are given as a **percentage of the population** or **per 100,000 inhabitants**. Life expectancy, causes of death and the health system are covered in [Health](/en/sociedad/salud).

<Grid cols=4>
    <KpiCard
        title="Daily smokers"
        value={factores_ult[0]?.fum}
        formattedValue="{formatNumber(factores_ult[0]?.fum, 1)} %"
        period="{factores_ult[0]?.anio} · aged 15 and over · {formatNumber(factores_ult[0]?.fum_2006, 1)} % in 2006"
        direction="positive-down"
        source="INE (health surveys)"
        sparklineData={factores_es_total.map(d => ({...d, y: d.fumadores_diarios_pct}))}
    />
    <KpiCard
        title="Adults with obesity"
        value={factores_ult[0]?.obe}
        formattedValue="{formatNumber(factores_ult[0]?.obe, 1)} %"
        period="{factores_ult[0]?.anio} · aged 18 and over · overweight or obese, {formatNumber(factores_ult[0]?.exceso, 0)} %"
        direction="positive-down"
        source="INE (health surveys)"
        sparklineData={factores_es_total.map(d => ({...d, y: d.obesidad_pct}))}
    />
    <KpiCard
        title="Drug-related deaths"
        value={muertes_ult[0]?.tasa}
        formattedValue="{formatNumber(muertes_ult[0]?.tasa, 1)} per 100,000 inhab."
        period="{muertes_ult[0]?.anio} · {formatNumber(muertes_ult[0]?.defunciones, 0)} deaths from acute reaction"
        direction="positive-down"
        source="OEDA (Ministry of Health)"
        sparklineData={muertes_oeda.map(d => ({...d, y: d.defunciones_por_100k_hab}))}
    />
    <KpiCard
        title="Voluntary terminations of pregnancy"
        value={ive_ult[0]?.tasa}
        formattedValue="{formatNumber(ive_ult[0]?.tasa, 2)} per 1,000 women"
        period="{ive_ult[0]?.anio} · aged 15 to 44 · {formatNumber(ive_ult[0]?.ive, 0)} abortions"
        direction="positive-down"
        source="Ministry of Health"
        sparklineData={ive_es.map(d => ({...d, y: d.ive_por_1000_mujeres_15_44}))}
    />
</Grid>

## How many people smoke and how many are obese?

The INE health surveys (the National Health Survey and the European Health Survey in Spain, every two or three years) ask a sample of the population about their habits. In {factores_ult[0]?.anio}, **{formatNumber(factores_ult[0]?.fum, 1)} %** of the population aged 15 and over smoked daily, compared with {formatNumber(factores_ult[0]?.fum_2006, 1)} % in 2006: {formatNumber(factores_ult[0]?.fum_h, 1)} % of men and {formatNumber(factores_ult[0]?.fum_m, 1)} % of women. Obesity has barely changed: {formatNumber(factores_ult[0]?.obe, 1)} % of adults ({formatNumber(factores_ult[0]?.obe_2006, 1)} % in 2006), and {formatNumber(factores_ult[0]?.exceso, 0)} % are overweight or obese.

<LineChart
    data={factores_series}
    x=anio_txt
    y=pct
    series=indicador
    yFmt='0.0"%"'
    yAxisTitle="% of the population"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Daily smokers, obesity and overweight in Spain (%)"
/>

<LineChart
    data={fumadores_sexo}
    x=anio_txt
    y=fumadores_diarios_pct
    series=sexo
    yFmt='0.0"%"'
    yAxisTitle="% who smoke daily"
    seriesColors={{'Hombres': '#1d4ed8', 'Mujeres': '#b91c1c'}}
    title="Daily smokers by sex (%)"
/>

In the latest European Health Interview Survey (2019), Spain was close to the EU average for smoking and obesity. Eurostat's obesity series includes later editions: in {obesidad_ue_ult[0]?.anio}, {formatNumber(obesidad_ue_ult[0]?.es, 1)} % of Spanish adults were obese, compared with an EU-27 average of {formatNumber(obesidad_ue_ult[0]?.ue, 1)} %.

<BarChart
    data={fumadores_paises}
    x=territorio
    y=valor_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Daily smokers in the EU in 2019 (% of those aged 15 and over)"
/>

<LineChart
    data={obesidad_serie}
    x=anio_txt
    y=valor_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% of adults"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Adults with obesity (%)"
/>

## Alcohol, exercise and diet compared with Europe

The 2019 European Health Interview Survey allows other habits to be compared. In Spain, {formatNumber(comparativa_2019[3]?.espana, 1)} % of the population aged 15 and over drank alcohol daily (EU-27 average: {formatNumber(comparativa_2019[3]?.media_ue, 1)} %) and {formatNumber(comparativa_2019[4]?.espana, 1)} % drank every week but not daily ({formatNumber(comparativa_2019[4]?.media_ue, 1)} % in the EU-27). {formatNumber(comparativa_2019[5]?.espana, 1)} % did the aerobic exercise recommended by the WHO, 150 minutes a week ({formatNumber(comparativa_2019[5]?.media_ue, 1)} % in the EU-27).

<DataTable data={comparativa_2019} rows=all>
    <Column id=indicador title="Share of the population who..."/>
    <Column id=espana title="Spain" fmt='0.0"%"'/>
    <Column id=media_ue title="EU-27 average" fmt='0.0"%"'/>
    <Column id=alemania title="Germany" fmt='0.0"%"'/>
    <Column id=francia title="France" fmt='0.0"%"'/>
    <Column id=italia title="Italy" fmt='0.0"%"'/>
    <Column id=portugal title="Portugal" fmt='0.0"%"'/>
</DataTable>

2019 data, population aged 15 and over unless otherwise stated. The next wave of the European survey is from 2025.

## Are there differences between autonomous communities?

In {ccaa_ult[0]?.anio} the share of daily smokers ranged from {formatNumber(ccaa_extremos[0]?.fum_max, 1)} % in {ccaa_extremos[0]?.fum_max_nombre} to {formatNumber(ccaa_extremos[0]?.fum_min, 1)} % in {ccaa_extremos[0]?.fum_min_nombre}. Obesity ranged from {formatNumber(ccaa_extremos[0]?.obe_max, 1)} % in {ccaa_extremos[0]?.obe_max_nombre} to {formatNumber(ccaa_extremos[0]?.obe_min, 1)} % in {ccaa_extremos[0]?.obe_min_nombre}. The samples for Ceuta and Melilla are small and their figures have a large margin of error.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'fumadores_diarios_pct', title: 'Daily smokers', fmt: '0.0"%"'},
        {id: 'obesidad_pct', title: 'Obesity', fmt: '0.0"%"'},
        {id: 'exceso_peso_pct', title: 'Overweight or obese', fmt: '0.0"%"'}
    ]}
/>

<DataTable data={ccaa_ult} rows=all link=ruta>
    <Column id=comunidad title="Autonomous community"/>
    <Column id=fumadores_diarios_pct title="Daily smokers" fmt='0.0"%"' contentType=colorscale colorScale=negative/>
    <Column id=obesidad_pct title="Obesity" fmt='0.0"%"' contentType=colorscale colorScale=negative/>
    <Column id=exceso_peso_pct title="Overweight or obese" fmt='0.0"%"'/>
</DataTable>

Choose an autonomous community to see its series since 2006 alongside Spain's, with the changes of regional government.

<LineChart
    data={una_ccaa}
    x=anio_txt
    y=pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% of the population"
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="Daily smokers and obesity: the selected community and Spain (%)"
/>

## The social gradient: more smoking and more obesity with less education

**Own calculation based on the INE health surveys.** Among adults aged 25 to 64, in {gradiente_ult[0]?.anio} **{formatNumber(gradiente_ult[0]?.tab_basico, 1)} %** of those with basic education or less smoked daily, compared with {formatNumber(gradiente_ult[0]?.tab_superior, 1)} % of those with higher education: {formatNumber(gradiente_ult[0]?.tab_coc, 2)} times as many. In {gradiente_ult[0]?.anio_ini} the ratio was {formatNumber(gradiente_ult[0]?.tab_coc_ini, 2)}: smoking has fallen more among the better educated. For obesity the ratio is {formatNumber(gradiente_ult[0]?.obe_coc, 2)} ({formatNumber(gradiente_ult[0]?.obe_basico, 1)} % compared with {formatNumber(gradiente_ult[0]?.obe_superior, 1)} %), and it was {formatNumber(gradiente_ult[0]?.obe_coc_ini, 2)} in {gradiente_ult[0]?.anio_ini}. The 25 to 64 age group is used because older people have less education and smoke less, which would distort the comparison. The method is described in [docs/elaboracion-propia/habitos.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/habitos.md).

<BarChart
    data={estudios_graf}
    x=nivel_estudios
    y=pct
    series=indicador
    type=grouped
    sort=false
    yFmt='0.0"%"'
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Daily smokers and obesity by level of education, aged 25 to 64, {gradiente_ult[0]?.anio} (%)"
/>

<LineChart
    data={gradiente}
    x=anio_txt
    y=cociente_basico_superior
    series=indicador_nombre
    yFmt='0.00'
    yAxisTitle="times (1 = no difference)"
    startingAtZero={false}
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Prevalence with basic education / prevalence with higher education, aged 25 to 64"
/>

Applying the same calculation to the 2019 European Health Interview Survey (education by the international ISCED classification; for 2019 Eurostat does not publish the 25 to 64 group, so the 15 to 64 group is used), Spain can be compared with other countries.

<BarChart
    data={gradiente_ue}
    x=territorio
    y=cociente
    series=indicador
    type=grouped
    sort=false
    yFmt='0.00'
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Social gradient in 2019: prevalence with basic education / with higher education (aged 15 to 64)"
/>

## Drugs: how many people use them?

The Survey on Alcohol and Drugs in Spain (EDADES, run by the National Plan on Drugs) asks the population aged 15 to 64 every two years. In {drogas_resumen[0]?.anio}, **{formatNumber(drogas_resumen[0]?.cannabis, 1)} %** had used cannabis in the past year ({formatNumber(drogas_resumen[0]?.cannabis_1995, 1)} % in 1995) and {formatNumber(drogas_resumen[0]?.cocaina, 1)} % powder cocaine. {formatNumber(drogas_resumen[0]?.hipnos, 1)} % had taken hypnotics and sedatives (tranquillisers or sleeping pills), with or without a prescription, compared with {formatNumber(drogas_resumen[0]?.hipnos_2005, 1)} % in 2005. {formatNumber(drogas_resumen[0]?.alcohol_30, 1)} % had drunk alcohol in the past month and {formatNumber(drogas_resumen[0]?.tabaco_diario, 1)} % smoked daily.

<LineChart
    data={drogas_series}
    x=anio_txt
    y=prevalencia_pct
    series=sustancia
    yFmt='0.0"%"'
    yAxisTitle="% aged 15 to 64, past 12 months"
    colorPalette={['#f59e0b', '#0f766e', '#b91c1c', '#1d4ed8', '#64748b']}
    title="Use in the past 12 months of the most widespread substances (%)"
/>

<LineChart
    data={drogas_ilegales_series}
    x=anio_txt
    y=prevalencia_pct
    series=sustancia
    yFmt='0.0"%"'
    yAxisTitle="% aged 15 to 64, past 12 months"
    colorPalette={['#64748b', '#0f766e', '#b91c1c', '#a855f7', '#1d4ed8']}
    title="Illegal drug use in the past 12 months (%)"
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
    title="Use in the past 12 months by substance in {drogas_resumen[0]?.anio} (% aged 15 to 64)"
/>

## Drug treatment and drug-related deaths

In {admisiones_tot[0]?.anio} there were {formatNumber(admisiones_tot[0]?.total, 0)} admissions to treatment for alcohol or other drugs in public and publicly funded centres, {formatNumber(admisiones_tot[0]?.tasa, 0)} per 100,000 inhabitants. Alcohol and cocaine are the two drugs that account for the most treatment admissions.

<BarChart
    data={admisiones}
    x=droga
    y=admisiones_por_100k_hab
    swapXY=true
    sort=false
    yFmt='0.0'
    colorPalette={['#b91c1c']}
    title="Admissions to treatment by main drug in {admisiones_tot[0]?.anio} (per 100,000 inhabitants)"
/>

The Spanish Observatory on Drugs and Addictions estimates that in {muertes_ult[0]?.anio} **{formatNumber(muertes_ult[0]?.defunciones, 0)} people** died from an acute reaction after using drugs ({formatNumber(muertes_ult[0]?.tasa, 1)} per 100,000 inhabitants). The peak of the series was in {muertes_ult[0]?.anio_max}, at the height of the heroin epidemic: {formatNumber(muertes_ult[0]?.def_max, 0)} deaths, {formatNumber(muertes_ult[0]?.tasa_max, 1)} per 100,000. The lowest point was {formatNumber(muertes_ult[0]?.tasa_min, 1)} in {muertes_ult[0]?.anio_min}. The INE death register counts fewer cases because many of these deaths are coded under another cause.

<LineChart
    data={muertes}
    x=anio_txt
    y=defunciones_por_100k_hab
    series=fuente
    yFmt='0.0'
    yAxisTitle="deaths per 100,000 inhabitants"
    seriesColors={{'Estimación nacional (OEDA)': '#b91c1c', 'Registro de defunciones del INE': '#64748b'}}
    title="Deaths from acute reaction to drugs (per 100,000 inhabitants)"
/>

Compared with Europe, using Eurostat's age-standardised rates, in {mort_drogas_ue[0]?.anio} {formatNumber(mort_drogas_ue[0]?.es_drogas, 2)} people per 100,000 died in Spain from drug dependence ({formatNumber(mort_drogas_ue[0]?.ue_drogas, 2)} on average in the EU-27) and {formatNumber(mort_drogas_ue[0]?.es_alcohol, 2)} from alcohol-related disorders ({formatNumber(mort_drogas_ue[0]?.ue_alcohol, 2)} in the EU-27). Each country codes these deaths differently, so the comparison is only indicative.

## Depression and mental health

In the 2019 European Health Interview Survey, **{formatNumber(depresion_es[0]?.es, 1)} %** of the Spanish population aged 15 and over had depressive symptoms, compared with an EU-27 average of {formatNumber(depresion_es[0]?.ue, 1)} %. Among women the figure was {formatNumber(depresion_es[0]?.es_m, 1)} %, among men {formatNumber(depresion_es[0]?.es_h, 1)} %, and among those over 65, {formatNumber(depresion_es[0]?.es_65, 1)} %.

<BarChart
    data={depresion_ue}
    x=territorio
    y=valor_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Population with depressive symptoms in 2019 (% of those aged 15 and over)"
/>

In {psiquiatras_ult[0]?.anio} Spain had **{formatNumber(psiquiatras_ult[0]?.es, 1)} psychiatrists per 100,000 inhabitants**, compared with {formatNumber(psiquiatras_ult[0]?.de, 1)} in Germany and {formatNumber(psiquiatras_ult[0]?.fr, 1)} in France. Each country counts doctors in its own way (practising, professionally active or licensed).

<LineChart
    data={psiquiatras}
    x=anio_txt
    y=valor_por_100k_hab
    series=pais
    yFmt='0.0'
    yAxisTitle="per 100,000 inhabitants"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Psychiatrists per 100,000 inhabitants"
/>

<LineChart
    data={altas_mentales}
    x=anio_txt
    y=valor_por_100k_hab
    series=pais
    yFmt='#,##0'
    yAxisTitle="discharges per 100,000 inhabitants"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Hospital discharges for mental disorders (per 100,000 inhabitants)"
/>

## Suicide

In {suicidio_es_ult[0]?.anio}, **{formatNumber(suicidio_es_ult[0]?.defunciones, 0)} people** died by suicide in Spain, {formatNumber(suicidio_es_ult[0]?.tasa_100k, 1)} per 100,000 inhabitants (crude rate, INE). Using Eurostat's age-standardised rate, which allows countries with populations of different ages to be compared, Spain had a rate of {formatNumber(suicidio_ue_ult[0]?.es, 1)} per 100,000 in {suicidio_ue_ult[0]?.anio}, compared with an EU-27 average of {formatNumber(suicidio_ue_ult[0]?.ue, 1)}. The rate for men ({formatNumber(suicidio_ue_ult[0]?.es_h, 1)}) is {formatNumber(suicidio_ue_ult[0]?.es_h / suicidio_ue_ult[0]?.es_m, 1)} times that for women ({formatNumber(suicidio_ue_ult[0]?.es_m, 1)}).

<LineChart
    data={suicidio_es_total}
    x=anio_txt
    y=tasa_100k
    yFmt='0.0'
    yAxisTitle="suicides per 100,000 inhabitants"
    colorPalette={['#b91c1c']}
    title="Suicides per 100,000 inhabitants in Spain (crude rate)"
/>

<LineChart
    data={suicidio_ue}
    x=anio_txt
    y=tasa_estandarizada_por_100k_hab
    series=territorio
    yFmt='0.0'
    yAxisTitle="per 100,000, age-standardised"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Age-standardised suicide rate: Spain and Europe"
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
    title="Suicides per 100,000 inhabitants by autonomous community, {suicidio_es_ult[0]?.anio} (crude rate)"
/>

The communities with older populations have higher crude rates partly because of the age of their population. If you need help or know someone who might, call **024**, the Spanish suicide prevention helpline (free, confidential, 24 hours a day).

## Voluntary termination of pregnancy

In {ive_ult[0]?.anio}, **{formatNumber(ive_ult[0]?.ive, 0)} voluntary terminations of pregnancy** were reported, {formatNumber(ive_ult[0]?.tasa, 2)} per 1,000 women aged 15 to 44 ({formatNumber(ive_ult[0]?.tasa_ini, 2)} in {ive_ult[0]?.anio_ini}). Only **{formatNumber(ive_ult[0]?.publico, 1)} %** were performed in public centres ({formatNumber(ive_ult[0]?.publico_ini, 1)} % in {ive_ult[0]?.anio_ini}); the rest took place in private clinics, most of them under contract with the public health system.

<LineChart
    data={ive_es}
    x=anio_txt
    y=centro_publico_pct
    yFmt='0.0"%"'
    yAxisTitle="% of abortions"
    colorPalette={['#1d4ed8']}
    title="Abortions performed in public centres in Spain (%)"
/>

With Eurostat data the rate can be followed from 1990 and compared with other countries (own calculation: registered abortions among women aged 15 to 44). In 1990 it was {formatNumber(ive_ue_ult[0]?.es_1990, 1)} per 1,000 in Spain. Each country records abortions in its own way, so the comparison is only indicative.

<LineChart
    data={ive_ue}
    x=anio_txt
    y=ive_por_1000_mujeres_15_44
    series=pais
    yFmt='0.0'
    yAxisTitle="per 1,000 women aged 15 to 44"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Voluntary terminations of pregnancy per 1,000 women aged 15 to 44"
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
    title="Abortions per 1,000 women aged 15 to 44 by autonomous community of residence, {ive_ult[0]?.anio}"
/>

**Own calculation: who performs abortions in each autonomous community?** The service is the responsibility of each community, which can provide it in its own hospitals and centres or refer it to private clinics. Using the Ministry's tables by the woman's community of residence, in {ive_ult[0]?.anio} there were {ive_publico_extremos[0]?.n_menos_5} autonomous communities or cities where less than 5 % of abortions were performed in a public centre; at the other end was {ive_publico_extremos[0]?.max_nombre}, with {formatNumber(ive_publico_extremos[0]?.max_pct, 1)} %. A woman may have an abortion in a community other than her own; here the community of residence is counted.

<BarChart
    data={ive_ccaa}
    x=comunidad
    y=centro_publico_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Abortions performed in public centres by autonomous community of residence, {ive_ult[0]?.anio} (%)"
/>

<LineChart
    data={ive_una_ccaa}
    x=anio_txt
    y=ive_por_1000_mujeres_15_44
    series=territorio
    yFmt='0.00'
    yAxisTitle="per 1,000 women aged 15 to 44"
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="Abortions per 1,000 women aged 15 to 44: the community selected above and Spain"
/>

## Flu vaccination among older people

In the {vacunacion_ult[0]?.anio} campaign, **{formatNumber(vacunacion_ult[0]?.es, 1)} %** of people over 65 were vaccinated against flu, compared with an EU-27 average of {formatNumber(vacunacion_ult[0]?.ue, 1)} % in {vacunacion_ult[0]?.anio_ue}. The WHO and EU target is 75 %.

<LineChart
    data={vacunacion}
    x=anio_txt
    y=vacunados_gripe_65_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% of those aged 65 and over vaccinated"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Flu vaccination among people aged 65 and over (%)"
/>

---

**Sources:** INE: National Health Survey (Encuesta Nacional de Salud) [2006](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2006/p03/&file=pcaxis), [2011](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2011/p03/&file=pcaxis) and [2017](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2017/p03/&file=pcaxis); European Health Survey in Spain (Encuesta Europea de Salud en España) [2009](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2009/p03/&file=pcaxis), [2014](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2014/p03/&file=pcaxis) and [2020](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2019/p03/&file=pcaxis); [Spanish Health Survey 2023](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736177114&menu=resultados&idp=1254735573175); [deaths by cause of death](https://www.ine.es/jaxiT3/Tabla.htm?t=9936). Eurostat: [smokers, hlth_ehis_sk1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_sk1e/default/table); [body mass index, hlth_ehis_bm1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_bm1e/default/table); [alcohol, hlth_ehis_al1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_al1e/default/table); [physical activity, hlth_ehis_pe9e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_pe9e/default/table); [fruit and vegetables, hlth_ehis_fv3e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_fv3e/default/table); [depressive symptoms, hlth_ehis_mh1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_mh1e/default/table); [chronic depression, hlth_ehis_cd1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_cd1e/default/table); [obesity, sdg_02_10](https://ec.europa.eu/eurostat/databrowser/view/sdg_02_10/default/table); [standardised mortality by cause, hlth_cd_asdr2](https://ec.europa.eu/eurostat/databrowser/view/hlth_cd_asdr2/default/table); [psychiatrists, hlth_rs_spec](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_spec/default/table); [hospital discharges, hlth_co_disch2](https://ec.europa.eu/eurostat/databrowser/view/hlth_co_disch2/default/table); [flu vaccination, hlth_ps_immu](https://ec.europa.eu/eurostat/databrowser/view/hlth_ps_immu/default/table); [abortions, demo_fabort](https://ec.europa.eu/eurostat/databrowser/view/demo_fabort/default/table) and [population, demo_pjangroup](https://ec.europa.eu/eurostat/databrowser/view/demo_pjangroup/default/table). Ministry of Health: Spanish Observatory on Drugs and Addictions (OEDA), [Statistics 2025](https://pnsd.sanidad.gob.es/profesionales/sistemasInformacion/informesEstadisticas/pdf/2025_OEDA_Estadisticas.pdf) (EDADES, admissions to treatment and mortality from acute reaction); Voluntary termination of pregnancy, final data for [2023](https://www.sanidad.gob.es/areas/promocionPrevencion/embarazo/docs/IVE_2023.pdf) and [2024](https://www.sanidad.gob.es/areas/promocionPrevencion/embarazo/docs/IVE_2024.pdf).

**Notes:** health surveys record what respondents report; self-reported weight and height tend to give lower obesity than measured values. Smoking was asked of people over 16 in 2006 and 2009 and of people over 15 since 2011. The 2023 Spanish Health Survey was carried out between September 2023 and August 2024. The education groups of 2009 and 2011 have been grouped into the three used by the INE since 2014. The OEDA definition of death from acute reaction to drugs changed in 1996, 2003 and 2020 (ages and substances included). Eurostat's abortion rate (own calculation) differs slightly from the Ministry's because it uses a different population. The social gradient, the share of abortions in public centres by community and the European abortion rate are SpainFacts' own calculations.
