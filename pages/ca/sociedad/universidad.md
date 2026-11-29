---
title: Universitat
description: "Estudiants universitaris des de 1985, què s'estudia, preu de la matrícula per comunitat descomptada la inflació, beques, ocupació i base de cotització de cada carrera, abandonament, finançament i professorat de les universitats públiques, i Espanya davant d'Europa."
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
    e.cod, e.nombre AS comunidad, '/ca' || t.ruta AS ruta, e.anio, e.curso,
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
    p.cod, p.nombre AS comunidad, '/ca' || t.ruta AS ruta, p.curso, p.anio,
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
SELECT b.cod, b.nombre AS comunidad, '/ca' || t.ruta AS ruta, b.curso, b.becarios_por_100_matriculados, b.importe_medio_eur_real, b.beneficiarios, b.becados_pct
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

# 🎓 Universitat

Qui estudia a la universitat espanyola, què estudia, quant costa la matrícula a cada comunitat, quants estudiants tenen beca, quina ocupació i quin sou aconsegueixen els titulats de cada carrera, quants abandonen i com es financen les universitats públiques, comparat amb Europa. Els euros estan **descomptada la inflació**, en euros de {precio_resumen[0]?.anio_base}. La resta de l'ensenyament és a [Educació](/ca/sociedad/educacion) i les universitats privades, a [Públic i privat](/ca/sociedad/publico-privado).

<Grid cols=4>
    <KpiCard
        title="Estudiants matriculats"
        value={est_resumen[0]?.matriculados}
        formattedValue="{formatNumber(est_resumen[0]?.matriculados / 1e6, 2)} milions"
        period="curs {est_resumen[0]?.curso} · grau, màster i doctorat · {formatNumber(est_resumen[0]?.por_1000_jov, 0)} per cada 1.000 joves de 18 a 24 anys ({est_resumen[0]?.anio_jov})"
        source="Ministeri d'Universitats (SIIU)"
        sparklineData={est_es.map(d => ({...d, y: d.matriculados}))}
    />
    <KpiCard
        title="Matrícula d'un curs de grau"
        value={precio_resumen[0]?.curso_60_eur_real}
        formattedValue="{formatNumber(precio_resumen[0]?.curso_60_eur_real, 0)} €"
        period="curs {precio_resumen[0]?.curso}, 60 crèdits en primera matrícula, mitjana d'Espanya · {formatNumber(precio_resumen[0]?.var_real, 0)} % real des de {precio_resumen[0]?.curso_ini}"
        direction="positive-down"
        source="Ministeri d'Universitats (SIIU)"
        sparklineData={precio_grado_es.map(d => ({...d, y: d.curso_60_eur_real}))}
    />
    <KpiCard
        title="Titulats afiliats als 4 anys"
        value={ins_ult[0]?.tasa_4}
        formattedValue="{formatNumber(ins_ult[0]?.tasa_4, 1)} %"
        period="egressats de grau el {ins_ult[0]?.curso}, mesurats el {ins_ult[0]?.anio_medicion} · base mitjana de cotització: {formatNumber(ins_ult[0]?.bcm_4, 0)} € l'any"
        direction="positive-up"
        source="Ministeri d'Universitats (SIIU)"
        sparklineData={ins_serie.map(d => ({...d, y: d.tasa_afiliacion_pct}))}
    />
    <KpiCard
        title="Joves de 25-34 anys amb estudis superiors"
        value={eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.valor}
        formattedValue="{formatNumber(eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.valor, 1)} %"
        period="{eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.anio} · universitat i FP superior · UE-27: {formatNumber(eu_titulados.filter(d => d.pais === 'UE-27').slice(-1)[0]?.valor, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={eu_titulados.filter(d => d.pais === 'España').map(d => ({...d, y: d.valor}))}
    />
</Grid>

## Quants estudien a la universitat?

El curs {est_resumen[0]?.curso} hi havia {formatNumber(est_resumen[0]?.matriculados, 0)} estudiants matriculats en graus, màsters i doctorats, davant de {formatNumber(est_resumen[0]?.matric_1986, 0)} el 1985-86. Per cada 1.000 joves de 18 a 24 anys hi havia {formatNumber(est_resumen[0]?.por_1000_jov, 0)} universitaris el {est_resumen[0]?.anio_jov}, i {formatNumber(est_resumen[0]?.por_1000_jov_2000, 0)} el 2000: la població jove ha baixat més que el nombre d'estudiants. Des de Bolonya (2009-10) el grau va substituir les llicenciatures i diplomatures, i el màster és el nivell que més creix.

<BarChart
    data={niveles}
    x=anio
    y=matriculados
    series=nivel_academico
    type=stacked
    yFmt='#,##0'
    yAxisTitle="matriculats"
    seriesColors={{'Licenciaturas y diplomaturas': '#94a3b8', 'Grado': '#1d4ed8', 'Máster': '#0f766e', 'Doctorado': '#f59e0b'}}
    title="Estudiants matriculats per nivell, cursos 1985-86 a {est_resumen[0]?.curso} (any del final del curs)"
/>

<Grid cols=2>
    <LineChart
        data={est_es.filter(d => d.matriculados_por_1000_jovenes != null)}
        x=anio
        y=matriculados_por_1000_jovenes
        xFmt='####'
        yFmt='#,##0'
        yAxisTitle="per 1.000 joves de 18-24"
        colorPalette={['#1d4ed8']}
        title="Universitaris per cada 1.000 joves de 18 a 24 anys"
    />
    <LineChart
        data={privada_series}
        x=anio
        y=privada
        series=nivel_academico
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% dels matriculats"
        seriesColors={{'Grado': '#1d4ed8', 'Máster': '#0f766e', 'Doctorado': '#f59e0b'}}
        title="Pes de les universitats privades, % dels matriculats"
    />
</Grid>

Les universitats privades tenien el {privada_ult[0]?.anio} el {formatNumber(privada_ult[0]?.grado, 0)} % dels estudiants de grau i el {formatNumber(privada_ult[0]?.master, 0)} % dels de màster ({formatNumber(privada_ult[0]?.master_2010, 0)} % el 2010). Les dones són el {formatNumber(mujeres_serie.slice(-1)[0]?.mujeres, 0)} % dels matriculats.

### Per comunitat

Estudiants de les **universitats públiques** de cada comunitat per cada 1.000 joves de 18 a 24 anys que hi viuen (Espanya: {formatNumber(ccaa_jovenes_es[0]?.valor, 0)}). Només s'hi fan servir les públiques perquè les universitats a distància privades matriculen estudiants de tot Espanya a la comunitat de la seu (La Rioja, Catalunya, Madrid). Tampoc les públiques són una taxa d'escolarització: Madrid i Castella i Lleó reben estudiants d'altres comunitats i la UNED no és a cap.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri d'Universitats, Eurostat"
    title="Estudiants d'universitats públiques per 1.000 joves de 18 a 24 anys, curs {ccaa_jovenes[0]?.curso}"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'matriculados_por_1000_jovenes', title: 'Per 1.000 joves de 18-24', fmt: 'num0'},
        {id: 'matriculados', title: 'Matriculats a públiques', fmt: 'num0'},
        {id: 'poblacion_18_24', title: 'Joves de 18-24', fmt: 'num0'}
    ]}
/>

## Què s'estudia?

Repartiment dels estudiants de grau (i de les llicenciatures i diplomatures anteriors) per àmbit d'estudi de la classificació internacional CINE-F 2013. Les carreres de ciències, informàtica i enginyeria (STEM) reuneixen avui el {formatNumber(stem_hitos[0]?.stem_ult, 0)} % dels estudiants; el màxim va ser el {formatNumber(stem_hitos[0]?.stem_max, 0)} % el {stem_hitos[0]?.anio_max}.

<Grid cols=2>
    <BarChart
        data={ambitos_ult}
        x=ambito
        y=cuota
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#1d4ed8']}
        title="Estudiants de grau per àmbit, % del total ({ambitos_ult[0]?.anio})"
    />
    <BarChart
        data={ambitos_mujeres}
        x=ambito
        y=mujeres
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#be185d']}
        title="Dones, % dels estudiants de cada àmbit"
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
        yAxisTitle="% dels estudiants de grau"
        colorPalette={['#1d4ed8', '#f59e0b', '#0f766e', '#be185d']}
        title="Pes dels grans àmbits des del 1985-86"
    />
    <LineChart
        data={informatica}
        x=anio
        y=mujeres_informatica
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% de dones"
        colorPalette={['#be185d']}
        title="Dones entre els estudiants d'informàtica"
    />
</Grid>

## Quant costa la matrícula?

Les comunitats fixen cada any el preu del crèdit a les universitats públiques dins d'una forquilla de l'Estat. Un curs complet de grau (60 crèdits en primera matrícula) costava de mitjana {formatNumber(precio_resumen[0]?.curso_60_eur_real, 0)} € el {precio_resumen[0]?.curso}, un {formatNumber(Math.abs(precio_resumen[0]?.var_real), 0)} % {#if precio_resumen[0]?.var_real < 0}menys{:else}més{/if} que el {precio_resumen[0]?.curso_ini} descomptada la inflació. La més cara és {precio_extremos[0]?.max_nombre} ({formatNumber(precio_extremos[0]?.max_valor, 0)} €) i la més barata, {precio_extremos[0]?.min_nombre} ({formatNumber(precio_extremos[0]?.min_valor, 0)} €). Algunes comunitats, com Andalusia, bonifiquen a més els crèdits aprovats; aquesta estadística recull el preu sense aquestes bonificacions.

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
        title="Preu de 60 crèdits de grau per comunitat, curs {precio_ccaa[0]?.curso} (euros de {precio_resumen[0]?.anio_base})"
    />
    <LineChart
        data={precio_ccaa_serie}
        x=anio
        y=curso_60_eur_real
        series=comunidad
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ per curs, reals"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Preu d'un curs de grau a les comunitats amb més estudiants (euros de {precio_resumen[0]?.anio_base})"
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
    title="Preu de 60 crèdits en primera matrícula, mitjana d'Espanya (euros de {precio_resumen[0]?.anio_base}; l'any és el del final del curs)"
/>

<p class="text-xs text-gray-500">Preu mitjà del crèdit en primera matrícula de les titulacions de cada comunitat (mitjana simple, sense ponderar per estudiants). Màster habilitant: el que dona accés a una professió regulada (advocacia, professorat de secundària, enginyeries...), amb un preu igual o proper al del grau. Sense la UNED, que té preu estatal.</p>

### Quants mesos de sou costa un grau

**Elaboració pròpia.** Preu dels 240 crèdits d'un grau en primera matrícula, en mesos de la base mitjana de cotització que tenen els titulats de grau de les universitats d'aquella comunitat quatre anys després d'acabar, el mateix any. El {esfuerzo_resumen[0]?.anio} un grau complet costava {formatNumber(esfuerzo_resumen[0]?.meses_ult, 1)} mesos d'aquesta base al conjunt d'Espanya ({formatNumber(esfuerzo_resumen[0]?.meses_ini, 1)} el {esfuerzo_resumen[0]?.anio_ini}), des de {formatNumber(esfuerzo_resumen[0]?.max_valor, 1)} mesos a {esfuerzo_resumen[0]?.max_nombre} fins a {formatNumber(esfuerzo_resumen[0]?.min_valor, 1)} a {esfuerzo_resumen[0]?.min_nombre}. No inclou l'allotjament ni la manutenció, que solen costar més que la matrícula. Mètode a [docs/elaboracion-propia/universidad.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/universidad.md).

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
        title="Mesos de base de cotització que costa un grau de 240 crèdits ({esfuerzo_ccaa[0]?.anio})"
    />
    <LineChart
        data={esfuerzo_es}
        x=anio
        y=meses_bcm_grado
        xFmt='####'
        yFmt='0.0'
        yAxisTitle="mesos"
        colorPalette={['#7c3aed']}
        title="Mesos de base de cotització que costa un grau, Espanya"
    />
</Grid>

## Beques

Beques generals del Ministeri (i del Govern Basc, que les gestiona a la seva comunitat) per a estudis universitaris. El {becas_resumen[0]?.curso} les van rebre {formatNumber(becas_resumen[0]?.beneficiarios, 0)} estudiants, {formatNumber(becas_resumen[0]?.becarios_por_100_matriculados, 0)} de cada 100 matriculats en grau i màster ({formatNumber(becas_resumen[0]?.por_100_ini, 0)} el {becas_resumen[0]?.curso_ini}). L'import mitjà va ser de {formatNumber(becas_resumen[0]?.importe_medio_eur_real, 0)} € per becari ({formatNumber(becas_resumen[0]?.medio_ini, 0)} € el {becas_resumen[0]?.curso_ini}, en euros de {becas_resumen[0]?.anio_base}) i la despesa total, {formatNumber(becas_resumen[0]?.importe_meur_real, 0)} milions. En grau tenia beca el {formatNumber(becas_resumen[0]?.becados_pct, 0)} % dels matriculats i el {formatNumber(becas_resumen[0]?.becados_nuevo_ingreso_pct, 0)} % dels que començaven.

<Grid cols=2>
    <LineChart
        data={becas_es}
        x=anio
        y=importe_medio_eur_real
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ per becari, reals"
        colorPalette={['#0f766e']}
        title="Import mitjà de la beca general (euros de {becas_resumen[0]?.anio_base}, any del final del curs)"
    />
    <LineChart
        data={becas_es}
        x=anio
        y=becarios_por_100_matriculados
        xFmt='####'
        yFmt='0'
        yAxisTitle="becaris per 100 matriculats"
        colorPalette={['#0f766e']}
        title="Becaris per cada 100 estudiants de grau i màster"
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
    title="Becaris de grau per cada 100 matriculats a les universitats de cada comunitat, curs {becas_ccaa[0]?.curso}"
/>

<p class="text-xs text-gray-500">Comunitat de la universitat, no del domicili de l'estudiant. La UNED només compta al total d'Espanya. Les beques pròpies de les comunitats i de les universitats no hi són incloses.</p>

## Quina ocupació dona cada carrera?

El Ministeri creua tots els titulats de grau amb la Seguretat Social. Dels que van acabar el {ins_ult[0]?.curso}, el {formatNumber(ins_ult[0]?.tasa_1, 0)} % estava afiliat a l'any i el {formatNumber(ins_ult[0]?.tasa_4, 0)} % als quatre anys. Als quatre anys, el {formatNumber(ins_ult[0]?.indef_4, 0)} % dels assalariats tenia contracte indefinit, el {formatNumber(ins_ult[0]?.grupo_4, 0)} % cotitzava en el grup de titulats universitaris i la base mitjana de cotització era de {formatNumber(ins_ult[0]?.bcm_4, 0)} € l'any ({formatNumber(ins_ult[0]?.bcm_1, 0)} € el primer any), en euros de {ins_ult[0]?.anio_base}.

### Rànquing per rendiment als quatre anys

**Elaboració pròpia.** El rendiment combina les dues xifres: base mitjana de cotització real per la taxa d'afiliació, és a dir, el que cotitza de mitjana cada titulat comptant com a zero els que no treballen. No és un sou (la base té un topall i un mínim, i no inclou els autònoms), però ordena les carreres per ocupació i sou alhora. Entre els {ranking_extremos[0]?.campos} camps amb dada, el primer és {ranking_extremos[0]?.primero} ({formatNumber(ranking_extremos[0]?.primero_valor, 0)} €) i l'últim, {ranking_extremos[0]?.ultimo} ({formatNumber(ranking_extremos[0]?.ultimo_valor, 0)} €).

<Grid cols=2>
    <BarChart
        data={ranking_ambitos}
        x=ambito
        y=rendimiento_eur_real
        swapXY=true
        sort=false
        yFmt='#,##0" €"'
        colorPalette={['#1d4ed8']}
        title="Rendiment per àmbit: base mitjana real × taxa d'afiliació, als 4 anys (egressats el {ins_ult[0]?.curso})"
    />
    <LineChart
        data={ranking_serie}
        x=anio_egreso
        y=rendimiento_eur_real
        series=ambito
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ reals per titulat"
        title="Rendiment als 4 anys per cohort d'egrés (any del final del curs)"
    />
</Grid>

Cerca la teva carrera (camp d'estudi de la classificació CINE-F 2013, que agrupa titulacions semblants; noms en castellà):

<DataTable data={ranking_campos} rows=15 search=true>
    <Column id=puesto title="Lloc" />
    <Column id=campo title="Camp d'estudi" />
    <Column id=ambito title="Àmbit" />
    <Column id=rendimiento_eur_real title="Rendiment (€)" fmt='#,##0' contentType=colorscale colorScale=positive />
    <Column id=tasa_1 title="Afiliats a l'any (%)" fmt='0.0' />
    <Column id=tasa_4 title="Afiliats als 4 anys (%)" fmt='0.0' />
    <Column id=bcm_1 title="Base mitjana a l'any (€)" fmt='#,##0' />
    <Column id=bcm_4 title="Base mitjana als 4 anys (€)" fmt='#,##0' />
    <Column id=indefinidos_pct title="Indefinits (%)" fmt='0.0' />
    <Column id=tiempo_completo_pct title="A temps complet (%)" fmt='0.0' />
    <Column id=grupo_titulados_pct title="En grup de titulats (%)" fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Egressats de grau de totes les universitats. Taxa d'afiliació: titulats donats d'alta a la Seguretat Social (per compte d'altri, propi o altres règims). Base mitjana, contractes, jornada i grup: només afiliats per compte d'altri, per això les professions amb molts autònoms (fisioteràpia, odontologia, arquitectura) surten pitjor del que són, i les de funcionaris amb mutualitat pròpia (MUFACE) poden faltar. Euros reals amb l'IPC de l'any del mesurament. Els camps amb pocs titulats poden variar molt d'un any a l'altre.</p>

Per tipus d'universitat, als quatre anys estava afiliat el {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Pública')[0]?.tasa_afiliacion_pct, 0)} % dels titulats de les públiques i el {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Privada')[0]?.tasa_afiliacion_pct, 0)} % dels de les privades, amb bases mitjanes de {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Pública')[0]?.bcm_eur_real, 0)} € i {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Privada')[0]?.bcm_eur_real, 0)} €. Per sexe, la base mitjana de les titulades era de {formatNumber(ins_sexo.filter(d => d.sexo === 'Mujeres')[0]?.bcm_eur_real, 0)} € i la dels titulats, de {formatNumber(ins_sexo.filter(d => d.sexo === 'Hombres')[0]?.bcm_eur_real, 0)} €.

## Quants abandonen?

Dels que van començar un grau el {abandono_ult[0]?.curso_1}, el {formatNumber(abandono_ult[0]?.abandono_1, 1)} % el va deixar el primer any (alguns per començar-ne un altre). A la cohort del {abandono_ult[0]?.curso_g}, l'abandonament total de l'estudi va ser del {formatNumber(abandono_ult[0]?.abandono_g, 1)} %. Als graus de quatre anys es va graduar a temps o amb un any més el {formatNumber(abandono_ult[0]?.graduacion_4, 0)} % de la cohort del {abandono_ult[0]?.curso_grad}, i els que van acabar el {abandono_ult[0]?.curso_dur} van trigar de mitjana {formatNumber(abandono_ult[0]?.duracion_4, 1)} anys.

<Grid cols=2>
    <LineChart
        data={abandono_serie}
        x=anio
        y=valor
        series=indicador
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% de la cohort"
        colorPalette={['#b91c1c', '#f59e0b', '#0f766e']}
        title="Abandonament i graduació per curs d'ingrés (any del final del curs)"
    />
    <BarChart
        data={abandono_ambitos}
        x=ambito
        y=abandono
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#b91c1c']}
        title="Abandonament de l'estudi el primer any per àmbit (ingrés el {abandono_ambitos[0]?.curso})"
    />
</Grid>

## Com es financen les universitats públiques

El {ingresos_resumen[0]?.anio} les universitats públiques van ingressar {formatNumber(ingresos_resumen[0]?.total, 0)} € per estudiant matriculat (euros de {ingresos_resumen[0]?.anio_base}). Les matrícules (preus públics) van pagar el {formatNumber(ingresos_resumen[0]?.precios_pct, 0)} % dels ingressos, davant del {formatNumber(ingresos_resumen[0]?.precios_pct_ini, 0)} % el {ingresos_resumen[0]?.anio_ini}; gairebé tota la resta són transferències de les comunitats autònomes.

<Grid cols=2>
    <BarChart
        data={ingresos_serie}
        x=anio
        y=eur
        series=fuente
        type=stacked
        yFmt='#,##0" €"'
        seriesColors={{'Transferencias de la comunidad autónoma': '#1d4ed8', 'Precios públicos (matrículas)': '#7c3aed', 'Transferencias del Estado': '#f59e0b', 'Otros ingresos': '#94a3b8'}}
        title="Ingressos de les universitats públiques per estudiant (euros de {ingresos_resumen[0]?.anio_base})"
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
        title="Ingressos per estudiant de les universitats públiques de cada comunitat ({ingresos_ccaa[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Drets reconeguts nets de tots els capítols (incloses les transferències de capital per a inversions i els passius financers), dividits entre els matriculats en grau, màster i doctorat de les universitats públiques de la comunitat el curs que acaba aquell any. Les transferències de la comunitat inclouen les corrents i les de capital. Sèries en castellà: transferències de la comunitat, preus públics (matrícules), transferències de l'Estat, altres ingressos. Sense la UNED.</p>

Per comparar amb Europa, Eurostat mesura la despesa en centres d'educació superior (universitats i FP superior, públiques i privades) per estudiant a temps complet:

<Grid cols=2>
    <BarChart
        data={eu_gasto}
        x=pais
        y=pps
        swapXY=true
        sort=false
        yFmt='#,##0'
        colorPalette={['#1d4ed8']}
        title="Despesa per estudiant d'educació superior el {eu_gasto[0]?.anio}, en estàndard de poder adquisitiu"
    />
    <LineChart
        data={eu_gasto_es}
        x=anio
        y=valor_real
        series=pais
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ reals per estudiant"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8'}}
        title="Despesa per estudiant d'educació superior, euros constants (IPCH de cada país)"
    />
</Grid>

### Professorat

El {pdi_resumen.slice(-1)[0]?.curso} les universitats públiques tenien {formatNumber(pdi_resumen.slice(-1)[0]?.total, 0)} professors i investigadors als seus centres propis. El {formatNumber(pdi_resumen.slice(-1)[0]?.mayores_60, 0)} % tenia 60 anys o més ({formatNumber(pdi_resumen[0]?.mayores_60, 0)} % el {pdi_resumen[0]?.curso}) i el {formatNumber(pdi_resumen.slice(-1)[0]?.menores_40, 0)} % menys de 40. El {formatNumber(pdi_resumen.slice(-1)[0]?.asociados, 0)} % eren professors associats: professionals contractats a temps parcial que compaginen la docència amb una altra feina. Les dones eren el {formatNumber(pdi_resumen.slice(-1)[0]?.catedraticas, 0)} % dels catedràtics d'universitat.

<Grid cols=2>
    <BarChart
        data={pdi_edad}
        x=anio
        y=personas
        series=grupo_edad
        type=stacked100
        sort=false
        colorPalette={['#bfdbfe', '#93c5fd', '#60a5fa', '#3b82f6', '#1d4ed8', '#1e3a8a', '#0f172a']}
        title="Professorat de les universitats públiques per edat, % del total"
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
        title="Professorat per categoria (funcionaris, contractats, emèrits), curs {pdi_resumen.slice(-1)[0]?.curso}"
    />
</Grid>

## Espanya davant d'Europa

Espanya té més joves amb estudis superiors que la mitjana de la UE ({formatNumber(eu_ult.filter(d => d.indicador === 'titulados_25_34')[0]?.es, 1)} % dels de 25 a 34 anys, davant del {formatNumber(eu_ult.filter(d => d.indicador === 'titulados_25_34')[0]?.ue, 1)} %), però també més titulats en feines que no demanen aquest nivell: el {formatNumber(eu_ult.filter(d => d.indicador === 'sobrecualificacion_25_34')[0]?.es, 1)} % dels titulats superiors ocupats de 25 a 34 anys, davant del {formatNumber(eu_ult.filter(d => d.indicador === 'sobrecualificacion_25_34')[0]?.ue, 1)} % de la UE. La taxa d'ocupació dels titulats recents va ser del {formatNumber(eu_ult.filter(d => d.indicador === 'empleo_recientes')[0]?.es, 1)} % ({formatNumber(eu_ult.filter(d => d.indicador === 'empleo_recientes')[0]?.ue, 1)} % a la UE). Aquestes xifres d'Eurostat inclouen la FP de grau superior.

<Grid cols=2>
    <LineChart
        data={eu_titulados}
        x=anio
        y=valor
        series=pais
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% dels de 25-34 anys"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1d4ed8', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#7c3aed'}}
        title="Població de 25 a 34 anys amb estudis superiors"
    />
    <LineChart
        data={eu_sobrecual}
        x=anio
        y=valor
        series=pais
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="% dels titulats ocupats"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1d4ed8', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#7c3aed'}}
        title="Sobrequalificació: titulats de 25-34 anys en feines que no demanen estudis superiors"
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
    title="Espanya i els països de referència, últim any"
/>

## Estudiants estrangers i Erasmus

El {intern_ult[0]?.anio_ext - 1}-{intern_ult[0]?.anio_ext} estudiaven a Espanya {formatNumber(intern_ult[0]?.extranjeros, 0)} universitaris estrangers, el {formatNumber(intern_ult[0]?.extranjeros_pct, 1)} % dels matriculats ({formatNumber(intern_ult[0]?.extranjeros_pct_2016, 1)} % el 2015-16). Amb programes de mobilitat com Erasmus van arribar {formatNumber(intern_ult[0]?.entrantes, 0)} estudiants i en van sortir {formatNumber(intern_ult[0]?.salientes, 0)} el {intern_ult[0]?.anio_mov - 1}-{intern_ult[0]?.anio_mov}.

<Grid cols=2>
    <LineChart
        data={intern_serie}
        x=anio
        y=pct_matriculados
        series=indicador
        xFmt='####'
        yFmt='0.0"%"'
        yAxisTitle="% dels matriculats"
        colorPalette={['#0f766e', '#1d4ed8', '#f59e0b']}
        title="Estrangers i estudiants de mobilitat, % dels matriculats"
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
        title="Estrangers matriculats per zona de nacionalitat, curs {intern_ult[0]?.anio_ext - 1}-{intern_ult[0]?.anio_ext}"
    />
</Grid>

Més sobre els joves i la feina a [Joves](/ca/sociedad/jovenes) i sobre els sous a [Salaris](/ca/economia/salarios).

## Fonts i notes

- **[Ministeri de Ciència, Innovació i Universitats – Estadística d'Estudiants Universitaris (SIIU)](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Estudiantes.html)**: matriculats i egressats per comunitat, nivell, tipus d'universitat, sexe i branca des del 1985-86, i per camp d'estudi. L'any dels gràfics és el del final del curs. No hi ha dades de Ceuta i Melilla (els seus campus són de la Universitat de Granada); la UNED i la UIMP només compten al total d'Espanya.
- **[Estadística de Preus Públics Universitaris](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Precios.html)**: preu mitjà del crèdit en primera matrícula per comunitat i branca, del 2014-15 al 2024-25.
- **[Estadística de Beques](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Becas.html)**: beques generals de l'Administració General de l'Estat i del País Basc, del 2015-16 al 2023-24.
- **[Estadística d'afiliació a la Seguretat Social dels egressats universitaris](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Afiliacion.html)**: taxa d'afiliació, base mitjana de cotització, tipus de contracte, jornada i grup de cotització dels titulats de grau 1 i 4 anys després d'egressar.
- **[Indicadors de rendiment](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Rendimiento.html)**, **[Personal de les universitats](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Personal.html)**, **[Finançament i despesa de les universitats públiques](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Financiacion.html)** (2012-2023) i **[Internacionalització](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Internacionalizacion.html)**.
- **Eurostat**: [edat_lfse_03](https://ec.europa.eu/eurostat/databrowser/view/edat_lfse_03/default/table) (nivell d'estudis de 25-34 anys), [edat_lfse_24](https://ec.europa.eu/eurostat/databrowser/view/edat_lfse_24/default/table) (ocupació dels titulats recents), [lfsa_eoqgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eoqgan/default/table) (sobrequalificació), [educ_uoe_fine09](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_fine09/default/table) (despesa per estudiant) i [demo_r_d2jan](https://ec.europa.eu/eurostat/databrowser/view/demo_r_d2jan/default/table) (població de 18 a 24 anys per comunitat).
- Euros descomptada la inflació amb l'IPC general de l'INE (base {precio_resumen[0]?.anio_base}); els d'altres països, amb l'IPCH de cada país. **Elaboració pròpia**: el rànquing de rendiment per carrera i els mesos de base de cotització que costa un grau ([mètode](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/universidad.md)).
