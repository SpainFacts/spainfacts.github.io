---
title: Finançament autonòmic i balances fiscals
description: "Quant rep cada comunitat autònoma del sistema de finançament per habitant ajustat i descomptada la inflació, què hi posa cada fons, com canvia l'ordre de les comunitats, lliuraments a compte de l'any, balances fiscals oficials i el cas del País Basc i Navarra."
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

<Dropdown name=ccaa data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunitat" defaultValue="10" />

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

# 💶 Finançament autonòmic i balances fiscals

Les comunitats autònomes gestionen la sanitat, l'educació i els serveis socials, i la major part dels seus diners no els decideixen elles: arriben del **sistema de finançament autonòmic**, que reparteix els impostos cedits i diversos fons de l'Estat. Aquesta pàgina mostra quant rep cadascuna de les 15 comunitats de **règim comú** (totes menys el País Basc i Navarra, que recapten els seus propis impostos i paguen a l'Estat un quota o aportació) **per habitant ajustat**, la població corregida per l'edat, la dispersió i la superfície que fa servir la llei per mesurar el que costa prestar els serveis. Les xifres són en **euros del {hitos[0]?.anio_base}, descomptada la inflació**.

<Grid cols=4>
    <KpiCard
        title="Finançament mitjà per habitant ajustat"
        value={hitos[0]?.media_ult}
        formattedValue="{formatNumber(hitos[0]?.media_ult, 0)} €"
        period="{hitos[0]?.anio_ult}, última liquidació · euros del {hitos[0]?.anio_base} · {formatNumber(hitos[0]?.total_ult / 1000, 1)} mil milions en total"
        direction="positive-up"
        source="Ministeri d'Hisenda"
        sparklineData={media.map(d => ({...d, y: d.media_eur_hab_aj_real}))}
    />
    <KpiCard
        title="Pitjor finançada"
        value={hitos[0]?.peor_indice}
        formattedValue="{hitos[0]?.peor}"
        period="{hitos[0]?.anio_ult} · índex {formatNumber(hitos[0]?.peor_indice, 1)} (mitjana = 100) · {formatNumber(hitos[0]?.peor_eur, 0)} € per habitant ajustat"
        source="Ministeri d'Hisenda"
    />
    <KpiCard
        title="Distància entre la millor i la pitjor"
        value={hitos[0]?.brecha_ult}
        formattedValue="{formatNumber(hitos[0]?.brecha_ult, 0)} €"
        period="{hitos[0]?.anio_ult} · per habitant ajustat, {hitos[0]?.mejor} davant {hitos[0]?.peor} · elaboració pròpia"
        direction="positive-down"
        source="Elaboració pròpia amb dades d'Hisenda"
        sparklineData={brecha.map(d => ({...d, y: d.diferencia_eur_hab_aj_real}))}
    />
    <KpiCard
        title="Lliuraments a compte del {entregas_ult[0]?.anio}"
        value={entregas_serie.slice(-1)[0]?.media_eur_hab_real}
        formattedValue="{formatNumber(entregas_serie.slice(-1)[0]?.media_eur_hab_real, 0)} € per habitant"
        period="{formatNumber(entregas_serie.slice(-1)[0]?.total_meur / 1000, 1)} mil milions avançats a les 15 comunitats · euros del {entregas_ult[0]?.anio_base}"
        source="Ministeri d'Hisenda"
        sparklineData={entregas_serie.map(d => ({...d, y: d.media_eur_hab_real}))}
    />
</Grid>

## Quina comunitat rep més per habitant ajustat?

El {hitos[0]?.anio_ult}, últim any liquidat, la comunitat més ben finançada va ser {hitos[0]?.mejor}, amb un índex de {formatNumber(hitos[0]?.mejor_indice, 1)} (mitjana de les 15 = 100). A l'últim lloc: {hitos[0]?.peor}, amb {formatNumber(hitos[0]?.peor_indice, 1)}. Quan n'empaten diverses és perquè el Fons de Competitivitat les puja totes fins al mateix nivell. La xifra és el **finançament a competències homogènies**: es treu el que algunes comunitats reben per serveis que les altres no tenen (policia autonòmica, presons, trànsit), per comparar el mateix amb el mateix. La liquidació de cada any es publica dos anys i mig després.

<BarChart
    data={ult}
    x=ccaa
    y=financiacion_homogenea_eur_hab_aj_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#0f766e']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Finançament per habitant ajustat el {hitos[0]?.anio_ult} (euros del {hitos[0]?.anio_base})"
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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: Ministeri d'Hisenda"
    title="Índex de finançament per habitant ajustat, {hitos[0]?.anio_ult} (mitjana = 100; sense el País Basc ni Navarra)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'indice_hab_ajustado', title: 'Índex (mitjana = 100)', fmt: 'num1'},
        {id: 'financiacion_homogenea_eur_hab_aj_real', title: '€ per habitant ajustat', fmt: '#,##0" €"'},
        {id: 'indice_hab', title: 'Índex per habitant sense ajustar', fmt: 'num1'}
    ]}
/>

Per habitant sense ajustar l'ordre canvia una mica: les comunitats amb més gent gran, més superfície o població més dispersa tenen una població ajustada més gran que la del padró i surten millor per habitant que per habitant ajustat.

<DataTable data={ult} rows=all link=ruta>
    <Column id=ccaa title="Comunitat" />
    <Column id=financiacion_homogenea_eur_hab_aj_real title="€ per hab. ajustat" fmt='#,##0' />
    <Column id=indice_hab_ajustado title="Índex per hab. ajustat" fmt='0.0' contentType=colorscale colorScale=positive />
    <Column id=financiacion_homogenea_eur_hab_real title="€ per habitant" fmt='#,##0' />
    <Column id=indice_hab title="Índex per habitant" fmt='0.0' />
    <Column id=poblacion_ajustada_pct title="Pobl. ajustada / padró (%)" fmt='0.0' />
    <Column id=financiacion_total_meur title="Total (milions d'€)" fmt='#,##0' />
</DataTable>

## D'on surten els diners?

Cada comunitat rep quatre peces. La **capacitat tributària** són els impostos cedits (la meitat de l'IRPF i de l'IVA, part dels especials, Patrimoni, Successions, Transmissions...) calculats amb la normativa estatal, sense les pujades o rebaixes que hagi aprovat cada govern autonòmic. El **Fons de Garantia** anivella: totes hi posen el 75 % d'aquests impostos, l'Estat hi afegeix una part i es reparteix per població ajustada, de manera que les comunitats amb més recaptació el tenen negatiu. El **Fons de Suficiència** tanca la diferència amb el que rebia cadascuna abans del 2009 i paga les competències que només tenen algunes. Els **fons de convergència** (Competitivitat i Cooperació) s'afegeixen després.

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
    title="Peces del finançament per habitant ajustat, {hitos[0]?.anio_ult} (euros del {hitos[0]?.anio_base})"
/>

Canàries té la capacitat tributària més baixa perquè l'IGIC i els recursos del seu règim fiscal propi queden fora del sistema; ho compensa amb un Fons de Garantia més gran.

## Com canvia l'ordre amb cada fons

**Elaboració pròpia.** Lloc de cada comunitat (1 = la que més rep per habitant ajustat) a mesura que se sumen les peces del sistema el {hitos[0]?.anio_ult}. {etapas_extremos[0]?.cap_primera} és la primera per capacitat tributària i acaba al lloc {etapas_extremos[0]?.cap_primera_final}. {etapas_extremos[0]?.gana} és la que guanya més llocs entre el principi i el final ({etapas_extremos[0]?.gana_n}) i {etapas_extremos[0]?.pierde} la que en perd més ({etapas_extremos[0]?.pierde_n}). El mètode és a [docs/elaboracion-propia/financiacion.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/financiacion.md) (en castellà).

<DataTable data={etapas_ult} rows=all>
    <Column id=ccaa title="Comunitat" />
    <Column id=puesto_capacidad title="1. Capacitat tributària" fmt='0' />
    <Column id=puesto_garantia title="2. + Fons de Garantia" fmt='0' />
    <Column id=puesto_suficiencia title="3. + Fons de Suficiència" fmt='0' />
    <Column id=puesto_final title="4. + Convergència (final)" fmt='0' />
    <Column id=puestos_ganados title="Llocs guanyats" fmt='0' contentType=colorscale colorScale=positive />
    <Column id=indice_capacidad title="Índex a l'inici" fmt='0.0' />
    <Column id=indice_final title="Índex final" fmt='0.0' />
</DataTable>

<LineChart
    data={etapas_indice}
    x=etapa
    y=indice
    series=ccaa
    sort=false
    yFmt='0'
    yAxisTitle="índex (mitjana = 100)"
    startingAtZero={false}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Índex de cada comunitat a cada etapa del sistema, {hitos[0]?.anio_ult}"
/>

## La distància entre la més ben i la pitjor finançada

**Elaboració pròpia.** Abans de qualsevol transferència, entre la comunitat amb més i la de menys capacitat tributària per habitant ajustat hi havia el {hitos[0]?.anio_ult} {formatNumber(hitos[0]?.cap_brecha_ult, 0)} € de diferència. Al final del sistema, entre la més ben i la pitjor finançada queden {formatNumber(hitos[0]?.brecha_ult, 0)} € (un {formatNumber(hitos[0]?.brecha_pct_ult, 0)} % més). Des del {hitos[0]?.anio_ini}, la distància final més alta va ser de {formatNumber(hitos[0]?.brecha_max, 0)} € el {hitos[0]?.brecha_max_anio} i la més baixa de {formatNumber(hitos[0]?.brecha_min, 0)} € el {hitos[0]?.brecha_min_anio}, tot en euros del {hitos[0]?.anio_base}.

<LineChart
    data={brecha_lineas}
    x=anio
    y=diferencia
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant ajustat"
    seriesColors={{'Al final del sistema (con todos los fondos)': '#0f766e', 'Antes de transferencias (capacidad tributaria)': '#94a3b8'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Diferència entre la comunitat que més i la que menys rep per habitant ajustat (euros del {hitos[0]?.anio_base})"
/>

<DataTable data={brecha} rows=all>
    <Column id=anio title="Any" fmt='0' />
    <Column id=ccaa_max title="Més ben finançada" />
    <Column id=max_eur_hab_aj_real title="€ per hab. aj." fmt='#,##0' />
    <Column id=ccaa_min title="Pitjor finançada" />
    <Column id=min_eur_hab_aj_real title="€ per hab. aj." fmt='#,##0' />
    <Column id=diferencia_eur_hab_aj_real title="Diferència (€)" fmt='#,##0' />
    <Column id=diferencia_pct title="Diferència (%)" fmt='0.0' />
</DataTable>

## La sèrie de cada comunitat

Índex de finançament per habitant ajustat de les 15 comunitats des del {hitos[0]?.anio_ini} (mitjana de cada any = 100). Els anys 2009 a 2014 surten dels quadres en PDF d'Hisenda i el 2009 va ser un any de transició del model.

<LineChart
    data={indices_serie}
    x=anio
    y=indice_hab_ajustado
    series=ccaa
    xFmt='0'
    yFmt='0'
    yAxisTitle="índex (mitjana = 100)"
    startingAtZero={false}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Índex de finançament per habitant ajustat (mitjana de les 15 = 100)"
/>

Tria una comunitat per veure el seu finançament per habitant ajustat davant la mitjana, amb els canvis de govern autonòmic. El {una_ccaa_nombre[0]?.anio}, {una_ccaa_nombre[0]?.ccaa} va rebre {formatNumber(una_ccaa_nombre[0]?.eur, 0)} € per habitant ajustat, índex {formatNumber(una_ccaa_nombre[0]?.indice_hab_ajustado, 1)}.

<LineChart
    data={una_ccaa}
    x=anio
    y=eur
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant ajustat"
    startingAtZero={false}
    seriesColors={{'Esta comunidad': '#0f766e', 'Media de las 15 comunidades': '#94a3b8'}}
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="{una_ccaa_nombre[0]?.ccaa}: finançament per habitant ajustat (euros del {hitos[0]?.anio_base})"
/>

## Rep més o menys del que recapten els seus impostos?

La **capacitat fiscal** és el que recaptarien els impostos cedits de cada comunitat amb la normativa estatal: el que aporta al sistema. Al davant, el finançament que rep al final. L'Estat hi posa recursos propis, per això gairebé totes reben més del que aporten; el {hitos[0]?.anio_ult}, {aporta_extremos[0]?.n_negativas} en van rebre menys. La diferència negativa més gran és la de {aporta_extremos[0]?.menos} ({formatNumber(aporta_extremos[0]?.menos_eur, 0)} € per habitant ajustat) i la positiva més gran la de {aporta_extremos[0]?.mas} ({formatNumber(aporta_extremos[0]?.mas_eur, 0)} €).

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
    title="Capacitat fiscal i finançament per habitant ajustat, {hitos[0]?.anio_ult} (euros del {hitos[0]?.anio_base})"
/>

## Lliuraments a compte del {entregas_ult[0]?.anio}

Mentre arriba la liquidació, l'Estat avança cada mes a les comunitats un **lliurament a compte** calculat amb previsions de recaptació; dos anys després es liquida la diferència. Per al {entregas_ult[0]?.anio} són {formatNumber(entregas_serie.slice(-1)[0]?.total_meur / 1000, 1)} mil milions d'euros, {formatNumber(entregas_serie.slice(-1)[0]?.media_eur_hab_real, 0)} € per habitant de mitjana. Per habitant del padró, sense ajustar. No es comparen amb el finançament de les seccions anteriors: els lliuraments a compte només cobreixen els impostos que es liquiden (IRPF, IVA i impostos especials) i els fons de Garantia i Suficiència, sense els tributs que cobra directament cada comunitat ni els fons de convergència.

<BarChart
    data={entregas_ult}
    x=ccaa
    y=total_eur_hab_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Lliuraments a compte del {entregas_ult[0]?.anio} per habitant (euros del {entregas_ult[0]?.anio_base})"
/>

<BarChart
    data={entregas_serie}
    x=anio
    y=media_eur_hab_real
    xFmt='0'
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8']}
    title="Lliuraments a compte per habitant, mitjana de les 15 comunitats (euros del {entregas_ult[0]?.anio_base})"
/>

## Balances fiscals: el que cada comunitat aporta i rep

Les balances fiscals mesuren, per al conjunt de les administracions (Estat, Seguretat Social, comunitats, ajuntaments i Unió Europea), el que paguen en impostos els residents de cada comunitat i el que reben en despesa pública. Les úniques oficials són les del **Sistema de Comptes Públics Territorialitzats** del Ministeri d'Hisenda, publicades només per al **2011 al 2014**, amb l'enfocament **càrrega-benefici** (el Ministeri no calcula el de flux monetari). El saldo és **relatiu**: compara cada comunitat amb la mitjana espanyola, de manera que el dèficit de l'Estat no compta i la suma dona zero. Positiu, rep més que la mitjana; negatiu, aporta més.

El {balanzas_hitos[0]?.anio}, {balanzas_hitos[0]?.n_aportan} comunitats aportaven més del que rebien. La que més, {balanzas_hitos[0]?.mas_aporta}: {formatNumber(balanzas_hitos[0]?.mas_aporta_eur, 0)} € per habitant, el {formatNumber(balanzas_hitos[0]?.mas_aporta_pib, 1)} % del seu PIB. La que més rebia, {balanzas_hitos[0]?.mas_recibe}: {formatNumber(balanzas_hitos[0]?.mas_recibe_eur, 0)} € per habitant ({formatNumber(balanzas_hitos[0]?.mas_recibe_pib, 1)} % del PIB). El País Basc, malgrat la seva renda alta, tenia saldo positiu ({formatNumber(balanzas_hitos[0]?.pv_eur, 0)} € per habitant).

<BarChart
    data={balanzas_ult}
    x=ccaa
    y=saldo_eur_hab_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Saldo fiscal relatiu per habitant el {balanzas_hitos[0]?.anio} (euros del {balanzas_ult[0]?.anio_base}; positiu = rep més del que aporta)"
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
    title="D'on ve el saldo de cada comunitat el {balanzas_hitos[0]?.anio} (euros corrents per habitant)"
/>

<LineChart
    data={balanzas_serie}
    x=anio
    y=saldo_pct_pib
    series=ccaa
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB regional"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Saldo fiscal relatiu en % del PIB de cada comunitat, 2011-2014"
/>

## País Basc i Navarra

Les comunitats forals recapten gairebé tots els impostos al seu territori i paguen a l'Estat un **quota** (País Basc) o una **aportació** (Navarra) pels serveis que l'Estat hi presta. Hisenda no publica una sèrie anual d'aquests pagaments per habitant; l'única comparació oficial amb la resta és la del Sistema de Comptes Públics Territorialitzats, que resta el quota i homogeneïtza competències. El {forales_hitos[0]?.anio}, el País Basc tenia un índex de finançament per habitant ajustat a igual esforç fiscal de {formatNumber(forales_hitos[0]?.pv_indice, 0)} i Navarra de {formatNumber(forales_hitos[0]?.na_indice, 0)}, amb la mitjana de règim comú a 100. El quota basc equivalia a {formatNumber(forales_hitos[0]?.pv_cupo, 0)} € per habitant i l'aportació navarresa a {formatNumber(forales_hitos[0]?.na_aportacion, 0)} €.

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
    title="Índex de finançament per habitant ajustat, {forales_hitos[0]?.anio} (règim comú = 100), segons els comptes territorialitzats"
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
    title="Quota i aportació a l'Estat per habitant (euros del {forales[0]?.anio_base}); anys amb dada oficial"
/>

Aquestes xifres del SCPT fan servir criteri de caixa i no inclouen les taxes afectes, de manera que no coincideixen exactament amb les de la liquidació del sistema de les seccions anteriors. No es mostra el 2013 perquè d'aquell any només es va publicar un gràfic.

Més sobre els comptes de cada comunitat a [Despeses](/ca/cuentas-publicas/gastos) i [Ingressos](/ca/cuentas-publicas/ingresos).

---

**Fonts:** [Ministeri d'Hisenda, informes sobre el finançament definitiu de les comunitats autònomes](https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas2.aspx) (quadres de la liquidació, Excel des del 2015 i PDF del 2009 al 2014: població ajustada, recursos tributaris en termes normatius, Fons de Garantia, Fons de Suficiència, fons de convergència, competències no homogènies i capacitat fiscal); [Ministeri d'Hisenda, lliuraments a compte](https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas1.aspx) (des del 2020; l'any en curs amb l'última actualització); Ministeri d'Hisenda, Sistema de Comptes Públics Territorialitzats: informes del [2011](https://www.hacienda.gob.es/CDI/Cuentas%20Territorializadas/SCPT%202011%20Informe.pdf), [2012](https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/scpt%202012%20informe.pdf), [2013 (presentació)](https://www.hacienda.gob.es/CDI/Cuentas%20Territorializadas/Presentaci%C3%B3n%20SCPT%202013.pdf) i [2014](https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/informe_ministerio_scpt_2014.pdf); [INE, padró municipal](https://www.ine.es/jaxiT3/Tabla.htm?t=2853) per als lliuraments a compte per habitant. Euros deflactats amb l'IPC general de l'INE. **Elaboració pròpia:** etapes del sistema i distància entre la més ben i la pitjor finançada ([mètode](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/financiacion.md)). Sense el País Basc, Navarra, Ceuta ni Melilla a la liquidació del sistema; Ceuta i Melilla tampoc a les balances, perquè el SCPT les dona juntes.
