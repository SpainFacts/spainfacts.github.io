---
title: Science and innovation
description: "Who pays for research in Spain, how much public R&D&I budget is approved and how much is actually spent, how many years Spain lags behind Europe, researchers, doctorates, patents, scientific articles and innovative companies."
i18n_origen: 340aa93f39fe
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql retraso
SELECT
    CAST(anio AS INTEGER) AS anio,
    es_pct_pib,
    ue_pct_pib,
    diferencia_pp,
    es_sobre_ue_pct,
    ritmo_es_pp_anual,
    ritmo_ue_pp_anual,
    anios_hasta_ue_actual,
    anios_hasta_3pct,
    anios_hasta_alcanzar_ue,
    anios_retraso_minimo
FROM mother.ciencia_retraso_ue
ORDER BY anio
```

```sql retraso_ult
SELECT * FROM ${retraso} ORDER BY anio DESC LIMIT 1
```

```sql pg46
SELECT
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN es_provisional THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (provisional)'
         ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS ejercicio,
    es_provisional,
    partida,
    creditos_iniciales_meur_real,
    creditos_definitivos_meur_real,
    obligaciones_meur_real,
    sin_ejecutar_meur_real,
    ejecucion_inicial_pct,
    ejecucion_pct,
    creditos_iniciales_eur_hab_real,
    obligaciones_eur_hab_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.ciencia_presupuesto_estado
WHERE grupo = 'Política de gasto 46' AND tipo_partida IN ('total', 'operaciones')
ORDER BY anio, partida
```

```sql pg46_total
SELECT * FROM ${pg46} WHERE partida = 'Total' ORDER BY anio
```

```sql pg46_ult
SELECT
    t.anio,
    t.anio_base,
    t.ejecucion_inicial_pct AS total_pct,
    t.creditos_iniciales_meur_real AS aprobado,
    t.obligaciones_meur_real AS gastado,
    t.sin_ejecutar_meur_real AS sin_gastar,
    t.obligaciones_eur_hab_real AS gastado_hab,
    t.creditos_iniciales_eur_hab_real AS aprobado_hab,
    f.ejecucion_inicial_pct AS fin_pct,
    f.creditos_iniciales_meur_real AS fin_aprobado,
    n.ejecucion_inicial_pct AS nofin_pct,
    n.creditos_iniciales_meur_real AS nofin_aprobado,
    100 * f.creditos_iniciales_meur_real / t.creditos_iniciales_meur_real AS fin_peso_pct
FROM ${pg46} t
JOIN ${pg46} f ON f.anio = t.anio AND f.partida = 'Operaciones financieras'
JOIN ${pg46} n ON n.anio = t.anio AND n.partida = 'Operaciones no financieras'
WHERE t.partida = 'Total' AND NOT t.es_provisional
ORDER BY t.anio DESC
LIMIT 1
```

```sql pg46_acum
SELECT
    min(anio) AS desde,
    max(anio) AS hasta,
    sum(sin_ejecutar_meur_real) FILTER (WHERE partida = 'Total') AS sin_gastar,
    sum(sin_ejecutar_meur_real) FILTER (WHERE partida = 'Operaciones financieras') AS sin_gastar_fin,
    100 * sum(obligaciones_meur_real) FILTER (WHERE partida = 'Operaciones financieras')
        / sum(creditos_iniciales_meur_real) FILTER (WHERE partida = 'Operaciones financieras') AS fin_pct,
    100 * sum(obligaciones_meur_real) FILTER (WHERE partida = 'Operaciones no financieras')
        / sum(creditos_iniciales_meur_real) FILTER (WHERE partida = 'Operaciones no financieras') AS nofin_pct
FROM ${pg46}
WHERE NOT es_provisional
```

```sql personal_ult
SELECT
    CAST(e.anio AS INTEGER) AS anio,
    e.investigadores_por_1000_ocupados AS es,
    u.investigadores_por_1000_ocupados AS ue,
    e.investigadores_ejc AS es_ejc,
    e.mujeres_pct AS es_mujeres,
    u.mujeres_pct AS ue_mujeres
FROM mother.ciencia_personal_paises e
JOIN mother.ciencia_personal_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.sector = 'Total'
WHERE e.cod_pais = 'ES' AND e.sector = 'Total'
  AND e.investigadores_por_1000_ocupados IS NOT NULL AND u.investigadores_por_1000_ocupados IS NOT NULL
ORDER BY e.anio DESC
LIMIT 1
```

```sql personal_es
SELECT CAST(anio AS INTEGER) AS anio, investigadores_por_1000_ocupados
FROM mother.ciencia_personal_paises
WHERE cod_pais = 'ES' AND sector = 'Total' AND investigadores_por_1000_ocupados IS NOT NULL
ORDER BY anio
```

```sql patentes_es
SELECT CAST(anio AS INTEGER) AS anio, valor, valor_total
FROM mother.ciencia_resultados_paises
WHERE cod_pais = 'ES' AND indicador = 'patentes_epo'
ORDER BY anio
```

```sql patentes_ult
SELECT
    CAST(e.anio AS INTEGER) AS anio,
    e.valor AS es,
    e.valor_total AS es_total,
    u.valor AS ue,
    d.valor AS de
FROM mother.ciencia_resultados_paises e
JOIN mother.ciencia_resultados_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.indicador = e.indicador
LEFT JOIN mother.ciencia_resultados_paises d ON d.cod_pais = 'DE' AND d.anio = e.anio AND d.indicador = e.indicador
WHERE e.cod_pais = 'ES' AND e.indicador = 'patentes_epo'
ORDER BY e.anio DESC
LIMIT 1
```

# 🔬 Science and innovation

How much research Spain does, who pays for it, how much of the public research budget is actually spent and what comes out of it all: researchers, doctors, patents, scientific articles and companies that innovate. Figures are given as a percentage of GDP, per inhabitant or, for euros, adjusted for inflation, and always compared with the European Union. Total R&D spending by sector and by region is also in [Businesses, entrepreneurship and R&D](/en/economia/empresas).

<Grid cols=4>
    <KpiCard
        title="R&D spending"
        value={retraso_ult[0]?.es_pct_pib}
        formattedValue="{formatNumber(retraso_ult[0]?.es_pct_pib, 2)} % of GDP"
        period="in {retraso_ult[0]?.anio} · EU-27: {formatNumber(retraso_ult[0]?.ue_pct_pib, 2)} % · European target: 3 %"
        direction="positive-up"
        source="Eurostat / INE"
        sparklineData={retraso.map(d => ({...d, y: d.es_pct_pib}))}
    />
    <KpiCard
        title="R&D&I budget spent"
        value={pg46_ult[0]?.total_pct}
        formattedValue="{formatNumber(pg46_ult[0]?.total_pct, 1)} % of the approved budget"
        period="State spending policy 46 in {pg46_ult[0]?.anio} · loans: {formatNumber(pg46_ult[0]?.fin_pct, 1)} % · rest: {formatNumber(pg46_ult[0]?.nofin_pct, 1)} %"
        direction="positive-up"
        source="SpainFacts calculation with Ministry of Science / IGAE"
        sparklineData={pg46_total.filter(d => !d.es_provisional).map(d => ({...d, y: d.ejecucion_inicial_pct}))}
    />
    <KpiCard
        title="Researchers"
        value={personal_ult[0]?.es}
        formattedValue="{formatNumber(personal_ult[0]?.es, 1)} per 1,000 employed"
        period="full-time equivalent in {personal_ult[0]?.anio} · EU-27: {formatNumber(personal_ult[0]?.ue, 1)}"
        direction="positive-up"
        source="Eurostat / INE"
        sparklineData={personal_es.map(d => ({...d, y: d.investigadores_por_1000_ocupados}))}
    />
    <KpiCard
        title="European patents"
        value={patentes_ult[0]?.es}
        formattedValue="{formatNumber(patentes_ult[0]?.es, 1)} per million inhab."
        period="applications in {patentes_ult[0]?.anio} · EU-27: {formatNumber(patentes_ult[0]?.ue, 1)} · {formatNumber(patentes_ult[0]?.es_total, 0)} applications"
        direction="positive-up"
        source="Eurostat / European Patent Office"
        sparklineData={patentes_es.map(d => ({...d, y: d.valor}))}
    />
</Grid>

## How many years does Spain lag behind Europe?

```sql retraso_lineas
SELECT anio, 'España' AS serie, es_pct_pib AS pct_pib FROM ${retraso}
UNION ALL
SELECT anio, 'UE-27', ue_pct_pib FROM ${retraso}
UNION ALL
SELECT anio, 'Objetivo europeo (3 %)', 3.0 FROM ${retraso}
ORDER BY anio, serie
```

In {retraso_ult[0]?.anio}, Spain devoted {formatNumber(retraso_ult[0]?.es_pct_pib, 2)} % of its GDP to research and development, {formatNumber(retraso_ult[0]?.es_sobre_ue_pct, 0)} % of the EU-27 average ({formatNumber(retraso_ult[0]?.ue_pct_pib, 2)} %). The EU was already spending more than that in 1995, the first year of the European series: the lag is more than {retraso_ult[0]?.anios_retraso_minimo} years.

SpainFacts calculation: over the last ten years Spain has risen by an average of {formatNumber(retraso_ult[0]?.ritmo_es_pp_anual, 3)} points of GDP a year and the EU-27 by {formatNumber(retraso_ult[0]?.ritmo_ue_pp_anual, 3)}. At that pace, Spain would take **{formatNumber(retraso_ult[0]?.anios_hasta_ue_actual, 0)} years** to reach the level the EU has today, **{formatNumber(retraso_ult[0]?.anios_hasta_3pct, 0)} years** to reach the European target of 3 % and {formatNumber(retraso_ult[0]?.anios_hasta_alcanzar_ue, 0)} years to catch up with an EU that also keeps rising.

<LineChart
    data={retraso_lineas}
    x=anio
    y=pct_pib
    series=serie
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% of GDP"
    colorPalette={['#dc2626', '#94a3b8', '#1d4ed8']}
    title="R&D spending as % of GDP: Spain, EU-27 and the 3 % target"
/>

```sql ventaja
SELECT
    pais,
    anios_ventaja,
    CAST(anio_nivel_espana AS INTEGER) AS anio_nivel_espana,
    pct_pib,
    CASE WHEN ventaja_minima THEN 'Ya lo superaba en su primer dato (al menos)' ELSE 'Año en que lo alcanzó' END AS medida,
    CAST(anio AS INTEGER) AS anio,
    espana_pct_pib
FROM mother.ciencia_retraso_paises
WHERE (es_ue OR cod_pais IN ('NO', 'CH', 'GB', 'US', 'JP', 'KR')) AND anios_ventaja IS NOT NULL
ORDER BY anios_ventaja DESC
```

```sql ventaja_pt
SELECT anios_ventaja, CAST(anio_nivel_espana AS INTEGER) AS anio_nivel_espana
FROM mother.ciencia_retraso_paises
WHERE cod_pais = 'PT'
```

How many years ago were other countries spending what Spain spends today? Portugal, for example, passed {formatNumber(ventaja[0]?.espana_pct_pib, 2)} % of GDP in {ventaja_pt[0]?.anio_nivel_espana}, {ventaja_pt[0]?.anios_ventaja} years ago. Countries marked «al menos» (at least) were already above that level in their first year with data, so their real lead is larger.

<BarChart
    data={ventaja}
    x=pais
    y=anios_ventaja
    series=medida
    swapXY=true
    sort=false
    yFmt='0'
    colorPalette={['#1d4ed8', '#94a3b8']}
    title="Years since each country has spent on R&D what Spain spent in {ventaja[0]?.anio} ({formatNumber(ventaja[0]?.espana_pct_pib, 2)} % of GDP)"
/>

## Who pays for research?

```sql fin_es
SELECT CAST(anio AS INTEGER) AS anio, origen, gasto_pct_pib, orden
FROM mother.ciencia_financiacion_paises
WHERE cod_pais = 'ES' AND origen NOT IN ('Total', 'Extranjero: Comisión Europea') AND gasto_pct_pib IS NOT NULL
ORDER BY anio, orden
```

```sql fin_anio
SELECT max(anio) AS anio
FROM mother.ciencia_financiacion_paises
WHERE cod_pais = 'EU27_2020' AND origen = 'Empresas' AND gasto_eur_hab_real IS NOT NULL
```

```sql fin_comp
SELECT
    CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais,
    origen,
    orden,
    gasto_eur_hab_real,
    gasto_pct_pib,
    CAST(anio AS INTEGER) AS anio,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.ciencia_financiacion_paises
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
  AND origen NOT IN ('Total', 'Extranjero: Comisión Europea')
  AND anio = (SELECT anio FROM ${fin_anio})
ORDER BY orden, pais
```

```sql fin_txt
SELECT
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'ES' AND origen = 'Empresas') AS es_emp,
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'EU27_2020' AND origen = 'Empresas') AS ue_emp,
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'ES' AND origen = 'Administraciones públicas') AS es_aapp,
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'EU27_2020' AND origen = 'Administraciones públicas') AS ue_aapp,
    100 * max(gasto_pct_pib) FILTER (WHERE cod_pais = 'ES' AND origen = 'Empresas')
        / max(gasto_pct_pib) FILTER (WHERE cod_pais = 'ES' AND origen = 'Total') AS es_emp_pct,
    100 * max(gasto_pct_pib) FILTER (WHERE cod_pais = 'EU27_2020' AND origen = 'Empresas')
        / max(gasto_pct_pib) FILTER (WHERE cod_pais = 'EU27_2020' AND origen = 'Total') AS ue_emp_pct,
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'ES' AND origen = 'Extranjero: Comisión Europea') AS es_ce,
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'EU27_2020' AND origen = 'Extranjero: Comisión Europea') AS ue_ce,
    max(anio) AS anio,
    max(anio_base) AS anio_base
FROM mother.ciencia_financiacion_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT anio FROM ${fin_anio})
```

Who carries out research (companies, universities, public bodies) is one thing; who pays for it is another. In {fin_txt[0]?.anio}, companies paid for {formatNumber(fin_txt[0]?.es_emp_pct, 0)} % of R&D spending in Spain and {formatNumber(fin_txt[0]?.ue_emp_pct, 0)} % in the EU-27. Per inhabitant, Spanish companies put in {formatNumber(fin_txt[0]?.es_emp, 0)} € against an EU average of {formatNumber(fin_txt[0]?.ue_emp, 0)} €, and public administrations {formatNumber(fin_txt[0]?.es_aapp, 0)} € against {formatNumber(fin_txt[0]?.ue_aapp, 0)} € (euros of {fin_txt[0]?.anio_base}). European Commission funds contributed {formatNumber(fin_txt[0]?.es_ce, 0)} € per inhabitant in Spain and {formatNumber(fin_txt[0]?.ue_ce, 0)} € on average in the EU.

<BarChart
    data={fin_comp}
    x=pais
    y=gasto_eur_hab_real
    series=origen
    type=stacked
    swapXY=true
    yFmt='#,##0" €"'
    colorPalette={['#0f766e', '#1d4ed8', '#f59e0b', '#a855f7', '#94a3b8']}
    title="R&D spending per inhabitant by who pays for it, {fin_comp[0]?.anio} (euros of {fin_comp[0]?.anio_base})"
/>

<BarChart
    data={fin_es}
    x=anio
    y=gasto_pct_pib
    series=origen
    type=stacked
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% of GDP"
    colorPalette={['#0f766e', '#1d4ed8', '#f59e0b', '#a855f7', '#94a3b8']}
    title="R&D spending in Spain by who pays for it, % of GDP"
/>

## R&D&I budget: how much of what is approved gets spent?

```sql pg46_barras
SELECT anio, ejercicio, 'Aprobado (créditos iniciales)' AS concepto, creditos_iniciales_meur_real AS meur_real, anio_base
FROM ${pg46} WHERE partida = 'Total'
UNION ALL
SELECT anio, ejercicio, 'Gastado (obligaciones reconocidas)', obligaciones_meur_real, anio_base
FROM ${pg46} WHERE partida = 'Total'
ORDER BY anio, concepto
```

```sql pg46_lineas
SELECT anio, ejercicio,
    CASE partida WHEN 'Operaciones financieras' THEN 'Préstamos y aportaciones de capital (cap. 8)'
                 WHEN 'Operaciones no financieras' THEN 'Subvenciones y gasto directo (cap. 1 a 7)'
                 ELSE 'Total' END AS tipo,
    ejecucion_inicial_pct
FROM ${pg46}
ORDER BY anio, tipo
```

Spending policy 46 «Research, development, innovation and digitalisation» brings together almost all State money for R&D&I. SpainFacts calculation: in {pg46_ult[0]?.anio}, the last closed financial year, {formatNumber(pg46_ult[0]?.aprobado, 0)} million euros were approved ({formatNumber(pg46_ult[0]?.aprobado_hab, 0)} € per inhabitant) and {formatNumber(pg46_ult[0]?.gastado, 0)} million were spent ({formatNumber(pg46_ult[0]?.gastado_hab, 0)} € per inhabitant), **{formatNumber(pg46_ult[0]?.total_pct, 1)} %** of the approved amount (euros of {pg46_ult[0]?.anio_base}).

The gap lies mainly in loans. {formatNumber(pg46_ult[0]?.fin_peso_pct, 0)} % of the approved budget was financial operations (chapter 8: loans to companies and centres, and capital contributions), which depend on someone applying for them and are largely not granted. Between {pg46_acum[0]?.desde} and {pg46_acum[0]?.hasta}, {formatNumber(pg46_acum[0]?.fin_pct, 1)} % of the approved loans were spent, against {formatNumber(pg46_acum[0]?.nofin_pct, 1)} % of grants and direct spending. In total, {formatNumber(pg46_acum[0]?.sin_gastar / 1000, 1)} billion euros of the approved amount went unspent, {formatNumber(pg46_acum[0]?.sin_gastar_fin / 1000, 1)} billion of them in loans.

<BarChart
    data={pg46_barras}
    x=ejercicio
    y=meur_real
    series=concepto
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="million euros"
    colorPalette={['#94a3b8', '#1d4ed8']}
    title="State spending policy 46: approved and spent, million euros of {pg46[0]?.anio_base}"
/>

<LineChart
    data={pg46_lineas}
    x=ejercicio
    y=ejecucion_inicial_pct
    series=tipo
    sort=false
    yFmt='0"%"'
    yAxisTitle="% of the approved amount"
    colorPalette={['#f59e0b', '#0f766e', '#1d4ed8']}
    title="Spent as % of the approved amount, by type of spending"
/>

Since 2021 the budget has grown with the European recovery funds (RRF), and the 2024 and 2025 budgets were extensions of the 2023 one. In 2025 (provisional figure), with the budget extended, the loans executed exceeded those initially approved because credits were added during the year.

<DataTable data={pg46} rows=30>
    <Column id=ejercicio title="Year"/>
    <Column id=partida title="Item"/>
    <Column id=creditos_iniciales_meur_real title="Approved (real M€)" fmt='#,##0'/>
    <Column id=creditos_definitivos_meur_real title="Final (real M€)" fmt='#,##0'/>
    <Column id=obligaciones_meur_real title="Spent (real M€)" fmt='#,##0'/>
    <Column id=ejecucion_inicial_pct title="% of approved" fmt='0.0'/>
    <Column id=ejecucion_pct title="% of final" fmt='0.0'/>
</DataTable>

## How much do budgets set aside for R&D in Europe?

```sql gbard
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais,
    gbard_eur_hab_real, gbard_pct_pib, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.ciencia_gbard_paises
WHERE objetivo = 'Total' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND gbard_eur_hab_real IS NOT NULL
ORDER BY anio, pais
```

```sql gbard_ult
SELECT
    CAST(e.anio AS INTEGER) AS anio,
    e.gbard_pct_pib AS es_pib,
    u.gbard_pct_pib AS ue_pib,
    e.gbard_eur_hab_real AS es_hab,
    u.gbard_eur_hab_real AS ue_hab,
    d.gbard_pct_pib AS es_def
FROM mother.ciencia_gbard_paises e
JOIN mother.ciencia_gbard_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.objetivo = 'Total'
LEFT JOIN mother.ciencia_gbard_paises d ON d.cod_pais = 'ES' AND d.anio = e.anio AND d.objetivo = 'Defensa'
WHERE e.cod_pais = 'ES' AND e.objetivo = 'Total' AND u.gbard_pct_pib IS NOT NULL
ORDER BY e.anio DESC
LIMIT 1
```

Eurostat compares the appropriations that the budgets of all administrations (State and regions) set aside for R&D using the same method in every country (GBARD). In {gbard_ult[0]?.anio}, Spain budgeted {formatNumber(gbard_ult[0]?.es_pib, 2)} % of GDP, {formatNumber(gbard_ult[0]?.es_hab, 0)} € per inhabitant, against {formatNumber(gbard_ult[0]?.ue_pib, 2)} % and {formatNumber(gbard_ult[0]?.ue_hab, 0)} € in the EU-27 (euros of {gbard[0]?.anio_base}, adjusted for each country's inflation). Defence R&D was {formatNumber(gbard_ult[0]?.es_def, 2)} % of GDP. These figures are approved appropriations, not executed spending.

<LineChart
    data={gbard}
    x=anio
    y=gbard_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per inhabitant"
    title="Public appropriations for R&D per inhabitant (euros of {gbard[0]?.anio_base})"
/>

## The people who do research

```sql personal_sector
SELECT CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, sector, investigadores_por_1000_ocupados,
    CAST(anio AS INTEGER) AS anio
FROM mother.ciencia_personal_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND sector NOT IN ('Total', 'Instituciones sin fines de lucro')
  AND anio = (SELECT anio FROM ${personal_ult})
ORDER BY sector, pais
```

```sql personal_evol
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais,
    investigadores_por_1000_ocupados
FROM mother.ciencia_personal_paises
WHERE sector = 'Total' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
  AND investigadores_por_1000_ocupados IS NOT NULL AND anio >= 2000
ORDER BY anio, pais
```

In {personal_ult[0]?.anio} Spain had {formatNumber(personal_ult[0]?.es, 1)} full-time equivalent researchers per 1,000 employed, against {formatNumber(personal_ult[0]?.ue, 1)} in the EU-27. The gap is in companies: in universities and public administrations Spain is level with or above the European average. Women are {formatNumber(personal_ult[0]?.es_mujeres, 0)} % of researchers in Spain and {formatNumber(personal_ult[0]?.ue_mujeres, 0)} % in the EU.

<BarChart
    data={personal_sector}
    x=sector
    y=investigadores_por_1000_ocupados
    series=pais
    type=grouped
    yFmt='0.0'
    colorPalette={['#dc2626', '#94a3b8']}
    title="Researchers (full-time equivalent) per 1,000 employed by where they work ({personal_sector[0]?.anio})"
/>

<LineChart
    data={personal_evol}
    x=anio
    y=investigadores_por_1000_ocupados
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="per 1,000 employed"
    title="Researchers (full-time equivalent) per 1,000 employed"
/>

```sql doctorados
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor
FROM mother.ciencia_resultados_paises
WHERE indicador = 'doctorados' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql doct_ult
SELECT
    CAST(e.anio AS INTEGER) AS anio, e.valor AS es, e.valor_total AS es_total, u.valor AS ue, m.valor AS es_mujeres
FROM mother.ciencia_resultados_paises e
JOIN mother.ciencia_resultados_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.indicador = 'doctorados'
LEFT JOIN mother.ciencia_resultados_paises m ON m.cod_pais = 'ES' AND m.anio = e.anio AND m.indicador = 'doctoras_pct'
WHERE e.cod_pais = 'ES' AND e.indicador = 'doctorados'
ORDER BY e.anio DESC
LIMIT 1
```

In {doct_ult[0]?.anio}, {formatNumber(doct_ult[0]?.es_total, 0)} people earned a doctorate in Spain, {formatNumber(doct_ult[0]?.es, 1)} per 100,000 inhabitants, against {formatNumber(doct_ult[0]?.ue, 1)} in the EU-27. {formatNumber(doct_ult[0]?.es_mujeres, 0)} % were women. The 2016-2018 peak coincides with the deadline for defending theses under the doctoral programmes prior to the 2011 reform (Royal Decree 99/2011).

<LineChart
    data={doctorados}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="per 100,000 inhabitants"
    title="New doctors per 100,000 inhabitants"
/>

## Results: patents, articles and high technology

```sql patentes
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor
FROM mother.ciencia_resultados_paises
WHERE indicador = 'patentes_epo' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql patentes_paises
SELECT CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.ciencia_resultados_paises
WHERE indicador = 'patentes_epo' AND (es_ue OR cod_pais = 'EU27_2020')
  AND anio = (SELECT anio FROM ${patentes_ult})
ORDER BY valor DESC
```

In {patentes_ult[0]?.anio}, Spanish companies, universities and centres filed {formatNumber(patentes_ult[0]?.es_total, 0)} patent applications with the European Patent Office: {formatNumber(patentes_ult[0]?.es, 1)} per million inhabitants, against an EU-27 average of {formatNumber(patentes_ult[0]?.ue, 1)} and {formatNumber(patentes_ult[0]?.de, 1)} in Germany.

<BarChart
    data={patentes_paises}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    yFmt='0.0'
    colorPalette={['#94a3b8', '#dc2626', '#1d4ed8']}
    title="European patent applications per million inhabitants ({patentes_paises[0]?.anio})"
/>

<LineChart
    data={patentes}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="per million inhabitants"
    title="European patent applications per million inhabitants"
/>

```sql articulos
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor
FROM mother.ciencia_resultados_paises
WHERE indicador = 'articulos' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql art_ult
SELECT CAST(e.anio AS INTEGER) AS anio, e.valor AS es, e.valor_total AS es_total, u.valor AS ue
FROM mother.ciencia_resultados_paises e
JOIN mother.ciencia_resultados_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.indicador = e.indicador
WHERE e.cod_pais = 'ES' AND e.indicador = 'articulos'
ORDER BY e.anio DESC
LIMIT 1
```

In publications, by contrast, Spain is at the European average: in {art_ult[0]?.anio} its researchers signed {formatNumber(art_ult[0]?.es_total, 0)} articles in scientific and technical journals, {formatNumber(art_ult[0]?.es, 0)} per million inhabitants, against {formatNumber(art_ult[0]?.ue, 0)} in the EU-27. The indicator counts articles, not their impact.

<LineChart
    data={articulos}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="per million inhabitants"
    title="Scientific and technical articles per million inhabitants"
/>

```sql alta_tec
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor
FROM mother.ciencia_resultados_paises
WHERE indicador = 'alta_tecnologia_pct' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql alta_ult
SELECT CAST(e.anio AS INTEGER) AS anio, e.valor AS es, u.valor AS ue
FROM mother.ciencia_resultados_paises e
JOIN mother.ciencia_resultados_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.indicador = e.indicador
WHERE e.cod_pais = 'ES' AND e.indicador = 'alta_tecnologia_pct'
ORDER BY e.anio DESC
LIMIT 1
```

High-technology products (aerospace, pharmaceuticals, electronics, scientific instruments...) accounted in {alta_ult[0]?.anio} for {formatNumber(alta_ult[0]?.es, 1)} % of Spain's exports and {formatNumber(alta_ult[0]?.ue, 1)} % of the EU-27's. Exports by sector are in [Foreign trade](/en/economia/comercio-exterior).

<LineChart
    data={alta_tec}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of exports"
    title="High-technology exports, % of exports"
/>

## How many companies innovate?

```sql innova
SELECT
    CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais,
    CASE indicador
        WHEN 'innovadoras_pct' THEN 'Todas'
        WHEN 'innovadoras_10_49_pct' THEN '10 a 49 asalariados'
        WHEN 'innovadoras_50_249_pct' THEN '50 a 249 asalariados'
        WHEN 'innovadoras_250_pct' THEN '250 o más asalariados'
    END AS tamano,
    CASE indicador WHEN 'innovadoras_pct' THEN 0 WHEN 'innovadoras_10_49_pct' THEN 1
        WHEN 'innovadoras_50_249_pct' THEN 2 ELSE 3 END AS orden,
    valor,
    CAST(anio AS INTEGER) AS anio
FROM mother.ciencia_resultados_paises
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
  AND indicador IN ('innovadoras_pct', 'innovadoras_10_49_pct', 'innovadoras_50_249_pct', 'innovadoras_250_pct')
  AND anio = (SELECT max(anio) FROM mother.ciencia_resultados_paises WHERE cod_pais = 'ES' AND indicador = 'innovadoras_pct')
ORDER BY orden, pais
```

```sql innova_txt
SELECT
    max(valor) FILTER (WHERE pais = 'España' AND orden = 0) AS es,
    max(valor) FILTER (WHERE pais = 'UE-27' AND orden = 0) AS ue,
    max(valor) FILTER (WHERE pais = 'España' AND orden = 1) AS es_peq,
    max(valor) FILTER (WHERE pais = 'UE-27' AND orden = 1) AS ue_peq,
    max(valor) FILTER (WHERE pais = 'España' AND orden = 3) AS es_gr,
    max(valor) FILTER (WHERE pais = 'UE-27' AND orden = 3) AS ue_gr,
    max(anio) AS anio
FROM ${innova}
```

The European innovation survey asks companies with 10 or more employees whether in the previous three years they have had any innovation activity (new products or processes, in-house or purchased R&D...). In the {innova_txt[0]?.anio} wave, {formatNumber(innova_txt[0]?.es, 1)} % of Spanish companies and {formatNumber(innova_txt[0]?.ue, 1)} % of European ones said yes. Among large companies the gap is small ({formatNumber(innova_txt[0]?.es_gr, 1)} % against {formatNumber(innova_txt[0]?.ue_gr, 1)} %); among those with 10 to 49 employees, which are the majority, it is large ({formatNumber(innova_txt[0]?.es_peq, 1)} % against {formatNumber(innova_txt[0]?.ue_peq, 1)} %).

<BarChart
    data={innova}
    x=tamano
    y=valor
    series=pais
    type=grouped
    sort=false
    yFmt='0"%"'
    title="Companies with innovation activity by size, % ({innova[0]?.anio})"
/>

## By autonomous community

```sql ccaa
SELECT
    t.nombre AS comunidad,
    t.ruta,
    p.cod_ccaa AS cod,
    p.obligaciones_eur_hab_real,
    p.creditos_iniciales_eur_hab_real,
    p.ejecucion_inicial_pct,
    i.eur_hab_real AS gasto_id_eur_hab_real,
    i.pct_pib AS gasto_id_pct_pib,
    i.investigadores_1000ocup,
    CAST(p.anio AS INTEGER) AS anio,
    CAST(i.anio AS INTEGER) AS anio_ine,
    CAST(p.anio_base AS INTEGER) AS anio_base
FROM mother.ciencia_presupuesto_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
LEFT JOIN mother.empresas_id_ccaa i ON i.cod = p.cod_ccaa AND i.sector = 'Total'
    AND i.anio = (SELECT max(anio) FROM mother.empresas_id_ccaa WHERE cod <> '00' AND sector = 'Total' AND pct_pib IS NOT NULL)
WHERE p.grupo = 'Total I+D+I' AND p.partida = 'Total'
  AND p.anio = (SELECT max(anio) FROM mother.ciencia_presupuesto_ccaa WHERE NOT es_provisional)
ORDER BY p.obligaciones_eur_hab_real DESC
```

Regions also fund research from their own budgets, mainly through universities (general university funds are counted here) and their innovation agencies. In {ccaa[0]?.anio}, {ccaa[0]?.comunidad} spent {formatNumber(ccaa[0]?.obligaciones_eur_hab_real, 0)} € per inhabitant on R&D&I from its budget and {ccaa.slice(-1)[0]?.comunidad} {formatNumber(ccaa.slice(-1)[0]?.obligaciones_eur_hab_real, 0)} € (euros of {ccaa[0]?.anio_base}, excluding European recovery funds). The table adds each region's total R&D spending, which includes that of companies and that paid for by the State.

<MapaEspana
    data={ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="obligaciones_eur_hab_real"
    valueFmt='#,##0" €"'
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry of Science"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'obligaciones_eur_hab_real', title: 'R&D&I budget spent, € per inhabitant', fmt: '#,##0'},
        {id: 'ejecucion_inicial_pct', title: '% of approved', fmt: '0.0'}
    ]}
/>

<BarChart
    data={ccaa}
    x=comunidad
    y=ejecucion_inicial_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Regional R&D&I budget spent, % of the approved amount ({ccaa[0]?.anio})"
/>

<DataTable data={ccaa} rows=20 link=ruta>
    <Column id=comunidad title="Region"/>
    <Column id=creditos_iniciales_eur_hab_real title="Approved budget (€/inhab.)" fmt='#,##0'/>
    <Column id=obligaciones_eur_hab_real title="Budget spent (€/inhab.)" fmt='#,##0'/>
    <Column id=ejecucion_inicial_pct title="% spent" fmt='0.0'/>
    <Column id=gasto_id_eur_hab_real title="Total R&D spending (€/inhab.)" fmt='#,##0'/>
    <Column id=gasto_id_pct_pib title="Total R&D spending (% GDP)" fmt='0.00'/>
    <Column id=investigadores_1000ocup title="Researchers per 1,000 employed" fmt='0.0'/>
</DataTable>

---

## Sources and notes

- **R&D&I budget**: Ministry of Science, Innovation and Universities, Science, Technology and Innovation Information System, [Statistics on R&D&I budget appropriations](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi.html) for the [General State Administration](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age.html) (with execution data from the IGAE; includes autonomous bodies and agencies) and for the [autonomous communities](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age_ccaa.html) (without RRF funds; without Ceuta or Melilla). Initial and final appropriations and net recognised obligations, 2017 onwards; the last year is provisional.
- **Eurostat** (CC BY 4.0, compiled for Spain from the INE Survey on R&D Activities): R&D spending by source of funds [rd_e_gerdfund](https://ec.europa.eu/eurostat/databrowser/view/rd_e_gerdfund/default/table), government budget allocations for R&D [gba_nabsfin07](https://ec.europa.eu/eurostat/databrowser/view/gba_nabsfin07/default/table), researchers [rd_p_persocc](https://ec.europa.eu/eurostat/databrowser/view/rd_p_persocc/default/table) and [rd_p_perslf](https://ec.europa.eu/eurostat/databrowser/view/rd_p_perslf/default/table), patents [pat_ep_tot](https://ec.europa.eu/eurostat/databrowser/view/pat_ep_tot/default/table) (European Patent Office, applicant's country), doctorates [educ_uoe_grad02](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_grad02/default/table), high-technology exports [htec_si_exp4](https://ec.europa.eu/eurostat/databrowser/view/htec_si_exp4/default/table) and Community Innovation Survey [inn_cis11_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis11_bas/default/table), [inn_cis12_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis12_bas/default/table) and [inn_cis13_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis13_bas/default/table).
- **World Bank**, World Development Indicators: [scientific and technical journal articles](https://data.worldbank.org/indicator/IP.JRN.ARTC.SC) (National Science Foundation with Scopus data), CC BY 4.0.
- Total R&D spending by region: INE, Survey on R&D Activities, via Eurostat (table from the [Businesses, entrepreneurship and R&D](/en/economia/empresas) page).
- Constant euros: INE CPI for Spain and each country's harmonised index of consumer prices (Eurostat) in international comparisons. Per inhabitant: INE municipal register and Eurostat and World Bank population.
- **SpainFacts calculation**: spent versus approved in the R&D&I budget (recognised obligations over initial appropriations, separating financial and non-financial operations) and years of lag behind the EU (average pace over the last ten years and the year in which each country reached Spain's current level). Method, formulas and limitations in [docs/elaboracion-propia/ciencia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/ciencia.md).
- The State budget (Ministry of Science) and Eurostat's appropriations (GBARD) do not match: the former covers only the State and its bodies and records what was executed; the latter adds up State and regions and records only what was approved, using another method.
