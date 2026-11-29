---
title: España e o diñeiro da Unión Europea
description: "O que España achega ao orzamento da UE e o que recibe, por política e fronte aos demais países, en euros por habitante descontada a inflación; os fondos Next Generation (Mecanismo de Recuperación) recibidos, gastados e executados no orzamento do Estado, e a absorción dos fondos de cohesión por comunidade."
i18n_origen: ee8f8d0b6f4c
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // As etiquetas e os nomes de país chegan da base de datos en castelán: tradúcense aquí
    const T = {
        'Gasto de la UE en España (sin Next Generation)': 'Gasto da UE en España (sen Next Generation)',
        'Next Generation EU recibido': 'Next Generation EU recibido',
        'Aportación de España (contribución nacional y aranceles)': 'Achega de España (contribución nacional e aranceis)',
        'Saldo operativo (presupuesto ordinario)': 'Saldo operativo (orzamento ordinario)',
        'Next Generation EU (saldo estimado)': 'Next Generation EU (saldo estimado)',
        'España': 'España', 'Receptor neto': 'Receptor neto', 'Contribuyente neto': 'Contribuínte neto',
        'UE-27': 'UE-27', 'Otros países': 'Outros países', 'Otros países de la UE': 'Outros países da UE',
        'Cohesión (fondos regionales y sociales)': 'Cohesión (fondos rexionais e sociais)',
        'Investigación, competitividad y redes': 'Investigación, competitividade e redes',
        'PAC: pagos directos y mercados': 'PAC: pagamentos directos e mercados',
        'Desarrollo rural, pesca y medio ambiente': 'Desenvolvemento rural, pesca e medio ambiente',
        'NextGenerationEU: Mecanismo de Recuperación': 'NextGenerationEU: Mecanismo de Recuperación',
        'Administración de la UE': 'Administración da UE',
        'Otras (ciudadanía, seguridad, compensaciones...)': 'Outras (cidadanía, seguridade, compensacións...)',
        'NextGenerationEU: otros (REACT-EU, Transición Justa...)': 'NextGenerationEU: outros (REACT-EU, Transición Xusta...)',
        'Recibido de la Comisión': 'Recibido da Comisión',
        'Gastado por las administraciones': 'Gastado polas administracións',
        '1. Presupuestado (crédito definitivo)': '1. Orzado (crédito definitivo)',
        '2. Gastado (obligaciones reconocidas)': '2. Gastado (obrigas recoñecidas)',
        '3. Pagado': '3. Pagado',
        '2014-2020: España': '2014-2020: España', '2014-2020: UE-27': '2014-2020: UE-27',
        '2021-2027: España': '2021-2027: España', '2021-2027: UE-27': '2021-2027: UE-27'
    };
    const P = { AT: 'Austria', BE: 'Bélxica', BG: 'Bulgaria', CY: 'Chipre', CZ: 'Chequia', DE: 'Alemaña', DK: 'Dinamarca', EE: 'Estonia', ES: 'España', FI: 'Finlandia', FR: 'Francia', GB: 'Reino Unido', GR: 'Grecia', HR: 'Croacia', HU: 'Hungría', IE: 'Irlanda', IT: 'Italia', LT: 'Lituania', LU: 'Luxemburgo', LV: 'Letonia', MT: 'Malta', NL: 'Países Baixos', PL: 'Polonia', PT: 'Portugal', RO: 'Romanía', SE: 'Suecia', SI: 'Eslovenia', SK: 'Eslovaquia', EU27_2020: 'UE-27' };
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
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt,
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
    '/gl' || t.ruta AS ruta,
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

# 🇪🇺 España e o diñeiro da Unión Europea

O que España achega ao orzamento da Unión Europea, o que a UE gasta en España e a diferenza entre as dúas cousas; que parte dos fondos Next Generation chegou e se gastou, e que parte dos fondos de cohesión de cada comunidade se cobrou. Seguindo o principio desta web, as cifras van **por habitante e descontada a inflación** (euros de {saldo_resumen[0]?.anio_base}) ou en **porcentaxe da renda nacional**; os totais, como dato secundario.

<Grid cols=4>
    <KpiCard
        title="Saldo de España co orzamento da UE"
        value={saldo_resumen[0]?.saldo_ult_hab}
        formattedValue="{formatNumber(saldo_resumen[0]?.saldo_ult_hab, 0)} € por habitante"
        period="{saldo_resumen[0]?.anio_ult}, saldo operativo sen Next Generation · {formatNumber(saldo_resumen[0]?.saldo_ult_meur, 0)} millóns de euros"
        direction="positive-up"
        source="Comisión Europea (elaboración propia)"
        sparklineData={saldo_es.map(d => ({...d, y: d.saldo_operativo_eur_hab_real}))}
    />
    <KpiCard
        title="Saldo acumulado desde {saldo_resumen[0]?.anio_ini}"
        value={saldo_resumen[0]?.acum_hab_real}
        formattedValue="{formatNumber(saldo_resumen[0]?.acum_hab_real, 0)} € por habitante"
        period="suma de cada ano, euros de {saldo_resumen[0]?.anio_base} · {formatNumber(saldo_resumen[0]?.acum_meur_real / 1000, 0)} mil millóns en total"
        direction="positive-up"
        source="Comisión Europea (elaboración propia)"
        sparklineData={saldo_es.map(d => ({...d, y: d.saldo_operativo_acum_eur_hab_real}))}
    />
    <KpiCard
        title="Next Generation: subvencións gastadas"
        value={rrf_es_ult[0]?.gastado_acum_pct_asignacion}
        formattedValue="{formatNumber(rrf_es_ult[0]?.gastado_acum_pct_asignacion, 0)} % da asignación"
        period="ata {rrf_es_ult[0]?.anio} · recibido: {formatNumber(rrf_es_ult[0]?.recibido_acum_pct_asignacion, 0)} % · UE-27: {formatNumber(rrf_ue[0]?.gastado_acum_pct_asignacion, 0)} % gastado"
        direction="positive-up"
        source="Eurostat"
        sparklineData={rrf_es_sub.map(d => ({...d, y: d.gastado_acum_pct_asignacion}))}
    />
    <KpiCard
        title="Fondos de cohesión 2021-2027 cobrados"
        value={coh_resumen[0]?.es_2127}
        formattedValue="{formatNumber(coh_resumen[0]?.es_2127, 0)} % do programado"
        period="{coh_resumen[0]?.anio_ult} (incompleto) · media UE-27: {formatNumber(coh_resumen[0]?.ue_2127, 0)} %"
        direction="positive-up"
        source="Comisión Europea"
    />
</Grid>

## Achega España máis do que recibe?

Cada ano España paga ao orzamento da UE unha **contribución nacional** (calculada sobre a súa renda e o seu IVE, e desde 2021 tamén sobre o plástico non reciclado) e entrega os **aranceis** que cobra nas súas aduanas. A UE gasta en España en axudas agrícolas, fondos rexionais, investigación e, desde 2021, nos fondos Next Generation. En {saldo_resumen[0]?.anio_ult} o **saldo operativo** de España foi de {formatNumber(saldo_resumen[0]?.saldo_ult_meur, 0)} millóns de euros ({formatNumber(saldo_resumen[0]?.saldo_ult_hab, 0)} € por habitante, o {formatNumber(saldo_resumen[0]?.saldo_ult_pct, 2)} % da renda nacional bruta). {#if saldo_resumen[0]?.anios_negativos > 0}Desde {saldo_resumen[0]?.anio_ini} España tivo saldo negativo (achega máis do que recibe) en {saldo_resumen[0]?.anios_negativos} ano(s); o primeiro, {saldo_resumen[0]?.primer_negativo}.{:else}Desde {saldo_resumen[0]?.anio_ini} o saldo foi positivo todos os anos.{/if} Contando Next Generation, que a UE financia con débeda que se devolverá máis adiante, o saldo estimado dese ano suma {formatNumber(saldo_resumen[0]?.ngeu_ult_meur, 0)} millóns máis.

<LineChart
    data={saldo_series_t}
    x=anio
    y=euros
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {saldo_resumen[0]?.anio_base}"
    seriesColors={{[tr('Gasto de la UE en España (sin Next Generation)')]: '#1d4ed8', [tr('Next Generation EU recibido')]: '#0f766e', [tr('Aportación de España (contribución nacional y aranceles)')]: '#b91c1c'}}
    title="O que a UE gasta en España e o que España achega, por habitante (euros de {saldo_resumen[0]?.anio_base})"
/>

<BarChart
    data={saldo_barras_t}
    x=anio
    y=euros
    series=componente
    type=stacked
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {saldo_resumen[0]?.anio_base}"
    seriesColors={{[tr('Saldo operativo (presupuesto ordinario)')]: '#1d4ed8', [tr('Next Generation EU (saldo estimado)')]: '#5eead4'}}
    title="Saldo de España co orzamento da UE por habitante (positivo = recibe máis do que achega)"
/>

O saldo operativo é o que usa a Comisión Europea para comparar países: non conta os gastos de administración das institucións (os soldos de Bruxelas ou Luxemburgo) nin os aranceis, que se cobran no porto de entrada aínda que a mercadoría vaia a outro país, e reparte a contribución nacional para que a suma dos saldos de todos os países sexa cero. A Comisión deixou de publicalo co marco 2021-2027; aquí calcúlase co seu método (elaboración propia). O maior saldo por habitante foi o de {saldo_resumen[0]?.max_anio}: {formatNumber(saldo_resumen[0]?.max_hab, 0)} € de hoxe por cada español.

## Canto recibiu España desde 2000?

Sumando o saldo de cada ano en euros de {saldo_resumen[0]?.anio_base}, entre {saldo_resumen[0]?.anio_ini} e {saldo_resumen[0]?.anio_ult} España recibiu da UE {formatNumber(saldo_resumen[0]?.acum_meur_real / 1000, 0)} mil millóns de euros máis do que achegou, uns {formatNumber(saldo_resumen[0]?.acum_hab_real, 0)} € por habitante. É o saldo do orzamento ordinario; Next Generation vai á parte porque as súas subvencións se devolverán nos orzamentos de 2028 a 2058.

<LineChart
    data={saldo_es}
    x=anio
    y=saldo_operativo_acum_eur_hab_real
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante acumulados"
    colorPalette={['#1d4ed8']}
    title="Saldo operativo acumulado de España desde {saldo_resumen[0]?.anio_ini}, por habitante (euros de {saldo_resumen[0]?.anio_base})"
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
    title="Saldo operativo acumulado {saldo_resumen[0]?.anio_ini}-{saldo_resumen[0]?.anio_ult} por habitante, países membros desde 2004 (euros de {saldo_resumen[0]?.anio_base})"
/>

## España fronte aos demais países

En {saldo_resumen[0]?.anio_ult}, {paises_puesto[0]?.contribuyentes} dos {paises_puesto[0]?.paises} países achegaron máis do que recibiron. España ocupa o posto {paises_puesto[0]?.puesto} de {paises_puesto[0]?.paises} por saldo por habitante (de máis receptor a máis contribuínte).

<BarChart
    data={paises_ult_t}
    x=pais
    y=saldo_operativo_eur_hab_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{[tr('España')]: '#b91c1c', [tr('Receptor neto')]: '#1d4ed8', [tr('Contribuyente neto')]: '#94a3b8'}}
    title="Saldo operativo por habitante en {saldo_resumen[0]?.anio_ult} (euros)"
/>

<MapaMundo data={paises_ult_t} vista="europa" decimales={0} unidad="€ por habitante" sentido="neutro" title="Saldo operativo co orzamento da UE por habitante, {saldo_resumen[0]?.anio_ult}" height={520} />

<LineChart
    data={comparacion_t}
    x=anio
    y=saldo_operativo_pct_rnb
    series=pais
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% da RNB"
    seriesColors={{[P.ES]: '#b91c1c', [P.DE]: '#111827', [P.FR]: '#1d4ed8', [P.IT]: '#0f766e', [P.PT]: '#f59e0b', [P.PL]: '#94a3b8'}}
    title="Saldo operativo en % da renda nacional bruta"
/>

## En que gasta a UE en España?

Desde {saldo_resumen[0]?.anio_ini} a UE gastou en España {formatNumber(pac_es[0]?.total_meur / 1000, 0)} mil millóns de euros correntes; {formatNumber(pac_es[0]?.pac_total_meur / pac_es[0]?.total_meur / 0.01, 0)} de cada 100 foron da Política Agrícola Común (pagamentos directos, mercados e desenvolvemento rural) e {formatNumber(pac_es[0]?.cohesion_total_meur / pac_es[0]?.total_meur / 0.01, 0)} dos fondos de cohesión. As partidas cambian con cada marco financeiro (2000-2006, 2007-2013, 2014-2020, 2021-2027); aquí agrúpanse en políticas comparables.

<BarChart
    data={politicas_es_t}
    x=anio
    y=gasto_eur_hab_real
    series=politica
    type=stacked
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {saldo_resumen[0]?.anio_base}"
    colorPalette={['#64748b', '#1d4ed8', '#65a30d', '#0f766e', '#5eead4', '#f59e0b', '#a855f7']}
    title="Gasto da UE en España por política, por habitante (euros de {saldo_resumen[0]?.anio_base})"
/>

<DataTable data={politicas_ult_t} rows=all>
    <Column id=politica title="Política ({saldo_resumen[0]?.anio_ult})" />
    <Column id=es_eur_hab title="España (€ por hab.)" fmt='#,##0' />
    <Column id=ue_eur_hab title="Media UE-27 (€ por hab.)" fmt='#,##0' />
    <Column id=es_pct_rnb title="España (% RNB)" fmt='0.00' />
    <Column id=es_meur title="España (millóns €)" fmt='#,##0' />
</DataTable>

## Next Generation: o recibido e o gastado

O **Mecanismo de Recuperación e Resiliencia** (MRR) é o núcleo de Next Generation EU: a UE endébedase e reparte subvencións e préstamos a cambio de reformas e investimentos con fitos pactados. Segundo as contas nacionais que publica Eurostat, ata {rrf_es_ult[0]?.anio} España recibira {formatNumber(rrf_es_ult[0]?.recibido_acum_meur / 1000, 1)} mil millóns de euros en subvencións do MRR ({formatNumber(rrf_es_ult[0]?.recibido_acum_pct_asignacion, 0)} % da súa asignación) e as administracións gastaran {formatNumber(rrf_es_ult[0]?.gastado_acum_meur / 1000, 1)} mil millóns financiados con elas ({formatNumber(rrf_es_ult[0]?.gastado_acum_pct_asignacion, 0)} %). Na UE-27 o gastado é o {formatNumber(rrf_ue[0]?.gastado_acum_pct_asignacion, 0)} % das subvencións asignadas.

<BarChart
    data={rrf_es_barras_t}
    x=anio
    y=euros
    series=flujo
    type=grouped
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {saldo_resumen[0]?.anio_base}"
    seriesColors={{[tr('Recibido de la Comisión')]: '#0f766e', [tr('Gastado por las administraciones')]: '#1d4ed8'}}
    title="MRR en España: fondos recibidos e gasto financiado con eles, subvencións e préstamos (por habitante)"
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
    title="Subvencións do MRR gastadas ata {rrf_es_ult[0]?.anio}, % da asignación de cada país"
/>

<DataTable data={rrf_paises_t} rows=all>
    <Column id=pais title="País" />
    <Column id=asignacion_estimada_eur_hab title="Subvencións asignadas (€ por hab., estimación)" fmt='#,##0' />
    <Column id=recibido_acum_pct_asignacion title="Recibido (% asignación)" fmt='0' />
    <Column id=gastado_acum_pct_asignacion title="Gastado (% asignación)" fmt='0' contentType=colorscale colorScale=positive />
    <Column id=recibido_acum_eur_hab_real title="Recibido (€ por hab., reais)" fmt='#,##0' />
    <Column id=gastado_acum_eur_hab_real title="Gastado (€ por hab., reais)" fmt='#,##0' />
</DataTable>

O prazo para cumprir os fitos do MRR remata en agosto de 2026 e os últimos pagamentos da Comisión, a final dese ano. «Gastado» é o gasto das administracións que as contas nacionais atribúen ao MRR (Eurostat, gov_rrf_use), que non coincide co comprometido nin coas convocatorias resoltas.

## O MRR no orzamento do Estado: orzado fronte a gastado

Os fondos do MRR que xestiona a Administración Xeral do Estado van nun servizo propio (o 50) de cada ministerio. Comparando o orzado (crédito definitivo) co gastado (obrigas recoñecidas) e o pagado, coa execución mensual da Intervención Xeral do Estado (elaboración propia): en {mrr_resumen[0]?.anio_ult} o Estado recoñeceu obrigas polo {formatNumber(mrr_resumen[0]?.ejec_ult, 0)} % do crédito do MRR, fronte ao {formatNumber(mrr_resumen[0]?.ejec_ini, 0)} % de {mrr_resumen[0]?.anio_ini}, e quedaron sen executar {formatNumber(mrr_resumen[0]?.sin_ejecutar_ult, 0)} millóns. Do gastado ese ano pagárase o {formatNumber(mrr_resumen[0]?.pagado_ult, 0)} % ao peche. Entre {mrr_resumen[0]?.anio_ini} e {mrr_resumen[0]?.anio_ult}, o crédito sumou {formatNumber(mrr_resumen[0]?.credito_total / 1000, 1)} mil millóns e as obrigas {formatNumber(mrr_resumen[0]?.obligaciones_total / 1000, 1)} mil millóns ({formatNumber(mrr_resumen[0]?.ejec_total, 0)} %).

<BarChart
    data={mrr_barras_t}
    x=anio_txt
    y=meur
    series=fase
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="millóns de euros de {mrr_ejec[0]?.anio_base}"
    seriesColors={{[tr('1. Presupuestado (crédito definitivo)')]: '#94a3b8', [tr('2. Gastado (obligaciones reconocidas)')]: '#1d4ed8', [tr('3. Pagado')]: '#0f766e'}}
    title="MRR no orzamento do Estado: orzado, gastado e pagado (millóns de euros de {mrr_ejec[0]?.anio_base})"
/>

<LineChart
    data={mrr_ejec}
    x=anio_txt
    y=ejecucion_pct
    sort=false
    yFmt='0"%"'
    yAxisTitle="% do crédito definitivo"
    colorPalette={['#1d4ed8']}
    title="Execución do MRR no orzamento do Estado: obrigas en % do crédito definitivo"
/>

Unha parte do crédito non gastado un ano incorpórase ao seguinte: o servizo 50 non está suxeito aos límites habituais para arrastrar remanentes, así que o orzado de varios anos non se suma sen máis. Os ministerios cambian de nome con cada Goberno; esta é a execución do último ano pechado (nomes dos ministerios en castelán):

<DataTable data={mrr_ministerios} rows=all>
    <Column id=ministerio title="Ministerio" />
    <Column id=credito_definitivo_meur title="Crédito definitivo (mill. €)" fmt='#,##0' />
    <Column id=obligaciones_meur title="Obrigas (mill. €)" fmt='#,##0' />
    <Column id=pagos_meur title="Pagamentos (mill. €)" fmt='#,##0' />
    <Column id=credito_sin_ejecutar_meur title="Sen executar (mill. €)" fmt='#,##0' />
    <Column id=ejecucion_pct title="Execución (%)" fmt='0' contentType=colorscale colorScale=positive />
</DataTable>

<BarChart
    data={mrr_componentes}
    x=componente
    y=obligaciones_meur_real
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e']}
    title="Obrigas recoñecidas do MRR no orzamento do Estado por compoñente do Plan (en castelán), suma desde 2021 (millóns de euros de {mrr_ejec[0]?.anio_base})"
/>

## Fondos de cohesión: canto se cobrou?

Os fondos de cohesión (FEDER, Fondo Social Europeo, Fondo de Transición Xusta...) e os de desenvolvemento rural e pesca prográmanse para sete anos e pódense gastar ata tres anos despois. A **absorción** é o que a Comisión pagou (anticipos e reembolsos de gasto certificado) sobre o programado. Do período 2014-2020, España cobrou o {formatNumber(coh_resumen[0]?.es_1420, 0)} % (UE-27: {formatNumber(coh_resumen[0]?.ue_1420, 0)} %); ao rematar 2020 levaba o {formatNumber(coh_resumen[0]?.es_1420_en_2020, 0)} % (UE-27: {formatNumber(coh_resumen[0]?.ue_1420_en_2020, 0)} %). Do período 2021-2027, con {formatNumber(coh_resumen[0]?.es_2127_plan / 1000, 1)} mil millóns programados para España ({formatNumber(coh_resumen[0]?.es_2127_plan_hab, 0)} € por habitante), leva o {formatNumber(coh_resumen[0]?.es_2127, 0)} % en {coh_resumen[0]?.anio_ult}, posto {coh_resumen[0]?.puesto_2127} de {coh_resumen[0]?.paises_2127}.

<LineChart
    data={coh_serie_t}
    x=anio
    y=absorcion_pct
    series=serie
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% do programado pagado pola UE"
    seriesColors={{[tr('2014-2020: España')]: '#b91c1c', [tr('2014-2020: UE-27')]: '#fca5a5', [tr('2021-2027: España')]: '#1d4ed8', [tr('2021-2027: UE-27')]: '#93c5fd'}}
    title="Absorción dos fondos de cohesión, desenvolvemento rural e pesca: España e UE-27 (a final de cada ano; {coh_resumen[0]?.anio_ult} incompleto)"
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
    title="Fondos 2021-2027 pagados pola UE en % do programado, {coh_resumen[0]?.anio_ult} (incompleto)"
/>

### Por comunidade autónoma

Absorción dos programas rexionais de cada comunidade (elaboración propia): FEDER e Fondo Social Europeo e, en 2014-2020, desenvolvemento rural (FEADER). Os programas estatais e plurirrexionais, que tamén invisten nas comunidades, non se poden repartir con estes datos. No período 2021-2027 a comunidade que máis cobrou do programado é {coh_ccaa_ext[0]?.max_nombre} ({formatNumber(coh_ccaa_ext[0]?.max_valor, 0)} %) e a que menos {coh_ccaa_ext[0]?.min_nombre} ({formatNumber(coh_ccaa_ext[0]?.min_valor, 0)} %). Por habitante, a que máis ten programado é {coh_ccaa_ext[0]?.hab_max_nombre}, con {formatNumber(coh_ccaa_ext[0]?.hab_max_valor, 0)} €.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Comisión Europea"
    title="Programas rexionais 2021-2027: % do programado pagado pola UE"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'absorcion_2127_pct', title: 'Absorción 2021-2027', fmt: '0"%"'},
        {id: 'planificado_2127_eur_hab', title: 'Programado 2021-2027 (€ por hab.)', fmt: 'num0'},
        {id: 'absorcion_1420_pct', title: 'Absorción 2014-2020', fmt: '0.0"%"'}
    ]}
/>

<DataTable data={coh_ccaa} rows=all link=ruta>
    <Column id=ccaa title="Comunidade" />
    <Column id=planificado_2127_eur_hab title="Programado 2021-2027 (€ por hab.)" fmt='#,##0' />
    <Column id=absorcion_2127_pct title="Cobrado 2021-2027 (%)" fmt='0.0' contentType=colorscale colorScale=positive />
    <Column id=planificado_1420_eur_hab title="Programado 2014-2020 (€ por hab.)" fmt='#,##0' />
    <Column id=absorcion_1420_pct title="Cobrado 2014-2020 (%)" fmt='0.0' />
</DataTable>

Máis sobre as contas do Estado en [Ingresos](/gl/cuentas-publicas/ingresos) e [Gastos](/gl/cuentas-publicas/gastos).

---

**Fontes:** [Comisión Europea, EU spending and revenue 2000-{saldo_resumen[0]?.anio_ult}](https://commission.europa.eu/strategy-and-policy/eu-budget/long-term-eu-budget/2021-2027/spending-and-revenue_en) (gasto asignado e recursos propios por Estado membro); [Eurostat, gov_rrf_fa](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_fa/default/table) e [gov_rrf_use](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_use/default/table) (fondos do MRR recibidos e gasto financiado con eles); [Intervención Xeral da Administración do Estado, execución mensual do orzamento](https://www.igae.pap.hacienda.gob.es/sitios/igae/es-ES/Contabilidad/ContabilidadPublica/CPE/EjecucionPresupuestaria/Paginas/imejecucionpresupuesto.aspx) (cadros do Mecanismo de Recuperación e Resiliencia); [Comisión Europea, Cohesion Open Data Platform](https://cohesiondata.ec.europa.eu/) (pagamentos da UE dos períodos [2014-2020](https://cohesiondata.ec.europa.eu/d/gayr-92qh) e [2021-2027](https://cohesiondata.ec.europa.eu/d/pbbz-hmfu)); poboación de Eurostat e do INE. Euros constantes co índice de prezos harmonizado de cada país (Eurostat) ou, nas cifras do Estado, o IPC do INE.

**Notas:** o saldo operativo, o saldo estimado de Next Generation, o saldo acumulado, a comparación entre o orzado e o gastado do MRR e a absorción por comunidade son **elaboración propia**; o método está en [docs/elaboracion-propia/fondosue.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/fondosue.md). O cadro de mando do MRR da Comisión (desembolsos por data, fitos e obxectivos) non ten descarga aberta e non se inclúe. O Reino Unido aparece nos cálculos ata 2020, pero non nas comparacións do último ano.
