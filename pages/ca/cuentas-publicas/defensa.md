---
title: Defensa
description: "Despesa en defensa d'Espanya: % del PIB i euros per habitant descomptada la inflació, l'objectiu del 2 % de l'OTAN davant de cada aliat, en què es gasta, quants militars hi ha, el pressupost de Defensa davant del que s'ha gastat i les exportacions de material de defensa."
i18n_origen: 1451b4f5e881
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql es
SELECT
    CAST(anio AS INTEGER) AS anio,
    CAST(anio AS INTEGER) || CASE WHEN es_estimacion THEN ' (estimación)' ELSE '' END AS anio_texto,
    es_estimacion,
    gasto_pib_pct,
    gasto_meur,
    gasto_meur_real,
    gasto_eur_hab_real,
    brecha_2pct_meur_real,
    brecha_2pct_eur_hab_real,
    brecha_3_5pct_meur_real,
    brecha_3_5pct_eur_hab_real,
    equipo_pct,
    personal_pct,
    equipo_eur_hab_real,
    personal_eur_hab_real,
    infraestructura_eur_hab_real,
    otros_eur_hab_real,
    brecha_equipo_20pct_meur_real,
    militares_miles,
    militares_por_1000_hab,
    puesto_pib,
    aliados_con_dato,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.defensa_espana_objetivo
ORDER BY anio
```

```sql es_ult
-- último año cerrado (el año en curso es una previsión de la OTAN)
SELECT * FROM ${es}
WHERE anio = (SELECT max(anio) FROM ${es} WHERE anio < year(current_date))
```

```sql es_real
-- años con dato real (no estimación), para las mini-gráficas
SELECT * FROM ${es} WHERE NOT es_estimacion ORDER BY anio
```

```sql es_hitos
SELECT
    (SELECT gasto_pib_pct FROM ${es} ORDER BY anio LIMIT 1) AS pib_ini,
    (SELECT anio FROM ${es} ORDER BY anio LIMIT 1) AS anio_ini,
    (SELECT max(anio) FROM ${es_real}) AS anio_real,
    (SELECT gasto_pib_pct FROM ${es_real} ORDER BY anio DESC LIMIT 1) AS pib_real,
    (SELECT puesto_pib FROM ${es_real} ORDER BY anio DESC LIMIT 1) AS puesto_real,
    (SELECT aliados_con_dato FROM ${es_real} ORDER BY anio DESC LIMIT 1) AS aliados_real,
    (SELECT brecha_2pct_meur_real FROM ${es_real} ORDER BY anio DESC LIMIT 1) AS brecha_real_meur,
    (SELECT brecha_2pct_eur_hab_real FROM ${es_real} ORDER BY anio DESC LIMIT 1) AS brecha_real_hab,
    (SELECT sum(brecha_2pct_meur_real) FROM ${es_real}) AS brecha_acum_meur,
    (SELECT min(anio) FROM ${es} WHERE gasto_pib_pct >= 2) AS anio_2pct
```

```sql largo
-- serie larga del SIPRI (Banco Mundial): España y países de referencia
SELECT CAST(anio AS INTEGER) AS anio, pais, gasto_pib_pct
FROM mother.defensa_gasto_largo
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'GB', 'US', 'EU27_2020')
  AND gasto_pib_pct IS NOT NULL
ORDER BY anio, pais
```

```sql largo_es
SELECT
    (SELECT min(anio) FROM ${largo} WHERE pais = 'España') AS anio_ini,
    (SELECT gasto_pib_pct FROM ${largo} WHERE pais = 'España' ORDER BY anio LIMIT 1) AS pib_ini,
    (SELECT max(gasto_pib_pct) FROM ${largo} WHERE pais = 'España') AS pib_max,
    (SELECT anio FROM ${largo} WHERE pais = 'España' ORDER BY gasto_pib_pct DESC LIMIT 1) AS anio_max,
    (SELECT min(gasto_pib_pct) FROM ${largo} WHERE pais = 'España') AS pib_min,
    (SELECT anio FROM ${largo} WHERE pais = 'España' ORDER BY gasto_pib_pct LIMIT 1) AS anio_min
```

```sql cofog
-- Eurostat COFOG: euros por habitante descontada la inflación
SELECT CAST(anio AS INTEGER) AS anio, pais, gasto_eur_hab_real, gasto_pib_pct
FROM mother.defensa_cofog
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
  AND gasto_eur_hab_real IS NOT NULL
ORDER BY anio, pais
```

```sql cofog_ult
SELECT
    e.anio,
    e.gasto_eur_hab_real AS es_hab,
    u.gasto_eur_hab_real AS ue_hab,
    e.gasto_pct_gasto_publico AS es_pct_gasto,
    u.gasto_pct_gasto_publico AS ue_pct_gasto,
    CAST(e.anio_base AS INTEGER) AS anio_base
FROM mother.defensa_cofog e
LEFT JOIN mother.defensa_cofog u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020'
WHERE e.cod_pais = 'ES' AND e.gasto_eur_hab_real IS NOT NULL
ORDER BY e.anio DESC
LIMIT 1
```

```sql aliados
-- gasto en % del PIB de cada aliado en el último año cerrado
SELECT
    pais,
    gasto_pib_pct,
    gasto_hab_usd,
    equipo_pct,
    militares_por_1000_hab,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN gasto_pib_pct >= 2 THEN 'Llega al 2 %' ELSE 'No llega al 2 %' END AS grupo
FROM mother.defensa_gasto_paises
WHERE anio = (SELECT anio FROM ${es_ult}) AND es_aliado AND gasto_pib_pct IS NOT NULL
ORDER BY gasto_pib_pct DESC
```

```sql aliados_resumen
SELECT
    count(*) AS aliados,
    count(CASE WHEN gasto_pib_pct >= 2 THEN 1 END) AS cumplen,
    count(CASE WHEN equipo_pct >= 20 THEN 1 END) AS cumplen_equipo,
    (SELECT count(*) + 1 FROM ${aliados} a WHERE a.militares_por_1000_hab > (SELECT militares_por_1000_hab FROM ${aliados} WHERE grupo = 'España')) AS puesto_militares,
    (SELECT count(*) + 1 FROM ${aliados} a WHERE a.gasto_hab_usd > (SELECT gasto_hab_usd FROM ${aliados} WHERE grupo = 'España')) AS puesto_hab
FROM ${aliados}
```

```sql cumplen_serie
SELECT
    CAST(anio AS INTEGER) AS anio,
    count(CASE WHEN gasto_pib_pct >= 2 THEN 1 END) AS aliados_en_2pct,
    count(*) AS aliados
FROM mother.defensa_gasto_paises
WHERE es_aliado AND gasto_pib_pct IS NOT NULL
GROUP BY 1
ORDER BY 1
```

```sql otan_serie
SELECT CAST(anio AS INTEGER) AS anio, pais, gasto_pib_pct
FROM mother.defensa_gasto_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'NATO_EUCA', 'US')
ORDER BY anio, pais
```

```sql puesto_serie
SELECT anio, puesto_pib, aliados_con_dato, anio_texto FROM ${es} ORDER BY anio
```

```sql brecha_graf
SELECT anio_texto AS anio, 'Hasta el 2 % del PIB' AS objetivo, brecha_2pct_eur_hab_real AS eur_hab FROM ${es}
UNION ALL
SELECT anio_texto, 'Hasta el 3,5 % del PIB (La Haya)', brecha_3_5pct_eur_hab_real FROM ${es}
ORDER BY anio, objetivo
```

```sql reparto
SELECT anio_texto AS anio, 'Personal (con pensiones)' AS categoria, personal_eur_hab_real AS eur_hab FROM ${es}
UNION ALL SELECT anio_texto, 'Equipamiento e I+D', equipo_eur_hab_real FROM ${es}
UNION ALL SELECT anio_texto, 'Operaciones, mantenimiento y otros', otros_eur_hab_real FROM ${es}
UNION ALL SELECT anio_texto, 'Infraestructura', infraestructura_eur_hab_real FROM ${es}
ORDER BY anio, categoria
```

```sql equipo_paises
SELECT
    pais,
    equipo_pct,
    CASE WHEN grupo = 'España' THEN 'España' WHEN equipo_pct >= 20 THEN 'Llega al 20 %' ELSE 'No llega al 20 %' END AS grupo
FROM ${aliados}
WHERE equipo_pct IS NOT NULL
ORDER BY equipo_pct DESC
```

```sql militares_paises
SELECT pais, militares_por_1000_hab, grupo
FROM ${aliados}
WHERE militares_por_1000_hab IS NOT NULL
ORDER BY militares_por_1000_hab DESC
```

```sql presupuesto
SELECT
    CAST(anio AS INTEGER) AS anio,
    credito_inicial_meur,
    obligaciones_meur,
    desviacion_meur,
    desviacion_pct,
    credito_inicial_meur_real,
    obligaciones_meur_real,
    desviacion_meur_real,
    credito_inicial_eur_hab_real,
    obligaciones_eur_hab_real,
    ampliaciones_meur,
    extraordinarios_suplementos_meur,
    transferencias_netas_meur,
    incorporaciones_meur,
    generados_ingresos_meur,
    bajas_otras_meur,
    pct_gasto_estado,
    gasto_otan_meur_real,
    otros_gastos_otan_meur_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.defensa_presupuesto
ORDER BY anio
```

```sql presupuesto_ult
SELECT
    p.*,
    (SELECT round(avg(desviacion_pct)) FROM ${presupuesto}) AS desviacion_media_pct,
    (SELECT count(*) FROM ${presupuesto} WHERE desviacion_meur > 0) AS anios_por_encima,
    (SELECT count(*) FROM ${presupuesto}) AS anios,
    (SELECT min(anio) FROM ${presupuesto}) AS anio_ini
FROM ${presupuesto} p
ORDER BY anio DESC
LIMIT 1
```

```sql presupuesto_graf
SELECT anio, 'Presupuesto inicial' AS momento, credito_inicial_eur_hab_real AS eur_hab FROM ${presupuesto}
UNION ALL
SELECT anio, 'Gastado (obligaciones reconocidas)', obligaciones_eur_hab_real FROM ${presupuesto}
ORDER BY anio, momento
```

```sql modificaciones
SELECT anio, 'Ampliaciones de crédito' AS tipo, ampliaciones_meur AS meur FROM ${presupuesto}
UNION ALL SELECT anio, 'Créditos extraordinarios y suplementos', extraordinarios_suplementos_meur FROM ${presupuesto}
UNION ALL SELECT anio, 'Transferencias netas', transferencias_netas_meur FROM ${presupuesto}
UNION ALL SELECT anio, 'Remanentes incorporados', incorporaciones_meur FROM ${presupuesto}
UNION ALL SELECT anio, 'Generados por ingresos', generados_ingresos_meur FROM ${presupuesto}
UNION ALL SELECT anio, 'Bajas y otras', bajas_otras_meur FROM ${presupuesto}
ORDER BY anio, tipo
```

```sql fuera_graf
SELECT anio, 'Gasto del Ministerio de Defensa (Sección 14)' AS parte, obligaciones_meur_real AS meur FROM ${presupuesto} WHERE gasto_otan_meur_real IS NOT NULL
UNION ALL
SELECT anio, 'Resto del gasto declarado a la OTAN', otros_gastos_otan_meur_real FROM ${presupuesto} WHERE gasto_otan_meur_real IS NOT NULL
ORDER BY anio, parte
```

```sql fuera_ult
SELECT anio, otros_gastos_otan_meur_real, gasto_otan_meur_real,
       100 * otros_gastos_otan_meur_real / gasto_otan_meur_real AS fuera_pct
FROM ${presupuesto}
WHERE gasto_otan_meur_real IS NOT NULL
ORDER BY anio DESC
LIMIT 1
```

```sql export_anual
SELECT
    CAST(anio AS INTEGER) AS anio,
    exportaciones_meur,
    exportaciones_meur_real,
    exportaciones_eur_hab_real,
    destinos,
    ue_pct,
    otan_pct,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.defensa_exportaciones_anual
WHERE exportaciones_meur_real IS NOT NULL
ORDER BY anio
```

```sql export_ult
SELECT * FROM ${export_anual} ORDER BY anio DESC LIMIT 1
```

```sql export_detalle_ult
SELECT max(anio) AS anio FROM mother.defensa_exportaciones
```

```sql export_paises
SELECT pais, exportaciones_meur_real, cuota_pct,
       CASE WHEN es_ue THEN 'UE' WHEN es_otan THEN 'OTAN (fuera de la UE)' ELSE 'Resto del mundo' END AS grupo
FROM mother.defensa_exportaciones
WHERE anio = (SELECT anio FROM ${export_detalle_ult})
ORDER BY exportaciones_meur_real DESC
LIMIT 15
```

```sql export_grupos
SELECT CAST(anio AS INTEGER) AS anio,
       CASE WHEN es_ue THEN 'UE' WHEN es_otan THEN 'OTAN (fuera de la UE)' ELSE 'Resto del mundo' END AS grupo,
       sum(cuota_pct) AS cuota
FROM mother.defensa_exportaciones
GROUP BY 1, 2
ORDER BY 1, 2
```

```sql tiv
SELECT CAST(anio AS INTEGER) AS anio, pais, exportaciones_tiv_m
FROM mother.defensa_gasto_largo
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'GB')
  AND exportaciones_tiv_m IS NOT NULL AND anio >= 1990
ORDER BY anio, pais
```

```sql tiv_rank
-- puesto de España entre los exportadores de armas del mundo, suma de los últimos cinco años
WITH ult AS (SELECT max(anio) AS a FROM mother.defensa_gasto_largo WHERE cod_pais = 'ES' AND exportaciones_tiv_m IS NOT NULL),
suma AS (
    SELECT cod_pais, pais, sum(exportaciones_tiv_m) AS tiv
    FROM mother.defensa_gasto_largo, ult
    WHERE NOT es_agregado AND anio BETWEEN ult.a - 4 AND ult.a
    GROUP BY 1, 2
)
SELECT
    (SELECT a FROM ult) - 4 AS desde,
    (SELECT a FROM ult) AS hasta,
    (SELECT count(*) + 1 FROM suma s WHERE s.tiv > (SELECT tiv FROM suma WHERE cod_pais = 'ES')) AS puesto,
    100 * (SELECT tiv FROM suma WHERE cod_pais = 'ES') / (SELECT sum(tiv) FROM suma) AS cuota_mundial_pct
```

# 🛡️ Defensa

Quant gasta Espanya en defensa, si compleix els compromisos de l'OTAN, en què se'n va els diners, quants militars hi ha, quant s'aparta el que s'ha gastat del que es pressuposta i a qui ven Espanya material de defensa. Les xifres en euros van **per habitant i descomptada la inflació**, en euros de {es[0]?.anio_base}.

<Grid cols=4>
    <KpiCard
        title="Despesa en defensa"
        value={es_ult[0]?.gasto_pib_pct}
        formattedValue="{formatNumber(es_ult[0]?.gasto_pib_pct, 2)} % del PIB"
        period="{es_ult[0]?.anio_texto} · lloc {es_ult[0]?.puesto_pib} de {es_ult[0]?.aliados_con_dato} aliats de l'OTAN"
        direction="neutral"
        source="OTAN"
        sparklineData={es_real.map(d => ({...d, y: d.gasto_pib_pct}))}
    />
    <KpiCard
        title="Despesa per habitant"
        value={es_ult[0]?.gasto_eur_hab_real}
        formattedValue="{formatNumber(es_ult[0]?.gasto_eur_hab_real, 0)} €"
        period="{es_ult[0]?.anio_texto}, euros de {es_ult[0]?.anio_base} · {formatNumber(es_ult[0]?.gasto_meur / 1000, 1)} mil milions d'euros corrents"
        direction="neutral"
        source="OTAN / INE"
        sparklineData={es_real.map(d => ({...d, y: d.gasto_eur_hab_real}))}
    />
    <KpiCard
        title="Pressupost de Defensa davant del que s'ha gastat"
        value={presupuesto_ult[0]?.desviacion_pct}
        formattedValue="{presupuesto_ult[0]?.desviacion_pct >= 0 ? '+' : ''}{formatNumber(presupuesto_ult[0]?.desviacion_pct, 0)} %"
        period="{presupuesto_ult[0]?.anio} · gastats {formatNumber(presupuesto_ult[0]?.obligaciones_meur / 1000, 1)} davant de {formatNumber(presupuesto_ult[0]?.credito_inicial_meur / 1000, 1)} mil milions pressupostats"
        direction="neutral"
        source="IGAE (BOE) · elaboració pròpia"
        sparklineData={presupuesto.map(d => ({...d, y: d.desviacion_pct}))}
    />
    <KpiCard
        title="Militars per 1.000 habitants"
        value={es_ult[0]?.militares_por_1000_hab}
        formattedValue={formatNumber(es_ult[0]?.militares_por_1000_hab, 2)}
        period="{es_ult[0]?.anio_texto} · {formatNumber(es_ult[0]?.militares_miles, 1)} mil efectius"
        direction="neutral"
        source="OTAN / INE"
        sparklineData={es_real.map(d => ({...d, y: d.militares_por_1000_hab}))}
    />
</Grid>

## Quant gasta Espanya en defensa?

Segons la sèrie del SIPRI que difon el Banc Mundial, la despesa militar d'Espanya va passar del {formatNumber(largo_es[0]?.pib_ini, 1)} % del PIB el {largo_es[0]?.anio_ini} a un màxim del {formatNumber(largo_es[0]?.pib_max, 1)} % el {largo_es[0]?.anio_max}; el mínim va ser el {formatNumber(largo_es[0]?.pib_min, 1)} % del {largo_es[0]?.anio_min}. El SIPRI fa servir la seva pròpia definició de despesa militar, de manera que les seves xifres no coincideixen exactament amb les que Espanya declara a l'OTAN (més avall).

<LineChart
    data={largo}
    x=anio
    y=gasto_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b', 'Reino Unido': '#7c3aed', 'Estados Unidos': '#64748b', 'Unión Europea (27)': '#94a3b8'}}
    title="Despesa militar en % del PIB des de 1960 (SIPRI)"
/>

<p class="text-xs text-gray-500"><em>Avís: dades del SIPRI, un institut de recerca, difoses pel Banc Mundial.</em></p>

En euros per habitant i descomptada la inflació, amb la comptabilitat de les administracions públiques d'Eurostat (funció «Defensa»), Espanya va gastar {formatNumber(cofog_ult[0]?.es_hab, 0)} € per habitant el {cofog_ult[0]?.anio}, davant de {formatNumber(cofog_ult[0]?.ue_hab, 0)} € de la mitjana de la UE-27. La defensa va ser el {formatNumber(cofog_ult[0]?.es_pct_gasto, 1)} % de tota la despesa pública espanyola ({formatNumber(cofog_ult[0]?.ue_pct_gasto, 1)} % a la UE).

<LineChart
    data={cofog}
    x=anio
    y=gasto_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {cofog_ult[0]?.anio_base}"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b', 'Unión Europea (27)': '#94a3b8'}}
    title="Despesa pública en defensa per habitant, descomptada la inflació (Eurostat, COFOG 02)"
/>

## Compleix Espanya l'objectiu del 2 %?

A la Cimera de Gal·les del 2014 els aliats es van comprometre a gastar almenys el 2 % del PIB en defensa el 2024; a la de la Haia del 2025 van apujar l'objectiu al 3,5 % de despesa bàsica el 2035 (més un 1,5 % en resiliència i seguretat). Amb les dades que Espanya declara a l'OTAN, la despesa va passar del {formatNumber(es_hitos[0]?.pib_ini, 2)} % del PIB el {es_hitos[0]?.anio_ini} al {formatNumber(es_hitos[0]?.pib_real, 2)} % el {es_hitos[0]?.anio_real}, últim any amb dada tancada, quan Espanya era l'aliat número {es_hitos[0]?.puesto_real} de {es_hitos[0]?.aliados_real}. {#if es_hitos[0]?.anio_2pct}L'OTAN estima que Espanya arriba al 2 % el {es_hitos[0]?.anio_2pct}.{/if} El {es_ult[0]?.anio_texto}, {aliados_resumen[0]?.cumplen} dels {aliados_resumen[0]?.aliados} aliats arribaven al 2 %.

<BarChart
    data={aliados}
    x=pais
    y=gasto_pib_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.00"%"'
    seriesColors={{'España': '#b91c1c', 'Llega al 2 %': '#1d4ed8', 'No llega al 2 %': '#94a3b8'}}
    title="Despesa en defensa de cada aliat de l'OTAN el {es_ult[0]?.anio_texto} (% del PIB; blau: arriba al 2 %)"
/>

<LineChart
    data={otan_serie}
    x=anio
    y=gasto_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b', 'Estados Unidos': '#64748b', 'OTAN: Europa y Canadá': '#94a3b8'}}
    title="Despesa en defensa en % del PIB segons l'OTAN (els dos últims anys són estimacions)"
/>

<BarChart
    data={cumplen_serie}
    x=anio
    y=aliados_en_2pct
    xFmt='0'
    yAxisTitle="aliats"
    colorPalette={['#1d4ed8']}
    title="Aliats de l'OTAN que gasten almenys el 2 % del PIB"
/>

### El que li faltava a Espanya per al 2 %

**Elaboració pròpia.** Diferència entre la despesa declarada a l'OTAN i la que hauria calgut per arribar al 2 % (i al 3,5 %) del PIB, en euros per habitant de {es[0]?.anio_base}. Un valor negatiu vol dir que la despesa supera l'objectiu. El {es_hitos[0]?.anio_real} faltaven {formatNumber(es_hitos[0]?.brecha_real_hab, 0)} € per habitant, {formatNumber(es_hitos[0]?.brecha_real_meur / 1000, 1)} mil milions d'euros en total. Sumant tots els anys tancats des del {es_hitos[0]?.anio_ini}, la distància acumulada al 2 % és de {formatNumber(es_hitos[0]?.brecha_acum_meur / 1000, 0)} mil milions d'euros de {es[0]?.anio_base}. Mètode a [docs/elaboracion-propia/defensa.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/defensa.md).

<BarChart
    data={brecha_graf}
    x=anio
    y=eur_hab
    series=objetivo
    type=grouped
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {es[0]?.anio_base}"
    seriesColors={{'Hasta el 2 % del PIB': '#b91c1c', 'Hasta el 3,5 % del PIB (La Haya)': '#f59e0b'}}
    title="Despesa per habitant que faltava per a cada objectiu de l'OTAN, vermell 2 %, groc 3,5 % (negatiu: el que sobra)"
/>

## En què es gasta?

L'OTAN reparteix la despesa en personal (sous de militars i civils i pensions), equipament principal amb el seu R+D, infraestructura i operacions i manteniment. Els aliats es van comprometre també a dedicar almenys el 20 % a equipament. El {es_ult[0]?.anio_texto} Espanya destinava el {formatNumber(es_ult[0]?.equipo_pct, 1)} % a equipament i el {formatNumber(es_ult[0]?.personal_pct, 1)} % a personal; {aliados_resumen[0]?.cumplen_equipo} dels {aliados_resumen[0]?.aliados} aliats superaven el 20 % en equipament.

<BarChart
    data={reparto}
    x=anio
    y=eur_hab
    series=categoria
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {es[0]?.anio_base}"
    seriesColors={{'Personal (con pensiones)': '#1d4ed8', 'Equipamiento e I+D': '#b91c1c', 'Operaciones, mantenimiento y otros': '#0f766e', 'Infraestructura': '#f59e0b'}}
    title="Despesa en defensa d'Espanya per habitant i categoria (personal, equipament, operacions, infraestructura), descomptada la inflació"
/>

<BarChart
    data={equipo_paises}
    x=pais
    y=equipo_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Llega al 20 %': '#1d4ed8', 'No llega al 20 %': '#94a3b8'}}
    title="Part de la despesa en defensa que va a equipament el {es_ult[0]?.anio_texto} (%; blau: arriba al 20 %)"
/>

## Quants militars hi ha?

L'OTAN compta els efectius militars en temps de pau (sense reservistes). Espanya en tenia {formatNumber(es_ult[0]?.militares_miles, 1)} mil el {es_ult[0]?.anio_texto}, {formatNumber(es_ult[0]?.militares_por_1000_hab, 2)} per cada 1.000 habitants: el lloc {aliados_resumen[0]?.puesto_militares} de {aliados_resumen[0]?.aliados} aliats.

<LineChart
    data={es}
    x=anio
    y=militares_por_1000_hab
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="militars per 1.000 habitants"
    startingAtZero={false}
    colorPalette={['#b91c1c']}
    title="Militars per 1.000 habitants a Espanya"
/>

<BarChart
    data={militares_paises}
    x=pais
    y=militares_por_1000_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.00'
    seriesColors={{'España': '#b91c1c', 'Llega al 2 %': '#1d4ed8', 'No llega al 2 %': '#94a3b8'}}
    title="Militars per 1.000 habitants a cada aliat el {es_ult[0]?.anio_texto} (blau: arriba al 2 % del PIB)"
/>

## El que s'ha pressupostat davant del que s'ha gastat

**Elaboració pròpia.** El pressupost del Ministeri de Defensa (Secció 14 del Pressupost de l'Estat) que aproven les Corts es queda curt gairebé sempre: durant l'any el Govern l'amplia amb modificacions de crèdit. En {presupuesto_ult[0]?.anios_por_encima} dels {presupuesto_ult[0]?.anios} anys amb dada des del {presupuesto_ult[0]?.anio_ini} la despesa real (obligacions reconegudes) va superar el pressupost inicial, de mitjana un {formatNumber(presupuesto_ult[0]?.desviacion_media_pct, 0)} %. El {presupuesto_ult[0]?.anio} el pressupost inicial era de {formatNumber(presupuesto_ult[0]?.credito_inicial_meur, 0)} milions d'euros i se'n van gastar {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 0)}, un {formatNumber(presupuesto_ult[0]?.desviacion_pct, 0)} % més. Els anys de pressupost prorrogat el crèdit inicial repeteix el de l'últim pressupost aprovat.

<BarChart
    data={presupuesto_graf}
    x=anio
    y=eur_hab
    series=momento
    type=grouped
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {presupuesto[0]?.anio_base}"
    seriesColors={{'Presupuesto inicial': '#94a3b8', 'Gastado (obligaciones reconocidas)': '#b91c1c'}}
    title="Ministeri de Defensa: pressupost inicial (gris) i despesa real (vermell) per habitant, descomptada la inflació"
/>

Les modificacions que més pesen són les ampliacions de crèdit (sobretot per a les missions a l'exterior, que es pressuposten gairebé a zero i es paguen amb ampliacions) i els crèdits extraordinaris i suplements amb què s'han pagat els programes especials d'armament.

<BarChart
    data={modificaciones}
    x=anio
    y=meur
    series=tipo
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milions d'euros corrents"
    seriesColors={{'Ampliaciones de crédito': '#b91c1c', 'Créditos extraordinarios y suplementos': '#f59e0b', 'Transferencias netas': '#1d4ed8', 'Remanentes incorporados': '#0f766e', 'Generados por ingresos': '#7c3aed', 'Bajas y otras': '#94a3b8'}}
    title="Modificacions del pressupost de Defensa durant l'any, per tipus (milions d'euros)"
/>

### La despesa en defensa que no passa pel Ministeri

**Elaboració pròpia.** El que Espanya declara a l'OTAN com a despesa en defensa és més que el que gasta el Ministeri de Defensa. La diferència inclou pensions militars, programes d'armament avançats pel Ministeri d'Indústria, organismes autònoms i altres despeses d'altres seccions del pressupost. El {fuera_ult[0]?.anio}, amb l'estimació de l'OTAN per a aquell any, van ser {formatNumber(fuera_ult[0]?.otros_gastos_otan_meur_real / 1000, 1)} mil milions d'euros de {presupuesto[0]?.anio_base}, el {formatNumber(fuera_ult[0]?.fuera_pct, 0)} % de la despesa declarada.

<BarChart
    data={fuera_graf}
    x=anio
    y=meur
    series=parte
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milions d'euros de {presupuesto[0]?.anio_base}"
    seriesColors={{'Gasto del Ministerio de Defensa (Sección 14)': '#1d4ed8', 'Resto del gasto declarado a la OTAN': '#f59e0b'}}
    title="Despesa en defensa declarada a l'OTAN: dins (blau) i fora (groc) del pressupost del Ministeri, descomptada la inflació"
/>

## A qui ven Espanya material de defensa?

Exportacions realitzades (enviaments, no llicències) de material de defensa segons la Secretaria d'Estat de Comerç. El {export_ult[0]?.anio} van sumar {formatNumber(export_ult[0]?.exportaciones_meur, 0)} milions d'euros, {formatNumber(export_ult[0]?.exportaciones_eur_hab_real, 0)} € per habitant.{#if export_ult[0]?.ue_pct != null} El {formatNumber(export_ult[0]?.ue_pct, 0)} % va anar a països de la UE i el {formatNumber(export_ult[0]?.otan_pct, 0)} % a aliats de l'OTAN.{/if}

<BarChart
    data={export_anual}
    x=anio
    y=exportaciones_meur_real
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milions d'euros de {export_anual[0]?.anio_base}"
    colorPalette={['#b91c1c']}
    title="Exportacions de material de defensa d'Espanya, descomptada la inflació"
/>

<BarChart
    data={export_paises}
    x=pais
    y=exportaciones_meur_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    seriesColors={{'UE': '#1d4ed8', 'OTAN (fuera de la UE)': '#0f766e', 'Resto del mundo': '#f59e0b'}}
    title="Principals destinacions el {export_detalle_ult[0]?.anio} (milions d'euros de {export_anual[0]?.anio_base}; blau UE, verd OTAN fora de la UE, groc resta del món)"
/>

<BarChart
    data={export_grupos}
    x=anio
    y=cuota
    series=grupo
    type=stacked100
    xFmt='0'
    seriesColors={{'UE': '#1d4ed8', 'OTAN (fuera de la UE)': '#0f766e', 'Resto del mundo': '#f59e0b'}}
    title="Destinació de les exportacions de material de defensa (anys amb detall per país)"
/>

Per comparar amb altres països, el SIPRI mesura el volum d'armes convencionals principals transferides amb un valor indicador de tendència (TIV), que no és el preu de venda. Entre el {tiv_rank[0]?.desde} i el {tiv_rank[0]?.hasta} Espanya va ser l'exportador número {tiv_rank[0]?.puesto} del món, amb el {formatNumber(tiv_rank[0]?.cuota_mundial_pct, 1)} % del total.

<LineChart
    data={tiv}
    x=anio
    y=exportaciones_tiv_m
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milions de TIV"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Reino Unido': '#7c3aed'}}
    title="Exportacions d'armes convencionals principals (SIPRI, valors indicadors de tendència)"
/>

<p class="text-xs text-gray-500"><em>Avís: dades del SIPRI, un institut de recerca, difoses pel Banc Mundial.</em></p>

Més sobre la despesa de l'Estat per funcions a [Despeses](/ca/cuentas-publicas/gastos) i sobre els empleats públics a [Ocupació pública](/ca/cuentas-publicas/empleo-publico).

---

**Fonts:** [OTAN, Defence Expenditure of NATO Countries](https://www.nato.int/content/dam/nato/webready/documents/finance/def-exp-2026-en.pdf) (última edició, Excel amb tots els aliats des del 2014; els dos últims anys són estimacions; des del 2026, «despesa bàsica en defensa»); [Eurostat, despesa de les administracions públiques per funció, gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table) (COFOG 02 Defensa); [Banc Mundial, despesa militar en % del PIB](https://data.worldbank.org/indicator/MS.MIL.XPND.GD.ZS) i [exportacions d'armes](https://data.worldbank.org/indicator/MS.MIL.XPRT.KD) (dades del SIPRI, un institut de recerca, no un organisme oficial; CC BY 4.0); IGAE, [Operacions d'execució del Pressupost de l'Estat de desembre](https://www.boe.es/boe/dias/2026/04/08/pdfs/BOE-A-2026-7948.pdf), publicades cada any al BOE (Secció 14 Defensa; falten el 2017 i el 2020 perquè el BOE els va publicar com a imatge); [Secretaria d'Estat de Comerç, estadístiques d'exportació de material de defensa](https://comercio.gob.es/ImportacionExportacion/Informes_Estadisticas/Paginas/Hitorico_Material_Defensa.aspx); [INE, padró municipal](https://www.ine.es/jaxiT3/Tabla.htm?t=29005). Euros deflactats amb l'IPC de l'INE (països de la UE: IPCA d'Eurostat). Els indicadors marcats com a elaboració pròpia s'expliquen en [el mètode](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/defensa.md).
