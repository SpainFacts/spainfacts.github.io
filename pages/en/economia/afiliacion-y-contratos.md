---
title: Social Security enrolment, contracts and minimum wage
description: "Workers enrolled in Spain's Social Security month by month by sector, territory, sex, age and nationality; permanent and temporary contracts before and after the labour reform; public and private temporary employment compared with the EU; minimum wage in constant euros since 1980, Kaitz index and furlough schemes (ERTE)."
i18n_origen: 9adb8baebf57
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql mensual
SELECT
    fecha,
    strftime(fecha, '%m/%Y') AS mes_txt,
    afiliados,
    afiliados_desest,
    variacion_interanual,
    variacion_interanual_pct,
    afiliados_por_100_16_64
FROM mother.afiliacion_mensual
WHERE sector = 'Total'
ORDER BY fecha
```

```sql mensual_largo
SELECT fecha, 'Afiliados medios' AS serie, afiliados / 1000000 AS millones
FROM mother.afiliacion_mensual WHERE sector = 'Total'
UNION ALL
SELECT fecha, 'Desestacionalizados' AS serie, afiliados_desest / 1000000 AS millones
FROM mother.afiliacion_mensual WHERE sector = 'Total' AND afiliados_desest IS NOT NULL
ORDER BY fecha, serie
```

```sql mensual_hitos
SELECT
    (SELECT strftime(fecha, '%m/%Y') FROM mother.afiliacion_mensual WHERE sector = 'Total' AND fecha < DATE '2014-01-01' ORDER BY afiliados DESC LIMIT 1) AS mes_max_precrisis,
    (SELECT afiliados FROM mother.afiliacion_mensual WHERE sector = 'Total' AND fecha < DATE '2014-01-01' ORDER BY afiliados DESC LIMIT 1) AS max_precrisis,
    (SELECT strftime(fecha, '%m/%Y') FROM mother.afiliacion_mensual WHERE sector = 'Total' AND fecha >= DATE '2008-01-01' AND fecha < DATE '2016-01-01' ORDER BY afiliados ASC LIMIT 1) AS mes_min_crisis,
    (SELECT afiliados FROM mother.afiliacion_mensual WHERE sector = 'Total' AND fecha >= DATE '2008-01-01' AND fecha < DATE '2016-01-01' ORDER BY afiliados ASC LIMIT 1) AS min_crisis
```

```sql sectores_desest
SELECT fecha, sector, afiliados_desest / 1000000 AS millones, variacion_interanual_pct
FROM mother.afiliacion_mensual
WHERE sector <> 'Total' AND afiliados_desest IS NOT NULL
ORDER BY fecha, sector
```

```sql cambio_seccion
SELECT
    nombre,
    sector,
    cambio,
    cambio_pct,
    contribucion_pct,
    afiliados_fin,
    CAST(CAST(anio_inicio AS INTEGER) AS VARCHAR) AS anio_inicio,
    CAST(CAST(anio_fin AS INTEGER) AS VARCHAR) AS anio_fin
FROM mother.afiliacion_sector_cambio
WHERE nivel = 'seccion'
ORDER BY cambio DESC
```

```sql cambio_division
SELECT
    nombre,
    sector,
    afiliados_inicio,
    afiliados_fin,
    cambio,
    cambio_pct / 100 AS cambio_pct,
    mujeres_pct_fin / 100 AS mujeres_pct_fin
FROM mother.afiliacion_sector_cambio
WHERE nivel = 'division' AND afiliados_inicio >= 10000
ORDER BY cambio DESC
```

```sql cambio_resumen
SELECT
    max(anio_inicio) AS anio_inicio,
    max(anio_fin) AS anio_fin,
    sum(cambio) AS cambio_total,
    max(nombre) FILTER (WHERE rk = 1) AS div1,
    max(cambio) FILTER (WHERE rk = 1) AS div1_cambio,
    max(nombre) FILTER (WHERE rk = 2) AS div2,
    max(cambio) FILTER (WHERE rk = 2) AS div2_cambio
FROM (
    SELECT *, row_number() OVER (ORDER BY cambio DESC) AS rk
    FROM mother.afiliacion_sector_cambio
    WHERE nivel = 'division'
)
```

```sql terr_ccaa
SELECT
    a.cod,
    a.nombre AS comunidad,
    t.ruta,
    a.afiliados,
    a.afiliados_por_100_16_64,
    a.variacion_interanual_pct / 100 AS variacion_interanual,
    a.autonomos_pct / 100 AS autonomos,
    a.extranjeros_pct / 100 AS extranjeros,
    strftime(a.fecha, '%m/%Y') AS mes_txt
FROM mother.afiliacion_territorio a
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = a.cod
WHERE a.nivel = 'ccaa' AND a.fecha = (SELECT max(fecha) FROM mother.afiliacion_territorio)
ORDER BY a.afiliados_por_100_16_64 DESC
```

```sql terr_prov
SELECT
    a.cod,
    a.nombre AS provincia,
    t.ruta,
    a.afiliados,
    a.afiliados_por_100_16_64,
    a.variacion_interanual_pct / 100 AS variacion_interanual,
    a.extranjeros_pct / 100 AS extranjeros
FROM mother.afiliacion_territorio a
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = a.cod
WHERE a.nivel = 'provincia' AND a.fecha = (SELECT max(fecha) FROM mother.afiliacion_territorio)
ORDER BY a.afiliados_por_100_16_64 DESC
```

```sql terr_resumen
SELECT
    (SELECT comunidad FROM ${terr_ccaa} ORDER BY afiliados_por_100_16_64 DESC LIMIT 1) AS max_nombre,
    (SELECT afiliados_por_100_16_64 FROM ${terr_ccaa} ORDER BY afiliados_por_100_16_64 DESC LIMIT 1) AS max_valor,
    (SELECT comunidad FROM ${terr_ccaa} ORDER BY afiliados_por_100_16_64 ASC LIMIT 1) AS min_nombre,
    (SELECT afiliados_por_100_16_64 FROM ${terr_ccaa} ORDER BY afiliados_por_100_16_64 ASC LIMIT 1) AS min_valor,
    (SELECT max(mes_txt) FROM ${terr_ccaa}) AS mes_txt,
    (SELECT afiliados_por_100_16_64 FROM mother.afiliacion_territorio WHERE nivel = 'pais' ORDER BY fecha DESC LIMIT 1) AS espana
```

```sql perfil_edad
SELECT tramo_edad, sexo, afiliados, strftime(fecha, '%m/%Y') AS mes_txt
FROM mother.afiliacion_perfil
WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_perfil)
  AND sexo <> 'Total' AND tramo_edad <> 'Total'
ORDER BY tramo_edad, sexo
```

```sql perfil_resumen
SELECT
    strftime(max(fecha), '%m/%Y') AS mes_txt,
    max(afiliados_pct) FILTER (WHERE sexo = 'Mujeres' AND tramo_edad = 'Total') AS mujeres_pct,
    sum(afiliados) FILTER (WHERE sexo = 'Total' AND tramo_edad IN ('55-59', '60-64', '65 y más'))
        / max(afiliados) FILTER (WHERE sexo = 'Total' AND tramo_edad = 'Total') * 100 AS mayores55_pct,
    sum(afiliados) FILTER (WHERE sexo = 'Total' AND tramo_edad IN ('16-19', '20-24', '25-29'))
        / max(afiliados) FILTER (WHERE sexo = 'Total' AND tramo_edad = 'Total') * 100 AS menores30_pct
FROM mother.afiliacion_perfil
WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_perfil)
```

```sql extranjeros_serie
SELECT fecha, extranjeros_pct, extranjeros / 1000000 AS extranjeros_millones
FROM mother.afiliacion_territorio
WHERE nivel = 'pais'
ORDER BY fecha
```

```sql extranjeros_paises
SELECT
    pais,
    afiliados,
    pct_extranjeros / 100 AS pct_extranjeros,
    variacion_interanual_pct / 100 AS variacion_interanual,
    mujeres_pct / 100 AS mujeres,
    strftime(fecha, '%m/%Y') AS mes_txt
FROM mother.afiliacion_extranjeros
WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_extranjeros) AND cod_pais <> 'ES'
ORDER BY afiliados DESC
```

```sql contratos_anual
SELECT
    CASE WHEN count(DISTINCT mes) < 12
        THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)'
        ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt,
    anio,
    sum(contratos) AS contratos,
    100.0 * sum(indefinidos) / sum(contratos) AS indefinidos_pct,
    sum(contratos) / 1000000 AS contratos_millones
FROM mother.afiliacion_contratos_registrados
WHERE nivel = 'pais'
GROUP BY anio
ORDER BY anio
```

```sql contratos_resumen
SELECT
    max(indefinidos_pct) FILTER (WHERE anio = 2021) AS pct_2021,
    max(indefinidos_pct) FILTER (WHERE anio = 2022) AS pct_2022,
    max(indefinidos_pct) FILTER (WHERE anio = (SELECT max(anio) FROM ${contratos_anual})) AS pct_ultimo,
    max(anio_txt) FILTER (WHERE anio = (SELECT max(anio) FROM ${contratos_anual})) AS anio_ultimo
FROM ${contratos_anual}
```

```sql stock_tipo
SELECT fecha, 'Temporales' AS tipo, temporales_pct AS pct FROM mother.afiliacion_contratos WHERE nivel = 'pais'
UNION ALL
SELECT fecha, 'Fijos discontinuos' AS tipo, fijos_discontinuos_pct AS pct FROM mother.afiliacion_contratos WHERE nivel = 'pais'
UNION ALL
SELECT fecha, 'Tiempo parcial (indefinidos y temporales)' AS tipo, parcial_pct AS pct FROM mother.afiliacion_contratos WHERE nivel = 'pais'
ORDER BY fecha, tipo
```

```sql stock_resumen
SELECT
    strftime(min(fecha), '%m/%Y') AS mes_ini,
    strftime(max(fecha), '%m/%Y') AS mes_fin,
    arg_min(temporales_pct, fecha) AS temp_ini,
    arg_max(temporales_pct, fecha) AS temp_fin,
    arg_min(fijos_discontinuos_pct, fecha) AS fd_ini,
    arg_max(fijos_discontinuos_pct, fecha) AS fd_fin,
    arg_max(parcial_pct, fecha) AS parcial_fin
FROM mother.afiliacion_contratos
WHERE nivel = 'pais'
```

```sql contratos_edad
SELECT tramo_edad, temporales_pct, fijos_discontinuos_pct, parcial_pct
FROM mother.afiliacion_contratos_edad
WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_contratos_edad)
  AND sexo = 'Total' AND tramo_edad <> 'Total'
ORDER BY tramo_edad
```

```sql temporalidad
SELECT fecha, sector, tasa_temporalidad_pct
FROM mother.afiliacion_temporalidad
WHERE sexo = 'Ambos sexos'
ORDER BY fecha, sector
```

```sql temporalidad_resumen
SELECT
    max(anio) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad)) AS anio,
    max(trimestre) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad)) AS trimestre,
    max(tasa_temporalidad_pct) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad) AND sector = 'Público') AS publico,
    max(tasa_temporalidad_pct) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad) AND sector = 'Privado') AS privado,
    max(tasa_temporalidad_pct) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad) AND sector = 'Total') AS total,
    max(fijos_discontinuos_pct) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad) AND sector = 'Total') AS fijos_discontinuos
FROM mother.afiliacion_temporalidad
WHERE sexo = 'Ambos sexos'
```

```sql temporalidad_ue
SELECT
    pais,
    temporales_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio
FROM mother.afiliacion_temporalidad_ue
WHERE nacionalidad = 'Total'
  AND anio = (SELECT max(anio) FROM mother.afiliacion_temporalidad_ue WHERE cod_pais = 'ES')
  AND temporales_pct IS NOT NULL
ORDER BY temporales_pct DESC
```

```sql temporalidad_ue_serie
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS anio, pais, temporales_pct
FROM mother.afiliacion_temporalidad_ue
WHERE nacionalidad = 'Total' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql temporalidad_ue_resumen
SELECT
    max(anio) AS anio,
    max(temporales_pct) FILTER (WHERE cod_pais = 'ES' AND nacionalidad = 'Total') AS es,
    max(temporales_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND nacionalidad = 'Total') AS ue,
    max(temporales_pct) FILTER (WHERE cod_pais = 'ES' AND nacionalidad = 'Extranjeros') AS es_ext,
    max(temporales_pct) FILTER (WHERE cod_pais = 'ES' AND nacionalidad = 'Nacionales') AS es_nac
FROM mother.afiliacion_temporalidad_ue
WHERE anio = (SELECT max(anio) FROM mother.afiliacion_temporalidad_ue WHERE cod_pais = 'ES')
```

```sql smi
SELECT
    make_date(CAST(anio AS INTEGER), 1, 1) AS anio_fecha,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    anio,
    smi_mes,
    smi_mes_real,
    smi_anual,
    smi_anual_real,
    incremento_pct / 100 AS incremento,
    incremento_real_pct / 100 AS incremento_real,
    norma,
    anio_base,
    origen_deflactor
FROM mother.afiliacion_smi
ORDER BY anio
```

```sql smi_largo
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS anio, 'En euros de ' || CAST(CAST(anio_base AS INTEGER) AS VARCHAR) AS serie, smi_mes_real AS euros
FROM mother.afiliacion_smi
UNION ALL
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS anio, 'Nominal' AS serie, smi_mes AS euros
FROM mother.afiliacion_smi
ORDER BY anio, serie
```

```sql smi_resumen
SELECT
    max(smi_mes) FILTER (WHERE anio = (SELECT max(anio) FROM mother.afiliacion_smi)) AS ultimo,
    max(smi_mes_real) FILTER (WHERE anio = (SELECT max(anio) FROM mother.afiliacion_smi)) AS ultimo_real,
    max(anio) AS anio_ultimo,
    max(norma) FILTER (WHERE anio = (SELECT max(anio) FROM mother.afiliacion_smi)) AS norma_ultima,
    max(smi_mes_real) FILTER (WHERE anio = 1980) AS real_1980,
    max(smi_mes_real) FILTER (WHERE anio = 2018) AS real_2018,
    max(smi_mes_real) FILTER (WHERE anio = 2019) AS real_2019,
    min(smi_mes_real) FILTER (WHERE anio BETWEEN 1980 AND 2017) AS real_min,
    arg_min(anio, smi_mes_real) FILTER (WHERE anio BETWEEN 1980 AND 2017) AS anio_min,
    max(anio_base) AS anio_base,
    max(incremento_pct) FILTER (WHERE anio = (SELECT max(anio) FROM mother.afiliacion_smi)) AS incremento_ultimo
FROM mother.afiliacion_smi
```

```sql kaitz
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS anio, pais, kaitz_mediana_pct
FROM mother.afiliacion_smi_kaitz
WHERE cod_pais IN ('ES', 'DE', 'FR', 'PT', 'GB', 'NL', 'US') AND kaitz_mediana_pct IS NOT NULL
ORDER BY anio, pais
```

```sql kaitz_ult
SELECT pais, kaitz_mediana_pct, CASE WHEN cod_pais = 'ES' THEN 'España' ELSE 'Otros' END AS grupo, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio
FROM mother.afiliacion_smi_kaitz
WHERE anio = (SELECT max(anio) FROM mother.afiliacion_smi_kaitz WHERE cod_pais = 'ES') AND kaitz_mediana_pct IS NOT NULL
ORDER BY kaitz_mediana_pct DESC
```

```sql smi_ue
SELECT pais, smi_eur, smi_pps, CASE WHEN cod_pais = 'ES' THEN 'España' ELSE 'Otros' END AS grupo, strftime(fecha, '%m/%Y') AS mes_txt
FROM mother.afiliacion_smi_ue
WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_smi_ue WHERE cod_pais = 'ES') AND smi_pps IS NOT NULL
ORDER BY smi_pps DESC
```

```sql smi_ue_serie
SELECT fecha, pais, smi_eur_real
FROM mother.afiliacion_smi_ue
WHERE cod_pais IN ('ES', 'DE', 'FR', 'PT', 'NL', 'GR', 'PL') AND smi_eur_real IS NOT NULL
ORDER BY fecha, pais
```

```sql smi_ue_resumen
SELECT
    max(mes_txt) AS mes_txt,
    max(smi_eur) FILTER (WHERE pais = 'España') AS es_eur,
    max(smi_pps) FILTER (WHERE pais = 'España') AS es_pps,
    (SELECT count(*) FROM ${smi_ue} WHERE smi_pps > (SELECT smi_pps FROM ${smi_ue} WHERE pais = 'España')) + 1 AS puesto_pps,
    count(*) AS paises
FROM ${smi_ue}
```

```sql alcance
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    anio,
    jornada,
    trabajadores_pct
FROM mother.afiliacion_smi_alcance
WHERE sexo = 'Ambos sexos' AND orden = 1
ORDER BY anio, jornada
```

```sql alcance_resumen
SELECT
    max(anio) AS anio,
    max(trabajadores_pct) FILTER (WHERE jornada = 'Total' AND sexo = 'Ambos sexos') AS total,
    max(trabajadores_pct) FILTER (WHERE jornada = 'Tiempo completo' AND sexo = 'Ambos sexos') AS completo,
    max(trabajadores_pct) FILTER (WHERE jornada = 'Total' AND sexo = 'Mujeres') AS mujeres,
    max(trabajadores_pct) FILTER (WHERE jornada = 'Total' AND sexo = 'Hombres') AS hombres
FROM mother.afiliacion_smi_alcance
WHERE orden = 1 AND anio = (SELECT max(anio) FROM mother.afiliacion_smi_alcance)
```

```sql kaitz_ccaa
SELECT
    s.cod,
    s.nombre AS comunidad,
    t.ruta,
    s.smi_sobre_mediana_pct / 100 AS smi_sobre_mediana,
    s.smi_sobre_media_pct / 100 AS smi_sobre_media,
    s.ganancia_mediana,
    s.smi_anual,
    CAST(CAST(s.anio AS INTEGER) AS VARCHAR) AS anio
FROM mother.afiliacion_smi_ccaa s
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = s.cod
WHERE s.nivel = 'ccaa' AND s.anio = (SELECT max(anio) FROM mother.afiliacion_smi_ccaa)
ORDER BY smi_sobre_mediana DESC
```

```sql kaitz_espana
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS anio, smi_sobre_mediana_pct, smi_sobre_media_pct
FROM mother.afiliacion_smi_ccaa
WHERE nivel = 'pais'
ORDER BY anio
```

```sql kaitz_ccaa_resumen
SELECT
    max(anio) AS anio,
    (SELECT comunidad FROM ${kaitz_ccaa} ORDER BY smi_sobre_mediana DESC LIMIT 1) AS max_nombre,
    (SELECT smi_sobre_mediana FROM ${kaitz_ccaa} ORDER BY smi_sobre_mediana DESC LIMIT 1) * 100 AS max_valor,
    (SELECT comunidad FROM ${kaitz_ccaa} ORDER BY smi_sobre_mediana ASC LIMIT 1) AS min_nombre,
    (SELECT smi_sobre_mediana FROM ${kaitz_ccaa} ORDER BY smi_sobre_mediana ASC LIMIT 1) * 100 AS min_valor,
    (SELECT smi_sobre_mediana_pct FROM mother.afiliacion_smi_ccaa WHERE nivel = 'pais' ORDER BY anio DESC LIMIT 1) AS espana
FROM ${kaitz_ccaa}
```

```sql erte
SELECT fecha, etapa, trabajadores_erte, erte_por_100_afiliados
FROM mother.afiliacion_erte
ORDER BY fecha, etapa
```

```sql erte_resumen
SELECT
    (SELECT strftime(fecha, '%m/%Y') FROM mother.afiliacion_erte ORDER BY trabajadores_erte DESC LIMIT 1) AS mes_max,
    (SELECT trabajadores_erte FROM mother.afiliacion_erte ORDER BY trabajadores_erte DESC LIMIT 1) AS max,
    (SELECT erte_por_100_afiliados FROM mother.afiliacion_erte ORDER BY trabajadores_erte DESC LIMIT 1) AS max_100,
    (SELECT strftime(max(fecha), '%m/%Y') FROM mother.afiliacion_erte) AS mes_ult,
    (SELECT sum(trabajadores_erte) FROM mother.afiliacion_erte WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_erte)) AS ultimo
```

# 📋 Social Security enrolment, contracts and minimum wage

How many people pay Social Security contributions each month, in which sectors and territories, on what contracts, and how much the minimum wage is. **Enrolment** (afiliación) counts registered workers (employees and self-employed) as a monthly average: it is published every month, goes down to province level and is the fastest employment figure. Contracts are those registered with the public employment service (SEPE); temporary employment comes from the INE Labour Force Survey (EPA). Euros from past years are in constant {smi_resumen[0]?.anio_base} euros.

<Grid cols=4>
    <KpiCard
        title="Workers enrolled in Social Security"
        value={mensual.slice(-1)[0]?.afiliados}
        formattedValue="{formatNumber(mensual.slice(-1)[0]?.afiliados / 1000000, 2)} million"
        period="average for {mensual.slice(-1)[0]?.mes_txt}"
        change={mensual.slice(-1)[0]?.variacion_interanual_pct?.toFixed(1)}
        changePeriod="vs a year earlier"
        direction="positive-up"
        source="Social Security"
        sparklineData={mensual.slice(-60).map(d => ({...d, y: d.afiliados}))}
    />
    <KpiCard
        title="Enrolled workers per 100 residents aged 16-64"
        value={mensual.slice(-1)[0]?.afiliados_por_100_16_64}
        formattedValue="{formatNumber(mensual.slice(-1)[0]?.afiliados_por_100_16_64, 1)}"
        period="{mensual.slice(-1)[0]?.mes_txt}"
        direction="positive-up"
        source="Social Security and INE"
        sparklineData={mensual.filter(d => d.afiliados_por_100_16_64 != null).slice(-60).map(d => ({...d, y: d.afiliados_por_100_16_64}))}
    />
    <KpiCard
        title="Temporary employment"
        value={temporalidad_resumen[0]?.total}
        formattedValue="{formatNumber(temporalidad_resumen[0]?.total, 1)} %"
        period="of employees, Q{temporalidad_resumen[0]?.trimestre} {temporalidad_resumen[0]?.anio} · public sector {formatNumber(temporalidad_resumen[0]?.publico, 1)} %"
        direction="positive-down"
        source="INE / EPA"
        sparklineData={temporalidad.filter(d => d.sector === 'Total').map(d => ({...d, y: d.tasa_temporalidad_pct}))}
    />
    <KpiCard
        title="Minimum wage"
        value={smi_resumen[0]?.ultimo}
        formattedValue="{formatNumber(smi_resumen[0]?.ultimo, 0)} € a month"
        period="in 14 payments, {smi_resumen[0]?.anio_ultimo}"
        change={smi_resumen[0]?.incremento_ultimo?.toFixed(1)}
        changePeriod="vs the previous year (nominal)"
        direction="positive-up"
        source="BOE / Ministry of Labour"
        sparklineData={smi.map(d => ({...d, y: d.smi_mes_real}))}
    />
</Grid>

## How many people contribute each month

In {mensual.slice(-1)[0]?.mes_txt} the average number of enrolled workers was {formatNumber(mensual.slice(-1)[0]?.afiliados, 0)}, {formatNumber(mensual.slice(-1)[0]?.variacion_interanual, 0)} more than a year earlier. Before the financial crisis the peak was {formatNumber(mensual_hitos[0]?.max_precrisis, 0)} ({mensual_hitos[0]?.mes_max_precrisis}); the later low, {formatNumber(mensual_hitos[0]?.min_crisis, 0)} ({mensual_hitos[0]?.mes_min_crisis}). The seasonally adjusted series, published by Social Security since 2022, removes the effect of summer and the Christmas season. Workers on furlough (ERTE) remain enrolled and are counted here.

<LineChart
    data={mensual_largo}
    x=fecha
    y=millones
    series=serie
    yFmt='0.0'
    yAxisTitle="million enrolled workers"
    title="Workers enrolled in Social Security (monthly average, all schemes)"
/>

For every 100 residents aged 16 to 64 there are now {formatNumber(mensual.slice(-1)[0]?.afiliados_por_100_16_64, 1)} enrolled workers. This is not an employment rate: it includes people over 64 who still work and counts twice anyone with two jobs in different schemes.

<LineChart
    data={mensual.filter(d => d.afiliados_por_100_16_64 != null)}
    x=fecha
    y=afiliados_por_100_16_64
    yFmt='0.0'
    yAxisTitle="enrolled per 100 residents aged 16-64"
    title="Enrolled workers per 100 residents aged 16 to 64"
/>

## Which sectors have created jobs

<LineChart
    data={sectores_desest}
    x=fecha
    y=variacion_interanual_pct
    series=sector
    yFmt='0.0"%"'
    yAxisTitle="% vs the same month a year earlier"
    title="Year-on-year change in enrolled workers by broad sector"
/>

Own calculation based on Social Security enrolment by activity (NACE Rev. 2): difference between the average for {cambio_resumen[0]?.anio_inicio} and for {cambio_resumen[0]?.anio_fin}, the last full year with that classification. Over that period enrolment grew by {formatNumber(cambio_resumen[0]?.cambio_total, 0)} people; the two activities that added most were {cambio_resumen[0]?.div1} ({formatNumber(cambio_resumen[0]?.div1_cambio, 0)}) and {cambio_resumen[0]?.div2} ({formatNumber(cambio_resumen[0]?.div2_cambio, 0)}). Mind the starting year: in 2021 hospitality and leisure had not yet recovered from the pandemic, so part of their increase is recovery. Activity names are shown in Spanish, as published.

<BarChart
    data={cambio_seccion}
    x=nombre
    y=cambio
    series=sector
    swapXY=true
    sort=false
    yFmt='#,##0'
    yAxisTitle="enrolled workers"
    title="Change in enrolled workers by section of activity, {cambio_seccion[0]?.anio_inicio}-{cambio_seccion[0]?.anio_fin}"
/>

<DataTable data={cambio_division} rows=10 search=true>
    <Column id=nombre title="Activity (NACE division)" />
    <Column id=sector title="Sector" />
    <Column id=afiliados_inicio title="Enrolled at start" fmt=num0 />
    <Column id=afiliados_fin title="Enrolled at end" fmt=num0 />
    <Column id=cambio title="Change" fmt=num0 contentType=bar barColor="#bbf7d0" />
    <Column id=cambio_pct title="Change %" fmt=pct1 contentType=delta />
    <Column id=mujeres_pct_fin title="Women" fmt=pct0 />
</DataTable>

## Where there are most enrolled workers per resident

Enrolled workers per 100 residents aged 16 to 64 in {terr_resumen[0]?.mes_txt}, by province of the contribution account. It ranges from {formatNumber(terr_resumen[0]?.max_valor, 1)} in {terr_resumen[0]?.max_nombre} to {formatNumber(terr_resumen[0]?.min_valor, 1)} in {terr_resumen[0]?.min_nombre}; the figure for Spain is {formatNumber(terr_resumen[0]?.espana, 1)}. Regions with many company headquarters (Madrid) or much seasonal work (Balearic Islands) come out high because workers are counted where contributions are paid, not where they live. Click a territory to see its page.

<MapaEspana
    data={terr_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="afiliados_por_100_16_64"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Social Security, INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'afiliados_por_100_16_64', title: 'Enrolled per 100 residents 16-64', fmt: '0.0'},
        {id: 'afiliados', title: 'Enrolled workers', fmt: '#,##0'},
        {id: 'variacion_interanual', title: 'Change in a year', fmt: 'pct1'}
    ]}
/>

<DataTable data={terr_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Region" />
    <Column id=afiliados_por_100_16_64 title="Per 100 residents 16-64" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=afiliados title="Enrolled workers" fmt=num0 />
    <Column id=variacion_interanual title="Change in a year" fmt=pct1 contentType=delta />
    <Column id=autonomos title="Self-employed" fmt=pct1 />
    <Column id=extranjeros title="Foreigners" fmt=pct1 />
</DataTable>

<MapaEspana
    data={terr_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod"
    value="afiliados_por_100_16_64"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Social Security, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'afiliados_por_100_16_64', title: 'Enrolled per 100 residents 16-64', fmt: '0.0'},
        {id: 'afiliados', title: 'Enrolled workers', fmt: '#,##0'},
        {id: 'extranjeros', title: 'Foreigners', fmt: 'pct1'}
    ]}
/>

## Who contributes: sex, age and nationality

In {perfil_resumen[0]?.mes_txt} women made up {formatNumber(perfil_resumen[0]?.mujeres_pct, 1)} % of enrolled workers. Those under 30 account for {formatNumber(perfil_resumen[0]?.menores30_pct, 1)} % and those aged 55 or over for {formatNumber(perfil_resumen[0]?.mayores55_pct, 1)} %.

<BarChart
    data={perfil_edad}
    x=tramo_edad
    y=afiliados
    series=sexo
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="enrolled workers"
    title="Enrolled workers by age and sex, {perfil_edad[0]?.mes_txt}"
/>

Foreign workers now make up {formatNumber(extranjeros_serie.slice(-1)[0]?.extranjeros_pct, 1)} % of the total. By nationality, in {extranjeros_paises[0]?.mes_txt} the largest groups were from {extranjeros_paises[0]?.pais} ({formatNumber(extranjeros_paises[0]?.afiliados, 0)}), {extranjeros_paises[1]?.pais} ({formatNumber(extranjeros_paises[1]?.afiliados, 0)}) and {extranjeros_paises[2]?.pais} ({formatNumber(extranjeros_paises[2]?.afiliados, 0)}).

<LineChart
    data={extranjeros_serie}
    x=fecha
    y=extranjeros_pct
    yFmt='0.0"%"'
    yAxisTitle="% of enrolled workers"
    title="Foreign enrolled workers as a share of the total"
/>

<DataTable data={extranjeros_paises} rows=15 search=true>
    <Column id=pais title="Nationality" />
    <Column id=afiliados title="Enrolled workers" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=pct_extranjeros title="% of foreigners" fmt=pct1 />
    <Column id=variacion_interanual title="Change in a year" fmt=pct1 contentType=delta />
    <Column id=mujeres title="Women" fmt=pct0 />
</DataTable>

## What changed with the 2022 labour reform

The labour reform (Royal Decree-law 32/2021) restricted temporary contracts from 30 March 2022 and pushed towards permanent and seasonal permanent (fijo discontinuo) contracts. Among contracts signed, permanent ones went from {formatNumber(contratos_resumen[0]?.pct_2021, 1)} % in 2021 to {formatNumber(contratos_resumen[0]?.pct_2022, 1)} % in 2022 and {formatNumber(contratos_resumen[0]?.pct_ultimo, 1)} % in {contratos_resumen[0]?.anio_ultimo}. There are still many more temporary contracts than permanent ones because each temporary contract is short and is signed several times a year.

<BarChart
    data={contratos_anual}
    x=anio_txt
    y=indefinidos_pct
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% of registered contracts"
    title="Permanent contracts as a share of all contracts signed"
/>

The stock gives a better picture: among General Scheme workers with a contract, temporary ones were {formatNumber(stock_resumen[0]?.temp_ini, 1)} % in {stock_resumen[0]?.mes_ini} and {formatNumber(stock_resumen[0]?.temp_fin, 1)} % in {stock_resumen[0]?.mes_fin}. Seasonal permanent workers, who only work part of the year and are not counted as registered unemployed while inactive, went from {formatNumber(stock_resumen[0]?.fd_ini, 1)} % to {formatNumber(stock_resumen[0]?.fd_fin, 1)} %.

<LineChart
    data={stock_tipo}
    x=fecha
    y=pct
    series=tipo
    yFmt='0.0"%"'
    yAxisTitle="% of General Scheme workers with a contract"
    title="General Scheme workers by type of contract"
/>

<BarChart
    data={contratos_edad}
    x=tramo_edad
    y=temporales_pct
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% on a temporary contract"
    title="Workers on temporary contracts by age (General Scheme, latest month)"
/>

Social Security does not publish how many contracts end because the worker did not pass the probation period: its termination files do not include the cause.

## Temporary employment: higher in the public sector than in the private sector

According to the EPA, in Q{temporalidad_resumen[0]?.trimestre} {temporalidad_resumen[0]?.anio} {formatNumber(temporalidad_resumen[0]?.publico, 1)} % of public-sector employees and {formatNumber(temporalidad_resumen[0]?.privado, 1)} % of private-sector employees had a temporary contract. Comparing the third quarter of each year, temporary employment was higher in the private sector until 2018 and has been higher in the public sector since 2019. The 2022 reform, which did not change the rules for interim public staff, cut private temporary employment and widened the gap.

<LineChart
    data={temporalidad}
    x=fecha
    y=tasa_temporalidad_pct
    series=sector
    yFmt='0.0"%"'
    yAxisTitle="% of employees"
    title="Temporary employment rate by sector (EPA, quarterly)"
/>

In {temporalidad_ue_resumen[0]?.anio} Spain's temporary employment rate (employees aged 15 to 64, Eurostat definition) was {formatNumber(temporalidad_ue_resumen[0]?.es, 1)} %, compared with {formatNumber(temporalidad_ue_resumen[0]?.ue, 1)} % in the EU-27. Among foreign employees it reaches {formatNumber(temporalidad_ue_resumen[0]?.es_ext, 1)} %, compared with {formatNumber(temporalidad_ue_resumen[0]?.es_nac, 1)} % among Spanish nationals.

<LineChart
    data={temporalidad_ue_serie}
    x=anio
    y=temporales_pct
    series=pais
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% of employees aged 15-64"
    title="Temporary employment in Spain and the EU (Eurostat, annual)"
/>

<BarChart
    data={temporalidad_ue}
    x=pais
    y=temporales_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% of employees aged 15-64"
    title="Temporary employment in Europe, {temporalidad_ue[0]?.anio}"
/>

## Minimum wage: its highest real value since 1980

The {smi_resumen[0]?.anio_ultimo} minimum wage is {formatNumber(smi_resumen[0]?.ultimo, 0)} € a month in 14 payments ({smi_resumen[0]?.norma_ultima}). In {smi_resumen[0]?.anio_base} euros, the 1980 minimum wage was worth {formatNumber(smi_resumen[0]?.real_1980, 0)} €; it bottomed out in {smi_resumen[0]?.anio_min} ({formatNumber(smi_resumen[0]?.real_min, 0)} €), went from {formatNumber(smi_resumen[0]?.real_2018, 0)} € in 2018 to {formatNumber(smi_resumen[0]?.real_2019, 0)} € in 2019 with the 22 % rise, and is now worth {formatNumber(smi_resumen[0]?.ultimo_real, 0)} €. Until 1998 there were lower minimum wages for under-18s; the general one is always shown here. When there were two rises in one year, the chart shows the last amount and the table the average for the year.

<LineChart
    data={smi_largo}
    x=anio
    y=euros
    series=serie
    xFmt='yyyy'
    yFmt='#,##0" €"'
    yAxisTitle="€ a month (14 payments)"
    title="Monthly statutory minimum wage, nominal and in constant euros"
/>

<DataTable data={smi} rows=10 sort="anio desc">
    <Column id=anio_txt title="Year" />
    <Column id=smi_mes title="€ a month" fmt='#,##0.00' />
    <Column id=smi_mes_real title="{smi_resumen[0]?.anio_base} €" fmt=num0 />
    <Column id=incremento title="Nominal rise" fmt=pct1 />
    <Column id=incremento_real title="Real rise" fmt=pct1 contentType=delta />
    <Column id=norma title="Legal instrument" />
</DataTable>

### Compared with the median wage

The Kaitz index divides the minimum wage by the median wage of full-time workers: it measures how much the minimum weighs in each labour market. With OECD data, Spain's in {kaitz_ult[0]?.anio} is {formatNumber(kaitz_ult.find(d => d.pais === 'España')?.kaitz_mediana_pct, 1)} %.

<LineChart
    data={kaitz}
    x=anio
    y=kaitz_mediana_pct
    series=pais
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% of the full-time median wage"
    title="Minimum wage relative to the median wage (Kaitz index, OECD)"
/>

<BarChart
    data={kaitz_ult}
    x=pais
    y=kaitz_mediana_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% of the median wage"
    title="Kaitz index in the OECD, {kaitz_ult[0]?.anio}"
/>

### Compared with Europe

Eurostat publishes the monthly minimum wage (spreading extra payments over 12 months) in euros and in purchasing power standards (PPS), which correct for price differences between countries. In {smi_ue_resumen[0]?.mes_txt} Spain's was {formatNumber(smi_ue_resumen[0]?.es_eur, 0)} € and {formatNumber(smi_ue_resumen[0]?.es_pps, 0)} PPS, number {smi_ue_resumen[0]?.puesto_pps} of {smi_ue_resumen[0]?.paises} countries with a statutory minimum wage in purchasing power. Italy, Austria, Denmark, Finland and Sweden have no statutory minimum wage: it is set by collective agreements.

<BarChart
    data={smi_ue}
    x=pais
    y=smi_pps
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    yAxisTitle="PPS a month"
    title="Monthly minimum wage in purchasing power standards, {smi_ue[0]?.mes_txt}"
/>

<LineChart
    data={smi_ue_serie}
    x=fecha
    y=smi_eur_real
    series=pais
    yFmt='#,##0" €"'
    yAxisTitle="constant € a month (12 payments)"
    title="Monthly minimum wage in constant euros (Eurostat, deflated with each country's CPI)"
/>

### How many workers it reaches

The INE Wage Structure Survey groups employees by their annual earnings in multiples of the minimum wage. In {alcance_resumen[0]?.anio}, {formatNumber(alcance_resumen[0]?.total, 1)} % of employees earned less than one annual minimum wage over the year ({formatNumber(alcance_resumen[0]?.mujeres, 1)} % of women and {formatNumber(alcance_resumen[0]?.hombres, 1)} % of men); among full-time workers, {formatNumber(alcance_resumen[0]?.completo, 1)} %. These are not workers paid below the minimum: most worked part-time or only part of the year.

<BarChart
    data={alcance}
    x=anio_txt
    y=trabajadores_pct
    series=jornada
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% of employees"
    title="Employees earning up to one annual minimum wage over the year"
/>

### By region: the same minimum weighs differently

Own calculation based on the INE Wage Structure Survey: the annual minimum wage divided by the median annual earnings in each region. In {kaitz_ccaa_resumen[0]?.anio} it ranges from {formatNumber(kaitz_ccaa_resumen[0]?.max_valor, 1)} % in {kaitz_ccaa_resumen[0]?.max_nombre} to {formatNumber(kaitz_ccaa_resumen[0]?.min_valor, 1)} % in {kaitz_ccaa_resumen[0]?.min_nombre}; for Spain as a whole, {formatNumber(kaitz_ccaa_resumen[0]?.espana, 1)} %. It is not comparable with the OECD index, which uses only full-time workers: part-time workers are included here.

<MapaEspana
    data={kaitz_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="smi_sobre_mediana"
    valueFmt='0.0%'
    link="ruta"
    colorPalette={['#fef3c7', '#f59e0b', '#92400e']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: INE (EES), BOE. Own calculation"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'smi_sobre_mediana', title: 'Minimum wage / median earnings', fmt: '0.0%'},
        {id: 'ganancia_mediana', title: 'Median annual earnings', fmt: '#,##0" €"'},
        {id: 'smi_anual', title: 'Annual minimum wage', fmt: '#,##0" €"'}
    ]}
/>

<LineChart
    data={kaitz_espana}
    x=anio
    y=smi_sobre_mediana_pct
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% of median annual earnings"
    title="Annual minimum wage relative to median earnings in Spain (EES)"
/>

## Furlough schemes (ERTE): from 3.5 million to almost none

Temporary employment regulation schemes (ERTE) suspend the contract or cut working hours without dismissal; the worker remains enrolled. The peak was {formatNumber(erte_resumen[0]?.max, 0)} workers in {erte_resumen[0]?.mes_max}, {formatNumber(erte_resumen[0]?.max_100, 1)} per 100 enrolled workers. In {erte_resumen[0]?.mes_ult} there were {formatNumber(erte_resumen[0]?.ultimo, 0)}.

<LineChart
    data={erte}
    x=fecha
    y=trabajadores_erte
    series=etapa
    yFmt='#,##0'
    yAxisTitle="workers on ERTE (last day of the month)"
    title="Workers on ERTE"
/>

Unemployment is covered in [Unemployment and employment](/en/economia/paro), wages in [Wages](/en/economia/salarios) and the ratio of contributors to pensioners in [Pensions](/en/cuentas-publicas/pensiones).

---

## Sources and notes

Social Security, [average monthly enrolment](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST291), [foreign enrolled workers](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST292) and [workers on ERTE](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/22bfb5ae-8eba-4c44-a258-93a26194e11b). [SEPE, registered contracts by municipality (open data)](https://sede.sepe.gob.es/es/portaltrabaja/resources/sede/datos_abiertos/datos/Contratos_por_municipios_2026_csv.csv). Ministry of Labour, [Labour Statistics Bulletin, statutory minimum wage](https://www.mites.gob.es/estadisticas/bel/SMI/index.htm). INE, EPA: [private-sector employees by type of contract (65195)](https://www.ine.es/jaxiT3/Tabla.htm?t=65195) and [public-sector employees (65196)](https://www.ine.es/jaxiT3/Tabla.htm?t=65196); Wage Structure Survey: [workers by earnings in multiples of the minimum wage (28182)](https://www.ine.es/jaxiT3/Tabla.htm?t=28182) and [earnings by region (28191)](https://www.ine.es/jaxiT3/Tabla.htm?t=28191). Eurostat, [earn_mw_cur](https://ec.europa.eu/eurostat/databrowser/view/earn_mw_cur/default/table) and [lfsa_etpgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_etpgan/default/table). [OECD, minimum relative to median wages](https://data-explorer.oecd.org/?lc=en&df[ds]=dsDisseminateFinalDMZ&df[id]=DSD_EARNINGS%40MIN2AVE). Constant euros use the SpainFacts deflator (INE CPI) from 1996, linked for 1980-1995 with the World Bank CPI for Spain. Population aged 16 to 64 from the INE Continuous Population Statistics.

Contracts for 2013 only cover January to April and those for 2020 lack December, because that is how the SEPE files are; since 2022 SEPE hides municipal cells with fewer than five contracts, which are counted here as two. Detail by sector, territory, sex, age and type of contract starts in 2021 (2022 for foreign workers by nationality). Since January 2026 Social Security classifies activity with NACE 2025, so the change by sector is measured up to 2025. Method for the own calculations in [docs/elaboracion-propia/afiliacion.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/afiliacion.md).
