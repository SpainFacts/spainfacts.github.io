---
title: Defentsa
description: "Espainiaren defentsa-gastua: BPGaren % eta biztanleko euroak inflazioa kenduta, NATOren % 2ko helburua aliatu bakoitzarekin alderatuta, zertan gastatzen den, zenbat militar dauden, Defentsaren aurrekontua gastatutakoarekin alderatuta eta defentsa-materialaren esportazioak."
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

# 🛡️ Defentsa

Zenbat gastatzen duen Espainiak defentsan, NATOrekiko konpromisoak betetzen dituen, zertara doan dirua, zenbat militar dauden, gastatutakoa aurrekontutik zenbat aldentzen den eta nori saltzen dion Espainiak defentsa-materiala. Euroetako zifrak **biztanleko eta inflazioa kenduta** daude, {es[0]?.anio_base}ko eurotan.

<Grid cols=4>
    <KpiCard
        title="Defentsa-gastua"
        value={es_ult[0]?.gasto_pib_pct}
        formattedValue="BPGaren % {formatNumber(es_ult[0]?.gasto_pib_pct, 2)}"
        period="{es_ult[0]?.anio_texto} · NATOko {es_ult[0]?.aliados_con_dato} aliatuetatik {es_ult[0]?.puesto_pib}. postua"
        direction="neutral"
        source="NATO"
        sparklineData={es_real.map(d => ({...d, y: d.gasto_pib_pct}))}
    />
    <KpiCard
        title="Biztanleko gastua"
        value={es_ult[0]?.gasto_eur_hab_real}
        formattedValue="{formatNumber(es_ult[0]?.gasto_eur_hab_real, 0)} €"
        period="{es_ult[0]?.anio_texto}, {es_ult[0]?.anio_base}ko eurotan · {formatNumber(es_ult[0]?.gasto_meur / 1000, 1)} mila milioi euro korronte"
        direction="neutral"
        source="NATO / INE"
        sparklineData={es_real.map(d => ({...d, y: d.gasto_eur_hab_real}))}
    />
    <KpiCard
        title="Defentsaren aurrekontua eta gastatutakoa"
        value={presupuesto_ult[0]?.desviacion_pct}
        formattedValue="{presupuesto_ult[0]?.desviacion_pct >= 0 ? '+' : ''}{formatNumber(presupuesto_ult[0]?.desviacion_pct, 0)} %"
        period="{presupuesto_ult[0]?.anio} · {formatNumber(presupuesto_ult[0]?.obligaciones_meur / 1000, 1)} gastatuta, {formatNumber(presupuesto_ult[0]?.credito_inicial_meur / 1000, 1)} mila milioi aurrekontuan"
        direction="neutral"
        source="IGAE (BOE) · egileen lana"
        sparklineData={presupuesto.map(d => ({...d, y: d.desviacion_pct}))}
    />
    <KpiCard
        title="Militarrak 1.000 biztanleko"
        value={es_ult[0]?.militares_por_1000_hab}
        formattedValue={formatNumber(es_ult[0]?.militares_por_1000_hab, 2)}
        period="{es_ult[0]?.anio_texto} · {formatNumber(es_ult[0]?.militares_miles, 1)} mila efektibo"
        direction="neutral"
        source="NATO / INE"
        sparklineData={es_real.map(d => ({...d, y: d.militares_por_1000_hab}))}
    />
</Grid>

## Zenbat gastatzen du Espainiak defentsan?

Munduko Bankuak zabaltzen duen SIPRIren seriearen arabera, Espainiaren gastu militarra BPGaren % {formatNumber(largo_es[0]?.pib_ini, 1)} izatetik ({largo_es[0]?.anio_ini}) % {formatNumber(largo_es[0]?.pib_max, 1)} izatera iritsi zen gehienez ({largo_es[0]?.anio_max}); gutxienekoa % {formatNumber(largo_es[0]?.pib_min, 1)} izan zen ({largo_es[0]?.anio_min}). SIPRIk gastu militarraren definizio propioa erabiltzen du; beraz, haren zifrak ez datoz bat zehazki Espainiak NATOri adierazten dizkionekin (beherago).

<LineChart
    data={largo}
    x=anio
    y=gasto_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="BPGaren %"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b', 'Reino Unido': '#7c3aed', 'Estados Unidos': '#64748b', 'Unión Europea (27)': '#94a3b8'}}
    title="Gastu militarra BPGaren %tan 1960tik (SIPRI)"
/>

<p class="text-xs text-gray-500"><em>Oharra: SIPRIren datuak (ikerketa-institutu bat), Munduko Bankuak zabalduak.</em></p>

Biztanleko eurotan eta inflazioa kenduta, Eurostaten administrazio publikoen kontabilitatearekin («Defentsa» funtzioa), Espainiak {formatNumber(cofog_ult[0]?.es_hab, 0)} € gastatu zituen biztanleko {cofog_ult[0]?.anio}an, EB-27ko batez bestekoaren {formatNumber(cofog_ult[0]?.ue_hab, 0)} €-ren aldean. Defentsa Espainiako gastu publiko osoaren % {formatNumber(cofog_ult[0]?.es_pct_gasto, 1)} izan zen (EBn, % {formatNumber(cofog_ult[0]?.ue_pct_gasto, 1)}).

<LineChart
    data={cofog}
    x=anio
    y=gasto_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {cofog_ult[0]?.anio_base}ko eurotan"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b', 'Unión Europea (27)': '#94a3b8'}}
    title="Defentsako gastu publikoa biztanleko, inflazioa kenduta (Eurostat, COFOG 02)"
/>

## Betetzen al du Espainiak % 2ko helburua?

2014ko Galesko Goi-bileran, aliatuek konpromisoa hartu zuten 2024rako BPGaren % 2 gutxienez defentsan gastatzeko; 2025eko Hagako Goi-bileran helburua % 3,5era igo zuten oinarrizko gastuan 2035erako (gehi % 1,5 erresilientzian eta segurtasunean). Espainiak NATOri adierazten dizkion datuekin, gastua BPGaren % {formatNumber(es_hitos[0]?.pib_ini, 2)} izatetik ({es_hitos[0]?.anio_ini}) % {formatNumber(es_hitos[0]?.pib_real, 2)} izatera igaro zen ({es_hitos[0]?.anio_real}, datu itxia duen azken urtea); orduan Espainia {es_hitos[0]?.aliados_real} aliatuetatik {es_hitos[0]?.puesto_real}. zen. {#if es_hitos[0]?.anio_2pct}NATOren kalkuluz, Espainia % 2ra iristen da {es_hitos[0]?.anio_2pct}an.{/if} {es_ult[0]?.anio_texto}an, {aliados_resumen[0]?.aliados} aliatuetatik {aliados_resumen[0]?.cumplen} iristen ziren % 2ra.

<BarChart
    data={aliados}
    x=pais
    y=gasto_pib_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.00"%"'
    seriesColors={{'España': '#b91c1c', 'Llega al 2 %': '#1d4ed8', 'No llega al 2 %': '#94a3b8'}}
    title="NATOko aliatu bakoitzaren defentsa-gastua {es_ult[0]?.anio_texto}an (BPGaren %; urdina: % 2ra iristen da)"
/>

<LineChart
    data={otan_serie}
    x=anio
    y=gasto_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="BPGaren %"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b', 'Estados Unidos': '#64748b', 'OTAN: Europa y Canadá': '#94a3b8'}}
    title="Defentsa-gastua BPGaren %tan NATOren arabera (azken bi urteak estimazioak dira)"
/>

<BarChart
    data={cumplen_serie}
    x=anio
    y=aliados_en_2pct
    xFmt='0'
    yAxisTitle="aliatuak"
    colorPalette={['#1d4ed8']}
    title="BPGaren % 2 gutxienez gastatzen duten NATOko aliatuak"
/>

### Espainiari % 2rako falta zitzaiona

**Egileen lana.** NATOri adierazitako gastuaren eta BPGaren % 2ra (eta % 3,5era) iristeko beharko zenaren arteko aldea, biztanleko {es[0]?.anio_base}ko eurotan. Balio negatiboak esan nahi du gastuak helburua gainditzen duela. {es_hitos[0]?.anio_real}an {formatNumber(es_hitos[0]?.brecha_real_hab, 0)} € falta ziren biztanleko, guztira {formatNumber(es_hitos[0]?.brecha_real_meur / 1000, 1)} mila milioi euro. {es_hitos[0]?.anio_ini}tik itxitako urte guztiak batuta, % 2rako metatutako aldea {formatNumber(es_hitos[0]?.brecha_acum_meur / 1000, 0)} mila milioi eurokoa da ({es[0]?.anio_base}ko eurotan). Metodoa: [docs/elaboracion-propia/defensa.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/defensa.md).

<BarChart
    data={brecha_graf}
    x=anio
    y=eur_hab
    series=objetivo
    type=grouped
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {es[0]?.anio_base}ko eurotan"
    seriesColors={{'Hasta el 2 % del PIB': '#b91c1c', 'Hasta el 3,5 % del PIB (La Haya)': '#f59e0b'}}
    title="NATOren helburu bakoitzerako biztanleko falta zen gastua, gorria % 2, horia % 3,5 (negatiboa: soberan dagoena)"
/>

## Zertan gastatzen da?

NATOk gastua honela banatzen du: langileak (militarren eta zibilen soldatak eta pentsioak), ekipamendu nagusia bere I+Grekin, azpiegitura, eta eragiketak eta mantentze-lanak. Aliatuek gutxienez % 20 ekipamenduari emateko konpromisoa ere hartu zuten. {es_ult[0]?.anio_texto}an Espainiak % {formatNumber(es_ult[0]?.equipo_pct, 1)} ematen zion ekipamenduari eta % {formatNumber(es_ult[0]?.personal_pct, 1)} langileei; {aliados_resumen[0]?.aliados} aliatuetatik {aliados_resumen[0]?.cumplen_equipo}k gainditzen zuten ekipamenduko % 20.

<BarChart
    data={reparto}
    x=anio
    y=eur_hab
    series=categoria
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {es[0]?.anio_base}ko eurotan"
    seriesColors={{'Personal (con pensiones)': '#1d4ed8', 'Equipamiento e I+D': '#b91c1c', 'Operaciones, mantenimiento y otros': '#0f766e', 'Infraestructura': '#f59e0b'}}
    title="Espainiaren defentsa-gastua biztanleko eta kategoriaka (langileak, ekipamendua, eragiketak, azpiegitura), inflazioa kenduta"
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
    title="Ekipamendura doan defentsa-gastuaren zatia {es_ult[0]?.anio_texto}an (%; urdina: % 20ra iristen da)"
/>

## Zenbat militar daude?

NATOk bake garaiko efektibo militarrak zenbatzen ditu (erreserbistarik gabe). Espainiak {formatNumber(es_ult[0]?.militares_miles, 1)} mila zituen {es_ult[0]?.anio_texto}an, {formatNumber(es_ult[0]?.militares_por_1000_hab, 2)} 1.000 biztanleko: {aliados_resumen[0]?.aliados} aliatuetatik {aliados_resumen[0]?.puesto_militares}. postua.

<LineChart
    data={es}
    x=anio
    y=militares_por_1000_hab
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="militarrak 1.000 biztanleko"
    startingAtZero={false}
    colorPalette={['#b91c1c']}
    title="Militarrak 1.000 biztanleko Espainian"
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
    title="Militarrak 1.000 biztanleko aliatu bakoitzean {es_ult[0]?.anio_texto}an (urdina: BPGaren % 2ra iristen da)"
/>

## Aurrekontuan jarritakoa eta gastatutakoa

**Egileen lana.** Gorteek onartzen duten Defentsa Ministerioaren aurrekontua (Estatuko Aurrekontuaren 14. atala) ia beti geratzen da labur: urtean zehar Gobernuak kreditu-aldaketekin handitzen du. {presupuesto_ult[0]?.anio_ini}tik datuak dituzten {presupuesto_ult[0]?.anios} urteetatik {presupuesto_ult[0]?.anios_por_encima}etan benetako gastuak (aitortutako obligazioak) hasierako aurrekontua gainditu zuen, batez beste % {formatNumber(presupuesto_ult[0]?.desviacion_media_pct, 0)}. {presupuesto_ult[0]?.anio}an hasierako aurrekontua {formatNumber(presupuesto_ult[0]?.credito_inicial_meur, 0)} milioi eurokoa zen eta {formatNumber(presupuesto_ult[0]?.obligaciones_meur, 0)} gastatu ziren, % {formatNumber(presupuesto_ult[0]?.desviacion_pct, 0)} gehiago. Aurrekontua luzatuta dagoen urteetan, hasierako kredituak onartutako azken aurrekontuarena errepikatzen du.

<BarChart
    data={presupuesto_graf}
    x=anio
    y=eur_hab
    series=momento
    type=grouped
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {presupuesto[0]?.anio_base}ko eurotan"
    seriesColors={{'Presupuesto inicial': '#94a3b8', 'Gastado (obligaciones reconocidas)': '#b91c1c'}}
    title="Defentsa Ministerioa: hasierako aurrekontua (grisa) eta benetako gastua (gorria) biztanleko, inflazioa kenduta"
/>

Gehien pisatzen duten aldaketak kreditu-zabalkuntzak dira (batez ere atzerriko misioetarako, ia zeroan aurrekontatzen baitira eta zabalkuntzekin ordaintzen baitira) eta armamentu-programa berezien ordainketarako kreditu apartekoak eta osagarriak.

<BarChart
    data={modificaciones}
    x=anio
    y=meur
    series=tipo
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milioi euro korronte"
    seriesColors={{'Ampliaciones de crédito': '#b91c1c', 'Créditos extraordinarios y suplementos': '#f59e0b', 'Transferencias netas': '#1d4ed8', 'Remanentes incorporados': '#0f766e', 'Generados por ingresos': '#7c3aed', 'Bajas y otras': '#94a3b8'}}
    title="Defentsaren aurrekontuaren aldaketak urtean zehar, motaka (milioi euro)"
/>

### Ministeriotik pasatzen ez den defentsa-gastua

**Egileen lana.** Espainiak NATOri defentsa-gastu gisa adierazten diona Defentsa Ministerioak gastatzen duena baino handiagoa da. Aldeak barne hartzen ditu pentsio militarrak, Industria Ministerioak aurreratutako armamentu-programak, erakunde autonomoak eta aurrekontuko beste atal batzuetako gastuak. {fuera_ult[0]?.anio}an, urte horretarako NATOren estimazioarekin, {formatNumber(fuera_ult[0]?.otros_gastos_otan_meur_real / 1000, 1)} mila milioi euro izan ziren ({presupuesto[0]?.anio_base}ko eurotan), adierazitako gastuaren % {formatNumber(fuera_ult[0]?.fuera_pct, 0)}.

<BarChart
    data={fuera_graf}
    x=anio
    y=meur
    series=parte
    type=stacked
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milioi euro, {presupuesto[0]?.anio_base}ko eurotan"
    seriesColors={{'Gasto del Ministerio de Defensa (Sección 14)': '#1d4ed8', 'Resto del gasto declarado a la OTAN': '#f59e0b'}}
    title="NATOri adierazitako defentsa-gastua: Ministerioaren aurrekontuaren barruan (urdina) eta kanpoan (horia), inflazioa kenduta"
/>

## Nori saltzen dio Espainiak defentsa-materiala?

Defentsa-materialaren benetako esportazioak (bidalketak, ez lizentziak), Merkataritzako Estatu Idazkaritzaren arabera. {export_ult[0]?.anio}an {formatNumber(export_ult[0]?.exportaciones_meur, 0)} milioi euro izan ziren, {formatNumber(export_ult[0]?.exportaciones_eur_hab_real, 0)} € biztanleko.{#if export_ult[0]?.ue_pct != null} % {formatNumber(export_ult[0]?.ue_pct, 0)} EBko herrialdeetara joan zen eta % {formatNumber(export_ult[0]?.otan_pct, 0)} NATOko aliatuetara.{/if}

<BarChart
    data={export_anual}
    x=anio
    y=exportaciones_meur_real
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milioi euro, {export_anual[0]?.anio_base}ko eurotan"
    colorPalette={['#b91c1c']}
    title="Espainiako defentsa-materialaren esportazioak, inflazioa kenduta"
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
    title="Helmuga nagusiak {export_detalle_ult[0]?.anio}an (milioi euro, {export_anual[0]?.anio_base}ko eurotan; urdina EB, berdea NATO EBtik kanpo, horia munduko gainerakoa)"
/>

<BarChart
    data={export_grupos}
    x=anio
    y=cuota
    series=grupo
    type=stacked100
    xFmt='0'
    seriesColors={{'UE': '#1d4ed8', 'OTAN (fuera de la UE)': '#0f766e', 'Resto del mundo': '#f59e0b'}}
    title="Defentsa-materialaren esportazioen helmuga (herrialdekako xehetasuna duten urteak)"
/>

Beste herrialde batzuekin alderatzeko, SIPRIk transferitutako arma konbentzional nagusien bolumena joera-adierazle balio batekin (TIV) neurtzen du, eta hori ez da salmenta-prezioa. {tiv_rank[0]?.desde} eta {tiv_rank[0]?.hasta} artean, Espainia munduko {tiv_rank[0]?.puesto}. esportatzailea izan zen, guztizkoaren % {formatNumber(tiv_rank[0]?.cuota_mundial_pct, 1)}rekin.

<LineChart
    data={tiv}
    x=anio
    y=exportaciones_tiv_m
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milioi TIV"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Reino Unido': '#7c3aed'}}
    title="Arma konbentzional nagusien esportazioak (SIPRI, joera-adierazle balioak)"
/>

<p class="text-xs text-gray-500"><em>Oharra: SIPRIren datuak (ikerketa-institutu bat), Munduko Bankuak zabalduak.</em></p>

Estatuaren gastua funtzioka: [Gastuak](/eu/cuentas-publicas/gastos); enplegatu publikoak: [Enplegu publikoa](/eu/cuentas-publicas/empleo-publico).

---

**Iturriak:** [NATO, Defence Expenditure of NATO Countries](https://www.nato.int/content/dam/nato/webready/documents/finance/def-exp-2026-en.pdf) (azken edizioa, Excel aliatu guztiekin 2014tik; azken bi urteak estimazioak dira; 2026tik, «oinarrizko defentsa-gastua»); [Eurostat, administrazio publikoen gastua funtzioka, gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table) (COFOG 02 Defentsa); [Munduko Bankua, gastu militarra BPGaren %tan](https://data.worldbank.org/indicator/MS.MIL.XPND.GD.ZS) eta [arma-esportazioak](https://data.worldbank.org/indicator/MS.MIL.XPRT.KD) (SIPRIren datuak, ikerketa-institutu bat, ez erakunde ofizial bat; CC BY 4.0); IGAE, [Estatuko Aurrekontuaren abenduko gauzatze-eragiketak](https://www.boe.es/boe/dias/2026/04/08/pdfs/BOE-A-2026-7948.pdf), urtero BOEn argitaratuak (14. atala, Defentsa; 2017 eta 2020 falta dira, BOEk irudi gisa argitaratu baitzituen); [Merkataritzako Estatu Idazkaritza, defentsa-materialaren esportazio-estatistikak](https://comercio.gob.es/ImportacionExportacion/Informes_Estadisticas/Paginas/Hitorico_Material_Defensa.aspx); [INE, udal-erroldak](https://www.ine.es/jaxiT3/Tabla.htm?t=29005). Euroak INEren KPIarekin deflaktatuta (EBko herrialdeak: Eurostaten KPIH). Egileen lana gisa markatutako adierazleak [metodoan](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/defensa.md) azaltzen dira.
