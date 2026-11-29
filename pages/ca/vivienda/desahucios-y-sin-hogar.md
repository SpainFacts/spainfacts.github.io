---
title: Desnonaments, ocupacions i persones sense llar
description: "Desnonaments practicats per impagament del lloguer o per execució hipotecària des del 2013, per comunitat i província i per cada 1.000 llars de lloguer; execucions hipotecàries; ocupació il·legal d'immobles; persones sense llar i places d'allotjament; i dificultats per pagar l'habitatge a Europa."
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

# 🏚️ Desnonaments, ocupacions i persones sense llar

Quantes persones perden l'habitatge per ordre judicial i per quina causa, quantes execucions hipotecàries hi ha, quantes ocupacions il·legals es denuncien i quantes persones viuen sense llar. Les xifres van **per 100.000 habitants** o **per 1.000 llars** per comparar anys i territoris de mida diferent.

<Grid cols=4>
    <KpiCard
        title="Desnonaments practicats"
        value={lanz_hitos[0]?.lanz_100k_ult}
        formattedValue="{formatNumber(lanz_hitos[0]?.lanz_100k_ult, 1)} per 100.000 hab."
        period="{lanz_hitos[0]?.anio_ult} · {formatNumber(lanz_hitos[0]?.lanz_ult, 0)} llançaments"
        source="CGPJ"
        sparklineData={lanz_completos.map(d => ({...d, y: d.lanzamientos_por_100k_hab}))}
    />
    <KpiCard
        title="Per impagament o altres causes del lloguer"
        value={lanz_hitos[0]?.lau_pct_ult}
        formattedValue="{formatNumber(lanz_hitos[0]?.lau_pct_ult, 1)} %"
        period="dels desnonaments el {lanz_hitos[0]?.anio_ult}"
        source="CGPJ"
        sparklineData={lanz_completos.map(d => ({...d, y: d.lau_pct}))}
    />
    <KpiCard
        title="Ocupació il·legal (fets coneguts)"
        value={ocu_hitos[0]?.hab_ult}
        formattedValue="{formatNumber(ocu_hitos[0]?.hab_ult, 1)} per 100.000 hab."
        period="{ocu_hitos[0]?.anio_ult} · {formatNumber(ocu_hitos[0]?.hechos_ult, 0)} fets"
        source="Ministeri de l'Interior"
        sparklineData={ocu_es.map(d => ({...d, y: d.hechos_por_100k_hab}))}
    />
    <KpiCard
        title="Persones sense llar ateses"
        value={sh_hitos[0]?.hab_ult}
        formattedValue="{formatNumber(sh_hitos[0]?.hab_ult, 1)} per 100.000 hab."
        period="{sh_hitos[0]?.anio_ult} · {formatNumber(sh_hitos[0]?.pers_ult, 0)} persones"
        source="INE"
    />
</Grid>

## Quants desnonaments hi ha?

Un **llançament** és l'acte en què el jutjat lliura l'habitatge (o el local) a qui hi té dret i desallotja qui l'ocupa: és el desnonament executat. El {lanz_hitos[0]?.anio_ult} els jutjats van practicar **{formatNumber(lanz_hitos[0]?.lanz_ult, 0)} llançaments**, {formatNumber(lanz_hitos[0]?.lanz_100k_ult, 1)} per cada 100.000 habitants i {formatNumber(lanz_hitos[0]?.lanz_hog_ult, 2)} per cada 1.000 llars. El {lanz_hitos[0]?.anio_ini}, primer any amb dades completes, van ser {formatNumber(lanz_hitos[0]?.lanz_ini, 0)} ({formatNumber(lanz_hitos[0]?.lanz_100k_ini, 1)} per 100.000 habitants): una variació del {formatNumber(lanz_hitos[0]?.lanz_var, 1)} %.

<BarChart
    data={lanz_causa}
    x=anio_txt
    y=por_100k
    series=causa
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="per 100.000 habitants"
    title="Desnonaments practicats per causa, per 100.000 habitants"
/>

Fites que afecten la sèrie: la Llei 1/2013 va suspendre els llançaments de l'habitatge habitual de famílies vulnerables en execucions hipotecàries (suspensió prorrogada després diverses vegades), i el Reial decret llei 11/2020 va permetre suspendre per vulnerabilitat els desnonaments de lloguer des de la pandèmia, amb pròrrogues posteriors. El 2020 la paralització dels jutjats durant l'estat d'alarma va reduir els llançaments a la meitat.

<LineChart
    data={lanz_trim_largo}
    x=fecha
    y=lanzamientos
    series=causa
    yFmt='#,##0'
    yAxisTitle="llançaments en el trimestre"
    title="Desnonaments practicats per trimestre i causa"
/>

L'últim trimestre publicat ({ultimo_trim[0]?.periodo_ult}) registra {formatNumber(ultimo_trim[0]?.lanz_ult, 0)} llançaments, {formatNumber(ultimo_trim[0]?.lau_ult, 0)} d'ells per la Llei d'arrendaments urbans. Els trimestres del 2026 mostren una caiguda forta dels llançaments per lloguer i una pujada dels d'altres causes que el CGPJ no explica a les seves taules; coincideix amb la posada en marxa dels tribunals d'instància (Llei orgànica 1/2025), que canvia l'organització dels jutjats. Convé prendre aquests trimestres amb cautela fins que es confirmi que la classificació és comparable.

## Per quina causa?

El {lanz_hitos[0]?.anio_ini} el {formatNumber(lanz_hitos[0]?.lau_pct_ini, 1)} % dels desnonaments venia de la Llei d'arrendaments urbans (impagament del lloguer, fi del contracte) i la resta, sobretot, d'execucions hipotecàries. El {lanz_hitos[0]?.anio_ult} el lloguer explica el {formatNumber(lanz_hitos[0]?.lau_pct_ult, 1)} %: els desnonaments per hipoteca han passat de {formatNumber(lanz_hitos[0]?.eh_ini, 0)} a {formatNumber(lanz_hitos[0]?.eh_ult, 0)} l'any.

<DataTable data={lanz_es}>
    <Column id=anio_txt title="Any" />
    <Column id=lanzamientos title="Desnonaments" fmt='#,##0' />
    <Column id=lanzamientos_por_100k_hab title="Per 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_lau title="Lloguer (LAU)" fmt='#,##0' />
    <Column id=lanzamientos_eh title="Execució hipotecària" fmt='#,##0' />
    <Column id=lanzamientos_otros title="Altres causes" fmt='#,##0' />
    <Column id=lau_pct title="% lloguer" fmt='0.0' />
    <Column id=lanzamientos_por_1000_hogares title="Per 1.000 llars" fmt='0.00' />
</DataTable>

## Per comunitat i província

El {lanz_ccaa_hitos[0]?.anio} la comunitat amb més desnonaments per habitant va ser {lanz_ccaa_hitos[0]?.ccaa_max} ({formatNumber(lanz_ccaa_hitos[0]?.max_100k, 1)} per 100.000 habitants) i la que menys, {lanz_ccaa_hitos[0]?.ccaa_min} ({formatNumber(lanz_ccaa_hitos[0]?.min_100k, 1)}). Les dades per comunitat són dels tribunals superiors de justícia: el d'Andalusia inclou Ceuta i Melilla, i la seva taxa es calcula amb la població de les tres.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: CGPJ"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'lanzamientos_por_100k_hab', title: 'Desnonaments per 100.000 hab.', fmt: '0.0'},
        {id: 'lanzamientos_por_1000_hogares', title: 'Per 1.000 llars', fmt: '0.00'},
        {id: 'lau_pct', title: '% per lloguer', fmt: '0.0'},
        {id: 'lanzamientos', title: 'Desnonaments', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={lanz_ccaa_serie}
    x=anio
    y=lanzamientos_por_100k_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="per 100.000 habitants"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Desnonaments per 100.000 habitants a les comunitats més poblades"
/>

<DataTable data={lanz_ccaa} rows=17 link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=lanzamientos_por_100k_hab title="Desnonaments per 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_lau_por_100k_hab title="Per lloguer, per 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_eh_por_100k_hab title="Per hipoteca, per 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos_por_1000_hogares title="Per 1.000 llars" fmt='0.00' />
    <Column id=lanzamientos title="Desnonaments" fmt='#,##0' />
</DataTable>

## On és més probable un desnonament per lloguer?

Elaboració pròpia a partir del CGPJ (llançaments per la Llei d'arrendaments urbans) i de l'INE (llars que viuen de lloguer, Cens del 2021). Dividir els desnonaments per lloguer entre les llars que viuen de lloguer dona una mesura del **risc** per a un llogater, que no depèn de quanta gent viu en propietat a cada província. A Espanya surten {formatNumber(lanz_hitos[0]?.lau_alq_ult, 2)} desnonaments per lloguer per cada 1.000 llars de lloguer el {lanz_hitos[0]?.anio_ult}.

El {riesgo_hitos[0]?.anio} la província amb més risc va ser {riesgo_hitos[0]?.prov_max} ({formatNumber(riesgo_hitos[0]?.max_val, 1)} per 1.000 llars de lloguer) i la que menys, {riesgo_hitos[0]?.prov_min} ({formatNumber(riesgo_hitos[0]?.min_val, 1)}).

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: CGPJ i INE (elaboració pròpia)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'lau_por_1000_hogares_alquiler', title: 'Desnonaments per lloguer per 1.000 llars de lloguer', fmt: '0.0'},
        {id: 'lanzamientos_lau', title: 'Desnonaments per lloguer', fmt: '#,##0'},
        {id: 'hogares_alquiler_2021', title: 'Llars de lloguer (Cens 2021)', fmt: '#,##0'},
        {id: 'lanzamientos_por_100k_hab', title: 'Tots els desnonaments per 100.000 hab.', fmt: '0.0'}
    ]}
/>

Una província pot tenir un any alt per casualitat, sobretot si és petita. La mitjana dels anys disponibles és més estable:

<DataTable data={riesgo_prov_media} rows=10 search=true>
    <Column id=provincia title="Província" />
    <Column id=media title="Mitjana anual per 1.000 llars de lloguer" fmt='0.0' />
    <Column id=desde title="Des de" fmt='0' />
    <Column id=hasta title="Fins a" fmt='0' />
</DataTable>

<DataTable data={lanz_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Província" />
    <Column id=lau_por_1000_hogares_alquiler title="Per lloguer, per 1.000 llars de lloguer" fmt='0.0' />
    <Column id=lanzamientos_lau title="Desnonaments per lloguer" fmt='#,##0' />
    <Column id=lanzamientos_por_100k_hab title="Tots, per 100.000 hab." fmt='0.0' />
    <Column id=lanzamientos title="Tots els desnonaments" fmt='#,##0' />
</DataTable>

El denominador és fix (llars de lloguer a 1 de gener de 2021): si el lloguer ha crescut des de llavors, el risc dels darrers anys està una mica sobreestimat. Els llançaments per la LAU inclouen també locals i altres immobles llogats, no només habitatges. Mètode al repositori (docs/elaboracion-propia/desahucios.md).

## Execucions hipotecàries

Una execució hipotecària és el procediment amb què el banc reclama el deute venent l'immoble hipotecat. No totes acaben en desnonament: moltes acaben en acord, dació en pagament o venda. Les demandes presentades als jutjats van arribar a {formatNumber(eh_cgpj_hitos[0]?.max_eh, 0)} el {eh_cgpj_hitos[0]?.anio_max}; el {eh_cgpj_hitos[0]?.anio_ult} van ser {formatNumber(eh_cgpj_hitos[0]?.eh_ult, 0)}.

<BarChart
    data={eh_cgpj}
    x=anio_txt
    y=ejecuciones_hipotecarias_por_100k_hab
    sort=false
    yFmt='0'
    yAxisTitle="per 100.000 habitants"
    title="Demandes d'execució hipotecària presentades (tota mena de finques), per 100.000 habitants"
/>

Els registres de la propietat compten les execucions que s'inicien i s'inscriuen sobre **habitatges**. El {eh_ine_hitos[0]?.anio_ult} van ser {formatNumber(eh_ine_hitos[0]?.viv_ult, 0)} ({formatNumber(eh_ine_hitos[0]?.viv_100k_ult, 1)} per 100.000 habitants), davant de {formatNumber(eh_ine_hitos[0]?.viv_ini, 0)} el {eh_ine_hitos[0]?.anio_ini}. D'aquestes, {formatNumber(eh_ine_hitos[0]?.hab_ult, 0)} eren l'habitatge habitual d'una persona física ({formatNumber(eh_ine_hitos[0]?.hab_ini, 0)} el {eh_ine_hitos[0]?.anio_ini}); el {formatNumber(eh_ine_hitos[0]?.pf_pct_ult, 1)} % del total tenia com a titular una persona física.

<BarChart
    data={eh_ine_largo}
    x=anio
    y=viviendas
    series=tipo
    type=stacked
    sort=false
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="habitatges"
    title="Habitatges amb execució hipotecària iniciada, per titular"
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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'viviendas_por_100k_hab', title: 'Habitatges amb execució per 100.000 hab.', fmt: '0.0'},
        {id: 'viviendas_por_1000_hogares', title: 'Per 1.000 llars', fmt: '0.00'},
        {id: 'persona_fisica_pct', title: '% de persones físiques', fmt: '0.0'},
        {id: 'viviendas', title: 'Habitatges', fmt: '#,##0'}
    ]}
/>

<DataTable data={eh_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=viviendas_por_100k_hab title="Habitatges amb execució per 100.000 hab." fmt='0.0' />
    <Column id=viviendas_persona_fisica_por_100k_hab title="De persones físiques, per 100.000 hab." fmt='0.0' />
    <Column id=viviendas_por_1000_hogares title="Per 1.000 llars" fmt='0.00' />
    <Column id=viviendas title="Habitatges" fmt='#,##0' />
</DataTable>

Els concursos de creditors de famílies (persones naturals no empresàries), l'altra sortida judicial al sobreendeutament, són a [Empreses](/ca/economia/empresas).

## Ocupació il·legal

Les forces de seguretat van conèixer el {ocu_hitos[0]?.anio_ult} **{formatNumber(ocu_hitos[0]?.hechos_ult, 0)} fets d'entrada en domicili o usurpació d'immobles**: {formatNumber(ocu_hitos[0]?.hab_ult, 1)} per cada 100.000 habitants i {formatNumber(ocu_hitos[0]?.viv_ult, 1)} per cada 100.000 habitatges. El {ocu_hitos[0]?.anio_ini} van ser {formatNumber(ocu_hitos[0]?.hechos_ini, 0)} ({formatNumber(ocu_hitos[0]?.hab_ini, 1)} per 100.000 habitants); el màxim de la sèrie va ser el {ocu_hitos[0]?.anio_max}, amb {formatNumber(ocu_hitos[0]?.hechos_max, 0)}.

<LineChart
    data={ocu_es}
    x=anio
    y=hechos_por_100k_hab
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="per 100.000 habitants"
    title="Fets coneguts d'entrada en domicili i usurpació, per 100.000 habitants"
/>

Són fets denunciats o descoberts, no ocupacions comprovades, i el Ministeri de l'Interior els dona junts: l'**entrada en domicili** (allanamiento de morada) és entrar o quedar-se a l'habitatge habitual d'una altra persona (o a la seva segona residència, segons la jurisprudència recent) i la **usurpació** és ocupar un immoble que no és el domicili de ningú (un habitatge buit, un local, un solar). L'estadística no separa els habitatges d'altres immobles.

El {ocu_hitos[0]?.anio_ult} la comunitat amb més fets per habitant va ser {ocu_ccaa_hitos[0]?.ccaa_max} ({formatNumber(ocu_ccaa_hitos[0]?.max_val, 1)} per 100.000 habitants) i la que menys, {ocu_ccaa_hitos[0]?.ccaa_min} ({formatNumber(ocu_ccaa_hitos[0]?.min_val, 1)}).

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri de l'Interior"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'hechos_por_100k_hab', title: 'Fets per 100.000 hab.', fmt: '0.0'},
        {id: 'hechos_por_100k_viviendas', title: 'Fets per 100.000 habitatges', fmt: '0.0'},
        {id: 'hechos', title: 'Fets coneguts', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={ocu_ccaa_serie}
    x=anio
    y=hechos_por_100k_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="per 100.000 habitants"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Entrada en domicili i usurpació per 100.000 habitants, comunitats més poblades"
/>

### Als jutjats

Des del 2018 el propietari particular, una entitat sense ànim de lucre o una administració amb habitatge social poden demanar la recuperació immediata de l'habitatge ocupat amb un **judici verbal possessori** (Llei 5/2018). El {verbales_hitos[0]?.anio_ult} se'n van presentar {formatNumber(verbales_hitos[0]?.ult, 0)}, davant de {formatNumber(verbales_hitos[0]?.ini, 0)} el {verbales_hitos[0]?.anio_ini}. Els propietaris també poden anar per la via penal (denúncia) o per altres procediments civils, que no es compten aquí.

<BarChart
    data={verbales_es}
    x=anio_txt
    y=verbales_ocupacion_por_100k_hab
    sort=false
    yFmt='0.0'
    yAxisTitle="per 100.000 habitants"
    title="Judicis verbals per ocupació il·legal d'habitatges presentats, per 100.000 habitants"
/>

<DataTable data={ocu_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=hechos_por_100k_hab title="Fets coneguts per 100.000 hab." fmt='0.0' />
    <Column id=hechos_por_100k_viviendas title="Per 100.000 habitatges" fmt='0.0' />
    <Column id=hechos title="Fets coneguts" fmt='#,##0' />
    <Column id=verbales_ocupacion_por_100k_hab title="Judicis verbals per 100.000 hab." fmt='0.0' />
    <Column id=verbales_ocupacion title="Judicis verbals" fmt='#,##0' />
</DataTable>

La resta de delictes és a [Criminalitat](/ca/sociedad/criminalidad) i la càrrega dels jutjats a [Justícia i presons](/ca/sociedad/justicia-y-prisiones).

## Quantes persones viuen sense llar?

L'INE va estimar el {sh_hitos[0]?.anio_ult} **{formatNumber(sh_hitos[0]?.pers_ult, 0)} persones sense llar** que feien servir centres d'allotjament o menjadors socials: {formatNumber(sh_hitos[0]?.hab_ult, 1)} per cada 100.000 habitants, davant de {formatNumber(sh_hitos[0]?.hab_ini, 1)} el {sh_hitos[0]?.anio_ini}. L'enquesta només cobreix els municipis de més de 20.000 habitants i qui fa servir aquests serveis: qui dorm al carrer sense anar-hi no hi és comptat.

<BarChart
    data={sh_sexo}
    x=anio_txt
    y=personas_por_100k_hab
    series=sexo
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="per 100.000 habitants"
    title="Persones sense llar per 100.000 habitants, per sexe"
/>

El {formatNumber(sh_perfil[0]?.mujeres_pct, 1)} % eren dones i el {formatNumber(sh_perfil[0]?.extranjeros_pct, 1)} % estrangers. El {formatNumber(sh_perfil[0]?.mas3_pct, 1)} % feia més de tres anys que no tenia un allotjament propi.

<Grid cols=2>
<BarChart
    data={sh_edad}
    x=edad
    y=personas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% de les persones sense llar"
    title="Per edat (%, 2022)"
/>
<BarChart
    data={sh_tiempo}
    x=tiempo
    y=personas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="% de les persones sense llar"
    title="Temps sense allotjament propi (%, 2022)"
/>
</Grid>

<BarChart
    data={sh_nac}
    x=nacionalidad
    y=personas_pct
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% de les persones sense llar"
    title="Per nacionalitat (%, 2022; els continents desglossen «Extranjera»)"
/>

### Per què van perdre l'allotjament?

Cada persona podia donar diversos motius. El {formatNumber(sh_perfil[0]?.desahucio_pct, 1)} % va dir que l'havien desnonat, el {formatNumber(sh_perfil[0]?.nopago_pct, 1)} % que no va poder continuar pagant l'allotjament i el {formatNumber(sh_perfil[0]?.trabajo_pct, 1)} % que va perdre la feina.

<BarChart
    data={sh_motivo}
    x=motivo
    y=personas_pct
    swapXY=true
    yFmt='0.0'
    yAxisTitle="% de les persones sense llar (resposta múltiple)"
    title="Motius pels quals van deixar l'allotjament que tenien (%, 2022)"
/>

### Per comunitat

La comunitat és la del centre on es va fer l'entrevista, no la d'origen. A les comunitats petites l'error de mostreig és alt.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'personas_por_100k_hab', title: 'Persones sense llar per 100.000 hab.', fmt: '0.0'},
        {id: 'personas', title: 'Persones sense llar', fmt: '#,##0'},
        {id: 'plazas_por_100_sin_hogar', title: "Places d'allotjament per 100 persones", fmt: '0'}
    ]}
/>

## Centres i places d'allotjament

Els centres d'atenció a persones sense llar oferien el {centros_hitos[0]?.anio_ult} una mitjana de **{formatNumber(centros_hitos[0]?.plazas_ult, 0)} places d'allotjament** ({formatNumber(centros_hitos[0]?.plazas_100k_ult, 1)} per 100.000 habitants), ocupades en un {formatNumber(centros_hitos[0]?.ocup_ult, 1)} %. La seva despesa s'estima en {formatNumber(centros_hitos[0]?.gasto_ult, 0)} milions d'euros del {centros_hitos[0]?.anio_base} ({formatNumber(centros_hitos[0]?.gasto_hab_ult, 2)} euros per habitant, descomptada la inflació). L'edició del 2024 va ampliar l'enquesta als centres d'exclusió residencial, de manera que el salt respecte al 2022 es deu en part al canvi d'abast.

<BarChart
    data={centros_es}
    x=anio_txt
    y=plazas_por_100k_hab
    sort=false
    yFmt='0.0'
    yAxisTitle="places per 100.000 habitants"
    title="Places d'allotjament per a persones sense llar per 100.000 habitants"
/>

<BarChart
    data={centros_es}
    x=anio_txt
    y=gasto_eur_hab_real
    sort=false
    yFmt='0.00'
    yAxisTitle="euros per habitant, descomptada la inflació"
    title="Despesa dels centres d'atenció a persones sense llar per habitant (euros constants)"
/>

### Hi ha places per a tothom?

Elaboració pròpia a partir de les dues enquestes de l'INE del 2022: places d'allotjament existents per cada 100 persones sense llar estimades. A Espanya hi havia {formatNumber(centros_hitos[0]?.plazas_100_sh_2022, 1)} places per cada 100 persones. Per comunitat va de {formatNumber(plazas_hitos[0]?.min_val, 1)} a {plazas_hitos[0]?.ccaa_min} a {formatNumber(plazas_hitos[0]?.max_val, 1)} a {plazas_hitos[0]?.ccaa_max}. Les dues enquestes no cobreixen el mateix (la de persones, només municipis de més de 20.000 habitants; la de centres, tots), així que la ràtio és orientativa.

<BarChart
    data={plazas_ccaa}
    x=comunidad
    y=plazas_por_100_sin_hogar
    swapXY=true
    yFmt='0'
    yAxisTitle="places per 100 persones sense llar"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Places d'allotjament per cada 100 persones sense llar, 2022 (elaboració pròpia)"
/>

<DataTable data={plazas_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=plazas_por_100_sin_hogar title="Places per 100 persones sense llar" fmt='0.0' />
    <Column id=plazas_existentes title="Places" fmt='#,##0' />
    <Column id=personas_sin_hogar title="Persones sense llar" fmt='#,##0' />
    <Column id=ocupacion_pct title="% ocupació" fmt='0.0' />
    <Column id=plazas_por_100k_hab title="Places per 100.000 hab." fmt='0.0' />
    <Column id=gasto_eur_hab_real title="Despesa per habitant (€ constants)" fmt='0.00' />
</DataTable>

## Espanya davant d'Europa

Eurostat no publica desnonaments ni persones sense llar amb un mètode comú, però sí quantes persones es retarden en el pagament de la hipoteca o el lloguer. El {ue_hitos[0]?.anio_ult} li passava al {formatNumber(ue_hitos[0]?.es_ret, 1)} % de la població d'Espanya, davant del {formatNumber(ue_hitos[0]?.ue_ret, 1)} % de la mitjana de la UE; entre les persones per sota del llindar de pobresa, al {formatNumber(ue_hitos[0]?.es_ret_pobres, 1)} %.

<BarChart
    data={ue_retrasos}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="% de la població"
    seriesColors={{'España': '#dc2626', 'UE-27': '#64748b', 'Otros países': '#93c5fd'}}
    title="Població amb retards en el pagament de la hipoteca o el lloguer, països de la UE (%, darrer any)"
/>

<LineChart
    data={ue_retrasos_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de la població"
    title="Retards en el pagament de la hipoteca o el lloguer: Espanya i països de referència (%)"
/>

Qui viu de lloguer a preu de mercat és qui més pateix el cost: a Espanya el {formatNumber(ue_hitos[0]?.es_sob_alq, 1)} % dels llogaters de mercat dedica a l'habitatge més del 40 % de la seva renda (UE: {formatNumber(ue_hitos[0]?.ue_sob_alq, 1)} %), davant del {formatNumber(ue_hitos[0]?.es_sob_hip, 1)} % dels qui paguen una hipoteca.

<BarChart
    data={ue_tenencia_es}
    x=regimen
    y=valor
    swapXY=true
    yFmt='0.0'
    yAxisTitle="% de la població"
    title="Espanya: sobrecàrrega del cost de l'habitatge per règim de tinença (%, darrer any)"
/>

<LineChart
    data={ue_sobrecarga_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% dels llogaters a preu de mercat"
    title="Sobrecàrrega del cost de l'habitatge dels llogaters a preu de mercat (%)"
/>

Més sobre habitatge: [parc i tinença](/ca/vivienda/parque-y-tenencia), [lloguer](/ca/vivienda/alquiler), [esforç de compra](/ca/vivienda/esfuerzo) i [habitatge públic](/ca/vivienda/vivienda-publica).

---

**Fonts:**

- [CGPJ, «Efecto de la crisis en los órganos judiciales»](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/Efecto-de-la-Crisis-en-los-organos-judiciales/): llançaments practicats per causa (sèrie nacional trimestral des del 2013), execucions hipotecàries presentades (des del 2007), judicis verbals possessoris per ocupació il·legal d'habitatges, per Tribunal Superior de Justícia (des del 2020) i per província (des del 2021). La dada exhaustiva és la dels jutjats de primera instància; la dels serveis comuns no cobreix tots els partits judicials. Reutilització citant la font.
- [Ministeri de l'Interior, Portal Estadístic de Criminalitat](https://estadisticasdecriminalidad.ses.mir.es/): fets coneguts d'entrada en domicili i usurpació d'immobles per comunitat ([11001](https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/Tabla.htm?path=/Datos11/l0/&file=11001.px)) i província ([11002](https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/Tabla.htm?path=/Datos11/l0/&file=11002.px)), des del 2010, amb les dades de les policies autonòmiques.
- [INE, Estadística sobre execucions hipotecàries](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176993&menu=ultiDatos&idp=1254735576757): habitatges per titular i comunitat ([10741](https://www.ine.es/jaxiT3/Tabla.htm?t=10741)), finques ([49281](https://www.ine.es/jaxiT3/Tabla.htm?t=49281)) i habitatges habituals de persones físiques ([24468](https://www.ine.es/jaxiT3/Tabla.htm?t=24468)).
- [INE, Enquesta a les persones sense llar](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176817&menu=resultados&idp=1254735976608) (2005, 2012 i 2022; taules per comunitat [54265](https://www.ine.es/jaxi/Tabla.htm?tpx=54265), [54266](https://www.ine.es/jaxi/Tabla.htm?tpx=54266), [54267](https://www.ine.es/jaxi/Tabla.htm?tpx=54267), [54270](https://www.ine.es/jaxi/Tabla.htm?tpx=54270), [54271](https://www.ine.es/jaxi/Tabla.htm?tpx=54271), [10032](https://www.ine.es/jaxi/Tabla.htm?tpx=10032), [10246](https://www.ine.es/jaxi/Tabla.htm?tpx=10246)) i [Enquesta de centres i serveis d'atenció a persones sense llar](https://www.ine.es/dynt3/inebase/index.htm?padre=12717) (2018-2024; places [75682](https://www.ine.es/jaxi/Tabla.htm?tpx=75682), despesa mitjana [75678](https://www.ine.es/jaxi/Tabla.htm?tpx=75678), centres [75677](https://www.ine.es/jaxi/Tabla.htm?tpx=75677) i els seus equivalents d'edicions anteriors). Llicència de l'INE: reutilització lliure citant la font.
- Eurostat, EU-SILC: [ilc_mdes06](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes06/default/table) (retards en el pagament de la hipoteca o el lloguer) i [ilc_lvho07c](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07c/default/table) (sobrecàrrega del cost de l'habitatge per règim de tinença). Llicència CC BY 4.0.
- Població: INE, padró continu. Llars i habitatges: Ministeri d'Habitatge i Agenda Urbana (estimació del parc) i INE, Cens de Població i Habitatges 2021 (llars de lloguer). Euros constants amb l'IPC de l'INE.
