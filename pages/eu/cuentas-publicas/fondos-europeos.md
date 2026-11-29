---
title: Espainia eta Europar Batasuneko dirua
description: "Espainiak EBko aurrekontuari ematen diona eta jasotzen duena, politikaren arabera eta beste herrialdeekin alderatuta, biztanleko eurotan eta inflazioa kenduta; Next Generation funtsak (Berreskuratze Mekanismoa) jaso, gastatu eta Estatuaren aurrekontuan gauzatutakoak, eta kohesio-funtsen xurgapena erkidegoka."
i18n_origen: ee8f8d0b6f4c
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Etiketak eta herrialdeen izenak datu-basetik gaztelaniaz datoz: hemen itzultzen dira
    const T = {
        'Gasto de la UE en España (sin Next Generation)': 'EBk Espainian egindako gastua (Next Generation gabe)',
        'Next Generation EU recibido': 'Jasotako Next Generation EU',
        'Aportación de España (contribución nacional y aranceles)': 'Espainiaren ekarpena (ekarpen nazionala eta muga-zergak)',
        'Saldo operativo (presupuesto ordinario)': 'Saldo operatiboa (aurrekontu arrunta)',
        'Next Generation EU (saldo estimado)': 'Next Generation EU (saldo zenbatetsia)',
        'España': 'Espainia', 'Receptor neto': 'Hartzaile garbia', 'Contribuyente neto': 'Ekarle garbia',
        'UE-27': 'EB-27', 'Otros países': 'Beste herrialde batzuk', 'Otros países de la UE': 'EBko beste herrialdeak',
        'Cohesión (fondos regionales y sociales)': 'Kohesioa (eskualde- eta gizarte-funtsak)',
        'Investigación, competitividad y redes': 'Ikerketa, lehiakortasuna eta sareak',
        'PAC: pagos directos y mercados': 'NPB: zuzeneko ordainketak eta merkatuak',
        'Desarrollo rural, pesca y medio ambiente': 'Landa-garapena, arrantza eta ingurumena',
        'NextGenerationEU: Mecanismo de Recuperación': 'NextGenerationEU: Berreskuratze Mekanismoa',
        'Administración de la UE': 'EBko administrazioa',
        'Otras (ciudadanía, seguridad, compensaciones...)': 'Beste batzuk (herritartasuna, segurtasuna, konpentsazioak...)',
        'NextGenerationEU: otros (REACT-EU, Transición Justa...)': 'NextGenerationEU: beste batzuk (REACT-EU, Trantsizio Justua...)',
        'Recibido de la Comisión': 'Batzordetik jasoa',
        'Gastado por las administraciones': 'Administrazioek gastatua',
        '1. Presupuestado (crédito definitivo)': '1. Aurrekontuan jasoa (behin betiko kreditua)',
        '2. Gastado (obligaciones reconocidas)': '2. Gastatua (aitortutako betebeharrak)',
        '3. Pagado': '3. Ordaindua',
        '2014-2020: España': '2014-2020: Espainia', '2014-2020: UE-27': '2014-2020: EB-27',
        '2021-2027: España': '2021-2027: Espainia', '2021-2027: UE-27': '2021-2027: EB-27'
    };
    const P = { AT: 'Austria', BE: 'Belgika', BG: 'Bulgaria', CY: 'Zipre', CZ: 'Txekia', DE: 'Alemania', DK: 'Danimarka', EE: 'Estonia', ES: 'Espainia', FI: 'Finlandia', FR: 'Frantzia', GB: 'Erresuma Batua', GR: 'Grezia', HR: 'Kroazia', HU: 'Hungaria', IE: 'Irlanda', IT: 'Italia', LT: 'Lituania', LU: 'Luxenburgo', LV: 'Letonia', MT: 'Malta', NL: 'Herbehereak', PL: 'Polonia', PT: 'Portugal', RO: 'Errumania', SE: 'Suedia', SI: 'Eslovenia', SK: 'Eslovakia', EU27_2020: 'EB-27' };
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
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (osatu gabea)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt,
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
    '/eu' || t.ruta AS ruta,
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

# 🇪🇺 Espainia eta Europar Batasuneko dirua

Espainiak Europar Batasunaren aurrekontuari ematen diona, EBk Espainian gastatzen duena eta bien arteko aldea; Next Generation funtsen zer zati iritsi den eta gastatu den, eta erkidego bakoitzeko kohesio-funtsen zer zati kobratu den. Webgune honen printzipioari jarraituz, zifrak **biztanleko eta inflazioa kenduta** daude ({saldo_resumen[0]?.anio_base}ko eurotan) edo **errenta nazionalaren ehunekotan**; guztizkoak, bigarren mailako datu gisa.

<Grid cols=4>
    <KpiCard
        title="Espainiaren saldoa EBko aurrekontuarekin"
        value={saldo_resumen[0]?.saldo_ult_hab}
        formattedValue="{formatNumber(saldo_resumen[0]?.saldo_ult_hab, 0)} € biztanleko"
        period="{saldo_resumen[0]?.anio_ult}, saldo operatiboa Next Generation gabe · {formatNumber(saldo_resumen[0]?.saldo_ult_meur, 0)} milioi euro"
        direction="positive-up"
        source="Europako Batzordea (landuketa propioa)"
        sparklineData={saldo_es.map(d => ({...d, y: d.saldo_operativo_eur_hab_real}))}
    />
    <KpiCard
        title="Saldo metatua {saldo_resumen[0]?.anio_ini}tik"
        value={saldo_resumen[0]?.acum_hab_real}
        formattedValue="{formatNumber(saldo_resumen[0]?.acum_hab_real, 0)} € biztanleko"
        period="urte bakoitzaren batura, {saldo_resumen[0]?.anio_base}ko eurotan · {formatNumber(saldo_resumen[0]?.acum_meur_real / 1000, 0)} mila milioi guztira"
        direction="positive-up"
        source="Europako Batzordea (landuketa propioa)"
        sparklineData={saldo_es.map(d => ({...d, y: d.saldo_operativo_acum_eur_hab_real}))}
    />
    <KpiCard
        title="Next Generation: gastatutako dirulaguntzak"
        value={rrf_es_ult[0]?.gastado_acum_pct_asignacion}
        formattedValue="Esleipenaren % {formatNumber(rrf_es_ult[0]?.gastado_acum_pct_asignacion, 0)}"
        period="{rrf_es_ult[0]?.anio} arte · jasoa: % {formatNumber(rrf_es_ult[0]?.recibido_acum_pct_asignacion, 0)} · EB-27: % {formatNumber(rrf_ue[0]?.gastado_acum_pct_asignacion, 0)} gastatua"
        direction="positive-up"
        source="Eurostat"
        sparklineData={rrf_es_sub.map(d => ({...d, y: d.gastado_acum_pct_asignacion}))}
    />
    <KpiCard
        title="2021-2027ko kohesio-funts kobratuak"
        value={coh_resumen[0]?.es_2127}
        formattedValue="Programatutakoaren % {formatNumber(coh_resumen[0]?.es_2127, 0)}"
        period="{coh_resumen[0]?.anio_ult} (osatu gabea) · EB-27ko batez bestekoa: % {formatNumber(coh_resumen[0]?.ue_2127, 0)}"
        direction="positive-up"
        source="Europako Batzordea"
    />
</Grid>

## Espainiak jasotzen duena baino gehiago ematen al du?

Urtero Espainiak **ekarpen nazional** bat ordaintzen dio EBko aurrekontuari (bere errentaren eta BEZaren arabera kalkulatua, eta 2021etik birziklatu gabeko plastikoaren arabera ere) eta bere aduanetan kobratzen dituen **muga-zergak** ematen ditu. EBk Espainian gastatzen du nekazaritza-laguntzetan, eskualde-funtsetan, ikerketan eta, 2021etik, Next Generation funtsetan. {saldo_resumen[0]?.anio_ult}an Espainiaren **saldo operatiboa** {formatNumber(saldo_resumen[0]?.saldo_ult_meur, 0)} milioi eurokoa izan zen ({formatNumber(saldo_resumen[0]?.saldo_ult_hab, 0)} € biztanleko, errenta nazional gordinaren % {formatNumber(saldo_resumen[0]?.saldo_ult_pct, 2)}). {#if saldo_resumen[0]?.anios_negativos > 0}{saldo_resumen[0]?.anio_ini}tik Espainiak saldo negatiboa izan du (jasotzen duena baino gehiago ematen du) {saldo_resumen[0]?.anios_negativos} urtetan; lehena, {saldo_resumen[0]?.primer_negativo}.{:else}{saldo_resumen[0]?.anio_ini}tik saldoa positiboa izan da urte guztietan.{/if} Next Generation kontuan hartuta, EBk geroago itzuliko den zorrarekin finantzatzen baitu, urte horretako saldo zenbatetsiak {formatNumber(saldo_resumen[0]?.ngeu_ult_meur, 0)} milioi gehiago gehitzen ditu.

<LineChart
    data={saldo_series_t}
    x=anio
    y=euros
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {saldo_resumen[0]?.anio_base}ko eurotan"
    seriesColors={{[tr('Gasto de la UE en España (sin Next Generation)')]: '#1d4ed8', [tr('Next Generation EU recibido')]: '#0f766e', [tr('Aportación de España (contribución nacional y aranceles)')]: '#b91c1c'}}
    title="EBk Espainian gastatzen duena eta Espainiak ematen duena, biztanleko ({saldo_resumen[0]?.anio_base}ko eurotan)"
/>

<BarChart
    data={saldo_barras_t}
    x=anio
    y=euros
    series=componente
    type=stacked
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {saldo_resumen[0]?.anio_base}ko eurotan"
    seriesColors={{[tr('Saldo operativo (presupuesto ordinario)')]: '#1d4ed8', [tr('Next Generation EU (saldo estimado)')]: '#5eead4'}}
    title="Espainiaren saldoa EBko aurrekontuarekin biztanleko (positiboa = ematen duena baino gehiago jasotzen du)"
/>

Saldo operatiboa Europako Batzordeak herrialdeak alderatzeko erabiltzen duena da: ez ditu kontuan hartzen erakundeen administrazio-gastuak (Bruselako edo Luxenburgoko soldatak) ezta muga-zergak ere, sarrera-portuan kobratzen baitira salgaiak beste herrialde batera joan arren, eta ekarpen nazionala banatzen du herrialde guztien saldoen batura zero izan dadin. Batzordeak 2021-2027ko esparruarekin utzi zion argitaratzeari; hemen haren metodoarekin kalkulatzen da (landuketa propioa). Biztanleko saldorik handiena {saldo_resumen[0]?.max_anio}koa izan zen: gaurko {formatNumber(saldo_resumen[0]?.max_hab, 0)} € espainiar bakoitzeko.

## Zenbat jaso du Espainiak 2000tik?

Urte bakoitzeko saldoa {saldo_resumen[0]?.anio_base}ko eurotan batuz, {saldo_resumen[0]?.anio_ini} eta {saldo_resumen[0]?.anio_ult} artean Espainiak {formatNumber(saldo_resumen[0]?.acum_meur_real / 1000, 0)} mila milioi euro gehiago jaso zituen EBtik eman zuena baino, {formatNumber(saldo_resumen[0]?.acum_hab_real, 0)} € inguru biztanleko. Aurrekontu arruntaren saldoa da; Next Generation bereizita doa, haren dirulaguntzak 2028tik 2058ra bitarteko aurrekontuetan itzuliko baitira.

<LineChart
    data={saldo_es}
    x=anio
    y=saldo_operativo_acum_eur_hab_real
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ metatuak biztanleko"
    colorPalette={['#1d4ed8']}
    title="Espainiaren saldo operatibo metatua {saldo_resumen[0]?.anio_ini}tik, biztanleko ({saldo_resumen[0]?.anio_base}ko eurotan)"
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
    title="Saldo operatibo metatua {saldo_resumen[0]?.anio_ini}-{saldo_resumen[0]?.anio_ult} biztanleko, 2004tik kide diren herrialdeak ({saldo_resumen[0]?.anio_base}ko eurotan)"
/>

## Espainia beste herrialdeekin alderatuta

{saldo_resumen[0]?.anio_ult}an, {paises_puesto[0]?.paises} herrialdeetatik {paises_puesto[0]?.contribuyentes}k jaso zutena baino gehiago eman zuten. Espainia {paises_puesto[0]?.paises}tik {paises_puesto[0]?.puesto}. postuan dago biztanleko saldoaren arabera (hartzaileenetik ekarleenera).

<BarChart
    data={paises_ult_t}
    x=pais
    y=saldo_operativo_eur_hab_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{[tr('España')]: '#b91c1c', [tr('Receptor neto')]: '#1d4ed8', [tr('Contribuyente neto')]: '#94a3b8'}}
    title="Saldo operatiboa biztanleko {saldo_resumen[0]?.anio_ult}an (euro)"
/>

<MapaMundo data={paises_ult_t} vista="europa" decimales={0} unidad="€ biztanleko" sentido="neutro" title="Saldo operatiboa EBko aurrekontuarekin biztanleko, {saldo_resumen[0]?.anio_ult}" height={520} />

<LineChart
    data={comparacion_t}
    x=anio
    y=saldo_operativo_pct_rnb
    series=pais
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="ENGaren %"
    seriesColors={{[P.ES]: '#b91c1c', [P.DE]: '#111827', [P.FR]: '#1d4ed8', [P.IT]: '#0f766e', [P.PT]: '#f59e0b', [P.PL]: '#94a3b8'}}
    title="Saldo operatiboa errenta nazional gordinaren ehunekotan"
/>

## Zertan gastatzen du EBk Espainian?

{saldo_resumen[0]?.anio_ini}tik EBk {formatNumber(pac_es[0]?.total_meur / 1000, 0)} mila milioi euro korronte gastatu ditu Espainian; 100etik {formatNumber(pac_es[0]?.pac_total_meur / pac_es[0]?.total_meur / 0.01, 0)} Nekazaritza Politika Bateratukoak izan ziren (zuzeneko ordainketak, merkatuak eta landa-garapena) eta {formatNumber(pac_es[0]?.cohesion_total_meur / pac_es[0]?.total_meur / 0.01, 0)} kohesio-funtsetakoak. Partidak aldatu egiten dira finantza-esparru bakoitzarekin (2000-2006, 2007-2013, 2014-2020, 2021-2027); hemen politika alderagarritan biltzen dira.

<BarChart
    data={politicas_es_t}
    x=anio
    y=gasto_eur_hab_real
    series=politica
    type=stacked
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {saldo_resumen[0]?.anio_base}ko eurotan"
    colorPalette={['#64748b', '#1d4ed8', '#65a30d', '#0f766e', '#5eead4', '#f59e0b', '#a855f7']}
    title="EBk Espainian egindako gastua politikaren arabera, biztanleko ({saldo_resumen[0]?.anio_base}ko eurotan)"
/>

<DataTable data={politicas_ult_t} rows=all>
    <Column id=politica title="Politika ({saldo_resumen[0]?.anio_ult})" />
    <Column id=es_eur_hab title="Espainia (€ biztanleko)" fmt='#,##0' />
    <Column id=ue_eur_hab title="EB-27ko batez bestekoa (€ biztanleko)" fmt='#,##0' />
    <Column id=es_pct_rnb title="Espainia (ENGaren %)" fmt='0.00' />
    <Column id=es_meur title="Espainia (milioi €)" fmt='#,##0' />
</DataTable>

## Next Generation: jasotakoa eta gastatutakoa

**Berreskuratze eta Erresilientzia Mekanismoa** (BEM) Next Generation EUren muina da: EBk zorra hartzen du eta dirulaguntzak eta maileguak banatzen ditu, adostutako mugarriak dituzten erreformen eta inbertsioen truke. Eurostatek argitaratzen dituen kontu nazionalen arabera, {rrf_es_ult[0]?.anio} arte Espainiak {formatNumber(rrf_es_ult[0]?.recibido_acum_meur / 1000, 1)} mila milioi euro jaso zituen BEMren dirulaguntzetan (bere esleipenaren % {formatNumber(rrf_es_ult[0]?.recibido_acum_pct_asignacion, 0)}) eta administrazioek horiekin finantzatutako {formatNumber(rrf_es_ult[0]?.gastado_acum_meur / 1000, 1)} mila milioi gastatu zituzten (% {formatNumber(rrf_es_ult[0]?.gastado_acum_pct_asignacion, 0)}). EB-27n gastatutakoa esleitutako dirulaguntzen % {formatNumber(rrf_ue[0]?.gastado_acum_pct_asignacion, 0)} da.

<BarChart
    data={rrf_es_barras_t}
    x=anio
    y=euros
    series=flujo
    type=grouped
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {saldo_resumen[0]?.anio_base}ko eurotan"
    seriesColors={{[tr('Recibido de la Comisión')]: '#0f766e', [tr('Gastado por las administraciones')]: '#1d4ed8'}}
    title="BEM Espainian: jasotako funtsak eta haiekin finantzatutako gastua, dirulaguntzak eta maileguak (biztanleko)"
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
    title="BEMren dirulaguntza gastatuak {rrf_es_ult[0]?.anio} arte, herrialde bakoitzaren esleipenaren %"
/>

<DataTable data={rrf_paises_t} rows=all>
    <Column id=pais title="Herrialdea" />
    <Column id=asignacion_estimada_eur_hab title="Esleitutako dirulaguntzak (€ biztanleko, zenbatespena)" fmt='#,##0' />
    <Column id=recibido_acum_pct_asignacion title="Jasoa (esleipenaren %)" fmt='0' />
    <Column id=gastado_acum_pct_asignacion title="Gastatua (esleipenaren %)" fmt='0' contentType=colorscale colorScale=positive />
    <Column id=recibido_acum_eur_hab_real title="Jasoa (€ biztanleko, errealak)" fmt='#,##0' />
    <Column id=gastado_acum_eur_hab_real title="Gastatua (€ biztanleko, errealak)" fmt='#,##0' />
</DataTable>

BEMren mugarriak betetzeko epea 2026ko abuztuan amaitzen da, eta Batzordearen azken ordainketak urte horren amaieran. «Gastatua» kontu nazionalek BEMri egozten dioten administrazioen gastua da (Eurostat, gov_rrf_use), eta ez dator bat konprometitutakoarekin ezta ebatzitako deialdiekin ere.

## BEM Estatuaren aurrekontuan: aurrekontuan jasoa eta gastatua

Estatuko Administrazio Orokorrak kudeatzen dituen BEMren funtsak ministerio bakoitzaren zerbitzu berezi batean (50.a) daude. Aurrekontuan jasotakoa (behin betiko kreditua) gastatutakoarekin (aitortutako betebeharrak) eta ordaindutakoarekin alderatuz, Estatuko Kontu-hartzailetza Nagusiaren hileroko gauzatzearekin (landuketa propioa): {mrr_resumen[0]?.anio_ult}an Estatuak BEMren kredituaren % {formatNumber(mrr_resumen[0]?.ejec_ult, 0)}ko betebeharrak aitortu zituen, {mrr_resumen[0]?.anio_ini}ko % {formatNumber(mrr_resumen[0]?.ejec_ini, 0)}aren aldean, eta {formatNumber(mrr_resumen[0]?.sin_ejecutar_ult, 0)} milioi gauzatu gabe geratu ziren. Urte hartan gastatutakoaren % {formatNumber(mrr_resumen[0]?.pagado_ult, 0)} ordainduta zegoen itxieran. {mrr_resumen[0]?.anio_ini} eta {mrr_resumen[0]?.anio_ult} artean, kredituak {formatNumber(mrr_resumen[0]?.credito_total / 1000, 1)} mila milioi batu zituen eta betebeharrek {formatNumber(mrr_resumen[0]?.obligaciones_total / 1000, 1)} mila milioi (% {formatNumber(mrr_resumen[0]?.ejec_total, 0)}).

<BarChart
    data={mrr_barras_t}
    x=anio_txt
    y=meur
    series=fase
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="{mrr_ejec[0]?.anio_base}ko milioi euro"
    seriesColors={{[tr('1. Presupuestado (crédito definitivo)')]: '#94a3b8', [tr('2. Gastado (obligaciones reconocidas)')]: '#1d4ed8', [tr('3. Pagado')]: '#0f766e'}}
    title="BEM Estatuaren aurrekontuan: aurrekontuan jasoa, gastatua eta ordaindua ({mrr_ejec[0]?.anio_base}ko milioi euro)"
/>

<LineChart
    data={mrr_ejec}
    x=anio_txt
    y=ejecucion_pct
    sort=false
    yFmt='0"%"'
    yAxisTitle="behin betiko kredituaren %"
    colorPalette={['#1d4ed8']}
    title="BEMren gauzatzea Estatuaren aurrekontuan: betebeharrak behin betiko kredituaren ehunekotan"
/>

Urte batean gastatu gabeko kredituaren zati bat hurrengo urtera pasatzen da: 50. zerbitzuak ez ditu geldikinak eramateko ohiko mugak, beraz hainbat urtetako aurrekontuak ezin dira besterik gabe batu. Ministerioek izena aldatzen dute Gobernu bakoitzarekin; hau da itxitako azken urteko gauzatzea (ministerioen izenak gaztelaniaz):

<DataTable data={mrr_ministerios} rows=all>
    <Column id=ministerio title="Ministerioa" />
    <Column id=credito_definitivo_meur title="Behin betiko kreditua (milioi €)" fmt='#,##0' />
    <Column id=obligaciones_meur title="Betebeharrak (milioi €)" fmt='#,##0' />
    <Column id=pagos_meur title="Ordainketak (milioi €)" fmt='#,##0' />
    <Column id=credito_sin_ejecutar_meur title="Gauzatu gabe (milioi €)" fmt='#,##0' />
    <Column id=ejecucion_pct title="Gauzatzea (%)" fmt='0' contentType=colorscale colorScale=positive />
</DataTable>

<BarChart
    data={mrr_componentes}
    x=componente
    y=obligaciones_meur_real
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e']}
    title="BEMren betebehar aitortuak Estatuaren aurrekontuan Planaren osagaiaren arabera (gaztelaniaz), 2021etik batuta ({mrr_ejec[0]?.anio_base}ko milioi euro)"
/>

## Kohesio-funtsak: zenbat kobratu da?

Kohesio-funtsak (EGEF, Europako Gizarte Funtsa, Trantsizio Justuko Funtsa...) eta landa-garapenekoak eta arrantzakoak zazpi urterako programatzen dira eta hiru urte geroago arte gasta daitezke. **Xurgapena** Batzordeak ordaindu duena da (aurrerakinak eta egiaztatutako gastuaren itzulketak) programatutakoaren gainean. 2014-2020 aldian, Espainiak % {formatNumber(coh_resumen[0]?.es_1420, 0)} kobratu du (EB-27: % {formatNumber(coh_resumen[0]?.ue_1420, 0)}); 2020 amaitzean % {formatNumber(coh_resumen[0]?.es_1420_en_2020, 0)} zeraman (EB-27: % {formatNumber(coh_resumen[0]?.ue_1420_en_2020, 0)}). 2021-2027 aldian, Espainiarako {formatNumber(coh_resumen[0]?.es_2127_plan / 1000, 1)} mila milioi programatuta ({formatNumber(coh_resumen[0]?.es_2127_plan_hab, 0)} € biztanleko), % {formatNumber(coh_resumen[0]?.es_2127, 0)} darama {coh_resumen[0]?.anio_ult}an, {coh_resumen[0]?.paises_2127}tik {coh_resumen[0]?.puesto_2127}. postuan.

<LineChart
    data={coh_serie_t}
    x=anio
    y=absorcion_pct
    series=serie
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="EBk ordaindutako programatutakoaren %"
    seriesColors={{[tr('2014-2020: España')]: '#b91c1c', [tr('2014-2020: UE-27')]: '#fca5a5', [tr('2021-2027: España')]: '#1d4ed8', [tr('2021-2027: UE-27')]: '#93c5fd'}}
    title="Kohesio-, landa-garapen- eta arrantza-funtsen xurgapena: Espainia eta EB-27 (urte bakoitzaren amaieran; {coh_resumen[0]?.anio_ult} osatu gabea)"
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
    title="EBk ordaindutako 2021-2027ko funtsak programatutakoaren ehunekotan, {coh_resumen[0]?.anio_ult} (osatu gabea)"
/>

### Autonomia-erkidegoka

Erkidego bakoitzeko eskualde-programen xurgapena (landuketa propioa): EGEF eta Europako Gizarte Funtsa eta, 2014-2020an, landa-garapena (LGENF). Estatuko eta eskualde anitzeko programak, erkidegoetan ere inbertitzen dutenak, ezin dira datu hauekin banatu. 2021-2027 aldian programatutakotik gehien kobratu duen erkidegoa {coh_ccaa_ext[0]?.max_nombre} da (% {formatNumber(coh_ccaa_ext[0]?.max_valor, 0)}) eta gutxien {coh_ccaa_ext[0]?.min_nombre} (% {formatNumber(coh_ccaa_ext[0]?.min_valor, 0)}). Biztanleko, gehien programatuta duena {coh_ccaa_ext[0]?.hab_max_nombre} da, {formatNumber(coh_ccaa_ext[0]?.hab_max_valor, 0)} €-rekin.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Europako Batzordea"
    title="2021-2027ko eskualde-programak: EBk ordaindutako programatutakoaren %"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'absorcion_2127_pct', title: 'Xurgapena 2021-2027', fmt: '0"%"'},
        {id: 'planificado_2127_eur_hab', title: 'Programatua 2021-2027 (€ biztanleko)', fmt: 'num0'},
        {id: 'absorcion_1420_pct', title: 'Xurgapena 2014-2020', fmt: '0.0"%"'}
    ]}
/>

<DataTable data={coh_ccaa} rows=all link=ruta>
    <Column id=ccaa title="Erkidegoa" />
    <Column id=planificado_2127_eur_hab title="Programatua 2021-2027 (€ biztanleko)" fmt='#,##0' />
    <Column id=absorcion_2127_pct title="Kobratua 2021-2027 (%)" fmt='0.0' contentType=colorscale colorScale=positive />
    <Column id=planificado_1420_eur_hab title="Programatua 2014-2020 (€ biztanleko)" fmt='#,##0' />
    <Column id=absorcion_1420_pct title="Kobratua 2014-2020 (%)" fmt='0.0' />
</DataTable>

Estatuaren kontuei buruz gehiago: [Diru-sarrerak](/eu/cuentas-publicas/ingresos) eta [Gastuak](/eu/cuentas-publicas/gastos).

---

**Iturriak:** [Europako Batzordea, EU spending and revenue 2000-{saldo_resumen[0]?.anio_ult}](https://commission.europa.eu/strategy-and-policy/eu-budget/long-term-eu-budget/2021-2027/spending-and-revenue_en) (esleitutako gastua eta baliabide propioak estatu kideka); [Eurostat, gov_rrf_fa](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_fa/default/table) eta [gov_rrf_use](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_use/default/table) (jasotako BEM funtsak eta haiekin finantzatutako gastua); [Estatuko Administrazioaren Kontu-hartzailetza Nagusia, aurrekontuaren hileroko gauzatzea](https://www.igae.pap.hacienda.gob.es/sitios/igae/es-ES/Contabilidad/ContabilidadPublica/CPE/EjecucionPresupuestaria/Paginas/imejecucionpresupuesto.aspx) (Berreskuratze eta Erresilientzia Mekanismoaren taulak); [Europako Batzordea, Cohesion Open Data Platform](https://cohesiondata.ec.europa.eu/) (EBren ordainketak [2014-2020](https://cohesiondata.ec.europa.eu/d/gayr-92qh) eta [2021-2027](https://cohesiondata.ec.europa.eu/d/pbbz-hmfu) aldietan); Eurostaten eta INEren biztanleria. Euro konstanteak herrialde bakoitzaren prezio-indize harmonizatuarekin (Eurostat) edo, Estatuko zifretan, INEren KPIarekin.

**Oharrak:** saldo operatiboa, Next Generationen saldo zenbatetsia, saldo metatua, BEMren aurrekontuan jasotakoaren eta gastatutakoaren arteko alderaketa eta erkidegoko xurgapena **landuketa propioa** dira; metodoa hemen dago: [docs/elaboracion-propia/fondosue.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/fondosue.md). Batzordearen BEM aginte-taulak (ordainketak datako, mugarriak eta helburuak) ez du deskarga irekirik eta ez da sartzen. Erresuma Batua 2020 arteko kalkuluetan agertzen da, baina ez azken urteko alderaketetan.
