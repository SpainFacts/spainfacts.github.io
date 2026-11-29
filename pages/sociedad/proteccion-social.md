---
title: "Protección social: ayudas y prestaciones"
description: "Ingreso Mínimo Vital, rentas mínimas autonómicas, prestaciones por desempleo y pensiones no contributivas en España, por comunidad y provincia; gasto social por función frente a la UE y cuánta pobreza reducen las transferencias."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
</script>

```sql gasto_es
SELECT anio, gasto_pib_pct, gasto_pps_hab, gasto_eur_hab_real, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.proteccion_gasto_funcion
WHERE cod_pais = 'ES' AND funcion = 'TOTAL' AND gasto_pib_pct IS NOT NULL
ORDER BY anio
```

```sql gasto_hitos
WITH es AS (SELECT * FROM mother.proteccion_gasto_funcion WHERE cod_pais = 'ES' AND funcion = 'TOTAL'),
ue AS (SELECT * FROM mother.proteccion_gasto_funcion WHERE cod_pais = 'EU27_2020' AND funcion = 'TOTAL'),
anio_comun AS (SELECT max(es.anio) AS anio FROM es JOIN ue USING (anio) WHERE es.gasto_pps_hab IS NOT NULL AND ue.gasto_pps_hab IS NOT NULL)
SELECT
    CAST(a.anio AS INTEGER) AS anio,
    es.gasto_pib_pct AS es_pib, ue.gasto_pib_pct AS ue_pib,
    es.gasto_pps_hab AS es_pps, ue.gasto_pps_hab AS ue_pps,
    100 * es.gasto_pps_hab / ue.gasto_pps_hab AS es_sobre_ue_pct,
    es.gasto_eur_hab_real AS es_eur_real, CAST(es.anio_base AS INTEGER) AS anio_base
FROM anio_comun a
JOIN es ON es.anio = a.anio
JOIN ue ON ue.anio = a.anio
```

```sql imv_es
SELECT fecha, anio, mes, hogares, beneficiarios, beneficiarios_menores, hogares_capi,
    cuantia_media_hogar_eur, cuantia_media_hogar_eur_real, beneficiarios_por_1000_hab, titulares_mujeres_pct,
    CASE mes WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(CAST(anio AS INTEGER) AS VARCHAR) AS mes_texto
FROM mother.proteccion_imv_mensual
WHERE nivel = 'pais'
ORDER BY fecha
```

```sql imv_hitos
SELECT
    u.mes_texto, u.hogares, u.beneficiarios, u.beneficiarios_menores, u.hogares_capi, u.cuantia_media_hogar_eur,
    u.beneficiarios_por_1000_hab, u.titulares_mujeres_pct,
    100 * u.beneficiarios_menores / u.beneficiarios AS menores_pct,
    u.mes AS mes_num, CAST(u.anio AS INTEGER) AS anio_num, p.mes AS mes_num_ini, CAST(p.anio AS INTEGER) AS anio_num_ini,
    p.mes_texto AS mes_ini, p.beneficiarios AS beneficiarios_ini,
    100 * (u.beneficiarios / p.beneficiarios - 1) AS var_beneficiarios_pct
FROM (SELECT * FROM ${imv_es} ORDER BY fecha DESC LIMIT 1) u,
     (SELECT * FROM ${imv_es} ORDER BY fecha LIMIT 1) p
```

```sql pobreza_es
SELECT anio, anio_renta, tasa_antes_todas_pct, tasa_antes_otras_pct, tasa_despues_pct,
    reduccion_pensiones_pp, reduccion_otras_pp, reduccion_otras_pct
FROM mother.proteccion_pobreza_transferencias
WHERE cod_pais = 'ES' AND edad = 'Total'
ORDER BY anio
```

```sql pobreza_hitos
SELECT
    CAST(es.anio AS INTEGER) AS anio, CAST(es.anio_renta AS INTEGER) AS anio_renta,
    es.tasa_antes_todas_pct AS es_antes_todas, es.tasa_antes_otras_pct AS es_antes_otras, es.tasa_despues_pct AS es_despues,
    es.reduccion_pensiones_pp AS es_red_pensiones, es.reduccion_otras_pp AS es_red_otras, es.reduccion_otras_pct AS es_red_otras_pct,
    ue.tasa_antes_otras_pct AS ue_antes_otras, ue.tasa_despues_pct AS ue_despues,
    ue.reduccion_otras_pp AS ue_red_otras, ue.reduccion_otras_pct AS ue_red_otras_pct
FROM mother.proteccion_pobreza_transferencias es
JOIN mother.proteccion_pobreza_transferencias ue ON ue.anio = es.anio AND ue.edad = es.edad AND ue.cod_pais = 'EU27_2020'
WHERE es.cod_pais = 'ES' AND es.edad = 'Total'
ORDER BY es.anio DESC
LIMIT 1
```

```sql paro_es
SELECT anio, meses, es_parcial, beneficiarios, contributiva, asistencial, rai, pae, tasa_cobertura_pct,
    gasto_meur_real, gasto_eur_hab_real, beneficiarios_por_1000_hab, cuantia_media_contributiva_eur_real,
    CAST(anio_base AS INTEGER) AS anio_base,
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)'
         ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_etiqueta
FROM mother.proteccion_desempleo_anual
ORDER BY anio
```

```sql paro_completos
SELECT * FROM ${paro_es} WHERE NOT es_parcial ORDER BY anio
```

```sql paro_hitos
SELECT
    CAST(u.anio AS INTEGER) AS anio, u.beneficiarios, u.contributiva, u.asistencial, u.tasa_cobertura_pct,
    u.gasto_meur_real, u.gasto_eur_hab_real, u.anio_base,
    CAST(m.anio AS INTEGER) AS anio_max, m.beneficiarios AS beneficiarios_max,
    (SELECT CAST(anio AS INTEGER) FROM ${paro_es} WHERE es_parcial) AS anio_parcial,
    (SELECT meses FROM ${paro_es} WHERE es_parcial) AS meses_parcial,
    (SELECT tasa_cobertura_pct FROM ${paro_es} WHERE es_parcial) AS cobertura_parcial,
    (SELECT CAST(anio AS INTEGER) FROM ${paro_completos} ORDER BY tasa_cobertura_pct LIMIT 1) AS anio_cobertura_min,
    (SELECT min(tasa_cobertura_pct) FROM ${paro_completos}) AS cobertura_min
FROM (SELECT * FROM ${paro_completos} ORDER BY anio DESC LIMIT 1) u,
     (SELECT * FROM ${paro_completos} ORDER BY beneficiarios DESC LIMIT 1) m
```

# 🤝 Protección social: ayudas y prestaciones

Qué ayudas cobran los hogares cuando les falta renta (el Ingreso Mínimo Vital, las rentas mínimas de las comunidades, las prestaciones por desempleo y las pensiones no contributivas), cuánto gasta España en protección social frente a Europa y cuánta pobreza quitan esas transferencias. Las pensiones contributivas tienen su propia página: [Pensiones](/cuentas-publicas/pensiones).

<Grid cols=4>
    <KpiCard
        title="Gasto en protección social"
        value={gasto_hitos[0]?.es_pib}
        formattedValue="{formatNumber(gasto_hitos[0]?.es_pib, 1)} % del PIB"
        period="{gasto_hitos[0]?.anio} · UE-27: {formatNumber(gasto_hitos[0]?.ue_pib, 1)} % · {formatNumber(gasto_hitos[0]?.es_eur_real, 0)} € por habitante (euros de {gasto_hitos[0]?.anio_base})"
        source="Eurostat – ESSPROS"
        sparklineData={gasto_es.map(d => ({...d, y: d.gasto_pib_pct}))}
    />
    <KpiCard
        title="Beneficiarios del Ingreso Mínimo Vital"
        value={imv_hitos[0]?.beneficiarios_por_1000_hab}
        formattedValue="{formatNumber(imv_hitos[0]?.beneficiarios_por_1000_hab, 1)} por 1.000 hab."
        period="nómina de {imv_hitos[0]?.mes_texto} · {formatNumber(imv_hitos[0]?.beneficiarios, 0)} personas en {formatNumber(imv_hitos[0]?.hogares, 0)} hogares"
        change={imv_hitos[0]?.var_beneficiarios_pct}
        changeUnit="%"
        changePeriod="vs {imv_hitos[0]?.mes_ini}"
        direction="neutral"
        source="Seguridad Social"
        sparklineData={imv_es.map(d => ({...d, y: d.beneficiarios_por_1000_hab}))}
    />
    <KpiCard
        title="Cobertura de las prestaciones por desempleo"
        value={paro_hitos[0]?.cobertura_parcial}
        formattedValue="{formatNumber(paro_hitos[0]?.cobertura_parcial, 1)} %"
        period="media de los {paro_hitos[0]?.meses_parcial} primeros meses de {paro_hitos[0]?.anio_parcial} · {paro_hitos[0]?.anio}: {formatNumber(paro_hitos[0]?.tasa_cobertura_pct, 1)} % y {formatNumber(paro_hitos[0]?.beneficiarios, 0)} beneficiarios"
        source="Ministerio de Trabajo – PRD"
        sparklineData={paro_completos.map(d => ({...d, y: d.tasa_cobertura_pct}))}
    />
    <KpiCard
        title="Pobreza que quitan las ayudas (sin pensiones)"
        value={pobreza_hitos[0]?.es_red_otras_pct}
        formattedValue="{formatNumber(pobreza_hitos[0]?.es_red_otras_pct, 0)} %"
        period="del riesgo de pobreza previo (renta de {pobreza_hitos[0]?.anio_renta}) · UE-27: {formatNumber(pobreza_hitos[0]?.ue_red_otras_pct, 0)} %"
        direction="positive-up"
        source="Eurostat – EU-SILC"
        sparklineData={pobreza_es.map(d => ({...d, y: d.reduccion_otras_pct}))}
    />
</Grid>

<p class="text-xs text-gray-500">Todas las cifras en euros que se comparan entre años están descontadas de la inflación (IPC del INE para España, IPCA de Eurostat para cada país) y las que se comparan entre territorios van por habitante. Para comparar países se usa el estándar de poder de compra (PPS) de Eurostat, que descuenta las diferencias de precios.</p>

## ¿Cuánto gasta España en protección social, y en qué?

```sql gasto_paises_serie
SELECT anio, pais, gasto_pib_pct
FROM mother.proteccion_gasto_funcion
WHERE funcion = 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND gasto_pib_pct IS NOT NULL
ORDER BY anio, pais
```

```sql gasto_funciones
SELECT funcion_nombre, orden, pais, gasto_pps_hab, gasto_pib_pct
FROM mother.proteccion_gasto_funcion
WHERE funcion <> 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT anio FROM ${gasto_hitos})
ORDER BY orden, pais
```

```sql gasto_diferencias
SELECT
    max(CASE WHEN cod_pais = 'ES' THEN gasto_pps_hab END) / max(CASE WHEN cod_pais = 'EU27_2020' THEN gasto_pps_hab END) * 100 AS ratio,
    funcion_nombre
FROM mother.proteccion_gasto_funcion
WHERE funcion IN ('FAM', 'UNE', 'HOU', 'EXCL') AND cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT anio FROM ${gasto_hitos})
GROUP BY funcion_nombre
ORDER BY funcion_nombre
```

```sql gasto_ranking
SELECT pais, gasto_pps_hab,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_gasto_funcion
WHERE funcion = 'TOTAL' AND (es_miembro_ue OR es_ue) AND anio = (SELECT anio FROM ${gasto_hitos}) AND gasto_pps_hab IS NOT NULL
ORDER BY gasto_pps_hab DESC
```

En {gasto_hitos[0]?.anio}, España dedicó a prestaciones de protección social el {formatNumber(gasto_hitos[0]?.es_pib, 1)} % de su PIB, frente al {formatNumber(gasto_hitos[0]?.ue_pib, 1)} % de la media de la UE-27. Por habitante y descontando las diferencias de precios, el gasto español equivale al {formatNumber(gasto_hitos[0]?.es_sobre_ue_pct, 0)} % del europeo. La mayor parte se va en pensiones (vejez y supervivencia) y en sanidad; el gasto en familia e hijos y en vivienda es donde más se separa España de la media.

<LineChart
    data={gasto_paises_serie}
    x=anio
    y=gasto_pib_pct
    series=pais
    xFmt="0"
    yFmt='0.0"%"'
    yMin=15
    colorPalette={['#64748b', '#b91c1c', '#0f766e', '#7c3aed', '#f59e0b', '#1d4ed8']}
    title="Gasto en prestaciones de protección social, % del PIB"
/>

<BarChart
    data={gasto_funciones}
    x=funcion_nombre
    y=gasto_pps_hab
    series=pais
    type=grouped
    sort=false
    swapXY=true
    yFmt='#,##0" PPS"'
    colorPalette={['#b91c1c', '#94a3b8']}
    height={420}
    title="Gasto por habitante y función en {gasto_hitos[0]?.anio}, en estándar de poder de compra (PPS)"
/>

<DataTable data={gasto_diferencias} rows=all>
    <Column id=funcion_nombre title="Función" />
    <Column id=ratio title="Gasto por habitante de España, % de la media UE-27" fmt='0"%"' contentType=bar barColor="#fecaca" />
</DataTable>

<BarChart
    data={gasto_ranking}
    x=pais
    y=gasto_pps_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
    height={560}
    title="Gasto en protección social por habitante en la UE ({gasto_hitos[0]?.anio}, PPS)"
/>

<p class="text-xs text-gray-500">Eurostat, Sistema Europeo de Estadísticas Integradas de Protección Social (ESSPROS). Incluye todas las prestaciones, en dinero y en especie, de todos los regímenes (Seguridad Social, administraciones, mutuas y planes de empresa obligatorios). Enfermedad incluye la asistencia sanitaria pública. El último año puede ser provisional.</p>

## ¿Cuánta pobreza quitan las transferencias sociales?

```sql pobreza_grafico
SELECT anio, 'Sin ninguna transferencia (ni pensiones)' AS medida, tasa_antes_todas_pct AS pct FROM ${pobreza_es}
UNION ALL
SELECT anio, 'Con las pensiones, sin las demás ayudas', tasa_antes_otras_pct FROM ${pobreza_es}
UNION ALL
SELECT anio, 'Con todas las transferencias', tasa_despues_pct FROM ${pobreza_es}
ORDER BY anio, medida
```

```sql pobreza_edades
SELECT edad, orden, pais, reduccion_otras_pct
FROM mother.proteccion_pobreza_transferencias
WHERE cod_pais IN ('ES', 'EU27_2020') AND edad <> 'Total' AND anio = (SELECT anio FROM ${pobreza_hitos})
ORDER BY orden, pais
```

```sql pobreza_paises
SELECT pais, reduccion_otras_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_pobreza_transferencias
WHERE edad = 'Total' AND (es_miembro_ue OR es_ue) AND anio = (SELECT anio FROM ${pobreza_hitos}) AND reduccion_otras_pct IS NOT NULL
ORDER BY reduccion_otras_pct DESC
```

Sin ninguna transferencia social, el {formatNumber(pobreza_hitos[0]?.es_antes_todas, 1)} % de la población de España habría estado en riesgo de pobreza con la renta de {pobreza_hitos[0]?.anio_renta}. Las pensiones de jubilación y supervivencia bajan esa tasa {formatNumber(pobreza_hitos[0]?.es_red_pensiones, 1)} puntos, hasta el {formatNumber(pobreza_hitos[0]?.es_antes_otras, 1)} %. El resto de ayudas (desempleo, familia, discapacidad, Ingreso Mínimo Vital, rentas mínimas, vivienda...) la bajan otros {formatNumber(pobreza_hitos[0]?.es_red_otras, 1)} puntos, hasta el {formatNumber(pobreza_hitos[0]?.es_despues, 1)} %: eliminan el {formatNumber(pobreza_hitos[0]?.es_red_otras_pct, 0)} % de la pobreza que quedaba, frente al {formatNumber(pobreza_hitos[0]?.ue_red_otras_pct, 0)} % en la media de la UE-27.

<LineChart
    data={pobreza_grafico}
    x=anio
    y=pct
    series=medida
    xFmt="0"
    yFmt='0.0"%"'
    colorPalette={['#64748b', '#f59e0b', '#b91c1c']}
    title="España: riesgo de pobreza antes y después de las transferencias, % de la población (año de la encuesta)"
/>

<Grid cols=2>
    <BarChart
        data={pobreza_edades}
        x=edad
        y=reduccion_otras_pct
        series=pais
        type=grouped
        sort=false
        yFmt='0"%"'
        colorPalette={['#b91c1c', '#94a3b8']}
        title="% de la pobreza que quitan las ayudas distintas de las pensiones, por edad ({pobreza_hitos[0]?.anio})"
    />
    <BarChart
        data={pobreza_paises}
        x=pais
        y=reduccion_otras_pct
        series=grupo
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="% de la pobreza que quitan las ayudas distintas de las pensiones ({pobreza_hitos[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Riesgo de pobreza: renta por unidad de consumo por debajo del 60 % de la mediana de cada país. La encuesta de un año (EU-SILC, en España la Encuesta de Condiciones de Vida del INE) mide la renta del año anterior. Las tasas «antes de transferencias» son un cálculo contable: restan las prestaciones de la renta sin suponer cambios de conducta, así que miden el peso de las ayudas, no lo que pasaría si no existieran.</p>

## ¿Cuánta pobreza quita cada punto de PIB? (elaboración propia)

```sql eficacia
SELECT pais, cod_pais, pp_por_punto_pib, reduccion_otras_pp, gasto_otras_pib_pct, puesto_ue, CAST(anio AS INTEGER) AS anio,
    CAST(anio_renta AS INTEGER) AS anio_renta,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_eficacia
WHERE (es_miembro_ue OR es_ue) AND anio = (SELECT max(anio) FROM mother.proteccion_eficacia WHERE cod_pais = 'ES')
ORDER BY pp_por_punto_pib DESC
```

```sql eficacia_hitos
SELECT
    max(CASE WHEN cod_pais = 'ES' THEN pp_por_punto_pib END) AS es, max(CASE WHEN cod_pais = 'EU27_2020' THEN pp_por_punto_pib END) AS ue,
    max(CASE WHEN cod_pais = 'ES' THEN puesto_ue END) AS puesto, count(*) FILTER (WHERE puesto_ue IS NOT NULL) AS n,
    max(CASE WHEN cod_pais = 'ES' THEN gasto_otras_pib_pct END) AS es_gasto, max(CASE WHEN cod_pais = 'EU27_2020' THEN gasto_otras_pib_pct END) AS ue_gasto,
    max(CASE WHEN cod_pais = 'ES' THEN reduccion_otras_pp END) AS es_red, max(CASE WHEN cod_pais = 'EU27_2020' THEN reduccion_otras_pp END) AS ue_red,
    max(anio) AS anio, max(anio_renta) AS anio_renta
FROM ${eficacia}
```

```sql eficacia_serie
SELECT anio, pais, pp_por_punto_pib
FROM mother.proteccion_eficacia
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

Para comparar países que gastan cantidades distintas, dividimos los puntos de pobreza que quitan las ayudas distintas de las pensiones entre lo que cuestan esas ayudas en dinero, en % del PIB. Con la renta de {eficacia_hitos[0]?.anio_renta}, España redujo {formatNumber(eficacia_hitos[0]?.es, 2)} puntos de pobreza por cada punto de PIB gastado ({formatNumber(eficacia_hitos[0]?.es_red, 1)} puntos con un gasto del {formatNumber(eficacia_hitos[0]?.es_gasto, 1)} % del PIB), frente a {formatNumber(eficacia_hitos[0]?.ue, 2)} en la media de la UE-27 ({formatNumber(eficacia_hitos[0]?.ue_red, 1)} puntos con el {formatNumber(eficacia_hitos[0]?.ue_gasto, 1)} %). Es el puesto {eficacia_hitos[0]?.puesto} de {eficacia_hitos[0]?.n} países de la UE.

<Grid cols=2>
    <BarChart
        data={eficacia}
        x=pais
        y=pp_por_punto_pib
        series=grupo
        swapXY=true
        sort=false
        yFmt="0.00"
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="Puntos de pobreza reducidos por cada punto de PIB en ayudas (encuesta {eficacia_hitos[0]?.anio})"
    />
    <LineChart
        data={eficacia_serie}
        x=anio
        y=pp_por_punto_pib
        series=pais
        xFmt="0"
        yFmt="0.00"
        colorPalette={['#64748b', '#b91c1c', '#0f766e', '#7c3aed', '#f59e0b', '#1d4ed8']}
        title="Puntos de pobreza reducidos por punto de PIB, serie"
    />
</Grid>

<p class="text-xs text-gray-500">Elaboración propia a partir de Eurostat (ilc_li10, ilc_li02 y ESSPROS). Gasto: prestaciones en dinero de enfermedad, discapacidad, familia e hijos, desempleo y exclusión social, más las ayudas a la vivienda, del año de la renta. Un valor alto puede deberse a ayudas bien dirigidas a los hogares pobres o a que muchos hogares están justo por debajo del umbral. Método y limitaciones en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/proteccion.md">docs/elaboracion-propia/proteccion.md</a>.</p>

## Ayudas condicionadas a la renta

```sql condicionadas_paises
SELECT pais, condicionadas_cuota_pct AS cuota,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_condicionadas
WHERE funcion = 'TOTAL' AND (es_miembro_ue OR es_ue)
    AND anio = (SELECT max(anio) FROM mother.proteccion_condicionadas WHERE funcion = 'TOTAL' AND cod_pais = 'EU27_2020')
ORDER BY condicionadas_cuota_pct DESC
```

```sql condicionadas_funcion
SELECT funcion_nombre, orden, pais, condicionadas_cuota_pct AS cuota, CAST(anio AS INTEGER) AS anio
FROM mother.proteccion_condicionadas
WHERE funcion <> 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020')
    AND anio = (SELECT max(anio) FROM mother.proteccion_condicionadas WHERE funcion = 'TOTAL' AND cod_pais = 'EU27_2020')
ORDER BY orden, pais
```

```sql condicionadas_hitos
SELECT CAST(anio AS INTEGER) AS anio,
    max(CASE WHEN cod_pais = 'ES' THEN condicionadas_cuota_pct END) AS es_cuota,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN condicionadas_cuota_pct END) AS ue_cuota,
    max(CASE WHEN cod_pais = 'ES' THEN condicionadas_pib_pct END) AS es_pib,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN condicionadas_pib_pct END) AS ue_pib
FROM mother.proteccion_condicionadas
WHERE funcion = 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020')
    AND anio = (SELECT max(anio) FROM mother.proteccion_condicionadas WHERE funcion = 'TOTAL' AND cod_pais = 'EU27_2020')
GROUP BY anio
```

La mayoría de la protección social en Europa no depende de la renta de quien la recibe: se cobra por haber cotizado (pensiones, desempleo contributivo) o por pertenecer a un grupo (sanidad, prestaciones por hijo universales). En {condicionadas_hitos[0]?.anio}, el {formatNumber(condicionadas_hitos[0]?.es_cuota, 1)} % del gasto social de España estaba condicionado a no superar un nivel de renta ({formatNumber(condicionadas_hitos[0]?.es_pib, 1)} % del PIB), frente al {formatNumber(condicionadas_hitos[0]?.ue_cuota, 1)} % en la UE-27.

<Grid cols=2>
    <BarChart
        data={condicionadas_funcion}
        x=funcion_nombre
        y=cuota
        series=pais
        type=grouped
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#b91c1c', '#94a3b8']}
        height={420}
        title="% del gasto de cada función condicionado a la renta ({condicionadas_hitos[0]?.anio})"
    />
    <BarChart
        data={condicionadas_paises}
        x=pais
        y=cuota
        series=grupo
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="% del gasto social condicionado a la renta ({condicionadas_hitos[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, ESSPROS por función y condición de recursos («means-tested»). El total es la suma de las ocho funciones, porque Eurostat ya no publica el agregado.</p>

## Ingreso Mínimo Vital

```sql imv_grafico
SELECT fecha, 'Beneficiarios' AS medida, beneficiarios AS personas FROM ${imv_es}
UNION ALL
SELECT fecha, 'De ellos, menores de 18 años', beneficiarios_menores FROM ${imv_es}
UNION ALL
SELECT fecha, 'Hogares', hogares FROM ${imv_es}
ORDER BY fecha, medida
```

```sql imv_provincias
SELECT i.cod AS cod_prov, i.nombre AS provincia, t.ruta, i.beneficiarios_por_1000_hab, i.beneficiarios, i.hogares,
    i.cuantia_media_hogar_eur
FROM mother.proteccion_imv_mensual i
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = i.cod
WHERE i.nivel = 'provincia' AND i.fecha = (SELECT max(fecha) FROM mother.proteccion_imv_mensual)
ORDER BY i.beneficiarios_por_1000_hab DESC
```

```sql imv_ccaa
SELECT i.nombre AS comunidad, t.ruta, i.beneficiarios_por_1000_hab, i.beneficiarios, i.hogares, i.hogares_capi,
    i.cuantia_media_hogar_eur, i.titulares_mujeres_pct
FROM mother.proteccion_imv_mensual i
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = i.cod
WHERE i.nivel = 'ccaa' AND i.fecha = (SELECT max(fecha) FROM mother.proteccion_imv_mensual)
ORDER BY i.beneficiarios_por_1000_hab DESC
```

```sql imv_extremos
SELECT arg_max(provincia, beneficiarios_por_1000_hab) AS prov_max, max(beneficiarios_por_1000_hab) AS max_tasa,
    arg_min(provincia, beneficiarios_por_1000_hab) AS prov_min, min(beneficiarios_por_1000_hab) AS min_tasa
FROM ${imv_provincias}
```

El Ingreso Mínimo Vital (IMV) es la prestación estatal para hogares sin ingresos suficientes, en vigor desde junio de 2020. En la nómina de {imv_hitos[0]?.mes_texto} lo cobraban {formatNumber(imv_hitos[0]?.hogares, 0)} hogares en los que viven {formatNumber(imv_hitos[0]?.beneficiarios, 0)} personas, {formatNumber(imv_hitos[0]?.beneficiarios_por_1000_hab, 1)} de cada 1.000 habitantes. El {formatNumber(imv_hitos[0]?.menores_pct, 0)} % de los beneficiarios son menores y {formatNumber(imv_hitos[0]?.hogares_capi, 0)} hogares cobran el complemento de ayuda para la infancia. La cuantía media fue de {formatNumber(imv_hitos[0]?.cuantia_media_hogar_eur, 0)} € al mes por hogar y el {formatNumber(imv_hitos[0]?.titulares_mujeres_pct, 0)} % de los titulares son mujeres.

<LineChart
    data={imv_grafico}
    x=fecha
    y=personas
    series=medida
    yFmt='#,##0'
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Ingreso Mínimo Vital: hogares y beneficiarios en nómina cada mes"
/>

La proporción de habitantes que cobran el IMV va de {formatNumber(imv_extremos[0]?.min_tasa, 1)} por 1.000 en {imv_extremos[0]?.prov_min} a {formatNumber(imv_extremos[0]?.max_tasa, 1)} en {imv_extremos[0]?.prov_max}.

<MapaEspana
    data={imv_provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="beneficiarios_por_1000_hab"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fef2f2', '#f87171', '#991b1b']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Seguridad Social"
    title="Beneficiarios del IMV por 1.000 habitantes ({imv_hitos[0]?.mes_texto})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_1000_hab', title: 'Por 1.000 habitantes', fmt: '0.0'},
        {id: 'beneficiarios', title: 'Beneficiarios', fmt: 'num0'},
        {id: 'hogares', title: 'Hogares', fmt: 'num0'},
        {id: 'cuantia_media_hogar_eur', title: 'Cuantía media por hogar', fmt: '#,##0" €"'}
    ]}
/>

<DataTable data={imv_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidad" />
    <Column id=beneficiarios_por_1000_hab title="Beneficiarios por 1.000 hab." fmt='0.0' contentType=bar barColor="#fecaca" />
    <Column id=beneficiarios title="Beneficiarios" fmt=num0 />
    <Column id=hogares title="Hogares" fmt=num0 />
    <Column id=hogares_capi title="Hogares con complemento de infancia" fmt=num0 />
    <Column id=cuantia_media_hogar_eur title="Cuantía media por hogar (€/mes)" fmt='#,##0' />
    <Column id=titulares_mujeres_pct title="Titulares mujeres" fmt='0"%"' />
</DataTable>

<p class="text-xs text-gray-500">Seguridad Social, estadística del IMV (nómina mensual por comunidad y provincia). La web de la Seguridad Social publica los libros desde enero de 2024 (falta julio de 2024). País Vasco y Navarra gestionan el IMV desde 2022: sus datos los facilitan sus servicios de garantía de ingresos. La cuantía media no incluye atrasos; está en euros de cada mes.</p>

### ¿A cuántas personas con renta baja llega el IMV? (elaboración propia)

```sql cobertura
SELECT c.cod AS cod_prov, c.nombre AS provincia, t.ruta, c.cobertura_40_pct, c.cobertura_60_pct, c.bajo_40_pct,
    c.personas_bajo_40, c.beneficiarios_imv, CAST(c.anio AS INTEGER) AS anio, c.meses_imv
FROM mother.proteccion_imv_cobertura c
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = c.cod
WHERE c.nivel = 'provincia' AND c.anio = (SELECT max(anio) FROM mother.proteccion_imv_cobertura)
ORDER BY c.cobertura_40_pct DESC
```

```sql cobertura_hitos
SELECT CAST(anio AS INTEGER) AS anio, cobertura_40_pct, cobertura_60_pct, bajo_40_pct, personas_bajo_40, beneficiarios_imv, meses_imv,
    (SELECT arg_max(provincia, cobertura_40_pct) FROM ${cobertura}) AS prov_max,
    (SELECT max(cobertura_40_pct) FROM ${cobertura}) AS max_cob,
    (SELECT arg_min(provincia, cobertura_40_pct) FROM ${cobertura}) AS prov_min,
    (SELECT min(cobertura_40_pct) FROM ${cobertura}) AS min_cob
FROM mother.proteccion_imv_cobertura
WHERE nivel = 'pais' AND anio = (SELECT max(anio) FROM mother.proteccion_imv_cobertura)
```

El Atlas de Distribución de Renta del INE, hecho con datos de Hacienda, estima qué parte de la población de cada provincia tiene ingresos por unidad de consumo por debajo del 40 % de la mediana española, un umbral de pobreza severa. En {cobertura_hitos[0]?.anio} eran el {formatNumber(cobertura_hitos[0]?.bajo_40_pct, 1)} % de la población, unos {formatNumber(cobertura_hitos[0]?.personas_bajo_40, 0)} habitantes. Ese año el IMV llegó de media a {formatNumber(cobertura_hitos[0]?.beneficiarios_imv, 0)} personas: {formatNumber(cobertura_hitos[0]?.cobertura_40_pct, 0)} por cada 100 personas bajo ese umbral (y {formatNumber(cobertura_hitos[0]?.cobertura_60_pct, 0)} por cada 100 bajo el 60 %). Por provincias, la proporción va de {formatNumber(cobertura_hitos[0]?.min_cob, 0)} en {cobertura_hitos[0]?.prov_min} a {formatNumber(cobertura_hitos[0]?.max_cob, 0)} en {cobertura_hitos[0]?.prov_max}.

<MapaEspana
    data={cobertura}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="cobertura_40_pct"
    valueFmt='0'
    link="ruta"
    colorPalette={['#fff7ed', '#fb923c', '#9a3412']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Seguridad Social e INE"
    title="Beneficiarios del IMV por cada 100 personas bajo el 40 % de la mediana ({cobertura_hitos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'cobertura_40_pct', title: 'IMV por 100 personas bajo el 40 %', fmt: '0'},
        {id: 'bajo_40_pct', title: '% de población bajo el 40 %', fmt: '0.0"%"'},
        {id: 'beneficiarios_imv', title: 'Beneficiarios del IMV (media)', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Elaboración propia a partir de Seguridad Social (IMV, media de los {cobertura_hitos[0]?.meses_imv} meses publicados del año) e INE (Atlas de Distribución de Renta de los Hogares, tabla 53694, y padrón). No es una tasa de cobertura en sentido estricto: el IMV mide la renta y el patrimonio de otra forma, incluye a personas que pasan del umbral con la propia ayuda y el Atlas no recoge las rentas exentas. Sirve para comparar provincias entre sí. Método en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/proteccion.md">docs/elaboracion-propia/proteccion.md</a>.</p>

## Rentas mínimas de las comunidades autónomas

```sql rmi_es
SELECT anio, titulares, perceptores, gasto_eur_real / 1e6 AS gasto_meur_real, gasto_eur_hab_real, perceptores_por_1000_hab,
    cuantia_basica_eur_real, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.proteccion_rentas_minimas
WHERE nivel = 'pais'
ORDER BY anio
```

```sql rmi_hitos
SELECT CAST(u.anio AS INTEGER) AS anio, u.perceptores, u.titulares, u.gasto_meur_real, u.perceptores_por_1000_hab, u.anio_base,
    CAST(m.anio AS INTEGER) AS anio_max, m.perceptores AS perceptores_max, m.gasto_meur_real AS gasto_max
FROM (SELECT * FROM ${rmi_es} ORDER BY anio DESC LIMIT 1) u,
     (SELECT * FROM ${rmi_es} ORDER BY gasto_meur_real DESC LIMIT 1) m
```

```sql rmi_ccaa
SELECT r.nombre AS comunidad, t.ruta, r.gasto_eur_hab_real, r.perceptores_por_1000_hab, r.perceptores, r.titulares,
    r.cuantia_basica_eur, i.beneficiarios_por_1000_hab AS imv_por_1000_hab, CAST(r.anio AS INTEGER) AS anio
FROM mother.proteccion_rentas_minimas r
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = r.cod
LEFT JOIN (
    SELECT cod, anio, avg(beneficiarios_por_1000_hab) AS beneficiarios_por_1000_hab
    FROM mother.proteccion_imv_mensual WHERE nivel = 'ccaa' GROUP BY cod, anio
) i ON i.cod = r.cod AND i.anio = r.anio
WHERE r.nivel = 'ccaa' AND r.anio = (SELECT max(anio) FROM mother.proteccion_rentas_minimas WHERE nivel = 'ccaa')
ORDER BY r.gasto_eur_hab_real DESC
```

```sql rmi_ccaa_grafico
SELECT comunidad, 'Renta mínima autonómica (perceptores)' AS prestacion, perceptores_por_1000_hab AS por_1000 FROM ${rmi_ccaa}
UNION ALL
SELECT comunidad, 'Ingreso Mínimo Vital (beneficiarios, media del año)', imv_por_1000_hab FROM ${rmi_ccaa}
ORDER BY comunidad, prestacion
```

Antes del IMV, cada comunidad tenía su propia renta mínima de inserción, y la mantienen como complemento o como prestación propia. En {rmi_hitos[0]?.anio} las rentas mínimas autonómicas atendieron a {formatNumber(rmi_hitos[0]?.perceptores, 0)} personas ({formatNumber(rmi_hitos[0]?.titulares, 0)} titulares) con un gasto de {formatNumber(rmi_hitos[0]?.gasto_meur_real, 0)} millones de euros de {rmi_hitos[0]?.anio_base}. El máximo de gasto fue en {rmi_hitos[0]?.anio_max}: {formatNumber(rmi_hitos[0]?.gasto_max, 0)} millones en euros de hoy. Las diferencias entre comunidades son muy grandes.

<Grid cols=2>
    <BarChart
        data={rmi_es}
        x=anio
        y=gasto_meur_real
        xFmt="0"
        yFmt='#,##0'
        fillColor="#0f766e"
        title="Gasto en rentas mínimas autonómicas, millones de euros de {rmi_hitos[0]?.anio_base}"
    />
    <LineChart
        data={rmi_es}
        x=anio
        y=perceptores_por_1000_hab
        xFmt="0"
        yFmt="0.0"
        lineColor="#0f766e"
        title="Perceptores de rentas mínimas por 1.000 habitantes"
    />
</Grid>

<BarChart
    data={rmi_ccaa_grafico}
    x=comunidad
    y=por_1000
    series=prestacion
    type=grouped
    swapXY=true
    yFmt='0.0'
    colorPalette={['#0f766e', '#b91c1c']}
    height={560}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Personas por 1.000 habitantes con renta mínima autonómica y con IMV ({rmi_ccaa[0]?.anio})"
/>

<DataTable data={rmi_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidad" />
    <Column id=gasto_eur_hab_real title="Gasto por habitante (€)" fmt='#,##0.0' contentType=bar barColor="#99f6e4" />
    <Column id=perceptores_por_1000_hab title="Perceptores por 1.000 hab." fmt='0.0' />
    <Column id=perceptores title="Perceptores" fmt=num0 />
    <Column id=titulares title="Titulares" fmt=num0 />
    <Column id=cuantia_basica_eur title="Cuantía básica (€/mes)" fmt='#,##0' />
    <Column id=imv_por_1000_hab title="IMV por 1.000 hab." fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Ministerio de Derechos Sociales, Informe de Rentas Mínimas de Inserción. Las personas son las atendidas a lo largo del año, no a una fecha, así que no se pueden sumar sin más a las del IMV (que son las de cada nómina mensual). Algunas comunidades no informan de los miembros dependientes del hogar. Cuantía básica: lo que cobra al mes una persona sola, en euros del año.</p>

## Prestaciones por desempleo

```sql paro_tipos
SELECT anio_etiqueta, anio, 'Contributiva' AS tipo, contributiva AS beneficiarios FROM ${paro_es}
UNION ALL
SELECT anio_etiqueta, anio, 'Subsidio (asistencial)', asistencial FROM ${paro_es}
UNION ALL
SELECT anio_etiqueta, anio, 'Renta activa de inserción', rai FROM ${paro_es}
UNION ALL
SELECT anio_etiqueta, anio, 'Programa de activación', pae FROM ${paro_es}
ORDER BY anio, tipo
```

```sql paro_gasto
SELECT anio, gasto_meur_real, gasto_eur_hab_real FROM ${paro_completos} WHERE gasto_meur_real IS NOT NULL ORDER BY anio
```

En {paro_hitos[0]?.anio} cobraron una prestación por desempleo {formatNumber(paro_hitos[0]?.beneficiarios, 0)} personas de media ({formatNumber(paro_hitos[0]?.contributiva, 0)} la contributiva y {formatNumber(paro_hitos[0]?.asistencial, 0)} un subsidio), lejos del máximo de {formatNumber(paro_hitos[0]?.beneficiarios_max, 0)} en {paro_hitos[0]?.anio_max}. La tasa de cobertura oficial, que compara los beneficiarios con los parados registrados que han trabajado antes, fue del {formatNumber(paro_hitos[0]?.tasa_cobertura_pct, 1)} % (mínimo de la serie: {formatNumber(paro_hitos[0]?.cobertura_min, 1)} % en {paro_hitos[0]?.anio_cobertura_min}). El gasto fue de {formatNumber(paro_hitos[0]?.gasto_meur_real, 0)} millones de euros de {paro_hitos[0]?.anio_base}, {formatNumber(paro_hitos[0]?.gasto_eur_hab_real, 0)} € por habitante.

<BarChart
    data={paro_tipos}
    x=anio_etiqueta
    y=beneficiarios
    series=tipo
    type=stacked
    sort=false
    yFmt='#,##0'
    colorPalette={['#1d4ed8', '#f59e0b', '#7c3aed', '#94a3b8']}
    title="Beneficiarios de prestaciones por desempleo, media anual"
/>

<Grid cols=2>
    <LineChart
        data={paro_completos}
        x=anio
        y=tasa_cobertura_pct
        xFmt="0"
        yFmt='0.0"%"'
        lineColor="#1d4ed8"
        title="Tasa de cobertura oficial de las prestaciones por desempleo"
    />
    <BarChart
        data={paro_gasto}
        x=anio
        y=gasto_eur_hab_real
        xFmt="0"
        yFmt='#,##0" €"'
        fillColor="#1d4ed8"
        title="Gasto en prestaciones por desempleo por habitante, euros de {paro_hitos[0]?.anio_base}"
    />
</Grid>

```sql paro_provincias
SELECT d.cod AS cod_prov, d.nombre AS provincia, t.ruta, d.beneficiarios_por_100_parados, d.beneficiarios_por_1000_hab,
    d.beneficiarios, d.asistencial_pct, d.paro_registrado, d.mes AS mes_num, CAST(d.anio AS INTEGER) AS anio_num,
    CASE d.mes WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(CAST(d.anio AS INTEGER) AS VARCHAR) AS mes_texto
FROM mother.proteccion_desempleo_territorio d
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = d.cod
WHERE d.nivel = 'provincia' AND d.beneficiarios_por_100_parados IS NOT NULL
    AND d.fecha = (SELECT max(fecha) FROM mother.proteccion_desempleo_territorio WHERE beneficiarios_por_100_parados IS NOT NULL)
ORDER BY d.beneficiarios_por_100_parados DESC
```

```sql paro_prov_extremos
SELECT arg_max(provincia, beneficiarios_por_100_parados) AS prov_max, max(beneficiarios_por_100_parados) AS max_v,
    arg_min(provincia, beneficiarios_por_100_parados) AS prov_min, min(beneficiarios_por_100_parados) AS min_v,
    max(mes_texto) AS mes_texto, max(mes_num) AS mes_num, max(anio_num) AS anio_num
FROM ${paro_provincias}
```

Por provincias, en {paro_prov_extremos[0]?.mes_texto} había entre {formatNumber(paro_prov_extremos[0]?.min_v, 0)} beneficiarios por cada 100 parados registrados en {paro_prov_extremos[0]?.prov_min} y {formatNumber(paro_prov_extremos[0]?.max_v, 0)} en {paro_prov_extremos[0]?.prov_max}. Las cifras más altas salen en las provincias turísticas, porque los fijos discontinuos cobran la prestación en temporada baja sin contar como parados registrados, y en las del subsidio y la renta agraria de los eventuales del campo (Andalucía y Extremadura).

<MapaEspana
    data={paro_provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="beneficiarios_por_100_parados"
    valueFmt='0'
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Trabajo y SEPE"
    title="Beneficiarios de prestaciones por desempleo por cada 100 parados registrados ({paro_prov_extremos[0]?.mes_texto})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_100_parados', title: 'Por 100 parados registrados', fmt: '0'},
        {id: 'beneficiarios_por_1000_hab', title: 'Por 1.000 habitantes', fmt: '0.0'},
        {id: 'asistencial_pct', title: '% con subsidio', fmt: '0"%"'},
        {id: 'beneficiarios', title: 'Beneficiarios', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Ministerio de Trabajo, Estadística de Prestaciones por Desempleo (datos del SEPE). El gasto incluye las cotizaciones a la Seguridad Social que paga el SEPE. Desde noviembre de 2024 los datos de subsidios son provisionales por la reforma del nivel asistencial (Real Decreto-ley 2/2024); la renta activa de inserción se va extinguiendo al integrarse en el subsidio. El mapa es elaboración propia (beneficiarios entre parados registrados del mismo mes) y no equivale a la tasa de cobertura oficial, que solo se publica para España.</p>

## Pensiones no contributivas

```sql pnc_es
SELECT anio, beneficiarios, beneficiarios_invalidez, beneficiarios_jubilacion, pension_media_eur_real, pension_media_eur,
    beneficiarios_por_1000_hab, mujeres_pct, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.proteccion_pnc
WHERE nivel = 'pais'
ORDER BY anio
```

```sql pnc_hitos
SELECT CAST(u.anio AS INTEGER) AS anio, u.beneficiarios, u.beneficiarios_invalidez, u.beneficiarios_jubilacion,
    u.pension_media_eur, u.pension_media_eur_real, u.beneficiarios_por_1000_hab, u.mujeres_pct, u.anio_base,
    CAST(p.anio AS INTEGER) AS anio_ini, 100 * (u.pension_media_eur_real / p.pension_media_eur_real - 1) AS var_real_pct
FROM (SELECT * FROM ${pnc_es} ORDER BY anio DESC LIMIT 1) u,
     (SELECT * FROM ${pnc_es} ORDER BY anio LIMIT 1) p
```

```sql pnc_tipos
SELECT anio, 'Jubilación' AS clase, beneficiarios_jubilacion AS beneficiarios FROM ${pnc_es}
UNION ALL
SELECT anio, 'Invalidez', beneficiarios_invalidez FROM ${pnc_es}
ORDER BY anio, clase
```

```sql pnc_provincias
SELECT p.cod AS cod_prov, p.nombre AS provincia, t.ruta, p.beneficiarios_por_1000_hab, p.beneficiarios, p.pension_media_eur
FROM mother.proteccion_pnc p
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = p.cod
WHERE p.nivel = 'provincia' AND p.anio = (SELECT max(anio) FROM mother.proteccion_pnc)
ORDER BY p.beneficiarios_por_1000_hab DESC
```

Las pensiones no contributivas son para mayores de 65 años o personas con una discapacidad del 65 % o más que no han cotizado lo suficiente y no tienen ingresos. En {pnc_hitos[0]?.anio} las cobraban {formatNumber(pnc_hitos[0]?.beneficiarios, 0)} personas de media ({formatNumber(pnc_hitos[0]?.beneficiarios_por_1000_hab, 1)} por 1.000 habitantes), el {formatNumber(pnc_hitos[0]?.mujeres_pct, 0)} % mujeres. La pensión media fue de {formatNumber(pnc_hitos[0]?.pension_media_eur, 0)} € al mes en catorce pagas; descontada la inflación, un {formatNumber(pnc_hitos[0]?.var_real_pct, 1)} % más que en {pnc_hitos[0]?.anio_ini}.

<Grid cols=2>
    <BarChart
        data={pnc_tipos}
        x=anio
        y=beneficiarios
        series=clase
        type=stacked
        xFmt="0"
        yFmt='#,##0'
        colorPalette={['#7c3aed', '#c4b5fd']}
        title="Beneficiarios de pensiones no contributivas, media anual"
    />
    <LineChart
        data={pnc_es}
        x=anio
        y=pension_media_eur_real
        xFmt="0"
        yFmt='#,##0" €"'
        lineColor="#7c3aed"
        title="Pensión no contributiva media, euros al mes de {pnc_hitos[0]?.anio_base}"
    />
</Grid>

<MapaEspana
    data={pnc_provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="beneficiarios_por_1000_hab"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#f5f3ff', '#a78bfa', '#5b21b6']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Trabajo (IMSERSO)"
    title="Beneficiarios de pensiones no contributivas por 1.000 habitantes ({pnc_hitos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_1000_hab', title: 'Por 1.000 habitantes', fmt: '0.0'},
        {id: 'beneficiarios', title: 'Beneficiarios', fmt: 'num0'},
        {id: 'pension_media_eur', title: 'Pensión media (€/mes)', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Ministerio de Trabajo, Anuario de Estadísticas, capítulo de prestaciones no contributivas (datos del IMSERSO y de las comunidades que las gestionan). Pensión media: importe mensual medio de la nómina entre beneficiarios, sin complementos de alquiler.</p>

---

## Fuentes oficiales

- **[Eurostat – Protección social (ESSPROS)](https://ec.europa.eu/eurostat/web/social-protection)**: gasto por función ([spr_exp_func](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_func/default/table)) y por condición de recursos ([spr_exp_fol](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fol/default/table), [spr_exp_ffa](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_ffa/default/table), [spr_exp_fun](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fun/default/table), [spr_exp_fex](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fex/default/table) y las demás funciones).
- **[Eurostat – EU-SILC](https://ec.europa.eu/eurostat/web/income-and-living-conditions)**: riesgo de pobreza después ([ilc_li02](https://ec.europa.eu/eurostat/databrowser/view/ilc_li02/default/table)) y antes de transferencias ([ilc_li09](https://ec.europa.eu/eurostat/databrowser/view/ilc_li09/default/table), [ilc_li10](https://ec.europa.eu/eurostat/databrowser/view/ilc_li10/default/table)).
- **[Seguridad Social – Estadística del Ingreso Mínimo Vital](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/cbe2fda1-3ac7-4bc8-a5ec-06c178839e11)**: nóminas mensuales por comunidad y provincia.
- **[Ministerio de Trabajo – Estadística de Prestaciones por Desempleo](https://www.mites.gob.es/es/estadisticas/prestaciones_SS_otra_proteccion/PRD/welcome.htm)**: cuadros PRD-E1, PRD-E2 y PRD-7.
- **[Ministerio de Trabajo – Anuario de Estadísticas](https://www.mites.gob.es/es/estadisticas/anuarios/index.htm)**: prestaciones no contributivas (PNC-12 y PNC-15).
- **[Ministerio de Derechos Sociales – Informe de Rentas Mínimas de Inserción](https://www.dsca.gob.es/es/derechos-sociales/servicios-sociales/rentas-minimas)**: cuadros 2.1 y 9.
- **[INE – Atlas de Distribución de Renta de los Hogares](https://www.ine.es/jaxiT3/Tabla.htm?t=53694)**: población bajo umbrales de renta (tabla 53694).
- **SEPE – Paro registrado** (ver [Paro](/economia/paro)), **INE – Padrón** e **IPC** para las tasas por habitante y los euros constantes; **Eurostat – IPCA** para los de otros países.
- Relacionadas: [Renta, pobreza y desigualdad](/sociedad/desigualdad) y [Pensiones](/cuentas-publicas/pensiones).

<LastRefreshed prefix="Datos actualizados" />
