---
title: España y el dinero de la Unión Europea
description: "Lo que España aporta al presupuesto de la UE y lo que recibe, por política y frente a los demás países, en euros por habitante descontada la inflación; los fondos Next Generation (Mecanismo de Recuperación) recibidos, gastados y ejecutados en el presupuesto del Estado, y la absorción de los fondos de cohesión por comunidad."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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
    t.ruta,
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

# 🇪🇺 España y el dinero de la Unión Europea

Lo que España aporta al presupuesto de la Unión Europea, lo que la UE gasta en España y la diferencia entre las dos cosas; qué parte de los fondos Next Generation ha llegado y se ha gastado, y qué parte de los fondos de cohesión de cada comunidad se ha cobrado. Siguiendo el principio de esta web, las cifras van **por habitante y descontada la inflación** (euros de {saldo_resumen[0]?.anio_base}) o en **porcentaje de la renta nacional**; los totales, como dato secundario.

<Grid cols=4>
    <KpiCard
        title="Saldo de España con el presupuesto de la UE"
        value={saldo_resumen[0]?.saldo_ult_hab}
        formattedValue="{formatNumber(saldo_resumen[0]?.saldo_ult_hab, 0)} € por habitante"
        period="{saldo_resumen[0]?.anio_ult}, saldo operativo sin Next Generation · {formatNumber(saldo_resumen[0]?.saldo_ult_meur, 0)} millones de euros"
        direction="positive-up"
        source="Comisión Europea (elaboración propia)"
        sparklineData={saldo_es.map(d => ({...d, y: d.saldo_operativo_eur_hab_real}))}
    />
    <KpiCard
        title="Saldo acumulado desde {saldo_resumen[0]?.anio_ini}"
        value={saldo_resumen[0]?.acum_hab_real}
        formattedValue="{formatNumber(saldo_resumen[0]?.acum_hab_real, 0)} € por habitante"
        period="suma de cada año, euros de {saldo_resumen[0]?.anio_base} · {formatNumber(saldo_resumen[0]?.acum_meur_real / 1000, 0)} mil millones en total"
        direction="positive-up"
        source="Comisión Europea (elaboración propia)"
        sparklineData={saldo_es.map(d => ({...d, y: d.saldo_operativo_acum_eur_hab_real}))}
    />
    <KpiCard
        title="Next Generation: subvenciones gastadas"
        value={rrf_es_ult[0]?.gastado_acum_pct_asignacion}
        formattedValue="{formatNumber(rrf_es_ult[0]?.gastado_acum_pct_asignacion, 0)} % de la asignación"
        period="hasta {rrf_es_ult[0]?.anio} · recibido: {formatNumber(rrf_es_ult[0]?.recibido_acum_pct_asignacion, 0)} % · UE-27: {formatNumber(rrf_ue[0]?.gastado_acum_pct_asignacion, 0)} % gastado"
        direction="positive-up"
        source="Eurostat"
        sparklineData={rrf_es_sub.map(d => ({...d, y: d.gastado_acum_pct_asignacion}))}
    />
    <KpiCard
        title="Fondos de cohesión 2021-2027 cobrados"
        value={coh_resumen[0]?.es_2127}
        formattedValue="{formatNumber(coh_resumen[0]?.es_2127, 0)} % de lo programado"
        period="{coh_resumen[0]?.anio_ult} (incompleto) · media UE-27: {formatNumber(coh_resumen[0]?.ue_2127, 0)} %"
        direction="positive-up"
        source="Comisión Europea"
    />
</Grid>

## ¿Aporta España más de lo que recibe?

Cada año España paga al presupuesto de la UE una **contribución nacional** (calculada sobre su renta y su IVA, y desde 2021 también sobre el plástico no reciclado) y entrega los **aranceles** que cobra en sus aduanas. La UE gasta en España en ayudas agrícolas, fondos regionales, investigación y, desde 2021, en los fondos Next Generation. En {saldo_resumen[0]?.anio_ult} el **saldo operativo** de España fue de {formatNumber(saldo_resumen[0]?.saldo_ult_meur, 0)} millones de euros ({formatNumber(saldo_resumen[0]?.saldo_ult_hab, 0)} € por habitante, el {formatNumber(saldo_resumen[0]?.saldo_ult_pct, 2)} % de la renta nacional bruta). {#if saldo_resumen[0]?.anios_negativos > 0}Desde {saldo_resumen[0]?.anio_ini} España ha tenido saldo negativo (aporta más de lo que recibe) en {saldo_resumen[0]?.anios_negativos} año(s); el primero, {saldo_resumen[0]?.primer_negativo}.{:else}Desde {saldo_resumen[0]?.anio_ini} el saldo ha sido positivo todos los años.{/if} Contando Next Generation, que la UE financia con deuda que se devolverá más adelante, el saldo estimado de ese año suma {formatNumber(saldo_resumen[0]?.ngeu_ult_meur, 0)} millones más.

<LineChart
    data={saldo_series}
    x=anio
    y=euros
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {saldo_resumen[0]?.anio_base}"
    seriesColors={{'Gasto de la UE en España (sin Next Generation)': '#1d4ed8', 'Next Generation EU recibido': '#0f766e', 'Aportación de España (contribución nacional y aranceles)': '#b91c1c'}}
    title="Lo que la UE gasta en España y lo que España aporta, por habitante (euros de {saldo_resumen[0]?.anio_base})"
/>

<BarChart
    data={saldo_barras}
    x=anio
    y=euros
    series=componente
    type=stacked
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {saldo_resumen[0]?.anio_base}"
    seriesColors={{'Saldo operativo (presupuesto ordinario)': '#1d4ed8', 'Next Generation EU (saldo estimado)': '#5eead4'}}
    title="Saldo de España con el presupuesto de la UE por habitante (positivo = recibe más de lo que aporta)"
/>

El saldo operativo es el que usa la Comisión Europea para comparar países: no cuenta los gastos de administración de las instituciones (los sueldos de Bruselas o Luxemburgo) ni los aranceles, que se cobran en el puerto de entrada aunque la mercancía vaya a otro país, y reparte la contribución nacional para que la suma de los saldos de todos los países sea cero. La Comisión dejó de publicarlo con el marco 2021-2027; aquí se calcula con su método (elaboración propia). El mayor saldo por habitante fue el de {saldo_resumen[0]?.max_anio}: {formatNumber(saldo_resumen[0]?.max_hab, 0)} € de hoy por cada español.

## ¿Cuánto ha recibido España desde 2000?

Sumando el saldo de cada año en euros de {saldo_resumen[0]?.anio_base}, entre {saldo_resumen[0]?.anio_ini} y {saldo_resumen[0]?.anio_ult} España recibió de la UE {formatNumber(saldo_resumen[0]?.acum_meur_real / 1000, 0)} mil millones de euros más de lo que aportó, unos {formatNumber(saldo_resumen[0]?.acum_hab_real, 0)} € por habitante. Es el saldo del presupuesto ordinario; Next Generation va aparte porque sus subvenciones se devolverán en los presupuestos de 2028 a 2058.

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
    data={acumulado}
    x=pais
    y=saldo_operativo_acum_eur_hab_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{'España': '#b91c1c', 'Receptor neto': '#1d4ed8', 'Contribuyente neto': '#94a3b8'}}
    title="Saldo operativo acumulado {saldo_resumen[0]?.anio_ini}-{saldo_resumen[0]?.anio_ult} por habitante, países miembros desde 2004 (euros de {saldo_resumen[0]?.anio_base})"
/>

## España frente a los demás países

En {saldo_resumen[0]?.anio_ult}, {paises_puesto[0]?.contribuyentes} de los {paises_puesto[0]?.paises} países aportaron más de lo que recibieron. España ocupa el puesto {paises_puesto[0]?.puesto} de {paises_puesto[0]?.paises} por saldo por habitante (de más receptor a más contribuyente).

<BarChart
    data={paises_ult}
    x=pais
    y=saldo_operativo_eur_hab_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{'España': '#b91c1c', 'Receptor neto': '#1d4ed8', 'Contribuyente neto': '#94a3b8'}}
    title="Saldo operativo por habitante en {saldo_resumen[0]?.anio_ult} (euros)"
/>

<MapaMundo data={paises_ult} vista="europa" decimales={0} unidad="€ por habitante" sentido="neutro" title="Saldo operativo con el presupuesto de la UE por habitante, {saldo_resumen[0]?.anio_ult}" height={520} />

<LineChart
    data={comparacion}
    x=anio
    y=saldo_operativo_pct_rnb
    series=pais
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="% de la RNB"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#111827', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b', 'Polonia': '#94a3b8'}}
    title="Saldo operativo en % de la renta nacional bruta"
/>

## ¿En qué gasta la UE en España?

Desde {saldo_resumen[0]?.anio_ini} la UE ha gastado en España {formatNumber(pac_es[0]?.total_meur / 1000, 0)} mil millones de euros corrientes; {formatNumber(pac_es[0]?.pac_total_meur / pac_es[0]?.total_meur / 0.01, 0)} de cada 100 fueron de la Política Agrícola Común (pagos directos, mercados y desarrollo rural) y {formatNumber(pac_es[0]?.cohesion_total_meur / pac_es[0]?.total_meur / 0.01, 0)} de los fondos de cohesión. Las partidas cambian con cada marco financiero (2000-2006, 2007-2013, 2014-2020, 2021-2027); aquí se agrupan en políticas comparables.

<BarChart
    data={politicas_es}
    x=anio
    y=gasto_eur_hab_real
    series=politica
    type=stacked
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {saldo_resumen[0]?.anio_base}"
    colorPalette={['#64748b', '#1d4ed8', '#65a30d', '#0f766e', '#5eead4', '#f59e0b', '#a855f7']}
    title="Gasto de la UE en España por política, por habitante (euros de {saldo_resumen[0]?.anio_base})"
/>

<DataTable data={politicas_ult} rows=all>
    <Column id=politica title="Política ({saldo_resumen[0]?.anio_ult})" />
    <Column id=es_eur_hab title="España (€ por hab.)" fmt='#,##0' />
    <Column id=ue_eur_hab title="Media UE-27 (€ por hab.)" fmt='#,##0' />
    <Column id=es_pct_rnb title="España (% RNB)" fmt='0.00' />
    <Column id=es_meur title="España (millones €)" fmt='#,##0' />
</DataTable>

## Next Generation: lo recibido y lo gastado

El **Mecanismo de Recuperación y Resiliencia** (MRR) es el núcleo de Next Generation EU: la UE se endeuda y reparte subvenciones y préstamos a cambio de reformas e inversiones con hitos pactados. Según las cuentas nacionales que publica Eurostat, hasta {rrf_es_ult[0]?.anio} España había recibido {formatNumber(rrf_es_ult[0]?.recibido_acum_meur / 1000, 1)} mil millones de euros en subvenciones del MRR ({formatNumber(rrf_es_ult[0]?.recibido_acum_pct_asignacion, 0)} % de su asignación) y las administraciones habían gastado {formatNumber(rrf_es_ult[0]?.gastado_acum_meur / 1000, 1)} mil millones financiados con ellas ({formatNumber(rrf_es_ult[0]?.gastado_acum_pct_asignacion, 0)} %). En la UE-27 lo gastado es el {formatNumber(rrf_ue[0]?.gastado_acum_pct_asignacion, 0)} % de las subvenciones asignadas.

<BarChart
    data={rrf_es_barras}
    x=anio
    y=euros
    series=flujo
    type=grouped
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {saldo_resumen[0]?.anio_base}"
    seriesColors={{'Recibido de la Comisión': '#0f766e', 'Gastado por las administraciones': '#1d4ed8'}}
    title="MRR en España: fondos recibidos y gasto financiado con ellos, subvenciones y préstamos (por habitante)"
/>

<BarChart
    data={rrf_paises}
    x=pais
    y=gastado_acum_pct_asignacion
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'UE-27': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Subvenciones del MRR gastadas hasta {rrf_es_ult[0]?.anio}, % de la asignación de cada país"
/>

<DataTable data={rrf_paises} rows=all>
    <Column id=pais title="País" />
    <Column id=asignacion_estimada_eur_hab title="Subvenciones asignadas (€ por hab., estimación)" fmt='#,##0' />
    <Column id=recibido_acum_pct_asignacion title="Recibido (% asignación)" fmt='0' />
    <Column id=gastado_acum_pct_asignacion title="Gastado (% asignación)" fmt='0' contentType=colorscale colorScale=positive />
    <Column id=recibido_acum_eur_hab_real title="Recibido (€ por hab., reales)" fmt='#,##0' />
    <Column id=gastado_acum_eur_hab_real title="Gastado (€ por hab., reales)" fmt='#,##0' />
</DataTable>

El plazo para cumplir los hitos del MRR acaba en agosto de 2026 y los últimos pagos de la Comisión, a final de ese año. «Gastado» es el gasto de las administraciones que las cuentas nacionales atribuyen al MRR (Eurostat, gov_rrf_use), que no coincide con lo comprometido ni con las convocatorias resueltas.

## El MRR en el presupuesto del Estado: presupuestado frente a gastado

Los fondos del MRR que gestiona la Administración General del Estado van en un servicio propio (el 50) de cada ministerio. Comparando lo presupuestado (crédito definitivo) con lo gastado (obligaciones reconocidas) y lo pagado, con la ejecución mensual de la Intervención General del Estado (elaboración propia): en {mrr_resumen[0]?.anio_ult} el Estado reconoció obligaciones por el {formatNumber(mrr_resumen[0]?.ejec_ult, 0)} % del crédito del MRR, frente al {formatNumber(mrr_resumen[0]?.ejec_ini, 0)} % de {mrr_resumen[0]?.anio_ini}, y quedaron sin ejecutar {formatNumber(mrr_resumen[0]?.sin_ejecutar_ult, 0)} millones. De lo gastado ese año se había pagado el {formatNumber(mrr_resumen[0]?.pagado_ult, 0)} % al cierre. Entre {mrr_resumen[0]?.anio_ini} y {mrr_resumen[0]?.anio_ult}, el crédito sumó {formatNumber(mrr_resumen[0]?.credito_total / 1000, 1)} mil millones y las obligaciones {formatNumber(mrr_resumen[0]?.obligaciones_total / 1000, 1)} mil millones ({formatNumber(mrr_resumen[0]?.ejec_total, 0)} %).

<BarChart
    data={mrr_barras}
    x=anio_txt
    y=meur
    series=fase
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="millones de euros de {mrr_ejec[0]?.anio_base}"
    seriesColors={{'1. Presupuestado (crédito definitivo)': '#94a3b8', '2. Gastado (obligaciones reconocidas)': '#1d4ed8', '3. Pagado': '#0f766e'}}
    title="MRR en el presupuesto del Estado: presupuestado, gastado y pagado (millones de euros de {mrr_ejec[0]?.anio_base})"
/>

<LineChart
    data={mrr_ejec}
    x=anio_txt
    y=ejecucion_pct
    sort=false
    yFmt='0"%"'
    yAxisTitle="% del crédito definitivo"
    colorPalette={['#1d4ed8']}
    title="Ejecución del MRR en el presupuesto del Estado: obligaciones en % del crédito definitivo"
/>

Una parte del crédito no gastado un año se incorpora al siguiente: el servicio 50 no está sujeto a los límites habituales para arrastrar remanentes, así que lo presupuestado de varios años no se suma sin más. Los ministerios cambian de nombre con cada Gobierno; esta es la ejecución del último año cerrado:

<DataTable data={mrr_ministerios} rows=all>
    <Column id=ministerio title="Ministerio" />
    <Column id=credito_definitivo_meur title="Crédito definitivo (mill. €)" fmt='#,##0' />
    <Column id=obligaciones_meur title="Obligaciones (mill. €)" fmt='#,##0' />
    <Column id=pagos_meur title="Pagos (mill. €)" fmt='#,##0' />
    <Column id=credito_sin_ejecutar_meur title="Sin ejecutar (mill. €)" fmt='#,##0' />
    <Column id=ejecucion_pct title="Ejecución (%)" fmt='0' contentType=colorscale colorScale=positive />
</DataTable>

<BarChart
    data={mrr_componentes}
    x=componente
    y=obligaciones_meur_real
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e']}
    title="Obligaciones reconocidas del MRR en el presupuesto del Estado por componente del Plan, suma desde 2021 (millones de euros de {mrr_ejec[0]?.anio_base})"
/>

## Fondos de cohesión: ¿cuánto se ha cobrado?

Los fondos de cohesión (FEDER, Fondo Social Europeo, Fondo de Transición Justa...) y los de desarrollo rural y pesca se programan para siete años y se pueden gastar hasta tres años después. La **absorción** es lo que la Comisión ha pagado (anticipos y reembolsos de gasto certificado) sobre lo programado. Del periodo 2014-2020, España ha cobrado el {formatNumber(coh_resumen[0]?.es_1420, 0)} % (UE-27: {formatNumber(coh_resumen[0]?.ue_1420, 0)} %); al acabar 2020 llevaba el {formatNumber(coh_resumen[0]?.es_1420_en_2020, 0)} % (UE-27: {formatNumber(coh_resumen[0]?.ue_1420_en_2020, 0)} %). Del periodo 2021-2027, con {formatNumber(coh_resumen[0]?.es_2127_plan / 1000, 1)} mil millones programados para España ({formatNumber(coh_resumen[0]?.es_2127_plan_hab, 0)} € por habitante), lleva el {formatNumber(coh_resumen[0]?.es_2127, 0)} % en {coh_resumen[0]?.anio_ult}, puesto {coh_resumen[0]?.puesto_2127} de {coh_resumen[0]?.paises_2127}.

<LineChart
    data={coh_serie}
    x=anio
    y=absorcion_pct
    series=serie
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de lo programado pagado por la UE"
    seriesColors={{'2014-2020: España': '#b91c1c', '2014-2020: UE-27': '#fca5a5', '2021-2027: España': '#1d4ed8', '2021-2027: UE-27': '#93c5fd'}}
    title="Absorción de los fondos de cohesión, desarrollo rural y pesca: España y UE-27 (a final de cada año; {coh_resumen[0]?.anio_ult} incompleto)"
/>

<BarChart
    data={coh_paises}
    x=pais
    y=absorcion_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Otros países de la UE': '#94a3b8'}}
    title="Fondos 2021-2027 pagados por la UE en % de lo programado, {coh_resumen[0]?.anio_ult} (incompleto)"
/>

### Por comunidad autónoma

Absorción de los programas regionales de cada comunidad (elaboración propia): FEDER y Fondo Social Europeo y, en 2014-2020, desarrollo rural (FEADER). Los programas estatales y plurirregionales, que también invierten en las comunidades, no se pueden repartir con estos datos. En el periodo 2021-2027 la comunidad que más ha cobrado de lo programado es {coh_ccaa_ext[0]?.max_nombre} ({formatNumber(coh_ccaa_ext[0]?.max_valor, 0)} %) y la que menos {coh_ccaa_ext[0]?.min_nombre} ({formatNumber(coh_ccaa_ext[0]?.min_valor, 0)} %). Por habitante, la que más tiene programado es {coh_ccaa_ext[0]?.hab_max_nombre}, con {formatNumber(coh_ccaa_ext[0]?.hab_max_valor, 0)} €.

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
    title="Programas regionales 2021-2027: % de lo programado pagado por la UE"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'absorcion_2127_pct', title: 'Absorción 2021-2027', fmt: '0"%"'},
        {id: 'planificado_2127_eur_hab', title: 'Programado 2021-2027 (€ por hab.)', fmt: 'num0'},
        {id: 'absorcion_1420_pct', title: 'Absorción 2014-2020', fmt: '0.0"%"'}
    ]}
/>

<DataTable data={coh_ccaa} rows=all link=ruta>
    <Column id=ccaa title="Comunidad" />
    <Column id=planificado_2127_eur_hab title="Programado 2021-2027 (€ por hab.)" fmt='#,##0' />
    <Column id=absorcion_2127_pct title="Cobrado 2021-2027 (%)" fmt='0.0' contentType=colorscale colorScale=positive />
    <Column id=planificado_1420_eur_hab title="Programado 2014-2020 (€ por hab.)" fmt='#,##0' />
    <Column id=absorcion_1420_pct title="Cobrado 2014-2020 (%)" fmt='0.0' />
</DataTable>

Más sobre las cuentas del Estado en [Ingresos](/cuentas-publicas/ingresos) y [Gastos](/cuentas-publicas/gastos).

---

**Fuentes:** [Comisión Europea, EU spending and revenue 2000-{saldo_resumen[0]?.anio_ult}](https://commission.europa.eu/strategy-and-policy/eu-budget/long-term-eu-budget/2021-2027/spending-and-revenue_en) (gasto asignado y recursos propios por Estado miembro); [Eurostat, gov_rrf_fa](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_fa/default/table) y [gov_rrf_use](https://ec.europa.eu/eurostat/databrowser/view/gov_rrf_use/default/table) (fondos del MRR recibidos y gasto financiado con ellos); [Intervención General de la Administración del Estado, ejecución mensual del presupuesto](https://www.igae.pap.hacienda.gob.es/sitios/igae/es-ES/Contabilidad/ContabilidadPublica/CPE/EjecucionPresupuestaria/Paginas/imejecucionpresupuesto.aspx) (cuadros del Mecanismo de Recuperación y Resiliencia); [Comisión Europea, Cohesion Open Data Platform](https://cohesiondata.ec.europa.eu/) (pagos de la UE de los periodos [2014-2020](https://cohesiondata.ec.europa.eu/d/gayr-92qh) y [2021-2027](https://cohesiondata.ec.europa.eu/d/pbbz-hmfu)); población de Eurostat y del INE. Euros constantes con el índice de precios armonizado de cada país (Eurostat) o, en las cifras del Estado, el IPC del INE.

**Notas:** el saldo operativo, el saldo estimado de Next Generation, el saldo acumulado, la comparación entre lo presupuestado y lo gastado del MRR y la absorción por comunidad son **elaboración propia**; el método está en [docs/elaboracion-propia/fondosue.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/fondosue.md). El cuadro de mando del MRR de la Comisión (desembolsos por fecha, hitos y objetivos) no tiene descarga abierta y no se incluye. Reino Unido aparece en los cálculos hasta 2020, pero no en las comparaciones del último año.
