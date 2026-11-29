---
title: "Hàbits de vida, drogues i salut mental"
description: "Tabac, obesitat, alcohol, exercici i dieta dels espanyols per comunitat i nivell d'estudis des del 2006, consum de drogues des del 1995, morts per drogues, depressió, suïcidi, interrupció voluntària de l'embaràs i vacunació, amb la comparació europea."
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

<Dropdown name=ccaa data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunitat" defaultValue="01" />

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

# 🚭 Hàbits de vida, drogues i salut mental

Quant fumen, beuen, es mouen i pesen els espanyols, com canvia segons el nivell d'estudis i la comunitat, quines drogues es consumeixen i quantes morts causen, quanta depressió i quants suïcidis hi ha, i quants embarassos s'interrompen. Cada dada es compara amb la mitjana de la UE i amb Alemanya, França, Itàlia i Portugal. Les xifres per persona van en **percentatge de la població** o **per 100.000 habitants**. L'esperança de vida, les causes de mort i el sistema sanitari són a [Salut](/ca/sociedad/salud).

<Grid cols=4>
    <KpiCard
        title="Fumadors diaris"
        value={factores_ult[0]?.fum}
        formattedValue="{formatNumber(factores_ult[0]?.fum, 1)} %"
        period="{factores_ult[0]?.anio} · 15 anys o més · {formatNumber(factores_ult[0]?.fum_2006, 1)} % el 2006"
        direction="positive-down"
        source="INE (enquestes de salut)"
        sparklineData={factores_es_total.map(d => ({...d, y: d.fumadores_diarios_pct}))}
    />
    <KpiCard
        title="Adults amb obesitat"
        value={factores_ult[0]?.obe}
        formattedValue="{formatNumber(factores_ult[0]?.obe, 1)} %"
        period="{factores_ult[0]?.anio} · 18 anys o més · amb sobrepès, {formatNumber(factores_ult[0]?.exceso, 0)} %"
        direction="positive-down"
        source="INE (enquestes de salut)"
        sparklineData={factores_es_total.map(d => ({...d, y: d.obesidad_pct}))}
    />
    <KpiCard
        title="Morts per drogues"
        value={muertes_ult[0]?.tasa}
        formattedValue="{formatNumber(muertes_ult[0]?.tasa, 1)} per 100.000 hab."
        period="{muertes_ult[0]?.anio} · {formatNumber(muertes_ult[0]?.defunciones, 0)} morts per reacció aguda"
        direction="positive-down"
        source="OEDA (Ministeri de Sanitat)"
        sparklineData={muertes_oeda.map(d => ({...d, y: d.defunciones_por_100k_hab}))}
    />
    <KpiCard
        title="Interrupcions voluntàries de l'embaràs"
        value={ive_ult[0]?.tasa}
        formattedValue="{formatNumber(ive_ult[0]?.tasa, 2)} per 1.000 dones"
        period="{ive_ult[0]?.anio} · 15 a 44 anys · {formatNumber(ive_ult[0]?.ive, 0)} IVE"
        direction="positive-down"
        source="Ministeri de Sanitat"
        sparklineData={ive_es.map(d => ({...d, y: d.ive_por_1000_mujeres_15_44}))}
    />
</Grid>

## Quants fumen i quants tenen obesitat?

Les enquestes de salut de l'INE (Enquesta Nacional de Salut i Enquesta Europea de Salut a Espanya, cada dos o tres anys) pregunten a una mostra de la població pels seus hàbits. El {factores_ult[0]?.anio} fumava cada dia el **{formatNumber(factores_ult[0]?.fum, 1)} %** de la població de 15 anys o més, davant del {formatNumber(factores_ult[0]?.fum_2006, 1)} % el 2006: el {formatNumber(factores_ult[0]?.fum_h, 1)} % dels homes i el {formatNumber(factores_ult[0]?.fum_m, 1)} % de les dones. L'obesitat amb prou feines ha canviat: el {formatNumber(factores_ult[0]?.obe, 1)} % dels adults ({formatNumber(factores_ult[0]?.obe_2006, 1)} % el 2006), i el {formatNumber(factores_ult[0]?.exceso, 0)} % té sobrepès o obesitat.

<LineChart
    data={factores_series}
    x=anio_txt
    y=pct
    series=indicador
    yFmt='0.0"%"'
    yAxisTitle="% de la població"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Fumadors diaris, obesitat i sobrepès a Espanya (%)"
/>

<LineChart
    data={fumadores_sexo}
    x=anio_txt
    y=fumadores_diarios_pct
    series=sexo
    yFmt='0.0"%"'
    yAxisTitle="% que fuma cada dia"
    seriesColors={{'Hombres': '#1d4ed8', 'Mujeres': '#b91c1c'}}
    title="Fumadors diaris per sexe (%)"
/>

En l'última Enquesta Europea de Salut (2019), Espanya era a prop de la mitjana de la UE en tabac i obesitat. La sèrie d'obesitat d'Eurostat inclou edicions posteriors: el {obesidad_ue_ult[0]?.anio}, el {formatNumber(obesidad_ue_ult[0]?.es, 1)} % dels adults espanyols tenia obesitat, davant del {formatNumber(obesidad_ue_ult[0]?.ue, 1)} % de mitjana a la UE-27.

<BarChart
    data={fumadores_paises}
    x=territorio
    y=valor_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Fumadors diaris a la UE el 2019 (% de 15 anys o més)"
/>

<LineChart
    data={obesidad_serie}
    x=anio_txt
    y=valor_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% dels adults"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Adults amb obesitat (%)"
/>

## Alcohol, exercici i dieta davant d'Europa

L'Enquesta Europea de Salut del 2019 permet comparar altres hàbits. A Espanya bevia alcohol cada dia el {formatNumber(comparativa_2019[3]?.espana, 1)} % de la població de 15 anys o més (mitjana de la UE-27: {formatNumber(comparativa_2019[3]?.media_ue, 1)} %) i cada setmana sense arribar a diari, el {formatNumber(comparativa_2019[4]?.espana, 1)} % ({formatNumber(comparativa_2019[4]?.media_ue, 1)} % a la UE-27). El {formatNumber(comparativa_2019[5]?.espana, 1)} % feia l'exercici aeròbic que recomana l'OMS, 150 minuts a la setmana ({formatNumber(comparativa_2019[5]?.media_ue, 1)} % a la UE-27).

<DataTable data={comparativa_2019} rows=all>
    <Column id=indicador title="Percentatge de la població que..."/>
    <Column id=espana title="Espanya" fmt='0.0"%"'/>
    <Column id=media_ue title="Mitjana UE-27" fmt='0.0"%"'/>
    <Column id=alemania title="Alemanya" fmt='0.0"%"'/>
    <Column id=francia title="França" fmt='0.0"%"'/>
    <Column id=italia title="Itàlia" fmt='0.0"%"'/>
    <Column id=portugal title="Portugal" fmt='0.0"%"'/>
</DataTable>

Dades del 2019, població de 15 anys o més llevat que s'indiqui una altra cosa. La pròxima onada de l'enquesta europea és del 2025.

## Hi ha diferències per comunitat?

El {ccaa_ult[0]?.anio} el percentatge de fumadors diaris anava del {formatNumber(ccaa_extremos[0]?.fum_max, 1)} % de {ccaa_extremos[0]?.fum_max_nombre} al {formatNumber(ccaa_extremos[0]?.fum_min, 1)} % de {ccaa_extremos[0]?.fum_min_nombre}. L'obesitat, del {formatNumber(ccaa_extremos[0]?.obe_max, 1)} % de {ccaa_extremos[0]?.obe_max_nombre} al {formatNumber(ccaa_extremos[0]?.obe_min, 1)} % de {ccaa_extremos[0]?.obe_min_nombre}. Les mostres de Ceuta i Melilla són petites i les seves xifres tenen molt d'error.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'fumadores_diarios_pct', title: 'Fumadors diaris', fmt: '0.0"%"'},
        {id: 'obesidad_pct', title: 'Obesitat', fmt: '0.0"%"'},
        {id: 'exceso_peso_pct', title: 'Sobrepès o obesitat', fmt: '0.0"%"'}
    ]}
/>

<DataTable data={ccaa_ult} rows=all link=ruta>
    <Column id=comunidad title="Comunitat"/>
    <Column id=fumadores_diarios_pct title="Fumadors diaris" fmt='0.0"%"' contentType=colorscale colorScale=negative/>
    <Column id=obesidad_pct title="Obesitat" fmt='0.0"%"' contentType=colorscale colorScale=negative/>
    <Column id=exceso_peso_pct title="Sobrepès o obesitat" fmt='0.0"%"'/>
</DataTable>

Tria una comunitat per veure'n la sèrie des del 2006 davant de la d'Espanya, amb els canvis de govern autonòmic.

<LineChart
    data={una_ccaa}
    x=anio_txt
    y=pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% de la població"
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="Fumadors diaris i obesitat: la comunitat triada i Espanya (%)"
/>

## El gradient social: més tabac i més obesitat amb menys estudis

**Elaboració pròpia a partir de les enquestes de salut de l'INE.** Entre els adults de 25 a 64 anys, el {gradiente_ult[0]?.anio} fumava cada dia el **{formatNumber(gradiente_ult[0]?.tab_basico, 1)} %** dels qui tenen estudis bàsics o inferiors i el {formatNumber(gradiente_ult[0]?.tab_superior, 1)} % dels qui tenen estudis superiors: {formatNumber(gradiente_ult[0]?.tab_coc, 2)} vegades més. El {gradiente_ult[0]?.anio_ini} la proporció era de {formatNumber(gradiente_ult[0]?.tab_coc_ini, 2)}: el tabac ha baixat més entre els qui tenen més estudis. En obesitat la proporció és de {formatNumber(gradiente_ult[0]?.obe_coc, 2)} ({formatNumber(gradiente_ult[0]?.obe_basico, 1)} % davant del {formatNumber(gradiente_ult[0]?.obe_superior, 1)} %), i era de {formatNumber(gradiente_ult[0]?.obe_coc_ini, 2)} el {gradiente_ult[0]?.anio_ini}. S'utilitza el grup de 25 a 64 anys perquè els més grans tenen menys estudis i fumen menys, i això deformaria la comparació. El mètode és a [docs/elaboracion-propia/habitos.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/habitos.md).

<BarChart
    data={estudios_graf}
    x=nivel_estudios
    y=pct
    series=indicador
    type=grouped
    sort=false
    yFmt='0.0"%"'
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Fumadors diaris i obesitat per nivell d'estudis, 25 a 64 anys, {gradiente_ult[0]?.anio} (%)"
/>

<LineChart
    data={gradiente}
    x=anio_txt
    y=cociente_basico_superior
    series=indicador_nombre
    yFmt='0.00'
    yAxisTitle="vegades (1 = sense diferència)"
    startingAtZero={false}
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Prevalença amb estudis bàsics / prevalença amb estudis superiors, 25 a 64 anys"
/>

Amb el mateix càlcul a l'Enquesta Europea de Salut del 2019 (estudis segons la classificació internacional ISCED; el 2019 Eurostat no publica el grup de 25 a 64 anys i s'utilitza el de 15 a 64), Espanya es pot comparar amb altres països.

<BarChart
    data={gradiente_ue}
    x=territorio
    y=cociente
    series=indicador
    type=grouped
    sort=false
    yFmt='0.00'
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Gradient social el 2019: prevalença amb estudis bàsics / amb estudis superiors (15 a 64 anys)"
/>

## Drogues: quants en consumeixen?

L'Enquesta sobre Alcohol i Drogues a Espanya (EDADES, del Pla Nacional sobre Drogues) pregunta cada dos anys a la població de 15 a 64 anys. El {drogas_resumen[0]?.anio}, el **{formatNumber(drogas_resumen[0]?.cannabis, 1)} %** havia consumit cànnabis en l'últim any ({formatNumber(drogas_resumen[0]?.cannabis_1995, 1)} % el 1995) i el {formatNumber(drogas_resumen[0]?.cocaina, 1)} %, cocaïna en pols. El {formatNumber(drogas_resumen[0]?.hipnos, 1)} % havia pres hipnosedants (tranquil·litzants o somnífers), amb recepta o sense, davant del {formatNumber(drogas_resumen[0]?.hipnos_2005, 1)} % el 2005. El {formatNumber(drogas_resumen[0]?.alcohol_30, 1)} % havia begut alcohol en l'últim mes i el {formatNumber(drogas_resumen[0]?.tabaco_diario, 1)} % fumava cada dia.

<LineChart
    data={drogas_series}
    x=anio_txt
    y=prevalencia_pct
    series=sustancia
    yFmt='0.0"%"'
    yAxisTitle="% de 15 a 64 anys, últims 12 mesos"
    colorPalette={['#f59e0b', '#0f766e', '#b91c1c', '#1d4ed8', '#64748b']}
    title="Consum en els últims 12 mesos de les substàncies més esteses (%)"
/>

<LineChart
    data={drogas_ilegales_series}
    x=anio_txt
    y=prevalencia_pct
    series=sustancia
    yFmt='0.0"%"'
    yAxisTitle="% de 15 a 64 anys, últims 12 mesos"
    colorPalette={['#64748b', '#0f766e', '#b91c1c', '#a855f7', '#1d4ed8']}
    title="Consum de drogues il·legals en els últims 12 mesos (%)"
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
    title="Consum en els últims 12 mesos per substància el {drogas_resumen[0]?.anio} (% de 15 a 64 anys)"
/>

## Tractaments i morts per drogues

El {admisiones_tot[0]?.anio} hi va haver {formatNumber(admisiones_tot[0]?.total, 0)} admissions a tractament per alcohol o altres drogues als centres públics i concertats, {formatNumber(admisiones_tot[0]?.tasa, 0)} per cada 100.000 habitants. L'alcohol i la cocaïna són les dues drogues que motiven més tractaments.

<BarChart
    data={admisiones}
    x=droga
    y=admisiones_por_100k_hab
    swapXY=true
    sort=false
    yFmt='0.0'
    colorPalette={['#b91c1c']}
    title="Admissions a tractament per droga principal el {admisiones_tot[0]?.anio} (per 100.000 habitants)"
/>

L'Observatori Espanyol de les Drogues i les Addiccions estima que el {muertes_ult[0]?.anio} van morir **{formatNumber(muertes_ult[0]?.defunciones, 0)} persones** per reacció aguda després de consumir drogues ({formatNumber(muertes_ult[0]?.tasa, 1)} per 100.000 habitants). El màxim de la sèrie va ser el {muertes_ult[0]?.anio_max}, en plena epidèmia d'heroïna: {formatNumber(muertes_ult[0]?.def_max, 0)} morts, {formatNumber(muertes_ult[0]?.tasa_max, 1)} per 100.000. El mínim, {formatNumber(muertes_ult[0]?.tasa_min, 1)} el {muertes_ult[0]?.anio_min}. El registre de defuncions de l'INE compta menys casos perquè moltes morts es codifiquen amb una altra causa.

<LineChart
    data={muertes}
    x=anio_txt
    y=defunciones_por_100k_hab
    series=fuente
    yFmt='0.0'
    yAxisTitle="morts per 100.000 habitants"
    seriesColors={{'Estimación nacional (OEDA)': '#b91c1c', 'Registro de defunciones del INE': '#64748b'}}
    title="Morts per reacció aguda a drogues (per 100.000 habitants)"
/>

Davant d'Europa, amb les taxes estandarditzades per edat d'Eurostat, el {mort_drogas_ue[0]?.anio} van morir a Espanya {formatNumber(mort_drogas_ue[0]?.es_drogas, 2)} persones per cada 100.000 per dependència de drogues ({formatNumber(mort_drogas_ue[0]?.ue_drogas, 2)} de mitjana a la UE-27) i {formatNumber(mort_drogas_ue[0]?.es_alcohol, 2)} per trastorns deguts a l'alcohol ({formatNumber(mort_drogas_ue[0]?.ue_alcohol, 2)} a la UE-27). Cada país codifica aquestes morts de manera diferent, de manera que la comparació és orientativa.

## Depressió i salut mental

En l'Enquesta Europea de Salut del 2019, el **{formatNumber(depresion_es[0]?.es, 1)} %** de la població espanyola de 15 anys o més tenia símptomes depressius, davant del {formatNumber(depresion_es[0]?.ue, 1)} % de mitjana a la UE-27. Entre les dones, el {formatNumber(depresion_es[0]?.es_m, 1)} %, i entre els homes, el {formatNumber(depresion_es[0]?.es_h, 1)} %; entre els majors de 65 anys, el {formatNumber(depresion_es[0]?.es_65, 1)} %.

<BarChart
    data={depresion_ue}
    x=territorio
    y=valor_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Població amb símptomes depressius el 2019 (% de 15 anys o més)"
/>

Espanya tenia el {psiquiatras_ult[0]?.anio} **{formatNumber(psiquiatras_ult[0]?.es, 1)} psiquiatres per cada 100.000 habitants**, davant de {formatNumber(psiquiatras_ult[0]?.de, 1)} a Alemanya i {formatNumber(psiquiatras_ult[0]?.fr, 1)} a França. Cada país compta els metges d'una manera (en exercici, professionalment actius o col·legiats).

<LineChart
    data={psiquiatras}
    x=anio_txt
    y=valor_por_100k_hab
    series=pais
    yFmt='0.0'
    yAxisTitle="per 100.000 habitants"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Psiquiatres per 100.000 habitants"
/>

<LineChart
    data={altas_mentales}
    x=anio_txt
    y=valor_por_100k_hab
    series=pais
    yFmt='#,##0'
    yAxisTitle="altes per 100.000 habitants"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Altes hospitalàries per trastorns mentals (per 100.000 habitants)"
/>

## Suïcidi

El {suicidio_es_ult[0]?.anio} es van suïcidar a Espanya **{formatNumber(suicidio_es_ult[0]?.defunciones, 0)} persones**, {formatNumber(suicidio_es_ult[0]?.tasa_100k, 1)} per cada 100.000 habitants (taxa bruta, INE). Amb la taxa estandarditzada per edat d'Eurostat, que permet comparar països amb poblacions d'edat diferent, Espanya tenia el {suicidio_ue_ult[0]?.anio} una taxa de {formatNumber(suicidio_ue_ult[0]?.es, 1)} per 100.000, davant de {formatNumber(suicidio_ue_ult[0]?.ue, 1)} de mitjana a la UE-27. La dels homes ({formatNumber(suicidio_ue_ult[0]?.es_h, 1)}) és {formatNumber(suicidio_ue_ult[0]?.es_h / suicidio_ue_ult[0]?.es_m, 1)} vegades la de les dones ({formatNumber(suicidio_ue_ult[0]?.es_m, 1)}).

<LineChart
    data={suicidio_es_total}
    x=anio_txt
    y=tasa_100k
    yFmt='0.0'
    yAxisTitle="suïcidis per 100.000 habitants"
    colorPalette={['#b91c1c']}
    title="Suïcidis per 100.000 habitants a Espanya (taxa bruta)"
/>

<LineChart
    data={suicidio_ue}
    x=anio_txt
    y=tasa_estandarizada_por_100k_hab
    series=territorio
    yFmt='0.0'
    yAxisTitle="per 100.000, estandarditzada per edat"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Taxa de suïcidi estandarditzada per edat: Espanya i Europa"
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
    title="Suïcidis per 100.000 habitants per comunitat, {suicidio_es_ult[0]?.anio} (taxa bruta)"
/>

Les comunitats més envellides tenen taxes brutes més altes en part per l'edat de la seva població. Si necessites ajuda o coneixes algú que la pugui necessitar, truca al **024**, la línia d'atenció a la conducta suïcida (gratuïta, confidencial, 24 hores).

## Interrupció voluntària de l'embaràs

El {ive_ult[0]?.anio} es van notificar **{formatNumber(ive_ult[0]?.ive, 0)} interrupcions voluntàries de l'embaràs**, {formatNumber(ive_ult[0]?.tasa, 2)} per cada 1.000 dones de 15 a 44 anys ({formatNumber(ive_ult[0]?.tasa_ini, 2)} el {ive_ult[0]?.anio_ini}). Només el **{formatNumber(ive_ult[0]?.publico, 1)} %** es va fer en centres públics ({formatNumber(ive_ult[0]?.publico_ini, 1)} % el {ive_ult[0]?.anio_ini}); la resta, en clíniques privades, majoritàriament concertades amb la sanitat pública.

<LineChart
    data={ive_es}
    x=anio_txt
    y=centro_publico_pct
    yFmt='0.0"%"'
    yAxisTitle="% de les IVE"
    colorPalette={['#1d4ed8']}
    title="IVE fetes en centres públics a Espanya (%)"
/>

Amb les dades d'Eurostat es pot seguir la taxa des del 1990 i comparar-la amb altres països (elaboració pròpia: avortaments registrats entre les dones de 15 a 44 anys). El 1990 era de {formatNumber(ive_ue_ult[0]?.es_1990, 1)} per 1.000 a Espanya. Cada país registra els avortaments a la seva manera, de manera que la comparació és orientativa.

<LineChart
    data={ive_ue}
    x=anio_txt
    y=ive_por_1000_mujeres_15_44
    series=pais
    yFmt='0.0'
    yAxisTitle="per 1.000 dones de 15 a 44 anys"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Interrupcions voluntàries de l'embaràs per 1.000 dones de 15 a 44 anys"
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
    title="IVE per 1.000 dones de 15 a 44 anys segons la comunitat de residència, {ive_ult[0]?.anio}"
/>

**Elaboració pròpia: qui fa els avortaments a cada comunitat?** La prestació és competència de cada comunitat, que la pot fer als seus hospitals i centres o derivar-la a clíniques privades. Amb les taules del Ministeri per comunitat de residència de la dona, el {ive_ult[0]?.anio} hi va haver {ive_publico_extremos[0]?.n_menos_5} comunitats o ciutats autònomes on menys del 5 % de les IVE es va fer en un centre públic; a l'altre extrem, {ive_publico_extremos[0]?.max_nombre}, amb el {formatNumber(ive_publico_extremos[0]?.max_pct, 1)} %. Una dona pot avortar en una comunitat diferent de la seva; aquí compta la de residència.

<BarChart
    data={ive_ccaa}
    x=comunidad
    y=centro_publico_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="IVE fetes en centres públics per comunitat de residència, {ive_ult[0]?.anio} (%)"
/>

<LineChart
    data={ive_una_ccaa}
    x=anio_txt
    y=ive_por_1000_mujeres_15_44
    series=territorio
    yFmt='0.00'
    yAxisTitle="per 1.000 dones de 15 a 44 anys"
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="IVE per 1.000 dones de 15 a 44 anys: la comunitat triada a dalt i Espanya"
/>

## Vacunació de la grip en la gent gran

En la campanya del {vacunacion_ult[0]?.anio} es va vacunar contra la grip el **{formatNumber(vacunacion_ult[0]?.es, 1)} %** dels majors de 65 anys, davant del {formatNumber(vacunacion_ult[0]?.ue, 1)} % de mitjana a la UE-27 el {vacunacion_ult[0]?.anio_ue}. L'objectiu de l'OMS i de la UE és el 75 %.

<LineChart
    data={vacunacion}
    x=anio_txt
    y=vacunados_gripe_65_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de 65 anys o més vacunats"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Vacunació contra la grip dels majors de 65 anys (%)"
/>

---

**Fonts:** INE: Encuesta Nacional de Salud [2006](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2006/p03/&file=pcaxis), [2011](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2011/p03/&file=pcaxis) i [2017](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2017/p03/&file=pcaxis); Encuesta Europea de Salud en España [2009](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2009/p03/&file=pcaxis), [2014](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2014/p03/&file=pcaxis) i [2020](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2019/p03/&file=pcaxis); [Encuesta de Salud de España 2023](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736177114&menu=resultados&idp=1254735573175); [defuncions segons la causa de mort](https://www.ine.es/jaxiT3/Tabla.htm?t=9936). Eurostat: [fumadors, hlth_ehis_sk1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_sk1e/default/table); [índex de massa corporal, hlth_ehis_bm1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_bm1e/default/table); [alcohol, hlth_ehis_al1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_al1e/default/table); [activitat física, hlth_ehis_pe9e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_pe9e/default/table); [fruita i verdura, hlth_ehis_fv3e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_fv3e/default/table); [símptomes depressius, hlth_ehis_mh1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_mh1e/default/table); [depressió crònica, hlth_ehis_cd1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_cd1e/default/table); [obesitat, sdg_02_10](https://ec.europa.eu/eurostat/databrowser/view/sdg_02_10/default/table); [mortalitat estandarditzada per causa, hlth_cd_asdr2](https://ec.europa.eu/eurostat/databrowser/view/hlth_cd_asdr2/default/table); [psiquiatres, hlth_rs_spec](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_spec/default/table); [altes hospitalàries, hlth_co_disch2](https://ec.europa.eu/eurostat/databrowser/view/hlth_co_disch2/default/table); [vacunació de la grip, hlth_ps_immu](https://ec.europa.eu/eurostat/databrowser/view/hlth_ps_immu/default/table); [avortaments, demo_fabort](https://ec.europa.eu/eurostat/databrowser/view/demo_fabort/default/table) i [població, demo_pjangroup](https://ec.europa.eu/eurostat/databrowser/view/demo_pjangroup/default/table). Ministeri de Sanitat: Observatori Espanyol de les Drogues i les Addiccions, [Estadístiques 2025](https://pnsd.sanidad.gob.es/profesionales/sistemasInformacion/informesEstadisticas/pdf/2025_OEDA_Estadisticas.pdf) (EDADES, admissions a tractament i mortalitat per reacció aguda); Interrupció voluntària de l'embaràs, dades definitives [2023](https://www.sanidad.gob.es/areas/promocionPrevencion/embarazo/docs/IVE_2023.pdf) i [2024](https://www.sanidad.gob.es/areas/promocionPrevencion/embarazo/docs/IVE_2024.pdf).

**Notes:** les enquestes de salut recullen el que declaren els entrevistats; el pes i la talla declarats solen donar menys obesitat que la mesurada. El tabac es va preguntar als majors de 16 anys el 2006 i el 2009 i als majors de 15 des del 2011. L'Enquesta de Salut d'Espanya del 2023 es va fer entre setembre del 2023 i agost del 2024. Els grups d'estudis del 2009 i el 2011 s'han agrupat en els tres que utilitza l'INE des del 2014. La definició de mort per reacció aguda a drogues de l'OEDA va canviar el 1996, el 2003 i el 2020 (edats i substàncies incloses). La taxa d'IVE d'Eurostat (elaboració pròpia) difereix una mica de la del Ministeri perquè utilitza una altra població. El gradient social, el percentatge d'IVE en centres públics per comunitat i la taxa europea d'IVE són elaboració pròpia de SpainFacts.
