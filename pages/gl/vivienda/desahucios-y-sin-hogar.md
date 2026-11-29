---
title: Desafiuzamentos, ocupacións e persoas sen fogar
description: "Desafiuzamentos practicados por impagamento do aluguer ou por execución hipotecaria desde 2013, por comunidade e provincia e por cada 1.000 fogares de aluguer; execucións hipotecarias; ocupación ilegal de inmobles; persoas sen fogar e prazas de aloxamento; e dificultades para pagar a vivenda en Europa."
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

# 🏚️ Desafiuzamentos, ocupacións e persoas sen fogar

Cantas persoas perden a súa vivenda por orde xudicial e por que causa, cantas execucións hipotecarias hai, cantas ocupacións ilegais se denuncian e cantas persoas viven sen fogar. As cifras van **por 100.000 habitantes** ou **por 1.000 fogares** para comparar anos e territorios de distinto tamaño.

<Grid cols=4>
    <KpiCard
        title="Desafiuzamentos practicados"
        value={lanz_hitos[0]?.lanz_100k_ult}
        formattedValue="{formatNumber(lanz_hitos[0]?.lanz_100k_ult, 1)} por 100.000 hab."
        period="{lanz_hitos[0]?.anio_ult} · {formatNumber(lanz_hitos[0]?.lanz_ult, 0)} lanzamentos"
        source="CGPJ"
        sparklineData={lanz_completos.map(d => ({...d, y: d.lanzamientos_por_100k_hab}))}
    />
    <KpiCard
        title="Por impagamento ou outras causas do aluguer"
        value={lanz_hitos[0]?.lau_pct_ult}
        formattedValue="{formatNumber(lanz_hitos[0]?.lau_pct_ult, 1)} %"
        period="dos desafiuzamentos en {lanz_hitos[0]?.anio_ult}"
        source="CGPJ"
        sparklineData={lanz_completos.map(d => ({...d, y: d.lau_pct}))}
    />
    <KpiCard
        title="Ocupación ilegal (feitos coñecidos)"
        value={ocu_hitos[0]?.hab_ult}
        formattedValue="{formatNumber(ocu_hitos[0]?.hab_ult, 1)} por 100.000 hab."
        period="{ocu_hitos[0]?.anio_ult} · {formatNumber(ocu_hitos[0]?.hechos_ult, 0)} feitos"
        source="Ministerio do Interior"
        sparklineData={ocu_es.map(d => ({...d, y: d.hechos_por_100k_hab}))}
    />
    <KpiCard
        title="Persoas sen fogar atendidas"
        value={sh_hitos[0]?.hab_ult}
        formattedValue="{formatNumber(sh_hitos[0]?.hab_ult, 1)} por 100.000 hab."
        period="{sh_hitos[0]?.anio_ult} · {formatNumber(sh_hitos[0]?.pers_ult, 0)} persoas"
        source="INE"
    />
</Grid>

## Cantos desafiuzamentos hai?

Un **lanzamento** é o acto en que o xulgado entrega a vivenda (ou o local) a quen ten dereito a ela e desaloxa a quen a ocupa: é o desafiuzamento executado. En {lanz_hitos[0]?.anio_ult} os xulgados practicaron **{formatNumber(lanz_hitos[0]?.lanz_ult, 0)} lanzamentos**, {formatNumber(lanz_hitos[0]?.lanz_100k_ult, 1)} por cada 100.000 habitantes e {formatNumber(lanz_hitos[0]?.lanz_hog_ult, 2)} por cada 1.000 fogares. En {lanz_hitos[0]?.anio_ini}, primeiro ano con datos completos, foron {formatNumber(lanz_hitos[0]?.lanz_ini, 0)} ({formatNumber(lanz_hitos[0]?.lanz_100k_ini, 1)} por 100.000 habitantes): unha variación do {formatNumber(lanz_hitos[0]?.lanz_var, 1)} %.

<BarChart
    data={lanz_causa}
    x=anio_txt
    y=por_100k
    series=causa
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    title="Desafiuzamentos practicados por causa, por 100.000 habitantes"
/>

Fitos que afectan á serie: a Lei 1/2013 suspendeu os lanzamentos da vivenda habitual de familias vulnerables en execucións hipotecarias (suspensión prorrogada despois varias veces), e o Real decreto lei 11/2020 permitiu suspender por vulnerabilidade os desafiuzamentos de aluguer desde a pandemia, con prórrogas posteriores. En 2020 a paralización dos xulgados durante o estado de alarma reduciu os lanzamentos á metade.

<LineChart
    data={lanz_trim_largo}
    x=fecha
    y=lanzamientos
    series=causa
    yFmt='#,##0'
    yAxisTitle="lanzamentos no trimestre"
    title="Desafiuzamentos practicados por trimestre e causa"
/>

O último trimestre publicado ({ultimo_trim[0]?.periodo_ult}) rexistra {formatNumber(ultimo_trim[0]?.lanz_ult, 0)} lanzamentos, {formatNumber(ultimo_trim[0]?.lau_ult, 0)} deles pola Lei de arrendamentos urbanos. Os trimestres de 2026 mostran unha caída forte dos lanzamentos por aluguer e unha subida dos doutras causas que o CGPJ non explica nas súas táboas; coincide coa posta en marcha dos tribunais de instancia (Lei orgánica 1/2025), que cambia a organización dos xulgados. Convén tomar eses trimestres con cautela ata que se confirme que a clasificación é comparable.

## Por que causa?

En {lanz_hitos[0]?.anio_ini} o {formatNumber(lanz_hitos[0]?.lau_pct_ini, 1)} % dos desafiuzamentos viña da Lei de arrendamentos urbanos (impagamento do aluguer, fin do contrato) e o resto, sobre todo, de execucións hipotecarias. En {lanz_hitos[0]?.anio_ult} o aluguer explica o {formatNumber(lanz_hitos[0]?.lau_pct_ult, 1)} %: os desafiuzamentos por hipoteca pasaron de {formatNumber(lanz_hitos[0]?.eh_ini, 0)} a {formatNumber(lanz_hitos[0]?.eh_ult, 0)} ao ano.

<DataTable data={lanz_es}>
    <Column id=anio_txt title="Ano" />
    <Column id=lanzamientos title="Desafiuzamentos" fmt='#,##0' />
    <Column id=lanzamientos_por_100k_hab title="Por 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_lau title="Aluguer (LAU)" fmt='#,##0' />
    <Column id=lanzamientos_eh title="Execución hipotecaria" fmt='#,##0' />
    <Column id=lanzamientos_otros title="Outras causas" fmt='#,##0' />
    <Column id=lau_pct title="% aluguer" fmt='0.0' />
    <Column id=lanzamientos_por_1000_hogares title="Por 1.000 fogares" fmt='0.00' />
</DataTable>

## Por comunidade e provincia

En {lanz_ccaa_hitos[0]?.anio} a comunidade con máis desafiuzamentos por habitante foi {lanz_ccaa_hitos[0]?.ccaa_max} ({formatNumber(lanz_ccaa_hitos[0]?.max_100k, 1)} por 100.000 habitantes) e a que menos, {lanz_ccaa_hitos[0]?.ccaa_min} ({formatNumber(lanz_ccaa_hitos[0]?.min_100k, 1)}). Os datos por comunidade son dos tribunais superiores de xustiza: o de Andalucía inclúe Ceuta e Melilla, e a súa taxa calcúlase coa poboación das tres.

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
        {id: 'lanzamientos_por_100k_hab', title: 'Desafiuzamentos por 100.000 hab.', fmt: '0.0'},
        {id: 'lanzamientos_por_1000_hogares', title: 'Por 1.000 fogares', fmt: '0.00'},
        {id: 'lau_pct', title: '% por aluguer', fmt: '0.0'},
        {id: 'lanzamientos', title: 'Desafiuzamentos', fmt: '#,##0'}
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
    title="Desafiuzamentos por 100.000 habitantes nas comunidades máis poboadas"
/>

<DataTable data={lanz_ccaa} rows=17 link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=lanzamientos_por_100k_hab title="Desafiuzamentos por 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_lau_por_100k_hab title="Por aluguer, por 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_eh_por_100k_hab title="Por hipoteca, por 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_por_1000_hogares title="Por 1.000 fogares" fmt='0.00' />
    <Column id=lanzamientos title="Desafiuzamentos" fmt='#,##0' />
</DataTable>

## Onde é máis probable un desafiuzamento por aluguer?

Elaboración propia a partir do CGPJ (lanzamentos pola Lei de arrendamentos urbanos) e do INE (fogares que viven de aluguer, Censo de 2021). Dividir os desafiuzamentos por aluguer entre os fogares que viven de aluguer dá unha medida do **risco** para un inquilino, que non depende de canta xente vive en propiedade en cada provincia. En España saen {formatNumber(lanz_hitos[0]?.lau_alq_ult, 2)} desafiuzamentos por aluguer por cada 1.000 fogares de aluguer en {lanz_hitos[0]?.anio_ult}.

En {riesgo_hitos[0]?.anio} a provincia con máis risco foi {riesgo_hitos[0]?.prov_max} ({formatNumber(riesgo_hitos[0]?.max_val, 1)} por 1.000 fogares de aluguer) e a que menos, {riesgo_hitos[0]?.prov_min} ({formatNumber(riesgo_hitos[0]?.min_val, 1)}).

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
        {id: 'lau_por_1000_hogares_alquiler', title: 'Desafiuzamentos por aluguer por 1.000 fogares de aluguer', fmt: '0.0'},
        {id: 'lanzamientos_lau', title: 'Desafiuzamentos por aluguer', fmt: '#,##0'},
        {id: 'hogares_alquiler_2021', title: 'Fogares de aluguer (Censo 2021)', fmt: '#,##0'},
        {id: 'lanzamientos_por_100k_hab', title: 'Todos os desafiuzamentos por 100.000 hab.', fmt: '0.0'}
    ]}
/>

Unha provincia pode ter un ano alto por casualidade, sobre todo se é pequena. A media dos anos dispoñibles é máis estable:

<DataTable data={riesgo_prov_media} rows=10 search=true>
    <Column id=provincia title="Provincia" />
    <Column id=media title="Media anual por 1.000 fogares de aluguer" fmt='0.0' />
    <Column id=desde title="Desde" fmt='0' />
    <Column id=hasta title="Ata" fmt='0' />
</DataTable>

<DataTable data={lanz_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Provincia" />
    <Column id=lau_por_1000_hogares_alquiler title="Por aluguer, por 1.000 fogares de aluguer" fmt='0.0' />
    <Column id=lanzamientos_lau title="Desafiuzamentos por aluguer" fmt='#,##0' />
    <Column id=lanzamientos_por_100k_hab title="Todos, por 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos title="Todos os desafiuzamentos" fmt='#,##0' />
</DataTable>

O denominador é fixo (fogares de aluguer a 1 de xaneiro de 2021): se o aluguer creceu desde entón, o risco dos últimos anos está algo sobreestimado. Os lanzamentos pola LAU inclúen tamén locais e outros inmobles alugados, non só vivendas. Método no repositorio (docs/elaboracion-propia/desahucios.md).

## Execucións hipotecarias

Unha execución hipotecaria é o procedemento co que o banco reclama a débeda vendendo o inmoble hipotecado. Non todas acaban en desafiuzamento: moitas rematan en acordo, dación en pagamento ou venda. As demandas presentadas nos xulgados chegaron a {formatNumber(eh_cgpj_hitos[0]?.max_eh, 0)} en {eh_cgpj_hitos[0]?.anio_max}; en {eh_cgpj_hitos[0]?.anio_ult} foron {formatNumber(eh_cgpj_hitos[0]?.eh_ult, 0)}.

<BarChart
    data={eh_cgpj}
    x=anio_txt
    y=ejecuciones_hipotecarias_por_100k_hab
    sort=false
    yFmt='0'
    yAxisTitle="por 100.000 habitantes"
    title="Demandas de execución hipotecaria presentadas (todo tipo de fincas), por 100.000 habitantes"
/>

Os rexistros da propiedade contan as execucións que se inician e inscriben sobre **vivendas**. En {eh_ine_hitos[0]?.anio_ult} foron {formatNumber(eh_ine_hitos[0]?.viv_ult, 0)} ({formatNumber(eh_ine_hitos[0]?.viv_100k_ult, 1)} por 100.000 habitantes), fronte a {formatNumber(eh_ine_hitos[0]?.viv_ini, 0)} en {eh_ine_hitos[0]?.anio_ini}. Delas, {formatNumber(eh_ine_hitos[0]?.hab_ult, 0)} eran a vivenda habitual dunha persoa física ({formatNumber(eh_ine_hitos[0]?.hab_ini, 0)} en {eh_ine_hitos[0]?.anio_ini}); o {formatNumber(eh_ine_hitos[0]?.pf_pct_ult, 1)} % do total tiña como titular unha persoa física.

<BarChart
    data={eh_ine_largo}
    x=anio
    y=viviendas
    series=tipo
    type=stacked
    sort=false
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="vivendas"
    title="Vivendas con execución hipotecaria iniciada, por titular"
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
        {id: 'viviendas_por_100k_hab', title: 'Vivendas con execución por 100.000 hab.', fmt: '0.0'},
        {id: 'viviendas_por_1000_hogares', title: 'Por 1.000 fogares', fmt: '0.00'},
        {id: 'persona_fisica_pct', title: '% de persoas físicas', fmt: '0.0'},
        {id: 'viviendas', title: 'Vivendas', fmt: '#,##0'}
    ]}
/>

<DataTable data={eh_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=viviendas_por_100k_hab title="Vivendas con execución por 100.000 hab." fmt='0.0' />
    <Column id=viviendas_persona_fisica_por_100k_hab title="De persoas físicas, por 100.000 hab." fmt='0.0' />
    <Column id=viviendas_por_1000_hogares title="Por 1.000 fogares" fmt='0.00' />
    <Column id=viviendas title="Vivendas" fmt='#,##0' />
</DataTable>

Os concursos de acredores de familias (persoas naturais non empresarias), a outra saída xudicial ao sobreendebedamento, están en [Empresas](/gl/economia/empresas).

## Ocupación ilegal

As forzas de seguridade coñeceron en {ocu_hitos[0]?.anio_ult} **{formatNumber(ocu_hitos[0]?.hechos_ult, 0)} feitos de allanamento de morada ou usurpación de inmobles**: {formatNumber(ocu_hitos[0]?.hab_ult, 1)} por cada 100.000 habitantes e {formatNumber(ocu_hitos[0]?.viv_ult, 1)} por cada 100.000 vivendas. En {ocu_hitos[0]?.anio_ini} foron {formatNumber(ocu_hitos[0]?.hechos_ini, 0)} ({formatNumber(ocu_hitos[0]?.hab_ini, 1)} por 100.000 habitantes); o máximo da serie foi {ocu_hitos[0]?.anio_max}, con {formatNumber(ocu_hitos[0]?.hechos_max, 0)}.

<LineChart
    data={ocu_es}
    x=anio
    y=hechos_por_100k_hab
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    title="Feitos coñecidos de allanamento de morada e usurpación, por 100.000 habitantes"
/>

Son feitos denunciados ou descubertos, non ocupacións comprobadas, e o Ministerio do Interior dáos xuntos: o **allanamento** é entrar ou quedar na vivenda habitual doutra persoa (ou na súa segunda residencia, segundo a xurisprudencia recente) e a **usurpación** é ocupar un inmoble que non é morada de ninguén (unha vivenda baleira, un local, un soar). A estatística non separa as vivendas doutros inmobles.

En {ocu_hitos[0]?.anio_ult} a comunidade con máis feitos por habitante foi {ocu_ccaa_hitos[0]?.ccaa_max} ({formatNumber(ocu_ccaa_hitos[0]?.max_val, 1)} por 100.000 habitantes) e a que menos, {ocu_ccaa_hitos[0]?.ccaa_min} ({formatNumber(ocu_ccaa_hitos[0]?.min_val, 1)}).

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio do Interior"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'hechos_por_100k_hab', title: 'Feitos por 100.000 hab.', fmt: '0.0'},
        {id: 'hechos_por_100k_viviendas', title: 'Feitos por 100.000 vivendas', fmt: '0.0'},
        {id: 'hechos', title: 'Feitos coñecidos', fmt: '#,##0'}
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
    title="Allanamento e usurpación por 100.000 habitantes, comunidades máis poboadas"
/>

### Nos xulgados

Desde 2018 o propietario particular, unha entidade sen ánimo de lucro ou unha administración con vivenda social poden pedir a recuperación inmediata da vivenda ocupada cun **xuízo verbal posesorio** (Lei 5/2018). En {verbales_hitos[0]?.anio_ult} presentáronse {formatNumber(verbales_hitos[0]?.ult, 0)}, fronte a {formatNumber(verbales_hitos[0]?.ini, 0)} en {verbales_hitos[0]?.anio_ini}. Os propietarios tamén poden ir pola vía penal (denuncia) ou por outros procedementos civís, que non se contan aquí.

<BarChart
    data={verbales_es}
    x=anio_txt
    y=verbales_ocupacion_por_100k_hab
    sort=false
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    title="Xuízos verbais por ocupación ilegal de vivendas presentados, por 100.000 habitantes"
/>

<DataTable data={ocu_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=hechos_por_100k_hab title="Feitos coñecidos por 100.000 hab." fmt='0.0' />
    <Column id=hechos_por_100k_viviendas title="Por 100.000 vivendas" fmt='0.0' />
    <Column id=hechos title="Feitos coñecidos" fmt='#,##0' />
    <Column id=verbales_ocupacion_por_100k_hab title="Xuízos verbais por 100.000 hab." fmt='0.0' />
    <Column id=verbales_ocupacion title="Xuízos verbais" fmt='#,##0' />
</DataTable>

O resto de delitos está en [Criminalidade](/gl/sociedad/criminalidad) e a carga dos xulgados en [Xustiza e prisións](/gl/sociedad/justicia-y-prisiones).

## Cantas persoas viven sen fogar?

O INE estimou en {sh_hitos[0]?.anio_ult} **{formatNumber(sh_hitos[0]?.pers_ult, 0)} persoas sen fogar** que usaban centros de aloxamento ou comedores sociais: {formatNumber(sh_hitos[0]?.hab_ult, 1)} por cada 100.000 habitantes, fronte a {formatNumber(sh_hitos[0]?.hab_ini, 1)} en {sh_hitos[0]?.anio_ini}. A enquisa só cobre os concellos de máis de 20.000 habitantes e a quen usa eses servizos: quen dorme na rúa sen acudir a eles non está contado.

<BarChart
    data={sh_sexo}
    x=anio_txt
    y=personas_por_100k_hab
    series=sexo
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    title="Persoas sen fogar por 100.000 habitantes, por sexo"
/>

O {formatNumber(sh_perfil[0]?.mujeres_pct, 1)} % eran mulleres e o {formatNumber(sh_perfil[0]?.extranjeros_pct, 1)} % estranxeiros. O {formatNumber(sh_perfil[0]?.mas3_pct, 1)} % levaba máis de tres anos sen un aloxamento propio.

<Grid cols=2>
<BarChart
    data={sh_edad}
    x=edad
    y=personas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% das persoas sen fogar"
    title="Por idade (%, 2022)"
/>
<BarChart
    data={sh_tiempo}
    x=tiempo
    y=personas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% das persoas sen fogar"
    title="Tempo sen aloxamento propio (%, 2022)"
/>
</Grid>

<BarChart
    data={sh_nac}
    x=nacionalidad
    y=personas_pct
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% das persoas sen fogar"
    title="Por nacionalidade (%, 2022; os continentes desagregan «Extranjera»)"
/>

### Por que perderon o aloxamento?

Cada persoa podía dar varios motivos. O {formatNumber(sh_perfil[0]?.desahucio_pct, 1)} % dixo que o desafiuzaran, o {formatNumber(sh_perfil[0]?.nopago_pct, 1)} % que non puido seguir pagando o aloxamento e o {formatNumber(sh_perfil[0]?.trabajo_pct, 1)} % que perdeu o traballo.

<BarChart
    data={sh_motivo}
    x=motivo
    y=personas_pct
    swapXY=true
    yFmt='0.0'
    yAxisTitle="% das persoas sen fogar (resposta múltiple)"
    title="Motivos polos que deixaron o aloxamento que tiñan (%, 2022)"
/>

### Por comunidade

A comunidade é a do centro onde se fixo a entrevista, non a de orixe. Nas comunidades pequenas o erro de mostraxe é alto.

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
        {id: 'personas_por_100k_hab', title: 'Persoas sen fogar por 100.000 hab.', fmt: '0.0'},
        {id: 'personas', title: 'Persoas sen fogar', fmt: '#,##0'},
        {id: 'plazas_por_100_sin_hogar', title: 'Prazas de aloxamento por 100 persoas', fmt: '0'}
    ]}
/>

## Centros e prazas de aloxamento

Os centros de atención a persoas sen fogar ofrecían en {centros_hitos[0]?.anio_ult} unha media de **{formatNumber(centros_hitos[0]?.plazas_ult, 0)} prazas de aloxamento** ({formatNumber(centros_hitos[0]?.plazas_100k_ult, 1)} por 100.000 habitantes), ocupadas nun {formatNumber(centros_hitos[0]?.ocup_ult, 1)} %. O seu gasto estímase en {formatNumber(centros_hitos[0]?.gasto_ult, 0)} millóns de euros de {centros_hitos[0]?.anio_base} ({formatNumber(centros_hitos[0]?.gasto_hab_ult, 2)} euros por habitante, descontada a inflación). A edición de 2024 ampliou a enquisa aos centros de exclusión residencial, polo que o salto respecto a 2022 débese en parte ao cambio de alcance.

<BarChart
    data={centros_es}
    x=anio_txt
    y=plazas_por_100k_hab
    sort=false
    yFmt='0.0'
    yAxisTitle="prazas por 100.000 habitantes"
    title="Prazas de aloxamento para persoas sen fogar por 100.000 habitantes"
/>

<BarChart
    data={centros_es}
    x=anio_txt
    y=gasto_eur_hab_real
    sort=false
    yFmt='0.00'
    yAxisTitle="euros por habitante, descontada a inflación"
    title="Gasto dos centros de atención a persoas sen fogar por habitante (euros constantes)"
/>

### Hai prazas para todos?

Elaboración propia a partir das dúas enquisas do INE de 2022: prazas de aloxamento existentes por cada 100 persoas sen fogar estimadas. En España había {formatNumber(centros_hitos[0]?.plazas_100_sh_2022, 1)} prazas por cada 100 persoas. Por comunidade vai de {formatNumber(plazas_hitos[0]?.min_val, 1)} en {plazas_hitos[0]?.ccaa_min} a {formatNumber(plazas_hitos[0]?.max_val, 1)} en {plazas_hitos[0]?.ccaa_max}. As dúas enquisas non cobren o mesmo (a de persoas, só concellos de máis de 20.000 habitantes; a de centros, todos), así que a ratio é orientativa.

<BarChart
    data={plazas_ccaa}
    x=comunidad
    y=plazas_por_100_sin_hogar
    swapXY=true
    yFmt='0'
    yAxisTitle="prazas por 100 persoas sen fogar"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Prazas de aloxamento por cada 100 persoas sen fogar, 2022 (elaboración propia)"
/>

<DataTable data={plazas_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=plazas_por_100_sin_hogar title="Prazas por 100 persoas sen fogar" fmt='0.0' />
    <Column id=plazas_existentes title="Prazas" fmt='#,##0' />
    <Column id=personas_sin_hogar title="Persoas sen fogar" fmt='#,##0' />
    <Column id=ocupacion_pct title="% ocupación" fmt='0.0' />
    <Column id=plazas_por_100k_hab title="Prazas por 100.000 hab." fmt='0.0' />
    <Column id=gasto_eur_hab_real title="Gasto por habitante (€ constantes)" fmt='0.00' />
</DataTable>

## España fronte a Europa

Eurostat non publica desafiuzamentos nin persoas sen fogar cun método común, pero si cantas persoas se atrasan no pagamento da hipoteca ou do aluguer. En {ue_hitos[0]?.anio_ult} pasáballe ao {formatNumber(ue_hitos[0]?.es_ret, 1)} % da poboación de España, fronte ao {formatNumber(ue_hitos[0]?.ue_ret, 1)} % da media da UE; entre as persoas por debaixo do limiar de pobreza, ao {formatNumber(ue_hitos[0]?.es_ret_pobres, 1)} %.

<BarChart
    data={ue_retrasos}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% da poboación"
    seriesColors={{'España': '#dc2626', 'UE-27': '#64748b', 'Otros países': '#93c5fd'}}
    title="Poboación con atrasos no pagamento da hipoteca ou do aluguer, países da UE (%, último ano)"
/>

<LineChart
    data={ue_retrasos_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% da poboación"
    title="Atrasos no pagamento da hipoteca ou do aluguer: España e países de referencia (%)"
/>

Quen vive de aluguer a prezo de mercado é quen máis sofre o custo: en España o {formatNumber(ue_hitos[0]?.es_sob_alq, 1)} % dos inquilinos de mercado dedica á vivenda máis do 40 % da súa renda (UE: {formatNumber(ue_hitos[0]?.ue_sob_alq, 1)} %), fronte ao {formatNumber(ue_hitos[0]?.es_sob_hip, 1)} % de quen paga unha hipoteca.

<BarChart
    data={ue_tenencia_es}
    x=regimen
    y=valor
    swapXY=true
    yFmt='0.0'
    yAxisTitle="% da poboación"
    title="España: sobrecarga do custo da vivenda por réxime de tenza (%, último ano)"
/>

<LineChart
    data={ue_sobrecarga_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% dos inquilinos a prezo de mercado"
    title="Sobrecarga do custo da vivenda dos inquilinos a prezo de mercado (%)"
/>

Máis sobre vivenda: [parque e tenza](/gl/vivienda/parque-y-tenencia), [aluguer](/gl/vivienda/alquiler), [esforzo de compra](/gl/vivienda/esfuerzo) e [vivenda pública](/gl/vivienda/vivienda-publica).

---

**Fontes:**

- [CGPJ, «Efecto de la crisis en los órganos judiciales»](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/Efecto-de-la-Crisis-en-los-organos-judiciales/): lanzamentos practicados por causa (serie nacional trimestral desde 2013), execucións hipotecarias presentadas (desde 2007), xuízos verbais posesorios por ocupación ilegal de vivendas, por Tribunal Superior de Xustiza (desde 2020) e por provincia (desde 2021). O dato exhaustivo é o dos xulgados de primeira instancia; o dos servizos comúns non cobre todos os partidos xudiciais. Reutilización citando a fonte.
- [Ministerio do Interior, Portal Estatístico de Criminalidade](https://estadisticasdecriminalidad.ses.mir.es/): feitos coñecidos de allanamento de morada e usurpación de inmobles por comunidade ([11001](https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/Tabla.htm?path=/Datos11/l0/&file=11001.px)) e provincia ([11002](https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/Tabla.htm?path=/Datos11/l0/&file=11002.px)), desde 2010, cos datos das policías autonómicas.
- [INE, Estatística sobre execucións hipotecarias](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176993&menu=ultiDatos&idp=1254735576757): vivendas por titular e comunidade ([10741](https://www.ine.es/jaxiT3/Tabla.htm?t=10741)), fincas ([49281](https://www.ine.es/jaxiT3/Tabla.htm?t=49281)) e vivendas habituais de persoas físicas ([24468](https://www.ine.es/jaxiT3/Tabla.htm?t=24468)).
- [INE, Enquisa ás persoas sen fogar](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176817&menu=resultados&idp=1254735976608) (2005, 2012 e 2022; táboas por comunidade [54265](https://www.ine.es/jaxi/Tabla.htm?tpx=54265), [54266](https://www.ine.es/jaxi/Tabla.htm?tpx=54266), [54267](https://www.ine.es/jaxi/Tabla.htm?tpx=54267), [54270](https://www.ine.es/jaxi/Tabla.htm?tpx=54270), [54271](https://www.ine.es/jaxi/Tabla.htm?tpx=54271), [10032](https://www.ine.es/jaxi/Tabla.htm?tpx=10032), [10246](https://www.ine.es/jaxi/Tabla.htm?tpx=10246)) e [Enquisa de centros e servizos de atención a persoas sen fogar](https://www.ine.es/dynt3/inebase/index.htm?padre=12717) (2018-2024; prazas [75682](https://www.ine.es/jaxi/Tabla.htm?tpx=75682), gasto medio [75678](https://www.ine.es/jaxi/Tabla.htm?tpx=75678), centros [75677](https://www.ine.es/jaxi/Tabla.htm?tpx=75677) e os seus equivalentes de edicións anteriores). Licenza do INE: reutilización libre citando a fonte.
- Eurostat, EU-SILC: [ilc_mdes06](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes06/default/table) (atrasos no pagamento da hipoteca ou do aluguer) e [ilc_lvho07c](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07c/default/table) (sobrecarga do custo da vivenda por réxime de tenza). Licenza CC BY 4.0.
- Poboación: INE, padrón continuo. Fogares e vivendas: Ministerio de Vivenda e Axenda Urbana (estimación do parque) e INE, Censo de Poboación e Vivendas 2021 (fogares de aluguer). Euros constantes co IPC do INE.
