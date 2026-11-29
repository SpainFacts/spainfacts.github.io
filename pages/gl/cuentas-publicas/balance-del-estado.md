---
title: O balance de España
description: "O balance do sector público español coma o dunha empresa: activos e pasivos financeiros, patrimonio neto, edificios e infraestruturas, investimento neto, avais e pasivos fóra da débeda, pensións xa devengadas e Fondo de Reserva, por residente e fronte á UE."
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

# 🧾 O balance de España: o que o sector público ten e o que debe

As contas de todas as administracións públicas xuntas (Estado, comunidades autónomas, concellos e Seguridade Social) presentadas coma as dunha empresa: que teñen (diñeiro, préstamos concedidos, accións de empresas, edificios, estradas), que deben, canto invisten fronte ao que se desgasta, que compromisos non aparecen na débeda e canto valen as pensións xa prometidas. As cifras van **por residente** e **descontada a inflación**, en euros de {base[0]?.anio_base}, co seu peso no PIB e a comparación coa UE.

<Grid cols=4>
    <KpiCard
        title="Patrimonio financeiro neto por residente"
        value={serie_pfn.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_pfn.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_pfn.slice(-1)[0]?.anio} · activos financeiros menos pasivos · {formatNumber(serie_pfn.slice(-1)[0]?.valor_pct_pib, 1)} % do PIB"
        direction="positive-up"
        source="Eurostat / Banco de España"
        sparklineData={serie_pfn.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Edificios, infraestruturas e equipamento por residente"
        value={serie_cap.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_cap.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_cap.slice(-1)[0]?.anio} · capital fixo neto, sen terreos · {formatNumber(serie_cap.slice(-1)[0]?.valor_pct_pib, 1)} % do PIB"
        direction="positive-up"
        source="Eurostat"
        sparklineData={serie_cap.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Patrimonio neto ampliado por residente"
        value={serie_ampl.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_ampl.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_ampl.slice(-1)[0]?.anio} · descontados avais e pasivos de empresas públicas · elaboración propia"
        direction="positive-up"
        source="Elaboración propia con datos de Eurostat"
        sparklineData={serie_ampl.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Pensións xa devengadas por residente"
        value={serie_pens.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_pens.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_pens.slice(-1)[0]?.anio} · Seguridade Social e clases pasivas · {formatNumber(serie_pens.slice(-1)[0]?.valor_pct_pib, 0)} % do PIB · non é débeda"
        source="Eurostat (táboa 29 de pensións)"
    />
</Grid>

## Cada residente: o que teñen e o que deben as administracións

En {fin_hitos[1]?.anio} as administracións públicas tiñan activos financeiros por {formatNumber(fin_hitos[1]?.act, 0)} € por residente e pasivos por {formatNumber(fin_hitos[1]?.pas, 0)} €. A diferenza, o **patrimonio financeiro neto**, era de {formatNumber(fin_hitos[1]?.pfn, 0)} € por residente ({formatNumber(fin_hitos[1]?.pfn_pib, 1)} % do PIB). En 2007, antes da crise financeira, era de {formatNumber(fin_hitos[0]?.pfn, 0)} € ({formatNumber(fin_hitos[0]?.pfn_pib, 1)} % do PIB).

A táboa xunta nun só balance datos oficiais e sumas propias. As sumas propias explícanse máis abaixo; os dereitos de pensión amósanse á parte porque non son débeda. Os nomes dos conceptos veñen da base de datos en castelán.

<DataTable data={tabla_resumen} rows=all>
    <Column id=concepto title="Concepto (ano {tabla_resumen[0]?.anio})" />
    <Column id=origen title="Orixe" />
    <Column id=valor_eur_hab_real title="€ por residente (euros de {base[0]?.anio_base})" fmt='#,##0' />
    <Column id=valor_pct_pib title="% do PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Miles de millóns de € correntes" fmt='#,##0.0' />
</DataTable>

<LineChart
    data={lados}
    x=anio
    y=valor_eur_hab_real
    series=concepto
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente, euros de {base[0]?.anio_base}"
    seriesColors={{'Activos financieros': '#0f766e', 'Pasivos financieros': '#b91c1c', 'Patrimonio financiero neto': '#1d4ed8'}}
    title="Activos e pasivos financeiros das administracións públicas por residente"
/>

Os pasivos deste balance non son a [débeda pública](/gl/cuentas-publicas/deuda) oficial (a do Protocolo de Déficit Excesivo): aquí os bonos van a prezo de mercado e súmanse outras contas pendentes de pagamento, como as facturas a provedores. Todo está **consolidado**: non conta o que unhas administracións se deben entre elas, nin a débeda pública que ten en carteira a propia Seguridade Social.

## Que teñen e que deben?

<BarChart
    data={activos_inst}
    x=anio
    y=valor_eur_hab_real
    series=instrumento
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#f59e0b', '#a855f7', '#64748b', '#94a3b8']}
    title="Activos financeiros por tipo, € por residente (euros de {base[0]?.anio_base})"
/>

<BarChart
    data={pasivos_inst}
    x=anio
    y=valor_eur_hab_real
    series=instrumento
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#0f766e', '#b91c1c', '#f59e0b', '#1d4ed8', '#a855f7', '#64748b', '#94a3b8']}
    title="Pasivos financeiros por tipo, € por residente (euros de {base[0]?.anio_base})"
/>

Detalle do último ano. As accións e participacións inclúen as empresas públicas e as achegas de capital a organismos internacionais; as outras contas pendentes de cobro son en boa parte impostos e cotizacións devengados e aínda non cobrados.

<DataTable data={activos_detalle} rows=all groupBy=lado>
    <Column id=lado title="Lado" />
    <Column id=instrumento title="Instrumento ({activos_detalle[0]?.anio})" />
    <Column id=valor_eur_hab_real title="€ por residente" fmt='#,##0' />
    <Column id=valor_pct_pib title="% do PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Miles de millóns de €" fmt='#,##0.0' />
</DataTable>

### A débeda cos provedores

Os créditos comerciais do pasivo son, sobre todo, facturas pendentes de pagamento a provedores. Chegaron ao {formatNumber(comercial_hitos[0]?.max_pib, 1)} % do PIB en {comercial_hitos[0]?.max_anio}, antes dos plans de pagamento a provedores, e en {comercial_hitos[0]?.ult_anio} eran o {formatNumber(comercial_hitos[0]?.ult_pib, 1)} % ({formatNumber(comercial_hitos[0]?.ult_hab, 0)} € por residente).

<LineChart
    data={comercial}
    x=anio
    y=valor_pct_pib
    yFmt='0.0"%"'
    yAxisTitle="% do PIB"
    colorPalette={['#b91c1c']}
    title="Créditos comerciais pendentes de pagamento das administracións públicas (% do PIB)"
/>

## España fronte á UE

En {pfn_puesto[0]?.anio} o patrimonio financeiro neto das administracións españolas era do {formatNumber(pfn_puesto[0]?.es, 1)} % do PIB, fronte ao {formatNumber(pfn_puesto[0]?.ue, 1)} % da UE-27. Ordenados de menor a maior, España é o posto {pfn_puesto[0]?.puesto} de {pfn_puesto[0]?.paises} países da UE con dato. Os países con patrimonio positivo (Finlandia, Luxemburgo, Suecia...) teñen fondos de pensións públicos ou grandes participacións en empresas.

<BarChart
    data={pfn_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Patrimonio financeiro neto das administracións públicas en {pfn_puesto[0]?.anio} (% do PIB)"
/>

<LineChart
    data={pfn_comparada}
    x=anio
    y=valor_pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% do PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Alemania': '#64748b', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#a855f7'}}
    title="Patrimonio financeiro neto das administracións públicas (% do PIB)"
/>

## Edificios, estradas e equipos

Ademais de activos financeiros, as administracións teñen **activos non financeiros**: colexios, hospitais e outros edificios, estradas, vías e outras infraestruturas, equipos, armamento e programas informáticos. O seu valor neto (o que custaría repoñelos menos o desgaste acumulado) era de {formatNumber(serie_cap.slice(-1)[0]?.valor_eur_hab_real, 0)} € por residente en {serie_cap.slice(-1)[0]?.anio}, o {formatNumber(serie_cap.slice(-1)[0]?.valor_pct_pib, 1)} % do PIB. Eurostat non publica o valor dos terreos das administracións españolas, así que o patrimonio non financeiro real é maior.

<BarChart
    data={capital_tipos}
    x=anio
    y=valor_eur_hab_real
    series=activo
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#f59e0b', '#64748b', '#0f766e', '#1d4ed8', '#a855f7', '#94a3b8']}
    title="Capital fixo neto das administracións públicas por tipo, € por residente (euros de {base[0]?.anio_base})"
/>

<DataTable data={capital_ult} rows=all>
    <Column id=activo title="Tipo de activo ({capital_ult[0]?.anio})" />
    <Column id=valor_eur_hab_real title="€ por residente" fmt='#,##0' />
    <Column id=valor_pct_pib title="% do PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Miles de millóns de €" fmt='#,##0.0' />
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
    title="Capital fixo neto das administracións públicas en {capital_paises[0]?.anio} (% do PIB, países que o publican)"
/>

## Repónse o capital público?

Cada ano as administracións invisten (formación bruta de capital fixo) e cada ano os seus edificios, estradas e equipos desgástanse (consumo de capital fixo). Se o investimento é menor ca o desgaste, o **investimento neto** é negativo e o capital público mingua. En España foi negativo en {inversion_hitos[0]?.anios_negativos} dos anos desde 2008, entre {inversion_hitos[0]?.primer_negativo} e {inversion_hitos[0]?.ultimo_negativo}. En {inversion_hitos[0]?.anio_ult} o investimento foi do {formatNumber(inversion_hitos[0]?.fbcf_ult, 1)} % do PIB e o desgaste do {formatNumber(inversion_hitos[0]?.ccf_ult, 1)} %.

<LineChart
    data={inversion_lineas}
    x=anio
    y=euros
    series=serie
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente, euros de {base[0]?.anio_base}"
    seriesColors={{'Inversión bruta': '#0f766e', 'Desgaste del capital': '#b91c1c'}}
    title="Investimento público e desgaste do capital público por residente"
/>

<BarChart
    data={inversion_es}
    x=anio
    y=inversion_neta_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#1d4ed8']}
    title="Investimento neto das administracións públicas por residente (euros de {base[0]?.anio_base})"
/>

**Investimento neto acumulado desde 2008 (elaboración propia).** Sumando o investimento neto de cada ano desde 2008 en euros constantes, en 2012 o capital público medrara en {formatNumber(inversion_hitos[0]?.acum_2012, 0)} € por residente; os anos de investimento neto negativo rebaixárono ata {formatNumber(inversion_hitos[0]?.acum_min, 0)} €, e en {inversion_hitos[0]?.anio_ult} o saldo acumulado é de {formatNumber(inversion_hitos[0]?.acum_ult, 0)} € por residente ({formatNumber(inversion_hitos[0]?.acum_ult_meur / 1000, 1)} miles de millóns de euros de {base[0]?.anio_base}).

<LineChart
    data={inversion_es.filter(d => d.inversion_neta_acum_2008_eur_hab_real != null)}
    x=anio
    y=inversion_neta_acum_2008_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#0f766e']}
    title="Investimento neto público acumulado desde 2008, € por residente (elaboración propia)"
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
    title="Investimento neto público acumulado de 2008 a {inversion_paises[0]?.anio}, en % do PIB de {inversion_paises[0]?.anio} (elaboración propia)"
/>

## A conta de resultados

O que nunha empresa sería a conta de perdas e ganancias: o que ingresan as administracións, o que gastan no seu funcionamento e en prestacións (gasto corrente), o que lles queda para investir (**aforro bruto**) e o saldo final. En 2007 o aforro bruto foi do {formatNumber(ahorro_hitos[0]?.ahorro_2007, 1)} % do PIB e en {ahorro_hitos[0]?.anio_ult} do {formatNumber(ahorro_hitos[0]?.ahorro_ult, 1)} %. {#if ahorro_hitos[0]?.ultimo_positivo < ahorro_hitos[0]?.anio_ult}O último ano con aforro positivo foi {ahorro_hitos[0]?.ultimo_positivo}: desde {ahorro_hitos[0]?.desde_negativo} os ingresos correntes non cubriron o gasto corrente, e a diferenza e o investimento financiáronse con ingresos de capital (como os fondos europeos) e con débeda.{/if} O detalle está en [Ingresos](/gl/cuentas-publicas/ingresos), [Gastos](/gl/cuentas-publicas/gastos) e [Débeda](/gl/cuentas-publicas/deuda).

<LineChart
    data={cuenta_es}
    x=anio
    y=valor_eur_hab_real
    series=partida
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente, euros de {base[0]?.anio_base}"
    seriesColors={{'Ingresos totales': '#0f766e', 'Gasto corriente (aprox.)': '#b91c1c', 'Ahorro bruto': '#1d4ed8', 'Inversión (formación bruta de capital fijo)': '#f59e0b', 'Saldo (superávit o déficit)': '#64748b'}}
    title="Ingresos, gasto corrente, aforro, investimento e saldo por residente"
/>

<DataTable data={cuenta_ult} rows=all>
    <Column id=partida title="Partida ({cuenta_ult[0]?.anio})" />
    <Column id=origen title="Orixe" />
    <Column id=valor_eur_hab_real title="€ por residente" fmt='#,##0' />
    <Column id=valor_pct_pib title="% do PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Miles de millóns de €" fmt='#,##0.0' />
</DataTable>

<LineChart
    data={ahorro_comparado}
    x=anio
    y=valor_pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% do PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Alemania': '#64748b', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#a855f7'}}
    title="Aforro bruto das administracións públicas (% do PIB)"
/>

## O que non está na débeda

Hai compromisos que non contan como débeda pública pero que poden acabar pagando as administracións: os **avais** que conceden (a empresas, bancos ou pemes, como as liñas ICO da pandemia), as débedas das **empresas públicas** que non forman parte das administracións (ADIF Alta Velocidad, Renfe, Correos...) e as **colaboracións público-privadas** que non figuran no seu balance. A suma de avais, débedas de empresas públicas e colaboracións fóra de balance, sen contar dúas veces os avais a empresas públicas, chegou ao seu máximo en {cont_hitos[0]?.max_anio}, co {formatNumber(cont_hitos[0]?.max_pib, 1)} % do PIB, e en {cont_hitos[0]?.ult_anio} era o {formatNumber(cont_hitos[0]?.ult_pib, 1)} % ({formatNumber(cont_hitos[0]?.ult_hab, 0)} € por residente). É unha suma propia e un teito: só se pagaría se fallase o avalado ou houbese que rescatar a empresa.

<LineChart
    data={contingentes_es}
    x=anio
    y=valor_pct_pib
    series=partida
    yFmt='0.0"%"'
    yAxisTitle="% do PIB"
    seriesColors={{'Garantías concedidas (total)': '#b91c1c', 'Pasivos de empresas públicas (total)': '#1d4ed8', 'Colaboraciones público-privadas fuera de balance': '#f59e0b', 'Préstamos dudosos concedidos': '#64748b'}}
    title="Pasivos continxentes das administracións públicas (% do PIB)"
/>

<DataTable data={contingentes_ult} rows=all>
    <Column id=partida title="Partida ({contingentes_ult[0]?.anio})" />
    <Column id=total_hab title="€ por residente" fmt='#,##0' />
    <Column id=total_pib title="% do PIB" fmt='0.00' />
    <Column id=total_mmeur title="Total (miles de millóns de €)" fmt='#,##0.0' />
    <Column id=central_mmeur title="Administración central" fmt='#,##0.0' />
    <Column id=ccaa_mmeur title="Comunidades" fmt='#,##0.0' />
    <Column id=local_mmeur title="Corporacións locais" fmt='#,##0.0' />
</DataTable>

Os préstamos dubidosos non son un pasivo: son préstamos concedidos polas administracións que probablemente non se devolverán enteiros, así que restan valor aos seus activos. Non entran na suma.

<BarChart
    data={garantias_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Garantías concedidas polas administracións públicas en {garantias_paises[0]?.anio} (% do PIB)"
/>

## As pensións xa prometidas

As pensións públicas non se pagan cun fondo aforrado, senón coas cotizacións de cada ano. Aínda así, cada ano traballado dá dereito a unha pensión futura. Eurostat calcula cada tres anos canto valen hoxe todas as pensións **xa xeradas** ata esa data, de pensionistas e de cotizantes, coas regras vixentes. En {pensiones_puesto[0]?.anio} os dereitos da Seguridade Social e das clases pasivas sumaban o {formatNumber(pensiones_puesto[0]?.es, 0)} % do PIB; España era o país número {pensiones_puesto[0]?.puesto} de {pensiones_puesto[0]?.paises} da UE con dato.

**Non é débeda**: non se pode esixir nin vender, e as leis poden cambiar as pensións futuras (fixérono as reformas de 2011, 2013 e 2021). O cálculo depende moito das hipóteses (taxa de desconto, esperanza de vida, revalorización das pensións), que cambian entre edicións, así que as cifras de anos distintos compáranse con cautela.

<BarChart
    data={pensiones_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Otros países de la UE': '#94a3b8'}}
    title="Dereitos de pensión públicos xa devengados en {pensiones_puesto[0]?.anio} (% do PIB)"
/>

<BarChart
    data={pensiones_es}
    x=anio
    y=valor_eur_hab_real
    series=esquema
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#1d4ed8', '#0f766e']}
    title="Dereitos de pensión xa devengados en España, € por residente (euros de {base[0]?.anio_base})"
/>

## A hucha das pensións

O Fondo de Reserva da Seguridade Social recibiu a súa primeira dotación en 2000, cos superávits do sistema. Chegou ao seu máximo en {fondo_hitos[0]?.max_anio}: {formatNumber(fondo_hitos[0]?.max_hab, 0)} € por residente en euros de {base[0]?.anio_base}, o {formatNumber(fondo_hitos[0]?.max_pib, 1)} % do PIB. Entre 2012 e 2019 usouse para pagar pensións e baixou a {formatNumber(fondo_hitos[0]?.min_meur, 0)} millóns de euros en {fondo_hitos[0]?.min_anio}. Desde 2023 recibe a cotización do Mecanismo de Equidade Interxeracional e a finais de {fondo_hitos[0]?.ult_anio} tiña {formatNumber(fondo_hitos[0]?.ult_meur, 0)} millóns de euros: {formatNumber(fondo_hitos[0]?.ult_hab, 0)} € por residente e o {formatNumber(fondo_hitos[0]?.ult_pib, 2)} % do PIB. O fondo inviste sobre todo en débeda pública española, así que no balance consolidado das administracións case non suma: é diñeiro que o Estado se debe a si mesmo. Máis sobre o sistema en [Pensións](/gl/cuentas-publicas/pensiones).

<BarChart
    data={fondo}
    x=anio
    y=saldo_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#0f766e']}
    title="Fondo de Reserva da Seguridade Social a 31 de decembro, € por residente (euros de {base[0]?.anio_base})"
/>

<p class="text-xs text-gray-500"><em>Aviso: cifras copiadas a man do informe en PDF da Seguridade Social.</em></p>

---

**Fontes e notas.** [Eurostat, balance financeiro dos sectores, nasa_10_f_bs](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_f_bs/default/table) (administracións públicas S13, consolidado; para España elabórao o Banco de España nas [Contas Financeiras da Economía Española](https://www.bde.es/wbe/es/estadisticas/temas-estadisticos/cuentas-financieras/)); [Eurostat, stock de capital por sector e activo, nama_10_nfa_bs](https://ec.europa.eu/eurostat/databrowser/view/nama_10_nfa_bs/default/table); [Eurostat, contas das administracións públicas, gov_10a_main](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_main/default/table); pasivos continxentes de Eurostat: [garantías, gov_cl_guar](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_guar/default/table), [pasivos de entidades públicas fóra das AAPP, gov_cl_liab](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_liab/default/table), [colaboracións público-privadas fóra de balance, gov_cl_ppp](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_ppp/default/table) e [préstamos dubidosos, gov_cl_npl](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_npl/default/table); [Eurostat, dereitos de pensión devengados, nasa_10_pens1](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_pens1/default/table) (táboa complementaria 29); [Eurostat, PIB, nama_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10_gdp/default/table); [Seguridade Social, informe ás Cortes Xerais sobre o Fondo de Reserva de 2025](https://www.seg-social.es/descarga/es/15072026) (cifras copiadas a man do informe en PDF). Euros constantes co IPC do INE para España e o IPCH de Eurostat para os demais países; por residente coa poboación media de Eurostat. Licenza de Eurostat: CC BY 4.0.

**Elaboración propia** (método en [docs/elaboracion-propia/balance.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/balance.md)): o patrimonio neto co capital fixo (patrimonio financeiro neto máis capital fixo neto), os pasivos continxentes sumados (avais menos avais a empresas públicas, máis pasivos de empresas públicas, máis colaboracións público-privadas fóra de balance), o patrimonio neto ampliado (patrimonio financeiro neto menos eses pasivos continxentes), o gasto corrente aproximado (gasto total menos investimento e transferencias de capital), o investimento neto (investimento menos consumo de capital fixo) e o seu acumulado desde 2008. Os pasivos de empresas públicas van sen consolidar (poden incluír débedas coas propias administracións) e os dereitos de pensión non se suman a ningún saldo.
