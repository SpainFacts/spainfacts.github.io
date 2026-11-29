---
title: Desahucios, ocupaciones y personas sin hogar
description: "Desahucios practicados por impago del alquiler o por ejecución hipotecaria desde 2013, por comunidad y provincia y por cada 1.000 hogares de alquiler; ejecuciones hipotecarias; ocupación ilegal de inmuebles; personas sin hogar y plazas de alojamiento; y dificultades para pagar la vivienda en Europa."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../../src/lib/utils.js';
</script>

```sql lanz_es
SELECT anio, CAST(CAST(anio AS INTEGER) AS VARCHAR) || CASE WHEN es_parcial THEN ' (incompleto)' ELSE '' END AS anio_txt,
       es_parcial, trimestres, lanzamientos, lanzamientos_eh, lanzamientos_lau, lanzamientos_otros,
       lanzamientos_por_100k_hab, lanzamientos_lau_por_100k_hab, lanzamientos_eh_por_100k_hab,
       lanzamientos_por_1000_hogares, ejecuciones_hipotecarias, ejecuciones_hipotecarias_por_100k_hab,
       verbales_ocupacion, verbales_ocupacion_por_100k_hab, lau_por_1000_hogares_alquiler, lau_pct
FROM mother.desahucios_lanzamientos_anual
WHERE nivel = 'pais'
ORDER BY anio
```

```sql lanz_completos
SELECT * FROM ${lanz_es} WHERE NOT es_parcial ORDER BY anio
```

```sql lanz_hitos
SELECT
    max(anio) AS anio_ult,
    arg_max(lanzamientos, anio) AS lanz_ult,
    arg_max(lanzamientos_por_100k_hab, anio) AS lanz_100k_ult,
    arg_max(lanzamientos_por_1000_hogares, anio) AS lanz_hog_ult,
    arg_max(lau_pct, anio) AS lau_pct_ult,
    arg_max(lanzamientos_lau, anio) AS lau_ult,
    arg_max(lanzamientos_eh, anio) AS eh_ult,
    arg_max(lau_por_1000_hogares_alquiler, anio) AS lau_alq_ult,
    min(anio) AS anio_ini,
    arg_min(lanzamientos, anio) AS lanz_ini,
    arg_min(lanzamientos_por_100k_hab, anio) AS lanz_100k_ini,
    arg_min(lau_pct, anio) AS lau_pct_ini,
    arg_min(lanzamientos_eh, anio) AS eh_ini,
    100.0 * (arg_max(lanzamientos, anio) / arg_min(lanzamientos, anio) - 1) AS lanz_var
FROM ${lanz_completos}
```

```sql lanz_causa
SELECT anio_txt, anio, 'Impago u otras causas del alquiler (LAU)' AS causa, 1 AS orden, lanzamientos_lau_por_100k_hab AS por_100k, lanzamientos_lau AS lanzamientos FROM ${lanz_es}
UNION ALL
SELECT anio_txt, anio, 'Ejecución hipotecaria', 2, lanzamientos_eh_por_100k_hab, lanzamientos_eh FROM ${lanz_es}
UNION ALL
SELECT anio_txt, anio, 'Otras causas (ocupación, precario...)', 3, 100000.0 * lanzamientos_otros / (lanzamientos / lanzamientos_por_100k_hab), lanzamientos_otros FROM ${lanz_es}
ORDER BY anio, orden
```

```sql lanz_trim
SELECT fecha, periodo, lanzamientos, lanzamientos_lau, lanzamientos_eh, lanzamientos_otros,
       lanzamientos_por_100k_hab, ejecuciones_hipotecarias, ejecuciones_hipotecarias_por_100k_hab
FROM mother.desahucios_lanzamientos_trimestral
WHERE lanzamientos IS NOT NULL
ORDER BY fecha
```

```sql lanz_trim_largo
SELECT fecha, 'Alquiler (LAU)' AS causa, lanzamientos_lau AS lanzamientos FROM ${lanz_trim}
UNION ALL SELECT fecha, 'Ejecución hipotecaria', lanzamientos_eh FROM ${lanz_trim}
UNION ALL SELECT fecha, 'Otras causas', lanzamientos_otros FROM ${lanz_trim}
ORDER BY fecha, causa
```

```sql ultimo_trim
SELECT
    arg_max(periodo, fecha) AS periodo_ult,
    arg_max(lanzamientos, fecha) AS lanz_ult,
    arg_max(lanzamientos_lau, fecha) AS lau_ult,
    arg_max(lanzamientos_otros, fecha) AS otros_ult
FROM ${lanz_trim}
```

```sql lanz_ccaa
SELECT cod, nombre AS comunidad, ruta, anio, lanzamientos, lanzamientos_por_100k_hab, lanzamientos_lau_por_100k_hab,
       lanzamientos_eh_por_100k_hab, lanzamientos_por_1000_hogares, lau_por_1000_hogares_alquiler, lau_pct,
       verbales_ocupacion, verbales_ocupacion_por_100k_hab
FROM mother.desahucios_lanzamientos_anual
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.desahucios_lanzamientos_anual WHERE nivel = 'ccaa')
ORDER BY lanzamientos_por_100k_hab DESC
```

```sql lanz_ccaa_hitos
SELECT
    max(anio) AS anio,
    arg_max(comunidad, lanzamientos_por_100k_hab) AS ccaa_max, max(lanzamientos_por_100k_hab) AS max_100k,
    arg_min(comunidad, lanzamientos_por_100k_hab) AS ccaa_min, min(lanzamientos_por_100k_hab) AS min_100k
FROM ${lanz_ccaa}
```

```sql lanz_ccaa_serie
SELECT anio, nombre AS comunidad, lanzamientos_por_100k_hab
FROM mother.desahucios_lanzamientos_anual
WHERE nivel = 'ccaa' AND cod IN ('09', '10', '01', '13', '05', '14')
ORDER BY anio, comunidad
```

```sql lanz_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta, anio, lanzamientos, lanzamientos_lau, lanzamientos_por_100k_hab,
       lanzamientos_lau_por_100k_hab, lanzamientos_por_1000_hogares, hogares_alquiler_2021,
       lau_por_1000_hogares_alquiler, lau_pct
FROM mother.desahucios_lanzamientos_anual
WHERE nivel = 'provincia' AND anio = (SELECT max(anio) FROM mother.desahucios_lanzamientos_anual WHERE nivel = 'provincia')
ORDER BY lau_por_1000_hogares_alquiler DESC
```

```sql riesgo_hitos
SELECT
    max(anio) AS anio,
    arg_max(provincia, lau_por_1000_hogares_alquiler) AS prov_max, max(lau_por_1000_hogares_alquiler) AS max_val,
    arg_min(provincia, lau_por_1000_hogares_alquiler) AS prov_min, min(lau_por_1000_hogares_alquiler) AS min_val,
    count(*) AS provincias
FROM ${lanz_prov}
```

```sql riesgo_prov_media
SELECT nombre AS provincia, avg(lau_por_1000_hogares_alquiler) AS media, min(anio) AS desde, max(anio) AS hasta
FROM mother.desahucios_lanzamientos_anual
WHERE nivel = 'provincia'
GROUP BY nombre
ORDER BY media DESC
```

```sql eh_cgpj
SELECT anio_txt, anio, ejecuciones_hipotecarias, ejecuciones_hipotecarias_por_100k_hab
FROM ${lanz_es}
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR), anio, sum(ejecuciones_hipotecarias), sum(ejecuciones_hipotecarias_por_100k_hab)
FROM mother.desahucios_lanzamientos_trimestral
WHERE anio < 2013
GROUP BY anio
ORDER BY anio
```

```sql eh_cgpj_hitos
SELECT
    max(ejecuciones_hipotecarias) AS max_eh, arg_max(anio, ejecuciones_hipotecarias) AS anio_max,
    arg_max(ejecuciones_hipotecarias, anio) FILTER (WHERE anio_txt NOT LIKE '%incompleto%') AS eh_ult,
    max(anio) FILTER (WHERE anio_txt NOT LIKE '%incompleto%') AS anio_ult
FROM ${eh_cgpj}
```

```sql eh_ine
SELECT anio, viviendas, viviendas_persona_fisica, viviendas_persona_juridica, viviendas_habituales_pf,
       viviendas_por_100k_hab, viviendas_persona_fisica_por_100k_hab, viviendas_habituales_pf_por_100k_hab,
       viviendas_por_1000_hogares, persona_fisica_pct
FROM mother.desahucios_ejecuciones_hipotecarias
WHERE nivel = 'pais'
ORDER BY anio
```

```sql eh_ine_largo
SELECT anio, 'Personas físicas: vivienda habitual' AS tipo, 1 AS orden, viviendas_habituales_pf AS viviendas FROM ${eh_ine}
UNION ALL SELECT anio, 'Personas físicas: otras viviendas', 2, viviendas_persona_fisica - viviendas_habituales_pf FROM ${eh_ine}
UNION ALL SELECT anio, 'Empresas y otras personas jurídicas', 3, viviendas_persona_juridica FROM ${eh_ine}
ORDER BY anio, orden
```

```sql eh_ine_hitos
SELECT
    max(anio) AS anio_ult, arg_max(viviendas, anio) AS viv_ult, arg_max(viviendas_por_100k_hab, anio) AS viv_100k_ult,
    arg_max(viviendas_habituales_pf, anio) AS hab_ult, arg_max(persona_fisica_pct, anio) AS pf_pct_ult,
    min(anio) AS anio_ini, arg_min(viviendas, anio) AS viv_ini, arg_min(viviendas_habituales_pf, anio) AS hab_ini
FROM ${eh_ine}
```

```sql eh_ccaa
SELECT cod, nombre AS comunidad, ruta, anio, viviendas, viviendas_por_100k_hab, viviendas_por_1000_hogares,
       viviendas_persona_fisica_por_100k_hab, persona_fisica_pct
FROM mother.desahucios_ejecuciones_hipotecarias
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.desahucios_ejecuciones_hipotecarias)
ORDER BY viviendas_por_100k_hab DESC
```

```sql ocu_es
SELECT anio, hechos, hechos_por_100k_hab, hechos_por_100k_viviendas
FROM mother.desahucios_ocupacion
WHERE nivel = 'pais'
ORDER BY anio
```

```sql ocu_hitos
SELECT
    max(anio) AS anio_ult, arg_max(hechos, anio) AS hechos_ult, arg_max(hechos_por_100k_hab, anio) AS hab_ult,
    arg_max(hechos_por_100k_viviendas, anio) AS viv_ult,
    min(anio) AS anio_ini, arg_min(hechos, anio) AS hechos_ini, arg_min(hechos_por_100k_hab, anio) AS hab_ini,
    max(hechos) AS hechos_max, arg_max(anio, hechos) AS anio_max
FROM ${ocu_es}
```

```sql ocu_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta, anio, hechos, hechos_por_100k_hab, hechos_por_100k_viviendas
FROM mother.desahucios_ocupacion
WHERE nivel = 'provincia' AND anio = (SELECT max(anio) FROM mother.desahucios_ocupacion)
ORDER BY hechos_por_100k_hab DESC
```

```sql ocu_ccaa
SELECT o.cod, o.nombre AS comunidad, o.ruta, o.anio, o.hechos, o.hechos_por_100k_hab, o.hechos_por_100k_viviendas,
       l.verbales_ocupacion, l.verbales_ocupacion_por_100k_hab
FROM mother.desahucios_ocupacion o
LEFT JOIN mother.desahucios_lanzamientos_anual l ON l.nivel = 'ccaa' AND l.cod = o.cod AND l.anio = o.anio
WHERE o.nivel = 'ccaa' AND o.anio = (SELECT max(anio) FROM mother.desahucios_ocupacion)
ORDER BY o.hechos_por_100k_hab DESC
```

```sql ocu_ccaa_hitos
SELECT
    arg_max(comunidad, hechos_por_100k_hab) AS ccaa_max, max(hechos_por_100k_hab) AS max_val,
    arg_min(comunidad, hechos_por_100k_hab) AS ccaa_min, min(hechos_por_100k_hab) AS min_val,
    arg_max(hechos, hechos_por_100k_hab) FILTER (WHERE cod = '09') AS cat_hechos,
    max(hechos_por_100k_hab) FILTER (WHERE cod = '09') AS cat_100k
FROM ${ocu_ccaa}
```

```sql ocu_ccaa_serie
SELECT anio, nombre AS comunidad, hechos_por_100k_hab
FROM mother.desahucios_ocupacion
WHERE nivel = 'ccaa' AND cod IN ('09', '01', '13', '10', '05')
ORDER BY anio, comunidad
```

```sql verbales_es
SELECT anio_txt, verbales_ocupacion, verbales_ocupacion_por_100k_hab
FROM ${lanz_es}
WHERE verbales_ocupacion IS NOT NULL
ORDER BY anio
```

```sql verbales_hitos
SELECT max(anio) AS anio_ult, arg_max(verbales_ocupacion, anio) AS ult, arg_min(verbales_ocupacion, anio) AS ini, min(anio) AS anio_ini
FROM ${lanz_es}
WHERE verbales_ocupacion IS NOT NULL
```

```sql sh_total
SELECT anio, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, personas, personas_por_100k_hab
FROM mother.desahucios_sinhogar
WHERE nivel = 'pais' AND dimension = 'Total'
ORDER BY anio
```

```sql sh_hitos
SELECT
    max(anio) AS anio_ult, arg_max(personas, anio) AS pers_ult, arg_max(personas_por_100k_hab, anio) AS hab_ult,
    min(anio) AS anio_ini, arg_min(personas, anio) AS pers_ini, arg_min(personas_por_100k_hab, anio) AS hab_ini
FROM ${sh_total}
```

```sql sh_perfil
SELECT
    max(personas_pct) FILTER (WHERE dimension = 'Sexo' AND categoria = 'Mujeres') AS mujeres_pct,
    max(personas_pct) FILTER (WHERE dimension = 'Nacionalidad' AND categoria = 'Extranjera') AS extranjeros_pct,
    max(personas_pct) FILTER (WHERE dimension = 'Tiempo sin alojamiento' AND categoria = 'Más de 3 años') AS mas3_pct,
    max(personas_pct) FILTER (WHERE dimension = 'Motivo' AND categoria = 'Porque le desahuciaron de la vivienda') AS desahucio_pct,
    max(personas_pct) FILTER (WHERE dimension = 'Motivo' AND categoria = 'Porque no pudo pagar más el alojamiento') AS nopago_pct,
    max(personas_pct) FILTER (WHERE dimension = 'Motivo' AND categoria = 'Porque perdió el trabajo') AS trabajo_pct
FROM mother.desahucios_sinhogar
WHERE nivel = 'pais' AND anio = 2022
```

```sql sh_sexo
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, categoria AS sexo, personas_por_100k_hab, personas
FROM mother.desahucios_sinhogar
WHERE nivel = 'pais' AND dimension = 'Sexo'
ORDER BY anio, orden
```

```sql sh_edad
SELECT categoria AS edad, orden, personas, personas_pct
FROM mother.desahucios_sinhogar
WHERE nivel = 'pais' AND anio = 2022 AND dimension = 'Edad'
ORDER BY orden
```

```sql sh_nac
SELECT categoria AS nacionalidad, orden, personas, personas_pct
FROM mother.desahucios_sinhogar
WHERE nivel = 'pais' AND anio = 2022 AND dimension = 'Nacionalidad'
ORDER BY orden
```

```sql sh_motivo
SELECT categoria AS motivo, personas, personas_pct
FROM mother.desahucios_sinhogar
WHERE nivel = 'pais' AND anio = 2022 AND dimension = 'Motivo' AND categoria NOT IN ('No consta')
ORDER BY personas_pct DESC
```

```sql sh_tiempo
SELECT categoria AS tiempo, orden, personas, personas_pct
FROM mother.desahucios_sinhogar
WHERE nivel = 'pais' AND anio = 2022 AND dimension = 'Tiempo sin alojamiento' AND categoria <> 'No consta'
ORDER BY orden
```

```sql sh_ccaa
SELECT s.cod, s.nombre AS comunidad, s.ruta, s.personas, s.personas_por_100k_hab,
       c.plazas_existentes, c.plazas_por_100_sin_hogar, c.plazas_por_100k_hab
FROM mother.desahucios_sinhogar s
LEFT JOIN mother.desahucios_centros c ON c.nivel = s.nivel AND c.cod = s.cod AND c.anio = s.anio
WHERE s.nivel = 'ccaa' AND s.anio = 2022 AND s.dimension = 'Total'
ORDER BY s.personas_por_100k_hab DESC
```

```sql centros_es
SELECT anio, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, plazas_existentes, plazas_ocupadas, ocupacion_pct, centros,
       gasto_meur_real, gasto_eur_hab_real, anio_base, plazas_por_100k_hab, plazas_por_100_sin_hogar
FROM mother.desahucios_centros
WHERE nivel = 'pais'
ORDER BY anio
```

```sql centros_hitos
SELECT
    max(anio) AS anio_ult, arg_max(plazas_existentes, anio) AS plazas_ult, arg_max(ocupacion_pct, anio) AS ocup_ult,
    arg_max(plazas_por_100k_hab, anio) AS plazas_100k_ult, arg_max(gasto_meur_real, anio) AS gasto_ult,
    arg_max(gasto_eur_hab_real, anio) AS gasto_hab_ult, max(anio_base) AS anio_base,
    max(plazas_por_100_sin_hogar) AS plazas_100_sh_2022,
    max(plazas_existentes) FILTER (WHERE anio = 2022) AS plazas_2022
FROM ${centros_es}
```

```sql plazas_ccaa
SELECT cod, nombre AS comunidad, ruta, plazas_existentes, personas_sin_hogar, plazas_por_100_sin_hogar, ocupacion_pct,
       plazas_por_100k_hab, gasto_eur_hab_real
FROM mother.desahucios_centros
WHERE nivel = 'ccaa' AND anio = 2022
ORDER BY plazas_por_100_sin_hogar DESC
```

```sql plazas_hitos
SELECT
    arg_max(comunidad, plazas_por_100_sin_hogar) AS ccaa_max, max(plazas_por_100_sin_hogar) AS max_val,
    arg_min(comunidad, plazas_por_100_sin_hogar) AS ccaa_min, min(plazas_por_100_sin_hogar) AS min_val
FROM ${plazas_ccaa}
```

```sql ue_retrasos
SELECT pais,
       CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros países' END AS grupo,
       valor_pct AS valor
FROM mother.desahucios_europa
WHERE indicador = 'Retrasos en el pago de la hipoteca o el alquiler' AND grupo = 'Total'
  AND anio = (SELECT max(anio) FROM mother.desahucios_europa WHERE indicador = 'Retrasos en el pago de la hipoteca o el alquiler' AND cod_pais = 'ES')
  AND (cod_pais IN (SELECT cod_pais FROM mother.paises_iso WHERE es_ue) OR cod_pais = 'EU27_2020')
ORDER BY valor DESC
```

```sql ue_retrasos_serie
SELECT anio, pais, valor_pct
FROM mother.desahucios_europa
WHERE indicador = 'Retrasos en el pago de la hipoteca o el alquiler' AND grupo = 'Total'
  AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql ue_sobrecarga_serie
SELECT anio, pais, valor_pct
FROM mother.desahucios_europa
WHERE indicador = 'Sobrecarga del coste de la vivienda' AND grupo = 'Alquiler a precio de mercado'
  AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql ue_hitos
SELECT
    max(anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Retrasos en el pago de la hipoteca o el alquiler') AS anio_ult,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Retrasos en el pago de la hipoteca o el alquiler' AND grupo = 'Total') AS es_ret,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'Retrasos en el pago de la hipoteca o el alquiler' AND grupo = 'Total') AS ue_ret,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Retrasos en el pago de la hipoteca o el alquiler' AND grupo = 'Bajo el umbral de pobreza') AS es_ret_pobres,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Sobrecarga del coste de la vivienda' AND grupo = 'Alquiler a precio de mercado') AS es_sob_alq,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'Sobrecarga del coste de la vivienda' AND grupo = 'Alquiler a precio de mercado') AS ue_sob_alq,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Sobrecarga del coste de la vivienda' AND grupo = 'Propiedad con hipoteca') AS es_sob_hip
FROM mother.desahucios_europa
```

```sql ue_tenencia_es
SELECT grupo AS regimen, valor_pct AS valor
FROM mother.desahucios_europa
WHERE indicador = 'Sobrecarga del coste de la vivienda' AND cod_pais = 'ES'
  AND anio = (SELECT max(anio) FROM mother.desahucios_europa WHERE cod_pais = 'ES' AND indicador = 'Sobrecarga del coste de la vivienda')
ORDER BY valor DESC
```

# 🏚️ Desahucios, ocupaciones y personas sin hogar

Cuántas personas pierden su vivienda por orden judicial y por qué causa, cuántas ejecuciones hipotecarias hay, cuántas ocupaciones ilegales se denuncian y cuántas personas viven sin hogar. Las cifras van **por 100.000 habitantes** o **por 1.000 hogares** para comparar años y territorios de distinto tamaño.

<Grid cols=4>
    <KpiCard
        title="Desahucios practicados"
        value={lanz_hitos[0]?.lanz_100k_ult}
        formattedValue="{formatNumber(lanz_hitos[0]?.lanz_100k_ult, 1)} por 100.000 hab."
        period="{lanz_hitos[0]?.anio_ult} · {formatNumber(lanz_hitos[0]?.lanz_ult, 0)} lanzamientos"
        source="CGPJ"
        sparklineData={lanz_completos.map(d => ({...d, y: d.lanzamientos_por_100k_hab}))}
    />
    <KpiCard
        title="Por impago u otras causas del alquiler"
        value={lanz_hitos[0]?.lau_pct_ult}
        formattedValue="{formatNumber(lanz_hitos[0]?.lau_pct_ult, 1)} %"
        period="de los desahucios en {lanz_hitos[0]?.anio_ult}"
        source="CGPJ"
        sparklineData={lanz_completos.map(d => ({...d, y: d.lau_pct}))}
    />
    <KpiCard
        title="Ocupación ilegal (hechos conocidos)"
        value={ocu_hitos[0]?.hab_ult}
        formattedValue="{formatNumber(ocu_hitos[0]?.hab_ult, 1)} por 100.000 hab."
        period="{ocu_hitos[0]?.anio_ult} · {formatNumber(ocu_hitos[0]?.hechos_ult, 0)} hechos"
        source="Ministerio del Interior"
        sparklineData={ocu_es.map(d => ({...d, y: d.hechos_por_100k_hab}))}
    />
    <KpiCard
        title="Personas sin hogar atendidas"
        value={sh_hitos[0]?.hab_ult}
        formattedValue="{formatNumber(sh_hitos[0]?.hab_ult, 1)} por 100.000 hab."
        period="{sh_hitos[0]?.anio_ult} · {formatNumber(sh_hitos[0]?.pers_ult, 0)} personas"
        source="INE"
    />
</Grid>

## ¿Cuántos desahucios hay?

Un **lanzamiento** es el acto en que el juzgado entrega la vivienda (o el local) a quien tiene derecho a ella y desaloja a quien la ocupa: es el desahucio ejecutado. En {lanz_hitos[0]?.anio_ult} los juzgados practicaron **{formatNumber(lanz_hitos[0]?.lanz_ult, 0)} lanzamientos**, {formatNumber(lanz_hitos[0]?.lanz_100k_ult, 1)} por cada 100.000 habitantes y {formatNumber(lanz_hitos[0]?.lanz_hog_ult, 2)} por cada 1.000 hogares. En {lanz_hitos[0]?.anio_ini}, primer año con datos completos, fueron {formatNumber(lanz_hitos[0]?.lanz_ini, 0)} ({formatNumber(lanz_hitos[0]?.lanz_100k_ini, 1)} por 100.000 habitantes): una variación del {formatNumber(lanz_hitos[0]?.lanz_var, 1)} %.

<BarChart
    data={lanz_causa}
    x=anio_txt
    y=por_100k
    series=causa
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    title="Desahucios practicados por causa, por 100.000 habitantes"
/>

Hitos que afectan a la serie: la Ley 1/2013 suspendió los lanzamientos de la vivienda habitual de familias vulnerables en ejecuciones hipotecarias (suspensión prorrogada después varias veces), y el Real Decreto-ley 11/2020 permitió suspender por vulnerabilidad los desahucios de alquiler desde la pandemia, con prórrogas posteriores. En 2020 la paralización de los juzgados durante el estado de alarma redujo los lanzamientos a la mitad.

<LineChart
    data={lanz_trim_largo}
    x=fecha
    y=lanzamientos
    series=causa
    yFmt='#,##0'
    yAxisTitle="lanzamientos en el trimestre"
    title="Desahucios practicados por trimestre y causa"
/>

El último trimestre publicado ({ultimo_trim[0]?.periodo_ult}) registra {formatNumber(ultimo_trim[0]?.lanz_ult, 0)} lanzamientos, {formatNumber(ultimo_trim[0]?.lau_ult, 0)} de ellos por la Ley de Arrendamientos Urbanos. Los trimestres de 2026 muestran una caída fuerte de los lanzamientos por alquiler y una subida de los de otras causas que el CGPJ no explica en sus tablas; coincide con la puesta en marcha de los tribunales de instancia (Ley Orgánica 1/2025), que cambia la organización de los juzgados. Conviene tomar esos trimestres con cautela hasta que se confirme que la clasificación es comparable.

## ¿Por qué causa?

En {lanz_hitos[0]?.anio_ini} el {formatNumber(lanz_hitos[0]?.lau_pct_ini, 1)} % de los desahucios venía de la Ley de Arrendamientos Urbanos (impago del alquiler, fin del contrato) y el resto, sobre todo, de ejecuciones hipotecarias. En {lanz_hitos[0]?.anio_ult} el alquiler explica el {formatNumber(lanz_hitos[0]?.lau_pct_ult, 1)} %: los desahucios por hipoteca han pasado de {formatNumber(lanz_hitos[0]?.eh_ini, 0)} a {formatNumber(lanz_hitos[0]?.eh_ult, 0)} al año.

<DataTable data={lanz_es}>
    <Column id=anio_txt title="Año" />
    <Column id=lanzamientos title="Desahucios" fmt='#,##0' />
    <Column id=lanzamientos_por_100k_hab title="Por 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_lau title="Alquiler (LAU)" fmt='#,##0' />
    <Column id=lanzamientos_eh title="Ejecución hipotecaria" fmt='#,##0' />
    <Column id=lanzamientos_otros title="Otras causas" fmt='#,##0' />
    <Column id=lau_pct title="% alquiler" fmt='0.0' />
    <Column id=lanzamientos_por_1000_hogares title="Por 1.000 hogares" fmt='0.00' />
</DataTable>

## Por comunidad y provincia

En {lanz_ccaa_hitos[0]?.anio} la comunidad con más desahucios por habitante fue {lanz_ccaa_hitos[0]?.ccaa_max} ({formatNumber(lanz_ccaa_hitos[0]?.max_100k, 1)} por 100.000 habitantes) y la que menos, {lanz_ccaa_hitos[0]?.ccaa_min} ({formatNumber(lanz_ccaa_hitos[0]?.min_100k, 1)}). Los datos por comunidad son de los Tribunales Superiores de Justicia: el de Andalucía incluye Ceuta y Melilla, y su tasa se calcula con la población de las tres.

<MapaEspana
    data={lanz_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="lanzamientos_por_100k_hab"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fef2f2', '#ef4444', '#7f1d1d']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: CGPJ"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'lanzamientos_por_100k_hab', title: 'Desahucios por 100.000 hab.', fmt: '0.0'},
        {id: 'lanzamientos_por_1000_hogares', title: 'Por 1.000 hogares', fmt: '0.00'},
        {id: 'lau_pct', title: '% por alquiler', fmt: '0.0'},
        {id: 'lanzamientos', title: 'Desahucios', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={lanz_ccaa_serie}
    x=anio
    y=lanzamientos_por_100k_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="por 100.000 habitantes"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Desahucios por 100.000 habitantes en las comunidades más pobladas"
/>

<DataTable data={lanz_ccaa} rows=17 link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=lanzamientos_por_100k_hab title="Desahucios por 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_lau_por_100k_hab title="Por alquiler, por 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_eh_por_100k_hab title="Por hipoteca, por 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_por_1000_hogares title="Por 1.000 hogares" fmt='0.00' />
    <Column id=lanzamientos title="Desahucios" fmt='#,##0' />
</DataTable>

## ¿Dónde es más probable un desahucio por alquiler?

Elaboración propia a partir del CGPJ (lanzamientos por la Ley de Arrendamientos Urbanos) y del INE (hogares que viven de alquiler, Censo de 2021). Dividir los desahucios por alquiler entre los hogares que viven de alquiler da una medida del **riesgo** para un inquilino, que no depende de cuánta gente vive en propiedad en cada provincia. En España salen {formatNumber(lanz_hitos[0]?.lau_alq_ult, 2)} desahucios por alquiler por cada 1.000 hogares en alquiler en {lanz_hitos[0]?.anio_ult}.

En {riesgo_hitos[0]?.anio} la provincia con más riesgo fue {riesgo_hitos[0]?.prov_max} ({formatNumber(riesgo_hitos[0]?.max_val, 1)} por 1.000 hogares de alquiler) y la que menos, {riesgo_hitos[0]?.prov_min} ({formatNumber(riesgo_hitos[0]?.min_val, 1)}).

<MapaEspana
    data={lanz_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="lau_por_1000_hogares_alquiler"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fff7ed', '#f97316', '#7c2d12']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: CGPJ e INE (elaboración propia)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'lau_por_1000_hogares_alquiler', title: 'Desahucios por alquiler por 1.000 hogares en alquiler', fmt: '0.0'},
        {id: 'lanzamientos_lau', title: 'Desahucios por alquiler', fmt: '#,##0'},
        {id: 'hogares_alquiler_2021', title: 'Hogares en alquiler (Censo 2021)', fmt: '#,##0'},
        {id: 'lanzamientos_por_100k_hab', title: 'Todos los desahucios por 100.000 hab.', fmt: '0.0'}
    ]}
/>

Una provincia puede tener un año alto por casualidad, sobre todo si es pequeña. La media de los años disponibles es más estable:

<DataTable data={riesgo_prov_media} rows=10 search=true>
    <Column id=provincia title="Provincia" />
    <Column id=media title="Media anual por 1.000 hogares en alquiler" fmt='0.0' />
    <Column id=desde title="Desde" fmt='0' />
    <Column id=hasta title="Hasta" fmt='0' />
</DataTable>

<DataTable data={lanz_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Provincia" />
    <Column id=lau_por_1000_hogares_alquiler title="Por alquiler, por 1.000 hogares en alquiler" fmt='0.0' />
    <Column id=lanzamientos_lau title="Desahucios por alquiler" fmt='#,##0' />
    <Column id=lanzamientos_por_100k_hab title="Todos, por 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos title="Todos los desahucios" fmt='#,##0' />
</DataTable>

El denominador es fijo (hogares en alquiler a 1 de enero de 2021): si el alquiler ha crecido desde entonces, el riesgo de los últimos años está algo sobrestimado. Los lanzamientos por la LAU incluyen también locales y otros inmuebles alquilados, no solo viviendas. Método en el repositorio (docs/elaboracion-propia/desahucios.md).

## Ejecuciones hipotecarias

Una ejecución hipotecaria es el procedimiento con el que el banco reclama la deuda vendiendo el inmueble hipotecado. No todas acaban en desahucio: muchas terminan en acuerdo, dación en pago o venta. Las demandas presentadas en los juzgados llegaron a {formatNumber(eh_cgpj_hitos[0]?.max_eh, 0)} en {eh_cgpj_hitos[0]?.anio_max}; en {eh_cgpj_hitos[0]?.anio_ult} fueron {formatNumber(eh_cgpj_hitos[0]?.eh_ult, 0)}.

<BarChart
    data={eh_cgpj}
    x=anio_txt
    y=ejecuciones_hipotecarias_por_100k_hab
    sort=false
    yFmt='0'
    yAxisTitle="por 100.000 habitantes"
    title="Demandas de ejecución hipotecaria presentadas (todo tipo de fincas), por 100.000 habitantes"
/>

Los Registros de la Propiedad cuentan las ejecuciones que se inician e inscriben sobre **viviendas**. En {eh_ine_hitos[0]?.anio_ult} fueron {formatNumber(eh_ine_hitos[0]?.viv_ult, 0)} ({formatNumber(eh_ine_hitos[0]?.viv_100k_ult, 1)} por 100.000 habitantes), frente a {formatNumber(eh_ine_hitos[0]?.viv_ini, 0)} en {eh_ine_hitos[0]?.anio_ini}. De ellas, {formatNumber(eh_ine_hitos[0]?.hab_ult, 0)} eran la vivienda habitual de una persona física ({formatNumber(eh_ine_hitos[0]?.hab_ini, 0)} en {eh_ine_hitos[0]?.anio_ini}); el {formatNumber(eh_ine_hitos[0]?.pf_pct_ult, 1)} % del total tenía como titular a una persona física.

<BarChart
    data={eh_ine_largo}
    x=anio
    y=viviendas
    series=tipo
    type=stacked
    sort=false
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="viviendas"
    title="Viviendas con ejecución hipotecaria iniciada, por titular"
/>

<MapaEspana
    data={eh_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="viviendas_por_100k_hab"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#eff6ff', '#3b82f6', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'viviendas_por_100k_hab', title: 'Viviendas con ejecución por 100.000 hab.', fmt: '0.0'},
        {id: 'viviendas_por_1000_hogares', title: 'Por 1.000 hogares', fmt: '0.00'},
        {id: 'persona_fisica_pct', title: '% de personas físicas', fmt: '0.0'},
        {id: 'viviendas', title: 'Viviendas', fmt: '#,##0'}
    ]}
/>

<DataTable data={eh_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=viviendas_por_100k_hab title="Viviendas con ejecución por 100.000 hab." fmt='0.0' />
    <Column id=viviendas_persona_fisica_por_100k_hab title="De personas físicas, por 100.000 hab." fmt='0.0' />
    <Column id=viviendas_por_1000_hogares title="Por 1.000 hogares" fmt='0.00' />
    <Column id=viviendas title="Viviendas" fmt='#,##0' />
</DataTable>

Los concursos de acreedores de familias (personas naturales no empresarias), la otra salida judicial al sobreendeudamiento, están en [Empresas](/economia/empresas).

## Ocupación ilegal

Las fuerzas de seguridad conocieron en {ocu_hitos[0]?.anio_ult} **{formatNumber(ocu_hitos[0]?.hechos_ult, 0)} hechos de allanamiento de morada o usurpación de inmuebles**: {formatNumber(ocu_hitos[0]?.hab_ult, 1)} por cada 100.000 habitantes y {formatNumber(ocu_hitos[0]?.viv_ult, 1)} por cada 100.000 viviendas. En {ocu_hitos[0]?.anio_ini} fueron {formatNumber(ocu_hitos[0]?.hechos_ini, 0)} ({formatNumber(ocu_hitos[0]?.hab_ini, 1)} por 100.000 habitantes); el máximo de la serie fue {ocu_hitos[0]?.anio_max}, con {formatNumber(ocu_hitos[0]?.hechos_max, 0)}.

<LineChart
    data={ocu_es}
    x=anio
    y=hechos_por_100k_hab
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    title="Hechos conocidos de allanamiento de morada y usurpación, por 100.000 habitantes"
/>

Son hechos denunciados o descubiertos, no ocupaciones comprobadas, y el Ministerio del Interior los da juntos: el **allanamiento** es entrar o quedarse en la vivienda habitual de otra persona (o en su segunda residencia, según la jurisprudencia reciente) y la **usurpación** es ocupar un inmueble que no es morada de nadie (una vivienda vacía, un local, un solar). La estadística no separa las viviendas de otros inmuebles.

En {ocu_hitos[0]?.anio_ult} la comunidad con más hechos por habitante fue {ocu_ccaa_hitos[0]?.ccaa_max} ({formatNumber(ocu_ccaa_hitos[0]?.max_val, 1)} por 100.000 habitantes) y la que menos, {ocu_ccaa_hitos[0]?.ccaa_min} ({formatNumber(ocu_ccaa_hitos[0]?.min_val, 1)}).

<MapaEspana
    data={ocu_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="hechos_por_100k_hab"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#f5f3ff', '#8b5cf6', '#4c1d95']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio del Interior"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'hechos_por_100k_hab', title: 'Hechos por 100.000 hab.', fmt: '0.0'},
        {id: 'hechos_por_100k_viviendas', title: 'Hechos por 100.000 viviendas', fmt: '0.0'},
        {id: 'hechos', title: 'Hechos conocidos', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={ocu_ccaa_serie}
    x=anio
    y=hechos_por_100k_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="por 100.000 habitantes"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Allanamiento y usurpación por 100.000 habitantes, comunidades más pobladas"
/>

### En los juzgados

Desde 2018 el propietario particular, una entidad sin ánimo de lucro o una administración con vivienda social pueden pedir la recuperación inmediata de la vivienda ocupada con un **juicio verbal posesorio** (Ley 5/2018). En {verbales_hitos[0]?.anio_ult} se presentaron {formatNumber(verbales_hitos[0]?.ult, 0)}, frente a {formatNumber(verbales_hitos[0]?.ini, 0)} en {verbales_hitos[0]?.anio_ini}. Los propietarios también pueden ir por la vía penal (denuncia) o por otros procedimientos civiles, que no se cuentan aquí.

<BarChart
    data={verbales_es}
    x=anio_txt
    y=verbales_ocupacion_por_100k_hab
    sort=false
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    title="Juicios verbales por ocupación ilegal de viviendas presentados, por 100.000 habitantes"
/>

<DataTable data={ocu_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=hechos_por_100k_hab title="Hechos conocidos por 100.000 hab." fmt='0.0' />
    <Column id=hechos_por_100k_viviendas title="Por 100.000 viviendas" fmt='0.0' />
    <Column id=hechos title="Hechos conocidos" fmt='#,##0' />
    <Column id=verbales_ocupacion_por_100k_hab title="Juicios verbales por 100.000 hab." fmt='0.0' />
    <Column id=verbales_ocupacion title="Juicios verbales" fmt='#,##0' />
</DataTable>

El resto de delitos está en [Criminalidad](/sociedad/criminalidad) y la carga de los juzgados en [Justicia y prisiones](/sociedad/justicia-y-prisiones).

## ¿Cuántas personas viven sin hogar?

El INE estimó en {sh_hitos[0]?.anio_ult} **{formatNumber(sh_hitos[0]?.pers_ult, 0)} personas sin hogar** que usaban centros de alojamiento o comedores sociales: {formatNumber(sh_hitos[0]?.hab_ult, 1)} por cada 100.000 habitantes, frente a {formatNumber(sh_hitos[0]?.hab_ini, 1)} en {sh_hitos[0]?.anio_ini}. La encuesta solo cubre los municipios de más de 20.000 habitantes y a quien usa esos servicios: quien duerme en la calle sin acudir a ellos no está contado.

<BarChart
    data={sh_sexo}
    x=anio_txt
    y=personas_por_100k_hab
    series=sexo
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    title="Personas sin hogar por 100.000 habitantes, por sexo"
/>

El {formatNumber(sh_perfil[0]?.mujeres_pct, 1)} % eran mujeres y el {formatNumber(sh_perfil[0]?.extranjeros_pct, 1)} % extranjeros. El {formatNumber(sh_perfil[0]?.mas3_pct, 1)} % llevaba más de tres años sin un alojamiento propio.

<Grid cols=2>
<BarChart
    data={sh_edad}
    x=edad
    y=personas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% de las personas sin hogar"
    title="Por edad (%, 2022)"
/>
<BarChart
    data={sh_tiempo}
    x=tiempo
    y=personas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% de las personas sin hogar"
    title="Tiempo sin alojamiento propio (%, 2022)"
/>
</Grid>

<BarChart
    data={sh_nac}
    x=nacionalidad
    y=personas_pct
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% de las personas sin hogar"
    title="Por nacionalidad (%, 2022; los continentes desglosan «Extranjera»)"
/>

### ¿Por qué perdieron el alojamiento?

Cada persona podía dar varios motivos. El {formatNumber(sh_perfil[0]?.desahucio_pct, 1)} % dijo que le habían desahuciado, el {formatNumber(sh_perfil[0]?.nopago_pct, 1)} % que no pudo seguir pagando el alojamiento y el {formatNumber(sh_perfil[0]?.trabajo_pct, 1)} % que perdió el trabajo.

<BarChart
    data={sh_motivo}
    x=motivo
    y=personas_pct
    swapXY=true
    yFmt='0.0'
    yAxisTitle="% de las personas sin hogar (respuesta múltiple)"
    title="Motivos por los que dejaron el alojamiento que tenían (%, 2022)"
/>

### Por comunidad

La comunidad es la del centro donde se hizo la entrevista, no la de origen. En las comunidades pequeñas el error de muestreo es alto.

<MapaEspana
    data={sh_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="personas_por_100k_hab"
    valueFmt='0'
    link="ruta"
    colorPalette={['#f0fdf4', '#22c55e', '#14532d']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'personas_por_100k_hab', title: 'Personas sin hogar por 100.000 hab.', fmt: '0.0'},
        {id: 'personas', title: 'Personas sin hogar', fmt: '#,##0'},
        {id: 'plazas_por_100_sin_hogar', title: 'Plazas de alojamiento por 100 personas', fmt: '0'}
    ]}
/>

## Centros y plazas de alojamiento

Los centros de atención a personas sin hogar ofrecían en {centros_hitos[0]?.anio_ult} una media de **{formatNumber(centros_hitos[0]?.plazas_ult, 0)} plazas de alojamiento** ({formatNumber(centros_hitos[0]?.plazas_100k_ult, 1)} por 100.000 habitantes), ocupadas en un {formatNumber(centros_hitos[0]?.ocup_ult, 1)} %. Su gasto se estima en {formatNumber(centros_hitos[0]?.gasto_ult, 0)} millones de euros de {centros_hitos[0]?.anio_base} ({formatNumber(centros_hitos[0]?.gasto_hab_ult, 2)} euros por habitante, descontada la inflación). La edición de 2024 amplió la encuesta a los centros de exclusión residencial, por lo que el salto respecto a 2022 se debe en parte al cambio de alcance.

<BarChart
    data={centros_es}
    x=anio_txt
    y=plazas_por_100k_hab
    sort=false
    yFmt='0.0'
    yAxisTitle="plazas por 100.000 habitantes"
    title="Plazas de alojamiento para personas sin hogar por 100.000 habitantes"
/>

<BarChart
    data={centros_es}
    x=anio_txt
    y=gasto_eur_hab_real
    sort=false
    yFmt='0.00'
    yAxisTitle="euros por habitante, descontada la inflación"
    title="Gasto de los centros de atención a personas sin hogar por habitante (euros constantes)"
/>

### ¿Hay plazas para todos?

Elaboración propia a partir de las dos encuestas del INE de 2022: plazas de alojamiento existentes por cada 100 personas sin hogar estimadas. En España había {formatNumber(centros_hitos[0]?.plazas_100_sh_2022, 1)} plazas por cada 100 personas. Por comunidad va de {formatNumber(plazas_hitos[0]?.min_val, 1)} en {plazas_hitos[0]?.ccaa_min} a {formatNumber(plazas_hitos[0]?.max_val, 1)} en {plazas_hitos[0]?.ccaa_max}. Las dos encuestas no cubren lo mismo (la de personas, solo municipios de más de 20.000 habitantes; la de centros, todos), así que la ratio es orientativa.

<BarChart
    data={plazas_ccaa}
    x=comunidad
    y=plazas_por_100_sin_hogar
    swapXY=true
    yFmt='0'
    yAxisTitle="plazas por 100 personas sin hogar"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Plazas de alojamiento por cada 100 personas sin hogar, 2022 (elaboración propia)"
/>

<DataTable data={plazas_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=plazas_por_100_sin_hogar title="Plazas por 100 personas sin hogar" fmt='0.0' />
    <Column id=plazas_existentes title="Plazas" fmt='#,##0' />
    <Column id=personas_sin_hogar title="Personas sin hogar" fmt='#,##0' />
    <Column id=ocupacion_pct title="% ocupación" fmt='0.0' />
    <Column id=plazas_por_100k_hab title="Plazas por 100.000 hab." fmt='0.0' />
    <Column id=gasto_eur_hab_real title="Gasto por habitante (€ constantes)" fmt='0.00' />
</DataTable>

## España frente a Europa

Eurostat no publica desahucios ni personas sin hogar con un método común, pero sí cuántas personas se retrasan en el pago de la hipoteca o el alquiler. En {ue_hitos[0]?.anio_ult} le pasaba al {formatNumber(ue_hitos[0]?.es_ret, 1)} % de la población de España, frente al {formatNumber(ue_hitos[0]?.ue_ret, 1)} % de la media de la UE; entre las personas por debajo del umbral de pobreza, al {formatNumber(ue_hitos[0]?.es_ret_pobres, 1)} %.

<BarChart
    data={ue_retrasos}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% de la población"
    seriesColors={{'España': '#dc2626', 'UE-27': '#64748b', 'Otros países': '#93c5fd'}}
    title="Población con retrasos en el pago de la hipoteca o el alquiler, países de la UE (%, último año)"
/>

<LineChart
    data={ue_retrasos_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de la población"
    title="Retrasos en el pago de la hipoteca o el alquiler: España y países de referencia (%)"
/>

Quien vive de alquiler a precio de mercado es quien más sufre el coste: en España el {formatNumber(ue_hitos[0]?.es_sob_alq, 1)} % de los inquilinos de mercado dedica a la vivienda más del 40 % de su renta (UE: {formatNumber(ue_hitos[0]?.ue_sob_alq, 1)} %), frente al {formatNumber(ue_hitos[0]?.es_sob_hip, 1)} % de quienes pagan una hipoteca.

<BarChart
    data={ue_tenencia_es}
    x=regimen
    y=valor
    swapXY=true
    yFmt='0.0'
    yAxisTitle="% de la población"
    title="España: sobrecarga del coste de la vivienda por régimen de tenencia (%, último año)"
/>

<LineChart
    data={ue_sobrecarga_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de los inquilinos a precio de mercado"
    title="Sobrecarga del coste de la vivienda de los inquilinos a precio de mercado (%)"
/>

Más sobre vivienda: [parque y tenencia](/vivienda/parque-y-tenencia), [alquiler](/vivienda/alquiler), [esfuerzo de compra](/vivienda/esfuerzo) y [vivienda pública](/vivienda/vivienda-publica).

---

**Fuentes:**

- [CGPJ, «Efecto de la crisis en los órganos judiciales»](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/Efecto-de-la-Crisis-en-los-organos-judiciales/): lanzamientos practicados por causa (serie nacional trimestral desde 2013), ejecuciones hipotecarias presentadas (desde 2007), juicios verbales posesorios por ocupación ilegal de viviendas, por Tribunal Superior de Justicia (desde 2020) y por provincia (desde 2021). El dato exhaustivo es el de los juzgados de primera instancia; el de los servicios comunes no cubre todos los partidos judiciales. Reutilización con cita de la fuente.
- [Ministerio del Interior, Portal Estadístico de Criminalidad](https://estadisticasdecriminalidad.ses.mir.es/): hechos conocidos de allanamiento de morada y usurpación de inmuebles por comunidad ([11001](https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/Tabla.htm?path=/Datos11/l0/&file=11001.px)) y provincia ([11002](https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/Tabla.htm?path=/Datos11/l0/&file=11002.px)), desde 2010, con los datos de las policías autonómicas.
- [INE, Estadística sobre Ejecuciones Hipotecarias](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176993&menu=ultiDatos&idp=1254735576757): viviendas por titular y comunidad ([10741](https://www.ine.es/jaxiT3/Tabla.htm?t=10741)), fincas ([49281](https://www.ine.es/jaxiT3/Tabla.htm?t=49281)) y viviendas habituales de personas físicas ([24468](https://www.ine.es/jaxiT3/Tabla.htm?t=24468)).
- [INE, Encuesta a las personas sin hogar](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176817&menu=resultados&idp=1254735976608) (2005, 2012 y 2022; tablas por comunidad [54265](https://www.ine.es/jaxi/Tabla.htm?tpx=54265), [54266](https://www.ine.es/jaxi/Tabla.htm?tpx=54266), [54267](https://www.ine.es/jaxi/Tabla.htm?tpx=54267), [54270](https://www.ine.es/jaxi/Tabla.htm?tpx=54270), [54271](https://www.ine.es/jaxi/Tabla.htm?tpx=54271), [10032](https://www.ine.es/jaxi/Tabla.htm?tpx=10032), [10246](https://www.ine.es/jaxi/Tabla.htm?tpx=10246)) y [Encuesta de centros y servicios de atención a personas sin hogar](https://www.ine.es/dynt3/inebase/index.htm?padre=12717) (2018-2024; plazas [75682](https://www.ine.es/jaxi/Tabla.htm?tpx=75682), gasto medio [75678](https://www.ine.es/jaxi/Tabla.htm?tpx=75678), centros [75677](https://www.ine.es/jaxi/Tabla.htm?tpx=75677) y sus equivalentes de ediciones anteriores). Licencia del INE: reutilización libre citando la fuente.
- Eurostat, EU-SILC: [ilc_mdes06](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes06/default/table) (retrasos en el pago de la hipoteca o el alquiler) e [ilc_lvho07c](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07c/default/table) (sobrecarga del coste de la vivienda por régimen de tenencia). Licencia CC BY 4.0.
- Población: INE, padrón continuo. Hogares y viviendas: Ministerio de Vivienda y Agenda Urbana (estimación del parque) e INE, Censo de Población y Viviendas 2021 (hogares en alquiler). Euros constantes con el IPC del INE.
