---
title: Espanya i els diners de la Unió Europea
description: "El que Espanya aporta al pressupost de la UE i el que en rep, per política i davant dels altres països, en euros per habitant descomptada la inflació; els fons Next Generation (Mecanisme de Recuperació) rebuts, gastats i executats al pressupost de l'Estat, i l'absorció dels fons de cohesió per comunitat."
i18n_origen: ee8f8d0b6f4c
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Les etiquetes i els noms de país arriben de la base de dades en castellà: es tradueixen aquí
    const T = {
        'Gasto de la UE en España (sin Next Generation)': 'Despesa de la UE a Espanya (sense Next Generation)',
        'Next Generation EU recibido': 'Next Generation EU rebut',
        'Aportación de España (contribución nacional y aranceles)': "Aportació d'Espanya (contribució nacional i aranzels)",
        'Saldo operativo (presupuesto ordinario)': 'Saldo operatiu (pressupost ordinari)',
        'Next Generation EU (saldo estimado)': 'Next Generation EU (saldo estimat)',
        'España': 'Espanya', 'Receptor neto': 'Receptor net', 'Contribuyente neto': 'Contribuent net',
        'UE-27': 'UE-27', 'Otros países': 'Altres països', 'Otros países de la UE': 'Altres països de la UE',
        'Cohesión (fondos regionales y sociales)': 'Cohesió (fons regionals i socials)',
        'Investigación, competitividad y redes': 'Recerca, competitivitat i xarxes',
        'PAC: pagos directos y mercados': 'PAC: pagaments directes i mercats',
        'Desarrollo rural, pesca y medio ambiente': 'Desenvolupament rural, pesca i medi ambient',
        'NextGenerationEU: Mecanismo de Recuperación': 'NextGenerationEU: Mecanisme de Recuperació',
        'Administración de la UE': 'Administració de la UE',
        'Otras (ciudadanía, seguridad, compensaciones...)': 'Altres (ciutadania, seguretat, compensacions...)',
        'NextGenerationEU: otros (REACT-EU, Transición Justa...)': 'NextGenerationEU: altres (REACT-EU, Transició Justa...)',
        'Recibido de la Comisión': 'Rebut de la Comissió',
        'Gastado por las administraciones': 'Gastat per les administracions',
        '1. Presupuestado (crédito definitivo)': '1. Pressupostat (crèdit definitiu)',
        '2. Gastado (obligaciones reconocidas)': '2. Gastat (obligacions reconegudes)',
        '3. Pagado': '3. Pagat',
        '2014-2020: España': '2014-2020: Espanya', '2014-2020: UE-27': '2014-2020: UE-27',
        '2021-2027: España': '2021-2027: Espanya', '2021-2027: UE-27': '2021-2027: UE-27'
    };
    const P = { AT: 'Àustria', BE: 'Bèlgica', BG: 'Bulgària', CY: 'Xipre', CZ: 'Txèquia', DE: 'Alemanya', DK: 'Dinamarca', EE: 'Estònia', ES: 'Espanya', FI: 'Finlàndia', FR: 'França', GB: 'Regne Unit', GR: 'Grècia', HR: 'Croàcia', HU: 'Hongria', IE: 'Irlanda', IT: 'Itàlia', LT: 'Lituània', LU: 'Luxemburg', LV: 'Letònia', MT: 'Malta', NL: 'Països Baixos', PL: 'Polònia', PT: 'Portugal', RO: 'Romania', SE: 'Suècia', SI: 'Eslovènia', SK: 'Eslovàquia', EU27_2020: 'UE-27' };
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
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incomplet)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt,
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
    '/ca' || t.ruta AS ruta,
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

# 🇪🇺 Espanya i els diners de la Unió Europea

El que Espanya aporta al pressupost de la Unió Europea, el que la UE gasta a Espanya i la diferència entre totes dues coses; quina part dels fons Next Generation ha arribat i s'ha gastat, i quina part dels fons de cohesió de cada comunitat s'ha cobrat. D'acord amb el principi d'aquest web, les xifres van **per habitant i descomptada la inflació** (euros de {saldo_resumen[0]?.anio_base}) o en **percentatge de la renda nacional**; els totals, com a dada secundària.

<Grid cols=4>
    <KpiCard
        title="Saldo d'Espanya amb el pressupost de la UE"
        value={saldo_resumen[0]?.saldo_ult_hab}
        formattedValue="{formatNumber(saldo_resumen[0]?.saldo_ult_hab, 0)} € per habitant"
        period="{saldo_resumen[0]?.anio_ult}, saldo operatiu sense Next Generation · {formatNumber(saldo_resumen[0]?.saldo_ult_meur, 0)} milions d'euros"
        direction="positive-up"
        source="Comissió Europea (elaboració pròpia)"
        sparklineData={saldo_es.map(d => ({...d, y: d.saldo_operativo_eur_hab_real}))}
    />
    <KpiCard
        title="Saldo acumulat des de {saldo_resumen[0]?.anio_ini}"
        value={saldo_resumen[0]?.acum_hab_real}
        formattedValue="{formatNumber(saldo_resumen[0]?.acum_hab_real, 0)} € per habitant"
        period="suma de cada any, euros de {saldo_resumen[0]?.anio_base} · {formatNumber(saldo_resumen[0]?.acum_meur_real / 1000, 0)} milers de milions en total"
        direction="positive-up"
        source="Comissió Europea (elaboració pròpia)"
        sparklineData={saldo_es.map(d => ({...d, y: d.saldo_operativo_acum_eur_hab_real}))}
    />
    <KpiCard
        title="Next Generation: subvencions gastades"
        value={rrf_es_ult[0]?.gastado_acum_pct_asignacion}
        formattedValue="{formatNumber(rrf_es_ult[0]?.gastado_acum_pct_asignacion, 0)} % de l'assignació"
        period="fins a {rrf_es_ult[0]?.anio} · rebut: {formatNumber(rrf_es_ult[0]?.recibido_acum_pct_asignacion, 0)} % · UE-27: {formatNumber(rrf_ue[0]?.gastado_acum_pct_asignacion, 0)} % gastat"
        direction="positive-up"
        source="Eurostat"
        sparklineData={rrf_es_sub.map(d => ({...d, y: d.gastado_acum_pct_asignacion}))}
    />
    <KpiCard
        title="Fons de cohesió 2021-2027 cobrats"
        value={coh_resumen[0]?.es_2127}
        formattedValue="{formatNumber(coh_resumen[0]?.es_2127, 0)} % del programat"
        period="{coh_resumen[0]?.anio_ult} (incomplet) · mitjana UE-27: {formatNumber(coh_resumen[0]?.ue_2127, 0)} %"
        direction="positive-up"
        source="Comissió Europea"
    />
</Grid>

## Aporta Espanya més del que rep?

Cada any Espanya paga al pressupost de la UE una **contribució nacional** (calculada sobre la seva renda i el seu IVA, i des del 2021 també sobre el plàstic no reciclat) i lliura els **aranzels** que cobra a les seves duanes. La UE gasta a Espanya en ajuts agrícoles, fons regionals, recerca i, des del 2021, en els fons Next Generation. El {saldo_resumen[0]?.anio_ult} el **saldo operatiu** d'Espanya va ser de {formatNumber(saldo_resumen[0]?.saldo_ult_meur, 0)} milions d'euros ({formatNumber(saldo_resumen[0]?.saldo_ult_hab, 0)} € per habitant, el {formatNumber(saldo_resumen[0]?.saldo_ult_pct, 2)} % de la renda nacional bruta). {#if saldo_resumen[0]?.anios_negativos > 0}Des de {saldo_resumen[0]?.anio_ini} Espanya ha tingut saldo negatiu (aporta més del que rep) en {saldo_resumen[0]?.anios_negativos} any(s); el primer, {saldo_resumen[0]?.primer_negativo}.{:else}Des de {saldo_resumen[0]?.anio_ini} el saldo ha estat positiu tots els anys.{/if} Comptant Next Generation, que la UE finança amb deute que es tornarà més endavant, el saldo estimat d'aquell any suma {formatNumber(saldo_resumen[0]?.ngeu_ult_meur, 0)} milions més.

<LineChart
    data={saldo_series_t}
    x=anio
    y=euros
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {saldo_resumen[0]?.anio_base}"
    seriesColors={{[tr('Gasto de la UE en España (sin Next Generation)')]: '#1d4ed8', [tr('Next Generation EU recibido')]: '#0f766e', [tr('Aportación de España (contribución nacional y aranceles)')]: '#b91c1c'}}
    title="El que la UE gasta a Espanya i el que Espanya aporta, per habitant (euros de {saldo_resumen[0]?.anio_base})"
/>

<BarChart
    data={saldo_barras_t}
    x=anio
    y=euros
    series=componente
    type=stacked
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {saldo_resumen[0]?.anio_base}"
    seriesColors={{[tr('Saldo operativo (presupuesto ordinario)')]: '#1d4ed8', [tr('Next Generation EU (saldo estimado)')]: '#5eead4'}}
    title="Saldo d'Espanya amb el pressupost de la UE per habitant (positiu = rep més del que aporta)"
/>

El saldo operatiu és el que fa servir la Comissió Europea per comparar països: no compta les despeses d'administració de les institucions (els sous de Brussel·les o Luxemburg) ni els aranzels, que es cobren al port d'entrada encara que la mercaderia vagi a un altre país, i reparteix la contribució nacional perquè la suma dels saldos de tots els països sigui zero. La Comissió va deixar de publicar-lo amb el marc 2021-2027; aquí es calcula amb el seu mètode (elaboració pròpia). El saldo per habitant més alt va ser el del {saldo_resumen[0]?.max_anio}: {formatNumber(saldo_resumen[0]?.max_hab, 0)} € d'avui per cada espanyol.

## Quant ha rebut Espanya des del 2000?

Sumant el saldo de cada any en euros de {saldo_resumen[0]?.anio_base}, entre {saldo_resumen[0]?.anio_ini} i {saldo_resumen[0]?.anio_ult} Espanya va rebre de la UE {formatNumber(saldo_resumen[0]?.acum_meur_real / 1000, 0)} milers de milions d'euros més del que va aportar, uns {formatNumber(saldo_resumen[0]?.acum_hab_real, 0)} € per habitant. És el saldo del pressupost ordinari; Next Generation va a part perquè les seves subvencions es tornaran als pressupostos del 2028 al 2058.

<LineChart
    data={saldo_es}
    x=anio
    y=saldo_operativo_acum_eur_hab_real
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant acumulats"
    colorPalette={['#1d4ed8']}
    title="Saldo operatiu acumulat d'Espanya des de {saldo_resumen[0]?.anio_ini}, per habitant (euros de {saldo_resumen[0]?.anio_base})"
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
    title="Saldo operatiu acumulat {saldo_resumen[0]?.anio_ini}-{saldo_resumen[0]?.anio_ult} per habitant, països membres des del 2004 (euros de {saldo_resumen[0]?.anio_base})"
/>

## Espanya davant dels altres països

El {saldo_resumen[0]?.anio_ult}, {paises_puesto[0]?.contribuyentes} dels {paises_puesto[0]?.paises} països van aportar més del que van rebre. Espanya ocupa el lloc {paises_puesto[0]?.puesto} de {paises_puesto[0]?.paises} per saldo per habitant (de més receptor a més contribuent).

<BarChart
    data={paises_ult_t}
    x=pais
    y=saldo_operativo_eur_hab_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{[tr('España')]: '#b91c1c', [tr('Receptor neto')]: '#1d4ed8', [tr('Contribuyente neto')]: '#94a3b8'}}
    title="Saldo operatiu per habitant el {saldo_resumen[0]?.anio_ult} (euros)"
/>

<MapaMundo data={paises_ult_t} vista="europa" decimales={0} unidad="€ per habitant" sentido="neutro" title="Saldo operatiu amb el pressupost de la UE per habitant, {saldo_resumen[0]?.anio_ult}" height={520} />

<LineChart
    data={comparacion_t}
    x=anio
    y=saldo_operativo_pct_rnb
    series=pais
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% de la RNB"
    seriesColors={{[P.ES]: '#b91c1c', [P.DE]: '#111827', [P.FR]: '#1d4ed8', [P.IT]: '#0f766e', [P.PT]: '#f59e0b', [P.PL]: '#94a3b8'}}
    title="Saldo operatiu en % de la renda nacional bruta"
/>

## En què gasta la UE a Espanya?

Des de {saldo_resumen[0]?.anio_ini} la UE ha gastat a Espanya {formatNumber(pac_es[0]?.total_meur / 1000, 0)} milers de milions d'euros corrents; {formatNumber(pac_es[0]?.pac_total_meur / pac_es[0]?.total_meur / 0.01, 0)} de cada 100 van ser de la Política Agrícola Comuna (pagaments directes, mercats i desenvolupament rural) i {formatNumber(pac_es[0]?.cohesion_total_meur / pac_es[0]?.total_meur / 0.01, 0)} dels fons de cohesió. Les partides canvien amb cada marc financer (2000-2006, 2007-2013, 2014-2020, 2021-2027); aquí s'agrupen en polítiques comparables.

<BarChart
    data={politicas_es_t}
    x=anio
    y=gasto_eur_hab_real
    series=politica
    type=stacked
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {saldo_resumen[0]?.anio_base}"
    colorPalette={['#64748b', '#1d4ed8', '#65a30d', '#0f766e', '#5eead4', '#f59e0b', '#a855f7']}
    title="Despesa de la UE a Espanya per política, per habitant (euros de {saldo_resumen[0]?.anio_base})"
/>

<DataTable data={politicas_ult_t} rows=all>
    <Column id=politica title="Política ({saldo_resumen[0]?.anio_ult})" />
    <Column id=es_eur_hab title="Espanya (€ per hab.)" fmt='#,##0' />
    <Column id=ue_eur_hab title="Mitjana UE-27 (€ per hab.)" fmt='#,##0' />
    <Column id=es_pct_rnb title="Espanya (% RNB)" fmt='0.00' />
    <Column id=es_meur title="Espanya (milions €)" fmt='#,##0' />
</DataTable>

## Next Generation: el que s'ha rebut i el que s'ha gastat

El **Mecanisme de Recuperació i Resiliència** (MRR) és el nucli de Next Generation EU: la UE s'endeuta i reparteix subvencions i préstecs a canvi de reformes i inversions amb fites pactades. Segons els comptes nacionals que publica Eurostat, fins al {rrf_es_ult[0]?.anio} Espanya havia rebut {formatNumber(rrf_es_ult[0]?.recibido_acum_meur / 1000, 1)} milers de milions d'euros en subvencions del MRR ({formatNumber(rrf_es_ult[0]?.recibido_acum_pct_asignacion, 0)} % de la seva assignació) i les administracions n'havien gastat {formatNumber(rrf_es_ult[0]?.gastado_acum_meur / 1000, 1)} milers de milions finançats amb aquests fons ({formatNumber(rrf_es_ult[0]?.gastado_acum_pct_asignacion, 0)} %). A la UE-27 el que s'ha gastat és el {formatNumber(rrf_ue[0]?.gastado_acum_pct_asignacion, 0)} % de les subvencions assignades.

<BarChart
    data={rrf_es_barras_t}
    x=anio
    y=euros
    series=flujo
    type=grouped
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {saldo_resumen[0]?.anio_base}"
    seriesColors={{[tr('Recibido de la Comisión')]: '#0f766e', [tr('Gastado por las administraciones')]: '#1d4ed8'}}
    title="MRR a Espanya: fons rebuts i despesa finançada amb ells, subvencions i préstecs (per habitant)"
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
    title="Subvencions del MRR gastades fins al {rrf_es_ult[0]?.anio}, % de l'assignació de cada país"
/>

<DataTable data={rrf_paises_t} rows=all>
    <Column id=pais title="País" />
    <Column id=asignacion_estimada_eur_hab title="Subvencions assignades (€ per hab., estimació)" fmt='#,##0' />
    <Column id=recibido_acum_pct_asignacion title="Rebut (% assignació)" fmt='0' />
    <Column id=gastado_acum_pct_asignacion title="Gastat (% assignació)" fmt='0' contentType=colorscale colorScale=positive />
    <Column id=recibido_acum_eur_hab_real title="Rebut (€ per hab., reals)" fmt='#,##0' />
    <Column id=gastado_acum_eur_hab_real title="Gastat (€ per hab., reals)" fmt='#,##0' />
</DataTable>

El termini per complir les fites del MRR acaba l'agost del 2026 i els últims pagaments de la Comissió, a final d'aquell any. «Gastat» és la despesa de les administracions que els comptes nacionals atribueixen al MRR (Eurostat, gov_rrf_use), que no coincideix amb el que s'ha compromès ni amb les convocatòries resoltes.

## El MRR al pressupost de l'Estat: pressupostat davant de gastat

Els fons del MRR que gestiona l'Administració General de l'Estat van en un servei propi (el 50) de cada ministeri. Comparant el que s'ha pressupostat (crèdit definitiu) amb el que s'ha gastat (obligacions reconegudes) i pagat, amb l'execució mensual de la Intervenció General de l'Estat (elaboració pròpia): el {mrr_resumen[0]?.anio_ult} l'Estat va reconèixer obligacions pel {formatNumber(mrr_resumen[0]?.ejec_ult, 0)} % del crèdit del MRR, davant del {formatNumber(mrr_resumen[0]?.ejec_ini, 0)} % del {mrr_resumen[0]?.anio_ini}, i van quedar sense executar {formatNumber(mrr_resumen[0]?.sin_ejecutar_ult, 0)} milions. Del que es va gastar aquell any se n'havia pagat el {formatNumber(mrr_resumen[0]?.pagado_ult, 0)} % al tancament. Entre {mrr_resumen[0]?.anio_ini} i {mrr_resumen[0]?.anio_ult}, el crèdit va sumar {formatNumber(mrr_resumen[0]?.credito_total / 1000, 1)} milers de milions i les obligacions {formatNumber(mrr_resumen[0]?.obligaciones_total / 1000, 1)} milers de milions ({formatNumber(mrr_resumen[0]?.ejec_total, 0)} %).

<BarChart
    data={mrr_barras_t}
    x=anio_txt
    y=meur
    series=fase
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="milions d'euros de {mrr_ejec[0]?.anio_base}"
    seriesColors={{[tr('1. Presupuestado (crédito definitivo)')]: '#94a3b8', [tr('2. Gastado (obligaciones reconocidas)')]: '#1d4ed8', [tr('3. Pagado')]: '#0f766e'}}
    title="MRR al pressupost de l'Estat: pressupostat, gastat i pagat (milions d'euros de {mrr_ejec[0]?.anio_base})"
/>

<LineChart
    data={mrr_ejec}
    x=anio_txt
    y=ejecucion_pct
    sort=false
    yFmt='0"%"'
    yAxisTitle="% del crèdit definitiu"
    colorPalette={['#1d4ed8']}
    title="Execució del MRR al pressupost de l'Estat: obligacions en % del crèdit definitiu"
/>

Una part del crèdit no gastat un any s'incorpora al següent: el servei 50 no està subjecte als límits habituals per arrossegar romanents, així que el que s'ha pressupostat en diversos anys no se suma sense més. Els ministeris canvien de nom amb cada Govern; aquesta és l'execució de l'últim any tancat (noms dels ministeris en castellà):

<DataTable data={mrr_ministerios} rows=all>
    <Column id=ministerio title="Ministeri" />
    <Column id=credito_definitivo_meur title="Crèdit definitiu (milions €)" fmt='#,##0' />
    <Column id=obligaciones_meur title="Obligacions (milions €)" fmt='#,##0' />
    <Column id=pagos_meur title="Pagaments (milions €)" fmt='#,##0' />
    <Column id=credito_sin_ejecutar_meur title="Sense executar (milions €)" fmt='#,##0' />
    <Column id=ejecucion_pct title="Execució (%)" fmt='0' contentType=colorscale colorScale=positive />
</DataTable>

<BarChart
    data={mrr_componentes}
    x=componente
    y=obligaciones_meur_real
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e']}
    title="Obligacions reconegudes del MRR al pressupost de l'Estat per component del Pla (en castellà), suma des del 2021 (milions d'euros de {mrr_ejec[0]?.anio_base})"
/>

## Fons de cohesió: quant s'ha cobrat?

Els fons de cohesió (FEDER, Fons Social Europeu, Fons de Transició Justa...) i els de desenvolupament rural i pesca es programen per a set anys i es poden gastar fins a tres anys després. L'**absorció** és el que la Comissió ha pagat (bestretes i reemborsaments de despesa certificada) sobre el que s'ha programat. Del període 2014-2020, Espanya n'ha cobrat el {formatNumber(coh_resumen[0]?.es_1420, 0)} % (UE-27: {formatNumber(coh_resumen[0]?.ue_1420, 0)} %); en acabar el 2020 en portava el {formatNumber(coh_resumen[0]?.es_1420_en_2020, 0)} % (UE-27: {formatNumber(coh_resumen[0]?.ue_1420_en_2020, 0)} %). Del període 2021-2027, amb {formatNumber(coh_resumen[0]?.es_2127_plan / 1000, 1)} milers de milions programats per a Espanya ({formatNumber(coh_resumen[0]?.es_2127_plan_hab, 0)} € per habitant), en porta el {formatNumber(coh_resumen[0]?.es_2127, 0)} % el {coh_resumen[0]?.anio_ult}, lloc {coh_resumen[0]?.puesto_2127} de {coh_resumen[0]?.paises_2127}.

<LineChart
    data={coh_serie_t}
    x=anio
    y=absorcion_pct
    series=serie
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% del programat pagat per la UE"
    seriesColors={{[tr('2014-2020: España')]: '#b91c1c', [tr('2014-2020: UE-27')]: '#fca5a5', [tr('2021-2027: España')]: '#1d4ed8', [tr('2021-2027: UE-27')]: '#93c5fd'}}
    title="Absorció dels fons de cohesió, desenvolupament rural i pesca: Espanya i UE-27 (a final de cada any; {coh_resumen[0]?.anio_ult} incomplet)"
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
    title="Fons 2021-2027 pagats per la UE en % del programat, {coh_resumen[0]?.anio_ult} (incomplet)"
/>

### Per comunitat autònoma

Absorció dels programes regionals de cada comunitat (elaboració pròpia): FEDER i Fons Social Europeu i, el 2014-2020, desenvolupament rural (FEADER). Els programes estatals i plurirregionals, que també inverteixen a les comunitats, no es poden repartir amb aquestes dades. En el període 2021-2027 la comunitat que més ha cobrat del que tenia programat és {coh_ccaa_ext[0]?.max_nombre} ({formatNumber(coh_ccaa_ext[0]?.max_valor, 0)} %) i la que menys {coh_ccaa_ext[0]?.min_nombre} ({formatNumber(coh_ccaa_ext[0]?.min_valor, 0)} %). Per habitant, la que més té programat és {coh_ccaa_ext[0]?.hab_max_nombre}, amb {formatNumber(coh_ccaa_ext[0]?.hab_max_valor, 0)} €.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Comissió Europea"
    title="Programes regionals 2021-2027: % del programat pagat per la UE"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'absorcion_2127_pct', title: 'Absorció 2021-2027', fmt: '0"%"'},
        {id: 'planificado_2127_eur_hab', title: 'Programat 2021-2027 (€ per hab.)', fmt: 'num0'},
        {id: 'absorcion_1420_pct', title: 'Absorció 2014-2020', fmt: '0.0"%"'}
    ]}
/>

<DataTable data={coh_ccaa} rows=all link=ruta>
    <Column id=ccaa title="Comunitat" />
    <Column id=planificado_2127_eur_hab title="Programat 2021-2027 (€ per hab.)" fmt='#,##0' />
    <Column id=absorcion_2127_pct title="Cobrat 2021-2027 (%)" fmt='0.0' contentType=colorscale colorScale=positive />
    <Column id=planificado_1420_eur_hab title="Programat 2014-2020 (€ per hab.)" fmt='#,##0' />
    <Column id=absorcion_1420_pct title="Cobrat 2014-2020 (%)" fmt='0.0' />
</DataTable>

Més sobre els comptes de l'Estat a [Ingressos](/ca/cuentas-publicas/ingresos) i [Despeses](/ca/cuentas-publicas/gastos).

---

**Fonts:** [Comissió Europea, EU spending and revenue 2000-{saldo_resumen[0]?.anio_ult}](https://commission.europa.eu/strategy-and-policy/eu-budget/long-term-eu-budget/2021-2027/spending-and-revenue_en) (despesa assignada i recursos propis per Estat membre); [Eurostat, gov_rrf_fa](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_fa/default/table) i [gov_rrf_use](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_use/default/table) (fons del MRR rebuts i despesa finançada amb ells); [Intervenció General de l'Administració de l'Estat, execució mensual del pressupost](https://www.igae.pap.hacienda.gob.es/sitios/igae/es-ES/Contabilidad/ContabilidadPublica/CPE/EjecucionPresupuestaria/Paginas/imejecucionpresupuesto.aspx) (quadres del Mecanisme de Recuperació i Resiliència); [Comissió Europea, Cohesion Open Data Platform](https://cohesiondata.ec.europa.eu/) (pagaments de la UE dels períodes [2014-2020](https://cohesiondata.ec.europa.eu/d/gayr-92qh) i [2021-2027](https://cohesiondata.ec.europa.eu/d/pbbz-hmfu)); població d'Eurostat i de l'INE. Euros constants amb l'índex de preus harmonitzat de cada país (Eurostat) o, en les xifres de l'Estat, l'IPC de l'INE.

**Notes:** el saldo operatiu, el saldo estimat de Next Generation, el saldo acumulat, la comparació entre el que s'ha pressupostat i el que s'ha gastat del MRR i l'absorció per comunitat són **elaboració pròpia**; el mètode és a [docs/elaboracion-propia/fondosue.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/fondosue.md). El quadre de comandament del MRR de la Comissió (desemborsaments per data, fites i objectius) no té descàrrega oberta i no s'inclou. El Regne Unit apareix als càlculs fins al 2020, però no a les comparacions de l'últim any.
