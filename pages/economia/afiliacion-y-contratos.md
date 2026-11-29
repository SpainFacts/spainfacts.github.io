---
title: Afiliación, contratos y salario mínimo
description: "Afiliados a la Seguridad Social mes a mes por sector, territorio, sexo, edad y nacionalidad; contratos indefinidos y temporales antes y después de la reforma laboral; temporalidad pública y privada frente a la UE; salario mínimo en euros constantes desde 1980, índice de Kaitz y ERTE."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# 📋 Afiliación, contratos y salario mínimo

Cuántas personas cotizan a la Seguridad Social cada mes, en qué sectores y territorios, con qué contratos y cuánto es el salario mínimo. La **afiliación** cuenta a los trabajadores dados de alta (asalariados y autónomos) en media mensual: se publica cada mes, llega hasta la provincia y es el dato de empleo más rápido. Los contratos son los registrados en el SEPE; la temporalidad, la de la Encuesta de Población Activa (EPA) del INE. Los euros de años pasados están en euros constantes de {smi_resumen[0]?.anio_base}.

<Grid cols=4>
    <KpiCard
        title="Afiliados a la Seguridad Social"
        value={mensual.slice(-1)[0]?.afiliados}
        formattedValue="{formatNumber(mensual.slice(-1)[0]?.afiliados / 1000000, 2)} millones"
        period="media de {mensual.slice(-1)[0]?.mes_txt}"
        change={mensual.slice(-1)[0]?.variacion_interanual_pct?.toFixed(1)}
        changePeriod="vs un año antes"
        direction="positive-up"
        source="Seguridad Social"
        sparklineData={mensual.slice(-60).map(d => ({...d, y: d.afiliados}))}
    />
    <KpiCard
        title="Afiliados por 100 habitantes de 16 a 64"
        value={mensual.slice(-1)[0]?.afiliados_por_100_16_64}
        formattedValue="{formatNumber(mensual.slice(-1)[0]?.afiliados_por_100_16_64, 1)}"
        period="{mensual.slice(-1)[0]?.mes_txt}"
        direction="positive-up"
        source="Seguridad Social e INE"
        sparklineData={mensual.filter(d => d.afiliados_por_100_16_64 != null).slice(-60).map(d => ({...d, y: d.afiliados_por_100_16_64}))}
    />
    <KpiCard
        title="Temporalidad"
        value={temporalidad_resumen[0]?.total}
        formattedValue="{formatNumber(temporalidad_resumen[0]?.total, 1)} %"
        period="de los asalariados, {temporalidad_resumen[0]?.trimestre}T {temporalidad_resumen[0]?.anio} · sector público {formatNumber(temporalidad_resumen[0]?.publico, 1)} %"
        direction="positive-down"
        source="INE / EPA"
        sparklineData={temporalidad.filter(d => d.sector === 'Total').map(d => ({...d, y: d.tasa_temporalidad_pct}))}
    />
    <KpiCard
        title="Salario mínimo"
        value={smi_resumen[0]?.ultimo}
        formattedValue="{formatNumber(smi_resumen[0]?.ultimo, 0)} € al mes"
        period="en 14 pagas, {smi_resumen[0]?.anio_ultimo}"
        change={smi_resumen[0]?.incremento_ultimo?.toFixed(1)}
        changePeriod="vs el año anterior (nominal)"
        direction="positive-up"
        source="BOE / Ministerio de Trabajo"
        sparklineData={smi.map(d => ({...d, y: d.smi_mes_real}))}
    />
</Grid>

## Cuántas personas cotizan cada mes

En {mensual.slice(-1)[0]?.mes_txt} la media de afiliados fue de {formatNumber(mensual.slice(-1)[0]?.afiliados, 0)}, {formatNumber(mensual.slice(-1)[0]?.variacion_interanual, 0)} más que un año antes. Antes de la crisis financiera el máximo fue de {formatNumber(mensual_hitos[0]?.max_precrisis, 0)} ({mensual_hitos[0]?.mes_max_precrisis}); el mínimo posterior, de {formatNumber(mensual_hitos[0]?.min_crisis, 0)} ({mensual_hitos[0]?.mes_min_crisis}). La serie desestacionalizada, que publica la Seguridad Social desde 2022, quita el efecto del verano y de la campaña de Navidad. Los trabajadores en ERTE siguen afiliados y cuentan aquí.

<LineChart
    data={mensual_largo}
    x=fecha
    y=millones
    series=serie
    yFmt='0.0'
    yAxisTitle="millones de afiliados"
    title="Afiliados a la Seguridad Social (media mensual, todos los regímenes)"
/>

Por cada 100 habitantes de 16 a 64 años hay hoy {formatNumber(mensual.slice(-1)[0]?.afiliados_por_100_16_64, 1)} afiliados. No es una tasa de empleo: incluye a mayores de 64 que siguen trabajando y cuenta dos veces a quien tiene dos empleos en regímenes distintos.

<LineChart
    data={mensual.filter(d => d.afiliados_por_100_16_64 != null)}
    x=fecha
    y=afiliados_por_100_16_64
    yFmt='0.0'
    yAxisTitle="afiliados por 100 hab. de 16 a 64"
    title="Afiliados por cada 100 habitantes de 16 a 64 años"
/>

## En qué sectores se ha creado el empleo

<LineChart
    data={sectores_desest}
    x=fecha
    y=variacion_interanual_pct
    series=sector
    yFmt='0.0"%"'
    yAxisTitle="% frente al mismo mes del año anterior"
    title="Variación interanual de los afiliados por gran sector"
/>

Elaboración propia a partir de los afiliados por actividad (CNAE-2009) de la Seguridad Social: diferencia entre la media de {cambio_resumen[0]?.anio_inicio} y la de {cambio_resumen[0]?.anio_fin}, último año completo con esa clasificación. En ese periodo la afiliación creció en {formatNumber(cambio_resumen[0]?.cambio_total, 0)} personas; las dos actividades que más sumaron fueron {cambio_resumen[0]?.div1} ({formatNumber(cambio_resumen[0]?.div1_cambio, 0)}) y {cambio_resumen[0]?.div2} ({formatNumber(cambio_resumen[0]?.div2_cambio, 0)}). Ojo con el año de partida: en 2021 la hostelería y el ocio aún no se habían recuperado de la pandemia, así que parte de su aumento es recuperación.

<BarChart
    data={cambio_seccion}
    x=nombre
    y=cambio
    series=sector
    swapXY=true
    sort=false
    yFmt='#,##0'
    yAxisTitle="afiliados"
    title="Cambio en el número de afiliados por sección de actividad, {cambio_seccion[0]?.anio_inicio}-{cambio_seccion[0]?.anio_fin}"
/>

<DataTable data={cambio_division} rows=10 search=true>
    <Column id=nombre title="Actividad (división CNAE)" />
    <Column id=sector title="Sector" />
    <Column id=afiliados_inicio title="Afiliados al inicio" fmt=num0 />
    <Column id=afiliados_fin title="Afiliados al final" fmt=num0 />
    <Column id=cambio title="Cambio" fmt=num0 contentType=bar barColor="#bbf7d0" />
    <Column id=cambio_pct title="Cambio %" fmt=pct1 contentType=delta />
    <Column id=mujeres_pct_fin title="Mujeres" fmt=pct0 />
</DataTable>

## Dónde hay más afiliados por habitante

Afiliados por cada 100 habitantes de 16 a 64 años en {terr_resumen[0]?.mes_txt}, según la provincia de la cuenta de cotización. Va de {formatNumber(terr_resumen[0]?.max_valor, 1)} en {terr_resumen[0]?.max_nombre} a {formatNumber(terr_resumen[0]?.min_valor, 1)} en {terr_resumen[0]?.min_nombre}; la media de España es {formatNumber(terr_resumen[0]?.espana, 1)}. Las comunidades con mucha sede de empresa (Madrid) o mucho empleo de temporada (Baleares) salen altas porque se cuenta donde se cotiza, no donde se vive. Pulsa en un territorio para ver su ficha.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Seguridad Social, INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'afiliados_por_100_16_64', title: 'Afiliados por 100 hab. 16-64', fmt: '0.0'},
        {id: 'afiliados', title: 'Afiliados', fmt: '#,##0'},
        {id: 'variacion_interanual', title: 'Cambio en un año', fmt: 'pct1'}
    ]}
/>

<DataTable data={terr_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidad" />
    <Column id=afiliados_por_100_16_64 title="Por 100 hab. 16-64" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=afiliados title="Afiliados" fmt=num0 />
    <Column id=variacion_interanual title="Cambio en un año" fmt=pct1 contentType=delta />
    <Column id=autonomos title="Autónomos" fmt=pct1 />
    <Column id=extranjeros title="Extranjeros" fmt=pct1 />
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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Seguridad Social, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'afiliados_por_100_16_64', title: 'Afiliados por 100 hab. 16-64', fmt: '0.0'},
        {id: 'afiliados', title: 'Afiliados', fmt: '#,##0'},
        {id: 'extranjeros', title: 'Extranjeros', fmt: 'pct1'}
    ]}
/>

## Quién cotiza: sexo, edad y nacionalidad

En {perfil_resumen[0]?.mes_txt} las mujeres eran el {formatNumber(perfil_resumen[0]?.mujeres_pct, 1)} % de los afiliados. Los menores de 30 años suman el {formatNumber(perfil_resumen[0]?.menores30_pct, 1)} % y los de 55 o más, el {formatNumber(perfil_resumen[0]?.mayores55_pct, 1)} %.

<BarChart
    data={perfil_edad}
    x=tramo_edad
    y=afiliados
    series=sexo
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="afiliados"
    title="Afiliados por edad y sexo, {perfil_edad[0]?.mes_txt}"
/>

Los afiliados extranjeros son hoy el {formatNumber(extranjeros_serie.slice(-1)[0]?.extranjeros_pct, 1)} % del total. Por nacionalidad, en {extranjeros_paises[0]?.mes_txt} los más numerosos eran los de {extranjeros_paises[0]?.pais} ({formatNumber(extranjeros_paises[0]?.afiliados, 0)}), {extranjeros_paises[1]?.pais} ({formatNumber(extranjeros_paises[1]?.afiliados, 0)}) y {extranjeros_paises[2]?.pais} ({formatNumber(extranjeros_paises[2]?.afiliados, 0)}).

<LineChart
    data={extranjeros_serie}
    x=fecha
    y=extranjeros_pct
    yFmt='0.0"%"'
    yAxisTitle="% de los afiliados"
    title="Afiliados extranjeros sobre el total"
/>

<DataTable data={extranjeros_paises} rows=15 search=true>
    <Column id=pais title="Nacionalidad" />
    <Column id=afiliados title="Afiliados" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=pct_extranjeros title="% de los extranjeros" fmt=pct1 />
    <Column id=variacion_interanual title="Cambio en un año" fmt=pct1 contentType=delta />
    <Column id=mujeres title="Mujeres" fmt=pct0 />
</DataTable>

## Qué cambió con la reforma laboral de 2022

La reforma laboral (Real Decreto-ley 32/2021) limitó los contratos temporales desde el 30 de marzo de 2022 y empujó hacia el indefinido y el fijo discontinuo. En los contratos firmados, los indefinidos pasaron de ser el {formatNumber(contratos_resumen[0]?.pct_2021, 1)} % en 2021 al {formatNumber(contratos_resumen[0]?.pct_2022, 1)} % en 2022 y el {formatNumber(contratos_resumen[0]?.pct_ultimo, 1)} % en {contratos_resumen[0]?.anio_ultimo}. Sigue habiendo muchos más contratos temporales que indefinidos porque cada temporal dura poco y se firma varias veces al año.

<BarChart
    data={contratos_anual}
    x=anio_txt
    y=indefinidos_pct
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% de los contratos registrados"
    title="Contratos indefinidos sobre el total de contratos firmados"
/>

El stock cuenta mejor la situación: de los afiliados al Régimen General con contrato, los temporales eran el {formatNumber(stock_resumen[0]?.temp_ini, 1)} % en {stock_resumen[0]?.mes_ini} y el {formatNumber(stock_resumen[0]?.temp_fin, 1)} % en {stock_resumen[0]?.mes_fin}. Los fijos discontinuos, que trabajan solo parte del año y en los periodos de inactividad no cuentan como parados registrados, pasaron del {formatNumber(stock_resumen[0]?.fd_ini, 1)} % al {formatNumber(stock_resumen[0]?.fd_fin, 1)} %.

<LineChart
    data={stock_tipo}
    x=fecha
    y=pct
    series=tipo
    yFmt='0.0"%"'
    yAxisTitle="% de los afiliados al Régimen General con contrato"
    title="Afiliados al Régimen General por tipo de contrato"
/>

<BarChart
    data={contratos_edad}
    x=tramo_edad
    y=temporales_pct
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% con contrato temporal"
    title="Afiliados con contrato temporal por edad (Régimen General, último mes)"
/>

La Seguridad Social no publica cuántos contratos acaban por no superar el periodo de prueba: sus ficheros de bajas no traen la causa.

## Temporalidad: más en el sector público que en el privado

Según la EPA, en el {temporalidad_resumen[0]?.trimestre}.º trimestre de {temporalidad_resumen[0]?.anio} tenía contrato temporal el {formatNumber(temporalidad_resumen[0]?.publico, 1)} % de los asalariados del sector público y el {formatNumber(temporalidad_resumen[0]?.privado, 1)} % de los del privado. Comparando el tercer trimestre de cada año, hasta 2018 la temporalidad era mayor en el sector privado y desde 2019 lo es en el público. La reforma de 2022, que no cambió las reglas de los interinos de la administración, recortó la privada y ensanchó la distancia.

<LineChart
    data={temporalidad}
    x=fecha
    y=tasa_temporalidad_pct
    series=sector
    yFmt='0.0"%"'
    yAxisTitle="% de los asalariados"
    title="Tasa de temporalidad por sector (EPA, trimestral)"
/>

En {temporalidad_ue_resumen[0]?.anio} la temporalidad de España (asalariados de 15 a 64 años, criterio de Eurostat) era del {formatNumber(temporalidad_ue_resumen[0]?.es, 1)} %, frente al {formatNumber(temporalidad_ue_resumen[0]?.ue, 1)} % de la UE-27. Entre los asalariados extranjeros llega al {formatNumber(temporalidad_ue_resumen[0]?.es_ext, 1)} %, frente al {formatNumber(temporalidad_ue_resumen[0]?.es_nac, 1)} % de los españoles.

<LineChart
    data={temporalidad_ue_serie}
    x=anio
    y=temporales_pct
    series=pais
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% de los asalariados de 15 a 64"
    title="Temporalidad en España y en la UE (Eurostat, anual)"
/>

<BarChart
    data={temporalidad_ue}
    x=pais
    y=temporales_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% de los asalariados de 15 a 64"
    title="Temporalidad en Europa, {temporalidad_ue[0]?.anio}"
/>

## Salario mínimo: el mayor valor real desde 1980

El salario mínimo de {smi_resumen[0]?.anio_ultimo} es de {formatNumber(smi_resumen[0]?.ultimo, 0)} € al mes en 14 pagas ({smi_resumen[0]?.norma_ultima}). En euros de {smi_resumen[0]?.anio_base}, el de 1980 equivalía a {formatNumber(smi_resumen[0]?.real_1980, 0)} €; tocó fondo en {smi_resumen[0]?.anio_min} ({formatNumber(smi_resumen[0]?.real_min, 0)} €), pasó de {formatNumber(smi_resumen[0]?.real_2018, 0)} € en 2018 a {formatNumber(smi_resumen[0]?.real_2019, 0)} € en 2019 con la subida del 22 % y hoy vale {formatNumber(smi_resumen[0]?.ultimo_real, 0)} €. Hasta 1998 hubo salarios mínimos distintos para los menores de 18 años; aquí va siempre el general. Cuando hubo dos subidas en un año, el gráfico muestra el último importe y la tabla, la media del año.

<LineChart
    data={smi_largo}
    x=anio
    y=euros
    series=serie
    xFmt='yyyy'
    yFmt='#,##0" €"'
    yAxisTitle="€ al mes (14 pagas)"
    title="Salario mínimo interprofesional mensual, nominal y en euros constantes"
/>

<DataTable data={smi} rows=10 sort="anio desc">
    <Column id=anio_txt title="Año" />
    <Column id=smi_mes title="€ al mes" fmt='#,##0.00' />
    <Column id=smi_mes_real title="€ de {smi_resumen[0]?.anio_base}" fmt=num0 />
    <Column id=incremento title="Subida nominal" fmt=pct1 />
    <Column id=incremento_real title="Subida real" fmt=pct1 contentType=delta />
    <Column id=norma title="Norma" />
</DataTable>

### Comparado con el salario mediano

El índice de Kaitz divide el salario mínimo entre el salario mediano de los trabajadores a tiempo completo: mide lo que pesa el mínimo en cada mercado laboral. Con los datos de la OCDE, el de España en {kaitz_ult[0]?.anio} es del {formatNumber(kaitz_ult.find(d => d.pais === 'España')?.kaitz_mediana_pct, 1)} %.

<LineChart
    data={kaitz}
    x=anio
    y=kaitz_mediana_pct
    series=pais
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="% del salario mediano a tiempo completo"
    title="Salario mínimo sobre el salario mediano (índice de Kaitz, OCDE)"
/>

<BarChart
    data={kaitz_ult}
    x=pais
    y=kaitz_mediana_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% del salario mediano"
    title="Índice de Kaitz en la OCDE, {kaitz_ult[0]?.anio}"
/>

### Comparado con Europa

Eurostat publica el salario mínimo mensual (prorrateando las pagas extra a 12 meses) en euros y en paridad de poder de compra (PPS), que corrige las diferencias de precios entre países. En {smi_ue_resumen[0]?.mes_txt} el de España era de {formatNumber(smi_ue_resumen[0]?.es_eur, 0)} € y {formatNumber(smi_ue_resumen[0]?.es_pps, 0)} PPS, el {smi_ue_resumen[0]?.puesto_pps}.º de {smi_ue_resumen[0]?.paises} países con salario mínimo legal en poder de compra. Italia, Austria, Dinamarca, Finlandia y Suecia no tienen salario mínimo legal: lo fijan los convenios.

<BarChart
    data={smi_ue}
    x=pais
    y=smi_pps
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    yAxisTitle="PPS al mes"
    title="Salario mínimo mensual en paridad de poder de compra, {smi_ue[0]?.mes_txt}"
/>

<LineChart
    data={smi_ue_serie}
    x=fecha
    y=smi_eur_real
    series=pais
    yFmt='#,##0" €"'
    yAxisTitle="€ constantes al mes (12 pagas)"
    title="Salario mínimo mensual en euros constantes (Eurostat, deflactado con el IPC de cada país)"
/>

### A cuántos trabajadores llega

La Encuesta de Estructura Salarial del INE reparte a los asalariados según su ganancia anual en múltiplos del salario mínimo. En {alcance_resumen[0]?.anio}, el {formatNumber(alcance_resumen[0]?.total, 1)} % de los asalariados ganó en el año menos de un salario mínimo anual ({formatNumber(alcance_resumen[0]?.mujeres, 1)} % de las mujeres y {formatNumber(alcance_resumen[0]?.hombres, 1)} % de los hombres); entre los que trabajan a tiempo completo, el {formatNumber(alcance_resumen[0]?.completo, 1)} %. No son trabajadores que cobren por debajo del mínimo: la mayoría trabajó a tiempo parcial o solo una parte del año.

<BarChart
    data={alcance}
    x=anio_txt
    y=trabajadores_pct
    series=jornada
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% de los asalariados"
    title="Asalariados que ganan en el año hasta un salario mínimo anual"
/>

### Por comunidad: el mismo mínimo pesa distinto

Elaboración propia a partir de la Encuesta de Estructura Salarial del INE: el salario mínimo anual dividido entre la ganancia anual mediana de cada comunidad. En {kaitz_ccaa_resumen[0]?.anio} va del {formatNumber(kaitz_ccaa_resumen[0]?.max_valor, 1)} % de {kaitz_ccaa_resumen[0]?.max_nombre} al {formatNumber(kaitz_ccaa_resumen[0]?.min_valor, 1)} % de {kaitz_ccaa_resumen[0]?.min_nombre}; en el conjunto de España, {formatNumber(kaitz_ccaa_resumen[0]?.espana, 1)} %. No es comparable con el índice de la OCDE, que usa solo trabajadores a tiempo completo: aquí entran también los de jornada parcial.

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
    yAxisTitle="% de la ganancia anual mediana"
    title="Salario mínimo anual sobre la ganancia mediana en España (EES)"
/>

## ERTE: de 3,5 millones a casi nada

Los expedientes de regulación temporal de empleo suspenden el contrato o reducen la jornada sin despido; el trabajador sigue afiliado. El máximo fue de {formatNumber(erte_resumen[0]?.max, 0)} trabajadores en {erte_resumen[0]?.mes_max}, {formatNumber(erte_resumen[0]?.max_100, 1)} por cada 100 afiliados. En {erte_resumen[0]?.mes_ult} eran {formatNumber(erte_resumen[0]?.ultimo, 0)}.

<LineChart
    data={erte}
    x=fecha
    y=trabajadores_erte
    series=etapa
    yFmt='#,##0'
    yAxisTitle="trabajadores en ERTE (último día del mes)"
    title="Trabajadores en ERTE"
/>

El paro está en [Paro y empleo](/economia/paro), los salarios en [Salarios](/economia/salarios) y la relación entre afiliados y pensionistas en [Pensiones](/cuentas-publicas/pensiones).

---

## Fuentes y notas

Seguridad Social, [afiliados medios mensuales](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST291), [afiliados extranjeros](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST292) y [trabajadores en ERTE](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/22bfb5ae-8eba-4c44-a258-93a26194e11b). [SEPE, contratos registrados por municipio (datos abiertos)](https://sede.sepe.gob.es/es/portaltrabaja/resources/sede/datos_abiertos/datos/Contratos_por_municipios_2026_csv.csv). Ministerio de Trabajo, [Boletín de Estadísticas Laborales, salario mínimo interprofesional](https://www.mites.gob.es/estadisticas/bel/SMI/index.htm). INE, EPA: [asalariados del sector privado por tipo de contrato (65195)](https://www.ine.es/jaxiT3/Tabla.htm?t=65195) y [del sector público (65196)](https://www.ine.es/jaxiT3/Tabla.htm?t=65196); Encuesta de Estructura Salarial: [trabajadores por ganancia en múltiplos del SMI (28182)](https://www.ine.es/jaxiT3/Tabla.htm?t=28182) y [ganancia por comunidad (28191)](https://www.ine.es/jaxiT3/Tabla.htm?t=28191). Eurostat, [earn_mw_cur](https://ec.europa.eu/eurostat/databrowser/view/earn_mw_cur/default/table) y [lfsa_etpgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_etpgan/default/table). [OCDE, salario mínimo sobre el mediano](https://data-explorer.oecd.org/?lc=en&df[ds]=dsDisseminateFinalDMZ&df[id]=DSD_EARNINGS%40MIN2AVE). Euros constantes con el deflactor de SpainFacts (IPC del INE) desde 1996, enlazado de 1980 a 1995 con el IPC de España del Banco Mundial. Población de 16 a 64 años de la Estadística Continua de Población del INE.

Los contratos de 2013 solo incluyen enero a abril y los de 2020 no traen diciembre, porque así están los ficheros del SEPE; desde 2022 el SEPE oculta las celdas municipales con menos de cinco contratos, que aquí se cuentan como dos. El detalle por sector, territorio, sexo, edad y tipo de contrato empieza en 2021 (2022 para los extranjeros por nacionalidad). Desde enero de 2026 la Seguridad Social clasifica la actividad con la CNAE-2025, por eso el cambio por sector se mide hasta 2025. Método de las elaboraciones propias en [docs/elaboracion-propia/afiliacion.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/afiliacion.md).
