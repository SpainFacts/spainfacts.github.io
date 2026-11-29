---
title: Unibertsitatea
description: "Unibertsitateko ikasleak 1985etik, zer ikasten den, matrikularen prezioa erkidegoka inflazioa kenduta, bekak, karrera bakoitzaren enplegua eta kotizazio-oinarria, uztea, unibertsitate publikoen finantzaketa eta irakasleak, eta Espainia Europarekin alderatuta."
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
    e.cod, e.nombre AS comunidad, '/eu' || t.ruta AS ruta, e.anio, e.curso,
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
    p.cod, p.nombre AS comunidad, '/eu' || t.ruta AS ruta, p.curso, p.anio,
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
SELECT b.cod, b.nombre AS comunidad, '/eu' || t.ruta AS ruta, b.curso, b.becarios_por_100_matriculados, b.importe_medio_eur_real, b.beneficiarios, b.becados_pct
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

# 🎓 Unibertsitatea

Nork ikasten duen Espainiako unibertsitatean, zer ikasten duen, zenbat balio duen matrikulak erkidego bakoitzean, zenbat ikaslek duten beka, zer enplegu eta soldata lortzen duten karrera bakoitzeko tituludunek, zenbatek uzten duten eta nola finantzatzen diren unibertsitate publikoak, Europarekin alderatuta. Euroak **inflazioa kenduta** daude, {precio_resumen[0]?.anio_base}ko eurotan. Gainerako irakaskuntza [Hezkuntza](/eu/sociedad/educacion) orrian dago, eta unibertsitate pribatuak, [Publikoa eta pribatua](/eu/sociedad/publico-privado) orrian.

<Grid cols=4>
    <KpiCard
        title="Matrikulatutako ikasleak"
        value={est_resumen[0]?.matriculados}
        formattedValue="{formatNumber(est_resumen[0]?.matriculados / 1e6, 2)} milioi"
        period="{est_resumen[0]?.curso} ikasturtea · gradua, masterra eta doktoretza · {formatNumber(est_resumen[0]?.por_1000_jov, 0)} 18-24 urteko 1.000 gazteko ({est_resumen[0]?.anio_jov})"
        source="Unibertsitate Ministerioa (SIIU)"
        sparklineData={est_es.map(d => ({...d, y: d.matriculados}))}
    />
    <KpiCard
        title="Graduko ikasturte baten matrikula"
        value={precio_resumen[0]?.curso_60_eur_real}
        formattedValue="{formatNumber(precio_resumen[0]?.curso_60_eur_real, 0)} €"
        period="{precio_resumen[0]?.curso} ikasturtea, 60 kreditu lehen matrikulan, Espainiako batez bestekoa · % {formatNumber(precio_resumen[0]?.var_real, 0)} erreala {precio_resumen[0]?.curso_ini}tik"
        direction="positive-down"
        source="Unibertsitate Ministerioa (SIIU)"
        sparklineData={precio_grado_es.map(d => ({...d, y: d.curso_60_eur_real}))}
    />
    <KpiCard
        title="Afiliatutako tituludunak 4 urtera"
        value={ins_ult[0]?.tasa_4}
        formattedValue="% {formatNumber(ins_ult[0]?.tasa_4, 1)}"
        period="{ins_ult[0]?.curso} ikasturtean graduatuak, {ins_ult[0]?.anio_medicion}an neurtuta · kotizazio-oinarri ertaina: {formatNumber(ins_ult[0]?.bcm_4, 0)} € urtean"
        direction="positive-up"
        source="Unibertsitate Ministerioa (SIIU)"
        sparklineData={ins_serie.map(d => ({...d, y: d.tasa_afiliacion_pct}))}
    />
    <KpiCard
        title="Goi-mailako ikasketak dituzten 25-34 urteko gazteak"
        value={eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.valor}
        formattedValue="% {formatNumber(eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.valor, 1)}"
        period="{eu_titulados.filter(d => d.pais === 'España').slice(-1)[0]?.anio} · unibertsitatea eta goi-mailako LH · EB-27: % {formatNumber(eu_titulados.filter(d => d.pais === 'UE-27').slice(-1)[0]?.valor, 1)}"
        direction="positive-up"
        source="Eurostat"
        sparklineData={eu_titulados.filter(d => d.pais === 'España').map(d => ({...d, y: d.valor}))}
    />
</Grid>

## Zenbatek ikasten dute unibertsitatean?

{est_resumen[0]?.curso} ikasturtean {formatNumber(est_resumen[0]?.matriculados, 0)} ikasle zeuden matrikulatuta gradu, master eta doktoretzetan; 1985-86an, berriz, {formatNumber(est_resumen[0]?.matric_1986, 0)}. 18 eta 24 urte bitarteko 1.000 gazteko {formatNumber(est_resumen[0]?.por_1000_jov, 0)} unibertsitario zeuden {est_resumen[0]?.anio_jov}an, eta {formatNumber(est_resumen[0]?.por_1000_jov_2000, 0)} 2000an: gazteen kopurua ikasleena baino gehiago jaitsi da. Boloniaz geroztik (2009-10) graduak lizentziaturak eta diplomaturak ordezkatu zituen, eta masterra da gehien hazten ari den maila.

<BarChart
    data={niveles}
    x=anio
    y=matriculados
    series=nivel_academico
    type=stacked
    yFmt='#,##0'
    yAxisTitle="matrikulatuak"
    seriesColors={{'Licenciaturas y diplomaturas': '#94a3b8', 'Grado': '#1d4ed8', 'Máster': '#0f766e', 'Doctorado': '#f59e0b'}}
    title="Matrikulatutako ikasleak mailaka, 1985-86tik {est_resumen[0]?.curso}ra (ikasturtea amaitzen den urtea)"
/>

<Grid cols=2>
    <LineChart
        data={est_es.filter(d => d.matriculados_por_1000_jovenes != null)}
        x=anio
        y=matriculados_por_1000_jovenes
        xFmt='####'
        yFmt='#,##0'
        yAxisTitle="18-24 urteko 1.000 gazteko"
        colorPalette={['#1d4ed8']}
        title="Unibertsitarioak 18 eta 24 urte bitarteko 1.000 gazteko"
    />
    <LineChart
        data={privada_series}
        x=anio
        y=privada
        series=nivel_academico
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="matrikulatuen %"
        seriesColors={{'Grado': '#1d4ed8', 'Máster': '#0f766e', 'Doctorado': '#f59e0b'}}
        title="Unibertsitate pribatuen pisua, matrikulatuen %"
    />
</Grid>

Unibertsitate pribatuek graduko ikasleen % {formatNumber(privada_ult[0]?.grado, 0)} eta masterreko ikasleen % {formatNumber(privada_ult[0]?.master, 0)} zituzten {privada_ult[0]?.anio}an (% {formatNumber(privada_ult[0]?.master_2010, 0)} 2010ean). Emakumeak matrikulatuen % {formatNumber(mujeres_serie.slice(-1)[0]?.mujeres, 0)} dira.

### Erkidegoka

Erkidego bakoitzeko **unibertsitate publikoetako** ikasleak, bertan bizi diren 18 eta 24 urte bitarteko 1.000 gazteko (Espainia: {formatNumber(ccaa_jovenes_es[0]?.valor, 0)}). Publikoak bakarrik erabiltzen dira, urrutiko unibertsitate pribatuek Espainia osoko ikasleak matrikulatzen baitituzte egoitza duten erkidegoan (Errioxa, Katalunia, Madril). Publikoena ere ez da eskolatze-tasa bat: Madrilek eta Gaztela eta Leonek beste erkidego batzuetako ikasleak hartzen dituzte, eta UNED ez dago inongo erkidegotan.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Unibertsitate Ministerioa, Eurostat"
    title="Unibertsitate publikoetako ikasleak 18-24 urteko 1.000 gazteko, {ccaa_jovenes[0]?.curso} ikasturtea"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'matriculados_por_1000_jovenes', title: '18-24 urteko 1.000 gazteko', fmt: 'num0'},
        {id: 'matriculados', title: 'Publikoetan matrikulatuak', fmt: 'num0'},
        {id: 'poblacion_18_24', title: '18-24 urteko gazteak', fmt: 'num0'}
    ]}
/>

## Zer ikasten da?

Graduko ikasleen banaketa (eta lehengo lizentziatura eta diplomaturena) CINE-F 2013 nazioarteko sailkapenaren ikasketa-eremuen arabera. Zientzia, informatika eta ingeniaritza karrerek (STEM) ikasleen % {formatNumber(stem_hitos[0]?.stem_ult, 0)} biltzen dute gaur; gehienez % {formatNumber(stem_hitos[0]?.stem_max, 0)} izan zen, {stem_hitos[0]?.anio_max}an.

<Grid cols=2>
    <BarChart
        data={ambitos_ult}
        x=ambito
        y=cuota
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#1d4ed8']}
        title="Graduko ikasleak eremuka, guztizkoaren % ({ambitos_ult[0]?.anio})"
    />
    <BarChart
        data={ambitos_mujeres}
        x=ambito
        y=mujeres
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#be185d']}
        title="Emakumeak, eremu bakoitzeko ikasleen %"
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
        yAxisTitle="graduko ikasleen %"
        colorPalette={['#1d4ed8', '#f59e0b', '#0f766e', '#be185d']}
        title="Eremu handien pisua 1985-86tik"
    />
    <LineChart
        data={informatica}
        x=anio
        y=mujeres_informatica
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="emakumeen %"
        colorPalette={['#be185d']}
        title="Emakumeak informatikako ikasleen artean"
    />
</Grid>

## Zenbat balio du matrikulak?

Erkidegoek urtero finkatzen dute unibertsitate publikoetako kredituaren prezioa, Estatuak ezarritako tarte baten barruan. Graduko ikasturte oso batek (60 kreditu lehen matrikulan) {formatNumber(precio_resumen[0]?.curso_60_eur_real, 0)} € balio zuen batez beste {precio_resumen[0]?.curso} ikasturtean, {precio_resumen[0]?.curso_ini}ean baino % {formatNumber(Math.abs(precio_resumen[0]?.var_real), 0)} {#if precio_resumen[0]?.var_real < 0}gutxiago{:else}gehiago{/if}, inflazioa kenduta. Garestiena {precio_extremos[0]?.max_nombre} da ({formatNumber(precio_extremos[0]?.max_valor, 0)} €) eta merkeena, {precio_extremos[0]?.min_nombre} ({formatNumber(precio_extremos[0]?.min_valor, 0)} €). Erkidego batzuek, Andaluziak adibidez, gainditutako kredituak ere hobaritzen dituzte; estatistika honek hobari horiek gabeko prezioa jasotzen du.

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
        title="Graduko 60 kredituren prezioa erkidegoka, {precio_ccaa[0]?.curso} ikasturtea ({precio_resumen[0]?.anio_base}ko eurotan)"
    />
    <LineChart
        data={precio_ccaa_serie}
        x=anio
        y=curso_60_eur_real
        series=comunidad
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ ikasturteko, errealak"
        echartsOptions={{ eventos: { gobiernos: false } }}
        title="Graduko ikasturte baten prezioa ikasle gehien dituzten erkidegoetan ({precio_resumen[0]?.anio_base}ko eurotan)"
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
    title="Lehen matrikulako 60 kredituren prezioa, Espainiako batez bestekoa ({precio_resumen[0]?.anio_base}ko eurotan; urtea ikasturtea amaitzen dena da)"
/>

<p class="text-xs text-gray-500">Erkidego bakoitzeko titulazioen lehen matrikulako kredituaren batez besteko prezioa (batez besteko soila, ikasleen arabera haztatu gabe). Master gaitzailea: lanbide arautu batera sartzeko bidea ematen duena (abokatutza, bigarren hezkuntzako irakasletza, ingeniaritzak...), graduaren berdina edo antzekoa den prezioarekin. UNED gabe, estatu-prezioa baitu.</p>

### Zenbat hilabeteko soldata balio du gradu batek

**Norberak landua.** Gradu baten 240 krediturena lehen matrikulan, erkidego horretako unibertsitateetako graduko tituludunek amaitu eta lau urtera duten kotizazio-oinarri ertainaren hilabetetan, urte berean. {esfuerzo_resumen[0]?.anio}an gradu oso batek oinarri horren {formatNumber(esfuerzo_resumen[0]?.meses_ult, 1)} hilabete balio zuen Espainia osoan ({formatNumber(esfuerzo_resumen[0]?.meses_ini, 1)} {esfuerzo_resumen[0]?.anio_ini}an), {esfuerzo_resumen[0]?.max_nombre}ko {formatNumber(esfuerzo_resumen[0]?.max_valor, 1)} hilabeteetatik {esfuerzo_resumen[0]?.min_nombre}ko {formatNumber(esfuerzo_resumen[0]?.min_valor, 1)} hilabeteetara. Ez ditu barne hartzen ostatua eta mantenua, matrikula baino garestiagoak izan ohi direnak. Metodoa: [docs/elaboracion-propia/universidad.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/universidad.md).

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
        title="240 krediturako gradu batek balio dituen kotizazio-oinarriaren hilabeteak ({esfuerzo_ccaa[0]?.anio})"
    />
    <LineChart
        data={esfuerzo_es}
        x=anio
        y=meses_bcm_grado
        xFmt='####'
        yFmt='0.0'
        yAxisTitle="hilabete"
        colorPalette={['#7c3aed']}
        title="Gradu batek balio dituen kotizazio-oinarriaren hilabeteak, Espainia"
    />
</Grid>

## Bekak

Ministerioaren beka orokorrak (eta Eusko Jaurlaritzarenak, bere erkidegoan kudeatzen baititu) unibertsitate-ikasketetarako. {becas_resumen[0]?.curso} ikasturtean {formatNumber(becas_resumen[0]?.beneficiarios, 0)} ikaslek jaso zituzten, gradu eta masterreko 100 matrikulatutik {formatNumber(becas_resumen[0]?.becarios_por_100_matriculados, 0)}ek ({formatNumber(becas_resumen[0]?.por_100_ini, 0)} {becas_resumen[0]?.curso_ini}ean). Batez besteko zenbatekoa {formatNumber(becas_resumen[0]?.importe_medio_eur_real, 0)} € izan zen bekadun bakoitzeko ({formatNumber(becas_resumen[0]?.medio_ini, 0)} € {becas_resumen[0]?.curso_ini}ean, {becas_resumen[0]?.anio_base}ko eurotan) eta gastu osoa, {formatNumber(becas_resumen[0]?.importe_meur_real, 0)} milioi. Graduan matrikulatuen % {formatNumber(becas_resumen[0]?.becados_pct, 0)}k eta hasi berrien % {formatNumber(becas_resumen[0]?.becados_nuevo_ingreso_pct, 0)}k zuten beka.

<Grid cols=2>
    <LineChart
        data={becas_es}
        x=anio
        y=importe_medio_eur_real
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ bekaduneko, errealak"
        colorPalette={['#0f766e']}
        title="Beka orokorraren batez besteko zenbatekoa ({becas_resumen[0]?.anio_base}ko eurotan, ikasturtea amaitzen den urtea)"
    />
    <LineChart
        data={becas_es}
        x=anio
        y=becarios_por_100_matriculados
        xFmt='####'
        yFmt='0'
        yAxisTitle="bekadunak 100 matrikulatuko"
        colorPalette={['#0f766e']}
        title="Bekadunak gradu eta masterreko 100 ikasleko"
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
    title="Graduko bekadunak erkidego bakoitzeko unibertsitateetako 100 matrikulatuko, {becas_ccaa[0]?.curso} ikasturtea"
/>

<p class="text-xs text-gray-500">Unibertsitatearen erkidegoa, ez ikaslearen bizilekuarena. UNED Espainiako guztizkoan bakarrik zenbatzen da. Ez dira sartzen erkidegoen eta unibertsitateen beka propioak.</p>

## Zer enplegu ematen du karrera bakoitzak?

Ministerioak graduko tituludun guztiak gurutzatzen ditu Gizarte Segurantzarekin. {ins_ult[0]?.curso} ikasturtean amaitu zutenetatik, % {formatNumber(ins_ult[0]?.tasa_1, 0)} afiliatuta zegoen urtebetera eta % {formatNumber(ins_ult[0]?.tasa_4, 0)} lau urtera. Lau urtera, soldatapekoen % {formatNumber(ins_ult[0]?.indef_4, 0)}k kontratu mugagabea zuen, % {formatNumber(ins_ult[0]?.grupo_4, 0)}k unibertsitateko tituludunen taldean kotizatzen zuen eta kotizazio-oinarri ertaina {formatNumber(ins_ult[0]?.bcm_4, 0)} € zen urtean ({formatNumber(ins_ult[0]?.bcm_1, 0)} € lehen urtean), {ins_ult[0]?.anio_base}ko eurotan.

### Sailkapena lau urterako errendimenduaren arabera

**Norberak landua.** Errendimenduak bi zifrak konbinatzen ditu: kotizazio-oinarri ertain erreala bider afiliazio-tasa, hau da, tituludun bakoitzak batez beste kotizatzen duena, lanik egiten ez dutenak zerotzat hartuta. Ez da soldata bat (oinarriak goi-muga eta gutxienekoa ditu, eta ez ditu autonomoak barne hartzen), baina karrerak enpleguaren eta soldataren arabera ordenatzen ditu aldi berean. Datua duten {ranking_extremos[0]?.campos} eremuen artean, lehena {ranking_extremos[0]?.primero} da ({formatNumber(ranking_extremos[0]?.primero_valor, 0)} €) eta azkena, {ranking_extremos[0]?.ultimo} ({formatNumber(ranking_extremos[0]?.ultimo_valor, 0)} €).

<Grid cols=2>
    <BarChart
        data={ranking_ambitos}
        x=ambito
        y=rendimiento_eur_real
        swapXY=true
        sort=false
        yFmt='#,##0" €"'
        colorPalette={['#1d4ed8']}
        title="Errendimendua eremuka: oinarri ertain erreala × afiliazio-tasa, 4 urtera ({ins_ult[0]?.curso}ean graduatuak)"
    />
    <LineChart
        data={ranking_serie}
        x=anio_egreso
        y=rendimiento_eur_real
        series=ambito
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ erreal tituludun bakoitzeko"
        title="4 urterako errendimendua graduazio-kohorteka (ikasturtea amaitzen den urtea)"
    />
</Grid>

Bilatu zure karrera (CINE-F 2013 sailkapeneko ikasketa-eremua, antzeko titulazioak biltzen dituena; izenak gaztelaniaz):

<DataTable data={ranking_campos} rows=15 search=true>
    <Column id=puesto title="Postua" />
    <Column id=campo title="Ikasketa-eremua" />
    <Column id=ambito title="Arloa" />
    <Column id=rendimiento_eur_real title="Errendimendua (€)" fmt='#,##0' contentType=colorscale colorScale=positive />
    <Column id=tasa_1 title="Afiliatuak urtebetera (%)" fmt='0.0' />
    <Column id=tasa_4 title="Afiliatuak 4 urtera (%)" fmt='0.0' />
    <Column id=bcm_1 title="Oinarri ertaina urtebetera (€)" fmt='#,##0' />
    <Column id=bcm_4 title="Oinarri ertaina 4 urtera (€)" fmt='#,##0' />
    <Column id=indefinidos_pct title="Mugagabeak (%)" fmt='0.0' />
    <Column id=tiempo_completo_pct title="Lanaldi osoan (%)" fmt='0.0' />
    <Column id=grupo_titulados_pct title="Tituludunen taldean (%)" fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Unibertsitate guztietako graduko tituludunak. Afiliazio-tasa: Gizarte Segurantzan alta emanda dauden tituludunak (besteren kontura, norbere kontura edo beste erregimen batzuetan). Oinarri ertaina, kontratuak, lanaldia eta taldea: besteren konturako afiliatuak bakarrik; horregatik, autonomo asko dituzten lanbideak (fisioterapia, odontologia, arkitektura) diren baino okerrago ateratzen dira, eta mutualitate propioa duten funtzionarioenak (MUFACE) falta daitezke. Euro errealak neurketa-urteko KPIarekin. Tituludun gutxi dituzten eremuak asko alda daitezke urte batetik bestera.</p>

Unibertsitate motaren arabera, lau urtera publikoetako tituludunen % {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Pública')[0]?.tasa_afiliacion_pct, 0)} eta pribatuetakoen % {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Privada')[0]?.tasa_afiliacion_pct, 0)} zeuden afiliatuta, {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Pública')[0]?.bcm_eur_real, 0)} € eta {formatNumber(ins_tipo.filter(d => d.tipo_universidad === 'Privada')[0]?.bcm_eur_real, 0)} €-ko oinarri ertainekin. Sexuaren arabera, emakume tituludunen oinarri ertaina {formatNumber(ins_sexo.filter(d => d.sexo === 'Mujeres')[0]?.bcm_eur_real, 0)} € zen eta gizonena, {formatNumber(ins_sexo.filter(d => d.sexo === 'Hombres')[0]?.bcm_eur_real, 0)} €.

## Zenbatek uzten dute?

{abandono_ult[0]?.curso_1} ikasturtean gradu bat hasi zutenetatik, % {formatNumber(abandono_ult[0]?.abandono_1, 1)}k lehen urtean utzi zuen (batzuek beste bat hasteko). {abandono_ult[0]?.curso_g} kohortean, ikasketen guztizko uztea % {formatNumber(abandono_ult[0]?.abandono_g, 1)} izan zen. Lau urteko graduetan, {abandono_ult[0]?.curso_grad} kohortearen % {formatNumber(abandono_ult[0]?.graduacion_4, 0)} graduatu zen garaiz edo urte bat gehiagorekin, eta {abandono_ult[0]?.curso_dur} ikasturtean amaitu zutenek batez beste {formatNumber(abandono_ult[0]?.duracion_4, 1)} urte behar izan zituzten.

<Grid cols=2>
    <LineChart
        data={abandono_serie}
        x=anio
        y=valor
        series=indicador
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="kohortearen %"
        colorPalette={['#b91c1c', '#f59e0b', '#0f766e']}
        title="Uztea eta graduazioa sarrera-ikasturteka (ikasturtea amaitzen den urtea)"
    />
    <BarChart
        data={abandono_ambitos}
        x=ambito
        y=abandono
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#b91c1c']}
        title="Ikasketak lehen urtean uztea eremuka ({abandono_ambitos[0]?.curso}ean sartuak)"
    />
</Grid>

## Nola finantzatzen diren unibertsitate publikoak

{ingresos_resumen[0]?.anio}an unibertsitate publikoek {formatNumber(ingresos_resumen[0]?.total, 0)} € jaso zituzten matrikulatutako ikasle bakoitzeko ({ingresos_resumen[0]?.anio_base}ko eurotan). Matrikulek (prezio publikoek) diru-sarreren % {formatNumber(ingresos_resumen[0]?.precios_pct, 0)} ordaindu zuten, {ingresos_resumen[0]?.anio_ini}an % {formatNumber(ingresos_resumen[0]?.precios_pct_ini, 0)}; gainerako ia guztia autonomia-erkidegoen transferentziak dira.

<Grid cols=2>
    <BarChart
        data={ingresos_serie}
        x=anio
        y=eur
        series=fuente
        type=stacked
        yFmt='#,##0" €"'
        seriesColors={{'Transferencias de la comunidad autónoma': '#1d4ed8', 'Precios públicos (matrículas)': '#7c3aed', 'Transferencias del Estado': '#f59e0b', 'Otros ingresos': '#94a3b8'}}
        title="Unibertsitate publikoen diru-sarrerak ikasleko ({ingresos_resumen[0]?.anio_base}ko eurotan)"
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
        title="Erkidego bakoitzeko unibertsitate publikoen diru-sarrerak ikasleko ({ingresos_ccaa[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Kapitulu guztietako eskubide aitortu garbiak (inbertsioetarako kapital-transferentziak eta finantza-pasiboak barne), erkidegoko unibertsitate publikoetan urte horretan amaitzen den ikasturtean gradu, master eta doktoretzan matrikulatuen artean zatituta. Erkidegoaren transferentziek korronteak eta kapitalekoak barne hartzen dituzte. Serieak gaztelaniaz: erkidegoaren transferentziak, prezio publikoak (matrikulak), Estatuaren transferentziak, beste diru-sarrera batzuk. UNED gabe.</p>

Europarekin alderatzeko, Eurostatek goi-mailako hezkuntza-zentroetako gastua neurtzen du (unibertsitateak eta goi-mailako LH, publikoak eta pribatuak) lanaldi osoko ikasleko:

<Grid cols=2>
    <BarChart
        data={eu_gasto}
        x=pais
        y=pps
        swapXY=true
        sort=false
        yFmt='#,##0'
        colorPalette={['#1d4ed8']}
        title="Gastua goi-mailako hezkuntzako ikasleko {eu_gasto[0]?.anio}an, erosteko ahalmenaren estandarrean"
    />
    <LineChart
        data={eu_gasto_es}
        x=anio
        y=valor_real
        series=pais
        xFmt='####'
        yFmt='#,##0" €"'
        yAxisTitle="€ erreal ikasleko"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8'}}
        title="Gastua goi-mailako hezkuntzako ikasleko, euro konstanteak (herrialde bakoitzeko KPIH)"
    />
</Grid>

### Irakasleak

{pdi_resumen.slice(-1)[0]?.curso} ikasturtean unibertsitate publikoek {formatNumber(pdi_resumen.slice(-1)[0]?.total, 0)} irakasle eta ikertzaile zituzten beren zentroetan. % {formatNumber(pdi_resumen.slice(-1)[0]?.mayores_60, 0)}k 60 urte edo gehiago zituen (% {formatNumber(pdi_resumen[0]?.mayores_60, 0)} {pdi_resumen[0]?.curso}ean) eta % {formatNumber(pdi_resumen.slice(-1)[0]?.menores_40, 0)}k 40 baino gutxiago. % {formatNumber(pdi_resumen.slice(-1)[0]?.asociados, 0)} irakasle elkartuak ziren: lanaldi partzialean kontratatutako profesionalak, irakaskuntza beste lan batekin uztartzen dutenak. Emakumeak unibertsitateko katedradunen % {formatNumber(pdi_resumen.slice(-1)[0]?.catedraticas, 0)} ziren.

<Grid cols=2>
    <BarChart
        data={pdi_edad}
        x=anio
        y=personas
        series=grupo_edad
        type=stacked100
        sort=false
        colorPalette={['#bfdbfe', '#93c5fd', '#60a5fa', '#3b82f6', '#1d4ed8', '#1e3a8a', '#0f172a']}
        title="Unibertsitate publikoetako irakasleak adinaren arabera, guztizkoaren %"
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
        title="Irakasleak kategoriaka (funtzionarioak, kontratatuak, emerituak), {pdi_resumen.slice(-1)[0]?.curso} ikasturtea"
    />
</Grid>

## Espainia Europarekin alderatuta

Espainiak goi-mailako ikasketak dituzten gazte gehiago ditu EBko batez bestekoak baino (25 eta 34 urte bitartekoen % {formatNumber(eu_ult.filter(d => d.indicador === 'titulados_25_34')[0]?.es, 1)}, EBn % {formatNumber(eu_ult.filter(d => d.indicador === 'titulados_25_34')[0]?.ue, 1)}), baina baita maila hori eskatzen ez duten lanetan dauden tituludun gehiago ere: 25 eta 34 urte bitarteko goi-mailako tituludun landunen % {formatNumber(eu_ult.filter(d => d.indicador === 'sobrecualificacion_25_34')[0]?.es, 1)}, EBn % {formatNumber(eu_ult.filter(d => d.indicador === 'sobrecualificacion_25_34')[0]?.ue, 1)}. Tituludun berrien enplegu-tasa % {formatNumber(eu_ult.filter(d => d.indicador === 'empleo_recientes')[0]?.es, 1)} izan zen (EBn % {formatNumber(eu_ult.filter(d => d.indicador === 'empleo_recientes')[0]?.ue, 1)}). Eurostaten zifra hauek goi-mailako LH ere barne hartzen dute.

<Grid cols=2>
    <LineChart
        data={eu_titulados}
        x=anio
        y=valor
        series=pais
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="25-34 urtekoen %"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1d4ed8', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#7c3aed'}}
        title="Goi-mailako ikasketak dituzten 25 eta 34 urte bitarteko biztanleak"
    />
    <LineChart
        data={eu_sobrecual}
        x=anio
        y=valor
        series=pais
        xFmt='####'
        yFmt='0"%"'
        yAxisTitle="tituludun landunen %"
        seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1d4ed8', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#7c3aed'}}
        title="Gehiegizko kualifikazioa: goi-mailako ikasketak eskatzen ez dituzten lanetan dauden 25-34 urteko tituludunak"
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
    title="Espainia eta erreferentziako herrialdeak, azken urtea"
/>

## Atzerriko ikasleak eta Erasmus

{intern_ult[0]?.anio_ext - 1}-{intern_ult[0]?.anio_ext} ikasturtean {formatNumber(intern_ult[0]?.extranjeros, 0)} atzerriko unibertsitario ari ziren Espainian ikasten, matrikulatuen % {formatNumber(intern_ult[0]?.extranjeros_pct, 1)} (% {formatNumber(intern_ult[0]?.extranjeros_pct_2016, 1)} 2015-16an). Erasmus bezalako mugikortasun-programekin {formatNumber(intern_ult[0]?.entrantes, 0)} ikasle etorri ziren eta {formatNumber(intern_ult[0]?.salientes, 0)} joan ziren {intern_ult[0]?.anio_mov - 1}-{intern_ult[0]?.anio_mov} ikasturtean.

<Grid cols=2>
    <LineChart
        data={intern_serie}
        x=anio
        y=pct_matriculados
        series=indicador
        xFmt='####'
        yFmt='0.0"%"'
        yAxisTitle="matrikulatuen %"
        colorPalette={['#0f766e', '#1d4ed8', '#f59e0b']}
        title="Atzerritarrak eta mugikortasuneko ikasleak, matrikulatuen %"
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
        title="Matrikulatutako atzerritarrak nazionalitate-eremuka, {intern_ult[0]?.anio_ext - 1}-{intern_ult[0]?.anio_ext} ikasturtea"
    />
</Grid>

Gazteei eta lanari buruz gehiago [Gazteak](/eu/sociedad/jovenes) orrian, eta soldatei buruz [Soldatak](/eu/economia/salarios) orrian.

## Iturriak eta oharrak

- **[Zientzia, Berrikuntza eta Unibertsitate Ministerioa – Unibertsitateko Ikasleen Estatistika (SIIU)](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Estudiantes.html)**: matrikulatuak eta graduatuak erkidegoka, mailaka, unibertsitate motaka, sexuka eta adarka 1985-86tik, eta ikasketa-eremuka. Grafikoetako urtea ikasturtea amaitzen dena da. Ez dago Ceuta eta Melillako daturik (haien campusak Granadako Unibertsitatearenak dira); UNED eta UIMP Espainiako guztizkoan bakarrik zenbatzen dira.
- **[Unibertsitateko Prezio Publikoen Estatistika](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Precios.html)**: lehen matrikulako kredituaren batez besteko prezioa erkidegoka eta adarka, 2014-15etik 2024-25era.
- **[Beken Estatistika](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Becas.html)**: Estatuko Administrazio Orokorraren eta Euskadiren beka orokorrak, 2015-16tik 2023-24ra.
- **[Unibertsitateko graduatuen Gizarte Segurantzako afiliazioaren estatistika](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Afiliacion.html)**: graduko tituludunen afiliazio-tasa, kotizazio-oinarri ertaina, kontratu mota, lanaldia eta kotizazio-taldea, graduatu eta 1 eta 4 urtera.
- **[Errendimendu-adierazleak](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Rendimiento.html)**, **[Unibertsitateetako langileak](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Personal.html)**, **[Unibertsitate publikoen finantzaketa eta gastua](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Financiacion.html)** (2012-2023) eta **[Nazioartekotzea](https://www.ciencia.gob.es/Ministerio/Estadisticas/SIIU/Internacionalizacion.html)**.
- **Eurostat**: [edat_lfse_03](https://ec.europa.eu/eurostat/databrowser/view/edat_lfse_03/default/table) (25-34 urtekoen ikasketa-maila), [edat_lfse_24](https://ec.europa.eu/eurostat/databrowser/view/edat_lfse_24/default/table) (tituludun berrien enplegua), [lfsa_eoqgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_eoqgan/default/table) (gehiegizko kualifikazioa), [educ_uoe_fine09](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_fine09/default/table) (gastua ikasleko) eta [demo_r_d2jan](https://ec.europa.eu/eurostat/databrowser/view/demo_r_d2jan/default/table) (18-24 urteko biztanleak erkidegoka).
- Euroak inflazioa kenduta INEren KPI orokorrarekin (oinarria {precio_resumen[0]?.anio_base}); beste herrialdeetakoak, herrialde bakoitzeko KPIHarekin. **Norberak landua**: karrera bakoitzaren errendimendu-sailkapena eta gradu batek balio dituen kotizazio-oinarriaren hilabeteak ([metodoa](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/universidad.md)).
