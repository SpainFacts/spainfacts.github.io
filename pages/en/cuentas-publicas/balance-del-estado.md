---
title: Spain's balance sheet
description: "The Spanish public sector's balance sheet presented like a company's: financial assets and liabilities, net worth, buildings and infrastructure, net investment, guarantees and liabilities outside the debt, accrued pensions and the Reserve Fund, per resident and compared with the EU."
i18n_origen: 6967a21aeb42
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql resumen
SELECT
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    cod_concepto,
    concepto,
    orden,
    es_elaboracion_propia,
    valor_meur,
    valor_eur_hab_real,
    valor_pct_pib,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.balance_resumen
ORDER BY anio, orden
```

```sql base
SELECT CAST(max(anio_base) AS INTEGER) AS anio_base FROM mother.balance_resumen
```

```sql serie_pfn
SELECT * FROM ${resumen} WHERE cod_concepto = 'PFN' AND valor_eur_hab_real IS NOT NULL ORDER BY anio
```

```sql serie_ampl
SELECT * FROM ${resumen} WHERE cod_concepto = 'PN_AMPL' AND valor_eur_hab_real IS NOT NULL ORDER BY anio
```

```sql serie_pens
SELECT * FROM ${resumen} WHERE cod_concepto = 'PENS' AND valor_eur_hab_real IS NOT NULL ORDER BY anio
```

```sql serie_cap
SELECT * FROM ${resumen} WHERE cod_concepto = 'CAP_FIJO' AND valor_eur_hab_real IS NOT NULL ORDER BY anio
```

```sql lados
SELECT anio_txt AS anio, concepto, valor_eur_hab_real
FROM ${resumen}
WHERE cod_concepto IN ('ACT_FIN', 'PAS_FIN', 'PFN') AND valor_eur_hab_real IS NOT NULL
ORDER BY anio, orden
```

```sql fin_hitos
SELECT
    anio,
    max(CASE WHEN cod_concepto = 'ACT_FIN' THEN valor_eur_hab_real END) AS act,
    max(CASE WHEN cod_concepto = 'PAS_FIN' THEN valor_eur_hab_real END) AS pas,
    max(CASE WHEN cod_concepto = 'PFN' THEN valor_eur_hab_real END) AS pfn,
    max(CASE WHEN cod_concepto = 'ACT_FIN' THEN valor_pct_pib END) AS act_pib,
    max(CASE WHEN cod_concepto = 'PAS_FIN' THEN valor_pct_pib END) AS pas_pib,
    max(CASE WHEN cod_concepto = 'PFN' THEN valor_pct_pib END) AS pfn_pib
FROM ${resumen}
WHERE anio IN (2007, (SELECT max(anio) FROM ${resumen} WHERE cod_concepto = 'PFN'))
GROUP BY anio
ORDER BY anio
```

```sql tabla_resumen
SELECT
    concepto,
    CASE WHEN es_elaboracion_propia THEN 'Suma propia' ELSE 'Dato oficial' END AS origen,
    valor_eur_hab_real,
    valor_pct_pib,
    valor_meur / 1000 AS valor_mmeur,
    orden,
    anio
FROM ${resumen}
WHERE anio = (SELECT max(anio) FROM ${resumen} WHERE cod_concepto = 'CONT')
  AND cod_concepto <> 'PENS'
UNION ALL
SELECT
    concepto || ' (' || anio_txt || ', no es deuda)',
    'Dato oficial',
    valor_eur_hab_real,
    valor_pct_pib,
    valor_meur / 1000,
    orden,
    anio
FROM ${resumen}
WHERE cod_concepto = 'PENS' AND anio = (SELECT max(anio) FROM ${resumen} WHERE cod_concepto = 'PENS')
ORDER BY orden
```

```sql activos_inst
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, instrumento, valor_eur_hab_real, orden
FROM mother.balance_financiero
WHERE cod_pais = 'ES' AND lado = 'Activos' AND es_desglose AND valor_eur_hab_real IS NOT NULL
ORDER BY anio, orden
```

```sql pasivos_inst
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, instrumento, valor_eur_hab_real, orden
FROM mother.balance_financiero
WHERE cod_pais = 'ES' AND lado = 'Pasivos' AND es_desglose AND valor_eur_hab_real IS NOT NULL
ORDER BY anio, orden
```

```sql activos_detalle
SELECT
    lado,
    instrumento,
    valor_meur / 1000 AS valor_mmeur,
    valor_eur_hab_real,
    valor_pct_pib,
    CAST(anio AS INTEGER) AS anio
FROM mother.balance_financiero
WHERE cod_pais = 'ES'
  AND anio = (SELECT max(anio) FROM mother.balance_financiero WHERE cod_pais = 'ES')
  AND cod_instrumento NOT IN ('BF90', 'F51', 'F5', 'F8')
ORDER BY lado, orden
```

```sql comercial
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, valor_eur_hab_real, valor_pct_pib, valor_meur
FROM mother.balance_financiero
WHERE cod_pais = 'ES' AND lado = 'Pasivos' AND cod_instrumento = 'F81' AND valor_eur_hab_real IS NOT NULL
ORDER BY anio
```

```sql comercial_hitos
SELECT
    (SELECT max(valor_pct_pib) FROM ${comercial}) AS max_pib,
    (SELECT anio FROM ${comercial} ORDER BY valor_pct_pib DESC LIMIT 1) AS max_anio,
    (SELECT valor_pct_pib FROM ${comercial} ORDER BY anio DESC LIMIT 1) AS ult_pib,
    (SELECT valor_eur_hab_real FROM ${comercial} ORDER BY anio DESC LIMIT 1) AS ult_hab,
    (SELECT anio FROM ${comercial} ORDER BY anio DESC LIMIT 1) AS ult_anio
```

```sql anio_ue_fin
SELECT max(anio) AS anio FROM (
    SELECT anio FROM mother.balance_financiero
    WHERE cod_instrumento = 'BF90' AND es_ue
    GROUP BY anio HAVING count(*) >= 20
)
```

```sql pfn_paises
SELECT
    pais,
    valor_pct_pib,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_agregado THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo,
    cod_pais,
    CAST(anio AS INTEGER) AS anio
FROM mother.balance_financiero
WHERE cod_instrumento = 'BF90'
  AND anio = (SELECT anio FROM ${anio_ue_fin})
  AND (es_ue OR es_agregado)
ORDER BY valor_pct_pib DESC
```

```sql pfn_puesto
SELECT
    (SELECT valor_pct_pib FROM ${pfn_paises} WHERE cod_pais = 'ES') AS es,
    (SELECT valor_pct_pib FROM ${pfn_paises} WHERE cod_pais = 'EU27_2020') AS ue,
    (SELECT count(*) FROM ${pfn_paises} WHERE cod_pais <> 'EU27_2020') AS paises,
    (SELECT count(*) + 1 FROM ${pfn_paises} WHERE cod_pais <> 'EU27_2020'
        AND valor_pct_pib < (SELECT valor_pct_pib FROM ${pfn_paises} WHERE cod_pais = 'ES')) AS puesto,
    (SELECT max(anio) FROM ${pfn_paises}) AS anio
```

```sql pfn_comparada
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, pais, valor_pct_pib
FROM mother.balance_financiero
WHERE cod_instrumento = 'BF90' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql capital_tipos
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, activo, valor_eur_hab_real, orden
FROM mother.balance_capital
WHERE cod_pais = 'ES' AND es_desglose AND anio >= 2012 AND valor_eur_hab_real IS NOT NULL
ORDER BY anio, orden
```

```sql capital_ult
SELECT activo, valor_meur / 1000 AS valor_mmeur, valor_eur_hab_real, valor_pct_pib, CAST(anio AS INTEGER) AS anio
FROM mother.balance_capital
WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM mother.balance_capital WHERE cod_pais = 'ES' AND cod_activo = 'N11N')
  AND cod_activo IN ('N11N', 'N1121N', 'N1122N', 'N111N', 'N11MN', 'N117N')
ORDER BY orden
```

```sql anio_ue_cap
SELECT max(anio) AS anio FROM (
    SELECT anio FROM mother.balance_capital
    WHERE cod_activo = 'N11N' AND es_ue
    GROUP BY anio HAVING count(*) >= 20
)
```

```sql capital_paises
SELECT
    pais,
    valor_pct_pib,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_agregado THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.balance_capital
WHERE cod_activo = 'N11N' AND anio = (SELECT anio FROM ${anio_ue_cap}) AND (es_ue OR es_agregado)
ORDER BY valor_pct_pib DESC
```

```sql inversion_es
SELECT
    CAST(anio AS INTEGER) AS anio_i,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio,
    fbcf_pct_pib,
    ccf_pct_pib,
    inversion_neta_pct_pib,
    fbcf_eur_hab_real,
    ccf_eur_hab_real,
    inversion_neta_eur_hab_real,
    inversion_neta_acum_2008_meur_real,
    inversion_neta_acum_2008_eur_hab_real,
    inversion_neta_acum_2008_pct_pib,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.balance_inversion
WHERE cod_pais = 'ES' AND fbcf_eur_hab_real IS NOT NULL
ORDER BY anio_i
```

```sql inversion_lineas
SELECT anio, 'Inversión bruta' AS serie, fbcf_eur_hab_real AS euros FROM ${inversion_es}
UNION ALL
SELECT anio, 'Desgaste del capital', ccf_eur_hab_real FROM ${inversion_es}
ORDER BY anio, serie
```

```sql inversion_hitos
SELECT
    (SELECT count(*) FROM ${inversion_es} WHERE anio_i >= 2008 AND inversion_neta_eur_hab_real < 0) AS anios_negativos,
    (SELECT min(anio_i) FROM ${inversion_es} WHERE inversion_neta_eur_hab_real < 0) AS primer_negativo,
    (SELECT max(anio_i) FROM ${inversion_es} WHERE inversion_neta_eur_hab_real < 0) AS ultimo_negativo,
    (SELECT inversion_neta_acum_2008_eur_hab_real FROM ${inversion_es} WHERE anio_i = 2012) AS acum_2012,
    (SELECT min(inversion_neta_acum_2008_eur_hab_real) FROM ${inversion_es} WHERE anio_i > 2012) AS acum_min,
    (SELECT inversion_neta_acum_2008_eur_hab_real FROM ${inversion_es} ORDER BY anio_i DESC LIMIT 1) AS acum_ult,
    (SELECT inversion_neta_acum_2008_meur_real FROM ${inversion_es} ORDER BY anio_i DESC LIMIT 1) AS acum_ult_meur,
    (SELECT fbcf_pct_pib FROM ${inversion_es} ORDER BY anio_i DESC LIMIT 1) AS fbcf_ult,
    (SELECT ccf_pct_pib FROM ${inversion_es} ORDER BY anio_i DESC LIMIT 1) AS ccf_ult,
    (SELECT anio_i FROM ${inversion_es} ORDER BY anio_i DESC LIMIT 1) AS anio_ult
```

```sql anio_ue_inv
SELECT max(anio) AS anio FROM (
    SELECT anio FROM mother.balance_inversion
    WHERE es_ue AND inversion_neta_acum_2008_pct_pib IS NOT NULL
    GROUP BY anio HAVING count(*) >= 20
)
```

```sql inversion_paises
SELECT
    pais,
    inversion_neta_acum_2008_pct_pib AS acumulada_pct_pib,
    inversion_neta_acum_2008_eur_hab_real AS acumulada_eur_hab,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_agregado THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.balance_inversion
WHERE anio = (SELECT anio FROM ${anio_ue_inv}) AND (es_ue OR es_agregado)
  AND inversion_neta_acum_2008_pct_pib IS NOT NULL
ORDER BY acumulada_pct_pib DESC
```

```sql cuenta_es
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, partida, valor_eur_hab_real, orden
FROM mother.balance_cuenta
WHERE cod_pais = 'ES' AND cod_partida IN ('TR', 'GC', 'B8G', 'P51G', 'B9') AND valor_eur_hab_real IS NOT NULL
ORDER BY anio, orden
```

```sql cuenta_ult
SELECT
    partida,
    CASE WHEN es_elaboracion_propia THEN 'Cálculo propio' ELSE 'Dato oficial' END AS origen,
    valor_eur_hab_real,
    valor_pct_pib,
    valor_meur / 1000 AS valor_mmeur,
    CAST(anio AS INTEGER) AS anio
FROM mother.balance_cuenta
WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM mother.balance_cuenta WHERE cod_pais = 'ES' AND cod_partida = 'GC')
ORDER BY orden
```

```sql ahorro_hitos
SELECT
    (SELECT valor_pct_pib FROM mother.balance_cuenta WHERE cod_pais = 'ES' AND cod_partida = 'B8G' ORDER BY anio DESC LIMIT 1) AS ahorro_ult,
    (SELECT CAST(anio AS INTEGER) FROM mother.balance_cuenta WHERE cod_pais = 'ES' AND cod_partida = 'B8G' ORDER BY anio DESC LIMIT 1) AS anio_ult,
    (SELECT max(CAST(anio AS INTEGER)) FROM mother.balance_cuenta WHERE cod_pais = 'ES' AND cod_partida = 'B8G' AND valor_pct_pib >= 0) AS ultimo_positivo,
    (SELECT max(CAST(anio AS INTEGER)) FROM mother.balance_cuenta WHERE cod_pais = 'ES' AND cod_partida = 'B8G' AND valor_pct_pib >= 0) + 1 AS desde_negativo,
    (SELECT valor_pct_pib FROM mother.balance_cuenta WHERE cod_pais = 'ES' AND cod_partida = 'B8G' AND CAST(anio AS INTEGER) = 2007) AS ahorro_2007
```

```sql ahorro_comparado
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, pais, valor_pct_pib
FROM mother.balance_cuenta
WHERE cod_partida = 'B8G' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql contingentes_es
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, partida, valor_pct_pib, valor_eur_hab_real, orden
FROM mother.balance_contingentes
WHERE cod_pais = 'ES' AND cod_subsector = 'S13' AND cod_partida IN ('FGT', 'TLGCE', 'OFF_PPP', 'F4M2')
ORDER BY anio, orden
```

```sql contingentes_ult
SELECT
    partida,
    max(CASE WHEN cod_subsector = 'S13' THEN valor_eur_hab_real END) AS total_hab,
    max(CASE WHEN cod_subsector = 'S13' THEN valor_pct_pib END) AS total_pib,
    max(CASE WHEN cod_subsector = 'S13' THEN valor_meur END) / 1000 AS total_mmeur,
    max(CASE WHEN cod_subsector = 'S1311' THEN valor_meur END) / 1000 AS central_mmeur,
    max(CASE WHEN cod_subsector = 'S1312' THEN valor_meur END) / 1000 AS ccaa_mmeur,
    max(CASE WHEN cod_subsector = 'S1313' THEN valor_meur END) / 1000 AS local_mmeur,
    CAST(max(anio) AS INTEGER) AS anio,
    min(orden) AS orden
FROM mother.balance_contingentes
WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM mother.balance_contingentes WHERE cod_pais = 'ES')
GROUP BY partida
ORDER BY orden
```

```sql cont_hitos
SELECT
    (SELECT valor_pct_pib FROM ${resumen} WHERE cod_concepto = 'CONT' ORDER BY valor_pct_pib DESC LIMIT 1) AS max_pib,
    (SELECT anio FROM ${resumen} WHERE cod_concepto = 'CONT' ORDER BY valor_pct_pib DESC LIMIT 1) AS max_anio,
    (SELECT valor_pct_pib FROM ${resumen} WHERE cod_concepto = 'CONT' ORDER BY anio DESC LIMIT 1) AS ult_pib,
    (SELECT valor_eur_hab_real FROM ${resumen} WHERE cod_concepto = 'CONT' ORDER BY anio DESC LIMIT 1) AS ult_hab,
    (SELECT anio FROM ${resumen} WHERE cod_concepto = 'CONT' ORDER BY anio DESC LIMIT 1) AS ult_anio
```

```sql garantias_paises
SELECT
    pais,
    valor_pct_pib,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_agregado THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.balance_contingentes
WHERE cod_partida = 'FGT' AND cod_subsector = 'S13' AND (es_ue OR es_agregado)
  AND anio = (SELECT max(anio) FROM mother.balance_contingentes WHERE cod_pais = 'ES')
  AND valor_pct_pib IS NOT NULL
ORDER BY valor_pct_pib DESC
```

```sql pensiones_paises
SELECT
    pais,
    valor_pct_pib,
    CASE WHEN cod_pais = 'ES' THEN 'España' ELSE 'Otros países de la UE' END AS grupo,
    cod_pais,
    CAST(anio AS INTEGER) AS anio
FROM mother.balance_pensiones_devengadas
WHERE cod_esquema = 'S13PU' AND es_ue
  AND anio = (SELECT max(anio) FROM mother.balance_pensiones_devengadas WHERE cod_pais = 'ES' AND cod_esquema = 'S13PU')
  AND valor_pct_pib IS NOT NULL
ORDER BY valor_pct_pib DESC
```

```sql pensiones_puesto
SELECT
    (SELECT valor_pct_pib FROM ${pensiones_paises} WHERE cod_pais = 'ES') AS es,
    (SELECT count(*) FROM ${pensiones_paises}) AS paises,
    (SELECT count(*) + 1 FROM ${pensiones_paises} WHERE valor_pct_pib > (SELECT valor_pct_pib FROM ${pensiones_paises} WHERE cod_pais = 'ES')) AS puesto,
    (SELECT max(anio) FROM ${pensiones_paises}) AS anio
```

```sql pensiones_es
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, esquema, valor_eur_hab_real, valor_pct_pib, valor_meur / 1000 AS valor_mmeur
FROM mother.balance_pensiones_devengadas
WHERE cod_pais = 'ES' AND cod_esquema IN ('S13PS', 'S13PBX')
ORDER BY anio, esquema
```

```sql fondo
SELECT
    CAST(anio AS INTEGER) AS anio_i,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio,
    saldo_meur,
    saldo_meur_real,
    saldo_eur_hab_real,
    saldo_pct_pib,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.balance_fondo_reserva
WHERE saldo_eur_hab_real IS NOT NULL
ORDER BY anio_i
```

```sql fondo_hitos
SELECT
    (SELECT anio_i FROM ${fondo} ORDER BY saldo_meur_real DESC LIMIT 1) AS max_anio,
    (SELECT saldo_meur_real FROM ${fondo} ORDER BY saldo_meur_real DESC LIMIT 1) AS max_real,
    (SELECT saldo_pct_pib FROM ${fondo} ORDER BY saldo_meur_real DESC LIMIT 1) AS max_pib,
    (SELECT saldo_eur_hab_real FROM ${fondo} ORDER BY saldo_meur_real DESC LIMIT 1) AS max_hab,
    (SELECT anio_i FROM ${fondo} WHERE anio_i > 2011 ORDER BY saldo_meur_real LIMIT 1) AS min_anio,
    (SELECT saldo_meur FROM ${fondo} WHERE anio_i > 2011 ORDER BY saldo_meur_real LIMIT 1) AS min_meur,
    (SELECT anio_i FROM ${fondo} ORDER BY anio_i DESC LIMIT 1) AS ult_anio,
    (SELECT saldo_meur FROM ${fondo} ORDER BY anio_i DESC LIMIT 1) AS ult_meur,
    (SELECT saldo_eur_hab_real FROM ${fondo} ORDER BY anio_i DESC LIMIT 1) AS ult_hab,
    (SELECT saldo_pct_pib FROM ${fondo} ORDER BY anio_i DESC LIMIT 1) AS ult_pib
```

# 🧾 Spain's balance sheet: what the public sector owns and what it owes

The accounts of all general government together (central government, regions, local councils and Social Security) presented like a company's: what it owns (cash, loans granted, company shares, buildings, roads), what it owes, how much it invests compared with what wears out, which commitments do not appear in the debt and how much the pensions already promised are worth. Figures are **per resident** and **adjusted for inflation**, in {base[0]?.anio_base} euros, with their weight in GDP and a comparison with the EU.

<Grid cols=4>
    <KpiCard
        title="Net financial worth per resident"
        value={serie_pfn.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_pfn.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_pfn.slice(-1)[0]?.anio} · financial assets minus liabilities · {formatNumber(serie_pfn.slice(-1)[0]?.valor_pct_pib, 1)} % of GDP"
        direction="positive-up"
        source="Eurostat / Banco de España"
        sparklineData={serie_pfn.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Buildings, infrastructure and equipment per resident"
        value={serie_cap.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_cap.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_cap.slice(-1)[0]?.anio} · net fixed capital, excluding land · {formatNumber(serie_cap.slice(-1)[0]?.valor_pct_pib, 1)} % of GDP"
        direction="positive-up"
        source="Eurostat"
        sparklineData={serie_cap.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Extended net worth per resident"
        value={serie_ampl.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_ampl.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_ampl.slice(-1)[0]?.anio} · after guarantees and liabilities of public corporations · own calculation"
        direction="positive-up"
        source="Own calculation with Eurostat data"
        sparklineData={serie_ampl.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Pensions already accrued per resident"
        value={serie_pens.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_pens.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_pens.slice(-1)[0]?.anio} · Social Security and civil service pensions · {formatNumber(serie_pens.slice(-1)[0]?.valor_pct_pib, 0)} % of GDP · not debt"
        source="Eurostat (pensions table 29)"
    />
</Grid>

## Per resident: what government owns and what it owes

In {fin_hitos[1]?.anio} general government held financial assets of {formatNumber(fin_hitos[1]?.act, 0)} € per resident and liabilities of {formatNumber(fin_hitos[1]?.pas, 0)} €. The difference, **net financial worth**, was {formatNumber(fin_hitos[1]?.pfn, 0)} € per resident ({formatNumber(fin_hitos[1]?.pfn_pib, 1)} % of GDP). In 2007, before the financial crisis, it was {formatNumber(fin_hitos[0]?.pfn, 0)} € ({formatNumber(fin_hitos[0]?.pfn_pib, 1)} % of GDP).

The table puts official data and our own sums into a single balance sheet. Our own sums are explained below; pension entitlements are shown separately because they are not debt. Item names come from the database in Spanish.

<DataTable data={tabla_resumen} rows=all>
    <Column id=concepto title="Item (year {tabla_resumen[0]?.anio})" />
    <Column id=origen title="Origin" />
    <Column id=valor_eur_hab_real title="€ per resident ({base[0]?.anio_base} euros)" fmt='#,##0' />
    <Column id=valor_pct_pib title="% of GDP" fmt='0.0' />
    <Column id=valor_mmeur title="Billions of current €" fmt='#,##0.0' />
</DataTable>

<LineChart
    data={lados}
    x=anio
    y=valor_eur_hab_real
    series=concepto
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident, {base[0]?.anio_base} euros"
    seriesColors={{'Activos financieros': '#0f766e', 'Pasivos financieros': '#b91c1c', 'Patrimonio financiero neto': '#1d4ed8'}}
    title="Financial assets and liabilities of general government per resident"
/>

The liabilities in this balance sheet are not the official [public debt](/en/cuentas-publicas/deuda) (the Excessive Deficit Procedure debt): here bonds are valued at market prices and other accounts payable, such as unpaid supplier invoices, are added. Everything is **consolidated**: it leaves out what administrations owe each other and the public debt held by Social Security itself.

## What does it own and what does it owe?

<BarChart
    data={activos_inst}
    x=anio
    y=valor_eur_hab_real
    series=instrumento
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#f59e0b', '#a855f7', '#64748b', '#94a3b8']}
    title="Financial assets by type, € per resident ({base[0]?.anio_base} euros)"
/>

<BarChart
    data={pasivos_inst}
    x=anio
    y=valor_eur_hab_real
    series=instrumento
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#0f766e', '#b91c1c', '#f59e0b', '#1d4ed8', '#a855f7', '#64748b', '#94a3b8']}
    title="Financial liabilities by type, € per resident ({base[0]?.anio_base} euros)"
/>

Detail for the latest year. Shares and equity include public corporations and capital contributions to international organisations; other accounts receivable are largely taxes and social contributions accrued but not yet collected.

<DataTable data={activos_detalle} rows=all groupBy=lado>
    <Column id=lado title="Side" />
    <Column id=instrumento title="Instrument ({activos_detalle[0]?.anio})" />
    <Column id=valor_eur_hab_real title="€ per resident" fmt='#,##0' />
    <Column id=valor_pct_pib title="% of GDP" fmt='0.0' />
    <Column id=valor_mmeur title="Billions of €" fmt='#,##0.0' />
</DataTable>

### Debt owed to suppliers

Trade credit on the liabilities side is mostly invoices still to be paid to suppliers. It peaked at {formatNumber(comercial_hitos[0]?.max_pib, 1)} % of GDP in {comercial_hitos[0]?.max_anio}, before the supplier payment plans, and in {comercial_hitos[0]?.ult_anio} it stood at {formatNumber(comercial_hitos[0]?.ult_pib, 1)} % ({formatNumber(comercial_hitos[0]?.ult_hab, 0)} € per resident).

<LineChart
    data={comercial}
    x=anio
    y=valor_pct_pib
    yFmt='0.0"%"'
    yAxisTitle="% of GDP"
    colorPalette={['#b91c1c']}
    title="Unpaid trade credit of general government (% of GDP)"
/>

## Spain compared with the EU

In {pfn_puesto[0]?.anio} the net financial worth of Spanish general government was {formatNumber(pfn_puesto[0]?.es, 1)} % of GDP, against {formatNumber(pfn_puesto[0]?.ue, 1)} % for the EU-27. Ranked from lowest to highest, Spain is number {pfn_puesto[0]?.puesto} of {pfn_puesto[0]?.paises} EU countries with data. The countries with positive net worth (Finland, Luxembourg, Sweden...) have public pension funds or large holdings in companies.

<BarChart
    data={pfn_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Net financial worth of general government in {pfn_puesto[0]?.anio} (% of GDP)"
/>

<LineChart
    data={pfn_comparada}
    x=anio
    y=valor_pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% of GDP"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Alemania': '#64748b', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#a855f7'}}
    title="Net financial worth of general government (% of GDP)"
/>

## Buildings, roads and equipment

Besides financial assets, government owns **non-financial assets**: schools, hospitals and other buildings, roads, railways and other infrastructure, equipment, weapons systems and software. Their net value (what it would cost to replace them minus accumulated wear) was {formatNumber(serie_cap.slice(-1)[0]?.valor_eur_hab_real, 0)} € per resident in {serie_cap.slice(-1)[0]?.anio}, {formatNumber(serie_cap.slice(-1)[0]?.valor_pct_pib, 1)} % of GDP. Eurostat does not publish the value of land owned by Spanish general government, so the real non-financial wealth is larger.

<BarChart
    data={capital_tipos}
    x=anio
    y=valor_eur_hab_real
    series=activo
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#f59e0b', '#64748b', '#0f766e', '#1d4ed8', '#a855f7', '#94a3b8']}
    title="Net fixed capital of general government by type, € per resident ({base[0]?.anio_base} euros)"
/>

<DataTable data={capital_ult} rows=all>
    <Column id=activo title="Asset type ({capital_ult[0]?.anio})" />
    <Column id=valor_eur_hab_real title="€ per resident" fmt='#,##0' />
    <Column id=valor_pct_pib title="% of GDP" fmt='0.0' />
    <Column id=valor_mmeur title="Billions of €" fmt='#,##0.0' />
</DataTable>

<BarChart
    data={capital_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Net fixed capital of general government in {capital_paises[0]?.anio} (% of GDP, countries that publish it)"
/>

## Is public capital being replaced?

Every year government invests (gross fixed capital formation) and every year its buildings, roads and equipment wear out (consumption of fixed capital). If investment is lower than wear, **net investment** is negative and public capital shrinks. In Spain it was negative in {inversion_hitos[0]?.anios_negativos} of the years since 2008, between {inversion_hitos[0]?.primer_negativo} and {inversion_hitos[0]?.ultimo_negativo}. In {inversion_hitos[0]?.anio_ult} investment was {formatNumber(inversion_hitos[0]?.fbcf_ult, 1)} % of GDP and wear {formatNumber(inversion_hitos[0]?.ccf_ult, 1)} %.

<LineChart
    data={inversion_lineas}
    x=anio
    y=euros
    series=serie
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident, {base[0]?.anio_base} euros"
    seriesColors={{'Inversión bruta': '#0f766e', 'Desgaste del capital': '#b91c1c'}}
    title="Public investment and wear of public capital per resident"
/>

<BarChart
    data={inversion_es}
    x=anio
    y=inversion_neta_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#1d4ed8']}
    title="Net investment of general government per resident ({base[0]?.anio_base} euros)"
/>

**Net investment accumulated since 2008 (own calculation).** Adding up each year's net investment since 2008 in constant euros, by 2012 public capital had grown by {formatNumber(inversion_hitos[0]?.acum_2012, 0)} € per resident; the years of negative net investment brought it down to {formatNumber(inversion_hitos[0]?.acum_min, 0)} €, and in {inversion_hitos[0]?.anio_ult} the accumulated balance is {formatNumber(inversion_hitos[0]?.acum_ult, 0)} € per resident ({formatNumber(inversion_hitos[0]?.acum_ult_meur / 1000, 1)} billion {base[0]?.anio_base} euros).

<LineChart
    data={inversion_es.filter(d => d.inversion_neta_acum_2008_eur_hab_real != null)}
    x=anio
    y=inversion_neta_acum_2008_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#0f766e']}
    title="Public net investment accumulated since 2008, € per resident (own calculation)"
/>

<BarChart
    data={inversion_paises}
    x=pais
    y=acumulada_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Public net investment accumulated from 2008 to {inversion_paises[0]?.anio}, as % of {inversion_paises[0]?.anio} GDP (own calculation)"
/>

## The income statement

What in a company would be the profit and loss account: what government takes in, what it spends on running itself and on benefits (current spending), what is left to invest (**gross saving**) and the final balance. In 2007 gross saving was {formatNumber(ahorro_hitos[0]?.ahorro_2007, 1)} % of GDP and in {ahorro_hitos[0]?.anio_ult} {formatNumber(ahorro_hitos[0]?.ahorro_ult, 1)} %. {#if ahorro_hitos[0]?.ultimo_positivo < ahorro_hitos[0]?.anio_ult}The last year with positive saving was {ahorro_hitos[0]?.ultimo_positivo}: since {ahorro_hitos[0]?.desde_negativo} current revenue has not covered current spending, and the gap and investment have been financed with capital revenue (such as EU funds) and with debt.{/if} The detail is in [Revenue](/en/cuentas-publicas/ingresos), [Spending](/en/cuentas-publicas/gastos) and [Debt](/en/cuentas-publicas/deuda).

<LineChart
    data={cuenta_es}
    x=anio
    y=valor_eur_hab_real
    series=partida
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident, {base[0]?.anio_base} euros"
    seriesColors={{'Ingresos totales': '#0f766e', 'Gasto corriente (aprox.)': '#b91c1c', 'Ahorro bruto': '#1d4ed8', 'Inversión (formación bruta de capital fijo)': '#f59e0b', 'Saldo (superávit o déficit)': '#64748b'}}
    title="Revenue, current spending, saving, investment and balance per resident"
/>

<DataTable data={cuenta_ult} rows=all>
    <Column id=partida title="Item ({cuenta_ult[0]?.anio})" />
    <Column id=origen title="Origin" />
    <Column id=valor_eur_hab_real title="€ per resident" fmt='#,##0' />
    <Column id=valor_pct_pib title="% of GDP" fmt='0.0' />
    <Column id=valor_mmeur title="Billions of €" fmt='#,##0.0' />
</DataTable>

<LineChart
    data={ahorro_comparado}
    x=anio
    y=valor_pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% of GDP"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Alemania': '#64748b', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#a855f7'}}
    title="Gross saving of general government (% of GDP)"
/>

## What is not in the debt

Some commitments do not count as public debt but may end up being paid by government: the **guarantees** it grants (to companies, banks or SMEs, such as the ICO credit lines during the pandemic), the debts of **public corporations** that are not part of general government (ADIF Alta Velocidad, Renfe, Correos...) and **public-private partnerships** kept off its balance sheet. The sum of guarantees, debts of public corporations and off-balance partnerships, without counting guarantees to public corporations twice, peaked in {cont_hitos[0]?.max_anio} at {formatNumber(cont_hitos[0]?.max_pib, 1)} % of GDP, and in {cont_hitos[0]?.ult_anio} it was {formatNumber(cont_hitos[0]?.ult_pib, 1)} % ({formatNumber(cont_hitos[0]?.ult_hab, 0)} € per resident). It is our own sum and a ceiling: it would only be paid if the guaranteed party defaulted or the company had to be rescued.

<LineChart
    data={contingentes_es}
    x=anio
    y=valor_pct_pib
    series=partida
    yFmt='0.0"%"'
    yAxisTitle="% of GDP"
    seriesColors={{'Garantías concedidas (total)': '#b91c1c', 'Pasivos de empresas públicas (total)': '#1d4ed8', 'Colaboraciones público-privadas fuera de balance': '#f59e0b', 'Préstamos dudosos concedidos': '#64748b'}}
    title="Contingent liabilities of general government (% of GDP)"
/>

<DataTable data={contingentes_ult} rows=all>
    <Column id=partida title="Item ({contingentes_ult[0]?.anio})" />
    <Column id=total_hab title="€ per resident" fmt='#,##0' />
    <Column id=total_pib title="% of GDP" fmt='0.00' />
    <Column id=total_mmeur title="Total (billions of €)" fmt='#,##0.0' />
    <Column id=central_mmeur title="Central government" fmt='#,##0.0' />
    <Column id=ccaa_mmeur title="Regions" fmt='#,##0.0' />
    <Column id=local_mmeur title="Local government" fmt='#,##0.0' />
</DataTable>

Non-performing loans are not a liability: they are loans granted by government that will probably not be repaid in full, so they reduce the value of its assets. They are not included in the sum.

<BarChart
    data={garantias_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Guarantees granted by general government in {garantias_paises[0]?.anio} (% of GDP)"
/>

## Pensions already promised

Public pensions are not paid out of a saved fund but out of each year's contributions. Even so, every year worked gives the right to a future pension. Every three years Eurostat estimates how much all pensions **already earned** up to that date are worth today, for pensioners and contributors, under current rules. In {pensiones_puesto[0]?.anio} Social Security and civil service pension entitlements added up to {formatNumber(pensiones_puesto[0]?.es, 0)} % of GDP; Spain ranked number {pensiones_puesto[0]?.puesto} of {pensiones_puesto[0]?.paises} EU countries with data.

**It is not debt**: it cannot be claimed or sold, and laws can change future pensions (as the 2011, 2013 and 2021 reforms did). The calculation depends heavily on assumptions (discount rate, life expectancy, pension indexation), which change between editions, so figures for different years should be compared with caution.

<BarChart
    data={pensiones_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Otros países de la UE': '#94a3b8'}}
    title="Public pension entitlements already accrued in {pensiones_puesto[0]?.anio} (% of GDP)"
/>

<BarChart
    data={pensiones_es}
    x=anio
    y=valor_eur_hab_real
    series=esquema
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#1d4ed8', '#0f766e']}
    title="Pension entitlements already accrued in Spain, € per resident ({base[0]?.anio_base} euros)"
/>

## The pension piggy bank

The Social Security Reserve Fund received its first allocation in 2000, from the system's surpluses. It peaked in {fondo_hitos[0]?.max_anio}: {formatNumber(fondo_hitos[0]?.max_hab, 0)} € per resident in {base[0]?.anio_base} euros, {formatNumber(fondo_hitos[0]?.max_pib, 1)} % of GDP. Between 2012 and 2019 it was used to pay pensions and fell to {formatNumber(fondo_hitos[0]?.min_meur, 0)} million euros in {fondo_hitos[0]?.min_anio}. Since 2023 it receives the Intergenerational Equity Mechanism contribution and at the end of {fondo_hitos[0]?.ult_anio} it held {formatNumber(fondo_hitos[0]?.ult_meur, 0)} million euros: {formatNumber(fondo_hitos[0]?.ult_hab, 0)} € per resident and {formatNumber(fondo_hitos[0]?.ult_pib, 2)} % of GDP. The fund invests mostly in Spanish public debt, so it hardly adds anything to the consolidated balance sheet of general government: it is money the State owes itself. More on the system in [Pensions](/en/cuentas-publicas/pensiones).

<BarChart
    data={fondo}
    x=anio
    y=saldo_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#0f766e']}
    title="Social Security Reserve Fund at 31 December, € per resident ({base[0]?.anio_base} euros)"
/>

<p class="text-xs text-gray-500"><em>Caveat: figures copied by hand from the Social Security PDF report.</em></p>

---

**Sources and notes.** [Eurostat, financial balance sheets by sector, nasa_10_f_bs](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_f_bs/default/table) (general government S13, consolidated; for Spain compiled by the Banco de España in the [Financial Accounts of the Spanish Economy](https://www.bde.es/wbe/es/estadisticas/temas-estadisticos/cuentas-financieras/)); [Eurostat, capital stocks by sector and asset, nama_10_nfa_bs](https://ec.europa.eu/eurostat/databrowser/view/nama_10_nfa_bs/default/table); [Eurostat, government finance statistics, gov_10a_main](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_main/default/table); Eurostat contingent liabilities: [guarantees, gov_cl_guar](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_guar/default/table), [liabilities of public entities outside general government, gov_cl_liab](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_liab/default/table), [off-balance public-private partnerships, gov_cl_ppp](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_ppp/default/table) and [non-performing loans, gov_cl_npl](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_npl/default/table); [Eurostat, accrued-to-date pension entitlements, nasa_10_pens1](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_pens1/default/table) (supplementary table 29); [Eurostat, GDP, nama_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10_gdp/default/table); [Social Security, 2025 report to Parliament on the Reserve Fund](https://www.seg-social.es/descarga/es/15072026) (figures copied by hand from the PDF report). Constant euros with the INE's CPI for Spain and Eurostat's HICP for other countries; per resident with Eurostat's average population. Eurostat licence: CC BY 4.0.

**Own calculation** (method in [docs/elaboracion-propia/balance.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/balance.md)): net worth including fixed capital (net financial worth plus net fixed capital), the summed contingent liabilities (guarantees minus guarantees to public corporations, plus liabilities of public corporations, plus off-balance public-private partnerships), extended net worth (net financial worth minus those contingent liabilities), approximate current spending (total spending minus investment and capital transfers), net investment (investment minus consumption of fixed capital) and its total since 2008. Liabilities of public corporations are unconsolidated (they may include debts owed to government itself) and pension entitlements are not added to any balance.
