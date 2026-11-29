---
title: "Taxes: who pays and how much"
description: "Who pays personal income tax (IRPF) in Spain: share of tax paid by decile and by the top 1%, returns that pay nothing, average rate by income, bracket creep, revenue by tax per inhabitant, tax burden compared with the EU and tax wedge compared with the OECD."
i18n_origen: 7a3062a09b52
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql reparto
SELECT
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    grupo,
    orden,
    declarantes_pct,
    rendimientos_pct,
    cuota_pct,
    tipo_medio_pct,
    cuota_media_eur_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.impuestos_irpf_reparto
WHERE cod = '00'
ORDER BY anio, orden
```

```sql reparto_ult
SELECT
    max(anio) AS anio,
    max(anio_base) AS anio_base,
    max(cuota_pct) FILTER (WHERE grupo = '10 % superior') AS top10_cuota,
    max(rendimientos_pct) FILTER (WHERE grupo = '10 % superior') AS top10_rend,
    max(tipo_medio_pct) FILTER (WHERE grupo = '10 % superior') AS top10_tipo,
    max(cuota_pct) FILTER (WHERE grupo = '1 % superior') AS top1_cuota,
    max(rendimientos_pct) FILTER (WHERE grupo = '1 % superior') AS top1_rend,
    max(tipo_medio_pct) FILTER (WHERE grupo = '1 % superior') AS top1_tipo,
    max(cuota_media_eur_real) FILTER (WHERE grupo = '1 % superior') AS top1_cuota_media,
    max(cuota_pct) FILTER (WHERE grupo = '50 % inferior') AS mitad_cuota,
    max(rendimientos_pct) FILTER (WHERE grupo = '50 % inferior') AS mitad_rend,
    max(tipo_medio_pct) FILTER (WHERE grupo = '50 % inferior') AS mitad_tipo,
    max(cuota_pct) FILTER (WHERE grupo = '0,1 % superior') AS top01_cuota
FROM ${reparto}
WHERE anio = (SELECT max(anio) FROM ${reparto})
```

```sql reparto_ini
SELECT
    min(anio) AS anio,
    max(cuota_pct) FILTER (WHERE grupo = '10 % superior') AS top10_cuota,
    max(cuota_pct) FILTER (WHERE grupo = '1 % superior') AS top1_cuota
FROM ${reparto}
WHERE anio = (SELECT min(anio) FROM ${reparto})
```

```sql serie_top10
SELECT anio, anio_txt, cuota_pct FROM ${reparto} WHERE grupo = '10 % superior' ORDER BY anio
```

```sql serie_top1
SELECT anio, anio_txt, cuota_pct FROM ${reparto} WHERE grupo = '1 % superior' ORDER BY anio
```

```sql serie_grupos
SELECT anio_txt, grupo, cuota_pct
FROM ${reparto}
WHERE grupo IN ('50 % inferior', '40 % intermedio', '10 % superior', '1 % superior')
ORDER BY anio, orden
```

```sql deciles_barras
SELECT cuantil_nombre, orden, 'Parte de la cuota del IRPF' AS reparto, cuota_pct AS porcentaje
FROM mother.impuestos_irpf_deciles
WHERE cod = '00' AND orden <= 10 AND anio = (SELECT max(anio) FROM mother.impuestos_irpf_deciles)
UNION ALL
SELECT cuantil_nombre, orden, 'Parte de los rendimientos declarados', rendimientos_pct
FROM mother.impuestos_irpf_deciles
WHERE cod = '00' AND orden <= 10 AND anio = (SELECT max(anio) FROM mother.impuestos_irpf_deciles)
ORDER BY orden, reparto
```

```sql deciles_tabla
SELECT
    cuantil_nombre,
    orden,
    limite_eur,
    declarantes,
    rend_medio_eur_real,
    cuota_media_eur_real,
    tipo_medio_pct,
    rendimientos_pct,
    cuota_pct,
    trabajo_pct,
    capital_mobiliario_pct + ganancias_pct AS capital_ganancias_pct,
    actividades_pct
FROM mother.impuestos_irpf_deciles
WHERE cod = '00' AND anio = (SELECT max(anio) FROM mother.impuestos_irpf_deciles)
ORDER BY orden
```

```sql tipo_deciles
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    cuantil_nombre,
    orden,
    tipo_medio_pct
FROM mother.impuestos_irpf_deciles
WHERE cod = '00'
  AND anio IN (2007, 2014, 2015, (SELECT max(anio) FROM mother.impuestos_irpf_deciles))
ORDER BY orden, anio
```

```sql tramos
SELECT
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    orden,
    tramo,
    liquidaciones,
    liquidaciones_pct,
    sin_cuota_pct,
    cuota_pct,
    tipo_efectivo_pct,
    cuota_media_eur_real,
    limite_superior_eur,
    limite_superior_eur_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.impuestos_irpf_tramos
ORDER BY anio, orden
```

```sql tramos_ult
SELECT * FROM ${tramos} WHERE anio = (SELECT max(anio) FROM ${tramos}) AND orden < 99 ORDER BY orden
```

```sql tramos_total
SELECT anio, anio_txt, liquidaciones, sin_cuota_pct, tipo_efectivo_pct
FROM ${tramos} WHERE orden = 99 ORDER BY anio
```

```sql sin_cuota
SELECT
    t.anio,
    t.liquidaciones,
    t.sin_cuota_pct,
    t.liquidaciones * t.sin_cuota_pct / 100 AS sin_cuota,
    b.sin_cuota_pct AS sin_cuota_bajos
FROM ${tramos_total} t
LEFT JOIN (
    SELECT anio, 100 * sum(liquidaciones * sin_cuota_pct / 100) / sum(liquidaciones) AS sin_cuota_pct
    FROM ${tramos} WHERE orden BETWEEN 1 AND 3 GROUP BY anio
) b ON b.anio = t.anio
ORDER BY t.anio DESC
LIMIT 1
```

```sql curva
SELECT punto, 'Cuota del IRPF, ' || CAST(CAST(anio AS INTEGER) AS VARCHAR) AS serie, cuota_acum_pct AS acumulado
FROM mother.impuestos_irpf_curva
WHERE cod = '00' AND anio IN ((SELECT min(anio) FROM mother.impuestos_irpf_curva), (SELECT max(anio) FROM mother.impuestos_irpf_curva))
UNION ALL
SELECT punto, 'Rendimientos, ' || CAST(CAST(anio AS INTEGER) AS VARCHAR), rendimientos_acum_pct
FROM mother.impuestos_irpf_curva
WHERE cod = '00' AND anio = (SELECT max(anio) FROM mother.impuestos_irpf_curva)
UNION ALL
SELECT punto, 'Reparto igualitario', declarantes_acum_pct
FROM mother.impuestos_irpf_curva
WHERE cod = '00' AND anio = (SELECT max(anio) FROM mother.impuestos_irpf_curva)
ORDER BY serie, punto
```

```sql indices
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, 'Kakwani (progresividad)' AS indice, indice_kakwani AS valor
FROM mother.impuestos_irpf_territorios WHERE cod = '00'
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR), 'Gini de los rendimientos (desigualdad)', indice_gini
FROM mother.impuestos_irpf_territorios WHERE cod = '00'
ORDER BY anio_txt, indice
```

```sql renta_real
SELECT
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    renta_eur_real,
    replace(format('{:,}', CAST(renta_eur_real AS INTEGER)), ',', '.') || ' €' AS renta,
    tipo_medio_pct,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.impuestos_irpf_tipo_renta_real
WHERE renta_eur_real IN (20000, 30000, 45000, 60000, 100000)
ORDER BY renta_eur_real, anio
```

```sql renta_real_hitos
SELECT
    max(anio_base) AS anio_base,
    min(anio) AS anio_ini,
    max(anio) AS anio_fin,
    max(tipo_medio_pct) FILTER (WHERE renta_eur_real = 30000 AND anio = 2007) AS t30_ini,
    max(tipo_medio_pct) FILTER (WHERE renta_eur_real = 30000 AND anio = (SELECT max(anio) FROM ${renta_real})) AS t30_fin,
    max(tipo_medio_pct) FILTER (WHERE renta_eur_real = 20000 AND anio = 2007) AS t20_ini,
    max(tipo_medio_pct) FILTER (WHERE renta_eur_real = 20000 AND anio = (SELECT max(anio) FROM ${renta_real})) AS t20_fin
FROM ${renta_real}
```

```sql frio
SELECT
    max(limite_superior_eur_real) FILTER (WHERE anio = 2007 AND orden = 5) AS l21_2007,
    max(limite_superior_eur_real) FILTER (WHERE anio = (SELECT max(anio) FROM ${tramos}) AND orden = 5) AS l21_ult,
    max(anio_base) AS anio_base
FROM ${tramos}
```

```sql recaudacion
SELECT
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    figura,
    orden,
    recaudacion_meur,
    recaudacion_eur_hab_real,
    peso_pct,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.impuestos_recaudacion
WHERE recaudacion_eur_hab_real IS NOT NULL
ORDER BY anio, orden
```

```sql recaudacion_total
SELECT anio, anio_txt, recaudacion_eur_hab_real, recaudacion_meur, anio_base FROM ${recaudacion} WHERE figura = 'Total' ORDER BY anio
```

```sql recaudacion_ult
SELECT
    max(anio) AS anio,
    max(recaudacion_eur_hab_real) FILTER (WHERE figura = 'Total') AS total_hab,
    max(recaudacion_meur) FILTER (WHERE figura = 'Total') AS total_meur,
    max(recaudacion_eur_hab_real) FILTER (WHERE figura = 'IRPF') AS irpf_hab,
    max(peso_pct) FILTER (WHERE figura = 'IRPF') AS irpf_peso,
    max(recaudacion_eur_hab_real) FILTER (WHERE figura = 'IVA') AS iva_hab,
    max(peso_pct) FILTER (WHERE figura = 'IVA') AS iva_peso,
    max(recaudacion_eur_hab_real) FILTER (WHERE figura = 'Impuesto sobre Sociedades') AS soc_hab,
    max(anio_base) AS anio_base
FROM ${recaudacion}
WHERE anio = (SELECT max(anio) FROM ${recaudacion})
```

```sql recaudacion_figuras
SELECT anio_txt, figura, recaudacion_eur_hab_real FROM ${recaudacion} WHERE figura <> 'Total' ORDER BY anio, orden
```

```sql tipos_efectivos
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    impuesto || ' (sobre ' || lower(base) || ')' AS impuesto,
    tipo_efectivo_pct
FROM mother.impuestos_tipos_efectivos
WHERE impuesto IN ('IRPF', 'IVA', 'Impuesto sobre Sociedades', 'Impuestos especiales')
ORDER BY anio, orden
```

```sql ue
SELECT
    cod_pais,
    pais,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    figura,
    orden,
    pct_pib,
    es_ue,
    es_agregado
FROM mother.impuestos_ue
```

```sql ue_anio
SELECT max(anio) AS anio FROM ${ue} WHERE cod_pais = 'ES' AND orden = 0
```

```sql ue_total_paises
SELECT
    pais,
    pct_pib,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_agregado THEN 'Media UE-27' ELSE 'Otros países' END AS grupo
FROM ${ue}
WHERE orden = 0 AND anio = (SELECT anio FROM ${ue_anio}) AND pct_pib IS NOT NULL
ORDER BY pct_pib DESC
```

```sql ue_resumen
SELECT
    (SELECT anio FROM ${ue_anio}) AS anio,
    max(pct_pib) FILTER (WHERE cod_pais = 'ES') AS es,
    max(pct_pib) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
    (SELECT count(*) + 1 FROM ${ue} u2 WHERE u2.orden = 0 AND u2.es_ue AND u2.anio = (SELECT anio FROM ${ue_anio})
        AND u2.pct_pib > (SELECT pct_pib FROM ${ue} u3 WHERE u3.orden = 0 AND u3.cod_pais = 'ES' AND u3.anio = (SELECT anio FROM ${ue_anio}))) AS puesto,
    (SELECT count(*) FROM ${ue} u4 WHERE u4.orden = 0 AND u4.es_ue AND u4.anio = (SELECT anio FROM ${ue_anio}) AND u4.pct_pib IS NOT NULL) AS paises
FROM ${ue}
WHERE orden = 0 AND anio = (SELECT anio FROM ${ue_anio})
```

```sql ue_serie_es
SELECT anio, anio_txt, pct_pib FROM ${ue} WHERE cod_pais = 'ES' AND orden = 0 ORDER BY anio
```

```sql ue_serie
SELECT anio_txt, pais, pct_pib
FROM ${ue}
WHERE orden = 0 AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND pct_pib IS NOT NULL
ORDER BY anio, pais
```

```sql ue_composicion
SELECT figura, orden, pais, pct_pib
FROM ${ue}
WHERE orden > 0 AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND anio = (SELECT anio FROM ${ue_anio})
ORDER BY orden, pais
```

```sql implicitos
SELECT
    pais,
    base,
    CAST(anio AS INTEGER) AS anio,
    pct_pib,
    tipo_implicito_pct
FROM mother.impuestos_ue_funcion
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
  AND anio = (SELECT max(anio) FROM mother.impuestos_ue_funcion WHERE cod_pais = 'ES')
ORDER BY base, pais
```

```sql implicitos_tipos
SELECT pais, base, tipo_implicito_pct FROM ${implicitos} WHERE tipo_implicito_pct IS NOT NULL ORDER BY base, pais
```

```sql implicitos_es
SELECT
    max(anio) AS anio,
    max(tipo_implicito_pct) FILTER (WHERE pais = 'España' AND base = 'Trabajo') AS es_trabajo,
    max(tipo_implicito_pct) FILTER (WHERE pais <> 'España' AND base = 'Trabajo' AND pais LIKE 'Uni%') AS ue_trabajo,
    max(tipo_implicito_pct) FILTER (WHERE pais = 'España' AND base = 'Consumo') AS es_consumo,
    max(tipo_implicito_pct) FILTER (WHERE pais <> 'España' AND base = 'Consumo' AND pais LIKE 'Uni%') AS ue_consumo
FROM ${implicitos}
```

```sql cuna
SELECT
    cod_pais,
    pais,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    hogar,
    orden,
    cuna_fiscal_pct,
    irpf_estatal_pct,
    irpf_regional_local_pct,
    cotizacion_trabajador_pct,
    cotizacion_empresa_pct,
    prestaciones_pct,
    es_agregado
FROM mother.impuestos_cuna_fiscal
```

```sql cuna_anio
SELECT max(anio) AS anio FROM ${cuna} WHERE cod_pais = 'ES'
```

```sql cuna_paises
SELECT
    pais,
    cuna_fiscal_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_agregado THEN 'Media OCDE' ELSE 'Otros países' END AS grupo
FROM ${cuna}
WHERE orden = 2 AND anio = (SELECT anio FROM ${cuna_anio})
ORDER BY cuna_fiscal_pct DESC
```

```sql cuna_serie
SELECT anio_txt, pais, cuna_fiscal_pct
FROM ${cuna}
WHERE orden = 2 AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'OECD')
ORDER BY anio, pais
```

```sql cuna_serie_es
SELECT anio, anio_txt, cuna_fiscal_pct FROM ${cuna} WHERE orden = 2 AND cod_pais = 'ES' ORDER BY anio
```

```sql cuna_es
SELECT
    c.anio,
    c.cuna_fiscal_pct AS es,
    o.cuna_fiscal_pct AS ocde,
    c.irpf_estatal_pct + c.irpf_regional_local_pct AS irpf,
    c.cotizacion_trabajador_pct AS cot_trab,
    c.cotizacion_empresa_pct AS cot_emp,
    (SELECT count(*) + 1 FROM ${cuna} x WHERE x.orden = 2 AND x.anio = c.anio AND NOT x.es_agregado AND x.cuna_fiscal_pct > c.cuna_fiscal_pct) AS puesto,
    (SELECT count(*) FROM ${cuna} x WHERE x.orden = 2 AND x.anio = c.anio AND NOT x.es_agregado) AS paises
FROM ${cuna} c
LEFT JOIN ${cuna} o ON o.anio = c.anio AND o.orden = 2 AND o.cod_pais = 'OECD'
WHERE c.cod_pais = 'ES' AND c.orden = 2 AND c.anio = (SELECT anio FROM ${cuna_anio})
```

```sql cuna_hogares_es
SELECT hogar, orden, cuna_fiscal_pct
FROM ${cuna}
WHERE cod_pais = 'ES' AND anio = (SELECT anio FROM ${cuna_anio})
ORDER BY orden
```

```sql cuna_partes
SELECT anio_txt, 'IRPF' AS parte, irpf_estatal_pct + irpf_regional_local_pct AS pct FROM ${cuna} WHERE cod_pais = 'ES' AND orden = 2 AND irpf_estatal_pct IS NOT NULL
UNION ALL
SELECT anio_txt, 'Cotizaciones del trabajador', cotizacion_trabajador_pct FROM ${cuna} WHERE cod_pais = 'ES' AND orden = 2 AND cotizacion_trabajador_pct IS NOT NULL
UNION ALL
SELECT anio_txt, 'Cotizaciones de la empresa', cotizacion_empresa_pct FROM ${cuna} WHERE cod_pais = 'ES' AND orden = 2 AND cotizacion_empresa_pct IS NOT NULL
ORDER BY anio_txt, parte
```

```sql ccaa
SELECT
    i.cod,
    i.nombre AS comunidad,
    '/en' || t.ruta AS ruta,
    CAST(i.anio AS INTEGER) AS anio,
    i.cuota_eur_hab_real,
    i.cuota_media_eur_real,
    i.rend_medio_eur_real,
    i.tipo_medio_pct,
    i.declarantes_por_100_hab,
    i.indice_kakwani,
    i.cuota_meur,
    CAST(i.anio_base AS INTEGER) AS anio_base
FROM mother.impuestos_irpf_territorios i
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = i.cod
WHERE i.nivel = 'ccaa' AND i.anio = (SELECT max(anio) FROM mother.impuestos_irpf_territorios)
ORDER BY i.cuota_eur_hab_real DESC
```

```sql ccaa_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    cuota_eur_hab_real,
    tipo_medio_pct
FROM mother.impuestos_irpf_territorios
WHERE cod = '00' AND anio = (SELECT max(anio) FROM mother.impuestos_irpf_territorios)
```

```sql ccaa_extremos
SELECT
    (SELECT comunidad FROM ${ccaa} ORDER BY cuota_eur_hab_real DESC LIMIT 1) AS max_nombre,
    (SELECT cuota_eur_hab_real FROM ${ccaa} ORDER BY cuota_eur_hab_real DESC LIMIT 1) AS max_valor,
    (SELECT comunidad FROM ${ccaa} WHERE cod NOT IN ('18', '19') ORDER BY cuota_eur_hab_real LIMIT 1) AS min_nombre,
    (SELECT cuota_eur_hab_real FROM ${ccaa} WHERE cod NOT IN ('18', '19') ORDER BY cuota_eur_hab_real LIMIT 1) AS min_valor
```

# 🧾 Taxes: who pays and how much

Who carries personal income tax (IRPF), how many tax returns pay nothing, what average rate each income level pays and how heavy taxes are in Spain compared with Europe. Total revenue by type of tax, including social contributions, is in [Public revenue](/en/cuentas-publicas/ingresos). The IRPF data come from the **annual returns of the common tax regime**: they do not include the Basque Country or Navarre, which run their own (foral) income tax.

<Grid cols=3>
    <KpiCard
        title="Share of IRPF paid by the top 10%"
        value={reparto_ult[0]?.top10_cuota}
        formattedValue="{formatNumber(reparto_ult[0]?.top10_cuota, 1)} %"
        period="{reparto_ult[0]?.anio} · they declare {formatNumber(reparto_ult[0]?.top10_rend, 1)} % of income"
        direction="neutral"
        source="AEAT"
        sparklineData={serie_top10.map(d => ({...d, y: d.cuota_pct}))}
    />
    <KpiCard
        title="Share of IRPF paid by the top 1%"
        value={reparto_ult[0]?.top1_cuota}
        formattedValue="{formatNumber(reparto_ult[0]?.top1_cuota, 1)} %"
        period="{reparto_ult[0]?.anio} · they declare {formatNumber(reparto_ult[0]?.top1_rend, 1)} % of income"
        direction="neutral"
        source="AEAT"
        sparklineData={serie_top1.map(d => ({...d, y: d.cuota_pct}))}
    />
    <KpiCard
        title="Tax returns that pay no IRPF"
        value={sin_cuota[0]?.sin_cuota_pct}
        formattedValue="{formatNumber(sin_cuota[0]?.sin_cuota_pct, 1)} %"
        period="{sin_cuota[0]?.anio} · {formatNumber(sin_cuota[0]?.sin_cuota / 1e6, 1)} million of {formatNumber(sin_cuota[0]?.liquidaciones / 1e6, 1)} with no tax due"
        direction="neutral"
        source="AEAT"
        sparklineData={tramos_total.map(d => ({...d, y: d.sin_cuota_pct}))}
    />
    <KpiCard
        title="Tax revenue per inhabitant"
        value={recaudacion_ult[0]?.total_hab}
        formattedValue="{formatNumber(recaudacion_ult[0]?.total_hab, 0)} €"
        period="{recaudacion_ult[0]?.anio}, {recaudacion_ult[0]?.anio_base} euros · {formatNumber(recaudacion_ult[0]?.total_meur / 1000, 1)} billion € (current) in total"
        direction="neutral"
        source="AEAT"
        sparklineData={recaudacion_total.map(d => ({...d, y: d.recaudacion_eur_hab_real}))}
    />
    <KpiCard
        title="Tax burden"
        value={ue_resumen[0]?.es}
        formattedValue="{formatNumber(ue_resumen[0]?.es, 1)} % of GDP"
        period="{ue_resumen[0]?.anio} · taxes and social contributions · EU-27 average: {formatNumber(ue_resumen[0]?.ue, 1)} %"
        direction="neutral"
        source="Eurostat"
        sparklineData={ue_serie_es.map(d => ({...d, y: d.pct_pib}))}
    />
    <KpiCard
        title="Tax wedge on the average wage"
        value={cuna_es[0]?.es}
        formattedValue="{formatNumber(cuna_es[0]?.es, 1)} %"
        period="{cuna_es[0]?.anio} · single person without children, % of labour cost · OECD average: {formatNumber(cuna_es[0]?.ocde, 1)} %"
        direction="neutral"
        source="OECD"
        sparklineData={cuna_serie_es.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
</Grid>

## Who pays the IRPF?

The Tax Agency (AEAT) ranks the returns with tax due from lowest to highest income and splits them into ten equal groups (deciles). In {reparto_ult[0]?.anio}, **the 10% of returns with the highest income paid {formatNumber(reparto_ult[0]?.top10_cuota, 1)} % of the IRPF due** with {formatNumber(reparto_ult[0]?.top10_rend, 1)} % of declared income, and the top 1% paid {formatNumber(reparto_ult[0]?.top1_cuota, 1)} % (an average of {formatNumber(reparto_ult[0]?.top1_cuota_media, 0)} euros at {reparto_ult[0]?.anio_base} prices). The half with the lowest income declared {formatNumber(reparto_ult[0]?.mitad_rend, 1)} % of income and paid {formatNumber(reparto_ult[0]?.mitad_cuota, 1)} % of the tax.

<BarChart
    data={deciles_barras}
    x=cuantil_nombre
    y=porcentaje
    series=reparto
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% of the total"
    seriesColors={{'Parte de la cuota del IRPF': '#b91c1c', 'Parte de los rendimientos declarados': '#94a3b8'}}
    title="Share of declared income and of IRPF due by decile, {reparto_ult[0]?.anio}"
/>

<DataTable data={deciles_tabla} rows=all title="Deciles and top groups, {reparto_ult[0]?.anio} ({reparto_ult[0]?.anio_base} euros except the threshold)">
    <Column id=cuantil_nombre title="Group" />
    <Column id=limite_eur title="Threshold (€ of the year)" fmt='#,##0' />
    <Column id=rend_medio_eur_real title="Average income" fmt='#,##0' />
    <Column id=cuota_media_eur_real title="Average tax due" fmt='#,##0' />
    <Column id=tipo_medio_pct title="Average rate" fmt='0.0"%"' />
    <Column id=rendimientos_pct title="% of income" fmt='0.0"%"' />
    <Column id=cuota_pct title="% of tax due" fmt='0.0"%"' contentType=colorscale colorScale=negative />
    <Column id=trabajo_pct title="From work" fmt='0"%"' />
    <Column id=capital_ganancias_pct title="Capital and gains" fmt='0"%"' />
    <Column id=actividades_pct title="Business activities" fmt='0"%"' />
</DataTable>

<small>The decile threshold is the highest income in the group; for the top 1%, 0.1% and 0.01% it is the lowest. Those three groups are inside decile 10. Income: earnings from work, capital, business activities, capital gains and imputed income, before reductions. Tax due: the cuota resultante de la autoliquidación, what is owed for the year before deducting taxes already withheld.</small>

## How many returns pay nothing?

The breakdown above only counts returns that pay. Counting all of them, in {sin_cuota[0]?.anio} {formatNumber(sin_cuota[0]?.sin_cuota_pct, 1)} % of the {formatNumber(sin_cuota[0]?.liquidaciones / 1e6, 1)} million IRPF returns had no tax due; among those with income below 6,000 euros, {formatNumber(sin_cuota[0]?.sin_cuota_bajos, 1)} %. Most of them file to get back the tax withheld. A joint return counts once.

<DataTable data={tramos_ult} rows=all title="IRPF returns by income bracket, {tramos_ult[0]?.anio}">
    <Column id=tramo title="Income and imputed income" />
    <Column id=liquidaciones title="Returns" fmt='#,##0' />
    <Column id=liquidaciones_pct title="% of total" fmt='0.0"%"' />
    <Column id=sin_cuota_pct title="% with no tax due" fmt='0.0"%"' contentType=colorscale colorScale=positive />
    <Column id=cuota_pct title="% of tax due" fmt='0.0"%"' />
    <Column id=tipo_efectivo_pct title="Effective rate on the tax base" fmt='0.0"%"' />
    <Column id=cuota_media_eur_real title="Tax due per return (€ of {tramos_ult[0]?.anio_base})" fmt='#,##0' />
</DataTable>

<LineChart
    data={tramos_total}
    x=anio_txt
    y=sin_cuota_pct
    yFmt='0.0"%"'
    yAxisTitle="% of returns"
    startingAtZero={false}
    colorPalette={['#1d4ed8']}
    title="IRPF returns with no tax due (% of total)"
/>

## How concentrated is the tax?

SpainFacts calculation from the AEAT deciles. The curve links the cumulative share of returns (from lowest to highest income) with the cumulative share of tax they pay. If everyone paid the same, the curve would be the diagonal; if the tax were proportional, it would match the income curve. The further it sinks below the income curve, the more progressive the tax.

<LineChart
    data={curva}
    x=punto
    y=acumulado
    series=serie
    xFmt='0'
    yFmt='0"%"'
    xAxisTitle="Cumulative % of returns (lowest to highest income)"
    yAxisTitle="Cumulative %"
    colorPalette={['#b91c1c', '#fca5a5', '#94a3b8', '#1d4ed8']}
    title="IRPF concentration curve"
/>

Between {reparto_ini[0]?.anio} and {reparto_ult[0]?.anio} the share of tax paid by the top 10% went from {formatNumber(reparto_ini[0]?.top10_cuota, 1)} % to {formatNumber(reparto_ult[0]?.top10_cuota, 1)} %, and that of the top 1% from {formatNumber(reparto_ini[0]?.top1_cuota, 1)} % to {formatNumber(reparto_ult[0]?.top1_cuota, 1)} %.

<LineChart
    data={serie_grupos}
    x=anio_txt
    y=cuota_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% of IRPF due"
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c', '#f59e0b']}
    title="Share of IRPF paid by each group of returns"
/>

The Kakwani index calculated by the AEAT summarises progressivity: it is the difference between how concentrated the tax is and how concentrated income is (Gini index). The higher it is, the more progressive.

<LineChart
    data={indices}
    x=anio_txt
    y=valor
    series=indice
    yFmt='0.00'
    yAxisTitle="index (0-1)"
    colorPalette={['#64748b', '#b91c1c']}
    title="Inequality of declared income and progressivity of the IRPF"
/>

## Average rate by income

Average rate of each group: tax due divided by income. It rises with income, but in the top 0.1% and 0.01% it levels off or falls: dividends and capital gains weigh more in those groups, and they are taxed in the savings base at lower rates than earnings from work. A complementary surcharge applied in 2012-2014.

<LineChart
    data={tipo_deciles}
    x=cuantil_nombre
    y=tipo_medio_pct
    series=anio_txt
    sort=false
    yFmt='0"%"'
    yAxisTitle="tax due / income"
    colorPalette={['#cbd5e1', '#94a3b8', '#64748b', '#b91c1c']}
    title="IRPF average rate by decile and top group"
/>

## Same income, more tax

SpainFacts calculation. The IRPF brackets and personal allowances are set in euros and have barely been updated for inflation: with the same real income, the rate ends up higher (bracket creep, or cold progression). The chart estimates, for each year, the average rate for the same income in {renta_real_hitos[0]?.anio_base} euros, interpolating between the AEAT groups; it captures both inflation and changes in the law. An income of 30,000 euros at {renta_real_hitos[0]?.anio_base} prices paid an average rate of {formatNumber(renta_real_hitos[0]?.t30_ini, 1)} % in 2007 and {formatNumber(renta_real_hitos[0]?.t30_fin, 1)} % in {renta_real_hitos[0]?.anio_fin}; one of 20,000 euros, {formatNumber(renta_real_hitos[0]?.t20_ini, 1)} % and {formatNumber(renta_real_hitos[0]?.t20_fin, 1)} %.

<LineChart
    data={renta_real}
    x=anio_txt
    y=tipo_medio_pct
    series=renta
    yFmt='0.0"%"'
    yAxisTitle="estimated average rate"
    colorPalette={['#93c5fd', '#60a5fa', '#2563eb', '#1e40af', '#b91c1c']}
    title="IRPF average rate for the same income in {renta_real_hitos[0]?.anio_base} euros"
/>

The brackets of the statistics are fixed too: the 21,000 euro threshold of 2007 is worth {formatNumber(frio[0]?.l21_2007, 0)} euros at {frio[0]?.anio_base} prices, and that of {tramos_ult[0]?.anio}, {formatNumber(frio[0]?.l21_ult, 0)}.

## How much each tax raises

State tax revenue before it is shared with regions and municipalities (cash basis, net of refunds), per inhabitant and at {recaudacion_ult[0]?.anio_base} prices. In {recaudacion_ult[0]?.anio} the IRPF brought in {formatNumber(recaudacion_ult[0]?.irpf_hab, 0)} euros per inhabitant, {formatNumber(recaudacion_ult[0]?.irpf_peso, 1)} % of the total, and VAT {formatNumber(recaudacion_ult[0]?.iva_hab, 0)} euros ({formatNumber(recaudacion_ult[0]?.iva_peso, 1)} %). This series excludes social contributions and the own taxes of regions and municipalities, which are in [Public revenue](/en/cuentas-publicas/ingresos).

<BarChart
    data={recaudacion_figuras}
    x=anio_txt
    y=recaudacion_eur_hab_real
    series=figura
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per inhabitant, {recaudacion_ult[0]?.anio_base} euros"
    colorPalette={['#b91c1c', '#1d4ed8', '#f59e0b', '#0f766e', '#7c3aed', '#94a3b8']}
    title="Tax revenue per inhabitant by tax, adjusted for inflation"
/>

The AEAT also calculates effective rates: what each tax raises divided by its base in the economy. They are not the statutory rates but the average actually paid, after exemptions, reduced rates and deductions.

<LineChart
    data={tipos_efectivos}
    x=anio_txt
    y=tipo_efectivo_pct
    series=impuesto
    yFmt='0.0"%"'
    yAxisTitle="% of the base"
    colorPalette={['#b91c1c', '#1d4ed8', '#f59e0b', '#0f766e']}
    title="Effective rates of the main taxes (AEAT)"
/>

## A lot or a little? Spain compared with Europe

In {ue_resumen[0]?.anio} Spain's taxes and social contributions added up to **{formatNumber(ue_resumen[0]?.es, 1)} % of GDP**, against {formatNumber(ue_resumen[0]?.ue, 1)} % for the EU-27 average. Spain ranks number {ue_resumen[0]?.puesto} of {ue_resumen[0]?.paises} EU countries by tax burden.

<BarChart
    data={ue_total_paises}
    x=pais
    y=pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Taxes and social contributions as % of GDP, {ue_resumen[0]?.anio}"
/>

<LineChart
    data={ue_serie}
    x=anio_txt
    y=pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% of GDP"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Tax burden (taxes and social contributions, % of GDP)"
/>

<BarChart
    data={ue_composicion}
    x=figura
    y=pct_pib
    series=pais
    type=grouped
    sort=false
    swapXY=true
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Revenue by tax as % of GDP, {ue_resumen[0]?.anio}"
/>

The European Commission calculates implicit tax rates: what is raised on labour or consumption divided by labour income or consumer spending. In {implicitos_es[0]?.anio} the implicit tax rate on labour was {formatNumber(implicitos_es[0]?.es_trabajo, 1)} % in Spain and {formatNumber(implicitos_es[0]?.ue_trabajo, 1)} % in the EU; on consumption, {formatNumber(implicitos_es[0]?.es_consumo, 1)} % and {formatNumber(implicitos_es[0]?.ue_consumo, 1)} %.

<BarChart
    data={implicitos_tipos}
    x=base
    y=tipo_implicito_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Implicit tax rates on labour and consumption, {implicitos_es[0]?.anio}"
/>

## The tax wedge on wages

The OECD calculates what share of an employee's labour cost goes in income tax and in employee and employer social contributions, minus cash benefits. For a single person without children on the average wage, in {cuna_es[0]?.anio} the wedge in Spain was {formatNumber(cuna_es[0]?.es, 1)} %: {formatNumber(cuna_es[0]?.irpf, 1)} points of IRPF, {formatNumber(cuna_es[0]?.cot_trab, 1)} of employee contributions and {formatNumber(cuna_es[0]?.cot_emp, 1)} of employer contributions. The OECD average was {formatNumber(cuna_es[0]?.ocde, 1)} % and Spain ranks {cuna_es[0]?.puesto} of {cuna_es[0]?.paises} countries.

<BarChart
    data={cuna_paises}
    x=pais
    y=cuna_fiscal_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Tax wedge, single person without children on the average wage, % of labour cost, {cuna_es[0]?.anio}"
/>

<LineChart
    data={cuna_serie}
    x=anio_txt
    y=cuna_fiscal_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% of labour cost"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'OCDE': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Tax wedge, single person without children on the average wage"
/>

<BarChart
    data={cuna_partes}
    x=anio_txt
    y=pct
    series=parte
    type=stacked
    yFmt='0"%"'
    yAxisTitle="% of labour cost"
    colorPalette={['#f59e0b', '#1d4ed8', '#b91c1c']}
    title="Spain: components of the tax wedge on the average wage"
/>

<DataTable data={cuna_hogares_es} rows=all title="Tax wedge in Spain by household type, {cuna_es[0]?.anio}">
    <Column id=hogar title="Household" />
    <Column id=cuna_fiscal_pct title="Tax wedge (% of labour cost)" fmt='0.0"%"' />
</DataTable>

## By region

IRPF due per inhabitant in {ccaa[0]?.anio}, at {ccaa[0]?.anio_base} prices. It includes the state and regional parts of the tax, and depends mostly on each region's income and, to a lesser extent, on its regional tax schedule. The highest is {ccaa_extremos[0]?.max_nombre} ({formatNumber(ccaa_extremos[0]?.max_valor, 0)} euros) and, leaving aside Ceuta and Melilla, which have a 60% tax credit, the lowest is {ccaa_extremos[0]?.min_nombre} ({formatNumber(ccaa_extremos[0]?.min_valor, 0)} euros). The common-regime average is {formatNumber(ccaa_es[0]?.cuota_eur_hab_real, 0)} euros. The Basque Country and Navarre do not appear because they manage their own income tax.

<MapaEspana
    data={ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="cuota_eur_hab_real"
    valueFmt='#,##0" €"'
    link="ruta"
    colorPalette={['#fef2f2', '#fca5a5', '#b91c1c']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: AEAT"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'cuota_eur_hab_real', title: 'IRPF due per inhabitant', fmt: '#,##0" €"'},
        {id: 'tipo_medio_pct', title: 'Average rate', fmt: '0.0"%"'},
        {id: 'cuota_media_eur_real', title: 'Tax due per paying return', fmt: '#,##0" €"'}
    ]}
/>

<DataTable data={ccaa} rows=all link=ruta>
    <Column id=comunidad title="Region" />
    <Column id=cuota_eur_hab_real title="Tax due per inhabitant (€)" fmt='#,##0' contentType=colorscale colorScale=negative />
    <Column id=cuota_media_eur_real title="Tax due per paying return (€)" fmt='#,##0' />
    <Column id=rend_medio_eur_real title="Income per return (€)" fmt='#,##0' />
    <Column id=tipo_medio_pct title="Average rate" fmt='0.0"%"' />
    <Column id=declarantes_por_100_hab title="Paying returns per 100 inhabitants" fmt='0.0' />
    <Column id=indice_kakwani title="Kakwani" fmt='0.000' />
</DataTable>

---

## Sources and notes

- **IRPF by decile, top groups and region:** [AEAT, Distribution of IRPF returns](https://sede.agenciatributaria.gob.es/static_files/Sede/Tema/Estadisticas/Recaudacion_Tributaria/Informes_anuales/DistribucionesIRPF.xlsx), update of [note 3 of the 2020 Annual Tax Revenue Report](https://sede.agenciatributaria.gob.es/static_files/AEAT/Estudios/Estadisticas/Informes_Estadisticos/Informes_Anuales_de_Recaudacion_Tributaria/Ejercicio_2020/Nota3.pdf), with the Gini and Kakwani indices. It covers returns with positive tax due (the AEAT excludes those that would give a negative average rate).
- **Income brackets and returns with no tax due:** [AEAT, Statistics of IRPF filers](https://sede.agenciatributaria.gob.es/Sede/datosabiertos/catalogo/hacienda/Estadistica_de_los_declarantes_del_IRPF.shtml), tax due and general and savings tax bases by bracket, since 2007.
- **Revenue and effective rates:** [AEAT, Annual Tax Revenue Report](https://sede.agenciatributaria.gob.es/Sede/datosabiertos/catalogo/hacienda/Informes_anuales_de_Recaudacion_Tributaria.shtml), tables 1.6 and 1.3. Before 2005 IRPF and corporate tax are classified differently.
- **Tax burden in Europe:** [Eurostat, gov_10a_taxag](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_taxag/default/table) (general government and EU institutions, % of GDP).
- **Implicit tax rates:** [European Commission, Data on Taxation Trends](https://taxation-customs.ec.europa.eu/taxation/economic-analysis-taxation/data-taxation-trends_en), country profiles.
- **Tax wedge:** [OECD, Taxing Wages](https://www.oecd.org/en/publications/taxing-wages_20725124.html) (data from the OECD Data Explorer API).
- **SpainFacts calculation:** the concentration curve, the breakdown by groups, the average rate for the same real income and the bracket thresholds at constant prices are calculated from the AEAT tables; the method is in `docs/elaboracion-propia/impuestos.md`. Constant euros with the INE annual average CPI; inhabitants from the INE municipal register (for Spain's IRPF, excluding the Basque Country and Navarre).
