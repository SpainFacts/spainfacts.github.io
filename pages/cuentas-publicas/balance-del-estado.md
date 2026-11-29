---
title: El balance de España
description: "El balance del sector público español como el de una empresa: activos y pasivos financieros, patrimonio neto, edificios e infraestructuras, inversión neta, avales y pasivos fuera de la deuda, pensiones ya devengadas y Fondo de Reserva, por residente y frente a la UE."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# 🧾 El balance de España: lo que el sector público tiene y lo que debe

Las cuentas de todas las administraciones públicas juntas (Estado, comunidades autónomas, ayuntamientos y Seguridad Social) presentadas como las de una empresa: qué tienen (dinero, préstamos concedidos, acciones de empresas, edificios, carreteras), qué deben, cuánto invierten frente a lo que se desgasta, qué compromisos no aparecen en la deuda y cuánto valen las pensiones ya prometidas. Las cifras van **por residente** y **descontada la inflación**, en euros de {base[0]?.anio_base}, con su peso en el PIB y la comparación con la UE.

<Grid cols=4>
    <KpiCard
        title="Patrimonio financiero neto por residente"
        value={serie_pfn.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_pfn.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_pfn.slice(-1)[0]?.anio} · activos financieros menos pasivos · {formatNumber(serie_pfn.slice(-1)[0]?.valor_pct_pib, 1)} % del PIB"
        direction="positive-up"
        source="Eurostat / Banco de España"
        sparklineData={serie_pfn.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Edificios, infraestructuras y equipo por residente"
        value={serie_cap.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_cap.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_cap.slice(-1)[0]?.anio} · capital fijo neto, sin terrenos · {formatNumber(serie_cap.slice(-1)[0]?.valor_pct_pib, 1)} % del PIB"
        direction="positive-up"
        source="Eurostat"
        sparklineData={serie_cap.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Patrimonio neto ampliado por residente"
        value={serie_ampl.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_ampl.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_ampl.slice(-1)[0]?.anio} · descontados avales y pasivos de empresas públicas · elaboración propia"
        direction="positive-up"
        source="Elaboración propia con datos de Eurostat"
        sparklineData={serie_ampl.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Pensiones ya devengadas por residente"
        value={serie_pens.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_pens.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_pens.slice(-1)[0]?.anio} · Seguridad Social y clases pasivas · {formatNumber(serie_pens.slice(-1)[0]?.valor_pct_pib, 0)} % del PIB · no es deuda"
        source="Eurostat (tabla 29 de pensiones)"
    />
</Grid>

## Cada residente: lo que tienen y lo que deben las administraciones

En {fin_hitos[1]?.anio} las administraciones públicas tenían activos financieros por {formatNumber(fin_hitos[1]?.act, 0)} € por residente y pasivos por {formatNumber(fin_hitos[1]?.pas, 0)} €. La diferencia, el **patrimonio financiero neto**, era de {formatNumber(fin_hitos[1]?.pfn, 0)} € por residente ({formatNumber(fin_hitos[1]?.pfn_pib, 1)} % del PIB). En 2007, antes de la crisis financiera, era de {formatNumber(fin_hitos[0]?.pfn, 0)} € ({formatNumber(fin_hitos[0]?.pfn_pib, 1)} % del PIB).

La tabla junta en un solo balance datos oficiales y sumas propias. Las sumas propias se explican más abajo; los derechos de pensión se enseñan aparte porque no son deuda.

<DataTable data={tabla_resumen} rows=all>
    <Column id=concepto title="Concepto (año {tabla_resumen[0]?.anio})" />
    <Column id=origen title="Origen" />
    <Column id=valor_eur_hab_real title="€ por residente (euros de {base[0]?.anio_base})" fmt='#,##0' />
    <Column id=valor_pct_pib title="% del PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Miles de millones de € corrientes" fmt='#,##0.0' />
</DataTable>

<LineChart
    data={lados}
    x=anio
    y=valor_eur_hab_real
    series=concepto
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente, euros de {base[0]?.anio_base}"
    seriesColors={{'Activos financieros': '#0f766e', 'Pasivos financieros': '#b91c1c', 'Patrimonio financiero neto': '#1d4ed8'}}
    title="Activos y pasivos financieros de las administraciones públicas por residente"
/>

Los pasivos de este balance no son la [deuda pública](/cuentas-publicas/deuda) oficial (la del Protocolo de Déficit Excesivo): aquí los bonos van a precio de mercado y se suman otras cuentas pendientes de pago, como las facturas a proveedores. Todo está **consolidado**: no cuenta lo que unas administraciones se deben entre ellas, ni la deuda pública que tiene en cartera la propia Seguridad Social.

## ¿Qué tienen y qué deben?

<BarChart
    data={activos_inst}
    x=anio
    y=valor_eur_hab_real
    series=instrumento
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#f59e0b', '#a855f7', '#64748b', '#94a3b8']}
    title="Activos financieros por tipo, € por residente (euros de {base[0]?.anio_base})"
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
    title="Pasivos financieros por tipo, € por residente (euros de {base[0]?.anio_base})"
/>

Detalle del último año. Las acciones y participaciones incluyen las empresas públicas y las aportaciones de capital a organismos internacionales; las otras cuentas pendientes de cobro son en buena parte impuestos y cotizaciones devengados y aún no cobrados.

<DataTable data={activos_detalle} rows=all groupBy=lado>
    <Column id=lado title="Lado" />
    <Column id=instrumento title="Instrumento ({activos_detalle[0]?.anio})" />
    <Column id=valor_eur_hab_real title="€ por residente" fmt='#,##0' />
    <Column id=valor_pct_pib title="% del PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Miles de millones de €" fmt='#,##0.0' />
</DataTable>

### La deuda con los proveedores

Los créditos comerciales del pasivo son, sobre todo, facturas pendientes de pago a proveedores. Llegaron al {formatNumber(comercial_hitos[0]?.max_pib, 1)} % del PIB en {comercial_hitos[0]?.max_anio}, antes de los planes de pago a proveedores, y en {comercial_hitos[0]?.ult_anio} eran el {formatNumber(comercial_hitos[0]?.ult_pib, 1)} % ({formatNumber(comercial_hitos[0]?.ult_hab, 0)} € por residente).

<LineChart
    data={comercial}
    x=anio
    y=valor_pct_pib
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    colorPalette={['#b91c1c']}
    title="Créditos comerciales pendientes de pago de las administraciones públicas (% del PIB)"
/>

## España frente a la UE

En {pfn_puesto[0]?.anio} el patrimonio financiero neto de las administraciones españolas era del {formatNumber(pfn_puesto[0]?.es, 1)} % del PIB, frente al {formatNumber(pfn_puesto[0]?.ue, 1)} % de la UE-27. Ordenados de menor a mayor, España es el puesto {pfn_puesto[0]?.puesto} de {pfn_puesto[0]?.paises} países de la UE con dato. Los países con patrimonio positivo (Finlandia, Luxemburgo, Suecia...) tienen fondos de pensiones públicos o grandes participaciones en empresas.

<BarChart
    data={pfn_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Patrimonio financiero neto de las administraciones públicas en {pfn_puesto[0]?.anio} (% del PIB)"
/>

<LineChart
    data={pfn_comparada}
    x=anio
    y=valor_pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Alemania': '#64748b', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#a855f7'}}
    title="Patrimonio financiero neto de las administraciones públicas (% del PIB)"
/>

## Edificios, carreteras y equipos

Además de activos financieros, las administraciones tienen **activos no financieros**: colegios, hospitales y otros edificios, carreteras, vías y otras infraestructuras, equipos, armamento y programas informáticos. Su valor neto (lo que costaría reponerlos menos el desgaste acumulado) era de {formatNumber(serie_cap.slice(-1)[0]?.valor_eur_hab_real, 0)} € por residente en {serie_cap.slice(-1)[0]?.anio}, el {formatNumber(serie_cap.slice(-1)[0]?.valor_pct_pib, 1)} % del PIB. Eurostat no publica el valor de los terrenos de las administraciones españolas, así que el patrimonio no financiero real es mayor.

<BarChart
    data={capital_tipos}
    x=anio
    y=valor_eur_hab_real
    series=activo
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#f59e0b', '#64748b', '#0f766e', '#1d4ed8', '#a855f7', '#94a3b8']}
    title="Capital fijo neto de las administraciones públicas por tipo, € por residente (euros de {base[0]?.anio_base})"
/>

<DataTable data={capital_ult} rows=all>
    <Column id=activo title="Tipo de activo ({capital_ult[0]?.anio})" />
    <Column id=valor_eur_hab_real title="€ por residente" fmt='#,##0' />
    <Column id=valor_pct_pib title="% del PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Miles de millones de €" fmt='#,##0.0' />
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
    title="Capital fijo neto de las administraciones públicas en {capital_paises[0]?.anio} (% del PIB, países que lo publican)"
/>

## ¿Se repone el capital público?

Cada año las administraciones invierten (formación bruta de capital fijo) y cada año sus edificios, carreteras y equipos se desgastan (consumo de capital fijo). Si la inversión es menor que el desgaste, la **inversión neta** es negativa y el capital público mengua. En España fue negativa en {inversion_hitos[0]?.anios_negativos} de los años desde 2008, entre {inversion_hitos[0]?.primer_negativo} y {inversion_hitos[0]?.ultimo_negativo}. En {inversion_hitos[0]?.anio_ult} la inversión fue del {formatNumber(inversion_hitos[0]?.fbcf_ult, 1)} % del PIB y el desgaste del {formatNumber(inversion_hitos[0]?.ccf_ult, 1)} %.

<LineChart
    data={inversion_lineas}
    x=anio
    y=euros
    series=serie
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente, euros de {base[0]?.anio_base}"
    seriesColors={{'Inversión bruta': '#0f766e', 'Desgaste del capital': '#b91c1c'}}
    title="Inversión pública y desgaste del capital público por residente"
/>

<BarChart
    data={inversion_es}
    x=anio
    y=inversion_neta_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#1d4ed8']}
    title="Inversión neta de las administraciones públicas por residente (euros de {base[0]?.anio_base})"
/>

**Inversión neta acumulada desde 2008 (elaboración propia).** Sumando la inversión neta de cada año desde 2008 en euros constantes, en 2012 el capital público había crecido en {formatNumber(inversion_hitos[0]?.acum_2012, 0)} € por residente; los años de inversión neta negativa lo rebajaron hasta {formatNumber(inversion_hitos[0]?.acum_min, 0)} €, y en {inversion_hitos[0]?.anio_ult} el saldo acumulado es de {formatNumber(inversion_hitos[0]?.acum_ult, 0)} € por residente ({formatNumber(inversion_hitos[0]?.acum_ult_meur / 1000, 1)} miles de millones de euros de {base[0]?.anio_base}).

<LineChart
    data={inversion_es.filter(d => d.inversion_neta_acum_2008_eur_hab_real != null)}
    x=anio
    y=inversion_neta_acum_2008_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#0f766e']}
    title="Inversión neta pública acumulada desde 2008, € por residente (elaboración propia)"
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
    title="Inversión neta pública acumulada de 2008 a {inversion_paises[0]?.anio}, en % del PIB de {inversion_paises[0]?.anio} (elaboración propia)"
/>

## La cuenta de resultados

Lo que en una empresa sería la cuenta de pérdidas y ganancias: lo que ingresan las administraciones, lo que gastan en su funcionamiento y en prestaciones (gasto corriente), lo que les queda para invertir (**ahorro bruto**) y el saldo final. En 2007 el ahorro bruto fue del {formatNumber(ahorro_hitos[0]?.ahorro_2007, 1)} % del PIB y en {ahorro_hitos[0]?.anio_ult} del {formatNumber(ahorro_hitos[0]?.ahorro_ult, 1)} %. {#if ahorro_hitos[0]?.ultimo_positivo < ahorro_hitos[0]?.anio_ult}El último año con ahorro positivo fue {ahorro_hitos[0]?.ultimo_positivo}: desde {ahorro_hitos[0]?.desde_negativo} los ingresos corrientes no han cubierto el gasto corriente, y la diferencia y la inversión se han financiado con ingresos de capital (como los fondos europeos) y con deuda.{/if} El detalle está en [Ingresos](/cuentas-publicas/ingresos), [Gastos](/cuentas-publicas/gastos) y [Deuda](/cuentas-publicas/deuda).

<LineChart
    data={cuenta_es}
    x=anio
    y=valor_eur_hab_real
    series=partida
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente, euros de {base[0]?.anio_base}"
    seriesColors={{'Ingresos totales': '#0f766e', 'Gasto corriente (aprox.)': '#b91c1c', 'Ahorro bruto': '#1d4ed8', 'Inversión (formación bruta de capital fijo)': '#f59e0b', 'Saldo (superávit o déficit)': '#64748b'}}
    title="Ingresos, gasto corriente, ahorro, inversión y saldo por residente"
/>

<DataTable data={cuenta_ult} rows=all>
    <Column id=partida title="Partida ({cuenta_ult[0]?.anio})" />
    <Column id=origen title="Origen" />
    <Column id=valor_eur_hab_real title="€ por residente" fmt='#,##0' />
    <Column id=valor_pct_pib title="% del PIB" fmt='0.0' />
    <Column id=valor_mmeur title="Miles de millones de €" fmt='#,##0.0' />
</DataTable>

<LineChart
    data={ahorro_comparado}
    x=anio
    y=valor_pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Alemania': '#64748b', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#a855f7'}}
    title="Ahorro bruto de las administraciones públicas (% del PIB)"
/>

## Lo que no está en la deuda

Hay compromisos que no cuentan como deuda pública pero que pueden acabar pagando las administraciones: los **avales** que conceden (a empresas, bancos o pymes, como las líneas ICO de la pandemia), las deudas de las **empresas públicas** que no forman parte de las administraciones (ADIF Alta Velocidad, Renfe, Correos...) y las **colaboraciones público-privadas** que no figuran en su balance. La suma de avales, deudas de empresas públicas y colaboraciones fuera de balance, sin contar dos veces los avales a empresas públicas, llegó a su máximo en {cont_hitos[0]?.max_anio}, con el {formatNumber(cont_hitos[0]?.max_pib, 1)} % del PIB, y en {cont_hitos[0]?.ult_anio} era el {formatNumber(cont_hitos[0]?.ult_pib, 1)} % ({formatNumber(cont_hitos[0]?.ult_hab, 0)} € por residente). Es una suma propia y un tope: solo se pagarían si fallara el avalado o hubiera que rescatar a la empresa.

<LineChart
    data={contingentes_es}
    x=anio
    y=valor_pct_pib
    series=partida
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'Garantías concedidas (total)': '#b91c1c', 'Pasivos de empresas públicas (total)': '#1d4ed8', 'Colaboraciones público-privadas fuera de balance': '#f59e0b', 'Préstamos dudosos concedidos': '#64748b'}}
    title="Pasivos contingentes de las administraciones públicas (% del PIB)"
/>

<DataTable data={contingentes_ult} rows=all>
    <Column id=partida title="Partida ({contingentes_ult[0]?.anio})" />
    <Column id=total_hab title="€ por residente" fmt='#,##0' />
    <Column id=total_pib title="% del PIB" fmt='0.00' />
    <Column id=total_mmeur title="Total (miles de millones de €)" fmt='#,##0.0' />
    <Column id=central_mmeur title="Administración central" fmt='#,##0.0' />
    <Column id=ccaa_mmeur title="Comunidades" fmt='#,##0.0' />
    <Column id=local_mmeur title="Corporaciones locales" fmt='#,##0.0' />
</DataTable>

Los préstamos dudosos no son un pasivo: son préstamos concedidos por las administraciones que probablemente no se devolverán enteros, así que restan valor a sus activos. No entran en la suma.

<BarChart
    data={garantias_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Garantías concedidas por las administraciones públicas en {garantias_paises[0]?.anio} (% del PIB)"
/>

## Las pensiones ya prometidas

Las pensiones públicas no se pagan con un fondo ahorrado, sino con las cotizaciones de cada año. Aun así, cada año trabajado da derecho a una pensión futura. Eurostat calcula cada tres años cuánto valen hoy todas las pensiones **ya generadas** hasta esa fecha, de pensionistas y de cotizantes, con las reglas vigentes. En {pensiones_puesto[0]?.anio} los derechos de la Seguridad Social y de las clases pasivas sumaban el {formatNumber(pensiones_puesto[0]?.es, 0)} % del PIB; España era el país número {pensiones_puesto[0]?.puesto} de {pensiones_puesto[0]?.paises} de la UE con dato.

**No es deuda**: no se puede exigir ni vender, y las leyes pueden cambiar las pensiones futuras (lo hicieron las reformas de 2011, 2013 y 2021). El cálculo depende mucho de los supuestos (tasa de descuento, esperanza de vida, revalorización de las pensiones), que cambian entre ediciones, así que las cifras de años distintos se comparan con cautela.

<BarChart
    data={pensiones_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Otros países de la UE': '#94a3b8'}}
    title="Derechos de pensión públicos ya devengados en {pensiones_puesto[0]?.anio} (% del PIB)"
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
    title="Derechos de pensión ya devengados en España, € por residente (euros de {base[0]?.anio_base})"
/>

## La hucha de las pensiones

El Fondo de Reserva de la Seguridad Social recibió su primera dotación en 2000, con los superávits del sistema. Llegó a su máximo en {fondo_hitos[0]?.max_anio}: {formatNumber(fondo_hitos[0]?.max_hab, 0)} € por residente en euros de {base[0]?.anio_base}, el {formatNumber(fondo_hitos[0]?.max_pib, 1)} % del PIB. Entre 2012 y 2019 se usó para pagar pensiones y bajó a {formatNumber(fondo_hitos[0]?.min_meur, 0)} millones de euros en {fondo_hitos[0]?.min_anio}. Desde 2023 recibe la cotización del Mecanismo de Equidad Intergeneracional y a finales de {fondo_hitos[0]?.ult_anio} tenía {formatNumber(fondo_hitos[0]?.ult_meur, 0)} millones de euros: {formatNumber(fondo_hitos[0]?.ult_hab, 0)} € por residente y el {formatNumber(fondo_hitos[0]?.ult_pib, 2)} % del PIB. El fondo invierte sobre todo en deuda pública española, así que en el balance consolidado de las administraciones casi no suma: es dinero que el Estado se debe a sí mismo. Más sobre el sistema en [Pensiones](/cuentas-publicas/pensiones).

<BarChart
    data={fondo}
    x=anio
    y=saldo_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ por residente"
    colorPalette={['#0f766e']}
    title="Fondo de Reserva de la Seguridad Social a 31 de diciembre, € por residente (euros de {base[0]?.anio_base})"
/>

<p class="text-xs text-gray-500"><em>Aviso: cifras copiadas a mano del informe en PDF de la Seguridad Social.</em></p>

---

**Fuentes y notas.** [Eurostat, balance financiero de los sectores, nasa_10_f_bs](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_f_bs/default/table) (administraciones públicas S13, consolidado; para España lo elabora el Banco de España en las [Cuentas Financieras de la Economía Española](https://www.bde.es/wbe/es/estadisticas/temas-estadisticos/cuentas-financieras/)); [Eurostat, stock de capital por sector y activo, nama_10_nfa_bs](https://ec.europa.eu/eurostat/databrowser/view/nama_10_nfa_bs/default/table); [Eurostat, cuentas de las administraciones públicas, gov_10a_main](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_main/default/table); pasivos contingentes de Eurostat: [garantías, gov_cl_guar](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_guar/default/table), [pasivos de entidades públicas fuera de las AAPP, gov_cl_liab](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_liab/default/table), [colaboraciones público-privadas fuera de balance, gov_cl_ppp](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_ppp/default/table) y [préstamos dudosos, gov_cl_npl](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_npl/default/table); [Eurostat, derechos de pensión devengados, nasa_10_pens1](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_pens1/default/table) (tabla complementaria 29); [Eurostat, PIB, nama_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10_gdp/default/table); [Seguridad Social, informe a las Cortes Generales sobre el Fondo de Reserva de 2025](https://www.seg-social.es/descarga/es/15072026) (cifras copiadas a mano del informe en PDF). Euros constantes con el IPC del INE para España y el IPCA de Eurostat para los demás países; por residente con la población media de Eurostat. Licencia de Eurostat: CC BY 4.0.

**Elaboración propia** (método en [docs/elaboracion-propia/balance.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/balance.md)): el patrimonio neto con el capital fijo (patrimonio financiero neto más capital fijo neto), los pasivos contingentes sumados (avales menos avales a empresas públicas, más pasivos de empresas públicas, más colaboraciones público-privadas fuera de balance), el patrimonio neto ampliado (patrimonio financiero neto menos esos pasivos contingentes), el gasto corriente aproximado (gasto total menos inversión y transferencias de capital), la inversión neta (inversión menos consumo de capital fijo) y su acumulado desde 2008. Los pasivos de empresas públicas van sin consolidar (pueden incluir deudas con las propias administraciones) y los derechos de pensión no se suman a ningún saldo.
