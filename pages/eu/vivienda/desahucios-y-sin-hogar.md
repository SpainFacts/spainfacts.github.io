---
title: Etxegabetzeak, okupazioak eta etxerik gabeko pertsonak
description: "2013tik alokairua ez ordaintzeagatik edo hipoteka-betearazpenagatik egindako etxegabetzeak, erkidego eta probintziaka eta alokairuko 1.000 etxeko; hipoteka-betearazpenak; higiezinen legez kanpoko okupazioa; etxerik gabeko pertsonak eta ostatu-plazak; eta Europan etxebizitza ordaintzeko zailtasunak."
i18n_origen: 3344a50ba8cd
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../../../src/lib/utils.js';
    const urteK = (y) => { const n = Number(y) % 100, k = n < 20 ? n : n % 20; return [1, 5, 10, 15].includes(k); };
    const urteN = (y) => { const n = Number(y) % 100, k = n < 20 ? n : n % 20; return k === 11 || (n === 0 && Number(y) % 1000 === 0); };
    const urtean = (y) => (y == null ? String() : `${y}${urteN(y) ? 'n' : urteK(y) ? 'ean' : 'an'}`);
    const urteko = (y) => (y == null ? String() : `${y}${urteK(y) ? 'eko' : 'ko'}`);
    const urtetik = (y) => (y == null ? String() : `${y}${urteK(y) ? 'etik' : 'tik'}`);
    const urtera = (y) => (y == null ? String() : `${y}${urteK(y) ? 'era' : 'ra'}`);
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

# 🏚️ Etxegabetzeak, okupazioak eta etxerik gabeko pertsonak

Zenbat pertsonak galtzen duten etxebizitza epaitegiaren aginduz eta zergatik, zenbat hipoteka-betearazpen dauden, zenbat legez kanpoko okupazio salatzen diren eta zenbat pertsona bizi diren etxerik gabe. Zifrak **100.000 biztanleko** edo **1.000 etxeko** ematen dira, tamaina desberdineko urteak eta lurraldeak alderatzeko.

<Grid cols=4>
    <KpiCard
        title="Egindako etxegabetzeak"
        value={lanz_hitos[0]?.lanz_100k_ult}
        formattedValue="{formatNumber(lanz_hitos[0]?.lanz_100k_ult, 1)} 100.000 biztanleko"
        period="{lanz_hitos[0]?.anio_ult} · {formatNumber(lanz_hitos[0]?.lanz_ult, 0)} etxegabetze"
        source="CGPJ"
        sparklineData={lanz_completos.map(d => ({...d, y: d.lanzamientos_por_100k_hab}))}
    />
    <KpiCard
        title="Alokairua ez ordaintzeagatik edo alokairuko beste arrazoiengatik"
        value={lanz_hitos[0]?.lau_pct_ult}
        formattedValue="% {formatNumber(lanz_hitos[0]?.lau_pct_ult, 1)}"
        period="etxegabetzeena, {lanz_hitos[0]?.anio_ult}"
        source="CGPJ"
        sparklineData={lanz_completos.map(d => ({...d, y: d.lau_pct}))}
    />
    <KpiCard
        title="Legez kanpoko okupazioa (egitate ezagunak)"
        value={ocu_hitos[0]?.hab_ult}
        formattedValue="{formatNumber(ocu_hitos[0]?.hab_ult, 1)} 100.000 biztanleko"
        period="{ocu_hitos[0]?.anio_ult} · {formatNumber(ocu_hitos[0]?.hechos_ult, 0)} egitate"
        source="Barne Ministerioa"
        sparklineData={ocu_es.map(d => ({...d, y: d.hechos_por_100k_hab}))}
    />
    <KpiCard
        title="Artatutako etxerik gabeko pertsonak"
        value={sh_hitos[0]?.hab_ult}
        formattedValue="{formatNumber(sh_hitos[0]?.hab_ult, 1)} 100.000 biztanleko"
        period="{sh_hitos[0]?.anio_ult} · {formatNumber(sh_hitos[0]?.pers_ult, 0)} pertsona"
        source="INE"
    />
</Grid>

## Zenbat etxegabetze daude?

**Botatzea** (lanzamiento) epaitegiak etxebizitza (edo lokala) eskubidea duenari ematen dion eta okupatzen duena kanporatzen duen ekintza da: gauzatutako etxegabetzea. {urtean(lanz_hitos[0]?.anio_ult)} epaitegiek **{formatNumber(lanz_hitos[0]?.lanz_ult, 0)} botatze** egin zituzten, {formatNumber(lanz_hitos[0]?.lanz_100k_ult, 1)} 100.000 biztanleko eta {formatNumber(lanz_hitos[0]?.lanz_hog_ult, 2)} 1.000 etxeko. {urtean(lanz_hitos[0]?.anio_ini)}, datu osoak dituen lehen urtean, {formatNumber(lanz_hitos[0]?.lanz_ini, 0)} izan ziren ({formatNumber(lanz_hitos[0]?.lanz_100k_ini, 1)} 100.000 biztanleko): % {formatNumber(lanz_hitos[0]?.lanz_var, 1)}eko aldakuntza.

<BarChart
    data={lanz_causa}
    x=anio_txt
    y=por_100k
    series=causa
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="100.000 biztanleko"
    title="Egindako etxegabetzeak arrazoiaren arabera, 100.000 biztanleko"
/>

Seriean eragina duten mugarriak: 1/2013 Legeak eten egin zituen familia kalteberen ohiko etxebizitzako botatzeak hipoteka-betearazpenetan (etete hori hainbat aldiz luzatu zen gero), eta 11/2020 Errege Lege-dekretuak aukera eman zuen alokairuko etxegabetzeak kalteberatasunagatik eteteko pandemiatik aurrera, geroagoko luzapenekin. 2020an, alarma-egoeran epaitegiak geldirik egon zirenez, botatzeak erdira jaitsi ziren.

<LineChart
    data={lanz_trim_largo}
    x=fecha
    y=lanzamientos
    series=causa
    yFmt='#,##0'
    yAxisTitle="botatzeak hiruhilekoan"
    title="Egindako etxegabetzeak hiruhilekoka eta arrazoiaren arabera"
/>

Argitaratutako azken hiruhilekoak ({ultimo_trim[0]?.periodo_ult}) {formatNumber(ultimo_trim[0]?.lanz_ult, 0)} botatze ditu, horietatik {formatNumber(ultimo_trim[0]?.lau_ult, 0)} Hiri Errentamenduen Legeagatik. 2026ko hiruhilekoetan alokairuagatiko botatzeak asko jaitsi eta beste arrazoiengatikoak igo dira, eta CGPJk ez du hori bere tauletan azaltzen; bat dator instantziako auzitegiak abian jartzearekin (1/2025 Lege Organikoa), epaitegien antolaketa aldatzen baitu. Hiruhileko horiek kontuz hartu behar dira, sailkapena alderagarria dela berretsi arte.

## Zer arrazoirengatik?

{urtean(lanz_hitos[0]?.anio_ini)} etxegabetzeen % {formatNumber(lanz_hitos[0]?.lau_pct_ini, 1)} Hiri Errentamenduen Legetik zetorren (alokairua ez ordaintzea, kontratuaren amaiera) eta gainerakoa, batez ere, hipoteka-betearazpenetatik. {urtean(lanz_hitos[0]?.anio_ult)} alokairuak % {formatNumber(lanz_hitos[0]?.lau_pct_ult, 1)} azaltzen du: hipotekagatiko etxegabetzeak urtean {formatNumber(lanz_hitos[0]?.eh_ini, 0)} izatetik {formatNumber(lanz_hitos[0]?.eh_ult, 0)} izatera igaro dira.

<DataTable data={lanz_es}>
    <Column id=anio_txt title="Urtea" />
    <Column id=lanzamientos title="Etxegabetzeak" fmt='#,##0' />
    <Column id=lanzamientos_por_100k_hab title="100.000 biztanleko" fmt='0.0' />
    <Column id=lanzamientos_lau title="Alokairua (LAU)" fmt='#,##0' />
    <Column id=lanzamientos_eh title="Hipoteka-betearazpena" fmt='#,##0' />
    <Column id=lanzamientos_otros title="Beste arrazoi batzuk" fmt='#,##0' />
    <Column id=lau_pct title="% alokairua" fmt='0.0' />
    <Column id=lanzamientos_por_1000_hogares title="1.000 etxeko" fmt='0.00' />
</DataTable>

## Erkidego eta probintziaka

{urtean(lanz_ccaa_hitos[0]?.anio)} biztanleko etxegabetze gehien izan zituen erkidegoa {lanz_ccaa_hitos[0]?.ccaa_max} izan zen ({formatNumber(lanz_ccaa_hitos[0]?.max_100k, 1)} 100.000 biztanleko) eta gutxien izan zituena, {lanz_ccaa_hitos[0]?.ccaa_min} ({formatNumber(lanz_ccaa_hitos[0]?.min_100k, 1)}). Erkidegoen datuak justizia auzitegi nagusienak dira: Andaluziakoak Ceuta eta Melilla barne hartzen ditu, eta bere tasa hiruren biztanleriarekin kalkulatzen da.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: CGPJ"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'lanzamientos_por_100k_hab', title: 'Etxegabetzeak 100.000 biztanleko', fmt: '0.0'},
        {id: 'lanzamientos_por_1000_hogares', title: '1.000 etxeko', fmt: '0.00'},
        {id: 'lau_pct', title: '% alokairuagatik', fmt: '0.0'},
        {id: 'lanzamientos', title: 'Etxegabetzeak', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={lanz_ccaa_serie}
    x=anio
    y=lanzamientos_por_100k_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="100.000 biztanleko"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Etxegabetzeak 100.000 biztanleko erkidego jendetsuenetan"
/>

<DataTable data={lanz_ccaa} rows=17 link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=lanzamientos_por_100k_hab title="Etxegabetzeak 100.000 biztanleko" fmt='0.0' />
    <Column id=lanzamientos_lau_por_100k_hab title="Alokairuagatik, 100.000 biztanleko" fmt='0.0' />
    <Column id=lanzamientos_eh_por_100k_hab title="Hipotekagatik, 100.000 biztanleko" fmt='0.0' />
    <Column id=lanzamientos_por_1000_hogares title="1.000 etxeko" fmt='0.00' />
    <Column id=lanzamientos title="Etxegabetzeak" fmt='#,##0' />
</DataTable>

## Non da probableago alokairuagatiko etxegabetzea?

Elaborazio propioa, CGPJren (Hiri Errentamenduen Legeagatiko botatzeak) eta INEren (alokairuan bizi diren etxeak, 2021eko Zentsua) datuetatik abiatuta. Alokairuagatiko etxegabetzeak alokairuan bizi diren etxeen artean zatituta, maizter baten **arriskuaren** neurria lortzen da, probintzia bakoitzean jabetzan zenbat jende bizi den kontuan hartu gabe. Espainian {formatNumber(lanz_hitos[0]?.lau_alq_ult, 2)} alokairuagatiko etxegabetze izan ziren alokairuko 1.000 etxeko {urtean(lanz_hitos[0]?.anio_ult)}.

{urtean(riesgo_hitos[0]?.anio)} arrisku handiena zuen probintzia {riesgo_hitos[0]?.prov_max} izan zen ({formatNumber(riesgo_hitos[0]?.max_val, 1)} alokairuko 1.000 etxeko) eta txikiena, {riesgo_hitos[0]?.prov_min} ({formatNumber(riesgo_hitos[0]?.min_val, 1)}).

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: CGPJ eta INE (elaborazio propioa)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'lau_por_1000_hogares_alquiler', title: 'Alokairuagatiko etxegabetzeak alokairuko 1.000 etxeko', fmt: '0.0'},
        {id: 'lanzamientos_lau', title: 'Alokairuagatiko etxegabetzeak', fmt: '#,##0'},
        {id: 'hogares_alquiler_2021', title: 'Alokairuko etxeak (2021eko Zentsua)', fmt: '#,##0'},
        {id: 'lanzamientos_por_100k_hab', title: 'Etxegabetze guztiak 100.000 biztanleko', fmt: '0.0'}
    ]}
/>

Probintzia batek urte altu bat izan dezake kasualitatez, batez ere txikia bada. Eskuragarri dauden urteen batez bestekoa egonkorragoa da:

<DataTable data={riesgo_prov_media} rows=10 search=true>
    <Column id=provincia title="Probintzia" />
    <Column id=media title="Urteko batez bestekoa alokairuko 1.000 etxeko" fmt='0.0' />
    <Column id=desde title="Noiztik" fmt='0' />
    <Column id=hasta title="Noiz arte" fmt='0' />
</DataTable>

<DataTable data={lanz_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Probintzia" />
    <Column id=lau_por_1000_hogares_alquiler title="Alokairuagatik, alokairuko 1.000 etxeko" fmt='0.0' />
    <Column id=lanzamientos_lau title="Alokairuagatiko etxegabetzeak" fmt='#,##0' />
    <Column id=lanzamientos_por_100k_hab title="Guztiak, 100.000 biztanleko" fmt='0.0' />
    <Column id=lanzamientos title="Etxegabetze guztiak" fmt='#,##0' />
</DataTable>

Izendatzailea finkoa da (alokairuko etxeak 2021eko urtarrilaren 1ean): orduz geroztik alokairua hazi bada, azken urteetako arriskua zertxobait gainestimatuta dago. LAUren araberako botatzeek lokalak eta alokatutako beste higiezin batzuk ere barne hartzen dituzte, ez etxebizitzak bakarrik. Metodoa biltegian (docs/elaboracion-propia/desahucios.md).

## Hipoteka-betearazpenak

Hipoteka-betearazpena bankuak zorra erreklamatzeko prozedura da, hipotekatutako higiezina salduz. Ez dira denak etxegabetzean amaitzen: asko akordioarekin, ordainketa gisa ematearekin edo salmentarekin amaitzen dira. Epaitegietan aurkeztutako demandak {formatNumber(eh_cgpj_hitos[0]?.max_eh, 0)} izatera iritsi ziren {urtean(eh_cgpj_hitos[0]?.anio_max)}; {urtean(eh_cgpj_hitos[0]?.anio_ult)} {formatNumber(eh_cgpj_hitos[0]?.eh_ult, 0)} izan ziren.

<BarChart
    data={eh_cgpj}
    x=anio_txt
    y=ejecuciones_hipotecarias_por_100k_hab
    sort=false
    yFmt='0'
    yAxisTitle="100.000 biztanleko"
    title="Aurkeztutako hipoteka-betearazpen demandak (finka mota guztiak), 100.000 biztanleko"
/>

Jabetza-erregistroek **etxebizitzen** gainean hasi eta inskribatzen diren betearazpenak zenbatzen dituzte. {urtean(eh_ine_hitos[0]?.anio_ult)} {formatNumber(eh_ine_hitos[0]?.viv_ult, 0)} izan ziren ({formatNumber(eh_ine_hitos[0]?.viv_100k_ult, 1)} 100.000 biztanleko), {urteko(eh_ine_hitos[0]?.anio_ini)} {formatNumber(eh_ine_hitos[0]?.viv_ini, 0)}en aldean. Horietatik {formatNumber(eh_ine_hitos[0]?.hab_ult, 0)} pertsona fisiko baten ohiko etxebizitza ziren ({formatNumber(eh_ine_hitos[0]?.hab_ini, 0)} {urtean(eh_ine_hitos[0]?.anio_ini)}); guztizkoaren % {formatNumber(eh_ine_hitos[0]?.pf_pct_ult, 1)}k pertsona fisiko bat zuen titular.

<BarChart
    data={eh_ine_largo}
    x=anio
    y=viviendas
    series=tipo
    type=stacked
    sort=false
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="etxebizitzak"
    title="Hipoteka-betearazpena hasita duten etxebizitzak, titularraren arabera"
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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'viviendas_por_100k_hab', title: 'Betearazpena duten etxebizitzak 100.000 biztanleko', fmt: '0.0'},
        {id: 'viviendas_por_1000_hogares', title: '1.000 etxeko', fmt: '0.00'},
        {id: 'persona_fisica_pct', title: '% pertsona fisikoak', fmt: '0.0'},
        {id: 'viviendas', title: 'Etxebizitzak', fmt: '#,##0'}
    ]}
/>

<DataTable data={eh_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=viviendas_por_100k_hab title="Betearazpena duten etxebizitzak 100.000 biztanleko" fmt='0.0' />
    <Column id=viviendas_persona_fisica_por_100k_hab title="Pertsona fisikoenak, 100.000 biztanleko" fmt='0.0' />
    <Column id=viviendas_por_1000_hogares title="1.000 etxeko" fmt='0.00' />
    <Column id=viviendas title="Etxebizitzak" fmt='#,##0' />
</DataTable>

Familien konkurtsoak (enpresaburu ez diren pertsona naturalak), gehiegizko zorpetzetik ateratzeko beste bide judiziala, [Enpresak](/eu/economia/empresas) orrian daude.

## Legez kanpoko okupazioa

{urtean(ocu_hitos[0]?.anio_ult)} segurtasun-indarrek **{formatNumber(ocu_hitos[0]?.hechos_ult, 0)} etxebizitza-bortxatze edo higiezin-usurpazio egitate** ezagutu zituzten: {formatNumber(ocu_hitos[0]?.hab_ult, 1)} 100.000 biztanleko eta {formatNumber(ocu_hitos[0]?.viv_ult, 1)} 100.000 etxebizitzako. {urtean(ocu_hitos[0]?.anio_ini)} {formatNumber(ocu_hitos[0]?.hechos_ini, 0)} izan ziren ({formatNumber(ocu_hitos[0]?.hab_ini, 1)} 100.000 biztanleko); seriearen gehienezkoa {urtean(ocu_hitos[0]?.anio_max)} izan zen, {formatNumber(ocu_hitos[0]?.hechos_max, 0)} egitaterekin.

<LineChart
    data={ocu_es}
    x=anio
    y=hechos_por_100k_hab
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="100.000 biztanleko"
    title="Etxebizitza-bortxatze eta usurpazio egitate ezagunak, 100.000 biztanleko"
/>

Salatutako edo aurkitutako egitateak dira, ez egiaztatutako okupazioak, eta Barne Ministerioak elkarrekin ematen ditu: **etxebizitza-bortxatzea** (allanamiento de morada) beste pertsona baten ohiko etxebizitzan sartzea edo bertan geratzea da (edo bigarren egoitzan, azken jurisprudentziaren arabera), eta **usurpazioa** inoren bizileku ez den higiezin bat okupatzea (etxebizitza huts bat, lokal bat, orube bat). Estatistikak ez ditu etxebizitzak beste higiezinetatik bereizten.

{urtean(ocu_hitos[0]?.anio_ult)} biztanleko egitate gehien izan zituen erkidegoa {ocu_ccaa_hitos[0]?.ccaa_max} izan zen ({formatNumber(ocu_ccaa_hitos[0]?.max_val, 1)} 100.000 biztanleko) eta gutxien izan zituena, {ocu_ccaa_hitos[0]?.ccaa_min} ({formatNumber(ocu_ccaa_hitos[0]?.min_val, 1)}).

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Barne Ministerioa"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'hechos_por_100k_hab', title: 'Egitateak 100.000 biztanleko', fmt: '0.0'},
        {id: 'hechos_por_100k_viviendas', title: 'Egitateak 100.000 etxebizitzako', fmt: '0.0'},
        {id: 'hechos', title: 'Egitate ezagunak', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={ocu_ccaa_serie}
    x=anio
    y=hechos_por_100k_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="100.000 biztanleko"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Etxebizitza-bortxatzea eta usurpazioa 100.000 biztanleko, erkidego jendetsuenak"
/>

### Epaitegietan

2018tik, jabe partikular batek, irabazi-asmorik gabeko erakunde batek edo etxebizitza soziala duen administrazio batek okupatutako etxebizitza berehala berreskuratzea eska dezakete **ahozko judizio posesorio** baten bidez (5/2018 Legea). {urtean(verbales_hitos[0]?.anio_ult)} {formatNumber(verbales_hitos[0]?.ult, 0)} aurkeztu ziren, {urteko(verbales_hitos[0]?.anio_ini)} {formatNumber(verbales_hitos[0]?.ini, 0)}en aldean. Jabeek bide penala (salaketa) edo beste prozedura zibil batzuk ere erabil ditzakete, eta horiek ez dira hemen zenbatzen.

<BarChart
    data={verbales_es}
    x=anio_txt
    y=verbales_ocupacion_por_100k_hab
    sort=false
    yFmt='0.0'
    yAxisTitle="100.000 biztanleko"
    title="Etxebizitzen legez kanpoko okupazioagatik aurkeztutako ahozko judizioak, 100.000 biztanleko"
/>

<DataTable data={ocu_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=hechos_por_100k_hab title="Egitate ezagunak 100.000 biztanleko" fmt='0.0' />
    <Column id=hechos_por_100k_viviendas title="100.000 etxebizitzako" fmt='0.0' />
    <Column id=hechos title="Egitate ezagunak" fmt='#,##0' />
    <Column id=verbales_ocupacion_por_100k_hab title="Ahozko judizioak 100.000 biztanleko" fmt='0.0' />
    <Column id=verbales_ocupacion title="Ahozko judizioak" fmt='#,##0' />
</DataTable>

Gainerako delituak [Kriminalitatea](/eu/sociedad/criminalidad) orrian daude eta epaitegien zama [Justizia eta espetxeak](/eu/sociedad/justicia-y-prisiones) orrian.

## Zenbat pertsona bizi dira etxerik gabe?

INEk {urtean(sh_hitos[0]?.anio_ult)} ostatu-zentroak edo jantoki sozialak erabiltzen zituzten **{formatNumber(sh_hitos[0]?.pers_ult, 0)} etxerik gabeko pertsona** kalkulatu zituen: {formatNumber(sh_hitos[0]?.hab_ult, 1)} 100.000 biztanleko, {urteko(sh_hitos[0]?.anio_ini)} {formatNumber(sh_hitos[0]?.hab_ini, 1)}en aldean. Inkestak 20.000 biztanletik gorako udalerriak eta zerbitzu horiek erabiltzen dituztenak bakarrik hartzen ditu: kalean lo egin eta zerbitzu horietara joaten ez dena ez dago zenbatuta.

<BarChart
    data={sh_sexo}
    x=anio_txt
    y=personas_por_100k_hab
    series=sexo
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="100.000 biztanleko"
    title="Etxerik gabeko pertsonak 100.000 biztanleko, sexuaren arabera"
/>

% {formatNumber(sh_perfil[0]?.mujeres_pct, 1)} emakumeak ziren eta % {formatNumber(sh_perfil[0]?.extranjeros_pct, 1)} atzerritarrak. % {formatNumber(sh_perfil[0]?.mas3_pct, 1)}k hiru urte baino gehiago zeramatzan ostatu propiorik gabe.

<Grid cols=2>
<BarChart
    data={sh_edad}
    x=edad
    y=personas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="etxerik gabeko pertsonen %"
    title="Adinaren arabera (%, 2022)"
/>
<BarChart
    data={sh_tiempo}
    x=tiempo
    y=personas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="etxerik gabeko pertsonen %"
    title="Ostatu propiorik gabeko denbora (%, 2022)"
/>
</Grid>

<BarChart
    data={sh_nac}
    x=nacionalidad
    y=personas_pct
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="etxerik gabeko pertsonen %"
    title="Nazionalitatearen arabera (%, 2022; kontinenteek «Extranjera» banakatzen dute)"
/>

### Zergatik galdu zuten ostatua?

Pertsona bakoitzak hainbat arrazoi eman zitzakeen. % {formatNumber(sh_perfil[0]?.desahucio_pct, 1)}k esan zuen etxegabetu egin zutela, % {formatNumber(sh_perfil[0]?.nopago_pct, 1)}k ezin izan zuela ostatua ordaintzen jarraitu eta % {formatNumber(sh_perfil[0]?.trabajo_pct, 1)}k lana galdu zuela.

<BarChart
    data={sh_motivo}
    x=motivo
    y=personas_pct
    swapXY=true
    yFmt='0.0'
    yAxisTitle="etxerik gabeko pertsonen % (erantzun anitza)"
    title="Zuten ostatua uzteko arrazoiak (%, 2022)"
/>

### Erkidegoka

Erkidegoa elkarrizketa egin zen zentroarena da, ez jatorrikoa. Erkidego txikietan laginketa-errorea handia da.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'personas_por_100k_hab', title: 'Etxerik gabeko pertsonak 100.000 biztanleko', fmt: '0.0'},
        {id: 'personas', title: 'Etxerik gabeko pertsonak', fmt: '#,##0'},
        {id: 'plazas_por_100_sin_hogar', title: 'Ostatu-plazak 100 pertsonako', fmt: '0'}
    ]}
/>

## Zentroak eta ostatu-plazak

Etxerik gabeko pertsonei arreta emateko zentroek batez beste **{formatNumber(centros_hitos[0]?.plazas_ult, 0)} ostatu-plaza** eskaintzen zituzten {urtean(centros_hitos[0]?.anio_ult)} ({formatNumber(centros_hitos[0]?.plazas_100k_ult, 1)} 100.000 biztanleko), % {formatNumber(centros_hitos[0]?.ocup_ult, 1)} beteta. Haien gastua {urteko(centros_hitos[0]?.anio_base)} {formatNumber(centros_hitos[0]?.gasto_ult, 0)} milioi eurotan kalkulatzen da ({formatNumber(centros_hitos[0]?.gasto_hab_ult, 2)} euro biztanleko, inflazioa kenduta). 2024ko edizioak egoitza-bazterketako zentroetara zabaldu zuen inkesta; beraz, 2022tik izandako jauzia neurri batean esparru-aldaketagatik da.

<BarChart
    data={centros_es}
    x=anio_txt
    y=plazas_por_100k_hab
    sort=false
    yFmt='0.0'
    yAxisTitle="plazak 100.000 biztanleko"
    title="Etxerik gabeko pertsonentzako ostatu-plazak 100.000 biztanleko"
/>

<BarChart
    data={centros_es}
    x=anio_txt
    y=gasto_eur_hab_real
    sort=false
    yFmt='0.00'
    yAxisTitle="euroak biztanleko, inflazioa kenduta"
    title="Etxerik gabeko pertsonentzako zentroen gastua biztanleko (euro konstanteak)"
/>

### Badago plazarik guztientzat?

Elaborazio propioa, INEren 2022ko bi inkestetatik abiatuta: dauden ostatu-plazak kalkulatutako 100 etxerik gabeko pertsonako. Espainian {formatNumber(centros_hitos[0]?.plazas_100_sh_2022, 1)} plaza zeuden 100 pertsonako. Erkidegoka, {plazas_hitos[0]?.ccaa_min} erkidegoko {formatNumber(plazas_hitos[0]?.min_val, 1)} eta {plazas_hitos[0]?.ccaa_max} erkidegoko {formatNumber(plazas_hitos[0]?.max_val, 1)} artean dago. Bi inkestek ez dute gauza bera hartzen (pertsonenak, 20.000 biztanletik gorako udalerriak bakarrik; zentroenak, guztiak); beraz, ratioa orientagarria da.

<BarChart
    data={plazas_ccaa}
    x=comunidad
    y=plazas_por_100_sin_hogar
    swapXY=true
    yFmt='0'
    yAxisTitle="plazak 100 etxerik gabeko pertsonako"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Ostatu-plazak 100 etxerik gabeko pertsonako, 2022 (elaborazio propioa)"
/>

<DataTable data={plazas_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=plazas_por_100_sin_hogar title="Plazak 100 etxerik gabeko pertsonako" fmt='0.0' />
    <Column id=plazas_existentes title="Plazak" fmt='#,##0' />
    <Column id=personas_sin_hogar title="Etxerik gabeko pertsonak" fmt='#,##0' />
    <Column id=ocupacion_pct title="% okupazioa" fmt='0.0' />
    <Column id=plazas_por_100k_hab title="Plazak 100.000 biztanleko" fmt='0.0' />
    <Column id=gasto_eur_hab_real title="Gastua biztanleko (€ konstanteak)" fmt='0.00' />
</DataTable>

## Espainia Europaren aldean

Eurostatek ez ditu etxegabetzeak ezta etxerik gabeko pertsonak metodo komun batekin argitaratzen, baina bai zenbat pertsonak atzeratzen duten hipotekaren edo alokairuaren ordainketa. {urtean(ue_hitos[0]?.anio_ult)} Espainiako biztanleriaren % {formatNumber(ue_hitos[0]?.es_ret, 1)}ri gertatzen zitzaion, EBko batez besteko % {formatNumber(ue_hitos[0]?.ue_ret, 1)}aren aldean; pobrezia-ataritik behera daudenen artean, % {formatNumber(ue_hitos[0]?.es_ret_pobres, 1)}ri.

<BarChart
    data={ue_retrasos}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="biztanleriaren %"
    seriesColors={{'España': '#dc2626', 'UE-27': '#64748b', 'Otros países': '#93c5fd'}}
    title="Hipotekaren edo alokairuaren ordainketan atzerapenak dituen biztanleria, EBko herrialdeak (%, azken urtea)"
/>

<LineChart
    data={ue_retrasos_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="biztanleriaren %"
    title="Hipotekaren edo alokairuaren ordainketan atzerapenak: Espainia eta erreferentziako herrialdeak (%)"
/>

Merkatuko prezioan alokairuan bizi direnek jasaten dute kostua gehien: Espainian merkatuko maizterren % {formatNumber(ue_hitos[0]?.es_sob_alq, 1)}k errentaren % 40 baino gehiago ematen du etxebizitzan (EB: % {formatNumber(ue_hitos[0]?.ue_sob_alq, 1)}), hipoteka ordaintzen dutenen % {formatNumber(ue_hitos[0]?.es_sob_hip, 1)}aren aldean.

<BarChart
    data={ue_tenencia_es}
    x=regimen
    y=valor
    swapXY=true
    yFmt='0.0'
    yAxisTitle="biztanleriaren %"
    title="Espainia: etxebizitzaren kostuaren gainkarga edukitza-erregimenaren arabera (%, azken urtea)"
/>

<LineChart
    data={ue_sobrecarga_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="merkatuko prezioko maizterren %"
    title="Merkatuko prezioko maizterren etxebizitza-kostuaren gainkarga (%)"
/>

Etxebizitzari buruz gehiago: [parkea eta edukitza](/eu/vivienda/parque-y-tenencia), [alokairua](/eu/vivienda/alquiler), [erosteko ahalegina](/eu/vivienda/esfuerzo) eta [etxebizitza publikoa](/eu/vivienda/vivienda-publica).

---

**Iturriak:**

- [CGPJ, «Efecto de la crisis en los órganos judiciales»](https://www.poderjudicial.es/cgpj/es/Temas/Estadistica-Judicial/Estudios-e-Informes/Efecto-de-la-Crisis-en-los-organos-judiciales/): arrazoiaren araberako botatzeak (2013tik hiruhilekoko serie nazionala), aurkeztutako hipoteka-betearazpenak (2007tik), etxebizitzen legez kanpoko okupazioagatiko ahozko judizio posesorioak, Justizia Auzitegi Nagusika (2020tik) eta probintziaka (2021etik). Datu osoa lehen auzialdiko epaitegiena da; zerbitzu komunenak ez ditu barruti judizial guztiak hartzen. Berrerabilpena iturria aipatuta.
- [Barne Ministerioa, Kriminalitatearen Ataria](https://estadisticasdecriminalidad.ses.mir.es/): etxebizitza-bortxatze eta higiezin-usurpazio egitate ezagunak erkidegoka ([11001](https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/Tabla.htm?path=/Datos11/l0/&file=11001.px)) eta probintziaka ([11002](https://estadisticasdecriminalidad.ses.mir.es/sec/jaxiPx/Tabla.htm?path=/Datos11/l0/&file=11002.px)), 2010etik, polizia autonomikoen datuekin.
- [INE, Hipoteka-betearazpenen estatistika](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176993&menu=ultiDatos&idp=1254735576757): etxebizitzak titularraren eta erkidegoaren arabera ([10741](https://www.ine.es/jaxiT3/Tabla.htm?t=10741)), finkak ([49281](https://www.ine.es/jaxiT3/Tabla.htm?t=49281)) eta pertsona fisikoen ohiko etxebizitzak ([24468](https://www.ine.es/jaxiT3/Tabla.htm?t=24468)).
- [INE, Etxerik gabeko pertsonen inkesta](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176817&menu=resultados&idp=1254735976608) (2005, 2012 eta 2022; erkidegoko taulak [54265](https://www.ine.es/jaxi/Tabla.htm?tpx=54265), [54266](https://www.ine.es/jaxi/Tabla.htm?tpx=54266), [54267](https://www.ine.es/jaxi/Tabla.htm?tpx=54267), [54270](https://www.ine.es/jaxi/Tabla.htm?tpx=54270), [54271](https://www.ine.es/jaxi/Tabla.htm?tpx=54271), [10032](https://www.ine.es/jaxi/Tabla.htm?tpx=10032), [10246](https://www.ine.es/jaxi/Tabla.htm?tpx=10246)) eta [Etxerik gabeko pertsonei arreta emateko zentro eta zerbitzuen inkesta](https://www.ine.es/dynt3/inebase/index.htm?padre=12717) (2018-2024; plazak [75682](https://www.ine.es/jaxi/Tabla.htm?tpx=75682), batez besteko gastua [75678](https://www.ine.es/jaxi/Tabla.htm?tpx=75678), zentroak [75677](https://www.ine.es/jaxi/Tabla.htm?tpx=75677) eta aurreko edizioetako baliokideak). INEren lizentzia: berrerabilpen librea iturria aipatuta.
- Eurostat, EU-SILC: [ilc_mdes06](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes06/default/table) (hipotekaren edo alokairuaren ordainketan atzerapenak) eta [ilc_lvho07c](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07c/default/table) (etxebizitzaren kostuaren gainkarga edukitza-erregimenaren arabera). CC BY 4.0 lizentzia.
- Biztanleria: INE, etengabeko errolda. Etxeak eta etxebizitzak: Etxebizitza eta Hiri Agenda Ministerioa (parkearen kalkulua) eta INE, 2021eko Biztanleriaren eta Etxebizitzen Zentsua (alokairuko etxeak). Euro konstanteak INEren KPIarekin.
