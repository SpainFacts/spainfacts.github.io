---
title: Espainiaren balantzea
description: "Espainiako sektore publikoaren balantzea enpresa batena bezala: aktibo eta pasibo finantzarioak, ondare garbia, eraikinak eta azpiegiturak, inbertsio garbia, abalak eta zorretik kanpoko pasiboak, sortutako pentsioak eta Erreserba Funtsa, egoiliarreko eta EBrekin alderatuta."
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

# 🧾 Espainiaren balantzea: sektore publikoak zer duen eta zer zor duen

Administrazio publiko guztien kontuak batera (Estatua, autonomia-erkidegoak, udalak eta Gizarte Segurantza), enpresa batenak balira bezala aurkeztuta: zer duten (dirua, emandako maileguak, enpresen akzioak, eraikinak, errepideak), zer zor duten, zenbat inbertitzen duten higatzen denarekin alderatuta, zer konpromiso ez diren zorrean agertzen eta zenbat balio duten dagoeneko agindutako pentsioek. Zifrak **egoiliarreko** eta **inflazioa kenduta** daude, {base[0]?.anio_base}. urteko eurotan, BPGaren gaineko pisuarekin eta EBrekiko alderaketarekin.

<Grid cols=4>
    <KpiCard
        title="Ondare finantzario garbia egoiliarreko"
        value={serie_pfn.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_pfn.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_pfn.slice(-1)[0]?.anio} · aktibo finantzarioak ken pasiboak · BPGaren % {formatNumber(serie_pfn.slice(-1)[0]?.valor_pct_pib, 1)}"
        direction="positive-up"
        source="Eurostat / Banco de España"
        sparklineData={serie_pfn.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Eraikinak, azpiegiturak eta ekipamendua egoiliarreko"
        value={serie_cap.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_cap.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_cap.slice(-1)[0]?.anio} · kapital finko garbia, lurrik gabe · BPGaren % {formatNumber(serie_cap.slice(-1)[0]?.valor_pct_pib, 1)}"
        direction="positive-up"
        source="Eurostat"
        sparklineData={serie_cap.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Ondare garbi zabaldua egoiliarreko"
        value={serie_ampl.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_ampl.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_ampl.slice(-1)[0]?.anio} · abalak eta enpresa publikoen pasiboak kenduta · elaborazio propioa"
        direction="positive-up"
        source="Elaborazio propioa Eurostaten datuekin"
        sparklineData={serie_ampl.map(d => ({...d, y: d.valor_eur_hab_real}))}
    />
    <KpiCard
        title="Dagoeneko sortutako pentsioak egoiliarreko"
        value={serie_pens.slice(-1)[0]?.valor_eur_hab_real}
        formattedValue="{formatNumber(serie_pens.slice(-1)[0]?.valor_eur_hab_real, 0)} €"
        period="{serie_pens.slice(-1)[0]?.anio} · Gizarte Segurantza eta klase pasiboak · BPGaren % {formatNumber(serie_pens.slice(-1)[0]?.valor_pct_pib, 0)} · ez da zorra"
        source="Eurostat (pentsioen 29. taula)"
    />
</Grid>

## Egoiliar bakoitzeko: administrazioek zer duten eta zer zor duten

{fin_hitos[1]?.anio}. urtean administrazio publikoek {formatNumber(fin_hitos[1]?.act, 0)} €-ko aktibo finantzarioak zituzten egoiliarreko, eta {formatNumber(fin_hitos[1]?.pas, 0)} €-ko pasiboak. Aldea, **ondare finantzario garbia**, {formatNumber(fin_hitos[1]?.pfn, 0)} €-koa zen egoiliarreko (BPGaren % {formatNumber(fin_hitos[1]?.pfn_pib, 1)}). 2007an, finantza-krisiaren aurretik, {formatNumber(fin_hitos[0]?.pfn, 0)} €-koa zen (BPGaren % {formatNumber(fin_hitos[0]?.pfn_pib, 1)}).

Taulak balantze bakarrean biltzen ditu datu ofizialak eta batuketa propioak. Batuketa propioak beherago azaltzen dira; pentsio-eskubideak bereizita erakusten dira, ez direlako zorra. Kontzeptuen izenak datu-basetik datoz, gaztelaniaz.

<DataTable data={tabla_resumen} rows=all>
    <Column id=concepto title="Kontzeptua ({tabla_resumen[0]?.anio}. urtea)" />
    <Column id=origen title="Jatorria" />
    <Column id=valor_eur_hab_real title="€ egoiliarreko ({base[0]?.anio_base}. urteko eurotan)" fmt='#,##0' />
    <Column id=valor_pct_pib title="BPGaren %" fmt='0.0' />
    <Column id=valor_mmeur title="Uneko € milaka milioitan" fmt='#,##0.0' />
</DataTable>

<LineChart
    data={lados}
    x=anio
    y=valor_eur_hab_real
    series=concepto
    yFmt='#,##0" €"'
    yAxisTitle="€ egoiliarreko, {base[0]?.anio_base}. urteko eurotan"
    seriesColors={{'Activos financieros': '#0f766e', 'Pasivos financieros': '#b91c1c', 'Patrimonio financiero neto': '#1d4ed8'}}
    title="Administrazio publikoen aktibo eta pasibo finantzarioak egoiliarreko"
/>

Balantze honetako pasiboak ez dira [zor publiko](/eu/cuentas-publicas/deuda) ofiziala (Gehiegizko Defizitaren Prozedurakoa): hemen bonuak merkatuko prezioan doaz, eta ordaintzeko dauden beste kontu batzuk gehitzen dira, hornitzaileen fakturak kasu. Dena **finkatuta** dago: ez da kontatzen administrazioek elkarri zor diotena, ezta Gizarte Segurantzak berak zorroan duen zor publikoa ere.

## Zer dute eta zer zor dute?

<BarChart
    data={activos_inst}
    x=anio
    y=valor_eur_hab_real
    series=instrumento
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ egoiliarreko"
    colorPalette={['#0f766e', '#5eead4', '#1d4ed8', '#f59e0b', '#a855f7', '#64748b', '#94a3b8']}
    title="Aktibo finantzarioak motaren arabera, € egoiliarreko ({base[0]?.anio_base}. urteko eurotan)"
/>

<BarChart
    data={pasivos_inst}
    x=anio
    y=valor_eur_hab_real
    series=instrumento
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ egoiliarreko"
    colorPalette={['#0f766e', '#b91c1c', '#f59e0b', '#1d4ed8', '#a855f7', '#64748b', '#94a3b8']}
    title="Pasibo finantzarioak motaren arabera, € egoiliarreko ({base[0]?.anio_base}. urteko eurotan)"
/>

Azken urteko xehetasuna. Akzioetan eta partaidetzetan sartzen dira enpresa publikoak eta nazioarteko erakundeei egindako kapital-ekarpenak; kobratzeko dauden beste kontuak, neurri handi batean, sortu baina oraindik kobratu gabeko zergak eta kotizazioak dira.

<DataTable data={activos_detalle} rows=all groupBy=lado>
    <Column id=lado title="Aldea" />
    <Column id=instrumento title="Tresna ({activos_detalle[0]?.anio})" />
    <Column id=valor_eur_hab_real title="€ egoiliarreko" fmt='#,##0' />
    <Column id=valor_pct_pib title="BPGaren %" fmt='0.0' />
    <Column id=valor_mmeur title="€ milaka milioitan" fmt='#,##0.0' />
</DataTable>

### Hornitzaileekiko zorra

Pasiboko merkataritza-kredituak, batez ere, hornitzaileei ordaintzeko dauden fakturak dira. BPGaren % {formatNumber(comercial_hitos[0]?.max_pib, 1)} izatera iritsi ziren {comercial_hitos[0]?.max_anio}. urtean, hornitzaileei ordaintzeko planen aurretik, eta {comercial_hitos[0]?.ult_anio}. urtean % {formatNumber(comercial_hitos[0]?.ult_pib, 1)} ziren ({formatNumber(comercial_hitos[0]?.ult_hab, 0)} € egoiliarreko).

<LineChart
    data={comercial}
    x=anio
    y=valor_pct_pib
    yFmt='0.0"%"'
    yAxisTitle="BPGaren %"
    colorPalette={['#b91c1c']}
    title="Administrazio publikoen ordaintzeko dauden merkataritza-kredituak (BPGaren %)"
/>

## Espainia EBrekin alderatuta

{pfn_puesto[0]?.anio}. urtean Espainiako administrazioen ondare finantzario garbia BPGaren % {formatNumber(pfn_puesto[0]?.es, 1)} zen, EB-27aren % {formatNumber(pfn_puesto[0]?.ue, 1)}en aldean. Txikienetik handienera ordenatuta, Espainia {pfn_puesto[0]?.puesto}. postuan dago, datua duten EBko {pfn_puesto[0]?.paises} herrialdeen artean. Ondare positiboa duten herrialdeek (Finlandia, Luxenburgo, Suedia...) pentsio-funts publikoak edo enpresetan partaidetza handiak dituzte.

<BarChart
    data={pfn_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Administrazio publikoen ondare finantzario garbia {pfn_puesto[0]?.anio}. urtean (BPGaren %)"
/>

<LineChart
    data={pfn_comparada}
    x=anio
    y=valor_pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="BPGaren %"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Alemania': '#64748b', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#a855f7'}}
    title="Administrazio publikoen ondare finantzario garbia (BPGaren %)"
/>

## Eraikinak, errepideak eta ekipoak

Aktibo finantzarioez gain, administrazioek **aktibo ez-finantzarioak** dituzte: ikastetxeak, ospitaleak eta beste eraikin batzuk, errepideak, trenbideak eta beste azpiegitura batzuk, ekipoak, armamentua eta programa informatikoak. Haien balio garbia (berriz jartzeak zenbat kostatuko lukeen, metatutako higadura kenduta) {formatNumber(serie_cap.slice(-1)[0]?.valor_eur_hab_real, 0)} €-koa zen egoiliarreko {serie_cap.slice(-1)[0]?.anio}. urtean, BPGaren % {formatNumber(serie_cap.slice(-1)[0]?.valor_pct_pib, 1)}. Eurostatek ez du argitaratzen Espainiako administrazioen lurren balioa; beraz, benetako ondare ez-finantzarioa handiagoa da.

<BarChart
    data={capital_tipos}
    x=anio
    y=valor_eur_hab_real
    series=activo
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ egoiliarreko"
    colorPalette={['#f59e0b', '#64748b', '#0f766e', '#1d4ed8', '#a855f7', '#94a3b8']}
    title="Administrazio publikoen kapital finko garbia motaren arabera, € egoiliarreko ({base[0]?.anio_base}. urteko eurotan)"
/>

<DataTable data={capital_ult} rows=all>
    <Column id=activo title="Aktibo mota ({capital_ult[0]?.anio})" />
    <Column id=valor_eur_hab_real title="€ egoiliarreko" fmt='#,##0' />
    <Column id=valor_pct_pib title="BPGaren %" fmt='0.0' />
    <Column id=valor_mmeur title="€ milaka milioitan" fmt='#,##0.0' />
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
    title="Administrazio publikoen kapital finko garbia {capital_paises[0]?.anio}. urtean (BPGaren %, argitaratzen duten herrialdeak)"
/>

## Berritzen al da kapital publikoa?

Urtero administrazioek inbertitzen dute (kapital finkoaren eraketa gordina) eta urtero haien eraikinak, errepideak eta ekipoak higatzen dira (kapital finkoaren kontsumoa). Inbertsioa higadura baino txikiagoa bada, **inbertsio garbia** negatiboa da eta kapital publikoa txikitu egiten da. Espainian negatiboa izan zen 2008tik aurrerako {inversion_hitos[0]?.anios_negativos} urtetan, {inversion_hitos[0]?.primer_negativo} eta {inversion_hitos[0]?.ultimo_negativo} artean. {inversion_hitos[0]?.anio_ult}. urtean inbertsioa BPGaren % {formatNumber(inversion_hitos[0]?.fbcf_ult, 1)} izan zen eta higadura % {formatNumber(inversion_hitos[0]?.ccf_ult, 1)}.

<LineChart
    data={inversion_lineas}
    x=anio
    y=euros
    series=serie
    yFmt='#,##0" €"'
    yAxisTitle="€ egoiliarreko, {base[0]?.anio_base}. urteko eurotan"
    seriesColors={{'Inversión bruta': '#0f766e', 'Desgaste del capital': '#b91c1c'}}
    title="Inbertsio publikoa eta kapital publikoaren higadura egoiliarreko"
/>

<BarChart
    data={inversion_es}
    x=anio
    y=inversion_neta_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ egoiliarreko"
    colorPalette={['#1d4ed8']}
    title="Administrazio publikoen inbertsio garbia egoiliarreko ({base[0]?.anio_base}. urteko eurotan)"
/>

**2008tik metatutako inbertsio garbia (elaborazio propioa).** 2008tik urte bakoitzeko inbertsio garbia euro konstantetan batuta, 2012an kapital publikoa {formatNumber(inversion_hitos[0]?.acum_2012, 0)} € hazi zen egoiliarreko; inbertsio garbi negatiboko urteek {formatNumber(inversion_hitos[0]?.acum_min, 0)} €-raino jaitsi zuten, eta {inversion_hitos[0]?.anio_ult}. urtean metatutako saldoa {formatNumber(inversion_hitos[0]?.acum_ult, 0)} €-koa da egoiliarreko ({base[0]?.anio_base}. urteko {formatNumber(inversion_hitos[0]?.acum_ult_meur / 1000, 1)} mila milioi euro).

<LineChart
    data={inversion_es.filter(d => d.inversion_neta_acum_2008_eur_hab_real != null)}
    x=anio
    y=inversion_neta_acum_2008_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ egoiliarreko"
    colorPalette={['#0f766e']}
    title="2008tik metatutako inbertsio publiko garbia, € egoiliarreko (elaborazio propioa)"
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
    title="2008tik {inversion_paises[0]?.anio}ra metatutako inbertsio publiko garbia, {inversion_paises[0]?.anio}ko BPGaren % (elaborazio propioa)"
/>

## Emaitzen kontua

Enpresa batean galeren eta irabazien kontua litzatekeena: administrazioek zer diru-sarrera duten, zenbat gastatzen duten beren funtzionamenduan eta prestazioetan (gastu arrunta), zer geratzen zaien inbertitzeko (**aurrezki gordina**) eta azken saldoa. 2007an aurrezki gordina BPGaren % {formatNumber(ahorro_hitos[0]?.ahorro_2007, 1)} izan zen, eta {ahorro_hitos[0]?.anio_ult}. urtean % {formatNumber(ahorro_hitos[0]?.ahorro_ult, 1)}. {#if ahorro_hitos[0]?.ultimo_positivo < ahorro_hitos[0]?.anio_ult}Aurrezki positiboa izan zuen azken urtea {ahorro_hitos[0]?.ultimo_positivo} izan zen: {ahorro_hitos[0]?.desde_negativo}tik, diru-sarrera arruntek ez dute gastu arrunta estali, eta aldea eta inbertsioa kapital-sarrerekin (Europako funtsak, adibidez) eta zorrarekin finantzatu dira.{/if} Xehetasunak hemen: [Diru-sarrerak](/eu/cuentas-publicas/ingresos), [Gastuak](/eu/cuentas-publicas/gastos) eta [Zorra](/eu/cuentas-publicas/deuda).

<LineChart
    data={cuenta_es}
    x=anio
    y=valor_eur_hab_real
    series=partida
    yFmt='#,##0" €"'
    yAxisTitle="€ egoiliarreko, {base[0]?.anio_base}. urteko eurotan"
    seriesColors={{'Ingresos totales': '#0f766e', 'Gasto corriente (aprox.)': '#b91c1c', 'Ahorro bruto': '#1d4ed8', 'Inversión (formación bruta de capital fijo)': '#f59e0b', 'Saldo (superávit o déficit)': '#64748b'}}
    title="Diru-sarrerak, gastu arrunta, aurrezkia, inbertsioa eta saldoa egoiliarreko"
/>

<DataTable data={cuenta_ult} rows=all>
    <Column id=partida title="Partida ({cuenta_ult[0]?.anio})" />
    <Column id=origen title="Jatorria" />
    <Column id=valor_eur_hab_real title="€ egoiliarreko" fmt='#,##0' />
    <Column id=valor_pct_pib title="BPGaren %" fmt='0.0' />
    <Column id=valor_mmeur title="€ milaka milioitan" fmt='#,##0.0' />
</DataTable>

<LineChart
    data={ahorro_comparado}
    x=anio
    y=valor_pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="BPGaren %"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Alemania': '#64748b', 'Francia': '#0f766e', 'Italia': '#f59e0b', 'Portugal': '#a855f7'}}
    title="Administrazio publikoen aurrezki gordina (BPGaren %)"
/>

## Zorrean ez dagoena

Badira zor publiko gisa kontatzen ez diren baina administrazioek azkenean ordain ditzaketen konpromisoak: ematen dituzten **abalak** (enpresei, bankuei edo ETEei, pandemiako ICO lerroak kasu), administrazioen parte ez diren **enpresa publikoen** zorrak (ADIF Alta Velocidad, Renfe, Correos...) eta beren balantzean agertzen ez diren **lankidetza publiko-pribatuak**. Abalen, enpresa publikoen zorren eta balantzetik kanpoko lankidetzen batura, enpresa publikoei emandako abalak bi aldiz kontatu gabe, {cont_hitos[0]?.max_anio}. urtean iritsi zen gehienera, BPGaren % {formatNumber(cont_hitos[0]?.max_pib, 1)}rekin, eta {cont_hitos[0]?.ult_anio}. urtean % {formatNumber(cont_hitos[0]?.ult_pib, 1)} zen ({formatNumber(cont_hitos[0]?.ult_hab, 0)} € egoiliarreko). Batuketa propioa eta goi-muga bat da: abalatuak huts egingo balu edo enpresa erreskatatu beharko balitz bakarrik ordainduko litzateke.

<LineChart
    data={contingentes_es}
    x=anio
    y=valor_pct_pib
    series=partida
    yFmt='0.0"%"'
    yAxisTitle="BPGaren %"
    seriesColors={{'Garantías concedidas (total)': '#b91c1c', 'Pasivos de empresas públicas (total)': '#1d4ed8', 'Colaboraciones público-privadas fuera de balance': '#f59e0b', 'Préstamos dudosos concedidos': '#64748b'}}
    title="Administrazio publikoen pasibo kontingenteak (BPGaren %)"
/>

<DataTable data={contingentes_ult} rows=all>
    <Column id=partida title="Partida ({contingentes_ult[0]?.anio})" />
    <Column id=total_hab title="€ egoiliarreko" fmt='#,##0' />
    <Column id=total_pib title="BPGaren %" fmt='0.00' />
    <Column id=total_mmeur title="Guztira (€ milaka milioitan)" fmt='#,##0.0' />
    <Column id=central_mmeur title="Administrazio zentrala" fmt='#,##0.0' />
    <Column id=ccaa_mmeur title="Erkidegoak" fmt='#,##0.0' />
    <Column id=local_mmeur title="Toki-korporazioak" fmt='#,##0.0' />
</DataTable>

Mailegu zalantzagarriak ez dira pasiboa: administrazioek emandako maileguak dira, ziurrenik osorik itzuliko ez direnak; beraz, haien aktiboei balioa kentzen diete. Ez dira baturan sartzen.

<BarChart
    data={garantias_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Administrazio publikoek emandako bermeak {garantias_paises[0]?.anio}. urtean (BPGaren %)"
/>

## Dagoeneko agindutako pentsioak

Pentsio publikoak ez dira aurreztutako funts batekin ordaintzen, urte bakoitzeko kotizazioekin baizik. Hala ere, lan egindako urte bakoitzak etorkizuneko pentsio baterako eskubidea ematen du. Eurostatek hiru urtean behin kalkulatzen du zenbat balio duten gaur egun data horretara arte **dagoeneko sortutako** pentsio guztiek, pentsiodunenek zein kotizatzaileenek, indarrean dauden arauekin. {pensiones_puesto[0]?.anio}. urtean Gizarte Segurantzaren eta klase pasiboen eskubideak BPGaren % {formatNumber(pensiones_puesto[0]?.es, 0)} ziren; Espainia {pensiones_puesto[0]?.puesto}. herrialdea zen, datua duten EBko {pensiones_puesto[0]?.paises} herrialdeen artean.

**Ez da zorra**: ezin da exijitu ez saldu, eta legeek etorkizuneko pentsioak alda ditzakete (2011, 2013 eta 2021eko erreformek egin zuten bezala). Kalkulua oso lotuta dago hipotesiei (deskontu-tasa, bizi-itxaropena, pentsioen errebalorizazioa), eta horiek aldatu egiten dira edizio batetik bestera; beraz, urte desberdinetako zifrak kontuz alderatu behar dira.

<BarChart
    data={pensiones_paises}
    x=pais
    y=valor_pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Otros países de la UE': '#94a3b8'}}
    title="Dagoeneko sortutako pentsio-eskubide publikoak {pensiones_puesto[0]?.anio}. urtean (BPGaren %)"
/>

<BarChart
    data={pensiones_es}
    x=anio
    y=valor_eur_hab_real
    series=esquema
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ egoiliarreko"
    colorPalette={['#1d4ed8', '#0f766e']}
    title="Espainian dagoeneko sortutako pentsio-eskubideak, € egoiliarreko ({base[0]?.anio_base}. urteko eurotan)"
/>

## Pentsioen kutxa

Gizarte Segurantzaren Erreserba Funtsak 2000n jaso zuen lehen zuzkidura, sistemaren superabitekin. {fondo_hitos[0]?.max_anio}. urtean iritsi zen gehienera: {formatNumber(fondo_hitos[0]?.max_hab, 0)} € egoiliarreko, {base[0]?.anio_base}. urteko eurotan, BPGaren % {formatNumber(fondo_hitos[0]?.max_pib, 1)}. 2012 eta 2019 artean pentsioak ordaintzeko erabili zen, eta {formatNumber(fondo_hitos[0]?.min_meur, 0)} milioi euroraino jaitsi zen {fondo_hitos[0]?.min_anio}. urtean. 2023tik Belaunaldien arteko Ekitate Mekanismoaren kotizazioa jasotzen du, eta {fondo_hitos[0]?.ult_anio}. urtearen amaieran {formatNumber(fondo_hitos[0]?.ult_meur, 0)} milioi euro zituen: {formatNumber(fondo_hitos[0]?.ult_hab, 0)} € egoiliarreko eta BPGaren % {formatNumber(fondo_hitos[0]?.ult_pib, 2)}. Funtsak batez ere Espainiako zor publikoan inbertitzen du; beraz, administrazioen balantze finkatuan ia ez du ezer gehitzen: Estatuak bere buruari zor dion dirua da. Sistemari buruz gehiago: [Pentsioak](/eu/cuentas-publicas/pensiones).

<BarChart
    data={fondo}
    x=anio
    y=saldo_eur_hab_real
    yFmt='#,##0" €"'
    yAxisTitle="€ egoiliarreko"
    colorPalette={['#0f766e']}
    title="Gizarte Segurantzaren Erreserba Funtsa abenduaren 31n, € egoiliarreko ({base[0]?.anio_base}. urteko eurotan)"
/>

<p class="text-xs text-gray-500"><em>Oharra: Gizarte Segurantzaren PDF txostenetik eskuz kopiatutako zifrak.</em></p>

---

**Iturriak eta oharrak.** [Eurostat, sektoreen balantze finantzarioa, nasa_10_f_bs](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_f_bs/default/table) (administrazio publikoak S13, finkatua; Espainiarako Banco de Españak egiten du [Espainiako Ekonomiaren Finantza Kontuetan](https://www.bde.es/wbe/es/estadisticas/temas-estadisticos/cuentas-financieras/)); [Eurostat, kapital-stocka sektore eta aktiboaren arabera, nama_10_nfa_bs](https://ec.europa.eu/eurostat/databrowser/view/nama_10_nfa_bs/default/table); [Eurostat, administrazio publikoen kontuak, gov_10a_main](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_main/default/table); Eurostaten pasibo kontingenteak: [bermeak, gov_cl_guar](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_guar/default/table), [AAPPetatik kanpoko erakunde publikoen pasiboak, gov_cl_liab](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_liab/default/table), [balantzetik kanpoko lankidetza publiko-pribatuak, gov_cl_ppp](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_ppp/default/table) eta [mailegu zalantzagarriak, gov_cl_npl](https://ec.europa.eu/eurostat/databrowser/view/gov_cl_npl/default/table); [Eurostat, sortutako pentsio-eskubideak, nasa_10_pens1](https://ec.europa.eu/eurostat/databrowser/view/nasa_10_pens1/default/table) (29. taula osagarria); [Eurostat, BPG, nama_10_gdp](https://ec.europa.eu/eurostat/databrowser/view/nama_10_gdp/default/table); [Gizarte Segurantza, Erreserba Funtsari buruz Gorte Nagusiei emandako 2025eko txostena](https://www.seg-social.es/descarga/es/15072026) (PDF txostenetik eskuz kopiatutako zifrak). Euro konstanteak INEren KPIarekin Espainiarako eta Eurostaten KPIHarekin beste herrialdeetarako; egoiliarreko, Eurostaten batez besteko biztanleriarekin. Eurostaten lizentzia: CC BY 4.0.

**Elaborazio propioa** (metodoa: [docs/elaboracion-propia/balance.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/balance.md)): ondare garbia kapital finkoarekin (ondare finantzario garbia gehi kapital finko garbia), batutako pasibo kontingenteak (abalak ken enpresa publikoei emandako abalak, gehi enpresa publikoen pasiboak, gehi balantzetik kanpoko lankidetza publiko-pribatuak), ondare garbi zabaldua (ondare finantzario garbia ken pasibo kontingente horiek), gutxi gorabeherako gastu arrunta (gastu osoa ken inbertsioa eta kapital-transferentziak), inbertsio garbia (inbertsioa ken kapital finkoaren kontsumoa) eta 2008tik metatutakoa. Enpresa publikoen pasiboak finkatu gabe daude (administrazioekiko zorrak izan ditzakete), eta pentsio-eskubideak ez zaizkio inongo saldori gehitzen.
