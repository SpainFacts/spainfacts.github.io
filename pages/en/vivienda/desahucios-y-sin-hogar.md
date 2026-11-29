---
title: Evictions, squatting and homelessness
description: "Evictions carried out for unpaid rent or mortgage foreclosure since 2013, by region and province and per 1,000 renting households; mortgage foreclosures; illegal occupation of property; homeless people and shelter places; and difficulties paying for housing in Europe."
i18n_origen: 3344a50ba8cd
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../../../src/lib/utils.js';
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

# 🏚️ Evictions, squatting and homelessness

How many people lose their home by court order and why, how many mortgage foreclosures there are, how many illegal occupations are reported and how many people live without a home. Figures are given **per 100,000 inhabitants** or **per 1,000 households** so that years and territories of different size can be compared.

<Grid cols=4>
    <KpiCard
        title="Evictions carried out"
        value={lanz_hitos[0]?.lanz_100k_ult}
        formattedValue="{formatNumber(lanz_hitos[0]?.lanz_100k_ult, 1)} per 100,000 inhab."
        period="{lanz_hitos[0]?.anio_ult} · {formatNumber(lanz_hitos[0]?.lanz_ult, 0)} evictions"
        source="CGPJ"
        sparklineData={lanz_completos.map(d => ({...d, y: d.lanzamientos_por_100k_hab}))}
    />
    <KpiCard
        title="For unpaid rent or other lease causes"
        value={lanz_hitos[0]?.lau_pct_ult}
        formattedValue="{formatNumber(lanz_hitos[0]?.lau_pct_ult, 1)} %"
        period="of evictions in {lanz_hitos[0]?.anio_ult}"
        source="CGPJ"
        sparklineData={lanz_completos.map(d => ({...d, y: d.lau_pct}))}
    />
    <KpiCard
        title="Illegal occupation (known offences)"
        value={ocu_hitos[0]?.hab_ult}
        formattedValue="{formatNumber(ocu_hitos[0]?.hab_ult, 1)} per 100,000 inhab."
        period="{ocu_hitos[0]?.anio_ult} · {formatNumber(ocu_hitos[0]?.hechos_ult, 0)} offences"
        source="Ministry of the Interior"
        sparklineData={ocu_es.map(d => ({...d, y: d.hechos_por_100k_hab}))}
    />
    <KpiCard
        title="Homeless people using services"
        value={sh_hitos[0]?.hab_ult}
        formattedValue="{formatNumber(sh_hitos[0]?.hab_ult, 1)} per 100,000 inhab."
        period="{sh_hitos[0]?.anio_ult} · {formatNumber(sh_hitos[0]?.pers_ult, 0)} people"
        source="INE"
    />
</Grid>

## How many evictions are there?

A **lanzamiento** is the act in which the court hands the home (or premises) over to whoever is entitled to it and removes whoever occupies it: it is the eviction actually carried out. In {lanz_hitos[0]?.anio_ult} the courts carried out **{formatNumber(lanz_hitos[0]?.lanz_ult, 0)} evictions**, {formatNumber(lanz_hitos[0]?.lanz_100k_ult, 1)} per 100,000 inhabitants and {formatNumber(lanz_hitos[0]?.lanz_hog_ult, 2)} per 1,000 households. In {lanz_hitos[0]?.anio_ini}, the first year with complete data, there were {formatNumber(lanz_hitos[0]?.lanz_ini, 0)} ({formatNumber(lanz_hitos[0]?.lanz_100k_ini, 1)} per 100,000 inhabitants): a change of {formatNumber(lanz_hitos[0]?.lanz_var, 1)} %.

<BarChart
    data={lanz_causa}
    x=anio_txt
    y=por_100k
    series=causa
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="per 100,000 inhabitants"
    title="Evictions carried out by cause, per 100,000 inhabitants"
/>

Milestones affecting the series: Law 1/2013 suspended evictions from the main home of vulnerable families in mortgage foreclosures (a suspension later extended several times), and Royal Decree-law 11/2020 allowed rental evictions to be suspended for vulnerability from the pandemic onwards, with later extensions. In 2020 the standstill of the courts during the state of alarm halved evictions.

<LineChart
    data={lanz_trim_largo}
    x=fecha
    y=lanzamientos
    series=causa
    yFmt='#,##0'
    yAxisTitle="evictions in the quarter"
    title="Evictions carried out by quarter and cause"
/>

The latest published quarter ({ultimo_trim[0]?.periodo_ult}) records {formatNumber(ultimo_trim[0]?.lanz_ult, 0)} evictions, {formatNumber(ultimo_trim[0]?.lau_ult, 0)} of them under the Urban Leases Act. The 2026 quarters show a sharp fall in rental evictions and a rise in those for other causes that the CGPJ does not explain in its tables; it coincides with the start of the first-instance courts (Organic Law 1/2025), which changes how courts are organised. Those quarters should be treated with caution until the classification is confirmed to be comparable.

## For what cause?

In {lanz_hitos[0]?.anio_ini}, {formatNumber(lanz_hitos[0]?.lau_pct_ini, 1)} % of evictions came from the Urban Leases Act (unpaid rent, end of the contract) and most of the rest from mortgage foreclosures. In {lanz_hitos[0]?.anio_ult} renting accounts for {formatNumber(lanz_hitos[0]?.lau_pct_ult, 1)} %: mortgage evictions have gone from {formatNumber(lanz_hitos[0]?.eh_ini, 0)} to {formatNumber(lanz_hitos[0]?.eh_ult, 0)} a year.

<DataTable data={lanz_es}>
    <Column id=anio_txt title="Year" />
    <Column id=lanzamientos title="Evictions" fmt='#,##0' />
    <Column id=lanzamientos_por_100k_hab title="Per 100,000 inhab." fmt='0.0' />
    <Column id=lanzamientos_lau title="Rent (LAU)" fmt='#,##0' />
    <Column id=lanzamientos_eh title="Mortgage foreclosure" fmt='#,##0' />
    <Column id=lanzamientos_otros title="Other causes" fmt='#,##0' />
    <Column id=lau_pct title="% rent" fmt='0.0' />
    <Column id=lanzamientos_por_1000_hogares title="Per 1,000 households" fmt='0.00' />
</DataTable>

## By region and province

In {lanz_ccaa_hitos[0]?.anio} the region with the most evictions per inhabitant was {lanz_ccaa_hitos[0]?.ccaa_max} ({formatNumber(lanz_ccaa_hitos[0]?.max_100k, 1)} per 100,000 inhabitants) and the one with the fewest, {lanz_ccaa_hitos[0]?.ccaa_min} ({formatNumber(lanz_ccaa_hitos[0]?.min_100k, 1)}). Regional data come from the High Courts of Justice: Andalusia's includes Ceuta and Melilla, and its rate uses the population of all three.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: CGPJ"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'lanzamientos_por_100k_hab', title: 'Evictions per 100,000 inhab.', fmt: '0.0'},
        {id: 'lanzamientos_por_1000_hogares', title: 'Per 1,000 households', fmt: '0.00'},
        {id: 'lau_pct', title: '% for rent', fmt: '0.0'},
        {id: 'lanzamientos', title: 'Evictions', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={lanz_ccaa_serie}
    x=anio
    y=lanzamientos_por_100k_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="per 100,000 inhabitants"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Evictions per 100,000 inhabitants in the most populous regions"
/>

<DataTable data={lanz_ccaa} rows=17 link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=lanzamientos_por_100k_hab title="Evictions per 100,000 inhab." fmt='0.0' />
    <Column id=lanzamientos_lau_por_100k_hab title="For rent, per 100,000 inhab." fmt='0.0' />
    <Column id=lanzamientos_eh_por_100k_hab title="For mortgage, per 100,000 inhab." fmt='0.0' />
    <Column id=lanzamientos_por_1000_hogares title="Per 1,000 households" fmt='0.00' />
    <Column id=lanzamientos title="Evictions" fmt='#,##0' />
</DataTable>

## Where is a rental eviction most likely?

Own calculation from the CGPJ (evictions under the Urban Leases Act) and the INE (households living in rented homes, 2021 Census). Dividing rental evictions by renting households gives a measure of the **risk** for a tenant that does not depend on how many people own their home in each province. In Spain there were {formatNumber(lanz_hitos[0]?.lau_alq_ult, 2)} rental evictions per 1,000 renting households in {lanz_hitos[0]?.anio_ult}.

In {riesgo_hitos[0]?.anio} the province with the highest risk was {riesgo_hitos[0]?.prov_max} ({formatNumber(riesgo_hitos[0]?.max_val, 1)} per 1,000 renting households) and the lowest, {riesgo_hitos[0]?.prov_min} ({formatNumber(riesgo_hitos[0]?.min_val, 1)}).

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: CGPJ and INE (own calculation)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'lau_por_1000_hogares_alquiler', title: 'Rental evictions per 1,000 renting households', fmt: '0.0'},
        {id: 'lanzamientos_lau', title: 'Rental evictions', fmt: '#,##0'},
        {id: 'hogares_alquiler_2021', title: 'Renting households (2021 Census)', fmt: '#,##0'},
        {id: 'lanzamientos_por_100k_hab', title: 'All evictions per 100,000 inhab.', fmt: '0.0'}
    ]}
/>

A province can have a high year by chance, especially if it is small. The average of the available years is more stable:

<DataTable data={riesgo_prov_media} rows=10 search=true>
    <Column id=provincia title="Province" />
    <Column id=media title="Yearly average per 1,000 renting households" fmt='0.0' />
    <Column id=desde title="From" fmt='0' />
    <Column id=hasta title="To" fmt='0' />
</DataTable>

<DataTable data={lanz_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Province" />
    <Column id=lau_por_1000_hogares_alquiler title="For rent, per 1,000 renting households" fmt='0.0' />
    <Column id=lanzamientos_lau title="Rental evictions" fmt='#,##0' />
    <Column id=lanzamientos_por_100k_hab title="All, per 100,000 inhab." fmt='0.0' />
    <Column id=lanzamientos title="All evictions" fmt='#,##0' />
</DataTable>

The denominator is fixed (renting households on 1 January 2021): if renting has grown since then, the risk in recent years is somewhat overstated. Evictions under the Urban Leases Act also include business premises and other rented property, not only homes. Method in the repository (docs/elaboracion-propia/desahucios.md).

## Mortgage foreclosures

A mortgage foreclosure is the procedure through which the bank claims the debt by selling the mortgaged property. Not all of them end in eviction: many end in an agreement, a deed in lieu or a sale. Claims filed in the courts reached {formatNumber(eh_cgpj_hitos[0]?.max_eh, 0)} in {eh_cgpj_hitos[0]?.anio_max}; in {eh_cgpj_hitos[0]?.anio_ult} there were {formatNumber(eh_cgpj_hitos[0]?.eh_ult, 0)}.

<BarChart
    data={eh_cgpj}
    x=anio_txt
    y=ejecuciones_hipotecarias_por_100k_hab
    sort=false
    yFmt='0'
    yAxisTitle="per 100,000 inhabitants"
    title="Mortgage foreclosure claims filed (all kinds of property), per 100,000 inhabitants"
/>

The Land Registries count the foreclosures started and registered on **dwellings**. In {eh_ine_hitos[0]?.anio_ult} there were {formatNumber(eh_ine_hitos[0]?.viv_ult, 0)} ({formatNumber(eh_ine_hitos[0]?.viv_100k_ult, 1)} per 100,000 inhabitants), against {formatNumber(eh_ine_hitos[0]?.viv_ini, 0)} in {eh_ine_hitos[0]?.anio_ini}. Of them, {formatNumber(eh_ine_hitos[0]?.hab_ult, 0)} were the main home of a natural person ({formatNumber(eh_ine_hitos[0]?.hab_ini, 0)} in {eh_ine_hitos[0]?.anio_ini}); {formatNumber(eh_ine_hitos[0]?.pf_pct_ult, 1)} % of the total belonged to a natural person.

<BarChart
    data={eh_ine_largo}
    x=anio
    y=viviendas
    series=tipo
    type=stacked
    sort=false
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="dwellings"
    title="Dwellings with a mortgage foreclosure started, by owner"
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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'viviendas_por_100k_hab', title: 'Dwellings foreclosed per 100,000 inhab.', fmt: '0.0'},
        {id: 'viviendas_por_1000_hogares', title: 'Per 1,000 households', fmt: '0.00'},
        {id: 'persona_fisica_pct', title: '% natural persons', fmt: '0.0'},
        {id: 'viviendas', title: 'Dwellings', fmt: '#,##0'}
    ]}
/>

<DataTable data={eh_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=viviendas_por_100k_hab title="Dwellings foreclosed per 100,000 inhab." fmt='0.0' />
    <Column id=viviendas_persona_fisica_por_100k_hab title="Of natural persons, per 100,000 inhab." fmt='0.0' />
    <Column id=viviendas_por_1000_hogares title="Per 1,000 households" fmt='0.00' />
    <Column id=viviendas title="Dwellings" fmt='#,##0' />
</DataTable>

Household insolvency proceedings (non-business natural persons), the other court route out of over-indebtedness, are in [Businesses](/en/economia/empresas).

## Illegal occupation

In {ocu_hitos[0]?.anio_ult} the police knew of **{formatNumber(ocu_hitos[0]?.hechos_ult, 0)} offences of breaking into a dwelling or usurping property**: {formatNumber(ocu_hitos[0]?.hab_ult, 1)} per 100,000 inhabitants and {formatNumber(ocu_hitos[0]?.viv_ult, 1)} per 100,000 dwellings. In {ocu_hitos[0]?.anio_ini} there were {formatNumber(ocu_hitos[0]?.hechos_ini, 0)} ({formatNumber(ocu_hitos[0]?.hab_ini, 1)} per 100,000 inhabitants); the peak of the series was {ocu_hitos[0]?.anio_max}, with {formatNumber(ocu_hitos[0]?.hechos_max, 0)}.

<LineChart
    data={ocu_es}
    x=anio
    y=hechos_por_100k_hab
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="per 100,000 inhabitants"
    title="Known offences of breaking into a dwelling and usurpation, per 100,000 inhabitants"
/>

These are reported or discovered offences, not proven occupations, and the Ministry of the Interior gives them together: **allanamiento** is entering or staying in someone else's main home (or second home, according to recent case law) and **usurpación** is occupying property that is nobody's dwelling (an empty home, premises, a plot). The statistics do not separate homes from other property.

In {ocu_hitos[0]?.anio_ult} the region with the most offences per inhabitant was {ocu_ccaa_hitos[0]?.ccaa_max} ({formatNumber(ocu_ccaa_hitos[0]?.max_val, 1)} per 100,000 inhabitants) and the one with the fewest, {ocu_ccaa_hitos[0]?.ccaa_min} ({formatNumber(ocu_ccaa_hitos[0]?.min_val, 1)}).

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry of the Interior"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'hechos_por_100k_hab', title: 'Offences per 100,000 inhab.', fmt: '0.0'},
        {id: 'hechos_por_100k_viviendas', title: 'Offences per 100,000 dwellings', fmt: '0.0'},
        {id: 'hechos', title: 'Known offences', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={ocu_ccaa_serie}
    x=anio
    y=hechos_por_100k_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="per 100,000 inhabitants"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Breaking into dwellings and usurpation per 100,000 inhabitants, most populous regions"
/>

### In the courts

Since 2018 a private owner, a non-profit or a public body with social housing can ask for the immediate recovery of an occupied home through a **summary possession claim** (Law 5/2018). In {verbales_hitos[0]?.anio_ult} {formatNumber(verbales_hitos[0]?.ult, 0)} were filed, against {formatNumber(verbales_hitos[0]?.ini, 0)} in {verbales_hitos[0]?.anio_ini}. Owners can also use the criminal route (a complaint) or other civil procedures, which are not counted here.

<BarChart
    data={verbales_es}
    x=anio_txt
    y=verbales_ocupacion_por_100k_hab
    sort=false
    yFmt='0.0'
    yAxisTitle="per 100,000 inhabitants"
    title="Summary claims for illegal occupation of homes filed, per 100,000 inhabitants"
/>

<DataTable data={ocu_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=hechos_por_100k_hab title="Known offences per 100,000 inhab." fmt='0.0' />
    <Column id=hechos_por_100k_viviendas title="Per 100,000 dwellings" fmt='0.0' />
    <Column id=hechos title="Known offences" fmt='#,##0' />
    <Column id=verbales_ocupacion_por_100k_hab title="Summary claims per 100,000 inhab." fmt='0.0' />
    <Column id=verbales_ocupacion title="Summary claims" fmt='#,##0' />
</DataTable>

Other offences are in [Crime](/en/sociedad/criminalidad) and the workload of the courts in [Justice and prisons](/en/sociedad/justicia-y-prisiones).

## How many people are homeless?

The INE estimated **{formatNumber(sh_hitos[0]?.pers_ult, 0)} homeless people** in {sh_hitos[0]?.anio_ult} who used shelters or soup kitchens: {formatNumber(sh_hitos[0]?.hab_ult, 1)} per 100,000 inhabitants, against {formatNumber(sh_hitos[0]?.hab_ini, 1)} in {sh_hitos[0]?.anio_ini}. The survey only covers municipalities with more than 20,000 inhabitants and people who use those services: those sleeping rough who do not go to them are not counted.

<BarChart
    data={sh_sexo}
    x=anio_txt
    y=personas_por_100k_hab
    series=sexo
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="per 100,000 inhabitants"
    title="Homeless people per 100,000 inhabitants, by sex"
/>

Women were {formatNumber(sh_perfil[0]?.mujeres_pct, 1)} % and foreigners {formatNumber(sh_perfil[0]?.extranjeros_pct, 1)} %. {formatNumber(sh_perfil[0]?.mas3_pct, 1)} % had been without a home of their own for more than three years.

<Grid cols=2>
<BarChart
    data={sh_edad}
    x=edad
    y=personas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% of homeless people"
    title="By age (%, 2022)"
/>
<BarChart
    data={sh_tiempo}
    x=tiempo
    y=personas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% of homeless people"
    title="Time without a home of their own (%, 2022)"
/>
</Grid>

<BarChart
    data={sh_nac}
    x=nacionalidad
    y=personas_pct
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% of homeless people"
    title="By nationality (%, 2022; continents break down «Extranjera»)"
/>

### Why did they lose their accommodation?

Each person could give several reasons. {formatNumber(sh_perfil[0]?.desahucio_pct, 1)} % said they had been evicted, {formatNumber(sh_perfil[0]?.nopago_pct, 1)} % that they could no longer pay for their accommodation and {formatNumber(sh_perfil[0]?.trabajo_pct, 1)} % that they had lost their job.

<BarChart
    data={sh_motivo}
    x=motivo
    y=personas_pct
    swapXY=true
    yFmt='0.0'
    yAxisTitle="% of homeless people (multiple answers)"
    title="Reasons for leaving their previous accommodation (%, 2022)"
/>

### By region

The region is that of the centre where the interview took place, not the region of origin. In small regions the sampling error is high.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'personas_por_100k_hab', title: 'Homeless people per 100,000 inhab.', fmt: '0.0'},
        {id: 'personas', title: 'Homeless people', fmt: '#,##0'},
        {id: 'plazas_por_100_sin_hogar', title: 'Shelter places per 100 people', fmt: '0'}
    ]}
/>

## Shelters and places

In {centros_hitos[0]?.anio_ult} centres for homeless people offered an average of **{formatNumber(centros_hitos[0]?.plazas_ult, 0)} accommodation places** ({formatNumber(centros_hitos[0]?.plazas_100k_ult, 1)} per 100,000 inhabitants), {formatNumber(centros_hitos[0]?.ocup_ult, 1)} % occupied. Their spending is estimated at {formatNumber(centros_hitos[0]?.gasto_ult, 0)} million euros at {centros_hitos[0]?.anio_base} prices ({formatNumber(centros_hitos[0]?.gasto_hab_ult, 2)} euros per inhabitant, adjusted for inflation). The 2024 edition extended the survey to centres for people in residential exclusion, so the jump from 2022 is partly due to the change in scope.

<BarChart
    data={centros_es}
    x=anio_txt
    y=plazas_por_100k_hab
    sort=false
    yFmt='0.0'
    yAxisTitle="places per 100,000 inhabitants"
    title="Accommodation places for homeless people per 100,000 inhabitants"
/>

<BarChart
    data={centros_es}
    x=anio_txt
    y=gasto_eur_hab_real
    sort=false
    yFmt='0.00'
    yAxisTitle="euros per inhabitant, adjusted for inflation"
    title="Spending of centres for homeless people per inhabitant (constant euros)"
/>

### Are there places for everyone?

Own calculation from the two INE surveys of 2022: existing accommodation places per 100 estimated homeless people. In Spain there were {formatNumber(centros_hitos[0]?.plazas_100_sh_2022, 1)} places per 100 people. By region it ranges from {formatNumber(plazas_hitos[0]?.min_val, 1)} in {plazas_hitos[0]?.ccaa_min} to {formatNumber(plazas_hitos[0]?.max_val, 1)} in {plazas_hitos[0]?.ccaa_max}. The two surveys do not cover the same ground (the people survey only municipalities over 20,000 inhabitants; the centres survey, all of them), so the ratio is indicative.

<BarChart
    data={plazas_ccaa}
    x=comunidad
    y=plazas_por_100_sin_hogar
    swapXY=true
    yFmt='0'
    yAxisTitle="places per 100 homeless people"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Accommodation places per 100 homeless people, 2022 (own calculation)"
/>

<DataTable data={plazas_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=plazas_por_100_sin_hogar title="Places per 100 homeless people" fmt='0.0' />
    <Column id=plazas_existentes title="Places" fmt='#,##0' />
    <Column id=personas_sin_hogar title="Homeless people" fmt='#,##0' />
    <Column id=ocupacion_pct title="% occupancy" fmt='0.0' />
    <Column id=plazas_por_100k_hab title="Places per 100,000 inhab." fmt='0.0' />
    <Column id=gasto_eur_hab_real title="Spending per inhabitant (constant €)" fmt='0.00' />
</DataTable>

## Spain compared with Europe

Eurostat does not publish evictions or homelessness with a common method, but it does publish how many people fall behind on their mortgage or rent. In {ue_hitos[0]?.anio_ult} this applied to {formatNumber(ue_hitos[0]?.es_ret, 1)} % of the population of Spain, against {formatNumber(ue_hitos[0]?.ue_ret, 1)} % on average in the EU; among people below the poverty line, {formatNumber(ue_hitos[0]?.es_ret_pobres, 1)} %.

<BarChart
    data={ue_retrasos}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% of the population"
    seriesColors={{'España': '#dc2626', 'UE-27': '#64748b', 'Otros países': '#93c5fd'}}
    title="Population in arrears on mortgage or rent, EU countries (%, latest year)"
/>

<LineChart
    data={ue_retrasos_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% of the population"
    title="Arrears on mortgage or rent: Spain and reference countries (%)"
/>

People renting at market price bear the cost most: in Spain {formatNumber(ue_hitos[0]?.es_sob_alq, 1)} % of market-rate tenants spend more than 40 % of their income on housing (EU: {formatNumber(ue_hitos[0]?.ue_sob_alq, 1)} %), against {formatNumber(ue_hitos[0]?.es_sob_hip, 1)} % of those paying a mortgage.

<BarChart
    data={ue_tenencia_es}
    x=regimen
    y=valor
    swapXY=true
    yFmt='0.0'
    yAxisTitle="% of the population"
    title="Spain: housing cost overburden by tenure status (%, latest year)"
/>

<LineChart
    data={ue_sobrecarga_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% of market-rate tenants"
    title="Housing cost overburden of tenants at market price (%)"
/>

More on housing: [stock and tenure](/en/vivienda/parque-y-tenencia), [renting](/en/vivienda/alquiler), [affordability](/en/vivienda/esfuerzo) and [public housing](/en/vivienda/vivienda-publica).

---

**Sources:**

- [CGPJ, «Efecto de la crisis en los órganos judiciales»](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/Efecto-de-la-Crisis-en-los-organos-judiciales/): evictions carried out by cause (national quarterly series since 2013), mortgage foreclosures filed (since 2007), summary possession claims for illegal occupation of homes, by High Court of Justice (since 2020) and by province (since 2021). The comprehensive figure is that of the first-instance courts; the common services do not cover every judicial district. Reuse with attribution.
- [Ministry of the Interior, Crime Statistics Portal](https://estadisticasdecriminalidad.ses.mir.es/): known offences of breaking into a dwelling and usurpation of property by region ([11001](https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/Tabla.htm?path=/Datos11/l0/&file=11001.px)) and province ([11002](https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/Tabla.htm?path=/Datos11/l0/&file=11002.px)), since 2010, including regional police data.
- [INE, Mortgage Foreclosure Statistics](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176993&menu=ultiDatos&idp=1254735576757): dwellings by owner and region ([10741](https://www.ine.es/jaxiT3/Tabla.htm?t=10741)), properties ([49281](https://www.ine.es/jaxiT3/Tabla.htm?t=49281)) and main homes of natural persons ([24468](https://www.ine.es/jaxiT3/Tabla.htm?t=24468)).
- [INE, Survey on homeless people](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176817&menu=resultados&idp=1254735976608) (2005, 2012 and 2022; regional tables [54265](https://www.ine.es/jaxi/Tabla.htm?tpx=54265), [54266](https://www.ine.es/jaxi/Tabla.htm?tpx=54266), [54267](https://www.ine.es/jaxi/Tabla.htm?tpx=54267), [54270](https://www.ine.es/jaxi/Tabla.htm?tpx=54270), [54271](https://www.ine.es/jaxi/Tabla.htm?tpx=54271), [10032](https://www.ine.es/jaxi/Tabla.htm?tpx=10032), [10246](https://www.ine.es/jaxi/Tabla.htm?tpx=10246)) and [Survey on centres and services for homeless people](https://www.ine.es/dynt3/inebase/index.htm?padre=12717) (2018-2024; places [75682](https://www.ine.es/jaxi/Tabla.htm?tpx=75682), average spending [75678](https://www.ine.es/jaxi/Tabla.htm?tpx=75678), centres [75677](https://www.ine.es/jaxi/Tabla.htm?tpx=75677) and their equivalents in earlier editions). INE licence: free reuse with attribution.
- Eurostat, EU-SILC: [ilc_mdes06](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes06/default/table) (arrears on mortgage or rent) and [ilc_lvho07c](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07c/default/table) (housing cost overburden by tenure status). CC BY 4.0 licence.
- Population: INE, continuous register. Households and dwellings: Ministry of Housing and Urban Agenda (housing stock estimate) and INE, 2021 Population and Housing Census (renting households). Constant euros with the INE CPI.
