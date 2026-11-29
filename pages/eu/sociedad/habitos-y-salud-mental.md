---
title: "Bizi-ohiturak, drogak eta osasun mentala"
description: "Tabakoa, obesitatea, alkohola, ariketa fisikoa eta elikadura Espainian autonomia-erkidegoaren eta ikasketa-mailaren arabera 2006tik, drogen kontsumoa 1995etik, drogek eragindako heriotzak, depresioa, suizidioa, haurdunaldiaren borondatezko etendura (IVE) eta txertaketa, Europarekin alderatuta."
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

<Dropdown name=ccaa data={lista_ccaa} value=cod_ccaa label=ccaa title="Autonomia-erkidegoa" defaultValue="01" />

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

# 🚭 Bizi-ohiturak, drogak eta osasun mentala

Zenbat erretzen, edaten eta ariketa fisikoa egiten duten Espainiako biztanleek eta zenbat pisatzen duten, nola aldatzen den hori ikasketa-mailaren eta autonomia-erkidegoaren arabera, zer droga kontsumitzen diren eta zenbat heriotza eragiten dituzten, zenbat depresio eta suizidio dagoen eta zenbat haurdunaldi eteten diren. Datu bakoitza EBko batez bestekoarekin eta Alemania, Frantzia, Italia eta Portugalekin alderatzen da. Pertsona bakoitzeko datuak **biztanleriaren ehuneko** gisa edo **100.000 biztanleko** ematen dira. Bizi-itxaropena, heriotza-kausak eta osasun-sistema [Osasuna](/eu/sociedad/salud) orrian daude.

<Grid cols=4>
    <KpiCard
        title="Egunero erretzen dutenak"
        value={factores_ult[0]?.fum}
        formattedValue="{formatNumber(factores_ult[0]?.fum, 1)} %"
        period="{factores_ult[0]?.anio} · 15 urte eta gehiago · {formatNumber(factores_ult[0]?.fum_2006, 1)} % 2006an"
        direction="positive-down"
        source="INE (osasun-inkestak)"
        sparklineData={factores_es_total.map(d => ({...d, y: d.fumadores_diarios_pct}))}
    />
    <KpiCard
        title="Obesitatea duten helduak"
        value={factores_ult[0]?.obe}
        formattedValue="{formatNumber(factores_ult[0]?.obe, 1)} %"
        period="{factores_ult[0]?.anio} · 18 urte eta gehiago · gainpisua edo obesitatea, {formatNumber(factores_ult[0]?.exceso, 0)} %"
        direction="positive-down"
        source="INE (osasun-inkestak)"
        sparklineData={factores_es_total.map(d => ({...d, y: d.obesidad_pct}))}
    />
    <KpiCard
        title="Drogek eragindako heriotzak"
        value={muertes_ult[0]?.tasa}
        formattedValue="{formatNumber(muertes_ult[0]?.tasa, 1)} 100.000 biztanleko"
        period="{muertes_ult[0]?.anio} · {formatNumber(muertes_ult[0]?.defunciones, 0)} heriotza erreakzio akutuagatik"
        direction="positive-down"
        source="OEDA (Osasun Ministerioa)"
        sparklineData={muertes_oeda.map(d => ({...d, y: d.defunciones_por_100k_hab}))}
    />
    <KpiCard
        title="Haurdunaldiaren borondatezko etendurak"
        value={ive_ult[0]?.tasa}
        formattedValue="{formatNumber(ive_ult[0]?.tasa, 2)} 1.000 emakumeko"
        period="{ive_ult[0]?.anio} · 15 eta 44 urte bitartekoak · {formatNumber(ive_ult[0]?.ive, 0)} abortu"
        direction="positive-down"
        source="Osasun Ministerioa"
        sparklineData={ive_es.map(d => ({...d, y: d.ive_por_1000_mujeres_15_44}))}
    />
</Grid>

## Zenbat jendek erretzen du eta zenbatek du obesitatea?

INEren osasun-inkestek (Osasunaren Inkesta Nazionala eta Espainiako Osasunaren Europako Inkesta, bizpahiru urtean behin) biztanleriaren lagin bati galdetzen diote bere ohiturez. {factores_ult[0]?.anio}. urtean, 15 urteko eta gehiagoko biztanleen **{formatNumber(factores_ult[0]?.fum, 1)} %** erretzen zuen egunero, 2006ko {formatNumber(factores_ult[0]?.fum_2006, 1)} %-aren aldean: gizonen {formatNumber(factores_ult[0]?.fum_h, 1)} % eta emakumeen {formatNumber(factores_ult[0]?.fum_m, 1)} %. Obesitatea ia ez da aldatu: helduen {formatNumber(factores_ult[0]?.obe, 1)} % (2006an, {formatNumber(factores_ult[0]?.obe_2006, 1)} %), eta {formatNumber(factores_ult[0]?.exceso, 0)} %-ak gainpisua edo obesitatea du.

<LineChart
    data={factores_series}
    x=anio_txt
    y=pct
    series=indicador
    yFmt='0.0"%"'
    yAxisTitle="biztanleriaren %"
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Egunero erretzen dutenak, obesitatea eta gainpisua Espainian (%)"
/>

<LineChart
    data={fumadores_sexo}
    x=anio_txt
    y=fumadores_diarios_pct
    series=sexo
    yFmt='0.0"%"'
    yAxisTitle="egunero erretzen dutenen %"
    seriesColors={{'Hombres': '#1d4ed8', 'Mujeres': '#b91c1c'}}
    title="Egunero erretzen dutenak sexuaren arabera (%)"
/>

Osasunaren Europako azken inkestan (2019), Espainia EBko batez bestekotik hurbil zegoen tabakoan eta obesitatean. Eurostaten obesitate-serieak geroagoko edizioak ere baditu: {obesidad_ue_ult[0]?.anio}. urtean, Espainiako helduen {formatNumber(obesidad_ue_ult[0]?.es, 1)} %-ak zuen obesitatea, EB-27ko {formatNumber(obesidad_ue_ult[0]?.ue, 1)} %-eko batez bestekoaren aldean.

<BarChart
    data={fumadores_paises}
    x=territorio
    y=valor_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Egunero erretzen dutenak EBn 2019an (15 urteko eta gehiagokoen %)"
/>

<LineChart
    data={obesidad_serie}
    x=anio_txt
    y=valor_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="helduen %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Obesitatea duten helduak (%)"
/>

## Alkohola, ariketa fisikoa eta elikadura, Europarekin alderatuta

2019ko Osasunaren Europako Inkestak beste ohitura batzuk alderatzeko aukera ematen du. Espainian, 15 urteko eta gehiagoko biztanleen {formatNumber(comparativa_2019[3]?.espana, 1)} %-ak edaten zuen alkohola egunero (EB-27ko batez bestekoa: {formatNumber(comparativa_2019[3]?.media_ue, 1)} %), eta {formatNumber(comparativa_2019[4]?.espana, 1)} %-ak astero, baina ez egunero (EB-27n, {formatNumber(comparativa_2019[4]?.media_ue, 1)} %). {formatNumber(comparativa_2019[5]?.espana, 1)} %-ak egiten zuen OMEk gomendatzen duen ariketa aerobikoa, astean 150 minutu (EB-27n, {formatNumber(comparativa_2019[5]?.media_ue, 1)} %).

<DataTable data={comparativa_2019} rows=all>
    <Column id=indicador title="Biztanleriaren zer zatik..."/>
    <Column id=espana title="Espainia" fmt='0.0"%"'/>
    <Column id=media_ue title="EB-27ko batez bestekoa" fmt='0.0"%"'/>
    <Column id=alemania title="Alemania" fmt='0.0"%"'/>
    <Column id=francia title="Frantzia" fmt='0.0"%"'/>
    <Column id=italia title="Italia" fmt='0.0"%"'/>
    <Column id=portugal title="Portugal" fmt='0.0"%"'/>
</DataTable>

2019ko datuak, 15 urteko eta gehiagoko biztanleak, kontrakoa adierazten ez bada. Europako inkestaren hurrengo aldia 2025ekoa da.

## Ba al dago alderik autonomia-erkidegoen artean?

Azken datuen urtean, {ccaa_ult[0]?.anio}. urtean, egunero erretzen zutenen ehunekoa {formatNumber(ccaa_extremos[0]?.fum_max, 1)} % zen {ccaa_extremos[0]?.fum_max_nombre} erkidegoan eta {formatNumber(ccaa_extremos[0]?.fum_min, 1)} % {ccaa_extremos[0]?.fum_min_nombre} erkidegoan. Obesitatea {formatNumber(ccaa_extremos[0]?.obe_max, 1)} % zen {ccaa_extremos[0]?.obe_max_nombre} erkidegoan eta {formatNumber(ccaa_extremos[0]?.obe_min, 1)} % {ccaa_extremos[0]?.obe_min_nombre} erkidegoan. Ceutako eta Melillako laginak txikiak dira, eta haien datuek errore-tarte handia dute.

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
    attribution="Teselak © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'fumadores_diarios_pct', title: 'Egunero erretzen dutenak', fmt: '0.0"%"'},
        {id: 'obesidad_pct', title: 'Obesitatea', fmt: '0.0"%"'},
        {id: 'exceso_peso_pct', title: 'Gainpisua edo obesitatea', fmt: '0.0"%"'}
    ]}
/>

<DataTable data={ccaa_ult} rows=all link=ruta>
    <Column id=comunidad title="Autonomia-erkidegoa"/>
    <Column id=fumadores_diarios_pct title="Egunero erretzen dutenak" fmt='0.0"%"' contentType=colorscale colorScale=negative/>
    <Column id=obesidad_pct title="Obesitatea" fmt='0.0"%"' contentType=colorscale colorScale=negative/>
    <Column id=exceso_peso_pct title="Gainpisua edo obesitatea" fmt='0.0"%"'/>
</DataTable>

Aukeratu autonomia-erkidego bat 2006az geroztiko serie osoa Espainiakoarekin batera ikusteko, erkidegoko gobernu-aldaketekin.

<LineChart
    data={una_ccaa}
    x=anio_txt
    y=pct
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="biztanleriaren %"
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="Egunero erretzen dutenak eta obesitatea: aukeratutako erkidegoa eta Espainia (%)"
/>

## Gradiente soziala: zenbat eta ikasketa gutxiago, orduan eta tabako eta obesitate gehiago

**Elaborazio propioa, INEren osasun-inkestetan oinarrituta.** 25 eta 64 urte bitarteko helduen artean, {gradiente_ult[0]?.anio}. urtean oinarrizko ikasketak edo gutxiago zituztenen **{formatNumber(gradiente_ult[0]?.tab_basico, 1)} %**-ak erretzen zuen egunero, goi-mailako ikasketak zituztenen {formatNumber(gradiente_ult[0]?.tab_superior, 1)} %-aren aldean: {formatNumber(gradiente_ult[0]?.tab_coc, 2)} aldiz gehiago. {gradiente_ult[0]?.anio_ini}. urtean, zatidura {formatNumber(gradiente_ult[0]?.tab_coc_ini, 2)} zen: tabakoa gehiago jaitsi da ikasketa gehien dituztenen artean. Obesitatean, zatidura {formatNumber(gradiente_ult[0]?.obe_coc, 2)} da ({formatNumber(gradiente_ult[0]?.obe_basico, 1)} %, {formatNumber(gradiente_ult[0]?.obe_superior, 1)} %-aren aldean), eta {formatNumber(gradiente_ult[0]?.obe_coc_ini, 2)} zen {gradiente_ult[0]?.anio_ini}. urtean. 25 eta 64 urte bitarteko taldea erabiltzen da adinekoek ikasketa gutxiago dituztelako eta gutxiago erretzen dutelako, eta horrek alderaketa desitxuratuko lukeelako. Metodoa [docs/elaboracion-propia/habitos.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/habitos.md) fitxategian dago azalduta.

<BarChart
    data={estudios_graf}
    x=nivel_estudios
    y=pct
    series=indicador
    type=grouped
    sort=false
    yFmt='0.0"%"'
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Egunero erretzen dutenak eta obesitatea ikasketa-mailaren arabera, 25-64 urte, {gradiente_ult[0]?.anio} (%)"
/>

<LineChart
    data={gradiente}
    x=anio_txt
    y=cociente_basico_superior
    series=indicador_nombre
    yFmt='0.00'
    yAxisTitle="aldiz (1 = alderik ez)"
    startingAtZero={false}
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Prebalentzia oinarrizko ikasketekin / prebalentzia goi-mailako ikasketekin, 25-64 urte"
/>

Kalkulu bera 2019ko Osasunaren Europako Inkestari aplikatuta (ikasketak ISCED nazioarteko sailkapenaren arabera; 2019rako Eurostatek ez du 25-64 urteko taldea argitaratzen, eta horregatik 15-64 urtekoa erabiltzen da), Espainia beste herrialde batzuekin alderatu daiteke.

<BarChart
    data={gradiente_ue}
    x=territorio
    y=cociente
    series=indicador
    type=grouped
    sort=false
    yFmt='0.00'
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Gradiente soziala 2019an: prebalentzia oinarrizko ikasketekin / goi-mailako ikasketekin (15-64 urte)"
/>

## Drogak: zenbat jendek kontsumitzen ditu?

Espainiako Alkohol eta Drogei buruzko Inkestak (EDADES, Drogen Plan Nazionalak egina) 15 eta 64 urte bitarteko biztanleei galdetzen die bi urtean behin. {drogas_resumen[0]?.anio}. urtean, **{formatNumber(drogas_resumen[0]?.cannabis, 1)} %**-ak kontsumitu zuen cannabisa azken urtean (1995ean, {formatNumber(drogas_resumen[0]?.cannabis_1995, 1)} %), eta {formatNumber(drogas_resumen[0]?.cocaina, 1)} %-ak kokaina hautsa. {formatNumber(drogas_resumen[0]?.hipnos, 1)} %-ak hartu zituen hipnosedatzaileak (lasaigarriak edo loarazleak), errezetarekin edo gabe, 2005eko {formatNumber(drogas_resumen[0]?.hipnos_2005, 1)} %-aren aldean. {formatNumber(drogas_resumen[0]?.alcohol_30, 1)} %-ak alkohola edan zuen azken hilabetean, eta {formatNumber(drogas_resumen[0]?.tabaco_diario, 1)} %-ak egunero erretzen zuen.

<LineChart
    data={drogas_series}
    x=anio_txt
    y=prevalencia_pct
    series=sustancia
    yFmt='0.0"%"'
    yAxisTitle="15-64 urtekoen %, azken 12 hilabeteak"
    colorPalette={['#f59e0b', '#0f766e', '#b91c1c', '#1d4ed8', '#64748b']}
    title="Substantzia hedatuenen kontsumoa azken 12 hilabeteetan (%)"
/>

<LineChart
    data={drogas_ilegales_series}
    x=anio_txt
    y=prevalencia_pct
    series=sustancia
    yFmt='0.0"%"'
    yAxisTitle="15-64 urtekoen %, azken 12 hilabeteak"
    colorPalette={['#64748b', '#0f766e', '#b91c1c', '#a855f7', '#1d4ed8']}
    title="Legez kanpoko drogen kontsumoa azken 12 hilabeteetan (%)"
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
    title="Kontsumoa azken 12 hilabeteetan substantziaren arabera, {drogas_resumen[0]?.anio} (15-64 urtekoen %)"
/>

## Drogen tratamendua eta drogek eragindako heriotzak

Azken datuen arabera, {admisiones_tot[0]?.anio}. urtean, {formatNumber(admisiones_tot[0]?.total, 0)} onarpen izan ziren alkohola edo beste droga batzuk tratatzeko zentro publikoetan eta funts publikoz finantzatutakoetan, hau da, {formatNumber(admisiones_tot[0]?.tasa, 0)} 100.000 biztanleko. Alkohola eta kokaina dira tratamendurako onarpen gehien eragiten dituzten bi drogak.

<BarChart
    data={admisiones}
    x=droga
    y=admisiones_por_100k_hab
    swapXY=true
    sort=false
    yFmt='0.0'
    colorPalette={['#b91c1c']}
    title="Tratamendurako onarpenak droga nagusiaren arabera, {admisiones_tot[0]?.anio} (100.000 biztanleko)"
/>

Espainiako Drogen eta Mendekotasunen Behatokiaren kalkuluen arabera, {muertes_ult[0]?.anio}. urtean **{formatNumber(muertes_ult[0]?.defunciones, 0)} pertsona** hil ziren drogak kontsumitu ondoren izandako erreakzio akutu baten ondorioz ({formatNumber(muertes_ult[0]?.tasa, 1)} 100.000 biztanleko). Seriearen gailurra {muertes_ult[0]?.anio_max}. urtean izan zen, heroinaren epidemiaren betean: {formatNumber(muertes_ult[0]?.def_max, 0)} heriotza, {formatNumber(muertes_ult[0]?.tasa_max, 1)} 100.000 biztanleko. Punturik baxuena {formatNumber(muertes_ult[0]?.tasa_min, 1)} izan zen, {muertes_ult[0]?.anio_min}. urtean. INEren heriotzen erregistroak kasu gutxiago zenbatzen ditu, heriotza horietako asko beste kausa batekin kodetzen direlako.

<LineChart
    data={muertes}
    x=anio_txt
    y=defunciones_por_100k_hab
    series=fuente
    yFmt='0.0'
    yAxisTitle="heriotzak 100.000 biztanleko"
    seriesColors={{'Estimación nacional (OEDA)': '#b91c1c', 'Registro de defunciones del INE': '#64748b'}}
    title="Drogen aurrean erreakzio akutuagatiko heriotzak (100.000 biztanleko)"
/>

Europarekin alderatuta, Eurostaten adinaren arabera estandarizatutako tasekin, {mort_drogas_ue[0]?.anio}. urtean Espainian 100.000 biztanletik {formatNumber(mort_drogas_ue[0]?.es_drogas, 2)} hil ziren drogen mendekotasunagatik (EB-27ko batez bestekoa: {formatNumber(mort_drogas_ue[0]?.ue_drogas, 2)}), eta {formatNumber(mort_drogas_ue[0]?.es_alcohol, 2)} alkoholarekin lotutako nahasmenduengatik (EB-27n, {formatNumber(mort_drogas_ue[0]?.ue_alcohol, 2)}). Herrialde bakoitzak bere erara kodetzen ditu heriotza horiek; beraz, alderaketa adierazgarria baino ez da.

## Depresioa eta osasun mentala

2019ko Osasunaren Europako Inkestan, 15 urteko eta gehiagoko Espainiako biztanleen **{formatNumber(depresion_es[0]?.es, 1)} %**-ak zituen sintoma depresiboak, EB-27ko {formatNumber(depresion_es[0]?.ue, 1)} %-eko batez bestekoaren aldean. Emakumeen artean {formatNumber(depresion_es[0]?.es_m, 1)} % zen, gizonen artean {formatNumber(depresion_es[0]?.es_h, 1)} %, eta 65 urtetik gorakoen artean {formatNumber(depresion_es[0]?.es_65, 1)} %.

<BarChart
    data={depresion_ue}
    x=territorio
    y=valor_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Sintoma depresiboak dituzten biztanleak 2019an (15 urteko eta gehiagokoen %)"
/>

Azken datuen arabera, {psiquiatras_ult[0]?.anio}. urtean, Espainiak **{formatNumber(psiquiatras_ult[0]?.es, 1)} psikiatra zituen 100.000 biztanleko**, Alemaniako {formatNumber(psiquiatras_ult[0]?.de, 1)} eta Frantziako {formatNumber(psiquiatras_ult[0]?.fr, 1)} psikiatren aldean. Herrialde bakoitzak bere erara zenbatzen ditu medikuak (praktikan ari direnak, profesionalki aktiboak edo baimena dutenak).

<LineChart
    data={psiquiatras}
    x=anio_txt
    y=valor_por_100k_hab
    series=pais
    yFmt='0.0'
    yAxisTitle="100.000 biztanleko"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Psikiatrak 100.000 biztanleko"
/>

<LineChart
    data={altas_mentales}
    x=anio_txt
    y=valor_por_100k_hab
    series=pais
    yFmt='#,##0'
    yAxisTitle="altak 100.000 biztanleko"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Buru-nahasmenduengatiko ospitale-altak (100.000 biztanleko)"
/>

## Suizidioa

Azken datuen arabera, {suicidio_es_ult[0]?.anio}. urtean, **{formatNumber(suicidio_es_ult[0]?.defunciones, 0)} pertsona** hil ziren suizidioz Espainian, {formatNumber(suicidio_es_ult[0]?.tasa_100k, 1)} 100.000 biztanleko (tasa gordina, INE). Eurostaten adinaren arabera estandarizatutako tasarekin, adin desberdineko biztanleria duten herrialdeak alderatzeko aukera ematen baitu, Espainiak {formatNumber(suicidio_ue_ult[0]?.es, 1)} 100.000 biztanleko tasa zuen {suicidio_ue_ult[0]?.anio}. urtean, EB-27ko {formatNumber(suicidio_ue_ult[0]?.ue, 1)} batez bestekoaren aldean. Gizonen tasa ({formatNumber(suicidio_ue_ult[0]?.es_h, 1)}) emakumeena ({formatNumber(suicidio_ue_ult[0]?.es_m, 1)}) baino {formatNumber(suicidio_ue_ult[0]?.es_h / suicidio_ue_ult[0]?.es_m, 1)} aldiz handiagoa da.

<LineChart
    data={suicidio_es_total}
    x=anio_txt
    y=tasa_100k
    yFmt='0.0'
    yAxisTitle="suizidioak 100.000 biztanleko"
    colorPalette={['#b91c1c']}
    title="Suizidioak 100.000 biztanleko Espainian (tasa gordina)"
/>

<LineChart
    data={suicidio_ue}
    x=anio_txt
    y=tasa_estandarizada_por_100k_hab
    series=territorio
    yFmt='0.0'
    yAxisTitle="100.000 biztanleko, adinaren arabera estandarizatua"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Suizidio-tasa adinaren arabera estandarizatua: Espainia eta Europa"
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
    title="Suizidioak 100.000 biztanleko autonomia-erkidegoaren arabera, {suicidio_es_ult[0]?.anio} (tasa gordina)"
/>

Biztanleria zaharragoa duten erkidegoek tasa gordin handiagoak dituzte, neurri batean biztanleen adinagatik. Laguntza behar baduzu edo behar lezakeen norbait ezagutzen baduzu, deitu **024** zenbakira, suizidioa prebenitzeko Espainiako telefono-zerbitzura (doakoa, isilpekoa, eguneko 24 orduetan).

## Haurdunaldiaren borondatezko etendura

Azken datuen arabera, {ive_ult[0]?.anio}. urtean, **haurdunaldiaren {formatNumber(ive_ult[0]?.ive, 0)} borondatezko etendura** jakinarazi ziren (IVE), {formatNumber(ive_ult[0]?.tasa, 2)} 15 eta 44 urte bitarteko 1.000 emakumeko ({formatNumber(ive_ult[0]?.tasa_ini, 2)}, {ive_ult[0]?.anio_ini}. urtean). **{formatNumber(ive_ult[0]?.publico, 1)} %** baino ez zen egin zentro publikoetan ({formatNumber(ive_ult[0]?.publico_ini, 1)} %, {ive_ult[0]?.anio_ini}. urtean); gainerakoak klinika pribatuetan egin ziren, gehienak osasun-sistema publikoarekin itunpekoak.

<LineChart
    data={ive_es}
    x=anio_txt
    y=centro_publico_pct
    yFmt='0.0"%"'
    yAxisTitle="abortuen %"
    colorPalette={['#1d4ed8']}
    title="Zentro publikoetan egindako abortuak Espainian (%)"
/>

Eurostaten datuekin, tasa 1990etik jarraitu eta beste herrialde batzuekin alderatu daiteke (elaborazio propioa: 15 eta 44 urte bitarteko emakumeen erregistratutako abortuak). 1990ean, {formatNumber(ive_ue_ult[0]?.es_1990, 1)} zen 1.000 emakumeko Espainian. Herrialde bakoitzak bere erara erregistratzen ditu abortuak; beraz, alderaketa adierazgarria baino ez da.

<LineChart
    data={ive_ue}
    x=anio_txt
    y=ive_por_1000_mujeres_15_44
    series=pais
    yFmt='0.0'
    yAxisTitle="15 eta 44 urte bitarteko 1.000 emakumeko"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Haurdunaldiaren borondatezko etendurak 15 eta 44 urte bitarteko 1.000 emakumeko"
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
    title="Abortuak 15 eta 44 urte bitarteko 1.000 emakumeko bizilekuko autonomia-erkidegoaren arabera, {ive_ult[0]?.anio}"
/>

**Elaborazio propioa: nork egiten ditu abortuak autonomia-erkidego bakoitzean?** Zerbitzua erkidego bakoitzaren eskumena da, eta bere ospitale eta zentroetan eman dezake edo klinika pribatuetara bideratu. Ministerioaren taulekin, emakumearen bizilekuko erkidegoaren arabera, {ive_ult[0]?.anio}. urtean {ive_publico_extremos[0]?.n_menos_5} autonomia-erkidego edo -hiritan abortuen % 5 baino gutxiago egin ziren zentro publiko batean; beste muturrean {ive_publico_extremos[0]?.max_nombre} zegoen, {formatNumber(ive_publico_extremos[0]?.max_pct, 1)} %-arekin. Emakume batek bere erkidegoa ez den beste batean abortatu dezake; hemen bizilekuko erkidegoa zenbatzen da.

<BarChart
    data={ive_ccaa}
    x=comunidad
    y=centro_publico_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Zentro publikoetan egindako abortuak bizilekuko autonomia-erkidegoaren arabera, {ive_ult[0]?.anio} (%)"
/>

<LineChart
    data={ive_una_ccaa}
    x=anio_txt
    y=ive_por_1000_mujeres_15_44
    series=territorio
    yFmt='0.00'
    yAxisTitle="15 eta 44 urte bitarteko 1.000 emakumeko"
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="Abortuak 15 eta 44 urte bitarteko 1.000 emakumeko: goian aukeratutako erkidegoa eta Espainia"
/>

## Adinekoen gripearen aurkako txertaketa

Azken kanpainan, {vacunacion_ult[0]?.anio}. urtekoan, 65 urtetik gorakoen **{formatNumber(vacunacion_ult[0]?.es, 1)} %** txertatu zen gripearen aurka, EB-27ko {formatNumber(vacunacion_ult[0]?.ue, 1)} %-eko batez bestekoaren aldean ({vacunacion_ult[0]?.anio_ue}. urtean). OMEren eta EBren helburua % 75 da.

<LineChart
    data={vacunacion}
    x=anio_txt
    y=vacunados_gripe_65_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="txertatutako 65 urteko eta gehiagokoen %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="65 urteko eta gehiagokoen gripearen aurkako txertaketa (%)"
/>

---

**Iturriak:** INE: Osasunaren Inkesta Nazionala (Encuesta Nacional de Salud) [2006](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2006/p03/&file=pcaxis), [2011](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2011/p03/&file=pcaxis) eta [2017](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p419/a2017/p03/&file=pcaxis); Espainiako Osasunaren Europako Inkesta (Encuesta Europea de Salud en España) [2009](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2009/p03/&file=pcaxis), [2014](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2014/p03/&file=pcaxis) eta [2020](https://www.ine.es/dynt3/inebase/es/index.htm?type=pcaxis&path=/t15/p420/a2019/p03/&file=pcaxis); [Espainiako Osasun Inkesta 2023](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736177114&menu=resultados&idp=1254735573175); [heriotzak heriotza-kausaren arabera](https://www.ine.es/jaxiT3/Tabla.htm?t=9936). Eurostat: [erretzaileak, hlth_ehis_sk1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_sk1e/default/table); [gorputz-masaren indizea, hlth_ehis_bm1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_bm1e/default/table); [alkohola, hlth_ehis_al1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_al1e/default/table); [jarduera fisikoa, hlth_ehis_pe9e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_pe9e/default/table); [frutak eta barazkiak, hlth_ehis_fv3e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_fv3e/default/table); [sintoma depresiboak, hlth_ehis_mh1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_mh1e/default/table); [depresio kronikoa, hlth_ehis_cd1e](https://ec.europa.eu/eurostat/databrowser/view/hlth_ehis_cd1e/default/table); [obesitatea, sdg_02_10](https://ec.europa.eu/eurostat/databrowser/view/sdg_02_10/default/table); [hilkortasun estandarizatua kausaren arabera, hlth_cd_asdr2](https://ec.europa.eu/eurostat/databrowser/view/hlth_cd_asdr2/default/table); [psikiatrak, hlth_rs_spec](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_spec/default/table); [ospitale-altak, hlth_co_disch2](https://ec.europa.eu/eurostat/databrowser/view/hlth_co_disch2/default/table); [gripearen aurkako txertaketa, hlth_ps_immu](https://ec.europa.eu/eurostat/databrowser/view/hlth_ps_immu/default/table); [abortuak, demo_fabort](https://ec.europa.eu/eurostat/databrowser/view/demo_fabort/default/table) eta [biztanleria, demo_pjangroup](https://ec.europa.eu/eurostat/databrowser/view/demo_pjangroup/default/table). Osasun Ministerioa: Espainiako Drogen eta Mendekotasunen Behatokia (OEDA), [Estatistikak 2025](https://pnsd.sanidad.gob.es/profesionales/sistemasInformacion/informesEstadisticas/pdf/2025_OEDA_Estadisticas.pdf) (EDADES, tratamendurako onarpenak eta erreakzio akutuagatiko hilkortasuna); Haurdunaldiaren borondatezko etendura, [2023ko](https://www.sanidad.gob.es/areas/promocionPrevencion/embarazo/docs/IVE_2023.pdf) eta [2024ko](https://www.sanidad.gob.es/areas/promocionPrevencion/embarazo/docs/IVE_2024.pdf) behin betiko datuak.

**Oharrak:** osasun-inkestek inkestatuek adierazten dutena jasotzen dute; norberak adierazitako pisuarekin eta altuerarekin, obesitatea neurtutako balioekin baino txikiagoa ateratzen da. Tabakoari buruz 16 urtetik gorakoei galdetu zitzaien 2006an eta 2009an, eta 15 urtetik gorakoei 2011tik aurrera. Espainiako Osasun Inkesta 2023 2023ko irailaren eta 2024ko abuztuaren artean egin zen. 2009ko eta 2011ko ikasketa-taldeak INEk 2014tik erabiltzen dituen hiru taldeetan bildu dira. OEDAk drogen aurrean erreakzio akutuagatiko heriotzaren definizioa aldatu zuen 1996an, 2003an eta 2020an (barne hartutako adinak eta substantziak). Eurostaten abortu-tasa (elaborazio propioa) Ministerioarena ez bezalakoa da apur bat, beste biztanleria bat erabiltzen duelako. Gradiente soziala, erkidegoen araberako zentro publikoetako abortuen ehunekoa eta Europako abortu-tasa SpainFactsen elaborazio propioak dira.
