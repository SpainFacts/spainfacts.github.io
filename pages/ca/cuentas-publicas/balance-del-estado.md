---
title: El balanç d'Espanya
description: "El balanç del sector públic espanyol com el d'una empresa: actius i passius financers, patrimoni net, edificis i infraestructures, inversió neta, avals i passius fora del deute, pensions ja meritades i Fons de Reserva, per resident i davant la UE."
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

# 🧾 El balanç d'Espanya: el que el sector públic té i el que deu

Els comptes de totes les administracions públiques juntes (Estat, comunitats autònomes, ajuntaments i Seguretat Social) presentats com els d'una empresa: què tenen (diners, préstecs concedits, accions d'empreses, edificis, carreteres), què deuen, quant inverteixen davant del que es desgasta, quins compromisos no apareixen al deute i quant valen les pensions ja promeses. Les xifres van **per resident** i **descomptada la inflació**, en euros de {base[0]?.anio_base}, amb el seu pes en el PIB i la comparació amb la UE.

<Grid cols=4>
    <KpiCard
        title="Patrimoni financer net per resident"
        value={serie_pfn.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_pfn.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_pfn.slice(-1)[0]?.anio} · actius financers menys passius · {formatNumber(serie_pfn.slice(-1)[0]?.valor_pct_pib, 1)} % del PIB"
        direction="positive-up"
        source="Eurostat / Banco de España"
        sparklineData={serie_pfn.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Edificis, infraestructures i equipament per resident"
        value={serie_cap.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_cap.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_cap.slice(-1)[0]?.anio} · capital fix net, sense terrenys · {formatNumber(serie_cap.slice(-1)[0]?.valor_pct_pib, 1)} % del PIB"
        direction="positive-up"
        source="Eurostat"
        sparklineData={serie_cap.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Patrimoni net ampliat per resident"
        value={serie_ampl.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_ampl.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_ampl.slice(-1)[0]?.anio} · descomptats avals i passius d'empreses públiques · elaboració pròpia"
        direction="positive-up"
        source="Elaboració pròpia amb dades d'Eurostat"
        sparklineData={serie_ampl.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Pensions ja meritades per resident"
        value={serie_pens.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_pens.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_pens.slice(-1)[0]?.anio} · Seguretat Social i classes passives · {formatNumber(serie_pens.slice(-1)[0]?.valor_pct_pib, 0)} % del PIB · no és deute"
        source="Eurostat (taula 29 de pensions)"
    />
</Grid>

## Cada resident: el que tenen i el que deuen les administracions

El {fin_hitos[1]?.anio} les administracions públiques tenien actius financers per {formatNumber(fin_hitos[1]?.act, 0)} € per resident i passius per {formatNumber(fin_hitos[1]?.pas, 0)} €. La diferència, el **patrimoni financer net**, era de {formatNumber(fin_hitos[1]?.pfn, 0)} € per resident ({formatNumber(fin_hitos[1]?.pfn_pib, 1)} % del PIB). El 2007, abans de la crisi financera, era de {formatNumber(fin_hitos[0]?.pfn, 0)} € ({formatNumber(fin_hitos[0]?.pfn_pib, 1)} % del PIB).

La taula ajunta en un sol balanç dades oficials i sumes pròpies. Les sumes pròpies s'expliquen més avall; els drets de pensió es mostren a part perquè no són deute. Els noms dels conceptes vénen de la base de dades en castellà.

<DataTable data={tabla_resumen} rows=all>
    <Column id=concepto title="Concepte (any {tabla_resumen[0]?.anio})" />
    <Column id=origen title="Origen" />
    <Column id=valor_eur_hab_real title="€ per resident (euros de {base[0]?.anio_base})" fmt='#,##0' />
    <Column id=valor_pct_pib title="% del PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Milers de milions d'€ corrents" fmt='#,##0.0' />
</DataTable>

<LineChart
    data={lados}
    x=anio
    y=valor_eur_hab_real
    series=concepto
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident, euros de {base[0]?.anio_base}"
    seriesColors={{'Activos financieros': '#0f766e', 'Pasivos financieros': '#b91c1c', 'Patrimonio financiero neto': '#1d4ed8'}}
    title="Actius i passius financers de les administracions públiques per resident"
/>

Els passius d'aquest balanç no són el [deute públic](/ca/cuentas-publicas/deuda) oficial (el del Protocol de Dèficit Excessiu): aquí els bons van a preu de mercat i s'hi sumen altres comptes pendents de pagament, com les factures a proveïdors. Tot està **consolidat**: no compta el que unes administracions es deuen entre elles, ni el deute públic que té en cartera la mateixa Seguretat Social.

## Què tenen i què deuen?

<BarChart
    data={activos_inst}
    x=anio
    y=valor_eur_hab_real
    series=instrumento
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#f59e0b', '#a855f7', '#64748b', '#94a3b8']}
    title="Actius financers per tipus, € per resident (euros de {base[0]?.anio_base})"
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
    title="Passius financers per tipus, € per resident (euros de {base[0]?.anio_base})"
/>

Detall de l'últim any. Les accions i participacions inclouen les empreses públiques i les aportacions de capital a organismes internacionals; els altres comptes pendents de cobrament són en bona part impostos i cotitzacions meritats i encara no cobrats.

<DataTable data={activos_detalle} rows=all groupBy=lado>
    <Column id=lado title="Costat" />
    <Column id=instrumento title="Instrument ({activos_detalle[0]?.anio})" />
    <Column id=valor_eur_hab_real title="€ per resident" fmt='#,##0' />
    <Column id=valor_pct_pib title="% del PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Milers de milions d'€" fmt='#,##0.0' />
</DataTable>

### El deute amb els proveïdors

Els crèdits comercials del passiu són, sobretot, factures pendents de pagament a proveïdors. Van arribar al {formatNumber(comercial_hitos[0]?.max_pib, 1)} % del PIB el {comercial_hitos[0]?.max_anio}, abans dels plans de pagament a proveïdors, i el {comercial_hitos[0]?.ult_anio} eren el {formatNumber(comercial_hitos[0]?.ult_pib, 1)} % ({formatNumber(comercial_hitos[0]?.ult_hab, 0)} € per resident).

<LineChart
    data={comercial}
    x=anio
    y=valor_pct_pib
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    colorPalette={['#b91c1c']}
    title="Crèdits comercials pendents de pagament de les administracions públiques (% del PIB)"
/>

## Espanya davant la UE

El {pfn_puesto[0]?.anio} el patrimoni financer net de les administracions espanyoles era del {formatNumber(pfn_puesto[0]?.es, 1)} % del PIB, davant del {formatNumber(pfn_puesto[0]?.ue, 1)} % de la UE-27. Ordenats de menor a major, Espanya és el lloc {pfn_puesto[0]?.puesto} de {pfn_puesto[0]?.paises} països de la UE amb dada. Els països amb patrimoni positiu (Finlàndia, Luxemburg, Suècia...) tenen fons de pensions públics o grans participacions en empreses.

<BarChart
    data={pfn_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Patrimoni financer net de les administracions públiques el {pfn_puesto[0]?.anio} (% del PIB)"
/>

<LineChart
    data={pfn_comparada}
    x=anio
    y=valor_pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Alemania': '#64748b', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#a855f7'}}
    title="Patrimoni financer net de les administracions públiques (% del PIB)"
/>

## Edificis, carreteres i equips

A més d'actius financers, les administracions tenen **actius no financers**: escoles, hospitals i altres edificis, carreteres, vies i altres infraestructures, equips, armament i programes informàtics. El seu valor net (el que costaria reposar-los menys el desgast acumulat) era de {formatNumber(serie_cap.slice(-1)[0]?.valor_eur_hab_real, 0)} € per resident el {serie_cap.slice(-1)[0]?.anio}, el {formatNumber(serie_cap.slice(-1)[0]?.valor_pct_pib, 1)} % del PIB. Eurostat no publica el valor dels terrenys de les administracions espanyoles, així que el patrimoni no financer real és més gran.

<BarChart
    data={capital_tipos}
    x=anio
    y=valor_eur_hab_real
    series=activo
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#f59e0b', '#64748b', '#0f766e', '#1d4ed8', '#a855f7', '#94a3b8']}
    title="Capital fix net de les administracions públiques per tipus, € per resident (euros de {base[0]?.anio_base})"
/>

<DataTable data={capital_ult} rows=all>
    <Column id=activo title="Tipus d'actiu ({capital_ult[0]?.anio})" />
    <Column id=valor_eur_hab_real title="€ per resident" fmt='#,##0' />
    <Column id=valor_pct_pib title="% del PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Milers de milions d'€" fmt='#,##0.0' />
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
    title="Capital fix net de les administracions públiques el {capital_paises[0]?.anio} (% del PIB, països que el publiquen)"
/>

## Es reposa el capital públic?

Cada any les administracions inverteixen (formació bruta de capital fix) i cada any els seus edificis, carreteres i equips es desgasten (consum de capital fix). Si la inversió és menor que el desgast, la **inversió neta** és negativa i el capital públic minva. A Espanya va ser negativa en {inversion_hitos[0]?.anios_negativos} dels anys des del 2008, entre el {inversion_hitos[0]?.primer_negativo} i el {inversion_hitos[0]?.ultimo_negativo}. El {inversion_hitos[0]?.anio_ult} la inversió va ser del {formatNumber(inversion_hitos[0]?.fbcf_ult, 1)} % del PIB i el desgast del {formatNumber(inversion_hitos[0]?.ccf_ult, 1)} %.

<LineChart
    data={inversion_lineas}
    x=anio
    y=euros
    series=serie
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident, euros de {base[0]?.anio_base}"
    seriesColors={{'Inversión bruta': '#0f766e', 'Desgaste del capital': '#b91c1c'}}
    title="Inversió pública i desgast del capital públic per resident"
/>

<BarChart
    data={inversion_es}
    x=anio
    y=inversion_neta_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#1d4ed8']}
    title="Inversió neta de les administracions públiques per resident (euros de {base[0]?.anio_base})"
/>

**Inversió neta acumulada des del 2008 (elaboració pròpia).** Sumant la inversió neta de cada any des del 2008 en euros constants, el 2012 el capital públic havia crescut en {formatNumber(inversion_hitos[0]?.acum_2012, 0)} € per resident; els anys d'inversió neta negativa el van rebaixar fins a {formatNumber(inversion_hitos[0]?.acum_min, 0)} €, i el {inversion_hitos[0]?.anio_ult} el saldo acumulat és de {formatNumber(inversion_hitos[0]?.acum_ult, 0)} € per resident ({formatNumber(inversion_hitos[0]?.acum_ult_meur / 1000, 1)} milers de milions d'euros de {base[0]?.anio_base}).

<LineChart
    data={inversion_es.filter(d => d.inversion_neta_acum_2008_eur_hab_real != null)}
    x=anio
    y=inversion_neta_acum_2008_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#0f766e']}
    title="Inversió neta pública acumulada des del 2008, € per resident (elaboració pròpia)"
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
    title="Inversió neta pública acumulada del 2008 al {inversion_paises[0]?.anio}, en % del PIB del {inversion_paises[0]?.anio} (elaboració pròpia)"
/>

## El compte de resultats

El que en una empresa seria el compte de pèrdues i guanys: el que ingressen les administracions, el que gasten en el seu funcionament i en prestacions (despesa corrent), el que els queda per invertir (**estalvi brut**) i el saldo final. El 2007 l'estalvi brut va ser del {formatNumber(ahorro_hitos[0]?.ahorro_2007, 1)} % del PIB i el {ahorro_hitos[0]?.anio_ult} del {formatNumber(ahorro_hitos[0]?.ahorro_ult, 1)} %. {#if ahorro_hitos[0]?.ultimo_positivo < ahorro_hitos[0]?.anio_ult}L'últim any amb estalvi positiu va ser el {ahorro_hitos[0]?.ultimo_positivo}: des del {ahorro_hitos[0]?.desde_negativo} els ingressos corrents no han cobert la despesa corrent, i la diferència i la inversió s'han finançat amb ingressos de capital (com els fons europeus) i amb deute.{/if} El detall és a [Ingressos](/ca/cuentas-publicas/ingresos), [Despeses](/ca/cuentas-publicas/gastos) i [Deute](/ca/cuentas-publicas/deuda).

<LineChart
    data={cuenta_es}
    x=anio
    y=valor_eur_hab_real
    series=partida
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident, euros de {base[0]?.anio_base}"
    seriesColors={{'Ingresos totales': '#0f766e', 'Gasto corriente (aprox.)': '#b91c1c', 'Ahorro bruto': '#1d4ed8', 'Inversión (formación bruta de capital fijo)': '#f59e0b', 'Saldo (superávit o déficit)': '#64748b'}}
    title="Ingressos, despesa corrent, estalvi, inversió i saldo per resident"
/>

<DataTable data={cuenta_ult} rows=all>
    <Column id=partida title="Partida ({cuenta_ult[0]?.anio})" />
    <Column id=origen title="Origen" />
    <Column id=valor_eur_hab_real title="€ per resident" fmt='#,##0' />
    <Column id=valor_pct_pib title="% del PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Milers de milions d'€" fmt='#,##0.0' />
</DataTable>

<LineChart
    data={ahorro_comparado}
    x=anio
    y=valor_pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Alemania': '#64748b', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#a855f7'}}
    title="Estalvi brut de les administracions públiques (% del PIB)"
/>

## El que no és al deute

Hi ha compromisos que no compten com a deute públic però que poden acabar pagant les administracions: els **avals** que concedeixen (a empreses, bancs o pimes, com les línies ICO de la pandèmia), els deutes de les **empreses públiques** que no formen part de les administracions (ADIF Alta Velocidad, Renfe, Correos...) i les **col·laboracions publicoprivades** que no figuren al seu balanç. La suma d'avals, deutes d'empreses públiques i col·laboracions fora de balanç, sense comptar dues vegades els avals a empreses públiques, va arribar al màxim el {cont_hitos[0]?.max_anio}, amb el {formatNumber(cont_hitos[0]?.max_pib, 1)} % del PIB, i el {cont_hitos[0]?.ult_anio} era el {formatNumber(cont_hitos[0]?.ult_pib, 1)} % ({formatNumber(cont_hitos[0]?.ult_hab, 0)} € per resident). És una suma pròpia i un sostre: només es pagaria si fallés l'avalat o calgués rescatar l'empresa.

<LineChart
    data={contingentes_es}
    x=anio
    y=valor_pct_pib
    series=partida
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'Garantías concedidas (total)': '#b91c1c', 'Pasivos de empresas públicas (total)': '#1d4ed8', 'Colaboraciones público-privadas fuera de balance': '#f59e0b', 'Préstamos dudosos concedidos': '#64748b'}}
    title="Passius contingents de les administracions públiques (% del PIB)"
/>

<DataTable data={contingentes_ult} rows=all>
    <Column id=partida title="Partida ({contingentes_ult[0]?.anio})" />
    <Column id=total_hab title="€ per resident" fmt='#,##0' />
    <Column id=total_pib title="% del PIB" fmt='0.00' />
    <Column id=total_mmeur title="Total (milers de milions d'€)" fmt='#,##0.0' />
    <Column id=central_mmeur title="Administració central" fmt='#,##0.0' />
    <Column id=ccaa_mmeur title="Comunitats" fmt='#,##0.0' />
    <Column id=local_mmeur title="Corporacions locals" fmt='#,##0.0' />
</DataTable>

Els préstecs dubtosos no són un passiu: són préstecs concedits per les administracions que probablement no es retornaran sencers, així que resten valor als seus actius. No entren a la suma.

<BarChart
    data={garantias_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Garanties concedides per les administracions públiques el {garantias_paises[0]?.anio} (% del PIB)"
/>

## Les pensions ja promeses

Les pensions públiques no es paguen amb un fons estalviat, sinó amb les cotitzacions de cada any. Tot i així, cada any treballat dona dret a una pensió futura. Eurostat calcula cada tres anys quant valen avui totes les pensions **ja generades** fins a aquella data, de pensionistes i de cotitzants, amb les regles vigents. El {pensiones_puesto[0]?.anio} els drets de la Seguretat Social i de les classes passives sumaven el {formatNumber(pensiones_puesto[0]?.es, 0)} % del PIB; Espanya era el país número {pensiones_puesto[0]?.puesto} de {pensiones_puesto[0]?.paises} de la UE amb dada.

**No és deute**: no es pot exigir ni vendre, i les lleis poden canviar les pensions futures (ho van fer les reformes del 2011, el 2013 i el 2021). El càlcul depèn molt de les hipòtesis (taxa de descompte, esperança de vida, revaloració de les pensions), que canvien entre edicions, així que les xifres d'anys diferents es comparen amb cautela.

<BarChart
    data={pensiones_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Otros países de la UE': '#94a3b8'}}
    title="Drets de pensió públics ja meritats el {pensiones_puesto[0]?.anio} (% del PIB)"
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
    title="Drets de pensió ja meritats a Espanya, € per resident (euros de {base[0]?.anio_base})"
/>

## La guardiola de les pensions

El Fons de Reserva de la Seguretat Social va rebre la primera dotació el 2000, amb els superàvits del sistema. Va arribar al màxim el {fondo_hitos[0]?.max_anio}: {formatNumber(fondo_hitos[0]?.max_hab, 0)} € per resident en euros de {base[0]?.anio_base}, el {formatNumber(fondo_hitos[0]?.max_pib, 1)} % del PIB. Entre el 2012 i el 2019 es va fer servir per pagar pensions i va baixar a {formatNumber(fondo_hitos[0]?.min_meur, 0)} milions d'euros el {fondo_hitos[0]?.min_anio}. Des del 2023 rep la cotització del Mecanisme d'Equitat Intergeneracional i a finals del {fondo_hitos[0]?.ult_anio} tenia {formatNumber(fondo_hitos[0]?.ult_meur, 0)} milions d'euros: {formatNumber(fondo_hitos[0]?.ult_hab, 0)} € per resident i el {formatNumber(fondo_hitos[0]?.ult_pib, 2)} % del PIB. El fons inverteix sobretot en deute públic espanyol, així que en el balanç consolidat de les administracions gairebé no suma: són diners que l'Estat es deu a si mateix. Més sobre el sistema a [Pensions](/ca/cuentas-publicas/pensiones).

<BarChart
    data={fondo}
    x=anio
    y=saldo_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ per resident"
    colorPalette={['#0f766e']}
    title="Fons de Reserva de la Seguretat Social a 31 de desembre, € per resident (euros de {base[0]?.anio_base})"
/>

<p class="text-xs text-gray-500"><em>Avís: xifres copiades a mà de l'informe en PDF de la Seguretat Social.</em></p>

---

**Fonts i notes.** [Eurostat, balanç financer dels sectors, nasa_10_f_bs](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_f_bs/default/table) (administracions públiques S13, consolidat; per a Espanya l'elabora el Banco de España als [Comptes Financers de l'Economia Espanyola](https://www.bde.es/wbe/es/estadisticas/temas-estadisticos/cuentas-financieras/)); [Eurostat, estoc de capital per sector i actiu, nama_10_nfa_bs](https://ec.europa.eu/eurostat/databrowser/view/nama_10_nfa_bs/default/table); [Eurostat, comptes de les administracions públiques, gov_10a_main](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_main/default/table); passius contingents d'Eurostat: [garanties, gov_cl_guar](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_guar/default/table), [passius d'entitats públiques fora de les AAPP, gov_cl_liab](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_liab/default/table), [col·laboracions publicoprivades fora de balanç, gov_cl_ppp](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_ppp/default/table) i [préstecs dubtosos, gov_cl_npl](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_npl/default/table); [Eurostat, drets de pensió meritats, nasa_10_pens1](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_pens1/default/table) (taula complementària 29); [Eurostat, PIB, nama_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10_gdp/default/table); [Seguretat Social, informe a les Corts Generals sobre el Fons de Reserva del 2025](https://www.seg-social.es/descarga/es/15072026) (xifres copiades a mà de l'informe en PDF). Euros constants amb l'IPC de l'INE per a Espanya i l'IPCH d'Eurostat per als altres països; per resident amb la població mitjana d'Eurostat. Llicència d'Eurostat: CC BY 4.0.

**Elaboració pròpia** (mètode a [docs/elaboracion-propia/balance.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/balance.md)): el patrimoni net amb el capital fix (patrimoni financer net més capital fix net), els passius contingents sumats (avals menys avals a empreses públiques, més passius d'empreses públiques, més col·laboracions publicoprivades fora de balanç), el patrimoni net ampliat (patrimoni financer net menys aquests passius contingents), la despesa corrent aproximada (despesa total menys inversió i transferències de capital), la inversió neta (inversió menys consum de capital fix) i el seu acumulat des del 2008. Els passius d'empreses públiques van sense consolidar (poden incloure deutes amb les mateixes administracions) i els drets de pensió no se sumen a cap saldo.
