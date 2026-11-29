---
title: University
description: "University students since 1985, what they study, tuition fees by region adjusted for inflation, grants, jobs and pay of each degree, drop-out, funding and teaching staff of public universities, and Spain compared with Europe."
i18n_origen: c5eb0ed6267a
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../../../src/lib/utils.js';
</script>

```sql est_es
SELECT anio, curso, matriculados, egresados, matriculados_por_1000_jovenes
FROM mother.universidad_estudiantes
WHERE nivel = 'pais' AND nivel_academico = 'Total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' AND rama = 'Total'
ORDER BY anio
```

```sql est_resumen
SELECT
    u.anio, u.curso, u.matriculados,
    (SELECT matriculados FROM ${est_es} WHERE anio = 1986) AS matric_1986,
    (SELECT max(anio) FROM ${est_es} WHERE matriculados_por_1000_jovenes IS NOT NULL) AS anio_jov,
    (SELECT matriculados_por_1000_jovenes FROM ${est_es} WHERE matriculados_por_1000_jovenes IS NOT NULL ORDER BY anio DESC LIMIT 1) AS por_1000_jov,
    (SELECT matriculados_por_1000_jovenes FROM ${est_es} WHERE anio = 2000) AS por_1000_jov_2000
FROM ${est_es} u
ORDER BY u.anio DESC
LIMIT 1
```

```sql niveles
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, nivel_academico, matriculados
FROM mother.universidad_estudiantes
WHERE nivel = 'pais' AND nivel_academico <> 'Total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' AND rama = 'Total'
ORDER BY anio, nivel_academico
```

```sql privada
SELECT
    e.anio,
    100.0 * p.matriculados / e.matriculados AS privada_pct
FROM mother.universidad_estudiantes e
JOIN mother.universidad_estudiantes p
  ON p.anio = e.anio AND p.cod = e.cod AND p.nivel_academico = e.nivel_academico AND p.sexo = e.sexo AND p.rama = e.rama
 AND p.tipo_universidad = 'Privada'
WHERE e.nivel = 'pais' AND e.nivel_academico IN ('Grado', 'Máster') AND e.tipo_universidad = 'Total' AND e.sexo = 'Ambos sexos' AND e.rama = 'Total'
ORDER BY e.anio
```

```sql privada_series
SELECT e.anio, e.nivel_academico, 100.0 * p.matriculados / e.matriculados AS privada
FROM mother.universidad_estudiantes e
JOIN mother.universidad_estudiantes p
  ON p.anio = e.anio AND p.cod = e.cod AND p.nivel_academico = e.nivel_academico AND p.sexo = e.sexo AND p.rama = e.rama
 AND p.tipo_universidad = 'Privada'
WHERE e.nivel = 'pais' AND e.nivel_academico IN ('Grado', 'Máster', 'Doctorado') AND e.tipo_universidad = 'Total'
  AND e.sexo = 'Ambos sexos' AND e.rama = 'Total' AND e.anio >= 2010
ORDER BY e.anio, e.nivel_academico
```

```sql privada_ult
SELECT
    max(anio) AS anio,
    arg_max(privada, anio) FILTER (WHERE nivel_academico = 'Grado') AS grado,
    arg_max(privada, anio) FILTER (WHERE nivel_academico = 'Máster') AS master,
    min(privada) FILTER (WHERE nivel_academico = 'Máster' AND anio = 2010) AS master_2010
FROM ${privada_series}
```

```sql mujeres
SELECT
    CAST(CAST(m.anio AS INTEGER) AS VARCHAR) AS anio,
    m.rama,
    100.0 * m.matriculados / t.matriculados AS mujeres
FROM mother.universidad_estudiantes m
JOIN mother.universidad_estudiantes t
  ON t.anio = m.anio AND t.cod = m.cod AND t.nivel_academico = m.nivel_academico AND t.tipo_universidad = m.tipo_universidad
 AND t.rama = m.rama AND t.sexo = 'Ambos sexos'
WHERE m.nivel = 'pais' AND m.nivel_academico = 'Total' AND m.tipo_universidad = 'Total' AND m.sexo = 'Mujeres'
  AND m.anio = (SELECT max(anio) FROM mother.universidad_estudiantes)
ORDER BY mujeres DESC
```

```sql mujeres_serie
SELECT m.anio, 100.0 * m.matriculados / t.matriculados AS mujeres
FROM mother.universidad_estudiantes m
JOIN mother.universidad_estudiantes t
  ON t.anio = m.anio AND t.cod = m.cod AND t.nivel_academico = m.nivel_academico AND t.tipo_universidad = m.tipo_universidad
 AND t.rama = m.rama AND t.sexo = 'Ambos sexos'
WHERE m.nivel = 'pais' AND m.nivel_academico = 'Total' AND m.tipo_universidad = 'Total' AND m.sexo = 'Mujeres' AND m.rama = 'Total'
ORDER BY m.anio
```

```sql ccaa_jovenes
SELECT
    e.cod, e.nombre AS comunidad, '/en' || t.ruta AS ruta, e.anio, e.curso,
    e.matriculados_por_1000_jovenes,
    e.matriculados,
    e.poblacion_18_24
FROM mother.universidad_estudiantes e
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = e.cod
WHERE e.nivel = 'ccaa' AND e.nivel_academico = 'Total' AND e.tipo_universidad = 'Pública' AND e.sexo = 'Ambos sexos' AND e.rama = 'Total'
  AND e.anio = (SELECT max(anio) FROM mother.universidad_estudiantes WHERE matriculados_por_1000_jovenes IS NOT NULL)
ORDER BY e.matriculados_por_1000_jovenes DESC
```

```sql ccaa_jovenes_es
SELECT matriculados_por_1000_jovenes AS valor
FROM mother.universidad_estudiantes
WHERE nivel = 'pais' AND nivel_academico = 'Total' AND tipo_universidad = 'Pública' AND sexo = 'Ambos sexos' AND rama = 'Total'
  AND anio = (SELECT max(anio) FROM mother.universidad_estudiantes WHERE matriculados_por_1000_jovenes IS NOT NULL)
```

```sql ambitos_ult
SELECT
    ambito,
    sum(matriculados) AS matriculados,
    100.0 * sum(matriculados) / sum(sum(matriculados)) OVER () AS cuota,
    max(anio) AS anio
FROM mother.universidad_campos
WHERE sexo = 'Ambos sexos' AND cod_ambito <> '99'
  AND anio = (SELECT max(anio) FROM mother.universidad_campos)
GROUP BY ambito
ORDER BY matriculados DESC
```

```sql ambitos_mujeres
SELECT
    a.ambito,
    100.0 * sum(m.matriculados) / sum(a.matriculados) AS mujeres
FROM mother.universidad_campos a
JOIN mother.universidad_campos m ON m.anio = a.anio AND m.cod_campo = a.cod_campo AND m.sexo = 'Mujeres'
WHERE a.sexo = 'Ambos sexos' AND a.cod_ambito <> '99'
  AND a.anio = (SELECT max(anio) FROM mother.universidad_campos)
GROUP BY a.ambito
ORDER BY mujeres DESC
```

```sql grupos_serie
SELECT
    anio,
    CASE WHEN es_stem THEN 'Ciencias, informática e ingeniería (STEM)'
         WHEN cod_ambito = '09' THEN 'Salud y servicios sociales'
         WHEN cod_ambito = '01' THEN 'Educación'
         WHEN cod_ambito = '04' THEN 'Negocios, administración y derecho' END AS grupo,
    100.0 * sum(matriculados) / any_value(total) AS cuota
FROM (
    SELECT *, sum(matriculados) OVER (PARTITION BY anio) AS total
    FROM mother.universidad_campos
    WHERE sexo = 'Ambos sexos'
)
WHERE es_stem OR cod_ambito IN ('09', '01', '04')
GROUP BY 1, 2
ORDER BY anio, grupo
```

```sql stem_hitos
SELECT
    max(anio) AS anio,
    arg_max(cuota, anio) AS stem_ult,
    max(cuota) AS stem_max,
    arg_max(anio, cuota) AS anio_max
FROM ${grupos_serie}
WHERE grupo LIKE 'Ciencias, inform%'
```

```sql informatica
SELECT
    CAST(a.anio AS INTEGER) AS anio,
    100.0 * sum(m.matriculados) / sum(a.matriculados) AS mujeres_informatica
FROM mother.universidad_campos a
JOIN mother.universidad_campos m ON m.anio = a.anio AND m.cod_campo = a.cod_campo AND m.sexo = 'Mujeres'
WHERE a.sexo = 'Ambos sexos' AND a.cod_ambito = '06'
GROUP BY 1
ORDER BY 1
```

```sql precio_es
SELECT anio, curso, nivel_academico, precio_credito_eur_real, precio_credito_eur, curso_60_eur_real, curso_60_eur, anio_base
FROM mother.universidad_precios
WHERE nivel = 'pais' AND rama = 'Total'
ORDER BY anio, nivel_academico
```

```sql precio_grado_es
SELECT * FROM ${precio_es} WHERE nivel_academico = 'Grado' ORDER BY anio
```

```sql precio_resumen
SELECT
    u.anio, u.curso, u.curso_60_eur_real, u.curso_60_eur, u.precio_credito_eur, u.anio_base,
    p.curso_60_eur_real AS curso_60_ini, p.curso AS curso_ini,
    100.0 * (u.curso_60_eur_real / p.curso_60_eur_real - 1) AS var_real
FROM ${precio_grado_es} u
CROSS JOIN (SELECT * FROM ${precio_grado_es} ORDER BY anio LIMIT 1) p
ORDER BY u.anio DESC
LIMIT 1
```

```sql precio_ccaa
SELECT
    p.cod, p.nombre AS comunidad, '/en' || t.ruta AS ruta, p.curso, p.anio,
    p.curso_60_eur_real, p.curso_60_eur, p.precio_credito_eur,
    i.curso_60_eur_real AS curso_60_ini_real
FROM mother.universidad_precios p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod
LEFT JOIN mother.universidad_precios i
  ON i.cod = p.cod AND i.nivel_academico = 'Grado' AND i.rama = 'Total'
 AND i.anio = (SELECT min(anio) FROM mother.universidad_precios)
WHERE p.nivel = 'ccaa' AND p.nivel_academico = 'Grado' AND p.rama = 'Total'
  AND p.anio = (SELECT max(anio) FROM mother.universidad_precios)
ORDER BY p.curso_60_eur_real DESC
```

```sql precio_extremos
SELECT
    (SELECT comunidad FROM ${precio_ccaa} ORDER BY curso_60_eur_real DESC LIMIT 1) AS max_nombre,
    (SELECT curso_60_eur_real FROM ${precio_ccaa} ORDER BY curso_60_eur_real DESC LIMIT 1) AS max_valor,
    (SELECT comunidad FROM ${precio_ccaa} ORDER BY curso_60_eur_real LIMIT 1) AS min_nombre,
    (SELECT curso_60_eur_real FROM ${precio_ccaa} ORDER BY curso_60_eur_real LIMIT 1) AS min_valor
```

```sql precio_ccaa_serie
SELECT anio, nombre AS comunidad, curso_60_eur_real
FROM mother.universidad_precios
WHERE nivel_academico = 'Grado' AND rama = 'Total' AND cod IN ('00', '09', '13', '10', '01', '12')
ORDER BY anio, comunidad
```

```sql precio_master
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, nivel_academico, curso_60_eur_real
FROM mother.universidad_precios
WHERE nivel = 'pais' AND rama = 'Total'
ORDER BY anio, nivel_academico
```

```sql esfuerzo_ccaa
SELECT p.nombre AS comunidad, p.anio, p.meses_bcm_grado, p.bcm_4_anios_eur, p.precio_credito_eur
FROM mother.universidad_precios p
WHERE p.nivel = 'ccaa' AND p.nivel_academico = 'Grado' AND p.rama = 'Total'
  AND p.anio = (SELECT max(anio) FROM mother.universidad_precios WHERE meses_bcm_grado IS NOT NULL)
ORDER BY p.meses_bcm_grado DESC
```

```sql esfuerzo_es
SELECT anio, meses_bcm_grado
FROM mother.universidad_precios
WHERE nivel = 'pais' AND nivel_academico = 'Grado' AND rama = 'Total' AND meses_bcm_grado IS NOT NULL
ORDER BY anio
```

```sql esfuerzo_resumen
SELECT
    (SELECT anio FROM ${esfuerzo_es} ORDER BY anio DESC LIMIT 1) AS anio,
    (SELECT meses_bcm_grado FROM ${esfuerzo_es} ORDER BY anio DESC LIMIT 1) AS meses_ult,
    (SELECT anio FROM ${esfuerzo_es} ORDER BY anio LIMIT 1) AS anio_ini,
    (SELECT meses_bcm_grado FROM ${esfuerzo_es} ORDER BY anio LIMIT 1) AS meses_ini,
    (SELECT comunidad FROM ${esfuerzo_ccaa} ORDER BY meses_bcm_grado DESC LIMIT 1) AS max_nombre,
    (SELECT meses_bcm_grado FROM ${esfuerzo_ccaa} ORDER BY meses_bcm_grado DESC LIMIT 1) AS max_valor,
    (SELECT comunidad FROM ${esfuerzo_ccaa} ORDER BY meses_bcm_grado LIMIT 1) AS min_nombre,
    (SELECT meses_bcm_grado FROM ${esfuerzo_ccaa} ORDER BY meses_bcm_grado LIMIT 1) AS min_valor
```

```sql becas_es
SELECT anio, curso, beneficiarios, importe_meur_real, importe_meur, importe_medio_eur_real, becarios_por_100_matriculados, anio_base
FROM mother.universidad_becas
WHERE nivel = 'pais' AND nivel_academico = 'Total'
ORDER BY anio
```

```sql becas_resumen
SELECT
    u.*, g.becados_pct, g.becados_nuevo_ingreso_pct,
    p.importe_medio_eur_real AS medio_ini, p.becarios_por_100_matriculados AS por_100_ini, p.curso AS curso_ini
FROM ${becas_es} u
LEFT JOIN mother.universidad_becas g ON g.nivel = 'pais' AND g.nivel_academico = 'Grado' AND g.anio = u.anio
CROSS JOIN (SELECT * FROM ${becas_es} ORDER BY anio LIMIT 1) p
ORDER BY u.anio DESC
LIMIT 1
```

```sql becas_ccaa
SELECT b.cod, b.nombre AS comunidad, '/en' || t.ruta AS ruta, b.curso, b.becarios_por_100_matriculados, b.importe_medio_eur_real, b.beneficiarios, b.becados_pct
FROM mother.universidad_becas b
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = b.cod
WHERE b.nivel = 'ccaa' AND b.nivel_academico = 'Grado'
  AND b.anio = (SELECT max(anio) FROM mother.universidad_becas)
ORDER BY b.becarios_por_100_matriculados DESC
```

```sql ins_total
SELECT anio_egreso, curso, anios_despues, tasa_afiliacion_pct, bcm_eur_real, bcm_eur, indefinidos_pct, tiempo_completo_pct, grupo_titulados_pct, rendimiento_eur_real, anio_medicion, anio_base
FROM mother.universidad_insercion
WHERE nivel_campo = 'total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos'
ORDER BY anio_egreso, anios_despues
```

```sql ins_ult
SELECT
    c.curso, c.anio_egreso, c.anio_medicion, c.anio_base,
    c.tasa_afiliacion_pct AS tasa_4, u.tasa_afiliacion_pct AS tasa_1,
    c.bcm_eur_real AS bcm_4, u.bcm_eur_real AS bcm_1,
    c.indefinidos_pct AS indef_4, u.indefinidos_pct AS indef_1,
    c.grupo_titulados_pct AS grupo_4, c.rendimiento_eur_real AS rend_4
FROM ${ins_total} c
LEFT JOIN ${ins_total} u ON u.anio_egreso = c.anio_egreso AND u.anios_despues = 1
WHERE c.anios_despues = 4
ORDER BY c.anio_egreso DESC
LIMIT 1
```

```sql ins_serie
SELECT anio_egreso, tasa_afiliacion_pct, bcm_eur_real
FROM ${ins_total}
WHERE anios_despues = 4
ORDER BY anio_egreso
```

```sql ranking_ambitos
SELECT campo AS ambito, rendimiento_eur_real, tasa_afiliacion_pct, bcm_eur_real, puesto
FROM mother.universidad_insercion
WHERE nivel_campo = 'ambito' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' AND anios_despues = 4
  AND anio_egreso = (SELECT max(anio_egreso) FROM mother.universidad_insercion)
ORDER BY puesto
```

```sql ranking_serie
SELECT anio_egreso, campo AS ambito, rendimiento_eur_real
FROM mother.universidad_insercion
WHERE nivel_campo = 'ambito' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' AND anios_despues = 4
  AND rendimiento_eur_real IS NOT NULL
ORDER BY anio_egreso, ambito
```

```sql ranking_campos
SELECT
    c.campo,
    c.ambito,
    c.puesto,
    c.rendimiento_eur_real,
    c.tasa_afiliacion_pct AS tasa_4,
    u.tasa_afiliacion_pct AS tasa_1,
    c.bcm_eur_real AS bcm_4,
    u.bcm_eur_real AS bcm_1,
    c.indefinidos_pct,
    c.tiempo_completo_pct,
    c.grupo_titulados_pct
FROM mother.universidad_insercion c
LEFT JOIN mother.universidad_insercion u
  ON u.cod_campo = c.cod_campo AND u.anio_egreso = c.anio_egreso AND u.tipo_universidad = c.tipo_universidad
 AND u.sexo = c.sexo AND u.anios_despues = 1
WHERE c.nivel_campo = 'campo' AND c.tipo_universidad = 'Total' AND c.sexo = 'Ambos sexos' AND c.anios_despues = 4
  AND c.anio_egreso = (SELECT max(anio_egreso) FROM mother.universidad_insercion)
ORDER BY c.puesto NULLS LAST
```

```sql ranking_extremos
SELECT
    (SELECT campo FROM ${ranking_campos} WHERE puesto IS NOT NULL ORDER BY puesto LIMIT 1) AS primero,
    (SELECT rendimiento_eur_real FROM ${ranking_campos} WHERE puesto IS NOT NULL ORDER BY puesto LIMIT 1) AS primero_valor,
    (SELECT campo FROM ${ranking_campos} WHERE puesto IS NOT NULL ORDER BY puesto DESC LIMIT 1) AS ultimo,
    (SELECT rendimiento_eur_real FROM ${ranking_campos} WHERE puesto IS NOT NULL ORDER BY puesto DESC LIMIT 1) AS ultimo_valor,
    (SELECT count(*) FROM ${ranking_campos} WHERE puesto IS NOT NULL) AS campos
```

```sql ins_tipo
SELECT tipo_universidad, sexo, tasa_afiliacion_pct, bcm_eur_real
FROM mother.universidad_insercion
WHERE nivel_campo = 'total' AND anios_despues = 4 AND tipo_universidad <> 'Total' AND sexo = 'Ambos sexos'
  AND anio_egreso = (SELECT max(anio_egreso) FROM mother.universidad_insercion)
ORDER BY tipo_universidad
```

```sql ins_sexo
SELECT sexo, tasa_afiliacion_pct, bcm_eur_real
FROM mother.universidad_insercion
WHERE nivel_campo = 'total' AND anios_despues = 4 AND tipo_universidad = 'Total' AND sexo <> 'Ambos sexos'
  AND anio_egreso = (SELECT max(anio_egreso) FROM mother.universidad_insercion)
ORDER BY sexo
```

```sql abandono_serie
SELECT anio, curso, indicador_nombre AS indicador, valor
FROM mother.universidad_rendimiento
WHERE nivel_ambito = 'total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos'
  AND indicador IN ('abandono_1', 'abandono_global', 'graduacion_4')
ORDER BY anio, indicador
```

```sql abandono_ult
SELECT
    (SELECT curso FROM mother.universidad_rendimiento WHERE indicador = 'abandono_1' AND nivel_ambito = 'total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' ORDER BY anio DESC LIMIT 1) AS curso_1,
    (SELECT valor FROM mother.universidad_rendimiento WHERE indicador = 'abandono_1' AND nivel_ambito = 'total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' ORDER BY anio DESC LIMIT 1) AS abandono_1,
    (SELECT curso FROM mother.universidad_rendimiento WHERE indicador = 'abandono_global' AND nivel_ambito = 'total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' ORDER BY anio DESC LIMIT 1) AS curso_g,
    (SELECT valor FROM mother.universidad_rendimiento WHERE indicador = 'abandono_global' AND nivel_ambito = 'total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' ORDER BY anio DESC LIMIT 1) AS abandono_g,
    (SELECT curso FROM mother.universidad_rendimiento WHERE indicador = 'graduacion_4' AND nivel_ambito = 'total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' ORDER BY anio DESC LIMIT 1) AS curso_grad,
    (SELECT valor FROM mother.universidad_rendimiento WHERE indicador = 'graduacion_4' AND nivel_ambito = 'total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' ORDER BY anio DESC LIMIT 1) AS graduacion_4,
    (SELECT curso FROM mother.universidad_rendimiento WHERE indicador = 'duracion_4' AND nivel_ambito = 'total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' ORDER BY anio DESC LIMIT 1) AS curso_dur,
    (SELECT valor FROM mother.universidad_rendimiento WHERE indicador = 'duracion_4' AND nivel_ambito = 'total' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' ORDER BY anio DESC LIMIT 1) AS duracion_4
```

```sql abandono_ambitos
SELECT ambito, valor AS abandono, curso
FROM mother.universidad_rendimiento
WHERE nivel_ambito = 'ambito' AND tipo_universidad = 'Total' AND sexo = 'Ambos sexos' AND indicador = 'abandono_1'
  AND anio = (SELECT max(anio) FROM mother.universidad_rendimiento WHERE indicador = 'abandono_1')
ORDER BY abandono DESC
```

```sql ingresos_serie
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio,
    CASE WHEN capitulo = 'Art.31 Precios públicos' THEN 'Precios públicos (matrículas)'
         WHEN capitulo IN ('Art.45 De Comunidades Autónomas', 'Art.75 De Comunidades Autónomas') THEN 'Transferencias de la comunidad autónoma'
         WHEN capitulo IN ('Art.40 De la Administración del Estado', 'Art.70 De la Administración del Estado') THEN 'Transferencias del Estado'
    END AS fuente,
    sum(eur_por_estudiante_real) AS eur
FROM mother.universidad_ingresos
WHERE nivel = 'pais' AND capitulo IN ('Art.31 Precios públicos', 'Art.45 De Comunidades Autónomas', 'Art.75 De Comunidades Autónomas',
                                      'Art.40 De la Administración del Estado', 'Art.70 De la Administración del Estado')
GROUP BY 1, 2
UNION ALL
SELECT
    CAST(CAST(t.anio AS INTEGER) AS VARCHAR),
    'Otros ingresos',
    t.eur_por_estudiante_real - sum(a.eur_por_estudiante_real)
FROM mother.universidad_ingresos t
JOIN mother.universidad_ingresos a ON a.anio = t.anio AND a.cod = t.cod
 AND a.capitulo IN ('Art.31 Precios públicos', 'Art.45 De Comunidades Autónomas', 'Art.75 De Comunidades Autónomas',
                    'Art.40 De la Administración del Estado', 'Art.70 De la Administración del Estado')
WHERE t.nivel = 'pais' AND t.capitulo = 'Total'
GROUP BY t.anio, t.eur_por_estudiante_real
ORDER BY 1, 2
```

```sql ingresos_resumen
SELECT
    u.anio, u.eur_por_estudiante_real AS total, u.anio_base,
    p.eur_por_estudiante_real AS precios,
    100.0 * p.ingresos_meur / u.ingresos_meur AS precios_pct,
    100.0 * i.ingresos_meur / i0.ingresos_meur AS precios_pct_ini,
    i.anio AS anio_ini
FROM mother.universidad_ingresos u
JOIN mother.universidad_ingresos p ON p.anio = u.anio AND p.cod = u.cod AND p.capitulo = 'Art.31 Precios públicos'
JOIN mother.universidad_ingresos i ON i.cod = u.cod AND i.capitulo = 'Art.31 Precios públicos' AND i.anio = (SELECT min(anio) FROM mother.universidad_ingresos)
JOIN mother.universidad_ingresos i0 ON i0.cod = u.cod AND i0.capitulo = 'Total' AND i0.anio = i.anio
WHERE u.nivel = 'pais' AND u.capitulo = 'Total'
ORDER BY u.anio DESC
LIMIT 1
```

```sql ingresos_ccaa
SELECT nombre AS comunidad, eur_por_estudiante_real, anio
FROM mother.universidad_ingresos
WHERE nivel = 'ccaa' AND capitulo = 'Total' AND anio = (SELECT max(anio) FROM mother.universidad_ingresos)
ORDER BY eur_por_estudiante_real DESC
```

```sql pdi_edad
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, grupo_edad, personas,
       CASE grupo_edad WHEN 'Menor de 30 años' THEN 1 WHEN 'De 30 a 34 años' THEN 2 WHEN 'De 35 a 39 años' THEN 3
            WHEN 'De 40 a 49 años' THEN 4 WHEN 'De 50 a 59 años' THEN 5 WHEN 'De 60 a 64 años' THEN 6 ELSE 7 END AS orden
FROM mother.universidad_profesorado
WHERE categoria = 'Todas las categorías' AND sexo = 'Ambos sexos' AND grupo_edad <> 'Total'
ORDER BY anio, orden
```

```sql pdi_resumen
SELECT
    t.anio, t.curso, t.personas AS total,
    100.0 * (SELECT sum(personas) FROM mother.universidad_profesorado x WHERE x.anio = t.anio AND x.categoria = 'Todas las categorías'
             AND x.sexo = 'Ambos sexos' AND x.grupo_edad IN ('De 60 a 64 años', '65 y más años')) / t.personas AS mayores_60,
    100.0 * (SELECT sum(personas) FROM mother.universidad_profesorado x WHERE x.anio = t.anio AND x.categoria = 'Todas las categorías'
             AND x.sexo = 'Ambos sexos' AND x.grupo_edad IN ('Menor de 30 años', 'De 30 a 34 años', 'De 35 a 39 años')) / t.personas AS menores_40,
    100.0 * (SELECT sum(personas) FROM mother.universidad_profesorado x WHERE x.anio = t.anio AND x.grupo_edad = 'Total'
             AND x.sexo = 'Ambos sexos' AND x.categoria IN ('Contratado: Profesor Asociado', 'Contratado: Profesor Asociado de C.C. de Salud')) / t.personas AS asociados,
    100.0 * (SELECT sum(personas) FROM mother.universidad_profesorado x WHERE x.anio = t.anio AND x.grupo_edad = 'Total'
             AND x.sexo = 'Mujeres' AND x.categoria = 'Funcionario: Catedrático de Universidad')
          / (SELECT sum(personas) FROM mother.universidad_profesorado x WHERE x.anio = t.anio AND x.grupo_edad = 'Total'
             AND x.sexo = 'Ambos sexos' AND x.categoria = 'Funcionario: Catedrático de Universidad') AS catedraticas
FROM mother.universidad_profesorado t
WHERE t.categoria = 'Todas las categorías' AND t.sexo = 'Ambos sexos' AND t.grupo_edad = 'Total'
ORDER BY t.anio
```

```sql pdi_categorias
SELECT replace(replace(categoria, 'Funcionario: ', ''), 'Contratado: ', '') AS categoria, grupo, personas
FROM mother.universidad_profesorado
WHERE NOT es_total_grupo AND sexo = 'Ambos sexos' AND grupo_edad = 'Total' AND personas > 0
  AND anio = (SELECT max(anio) FROM mother.universidad_profesorado)
ORDER BY personas DESC
```

```sql europa
SELECT cod_pais, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, anio, indicador, valor, valor_real
FROM mother.universidad_europa
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql eu_titulados
SELECT anio, pais, valor FROM ${europa} WHERE indicador = 'titulados_25_34' AND anio >= 2000 ORDER BY anio, pais
```

```sql eu_sobrecual
SELECT anio, pais, valor FROM ${europa} WHERE indicador = 'sobrecualificacion_25_34' AND anio >= 2000 ORDER BY anio, pais
```

```sql eu_ult
SELECT
    indicador,
    max(anio) FILTER (WHERE cod_pais = 'ES') AS anio,
    arg_max(valor, anio) FILTER (WHERE cod_pais = 'ES') AS es,
    arg_max(valor, anio) FILTER (WHERE cod_pais = 'EU27_2020') AS ue
FROM ${europa}
GROUP BY indicador
ORDER BY indicador
```

```sql eu_barras
SELECT CASE WHEN e.cod_pais = 'EU27_2020' THEN 'UE-27' ELSE e.pais END AS pais, e.indicador, e.valor,
       CASE e.indicador WHEN 'empleo_recientes' THEN 'Tasa de empleo de los titulados recientes (20-34 años)'
                        WHEN 'sobrecualificacion_25_34' THEN 'Titulados en empleos de menor cualificación (25-34 años)'
                        WHEN 'titulados_25_34' THEN 'Población de 25-34 años con estudios superiores' END AS serie
FROM mother.universidad_europa e
WHERE e.cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
  AND e.indicador IN ('empleo_recientes', 'sobrecualificacion_25_34', 'titulados_25_34')
  AND e.anio = (SELECT max(anio) FROM mother.universidad_europa x WHERE x.indicador = e.indicador AND x.cod_pais = 'ES')
ORDER BY e.indicador, e.valor DESC
```

```sql eu_gasto
SELECT CASE WHEN e.cod_pais = 'EU27_2020' THEN 'UE-27' ELSE e.pais END AS pais, e.valor AS pps, e.anio
FROM mother.universidad_europa e
WHERE e.indicador = 'gasto_estudiante_pps' AND e.cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT', 'NL', 'SE', 'AT', 'BE', 'PL', 'GR')
  AND e.anio = (SELECT max(anio) FROM mother.universidad_europa x WHERE x.indicador = 'gasto_estudiante_pps' AND x.cod_pais = 'ES')
ORDER BY pps DESC
```

```sql eu_gasto_es
SELECT anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor_real
FROM mother.universidad_europa
WHERE indicador = 'gasto_estudiante_eur' AND cod_pais IN ('ES', 'EU27_2020') AND valor_real IS NOT NULL
ORDER BY anio, pais
```

```sql intern_serie
SELECT anio, indicador, pct_matriculados, estudiantes
FROM mother.universidad_internacional
WHERE zona = 'Total' AND nivel_academico = 'Total'
ORDER BY anio, indicador
```

```sql intern_ult
SELECT
    max(anio) FILTER (WHERE indicador = 'Extranjeros matriculados') AS anio_ext,
    arg_max(estudiantes, anio) FILTER (WHERE indicador = 'Extranjeros matriculados') AS extranjeros,
    arg_max(pct_matriculados, anio) FILTER (WHERE indicador = 'Extranjeros matriculados') AS extranjeros_pct,
    min(pct_matriculados) FILTER (WHERE indicador = 'Extranjeros matriculados' AND anio = 2016) AS extranjeros_pct_2016,
    max(anio) FILTER (WHERE indicador = 'Entrantes por programa de movilidad') AS anio_mov,
    arg_max(estudiantes, anio) FILTER (WHERE indicador = 'Entrantes por programa de movilidad') AS entrantes,
    arg_max(estudiantes, anio) FILTER (WHERE indicador = 'Salientes por programa de movilidad') AS salientes
FROM mother.universidad_internacional
WHERE zona = 'Total' AND nivel_academico = 'Total'
```

```sql intern_zonas
SELECT zona, nivel_academico, estudiantes
FROM mother.universidad_internacional
WHERE indicador = 'Extranjeros matriculados' AND zona <> 'Total' AND nivel_academico <> 'Total'
  AND anio = (SELECT max(anio) FROM mother.universidad_internacional WHERE indicador = 'Extranjeros matriculados')
ORDER BY estudiantes DESC
```

# 🎓 University

Who studies at Spanish universities, what they study, how much tuition costs in each region, how many students have a grant, what jobs and pay graduates of each degree get, how many drop out and how public universities are funded, compared with Europe. Euros are **adjusted for inflation**, in {precio_resumen[0]?.anio_base} euros. The rest of the education system is in [Education](/en/sociedad/educacion) and private universities are in [Public and private](/en/sociedad/publico-privado).

<Grid cols=4>
    <KpiCard
        title="Students enrolled"
        value={est_resumen[0]?.matriculados}
        formattedValue="{formatNumber(est_resumen[0]?.matriculados / 1e6, 2)} million"
        period="academic year {est_resumen[0]?.curso} · bachelor's, master's and doctorate · {formatNumber(est_resumen[0]?.por_1000_jov, 0)} per 1,000 young people aged 18 to 24 ({est_resumen[0]?.anio_jov})"
        source="Ministry of Universities (SIIU)"
        sparklineData={est_es.map(d => ({...d, y: d.matriculados}))}
    />
    <KpiCard
        title="Tuition for one year of a bachelor's degree"
        value={precio_resumen[0]?.curso_60_eur_real}
        formattedValue="{formatNumber(precio_resumen[0]?.curso_60_eur_real, 0)} €"
        period="academic year {precio_resumen[0]?.curso}, 60 credits, first enrolment, Spanish average · {formatNumber(precio_resumen[0]?.var_real, 0)} % in real terms since {precio_resumen[0]?.curso_ini}"
        direction="positive-down"
        source="Ministry of Universities (SIIU)"
        sparklineData={precio_grado_es.map(d => ({...d, y: d.curso_60_eur_real}))}
    />
    <KpiCard
        title="Graduates in work after 4 years"
        value={ins_ult[0]?.tasa_4}
        formattedValue="{formatNumber(ins_ult[0]?.tasa_4, 1)} %"
        period="bachelor's graduates of {ins_ult[0]?.curso}, measured in {ins_ult[0]?.anio_medicion} · average contribution base: {formatNumber(ins_ult[0]?.bcm_4, 0)} € a year"
        direction="positive-up"
        source="Ministry of Universities (SIIU)"
        sparklineData={ins_serie.map(d => ({...d, y: d.tasa_afiliacion_pct}))}
    />
    <KpiCard
        title="25-34 year-olds with higher education"
        value={eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.valor}
        formattedValue="{formatNumber(eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.valor, 1)} %"
        period="{eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.anio} · university and higher vocational training · EU-27: {formatNumber(eu_titulados.filter(d => d.pais === 'UE-27').slice(-1)[0]?.valor, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={eu_titulados.filter(d => d.pais === 'España').map(d => ({...d, y: d.valor}))}
    />
</Grid>

## How many people go to university?

In the {est_resumen[0]?.curso} academic year {formatNumber(est_resumen[0]?.matriculados, 0)} students were enrolled in bachelor's, master's and doctoral programmes, compared with {formatNumber(est_resumen[0]?.matric_1986, 0)} in 1985-86. There were {formatNumber(est_resumen[0]?.por_1000_jov, 0)} university students per 1,000 young people aged 18 to 24 in {est_resumen[0]?.anio_jov}, and {formatNumber(est_resumen[0]?.por_1000_jov_2000, 0)} in 2000: the young population has fallen faster than the number of students. Since Bologna (2009-10) the bachelor's degree (grado) has replaced the old long and short degrees, and the master's is the fastest-growing level.

<BarChart
    data={niveles}
    x=anio
    y=matriculados
    series=nivel_academico
    type=stacked
    yFmt='#,##0'
    yAxisTitle="enrolled"
    seriesColors={{'Licenciaturas y diplomaturas': '#94a3b8', 'Grado': '#1d4ed8', 'Máster': '#0f766e', 'Doctorado': '#f59e0b'}}
    title="Students enrolled by level, 1985-86 to {est_resumen[0]?.curso} (year in which the academic year ends)"
/>

<Grid cols=2>
    <LineChart
        data={est_es.filter(d => d.matriculados_por_1000_jovenes != null)}
        x=anio
        y=matriculados_por_1000_jovenes
        xFmt='####'
        yFmt='#,##0'
        yAxisTitle="per 1,000 people aged 18-24"
        colorPalette={['#1d4ed8']}
        title="University students per 1,000 people aged 18 to 24"
    />
    <LineChart
        data={privada_series}
        x=anio
        y=privada
        series=nivel_academico
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% of students enrolled"
        seriesColors={{'Grado': '#1d4ed8', 'Máster': '#0f766e', 'Doctorado': '#f59e0b'}}
        title="Share of private universities, % of students enrolled"
    />
</Grid>

In {privada_ult[0]?.anio} private universities had {formatNumber(privada_ult[0]?.grado, 0)} % of bachelor's students and {formatNumber(privada_ult[0]?.master, 0)} % of master's students ({formatNumber(privada_ult[0]?.master_2010, 0)} % in 2010). Women make up {formatNumber(mujeres_serie.slice(-1)[0]?.mujeres, 0)} % of students.

### By region

Students at the **public universities** of each region per 1,000 young people aged 18 to 24 living there (Spain: {formatNumber(ccaa_jovenes_es[0]?.valor, 0)}). Only public universities are used because private distance-learning universities enrol students from all over Spain in the region where they are based (La Rioja, Catalonia, Madrid). Even for public universities this is not an enrolment rate: Madrid and Castile and León attract students from other regions, and the UNED is not counted in any region.

<MapaEspana
    data={ccaa_jovenes}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="matriculados_por_1000_jovenes"
    valueFmt='#,##0'
    link="ruta"
    colorPalette={['#eff6ff', '#93c5fd', '#1d4ed8']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry of Universities, Eurostat"
    title="Public university students per 1,000 people aged 18 to 24, {ccaa_jovenes[0]?.curso}"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'matriculados_por_1000_jovenes', title: 'Per 1,000 people aged 18-24', fmt: 'num0'},
        {id: 'matriculados', title: 'Enrolled at public universities', fmt: 'num0'},
        {id: 'poblacion_18_24', title: 'People aged 18-24', fmt: 'num0'}
    ]}
/>

## What do they study?

Bachelor's students (and those on the previous long and short degrees) by field of study in the international ISCED-F 2013 classification. Science, computing and engineering (STEM) degrees now account for {formatNumber(stem_hitos[0]?.stem_ult, 0)} % of students; their peak was {formatNumber(stem_hitos[0]?.stem_max, 0)} % in {stem_hitos[0]?.anio_max}.

<Grid cols=2>
    <BarChart
        data={ambitos_ult}
        x=ambito
        y=cuota
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#1d4ed8']}
        title="Bachelor's students by broad field, % of total ({ambitos_ult[0]?.anio})"
    />
    <BarChart
        data={ambitos_mujeres}
        x=ambito
        y=mujeres
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#be185d']}
        title="Women, % of students in each field"
    />
</Grid>

<Grid cols=2>
    <LineChart
        data={grupos_serie}
        x=anio
        y=cuota
        series=grupo
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% of bachelor's students"
        colorPalette={['#1d4ed8', '#f59e0b', '#0f766e', '#be185d']}
        title="Share of the main fields since 1985-86"
    />
    <LineChart
        data={informatica}
        x=anio
        y=mujeres_informatica
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% women"
        colorPalette={['#be185d']}
        title="Women among computing students"
    />
</Grid>

## How much does tuition cost?

Each year the regions set the price per credit at public universities within a range set by the State. A full year of a bachelor's degree (60 credits, first enrolment) cost {formatNumber(precio_resumen[0]?.curso_60_eur_real, 0)} € on average in {precio_resumen[0]?.curso}, {formatNumber(Math.abs(precio_resumen[0]?.var_real), 0)} % {#if precio_resumen[0]?.var_real < 0}less{:else}more{/if} than in {precio_resumen[0]?.curso_ini} after inflation. The most expensive region is {precio_extremos[0]?.max_nombre} ({formatNumber(precio_extremos[0]?.max_valor, 0)} €) and the cheapest, {precio_extremos[0]?.min_nombre} ({formatNumber(precio_extremos[0]?.min_valor, 0)} €). Some regions, such as Andalusia, also refund the credits passed; this statistic records the price before those discounts.

<Grid cols=2>
    <BarChart
        data={precio_ccaa}
        x=comunidad
        y=curso_60_eur_real
        swapXY=true
        sort=false
        yFmt='#,##0" €"'
        colorPalette={['#7c3aed']}
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Price of 60 bachelor's credits by region, {precio_ccaa[0]?.curso} ({precio_resumen[0]?.anio_base} euros)"
    />
    <LineChart
        data={precio_ccaa_serie}
        x=anio
        y=curso_60_eur_real
        series=comunidad
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ per year, real"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Price of one year of a bachelor's degree in the regions with most students ({precio_resumen[0]?.anio_base} euros)"
    />
</Grid>

<BarChart
    data={precio_master}
    x=anio
    y=curso_60_eur_real
    series=nivel_academico
    type=grouped
    yFmt='#,##0" €"'
    seriesColors={{'Grado': '#7c3aed', 'Máster habilitante': '#0f766e', 'Máster no habilitante': '#94a3b8'}}
    title="Price of 60 credits, first enrolment, Spanish average ({precio_resumen[0]?.anio_base} euros; year in which the academic year ends)"
/>

<p class="text-xs text-gray-500">Average price per credit for a first enrolment across the degrees of each region (simple average, not weighted by students). Grado: bachelor's degree. Máster habilitante: a master's that qualifies for a regulated profession (law, secondary teaching, engineering...), priced at or near the bachelor's level. The UNED, which has a national price, is excluded.</p>

### How many months of earnings a degree costs

**Own calculation.** Price of the 240 credits of a bachelor's degree at first enrolment, expressed in months of the average contribution base of the bachelor's graduates of that region's universities four years after graduating, in the same year. In {esfuerzo_resumen[0]?.anio} a full degree cost {formatNumber(esfuerzo_resumen[0]?.meses_ult, 1)} months of that base for Spain as a whole ({formatNumber(esfuerzo_resumen[0]?.meses_ini, 1)} in {esfuerzo_resumen[0]?.anio_ini}), from {formatNumber(esfuerzo_resumen[0]?.max_valor, 1)} months in {esfuerzo_resumen[0]?.max_nombre} to {formatNumber(esfuerzo_resumen[0]?.min_valor, 1)} in {esfuerzo_resumen[0]?.min_nombre}. It does not include housing or living costs, which usually exceed tuition. Method in [docs/elaboracion-propia/universidad.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/universidad.md).

<Grid cols=2>
    <BarChart
        data={esfuerzo_ccaa}
        x=comunidad
        y=meses_bcm_grado
        swapXY=true
        sort=false
        yFmt='0.0'
        colorPalette={['#7c3aed']}
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Months of contribution base needed to pay for a 240-credit degree ({esfuerzo_ccaa[0]?.anio})"
    />
    <LineChart
        data={esfuerzo_es}
        x=anio
        y=meses_bcm_grado
        xFmt='####'
        yFmt='0.0'
        yAxisTitle="months"
        colorPalette={['#7c3aed']}
        title="Months of contribution base needed to pay for a degree, Spain"
    />
</Grid>

## Grants

General grants from the Ministry (and from the Basque Government, which manages them in its region) for university studies. In {becas_resumen[0]?.curso} {formatNumber(becas_resumen[0]?.beneficiarios, 0)} students received one, {formatNumber(becas_resumen[0]?.becarios_por_100_matriculados, 0)} out of every 100 enrolled in bachelor's and master's programmes ({formatNumber(becas_resumen[0]?.por_100_ini, 0)} in {becas_resumen[0]?.curso_ini}). The average grant was {formatNumber(becas_resumen[0]?.importe_medio_eur_real, 0)} € per recipient ({formatNumber(becas_resumen[0]?.medio_ini, 0)} € in {becas_resumen[0]?.curso_ini}, in {becas_resumen[0]?.anio_base} euros) and total spending was {formatNumber(becas_resumen[0]?.importe_meur_real, 0)} million. At bachelor's level {formatNumber(becas_resumen[0]?.becados_pct, 0)} % of students had a grant, and {formatNumber(becas_resumen[0]?.becados_nuevo_ingreso_pct, 0)} % of new entrants.

<Grid cols=2>
    <LineChart
        data={becas_es}
        x=anio
        y=importe_medio_eur_real
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ per recipient, real"
        colorPalette={['#0f766e']}
        title="Average general grant ({becas_resumen[0]?.anio_base} euros, year in which the academic year ends)"
    />
    <LineChart
        data={becas_es}
        x=anio
        y=becarios_por_100_matriculados
        xFmt='####'
        yFmt='0'
        yAxisTitle="recipients per 100 enrolled"
        colorPalette={['#0f766e']}
        title="Grant recipients per 100 bachelor's and master's students"
    />
</Grid>

<BarChart
    data={becas_ccaa}
    x=comunidad
    y=becarios_por_100_matriculados
    swapXY=true
    sort=false
    yFmt='0'
    colorPalette={['#0f766e']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Bachelor's grant recipients per 100 students at each region's universities, {becas_ccaa[0]?.curso}"
/>

<p class="text-xs text-gray-500">Region of the university, not of the student's home. The UNED only counts in the total for Spain. Grants from the regions and from universities themselves are not included.</p>

## What jobs does each degree lead to?

The Ministry matches every bachelor's graduate with Social Security records. Of those who graduated in {ins_ult[0]?.curso}, {formatNumber(ins_ult[0]?.tasa_1, 0)} % were registered as working after one year and {formatNumber(ins_ult[0]?.tasa_4, 0)} % after four years. After four years, {formatNumber(ins_ult[0]?.indef_4, 0)} % of employees had a permanent contract, {formatNumber(ins_ult[0]?.grupo_4, 0)} % contributed in the university graduates' group, and the average contribution base was {formatNumber(ins_ult[0]?.bcm_4, 0)} € a year ({formatNumber(ins_ult[0]?.bcm_1, 0)} € in the first year), in {ins_ult[0]?.anio_base} euros.

### Ranking by performance after four years

**Own calculation.** Performance combines both figures: real average contribution base multiplied by the employment (Social Security registration) rate, that is, the average contribution per graduate counting those not working as zero. It is not a salary (the base has a ceiling and a floor, and excludes the self-employed), but it ranks degrees by jobs and pay at the same time. Among the {ranking_extremos[0]?.campos} fields with data, the top one is {ranking_extremos[0]?.primero} ({formatNumber(ranking_extremos[0]?.primero_valor, 0)} €) and the last, {ranking_extremos[0]?.ultimo} ({formatNumber(ranking_extremos[0]?.ultimo_valor, 0)} €).

<Grid cols=2>
    <BarChart
        data={ranking_ambitos}
        x=ambito
        y=rendimiento_eur_real
        swapXY=true
        sort=false
        yFmt='#,##0" €"'
        colorPalette={['#1d4ed8']}
        title="Performance by broad field: real average base × registration rate, after 4 years (graduates of {ins_ult[0]?.curso})"
    />
    <LineChart
        data={ranking_serie}
        x=anio_egreso
        y=rendimiento_eur_real
        series=ambito
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="real € per graduate"
        title="Performance after 4 years by graduating cohort (year in which the academic year ends)"
    />
</Grid>

Look up your degree (field of study in the ISCED-F 2013 classification, which groups similar degrees; names in Spanish):

<DataTable data={ranking_campos} rows=15 search=true>
    <Column id=puesto title="Rank" />
    <Column id=campo title="Field of study" />
    <Column id=ambito title="Broad field" />
    <Column id=rendimiento_eur_real title="Performance (€)" fmt='#,##0' contentType=colorscale colorScale=positive />
    <Column id=tasa_1 title="Registered after 1 year (%)" fmt='0.0' />
    <Column id=tasa_4 title="Registered after 4 years (%)" fmt='0.0' />
    <Column id=bcm_1 title="Average base after 1 year (€)" fmt='#,##0' />
    <Column id=bcm_4 title="Average base after 4 years (€)" fmt='#,##0' />
    <Column id=indefinidos_pct title="Permanent contract (%)" fmt='0.0' />
    <Column id=tiempo_completo_pct title="Full-time (%)" fmt='0.0' />
    <Column id=grupo_titulados_pct title="In graduates' group (%)" fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Bachelor's graduates from all universities. Registration rate: graduates registered with Social Security (as employees, self-employed or in other schemes). Average base, contracts, working hours and group: employees only, so professions with many self-employed workers (physiotherapy, dentistry, architecture) look worse than they are, and civil servants covered by their own mutual fund (MUFACE) may be missing. Real euros with the CPI of the year of measurement. Fields with few graduates can vary a lot from one year to the next.</p>

By type of university, after four years {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Pública')[0]?.tasa_afiliacion_pct, 0)} % of public university graduates and {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Privada')[0]?.tasa_afiliacion_pct, 0)} % of private university graduates were registered, with average bases of {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Pública')[0]?.bcm_eur_real, 0)} € and {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Privada')[0]?.bcm_eur_real, 0)} €. By sex, the average base was {formatNumber(ins_sexo.filter(d => d.sexo === 'Mujeres')[0]?.bcm_eur_real, 0)} € for women and {formatNumber(ins_sexo.filter(d => d.sexo === 'Hombres')[0]?.bcm_eur_real, 0)} € for men.

## How many drop out?

Of those who started a bachelor's degree in {abandono_ult[0]?.curso_1}, {formatNumber(abandono_ult[0]?.abandono_1, 1)} % left it in the first year (some to start another). In the {abandono_ult[0]?.curso_g} cohort, total drop-out from the degree was {formatNumber(abandono_ult[0]?.abandono_g, 1)} %. In four-year degrees {formatNumber(abandono_ult[0]?.graduacion_4, 0)} % of the {abandono_ult[0]?.curso_grad} cohort graduated on time or one year late, and those who finished in {abandono_ult[0]?.curso_dur} took {formatNumber(abandono_ult[0]?.duracion_4, 1)} years on average.

<Grid cols=2>
    <LineChart
        data={abandono_serie}
        x=anio
        y=valor
        series=indicador
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% of the cohort"
        colorPalette={['#b91c1c', '#f59e0b', '#0f766e']}
        title="Drop-out and graduation by year of entry (year in which the academic year ends)"
    />
    <BarChart
        data={abandono_ambitos}
        x=ambito
        y=abandono
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#b91c1c']}
        title="First-year drop-out by broad field (entry in {abandono_ambitos[0]?.curso})"
    />
</Grid>

## How public universities are funded

In {ingresos_resumen[0]?.anio} public universities took in {formatNumber(ingresos_resumen[0]?.total, 0)} € per enrolled student ({ingresos_resumen[0]?.anio_base} euros). Tuition fees (public prices) paid for {formatNumber(ingresos_resumen[0]?.precios_pct, 0)} % of revenue, compared with {formatNumber(ingresos_resumen[0]?.precios_pct_ini, 0)} % in {ingresos_resumen[0]?.anio_ini}; almost all the rest are transfers from the regional governments.

<Grid cols=2>
    <BarChart
        data={ingresos_serie}
        x=anio
        y=eur
        series=fuente
        type=stacked
        yFmt='#,##0" €"'
        seriesColors={{'Transferencias de la comunidad autónoma': '#1d4ed8', 'Precios públicos (matrículas)': '#7c3aed', 'Transferencias del Estado': '#f59e0b', 'Otros ingresos': '#94a3b8'}}
        title="Public university revenue per student ({ingresos_resumen[0]?.anio_base} euros)"
    />
    <BarChart
        data={ingresos_ccaa}
        x=comunidad
        y=eur_por_estudiante_real
        swapXY=true
        sort=false
        yFmt='#,##0" €"'
        colorPalette={['#1d4ed8']}
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Revenue per student of each region's public universities ({ingresos_ccaa[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Net recognised revenue from all chapters (including capital transfers for investment and financial liabilities), divided by the bachelor's, master's and doctoral students of the region's public universities in the academic year ending that year. Regional transfers include current and capital transfers. Series labels in Spanish: transfers from the region, public prices (tuition), transfers from the State, other revenue. UNED excluded.</p>

To compare with Europe, Eurostat measures spending on higher education institutions (universities and higher vocational training, public and private) per full-time student:

<Grid cols=2>
    <BarChart
        data={eu_gasto}
        x=pais
        y=pps
        swapXY=true
        sort=false
        yFmt='#,##0'
        colorPalette={['#1d4ed8']}
        title="Spending per higher education student in {eu_gasto[0]?.anio}, in purchasing power standards"
    />
    <LineChart
        data={eu_gasto_es}
        x=anio
        y=valor_real
        series=pais
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="real € per student"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8'}}
        title="Spending per higher education student, constant euros (each country's HICP)"
    />
</Grid>

### Teaching staff

In {pdi_resumen.slice(-1)[0]?.curso} public universities had {formatNumber(pdi_resumen.slice(-1)[0]?.total, 0)} teaching and research staff in their own centres. {formatNumber(pdi_resumen.slice(-1)[0]?.mayores_60, 0)} % were 60 or older ({formatNumber(pdi_resumen[0]?.mayores_60, 0)} % in {pdi_resumen[0]?.curso}) and {formatNumber(pdi_resumen.slice(-1)[0]?.menores_40, 0)} % were under 40. {formatNumber(pdi_resumen.slice(-1)[0]?.asociados, 0)} % were associate lecturers: professionals hired part-time who combine teaching with another job. Women were {formatNumber(pdi_resumen.slice(-1)[0]?.catedraticas, 0)} % of full university professors (catedráticos).

<Grid cols=2>
    <BarChart
        data={pdi_edad}
        x=anio
        y=personas
        series=grupo_edad
        type=stacked100
        sort=false
        colorPalette={['#bfdbfe', '#93c5fd', '#60a5fa', '#3b82f6', '#1d4ed8', '#1e3a8a', '#0f172a']}
        title="Public university teaching staff by age, % of total"
    />
    <BarChart
        data={pdi_categorias}
        x=categoria
        y=personas
        series=grupo
        swapXY=true
        sort=false
        yFmt='#,##0'
        seriesColors={{'Funcionarios': '#1d4ed8', 'Contratados': '#f59e0b', 'Eméritos': '#94a3b8'}}
        title="Teaching staff by category (civil servants, contract staff, emeritus), {pdi_resumen.slice(-1)[0]?.curso}"
    />
</Grid>

## Spain compared with Europe

Spain has more young people with higher education than the EU average ({formatNumber(eu_ult.filter(d => d.indicador === 'titulados_25_34')[0]?.es, 1)} % of 25 to 34 year-olds, compared with {formatNumber(eu_ult.filter(d => d.indicador === 'titulados_25_34')[0]?.ue, 1)} %), but also more graduates in jobs that do not require that level: {formatNumber(eu_ult.filter(d => d.indicador === 'sobrecualificacion_25_34')[0]?.es, 1)} % of employed graduates aged 25 to 34, against {formatNumber(eu_ult.filter(d => d.indicador === 'sobrecualificacion_25_34')[0]?.ue, 1)} % in the EU. The employment rate of recent graduates was {formatNumber(eu_ult.filter(d => d.indicador === 'empleo_recientes')[0]?.es, 1)} % ({formatNumber(eu_ult.filter(d => d.indicador === 'empleo_recientes')[0]?.ue, 1)} % in the EU). These Eurostat figures include higher vocational training.

<Grid cols=2>
    <LineChart
        data={eu_titulados}
        x=anio
        y=valor
        series=pais
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% of 25-34 year-olds"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1d4ed8', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#7c3aed'}}
        title="People aged 25 to 34 with higher education"
    />
    <LineChart
        data={eu_sobrecual}
        x=anio
        y=valor
        series=pais
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% of employed graduates"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1d4ed8', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#7c3aed'}}
        title="Over-qualification: graduates aged 25-34 in jobs that do not require higher education"
    />
</Grid>

<BarChart
    data={eu_barras}
    x=pais
    y=valor
    series=serie
    type=grouped
    sort=false
    yFmt='0"%"'
    colorPalette={['#0f766e', '#b91c1c', '#1d4ed8']}
    title="Spain and the reference countries, latest year"
/>

## Foreign and Erasmus students

In {intern_ult[0]?.anio_ext - 1}-{intern_ult[0]?.anio_ext} {formatNumber(intern_ult[0]?.extranjeros, 0)} foreign university students were studying in Spain, {formatNumber(intern_ult[0]?.extranjeros_pct, 1)} % of those enrolled ({formatNumber(intern_ult[0]?.extranjeros_pct_2016, 1)} % in 2015-16). Through mobility programmes such as Erasmus {formatNumber(intern_ult[0]?.entrantes, 0)} students arrived and {formatNumber(intern_ult[0]?.salientes, 0)} went abroad in {intern_ult[0]?.anio_mov - 1}-{intern_ult[0]?.anio_mov}.

<Grid cols=2>
    <LineChart
        data={intern_serie}
        x=anio
        y=pct_matriculados
        series=indicador
        xFmt='####'
        yFmt='0.0"%"'
        yAxisTitle="% of students enrolled"
        colorPalette={['#0f766e', '#1d4ed8', '#f59e0b']}
        title="Foreign and mobility students, % of students enrolled"
    />
    <BarChart
        data={intern_zonas}
        x=zona
        y=estudiantes
        series=nivel_academico
        type=stacked
        swapXY=true
        yFmt='#,##0'
        seriesColors={{'Grado': '#1d4ed8', 'Máster': '#0f766e', 'Doctorado': '#f59e0b'}}
        title="Foreign students enrolled by region of nationality, {intern_ult[0]?.anio_ext - 1}-{intern_ult[0]?.anio_ext}"
    />
</Grid>

More on young people and work in [Young people](/en/sociedad/jovenes) and on pay in [Wages](/en/economia/salarios).

## Sources and notes

- **[Ministry of Science, Innovation and Universities – University Students Statistics (SIIU)](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Estudiantes.html)**: students enrolled and graduates by region, level, type of university, sex and branch since 1985-86, and by field of study. The year in the charts is the year in which the academic year ends. There are no data for Ceuta and Melilla (their campuses belong to the University of Granada); the UNED and the UIMP only count in the total for Spain.
- **[Statistics on University Public Prices](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Precios.html)**: average price per credit at first enrolment by region and branch, 2014-15 to 2024-25.
- **[Grants Statistics](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Becas.html)**: general grants from the central government and the Basque Country, 2015-16 to 2023-24.
- **[Statistics on Social Security registration of university graduates](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Afiliacion.html)**: registration rate, average contribution base, type of contract, working hours and contribution group of bachelor's graduates 1 and 4 years after graduating.
- **[Performance indicators](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Rendimiento.html)**, **[University staff](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Personal.html)**, **[Funding and spending of public universities](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Financiacion.html)** (2012-2023) and **[Internationalisation](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Internacionalizacion.html)**.
- **Eurostat**: [edat_lfse_03](https://ec.europa.eu/eurostat/databrowser/view/edat_lfse_03/default/table) (educational attainment of 25-34 year-olds), [edat_lfse_24](https://ec.europa.eu/eurostat/databrowser/view/edat_lfse_24/default/table) (employment of recent graduates), [lfsa_eoqgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eoqgan/default/table) (over-qualification), [educ_uoe_fine09](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_fine09/default/table) (spending per student) and [demo_r_d2jan](https://ec.europa.eu/eurostat/databrowser/view/demo_r_d2jan/default/table) (population aged 18 to 24 by region).
- Euros adjusted for inflation with the INE general CPI (base {precio_resumen[0]?.anio_base}); other countries' euros with each country's HICP. **Own calculation**: the performance ranking by degree and the months of contribution base that a degree costs ([method](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/universidad.md)).
