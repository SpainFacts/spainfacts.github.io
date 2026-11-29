---
title: "Impostos: qui paga i quant"
description: "Qui paga l'IRPF per decils, quantes declaracions no paguen, tipus mitjà per renda, recaptació per impost i pressió fiscal i falca fiscal comparades amb la UE i l'OCDE."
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
    '/ca' || t.ruta AS ruta,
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

# 🧾 Impostos: qui paga i quant

Qui sosté l'impost sobre la renda (IRPF), quantes declaracions no paguen res, quin tipus mitjà suporta cada nivell de renda i quant pesen els impostos a Espanya en comparació amb Europa. La recaptació agregada per tipus de tribut, amb les cotitzacions socials, és a [Ingressos públics](/ca/cuentas-publicas/ingresos). Les dades de l'IRPF són de les **declaracions anuals del territori de règim comú**: no inclouen el País Basc ni Navarra, que tenen el seu propi IRPF foral.

<Grid cols=3>
    <KpiCard
        title="Part de l'IRPF que paga el 10 % de renda més alta"
        value={reparto_ult[0]?.top10_cuota}
        formattedValue="{formatNumber(reparto_ult[0]?.top10_cuota, 1)} %"
        period="{reparto_ult[0]?.anio} · declara el {formatNumber(reparto_ult[0]?.top10_rend, 1)} % dels rendiments"
        direction="neutral"
        source="AEAT"
        sparklineData={serie_top10.map(d => ({...d, y: d.cuota_pct}))}
    />
    <KpiCard
        title="Part de l'IRPF que paga l'1 % de renda més alta"
        value={reparto_ult[0]?.top1_cuota}
        formattedValue="{formatNumber(reparto_ult[0]?.top1_cuota, 1)} %"
        period="{reparto_ult[0]?.anio} · declara el {formatNumber(reparto_ult[0]?.top1_rend, 1)} % dels rendiments"
        direction="neutral"
        source="AEAT"
        sparklineData={serie_top1.map(d => ({...d, y: d.cuota_pct}))}
    />
    <KpiCard
        title="Declaracions que no paguen IRPF"
        value={sin_cuota[0]?.sin_cuota_pct}
        formattedValue="{formatNumber(sin_cuota[0]?.sin_cuota_pct, 1)} %"
        period="{sin_cuota[0]?.anio} · {formatNumber(sin_cuota[0]?.sin_cuota / 1e6, 1)} milions de {formatNumber(sin_cuota[0]?.liquidaciones / 1e6, 1)} sense quota a pagar"
        direction="neutral"
        source="AEAT"
        sparklineData={tramos_total.map(d => ({...d, y: d.sin_cuota_pct}))}
    />
    <KpiCard
        title="Recaptació tributària per habitant"
        value={recaudacion_ult[0]?.total_hab}
        formattedValue="{formatNumber(recaudacion_ult[0]?.total_hab, 0)} €"
        period="{recaudacion_ult[0]?.anio}, euros de {recaudacion_ult[0]?.anio_base} · {formatNumber(recaudacion_ult[0]?.total_meur / 1000, 1)} mil M€ corrents en total"
        direction="neutral"
        source="AEAT"
        sparklineData={recaudacion_total.map(d => ({...d, y: d.recaudacion_eur_hab_real}))}
    />
    <KpiCard
        title="Pressió fiscal"
        value={ue_resumen[0]?.es}
        formattedValue="{formatNumber(ue_resumen[0]?.es, 1)} % del PIB"
        period="{ue_resumen[0]?.anio} · impostos i cotitzacions · mitjana UE-27: {formatNumber(ue_resumen[0]?.ue, 1)} %"
        direction="neutral"
        source="Eurostat"
        sparklineData={ue_serie_es.map(d => ({...d, y: d.pct_pib}))}
    />
    <KpiCard
        title="Falca fiscal sobre el salari mitjà"
        value={cuna_es[0]?.es}
        formattedValue="{formatNumber(cuna_es[0]?.es, 1)} %"
        period="{cuna_es[0]?.anio} · persona sola sense fills, % del cost laboral · mitjana OCDE: {formatNumber(cuna_es[0]?.ocde, 1)} %"
        direction="neutral"
        source="OCDE"
        sparklineData={cuna_serie_es.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
</Grid>

## Qui paga l'IRPF?

L'Agència Tributària ordena les declaracions amb quota de menys a més rendiment i les divideix en deu grups iguals (decils). El {reparto_ult[0]?.anio}, **el 10 % de declaracions amb més rendiments va pagar el {formatNumber(reparto_ult[0]?.top10_cuota, 1)} % de la quota de l'IRPF** amb el {formatNumber(reparto_ult[0]?.top10_rend, 1)} % dels rendiments declarats, i l'1 % superior va pagar el {formatNumber(reparto_ult[0]?.top1_cuota, 1)} % (una quota mitjana de {formatNumber(reparto_ult[0]?.top1_cuota_media, 0)} euros de {reparto_ult[0]?.anio_base}). La meitat amb menys rendiments va declarar el {formatNumber(reparto_ult[0]?.mitad_rend, 1)} % de les rendes i va pagar el {formatNumber(reparto_ult[0]?.mitad_cuota, 1)} % de l'impost.

<BarChart
    data={deciles_barras}
    x=cuantil_nombre
    y=porcentaje
    series=reparto
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% del total"
    seriesColors={{'Parte de la cuota del IRPF': '#b91c1c', 'Parte de los rendimientos declarados': '#94a3b8'}}
    title="Repartiment dels rendiments i de la quota de l'IRPF per decils, {reparto_ult[0]?.anio}"
/>

<DataTable data={deciles_tabla} rows=all title="Decils i quantils alts, {reparto_ult[0]?.anio} (euros de {reparto_ult[0]?.anio_base} excepte el límit)">
    <Column id=cuantil_nombre title="Grup" />
    <Column id=limite_eur title="Límit (€ de l'any)" fmt='#,##0' />
    <Column id=rend_medio_eur_real title="Rendiments mitjans" fmt='#,##0' />
    <Column id=cuota_media_eur_real title="Quota mitjana" fmt='#,##0' />
    <Column id=tipo_medio_pct title="Tipus mitjà" fmt='0.0"%"' />
    <Column id=rendimientos_pct title="% dels rendiments" fmt='0.0"%"' />
    <Column id=cuota_pct title="% de la quota" fmt='0.0"%"' contentType=colorscale colorScale=negative />
    <Column id=trabajo_pct title="Del treball" fmt='0"%"' />
    <Column id=capital_ganancias_pct title="Capital i guanys" fmt='0"%"' />
    <Column id=actividades_pct title="Activitats econòmiques" fmt='0"%"' />
</DataTable>

<small>El límit del decil és el rendiment més alt del grup; en l'1 %, el 0,1 % i el 0,01 % superior és el més baix. Aquests tres grups són dins del decil 10. Rendiments: treball, capital, activitats econòmiques, guanys patrimonials i imputacions de renda, abans de reduccions. Quota: la quota resultant de l'autoliquidació, el que correspon pagar per l'any abans de restar les retencions ja practicades.</small>

## Quantes declaracions no paguen?

El repartiment anterior només compta les declaracions que paguen. Si es compten totes, el {sin_cuota[0]?.anio} el {formatNumber(sin_cuota[0]?.sin_cuota_pct, 1)} % dels {formatNumber(sin_cuota[0]?.liquidaciones / 1e6, 1)} milions de liquidacions de l'IRPF no va tenir quota a pagar; entre les de menys de 6.000 euros de rendiments, el {formatNumber(sin_cuota[0]?.sin_cuota_bajos, 1)} %. La majoria presenta la declaració perquè li tornin les retencions. Una declaració conjunta compta una sola vegada.

<DataTable data={tramos_ult} rows=all title="Liquidacions de l'IRPF per tram de rendiments, {tramos_ult[0]?.anio}">
    <Column id=tramo title="Rendiments i imputacions" />
    <Column id=liquidaciones title="Liquidacions" fmt='#,##0' />
    <Column id=liquidaciones_pct title="% del total" fmt='0.0"%"' />
    <Column id=sin_cuota_pct title="% sense quota" fmt='0.0"%"' contentType=colorscale colorScale=positive />
    <Column id=cuota_pct title="% de la quota" fmt='0.0"%"' />
    <Column id=tipo_efectivo_pct title="Tipus efectiu sobre la base" fmt='0.0"%"' />
    <Column id=cuota_media_eur_real title="Quota per liquidació (€ de {tramos_ult[0]?.anio_base})" fmt='#,##0' />
</DataTable>

<LineChart
    data={tramos_total}
    x=anio_txt
    y=sin_cuota_pct
    yFmt='0.0"%"'
    yAxisTitle="% de les liquidacions"
    startingAtZero={false}
    colorPalette={['#1d4ed8']}
    title="Liquidacions de l'IRPF sense quota a pagar (% del total)"
/>

## Fins a quin punt es concentra l'impost

Elaboració pròpia a partir dels decils de l'AEAT. La corba uneix el percentatge acumulat de declaracions (de menys a més rendiments) amb el percentatge acumulat de la quota que paguen. Si tothom pagués el mateix, la corba seria la diagonal; si l'impost fos proporcional, coincidiria amb la corba de rendiments. Com més s'enfonsa per sota d'aquesta, més progressiu és l'impost.

<LineChart
    data={curva}
    x=punto
    y=acumulado
    series=serie
    xFmt='0'
    yFmt='0"%"'
    xAxisTitle="% acumulat de declaracions (de menys a més rendiments)"
    yAxisTitle="% acumulat"
    colorPalette={['#b91c1c', '#fca5a5', '#94a3b8', '#1d4ed8']}
    title="Corba de concentració de l'IRPF"
/>

Entre {reparto_ini[0]?.anio} i {reparto_ult[0]?.anio} la part de la quota que paga el 10 % superior va passar del {formatNumber(reparto_ini[0]?.top10_cuota, 1)} % al {formatNumber(reparto_ult[0]?.top10_cuota, 1)} %, i la de l'1 % superior, del {formatNumber(reparto_ini[0]?.top1_cuota, 1)} % al {formatNumber(reparto_ult[0]?.top1_cuota, 1)} %.

<LineChart
    data={serie_grupos}
    x=anio_txt
    y=cuota_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% de la quota de l'IRPF"
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c', '#f59e0b']}
    title="Part de la quota de l'IRPF que paga cada grup de declaracions"
/>

L'índex de Kakwani que calcula l'AEAT resumeix la progressivitat: és la diferència entre la concentració de la quota i la concentració de la renda (índex de Gini). Com més alt, més progressiu.

<LineChart
    data={indices}
    x=anio_txt
    y=valor
    series=indice
    yFmt='0.00'
    yAxisTitle="índex (0-1)"
    colorPalette={['#64748b', '#b91c1c']}
    title="Desigualtat dels rendiments declarats i progressivitat de l'IRPF"
/>

## El tipus mitjà segons la renda

Tipus mitjà de cada grup: quota entre rendiments. Puja amb la renda, però en el 0,1 % i el 0,01 % superior s'estanca o baixa: en aquests grups pesen més els dividends i els guanys patrimonials, que tributen a la base de l'estalvi a tipus més baixos que el treball. El 2012-2014 va estar en vigor un gravamen complementari.

<LineChart
    data={tipo_deciles}
    x=cuantil_nombre
    y=tipo_medio_pct
    series=anio_txt
    sort=false
    yFmt='0"%"'
    yAxisTitle="quota / rendiments"
    colorPalette={['#cbd5e1', '#94a3b8', '#64748b', '#b91c1c']}
    title="Tipus mitjà de l'IRPF per decil i quantil alt"
/>

## La mateixa renda, més impost

Elaboració pròpia. Els trams de la tarifa i els mínims personals de l'IRPF es fixen en euros i gairebé no s'han actualitzat amb la inflació: amb la mateixa renda real s'acaba pagant un tipus més alt (progressivitat en fred). La gràfica estima, per a cada any, el tipus mitjà que correspon a uns mateixos rendiments en euros de {renta_real_hitos[0]?.anio_base}, interpolant entre els grups de l'AEAT; recull alhora la inflació i els canvis de llei. Uns rendiments de 30.000 euros de {renta_real_hitos[0]?.anio_base} pagaven un tipus mitjà del {formatNumber(renta_real_hitos[0]?.t30_ini, 1)} % el 2007 i del {formatNumber(renta_real_hitos[0]?.t30_fin, 1)} % el {renta_real_hitos[0]?.anio_fin}; uns de 20.000 euros, del {formatNumber(renta_real_hitos[0]?.t20_ini, 1)} % i del {formatNumber(renta_real_hitos[0]?.t20_fin, 1)} %.

<LineChart
    data={renta_real}
    x=anio_txt
    y=tipo_medio_pct
    series=renta
    yFmt='0.0"%"'
    yAxisTitle="tipus mitjà estimat"
    colorPalette={['#93c5fd', '#60a5fa', '#2563eb', '#1e40af', '#b91c1c']}
    title="Tipus mitjà de l'IRPF per a uns mateixos rendiments en euros de {renta_real_hitos[0]?.anio_base}"
/>

Els trams de l'estadística també són fixos: el límit de 21.000 euros del 2007 equival a {formatNumber(frio[0]?.l21_2007, 0)} euros de {frio[0]?.anio_base}, i el del {tramos_ult[0]?.anio}, a {formatNumber(frio[0]?.l21_ult, 0)}.

## Quant es recapta per cada impost

Ingressos tributaris de l'Estat abans de repartir-los amb comunitats i ajuntaments (criteri de caixa, nets de devolucions), per habitant i en euros de {recaudacion_ult[0]?.anio_base}. El {recaudacion_ult[0]?.anio} l'IRPF va aportar {formatNumber(recaudacion_ult[0]?.irpf_hab, 0)} euros per habitant, el {formatNumber(recaudacion_ult[0]?.irpf_peso, 1)} % del total, i l'IVA {formatNumber(recaudacion_ult[0]?.iva_hab, 0)} euros ({formatNumber(recaudacion_ult[0]?.iva_peso, 1)} %). Aquesta sèrie no inclou les cotitzacions socials ni els tributs propis de comunitats i ajuntaments, que sí que són a [Ingressos públics](/ca/cuentas-publicas/ingresos).

<BarChart
    data={recaudacion_figuras}
    x=anio_txt
    y=recaudacion_eur_hab_real
    series=figura
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, euros de {recaudacion_ult[0]?.anio_base}"
    colorPalette={['#b91c1c', '#1d4ed8', '#f59e0b', '#0f766e', '#7c3aed', '#94a3b8']}
    title="Recaptació tributària per habitant i figura, descomptada la inflació"
/>

L'AEAT també calcula tipus efectius: el que es recapta de cada impost entre la seva base a l'economia. No són els tipus legals sinó la mitjana del que realment es paga, amb exempcions, tipus reduïts i deduccions.

<LineChart
    data={tipos_efectivos}
    x=anio_txt
    y=tipo_efectivo_pct
    series=impuesto
    yFmt='0.0"%"'
    yAxisTitle="% de la base"
    colorPalette={['#b91c1c', '#1d4ed8', '#f59e0b', '#0f766e']}
    title="Tipus efectius dels principals impostos (AEAT)"
/>

## Molt o poc? Espanya en comparació amb Europa

El {ue_resumen[0]?.anio} els impostos i les cotitzacions socials d'Espanya van sumar el **{formatNumber(ue_resumen[0]?.es, 1)} % del PIB**, davant del {formatNumber(ue_resumen[0]?.ue, 1)} % de la mitjana de la UE-27. Espanya és el país número {ue_resumen[0]?.puesto} de {ue_resumen[0]?.paises} de la UE per pressió fiscal.

<BarChart
    data={ue_total_paises}
    x=pais
    y=pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Impostos i cotitzacions socials en % del PIB, {ue_resumen[0]?.anio}"
/>

<LineChart
    data={ue_serie}
    x=anio_txt
    y=pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Pressió fiscal (impostos i cotitzacions, % del PIB)"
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
    title="Recaptació per figura en % del PIB, {ue_resumen[0]?.anio}"
/>

La Comissió Europea calcula tipus implícits: el que es recapta sobre el treball o el consum entre la renda del treball o la despesa en consum. El {implicitos_es[0]?.anio} el tipus implícit sobre el treball era del {formatNumber(implicitos_es[0]?.es_trabajo, 1)} % a Espanya i del {formatNumber(implicitos_es[0]?.ue_trabajo, 1)} % a la UE; sobre el consum, del {formatNumber(implicitos_es[0]?.es_consumo, 1)} % i del {formatNumber(implicitos_es[0]?.ue_consumo, 1)} %.

<BarChart
    data={implicitos_tipos}
    x=base
    y=tipo_implicito_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Tipus implícits sobre el treball i el consum, {implicitos_es[0]?.anio}"
/>

## La falca fiscal sobre el salari

L'OCDE calcula quina part del cost laboral d'un assalariat se'n va en impost sobre la renda i cotitzacions del treballador i de l'empresa, menys les prestacions en efectiu. Per a una persona sola sense fills amb el salari mitjà, el {cuna_es[0]?.anio} la falca a Espanya va ser del {formatNumber(cuna_es[0]?.es, 1)} %: {formatNumber(cuna_es[0]?.irpf, 1)} punts d'IRPF, {formatNumber(cuna_es[0]?.cot_trab, 1)} de cotitzacions del treballador i {formatNumber(cuna_es[0]?.cot_emp, 1)} de cotitzacions de l'empresa. La mitjana de l'OCDE va ser del {formatNumber(cuna_es[0]?.ocde, 1)} % i Espanya ocupa el lloc {cuna_es[0]?.puesto} de {cuna_es[0]?.paises} països.

<BarChart
    data={cuna_paises}
    x=pais
    y=cuna_fiscal_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Falca fiscal d'una persona sola sense fills amb el salari mitjà, % del cost laboral, {cuna_es[0]?.anio}"
/>

<LineChart
    data={cuna_serie}
    x=anio_txt
    y=cuna_fiscal_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% del cost laboral"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'OCDE': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Falca fiscal d'una persona sola sense fills amb el salari mitjà"
/>

<BarChart
    data={cuna_partes}
    x=anio_txt
    y=pct
    series=parte
    type=stacked
    yFmt='0"%"'
    yAxisTitle="% del cost laboral"
    colorPalette={['#f59e0b', '#1d4ed8', '#b91c1c']}
    title="Espanya: de què es compon la falca fiscal del salari mitjà"
/>

<DataTable data={cuna_hogares_es} rows=all title="Falca fiscal a Espanya per tipus de llar, {cuna_es[0]?.anio}">
    <Column id=hogar title="Llar" />
    <Column id=cuna_fiscal_pct title="Falca fiscal (% del cost laboral)" fmt='0.0"%"' />
</DataTable>

## Per comunitat autònoma

Quota de l'IRPF per habitant el {ccaa[0]?.anio}, en euros de {ccaa[0]?.anio_base}. La quota inclou la part estatal i l'autonòmica de l'impost, i depèn sobretot de la renda de cada comunitat i, en menor mesura, de la seva tarifa autonòmica. La més alta és la de {ccaa_extremos[0]?.max_nombre} ({formatNumber(ccaa_extremos[0]?.max_valor, 0)} euros) i, sense comptar Ceuta i Melilla, que tenen una bonificació del 60 %, la més baixa és la de {ccaa_extremos[0]?.min_nombre} ({formatNumber(ccaa_extremos[0]?.min_valor, 0)} euros). La mitjana del règim comú és de {formatNumber(ccaa_es[0]?.cuota_eur_hab_real, 0)} euros. El País Basc i Navarra no hi apareixen perquè gestionen el seu propi IRPF.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: AEAT"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'cuota_eur_hab_real', title: "Quota de l'IRPF per habitant", fmt: '#,##0" €"'},
        {id: 'tipo_medio_pct', title: 'Tipus mitjà', fmt: '0.0"%"'},
        {id: 'cuota_media_eur_real', title: 'Quota per declaració amb quota', fmt: '#,##0" €"'}
    ]}
/>

<DataTable data={ccaa} rows=all link=ruta>
    <Column id=comunidad title="Comunitat" />
    <Column id=cuota_eur_hab_real title="Quota per habitant (€)" fmt='#,##0' contentType=colorscale colorScale=negative />
    <Column id=cuota_media_eur_real title="Quota per declaració amb quota (€)" fmt='#,##0' />
    <Column id=rend_medio_eur_real title="Rendiments per declaració (€)" fmt='#,##0' />
    <Column id=tipo_medio_pct title="Tipus mitjà" fmt='0.0"%"' />
    <Column id=declarantes_por_100_hab title="Declaracions amb quota per 100 hab." fmt='0.0' />
    <Column id=indice_kakwani title="Kakwani" fmt='0.000' />
</DataTable>

---

## Fonts i notes

- **Repartiment de l'IRPF per decils, quantils alts i comunitats:** [AEAT, Distribució de les declaracions d'IRPF](https://sede.agenciatributaria.gob.es/static_files/Sede/Tema/Estadisticas/Recaudacion_Tributaria/Informes_anuales/DistribucionesIRPF.xlsx), actualització de la [nota 3 de l'Informe Anual de Recaptació 2020](https://sede.agenciatributaria.gob.es/static_files/AEAT/Estudios/Estadisticas/Informes_Estadisticos/Informes_Anuales_de_Recaudacion_Tributaria/Ejercicio_2020/Nota3.pdf), amb els índexs de Gini i Kakwani. Inclou les declaracions amb quota positiva (l'AEAT exclou les que donarien un tipus mitjà negatiu).
- **Trams de rendiments i declaracions sense quota:** [AEAT, Estadística dels declarants de l'IRPF](https://sede.agenciatributaria.gob.es/Sede/datosabiertos/catalogo/hacienda/Estadistica_de_los_declarantes_del_IRPF.shtml), partides de quota resultant de l'autoliquidació i bases imposables general i de l'estalvi per trams, des del 2007.
- **Recaptació i tipus efectius:** [AEAT, Informe Anual de Recaptació Tributària](https://sede.agenciatributaria.gob.es/Sede/datosabiertos/catalogo/hacienda/Informes_anuales_de_Recaudacion_Tributaria.shtml), quadres 1.6 i 1.3. Abans del 2005 l'IRPF i Societats es classifiquen d'una altra manera.
- **Pressió fiscal a Europa:** [Eurostat, gov_10a_taxag](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_taxag/default/table) (administracions públiques i institucions de la UE, % del PIB).
- **Tipus implícits:** [Comissió Europea, Data on Taxation Trends](https://taxation-customs.ec.europa.eu/taxation/economic-analysis-taxation/data-taxation-trends_en), perfils de país.
- **Falca fiscal:** [OCDE, Taxing Wages](https://www.oecd.org/en/publications/taxing-wages_20725124.html) (dades de l'API d'OECD Data Explorer).
- **Elaboració pròpia:** la corba de concentració, el repartiment per grups, el tipus mitjà per a una mateixa renda real i els límits dels trams en euros constants es calculen a partir de les taules de l'AEAT; el mètode és a `docs/elaboracion-propia/impuestos.md`. Euros constants amb l'IPC mitjà anual de l'INE; habitants del padró de l'INE (per a l'IRPF d'Espanya, sense el País Basc ni Navarra).
