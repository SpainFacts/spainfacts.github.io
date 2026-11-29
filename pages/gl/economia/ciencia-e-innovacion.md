---
title: Ciencia e innovación
description: "Quen paga a investigación en España, canto orzamento público de I+D+I se aproba e canto se gasta de verdade, cantos anos de atraso leva España fronte a Europa, investigadores, doutoramentos, patentes, artigos científicos e empresas innovadoras."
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

# 🔬 Ciencia e innovación

Canto investiga España, quen o paga, canto do orzamento público para investigación se gasta de verdade e que sae de todo iso: investigadores, doutores, patentes, artigos científicos e empresas que innovan. As cifras danse en porcentaxe do PIB, por habitante ou, se son euros, descontada a inflación, e sempre fronte á Unión Europea. O gasto total en I+D por sector e por comunidade está tamén en [Empresas, emprendemento e I+D](/gl/economia/empresas).

<Grid cols=4>
    <KpiCard
        title="Gasto en I+D"
        value={retraso_ult[0]?.es_pct_pib}
        formattedValue="{formatNumber(retraso_ult[0]?.es_pct_pib, 2)} % do PIB"
        period="en {retraso_ult[0]?.anio} · UE-27: {formatNumber(retraso_ult[0]?.ue_pct_pib, 2)} % · obxectivo europeo: 3 %"
        direction="positive-up"
        source="Eurostat / INE"
        sparklineData={retraso.map(d => ({...d, y: d.es_pct_pib}))}
    />
    <KpiCard
        title="Orzamento de I+D+I gastado"
        value={pg46_ult[0]?.total_pct}
        formattedValue="{formatNumber(pg46_ult[0]?.total_pct, 1)} % do aprobado"
        period="Política de gasto 46 do Estado en {pg46_ult[0]?.anio} · préstamos: {formatNumber(pg46_ult[0]?.fin_pct, 1)} % · resto: {formatNumber(pg46_ult[0]?.nofin_pct, 1)} %"
        direction="positive-up"
        source="Elaboración propia con Ministerio de Ciencia / IGAE"
        sparklineData={pg46_total.filter(d => !d.es_provisional).map(d => ({...d, y: d.ejecucion_inicial_pct}))}
    />
    <KpiCard
        title="Investigadores"
        value={personal_ult[0]?.es}
        formattedValue="{formatNumber(personal_ult[0]?.es, 1)} por 1.000 ocupados"
        period="a xornada completa en {personal_ult[0]?.anio} · UE-27: {formatNumber(personal_ult[0]?.ue, 1)}"
        direction="positive-up"
        source="Eurostat / INE"
        sparklineData={personal_es.map(d => ({...d, y: d.investigadores_por_1000_ocupados}))}
    />
    <KpiCard
        title="Patentes europeas"
        value={patentes_ult[0]?.es}
        formattedValue="{formatNumber(patentes_ult[0]?.es, 1)} por millón de hab."
        period="solicitudes en {patentes_ult[0]?.anio} · UE-27: {formatNumber(patentes_ult[0]?.ue, 1)} · {formatNumber(patentes_ult[0]?.es_total, 0)} solicitudes"
        direction="positive-up"
        source="Eurostat / Oficina Europea de Patentes"
        sparklineData={patentes_es.map(d => ({...d, y: d.valor}))}
    />
</Grid>

## Cantos anos de atraso leva España fronte a Europa?

```sql retraso_lineas
SELECT anio, 'España' AS serie, es_pct_pib AS pct_pib FROM ${retraso}
UNION ALL
SELECT anio, 'UE-27', ue_pct_pib FROM ${retraso}
UNION ALL
SELECT anio, 'Objetivo europeo (3 %)', 3.0 FROM ${retraso}
ORDER BY anio, serie
```

En {retraso_ult[0]?.anio}, España dedicou a investigación e desenvolvemento o {formatNumber(retraso_ult[0]?.es_pct_pib, 2)} % do seu PIB, o {formatNumber(retraso_ult[0]?.es_sobre_ue_pct, 0)} % do que dedicou a media da UE-27 ({formatNumber(retraso_ult[0]?.ue_pct_pib, 2)} %). A UE xa gastaba máis ca iso en 1995, o primeiro ano da serie europea: o atraso é de máis de {retraso_ult[0]?.anios_retraso_minimo} anos.

Elaboración propia: nos dez últimos anos España subiu unha media de {formatNumber(retraso_ult[0]?.ritmo_es_pp_anual, 3)} puntos do PIB ao ano e a UE-27, {formatNumber(retraso_ult[0]?.ritmo_ue_pp_anual, 3)}. A ese ritmo, España tardaría **{formatNumber(retraso_ult[0]?.anios_hasta_ue_actual, 0)} anos** en chegar ao nivel que a UE ten hoxe, **{formatNumber(retraso_ult[0]?.anios_hasta_3pct, 0)} anos** en chegar ao obxectivo europeo do 3 % e {formatNumber(retraso_ult[0]?.anios_hasta_alcanzar_ue, 0)} anos en alcanzar unha UE que tamén segue subindo.

<LineChart
    data={retraso_lineas}
    x=anio
    y=pct_pib
    series=serie
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% do PIB"
    colorPalette={['#dc2626', '#94a3b8', '#1d4ed8']}
    title="Gasto en I+D en % do PIB: España, UE-27 e obxectivo do 3 %"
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

Cantos anos hai que outros países gastaban o que España gasta hoxe? Portugal, por exemplo, superou o {formatNumber(ventaja[0]?.espana_pct_pib, 2)} % do PIB en {ventaja_pt[0]?.anio_nivel_espana}, hai {ventaja_pt[0]?.anios_ventaja} anos. Os países marcados «al menos» (polo menos) xa estaban por riba no seu primeiro ano con datos, así que a súa vantaxe real é maior.

<BarChart
    data={ventaja}
    x=pais
    y=anios_ventaja
    series=medida
    swapXY=true
    sort=false
    yFmt='0'
    colorPalette={['#1d4ed8', '#94a3b8']}
    title="Anos desde que cada país gasta en I+D o que España en {ventaja[0]?.anio} ({formatNumber(ventaja[0]?.espana_pct_pib, 2)} % do PIB)"
/>

## Quen paga a investigación?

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

Unha cousa é quen fai a investigación (empresas, universidades, organismos públicos) e outra quen a paga. En {fin_txt[0]?.anio}, as empresas pagaron o {formatNumber(fin_txt[0]?.es_emp_pct, 0)} % do gasto en I+D en España e o {formatNumber(fin_txt[0]?.ue_emp_pct, 0)} % na UE-27. Por habitante, as empresas españolas puxeron {formatNumber(fin_txt[0]?.es_emp, 0)} € fronte a {formatNumber(fin_txt[0]?.ue_emp, 0)} € de media na UE, e as administracións públicas {formatNumber(fin_txt[0]?.es_aapp, 0)} € fronte a {formatNumber(fin_txt[0]?.ue_aapp, 0)} € (euros de {fin_txt[0]?.anio_base}). Os fondos da Comisión Europea achegaron {formatNumber(fin_txt[0]?.es_ce, 0)} € por habitante en España e {formatNumber(fin_txt[0]?.ue_ce, 0)} € de media na UE.

<BarChart
    data={fin_comp}
    x=pais
    y=gasto_eur_hab_real
    series=origen
    type=stacked
    swapXY=true
    yFmt='#,##0" €"'
    colorPalette={['#0f766e', '#1d4ed8', '#f59e0b', '#a855f7', '#94a3b8']}
    title="Gasto en I+D por habitante segundo quen o paga, {fin_comp[0]?.anio} (euros de {fin_comp[0]?.anio_base})"
/>

<BarChart
    data={fin_es}
    x=anio
    y=gasto_pct_pib
    series=origen
    type=stacked
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% do PIB"
    colorPalette={['#0f766e', '#1d4ed8', '#f59e0b', '#a855f7', '#94a3b8']}
    title="Gasto en I+D en España segundo quen o paga, % do PIB"
/>

## Orzamento de I+D+I: canto do aprobado se gasta?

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

A Política de gasto 46 «Investigación, desenvolvemento, innovación e dixitalización» agrupa case todo o diñeiro do Estado para I+D+I. Elaboración propia: en {pg46_ult[0]?.anio}, último exercicio pechado, aprobáronse {formatNumber(pg46_ult[0]?.aprobado, 0)} millóns de euros ({formatNumber(pg46_ult[0]?.aprobado_hab, 0)} € por habitante) e gastáronse {formatNumber(pg46_ult[0]?.gastado, 0)} millóns ({formatNumber(pg46_ult[0]?.gastado_hab, 0)} € por habitante), o **{formatNumber(pg46_ult[0]?.total_pct, 1)} %** do aprobado (euros de {pg46_ult[0]?.anio_base}).

A diferenza está sobre todo nos préstamos. O {formatNumber(pg46_ult[0]?.fin_peso_pct, 0)} % do orzamento aprobado eran operacións financeiras (capítulo 8: préstamos a empresas e centros, e achegas de capital), que dependen de que alguén os pida e que en boa parte non se conceden. Entre {pg46_acum[0]?.desde} e {pg46_acum[0]?.hasta} gastouse o {formatNumber(pg46_acum[0]?.fin_pct, 1)} % dos préstamos aprobados e o {formatNumber(pg46_acum[0]?.nofin_pct, 1)} % das subvencións e o gasto directo. En total quedaron sen gastar {formatNumber(pg46_acum[0]?.sin_gastar / 1000, 1)} miles de millóns de euros do aprobado, deles {formatNumber(pg46_acum[0]?.sin_gastar_fin / 1000, 1)} en préstamos.

<BarChart
    data={pg46_barras}
    x=ejercicio
    y=meur_real
    series=concepto
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="millóns de euros"
    colorPalette={['#94a3b8', '#1d4ed8']}
    title="Política de gasto 46 do Estado: aprobado e gastado, millóns de euros de {pg46[0]?.anio_base}"
/>

<LineChart
    data={pg46_lineas}
    x=ejercicio
    y=ejecucion_inicial_pct
    series=tipo
    sort=false
    yFmt='0"%"'
    yAxisTitle="% do aprobado"
    colorPalette={['#f59e0b', '#0f766e', '#1d4ed8']}
    title="Gastado en % do aprobado, por tipo de gasto"
/>

Desde 2021 o orzamento medrou cos fondos europeos de recuperación (MRR) e os orzamentos de 2024 e 2025 foron prórrogas dos de 2023. En 2025 (dato provisional), co orzamento prorrogado, os préstamos executados superaron os aprobados inicialmente porque se engadiron créditos durante o ano.

<DataTable data={pg46} rows=30>
    <Column id=ejercicio title="Ano"/>
    <Column id=partida title="Partida"/>
    <Column id=creditos_iniciales_meur_real title="Aprobado (M€ reais)" fmt='#,##0'/>
    <Column id=creditos_definitivos_meur_real title="Definitivo (M€ reais)" fmt='#,##0'/>
    <Column id=obligaciones_meur_real title="Gastado (M€ reais)" fmt='#,##0'/>
    <Column id=ejecucion_inicial_pct title="% do aprobado" fmt='0.0'/>
    <Column id=ejecucion_pct title="% do definitivo" fmt='0.0'/>
</DataTable>

## Canto reservan os orzamentos para I+D en Europa?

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

Eurostat compara os créditos que os orzamentos de todas as administracións (Estado e comunidades) reservan para I+D cun mesmo método en todos os países (GBARD). En {gbard_ult[0]?.anio}, España orzou o {formatNumber(gbard_ult[0]?.es_pib, 2)} % do PIB, {formatNumber(gbard_ult[0]?.es_hab, 0)} € por habitante, fronte ao {formatNumber(gbard_ult[0]?.ue_pib, 2)} % e {formatNumber(gbard_ult[0]?.ue_hab, 0)} € da UE-27 (euros de {gbard[0]?.anio_base}, descontada a inflación de cada país). A I+D de defensa foi o {formatNumber(gbard_ult[0]?.es_def, 2)} % do PIB. Estas cifras son créditos aprobados, non gasto executado.

<LineChart
    data={gbard}
    x=anio
    y=gbard_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante"
    title="Créditos públicos para I+D por habitante (euros de {gbard[0]?.anio_base})"
/>

## As persoas que investigan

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

En {personal_ult[0]?.anio} había en España {formatNumber(personal_ult[0]?.es, 1)} investigadores a xornada completa por cada 1.000 ocupados, fronte a {formatNumber(personal_ult[0]?.ue, 1)} na UE-27. A distancia está nas empresas: nas universidades e nas administracións España está á par ou por riba da media europea. As mulleres son o {formatNumber(personal_ult[0]?.es_mujeres, 0)} % de quen investiga en España e o {formatNumber(personal_ult[0]?.ue_mujeres, 0)} % na UE.

<BarChart
    data={personal_sector}
    x=sector
    y=investigadores_por_1000_ocupados
    series=pais
    type=grouped
    yFmt='0.0'
    colorPalette={['#dc2626', '#94a3b8']}
    title="Investigadores (xornada completa) por 1.000 ocupados segundo onde traballan ({personal_sector[0]?.anio})"
/>

<LineChart
    data={personal_evol}
    x=anio
    y=investigadores_por_1000_ocupados
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="por 1.000 ocupados"
    title="Investigadores (xornada completa) por 1.000 ocupados"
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

En {doct_ult[0]?.anio} doutoráronse en España {formatNumber(doct_ult[0]?.es_total, 0)} persoas, {formatNumber(doct_ult[0]?.es, 1)} por cada 100.000 habitantes, fronte a {formatNumber(doct_ult[0]?.ue, 1)} na UE-27. O {formatNumber(doct_ult[0]?.es_mujeres, 0)} % foron mulleres. O pico de 2016 a 2018 coincide co fin do prazo para ler teses dos programas de doutoramento anteriores á reforma de 2011 (Real decreto 99/2011).

<LineChart
    data={doctorados}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    title="Novos doutores por 100.000 habitantes"
/>

## Resultados: patentes, artigos e alta tecnoloxía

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

En {patentes_ult[0]?.anio}, empresas, universidades e centros de España pediron {formatNumber(patentes_ult[0]?.es_total, 0)} patentes á Oficina Europea de Patentes: {formatNumber(patentes_ult[0]?.es, 1)} por millón de habitantes, fronte a {formatNumber(patentes_ult[0]?.ue, 1)} de media na UE-27 e {formatNumber(patentes_ult[0]?.de, 1)} en Alemaña.

<BarChart
    data={patentes_paises}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    yFmt='0.0'
    colorPalette={['#94a3b8', '#dc2626', '#1d4ed8']}
    title="Solicitudes de patentes europeas por millón de habitantes ({patentes_paises[0]?.anio})"
/>

<LineChart
    data={patentes}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="por millón de habitantes"
    title="Solicitudes de patentes europeas por millón de habitantes"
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

En publicacións, en cambio, España está na media europea: en {art_ult[0]?.anio} os seus investigadores asinaron {formatNumber(art_ult[0]?.es_total, 0)} artigos en revistas científicas e técnicas, {formatNumber(art_ult[0]?.es, 0)} por millón de habitantes, fronte a {formatNumber(art_ult[0]?.ue, 0)} na UE-27. O indicador conta artigos, non o seu impacto.

<LineChart
    data={articulos}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="por millón de habitantes"
    title="Artigos científicos e técnicos por millón de habitantes"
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

Os produtos de alta tecnoloxía (aeronáutica, farmacia, electrónica, instrumentos científicos...) foron en {alta_ult[0]?.anio} o {formatNumber(alta_ult[0]?.es, 1)} % das exportacións de España e o {formatNumber(alta_ult[0]?.ue, 1)} % das da UE-27. As exportacións por sector están en [Comercio exterior](/gl/economia/comercio-exterior).

<LineChart
    data={alta_tec}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% das exportacións"
    title="Exportacións de alta tecnoloxía, % das exportacións"
/>

## Cantas empresas innovan?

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

A enquisa europea de innovación pregunta ás empresas de 10 ou máis asalariados se nos tres anos anteriores tiveron algunha actividade innovadora (novos produtos ou procesos, I+D propia ou comprada...). Na onda de {innova_txt[0]?.anio}, contestou que si o {formatNumber(innova_txt[0]?.es, 1)} % das empresas españolas e o {formatNumber(innova_txt[0]?.ue, 1)} % das europeas. Entre as grandes a distancia é pequena ({formatNumber(innova_txt[0]?.es_gr, 1)} % fronte a {formatNumber(innova_txt[0]?.ue_gr, 1)} %); entre as de 10 a 49 asalariados, que son a maioría, é grande ({formatNumber(innova_txt[0]?.es_peq, 1)} % fronte a {formatNumber(innova_txt[0]?.ue_peq, 1)} %).

<BarChart
    data={innova}
    x=tamano
    y=valor
    series=pais
    type=grouped
    sort=false
    yFmt='0"%"'
    title="Empresas con actividade innovadora por tamaño, % ({innova[0]?.anio})"
/>

## Por comunidade autónoma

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

As comunidades tamén financian investigación cos seus orzamentos, sobre todo a través das universidades (os fondos xerais universitarios contan aquí) e das súas axencias de innovación. En {ccaa[0]?.anio}, {ccaa[0]?.comunidad} gastou en I+D+I {formatNumber(ccaa[0]?.obligaciones_eur_hab_real, 0)} € por habitante co seu orzamento e {ccaa.slice(-1)[0]?.comunidad}, {formatNumber(ccaa.slice(-1)[0]?.obligaciones_eur_hab_real, 0)} € (euros de {ccaa[0]?.anio_base}, sen fondos europeos de recuperación). A táboa engade o gasto total en I+D de cada comunidade, que inclúe o das empresas e o que paga o Estado.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Ciencia"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'obligaciones_eur_hab_real', title: 'Orzamento de I+D+I gastado, € por habitante', fmt: '#,##0'},
        {id: 'ejecucion_inicial_pct', title: '% do aprobado', fmt: '0.0'}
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
    title="Orzamento autonómico de I+D+I gastado, % do aprobado ({ccaa[0]?.anio})"
/>

<DataTable data={ccaa} rows=20 link=ruta>
    <Column id=comunidad title="Comunidade"/>
    <Column id=creditos_iniciales_eur_hab_real title="Orzamento aprobado (€/hab.)" fmt='#,##0'/>
    <Column id=obligaciones_eur_hab_real title="Orzamento gastado (€/hab.)" fmt='#,##0'/>
    <Column id=ejecucion_inicial_pct title="% gastado" fmt='0.0'/>
    <Column id=gasto_id_eur_hab_real title="Gasto total en I+D (€/hab.)" fmt='#,##0'/>
    <Column id=gasto_id_pct_pib title="Gasto total en I+D (% PIB)" fmt='0.00'/>
    <Column id=investigadores_1000ocup title="Investigadores por 1.000 ocupados" fmt='0.0'/>
</DataTable>

---

## Fontes e notas

- **Orzamento de I+D+I**: Ministerio de Ciencia, Innovación e Universidades, Sistema de Información sobre Ciencia, Tecnoloxía e Innovación, [Estatística de créditos orzamentarios de I+D+I](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi.html) da [Administración Xeral do Estado](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age.html) (con datos de execución da IGAE; inclúe organismos autónomos e axencias) e das [comunidades autónomas](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age_ccaa.html) (sen fondos MRR; sen Ceuta nin Melilla). Créditos iniciais, definitivos e obrigas recoñecidas netas, de 2017 en diante; o último ano é provisional.
- **Eurostat** (CC BY 4.0, elaborado coa Estatística sobre Actividades de I+D do INE no caso de España): gasto en I+D por orixe dos fondos [rd_e_gerdfund](https://ec.europa.eu/eurostat/databrowser/view/rd_e_gerdfund/default/table), créditos orzamentarios públicos para I+D [gba_nabsfin07](https://ec.europa.eu/eurostat/databrowser/view/gba_nabsfin07/default/table), investigadores [rd_p_persocc](https://ec.europa.eu/eurostat/databrowser/view/rd_p_persocc/default/table) e [rd_p_perslf](https://ec.europa.eu/eurostat/databrowser/view/rd_p_perslf/default/table), patentes [pat_ep_tot](https://ec.europa.eu/eurostat/databrowser/view/pat_ep_tot/default/table) (Oficina Europea de Patentes, país do solicitante), doutoramentos [educ_uoe_grad02](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_grad02/default/table), exportacións de alta tecnoloxía [htec_si_exp4](https://ec.europa.eu/eurostat/databrowser/view/htec_si_exp4/default/table) e enquisa comunitaria de innovación [inn_cis11_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis11_bas/default/table), [inn_cis12_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis12_bas/default/table) e [inn_cis13_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis13_bas/default/table).
- **Banco Mundial**, Indicadores do Desenvolvemento Mundial: [artigos científicos e técnicos](https://data.worldbank.org/indicator/IP.JRN.ARTC.SC) (National Science Foundation con datos de Scopus), CC BY 4.0.
- Gasto total en I+D por comunidade: INE, Estatística sobre Actividades de I+D, vía Eurostat (táboa da páxina de [Empresas, emprendemento e I+D](/gl/economia/empresas)).
- Euros constantes: IPC do INE para España e índice de prezos harmonizado de cada país (Eurostat) nas comparacións internacionais. Por habitante: padrón do INE e poboación de Eurostat e do Banco Mundial.
- **Elaboración propia**: o gastado fronte ao aprobado no orzamento de I+D+I (obrigas recoñecidas entre créditos iniciais, separando operacións financeiras e non financeiras) e os anos de atraso fronte á UE (ritmo medio dos últimos dez anos e ano en que cada país chegou ao nivel actual de España). Método, fórmulas e limitacións en [docs/elaboracion-propia/ciencia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/ciencia.md).
- O orzamento do Estado (Ministerio de Ciencia) e os créditos de Eurostat (GBARD) non coinciden: o primeiro é só do Estado e os seus organismos e recolle o executado; o segundo suma Estado e comunidades e recolle só o aprobado, con outro método.
