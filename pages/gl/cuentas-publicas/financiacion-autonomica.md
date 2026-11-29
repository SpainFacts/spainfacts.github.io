---
title: Financiamento autonómico e balanzas fiscais
description: "Canto recibe cada comunidade autónoma do sistema de financiamento por habitante axustado e descontada a inflación, que achega cada fondo, como cambia a orde das comunidades, entregas a conta do ano, balanzas fiscais oficiais e o caso do País Vasco e Navarra."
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

<Dropdown name=ccaa data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunidade" defaultValue="10" />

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

# 💶 Financiamento autonómico e balanzas fiscais

As comunidades autónomas xestionan a sanidade, a educación e os servizos sociais, e a maior parte do seu diñeiro non o deciden elas: chega do **sistema de financiamento autonómico**, que reparte os impostos cedidos e varios fondos do Estado. Esta páxina amosa canto recibe cada unha das 15 comunidades de **réxime común** (todas agás o País Vasco e Navarra, que recadan os seus propios impostos e pagan ao Estado un cupo ou achega) **por habitante axustado**, a poboación corrixida pola idade, a dispersión e a superficie que usa a lei para medir o que custa prestar os servizos. As cifras van en **euros de {hitos[0]?.anio_base}, descontada a inflación**.

<Grid cols=4>
    <KpiCard
        title="Financiamento medio por habitante axustado"
        value={hitos[0]?.media_ult}
        formattedValue="{formatNumber(hitos[0]?.media_ult, 0)} €"
        period="{hitos[0]?.anio_ult}, última liquidación · euros de {hitos[0]?.anio_base} · {formatNumber(hitos[0]?.total_ult / 1000, 1)} mil millóns en total"
        direction="positive-up"
        source="Ministerio de Facenda"
        sparklineData={media.map(d => ({...d, y: d.media_eur_hab_aj_real}))}
    />
    <KpiCard
        title="Peor financiada"
        value={hitos[0]?.peor_indice}
        formattedValue="{hitos[0]?.peor}"
        period="{hitos[0]?.anio_ult} · índice {formatNumber(hitos[0]?.peor_indice, 1)} (media = 100) · {formatNumber(hitos[0]?.peor_eur, 0)} € por habitante axustado"
        source="Ministerio de Facenda"
    />
    <KpiCard
        title="Distancia entre a mellor e a peor"
        value={hitos[0]?.brecha_ult}
        formattedValue="{formatNumber(hitos[0]?.brecha_ult, 0)} €"
        period="{hitos[0]?.anio_ult} · por habitante axustado, {hitos[0]?.mejor} fronte a {hitos[0]?.peor} · elaboración propia"
        direction="positive-down"
        source="Elaboración propia con datos de Facenda"
        sparklineData={brecha.map(d => ({...d, y: d.diferencia_eur_hab_aj_real}))}
    />
    <KpiCard
        title="Entregas a conta de {entregas_ult[0]?.anio}"
        value={entregas_serie.slice(-1)[0]?.media_eur_hab_real}
        formattedValue="{formatNumber(entregas_serie.slice(-1)[0]?.media_eur_hab_real, 0)} € por habitante"
        period="{formatNumber(entregas_serie.slice(-1)[0]?.total_meur / 1000, 1)} mil millóns adiantados ás 15 comunidades · euros de {entregas_ult[0]?.anio_base}"
        source="Ministerio de Facenda"
        sparklineData={entregas_serie.map(d => ({...d, y: d.media_eur_hab_real}))}
    />
</Grid>

## Que comunidade recibe máis por habitante axustado?

En {hitos[0]?.anio_ult}, último ano liquidado, a comunidade mellor financiada foi {hitos[0]?.mejor}, cun índice de {formatNumber(hitos[0]?.mejor_indice, 1)} (media das 15 = 100). No último posto: {hitos[0]?.peor}, con {formatNumber(hitos[0]?.peor_indice, 1)}. Cando varias empatan é porque o Fondo de Competitividade as sobe a todas ata o mesmo nivel. A cifra é o **financiamento a competencias homoxéneas**: quítase o que algunhas comunidades reciben por servizos que as demais non teñen (policía autonómica, prisións, tráfico), para comparar o mesmo co mesmo. A liquidación de cada ano publícase dous anos e medio despois.

<BarChart
    data={ult}
    x=ccaa
    y=financiacion_homogenea_eur_hab_aj_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#0f766e']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Financiamento por habitante axustado en {hitos[0]?.anio_ult} (euros de {hitos[0]?.anio_base})"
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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Facenda"
    title="Índice de financiamento por habitante axustado, {hitos[0]?.anio_ult} (media = 100; sen o País Vasco nin Navarra)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'indice_hab_ajustado', title: 'Índice (media = 100)', fmt: 'num1'},
        {id: 'financiacion_homogenea_eur_hab_aj_real', title: '€ por habitante axustado', fmt: '#,##0" €"'},
        {id: 'indice_hab', title: 'Índice por habitante sen axustar', fmt: 'num1'}
    ]}
/>

Por habitante sen axustar a orde cambia algo: as comunidades con máis maiores, máis superficie ou poboación máis dispersa teñen unha poboación axustada maior ca do padrón e saen mellor por habitante que por habitante axustado.

<DataTable data={ult} rows=all link=ruta>
    <Column id=ccaa title="Comunidade" />
    <Column id=financiacion_homogenea_eur_hab_aj_real title="€ por hab. axustado" fmt='#,##0' />
    <Column id=indice_hab_ajustado title="Índice por hab. axustado" fmt='0.0' contentType=colorscale colorScale=positive />
    <Column id=financiacion_homogenea_eur_hab_real title="€ por habitante" fmt='#,##0' />
    <Column id=indice_hab title="Índice por habitante" fmt='0.0' />
    <Column id=poblacion_ajustada_pct title="Pob. axustada / padrón (%)" fmt='0.0' />
    <Column id=financiacion_total_meur title="Total (millóns de €)" fmt='#,##0' />
</DataTable>

## De onde sae o diñeiro?

Cada comunidade recibe catro pezas. A **capacidade tributaria** son os impostos cedidos (a metade do IRPF e do IVE, parte dos especiais, Patrimonio, Sucesións, Transmisións...) calculados coa normativa estatal, sen as subas ou rebaixas que aprobase cada goberno autonómico. O **Fondo de Garantía** nivela: todas poñen o 75 % deses impostos, o Estado engade unha parte, e repártese por poboación axustada, así que as comunidades con máis recadación o teñen negativo. O **Fondo de Suficiencia** pecha a diferenza co que cada unha recibía antes de 2009 e paga as competencias que só teñen algunhas. Os **fondos de converxencia** (Competitividade e Cooperación) engádense despois.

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
    title="Pezas do financiamento por habitante axustado, {hitos[0]?.anio_ult} (euros de {hitos[0]?.anio_base})"
/>

Canarias ten a capacidade tributaria máis baixa porque o IXIC e os recursos do seu réxime fiscal propio quedan fóra do sistema; compénsao cun Fondo de Garantía maior.

## Como cambia a orde con cada fondo

**Elaboración propia.** Posto de cada comunidade (1 = a que máis recibe por habitante axustado) a medida que se suman as pezas do sistema en {hitos[0]?.anio_ult}. {etapas_extremos[0]?.cap_primera} é a primeira por capacidade tributaria e remata no posto {etapas_extremos[0]?.cap_primera_final}. {etapas_extremos[0]?.gana} é a que máis postos gaña entre o principio e o final ({etapas_extremos[0]?.gana_n}) e {etapas_extremos[0]?.pierde} a que máis perde ({etapas_extremos[0]?.pierde_n}). O método está en [docs/elaboracion-propia/financiacion.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/financiacion.md) (en castelán).

<DataTable data={etapas_ult} rows=all>
    <Column id=ccaa title="Comunidade" />
    <Column id=puesto_capacidad title="1. Capacidade tributaria" fmt='0' />
    <Column id=puesto_garantia title="2. + Fondo de Garantía" fmt='0' />
    <Column id=puesto_suficiencia title="3. + Fondo de Suficiencia" fmt='0' />
    <Column id=puesto_final title="4. + Converxencia (final)" fmt='0' />
    <Column id=puestos_ganados title="Postos gañados" fmt='0' contentType=colorscale colorScale=positive />
    <Column id=indice_capacidad title="Índice ao inicio" fmt='0.0' />
    <Column id=indice_final title="Índice final" fmt='0.0' />
</DataTable>

<LineChart
    data={etapas_indice}
    x=etapa
    y=indice
    series=ccaa
    sort=false
    yFmt='0'
    yAxisTitle="índice (media = 100)"
    startingAtZero={false}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Índice de cada comunidade en cada etapa do sistema, {hitos[0]?.anio_ult}"
/>

## A distancia entre a mellor e a peor financiada

**Elaboración propia.** Antes de calquera transferencia, entre a comunidade con máis e a de menos capacidade tributaria por habitante axustado había en {hitos[0]?.anio_ult} {formatNumber(hitos[0]?.cap_brecha_ult, 0)} € de diferenza. Ao final do sistema, entre a mellor e a peor financiada quedan {formatNumber(hitos[0]?.brecha_ult, 0)} € (un {formatNumber(hitos[0]?.brecha_pct_ult, 0)} % máis). Desde {hitos[0]?.anio_ini}, a distancia final máis alta foi de {formatNumber(hitos[0]?.brecha_max, 0)} € en {hitos[0]?.brecha_max_anio} e a máis baixa de {formatNumber(hitos[0]?.brecha_min, 0)} € en {hitos[0]?.brecha_min_anio}, todo en euros de {hitos[0]?.anio_base}.

<LineChart
    data={brecha_lineas}
    x=anio
    y=diferencia
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante axustado"
    seriesColors={{'Al final del sistema (con todos los fondos)': '#0f766e', 'Antes de transferencias (capacidad tributaria)': '#94a3b8'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Diferenza entre a comunidade que máis e a que menos recibe por habitante axustado (euros de {hitos[0]?.anio_base})"
/>

<DataTable data={brecha} rows=all>
    <Column id=anio title="Ano" fmt='0' />
    <Column id=ccaa_max title="Mellor financiada" />
    <Column id=max_eur_hab_aj_real title="€ por hab. ax." fmt='#,##0' />
    <Column id=ccaa_min title="Peor financiada" />
    <Column id=min_eur_hab_aj_real title="€ por hab. ax." fmt='#,##0' />
    <Column id=diferencia_eur_hab_aj_real title="Diferenza (€)" fmt='#,##0' />
    <Column id=diferencia_pct title="Diferenza (%)" fmt='0.0' />
</DataTable>

## A serie de cada comunidade

Índice de financiamento por habitante axustado das 15 comunidades desde {hitos[0]?.anio_ini} (media de cada ano = 100). Os anos 2009 a 2014 saen dos cadros en PDF de Facenda e 2009 foi un ano de transición do modelo.

<LineChart
    data={indices_serie}
    x=anio
    y=indice_hab_ajustado
    series=ccaa
    xFmt='0'
    yFmt='0'
    yAxisTitle="índice (media = 100)"
    startingAtZero={false}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Índice de financiamento por habitante axustado (media das 15 = 100)"
/>

Escolle unha comunidade para ver o seu financiamento por habitante axustado fronte á media, cos cambios de goberno autonómico. En {una_ccaa_nombre[0]?.anio}, {una_ccaa_nombre[0]?.ccaa} recibiu {formatNumber(una_ccaa_nombre[0]?.eur, 0)} € por habitante axustado, índice {formatNumber(una_ccaa_nombre[0]?.indice_hab_ajustado, 1)}.

<LineChart
    data={una_ccaa}
    x=anio
    y=eur
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante axustado"
    startingAtZero={false}
    seriesColors={{'Esta comunidad': '#0f766e', 'Media de las 15 comunidades': '#94a3b8'}}
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="{una_ccaa_nombre[0]?.ccaa}: financiamento por habitante axustado (euros de {hitos[0]?.anio_base})"
/>

## Recibe máis ou menos do que recadan os seus impostos?

A **capacidade fiscal** é o que recadarían os impostos cedidos de cada comunidade coa normativa estatal: o que achega ao sistema. Fronte a ela, o financiamento que recibe ao final. O Estado pon recursos propios, por iso case todas reciben máis do que achegan; en {hitos[0]?.anio_ult}, {aporta_extremos[0]?.n_negativas} recibiron menos. A maior diferenza negativa é a de {aporta_extremos[0]?.menos} ({formatNumber(aporta_extremos[0]?.menos_eur, 0)} € por habitante axustado) e a maior positiva a de {aporta_extremos[0]?.mas} ({formatNumber(aporta_extremos[0]?.mas_eur, 0)} €).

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
    title="Capacidade fiscal e financiamento por habitante axustado, {hitos[0]?.anio_ult} (euros de {hitos[0]?.anio_base})"
/>

## Entregas a conta de {entregas_ult[0]?.anio}

Mentres chega a liquidación, o Estado adianta cada mes ás comunidades unha **entrega a conta** calculada con previsións de recadación; dous anos despois liquídase a diferenza. Para {entregas_ult[0]?.anio} son {formatNumber(entregas_serie.slice(-1)[0]?.total_meur / 1000, 1)} mil millóns de euros, {formatNumber(entregas_serie.slice(-1)[0]?.media_eur_hab_real, 0)} € por habitante de media. Por habitante do padrón, sen axustar. Non se comparan co financiamento das seccións anteriores: as entregas a conta só cobren os impostos que se liquidan (IRPF, IVE e impostos especiais) e os fondos de Garantía e Suficiencia, sen os tributos que cobra directamente cada comunidade nin os fondos de converxencia.

<BarChart
    data={entregas_ult}
    x=ccaa
    y=total_eur_hab_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Entregas a conta de {entregas_ult[0]?.anio} por habitante (euros de {entregas_ult[0]?.anio_base})"
/>

<BarChart
    data={entregas_serie}
    x=anio
    y=media_eur_hab_real
    xFmt='0'
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8']}
    title="Entregas a conta por habitante, media das 15 comunidades (euros de {entregas_ult[0]?.anio_base})"
/>

## Balanzas fiscais: o que cada comunidade achega e recibe

As balanzas fiscais miden, para o conxunto das administracións (Estado, Seguridade Social, comunidades, concellos e Unión Europea), o que pagan en impostos os residentes de cada comunidade e o que reciben en gasto público. As únicas oficiais son as do **Sistema de Contas Públicas Territorializadas** do Ministerio de Facenda, publicadas só para **2011 a 2014**, co enfoque **carga-beneficio** (o Ministerio non calcula o de fluxo monetario). O saldo é **relativo**: compara cada comunidade coa media española, de modo que o déficit do Estado non conta e a suma dá cero. Positivo, recibe máis ca a media; negativo, achega máis.

En {balanzas_hitos[0]?.anio}, {balanzas_hitos[0]?.n_aportan} comunidades achegaban máis do que recibían. A que máis, {balanzas_hitos[0]?.mas_aporta}: {formatNumber(balanzas_hitos[0]?.mas_aporta_eur, 0)} € por habitante, o {formatNumber(balanzas_hitos[0]?.mas_aporta_pib, 1)} % do seu PIB. A que máis recibía, {balanzas_hitos[0]?.mas_recibe}: {formatNumber(balanzas_hitos[0]?.mas_recibe_eur, 0)} € por habitante ({formatNumber(balanzas_hitos[0]?.mas_recibe_pib, 1)} % do PIB). O País Vasco, malia a súa renda alta, tiña saldo positivo ({formatNumber(balanzas_hitos[0]?.pv_eur, 0)} € por habitante).

<BarChart
    data={balanzas_ult}
    x=ccaa
    y=saldo_eur_hab_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Saldo fiscal relativo por habitante en {balanzas_hitos[0]?.anio} (euros de {balanzas_ult[0]?.anio_base}; positivo = recibe máis do que achega)"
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
    title="De onde vén o saldo de cada comunidade en {balanzas_hitos[0]?.anio} (euros correntes por habitante)"
/>

<LineChart
    data={balanzas_serie}
    x=anio
    y=saldo_pct_pib
    series=ccaa
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% do PIB rexional"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Saldo fiscal relativo en % do PIB de cada comunidade, 2011-2014"
/>

## País Vasco e Navarra

As comunidades forais recadan case todos os impostos no seu territorio e pagan ao Estado un **cupo** (País Vasco) ou unha **achega** (Navarra) polos servizos que o Estado presta alí. Facenda non publica unha serie anual deses pagamentos por habitante; a única comparación oficial co resto é a do Sistema de Contas Públicas Territorializadas, que resta o cupo e homoxeneiza competencias. En {forales_hitos[0]?.anio}, o País Vasco tiña un índice de financiamento por habitante axustado a igual esforzo fiscal de {formatNumber(forales_hitos[0]?.pv_indice, 0)} e Navarra de {formatNumber(forales_hitos[0]?.na_indice, 0)}, coa media de réxime común en 100. O cupo vasco equivalía a {formatNumber(forales_hitos[0]?.pv_cupo, 0)} € por habitante e a achega navarresa a {formatNumber(forales_hitos[0]?.na_aportacion, 0)} €.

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
    title="Índice de financiamento por habitante axustado, {forales_hitos[0]?.anio} (réxime común = 100), segundo as contas territorializadas"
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
    title="Cupo e achega ao Estado por habitante (euros de {forales[0]?.anio_base}); anos con dato oficial"
/>

Estas cifras do SCPT usan criterio de caixa e non inclúen as taxas afectas, así que non coinciden exactamente coas da liquidación do sistema das seccións anteriores. Non se amosa 2013 porque dese ano só se publicou un gráfico.

Máis sobre as contas de cada comunidade en [Gastos](/gl/cuentas-publicas/gastos) e [Ingresos](/gl/cuentas-publicas/ingresos).

---

**Fontes:** [Ministerio de Facenda, informes sobre o financiamento definitivo das comunidades autónomas](https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas2.aspx) (cadros da liquidación, Excel desde 2015 e PDF de 2009 a 2014: poboación axustada, recursos tributarios en termos normativos, Fondo de Garantía, Fondo de Suficiencia, fondos de converxencia, competencias non homoxéneas e capacidade fiscal); [Ministerio de Facenda, entregas a conta](https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas1.aspx) (desde 2020; o ano en curso coa última actualización); Ministerio de Facenda, Sistema de Contas Públicas Territorializadas: informes de [2011](https://www.hacienda.gob.es/CDI/Cuentas%20Territorializadas/SCPT%202011%20Informe.pdf), [2012](https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/scpt%202012%20informe.pdf), [2013 (presentación)](https://www.hacienda.gob.es/CDI/Cuentas%20Territorializadas/Presentaci%C3%B3n%20SCPT%202013.pdf) e [2014](https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/informe_ministerio_scpt_2014.pdf); [INE, padrón municipal](https://www.ine.es/jaxiT3/Tabla.htm?t=2853) para as entregas a conta por habitante. Euros deflactados co IPC xeral do INE. **Elaboración propia:** etapas do sistema e distancia entre a mellor e a peor financiada ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/financiacion.md)). Sen o País Vasco, Navarra, Ceuta nin Melilla na liquidación do sistema; Ceuta e Melilla tampouco nas balanzas, porque o SCPT dáas xuntas.
