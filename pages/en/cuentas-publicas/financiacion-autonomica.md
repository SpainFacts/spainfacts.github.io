---
title: Regional financing and fiscal balances
description: "How much each Spanish region receives from the regional financing system per adjusted inhabitant and adjusted for inflation, what each fund contributes, how the ranking of regions changes, this year's advance payments, official fiscal balances and the case of the Basque Country and Navarre."
i18n_origen: dc2ecd455d69
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql fin
SELECT
    CAST(f.anio AS INTEGER) AS anio,
    f.cod_ccaa,
    f.ccaa,
    t.ruta,
    f.poblacion,
    poblacion_ajustada,
    poblacion_ajustada_pct,
    financiacion_total_meur,
    financiacion_homogenea_meur,
    financiacion_homogenea_eur_hab_aj_real,
    financiacion_homogenea_eur_hab_real,
    capacidad_tributaria_eur_hab_aj_real,
    fondo_garantia_eur_hab_aj_real,
    fondo_suficiencia_eur_hab_aj_real,
    competencias_no_homogeneas_eur_hab_aj_real,
    fondos_convergencia_eur_hab_aj_real,
    capacidad_fiscal_eur_hab_aj_real,
    diferencia_financiacion_capacidad_eur_hab_aj_real,
    indice_hab_ajustado,
    indice_hab,
    indice_capacidad_fiscal,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.financiacion_ccaa f
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = f.cod_ccaa
ORDER BY f.anio, f.cod_ccaa
```

```sql ult
SELECT * FROM ${fin} WHERE anio = (SELECT max(anio) FROM ${fin}) ORDER BY financiacion_homogenea_eur_hab_aj_real DESC
```

```sql media
SELECT
    anio,
    sum(financiacion_homogenea_eur_hab_aj_real * poblacion_ajustada) / sum(poblacion_ajustada) AS media_eur_hab_aj_real,
    sum(financiacion_total_meur) AS total_meur,
    any_value(anio_base) AS anio_base
FROM ${fin}
GROUP BY anio
ORDER BY anio
```

```sql brecha
SELECT
    CAST(anio AS INTEGER) AS anio,
    ccaa_max, max_eur_hab_aj_real, ccaa_min, min_eur_hab_aj_real,
    diferencia_eur_hab_aj_real, diferencia_pct, dispersion_indice,
    capacidad_ccaa_max, capacidad_ccaa_min, capacidad_diferencia_eur_hab_aj_real, capacidad_diferencia_pct,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.financiacion_brecha
ORDER BY anio
```

```sql brecha_lineas
SELECT anio, 'Al final del sistema (con todos los fondos)' AS serie, diferencia_eur_hab_aj_real AS diferencia FROM ${brecha}
UNION ALL
SELECT anio, 'Antes de transferencias (capacidad tributaria)', capacidad_diferencia_eur_hab_aj_real FROM ${brecha}
ORDER BY anio, serie
```

```sql hitos
SELECT
    (SELECT min(anio) FROM ${fin}) AS anio_ini,
    (SELECT max(anio) FROM ${fin}) AS anio_ult,
    (SELECT ccaa_max FROM ${brecha} ORDER BY anio DESC LIMIT 1) AS mejor,
    (SELECT indice_hab_ajustado FROM ${ult} ORDER BY indice_hab_ajustado DESC LIMIT 1) AS mejor_indice,
    (SELECT ccaa_min FROM ${brecha} ORDER BY anio DESC LIMIT 1) AS peor,
    (SELECT indice_hab_ajustado FROM ${ult} ORDER BY indice_hab_ajustado LIMIT 1) AS peor_indice,
    (SELECT financiacion_homogenea_eur_hab_aj_real FROM ${ult} ORDER BY indice_hab_ajustado LIMIT 1) AS peor_eur,
    (SELECT media_eur_hab_aj_real FROM ${media} ORDER BY anio DESC LIMIT 1) AS media_ult,
    (SELECT media_eur_hab_aj_real FROM ${media} ORDER BY anio LIMIT 1) AS media_ini,
    (SELECT total_meur FROM ${media} ORDER BY anio DESC LIMIT 1) AS total_ult,
    (SELECT diferencia_eur_hab_aj_real FROM ${brecha} ORDER BY anio DESC LIMIT 1) AS brecha_ult,
    (SELECT diferencia_pct FROM ${brecha} ORDER BY anio DESC LIMIT 1) AS brecha_pct_ult,
    (SELECT capacidad_diferencia_eur_hab_aj_real FROM ${brecha} ORDER BY anio DESC LIMIT 1) AS cap_brecha_ult,
    (SELECT max(diferencia_eur_hab_aj_real) FROM ${brecha}) AS brecha_max,
    (SELECT anio FROM ${brecha} ORDER BY diferencia_eur_hab_aj_real DESC LIMIT 1) AS brecha_max_anio,
    (SELECT min(diferencia_eur_hab_aj_real) FROM ${brecha}) AS brecha_min,
    (SELECT anio FROM ${brecha} ORDER BY diferencia_eur_hab_aj_real LIMIT 1) AS brecha_min_anio,
    (SELECT anio_base FROM ${fin} LIMIT 1) AS anio_base
```

```sql piezas
SELECT ccaa, 'Capacidad tributaria' AS pieza, 1 AS orden, capacidad_tributaria_eur_hab_aj_real AS eur FROM ${ult}
UNION ALL
SELECT ccaa, 'Fondo de Garantía', 2, fondo_garantia_eur_hab_aj_real FROM ${ult}
UNION ALL
SELECT ccaa, 'Fondo de Suficiencia (sin competencias no homogéneas)', 3, fondo_suficiencia_eur_hab_aj_real - competencias_no_homogeneas_eur_hab_aj_real FROM ${ult}
UNION ALL
SELECT ccaa, 'Fondos de convergencia', 4, fondos_convergencia_eur_hab_aj_real FROM ${ult}
ORDER BY orden, eur DESC
```

```sql etapas_ult
SELECT
    e1.ccaa,
    e1.puesto AS puesto_capacidad,
    e2.puesto AS puesto_garantia,
    e3.puesto AS puesto_suficiencia,
    e4.puesto AS puesto_final,
    e1.puesto - e4.puesto AS puestos_ganados,
    e1.indice AS indice_capacidad,
    e4.indice AS indice_final,
    e4.eur_hab_aj_real AS eur_final
FROM mother.financiacion_etapas e1
JOIN mother.financiacion_etapas e2 ON e2.anio = e1.anio AND e2.cod_ccaa = e1.cod_ccaa AND e2.etapa_orden = 2
JOIN mother.financiacion_etapas e3 ON e3.anio = e1.anio AND e3.cod_ccaa = e1.cod_ccaa AND e3.etapa_orden = 3
JOIN mother.financiacion_etapas e4 ON e4.anio = e1.anio AND e4.cod_ccaa = e1.cod_ccaa AND e4.etapa_orden = 4
WHERE e1.etapa_orden = 1 AND e1.anio = (SELECT max(anio) FROM mother.financiacion_etapas)
ORDER BY e4.puesto
```

```sql etapas_indice
SELECT ccaa, etapa, etapa_orden, indice
FROM mother.financiacion_etapas
WHERE anio = (SELECT max(anio) FROM mother.financiacion_etapas)
ORDER BY etapa_orden, ccaa
```

```sql etapas_extremos
SELECT
    (SELECT ccaa FROM ${etapas_ult} ORDER BY puestos_ganados DESC LIMIT 1) AS gana,
    (SELECT puestos_ganados FROM ${etapas_ult} ORDER BY puestos_ganados DESC LIMIT 1) AS gana_n,
    (SELECT ccaa FROM ${etapas_ult} ORDER BY puestos_ganados LIMIT 1) AS pierde,
    (SELECT -puestos_ganados FROM ${etapas_ult} ORDER BY puestos_ganados LIMIT 1) AS pierde_n,
    (SELECT ccaa FROM ${etapas_ult} ORDER BY puesto_capacidad LIMIT 1) AS cap_primera,
    (SELECT puesto_final FROM ${etapas_ult} ORDER BY puesto_capacidad LIMIT 1) AS cap_primera_final
```

```sql indices_serie
SELECT anio, ccaa, indice_hab_ajustado FROM ${fin} ORDER BY anio, ccaa
```

```sql lista_ccaa
SELECT DISTINCT cod_ccaa, ccaa FROM ${fin} ORDER BY ccaa
```

<Dropdown name=ccaa data={lista_ccaa} value=cod_ccaa label=ccaa title="Region" defaultValue="10" />

```sql una_ccaa
SELECT anio, 'Esta comunidad' AS serie, financiacion_homogenea_eur_hab_aj_real AS eur FROM ${fin} WHERE cod_ccaa = '${inputs.ccaa.value}'
UNION ALL
SELECT anio, 'Media de las 15 comunidades', media_eur_hab_aj_real FROM ${media}
ORDER BY anio, serie
```

```sql una_ccaa_nombre
SELECT ccaa, indice_hab_ajustado, financiacion_homogenea_eur_hab_aj_real AS eur, anio
FROM ${fin} WHERE cod_ccaa = '${inputs.ccaa.value}' ORDER BY anio DESC LIMIT 1
```

```sql aporta
SELECT ccaa, 'Capacidad fiscal (lo que recaudan sus tributos cedidos)' AS serie, capacidad_fiscal_eur_hab_aj_real AS eur FROM ${ult}
UNION ALL
SELECT ccaa, 'Financiación recibida', financiacion_homogenea_eur_hab_aj_real FROM ${ult}
ORDER BY serie, eur DESC
```

```sql aporta_extremos
SELECT
    (SELECT ccaa FROM ${ult} ORDER BY diferencia_financiacion_capacidad_eur_hab_aj_real LIMIT 1) AS menos,
    (SELECT diferencia_financiacion_capacidad_eur_hab_aj_real FROM ${ult} ORDER BY diferencia_financiacion_capacidad_eur_hab_aj_real LIMIT 1) AS menos_eur,
    (SELECT ccaa FROM ${ult} ORDER BY diferencia_financiacion_capacidad_eur_hab_aj_real DESC LIMIT 1) AS mas,
    (SELECT diferencia_financiacion_capacidad_eur_hab_aj_real FROM ${ult} ORDER BY diferencia_financiacion_capacidad_eur_hab_aj_real DESC LIMIT 1) AS mas_eur,
    (SELECT count(*) FROM ${ult} WHERE diferencia_financiacion_capacidad_eur_hab_aj_real < 0) AS n_negativas
```

```sql entregas
SELECT
    CAST(anio AS INTEGER) AS anio,
    cod_ccaa,
    ccaa,
    total_meur,
    poblacion,
    total_eur_hab_real,
    impuestos_cedidos_eur_hab_real,
    fondo_garantia_eur_hab_real,
    fondo_suficiencia_eur_hab_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.financiacion_entregas_cuenta
ORDER BY anio, cod_ccaa
```

```sql entregas_ult
SELECT * FROM ${entregas} WHERE anio = (SELECT max(anio) FROM ${entregas}) ORDER BY total_eur_hab_real DESC
```

```sql entregas_serie
SELECT
    anio,
    sum(total_eur_hab_real * poblacion) / sum(poblacion) AS media_eur_hab_real,
    sum(total_meur) AS total_meur
FROM ${entregas}
GROUP BY anio
ORDER BY anio
```

```sql balanzas
SELECT
    CAST(anio AS INTEGER) AS anio,
    cod_ccaa,
    ccaa,
    saldo_meur,
    saldo_pct_pib,
    saldo_eur_hab,
    saldo_eur_hab_real,
    saldo_ingresos_eur_hab,
    saldo_gasto_eur_hab,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.financiacion_balanzas
ORDER BY anio, cod_ccaa
```

```sql balanzas_ult
SELECT * FROM ${balanzas} WHERE anio = (SELECT max(anio) FROM ${balanzas}) ORDER BY saldo_eur_hab_real
```

```sql balanzas_comp
SELECT ccaa, 'Por los impuestos que paga' AS componente, saldo_ingresos_eur_hab AS eur FROM ${balanzas_ult}
UNION ALL
SELECT ccaa, 'Por el gasto público que recibe', saldo_gasto_eur_hab FROM ${balanzas_ult}
ORDER BY componente, eur
```

```sql balanzas_serie
SELECT anio, ccaa, saldo_pct_pib FROM ${balanzas} ORDER BY anio, ccaa
```

```sql balanzas_hitos
SELECT
    (SELECT max(anio) FROM ${balanzas}) AS anio,
    (SELECT ccaa FROM ${balanzas_ult} ORDER BY saldo_eur_hab LIMIT 1) AS mas_aporta,
    (SELECT saldo_eur_hab FROM ${balanzas_ult} ORDER BY saldo_eur_hab LIMIT 1) AS mas_aporta_eur,
    (SELECT saldo_pct_pib FROM ${balanzas_ult} ORDER BY saldo_eur_hab LIMIT 1) AS mas_aporta_pib,
    (SELECT ccaa FROM ${balanzas_ult} ORDER BY saldo_eur_hab DESC LIMIT 1) AS mas_recibe,
    (SELECT saldo_eur_hab FROM ${balanzas_ult} ORDER BY saldo_eur_hab DESC LIMIT 1) AS mas_recibe_eur,
    (SELECT saldo_pct_pib FROM ${balanzas_ult} ORDER BY saldo_eur_hab DESC LIMIT 1) AS mas_recibe_pib,
    (SELECT count(*) FROM ${balanzas_ult} WHERE saldo_meur < 0) AS n_aportan,
    (SELECT saldo_eur_hab FROM ${balanzas_ult} WHERE cod_ccaa = '16') AS pv_eur
```

```sql forales
SELECT
    CAST(anio AS INTEGER) AS anio,
    cod_ccaa,
    ccaa,
    es_foral,
    CASE WHEN es_foral THEN 'Régimen foral' ELSE 'Régimen común' END AS regimen,
    cupo_aportacion_eur_hab,
    cupo_aportacion_eur_hab_real,
    financiacion_igual_esfuerzo_eur_hab,
    financiacion_igual_esfuerzo_eur_hab_real,
    financiacion_observada_eur_hab,
    indice_hab_ajustado_igual_esfuerzo,
    indice_hab_ajustado_observada,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.financiacion_homogenea_scpt
ORDER BY anio, cod_ccaa
```

```sql forales_ult
SELECT * FROM ${forales} WHERE anio = (SELECT max(anio) FROM ${forales}) ORDER BY indice_hab_ajustado_igual_esfuerzo DESC
```

```sql forales_cupo
SELECT anio, ccaa, -cupo_aportacion_eur_hab_real AS cupo_eur_hab_real FROM ${forales} WHERE es_foral ORDER BY anio, ccaa
```

```sql forales_hitos
SELECT
    (SELECT max(anio) FROM ${forales}) AS anio,
    (SELECT indice_hab_ajustado_igual_esfuerzo FROM ${forales_ult} WHERE cod_ccaa = '16') AS pv_indice,
    (SELECT indice_hab_ajustado_igual_esfuerzo FROM ${forales_ult} WHERE cod_ccaa = '15') AS na_indice,
    (SELECT -cupo_aportacion_eur_hab FROM ${forales_ult} WHERE cod_ccaa = '16') AS pv_cupo,
    (SELECT -cupo_aportacion_eur_hab FROM ${forales_ult} WHERE cod_ccaa = '15') AS na_aportacion
```

# 💶 Regional financing and fiscal balances

Spain's regions run health care, education and social services, and most of their money is not set by them: it comes from the **regional financing system**, which shares out ceded taxes and several State funds. This page shows how much each of the 15 **common-regime** regions receives (all except the Basque Country and Navarre, which collect their own taxes and pay the State a quota or contribution) **per adjusted inhabitant**, the population corrected for age, dispersion and area that the law uses to measure what services cost. Figures are in **{hitos[0]?.anio_base} euros, adjusted for inflation**.

<Grid cols=4>
    <KpiCard
        title="Average financing per adjusted inhabitant"
        value={hitos[0]?.media_ult}
        formattedValue="{formatNumber(hitos[0]?.media_ult, 0)} €"
        period="{hitos[0]?.anio_ult}, latest settlement · {hitos[0]?.anio_base} euros · {formatNumber(hitos[0]?.total_ult / 1000, 1)} billion in total"
        direction="positive-up"
        source="Ministry of Finance"
        sparklineData={media.map(d => ({...d, y: d.media_eur_hab_aj_real}))}
    />
    <KpiCard
        title="Worst financed"
        value={hitos[0]?.peor_indice}
        formattedValue="{hitos[0]?.peor}"
        period="{hitos[0]?.anio_ult} · index {formatNumber(hitos[0]?.peor_indice, 1)} (average = 100) · €{formatNumber(hitos[0]?.peor_eur, 0)} per adjusted inhabitant"
        source="Ministry of Finance"
    />
    <KpiCard
        title="Gap between best and worst"
        value={hitos[0]?.brecha_ult}
        formattedValue="{formatNumber(hitos[0]?.brecha_ult, 0)} €"
        period="{hitos[0]?.anio_ult} · per adjusted inhabitant, {hitos[0]?.mejor} vs {hitos[0]?.peor} · own calculation"
        direction="positive-down"
        source="Own calculation with Ministry of Finance data"
        sparklineData={brecha.map(d => ({...d, y: d.diferencia_eur_hab_aj_real}))}
    />
    <KpiCard
        title="Advance payments for {entregas_ult[0]?.anio}"
        value={entregas_serie.slice(-1)[0]?.media_eur_hab_real}
        formattedValue="€{formatNumber(entregas_serie.slice(-1)[0]?.media_eur_hab_real, 0)} per inhabitant"
        period="{formatNumber(entregas_serie.slice(-1)[0]?.total_meur / 1000, 1)} billion advanced to the 15 regions · {entregas_ult[0]?.anio_base} euros"
        source="Ministry of Finance"
        sparklineData={entregas_serie.map(d => ({...d, y: d.media_eur_hab_real}))}
    />
</Grid>

## Which region receives most per adjusted inhabitant?

In {hitos[0]?.anio_ult}, the latest year settled, the best-financed region was {hitos[0]?.mejor}, with an index of {formatNumber(hitos[0]?.mejor_indice, 1)} (average of the 15 = 100). In last place: {hitos[0]?.peor}, with {formatNumber(hitos[0]?.peor_indice, 1)}. When several tie, it is because the Competitiveness Fund lifts them all to the same level. The figure is **financing for homogeneous powers**: what some regions receive for services the others do not have (regional police, prisons, traffic) is removed, to compare like with like. Each year's settlement is published two and a half years later.

<BarChart
    data={ult}
    x=ccaa
    y=financiacion_homogenea_eur_hab_aj_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#0f766e']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Financing per adjusted inhabitant in {hitos[0]?.anio_ult} ({hitos[0]?.anio_base} euros)"
/>

<MapaEspana
    data={ult}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod_ccaa"
    value="indice_hab_ajustado"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fef3c7', '#5eead4', '#0f766e']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: Ministry of Finance"
    title="Financing index per adjusted inhabitant, {hitos[0]?.anio_ult} (average = 100; excluding the Basque Country and Navarre)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'indice_hab_ajustado', title: 'Index (average = 100)', fmt: 'num1'},
        {id: 'financiacion_homogenea_eur_hab_aj_real', title: '€ per adjusted inhabitant', fmt: '#,##0" €"'},
        {id: 'indice_hab', title: 'Index per unadjusted inhabitant', fmt: 'num1'}
    ]}
/>

Per unadjusted inhabitant the order changes somewhat: regions with more older people, more area or a more scattered population have an adjusted population larger than the registered one and look better per inhabitant than per adjusted inhabitant.

<DataTable data={ult} rows=all link=ruta>
    <Column id=ccaa title="Region" />
    <Column id=financiacion_homogenea_eur_hab_aj_real title="€ per adj. inhabitant" fmt='#,##0' />
    <Column id=indice_hab_ajustado title="Index per adj. inhabitant" fmt='0.0' contentType=colorscale colorScale=positive />
    <Column id=financiacion_homogenea_eur_hab_real title="€ per inhabitant" fmt='#,##0' />
    <Column id=indice_hab title="Index per inhabitant" fmt='0.0' />
    <Column id=poblacion_ajustada_pct title="Adj. pop. / register (%)" fmt='0.0' />
    <Column id=financiacion_total_meur title="Total (€ million)" fmt='#,##0' />
</DataTable>

## Where does the money come from?

Each region receives four pieces. **Tax capacity** is the ceded taxes (half of income tax and VAT, part of excise duties, wealth, inheritance and transfer taxes...) calculated under State rules, without the rises or cuts each regional government has approved. The **Guarantee Fund** levels things out: all put in 75% of those taxes, the State adds a share, and it is shared out by adjusted population, so regions with more revenue have it negative. The **Sufficiency Fund** closes the gap with what each received before 2009 and pays for powers only some have. The **convergence funds** (Competitiveness and Cooperation) are added afterwards.

<BarChart
    data={piezas}
    x=ccaa
    y=eur
    series=pieza
    type=stacked
    swapXY=true
    yFmt='#,##0" €"'
    seriesColors={{'Capacidad tributaria': '#1d4ed8', 'Fondo de Garantía': '#0f766e', 'Fondo de Suficiencia (sin competencias no homogéneas)': '#f59e0b', 'Fondos de convergencia': '#a855f7'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Pieces of financing per adjusted inhabitant, {hitos[0]?.anio_ult} ({hitos[0]?.anio_base} euros)"
/>

The Canary Islands have the lowest tax capacity because the IGIC (their own sales tax) and the revenue of their special tax regime are outside the system; a larger Guarantee Fund makes up for it.

## How the ranking changes with each fund

**Own calculation.** Rank of each region (1 = the one receiving most per adjusted inhabitant) as the pieces of the system are added in {hitos[0]?.anio_ult}. {etapas_extremos[0]?.cap_primera} is first by tax capacity and ends in position {etapas_extremos[0]?.cap_primera_final}. {etapas_extremos[0]?.gana} gains the most places between start and finish ({etapas_extremos[0]?.gana_n}) and {etapas_extremos[0]?.pierde} loses the most ({etapas_extremos[0]?.pierde_n}). The method is in [docs/elaboracion-propia/financiacion.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/financiacion.md) (in Spanish).

<DataTable data={etapas_ult} rows=all>
    <Column id=ccaa title="Region" />
    <Column id=puesto_capacidad title="1. Tax capacity" fmt='0' />
    <Column id=puesto_garantia title="2. + Guarantee Fund" fmt='0' />
    <Column id=puesto_suficiencia title="3. + Sufficiency Fund" fmt='0' />
    <Column id=puesto_final title="4. + Convergence (final)" fmt='0' />
    <Column id=puestos_ganados title="Places gained" fmt='0' contentType=colorscale colorScale=positive />
    <Column id=indice_capacidad title="Index at start" fmt='0.0' />
    <Column id=indice_final title="Final index" fmt='0.0' />
</DataTable>

<LineChart
    data={etapas_indice}
    x=etapa
    y=indice
    series=ccaa
    sort=false
    yFmt='0'
    yAxisTitle="index (average = 100)"
    startingAtZero={false}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Index of each region at each stage of the system, {hitos[0]?.anio_ult}"
/>

## The gap between the best- and worst-financed region

**Own calculation.** Before any transfer, the region with the most and the one with the least tax capacity per adjusted inhabitant were €{formatNumber(hitos[0]?.cap_brecha_ult, 0)} apart in {hitos[0]?.anio_ult}. At the end of the system, €{formatNumber(hitos[0]?.brecha_ult, 0)} separate the best- and worst-financed ({formatNumber(hitos[0]?.brecha_pct_ult, 0)}% more). Since {hitos[0]?.anio_ini}, the largest final gap was €{formatNumber(hitos[0]?.brecha_max, 0)} in {hitos[0]?.brecha_max_anio} and the smallest €{formatNumber(hitos[0]?.brecha_min, 0)} in {hitos[0]?.brecha_min_anio}, all in {hitos[0]?.anio_base} euros.

<LineChart
    data={brecha_lineas}
    x=anio
    y=diferencia
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per adjusted inhabitant"
    seriesColors={{'Al final del sistema (con todos los fondos)': '#0f766e', 'Antes de transferencias (capacidad tributaria)': '#94a3b8'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Gap between the region receiving most and least per adjusted inhabitant ({hitos[0]?.anio_base} euros)"
/>

<DataTable data={brecha} rows=all>
    <Column id=anio title="Year" fmt='0' />
    <Column id=ccaa_max title="Best financed" />
    <Column id=max_eur_hab_aj_real title="€ per adj. inh." fmt='#,##0' />
    <Column id=ccaa_min title="Worst financed" />
    <Column id=min_eur_hab_aj_real title="€ per adj. inh." fmt='#,##0' />
    <Column id=diferencia_eur_hab_aj_real title="Gap (€)" fmt='#,##0' />
    <Column id=diferencia_pct title="Gap (%)" fmt='0.0' />
</DataTable>

## Each region's series

Financing index per adjusted inhabitant of the 15 regions since {hitos[0]?.anio_ini} (average of each year = 100). The years 2009 to 2014 come from the Ministry's PDF tables, and 2009 was a transition year for the model.

<LineChart
    data={indices_serie}
    x=anio
    y=indice_hab_ajustado
    series=ccaa
    xFmt='0'
    yFmt='0'
    yAxisTitle="index (average = 100)"
    startingAtZero={false}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Financing index per adjusted inhabitant (average of the 15 = 100)"
/>

Choose a region to see its financing per adjusted inhabitant against the average, with changes of regional government. In {una_ccaa_nombre[0]?.anio}, {una_ccaa_nombre[0]?.ccaa} received €{formatNumber(una_ccaa_nombre[0]?.eur, 0)} per adjusted inhabitant, index {formatNumber(una_ccaa_nombre[0]?.indice_hab_ajustado, 1)}.

<LineChart
    data={una_ccaa}
    x=anio
    y=eur
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per adjusted inhabitant"
    startingAtZero={false}
    seriesColors={{'Esta comunidad': '#0f766e', 'Media de las 15 comunidades': '#94a3b8'}}
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="{una_ccaa_nombre[0]?.ccaa}: financing per adjusted inhabitant ({hitos[0]?.anio_base} euros)"
/>

## Does each region receive more or less than its taxes raise?

**Fiscal capacity** is what each region's ceded taxes would raise under State rules: what it contributes to the system. Against it, the financing it finally receives. The State puts in its own resources, so almost all receive more than they contribute; in {hitos[0]?.anio_ult}, {aporta_extremos[0]?.n_negativas} received less. The largest negative difference is that of {aporta_extremos[0]?.menos} (€{formatNumber(aporta_extremos[0]?.menos_eur, 0)} per adjusted inhabitant) and the largest positive one that of {aporta_extremos[0]?.mas} (€{formatNumber(aporta_extremos[0]?.mas_eur, 0)}).

<BarChart
    data={aporta}
    x=ccaa
    y=eur
    series=serie
    type=grouped
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{'Capacidad fiscal (lo que recaudan sus tributos cedidos)': '#94a3b8', 'Financiación recibida': '#0f766e'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Fiscal capacity and financing per adjusted inhabitant, {hitos[0]?.anio_ult} ({hitos[0]?.anio_base} euros)"
/>

## Advance payments for {entregas_ult[0]?.anio}

Until the settlement arrives, the State advances the regions an **advance payment** each month, calculated with revenue forecasts; two years later the difference is settled. For {entregas_ult[0]?.anio} they total €{formatNumber(entregas_serie.slice(-1)[0]?.total_meur / 1000, 1)} billion, €{formatNumber(entregas_serie.slice(-1)[0]?.media_eur_hab_real, 0)} per inhabitant on average. Per registered inhabitant, unadjusted. They are not comparable with the financing in the previous sections: advance payments only cover the taxes that are settled (income tax, VAT and excise duties) and the Guarantee and Sufficiency funds, without the taxes each region collects directly or the convergence funds.

<BarChart
    data={entregas_ult}
    x=ccaa
    y=total_eur_hab_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Advance payments for {entregas_ult[0]?.anio} per inhabitant ({entregas_ult[0]?.anio_base} euros)"
/>

<BarChart
    data={entregas_serie}
    x=anio
    y=media_eur_hab_real
    xFmt='0'
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8']}
    title="Advance payments per inhabitant, average of the 15 regions ({entregas_ult[0]?.anio_base} euros)"
/>

## Fiscal balances: what each region pays in and gets back

Fiscal balances measure, for all public administrations together (State, Social Security, regions, municipalities and the European Union), what the residents of each region pay in taxes and what they receive in public spending. The only official ones are those of the Ministry of Finance's **Territorialised Public Accounts System** (SCPT), published only for **2011 to 2014**, using the **burden-benefit** approach (the Ministry does not calculate the monetary-flow one). The balance is **relative**: it compares each region with the Spanish average, so the State deficit does not count and the total is zero. Positive, it receives more than the average; negative, it contributes more.

In {balanzas_hitos[0]?.anio}, {balanzas_hitos[0]?.n_aportan} regions paid in more than they received. The largest net contributor, {balanzas_hitos[0]?.mas_aporta}: €{formatNumber(balanzas_hitos[0]?.mas_aporta_eur, 0)} per inhabitant, {formatNumber(balanzas_hitos[0]?.mas_aporta_pib, 1)}% of its GDP. The largest net recipient, {balanzas_hitos[0]?.mas_recibe}: €{formatNumber(balanzas_hitos[0]?.mas_recibe_eur, 0)} per inhabitant ({formatNumber(balanzas_hitos[0]?.mas_recibe_pib, 1)}% of GDP). The Basque Country, despite its high income, had a positive balance (€{formatNumber(balanzas_hitos[0]?.pv_eur, 0)} per inhabitant).

<BarChart
    data={balanzas_ult}
    x=ccaa
    y=saldo_eur_hab_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Relative fiscal balance per inhabitant in {balanzas_hitos[0]?.anio} ({balanzas_ult[0]?.anio_base} euros; positive = receives more than it pays in)"
/>

<BarChart
    data={balanzas_comp}
    x=ccaa
    y=eur
    series=componente
    type=stacked
    swapXY=true
    yFmt='#,##0" €"'
    seriesColors={{'Por los impuestos que paga': '#94a3b8', 'Por el gasto público que recibe': '#0f766e'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Where each region's balance comes from in {balanzas_hitos[0]?.anio} (current euros per inhabitant)"
/>

<LineChart
    data={balanzas_serie}
    x=anio
    y=saldo_pct_pib
    series=ccaa
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of regional GDP"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Relative fiscal balance as % of each region's GDP, 2011-2014"
/>

## The Basque Country and Navarre

The foral regions collect almost all taxes in their territory and pay the State a **quota** (cupo, Basque Country) or a **contribution** (aportación, Navarre) for the services the State provides there. The Ministry does not publish an annual series of those payments per inhabitant; the only official comparison with the rest is that of the Territorialised Public Accounts System, which subtracts the quota and homogenises powers. In {forales_hitos[0]?.anio}, the Basque Country had a financing index per adjusted inhabitant at equal fiscal effort of {formatNumber(forales_hitos[0]?.pv_indice, 0)} and Navarre of {formatNumber(forales_hitos[0]?.na_indice, 0)}, with the common-regime average at 100. The Basque quota amounted to €{formatNumber(forales_hitos[0]?.pv_cupo, 0)} per inhabitant and Navarre's contribution to €{formatNumber(forales_hitos[0]?.na_aportacion, 0)}.

<BarChart
    data={forales_ult}
    x=ccaa
    y=indice_hab_ajustado_igual_esfuerzo
    series=regimen
    swapXY=true
    sort=false
    yFmt='0'
    seriesColors={{'Régimen foral': '#b91c1c', 'Régimen común': '#94a3b8'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Financing index per adjusted inhabitant, {forales_hitos[0]?.anio} (common regime = 100), according to the territorialised accounts"
/>

<BarChart
    data={forales_cupo}
    x=anio
    y=cupo_eur_hab_real
    series=ccaa
    type=grouped
    xFmt='0'
    yFmt='#,##0" €"'
    colorPalette={['#b91c1c', '#f59e0b']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Quota and contribution to the State per inhabitant ({forales[0]?.anio_base} euros); years with official data"
/>

These SCPT figures use a cash basis and do not include earmarked fees, so they do not exactly match the system settlement in the previous sections. 2013 is not shown because only a chart was published for that year.

More on each region's accounts in [Spending](/en/cuentas-publicas/gastos) and [Revenue](/en/cuentas-publicas/ingresos).

---

**Sources:** [Ministry of Finance, reports on the final financing of the autonomous communities](https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas2.aspx) (settlement tables, Excel since 2015 and PDF for 2009-2014: adjusted population, tax resources under State rules, Guarantee Fund, Sufficiency Fund, convergence funds, non-homogeneous powers and fiscal capacity); [Ministry of Finance, advance payments](https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas1.aspx) (since 2020; the current year with the latest update); Ministry of Finance, Territorialised Public Accounts System: reports for [2011](https://www.hacienda.gob.es/CDI/Cuentas%20Territorializadas/SCPT%202011%20Informe.pdf), [2012](https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/scpt%202012%20informe.pdf), [2013 (presentation)](https://www.hacienda.gob.es/CDI/Cuentas%20Territorializadas/Presentaci%C3%B3n%20SCPT%202013.pdf) and [2014](https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/informe_ministerio_scpt_2014.pdf); [INE, municipal register](https://www.ine.es/jaxiT3/Tabla.htm?t=2853) for advance payments per inhabitant. Euros deflated with the INE general CPI. **Own calculation:** stages of the system and gap between the best- and worst-financed region ([method](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/financiacion.md)). The Basque Country, Navarre, Ceuta and Melilla are not in the system settlement; Ceuta and Melilla are not in the fiscal balances either, because the SCPT gives them together.
