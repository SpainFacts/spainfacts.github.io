---
title: Universidad
description: "Estudiantes universitarios desde 1985, qué se estudia, precio de la matrícula por comunidad descontada la inflación, becas, empleo y base de cotización de cada carrera, abandono, financiación y profesorado de las universidades públicas, y España frente a Europa."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../../src/lib/utils.js';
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
    e.cod, e.nombre AS comunidad, t.ruta, e.anio, e.curso,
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
    p.cod, p.nombre AS comunidad, t.ruta, p.curso, p.anio,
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
SELECT b.cod, b.nombre AS comunidad, t.ruta, b.curso, b.becarios_por_100_matriculados, b.importe_medio_eur_real, b.beneficiarios, b.becados_pct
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

# 🎓 Universidad

Quién estudia en la universidad española, qué estudia, cuánto cuesta la matrícula en cada comunidad, cuántos estudiantes tienen beca, qué empleo y qué sueldo consiguen los titulados de cada carrera, cuántos abandonan y cómo se financian las universidades públicas, comparado con Europa. Los euros están **descontada la inflación**, en euros de {precio_resumen[0]?.anio_base}. El resto de la enseñanza está en [Educación](/sociedad/educacion) y las universidades privadas, en [Público y privado](/sociedad/publico-privado).

<Grid cols=4>
    <KpiCard
        title="Estudiantes matriculados"
        value={est_resumen[0]?.matriculados}
        formattedValue="{formatNumber(est_resumen[0]?.matriculados / 1e6, 2)} millones"
        period="curso {est_resumen[0]?.curso} · grado, máster y doctorado · {formatNumber(est_resumen[0]?.por_1000_jov, 0)} por cada 1.000 jóvenes de 18 a 24 años ({est_resumen[0]?.anio_jov})"
        source="Ministerio de Universidades (SIIU)"
        sparklineData={est_es.map(d => ({...d, y: d.matriculados}))}
    />
    <KpiCard
        title="Matrícula de un curso de grado"
        value={precio_resumen[0]?.curso_60_eur_real}
        formattedValue="{formatNumber(precio_resumen[0]?.curso_60_eur_real, 0)} €"
        period="curso {precio_resumen[0]?.curso}, 60 créditos en primera matrícula, media de España · {formatNumber(precio_resumen[0]?.var_real, 0)} % real desde {precio_resumen[0]?.curso_ini}"
        direction="positive-down"
        source="Ministerio de Universidades (SIIU)"
        sparklineData={precio_grado_es.map(d => ({...d, y: d.curso_60_eur_real}))}
    />
    <KpiCard
        title="Titulados afiliados a los 4 años"
        value={ins_ult[0]?.tasa_4}
        formattedValue="{formatNumber(ins_ult[0]?.tasa_4, 1)} %"
        period="egresados de grado en {ins_ult[0]?.curso}, medidos en {ins_ult[0]?.anio_medicion} · base media de cotización: {formatNumber(ins_ult[0]?.bcm_4, 0)} € al año"
        direction="positive-up"
        source="Ministerio de Universidades (SIIU)"
        sparklineData={ins_serie.map(d => ({...d, y: d.tasa_afiliacion_pct}))}
    />
    <KpiCard
        title="Jóvenes de 25-34 con estudios superiores"
        value={eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.valor}
        formattedValue="{formatNumber(eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.valor, 1)} %"
        period="{eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.anio} · universidad y FP superior · UE-27: {formatNumber(eu_titulados.filter(d => d.pais === 'UE-27').slice(-1)[0]?.valor, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={eu_titulados.filter(d => d.pais === 'España').map(d => ({...d, y: d.valor}))}
    />
</Grid>

## ¿Cuántos estudian en la universidad?

En el curso {est_resumen[0]?.curso} había {formatNumber(est_resumen[0]?.matriculados, 0)} estudiantes matriculados en grados, másteres y doctorados, frente a {formatNumber(est_resumen[0]?.matric_1986, 0)} en 1985-86. Por cada 1.000 jóvenes de 18 a 24 años había {formatNumber(est_resumen[0]?.por_1000_jov, 0)} universitarios en {est_resumen[0]?.anio_jov}, y {formatNumber(est_resumen[0]?.por_1000_jov_2000, 0)} en 2000: la población joven ha bajado más que el número de estudiantes. Desde Bolonia (2009-10) el grado sustituyó a licenciaturas y diplomaturas, y el máster es el nivel que más crece.

<BarChart
    data={niveles}
    x=anio
    y=matriculados
    series=nivel_academico
    type=stacked
    yFmt='#,##0'
    yAxisTitle="matriculados"
    seriesColors={{'Licenciaturas y diplomaturas': '#94a3b8', 'Grado': '#1d4ed8', 'Máster': '#0f766e', 'Doctorado': '#f59e0b'}}
    title="Estudiantes matriculados por nivel, cursos 1985-86 a {est_resumen[0]?.curso} (año del final del curso)"
/>

<Grid cols=2>
    <LineChart
        data={est_es.filter(d => d.matriculados_por_1000_jovenes != null)}
        x=anio
        y=matriculados_por_1000_jovenes
        xFmt='####'
        yFmt='#,##0'
        yAxisTitle="por 1.000 jóvenes de 18-24"
        colorPalette={['#1d4ed8']}
        title="Universitarios por cada 1.000 jóvenes de 18 a 24 años"
    />
    <LineChart
        data={privada_series}
        x=anio
        y=privada
        series=nivel_academico
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% de los matriculados"
        seriesColors={{'Grado': '#1d4ed8', 'Máster': '#0f766e', 'Doctorado': '#f59e0b'}}
        title="Peso de las universidades privadas, % de los matriculados"
    />
</Grid>

Las universidades privadas tenían en {privada_ult[0]?.anio} el {formatNumber(privada_ult[0]?.grado, 0)} % de los estudiantes de grado y el {formatNumber(privada_ult[0]?.master, 0)} % de los de máster ({formatNumber(privada_ult[0]?.master_2010, 0)} % en 2010). Las mujeres son el {formatNumber(mujeres_serie.slice(-1)[0]?.mujeres, 0)} % de los matriculados.

### Por comunidad

Estudiantes de las **universidades públicas** de cada comunidad por cada 1.000 jóvenes de 18 a 24 años que viven en ella (España: {formatNumber(ccaa_jovenes_es[0]?.valor, 0)}). Se usan solo las públicas porque las universidades a distancia privadas matriculan a estudiantes de toda España en la comunidad de su sede (La Rioja, Cataluña, Madrid). Tampoco las públicas son una tasa de escolarización: Madrid y Castilla y León reciben estudiantes de otras comunidades y la UNED no está en ninguna.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Universidades, Eurostat"
    title="Estudiantes de universidades públicas por 1.000 jóvenes de 18 a 24 años, curso {ccaa_jovenes[0]?.curso}"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'matriculados_por_1000_jovenes', title: 'Por 1.000 jóvenes de 18-24', fmt: 'num0'},
        {id: 'matriculados', title: 'Matriculados en públicas', fmt: 'num0'},
        {id: 'poblacion_18_24', title: 'Jóvenes de 18-24', fmt: 'num0'}
    ]}
/>

## ¿Qué se estudia?

Reparto de los estudiantes de grado (y de las licenciaturas y diplomaturas anteriores) por ámbito de estudio de la clasificación internacional CINE-F 2013. Las carreras de ciencias, informática e ingeniería (STEM) reúnen hoy el {formatNumber(stem_hitos[0]?.stem_ult, 0)} % de los estudiantes; su máximo fue el {formatNumber(stem_hitos[0]?.stem_max, 0)} % en {stem_hitos[0]?.anio_max}.

<Grid cols=2>
    <BarChart
        data={ambitos_ult}
        x=ambito
        y=cuota
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#1d4ed8']}
        title="Estudiantes de grado por ámbito, % del total ({ambitos_ult[0]?.anio})"
    />
    <BarChart
        data={ambitos_mujeres}
        x=ambito
        y=mujeres
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#be185d']}
        title="Mujeres, % de los estudiantes de cada ámbito"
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
        yAxisTitle="% de los estudiantes de grado"
        colorPalette={['#1d4ed8', '#f59e0b', '#0f766e', '#be185d']}
        title="Peso de los grandes ámbitos desde 1985-86"
    />
    <LineChart
        data={informatica}
        x=anio
        y=mujeres_informatica
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% de mujeres"
        colorPalette={['#be185d']}
        title="Mujeres entre los estudiantes de informática"
    />
</Grid>

## ¿Cuánto cuesta la matrícula?

Las comunidades fijan cada año el precio del crédito en las universidades públicas dentro de una horquilla del Estado. Un curso completo de grado (60 créditos en primera matrícula) costaba de media {formatNumber(precio_resumen[0]?.curso_60_eur_real, 0)} € en {precio_resumen[0]?.curso}, un {formatNumber(Math.abs(precio_resumen[0]?.var_real), 0)} % {#if precio_resumen[0]?.var_real < 0}menos{:else}más{/if} que en {precio_resumen[0]?.curso_ini} descontada la inflación. La más cara es {precio_extremos[0]?.max_nombre} ({formatNumber(precio_extremos[0]?.max_valor, 0)} €) y la más barata, {precio_extremos[0]?.min_nombre} ({formatNumber(precio_extremos[0]?.min_valor, 0)} €). Algunas comunidades, como Andalucía, bonifican además los créditos aprobados; esta estadística recoge el precio sin esas bonificaciones.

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
        title="Precio de 60 créditos de grado por comunidad, curso {precio_ccaa[0]?.curso} (euros de {precio_resumen[0]?.anio_base})"
    />
    <LineChart
        data={precio_ccaa_serie}
        x=anio
        y=curso_60_eur_real
        series=comunidad
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ por curso, reales"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Precio de un curso de grado en las comunidades con más estudiantes (euros de {precio_resumen[0]?.anio_base})"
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
    title="Precio de 60 créditos en primera matrícula, media de España (euros de {precio_resumen[0]?.anio_base}; el año es el del final del curso)"
/>

<p class="text-xs text-gray-500">Precio medio del crédito en primera matrícula de las titulaciones de cada comunidad (media simple, sin ponderar por estudiantes). Máster habilitante: el que da acceso a una profesión regulada (abogacía, profesorado de secundaria, ingenierías...), con precio igual o cercano al del grado. Sin la UNED, que tiene precio estatal.</p>

### Cuántos meses de sueldo cuesta un grado

**Elaboración propia.** Precio de los 240 créditos de un grado en primera matrícula, en meses de la base media de cotización que tienen los titulados de grado de las universidades de esa comunidad cuatro años después de acabar, el mismo año. En {esfuerzo_resumen[0]?.anio} un grado completo costaba {formatNumber(esfuerzo_resumen[0]?.meses_ult, 1)} meses de esa base en el conjunto de España ({formatNumber(esfuerzo_resumen[0]?.meses_ini, 1)} en {esfuerzo_resumen[0]?.anio_ini}), desde {formatNumber(esfuerzo_resumen[0]?.max_valor, 1)} meses en {esfuerzo_resumen[0]?.max_nombre} hasta {formatNumber(esfuerzo_resumen[0]?.min_valor, 1)} en {esfuerzo_resumen[0]?.min_nombre}. No incluye el alojamiento ni la manutención, que suelen costar más que la matrícula. Método en [docs/elaboracion-propia/universidad.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/universidad.md).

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
        title="Meses de base de cotización que cuesta un grado de 240 créditos ({esfuerzo_ccaa[0]?.anio})"
    />
    <LineChart
        data={esfuerzo_es}
        x=anio
        y=meses_bcm_grado
        xFmt='####'
        yFmt='0.0'
        yAxisTitle="meses"
        colorPalette={['#7c3aed']}
        title="Meses de base de cotización que cuesta un grado, España"
    />
</Grid>

## Becas

Becas generales del Ministerio (y del Gobierno Vasco, que las gestiona en su comunidad) para estudios universitarios. En {becas_resumen[0]?.curso} las recibieron {formatNumber(becas_resumen[0]?.beneficiarios, 0)} estudiantes, {formatNumber(becas_resumen[0]?.becarios_por_100_matriculados, 0)} de cada 100 matriculados en grado y máster ({formatNumber(becas_resumen[0]?.por_100_ini, 0)} en {becas_resumen[0]?.curso_ini}). El importe medio fue de {formatNumber(becas_resumen[0]?.importe_medio_eur_real, 0)} € por becario ({formatNumber(becas_resumen[0]?.medio_ini, 0)} € en {becas_resumen[0]?.curso_ini}, en euros de {becas_resumen[0]?.anio_base}) y el gasto total, {formatNumber(becas_resumen[0]?.importe_meur_real, 0)} millones. En grado tenía beca el {formatNumber(becas_resumen[0]?.becados_pct, 0)} % de los matriculados y el {formatNumber(becas_resumen[0]?.becados_nuevo_ingreso_pct, 0)} % de los que empezaban.

<Grid cols=2>
    <LineChart
        data={becas_es}
        x=anio
        y=importe_medio_eur_real
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ por becario, reales"
        colorPalette={['#0f766e']}
        title="Importe medio de la beca general (euros de {becas_resumen[0]?.anio_base}, año del final del curso)"
    />
    <LineChart
        data={becas_es}
        x=anio
        y=becarios_por_100_matriculados
        xFmt='####'
        yFmt='0'
        yAxisTitle="becarios por 100 matriculados"
        colorPalette={['#0f766e']}
        title="Becarios por cada 100 estudiantes de grado y máster"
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
    title="Becarios de grado por cada 100 matriculados en las universidades de cada comunidad, curso {becas_ccaa[0]?.curso}"
/>

<p class="text-xs text-gray-500">Comunidad de la universidad, no del domicilio del estudiante. La UNED solo cuenta en el total de España. Las becas propias de las comunidades y de las universidades no están incluidas.</p>

## ¿Qué empleo da cada carrera?

El Ministerio cruza a todos los titulados de grado con la Seguridad Social. De los que acabaron en {ins_ult[0]?.curso}, el {formatNumber(ins_ult[0]?.tasa_1, 0)} % estaba afiliado al año y el {formatNumber(ins_ult[0]?.tasa_4, 0)} % a los cuatro años. A los cuatro años, el {formatNumber(ins_ult[0]?.indef_4, 0)} % de los asalariados tenía contrato indefinido, el {formatNumber(ins_ult[0]?.grupo_4, 0)} % cotizaba en el grupo de titulados universitarios y la base media de cotización era de {formatNumber(ins_ult[0]?.bcm_4, 0)} € al año ({formatNumber(ins_ult[0]?.bcm_1, 0)} € al primer año), en euros de {ins_ult[0]?.anio_base}.

### Ranking por rendimiento a los cuatro años

**Elaboración propia.** El rendimiento combina las dos cifras: base media de cotización real por la tasa de afiliación, es decir, lo que cotiza de media cada titulado contando como cero a los que no trabajan. No es un salario (la base tiene tope y mínimo, y no incluye a los autónomos), pero ordena las carreras por empleo y sueldo a la vez. Entre los {ranking_extremos[0]?.campos} campos con dato, el primero es {ranking_extremos[0]?.primero} ({formatNumber(ranking_extremos[0]?.primero_valor, 0)} €) y el último, {ranking_extremos[0]?.ultimo} ({formatNumber(ranking_extremos[0]?.ultimo_valor, 0)} €).

<Grid cols=2>
    <BarChart
        data={ranking_ambitos}
        x=ambito
        y=rendimiento_eur_real
        swapXY=true
        sort=false
        yFmt='#,##0" €"'
        colorPalette={['#1d4ed8']}
        title="Rendimiento por ámbito: base media real × tasa de afiliación, a los 4 años (egresados en {ins_ult[0]?.curso})"
    />
    <LineChart
        data={ranking_serie}
        x=anio_egreso
        y=rendimiento_eur_real
        series=ambito
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ reales por titulado"
        title="Rendimiento a los 4 años por cohorte de egreso (año del final del curso)"
    />
</Grid>

Busca tu carrera (campo de estudio de la clasificación CINE-F 2013, que agrupa titulaciones parecidas):

<DataTable data={ranking_campos} rows=15 search=true>
    <Column id=puesto title="Puesto" />
    <Column id=campo title="Campo de estudio" />
    <Column id=ambito title="Ámbito" />
    <Column id=rendimiento_eur_real title="Rendimiento (€)" fmt='#,##0' contentType=colorscale colorScale=positive />
    <Column id=tasa_1 title="Afiliados al año (%)" fmt='0.0' />
    <Column id=tasa_4 title="Afiliados a los 4 años (%)" fmt='0.0' />
    <Column id=bcm_1 title="Base media al año (€)" fmt='#,##0' />
    <Column id=bcm_4 title="Base media a los 4 años (€)" fmt='#,##0' />
    <Column id=indefinidos_pct title="Indefinidos (%)" fmt='0.0' />
    <Column id=tiempo_completo_pct title="A tiempo completo (%)" fmt='0.0' />
    <Column id=grupo_titulados_pct title="En grupo de titulados (%)" fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Egresados de grado de todas las universidades. Tasa de afiliación: titulados dados de alta en la Seguridad Social (por cuenta ajena, propia u otros regímenes). Base media, contratos, jornada y grupo: solo afiliados por cuenta ajena, por eso las profesiones con muchos autónomos (fisioterapia, odontología, arquitectura) salen peor de lo que son, y las de funcionarios con mutualidad propia (MUFACE) pueden faltar. Euros reales con el IPC del año de la medición. Campos con pocos titulados pueden variar mucho de un año a otro.</p>

Por tipo de universidad, a los cuatro años estaba afiliado el {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Pública')[0]?.tasa_afiliacion_pct, 0)} % de los titulados de las públicas y el {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Privada')[0]?.tasa_afiliacion_pct, 0)} % de los de las privadas, con bases medias de {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Pública')[0]?.bcm_eur_real, 0)} € y {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Privada')[0]?.bcm_eur_real, 0)} €. Por sexo, la base media de las tituladas era de {formatNumber(ins_sexo.filter(d => d.sexo === 'Mujeres')[0]?.bcm_eur_real, 0)} € y la de los titulados, de {formatNumber(ins_sexo.filter(d => d.sexo === 'Hombres')[0]?.bcm_eur_real, 0)} €.

## ¿Cuántos abandonan?

De los que empezaron un grado en {abandono_ult[0]?.curso_1}, el {formatNumber(abandono_ult[0]?.abandono_1, 1)} % lo dejó el primer año (algunos para empezar otro). En la cohorte de {abandono_ult[0]?.curso_g}, el abandono total del estudio fue del {formatNumber(abandono_ult[0]?.abandono_g, 1)} %. En los grados de cuatro años se graduó a tiempo o con un año más el {formatNumber(abandono_ult[0]?.graduacion_4, 0)} % de la cohorte de {abandono_ult[0]?.curso_grad}, y los que acabaron en {abandono_ult[0]?.curso_dur} tardaron de media {formatNumber(abandono_ult[0]?.duracion_4, 1)} años.

<Grid cols=2>
    <LineChart
        data={abandono_serie}
        x=anio
        y=valor
        series=indicador
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% de la cohorte"
        colorPalette={['#b91c1c', '#f59e0b', '#0f766e']}
        title="Abandono y graduación por curso de ingreso (año del final del curso)"
    />
    <BarChart
        data={abandono_ambitos}
        x=ambito
        y=abandono
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#b91c1c']}
        title="Abandono del estudio en el primer año por ámbito (ingreso en {abandono_ambitos[0]?.curso})"
    />
</Grid>

## Cómo se financian las universidades públicas

En {ingresos_resumen[0]?.anio} las universidades públicas ingresaron {formatNumber(ingresos_resumen[0]?.total, 0)} € por estudiante matriculado (euros de {ingresos_resumen[0]?.anio_base}). Las matrículas (precios públicos) pagaron el {formatNumber(ingresos_resumen[0]?.precios_pct, 0)} % de los ingresos, frente al {formatNumber(ingresos_resumen[0]?.precios_pct_ini, 0)} % en {ingresos_resumen[0]?.anio_ini}; casi todo lo demás son transferencias de las comunidades autónomas.

<Grid cols=2>
    <BarChart
        data={ingresos_serie}
        x=anio
        y=eur
        series=fuente
        type=stacked
        yFmt='#,##0" €"'
        seriesColors={{'Transferencias de la comunidad autónoma': '#1d4ed8', 'Precios públicos (matrículas)': '#7c3aed', 'Transferencias del Estado': '#f59e0b', 'Otros ingresos': '#94a3b8'}}
        title="Ingresos de las universidades públicas por estudiante (euros de {ingresos_resumen[0]?.anio_base})"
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
        title="Ingresos por estudiante de las universidades públicas de cada comunidad ({ingresos_ccaa[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Derechos reconocidos netos de todos los capítulos (incluidas las transferencias de capital para inversiones y los pasivos financieros), divididos entre los matriculados en grado, máster y doctorado de las universidades públicas de la comunidad en el curso que termina ese año. Las transferencias de la comunidad incluyen las corrientes y las de capital. Sin la UNED.</p>

Para comparar con Europa, Eurostat mide el gasto en centros de educación superior (universidades y FP superior, públicas y privadas) por estudiante a tiempo completo:

<Grid cols=2>
    <BarChart
        data={eu_gasto}
        x=pais
        y=pps
        swapXY=true
        sort=false
        yFmt='#,##0'
        colorPalette={['#1d4ed8']}
        title="Gasto por estudiante de educación superior en {eu_gasto[0]?.anio}, en estándar de poder de compra"
    />
    <LineChart
        data={eu_gasto_es}
        x=anio
        y=valor_real
        series=pais
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ reales por estudiante"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8'}}
        title="Gasto por estudiante de educación superior, euros constantes (IPCA de cada país)"
    />
</Grid>

### Profesorado

En {pdi_resumen.slice(-1)[0]?.curso} las universidades públicas tenían {formatNumber(pdi_resumen.slice(-1)[0]?.total, 0)} profesores e investigadores en sus centros propios. El {formatNumber(pdi_resumen.slice(-1)[0]?.mayores_60, 0)} % tenía 60 años o más ({formatNumber(pdi_resumen[0]?.mayores_60, 0)} % en {pdi_resumen[0]?.curso}) y el {formatNumber(pdi_resumen.slice(-1)[0]?.menores_40, 0)} % menos de 40. El {formatNumber(pdi_resumen.slice(-1)[0]?.asociados, 0)} % eran profesores asociados: profesionales contratados a tiempo parcial que compaginan la docencia con otro empleo. Las mujeres eran el {formatNumber(pdi_resumen.slice(-1)[0]?.catedraticas, 0)} % de los catedráticos de universidad.

<Grid cols=2>
    <BarChart
        data={pdi_edad}
        x=anio
        y=personas
        series=grupo_edad
        type=stacked100
        sort=false
        colorPalette={['#bfdbfe', '#93c5fd', '#60a5fa', '#3b82f6', '#1d4ed8', '#1e3a8a', '#0f172a']}
        title="Profesorado de las universidades públicas por edad, % del total"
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
        title="Profesorado por categoría, curso {pdi_resumen.slice(-1)[0]?.curso}"
    />
</Grid>

## España frente a Europa

España tiene más jóvenes con estudios superiores que la media de la UE ({formatNumber(eu_ult.filter(d => d.indicador === 'titulados_25_34')[0]?.es, 1)} % de los de 25 a 34 años, frente al {formatNumber(eu_ult.filter(d => d.indicador === 'titulados_25_34')[0]?.ue, 1)} %), pero también más titulados en trabajos que no piden ese nivel: el {formatNumber(eu_ult.filter(d => d.indicador === 'sobrecualificacion_25_34')[0]?.es, 1)} % de los titulados superiores ocupados de 25 a 34 años, frente al {formatNumber(eu_ult.filter(d => d.indicador === 'sobrecualificacion_25_34')[0]?.ue, 1)} % de la UE. La tasa de empleo de los titulados recientes fue del {formatNumber(eu_ult.filter(d => d.indicador === 'empleo_recientes')[0]?.es, 1)} % ({formatNumber(eu_ult.filter(d => d.indicador === 'empleo_recientes')[0]?.ue, 1)} % en la UE). Estas cifras de Eurostat incluyen la FP de grado superior.

<Grid cols=2>
    <LineChart
        data={eu_titulados}
        x=anio
        y=valor
        series=pais
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% de los 25-34 años"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1d4ed8', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#7c3aed'}}
        title="Población de 25 a 34 años con estudios superiores"
    />
    <LineChart
        data={eu_sobrecual}
        x=anio
        y=valor
        series=pais
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% de los titulados ocupados"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1d4ed8', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#7c3aed'}}
        title="Sobrecualificación: titulados de 25-34 años en empleos que no piden estudios superiores"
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
    title="España y los países de referencia, último año"
/>

## Estudiantes extranjeros y Erasmus

En {intern_ult[0]?.anio_ext - 1}-{intern_ult[0]?.anio_ext} estudiaban en España {formatNumber(intern_ult[0]?.extranjeros, 0)} universitarios extranjeros, el {formatNumber(intern_ult[0]?.extranjeros_pct, 1)} % de los matriculados ({formatNumber(intern_ult[0]?.extranjeros_pct_2016, 1)} % en 2015-16). Con programas de movilidad como Erasmus llegaron {formatNumber(intern_ult[0]?.entrantes, 0)} estudiantes y salieron {formatNumber(intern_ult[0]?.salientes, 0)} en {intern_ult[0]?.anio_mov - 1}-{intern_ult[0]?.anio_mov}.

<Grid cols=2>
    <LineChart
        data={intern_serie}
        x=anio
        y=pct_matriculados
        series=indicador
        xFmt='####'
        yFmt='0.0"%"'
        yAxisTitle="% de los matriculados"
        colorPalette={['#0f766e', '#1d4ed8', '#f59e0b']}
        title="Extranjeros y estudiantes de movilidad, % de los matriculados"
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
        title="Extranjeros matriculados por zona de nacionalidad, curso {intern_ult[0]?.anio_ext - 1}-{intern_ult[0]?.anio_ext}"
    />
</Grid>

Más sobre los jóvenes y el trabajo en [Jóvenes](/sociedad/jovenes) y sobre los sueldos en [Salarios](/economia/salarios).

## Fuentes y notas

- **[Ministerio de Ciencia, Innovación y Universidades – Estadística de Estudiantes Universitarios (SIIU)](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Estudiantes.html)**: matriculados y egresados por comunidad, nivel, tipo de universidad, sexo y rama desde 1985-86, y por campo de estudio. El año de los gráficos es el del final del curso. No hay datos de Ceuta y Melilla (sus campus son de la Universidad de Granada); la UNED y la UIMP solo cuentan en el total de España.
- **[Estadística de Precios Públicos Universitarios](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Precios.html)**: precio medio del crédito en primera matrícula por comunidad y rama, de 2014-15 a 2024-25.
- **[Estadística de Becas](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Becas.html)**: becas generales de la Administración General del Estado y del País Vasco, de 2015-16 a 2023-24.
- **[Estadística de afiliación a la Seguridad Social de los egresados universitarios](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Afiliacion.html)**: tasa de afiliación, base media de cotización, tipo de contrato, jornada y grupo de cotización de los titulados de grado 1 y 4 años después de egresar.
- **[Indicadores de rendimiento](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Rendimiento.html)**, **[Personal de las universidades](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Personal.html)**, **[Financiación y gasto de las universidades públicas](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Financiacion.html)** (2012-2023) e **[Internacionalización](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Internacionalizacion.html)**.
- **Eurostat**: [edat_lfse_03](https://ec.europa.eu/eurostat/databrowser/view/edat_lfse_03/default/table) (nivel de estudios de 25-34 años), [edat_lfse_24](https://ec.europa.eu/eurostat/databrowser/view/edat_lfse_24/default/table) (empleo de los titulados recientes), [lfsa_eoqgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eoqgan/default/table) (sobrecualificación), [educ_uoe_fine09](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_fine09/default/table) (gasto por estudiante) y [demo_r_d2jan](https://ec.europa.eu/eurostat/databrowser/view/demo_r_d2jan/default/table) (población de 18 a 24 años por comunidad).
- Euros descontada la inflación con el IPC general del INE (base {precio_resumen[0]?.anio_base}); los de otros países, con el IPCA de cada país. **Elaboración propia**: el ranking de rendimiento por carrera y los meses de base de cotización que cuesta un grado ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/universidad.md)).
