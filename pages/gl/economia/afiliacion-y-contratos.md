---
title: Afiliación, contratos e salario mínimo
description: "Afiliados á Seguridade Social mes a mes por sector, territorio, sexo, idade e nacionalidade; contratos indefinidos e temporais antes e despois da reforma laboral; temporalidade pública e privada fronte á UE; salario mínimo en euros constantes desde 1980, índice de Kaitz e ERTE."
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

# 📋 Afiliación, contratos e salario mínimo

Cantas persoas cotizan á Seguridade Social cada mes, en que sectores e territorios, con que contratos e canto é o salario mínimo. A **afiliación** conta os traballadores dados de alta (asalariados e autónomos) en media mensual: publícase cada mes, chega ata a provincia e é o dato de emprego máis rápido. Os contratos son os rexistrados no SEPE; a temporalidade, a da Enquisa de Poboación Activa (EPA) do INE. Os euros de anos pasados están en euros constantes de {smi_resumen[0]?.anio_base}.

<Grid cols=4>
    <KpiCard
        title="Afiliados á Seguridade Social"
        value={mensual.slice(-1)[0]?.afiliados}
        formattedValue="{formatNumber(mensual.slice(-1)[0]?.afiliados / 1000000, 2)} millóns"
        period="media de {mensual.slice(-1)[0]?.mes_txt}"
        change={mensual.slice(-1)[0]?.variacion_interanual_pct?.toFixed(1)}
        changePeriod="vs un ano antes"
        direction="positive-up"
        source="Seguridade Social"
        sparklineData={mensual.slice(-60).map(d => ({...d, y: d.afiliados}))}
    />
    <KpiCard
        title="Afiliados por 100 habitantes de 16 a 64"
        value={mensual.slice(-1)[0]?.afiliados_por_100_16_64}
        formattedValue="{formatNumber(mensual.slice(-1)[0]?.afiliados_por_100_16_64, 1)}"
        period="{mensual.slice(-1)[0]?.mes_txt}"
        direction="positive-up"
        source="Seguridade Social e INE"
        sparklineData={mensual.filter(d => d.afiliados_por_100_16_64 != null).slice(-60).map(d => ({...d, y: d.afiliados_por_100_16_64}))}
    />
    <KpiCard
        title="Temporalidade"
        value={temporalidad_resumen[0]?.total}
        formattedValue="{formatNumber(temporalidad_resumen[0]?.total, 1)} %"
        period="dos asalariados, {temporalidad_resumen[0]?.trimestre}T {temporalidad_resumen[0]?.anio} · sector público {formatNumber(temporalidad_resumen[0]?.publico, 1)} %"
        direction="positive-down"
        source="INE / EPA"
        sparklineData={temporalidad.filter(d => d.sector === 'Total').map(d => ({...d, y: d.tasa_temporalidad_pct}))}
    />
    <KpiCard
        title="Salario mínimo"
        value={smi_resumen[0]?.ultimo}
        formattedValue="{formatNumber(smi_resumen[0]?.ultimo, 0)} € ao mes"
        period="en 14 pagas, {smi_resumen[0]?.anio_ultimo}"
        change={smi_resumen[0]?.incremento_ultimo?.toFixed(1)}
        changePeriod="vs o ano anterior (nominal)"
        direction="positive-up"
        source="BOE / Ministerio de Traballo"
        sparklineData={smi.map(d => ({...d, y: d.smi_mes_real}))}
    />
</Grid>

## Cantas persoas cotizan cada mes

En {mensual.slice(-1)[0]?.mes_txt} a media de afiliados foi de {formatNumber(mensual.slice(-1)[0]?.afiliados, 0)}, {formatNumber(mensual.slice(-1)[0]?.variacion_interanual, 0)} máis ca un ano antes. Antes da crise financeira o máximo foi de {formatNumber(mensual_hitos[0]?.max_precrisis, 0)} ({mensual_hitos[0]?.mes_max_precrisis}); o mínimo posterior, de {formatNumber(mensual_hitos[0]?.min_crisis, 0)} ({mensual_hitos[0]?.mes_min_crisis}). A serie desestacionalizada, que publica a Seguridade Social desde 2022, quita o efecto do verán e da campaña de Nadal. Os traballadores en ERTE seguen afiliados e contan aquí.

<LineChart
    data={mensual_largo}
    x=fecha
    y=millones
    series=serie
    yFmt='0.0'
    yAxisTitle="millóns de afiliados"
    title="Afiliados á Seguridade Social (media mensual, todos os réximes)"
/>

Por cada 100 habitantes de 16 a 64 anos hai hoxe {formatNumber(mensual.slice(-1)[0]?.afiliados_por_100_16_64, 1)} afiliados. Non é unha taxa de emprego: inclúe maiores de 64 que seguen traballando e conta dúas veces a quen ten dous empregos en réximes distintos.

<LineChart
    data={mensual.filter(d => d.afiliados_por_100_16_64 != null)}
    x=fecha
    y=afiliados_por_100_16_64
    yFmt='0.0'
    yAxisTitle="afiliados por 100 hab. de 16 a 64"
    title="Afiliados por cada 100 habitantes de 16 a 64 anos"
/>

## En que sectores se creou o emprego

<LineChart
    data={sectores_desest}
    x=fecha
    y=variacion_interanual_pct
    series=sector
    yFmt='0.0"%"'
    yAxisTitle="% fronte ao mesmo mes do ano anterior"
    title="Variación interanual dos afiliados por gran sector"
/>

Elaboración propia a partir dos afiliados por actividade (CNAE-2009) da Seguridade Social: diferenza entre a media de {cambio_resumen[0]?.anio_inicio} e a de {cambio_resumen[0]?.anio_fin}, último ano completo con esa clasificación. Nese período a afiliación medrou en {formatNumber(cambio_resumen[0]?.cambio_total, 0)} persoas; as dúas actividades que máis sumaron foron {cambio_resumen[0]?.div1} ({formatNumber(cambio_resumen[0]?.div1_cambio, 0)}) e {cambio_resumen[0]?.div2} ({formatNumber(cambio_resumen[0]?.div2_cambio, 0)}). Ollo co ano de partida: en 2021 a hostalaría e o lecer aínda non se recuperaran da pandemia, así que parte do seu aumento é recuperación. Os nomes das actividades saen en castelán, tal como se publican.

<BarChart
    data={cambio_seccion}
    x=nombre
    y=cambio
    series=sector
    swapXY=true
    sort=false
    yFmt='#,##0'
    yAxisTitle="afiliados"
    title="Cambio no número de afiliados por sección de actividade, {cambio_seccion[0]?.anio_inicio}-{cambio_seccion[0]?.anio_fin}"
/>

<DataTable data={cambio_division} rows=10 search=true>
    <Column id=nombre title="Actividade (división CNAE)" />
    <Column id=sector title="Sector" />
    <Column id=afiliados_inicio title="Afiliados ao inicio" fmt=num0 />
    <Column id=afiliados_fin title="Afiliados ao final" fmt=num0 />
    <Column id=cambio title="Cambio" fmt=num0 contentType=bar barColor="#bbf7d0" />
    <Column id=cambio_pct title="Cambio %" fmt=pct1 contentType=delta />
    <Column id=mujeres_pct_fin title="Mulleres" fmt=pct0 />
</DataTable>

## Onde hai máis afiliados por habitante

Afiliados por cada 100 habitantes de 16 a 64 anos en {terr_resumen[0]?.mes_txt}, segundo a provincia da conta de cotización. Vai de {formatNumber(terr_resumen[0]?.max_valor, 1)} en {terr_resumen[0]?.max_nombre} a {formatNumber(terr_resumen[0]?.min_valor, 1)} en {terr_resumen[0]?.min_nombre}; a media de España é {formatNumber(terr_resumen[0]?.espana, 1)}. As comunidades con moitas sedes de empresa (Madrid) ou moito emprego de tempada (Baleares) saen altas porque se conta onde se cotiza, non onde se vive. Preme nun territorio para ver a súa ficha.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Seguridade Social, INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'afiliados_por_100_16_64', title: 'Afiliados por 100 hab. 16-64', fmt: '0.0'},
        {id: 'afiliados', title: 'Afiliados', fmt: '#,##0'},
        {id: 'variacion_interanual', title: 'Cambio nun ano', fmt: 'pct1'}
    ]}
/>

<DataTable data={terr_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade" />
    <Column id=afiliados_por_100_16_64 title="Por 100 hab. 16-64" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=afiliados title="Afiliados" fmt=num0 />
    <Column id=variacion_interanual title="Cambio nun ano" fmt=pct1 contentType=delta />
    <Column id=autonomos title="Autónomos" fmt=pct1 />
    <Column id=extranjeros title="Estranxeiros" fmt=pct1 />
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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Seguridade Social, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'afiliados_por_100_16_64', title: 'Afiliados por 100 hab. 16-64', fmt: '0.0'},
        {id: 'afiliados', title: 'Afiliados', fmt: '#,##0'},
        {id: 'extranjeros', title: 'Estranxeiros', fmt: 'pct1'}
    ]}
/>

## Quen cotiza: sexo, idade e nacionalidade

En {perfil_resumen[0]?.mes_txt} as mulleres eran o {formatNumber(perfil_resumen[0]?.mujeres_pct, 1)} % dos afiliados. Os menores de 30 anos suman o {formatNumber(perfil_resumen[0]?.menores30_pct, 1)} % e os de 55 ou máis, o {formatNumber(perfil_resumen[0]?.mayores55_pct, 1)} %.

<BarChart
    data={perfil_edad}
    x=tramo_edad
    y=afiliados
    series=sexo
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="afiliados"
    title="Afiliados por idade e sexo, {perfil_edad[0]?.mes_txt}"
/>

Os afiliados estranxeiros son hoxe o {formatNumber(extranjeros_serie.slice(-1)[0]?.extranjeros_pct, 1)} % do total. Por nacionalidade, en {extranjeros_paises[0]?.mes_txt} os máis numerosos eran os de {extranjeros_paises[0]?.pais} ({formatNumber(extranjeros_paises[0]?.afiliados, 0)}), {extranjeros_paises[1]?.pais} ({formatNumber(extranjeros_paises[1]?.afiliados, 0)}) e {extranjeros_paises[2]?.pais} ({formatNumber(extranjeros_paises[2]?.afiliados, 0)}).

<LineChart
    data={extranjeros_serie}
    x=fecha
    y=extranjeros_pct
    yFmt='0.0"%"'
    yAxisTitle="% dos afiliados"
    title="Afiliados estranxeiros sobre o total"
/>

<DataTable data={extranjeros_paises} rows=15 search=true>
    <Column id=pais title="Nacionalidade" />
    <Column id=afiliados title="Afiliados" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=pct_extranjeros title="% dos estranxeiros" fmt=pct1 />
    <Column id=variacion_interanual title="Cambio nun ano" fmt=pct1 contentType=delta />
    <Column id=mujeres title="Mulleres" fmt=pct0 />
</DataTable>

## Que cambiou coa reforma laboral de 2022

A reforma laboral (Real decreto lei 32/2021) limitou os contratos temporais desde o 30 de marzo de 2022 e empuxou cara ao indefinido e ao fixo descontinuo. Nos contratos asinados, os indefinidos pasaron de ser o {formatNumber(contratos_resumen[0]?.pct_2021, 1)} % en 2021 ao {formatNumber(contratos_resumen[0]?.pct_2022, 1)} % en 2022 e o {formatNumber(contratos_resumen[0]?.pct_ultimo, 1)} % en {contratos_resumen[0]?.anio_ultimo}. Segue habendo moitos máis contratos temporais ca indefinidos porque cada temporal dura pouco e se asina varias veces ao ano.

<BarChart
    data={contratos_anual}
    x=anio_txt
    y=indefinidos_pct
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% dos contratos rexistrados"
    title="Contratos indefinidos sobre o total de contratos asinados"
/>

O stock conta mellor a situación: dos afiliados ao Réxime Xeral con contrato, os temporais eran o {formatNumber(stock_resumen[0]?.temp_ini, 1)} % en {stock_resumen[0]?.mes_ini} e o {formatNumber(stock_resumen[0]?.temp_fin, 1)} % en {stock_resumen[0]?.mes_fin}. Os fixos descontinuos, que traballan só parte do ano e nos períodos de inactividade non contan como parados rexistrados, pasaron do {formatNumber(stock_resumen[0]?.fd_ini, 1)} % ao {formatNumber(stock_resumen[0]?.fd_fin, 1)} %.

<LineChart
    data={stock_tipo}
    x=fecha
    y=pct
    series=tipo
    yFmt='0.0"%"'
    yAxisTitle="% dos afiliados ao Réxime Xeral con contrato"
    title="Afiliados ao Réxime Xeral por tipo de contrato"
/>

<BarChart
    data={contratos_edad}
    x=tramo_edad
    y=temporales_pct
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% con contrato temporal"
    title="Afiliados con contrato temporal por idade (Réxime Xeral, último mes)"
/>

A Seguridade Social non publica cantos contratos rematan por non superar o período de proba: os seus ficheiros de baixas non traen a causa.

## Temporalidade: máis no sector público ca no privado

Segundo a EPA, no {temporalidad_resumen[0]?.trimestre}.º trimestre de {temporalidad_resumen[0]?.anio} tiña contrato temporal o {formatNumber(temporalidad_resumen[0]?.publico, 1)} % dos asalariados do sector público e o {formatNumber(temporalidad_resumen[0]?.privado, 1)} % dos do privado. Comparando o terceiro trimestre de cada ano, ata 2018 a temporalidade era maior no sector privado e desde 2019 éo no público. A reforma de 2022, que non cambiou as regras dos interinos da administración, recortou a privada e ampliou a distancia.

<LineChart
    data={temporalidad}
    x=fecha
    y=tasa_temporalidad_pct
    series=sector
    yFmt='0.0"%"'
    yAxisTitle="% dos asalariados"
    title="Taxa de temporalidade por sector (EPA, trimestral)"
/>

En {temporalidad_ue_resumen[0]?.anio} a temporalidade de España (asalariados de 15 a 64 anos, criterio de Eurostat) era do {formatNumber(temporalidad_ue_resumen[0]?.es, 1)} %, fronte ao {formatNumber(temporalidad_ue_resumen[0]?.ue, 1)} % da UE-27. Entre os asalariados estranxeiros chega ao {formatNumber(temporalidad_ue_resumen[0]?.es_ext, 1)} %, fronte ao {formatNumber(temporalidad_ue_resumen[0]?.es_nac, 1)} % dos españois.

<LineChart
    data={temporalidad_ue_serie}
    x=anio
    y=temporales_pct
    series=pais
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% dos asalariados de 15 a 64"
    title="Temporalidade en España e na UE (Eurostat, anual)"
/>

<BarChart
    data={temporalidad_ue}
    x=pais
    y=temporales_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% dos asalariados de 15 a 64"
    title="Temporalidade en Europa, {temporalidad_ue[0]?.anio}"
/>

## Salario mínimo: o maior valor real desde 1980

O salario mínimo de {smi_resumen[0]?.anio_ultimo} é de {formatNumber(smi_resumen[0]?.ultimo, 0)} € ao mes en 14 pagas ({smi_resumen[0]?.norma_ultima}). En euros de {smi_resumen[0]?.anio_base}, o de 1980 equivalía a {formatNumber(smi_resumen[0]?.real_1980, 0)} €; tocou fondo en {smi_resumen[0]?.anio_min} ({formatNumber(smi_resumen[0]?.real_min, 0)} €), pasou de {formatNumber(smi_resumen[0]?.real_2018, 0)} € en 2018 a {formatNumber(smi_resumen[0]?.real_2019, 0)} € en 2019 coa suba do 22 % e hoxe vale {formatNumber(smi_resumen[0]?.ultimo_real, 0)} €. Ata 1998 houbo salarios mínimos distintos para os menores de 18 anos; aquí vai sempre o xeral. Cando houbo dúas subas nun ano, o gráfico mostra o último importe e a táboa, a media do ano.

<LineChart
    data={smi_largo}
    x=anio
    y=euros
    series=serie
    xFmt='yyyy'
    yFmt='#,##0" €"'
    yAxisTitle="€ ao mes (14 pagas)"
    title="Salario mínimo interprofesional mensual, nominal e en euros constantes"
/>

<DataTable data={smi} rows=10 sort="anio desc">
    <Column id=anio_txt title="Ano" />
    <Column id=smi_mes title="€ ao mes" fmt='#,##0.00' />
    <Column id=smi_mes_real title="€ de {smi_resumen[0]?.anio_base}" fmt=num0 />
    <Column id=incremento title="Suba nominal" fmt=pct1 />
    <Column id=incremento_real title="Suba real" fmt=pct1 contentType=delta />
    <Column id=norma title="Norma" />
</DataTable>

### Comparado co salario mediano

O índice de Kaitz divide o salario mínimo entre o salario mediano dos traballadores a tempo completo: mide o que pesa o mínimo en cada mercado laboral. Cos datos da OCDE, o de España en {kaitz_ult[0]?.anio} é do {formatNumber(kaitz_ult.find(d => d.pais === 'España')?.kaitz_mediana_pct, 1)} %.

<LineChart
    data={kaitz}
    x=anio
    y=kaitz_mediana_pct
    series=pais
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% do salario mediano a tempo completo"
    title="Salario mínimo sobre o salario mediano (índice de Kaitz, OCDE)"
/>

<BarChart
    data={kaitz_ult}
    x=pais
    y=kaitz_mediana_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% do salario mediano"
    title="Índice de Kaitz na OCDE, {kaitz_ult[0]?.anio}"
/>

### Comparado con Europa

Eurostat publica o salario mínimo mensual (rateando as pagas extra a 12 meses) en euros e en paridade de poder de compra (PPS), que corrixe as diferenzas de prezos entre países. En {smi_ue_resumen[0]?.mes_txt} o de España era de {formatNumber(smi_ue_resumen[0]?.es_eur, 0)} € e {formatNumber(smi_ue_resumen[0]?.es_pps, 0)} PPS, o {smi_ue_resumen[0]?.puesto_pps}.º de {smi_ue_resumen[0]?.paises} países con salario mínimo legal en poder de compra. Italia, Austria, Dinamarca, Finlandia e Suecia non teñen salario mínimo legal: fíxano os convenios.

<BarChart
    data={smi_ue}
    x=pais
    y=smi_pps
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    yAxisTitle="PPS ao mes"
    title="Salario mínimo mensual en paridade de poder de compra, {smi_ue[0]?.mes_txt}"
/>

<LineChart
    data={smi_ue_serie}
    x=fecha
    y=smi_eur_real
    series=pais
    yFmt='#,##0" €"'
    yAxisTitle="€ constantes ao mes (12 pagas)"
    title="Salario mínimo mensual en euros constantes (Eurostat, deflactado co IPC de cada país)"
/>

### A cantos traballadores chega

A Enquisa de Estrutura Salarial do INE reparte os asalariados segundo a súa ganancia anual en múltiplos do salario mínimo. En {alcance_resumen[0]?.anio}, o {formatNumber(alcance_resumen[0]?.total, 1)} % dos asalariados gañou no ano menos dun salario mínimo anual ({formatNumber(alcance_resumen[0]?.mujeres, 1)} % das mulleres e {formatNumber(alcance_resumen[0]?.hombres, 1)} % dos homes); entre os que traballan a tempo completo, o {formatNumber(alcance_resumen[0]?.completo, 1)} %. Non son traballadores que cobren por debaixo do mínimo: a maioría traballou a tempo parcial ou só unha parte do ano.

<BarChart
    data={alcance}
    x=anio_txt
    y=trabajadores_pct
    series=jornada
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% dos asalariados"
    title="Asalariados que gañan no ano ata un salario mínimo anual"
/>

### Por comunidade: o mesmo mínimo pesa distinto

Elaboración propia a partir da Enquisa de Estrutura Salarial do INE: o salario mínimo anual dividido entre a ganancia anual mediana de cada comunidade. En {kaitz_ccaa_resumen[0]?.anio} vai do {formatNumber(kaitz_ccaa_resumen[0]?.max_valor, 1)} % de {kaitz_ccaa_resumen[0]?.max_nombre} ao {formatNumber(kaitz_ccaa_resumen[0]?.min_valor, 1)} % de {kaitz_ccaa_resumen[0]?.min_nombre}; no conxunto de España, {formatNumber(kaitz_ccaa_resumen[0]?.espana, 1)} %. Non é comparable co índice da OCDE, que usa só traballadores a tempo completo: aquí entran tamén os de xornada parcial.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE (EES), BOE. Elaboración propia"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'smi_sobre_mediana', title: 'Salario mínimo / ganancia mediana', fmt: '0.0%'},
        {id: 'ganancia_mediana', title: 'Ganancia anual mediana', fmt: '#,##0" €"'},
        {id: 'smi_anual', title: 'Salario mínimo anual', fmt: '#,##0" €"'}
    ]}
/>

<LineChart
    data={kaitz_espana}
    x=anio
    y=smi_sobre_mediana_pct
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% da ganancia anual mediana"
    title="Salario mínimo anual sobre a ganancia mediana en España (EES)"
/>

## ERTE: de 3,5 millóns a case nada

Os expedientes de regulación temporal de emprego suspenden o contrato ou reducen a xornada sen despedimento; o traballador segue afiliado. O máximo foi de {formatNumber(erte_resumen[0]?.max, 0)} traballadores en {erte_resumen[0]?.mes_max}, {formatNumber(erte_resumen[0]?.max_100, 1)} por cada 100 afiliados. En {erte_resumen[0]?.mes_ult} eran {formatNumber(erte_resumen[0]?.ultimo, 0)}.

<LineChart
    data={erte}
    x=fecha
    y=trabajadores_erte
    series=etapa
    yFmt='#,##0'
    yAxisTitle="traballadores en ERTE (último día do mes)"
    title="Traballadores en ERTE"
/>

O paro está en [Paro e emprego](/gl/economia/paro), os salarios en [Salarios](/gl/economia/salarios) e a relación entre afiliados e pensionistas en [Pensións](/gl/cuentas-publicas/pensiones).

---

## Fontes e notas

Seguridade Social, [afiliados medios mensuais](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST291), [afiliados estranxeiros](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST292) e [traballadores en ERTE](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/22bfb5ae-8eba-4c44-a258-93a26194e11b). [SEPE, contratos rexistrados por municipio (datos abertos)](https://sede.sepe.gob.es/es/portaltrabaja/resources/sede/datos_abiertos/datos/Contratos_por_municipios_2026_csv.csv). Ministerio de Traballo, [Boletín de Estatísticas Laborais, salario mínimo interprofesional](https://www.mites.gob.es/estadisticas/bel/SMI/index.htm). INE, EPA: [asalariados do sector privado por tipo de contrato (65195)](https://www.ine.es/jaxiT3/Tabla.htm?t=65195) e [do sector público (65196)](https://www.ine.es/jaxiT3/Tabla.htm?t=65196); Enquisa de Estrutura Salarial: [traballadores por ganancia en múltiplos do SMI (28182)](https://www.ine.es/jaxiT3/Tabla.htm?t=28182) e [ganancia por comunidade (28191)](https://www.ine.es/jaxiT3/Tabla.htm?t=28191). Eurostat, [earn_mw_cur](https://ec.europa.eu/eurostat/databrowser/view/earn_mw_cur/default/table) e [lfsa_etpgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_etpgan/default/table). [OCDE, salario mínimo sobre o mediano](https://data-explorer.oecd.org/?lc=en&df[ds]=dsDisseminateFinalDMZ&df[id]=DSD_EARNINGS%40MIN2AVE). Euros constantes co deflactor de SpainFacts (IPC do INE) desde 1996, enlazado de 1980 a 1995 co IPC de España do Banco Mundial. Poboación de 16 a 64 anos da Estatística Continua de Poboación do INE.

Os contratos de 2013 só inclúen de xaneiro a abril e os de 2020 non traen decembro, porque así están os ficheiros do SEPE; desde 2022 o SEPE oculta as celas municipais con menos de cinco contratos, que aquí se contan como dous. O detalle por sector, territorio, sexo, idade e tipo de contrato empeza en 2021 (2022 para os estranxeiros por nacionalidade). Desde xaneiro de 2026 a Seguridade Social clasifica a actividade coa CNAE-2025, por iso o cambio por sector mídese ata 2025. Método das elaboracións propias en [docs/elaboracion-propia/afiliacion.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/afiliacion.md).
