---
title: Ciència i innovació
description: "Qui paga la recerca a Espanya, quant pressupost públic d'R+D+I s'aprova i quant se'n gasta de veritat, quants anys de retard porta Espanya respecte d'Europa, investigadors, doctorats, patents, articles científics i empreses innovadores."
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

# 🔬 Ciència i innovació

Quanta recerca fa Espanya, qui la paga, quant del pressupost públic per a recerca es gasta de veritat i què en surt: investigadors, doctors, patents, articles científics i empreses que innoven. Les xifres es donen en percentatge del PIB, per habitant o, si són euros, descomptada la inflació, i sempre davant de la Unió Europea. La despesa total en R+D per sector i per comunitat també és a [Empreses, emprenedoria i R+D](/ca/economia/empresas).

<Grid cols=4>
    <KpiCard
        title="Despesa en R+D"
        value={retraso_ult[0]?.es_pct_pib}
        formattedValue="{formatNumber(retraso_ult[0]?.es_pct_pib, 2)} % del PIB"
        period="el {retraso_ult[0]?.anio} · UE-27: {formatNumber(retraso_ult[0]?.ue_pct_pib, 2)} % · objectiu europeu: 3 %"
        direction="positive-up"
        source="Eurostat / INE"
        sparklineData={retraso.map(d => ({...d, y: d.es_pct_pib}))}
    />
    <KpiCard
        title="Pressupost d'R+D+I gastat"
        value={pg46_ult[0]?.total_pct}
        formattedValue="{formatNumber(pg46_ult[0]?.total_pct, 1)} % del que s'ha aprovat"
        period="Política de despesa 46 de l'Estat el {pg46_ult[0]?.anio} · préstecs: {formatNumber(pg46_ult[0]?.fin_pct, 1)} % · resta: {formatNumber(pg46_ult[0]?.nofin_pct, 1)} %"
        direction="positive-up"
        source="Elaboració pròpia amb Ministeri de Ciència / IGAE"
        sparklineData={pg46_total.filter(d => !d.es_provisional).map(d => ({...d, y: d.ejecucion_inicial_pct}))}
    />
    <KpiCard
        title="Investigadors"
        value={personal_ult[0]?.es}
        formattedValue="{formatNumber(personal_ult[0]?.es, 1)} per 1.000 ocupats"
        period="a jornada completa el {personal_ult[0]?.anio} · UE-27: {formatNumber(personal_ult[0]?.ue, 1)}"
        direction="positive-up"
        source="Eurostat / INE"
        sparklineData={personal_es.map(d => ({...d, y: d.investigadores_por_1000_ocupados}))}
    />
    <KpiCard
        title="Patents europees"
        value={patentes_ult[0]?.es}
        formattedValue="{formatNumber(patentes_ult[0]?.es, 1)} per milió d'hab."
        period="sol·licituds el {patentes_ult[0]?.anio} · UE-27: {formatNumber(patentes_ult[0]?.ue, 1)} · {formatNumber(patentes_ult[0]?.es_total, 0)} sol·licituds"
        direction="positive-up"
        source="Eurostat / Oficina Europea de Patents"
        sparklineData={patentes_es.map(d => ({...d, y: d.valor}))}
    />
</Grid>

## Quants anys de retard porta Espanya respecte d'Europa?

```sql retraso_lineas
SELECT anio, 'España' AS serie, es_pct_pib AS pct_pib FROM ${retraso}
UNION ALL
SELECT anio, 'UE-27', ue_pct_pib FROM ${retraso}
UNION ALL
SELECT anio, 'Objetivo europeo (3 %)', 3.0 FROM ${retraso}
ORDER BY anio, serie
```

El {retraso_ult[0]?.anio}, Espanya va dedicar a recerca i desenvolupament el {formatNumber(retraso_ult[0]?.es_pct_pib, 2)} % del seu PIB, el {formatNumber(retraso_ult[0]?.es_sobre_ue_pct, 0)} % del que va dedicar la mitjana de la UE-27 ({formatNumber(retraso_ult[0]?.ue_pct_pib, 2)} %). La UE ja gastava més que això el 1995, el primer any de la sèrie europea: el retard és de més de {retraso_ult[0]?.anios_retraso_minimo} anys.

Elaboració pròpia: en els deu darrers anys Espanya ha pujat una mitjana de {formatNumber(retraso_ult[0]?.ritmo_es_pp_anual, 3)} punts del PIB l'any i la UE-27, {formatNumber(retraso_ult[0]?.ritmo_ue_pp_anual, 3)}. A aquest ritme, Espanya trigaria **{formatNumber(retraso_ult[0]?.anios_hasta_ue_actual, 0)} anys** a arribar al nivell que la UE té avui, **{formatNumber(retraso_ult[0]?.anios_hasta_3pct, 0)} anys** a arribar a l'objectiu europeu del 3 % i {formatNumber(retraso_ult[0]?.anios_hasta_alcanzar_ue, 0)} anys a atrapar una UE que també continua pujant.

<LineChart
    data={retraso_lineas}
    x=anio
    y=pct_pib
    series=serie
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% del PIB"
    colorPalette={['#dc2626', '#94a3b8', '#1d4ed8']}
    title="Despesa en R+D en % del PIB: Espanya, UE-27 i objectiu del 3 %"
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

Quants anys fa que altres països gastaven el que Espanya gasta avui? Portugal, per exemple, va superar el {formatNumber(ventaja[0]?.espana_pct_pib, 2)} % del PIB el {ventaja_pt[0]?.anio_nivel_espana}, fa {ventaja_pt[0]?.anios_ventaja} anys. Els països marcats «al menos» (almenys) ja hi eren per sobre el seu primer any amb dades, així que el seu avantatge real és més gran.

<BarChart
    data={ventaja}
    x=pais
    y=anios_ventaja
    series=medida
    swapXY=true
    sort=false
    yFmt='0'
    colorPalette={['#1d4ed8', '#94a3b8']}
    title="Anys des que cada país gasta en R+D el que Espanya el {ventaja[0]?.anio} ({formatNumber(ventaja[0]?.espana_pct_pib, 2)} % del PIB)"
/>

## Qui paga la recerca?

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

Una cosa és qui fa la recerca (empreses, universitats, organismes públics) i una altra qui la paga. El {fin_txt[0]?.anio}, les empreses van pagar el {formatNumber(fin_txt[0]?.es_emp_pct, 0)} % de la despesa en R+D a Espanya i el {formatNumber(fin_txt[0]?.ue_emp_pct, 0)} % a la UE-27. Per habitant, les empreses espanyoles van posar {formatNumber(fin_txt[0]?.es_emp, 0)} € davant de {formatNumber(fin_txt[0]?.ue_emp, 0)} € de mitjana a la UE, i les administracions públiques {formatNumber(fin_txt[0]?.es_aapp, 0)} € davant de {formatNumber(fin_txt[0]?.ue_aapp, 0)} € (euros de {fin_txt[0]?.anio_base}). Els fons de la Comissió Europea van aportar {formatNumber(fin_txt[0]?.es_ce, 0)} € per habitant a Espanya i {formatNumber(fin_txt[0]?.ue_ce, 0)} € de mitjana a la UE.

<BarChart
    data={fin_comp}
    x=pais
    y=gasto_eur_hab_real
    series=origen
    type=stacked
    swapXY=true
    yFmt='#,##0" €"'
    colorPalette={['#0f766e', '#1d4ed8', '#f59e0b', '#a855f7', '#94a3b8']}
    title="Despesa en R+D per habitant segons qui la paga, {fin_comp[0]?.anio} (euros de {fin_comp[0]?.anio_base})"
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
    title="Despesa en R+D a Espanya segons qui la paga, % del PIB"
/>

## Pressupost d'R+D+I: quant del que s'aprova es gasta?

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

La Política de despesa 46 «Recerca, desenvolupament, innovació i digitalització» agrupa gairebé tots els diners de l'Estat per a R+D+I. Elaboració pròpia: el {pg46_ult[0]?.anio}, darrer exercici tancat, es van aprovar {formatNumber(pg46_ult[0]?.aprobado, 0)} milions d'euros ({formatNumber(pg46_ult[0]?.aprobado_hab, 0)} € per habitant) i se'n van gastar {formatNumber(pg46_ult[0]?.gastado, 0)} milions ({formatNumber(pg46_ult[0]?.gastado_hab, 0)} € per habitant), el **{formatNumber(pg46_ult[0]?.total_pct, 1)} %** del que s'havia aprovat (euros de {pg46_ult[0]?.anio_base}).

La diferència és sobretot en els préstecs. El {formatNumber(pg46_ult[0]?.fin_peso_pct, 0)} % del pressupost aprovat eren operacions financeres (capítol 8: préstecs a empreses i centres, i aportacions de capital), que depenen que algú els demani i que en bona part no es concedeixen. Entre el {pg46_acum[0]?.desde} i el {pg46_acum[0]?.hasta} es va gastar el {formatNumber(pg46_acum[0]?.fin_pct, 1)} % dels préstecs aprovats i el {formatNumber(pg46_acum[0]?.nofin_pct, 1)} % de les subvencions i la despesa directa. En total van quedar sense gastar {formatNumber(pg46_acum[0]?.sin_gastar / 1000, 1)} milers de milions d'euros del que s'havia aprovat, dels quals {formatNumber(pg46_acum[0]?.sin_gastar_fin / 1000, 1)} en préstecs.

<BarChart
    data={pg46_barras}
    x=ejercicio
    y=meur_real
    series=concepto
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="milions d'euros"
    colorPalette={['#94a3b8', '#1d4ed8']}
    title="Política de despesa 46 de l'Estat: aprovat i gastat, milions d'euros de {pg46[0]?.anio_base}"
/>

<LineChart
    data={pg46_lineas}
    x=ejercicio
    y=ejecucion_inicial_pct
    series=tipo
    sort=false
    yFmt='0"%"'
    yAxisTitle="% del que s'ha aprovat"
    colorPalette={['#f59e0b', '#0f766e', '#1d4ed8']}
    title="Gastat en % del que s'ha aprovat, per tipus de despesa"
/>

Des del 2021 el pressupost va créixer amb els fons europeus de recuperació (MRR) i els pressupostos del 2024 i el 2025 van ser pròrrogues dels del 2023. El 2025 (dada provisional), amb el pressupost prorrogat, els préstecs executats van superar els aprovats inicialment perquè s'hi van afegir crèdits durant l'any.

<DataTable data={pg46} rows=30>
    <Column id=ejercicio title="Any"/>
    <Column id=partida title="Partida"/>
    <Column id=creditos_iniciales_meur_real title="Aprovat (M€ reals)" fmt='#,##0'/>
    <Column id=creditos_definitivos_meur_real title="Definitiu (M€ reals)" fmt='#,##0'/>
    <Column id=obligaciones_meur_real title="Gastat (M€ reals)" fmt='#,##0'/>
    <Column id=ejecucion_inicial_pct title="% de l'aprovat" fmt='0.0'/>
    <Column id=ejecucion_pct title="% del definitiu" fmt='0.0'/>
</DataTable>

## Quant reserven els pressupostos per a R+D a Europa?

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

Eurostat compara els crèdits que els pressupostos de totes les administracions (Estat i comunitats) reserven per a R+D amb un mateix mètode a tots els països (GBARD). El {gbard_ult[0]?.anio}, Espanya va pressupostar el {formatNumber(gbard_ult[0]?.es_pib, 2)} % del PIB, {formatNumber(gbard_ult[0]?.es_hab, 0)} € per habitant, davant del {formatNumber(gbard_ult[0]?.ue_pib, 2)} % i {formatNumber(gbard_ult[0]?.ue_hab, 0)} € de la UE-27 (euros de {gbard[0]?.anio_base}, descomptada la inflació de cada país). L'R+D de defensa va ser el {formatNumber(gbard_ult[0]?.es_def, 2)} % del PIB. Aquestes xifres són crèdits aprovats, no despesa executada.

<LineChart
    data={gbard}
    x=anio
    y=gbard_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant"
    title="Crèdits públics per a R+D per habitant (euros de {gbard[0]?.anio_base})"
/>

## Les persones que investiguen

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

El {personal_ult[0]?.anio} hi havia a Espanya {formatNumber(personal_ult[0]?.es, 1)} investigadors a jornada completa per cada 1.000 ocupats, davant de {formatNumber(personal_ult[0]?.ue, 1)} a la UE-27. La distància és a les empreses: a les universitats i a les administracions Espanya està a la par o per sobre de la mitjana europea. Les dones són el {formatNumber(personal_ult[0]?.es_mujeres, 0)} % de qui investiga a Espanya i el {formatNumber(personal_ult[0]?.ue_mujeres, 0)} % a la UE.

<BarChart
    data={personal_sector}
    x=sector
    y=investigadores_por_1000_ocupados
    series=pais
    type=grouped
    yFmt='0.0'
    colorPalette={['#dc2626', '#94a3b8']}
    title="Investigadors (jornada completa) per 1.000 ocupats segons on treballen ({personal_sector[0]?.anio})"
/>

<LineChart
    data={personal_evol}
    x=anio
    y=investigadores_por_1000_ocupados
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="per 1.000 ocupats"
    title="Investigadors (jornada completa) per 1.000 ocupats"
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

El {doct_ult[0]?.anio} es van doctorar a Espanya {formatNumber(doct_ult[0]?.es_total, 0)} persones, {formatNumber(doct_ult[0]?.es, 1)} per cada 100.000 habitants, davant de {formatNumber(doct_ult[0]?.ue, 1)} a la UE-27. El {formatNumber(doct_ult[0]?.es_mujeres, 0)} % van ser dones. El pic del 2016 al 2018 coincideix amb el final del termini per llegir tesis dels programes de doctorat anteriors a la reforma del 2011 (Reial decret 99/2011).

<LineChart
    data={doctorados}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="per 100.000 habitants"
    title="Nous doctors per 100.000 habitants"
/>

## Resultats: patents, articles i alta tecnologia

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

El {patentes_ult[0]?.anio}, empreses, universitats i centres d'Espanya van demanar {formatNumber(patentes_ult[0]?.es_total, 0)} patents a l'Oficina Europea de Patents: {formatNumber(patentes_ult[0]?.es, 1)} per milió d'habitants, davant de {formatNumber(patentes_ult[0]?.ue, 1)} de mitjana a la UE-27 i {formatNumber(patentes_ult[0]?.de, 1)} a Alemanya.

<BarChart
    data={patentes_paises}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    yFmt='0.0'
    colorPalette={['#94a3b8', '#dc2626', '#1d4ed8']}
    title="Sol·licituds de patents europees per milió d'habitants ({patentes_paises[0]?.anio})"
/>

<LineChart
    data={patentes}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="per milió d'habitants"
    title="Sol·licituds de patents europees per milió d'habitants"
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

En publicacions, en canvi, Espanya és a la mitjana europea: el {art_ult[0]?.anio} els seus investigadors van signar {formatNumber(art_ult[0]?.es_total, 0)} articles en revistes científiques i tècniques, {formatNumber(art_ult[0]?.es, 0)} per milió d'habitants, davant de {formatNumber(art_ult[0]?.ue, 0)} a la UE-27. L'indicador compta articles, no el seu impacte.

<LineChart
    data={articulos}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="per milió d'habitants"
    title="Articles científics i tècnics per milió d'habitants"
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

Els productes d'alta tecnologia (aeronàutica, farmàcia, electrònica, instruments científics...) van ser el {alta_ult[0]?.anio} el {formatNumber(alta_ult[0]?.es, 1)} % de les exportacions d'Espanya i el {formatNumber(alta_ult[0]?.ue, 1)} % de les de la UE-27. Les exportacions per sector són a [Comerç exterior](/ca/economia/comercio-exterior).

<LineChart
    data={alta_tec}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de les exportacions"
    title="Exportacions d'alta tecnologia, % de les exportacions"
/>

## Quantes empreses innoven?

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

L'enquesta europea d'innovació pregunta a les empreses de 10 o més assalariats si en els tres anys anteriors han tingut alguna activitat innovadora (nous productes o processos, R+D pròpia o comprada...). En l'onada del {innova_txt[0]?.anio}, va contestar que sí el {formatNumber(innova_txt[0]?.es, 1)} % de les empreses espanyoles i el {formatNumber(innova_txt[0]?.ue, 1)} % de les europees. Entre les grans la distància és petita ({formatNumber(innova_txt[0]?.es_gr, 1)} % davant de {formatNumber(innova_txt[0]?.ue_gr, 1)} %); entre les de 10 a 49 assalariats, que són la majoria, és gran ({formatNumber(innova_txt[0]?.es_peq, 1)} % davant de {formatNumber(innova_txt[0]?.ue_peq, 1)} %).

<BarChart
    data={innova}
    x=tamano
    y=valor
    series=pais
    type=grouped
    sort=false
    yFmt='0"%"'
    title="Empreses amb activitat innovadora per mida, % ({innova[0]?.anio})"
/>

## Per comunitat autònoma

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

Les comunitats també financen recerca amb els seus pressupostos, sobretot a través de les universitats (els fons generals universitaris hi compten) i de les seves agències d'innovació. El {ccaa[0]?.anio}, {ccaa[0]?.comunidad} va gastar en R+D+I {formatNumber(ccaa[0]?.obligaciones_eur_hab_real, 0)} € per habitant amb el seu pressupost i {ccaa.slice(-1)[0]?.comunidad}, {formatNumber(ccaa.slice(-1)[0]?.obligaciones_eur_hab_real, 0)} € (euros de {ccaa[0]?.anio_base}, sense fons europeus de recuperació). La taula hi afegeix la despesa total en R+D de cada comunitat, que inclou la de les empreses i la que paga l'Estat.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri de Ciència"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'obligaciones_eur_hab_real', title: "Pressupost d'R+D+I gastat, € per habitant", fmt: '#,##0'},
        {id: 'ejecucion_inicial_pct', title: "% de l'aprovat", fmt: '0.0'}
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
    title="Pressupost autonòmic d'R+D+I gastat, % del que s'ha aprovat ({ccaa[0]?.anio})"
/>

<DataTable data={ccaa} rows=20 link=ruta>
    <Column id=comunidad title="Comunitat"/>
    <Column id=creditos_iniciales_eur_hab_real title="Pressupost aprovat (€/hab.)" fmt='#,##0'/>
    <Column id=obligaciones_eur_hab_real title="Pressupost gastat (€/hab.)" fmt='#,##0'/>
    <Column id=ejecucion_inicial_pct title="% gastat" fmt='0.0'/>
    <Column id=gasto_id_eur_hab_real title="Despesa total en R+D (€/hab.)" fmt='#,##0'/>
    <Column id=gasto_id_pct_pib title="Despesa total en R+D (% PIB)" fmt='0.00'/>
    <Column id=investigadores_1000ocup title="Investigadors per 1.000 ocupats" fmt='0.0'/>
</DataTable>

---

## Fonts i notes

- **Pressupost d'R+D+I**: Ministeri de Ciència, Innovació i Universitats, Sistema d'Informació sobre Ciència, Tecnologia i Innovació, [Estadística de crèdits pressupostaris d'R+D+I](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi.html) de l'[Administració General de l'Estat](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age.html) (amb dades d'execució de la IGAE; inclou organismes autònoms i agències) i de les [comunitats autònomes](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age_ccaa.html) (sense fons MRR; sense Ceuta ni Melilla). Crèdits inicials, definitius i obligacions reconegudes netes, del 2017 ençà; el darrer any és provisional.
- **Eurostat** (CC BY 4.0, elaborat amb l'Estadística sobre Activitats d'R+D de l'INE en el cas d'Espanya): despesa en R+D per origen dels fons [rd_e_gerdfund](https://ec.europa.eu/eurostat/databrowser/view/rd_e_gerdfund/default/table), crèdits pressupostaris públics per a R+D [gba_nabsfin07](https://ec.europa.eu/eurostat/databrowser/view/gba_nabsfin07/default/table), investigadors [rd_p_persocc](https://ec.europa.eu/eurostat/databrowser/view/rd_p_persocc/default/table) i [rd_p_perslf](https://ec.europa.eu/eurostat/databrowser/view/rd_p_perslf/default/table), patents [pat_ep_tot](https://ec.europa.eu/eurostat/databrowser/view/pat_ep_tot/default/table) (Oficina Europea de Patents, país del sol·licitant), doctorats [educ_uoe_grad02](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_grad02/default/table), exportacions d'alta tecnologia [htec_si_exp4](https://ec.europa.eu/eurostat/databrowser/view/htec_si_exp4/default/table) i enquesta comunitària d'innovació [inn_cis11_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis11_bas/default/table), [inn_cis12_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis12_bas/default/table) i [inn_cis13_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis13_bas/default/table).
- **Banc Mundial**, Indicadors del Desenvolupament Mundial: [articles científics i tècnics](https://data.worldbank.org/indicator/IP.JRN.ARTC.SC) (National Science Foundation amb dades d'Scopus), CC BY 4.0.
- Despesa total en R+D per comunitat: INE, Estadística sobre Activitats d'R+D, via Eurostat (taula de la pàgina d'[Empreses, emprenedoria i R+D](/ca/economia/empresas)).
- Euros constants: IPC de l'INE per a Espanya i índex de preus harmonitzat de cada país (Eurostat) en les comparacions internacionals. Per habitant: padró de l'INE i població d'Eurostat i del Banc Mundial.
- **Elaboració pròpia**: el que s'ha gastat davant del que s'ha aprovat en el pressupost d'R+D+I (obligacions reconegudes entre crèdits inicials, separant operacions financeres i no financeres) i els anys de retard respecte de la UE (ritme mitjà dels deu darrers anys i any en què cada país va arribar al nivell actual d'Espanya). Mètode, fórmules i limitacions a [docs/elaboracion-propia/ciencia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/ciencia.md).
- El pressupost de l'Estat (Ministeri de Ciència) i els crèdits d'Eurostat (GBARD) no coincideixen: el primer és només de l'Estat i els seus organismes i recull el que s'ha executat; el segon suma Estat i comunitats i recull només el que s'ha aprovat, amb un altre mètode.
