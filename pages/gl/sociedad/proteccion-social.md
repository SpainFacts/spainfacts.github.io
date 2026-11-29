---
title: "Protección social: axudas e prestacións"
description: "Ingreso Mínimo Vital, rendas mínimas autonómicas, prestacións por desemprego e pensións non contributivas en España, por comunidade e provincia; gasto social por función fronte á UE e canta pobreza reducen as transferencias."
i18n_origen: 8e0b7a9a5b8b
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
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

# 🤝 Protección social: axudas e prestacións

Que axudas cobran os fogares cando lles falta renda (o Ingreso Mínimo Vital, as rendas mínimas das comunidades, as prestacións por desemprego e as pensións non contributivas), canto gasta España en protección social fronte a Europa e canta pobreza quitan esas transferencias. As pensións contributivas teñen a súa propia páxina: [Pensións](/gl/cuentas-publicas/pensiones).

<Grid cols=4>
    <KpiCard
        title="Gasto en protección social"
        value={gasto_hitos[0]?.es_pib}
        formattedValue="{formatNumber(gasto_hitos[0]?.es_pib, 1)} % do PIB"
        period="{gasto_hitos[0]?.anio} · UE-27: {formatNumber(gasto_hitos[0]?.ue_pib, 1)} % · {formatNumber(gasto_hitos[0]?.es_eur_real, 0)} € por habitante (euros de {gasto_hitos[0]?.anio_base})"
        source="Eurostat – ESSPROS"
        sparklineData={gasto_es.map(d => ({...d, y: d.gasto_pib_pct}))}
    />
    <KpiCard
        title="Beneficiarios do Ingreso Mínimo Vital"
        value={imv_hitos[0]?.beneficiarios_por_1000_hab}
        formattedValue="{formatNumber(imv_hitos[0]?.beneficiarios_por_1000_hab, 1)} por 1.000 hab."
        period="nómina de {imv_hitos[0]?.mes_num}/{imv_hitos[0]?.anio_num} · {formatNumber(imv_hitos[0]?.beneficiarios, 0)} persoas en {formatNumber(imv_hitos[0]?.hogares, 0)} fogares"
        change={imv_hitos[0]?.var_beneficiarios_pct}
        changeUnit="%"
        changePeriod="vs {imv_hitos[0]?.mes_num_ini}/{imv_hitos[0]?.anio_num_ini}"
        direction="neutral"
        source="Seguridade Social"
        sparklineData={imv_es.map(d => ({...d, y: d.beneficiarios_por_1000_hab}))}
    />
    <KpiCard
        title="Cobertura das prestacións por desemprego"
        value={paro_hitos[0]?.cobertura_parcial}
        formattedValue="{formatNumber(paro_hitos[0]?.cobertura_parcial, 1)} %"
        period="media dos {paro_hitos[0]?.meses_parcial} primeiros meses de {paro_hitos[0]?.anio_parcial} · {paro_hitos[0]?.anio}: {formatNumber(paro_hitos[0]?.tasa_cobertura_pct, 1)} % e {formatNumber(paro_hitos[0]?.beneficiarios, 0)} beneficiarios"
        source="Ministerio de Traballo – PRD"
        sparklineData={paro_completos.map(d => ({...d, y: d.tasa_cobertura_pct}))}
    />
    <KpiCard
        title="Pobreza que quitan as axudas (sen pensións)"
        value={pobreza_hitos[0]?.es_red_otras_pct}
        formattedValue="{formatNumber(pobreza_hitos[0]?.es_red_otras_pct, 0)} %"
        period="do risco de pobreza previo (renda de {pobreza_hitos[0]?.anio_renta}) · UE-27: {formatNumber(pobreza_hitos[0]?.ue_red_otras_pct, 0)} %"
        direction="positive-up"
        source="Eurostat – EU-SILC"
        sparklineData={pobreza_es.map(d => ({...d, y: d.reduccion_otras_pct}))}
    />
</Grid>

<p class="text-xs text-gray-500">Todas as cifras en euros que se comparan entre anos están descontadas da inflación (IPC do INE para España, IPCH de Eurostat para cada país) e as que se comparan entre territorios van por habitante. Para comparar países úsase o estándar de poder de compra (PPS) de Eurostat, que desconta as diferenzas de prezos.</p>

## Canto gasta España en protección social, e en que?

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

En {gasto_hitos[0]?.anio}, España dedicou a prestacións de protección social o {formatNumber(gasto_hitos[0]?.es_pib, 1)} % do seu PIB, fronte ao {formatNumber(gasto_hitos[0]?.ue_pib, 1)} % da media da UE-27. Por habitante e descontando as diferenzas de prezos, o gasto español equivale ao {formatNumber(gasto_hitos[0]?.es_sobre_ue_pct, 0)} % do europeo. A maior parte vai en pensións (vellez e supervivencia) e en sanidade; o gasto en familia e fillos e en vivenda é onde máis se separa España da media.

<LineChart
    data={gasto_paises_serie}
    x=anio
    y=gasto_pib_pct
    series=pais
    xFmt="0"
    yFmt='0.0"%"'
    yMin=15
    colorPalette={['#64748b', '#b91c1c', '#0f766e', '#7c3aed', '#f59e0b', '#1d4ed8']}
    title="Gasto en prestacións de protección social, % do PIB"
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
    title="Gasto por habitante e función en {gasto_hitos[0]?.anio}, en estándar de poder de compra (PPS)"
/>

<DataTable data={gasto_diferencias} rows=all>
    <Column id=funcion_nombre title="Función" />
    <Column id=ratio title="Gasto por habitante de España, % da media UE-27" fmt='0"%"' contentType=bar barColor="#fecaca" />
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
    title="Gasto en protección social por habitante na UE ({gasto_hitos[0]?.anio}, PPS)"
/>

<p class="text-xs text-gray-500">Eurostat, Sistema Europeo de Estatísticas Integradas de Protección Social (ESSPROS). Inclúe todas as prestacións, en diñeiro e en especie, de todos os réximes (Seguridade Social, administracións, mutuas e plans de empresa obrigatorios). Enfermidade inclúe a asistencia sanitaria pública. O último ano pode ser provisional.</p>

## Canta pobreza quitan as transferencias sociais?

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

Sen ningunha transferencia social, o {formatNumber(pobreza_hitos[0]?.es_antes_todas, 1)} % da poboación de España estaría en risco de pobreza coa renda de {pobreza_hitos[0]?.anio_renta}. As pensións de xubilación e supervivencia baixan esa taxa {formatNumber(pobreza_hitos[0]?.es_red_pensiones, 1)} puntos, ata o {formatNumber(pobreza_hitos[0]?.es_antes_otras, 1)} %. O resto de axudas (desemprego, familia, discapacidade, Ingreso Mínimo Vital, rendas mínimas, vivenda...) bántana outros {formatNumber(pobreza_hitos[0]?.es_red_otras, 1)} puntos, ata o {formatNumber(pobreza_hitos[0]?.es_despues, 1)} %: eliminan o {formatNumber(pobreza_hitos[0]?.es_red_otras_pct, 0)} % da pobreza que quedaba, fronte ao {formatNumber(pobreza_hitos[0]?.ue_red_otras_pct, 0)} % na media da UE-27.

<LineChart
    data={pobreza_grafico}
    x=anio
    y=pct
    series=medida
    xFmt="0"
    yFmt='0.0"%"'
    colorPalette={['#64748b', '#f59e0b', '#b91c1c']}
    title="España: risco de pobreza antes e despois das transferencias, % da poboación (ano da enquisa)"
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
        title="% da pobreza que quitan as axudas distintas das pensións, por idade ({pobreza_hitos[0]?.anio})"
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
        title="% da pobreza que quitan as axudas distintas das pensións ({pobreza_hitos[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Risco de pobreza: renda por unidade de consumo por debaixo do 60 % da mediana de cada país. A enquisa dun ano (EU-SILC; en España, a Enquisa de Condicións de Vida do INE) mide a renda do ano anterior. As taxas «antes de transferencias» son un cálculo contable: restan as prestacións da renda sen supoñer cambios de conduta, así que miden o peso das axudas, non o que pasaría se non existisen.</p>

## Canta pobreza quita cada punto de PIB? (elaboración propia)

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

Para comparar países que gastan cantidades distintas, dividimos os puntos de pobreza que quitan as axudas distintas das pensións entre o que custan esas axudas en diñeiro, en % do PIB. Coa renda de {eficacia_hitos[0]?.anio_renta}, España reduciu {formatNumber(eficacia_hitos[0]?.es, 2)} puntos de pobreza por cada punto de PIB gastado ({formatNumber(eficacia_hitos[0]?.es_red, 1)} puntos cun gasto do {formatNumber(eficacia_hitos[0]?.es_gasto, 1)} % do PIB), fronte a {formatNumber(eficacia_hitos[0]?.ue, 2)} na media da UE-27 ({formatNumber(eficacia_hitos[0]?.ue_red, 1)} puntos co {formatNumber(eficacia_hitos[0]?.ue_gasto, 1)} %). É o posto {eficacia_hitos[0]?.puesto} de {eficacia_hitos[0]?.n} países da UE.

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
        title="Puntos de pobreza reducidos por cada punto de PIB en axudas (enquisa {eficacia_hitos[0]?.anio})"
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

<p class="text-xs text-gray-500">Elaboración propia a partir de Eurostat (ilc_li10, ilc_li02 e ESSPROS). Gasto: prestacións en diñeiro de enfermidade, discapacidade, familia e fillos, desemprego e exclusión social, máis as axudas á vivenda, do ano da renda. Un valor alto pode deberse a axudas ben dirixidas aos fogares pobres ou a que moitos fogares están xusto por debaixo do limiar. Método e limitacións en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/proteccion.md">docs/elaboracion-propia/proteccion.md</a>.</p>

## Axudas condicionadas á renda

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

A maior parte da protección social en Europa non depende da renda de quen a recibe: cóbrase por ter cotizado (pensións, desemprego contributivo) ou por pertencer a un grupo (sanidade, prestacións por fillo universais). En {condicionadas_hitos[0]?.anio}, o {formatNumber(condicionadas_hitos[0]?.es_cuota, 1)} % do gasto social de España estaba condicionado a non superar un nivel de renda ({formatNumber(condicionadas_hitos[0]?.es_pib, 1)} % do PIB), fronte ao {formatNumber(condicionadas_hitos[0]?.ue_cuota, 1)} % na UE-27.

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
        title="% do gasto de cada función condicionado á renda ({condicionadas_hitos[0]?.anio})"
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
        title="% do gasto social condicionado á renda ({condicionadas_hitos[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, ESSPROS por función e condición de recursos («means-tested»). O total é a suma das oito funcións, porque Eurostat xa non publica o agregado.</p>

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
SELECT i.cod AS cod_prov, i.nombre AS provincia, '/gl' || t.ruta AS ruta, i.beneficiarios_por_1000_hab, i.beneficiarios, i.hogares,
    i.cuantia_media_hogar_eur
FROM mother.proteccion_imv_mensual i
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = i.cod
WHERE i.nivel = 'provincia' AND i.fecha = (SELECT max(fecha) FROM mother.proteccion_imv_mensual)
ORDER BY i.beneficiarios_por_1000_hab DESC
```

```sql imv_ccaa
SELECT i.nombre AS comunidad, '/gl' || t.ruta AS ruta, i.beneficiarios_por_1000_hab, i.beneficiarios, i.hogares, i.hogares_capi,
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

O Ingreso Mínimo Vital (IMV) é a prestación estatal para fogares sen ingresos suficientes, en vigor desde xuño de 2020. Na nómina de {imv_hitos[0]?.mes_num}/{imv_hitos[0]?.anio_num} cobrábano {formatNumber(imv_hitos[0]?.hogares, 0)} fogares nos que viven {formatNumber(imv_hitos[0]?.beneficiarios, 0)} persoas, {formatNumber(imv_hitos[0]?.beneficiarios_por_1000_hab, 1)} de cada 1.000 habitantes. O {formatNumber(imv_hitos[0]?.menores_pct, 0)} % dos beneficiarios son menores e {formatNumber(imv_hitos[0]?.hogares_capi, 0)} fogares cobran o complemento de axuda para a infancia. A contía media foi de {formatNumber(imv_hitos[0]?.cuantia_media_hogar_eur, 0)} € ao mes por fogar e o {formatNumber(imv_hitos[0]?.titulares_mujeres_pct, 0)} % dos titulares son mulleres.

<LineChart
    data={imv_grafico}
    x=fecha
    y=personas
    series=medida
    yFmt='#,##0'
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Ingreso Mínimo Vital: fogares e beneficiarios en nómina cada mes"
/>

A proporción de habitantes que cobran o IMV vai de {formatNumber(imv_extremos[0]?.min_tasa, 1)} por 1.000 en {imv_extremos[0]?.prov_min} a {formatNumber(imv_extremos[0]?.max_tasa, 1)} en {imv_extremos[0]?.prov_max}.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Seguridade Social"
    title="Beneficiarios do IMV por 1.000 habitantes ({imv_hitos[0]?.mes_num}/{imv_hitos[0]?.anio_num})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_1000_hab', title: 'Por 1.000 habitantes', fmt: '0.0'},
        {id: 'beneficiarios', title: 'Beneficiarios', fmt: 'num0'},
        {id: 'hogares', title: 'Fogares', fmt: 'num0'},
        {id: 'cuantia_media_hogar_eur', title: 'Contía media por fogar', fmt: '#,##0" €"'}
    ]}
/>

<DataTable data={imv_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade" />
    <Column id=beneficiarios_por_1000_hab title="Beneficiarios por 1.000 hab." fmt='0.0' contentType=bar barColor="#fecaca" />
    <Column id=beneficiarios title="Beneficiarios" fmt=num0 />
    <Column id=hogares title="Fogares" fmt=num0 />
    <Column id=hogares_capi title="Fogares con complemento de infancia" fmt=num0 />
    <Column id=cuantia_media_hogar_eur title="Contía media por fogar (€/mes)" fmt='#,##0' />
    <Column id=titulares_mujeres_pct title="Titulares mulleres" fmt='0"%"' />
</DataTable>

<p class="text-xs text-gray-500">Seguridade Social, estatística do IMV (nómina mensual por comunidade e provincia). A web da Seguridade Social publica os libros desde xaneiro de 2024 (falta xullo de 2024). O País Vasco e Navarra xestionan o IMV desde 2022: os seus datos facilítanos os seus servizos de garantía de ingresos. A contía media non inclúe atrasos e está en euros de cada mes.</p>

### A cantas persoas con renda baixa chega o IMV? (elaboración propia)

```sql cobertura
SELECT c.cod AS cod_prov, c.nombre AS provincia, '/gl' || t.ruta AS ruta, c.cobertura_40_pct, c.cobertura_60_pct, c.bajo_40_pct,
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

O Atlas de Distribución de Renda do INE, feito con datos de Facenda, estima que parte da poboación de cada provincia ten ingresos por unidade de consumo por debaixo do 40 % da mediana española, un limiar de pobreza severa. En {cobertura_hitos[0]?.anio} eran o {formatNumber(cobertura_hitos[0]?.bajo_40_pct, 1)} % da poboación, uns {formatNumber(cobertura_hitos[0]?.personas_bajo_40, 0)} habitantes. Ese ano o IMV chegou de media a {formatNumber(cobertura_hitos[0]?.beneficiarios_imv, 0)} persoas: {formatNumber(cobertura_hitos[0]?.cobertura_40_pct, 0)} por cada 100 persoas baixo ese limiar (e {formatNumber(cobertura_hitos[0]?.cobertura_60_pct, 0)} por cada 100 baixo o 60 %). Por provincias, a proporción vai de {formatNumber(cobertura_hitos[0]?.min_cob, 0)} en {cobertura_hitos[0]?.prov_min} a {formatNumber(cobertura_hitos[0]?.max_cob, 0)} en {cobertura_hitos[0]?.prov_max}.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Seguridade Social e INE"
    title="Beneficiarios do IMV por cada 100 persoas baixo o 40 % da mediana ({cobertura_hitos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'cobertura_40_pct', title: 'IMV por 100 persoas baixo o 40 %', fmt: '0'},
        {id: 'bajo_40_pct', title: '% de poboación baixo o 40 %', fmt: '0.0"%"'},
        {id: 'beneficiarios_imv', title: 'Beneficiarios do IMV (media)', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Elaboración propia a partir de Seguridade Social (IMV, media dos {cobertura_hitos[0]?.meses_imv} meses publicados do ano) e INE (Atlas de Distribución de Renda dos Fogares, táboa 53694, e padrón). Non é unha taxa de cobertura en sentido estrito: o IMV mide a renda e o patrimonio doutro xeito, inclúe persoas que pasan do limiar coa propia axuda e o Atlas non recolle as rendas exentas. Serve para comparar provincias entre si. Método en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/proteccion.md">docs/elaboracion-propia/proteccion.md</a>.</p>

## Rendas mínimas das comunidades autónomas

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
SELECT r.nombre AS comunidad, '/gl' || t.ruta AS ruta, r.gasto_eur_hab_real, r.perceptores_por_1000_hab, r.perceptores, r.titulares,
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

Antes do IMV, cada comunidade tiña a súa propia renda mínima de inserción, e mantéñena como complemento ou como prestación propia. En {rmi_hitos[0]?.anio} as rendas mínimas autonómicas atenderon {formatNumber(rmi_hitos[0]?.perceptores, 0)} persoas ({formatNumber(rmi_hitos[0]?.titulares, 0)} titulares) cun gasto de {formatNumber(rmi_hitos[0]?.gasto_meur_real, 0)} millóns de euros de {rmi_hitos[0]?.anio_base}. O máximo de gasto foi en {rmi_hitos[0]?.anio_max}: {formatNumber(rmi_hitos[0]?.gasto_max, 0)} millóns en euros de hoxe. As diferenzas entre comunidades son moi grandes.

<Grid cols=2>
    <BarChart
        data={rmi_es}
        x=anio
        y=gasto_meur_real
        xFmt="0"
        yFmt='#,##0'
        fillColor="#0f766e"
        title="Gasto en rendas mínimas autonómicas, millóns de euros de {rmi_hitos[0]?.anio_base}"
    />
    <LineChart
        data={rmi_es}
        x=anio
        y=perceptores_por_1000_hab
        xFmt="0"
        yFmt="0.0"
        lineColor="#0f766e"
        title="Perceptores de rendas mínimas por 1.000 habitantes"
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
    title="Persoas por 1.000 habitantes con renda mínima autonómica e con IMV ({rmi_ccaa[0]?.anio})"
/>

<DataTable data={rmi_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunidade" />
    <Column id=gasto_eur_hab_real title="Gasto por habitante (€)" fmt='#,##0.0' contentType=bar barColor="#99f6e4" />
    <Column id=perceptores_por_1000_hab title="Perceptores por 1.000 hab." fmt='0.0' />
    <Column id=perceptores title="Perceptores" fmt=num0 />
    <Column id=titulares title="Titulares" fmt=num0 />
    <Column id=cuantia_basica_eur title="Contía básica (€/mes)" fmt='#,##0' />
    <Column id=imv_por_1000_hab title="IMV por 1.000 hab." fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Ministerio de Dereitos Sociais, Informe de Rendas Mínimas de Inserción. As persoas son as atendidas ao longo do ano, non nunha data, así que non se poden sumar sen máis ás do IMV (que son as de cada nómina mensual). Algunhas comunidades non informan dos membros dependentes do fogar. Contía básica: o que cobra ao mes unha persoa soa, en euros do ano.</p>

## Prestacións por desemprego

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

En {paro_hitos[0]?.anio} cobraron unha prestación por desemprego {formatNumber(paro_hitos[0]?.beneficiarios, 0)} persoas de media ({formatNumber(paro_hitos[0]?.contributiva, 0)} a contributiva e {formatNumber(paro_hitos[0]?.asistencial, 0)} un subsidio), lonxe do máximo de {formatNumber(paro_hitos[0]?.beneficiarios_max, 0)} en {paro_hitos[0]?.anio_max}. A taxa de cobertura oficial, que compara os beneficiarios cos parados rexistrados que traballaron antes, foi do {formatNumber(paro_hitos[0]?.tasa_cobertura_pct, 1)} % (mínimo da serie: {formatNumber(paro_hitos[0]?.cobertura_min, 1)} % en {paro_hitos[0]?.anio_cobertura_min}). O gasto foi de {formatNumber(paro_hitos[0]?.gasto_meur_real, 0)} millóns de euros de {paro_hitos[0]?.anio_base}, {formatNumber(paro_hitos[0]?.gasto_eur_hab_real, 0)} € por habitante.

<BarChart
    data={paro_tipos}
    x=anio_etiqueta
    y=beneficiarios
    series=tipo
    type=stacked
    sort=false
    yFmt='#,##0'
    colorPalette={['#1d4ed8', '#f59e0b', '#7c3aed', '#94a3b8']}
    title="Beneficiarios de prestacións por desemprego, media anual"
/>

<Grid cols=2>
    <LineChart
        data={paro_completos}
        x=anio
        y=tasa_cobertura_pct
        xFmt="0"
        yFmt='0.0"%"'
        lineColor="#1d4ed8"
        title="Taxa de cobertura oficial das prestacións por desemprego"
    />
    <BarChart
        data={paro_gasto}
        x=anio
        y=gasto_eur_hab_real
        xFmt="0"
        yFmt='#,##0" €"'
        fillColor="#1d4ed8"
        title="Gasto en prestacións por desemprego por habitante, euros de {paro_hitos[0]?.anio_base}"
    />
</Grid>

```sql paro_provincias
SELECT d.cod AS cod_prov, d.nombre AS provincia, '/gl' || t.ruta AS ruta, d.beneficiarios_por_100_parados, d.beneficiarios_por_1000_hab,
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

Por provincias, en {paro_prov_extremos[0]?.mes_num}/{paro_prov_extremos[0]?.anio_num} había entre {formatNumber(paro_prov_extremos[0]?.min_v, 0)} beneficiarios por cada 100 parados rexistrados en {paro_prov_extremos[0]?.prov_min} e {formatNumber(paro_prov_extremos[0]?.max_v, 0)} en {paro_prov_extremos[0]?.prov_max}. As cifras máis altas saen nas provincias turísticas, porque os fixos descontinuos cobran a prestación en tempada baixa sen contar como parados rexistrados, e nas do subsidio e a renda agraria dos eventuais do campo (Andalucía e Estremadura).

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Traballo e SEPE"
    title="Beneficiarios de prestacións por desemprego por cada 100 parados rexistrados ({paro_prov_extremos[0]?.mes_num}/{paro_prov_extremos[0]?.anio_num})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_100_parados', title: 'Por 100 parados rexistrados', fmt: '0'},
        {id: 'beneficiarios_por_1000_hab', title: 'Por 1.000 habitantes', fmt: '0.0'},
        {id: 'asistencial_pct', title: '% con subsidio', fmt: '0"%"'},
        {id: 'beneficiarios', title: 'Beneficiarios', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Ministerio de Traballo, Estatística de Prestacións por Desemprego (datos do SEPE). O gasto inclúe as cotizacións á Seguridade Social que paga o SEPE. Desde novembro de 2024 os datos de subsidios son provisionais pola reforma do nivel asistencial (Real decreto lei 2/2024); a renda activa de inserción vaise extinguindo ao integrarse no subsidio. O mapa é elaboración propia (beneficiarios entre parados rexistrados do mesmo mes) e non equivale á taxa de cobertura oficial, que só se publica para España.</p>

## Pensións non contributivas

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
SELECT p.cod AS cod_prov, p.nombre AS provincia, '/gl' || t.ruta AS ruta, p.beneficiarios_por_1000_hab, p.beneficiarios, p.pension_media_eur
FROM mother.proteccion_pnc p
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = p.cod
WHERE p.nivel = 'provincia' AND p.anio = (SELECT max(anio) FROM mother.proteccion_pnc)
ORDER BY p.beneficiarios_por_1000_hab DESC
```

As pensións non contributivas son para maiores de 65 anos ou persoas cunha discapacidade do 65 % ou máis que non cotizaron o suficiente e non teñen ingresos. En {pnc_hitos[0]?.anio} cobrábanas {formatNumber(pnc_hitos[0]?.beneficiarios, 0)} persoas de media ({formatNumber(pnc_hitos[0]?.beneficiarios_por_1000_hab, 1)} por 1.000 habitantes), o {formatNumber(pnc_hitos[0]?.mujeres_pct, 0)} % mulleres. A pensión media foi de {formatNumber(pnc_hitos[0]?.pension_media_eur, 0)} € ao mes en catorce pagas; descontada a inflación, un {formatNumber(pnc_hitos[0]?.var_real_pct, 1)} % máis que en {pnc_hitos[0]?.anio_ini}.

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
        title="Beneficiarios de pensións non contributivas, media anual"
    />
    <LineChart
        data={pnc_es}
        x=anio
        y=pension_media_eur_real
        xFmt="0"
        yFmt='#,##0" €"'
        lineColor="#7c3aed"
        title="Pensión non contributiva media, euros ao mes de {pnc_hitos[0]?.anio_base}"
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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Traballo (IMSERSO)"
    title="Beneficiarios de pensións non contributivas por 1.000 habitantes ({pnc_hitos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_1000_hab', title: 'Por 1.000 habitantes', fmt: '0.0'},
        {id: 'beneficiarios', title: 'Beneficiarios', fmt: 'num0'},
        {id: 'pension_media_eur', title: 'Pensión media (€/mes)', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Ministerio de Traballo, Anuario de Estatísticas, capítulo de prestacións non contributivas (datos do IMSERSO e das comunidades que as xestionan). Pensión media: importe mensual medio da nómina entre beneficiarios, sen complementos de aluguer.</p>

---

## Fontes oficiais

- **[Eurostat – Protección social (ESSPROS)](https://ec.europa.eu/eurostat/web/social-protection)**: gasto por función ([spr_exp_func](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_func/default/table)) e por condición de recursos ([spr_exp_fol](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fol/default/table), [spr_exp_ffa](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_ffa/default/table), [spr_exp_fun](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fun/default/table), [spr_exp_fex](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fex/default/table) e as demais funcións).
- **[Eurostat – EU-SILC](https://ec.europa.eu/eurostat/web/income-and-living-conditions)**: risco de pobreza despois ([ilc_li02](https://ec.europa.eu/eurostat/databrowser/view/ilc_li02/default/table)) e antes de transferencias ([ilc_li09](https://ec.europa.eu/eurostat/databrowser/view/ilc_li09/default/table), [ilc_li10](https://ec.europa.eu/eurostat/databrowser/view/ilc_li10/default/table)).
- **[Seguridade Social – Estatística do Ingreso Mínimo Vital](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/cbe2fda1-3ac7-4bc8-a5ec-06c178839e11)**: nóminas mensuais por comunidade e provincia.
- **[Ministerio de Traballo – Estatística de Prestacións por Desemprego](https://www.mites.gob.es/es/estadisticas/prestaciones_SS_otra_proteccion/PRD/welcome.htm)**: cadros PRD-E1, PRD-E2 e PRD-7.
- **[Ministerio de Traballo – Anuario de Estatísticas](https://www.mites.gob.es/es/estadisticas/anuarios/index.htm)**: prestacións non contributivas (PNC-12 e PNC-15).
- **[Ministerio de Dereitos Sociais – Informe de Rendas Mínimas de Inserción](https://www.dsca.gob.es/es/derechos-sociales/servicios-sociales/rentas-minimas)**: cadros 2.1 e 9.
- **[INE – Atlas de Distribución de Renda dos Fogares](https://www.ine.es/jaxiT3/Tabla.htm?t=53694)**: poboación baixo limiares de renda (táboa 53694).
- **SEPE – Paro rexistrado** (ver [Paro](/gl/economia/paro)), **INE – Padrón** e **IPC** para as taxas por habitante e os euros constantes; **Eurostat – IPCH** para os doutros países.
- Relacionadas: [Renda, pobreza e desigualdade](/gl/sociedad/desigualdad) e [Pensións](/gl/cuentas-publicas/pensiones).

<LastRefreshed prefix="Datos actualizados" />
