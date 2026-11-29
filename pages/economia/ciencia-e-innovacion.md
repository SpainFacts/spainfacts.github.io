---
title: Ciencia e innovación
description: "Quién paga la investigación en España, cuánto presupuesto público de I+D+I se aprueba y cuánto se gasta de verdad, cuántos años lleva España de retraso frente a Europa, investigadores, doctorados, patentes, artículos científicos y empresas innovadoras."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

Cuánto investiga España, quién lo paga, cuánto del presupuesto público para investigación se gasta de verdad y qué sale de todo ello: investigadores, doctores, patentes, artículos científicos y empresas que innovan. Las cifras se dan en porcentaje del PIB, por habitante o, si son euros, descontada la inflación, y siempre frente a la Unión Europea. El gasto total en I+D por sector y por comunidad está también en [Empresas, emprendimiento e I+D](/economia/empresas).

<Grid cols=4>
    <KpiCard
        title="Gasto en I+D"
        value={retraso_ult[0]?.es_pct_pib}
        formattedValue="{formatNumber(retraso_ult[0]?.es_pct_pib, 2)} % del PIB"
        period="en {retraso_ult[0]?.anio} · UE-27: {formatNumber(retraso_ult[0]?.ue_pct_pib, 2)} % · objetivo europeo: 3 %"
        direction="positive-up"
        source="Eurostat / INE"
        sparklineData={retraso.map(d => ({...d, y: d.es_pct_pib}))}
    />
    <KpiCard
        title="Presupuesto de I+D+I gastado"
        value={pg46_ult[0]?.total_pct}
        formattedValue="{formatNumber(pg46_ult[0]?.total_pct, 1)} % de lo aprobado"
        period="Política de gasto 46 del Estado en {pg46_ult[0]?.anio} · préstamos: {formatNumber(pg46_ult[0]?.fin_pct, 1)} % · resto: {formatNumber(pg46_ult[0]?.nofin_pct, 1)} %"
        direction="positive-up"
        source="Elaboración propia con Ministerio de Ciencia / IGAE"
        sparklineData={pg46_total.filter(d => !d.es_provisional).map(d => ({...d, y: d.ejecucion_inicial_pct}))}
    />
    <KpiCard
        title="Investigadores"
        value={personal_ult[0]?.es}
        formattedValue="{formatNumber(personal_ult[0]?.es, 1)} por 1.000 ocupados"
        period="a jornada completa en {personal_ult[0]?.anio} · UE-27: {formatNumber(personal_ult[0]?.ue, 1)}"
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

## ¿Cuántos años de retraso lleva España frente a Europa?

```sql retraso_lineas
SELECT anio, 'España' AS serie, es_pct_pib AS pct_pib FROM ${retraso}
UNION ALL
SELECT anio, 'UE-27', ue_pct_pib FROM ${retraso}
UNION ALL
SELECT anio, 'Objetivo europeo (3 %)', 3.0 FROM ${retraso}
ORDER BY anio, serie
```

En {retraso_ult[0]?.anio}, España dedicó a investigación y desarrollo el {formatNumber(retraso_ult[0]?.es_pct_pib, 2)} % de su PIB, el {formatNumber(retraso_ult[0]?.es_sobre_ue_pct, 0)} % de lo que dedicó la media de la UE-27 ({formatNumber(retraso_ult[0]?.ue_pct_pib, 2)} %). La UE ya gastaba más que eso en 1995, el primer año de la serie europea: el retraso es de más de {retraso_ult[0]?.anios_retraso_minimo} años.

Elaboración propia: en los diez últimos años España ha subido una media de {formatNumber(retraso_ult[0]?.ritmo_es_pp_anual, 3)} puntos del PIB al año y la UE-27, {formatNumber(retraso_ult[0]?.ritmo_ue_pp_anual, 3)}. A ese ritmo, España tardaría **{formatNumber(retraso_ult[0]?.anios_hasta_ue_actual, 0)} años** en llegar al nivel que la UE tiene hoy, **{formatNumber(retraso_ult[0]?.anios_hasta_3pct, 0)} años** en llegar al objetivo europeo del 3 % y {formatNumber(retraso_ult[0]?.anios_hasta_alcanzar_ue, 0)} años en alcanzar a una UE que también sigue subiendo.

<LineChart
    data={retraso_lineas}
    x=anio
    y=pct_pib
    series=serie
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% del PIB"
    colorPalette={['#dc2626', '#94a3b8', '#1d4ed8']}
    title="Gasto en I+D en % del PIB: España, UE-27 y objetivo del 3 %"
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

¿Cuántos años hace que otros países gastaban lo que España gasta hoy? Portugal, por ejemplo, superó el {formatNumber(ventaja[0]?.espana_pct_pib, 2)} % del PIB en {ventaja_pt[0]?.anio_nivel_espana}, hace {ventaja_pt[0]?.anios_ventaja} años. Los países con «al menos» ya estaban por encima en su primer año con datos, así que su ventaja real es mayor.

<BarChart
    data={ventaja}
    x=pais
    y=anios_ventaja
    series=medida
    swapXY=true
    sort=false
    yFmt='0'
    colorPalette={['#1d4ed8', '#94a3b8']}
    title="Años desde que cada país gasta en I+D lo que España en {ventaja[0]?.anio} ({formatNumber(ventaja[0]?.espana_pct_pib, 2)} % del PIB)"
/>

## ¿Quién paga la investigación?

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

Una cosa es quién hace la investigación (empresas, universidades, organismos públicos) y otra quién la paga. En {fin_txt[0]?.anio}, las empresas pagaron el {formatNumber(fin_txt[0]?.es_emp_pct, 0)} % del gasto en I+D en España y el {formatNumber(fin_txt[0]?.ue_emp_pct, 0)} % en la UE-27. Por habitante, las empresas españolas pusieron {formatNumber(fin_txt[0]?.es_emp, 0)} € frente a {formatNumber(fin_txt[0]?.ue_emp, 0)} € de media en la UE, y las administraciones públicas {formatNumber(fin_txt[0]?.es_aapp, 0)} € frente a {formatNumber(fin_txt[0]?.ue_aapp, 0)} € (euros de {fin_txt[0]?.anio_base}). Los fondos de la Comisión Europea aportaron {formatNumber(fin_txt[0]?.es_ce, 0)} € por habitante en España y {formatNumber(fin_txt[0]?.ue_ce, 0)} € de media en la UE.

<BarChart
    data={fin_comp}
    x=pais
    y=gasto_eur_hab_real
    series=origen
    type=stacked
    swapXY=true
    yFmt='#,##0" €"'
    colorPalette={['#0f766e', '#1d4ed8', '#f59e0b', '#a855f7', '#94a3b8']}
    title="Gasto en I+D por habitante según quién lo paga, {fin_comp[0]?.anio} (euros de {fin_comp[0]?.anio_base})"
/>

<BarChart
    data={fin_es}
    x=anio
    y=gasto_pct_pib
    series=origen
    type=stacked
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% del PIB"
    colorPalette={['#0f766e', '#1d4ed8', '#f59e0b', '#a855f7', '#94a3b8']}
    title="Gasto en I+D en España según quién lo paga, % del PIB"
/>

## Presupuesto de I+D+I: ¿cuánto de lo aprobado se gasta?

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

La Política de gasto 46 «Investigación, desarrollo, innovación y digitalización» agrupa casi todo el dinero del Estado para I+D+I. Elaboración propia: en {pg46_ult[0]?.anio}, último ejercicio cerrado, se aprobaron {formatNumber(pg46_ult[0]?.aprobado, 0)} millones de euros ({formatNumber(pg46_ult[0]?.aprobado_hab, 0)} € por habitante) y se gastaron {formatNumber(pg46_ult[0]?.gastado, 0)} millones ({formatNumber(pg46_ult[0]?.gastado_hab, 0)} € por habitante), el **{formatNumber(pg46_ult[0]?.total_pct, 1)} %** de lo aprobado (euros de {pg46_ult[0]?.anio_base}).

La diferencia está sobre todo en los préstamos. El {formatNumber(pg46_ult[0]?.fin_peso_pct, 0)} % del presupuesto aprobado eran operaciones financieras (capítulo 8: préstamos a empresas y centros, y aportaciones de capital), que dependen de que alguien los pida y que en buena parte no se conceden. Entre {pg46_acum[0]?.desde} y {pg46_acum[0]?.hasta} se gastó el {formatNumber(pg46_acum[0]?.fin_pct, 1)} % de los préstamos aprobados y el {formatNumber(pg46_acum[0]?.nofin_pct, 1)} % de las subvenciones y el gasto directo. En total quedaron sin gastar {formatNumber(pg46_acum[0]?.sin_gastar / 1000, 1)} miles de millones de euros de lo aprobado, de ellos {formatNumber(pg46_acum[0]?.sin_gastar_fin / 1000, 1)} en préstamos.

<BarChart
    data={pg46_barras}
    x=ejercicio
    y=meur_real
    series=concepto
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="millones de euros"
    colorPalette={['#94a3b8', '#1d4ed8']}
    title="Política de gasto 46 del Estado: aprobado y gastado, millones de euros de {pg46[0]?.anio_base}"
/>

<LineChart
    data={pg46_lineas}
    x=ejercicio
    y=ejecucion_inicial_pct
    series=tipo
    sort=false
    yFmt='0"%"'
    yAxisTitle="% de lo aprobado"
    colorPalette={['#f59e0b', '#0f766e', '#1d4ed8']}
    title="Gastado en % de lo aprobado, por tipo de gasto"
/>

Desde 2021 el presupuesto creció con los fondos europeos de recuperación (MRR) y los presupuestos de 2024 y 2025 fueron prórrogas de los de 2023. En 2025 (dato provisional), con el presupuesto prorrogado, los préstamos ejecutados superaron a los inicialmente aprobados porque se añadieron créditos durante el año.

<DataTable data={pg46} rows=30>
    <Column id=ejercicio title="Año"/>
    <Column id=partida title="Partida"/>
    <Column id=creditos_iniciales_meur_real title="Aprobado (M€ reales)" fmt='#,##0'/>
    <Column id=creditos_definitivos_meur_real title="Definitivo (M€ reales)" fmt='#,##0'/>
    <Column id=obligaciones_meur_real title="Gastado (M€ reales)" fmt='#,##0'/>
    <Column id=ejecucion_inicial_pct title="% de lo aprobado" fmt='0.0'/>
    <Column id=ejecucion_pct title="% del definitivo" fmt='0.0'/>
</DataTable>

## ¿Cuánto reservan los presupuestos para I+D en Europa?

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

Eurostat compara los créditos que los presupuestos de todas las administraciones (Estado y comunidades) reservan para I+D con un mismo método en todos los países (GBARD). En {gbard_ult[0]?.anio}, España presupuestó el {formatNumber(gbard_ult[0]?.es_pib, 2)} % del PIB, {formatNumber(gbard_ult[0]?.es_hab, 0)} € por habitante, frente al {formatNumber(gbard_ult[0]?.ue_pib, 2)} % y {formatNumber(gbard_ult[0]?.ue_hab, 0)} € de la UE-27 (euros de {gbard[0]?.anio_base}, descontada la inflación de cada país). La I+D de defensa fue el {formatNumber(gbard_ult[0]?.es_def, 2)} % del PIB. Estas cifras son créditos aprobados, no gasto ejecutado.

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

## Las personas que investigan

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

En {personal_ult[0]?.anio} había en España {formatNumber(personal_ult[0]?.es, 1)} investigadores a jornada completa por cada 1.000 ocupados, frente a {formatNumber(personal_ult[0]?.ue, 1)} en la UE-27. La distancia está en las empresas: en las universidades y en las administraciones España está a la par o por encima de la media europea. Las mujeres son el {formatNumber(personal_ult[0]?.es_mujeres, 0)} % de quienes investigan en España y el {formatNumber(personal_ult[0]?.ue_mujeres, 0)} % en la UE.

<BarChart
    data={personal_sector}
    x=sector
    y=investigadores_por_1000_ocupados
    series=pais
    type=grouped
    yFmt='0.0'
    colorPalette={['#dc2626', '#94a3b8']}
    title="Investigadores (jornada completa) por 1.000 ocupados según dónde trabajan ({personal_sector[0]?.anio})"
/>

<LineChart
    data={personal_evol}
    x=anio
    y=investigadores_por_1000_ocupados
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="por 1.000 ocupados"
    title="Investigadores (jornada completa) por 1.000 ocupados"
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

En {doct_ult[0]?.anio} se doctoraron en España {formatNumber(doct_ult[0]?.es_total, 0)} personas, {formatNumber(doct_ult[0]?.es, 1)} por cada 100.000 habitantes, frente a {formatNumber(doct_ult[0]?.ue, 1)} en la UE-27. El {formatNumber(doct_ult[0]?.es_mujeres, 0)} % fueron mujeres. El pico de 2016 a 2018 coincide con el fin del plazo para leer tesis de los programas de doctorado anteriores a la reforma de 2011 (Real Decreto 99/2011).

<LineChart
    data={doctorados}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="por 100.000 habitantes"
    title="Nuevos doctores por 100.000 habitantes"
/>

## Resultados: patentes, artículos y alta tecnología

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

En {patentes_ult[0]?.anio}, empresas, universidades y centros de España pidieron {formatNumber(patentes_ult[0]?.es_total, 0)} patentes a la Oficina Europea de Patentes: {formatNumber(patentes_ult[0]?.es, 1)} por millón de habitantes, frente a {formatNumber(patentes_ult[0]?.ue, 1)} de media en la UE-27 y {formatNumber(patentes_ult[0]?.de, 1)} en Alemania.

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

En publicaciones, en cambio, España está en la media europea: en {art_ult[0]?.anio} sus investigadores firmaron {formatNumber(art_ult[0]?.es_total, 0)} artículos en revistas científicas y técnicas, {formatNumber(art_ult[0]?.es, 0)} por millón de habitantes, frente a {formatNumber(art_ult[0]?.ue, 0)} en la UE-27. El indicador cuenta artículos, no su impacto.

<LineChart
    data={articulos}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="por millón de habitantes"
    title="Artículos científicos y técnicos por millón de habitantes"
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

Los productos de alta tecnología (aeronáutica, farmacia, electrónica, instrumentos científicos...) fueron en {alta_ult[0]?.anio} el {formatNumber(alta_ult[0]?.es, 1)} % de las exportaciones de España y el {formatNumber(alta_ult[0]?.ue, 1)} % de las de la UE-27. Las exportaciones por sector están en [Comercio exterior](/economia/comercio-exterior).

<LineChart
    data={alta_tec}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de las exportaciones"
    title="Exportaciones de alta tecnología, % de las exportaciones"
/>

## ¿Cuántas empresas innovan?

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

La encuesta europea de innovación pregunta a las empresas de 10 o más asalariados si en los tres años anteriores han tenido alguna actividad innovadora (nuevos productos o procesos, I+D propia o comprada...). En la ola de {innova_txt[0]?.anio}, contestó que sí el {formatNumber(innova_txt[0]?.es, 1)} % de las empresas españolas y el {formatNumber(innova_txt[0]?.ue, 1)} % de las europeas. Entre las grandes la distancia es pequeña ({formatNumber(innova_txt[0]?.es_gr, 1)} % frente a {formatNumber(innova_txt[0]?.ue_gr, 1)} %); entre las de 10 a 49 asalariados, que son la mayoría, es grande ({formatNumber(innova_txt[0]?.es_peq, 1)} % frente a {formatNumber(innova_txt[0]?.ue_peq, 1)} %).

<BarChart
    data={innova}
    x=tamano
    y=valor
    series=pais
    type=grouped
    sort=false
    yFmt='0"%"'
    title="Empresas con actividad innovadora por tamaño, % ({innova[0]?.anio})"
/>

## Por comunidad autónoma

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

Las comunidades también financian investigación con sus presupuestos, sobre todo a través de las universidades (los fondos generales universitarios cuentan aquí) y de sus agencias de innovación. En {ccaa[0]?.anio}, {ccaa[0]?.comunidad} gastó en I+D+I {formatNumber(ccaa[0]?.obligaciones_eur_hab_real, 0)} € por habitante con su presupuesto y {ccaa.slice(-1)[0]?.comunidad}, {formatNumber(ccaa.slice(-1)[0]?.obligaciones_eur_hab_real, 0)} € (euros de {ccaa[0]?.anio_base}, sin fondos europeos de recuperación). La tabla añade el gasto total en I+D de cada comunidad, que incluye el de las empresas y el que paga el Estado.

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
        {id: 'obligaciones_eur_hab_real', title: 'Presupuesto de I+D+I gastado, € por habitante', fmt: '#,##0'},
        {id: 'ejecucion_inicial_pct', title: '% de lo aprobado', fmt: '0.0'}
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
    title="Presupuesto autonómico de I+D+I gastado, % de lo aprobado ({ccaa[0]?.anio})"
/>

<DataTable data={ccaa} rows=20 link=ruta>
    <Column id=comunidad title="Comunidad"/>
    <Column id=creditos_iniciales_eur_hab_real title="Presupuesto aprobado (€/hab.)" fmt='#,##0'/>
    <Column id=obligaciones_eur_hab_real title="Presupuesto gastado (€/hab.)" fmt='#,##0'/>
    <Column id=ejecucion_inicial_pct title="% gastado" fmt='0.0'/>
    <Column id=gasto_id_eur_hab_real title="Gasto total en I+D (€/hab.)" fmt='#,##0'/>
    <Column id=gasto_id_pct_pib title="Gasto total en I+D (% PIB)" fmt='0.00'/>
    <Column id=investigadores_1000ocup title="Investigadores por 1.000 ocupados" fmt='0.0'/>
</DataTable>

---

## Fuentes y notas

- **Presupuesto de I+D+I**: Ministerio de Ciencia, Innovación y Universidades, Sistema de Información sobre Ciencia, Tecnología e Innovación, [Estadística de créditos presupuestarios de I+D+I](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi.html) de la [Administración General del Estado](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age.html) (con datos de ejecución de la IGAE; incluye organismos autónomos y agencias) y de las [comunidades autónomas](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age_ccaa.html) (sin fondos MRR; sin Ceuta ni Melilla). Créditos iniciales, definitivos y obligaciones reconocidas netas, 2017 en adelante; el último año es provisional.
- **Eurostat** (CC BY 4.0, elaborado con la Estadística sobre Actividades de I+D del INE en el caso de España): gasto en I+D por origen de los fondos [rd_e_gerdfund](https://ec.europa.eu/eurostat/databrowser/view/rd_e_gerdfund/default/table), créditos presupuestarios públicos para I+D [gba_nabsfin07](https://ec.europa.eu/eurostat/databrowser/view/gba_nabsfin07/default/table), investigadores [rd_p_persocc](https://ec.europa.eu/eurostat/databrowser/view/rd_p_persocc/default/table) y [rd_p_perslf](https://ec.europa.eu/eurostat/databrowser/view/rd_p_perslf/default/table), patentes [pat_ep_tot](https://ec.europa.eu/eurostat/databrowser/view/pat_ep_tot/default/table) (Oficina Europea de Patentes, país del solicitante), doctorados [educ_uoe_grad02](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_grad02/default/table), exportaciones de alta tecnología [htec_si_exp4](https://ec.europa.eu/eurostat/databrowser/view/htec_si_exp4/default/table) y encuesta comunitaria de innovación [inn_cis11_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis11_bas/default/table), [inn_cis12_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis12_bas/default/table) e [inn_cis13_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis13_bas/default/table).
- **Banco Mundial**, Indicadores del Desarrollo Mundial: [artículos científicos y técnicos](https://data.worldbank.org/indicator/IP.JRN.ARTC.SC) (National Science Foundation con datos de Scopus), CC BY 4.0.
- Gasto total en I+D por comunidad: INE, Estadística sobre Actividades de I+D, vía Eurostat (tabla de la página de [Empresas, emprendimiento e I+D](/economia/empresas)).
- Euros constantes: IPC del INE para España e índice de precios armonizado de cada país (Eurostat) en las comparaciones internacionales. Por habitante: padrón del INE y población de Eurostat y del Banco Mundial.
- **Elaboración propia**: lo gastado frente a lo aprobado en el presupuesto de I+D+I (obligaciones reconocidas entre créditos iniciales, separando operaciones financieras y no financieras) y los años de retraso frente a la UE (ritmo medio de los últimos diez años y año en que cada país alcanzó el nivel actual de España). Método, fórmulas y limitaciones en [docs/elaboracion-propia/ciencia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/ciencia.md).
- El presupuesto del Estado (Ministerio de Ciencia) y los créditos de Eurostat (GBARD) no coinciden: el primero es solo del Estado y sus organismos y recoge lo ejecutado; el segundo suma Estado y comunidades y recoge solo lo aprobado, con otro método.
