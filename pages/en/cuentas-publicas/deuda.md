---
title: Public debt
description: "Spain's public debt: how much each inhabitant owes adjusted for inflation, debt by level of government, what interest costs, who holds the debt, risk premium and comparison with the EU."
i18n_origen: 2d95fe13345e
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Month labels (mes_texto) come from the database in Spanish ("enero de 2024"): shown in English here
    const MESES_EN = {
        enero: 'January', febrero: 'February', marzo: 'March', abril: 'April', mayo: 'May', junio: 'June',
        julio: 'July', agosto: 'August', septiembre: 'September', octubre: 'October', noviembre: 'November', diciembre: 'December'
    };
    function mesEn(texto) {
        if (!texto) return texto;
        const partes = String(texto).split(' ');
        return (MESES_EN[partes[0]] ?? partes[0]) + ' ' + partes[partes.length - 1];
    }
    // Quarter label from SQL: 'T2 de 2026' -> 'Q2 2026'
    const trimEn = (t) => (t == null ? t : String(t).replace(/^T(\d) de (\d{4})$/, 'Q$1 $2'));
</script>

```sql mensual
SELECT
    fecha,
    CAST(anio AS INTEGER) AS anio,
    CAST(mes AS INTEGER) AS mes,
    sector,
    orden,
    deuda_meur,
    deuda_eur_hab,
    deuda_eur_hab_real,
    CAST(anio_base AS INTEGER) AS anio_base,
    CASE CAST(mes AS INTEGER) WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(anio AS INTEGER) AS mes_texto
FROM mother.deuda_mensual
ORDER BY fecha, orden
```

```sql total_mensual
SELECT * FROM ${mensual} WHERE sector = 'Total AAPP' AND deuda_eur_hab_real IS NOT NULL ORDER BY fecha
```

```sql habitante_serie
SELECT fecha, 'Descontada la inflación' AS serie, deuda_eur_hab_real AS euros FROM ${total_mensual}
UNION ALL
SELECT fecha, 'Sin descontar (euros de cada mes)', deuda_eur_hab FROM ${total_mensual}
ORDER BY fecha, serie
```

```sql habitante
SELECT
    (SELECT mes_texto FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS mes_texto,
    (SELECT anio_base FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS anio_base,
    (SELECT deuda_eur_hab_real FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS hab_real,
    (SELECT deuda_eur_hab FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS hab_nominal,
    (SELECT deuda_meur FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS deuda_meur,
    (SELECT deuda_eur_hab_real FROM ${total_mensual} ORDER BY fecha LIMIT 1) AS hab_real_ini,
    (SELECT mes_texto FROM ${total_mensual} ORDER BY fecha LIMIT 1) AS mes_ini,
    (SELECT deuda_eur_hab_real FROM ${total_mensual} WHERE fecha = DATE '2007-12-01') AS hab_real_2007,
    (SELECT 100 * (a.deuda_eur_hab_real / b.deuda_eur_hab_real - 1)
        FROM ${total_mensual} a, ${total_mensual} b
        WHERE a.fecha = (SELECT max(fecha) FROM ${total_mensual})
          AND b.fecha = (SELECT max(fecha) FROM ${total_mensual}) - INTERVAL 1 YEAR) AS var_real_anual
```

```sql sectores
SELECT
    CAST(anio AS INTEGER) AS anio,
    sector,
    orden,
    deuda_meur,
    deuda_pib_pct,
    deuda_eur_hab_real,
    saldo_pib_pct
FROM mother.deuda_sectores
ORDER BY anio, orden
```

```sql total_anual
SELECT * FROM ${sectores} WHERE sector = 'Total AAPP' ORDER BY anio
```

```sql pib_hitos
SELECT
    (SELECT anio FROM ${total_anual} ORDER BY anio DESC LIMIT 1) AS anio,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY anio DESC LIMIT 1) AS ultimo,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY anio DESC LIMIT 1 OFFSET 1) AS anterior,
    (SELECT anio FROM ${total_anual} ORDER BY deuda_pib_pct LIMIT 1) AS anio_min,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY deuda_pib_pct LIMIT 1) AS minimo,
    (SELECT anio FROM ${total_anual} ORDER BY deuda_pib_pct DESC LIMIT 1) AS anio_max,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY deuda_pib_pct DESC LIMIT 1) AS maximo
```

```sql subsectores
SELECT anio, sector, deuda_pib_pct FROM ${sectores} WHERE sector <> 'Total AAPP' ORDER BY anio, orden
```

```sql ultimo_mes_sectores
SELECT
    sector,
    deuda_meur / 1000 AS deuda_mm,
    deuda_eur_hab_real,
    100 * deuda_meur / (SELECT deuda_meur FROM ${mensual} m2 WHERE m2.fecha = m.fecha AND m2.sector = 'Total AAPP') AS sobre_total_pct
FROM ${mensual} m
WHERE fecha = (SELECT max(fecha) FROM ${mensual})
ORDER BY orden
```

```sql ccaa_hitos
SELECT
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Comunidades autónomas' AND anio = 2007) AS ccaa_2007,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Comunidades autónomas' ORDER BY anio DESC LIMIT 1) AS ccaa_ult,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Seguridad Social' AND anio = 2007) AS ss_2007,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Seguridad Social' ORDER BY anio DESC LIMIT 1) AS ss_ult,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Corporaciones locales' AND anio = 2012) AS cl_2012,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Corporaciones locales' ORDER BY anio DESC LIMIT 1) AS cl_ult
```

```sql dinamica
SELECT
    CAST(anio AS INTEGER) AS anio,
    deuda_pib_pct,
    variacion_pp,
    efecto_saldo_primario_pp,
    efecto_intereses_pp,
    efecto_crecimiento_pp,
    ajuste_stock_flujo_pp,
    crecimiento_nominal_pct,
    tipo_implicito_pct
FROM mother.deuda_dinamica
WHERE cod_pais = 'ES'
ORDER BY anio
```

```sql dinamica_desc
SELECT * FROM ${dinamica} ORDER BY anio DESC
```

```sql dinamica_largo
SELECT anio, 'Déficit primario (o superávit, si resta)' AS componente, efecto_saldo_primario_pp AS puntos FROM ${dinamica}
UNION ALL
SELECT anio, 'Intereses', efecto_intereses_pp FROM ${dinamica}
UNION ALL
SELECT anio, 'Crecimiento del PIB nominal', efecto_crecimiento_pp FROM ${dinamica}
UNION ALL
SELECT anio, 'Otros ajustes (stock-flujo)', ajuste_stock_flujo_pp FROM ${dinamica}
ORDER BY anio, componente
```

```sql tramos
SELECT
    CASE WHEN anio <= 2007 THEN 1 WHEN anio <= 2014 THEN 2 WHEN anio <= 2019 THEN 3 WHEN anio = 2020 THEN 4 ELSE 5 END AS orden,
    min(anio) AS desde,
    max(anio) AS hasta,
    sum(variacion_pp) AS variacion,
    sum(efecto_saldo_primario_pp) AS primario,
    sum(efecto_intereses_pp) AS intereses,
    sum(efecto_crecimiento_pp) AS crecimiento,
    sum(ajuste_stock_flujo_pp) AS ajustes
FROM ${dinamica}
GROUP BY 1
ORDER BY 1
```

```sql intereses_paises
SELECT
    CAST(anio AS INTEGER) AS anio,
    cod_pais,
    pais,
    intereses_pib_pct,
    intereses_eur_hab_real,
    deuda_pib_pct,
    deuda_eur_hab_real,
    dias_gasto_intereses
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, cod_pais
```

```sql intereses_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    intereses_meur,
    intereses_pib_pct,
    intereses_eur_hab_real,
    intereses_gasto_pct,
    dias_gasto_intereses,
    saldo_pib_pct,
    saldo_primario_pib_pct,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.deuda_paises
WHERE cod_pais = 'ES' AND intereses_pib_pct IS NOT NULL
ORDER BY anio
```

```sql intereses_ult
SELECT
    e.*,
    u.intereses_pib_pct AS ue_pib,
    u.dias_gasto_intereses AS ue_dias,
    (SELECT intereses_eur_hab_real FROM ${intereses_es} ORDER BY intereses_eur_hab_real DESC LIMIT 1) AS max_hab,
    (SELECT anio FROM ${intereses_es} ORDER BY intereses_eur_hab_real DESC LIMIT 1) AS anio_max_hab,
    (SELECT intereses_eur_hab_real FROM ${intereses_es} ORDER BY intereses_eur_hab_real LIMIT 1) AS min_hab,
    (SELECT anio FROM ${intereses_es} ORDER BY intereses_eur_hab_real LIMIT 1) AS anio_min_hab,
    (SELECT min(anio) FROM ${intereses_es} WHERE intereses_eur_hab_real IS NOT NULL) AS anio_ini_hab
FROM ${intereses_es} e
LEFT JOIN mother.deuda_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio
ORDER BY e.anio DESC
LIMIT 1
```

```sql partidas
SELECT CAST(anio AS INTEGER) AS anio, pais, 'Intereses de la deuda' AS partida, 1 AS orden, intereses_pib_pct AS pib_pct
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
UNION ALL
SELECT CAST(anio AS INTEGER), pais, 'Educación', 2, educacion_pib_pct FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
UNION ALL
SELECT CAST(anio AS INTEGER), pais, 'Sanidad', 3, sanidad_pib_pct FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
UNION ALL
SELECT CAST(anio AS INTEGER), pais, 'Defensa', 4, defensa_pib_pct FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
ORDER BY orden, pais
```

```sql frente_educacion
SELECT
    CAST(anio AS INTEGER) AS anio,
    pais,
    intereses_frente_educacion_pct
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND intereses_frente_educacion_pct IS NOT NULL
ORDER BY anio, pais
```

```sql frente_educacion_es
SELECT anio, intereses_frente_educacion_pct
FROM ${frente_educacion}
WHERE pais = 'España'
ORDER BY anio DESC
LIMIT 1
```

```sql dias_paises
SELECT
    pais,
    dias_gasto_intereses,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_media_ue THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM mother.deuda_paises
WHERE anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND dias_gasto_intereses IS NOT NULL)
  AND dias_gasto_intereses IS NOT NULL
  AND (es_ue OR es_media_ue)
ORDER BY dias_gasto_intereses DESC
```

```sql tesoro_mensual
SELECT fecha, 'Tipo medio de toda la deuda viva' AS serie, tipo_medio_viva_pct AS tipo FROM mother.deuda_tesoro_mensual WHERE tipo_medio_viva_pct IS NOT NULL
UNION ALL
SELECT fecha, 'Tipo de lo emitido cada mes', tipo_nuevas_emisiones_pct FROM mother.deuda_tesoro_mensual WHERE tipo_nuevas_emisiones_pct IS NOT NULL
ORDER BY fecha, serie
```

```sql tesoro_anual
SELECT
    CAST(anio AS INTEGER) AS anio,
    tipo_medio_viva_pct,
    tipo_nuevas_emisiones_pct,
    vida_media_anios,
    ultimo_mes,
    es_parcial
FROM mother.deuda_tesoro_anual
ORDER BY anio
```

```sql tesoro_ult
SELECT
    t.*,
    CASE ultimo_mes WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(CAST(anio AS INTEGER) AS VARCHAR) AS mes_texto,
    (SELECT tipo_medio_viva_pct FROM ${tesoro_anual} ORDER BY tipo_medio_viva_pct LIMIT 1) AS tipo_min,
    (SELECT anio FROM ${tesoro_anual} ORDER BY tipo_medio_viva_pct LIMIT 1) AS anio_tipo_min,
    (SELECT tipo_medio_viva_pct FROM ${tesoro_anual} ORDER BY anio LIMIT 1) AS tipo_ini,
    (SELECT anio FROM ${tesoro_anual} ORDER BY anio LIMIT 1) AS anio_ini
FROM ${tesoro_anual} t
ORDER BY anio DESC
LIMIT 1
```

```sql vida_media
SELECT anio, vida_media_anios FROM ${tesoro_anual} WHERE vida_media_anios IS NOT NULL ORDER BY anio
```

```sql tenedores
SELECT
    fecha,
    tenedor,
    orden,
    deuda_meur,
    cuota_pct
FROM mother.deuda_tenedores
WHERE tenedor <> 'Total'
ORDER BY fecha, orden
```

```sql tenedores_ult
SELECT
    'T' || CAST(max(trimestre) AS INTEGER) || ' de ' || CAST(max(anio) AS INTEGER) AS periodo,
    max(CASE WHEN tenedor = 'No residentes' THEN cuota_pct END) AS no_residentes,
    max(CASE WHEN tenedor = 'Banco de España' THEN cuota_pct END) AS banco_espana,
    max(CASE WHEN tenedor = 'Otras instituciones financieras residentes' THEN cuota_pct END) AS financieras,
    max(CASE WHEN tenedor = 'Otros residentes' THEN cuota_pct END) AS otros,
    max(CASE WHEN tenedor = 'Banco de España' THEN deuda_meur END) / 1000 AS banco_espana_mm,
    (SELECT cuota_pct FROM mother.deuda_tenedores WHERE tenedor = 'Banco de España' AND fecha = DATE '2014-10-01') AS banco_espana_2014
FROM mother.deuda_tenedores
WHERE fecha = (SELECT max(fecha) FROM mother.deuda_tenedores)
```

```sql prima
SELECT fecha, pais, diferencial_alemania_pb
FROM mother.deuda_bono_10
WHERE cod_pais IN ('ES', 'IT', 'PT', 'FR') AND fecha >= DATE '1995-01-01' AND diferencial_alemania_pb IS NOT NULL
ORDER BY fecha, pais
```

```sql rendimientos
SELECT fecha, pais, rendimiento_pct
FROM mother.deuda_bono_10
WHERE cod_pais IN ('ES', 'DE', 'IT', 'PT', 'FR') AND fecha >= DATE '1995-01-01'
ORDER BY fecha, pais
```

```sql prima_es
SELECT
    fecha,
    diferencial_alemania_pb,
    rendimiento_pct,
    CASE CAST(mes AS INTEGER) WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(anio AS INTEGER) AS mes_texto
FROM mother.deuda_bono_10
WHERE cod_pais = 'ES' AND diferencial_alemania_pb IS NOT NULL AND fecha >= DATE '1999-01-01'
ORDER BY fecha
```

```sql prima_hitos
SELECT
    (SELECT mes_texto FROM ${prima_es} ORDER BY fecha DESC LIMIT 1) AS mes_texto,
    (SELECT diferencial_alemania_pb FROM ${prima_es} ORDER BY fecha DESC LIMIT 1) AS ultimo,
    (SELECT rendimiento_pct FROM ${prima_es} ORDER BY fecha DESC LIMIT 1) AS rendimiento,
    (SELECT diferencial_alemania_pb FROM ${prima_es} ORDER BY fecha DESC LIMIT 1 OFFSET 12) AS hace_un_anio,
    (SELECT diferencial_alemania_pb FROM ${prima_es} ORDER BY diferencial_alemania_pb DESC LIMIT 1) AS maximo,
    (SELECT mes_texto FROM ${prima_es} ORDER BY diferencial_alemania_pb DESC LIMIT 1) AS mes_maximo,
    (SELECT diferencial_alemania_pb FROM mother.deuda_bono_10 WHERE cod_pais = 'IT' ORDER BY fecha DESC LIMIT 1) AS italia
```

```sql europa_ult
SELECT
    pais,
    cod_pais,
    deuda_pib_pct,
    deuda_eur_hab_real,
    intereses_pib_pct,
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_media_ue THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM mother.deuda_paises
WHERE anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES')
  AND (es_ue OR es_media_ue)
ORDER BY deuda_pib_pct DESC
```

```sql europa_hab
SELECT * FROM ${europa_ult} WHERE deuda_eur_hab_real IS NOT NULL ORDER BY deuda_eur_hab_real DESC
```

```sql europa_puesto
SELECT
    max(anio) AS anio,
    (SELECT count(*) + 1 FROM ${europa_ult} o WHERE o.cod_pais <> 'EU27_2020'
        AND o.deuda_pib_pct > (SELECT deuda_pib_pct FROM ${europa_ult} WHERE cod_pais = 'ES')) AS puesto_pib,
    (SELECT count(*) + 1 FROM ${europa_ult} o WHERE o.cod_pais <> 'EU27_2020'
        AND o.deuda_eur_hab_real > (SELECT deuda_eur_hab_real FROM ${europa_ult} WHERE cod_pais = 'ES')) AS puesto_hab,
    (SELECT count(*) FROM ${europa_ult} WHERE cod_pais <> 'EU27_2020') AS paises,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN deuda_pib_pct END) AS ue_pib,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN deuda_eur_hab_real END) AS ue_hab,
    max(CASE WHEN cod_pais = 'ES' THEN deuda_eur_hab_real END) AS es_hab,
    max(CASE WHEN cod_pais = 'DE' THEN deuda_eur_hab_real END) AS de_hab
FROM ${europa_ult}
```

```sql europa_serie
SELECT CAST(anio AS INTEGER) AS anio, pais, deuda_pib_pct, deuda_eur_hab_real
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

# 💳 Public debt

How much Spain's general government (central government, regions, local councils and Social Security) owes, what it costs to pay the interest, who lends that money and how Spain compares with the rest of Europe. This is **debt as defined by the Excessive Deficit Procedure (EDP)**, the measure used in the European Union: securities, loans and deposits at face value, excluding debt that one public body owes to another. Euro figures are given **per inhabitant and adjusted for inflation**, in {habitante[0]?.anio_base} euros.

<Grid cols=4>
    <KpiCard
        title="Debt per inhabitant"
        value={habitante[0]?.hab_real}
        formattedValue="€{formatNumber(habitante[0]?.hab_real, 0)}"
        period="{mesEn(habitante[0]?.mes_texto)}, {habitante[0]?.anio_base} euros · total: €{formatNumber(habitante[0]?.deuda_meur / 1e6, 2)} trillion"
        change={habitante[0]?.var_real_anual?.toFixed(1)}
        changeUnit="%"
        changePeriod="real vs a year earlier"
        direction="positive-down"
        source="Banco de España"
        sparklineData={total_mensual.map(d => ({...d, y: d.deuda_eur_hab_real}))}
    />
    <KpiCard
        title="Debt as % of GDP"
        value={pib_hitos[0]?.ultimo}
        formattedValue="{formatNumber(pib_hitos[0]?.ultimo, 1)}%"
        period="{pib_hitos[0]?.anio} · EU-27 average: {formatNumber(europa_puesto[0]?.ue_pib, 1)}%"
        change={(pib_hitos[0]?.ultimo - pib_hitos[0]?.anterior)?.toFixed(1)}
        changeUnit=" pp"
        changePeriod="vs previous year"
        direction="positive-down"
        source="Eurostat (EDP)"
        sparklineData={total_anual.map(d => ({...d, y: d.deuda_pib_pct}))}
    />
    <KpiCard
        title="Interest per inhabitant"
        value={intereses_ult[0]?.intereses_eur_hab_real}
        formattedValue="€{formatNumber(intereses_ult[0]?.intereses_eur_hab_real, 0)}"
        period="{intereses_ult[0]?.anio}, {intereses_ult[0]?.anio_base} euros · {formatNumber(intereses_ult[0]?.intereses_pib_pct, 1)}% of GDP · {formatNumber(intereses_ult[0]?.dias_gasto_intereses, 0)} days of public spending"
        direction="positive-down"
        source="Eurostat (EDP)"
        sparklineData={intereses_es.filter(d => d.intereses_eur_hab_real != null).map(d => ({...d, y: d.intereses_eur_hab_real}))}
    />
    <KpiCard
        title="Risk premium"
        value={prima_hitos[0]?.ultimo}
        formattedValue="{formatNumber(prima_hitos[0]?.ultimo, 0)} bp"
        period="{mesEn(prima_hitos[0]?.mes_texto)} · 10-year bond: {formatNumber(prima_hitos[0]?.rendimiento, 2)}%"
        change={(prima_hitos[0]?.ultimo - prima_hitos[0]?.hace_un_anio)?.toFixed(0)}
        changeUnit=" bp"
        changePeriod="vs a year earlier"
        direction="positive-down"
        source="Eurostat"
        sparklineData={prima_es.map(d => ({...d, y: d.diferencial_alemania_pb}))}
    />
</Grid>

## How much does each inhabitant owe?

In {mesEn(habitante[0]?.mes_texto)} general government debt was equivalent to €{formatNumber(habitante[0]?.hab_real, 0)} per inhabitant in {habitante[0]?.anio_base} euros (€{formatNumber(habitante[0]?.hab_nominal, 0)} in today's euros without adjustment). At the end of 2007, before the financial crisis, it was €{formatNumber(habitante[0]?.hab_real_2007, 0)}, and in {mesEn(habitante[0]?.mes_ini)}, €{formatNumber(habitante[0]?.hab_real_ini, 0)}, also adjusted for inflation. It is total debt divided by the population (SpainFacts calculation from Banco de España data and the INE population register): not what each person owes, but a way of putting the figure on a human scale.

<LineChart
    data={habitante_serie}
    x=fecha
    y=euros
    series=serie
    yFmt='#,##0" €"'
    yAxisTitle="€ per inhabitant"
    seriesColors={{'Descontada la inflación': '#b91c1c', 'Sin descontar (euros de cada mes)': '#94a3b8'}}
    title="Public debt per inhabitant, {habitante[0]?.anio_base} euros vs euros of each month"
/>

Measured against the size of the economy, debt went from a low of {formatNumber(pib_hitos[0]?.minimo, 1)}% of GDP in {pib_hitos[0]?.anio_min} to a peak of {formatNumber(pib_hitos[0]?.maximo, 1)}% in {pib_hitos[0]?.anio_max}, and ended {pib_hitos[0]?.anio} at {formatNumber(pib_hitos[0]?.ultimo, 1)}%. The ratio can fall even while debt in euros keeps rising, if nominal GDP grows faster.

<LineChart
    data={total_anual}
    x=anio
    y=deuda_pib_pct
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of GDP"
    colorPalette={['#b91c1c']}
    title="Spain's public debt as % of GDP (31 December of each year)"
/>

## Which level of government owes the most?

Most of it is central government debt, and the central government also lends to the regions (Regional Liquidity Fund and other mechanisms) and to Social Security. Those loans between public bodies appear in the debt of both the borrower and the lender, so they are subtracted to reach the total. Regional debt rose from {formatNumber(ccaa_hitos[0]?.ccaa_2007, 1)}% of GDP in 2007 to {formatNumber(ccaa_hitos[0]?.ccaa_ult, 1)}%; Social Security debt, from {formatNumber(ccaa_hitos[0]?.ss_2007, 1)}% to {formatNumber(ccaa_hitos[0]?.ss_ult, 1)}%, almost all of it loans from the central government to pay pensions. Local government debt fell from {formatNumber(ccaa_hitos[0]?.cl_2012, 1)}% in 2012 to {formatNumber(ccaa_hitos[0]?.cl_ult, 1)}%.

<LineChart
    data={subsectores}
    x=anio
    y=deuda_pib_pct
    series=sector
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of GDP"
    seriesColors={{'Administración central': '#b91c1c', 'Comunidades autónomas': '#1d4ed8', 'Corporaciones locales': '#0f766e', 'Seguridad Social': '#f59e0b'}}
    title="Debt of each level of government as % of GDP (without netting out debt owed to other public bodies)"
/>

Position in {mesEn(habitante[0]?.mes_texto)}, the latest month published by the Banco de España:

<DataTable data={ultimo_mes_sectores} rows=all>
    <Column id=sector title="Level of government" />
    <Column id=deuda_mm title="Debt (€ billion)" fmt='#,##0.0' />
    <Column id=deuda_eur_hab_real title="Per inhabitant ({habitante[0]?.anio_base} €)" fmt='#,##0' />
    <Column id=sobre_total_pct title="% of consolidated total" fmt='0.0' />
</DataTable>

The debt of each region and each municipality is in [Territories](/en/territorios).

## Why does debt rise or fall?

SpainFacts calculation from Eurostat's Excessive Deficit Procedure notification. Each year, the change in debt as % of GDP is split into four pieces: the **primary deficit** (spending more than revenue, excluding interest), **interest**, **nominal GDP growth** (which lowers the ratio by enlarging the denominator) and **other adjustments** (purchases of financial assets, bank bailouts, changes in Treasury deposits). Bars above zero push debt up; bars below push it down.

<BarChart
    data={dinamica_largo}
    x=anio
    y=puntos
    series=componente
    type=stacked
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="points of GDP"
    seriesColors={{'Déficit primario (o superávit, si resta)': '#b91c1c', 'Intereses': '#f59e0b', 'Crecimiento del PIB nominal': '#0f766e', 'Otros ajustes (stock-flujo)': '#94a3b8'}}
    title="What makes up the annual change in debt as % of GDP"
/>

Between {tramos[1]?.desde} and {tramos[1]?.hasta} debt rose by {formatNumber(tramos[1]?.variacion, 0)} points of GDP: {formatNumber(tramos[1]?.primario, 0)} from the primary deficit, {formatNumber(tramos[1]?.intereses, 0)} from interest, {formatNumber(tramos[1]?.crecimiento, 0)} from the GDP effect and {formatNumber(tramos[1]?.ajustes, 0)} from other adjustments, including the 2012 bank bailout. In {tramos[3]?.desde}, the pandemic year, it rose by {formatNumber(tramos[3]?.variacion, 0)} points: {formatNumber(tramos[3]?.crecimiento, 0)} from the fall in GDP and {formatNumber(tramos[3]?.primario, 0)} from the primary deficit. Between {tramos[4]?.desde} and {tramos[4]?.hasta} it fell by {formatNumber(-tramos[4]?.variacion, 0)} points even though the primary deficit kept adding to it ({formatNumber(tramos[4]?.primario, 0)} points) and interest another {formatNumber(tramos[4]?.intereses, 0)}: nominal GDP growth, with high inflation in 2022 and 2023, subtracted {formatNumber(-tramos[4]?.crecimiento, 0)} points.

<DataTable data={dinamica_desc} rows=10>
    <Column id=anio title="Year" fmt='0' />
    <Column id=deuda_pib_pct title="Debt (% GDP)" fmt='0.0' />
    <Column id=variacion_pp title="Change (pp)" fmt='0.0' contentType=colorscale colorScale=negative />
    <Column id=efecto_saldo_primario_pp title="Primary deficit" fmt='0.0' />
    <Column id=efecto_intereses_pp title="Interest" fmt='0.0' />
    <Column id=efecto_crecimiento_pp title="GDP growth" fmt='0.0' />
    <Column id=ajuste_stock_flujo_pp title="Other adjustments" fmt='0.0' />
    <Column id=crecimiento_nominal_pct title="Nominal GDP (% per year)" fmt='0.0' />
</DataTable>

## How much does the interest cost?

In {intereses_ult[0]?.anio} general government paid €{formatNumber(intereses_ult[0]?.intereses_meur / 1000, 1)} billion in interest: {formatNumber(intereses_ult[0]?.intereses_pib_pct, 1)}% of GDP (EU-27 average: {formatNumber(intereses_ult[0]?.ue_pib, 1)}%) and €{formatNumber(intereses_ult[0]?.intereses_eur_hab_real, 0)} per inhabitant in {intereses_ult[0]?.anio_base} euros. Per inhabitant and adjusted for inflation, since {intereses_ult[0]?.anio_ini_hab} the peak was €{formatNumber(intereses_ult[0]?.max_hab, 0)} in {intereses_ult[0]?.anio_max_hab} and the low €{formatNumber(intereses_ult[0]?.min_hab, 0)} in {intereses_ult[0]?.anio_min_hab}.

<LineChart
    data={intereses_paises}
    x=anio
    y=intereses_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of GDP"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Interest on public debt as % of GDP"
/>

### Days of public spending that go on interest

SpainFacts calculation: if all general government spending in a year were spread evenly over its 365 days, interest in {intereses_ult[0]?.anio} would have taken **{formatNumber(intereses_ult[0]?.dias_gasto_intereses, 0)} days** ({formatNumber(intereses_ult[0]?.intereses_gasto_pct, 1)}% of spending). The EU-27 average is {formatNumber(intereses_ult[0]?.ue_dias, 0)} days.

<BarChart
    data={dias_paises}
    x=pais
    y=dias_gasto_intereses
    series=grupo
    swapXY=true
    sort=false
    yFmt='0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Days of annual public spending equivalent to interest, {intereses_ult[0]?.anio}"
/>

### Interest compared with education, health and defence

Using the classification of spending by function (COFOG), which Eurostat publishes a year later. In {frente_educacion_es[0]?.anio}, what Spain paid in interest was equivalent to {formatNumber(frente_educacion_es[0]?.intereses_frente_educacion_pct, 0)}% of all public spending on education (SpainFacts calculation).

<BarChart
    data={partidas}
    x=partida
    y=pib_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% of GDP"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8'}}
    title="Public spending on interest and other items, % of GDP, {partidas[0]?.anio}"
/>

<LineChart
    data={frente_educacion}
    x=anio
    y=intereses_frente_educacion_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of education spending"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Interest on debt as % of public spending on education"
/>

### The interest rate the State pays

The cost of debt changes slowly: only part of it is refinanced each month. The average rate on all outstanding central government debt fell from {formatNumber(tesoro_ult[0]?.tipo_ini, 2)}% in {tesoro_ult[0]?.anio_ini} to a low of {formatNumber(tesoro_ult[0]?.tipo_min, 2)}% in {tesoro_ult[0]?.anio_tipo_min}, and in {mesEn(tesoro_ult[0]?.mes_texto)} it stood at {formatNumber(tesoro_ult[0]?.tipo_medio_viva_pct, 2)}%. Debt issued in {tesoro_ult[0]?.anio}{#if tesoro_ult[0]?.es_parcial} (up to {mesEn(tesoro_ult[0]?.mes_texto)}){/if} was placed at an average rate of {formatNumber(tesoro_ult[0]?.tipo_nuevas_emisiones_pct, 2)}%: as long as it is higher than the average rate on outstanding debt, the average cost will keep rising. The average maturity of central government debt is {formatNumber(tesoro_ult[0]?.vida_media_anios, 1)} years.

<LineChart
    data={tesoro_mensual}
    x=fecha
    y=tipo
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% per year"
    seriesColors={{'Tipo medio de toda la deuda viva': '#b91c1c', 'Tipo de lo emitido cada mes': '#94a3b8'}}
    title="Central government debt: average rate on outstanding debt and on new issues"
/>

<LineChart
    data={vida_media}
    x=anio
    y=vida_media_anios
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="years"
    startingAtZero={false}
    colorPalette={['#1d4ed8']}
    title="Average maturity of central government debt (years, end of year)"
/>

## Who holds the debt?

In {trimEn(tenedores_ult[0]?.periodo)}, {formatNumber(tenedores_ult[0]?.no_residentes, 0)}% of general government debt was held by **non-residents** (investors, banks and central banks outside Spain). The **Banco de España** held {formatNumber(tenedores_ult[0]?.banco_espana, 0)}% (€{formatNumber(tenedores_ult[0]?.banco_espana_mm, 0)} billion), compared with {formatNumber(tenedores_ult[0]?.banco_espana_2014, 0)}% at the end of 2014, before the Eurosystem began buying public debt in 2015. Spanish banks, insurers and funds held {formatNumber(tenedores_ult[0]?.financieras, 0)}% and other residents (companies, households and other public bodies), {formatNumber(tenedores_ult[0]?.otros, 0)}%.

<AreaChart
    data={tenedores}
    x=fecha
    y=deuda_meur
    series=tenedor
    type=stacked100
    yAxisTitle="% of debt"
    seriesColors={{'Banco de España': '#b91c1c', 'Otras instituciones financieras residentes': '#1d4ed8', 'Otros residentes': '#0f766e', 'No residentes': '#94a3b8'}}
    title="Who holds general government debt (% of total, end of quarter)"
/>

## The risk premium

The risk premium is the difference between the yield on the Spanish 10-year bond and the German one, in basis points (100 basis points are 1 percentage point). In {mesEn(prima_hitos[0]?.mes_texto)} it was {formatNumber(prima_hitos[0]?.ultimo, 0)} basis points, with the 10-year bond at {formatNumber(prima_hitos[0]?.rendimiento, 2)}%. Since joining the euro in 1999, the monthly peak was {formatNumber(prima_hitos[0]?.maximo, 0)} points in {mesEn(prima_hitos[0]?.mes_maximo)}. Italy's stood at {formatNumber(prima_hitos[0]?.italia, 0)} points.

<LineChart
    data={prima}
    x=fecha
    y=diferencial_alemania_pb
    series=pais
    yFmt='0'
    yAxisTitle="basis points over Germany"
    seriesColors={{'España': '#b91c1c', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Risk premium: spread over the German 10-year bond (monthly average)"
/>

<LineChart
    data={rendimientos}
    x=fecha
    y=rendimiento_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% per year"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="10-year bond yield"
/>

## Spain compared with Europe

In {europa_puesto[0]?.anio}, Spain ranked number {europa_puesto[0]?.puesto_pib} of the {europa_puesto[0]?.paises} EU countries by debt as % of GDP ({formatNumber(pib_hitos[0]?.ultimo, 1)}% vs an average of {formatNumber(europa_puesto[0]?.ue_pib, 1)}%). Per inhabitant, number {europa_puesto[0]?.puesto_hab}: €{formatNumber(europa_puesto[0]?.es_hab, 0)}, compared with €{formatNumber(europa_puesto[0]?.ue_hab, 0)} for the EU-27 average and €{formatNumber(europa_puesto[0]?.de_hab, 0)} for Germany. Debt per inhabitant depends on both debt and income: Germany owes less relative to its GDP, but its GDP per inhabitant is higher.

<BarChart
    data={europa_ult}
    x=pais
    y=deuda_pib_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Public debt as % of GDP by country, {europa_puesto[0]?.anio}"
/>

<BarChart
    data={europa_hab}
    x=pais
    y=deuda_eur_hab_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Public debt per inhabitant, {europa_puesto[0]?.anio} (euros)"
/>

<LineChart
    data={europa_serie}
    x=anio
    y=deuda_pib_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of GDP"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Public debt as % of GDP: Spain and reference countries"
/>

<LineChart
    data={europa_serie.filter(d => d.deuda_eur_hab_real != null)}
    x=anio
    y=deuda_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per inhabitant, adjusted for inflation"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Public debt per inhabitant in {habitante[0]?.anio_base} euros (deflated with each country's HICP)"
/>

<DataTable data={europa_ult} rows=all>
    <Column id=pais title="Country" />
    <Column id=deuda_pib_pct title="Debt (% GDP)" fmt='0.0' contentType=colorscale colorScale=negative />
    <Column id=deuda_eur_hab_real title="Debt per inhabitant (€)" fmt='#,##0' />
    <Column id=intereses_pib_pct title="Interest (% GDP)" fmt='0.0' />
</DataTable>

More on the deficit and the accounts of general government in [Public accounts](/en/cuentas-publicas), on spending by function in [Spending](/en/cuentas-publicas/gastos) and on Social Security in [Pensions](/en/cuentas-publicas/pensiones).

---

**Sources and notes**

- [Banco de España, Statistical Bulletin, chapter 11 "General government"](https://www.bde.es/webbe/es/estadisticas/temas/administraciones-publicas.html): monthly EDP debt of the total and of each subsector (table 11.b) and debt by holder (table 11.13). Free reuse with attribution.
- [Eurostat, gov_10dd_edpt1](https://ec.europa.eu/eurostat/databrowser/view/gov_10dd_edpt1/default/table): Excessive Deficit Procedure notification (debt, deficit, interest and GDP by country and subsector). [gov_10a_main](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_main/default/table): total general government expenditure. [gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table): expenditure by function (COFOG). [irt_lt_mcby_m](https://ec.europa.eu/eurostat/databrowser/view/irt_lt_mcby_m/default/table): 10-year bond yield. CC BY 4.0 licence.
- [Spanish Treasury, monthly statistics on central government debt](https://www.tesoro.es/deuda-publica/estad%C3%ADsticas-mensuales): average interest rate on outstanding debt, rate on new issues and average maturity (and their [historical series since 2001](https://www.tesoro.es/deuda-publica/historico-de-estadisticas/tipo-inter%C3%A9s-medio)).
- Population: INE population register for Spain and Eurostat population for the comparison between countries (which is why Spain's debt per inhabitant differs slightly between sections). Inflation: INE CPI for Spain and each country's HICP for the comparison. In the monthly series, each month is deflated with the annual average CPI of its year; in the current year, with the average of the months published. Non-euro countries are converted at each year's exchange rate.
- The debt of each level of government is not consolidated between them: their sum exceeds the total. The Treasury's average rate and maturity refer to central government debt, not to all public administrations.
- SpainFacts calculations: debt and interest per inhabitant, days of spending on interest, interest compared with education spending, risk premium and the breakdown of the change in debt. Method in [docs/elaboracion-propia/deuda.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/deuda.md).
