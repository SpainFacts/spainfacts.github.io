---
title: Spain and European Union money
description: "What Spain pays into the EU budget and what it receives, by policy and compared with other countries, in euros per person adjusted for inflation; Next Generation funds (Recovery and Resilience Facility) received, spent and executed in the State budget, and absorption of cohesion funds by region."
i18n_origen: ee8f8d0b6f4c
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Labels and country names come from the database in Spanish: translated here
    const T = {
        'Gasto de la UE en España (sin Next Generation)': 'EU spending in Spain (excluding Next Generation)',
        'Next Generation EU recibido': 'Next Generation EU received',
        'Aportación de España (contribución nacional y aranceles)': "Spain's payments (national contribution and customs duties)",
        'Saldo operativo (presupuesto ordinario)': 'Operating balance (regular budget)',
        'Next Generation EU (saldo estimado)': 'Next Generation EU (estimated balance)',
        'España': 'Spain', 'Receptor neto': 'Net recipient', 'Contribuyente neto': 'Net contributor',
        'UE-27': 'EU-27', 'Otros países': 'Other countries', 'Otros países de la UE': 'Other EU countries',
        'Cohesión (fondos regionales y sociales)': 'Cohesion (regional and social funds)',
        'Investigación, competitividad y redes': 'Research, competitiveness and networks',
        'PAC: pagos directos y mercados': 'CAP: direct payments and markets',
        'Desarrollo rural, pesca y medio ambiente': 'Rural development, fisheries and environment',
        'NextGenerationEU: Mecanismo de Recuperación': 'NextGenerationEU: Recovery Facility',
        'Administración de la UE': 'EU administration',
        'Otras (ciudadanía, seguridad, compensaciones...)': 'Other (citizenship, security, compensations...)',
        'NextGenerationEU: otros (REACT-EU, Transición Justa...)': 'NextGenerationEU: other (REACT-EU, Just Transition...)',
        'Recibido de la Comisión': 'Received from the Commission',
        'Gastado por las administraciones': 'Spent by government',
        '1. Presupuestado (crédito definitivo)': '1. Budgeted (final appropriation)',
        '2. Gastado (obligaciones reconocidas)': '2. Spent (recognised obligations)',
        '3. Pagado': '3. Paid',
        '2014-2020: España': '2014-2020: Spain', '2014-2020: UE-27': '2014-2020: EU-27',
        '2021-2027: España': '2021-2027: Spain', '2021-2027: UE-27': '2021-2027: EU-27'
    };
    const P = { AT: 'Austria', BE: 'Belgium', BG: 'Bulgaria', CY: 'Cyprus', CZ: 'Czechia', DE: 'Germany', DK: 'Denmark', EE: 'Estonia', ES: 'Spain', FI: 'Finland', FR: 'France', GB: 'United Kingdom', GR: 'Greece', HR: 'Croatia', HU: 'Hungary', IE: 'Ireland', IT: 'Italy', LT: 'Lithuania', LU: 'Luxembourg', LV: 'Latvia', MT: 'Malta', NL: 'Netherlands', PL: 'Poland', PT: 'Portugal', RO: 'Romania', SE: 'Sweden', SI: 'Slovenia', SK: 'Slovakia', EU27_2020: 'EU-27' };
    const tr = (s) => T[s] ?? s;
    function tx(filas, cols) {
        return (filas ?? []).map((d) => {
            const o = { ...d };
            for (const c of cols) o[c] = tr(o[c]);
            if (o.cod_pais) o.pais = P[o.cod_pais] ?? o.pais;
            return o;
        });
    }
    $: saldo_series_t = tx(saldo_series, ['serie']);
    $: saldo_barras_t = tx(saldo_barras, ['componente']);
    $: acumulado_t = tx(acumulado, ['grupo']);
    $: paises_ult_t = tx(paises_ult, ['grupo']);
    $: comparacion_t = tx(comparacion, []);
    $: politicas_es_t = tx(politicas_es, ['politica']);
    $: politicas_ult_t = tx(politicas_ult, ['politica']);
    $: rrf_es_barras_t = tx(rrf_es_barras, ['flujo']);
    $: rrf_paises_t = tx(rrf_paises, ['grupo']);
    $: mrr_barras_t = tx(mrr_barras, ['fase']);
    $: coh_serie_t = tx(coh_serie, ['serie']);
    $: coh_paises_t = tx(coh_paises, ['grupo']);
</script>

```sql saldo_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    gasto_ue_meur,
    gasto_ngeu_meur,
    aportacion_nacional_meur,
    rpt_meur,
    recursos_propios_meur,
    saldo_operativo_meur,
    saldo_ngeu_estimado_meur,
    saldo_operativo_pct_rnb,
    gasto_ue_eur_hab_real,
    gasto_ue_eur_hab_real - gasto_ngeu_eur_hab_real AS gasto_sin_ngeu_eur_hab_real,
    gasto_ngeu_eur_hab_real,
    recursos_propios_eur_hab_real,
    saldo_operativo_eur_hab_real,
    saldo_ngeu_estimado_eur_hab_real,
    saldo_operativo_acum_meur_real,
    saldo_operativo_acum_eur_hab_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.fondosue_saldo_paises
WHERE cod_pais = 'ES'
ORDER BY anio
```

```sql saldo_resumen
SELECT
    (SELECT anio FROM ${saldo_es} ORDER BY anio DESC LIMIT 1) AS anio_ult,
    (SELECT min(anio) FROM ${saldo_es}) AS anio_ini,
    (SELECT anio_base FROM ${saldo_es} ORDER BY anio DESC LIMIT 1) AS anio_base,
    (SELECT saldo_operativo_meur FROM ${saldo_es} ORDER BY anio DESC LIMIT 1) AS saldo_ult_meur,
    (SELECT saldo_operativo_eur_hab_real FROM ${saldo_es} ORDER BY anio DESC LIMIT 1) AS saldo_ult_hab,
    (SELECT saldo_operativo_pct_rnb FROM ${saldo_es} ORDER BY anio DESC LIMIT 1) AS saldo_ult_pct,
    (SELECT saldo_ngeu_estimado_meur FROM ${saldo_es} ORDER BY anio DESC LIMIT 1) AS ngeu_ult_meur,
    (SELECT saldo_operativo_acum_meur_real FROM ${saldo_es} ORDER BY anio DESC LIMIT 1) AS acum_meur_real,
    (SELECT saldo_operativo_acum_eur_hab_real FROM ${saldo_es} ORDER BY anio DESC LIMIT 1) AS acum_hab_real,
    (SELECT saldo_operativo_eur_hab_real FROM ${saldo_es} ORDER BY saldo_operativo_eur_hab_real DESC LIMIT 1) AS max_hab,
    (SELECT anio FROM ${saldo_es} ORDER BY saldo_operativo_eur_hab_real DESC LIMIT 1) AS max_anio,
    (SELECT count(*) FROM ${saldo_es} WHERE saldo_operativo_meur < 0) AS anios_negativos,
    (SELECT min(anio) FROM ${saldo_es} WHERE saldo_operativo_meur < 0) AS primer_negativo,
    (SELECT sum(gasto_ngeu_meur) FROM ${saldo_es}) AS ngeu_total_meur,
    (SELECT sum(saldo_ngeu_estimado_meur) FROM ${saldo_es}) AS ngeu_saldo_total_meur
```

```sql saldo_series
SELECT anio, 'Gasto de la UE en España (sin Next Generation)' AS serie, gasto_sin_ngeu_eur_hab_real AS euros FROM ${saldo_es}
UNION ALL
SELECT anio, 'Next Generation EU recibido', gasto_ngeu_eur_hab_real FROM ${saldo_es} WHERE anio >= 2021
UNION ALL
SELECT anio, 'Aportación de España (contribución nacional y aranceles)', recursos_propios_eur_hab_real FROM ${saldo_es}
ORDER BY anio, serie
```

```sql saldo_barras
SELECT anio, 'Saldo operativo (presupuesto ordinario)' AS componente, saldo_operativo_eur_hab_real AS euros FROM ${saldo_es}
UNION ALL
SELECT anio, 'Next Generation EU (saldo estimado)', saldo_ngeu_estimado_eur_hab_real FROM ${saldo_es} WHERE anio >= 2021
ORDER BY anio, componente
```

```sql paises_ult
SELECT
    s.cod_pais,
    s.pais,
    CAST(s.anio AS INTEGER) AS anio,
    s.saldo_operativo_eur_hab_real AS valor,
    s.saldo_operativo_eur_hab_real,
    s.saldo_operativo_pct_rnb,
    s.saldo_operativo_meur,
    s.gasto_ue_eur_hab_real,
    s.recursos_propios_eur_hab_real,
    s.saldo_ngeu_estimado_eur_hab_real,
    CASE WHEN s.cod_pais = 'ES' THEN 'España' WHEN s.saldo_operativo_meur >= 0 THEN 'Receptor neto' ELSE 'Contribuyente neto' END AS grupo
FROM mother.fondosue_saldo_paises s
WHERE s.anio = (SELECT max(anio) FROM mother.fondosue_saldo_paises) AND s.es_ue_actual
ORDER BY s.saldo_operativo_eur_hab_real DESC
```

```sql paises_puesto
SELECT
    (SELECT count(*) FROM ${paises_ult}) AS paises,
    (SELECT count(*) FROM ${paises_ult} WHERE saldo_operativo_meur < 0) AS contribuyentes,
    (SELECT count(*) + 1 FROM ${paises_ult} p, ${paises_ult} e
        WHERE e.cod_pais = 'ES' AND p.saldo_operativo_eur_hab_real > e.saldo_operativo_eur_hab_real) AS puesto
```

```sql comparacion
SELECT CAST(anio AS INTEGER) AS anio, cod_pais, pais, saldo_operativo_pct_rnb
FROM mother.fondosue_saldo_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'PL')
ORDER BY anio, pais
```

```sql acumulado
SELECT
    cod_pais,
    pais,
    saldo_operativo_acum_eur_hab_real,
    saldo_operativo_acum_meur_real / 1000 AS saldo_acum_mmeur_real,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN saldo_operativo_acum_meur_real >= 0 THEN 'Receptor neto' ELSE 'Contribuyente neto' END AS grupo
FROM mother.fondosue_saldo_paises
WHERE anio = (SELECT max(anio) FROM mother.fondosue_saldo_paises) AND es_ue_actual
  AND cod_pais IN (SELECT cod_pais FROM mother.fondosue_saldo_paises WHERE anio = 2004)
ORDER BY saldo_operativo_acum_eur_hab_real DESC
```

```sql politicas_es
SELECT CAST(anio AS INTEGER) AS anio, politica, gasto_eur_hab_real
FROM mother.fondosue_gasto_politicas
WHERE cod_pais = 'ES' AND politica_cod <> 'administracion'
ORDER BY anio, politica
```

```sql politicas_ult
SELECT
    g.politica,
    max(CASE WHEN g.cod_pais = 'ES' THEN g.gasto_eur_hab_real END) AS es_eur_hab,
    sum(g.gasto_meur_real) * 1e6 / sum(s.poblacion) AS ue_eur_hab,
    max(CASE WHEN g.cod_pais = 'ES' THEN g.gasto_meur END) AS es_meur,
    max(CASE WHEN g.cod_pais = 'ES' THEN g.gasto_pct_rnb END) AS es_pct_rnb
FROM mother.fondosue_gasto_politicas g
JOIN mother.fondosue_saldo_paises s ON s.cod_pais = g.cod_pais AND s.anio = g.anio
WHERE g.anio = (SELECT max(anio) FROM mother.fondosue_gasto_politicas) AND s.es_ue_actual
GROUP BY g.politica
ORDER BY es_eur_hab DESC
```

```sql pac_es
SELECT
    (SELECT sum(gasto_meur) FROM mother.fondosue_gasto_politicas WHERE cod_pais = 'ES' AND politica_cod IN ('pac_mercados', 'rural_medioambiente')) AS pac_total_meur,
    (SELECT sum(gasto_meur) FROM mother.fondosue_gasto_politicas WHERE cod_pais = 'ES' AND politica_cod = 'cohesion') AS cohesion_total_meur,
    (SELECT sum(gasto_meur) FROM mother.fondosue_gasto_politicas WHERE cod_pais = 'ES') AS total_meur
```

```sql rrf_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    instrumento,
    instrumento_cod,
    recibido_meur,
    gastado_meur,
    recibido_acum_meur,
    gastado_acum_meur,
    recibido_sin_gastar_acum_meur,
    recibido_acum_pct_asignacion,
    gastado_acum_pct_asignacion,
    asignacion_estimada_meur,
    asignacion_estimada_eur_hab,
    recibido_eur_hab_real,
    gastado_eur_hab_real,
    recibido_pct_pib,
    gastado_pct_pib
FROM mother.fondosue_rrf_paises
WHERE cod_pais = 'ES' AND anio >= 2021
ORDER BY instrumento_cod, anio
```

```sql rrf_es_total
SELECT * FROM ${rrf_es} WHERE instrumento_cod = 'TOTAL' ORDER BY anio
```

```sql rrf_es_sub
SELECT * FROM ${rrf_es} WHERE instrumento_cod = 'GRNT' ORDER BY anio
```

```sql rrf_es_barras
SELECT anio, 'Recibido de la Comisión' AS flujo, recibido_eur_hab_real AS euros FROM ${rrf_es_total}
UNION ALL
SELECT anio, 'Gastado por las administraciones', gastado_eur_hab_real FROM ${rrf_es_total}
ORDER BY anio, flujo
```

```sql rrf_paises
SELECT
    cod_pais,
    pais,
    CAST(anio AS INTEGER) AS anio,
    recibido_acum_pct_asignacion,
    gastado_acum_pct_asignacion,
    recibido_acum_eur_hab_real,
    gastado_acum_eur_hab_real,
    asignacion_estimada_eur_hab,
    recibido_acum_meur,
    gastado_acum_meur,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros países' END AS grupo
FROM mother.fondosue_rrf_paises
WHERE instrumento_cod = 'GRNT'
  AND anio = (SELECT max(anio) FROM mother.fondosue_rrf_paises)
  AND recibido_acum_pct_asignacion IS NOT NULL
ORDER BY gastado_acum_pct_asignacion DESC
```

```sql rrf_ue
SELECT * FROM ${rrf_paises} WHERE cod_pais = 'EU27_2020'
```

```sql rrf_es_ult
SELECT * FROM ${rrf_paises} WHERE cod_pais = 'ES'
```

```sql mrr_ejec
SELECT
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incomplete)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt,
    mes,
    es_parcial,
    credito_definitivo_meur,
    obligaciones_meur,
    pagos_meur,
    credito_sin_ejecutar_meur,
    ejecucion_pct,
    pagado_sobre_obligaciones_pct,
    credito_definitivo_meur_real,
    obligaciones_meur_real,
    pagos_meur_real,
    obligaciones_eur_hab_real,
    obligaciones_acum_meur_real,
    pagos_acum_meur_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.fondosue_mrr_ejecucion
ORDER BY anio
```

```sql mrr_cerrados
SELECT * FROM ${mrr_ejec} WHERE NOT es_parcial ORDER BY anio
```

```sql mrr_barras
SELECT anio, anio_txt, '1. Presupuestado (crédito definitivo)' AS fase, credito_definitivo_meur_real AS meur FROM ${mrr_ejec}
UNION ALL
SELECT anio, anio_txt, '2. Gastado (obligaciones reconocidas)', obligaciones_meur_real FROM ${mrr_ejec}
UNION ALL
SELECT anio, anio_txt, '3. Pagado', pagos_meur_real FROM ${mrr_ejec}
ORDER BY anio, fase
```

```sql mrr_resumen
SELECT
    (SELECT anio FROM ${mrr_cerrados} ORDER BY anio DESC LIMIT 1) AS anio_ult,
    (SELECT ejecucion_pct FROM ${mrr_cerrados} ORDER BY anio DESC LIMIT 1) AS ejec_ult,
    (SELECT credito_sin_ejecutar_meur FROM ${mrr_cerrados} ORDER BY anio DESC LIMIT 1) AS sin_ejecutar_ult,
    (SELECT pagado_sobre_obligaciones_pct FROM ${mrr_cerrados} ORDER BY anio DESC LIMIT 1) AS pagado_ult,
    (SELECT sum(credito_definitivo_meur) FROM ${mrr_cerrados}) AS credito_total,
    (SELECT sum(obligaciones_meur) FROM ${mrr_cerrados}) AS obligaciones_total,
    (SELECT sum(pagos_meur) FROM ${mrr_cerrados}) AS pagos_total,
    100 * (SELECT sum(obligaciones_meur) FROM ${mrr_cerrados}) / (SELECT sum(credito_definitivo_meur) FROM ${mrr_cerrados}) AS ejec_total,
    (SELECT min(anio) FROM ${mrr_cerrados}) AS anio_ini,
    (SELECT ejecucion_pct FROM ${mrr_cerrados} ORDER BY anio LIMIT 1) AS ejec_ini
```

```sql mrr_ministerios
SELECT
    ministerio,
    credito_definitivo_meur,
    obligaciones_meur,
    pagos_meur,
    credito_sin_ejecutar_meur,
    ejecucion_pct,
    pagado_sobre_obligaciones_pct
FROM mother.fondosue_mrr_ministerios
WHERE anio = (SELECT max(anio) FROM mother.fondosue_mrr_ministerios WHERE NOT es_parcial)
ORDER BY credito_definitivo_meur DESC
```

```sql mrr_componentes
SELECT
    componente_cod || ' ' || componente AS componente,
    sum(obligaciones_meur_real) AS obligaciones_meur_real,
    sum(credito_definitivo_meur) AS credito_definitivo_meur,
    sum(obligaciones_meur) AS obligaciones_meur,
    100 * sum(obligaciones_meur) / nullif(sum(credito_definitivo_meur), 0) AS ejecucion_pct
FROM mother.fondosue_mrr_componentes
WHERE componente_cod <> 'SC'
GROUP BY 1
ORDER BY obligaciones_meur_real DESC
```

```sql coh_ue_total
SELECT
    c.periodo,
    CAST(c.anio AS INTEGER) AS anio,
    'UE-27' AS ambito,
    100 * sum(c.pagado_meur) / nullif(sum(c.planificado_meur), 0) AS absorcion_pct
FROM mother.fondosue_cohesion_paises c
WHERE c.fondo_cod = 'TOTAL' AND c.cod_pais <> 'GB'
GROUP BY c.periodo, c.anio
```

```sql coh_serie
SELECT periodo || ': ' || ambito AS serie, anio, absorcion_pct FROM (
    SELECT periodo, CAST(anio AS INTEGER) AS anio, 'España' AS ambito, absorcion_pct
    FROM mother.fondosue_cohesion_paises WHERE fondo_cod = 'TOTAL' AND cod_pais = 'ES'
    UNION ALL
    SELECT periodo, anio, ambito, absorcion_pct FROM ${coh_ue_total}
)
ORDER BY anio, serie
```

```sql coh_paises
SELECT
    cod_pais,
    pais,
    absorcion_pct,
    planificado_eur_hab,
    pagado_eur_hab,
    planificado_meur,
    pagado_meur,
    CASE WHEN cod_pais = 'ES' THEN 'España' ELSE 'Otros países de la UE' END AS grupo
FROM mother.fondosue_cohesion_paises
WHERE periodo = '2021-2027' AND fondo_cod = 'TOTAL' AND cod_pais <> 'GB'
  AND anio = (SELECT max(anio) FROM mother.fondosue_cohesion_paises WHERE periodo = '2021-2027')
ORDER BY absorcion_pct DESC
```

```sql coh_resumen
SELECT
    (SELECT max(anio) FROM mother.fondosue_cohesion_paises WHERE periodo = '2021-2027') AS anio_ult,
    (SELECT absorcion_pct FROM ${coh_paises} WHERE cod_pais = 'ES') AS es_2127,
    (SELECT planificado_meur FROM ${coh_paises} WHERE cod_pais = 'ES') AS es_2127_plan,
    (SELECT planificado_eur_hab FROM ${coh_paises} WHERE cod_pais = 'ES') AS es_2127_plan_hab,
    (SELECT absorcion_pct FROM ${coh_ue_total} WHERE periodo = '2021-2027' ORDER BY anio DESC LIMIT 1) AS ue_2127,
    (SELECT count(*) + 1 FROM ${coh_paises} p, ${coh_paises} e WHERE e.cod_pais = 'ES' AND p.absorcion_pct > e.absorcion_pct) AS puesto_2127,
    (SELECT count(*) FROM ${coh_paises}) AS paises_2127,
    (SELECT absorcion_pct FROM mother.fondosue_cohesion_paises WHERE periodo = '2014-2020' AND fondo_cod = 'TOTAL' AND cod_pais = 'ES' ORDER BY anio DESC LIMIT 1) AS es_1420,
    (SELECT absorcion_pct FROM ${coh_ue_total} WHERE periodo = '2014-2020' ORDER BY anio DESC LIMIT 1) AS ue_1420,
    (SELECT absorcion_pct FROM mother.fondosue_cohesion_paises WHERE periodo = '2014-2020' AND fondo_cod = 'TOTAL' AND cod_pais = 'ES' AND anio = 2020) AS es_1420_en_2020,
    (SELECT absorcion_pct FROM ${coh_ue_total} WHERE periodo = '2014-2020' AND anio = 2020) AS ue_1420_en_2020
```

```sql coh_ccaa
SELECT
    c.cod_ccaa,
    c.ccaa,
    '/en' || t.ruta AS ruta,
    max(CASE WHEN c.periodo = '2021-2027' THEN c.absorcion_pct END) AS absorcion_2127_pct,
    max(CASE WHEN c.periodo = '2021-2027' THEN c.planificado_eur_hab END) AS planificado_2127_eur_hab,
    max(CASE WHEN c.periodo = '2021-2027' THEN c.planificado_meur END) AS planificado_2127_meur,
    max(CASE WHEN c.periodo = '2014-2020' THEN c.absorcion_pct END) AS absorcion_1420_pct,
    max(CASE WHEN c.periodo = '2014-2020' THEN c.planificado_eur_hab END) AS planificado_1420_eur_hab
FROM mother.fondosue_cohesion_ccaa c
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = c.cod_ccaa
WHERE c.fondo_cod = 'TOTAL' AND c.anio = (SELECT max(anio) FROM mother.fondosue_cohesion_ccaa)
GROUP BY c.cod_ccaa, c.ccaa, t.ruta
ORDER BY absorcion_2127_pct DESC
```

```sql coh_ccaa_ext
SELECT
    (SELECT ccaa FROM ${coh_ccaa} ORDER BY absorcion_2127_pct DESC LIMIT 1) AS max_nombre,
    (SELECT absorcion_2127_pct FROM ${coh_ccaa} ORDER BY absorcion_2127_pct DESC LIMIT 1) AS max_valor,
    (SELECT ccaa FROM ${coh_ccaa} ORDER BY absorcion_2127_pct LIMIT 1) AS min_nombre,
    (SELECT absorcion_2127_pct FROM ${coh_ccaa} ORDER BY absorcion_2127_pct LIMIT 1) AS min_valor,
    (SELECT ccaa FROM ${coh_ccaa} ORDER BY planificado_2127_eur_hab DESC LIMIT 1) AS hab_max_nombre,
    (SELECT planificado_2127_eur_hab FROM ${coh_ccaa} ORDER BY planificado_2127_eur_hab DESC LIMIT 1) AS hab_max_valor
```

# 🇪🇺 Spain and European Union money

What Spain pays into the European Union budget, what the EU spends in Spain and the difference between the two; how much of the Next Generation funds has arrived and been spent, and how much of each region's cohesion funds has been paid out. In line with this site's principle, figures are **per person and adjusted for inflation** (euros of {saldo_resumen[0]?.anio_base}) or **as a percentage of national income**; totals are secondary.

<Grid cols=4>
    <KpiCard
        title="Spain's balance with the EU budget"
        value={saldo_resumen[0]?.saldo_ult_hab}
        formattedValue="{formatNumber(saldo_resumen[0]?.saldo_ult_hab, 0)} € per person"
        period="{saldo_resumen[0]?.anio_ult}, operating balance excluding Next Generation · {formatNumber(saldo_resumen[0]?.saldo_ult_meur, 0)} million euros"
        direction="positive-up"
        source="European Commission (own calculation)"
        sparklineData={saldo_es.map(d => ({...d, y: d.saldo_operativo_eur_hab_real}))}
    />
    <KpiCard
        title="Cumulative balance since {saldo_resumen[0]?.anio_ini}"
        value={saldo_resumen[0]?.acum_hab_real}
        formattedValue="{formatNumber(saldo_resumen[0]?.acum_hab_real, 0)} € per person"
        period="sum of each year, euros of {saldo_resumen[0]?.anio_base} · {formatNumber(saldo_resumen[0]?.acum_meur_real / 1000, 0)} billion in total"
        direction="positive-up"
        source="European Commission (own calculation)"
        sparklineData={saldo_es.map(d => ({...d, y: d.saldo_operativo_acum_eur_hab_real}))}
    />
    <KpiCard
        title="Next Generation: grants spent"
        value={rrf_es_ult[0]?.gastado_acum_pct_asignacion}
        formattedValue="{formatNumber(rrf_es_ult[0]?.gastado_acum_pct_asignacion, 0)} % of the allocation"
        period="up to {rrf_es_ult[0]?.anio} · received: {formatNumber(rrf_es_ult[0]?.recibido_acum_pct_asignacion, 0)} % · EU-27: {formatNumber(rrf_ue[0]?.gastado_acum_pct_asignacion, 0)} % spent"
        direction="positive-up"
        source="Eurostat"
        sparklineData={rrf_es_sub.map(d => ({...d, y: d.gastado_acum_pct_asignacion}))}
    />
    <KpiCard
        title="2021-2027 cohesion funds paid out"
        value={coh_resumen[0]?.es_2127}
        formattedValue="{formatNumber(coh_resumen[0]?.es_2127, 0)} % of the planned amount"
        period="{coh_resumen[0]?.anio_ult} (incomplete) · EU-27 average: {formatNumber(coh_resumen[0]?.ue_2127, 0)} %"
        direction="positive-up"
        source="European Commission"
    />
</Grid>

## Does Spain pay in more than it receives?

Every year Spain pays the EU budget a **national contribution** (based on its income and VAT, and since 2021 also on non-recycled plastic) and hands over the **customs duties** it collects. The EU spends money in Spain on farm aid, regional funds, research and, since 2021, Next Generation funds. In {saldo_resumen[0]?.anio_ult} Spain's **operating balance** was {formatNumber(saldo_resumen[0]?.saldo_ult_meur, 0)} million euros ({formatNumber(saldo_resumen[0]?.saldo_ult_hab, 0)} € per person, {formatNumber(saldo_resumen[0]?.saldo_ult_pct, 2)} % of gross national income). {#if saldo_resumen[0]?.anios_negativos > 0}Since {saldo_resumen[0]?.anio_ini} Spain has had a negative balance (paying in more than it receives) in {saldo_resumen[0]?.anios_negativos} year(s); the first was {saldo_resumen[0]?.primer_negativo}.{:else}Since {saldo_resumen[0]?.anio_ini} the balance has been positive every year.{/if} Counting Next Generation, which the EU finances with debt to be repaid later, the estimated balance for that year adds {formatNumber(saldo_resumen[0]?.ngeu_ult_meur, 0)} million more.

<LineChart
    data={saldo_series_t}
    x=anio
    y=euros
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per person, euros of {saldo_resumen[0]?.anio_base}"
    seriesColors={{[tr('Gasto de la UE en España (sin Next Generation)')]: '#1d4ed8', [tr('Next Generation EU recibido')]: '#0f766e', [tr('Aportación de España (contribución nacional y aranceles)')]: '#b91c1c'}}
    title="What the EU spends in Spain and what Spain pays in, per person (euros of {saldo_resumen[0]?.anio_base})"
/>

<BarChart
    data={saldo_barras_t}
    x=anio
    y=euros
    series=componente
    type=stacked
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per person, euros of {saldo_resumen[0]?.anio_base}"
    seriesColors={{[tr('Saldo operativo (presupuesto ordinario)')]: '#1d4ed8', [tr('Next Generation EU (saldo estimado)')]: '#5eead4'}}
    title="Spain's balance with the EU budget per person (positive = receives more than it pays in)"
/>

The operating balance is the one the European Commission uses to compare countries: it leaves out the institutions' administrative spending (salaries in Brussels or Luxembourg) and customs duties, which are collected at the port of entry even when the goods go to another country, and it rescales national contributions so that all countries' balances add up to zero. The Commission stopped publishing it with the 2021-2027 framework; here it is calculated with its method (own calculation). The highest balance per person was in {saldo_resumen[0]?.max_anio}: {formatNumber(saldo_resumen[0]?.max_hab, 0)} € in today's money for every Spaniard.

## How much has Spain received since 2000?

Adding up each year's balance in euros of {saldo_resumen[0]?.anio_base}, between {saldo_resumen[0]?.anio_ini} and {saldo_resumen[0]?.anio_ult} Spain received {formatNumber(saldo_resumen[0]?.acum_meur_real / 1000, 0)} billion euros more from the EU than it paid in, about {formatNumber(saldo_resumen[0]?.acum_hab_real, 0)} € per person. This is the regular budget balance; Next Generation is shown separately because its grants will be repaid from the 2028 to 2058 budgets.

<LineChart
    data={saldo_es}
    x=anio
    y=saldo_operativo_acum_eur_hab_real
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="cumulative € per person"
    colorPalette={['#1d4ed8']}
    title="Spain's cumulative operating balance since {saldo_resumen[0]?.anio_ini}, per person (euros of {saldo_resumen[0]?.anio_base})"
/>

<BarChart
    data={acumulado_t}
    x=pais
    y=saldo_operativo_acum_eur_hab_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{[tr('España')]: '#b91c1c', [tr('Receptor neto')]: '#1d4ed8', [tr('Contribuyente neto')]: '#94a3b8'}}
    title="Cumulative operating balance {saldo_resumen[0]?.anio_ini}-{saldo_resumen[0]?.anio_ult} per person, member states since 2004 (euros of {saldo_resumen[0]?.anio_base})"
/>

## Spain compared with other countries

In {saldo_resumen[0]?.anio_ult}, {paises_puesto[0]?.contribuyentes} of the {paises_puesto[0]?.paises} countries paid in more than they received. Spain ranks {paises_puesto[0]?.puesto} of {paises_puesto[0]?.paises} by balance per person (from largest net recipient to largest net contributor).

<BarChart
    data={paises_ult_t}
    x=pais
    y=saldo_operativo_eur_hab_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{[tr('España')]: '#b91c1c', [tr('Receptor neto')]: '#1d4ed8', [tr('Contribuyente neto')]: '#94a3b8'}}
    title="Operating balance per person in {saldo_resumen[0]?.anio_ult} (euros)"
/>

<MapaMundo data={paises_ult_t} vista="europa" decimales={0} unidad="€ per person" sentido="neutro" title="Operating balance with the EU budget per person, {saldo_resumen[0]?.anio_ult}" height={520} />

<LineChart
    data={comparacion_t}
    x=anio
    y=saldo_operativo_pct_rnb
    series=pais
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% of GNI"
    seriesColors={{[P.ES]: '#b91c1c', [P.DE]: '#111827', [P.FR]: '#1d4ed8', [P.IT]: '#0f766e', [P.PT]: '#f59e0b', [P.PL]: '#94a3b8'}}
    title="Operating balance as % of gross national income"
/>

## What does the EU spend on in Spain?

Since {saldo_resumen[0]?.anio_ini} the EU has spent {formatNumber(pac_es[0]?.total_meur / 1000, 0)} billion euros (current prices) in Spain; {formatNumber(pac_es[0]?.pac_total_meur / pac_es[0]?.total_meur / 0.01, 0)} out of every 100 went to the Common Agricultural Policy (direct payments, markets and rural development) and {formatNumber(pac_es[0]?.cohesion_total_meur / pac_es[0]?.total_meur / 0.01, 0)} to cohesion funds. Budget headings change with each financial framework (2000-2006, 2007-2013, 2014-2020, 2021-2027); here they are grouped into comparable policies.

<BarChart
    data={politicas_es_t}
    x=anio
    y=gasto_eur_hab_real
    series=politica
    type=stacked
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per person, euros of {saldo_resumen[0]?.anio_base}"
    colorPalette={['#64748b', '#1d4ed8', '#65a30d', '#0f766e', '#5eead4', '#f59e0b', '#a855f7']}
    title="EU spending in Spain by policy, per person (euros of {saldo_resumen[0]?.anio_base})"
/>

<DataTable data={politicas_ult_t} rows=all>
    <Column id=politica title="Policy ({saldo_resumen[0]?.anio_ult})" />
    <Column id=es_eur_hab title="Spain (€ per person)" fmt='#,##0' />
    <Column id=ue_eur_hab title="EU-27 average (€ per person)" fmt='#,##0' />
    <Column id=es_pct_rnb title="Spain (% GNI)" fmt='0.00' />
    <Column id=es_meur title="Spain (million €)" fmt='#,##0' />
</DataTable>

## Next Generation: received and spent

The **Recovery and Resilience Facility** (RRF) is the core of Next Generation EU: the EU borrows and hands out grants and loans in exchange for reforms and investments with agreed milestones. According to the national accounts published by Eurostat, up to {rrf_es_ult[0]?.anio} Spain had received {formatNumber(rrf_es_ult[0]?.recibido_acum_meur / 1000, 1)} billion euros in RRF grants ({formatNumber(rrf_es_ult[0]?.recibido_acum_pct_asignacion, 0)} % of its allocation) and government had spent {formatNumber(rrf_es_ult[0]?.gastado_acum_meur / 1000, 1)} billion financed by them ({formatNumber(rrf_es_ult[0]?.gastado_acum_pct_asignacion, 0)} %). In the EU-27, spending stands at {formatNumber(rrf_ue[0]?.gastado_acum_pct_asignacion, 0)} % of allocated grants.

<BarChart
    data={rrf_es_barras_t}
    x=anio
    y=euros
    series=flujo
    type=grouped
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per person, euros of {saldo_resumen[0]?.anio_base}"
    seriesColors={{[tr('Recibido de la Comisión')]: '#0f766e', [tr('Gastado por las administraciones')]: '#1d4ed8'}}
    title="RRF in Spain: funds received and spending financed by them, grants and loans (per person)"
/>

<BarChart
    data={rrf_paises_t}
    x=pais
    y=gastado_acum_pct_asignacion
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{[tr('España')]: '#b91c1c', [tr('UE-27')]: '#1d4ed8', [tr('Otros países')]: '#94a3b8'}}
    title="RRF grants spent up to {rrf_es_ult[0]?.anio}, % of each country's allocation"
/>

<DataTable data={rrf_paises_t} rows=all>
    <Column id=pais title="Country" />
    <Column id=asignacion_estimada_eur_hab title="Grants allocated (€ per person, estimate)" fmt='#,##0' />
    <Column id=recibido_acum_pct_asignacion title="Received (% allocation)" fmt='0' />
    <Column id=gastado_acum_pct_asignacion title="Spent (% allocation)" fmt='0' contentType=colorscale colorScale=positive />
    <Column id=recibido_acum_eur_hab_real title="Received (€ per person, real)" fmt='#,##0' />
    <Column id=gastado_acum_eur_hab_real title="Spent (€ per person, real)" fmt='#,##0' />
</DataTable>

The deadline for meeting RRF milestones ends in August 2026 and the Commission's last payments are due by the end of that year. "Spent" is the government spending that the national accounts attribute to the RRF (Eurostat, gov_rrf_use), which is not the same as committed amounts or calls for proposals awarded.

## The RRF in the State budget: budgeted versus spent

RRF funds managed by the central government sit in a dedicated budget service (number 50) within each ministry. Comparing what was budgeted (final appropriation) with what was spent (recognised obligations) and paid, using the monthly execution reports of the State Comptroller General (own calculation): in {mrr_resumen[0]?.anio_ult} the State recognised obligations for {formatNumber(mrr_resumen[0]?.ejec_ult, 0)} % of the RRF appropriation, against {formatNumber(mrr_resumen[0]?.ejec_ini, 0)} % in {mrr_resumen[0]?.anio_ini}, and {formatNumber(mrr_resumen[0]?.sin_ejecutar_ult, 0)} million went unspent. Of that year's spending, {formatNumber(mrr_resumen[0]?.pagado_ult, 0)} % had been paid by year end. Between {mrr_resumen[0]?.anio_ini} and {mrr_resumen[0]?.anio_ult}, appropriations totalled {formatNumber(mrr_resumen[0]?.credito_total / 1000, 1)} billion and obligations {formatNumber(mrr_resumen[0]?.obligaciones_total / 1000, 1)} billion ({formatNumber(mrr_resumen[0]?.ejec_total, 0)} %).

<BarChart
    data={mrr_barras_t}
    x=anio_txt
    y=meur
    series=fase
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="million euros of {mrr_ejec[0]?.anio_base}"
    seriesColors={{[tr('1. Presupuestado (crédito definitivo)')]: '#94a3b8', [tr('2. Gastado (obligaciones reconocidas)')]: '#1d4ed8', [tr('3. Pagado')]: '#0f766e'}}
    title="RRF in the State budget: budgeted, spent and paid (million euros of {mrr_ejec[0]?.anio_base})"
/>

<LineChart
    data={mrr_ejec}
    x=anio_txt
    y=ejecucion_pct
    sort=false
    yFmt='0"%"'
    yAxisTitle="% of final appropriation"
    colorPalette={['#1d4ed8']}
    title="RRF execution in the State budget: obligations as % of final appropriation"
/>

Part of the appropriation not spent in one year is carried over to the next: service 50 is exempt from the usual limits on carrying over unspent funds, so several years' budgets cannot simply be added up. Ministries change names with each government; this is execution in the last closed year (ministry names in Spanish):

<DataTable data={mrr_ministerios} rows=all>
    <Column id=ministerio title="Ministry" />
    <Column id=credito_definitivo_meur title="Final appropriation (million €)" fmt='#,##0' />
    <Column id=obligaciones_meur title="Obligations (million €)" fmt='#,##0' />
    <Column id=pagos_meur title="Payments (million €)" fmt='#,##0' />
    <Column id=credito_sin_ejecutar_meur title="Unspent (million €)" fmt='#,##0' />
    <Column id=ejecucion_pct title="Execution (%)" fmt='0' contentType=colorscale colorScale=positive />
</DataTable>

<BarChart
    data={mrr_componentes}
    x=componente
    y=obligaciones_meur_real
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e']}
    title="RRF obligations recognised in the State budget by Recovery Plan component (in Spanish), total since 2021 (million euros of {mrr_ejec[0]?.anio_base})"
/>

## Cohesion funds: how much has been paid out?

Cohesion funds (ERDF, European Social Fund, Just Transition Fund...) and rural development and fisheries funds are planned for seven years and can be spent up to three years later. **Absorption** is what the Commission has paid (pre-financing and reimbursement of certified spending) relative to the planned amount. For the 2014-2020 period, Spain has received {formatNumber(coh_resumen[0]?.es_1420, 0)} % (EU-27: {formatNumber(coh_resumen[0]?.ue_1420, 0)} %); at the end of 2020 it stood at {formatNumber(coh_resumen[0]?.es_1420_en_2020, 0)} % (EU-27: {formatNumber(coh_resumen[0]?.ue_1420_en_2020, 0)} %). For 2021-2027, with {formatNumber(coh_resumen[0]?.es_2127_plan / 1000, 1)} billion planned for Spain ({formatNumber(coh_resumen[0]?.es_2127_plan_hab, 0)} € per person), it stands at {formatNumber(coh_resumen[0]?.es_2127, 0)} % in {coh_resumen[0]?.anio_ult}, ranking {coh_resumen[0]?.puesto_2127} of {coh_resumen[0]?.paises_2127}.

<LineChart
    data={coh_serie_t}
    x=anio
    y=absorcion_pct
    series=serie
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of planned amount paid by the EU"
    seriesColors={{[tr('2014-2020: España')]: '#b91c1c', [tr('2014-2020: UE-27')]: '#fca5a5', [tr('2021-2027: España')]: '#1d4ed8', [tr('2021-2027: UE-27')]: '#93c5fd'}}
    title="Absorption of cohesion, rural development and fisheries funds: Spain and EU-27 (end of each year; {coh_resumen[0]?.anio_ult} incomplete)"
/>

<BarChart
    data={coh_paises_t}
    x=pais
    y=absorcion_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{[tr('España')]: '#b91c1c', [tr('Otros países de la UE')]: '#94a3b8'}}
    title="2021-2027 funds paid by the EU as % of planned amount, {coh_resumen[0]?.anio_ult} (incomplete)"
/>

### By region

Absorption of each region's own programmes (own calculation): ERDF and European Social Fund and, in 2014-2020, rural development (EAFRD). National and multi-regional programmes, which also invest in the regions, cannot be split with these data. In 2021-2027 the region that has received the largest share of its planned amount is {coh_ccaa_ext[0]?.max_nombre} ({formatNumber(coh_ccaa_ext[0]?.max_valor, 0)} %) and the smallest {coh_ccaa_ext[0]?.min_nombre} ({formatNumber(coh_ccaa_ext[0]?.min_valor, 0)} %). Per person, the region with the most planned is {coh_ccaa_ext[0]?.hab_max_nombre}, with {formatNumber(coh_ccaa_ext[0]?.hab_max_valor, 0)} €.

<MapaEspana
    data={coh_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod_ccaa"
    value="absorcion_2127_pct"
    valueFmt='0"%"'
    link="ruta"
    colorPalette={['#fef3c7', '#93c5fd', '#1d4ed8']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: European Commission"
    title="Regional programmes 2021-2027: % of planned amount paid by the EU"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'absorcion_2127_pct', title: 'Absorption 2021-2027', fmt: '0"%"'},
        {id: 'planificado_2127_eur_hab', title: 'Planned 2021-2027 (€ per person)', fmt: 'num0'},
        {id: 'absorcion_1420_pct', title: 'Absorption 2014-2020', fmt: '0.0"%"'}
    ]}
/>

<DataTable data={coh_ccaa} rows=all link=ruta>
    <Column id=ccaa title="Region" />
    <Column id=planificado_2127_eur_hab title="Planned 2021-2027 (€ per person)" fmt='#,##0' />
    <Column id=absorcion_2127_pct title="Paid out 2021-2027 (%)" fmt='0.0' contentType=colorscale colorScale=positive />
    <Column id=planificado_1420_eur_hab title="Planned 2014-2020 (€ per person)" fmt='#,##0' />
    <Column id=absorcion_1420_pct title="Paid out 2014-2020 (%)" fmt='0.0' />
</DataTable>

More on the State's accounts in [Revenue](/en/cuentas-publicas/ingresos) and [Spending](/en/cuentas-publicas/gastos).

---

**Sources:** [European Commission, EU spending and revenue 2000-{saldo_resumen[0]?.anio_ult}](https://commission.europa.eu/strategy-and-policy/eu-budget/long-term-eu-budget/2021-2027/spending-and-revenue_en) (allocated spending and own resources by member state); [Eurostat, gov_rrf_fa](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_fa/default/table) and [gov_rrf_use](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_use/default/table) (RRF funds received and spending financed by them); [State Comptroller General (IGAE), monthly budget execution](https://www.igae.pap.hacienda.gob.es/sitios/igae/es-ES/Contabilidad/ContabilidadPublica/CPE/EjecucionPresupuestaria/Paginas/imejecucionpresupuesto.aspx) (Recovery and Resilience Facility tables); [European Commission, Cohesion Open Data Platform](https://cohesiondata.ec.europa.eu/) (EU payments for the [2014-2020](https://cohesiondata.ec.europa.eu/d/gayr-92qh) and [2021-2027](https://cohesiondata.ec.europa.eu/d/pbbz-hmfu) periods); population from Eurostat and INE. Constant euros using each country's harmonised price index (Eurostat) or, for State figures, INE's CPI.

**Notes:** the operating balance, the estimated Next Generation balance, the cumulative balance, the comparison of RRF budgeted and spent amounts and absorption by region are **own calculations**; the method is in [docs/elaboracion-propia/fondosue.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/fondosue.md). The Commission's RRF scoreboard (disbursements by date, milestones and targets) has no open download and is not included. The United Kingdom is included in the calculations up to 2020 but not in the latest-year comparisons.
