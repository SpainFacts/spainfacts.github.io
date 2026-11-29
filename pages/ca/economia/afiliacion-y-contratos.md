---
title: Afiliació, contractes i salari mínim
description: "Afiliats a la Seguretat Social mes a mes per sector, territori, sexe, edat i nacionalitat; contractes indefinits i temporals abans i després de la reforma laboral; temporalitat pública i privada davant la UE; salari mínim en euros constants des de 1980, índex de Kaitz i ERTO."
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

# 📋 Afiliació, contractes i salari mínim

Quantes persones cotitzen a la Seguretat Social cada mes, en quins sectors i territoris, amb quins contractes i quant és el salari mínim. L'**afiliació** compta els treballadors donats d'alta (assalariats i autònoms) en mitjana mensual: es publica cada mes, arriba fins a la província i és la dada d'ocupació més ràpida. Els contractes són els registrats al SEPE; la temporalitat, la de l'Enquesta de Població Activa (EPA) de l'INE. Els euros d'anys passats estan en euros constants de {smi_resumen[0]?.anio_base}.

<Grid cols=4>
    <KpiCard
        title="Afiliats a la Seguretat Social"
        value={mensual.slice(-1)[0]?.afiliados}
        formattedValue="{formatNumber(mensual.slice(-1)[0]?.afiliados / 1000000, 2)} milions"
        period="mitjana de {mensual.slice(-1)[0]?.mes_txt}"
        change={mensual.slice(-1)[0]?.variacion_interanual_pct?.toFixed(1)}
        changePeriod="vs un any abans"
        direction="positive-up"
        source="Seguretat Social"
        sparklineData={mensual.slice(-60).map(d => ({...d, y: d.afiliados}))}
    />
    <KpiCard
        title="Afiliats per 100 habitants de 16 a 64"
        value={mensual.slice(-1)[0]?.afiliados_por_100_16_64}
        formattedValue="{formatNumber(mensual.slice(-1)[0]?.afiliados_por_100_16_64, 1)}"
        period="{mensual.slice(-1)[0]?.mes_txt}"
        direction="positive-up"
        source="Seguretat Social i INE"
        sparklineData={mensual.filter(d => d.afiliados_por_100_16_64 != null).slice(-60).map(d => ({...d, y: d.afiliados_por_100_16_64}))}
    />
    <KpiCard
        title="Temporalitat"
        value={temporalidad_resumen[0]?.total}
        formattedValue="{formatNumber(temporalidad_resumen[0]?.total, 1)} %"
        period="dels assalariats, {temporalidad_resumen[0]?.trimestre}T {temporalidad_resumen[0]?.anio} · sector públic {formatNumber(temporalidad_resumen[0]?.publico, 1)} %"
        direction="positive-down"
        source="INE / EPA"
        sparklineData={temporalidad.filter(d => d.sector === 'Total').map(d => ({...d, y: d.tasa_temporalidad_pct}))}
    />
    <KpiCard
        title="Salari mínim"
        value={smi_resumen[0]?.ultimo}
        formattedValue="{formatNumber(smi_resumen[0]?.ultimo, 0)} € al mes"
        period="en 14 pagues, {smi_resumen[0]?.anio_ultimo}"
        change={smi_resumen[0]?.incremento_ultimo?.toFixed(1)}
        changePeriod="vs l'any anterior (nominal)"
        direction="positive-up"
        source="BOE / Ministeri de Treball"
        sparklineData={smi.map(d => ({...d, y: d.smi_mes_real}))}
    />
</Grid>

## Quantes persones cotitzen cada mes

El {mensual.slice(-1)[0]?.mes_txt} la mitjana d'afiliats va ser de {formatNumber(mensual.slice(-1)[0]?.afiliados, 0)}, {formatNumber(mensual.slice(-1)[0]?.variacion_interanual, 0)} més que un any abans. Abans de la crisi financera el màxim va ser de {formatNumber(mensual_hitos[0]?.max_precrisis, 0)} ({mensual_hitos[0]?.mes_max_precrisis}); el mínim posterior, de {formatNumber(mensual_hitos[0]?.min_crisis, 0)} ({mensual_hitos[0]?.mes_min_crisis}). La sèrie desestacionalitzada, que publica la Seguretat Social des de 2022, treu l'efecte de l'estiu i de la campanya de Nadal. Els treballadors en ERTO continuen afiliats i compten aquí.

<LineChart
    data={mensual_largo}
    x=fecha
    y=millones
    series=serie
    yFmt='0.0'
    yAxisTitle="milions d'afiliats"
    title="Afiliats a la Seguretat Social (mitjana mensual, tots els règims)"
/>

Per cada 100 habitants de 16 a 64 anys hi ha avui {formatNumber(mensual.slice(-1)[0]?.afiliados_por_100_16_64, 1)} afiliats. No és una taxa d'ocupació: inclou majors de 64 que continuen treballant i compta dues vegades qui té dues feines en règims diferents.

<LineChart
    data={mensual.filter(d => d.afiliados_por_100_16_64 != null)}
    x=fecha
    y=afiliados_por_100_16_64
    yFmt='0.0'
    yAxisTitle="afiliats per 100 hab. de 16 a 64"
    title="Afiliats per cada 100 habitants de 16 a 64 anys"
/>

## En quins sectors s'ha creat l'ocupació

<LineChart
    data={sectores_desest}
    x=fecha
    y=variacion_interanual_pct
    series=sector
    yFmt='0.0"%"'
    yAxisTitle="% respecte al mateix mes de l'any anterior"
    title="Variació interanual dels afiliats per gran sector"
/>

Elaboració pròpia a partir dels afiliats per activitat (CNAE-2009) de la Seguretat Social: diferència entre la mitjana de {cambio_resumen[0]?.anio_inicio} i la de {cambio_resumen[0]?.anio_fin}, últim any complet amb aquesta classificació. En aquest període l'afiliació va créixer en {formatNumber(cambio_resumen[0]?.cambio_total, 0)} persones; les dues activitats que més van sumar van ser {cambio_resumen[0]?.div1} ({formatNumber(cambio_resumen[0]?.div1_cambio, 0)}) i {cambio_resumen[0]?.div2} ({formatNumber(cambio_resumen[0]?.div2_cambio, 0)}). Compte amb l'any de partida: el 2021 l'hostaleria i l'oci encara no s'havien recuperat de la pandèmia, així que part del seu augment és recuperació. Els noms de les activitats surten en castellà, tal com es publiquen.

<BarChart
    data={cambio_seccion}
    x=nombre
    y=cambio
    series=sector
    swapXY=true
    sort=false
    yFmt='#,##0'
    yAxisTitle="afiliats"
    title="Canvi en el nombre d'afiliats per secció d'activitat, {cambio_seccion[0]?.anio_inicio}-{cambio_seccion[0]?.anio_fin}"
/>

<DataTable data={cambio_division} rows=10 search=true>
    <Column id=nombre title="Activitat (divisió CNAE)" />
    <Column id=sector title="Sector" />
    <Column id=afiliados_inicio title="Afiliats a l'inici" fmt=num0 />
    <Column id=afiliados_fin title="Afiliats al final" fmt=num0 />
    <Column id=cambio title="Canvi" fmt=num0 contentType=bar barColor="#bbf7d0" />
    <Column id=cambio_pct title="Canvi %" fmt=pct1 contentType=delta />
    <Column id=mujeres_pct_fin title="Dones" fmt=pct0 />
</DataTable>

## On hi ha més afiliats per habitant

Afiliats per cada 100 habitants de 16 a 64 anys el {terr_resumen[0]?.mes_txt}, segons la província del compte de cotització. Va de {formatNumber(terr_resumen[0]?.max_valor, 1)} a {terr_resumen[0]?.max_nombre} a {formatNumber(terr_resumen[0]?.min_valor, 1)} a {terr_resumen[0]?.min_nombre}; la mitjana d'Espanya és {formatNumber(terr_resumen[0]?.espana, 1)}. Les comunitats amb moltes seus d'empresa (Madrid) o molta ocupació de temporada (Balears) surten altes perquè es compta on es cotitza, no on es viu. Prem un territori per veure'n la fitxa.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Seguretat Social, INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'afiliados_por_100_16_64', title: 'Afiliats per 100 hab. 16-64', fmt: '0.0'},
        {id: 'afiliados', title: 'Afiliats', fmt: '#,##0'},
        {id: 'variacion_interanual', title: 'Canvi en un any', fmt: 'pct1'}
    ]}
/>

<DataTable data={terr_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat" />
    <Column id=afiliados_por_100_16_64 title="Per 100 hab. 16-64" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=afiliados title="Afiliats" fmt=num0 />
    <Column id=variacion_interanual title="Canvi en un any" fmt=pct1 contentType=delta />
    <Column id=autonomos title="Autònoms" fmt=pct1 />
    <Column id=extranjeros title="Estrangers" fmt=pct1 />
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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Seguretat Social, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'afiliados_por_100_16_64', title: 'Afiliats per 100 hab. 16-64', fmt: '0.0'},
        {id: 'afiliados', title: 'Afiliats', fmt: '#,##0'},
        {id: 'extranjeros', title: 'Estrangers', fmt: 'pct1'}
    ]}
/>

## Qui cotitza: sexe, edat i nacionalitat

El {perfil_resumen[0]?.mes_txt} les dones eren el {formatNumber(perfil_resumen[0]?.mujeres_pct, 1)} % dels afiliats. Els menors de 30 anys sumen el {formatNumber(perfil_resumen[0]?.menores30_pct, 1)} % i els de 55 o més, el {formatNumber(perfil_resumen[0]?.mayores55_pct, 1)} %.

<BarChart
    data={perfil_edad}
    x=tramo_edad
    y=afiliados
    series=sexo
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="afiliats"
    title="Afiliats per edat i sexe, {perfil_edad[0]?.mes_txt}"
/>

Els afiliats estrangers són avui el {formatNumber(extranjeros_serie.slice(-1)[0]?.extranjeros_pct, 1)} % del total. Per nacionalitat, el {extranjeros_paises[0]?.mes_txt} els més nombrosos eren els de {extranjeros_paises[0]?.pais} ({formatNumber(extranjeros_paises[0]?.afiliados, 0)}), {extranjeros_paises[1]?.pais} ({formatNumber(extranjeros_paises[1]?.afiliados, 0)}) i {extranjeros_paises[2]?.pais} ({formatNumber(extranjeros_paises[2]?.afiliados, 0)}).

<LineChart
    data={extranjeros_serie}
    x=fecha
    y=extranjeros_pct
    yFmt='0.0"%"'
    yAxisTitle="% dels afiliats"
    title="Afiliats estrangers sobre el total"
/>

<DataTable data={extranjeros_paises} rows=15 search=true>
    <Column id=pais title="Nacionalitat" />
    <Column id=afiliados title="Afiliats" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=pct_extranjeros title="% dels estrangers" fmt=pct1 />
    <Column id=variacion_interanual title="Canvi en un any" fmt=pct1 contentType=delta />
    <Column id=mujeres title="Dones" fmt=pct0 />
</DataTable>

## Què va canviar amb la reforma laboral de 2022

La reforma laboral (Reial decret llei 32/2021) va limitar els contractes temporals des del 30 de març de 2022 i va empènyer cap a l'indefinit i el fix discontinu. En els contractes signats, els indefinits van passar de ser el {formatNumber(contratos_resumen[0]?.pct_2021, 1)} % el 2021 al {formatNumber(contratos_resumen[0]?.pct_2022, 1)} % el 2022 i el {formatNumber(contratos_resumen[0]?.pct_ultimo, 1)} % el {contratos_resumen[0]?.anio_ultimo}. Continua havent-hi molts més contractes temporals que indefinits perquè cada temporal dura poc i se signa diverses vegades l'any.

<BarChart
    data={contratos_anual}
    x=anio_txt
    y=indefinidos_pct
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% dels contractes registrats"
    title="Contractes indefinits sobre el total de contractes signats"
/>

L'estoc explica millor la situació: dels afiliats al Règim General amb contracte, els temporals eren el {formatNumber(stock_resumen[0]?.temp_ini, 1)} % el {stock_resumen[0]?.mes_ini} i el {formatNumber(stock_resumen[0]?.temp_fin, 1)} % el {stock_resumen[0]?.mes_fin}. Els fixos discontinus, que treballen només una part de l'any i en els períodes d'inactivitat no compten com a aturats registrats, van passar del {formatNumber(stock_resumen[0]?.fd_ini, 1)} % al {formatNumber(stock_resumen[0]?.fd_fin, 1)} %.

<LineChart
    data={stock_tipo}
    x=fecha
    y=pct
    series=tipo
    yFmt='0.0"%"'
    yAxisTitle="% dels afiliats al Règim General amb contracte"
    title="Afiliats al Règim General per tipus de contracte"
/>

<BarChart
    data={contratos_edad}
    x=tramo_edad
    y=temporales_pct
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% amb contracte temporal"
    title="Afiliats amb contracte temporal per edat (Règim General, últim mes)"
/>

La Seguretat Social no publica quants contractes acaben per no superar el període de prova: els seus fitxers de baixes no inclouen la causa.

## Temporalitat: més al sector públic que al privat

Segons l'EPA, al {temporalidad_resumen[0]?.trimestre}r trimestre de {temporalidad_resumen[0]?.anio} tenia contracte temporal el {formatNumber(temporalidad_resumen[0]?.publico, 1)} % dels assalariats del sector públic i el {formatNumber(temporalidad_resumen[0]?.privado, 1)} % dels del privat. Comparant el tercer trimestre de cada any, fins al 2018 la temporalitat era més alta al sector privat i des del 2019 ho és al públic. La reforma de 2022, que no va canviar les regles dels interins de l'administració, va retallar la privada i va eixamplar la distància.

<LineChart
    data={temporalidad}
    x=fecha
    y=tasa_temporalidad_pct
    series=sector
    yFmt='0.0"%"'
    yAxisTitle="% dels assalariats"
    title="Taxa de temporalitat per sector (EPA, trimestral)"
/>

El {temporalidad_ue_resumen[0]?.anio} la temporalitat d'Espanya (assalariats de 15 a 64 anys, criteri d'Eurostat) era del {formatNumber(temporalidad_ue_resumen[0]?.es, 1)} %, davant del {formatNumber(temporalidad_ue_resumen[0]?.ue, 1)} % de la UE-27. Entre els assalariats estrangers arriba al {formatNumber(temporalidad_ue_resumen[0]?.es_ext, 1)} %, davant del {formatNumber(temporalidad_ue_resumen[0]?.es_nac, 1)} % dels espanyols.

<LineChart
    data={temporalidad_ue_serie}
    x=anio
    y=temporales_pct
    series=pais
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% dels assalariats de 15 a 64"
    title="Temporalitat a Espanya i a la UE (Eurostat, anual)"
/>

<BarChart
    data={temporalidad_ue}
    x=pais
    y=temporales_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% dels assalariats de 15 a 64"
    title="Temporalitat a Europa, {temporalidad_ue[0]?.anio}"
/>

## Salari mínim: el valor real més alt des de 1980

El salari mínim de {smi_resumen[0]?.anio_ultimo} és de {formatNumber(smi_resumen[0]?.ultimo, 0)} € al mes en 14 pagues ({smi_resumen[0]?.norma_ultima}). En euros de {smi_resumen[0]?.anio_base}, el de 1980 equivalia a {formatNumber(smi_resumen[0]?.real_1980, 0)} €; va tocar fons el {smi_resumen[0]?.anio_min} ({formatNumber(smi_resumen[0]?.real_min, 0)} €), va passar de {formatNumber(smi_resumen[0]?.real_2018, 0)} € el 2018 a {formatNumber(smi_resumen[0]?.real_2019, 0)} € el 2019 amb la pujada del 22 % i avui val {formatNumber(smi_resumen[0]?.ultimo_real, 0)} €. Fins al 1998 hi va haver salaris mínims diferents per als menors de 18 anys; aquí sempre hi ha el general. Quan hi va haver dues pujades en un any, el gràfic mostra l'últim import i la taula, la mitjana de l'any.

<LineChart
    data={smi_largo}
    x=anio
    y=euros
    series=serie
    xFmt='yyyy'
    yFmt='#,##0" €"'
    yAxisTitle="€ al mes (14 pagues)"
    title="Salari mínim interprofessional mensual, nominal i en euros constants"
/>

<DataTable data={smi} rows=10 sort="anio desc">
    <Column id=anio_txt title="Any" />
    <Column id=smi_mes title="€ al mes" fmt='#,##0.00' />
    <Column id=smi_mes_real title="€ de {smi_resumen[0]?.anio_base}" fmt=num0 />
    <Column id=incremento title="Pujada nominal" fmt=pct1 />
    <Column id=incremento_real title="Pujada real" fmt=pct1 contentType=delta />
    <Column id=norma title="Norma" />
</DataTable>

### Comparat amb el salari mitjà

L'índex de Kaitz divideix el salari mínim entre el salari mitjà dels treballadors a temps complet: mesura el pes del mínim en cada mercat laboral. Amb les dades de l'OCDE, el d'Espanya el {kaitz_ult[0]?.anio} és del {formatNumber(kaitz_ult.find(d => d.pais === 'España')?.kaitz_mediana_pct, 1)} %.

<LineChart
    data={kaitz}
    x=anio
    y=kaitz_mediana_pct
    series=pais
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% del salari mitjà a temps complet"
    title="Salari mínim sobre el salari mitjà (índex de Kaitz, OCDE)"
/>

<BarChart
    data={kaitz_ult}
    x=pais
    y=kaitz_mediana_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% del salari mitjà"
    title="Índex de Kaitz a l'OCDE, {kaitz_ult[0]?.anio}"
/>

### Comparat amb Europa

Eurostat publica el salari mínim mensual (prorratejant les pagues extra a 12 mesos) en euros i en paritat de poder de compra (PPS), que corregeix les diferències de preus entre països. El {smi_ue_resumen[0]?.mes_txt} el d'Espanya era de {formatNumber(smi_ue_resumen[0]?.es_eur, 0)} € i {formatNumber(smi_ue_resumen[0]?.es_pps, 0)} PPS, el {smi_ue_resumen[0]?.puesto_pps}è de {smi_ue_resumen[0]?.paises} països amb salari mínim legal en poder de compra. Itàlia, Àustria, Dinamarca, Finlàndia i Suècia no tenen salari mínim legal: el fixen els convenis.

<BarChart
    data={smi_ue}
    x=pais
    y=smi_pps
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    yAxisTitle="PPS al mes"
    title="Salari mínim mensual en paritat de poder de compra, {smi_ue[0]?.mes_txt}"
/>

<LineChart
    data={smi_ue_serie}
    x=fecha
    y=smi_eur_real
    series=pais
    yFmt='#,##0" €"'
    yAxisTitle="€ constants al mes (12 pagues)"
    title="Salari mínim mensual en euros constants (Eurostat, deflactat amb l'IPC de cada país)"
/>

### A quants treballadors arriba

L'Enquesta d'Estructura Salarial de l'INE reparteix els assalariats segons el seu guany anual en múltiples del salari mínim. El {alcance_resumen[0]?.anio}, el {formatNumber(alcance_resumen[0]?.total, 1)} % dels assalariats va guanyar en l'any menys d'un salari mínim anual ({formatNumber(alcance_resumen[0]?.mujeres, 1)} % de les dones i {formatNumber(alcance_resumen[0]?.hombres, 1)} % dels homes); entre els que treballen a temps complet, el {formatNumber(alcance_resumen[0]?.completo, 1)} %. No són treballadors que cobrin per sota del mínim: la majoria va treballar a temps parcial o només una part de l'any.

<BarChart
    data={alcance}
    x=anio_txt
    y=trabajadores_pct
    series=jornada
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% dels assalariats"
    title="Assalariats que guanyen en l'any fins a un salari mínim anual"
/>

### Per comunitat: el mateix mínim pesa diferent

Elaboració pròpia a partir de l'Enquesta d'Estructura Salarial de l'INE: el salari mínim anual dividit entre el guany anual mitjà (mediana) de cada comunitat. El {kaitz_ccaa_resumen[0]?.anio} va del {formatNumber(kaitz_ccaa_resumen[0]?.max_valor, 1)} % de {kaitz_ccaa_resumen[0]?.max_nombre} al {formatNumber(kaitz_ccaa_resumen[0]?.min_valor, 1)} % de {kaitz_ccaa_resumen[0]?.min_nombre}; en el conjunt d'Espanya, {formatNumber(kaitz_ccaa_resumen[0]?.espana, 1)} %. No és comparable amb l'índex de l'OCDE, que només fa servir treballadors a temps complet: aquí també hi entren els de jornada parcial.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE (EES), BOE. Elaboració pròpia"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'smi_sobre_mediana', title: 'Salari mínim / guany mitjà (mediana)', fmt: '0.0%'},
        {id: 'ganancia_mediana', title: 'Guany anual mitjà (mediana)', fmt: '#,##0" €"'},
        {id: 'smi_anual', title: 'Salari mínim anual', fmt: '#,##0" €"'}
    ]}
/>

<LineChart
    data={kaitz_espana}
    x=anio
    y=smi_sobre_mediana_pct
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% del guany anual mitjà (mediana)"
    title="Salari mínim anual sobre el guany mitjà (mediana) a Espanya (EES)"
/>

## ERTO: de 3,5 milions a gairebé res

Els expedients de regulació temporal d'ocupació suspenen el contracte o redueixen la jornada sense acomiadament; el treballador continua afiliat. El màxim va ser de {formatNumber(erte_resumen[0]?.max, 0)} treballadors el {erte_resumen[0]?.mes_max}, {formatNumber(erte_resumen[0]?.max_100, 1)} per cada 100 afiliats. El {erte_resumen[0]?.mes_ult} eren {formatNumber(erte_resumen[0]?.ultimo, 0)}.

<LineChart
    data={erte}
    x=fecha
    y=trabajadores_erte
    series=etapa
    yFmt='#,##0'
    yAxisTitle="treballadors en ERTO (últim dia del mes)"
    title="Treballadors en ERTO"
/>

L'atur és a [Atur i ocupació](/ca/economia/paro), els salaris a [Salaris](/ca/economia/salarios) i la relació entre afiliats i pensionistes a [Pensions](/ca/cuentas-publicas/pensiones).

---

## Fonts i notes

Seguretat Social, [afiliats mitjans mensuals](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST291), [afiliats estrangers](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST292) i [treballadors en ERTO](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/22bfb5ae-8eba-4c44-a258-93a26194e11b). [SEPE, contractes registrats per municipi (dades obertes)](https://sede.sepe.gob.es/es/portaltrabaja/resources/sede/datos_abiertos/datos/Contratos_por_municipios_2026_csv.csv). Ministeri de Treball, [Butlletí d'Estadístiques Laborals, salari mínim interprofessional](https://www.mites.gob.es/estadisticas/bel/SMI/index.htm). INE, EPA: [assalariats del sector privat per tipus de contracte (65195)](https://www.ine.es/jaxiT3/Tabla.htm?t=65195) i [del sector públic (65196)](https://www.ine.es/jaxiT3/Tabla.htm?t=65196); Enquesta d'Estructura Salarial: [treballadors per guany en múltiples de l'SMI (28182)](https://www.ine.es/jaxiT3/Tabla.htm?t=28182) i [guany per comunitat (28191)](https://www.ine.es/jaxiT3/Tabla.htm?t=28191). Eurostat, [earn_mw_cur](https://ec.europa.eu/eurostat/databrowser/view/earn_mw_cur/default/table) i [lfsa_etpgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_etpgan/default/table). [OCDE, salari mínim sobre el mitjà](https://data-explorer.oecd.org/?lc=en&df[ds]=dsDisseminateFinalDMZ&df[id]=DSD_EARNINGS%40MIN2AVE). Euros constants amb el deflactor de SpainFacts (IPC de l'INE) des de 1996, enllaçat de 1980 a 1995 amb l'IPC d'Espanya del Banc Mundial. Població de 16 a 64 anys de l'Estadística Contínua de Població de l'INE.

Els contractes de 2013 només inclouen de gener a abril i els de 2020 no porten desembre, perquè així són els fitxers del SEPE; des de 2022 el SEPE amaga les cel·les municipals amb menys de cinc contractes, que aquí es compten com a dos. El detall per sector, territori, sexe, edat i tipus de contracte comença el 2021 (2022 per als estrangers per nacionalitat). Des de gener de 2026 la Seguretat Social classifica l'activitat amb la CNAE-2025, per això el canvi per sector es mesura fins al 2025. Mètode de les elaboracions pròpies a [docs/elaboracion-propia/afiliacion.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/afiliacion.md).
