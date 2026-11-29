---
title: "Protecció social: ajudes i prestacions"
description: "Ingrés Mínim Vital, rendes mínimes autonòmiques, prestacions d'atur i pensions no contributives a Espanya, per comunitat i província; despesa social per funció davant la UE i quanta pobresa redueixen les transferències."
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

# 🤝 Protecció social: ajudes i prestacions

Quines ajudes cobren les llars quan els falta renda (l'Ingrés Mínim Vital, les rendes mínimes de les comunitats, les prestacions d'atur i les pensions no contributives), quant gasta Espanya en protecció social davant Europa i quanta pobresa treuen aquestes transferències. Les pensions contributives tenen la seva pròpia pàgina: [Pensions](/ca/cuentas-publicas/pensiones).

<Grid cols=4>
    <KpiCard
        title="Despesa en protecció social"
        value={gasto_hitos[0]?.es_pib}
        formattedValue="{formatNumber(gasto_hitos[0]?.es_pib, 1)} % del PIB"
        period="{gasto_hitos[0]?.anio} · UE-27: {formatNumber(gasto_hitos[0]?.ue_pib, 1)} % · {formatNumber(gasto_hitos[0]?.es_eur_real, 0)} € per habitant (euros de {gasto_hitos[0]?.anio_base})"
        source="Eurostat – ESSPROS"
        sparklineData={gasto_es.map(d => ({...d, y: d.gasto_pib_pct}))}
    />
    <KpiCard
        title="Beneficiaris de l'Ingrés Mínim Vital"
        value={imv_hitos[0]?.beneficiarios_por_1000_hab}
        formattedValue="{formatNumber(imv_hitos[0]?.beneficiarios_por_1000_hab, 1)} per 1.000 hab."
        period="nòmina de {imv_hitos[0]?.mes_num}/{imv_hitos[0]?.anio_num} · {formatNumber(imv_hitos[0]?.beneficiarios, 0)} persones en {formatNumber(imv_hitos[0]?.hogares, 0)} llars"
        change={imv_hitos[0]?.var_beneficiarios_pct}
        changeUnit="%"
        changePeriod="vs {imv_hitos[0]?.mes_num_ini}/{imv_hitos[0]?.anio_num_ini}"
        direction="neutral"
        source="Seguretat Social"
        sparklineData={imv_es.map(d => ({...d, y: d.beneficiarios_por_1000_hab}))}
    />
    <KpiCard
        title="Cobertura de les prestacions d'atur"
        value={paro_hitos[0]?.cobertura_parcial}
        formattedValue="{formatNumber(paro_hitos[0]?.cobertura_parcial, 1)} %"
        period="mitjana dels {paro_hitos[0]?.meses_parcial} primers mesos de {paro_hitos[0]?.anio_parcial} · {paro_hitos[0]?.anio}: {formatNumber(paro_hitos[0]?.tasa_cobertura_pct, 1)} % i {formatNumber(paro_hitos[0]?.beneficiarios, 0)} beneficiaris"
        source="Ministeri de Treball – PRD"
        sparklineData={paro_completos.map(d => ({...d, y: d.tasa_cobertura_pct}))}
    />
    <KpiCard
        title="Pobresa que treuen les ajudes (sense pensions)"
        value={pobreza_hitos[0]?.es_red_otras_pct}
        formattedValue="{formatNumber(pobreza_hitos[0]?.es_red_otras_pct, 0)} %"
        period="del risc de pobresa previ (renda de {pobreza_hitos[0]?.anio_renta}) · UE-27: {formatNumber(pobreza_hitos[0]?.ue_red_otras_pct, 0)} %"
        direction="positive-up"
        source="Eurostat – EU-SILC"
        sparklineData={pobreza_es.map(d => ({...d, y: d.reduccion_otras_pct}))}
    />
</Grid>

<p class="text-xs text-gray-500">Totes les xifres en euros que es comparen entre anys estan descomptades de la inflació (IPC de l'INE per a Espanya, IPCH d'Eurostat per a cada país) i les que es comparen entre territoris van per habitant. Per comparar països es fa servir l'estàndard de poder de compra (PPS) d'Eurostat, que descompta les diferències de preus.</p>

## Quant gasta Espanya en protecció social, i en què?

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

El {gasto_hitos[0]?.anio}, Espanya va dedicar a prestacions de protecció social el {formatNumber(gasto_hitos[0]?.es_pib, 1)} % del seu PIB, davant el {formatNumber(gasto_hitos[0]?.ue_pib, 1)} % de la mitjana de la UE-27. Per habitant i descomptant les diferències de preus, la despesa espanyola equival al {formatNumber(gasto_hitos[0]?.es_sobre_ue_pct, 0)} % de l'europea. La major part va a pensions (vellesa i supervivència) i a sanitat; la despesa en família i fills i en habitatge és on més se separa Espanya de la mitjana.

<LineChart
    data={gasto_paises_serie}
    x=anio
    y=gasto_pib_pct
    series=pais
    xFmt="0"
    yFmt='0.0"%"'
    yMin=15
    colorPalette={['#64748b', '#b91c1c', '#0f766e', '#7c3aed', '#f59e0b', '#1d4ed8']}
    title="Despesa en prestacions de protecció social, % del PIB"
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
    title="Despesa per habitant i funció el {gasto_hitos[0]?.anio}, en estàndard de poder de compra (PPS)"
/>

<DataTable data={gasto_diferencias} rows=all>
    <Column id=funcion_nombre title="Funció" />
    <Column id=ratio title="Despesa per habitant d'Espanya, % de la mitjana UE-27" fmt='0"%"' contentType=bar barColor="#fecaca" />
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
    title="Despesa en protecció social per habitant a la UE ({gasto_hitos[0]?.anio}, PPS)"
/>

<p class="text-xs text-gray-500">Eurostat, Sistema Europeu d'Estadístiques Integrades de Protecció Social (ESSPROS). Inclou totes les prestacions, en diners i en espècie, de tots els règims (Seguretat Social, administracions, mútues i plans d'empresa obligatoris). Malaltia inclou l'assistència sanitària pública. L'últim any pot ser provisional.</p>

## Quanta pobresa treuen les transferències socials?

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

Sense cap transferència social, el {formatNumber(pobreza_hitos[0]?.es_antes_todas, 1)} % de la població d'Espanya hauria estat en risc de pobresa amb la renda de {pobreza_hitos[0]?.anio_renta}. Les pensions de jubilació i supervivència baixen aquesta taxa {formatNumber(pobreza_hitos[0]?.es_red_pensiones, 1)} punts, fins al {formatNumber(pobreza_hitos[0]?.es_antes_otras, 1)} %. La resta d'ajudes (atur, família, discapacitat, Ingrés Mínim Vital, rendes mínimes, habitatge...) la baixen uns altres {formatNumber(pobreza_hitos[0]?.es_red_otras, 1)} punts, fins al {formatNumber(pobreza_hitos[0]?.es_despues, 1)} %: eliminen el {formatNumber(pobreza_hitos[0]?.es_red_otras_pct, 0)} % de la pobresa que quedava, davant el {formatNumber(pobreza_hitos[0]?.ue_red_otras_pct, 0)} % a la mitjana de la UE-27.

<LineChart
    data={pobreza_grafico}
    x=anio
    y=pct
    series=medida
    xFmt="0"
    yFmt='0.0"%"'
    colorPalette={['#64748b', '#f59e0b', '#b91c1c']}
    title="Espanya: risc de pobresa abans i després de les transferències, % de la població (any de l'enquesta)"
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
        title="% de la pobresa que treuen les ajudes diferents de les pensions, per edat ({pobreza_hitos[0]?.anio})"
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
        title="% de la pobresa que treuen les ajudes diferents de les pensions ({pobreza_hitos[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Risc de pobresa: renda per unitat de consum per sota del 60 % de la mediana de cada país. L'enquesta d'un any (EU-SILC; a Espanya, l'Enquesta de Condicions de Vida de l'INE) mesura la renda de l'any anterior. Les taxes «abans de transferències» són un càlcul comptable: resten les prestacions de la renda sense suposar canvis de conducta, de manera que mesuren el pes de les ajudes, no el que passaria si no existissin.</p>

## Quanta pobresa treu cada punt de PIB? (elaboració pròpia)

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

Per comparar països que gasten quantitats diferents, dividim els punts de pobresa que treuen les ajudes diferents de les pensions entre el que costen aquestes ajudes en diners, en % del PIB. Amb la renda de {eficacia_hitos[0]?.anio_renta}, Espanya va reduir {formatNumber(eficacia_hitos[0]?.es, 2)} punts de pobresa per cada punt de PIB gastat ({formatNumber(eficacia_hitos[0]?.es_red, 1)} punts amb una despesa del {formatNumber(eficacia_hitos[0]?.es_gasto, 1)} % del PIB), davant {formatNumber(eficacia_hitos[0]?.ue, 2)} a la mitjana de la UE-27 ({formatNumber(eficacia_hitos[0]?.ue_red, 1)} punts amb el {formatNumber(eficacia_hitos[0]?.ue_gasto, 1)} %). És el lloc {eficacia_hitos[0]?.puesto} de {eficacia_hitos[0]?.n} països de la UE.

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
        title="Punts de pobresa reduïts per cada punt de PIB en ajudes (enquesta {eficacia_hitos[0]?.anio})"
    />
    <LineChart
        data={eficacia_serie}
        x=anio
        y=pp_por_punto_pib
        series=pais
        xFmt="0"
        yFmt="0.00"
        colorPalette={['#64748b', '#b91c1c', '#0f766e', '#7c3aed', '#f59e0b', '#1d4ed8']}
        title="Punts de pobresa reduïts per punt de PIB, sèrie"
    />
</Grid>

<p class="text-xs text-gray-500">Elaboració pròpia a partir d'Eurostat (ilc_li10, ilc_li02 i ESSPROS). Despesa: prestacions en diners de malaltia, discapacitat, família i fills, atur i exclusió social, més les ajudes a l'habitatge, de l'any de la renda. Un valor alt pot deure's a ajudes ben dirigides a les llars pobres o a que moltes llars són just per sota del llindar. Mètode i limitacions a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/proteccion.md">docs/elaboracion-propia/proteccion.md</a>.</p>

## Ajudes condicionades a la renda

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

La major part de la protecció social a Europa no depèn de la renda de qui la rep: es cobra per haver cotitzat (pensions, atur contributiu) o per pertànyer a un grup (sanitat, prestacions per fill universals). El {condicionadas_hitos[0]?.anio}, el {formatNumber(condicionadas_hitos[0]?.es_cuota, 1)} % de la despesa social d'Espanya estava condicionat a no superar un nivell de renda ({formatNumber(condicionadas_hitos[0]?.es_pib, 1)} % del PIB), davant el {formatNumber(condicionadas_hitos[0]?.ue_cuota, 1)} % a la UE-27.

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
        title="% de la despesa de cada funció condicionat a la renda ({condicionadas_hitos[0]?.anio})"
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
        title="% de la despesa social condicionat a la renda ({condicionadas_hitos[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, ESSPROS per funció i condició de recursos («means-tested»). El total és la suma de les vuit funcions, perquè Eurostat ja no publica l'agregat.</p>

## Ingrés Mínim Vital

```sql imv_grafico
SELECT fecha, 'Beneficiarios' AS medida, beneficiarios AS personas FROM ${imv_es}
UNION ALL
SELECT fecha, 'De ellos, menores de 18 años', beneficiarios_menores FROM ${imv_es}
UNION ALL
SELECT fecha, 'Hogares', hogares FROM ${imv_es}
ORDER BY fecha, medida
```

```sql imv_provincias
SELECT i.cod AS cod_prov, i.nombre AS provincia, '/ca' || t.ruta AS ruta, i.beneficiarios_por_1000_hab, i.beneficiarios, i.hogares,
    i.cuantia_media_hogar_eur
FROM mother.proteccion_imv_mensual i
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = i.cod
WHERE i.nivel = 'provincia' AND i.fecha = (SELECT max(fecha) FROM mother.proteccion_imv_mensual)
ORDER BY i.beneficiarios_por_1000_hab DESC
```

```sql imv_ccaa
SELECT i.nombre AS comunidad, '/ca' || t.ruta AS ruta, i.beneficiarios_por_1000_hab, i.beneficiarios, i.hogares, i.hogares_capi,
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

L'Ingrés Mínim Vital (IMV) és la prestació estatal per a llars sense ingressos suficients, en vigor des de juny de 2020. A la nòmina de {imv_hitos[0]?.mes_num}/{imv_hitos[0]?.anio_num} el cobraven {formatNumber(imv_hitos[0]?.hogares, 0)} llars en què viuen {formatNumber(imv_hitos[0]?.beneficiarios, 0)} persones, {formatNumber(imv_hitos[0]?.beneficiarios_por_1000_hab, 1)} de cada 1.000 habitants. El {formatNumber(imv_hitos[0]?.menores_pct, 0)} % dels beneficiaris són menors i {formatNumber(imv_hitos[0]?.hogares_capi, 0)} llars cobren el complement d'ajuda per a la infància. La quantia mitjana va ser de {formatNumber(imv_hitos[0]?.cuantia_media_hogar_eur, 0)} € al mes per llar i el {formatNumber(imv_hitos[0]?.titulares_mujeres_pct, 0)} % dels titulars són dones.

<LineChart
    data={imv_grafico}
    x=fecha
    y=personas
    series=medida
    yFmt='#,##0'
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Ingrés Mínim Vital: llars i beneficiaris en nòmina cada mes"
/>

La proporció d'habitants que cobren l'IMV va de {formatNumber(imv_extremos[0]?.min_tasa, 1)} per 1.000 a {imv_extremos[0]?.prov_min} a {formatNumber(imv_extremos[0]?.max_tasa, 1)} a {imv_extremos[0]?.prov_max}.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Seguretat Social"
    title="Beneficiaris de l'IMV per 1.000 habitants ({imv_hitos[0]?.mes_num}/{imv_hitos[0]?.anio_num})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_1000_hab', title: 'Per 1.000 habitants', fmt: '0.0'},
        {id: 'beneficiarios', title: 'Beneficiaris', fmt: 'num0'},
        {id: 'hogares', title: 'Llars', fmt: 'num0'},
        {id: 'cuantia_media_hogar_eur', title: 'Quantia mitjana per llar', fmt: '#,##0" €"'}
    ]}
/>

<DataTable data={imv_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat" />
    <Column id=beneficiarios_por_1000_hab title="Beneficiaris per 1.000 hab." fmt='0.0' contentType=bar barColor="#fecaca" />
    <Column id=beneficiarios title="Beneficiaris" fmt=num0 />
    <Column id=hogares title="Llars" fmt=num0 />
    <Column id=hogares_capi title="Llars amb complement d'infància" fmt=num0 />
    <Column id=cuantia_media_hogar_eur title="Quantia mitjana per llar (€/mes)" fmt='#,##0' />
    <Column id=titulares_mujeres_pct title="Titulars dones" fmt='0"%"' />
</DataTable>

<p class="text-xs text-gray-500">Seguretat Social, estadística de l'IMV (nòmina mensual per comunitat i província). El web de la Seguretat Social publica els llibres des de gener de 2024 (falta juliol de 2024). El País Basc i Navarra gestionen l'IMV des de 2022: les seves dades les faciliten els seus serveis de garantia d'ingressos. La quantia mitjana no inclou endarreriments i està en euros de cada mes.</p>

### A quantes persones amb renda baixa arriba l'IMV? (elaboració pròpia)

```sql cobertura
SELECT c.cod AS cod_prov, c.nombre AS provincia, '/ca' || t.ruta AS ruta, c.cobertura_40_pct, c.cobertura_60_pct, c.bajo_40_pct,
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

L'Atles de Distribució de Renda de l'INE, fet amb dades d'Hisenda, estima quina part de la població de cada província té ingressos per unitat de consum per sota del 40 % de la mediana espanyola, un llindar de pobresa severa. El {cobertura_hitos[0]?.anio} eren el {formatNumber(cobertura_hitos[0]?.bajo_40_pct, 1)} % de la població, uns {formatNumber(cobertura_hitos[0]?.personas_bajo_40, 0)} habitants. Aquell any l'IMV va arribar de mitjana a {formatNumber(cobertura_hitos[0]?.beneficiarios_imv, 0)} persones: {formatNumber(cobertura_hitos[0]?.cobertura_40_pct, 0)} per cada 100 persones sota aquest llindar (i {formatNumber(cobertura_hitos[0]?.cobertura_60_pct, 0)} per cada 100 sota el 60 %). Per províncies, la proporció va de {formatNumber(cobertura_hitos[0]?.min_cob, 0)} a {cobertura_hitos[0]?.prov_min} a {formatNumber(cobertura_hitos[0]?.max_cob, 0)} a {cobertura_hitos[0]?.prov_max}.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Seguretat Social i INE"
    title="Beneficiaris de l'IMV per cada 100 persones sota el 40 % de la mediana ({cobertura_hitos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'cobertura_40_pct', title: 'IMV per 100 persones sota el 40 %', fmt: '0'},
        {id: 'bajo_40_pct', title: '% de població sota el 40 %', fmt: '0.0"%"'},
        {id: 'beneficiarios_imv', title: "Beneficiaris de l'IMV (mitjana)", fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Elaboració pròpia a partir de Seguretat Social (IMV, mitjana dels {cobertura_hitos[0]?.meses_imv} mesos publicats de l'any) i INE (Atles de Distribució de Renda de les Llars, taula 53694, i padró). No és una taxa de cobertura en sentit estricte: l'IMV mesura la renda i el patrimoni d'una altra manera, inclou persones que passen el llindar amb la mateixa ajuda i l'Atles no recull les rendes exemptes. Serveix per comparar províncies entre si. Mètode a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/proteccion.md">docs/elaboracion-propia/proteccion.md</a>.</p>

## Rendes mínimes de les comunitats autònomes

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
SELECT r.nombre AS comunidad, '/ca' || t.ruta AS ruta, r.gasto_eur_hab_real, r.perceptores_por_1000_hab, r.perceptores, r.titulares,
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

Abans de l'IMV, cada comunitat tenia la seva pròpia renda mínima d'inserció, i la mantenen com a complement o com a prestació pròpia. El {rmi_hitos[0]?.anio} les rendes mínimes autonòmiques van atendre {formatNumber(rmi_hitos[0]?.perceptores, 0)} persones ({formatNumber(rmi_hitos[0]?.titulares, 0)} titulars) amb una despesa de {formatNumber(rmi_hitos[0]?.gasto_meur_real, 0)} milions d'euros de {rmi_hitos[0]?.anio_base}. El màxim de despesa va ser el {rmi_hitos[0]?.anio_max}: {formatNumber(rmi_hitos[0]?.gasto_max, 0)} milions en euros d'avui. Les diferències entre comunitats són molt grans.

<Grid cols=2>
    <BarChart
        data={rmi_es}
        x=anio
        y=gasto_meur_real
        xFmt="0"
        yFmt='#,##0'
        fillColor="#0f766e"
        title="Despesa en rendes mínimes autonòmiques, milions d'euros de {rmi_hitos[0]?.anio_base}"
    />
    <LineChart
        data={rmi_es}
        x=anio
        y=perceptores_por_1000_hab
        xFmt="0"
        yFmt="0.0"
        lineColor="#0f766e"
        title="Perceptors de rendes mínimes per 1.000 habitants"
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
    title="Persones per 1.000 habitants amb renda mínima autonòmica i amb IMV ({rmi_ccaa[0]?.anio})"
/>

<DataTable data={rmi_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Comunitat" />
    <Column id=gasto_eur_hab_real title="Despesa per habitant (€)" fmt='#,##0.0' contentType=bar barColor="#99f6e4" />
    <Column id=perceptores_por_1000_hab title="Perceptors per 1.000 hab." fmt='0.0' />
    <Column id=perceptores title="Perceptors" fmt=num0 />
    <Column id=titulares title="Titulars" fmt=num0 />
    <Column id=cuantia_basica_eur title="Quantia bàsica (€/mes)" fmt='#,##0' />
    <Column id=imv_por_1000_hab title="IMV per 1.000 hab." fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Ministeri de Drets Socials, Informe de Rendes Mínimes d'Inserció. Les persones són les ateses al llarg de l'any, no en una data, així que no es poden sumar sense més a les de l'IMV (que són les de cada nòmina mensual). Algunes comunitats no informen dels membres dependents de la llar. Quantia bàsica: el que cobra al mes una persona sola, en euros de l'any.</p>

## Prestacions d'atur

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

El {paro_hitos[0]?.anio} van cobrar una prestació d'atur {formatNumber(paro_hitos[0]?.beneficiarios, 0)} persones de mitjana ({formatNumber(paro_hitos[0]?.contributiva, 0)} la contributiva i {formatNumber(paro_hitos[0]?.asistencial, 0)} un subsidi), lluny del màxim de {formatNumber(paro_hitos[0]?.beneficiarios_max, 0)} el {paro_hitos[0]?.anio_max}. La taxa de cobertura oficial, que compara els beneficiaris amb els aturats registrats que han treballat abans, va ser del {formatNumber(paro_hitos[0]?.tasa_cobertura_pct, 1)} % (mínim de la sèrie: {formatNumber(paro_hitos[0]?.cobertura_min, 1)} % el {paro_hitos[0]?.anio_cobertura_min}). La despesa va ser de {formatNumber(paro_hitos[0]?.gasto_meur_real, 0)} milions d'euros de {paro_hitos[0]?.anio_base}, {formatNumber(paro_hitos[0]?.gasto_eur_hab_real, 0)} € per habitant.

<BarChart
    data={paro_tipos}
    x=anio_etiqueta
    y=beneficiarios
    series=tipo
    type=stacked
    sort=false
    yFmt='#,##0'
    colorPalette={['#1d4ed8', '#f59e0b', '#7c3aed', '#94a3b8']}
    title="Beneficiaris de prestacions d'atur, mitjana anual"
/>

<Grid cols=2>
    <LineChart
        data={paro_completos}
        x=anio
        y=tasa_cobertura_pct
        xFmt="0"
        yFmt='0.0"%"'
        lineColor="#1d4ed8"
        title="Taxa de cobertura oficial de les prestacions d'atur"
    />
    <BarChart
        data={paro_gasto}
        x=anio
        y=gasto_eur_hab_real
        xFmt="0"
        yFmt='#,##0" €"'
        fillColor="#1d4ed8"
        title="Despesa en prestacions d'atur per habitant, euros de {paro_hitos[0]?.anio_base}"
    />
</Grid>

```sql paro_provincias
SELECT d.cod AS cod_prov, d.nombre AS provincia, '/ca' || t.ruta AS ruta, d.beneficiarios_por_100_parados, d.beneficiarios_por_1000_hab,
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

Per províncies, el {paro_prov_extremos[0]?.mes_num}/{paro_prov_extremos[0]?.anio_num} hi havia entre {formatNumber(paro_prov_extremos[0]?.min_v, 0)} beneficiaris per cada 100 aturats registrats a {paro_prov_extremos[0]?.prov_min} i {formatNumber(paro_prov_extremos[0]?.max_v, 0)} a {paro_prov_extremos[0]?.prov_max}. Les xifres més altes surten a les províncies turístiques, perquè els fixos discontinus cobren la prestació en temporada baixa sense comptar com a aturats registrats, i a les del subsidi i la renda agrària dels eventuals del camp (Andalusia i Extremadura).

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri de Treball i SEPE"
    title="Beneficiaris de prestacions d'atur per cada 100 aturats registrats ({paro_prov_extremos[0]?.mes_num}/{paro_prov_extremos[0]?.anio_num})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_100_parados', title: 'Per 100 aturats registrats', fmt: '0'},
        {id: 'beneficiarios_por_1000_hab', title: 'Per 1.000 habitants', fmt: '0.0'},
        {id: 'asistencial_pct', title: '% amb subsidi', fmt: '0"%"'},
        {id: 'beneficiarios', title: 'Beneficiaris', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Ministeri de Treball, Estadística de Prestacions per Desocupació (dades del SEPE). La despesa inclou les cotitzacions a la Seguretat Social que paga el SEPE. Des de novembre de 2024 les dades de subsidis són provisionals per la reforma del nivell assistencial (Reial decret llei 2/2024); la renda activa d'inserció es va extingint en integrar-se al subsidi. El mapa és elaboració pròpia (beneficiaris entre aturats registrats del mateix mes) i no equival a la taxa de cobertura oficial, que només es publica per a Espanya.</p>

## Pensions no contributives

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
SELECT p.cod AS cod_prov, p.nombre AS provincia, '/ca' || t.ruta AS ruta, p.beneficiarios_por_1000_hab, p.beneficiarios, p.pension_media_eur
FROM mother.proteccion_pnc p
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = p.cod
WHERE p.nivel = 'provincia' AND p.anio = (SELECT max(anio) FROM mother.proteccion_pnc)
ORDER BY p.beneficiarios_por_1000_hab DESC
```

Les pensions no contributives són per a majors de 65 anys o persones amb una discapacitat del 65 % o més que no han cotitzat prou i no tenen ingressos. El {pnc_hitos[0]?.anio} les cobraven {formatNumber(pnc_hitos[0]?.beneficiarios, 0)} persones de mitjana ({formatNumber(pnc_hitos[0]?.beneficiarios_por_1000_hab, 1)} per 1.000 habitants), el {formatNumber(pnc_hitos[0]?.mujeres_pct, 0)} % dones. La pensió mitjana va ser de {formatNumber(pnc_hitos[0]?.pension_media_eur, 0)} € al mes en catorze pagues; descomptada la inflació, un {formatNumber(pnc_hitos[0]?.var_real_pct, 1)} % més que el {pnc_hitos[0]?.anio_ini}.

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
        title="Beneficiaris de pensions no contributives, mitjana anual"
    />
    <LineChart
        data={pnc_es}
        x=anio
        y=pension_media_eur_real
        xFmt="0"
        yFmt='#,##0" €"'
        lineColor="#7c3aed"
        title="Pensió no contributiva mitjana, euros al mes de {pnc_hitos[0]?.anio_base}"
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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri de Treball (IMSERSO)"
    title="Beneficiaris de pensions no contributives per 1.000 habitants ({pnc_hitos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_1000_hab', title: 'Per 1.000 habitants', fmt: '0.0'},
        {id: 'beneficiarios', title: 'Beneficiaris', fmt: 'num0'},
        {id: 'pension_media_eur', title: 'Pensió mitjana (€/mes)', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Ministeri de Treball, Anuari d'Estadístiques, capítol de prestacions no contributives (dades de l'IMSERSO i de les comunitats que les gestionen). Pensió mitjana: import mensual mitjà de la nòmina entre beneficiaris, sense complements de lloguer.</p>

---

## Fonts oficials

- **[Eurostat – Protecció social (ESSPROS)](https://ec.europa.eu/eurostat/web/social-protection)**: despesa per funció ([spr_exp_func](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_func/default/table)) i per condició de recursos ([spr_exp_fol](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fol/default/table), [spr_exp_ffa](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_ffa/default/table), [spr_exp_fun](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fun/default/table), [spr_exp_fex](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fex/default/table) i les altres funcions).
- **[Eurostat – EU-SILC](https://ec.europa.eu/eurostat/web/income-and-living-conditions)**: risc de pobresa després ([ilc_li02](https://ec.europa.eu/eurostat/databrowser/view/ilc_li02/default/table)) i abans de transferències ([ilc_li09](https://ec.europa.eu/eurostat/databrowser/view/ilc_li09/default/table), [ilc_li10](https://ec.europa.eu/eurostat/databrowser/view/ilc_li10/default/table)).
- **[Seguretat Social – Estadística de l'Ingrés Mínim Vital](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/cbe2fda1-3ac7-4bc8-a5ec-06c178839e11)**: nòmines mensuals per comunitat i província.
- **[Ministeri de Treball – Estadística de Prestacions per Desocupació](https://www.mites.gob.es/es/estadisticas/prestaciones_SS_otra_proteccion/PRD/welcome.htm)**: quadres PRD-E1, PRD-E2 i PRD-7.
- **[Ministeri de Treball – Anuari d'Estadístiques](https://www.mites.gob.es/es/estadisticas/anuarios/index.htm)**: prestacions no contributives (PNC-12 i PNC-15).
- **[Ministeri de Drets Socials – Informe de Rendes Mínimes d'Inserció](https://www.dsca.gob.es/es/derechos-sociales/servicios-sociales/rentas-minimas)**: quadres 2.1 i 9.
- **[INE – Atles de Distribució de Renda de les Llars](https://www.ine.es/jaxiT3/Tabla.htm?t=53694)**: població sota llindars de renda (taula 53694).
- **SEPE – Atur registrat** (vegeu [Atur](/ca/economia/paro)), **INE – Padró** i **IPC** per a les taxes per habitant i els euros constants; **Eurostat – IPCH** per als d'altres països.
- Relacionades: [Renda, pobresa i desigualtat](/ca/sociedad/desigualdad) i [Pensions](/ca/cuentas-publicas/pensiones).

<LastRefreshed prefix="Dades actualitzades" />
