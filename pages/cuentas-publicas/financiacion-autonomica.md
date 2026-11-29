---
title: Financiación autonómica y balanzas fiscales
description: "Cuánto recibe cada comunidad autónoma del sistema de financiación por habitante ajustado y descontada la inflación, qué pone cada fondo, cómo cambia el orden de las comunidades, entregas a cuenta del año, balanzas fiscales oficiales y el caso de País Vasco y Navarra."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

<Dropdown name=ccaa data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunidad" defaultValue="10" />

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

# 💶 Financiación autonómica y balanzas fiscales

Las comunidades autónomas gestionan la sanidad, la educación y los servicios sociales, y la mayor parte de su dinero no lo deciden ellas: llega del **sistema de financiación autonómica**, que reparte los impuestos cedidos y varios fondos del Estado. Esta página enseña cuánto recibe cada una de las 15 comunidades de **régimen común** (todas menos País Vasco y Navarra, que recaudan sus propios impuestos y pagan al Estado un cupo o aportación) **por habitante ajustado**, la población corregida por la edad, la dispersión y la superficie que usa la ley para medir lo que cuesta dar los servicios. Las cifras van en **euros de {hitos[0]?.anio_base}, descontada la inflación**.

<Grid cols=4>
    <KpiCard
        title="Financiación media por habitante ajustado"
        value={hitos[0]?.media_ult}
        formattedValue="{formatNumber(hitos[0]?.media_ult, 0)} €"
        period="{hitos[0]?.anio_ult}, última liquidación · euros de {hitos[0]?.anio_base} · {formatNumber(hitos[0]?.total_ult / 1000, 1)} mil millones en total"
        direction="positive-up"
        source="Ministerio de Hacienda"
        sparklineData={media.map(d => ({...d, y: d.media_eur_hab_aj_real}))}
    />
    <KpiCard
        title="Peor financiada"
        value={hitos[0]?.peor_indice}
        formattedValue="{hitos[0]?.peor}"
        period="{hitos[0]?.anio_ult} · índice {formatNumber(hitos[0]?.peor_indice, 1)} (media = 100) · {formatNumber(hitos[0]?.peor_eur, 0)} € por habitante ajustado"
        source="Ministerio de Hacienda"
    />
    <KpiCard
        title="Distancia entre la mejor y la peor"
        value={hitos[0]?.brecha_ult}
        formattedValue="{formatNumber(hitos[0]?.brecha_ult, 0)} €"
        period="{hitos[0]?.anio_ult} · por habitante ajustado, {hitos[0]?.mejor} frente a {hitos[0]?.peor} · elaboración propia"
        direction="positive-down"
        source="Elaboración propia con datos de Hacienda"
        sparklineData={brecha.map(d => ({...d, y: d.diferencia_eur_hab_aj_real}))}
    />
    <KpiCard
        title="Entregas a cuenta de {entregas_ult[0]?.anio}"
        value={entregas_serie.slice(-1)[0]?.media_eur_hab_real}
        formattedValue="{formatNumber(entregas_serie.slice(-1)[0]?.media_eur_hab_real, 0)} € por habitante"
        period="{formatNumber(entregas_serie.slice(-1)[0]?.total_meur / 1000, 1)} mil millones adelantados a las 15 comunidades · euros de {entregas_ult[0]?.anio_base}"
        source="Ministerio de Hacienda"
        sparklineData={entregas_serie.map(d => ({...d, y: d.media_eur_hab_real}))}
    />
</Grid>

## ¿Qué comunidad recibe más por habitante ajustado?

En {hitos[0]?.anio_ult}, último año liquidado, la comunidad mejor financiada fue {hitos[0]?.mejor}, con un índice de {formatNumber(hitos[0]?.mejor_indice, 1)} (media de las 15 = 100). En el último puesto: {hitos[0]?.peor}, con {formatNumber(hitos[0]?.peor_indice, 1)}. Cuando varias empatan es porque el Fondo de Competitividad las sube a todas hasta el mismo nivel. La cifra es la **financiación a competencias homogéneas**: se quita lo que algunas comunidades reciben por servicios que las demás no tienen (policía autonómica, prisiones, tráfico), para comparar lo mismo con lo mismo. La liquidación de cada año se publica dos años y medio después.

<BarChart
    data={ult}
    x=ccaa
    y=financiacion_homogenea_eur_hab_aj_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#0f766e']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Financiación por habitante ajustado en {hitos[0]?.anio_ult} (euros de {hitos[0]?.anio_base})"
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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: Ministerio de Hacienda"
    title="Índice de financiación por habitante ajustado, {hitos[0]?.anio_ult} (media = 100; sin País Vasco ni Navarra)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'indice_hab_ajustado', title: 'Índice (media = 100)', fmt: 'num1'},
        {id: 'financiacion_homogenea_eur_hab_aj_real', title: '€ por habitante ajustado', fmt: '#,##0" €"'},
        {id: 'indice_hab', title: 'Índice por habitante sin ajustar', fmt: 'num1'}
    ]}
/>

Por habitante sin ajustar el orden cambia algo: las comunidades con más mayores, más superficie o población más dispersa tienen una población ajustada mayor que la del padrón y salen mejor por habitante que por habitante ajustado.

<DataTable data={ult} rows=all link=ruta>
    <Column id=ccaa title="Comunidad" />
    <Column id=financiacion_homogenea_eur_hab_aj_real title="€ por hab. ajustado" fmt='#,##0' />
    <Column id=indice_hab_ajustado title="Índice por hab. ajustado" fmt='0.0' contentType=colorscale colorScale=positive />
    <Column id=financiacion_homogenea_eur_hab_real title="€ por habitante" fmt='#,##0' />
    <Column id=indice_hab title="Índice por habitante" fmt='0.0' />
    <Column id=poblacion_ajustada_pct title="Pob. ajustada / padrón (%)" fmt='0.0' />
    <Column id=financiacion_total_meur title="Total (millones de €)" fmt='#,##0' />
</DataTable>

## ¿De dónde sale el dinero?

Cada comunidad recibe cuatro piezas. La **capacidad tributaria** son los impuestos cedidos (la mitad del IRPF y del IVA, parte de los especiales, Patrimonio, Sucesiones, Transmisiones...) calculados con la normativa estatal, sin las subidas o rebajas que cada gobierno autonómico haya aprobado. El **Fondo de Garantía** nivela: todas ponen el 75 % de esos impuestos, el Estado añade una parte, y se reparte por población ajustada, así que las comunidades con más recaudación lo tienen negativo. El **Fondo de Suficiencia** cierra la diferencia con lo que cada una recibía antes de 2009 y paga las competencias que solo tienen algunas. Los **fondos de convergencia** (Competitividad y Cooperación) se añaden después.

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
    title="Piezas de la financiación por habitante ajustado, {hitos[0]?.anio_ult} (euros de {hitos[0]?.anio_base})"
/>

Canarias tiene la capacidad tributaria más baja porque el IGIC y los recursos de su régimen fiscal propio quedan fuera del sistema; lo compensa con un Fondo de Garantía mayor.

## Cómo cambia el orden con cada fondo

**Elaboración propia.** Puesto de cada comunidad (1 = la que más recibe por habitante ajustado) a medida que se suman las piezas del sistema en {hitos[0]?.anio_ult}. {etapas_extremos[0]?.cap_primera} es la primera por capacidad tributaria y termina en el puesto {etapas_extremos[0]?.cap_primera_final}. {etapas_extremos[0]?.gana} es la que más puestos gana entre el principio y el final ({etapas_extremos[0]?.gana_n}) y {etapas_extremos[0]?.pierde} la que más pierde ({etapas_extremos[0]?.pierde_n}). El método está en [docs/elaboracion-propia/financiacion.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/financiacion.md).

<DataTable data={etapas_ult} rows=all>
    <Column id=ccaa title="Comunidad" />
    <Column id=puesto_capacidad title="1. Capacidad tributaria" fmt='0' />
    <Column id=puesto_garantia title="2. + Fondo de Garantía" fmt='0' />
    <Column id=puesto_suficiencia title="3. + Fondo de Suficiencia" fmt='0' />
    <Column id=puesto_final title="4. + Convergencia (final)" fmt='0' />
    <Column id=puestos_ganados title="Puestos ganados" fmt='0' contentType=colorscale colorScale=positive />
    <Column id=indice_capacidad title="Índice al inicio" fmt='0.0' />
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
    title="Índice de cada comunidad en cada etapa del sistema, {hitos[0]?.anio_ult}"
/>

## La distancia entre la mejor y la peor financiada

**Elaboración propia.** Antes de cualquier transferencia, entre la comunidad con más y la de menos capacidad tributaria por habitante ajustado había en {hitos[0]?.anio_ult} {formatNumber(hitos[0]?.cap_brecha_ult, 0)} € de diferencia. Al final del sistema, entre la mejor y la peor financiada quedan {formatNumber(hitos[0]?.brecha_ult, 0)} € (un {formatNumber(hitos[0]?.brecha_pct_ult, 0)} % más). Desde {hitos[0]?.anio_ini}, la distancia final más alta fue de {formatNumber(hitos[0]?.brecha_max, 0)} € en {hitos[0]?.brecha_max_anio} y la más baja de {formatNumber(hitos[0]?.brecha_min, 0)} € en {hitos[0]?.brecha_min_anio}, todo en euros de {hitos[0]?.anio_base}.

<LineChart
    data={brecha_lineas}
    x=anio
    y=diferencia
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante ajustado"
    seriesColors={{'Al final del sistema (con todos los fondos)': '#0f766e', 'Antes de transferencias (capacidad tributaria)': '#94a3b8'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Diferencia entre la comunidad que más y la que menos recibe por habitante ajustado (euros de {hitos[0]?.anio_base})"
/>

<DataTable data={brecha} rows=all>
    <Column id=anio title="Año" fmt='0' />
    <Column id=ccaa_max title="Mejor financiada" />
    <Column id=max_eur_hab_aj_real title="€ por hab. aj." fmt='#,##0' />
    <Column id=ccaa_min title="Peor financiada" />
    <Column id=min_eur_hab_aj_real title="€ por hab. aj." fmt='#,##0' />
    <Column id=diferencia_eur_hab_aj_real title="Diferencia (€)" fmt='#,##0' />
    <Column id=diferencia_pct title="Diferencia (%)" fmt='0.0' />
</DataTable>

## La serie de cada comunidad

Índice de financiación por habitante ajustado de las 15 comunidades desde {hitos[0]?.anio_ini} (media de cada año = 100). Los años 2009 a 2014 salen de los cuadros en PDF de Hacienda y 2009 fue un año de transición del modelo.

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
    title="Índice de financiación por habitante ajustado (media de las 15 = 100)"
/>

Elige una comunidad para ver su financiación por habitante ajustado frente a la media, con los cambios de gobierno autonómico. En {una_ccaa_nombre[0]?.anio}, {una_ccaa_nombre[0]?.ccaa} recibió {formatNumber(una_ccaa_nombre[0]?.eur, 0)} € por habitante ajustado, índice {formatNumber(una_ccaa_nombre[0]?.indice_hab_ajustado, 1)}.

<LineChart
    data={una_ccaa}
    x=anio
    y=eur
    series=serie
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante ajustado"
    startingAtZero={false}
    seriesColors={{'Esta comunidad': '#0f766e', 'Media de las 15 comunidades': '#94a3b8'}}
    echartsOptions={{ eventos: { ccaa: inputs.ccaa.value } }}
    title="{una_ccaa_nombre[0]?.ccaa}: financiación por habitante ajustado (euros de {hitos[0]?.anio_base})"
/>

## ¿Recibe más o menos de lo que recaudan sus impuestos?

La **capacidad fiscal** es lo que recaudarían los impuestos cedidos de cada comunidad con la normativa estatal: lo que aporta al sistema. Frente a ella, la financiación que recibe al final. El Estado pone recursos propios, por eso casi todas reciben más de lo que aportan; en {hitos[0]?.anio_ult}, {aporta_extremos[0]?.n_negativas} recibieron menos. La mayor diferencia negativa es la de {aporta_extremos[0]?.menos} ({formatNumber(aporta_extremos[0]?.menos_eur, 0)} € por habitante ajustado) y la mayor positiva la de {aporta_extremos[0]?.mas} ({formatNumber(aporta_extremos[0]?.mas_eur, 0)} €).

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
    title="Capacidad fiscal y financiación por habitante ajustado, {hitos[0]?.anio_ult} (euros de {hitos[0]?.anio_base})"
/>

## Entregas a cuenta de {entregas_ult[0]?.anio}

Mientras llega la liquidación, el Estado adelanta cada mes a las comunidades una **entrega a cuenta** calculada con previsiones de recaudación; dos años después se liquida la diferencia. Para {entregas_ult[0]?.anio} son {formatNumber(entregas_serie.slice(-1)[0]?.total_meur / 1000, 1)} mil millones de euros, {formatNumber(entregas_serie.slice(-1)[0]?.media_eur_hab_real, 0)} € por habitante de media. Por habitante del padrón, sin ajustar. No se comparan con la financiación de las secciones anteriores: las entregas a cuenta solo cubren los impuestos que se liquidan (IRPF, IVA e impuestos especiales) y los fondos de Garantía y Suficiencia, sin los tributos que cobra directamente cada comunidad ni los fondos de convergencia.

<BarChart
    data={entregas_ult}
    x=ccaa
    y=total_eur_hab_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Entregas a cuenta de {entregas_ult[0]?.anio} por habitante (euros de {entregas_ult[0]?.anio_base})"
/>

<BarChart
    data={entregas_serie}
    x=anio
    y=media_eur_hab_real
    xFmt='0'
    yFmt='#,##0" €"'
    colorPalette={['#1d4ed8']}
    title="Entregas a cuenta por habitante, media de las 15 comunidades (euros de {entregas_ult[0]?.anio_base})"
/>

## Balanzas fiscales: lo que cada comunidad aporta y recibe

Las balanzas fiscales miden, para el conjunto de las administraciones (Estado, Seguridad Social, comunidades, ayuntamientos y Unión Europea), lo que pagan en impuestos los residentes de cada comunidad y lo que reciben en gasto público. Las únicas oficiales son las del **Sistema de Cuentas Públicas Territorializadas** del Ministerio de Hacienda, publicadas solo para **2011 a 2014**, con el enfoque **carga-beneficio** (el Ministerio no calcula el de flujo monetario). El saldo es **relativo**: compara cada comunidad con la media española, de modo que el déficit del Estado no cuenta y la suma da cero. Positivo, recibe más que la media; negativo, aporta más.

En {balanzas_hitos[0]?.anio}, {balanzas_hitos[0]?.n_aportan} comunidades aportaban más de lo que recibían. La que más, {balanzas_hitos[0]?.mas_aporta}: {formatNumber(balanzas_hitos[0]?.mas_aporta_eur, 0)} € por habitante, el {formatNumber(balanzas_hitos[0]?.mas_aporta_pib, 1)} % de su PIB. La que más recibía, {balanzas_hitos[0]?.mas_recibe}: {formatNumber(balanzas_hitos[0]?.mas_recibe_eur, 0)} € por habitante ({formatNumber(balanzas_hitos[0]?.mas_recibe_pib, 1)} % del PIB). El País Vasco, pese a su renta alta, tenía saldo positivo ({formatNumber(balanzas_hitos[0]?.pv_eur, 0)} € por habitante).

<BarChart
    data={balanzas_ult}
    x=ccaa
    y=saldo_eur_hab_real
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#b91c1c']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Saldo fiscal relativo por habitante en {balanzas_hitos[0]?.anio} (euros de {balanzas_ult[0]?.anio_base}; positivo = recibe más de lo que aporta)"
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
    title="De dónde viene el saldo de cada comunidad en {balanzas_hitos[0]?.anio} (euros corrientes por habitante)"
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
    title="Saldo fiscal relativo en % del PIB de cada comunidad, 2011-2014"
/>

## País Vasco y Navarra

Las comunidades forales recaudan casi todos los impuestos en su territorio y pagan al Estado un **cupo** (País Vasco) o una **aportación** (Navarra) por los servicios que el Estado presta allí. Hacienda no publica una serie anual de esos pagos por habitante; la única comparación oficial con el resto es la del Sistema de Cuentas Públicas Territorializadas, que resta el cupo y homogeneiza competencias. En {forales_hitos[0]?.anio}, el País Vasco tenía un índice de financiación por habitante ajustado a igual esfuerzo fiscal de {formatNumber(forales_hitos[0]?.pv_indice, 0)} y Navarra de {formatNumber(forales_hitos[0]?.na_indice, 0)}, con la media de régimen común en 100. El cupo vasco equivalía a {formatNumber(forales_hitos[0]?.pv_cupo, 0)} € por habitante y la aportación navarra a {formatNumber(forales_hitos[0]?.na_aportacion, 0)} €.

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
    title="Índice de financiación por habitante ajustado, {forales_hitos[0]?.anio} (régimen común = 100), según las cuentas territorializadas"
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
    title="Cupo y aportación al Estado por habitante (euros de {forales[0]?.anio_base}); años con dato oficial"
/>

Estas cifras del SCPT usan criterio de caja y no incluyen las tasas afectas, así que no coinciden exactamente con las de la liquidación del sistema de las secciones anteriores. No se enseña 2013 porque de ese año solo se publicó un gráfico.

Más sobre las cuentas de cada comunidad en [Gastos](/cuentas-publicas/gastos) e [Ingresos](/cuentas-publicas/ingresos).

---

**Fuentes:** [Ministerio de Hacienda, informes sobre la financiación definitiva de las comunidades autónomas](https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas2.aspx) (cuadros de la liquidación, Excel desde 2015 y PDF de 2009 a 2014: población ajustada, recursos tributarios en términos normativos, Fondo de Garantía, Fondo de Suficiencia, fondos de convergencia, competencias no homogéneas y capacidad fiscal); [Ministerio de Hacienda, entregas a cuenta](https://www.hacienda.gob.es/es-ES/CDI/Paginas/SistemasFinanciacionDeuda/InformacionCCAAs/Informes%20financiacion%20comunidades%20autonomas1.aspx) (desde 2020; el año en curso con la última actualización); Ministerio de Hacienda, Sistema de Cuentas Públicas Territorializadas: informes de [2011](https://www.hacienda.gob.es/CDI/Cuentas%20Territorializadas/SCPT%202011%20Informe.pdf), [2012](https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/scpt%202012%20informe.pdf), [2013 (presentación)](https://www.hacienda.gob.es/CDI/Cuentas%20Territorializadas/Presentaci%C3%B3n%20SCPT%202013.pdf) y [2014](https://www.hacienda.gob.es/CDI/cuentas%20territorializadas/informe_ministerio_scpt_2014.pdf); [INE, padrón municipal](https://www.ine.es/jaxiT3/Tabla.htm?t=2853) para las entregas a cuenta por habitante. Euros deflactados con el IPC general del INE. **Elaboración propia:** etapas del sistema y distancia entre la mejor y la peor financiada ([método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/financiacion.md)). Sin País Vasco, Navarra, Ceuta ni Melilla en la liquidación del sistema; Ceuta y Melilla tampoco en las balanzas, porque el SCPT las da juntas.
