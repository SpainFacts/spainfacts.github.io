---
title: Defensa
description: "Gasto en defensa de España: % del PIB y euros por habitante descontada la inflación, el objetivo del 2 % de la OTAN frente a cada aliado, en qué se gasta, cuántos militares hay, el presupuesto de Defensa frente a lo gastado y las exportaciones de material de defensa."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

Cuánto gasta España en defensa, si cumple los compromisos de la OTAN, en qué se va el dinero, cuántos militares hay, cuánto se aparta lo gastado de lo que se presupuesta y a quién vende España material de defensa. Las cifras en euros van **por habitante y descontada la inflación**, en euros de {es[0]?.anio_base}.

<Grid cols=4>
    <KpiCard
        title="Gasto en defensa"
        value={es_ult[0]?.gasto_pib_pct}
        formattedValue="{formatNumber(es_ult[0]?.gasto_pib_pct, 2)} % del PIB"
        period="{es_ult[0]?.anio_texto} · puesto {es_ult[0]?.puesto_pib} de {es_ult[0]?.aliados_con_dato} aliados de la OTAN"
        direction="neutral"
        source="OTAN"
        sparklineData={es_real.map(d => ({...d, y: d.gasto_pib_pct}))}
    />
    <KpiCard
        title="Gasto por habitante"
        value={es_ult[0]?.gasto_eur_hab_real}
        formattedValue="{formatNumber(es_ult[0]?.gasto_eur_hab_real, 0)} €"
        period="{es_ult[0]?.anio_texto}, euros de {es_ult[0]?.anio_base} · {formatNumber(es_ult[0]?.gasto_meur / 1000, 1)} mil millones de euros corrientes"
        direction="neutral"
        source="OTAN / INE"
        sparklineData={es_real.map(d => ({...d, y: d.gasto_eur_hab_real}))}
    />
    <KpiCard
        title="Presupuesto de Defensa frente a lo gastado"
        value={presupuesto_ult[0]?.desviacion_pct}
        formattedValue="{presupuesto_ult[0]?.desviacion_pct >= 0 ? '+' : ''}{formatNumber(presupuesto_ult[0]?.desviacion_pct, 0)} %"
        period="{presupuesto_ult[0]?.anio} · gastado {formatNumber(presupuesto_ult[0]?.obligaciones_meur / 1000, 1)} frente a {formatNumber(presupuesto_ult[0]?.credito_inicial_meur / 1000, 1)} mil millones presupuestados"
        direction="neutral"
        source="IGAE (BOE) · elaboración propia"
        sparklineData={presupuesto.map(d => ({...d, y: d.desviacion_pct}))}
    />
    <KpiCard
        title="Militares por 1.000 habitantes"
        value={es_ult[0]?.militares_por_1000_hab}
        formattedValue={formatNumber(es_ult[0]?.militares_por_1000_hab, 2)}
        period="{es_ult[0]?.anio_texto} · {formatNumber(es_ult[0]?.militares_miles, 1)} mil efectivos"
        direction="neutral"
        source="OTAN / INE"
        sparklineData={es_real.map(d => ({...d, y: d.militares_por_1000_hab}))}
    />
</Grid>

## ¿Cuánto gasta España en defensa?

Según la serie del SIPRI que difunde el Banco Mundial, el gasto militar de España pasó del {formatNumber(largo_es[0]?.pib_ini, 1)} % del PIB en {largo_es[0]?.anio_ini} a un máximo del {formatNumber(largo_es[0]?.pib_max, 1)} % en {largo_es[0]?.anio_max}; el mínimo fue el {formatNumber(largo_es[0]?.pib_min, 1)} % de {largo_es[0]?.anio_min}. El SIPRI usa su propia definición de gasto militar, así que sus cifras no coinciden exactamente con las que España declara a la OTAN (más abajo).

<LineChart
    data={largo}
    x=anio
    y=gasto_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b', 'Reino Unido': '#7c3aed', 'Estados Unidos': '#64748b', 'Unión Europea (27)': '#94a3b8'}}
    title="Gasto militar en % del PIB desde 1960 (SIPRI)"
/>

<p class="text-xs text-gray-500"><em>Aviso: datos del SIPRI, un instituto de investigación, difundidos por el Banco Mundial.</em></p>

En euros por habitante y descontada la inflación, con la contabilidad de las administraciones públicas de Eurostat (función «Defensa»), España gastó {formatNumber(cofog_ult[0]?.es_hab, 0)} € por habitante en {cofog_ult[0]?.anio}, frente a {formatNumber(cofog_ult[0]?.ue_hab, 0)} € de la media de la UE-27. La defensa fue el {formatNumber(cofog_ult[0]?.es_pct_gasto, 1)} % de todo el gasto público español ({formatNumber(cofog_ult[0]?.ue_pct_gasto, 1)} % en la UE).

<LineChart
    data={cofog}
    x=anio
    y=gasto_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {cofog_ult[0]?.anio_base}"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b', 'Unión Europea (27)': '#94a3b8'}}
    title="Gasto público en defensa por habitante, descontada la inflación (Eurostat, COFOG 02)"
/>

## ¿Cumple España el objetivo del 2 %?

En la Cumbre de Gales de 2014 los aliados se comprometieron a gastar al menos el 2 % del PIB en defensa en 2024; en la de La Haya de 2025 subieron el objetivo al 3,5 % de gasto básico en 2035 (más un 1,5 % en resiliencia y seguridad). Con los datos que España declara a la OTAN, el gasto pasó del {formatNumber(es_hitos[0]?.pib_ini, 2)} % del PIB en {es_hitos[0]?.anio_ini} al {formatNumber(es_hitos[0]?.pib_real, 2)} % en {es_hitos[0]?.anio_real}, último año con dato cerrado, cuando España era el aliado número {es_hitos[0]?.puesto_real} de {es_hitos[0]?.aliados_real}. {#if es_hitos[0]?.anio_2pct}La OTAN estima que España llega al 2 % en {es_hitos[0]?.anio_2pct}.{/if} En {es_ult[0]?.anio_texto}, {aliados_resumen[0]?.cumplen} de los {aliados_resumen[0]?.aliados} aliados llegaban al 2 %.

<BarChart
    data={aliados}
    x=pais
    y=gasto_pib_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.00"%"'
    seriesColors={{'España': '#b91c1c', 'Llega al 2 %': '#1d4ed8', 'No llega al 2 %': '#94a3b8'}}
    title="Gasto en defensa de cada aliado de la OTAN en {es_ult[0]?.anio_texto} (% del PIB)"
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
    title="Gasto en defensa en % del PIB según la OTAN (los dos últimos años son estimaciones)"
/>

<BarChart
    data={cumplen_serie}
    x=anio
    y=aliados_en_2pct
    xFmt='0'
    yAxisTitle="aliados"
    colorPalette={['#1d4ed8']}
    title="Aliados de la OTAN que gastan al menos el 2 % del PIB"
/>

### Lo que le faltaba a España para el 2 %

**Elaboración propia.** Diferencia entre el gasto declarado a la OTAN y el que habría hecho falta para llegar al 2 % (y al 3,5 %) del PIB, en euros por habitante de {es[0]?.anio_base}. Un valor negativo significa que el gasto supera el objetivo. En {es_hitos[0]?.anio_real} faltaban {formatNumber(es_hitos[0]?.brecha_real_hab, 0)} € por habitante, {formatNumber(es_hitos[0]?.brecha_real_meur / 1000, 1)} mil millones de euros en total. Sumando todos los años cerrados desde {es_hitos[0]?.anio_ini}, la distancia acumulada al 2 % es de {formatNumber(es_hitos[0]?.brecha_acum_meur / 1000, 0)} mil millones de euros de {es[0]?.anio_base}. Método en [docs/elaboracion-propia/defensa.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/defensa.md).

<BarChart
    data={brecha_graf}
    x=anio
    y=eur_hab
    series=objetivo
    type=grouped
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {es[0]?.anio_base}"
    seriesColors={{'Hasta el 2 % del PIB': '#b91c1c', 'Hasta el 3,5 % del PIB (La Haya)': '#f59e0b'}}
    title="Gasto por habitante que faltaba para cada objetivo de la OTAN (negativo: lo que sobra)"
/>

## ¿En qué se gasta?

La OTAN reparte el gasto en personal (sueldos de militares y civiles y pensiones), equipamiento principal con su I+D, infraestructura y operaciones y mantenimiento. Los aliados se comprometieron también a dedicar al menos el 20 % a equipamiento. En {es_ult[0]?.anio_texto} España destinaba el {formatNumber(es_ult[0]?.equipo_pct, 1)} % a equipamiento y el {formatNumber(es_ult[0]?.personal_pct, 1)} % a personal; {aliados_resumen[0]?.cumplen_equipo} de los {aliados_resumen[0]?.aliados} aliados superaban el 20 % en equipamiento.

<BarChart
    data={reparto}
    x=anio
    y=eur_hab
    series=categoria
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {es[0]?.anio_base}"
    seriesColors={{'Personal (con pensiones)': '#1d4ed8', 'Equipamiento e I+D': '#b91c1c', 'Operaciones, mantenimiento y otros': '#0f766e', 'Infraestructura': '#f59e0b'}}
    title="Gasto en defensa de España por habitante y categoría, descontada la inflación"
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
    title="Parte del gasto en defensa que va a equipamiento en {es_ult[0]?.anio_texto} (%)"
/>

## ¿Cuántos militares hay?

La OTAN cuenta los efectivos militares en tiempo de paz (sin reservistas). España tenía {formatNumber(es_ult[0]?.militares_miles, 1)} mil en {es_ult[0]?.anio_texto}, {formatNumber(es_ult[0]?.militares_por_1000_hab, 2)} por cada 1.000 habitantes: el puesto {aliados_resumen[0]?.puesto_militares} de {aliados_resumen[0]?.aliados} aliados.

<LineChart
    data={es}
    x=anio
    y=militares_por_1000_hab
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="militares por 1.000 habitantes"
    startingAtZero={false}
    colorPalette={['#b91c1c']}
    title="Militares por 1.000 habitantes en España"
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
    title="Militares por 1.000 habitantes en cada aliado en {es_ult[0]?.anio_texto} (color: si llega al 2 % del PIB)"
/>

## Lo presupuestado frente a lo gastado

**Elaboración propia.** El presupuesto del Ministerio de Defensa (Sección 14 del Presupuesto del Estado) que aprueban las Cortes se queda corto casi siempre: durante el año el Gobierno lo amplía con modificaciones de crédito. En {presupuesto_ult[0]?.anios_por_encima} de los {presupuesto_ult[0]?.anios} años con dato desde {presupuesto_ult[0]?.anio_ini} el gasto real (obligaciones reconocidas) superó al presupuesto inicial, de media un {formatNumber(presupuesto_ult[0]?.desviacion_media_pct, 0)} %. En {presupuesto_ult[0]?.anio} el presupuesto inicial era de {formatNumber(presupuesto_ult[0]?.credito_inicial_meur, 0)} millones de euros y se gastaron {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 0)}, un {formatNumber(presupuesto_ult[0]?.desviacion_pct, 0)} % más. En los años de presupuesto prorrogado el crédito inicial repite el del último presupuesto aprobado.

<BarChart
    data={presupuesto_graf}
    x=anio
    y=eur_hab
    series=momento
    type=grouped
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {presupuesto[0]?.anio_base}"
    seriesColors={{'Presupuesto inicial': '#94a3b8', 'Gastado (obligaciones reconocidas)': '#b91c1c'}}
    title="Ministerio de Defensa: presupuesto inicial y gasto real por habitante, descontada la inflación"
/>

Las modificaciones que más pesan son las ampliaciones de crédito (sobre todo para las misiones en el exterior, que se presupuestan casi a cero y se pagan con ampliaciones) y los créditos extraordinarios y suplementos con los que se han pagado los programas especiales de armamento.

<BarChart
    data={modificaciones}
    x=anio
    y=meur
    series=tipo
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="millones de euros corrientes"
    seriesColors={{'Ampliaciones de crédito': '#b91c1c', 'Créditos extraordinarios y suplementos': '#f59e0b', 'Transferencias netas': '#1d4ed8', 'Remanentes incorporados': '#0f766e', 'Generados por ingresos': '#7c3aed', 'Bajas y otras': '#94a3b8'}}
    title="Modificaciones del presupuesto de Defensa durante el año, por tipo (millones de euros)"
/>

### El gasto en defensa que no pasa por el Ministerio

**Elaboración propia.** Lo que España declara a la OTAN como gasto en defensa es mayor que lo que gasta el Ministerio de Defensa. La diferencia incluye pensiones militares, programas de armamento adelantados por el Ministerio de Industria, organismos autónomos y otros gastos de otras secciones del presupuesto. En {fuera_ult[0]?.anio}, con la estimación de la OTAN para ese año, fueron {formatNumber(fuera_ult[0]?.otros_gastos_otan_meur_real / 1000, 1)} mil millones de euros de {presupuesto[0]?.anio_base}, el {formatNumber(fuera_ult[0]?.fuera_pct, 0)} % del gasto declarado.

<BarChart
    data={fuera_graf}
    x=anio
    y=meur
    series=parte
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="millones de euros de {presupuesto[0]?.anio_base}"
    seriesColors={{'Gasto del Ministerio de Defensa (Sección 14)': '#1d4ed8', 'Resto del gasto declarado a la OTAN': '#f59e0b'}}
    title="Gasto en defensa declarado a la OTAN: dentro y fuera del presupuesto del Ministerio, descontada la inflación"
/>

## ¿A quién vende España material de defensa?

Exportaciones realizadas (envíos, no licencias) de material de defensa según la Secretaría de Estado de Comercio. En {export_ult[0]?.anio} sumaron {formatNumber(export_ult[0]?.exportaciones_meur, 0)} millones de euros, {formatNumber(export_ult[0]?.exportaciones_eur_hab_real, 0)} € por habitante.{#if export_ult[0]?.ue_pct != null} El {formatNumber(export_ult[0]?.ue_pct, 0)} % fue a países de la UE y el {formatNumber(export_ult[0]?.otan_pct, 0)} % a aliados de la OTAN.{/if}

<BarChart
    data={export_anual}
    x=anio
    y=exportaciones_meur_real
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="millones de euros de {export_anual[0]?.anio_base}"
    colorPalette={['#b91c1c']}
    title="Exportaciones de material de defensa de España, descontada la inflación"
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
    title="Principales destinos en {export_detalle_ult[0]?.anio} (millones de euros de {export_anual[0]?.anio_base})"
/>

<BarChart
    data={export_grupos}
    x=anio
    y=cuota
    series=grupo
    type=stacked100
    xFmt='0'
    seriesColors={{'UE': '#1d4ed8', 'OTAN (fuera de la UE)': '#0f766e', 'Resto del mundo': '#f59e0b'}}
    title="Destino de las exportaciones de material de defensa (años con detalle por país)"
/>

Para comparar con otros países, el SIPRI mide el volumen de armas convencionales principales transferidas con un valor indicador de tendencia (TIV), que no es el precio de venta. Entre {tiv_rank[0]?.desde} y {tiv_rank[0]?.hasta} España fue el exportador número {tiv_rank[0]?.puesto} del mundo, con el {formatNumber(tiv_rank[0]?.cuota_mundial_pct, 1)} % del total.

<LineChart
    data={tiv}
    x=anio
    y=exportaciones_tiv_m
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="millones de TIV"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Reino Unido': '#7c3aed'}}
    title="Exportaciones de armas convencionales principales (SIPRI, valores indicadores de tendencia)"
/>

<p class="text-xs text-gray-500"><em>Aviso: datos del SIPRI, un instituto de investigación, difundidos por el Banco Mundial.</em></p>

Más sobre el gasto del Estado por funciones en [Gastos](/cuentas-publicas/gastos) y sobre los empleados públicos en [Empleo público](/cuentas-publicas/empleo-publico).

---

**Fuentes:** [OTAN, Defence Expenditure of NATO Countries](https://www.nato.int/content/dam/nato/webready/documents/finance/def-exp-2026-en.pdf) (última edición, Excel con todos los aliados desde 2014; los dos últimos años son estimaciones; desde 2026, «gasto básico en defensa»); [Eurostat, gasto de las administraciones públicas por función, gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table) (COFOG 02 Defensa); [Banco Mundial, gasto militar en % del PIB](https://data.worldbank.org/indicator/MS.MIL.XPND.GD.ZS) y [exportaciones de armas](https://data.worldbank.org/indicator/MS.MIL.XPRT.KD) (datos del SIPRI, un instituto de investigación, no un organismo oficial; CC BY 4.0); IGAE, [Operaciones de ejecución del Presupuesto del Estado de diciembre](https://www.boe.es/boe/dias/2026/04/08/pdfs/BOE-A-2026-7948.pdf), publicadas cada año en el BOE (Sección 14 Defensa; faltan 2017 y 2020 porque el BOE los publicó como imagen); [Secretaría de Estado de Comercio, estadísticas de exportación de material de defensa](https://comercio.gob.es/ImportacionExportacion/Informes_Estadisticas/Paginas/Hitorico_Material_Defensa.aspx); [INE, padrón municipal](https://www.ine.es/jaxiT3/Tabla.htm?t=29005). Euros deflactados con el IPC del INE (países de la UE: IPCA de Eurostat). Los indicadores marcados como elaboración propia se explican en [el método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/defensa.md).
