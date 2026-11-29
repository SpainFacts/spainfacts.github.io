---
title: "Impostos: quen paga e canto"
description: "Quen paga o IRPF por decís, cantas declaracións non pagan, tipo medio por renda, recadación por imposto e presión fiscal e cuña fiscal comparadas coa UE e a OCDE."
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
    '/gl' || t.ruta AS ruta,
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

# 🧾 Impostos: quen paga e canto

Quen sostén o imposto sobre a renda (IRPF), cantas declaracións non pagan nada, que tipo medio soporta cada nivel de renda e canto pesan os impostos en España comparados con Europa. A recadación agregada por tipo de tributo, coas cotizacións sociais, está en [Ingresos públicos](/gl/cuentas-publicas/ingresos). Os datos do IRPF son das **declaracións anuais do territorio de réxime común**: non inclúen o País Vasco nin Navarra, que teñen o seu propio IRPF foral.

<Grid cols=3>
    <KpiCard
        title="Parte do IRPF que paga o 10 % de renda máis alta"
        value={reparto_ult[0]?.top10_cuota}
        formattedValue="{formatNumber(reparto_ult[0]?.top10_cuota, 1)} %"
        period="{reparto_ult[0]?.anio} · declara o {formatNumber(reparto_ult[0]?.top10_rend, 1)} % dos rendementos"
        direction="neutral"
        source="AEAT"
        sparklineData={serie_top10.map(d => ({...d, y: d.cuota_pct}))}
    />
    <KpiCard
        title="Parte do IRPF que paga o 1 % de renda máis alta"
        value={reparto_ult[0]?.top1_cuota}
        formattedValue="{formatNumber(reparto_ult[0]?.top1_cuota, 1)} %"
        period="{reparto_ult[0]?.anio} · declara o {formatNumber(reparto_ult[0]?.top1_rend, 1)} % dos rendementos"
        direction="neutral"
        source="AEAT"
        sparklineData={serie_top1.map(d => ({...d, y: d.cuota_pct}))}
    />
    <KpiCard
        title="Declaracións que non pagan IRPF"
        value={sin_cuota[0]?.sin_cuota_pct}
        formattedValue="{formatNumber(sin_cuota[0]?.sin_cuota_pct, 1)} %"
        period="{sin_cuota[0]?.anio} · {formatNumber(sin_cuota[0]?.sin_cuota / 1e6, 1)} millóns de {formatNumber(sin_cuota[0]?.liquidaciones / 1e6, 1)} sen cota que pagar"
        direction="neutral"
        source="AEAT"
        sparklineData={tramos_total.map(d => ({...d, y: d.sin_cuota_pct}))}
    />
    <KpiCard
        title="Recadación tributaria por habitante"
        value={recaudacion_ult[0]?.total_hab}
        formattedValue="{formatNumber(recaudacion_ult[0]?.total_hab, 0)} €"
        period="{recaudacion_ult[0]?.anio}, euros de {recaudacion_ult[0]?.anio_base} · {formatNumber(recaudacion_ult[0]?.total_meur / 1000, 1)} mil M€ correntes en total"
        direction="neutral"
        source="AEAT"
        sparklineData={recaudacion_total.map(d => ({...d, y: d.recaudacion_eur_hab_real}))}
    />
    <KpiCard
        title="Presión fiscal"
        value={ue_resumen[0]?.es}
        formattedValue="{formatNumber(ue_resumen[0]?.es, 1)} % do PIB"
        period="{ue_resumen[0]?.anio} · impostos e cotizacións · media UE-27: {formatNumber(ue_resumen[0]?.ue, 1)} %"
        direction="neutral"
        source="Eurostat"
        sparklineData={ue_serie_es.map(d => ({...d, y: d.pct_pib}))}
    />
    <KpiCard
        title="Cuña fiscal sobre o salario medio"
        value={cuna_es[0]?.es}
        formattedValue="{formatNumber(cuna_es[0]?.es, 1)} %"
        period="{cuna_es[0]?.anio} · persoa soa sen fillos, % do custo laboral · media OCDE: {formatNumber(cuna_es[0]?.ocde, 1)} %"
        direction="neutral"
        source="OCDE"
        sparklineData={cuna_serie_es.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
</Grid>

## Quen paga o IRPF?

A Axencia Tributaria ordena as declaracións con cota de menos a máis rendemento e divídeas en dez grupos iguais (decís). En {reparto_ult[0]?.anio}, **o 10 % de declaracións con máis rendementos pagou o {formatNumber(reparto_ult[0]?.top10_cuota, 1)} % da cota do IRPF** co {formatNumber(reparto_ult[0]?.top10_rend, 1)} % dos rendementos declarados, e o 1 % superior pagou o {formatNumber(reparto_ult[0]?.top1_cuota, 1)} % (unha cota media de {formatNumber(reparto_ult[0]?.top1_cuota_media, 0)} euros de {reparto_ult[0]?.anio_base}). A metade con menos rendementos declarou o {formatNumber(reparto_ult[0]?.mitad_rend, 1)} % das rendas e pagou o {formatNumber(reparto_ult[0]?.mitad_cuota, 1)} % do imposto.

<BarChart
    data={deciles_barras}
    x=cuantil_nombre
    y=porcentaje
    series=reparto
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% do total"
    seriesColors={{'Parte de la cuota del IRPF': '#b91c1c', 'Parte de los rendimientos declarados': '#94a3b8'}}
    title="Reparto dos rendementos e da cota do IRPF por decís, {reparto_ult[0]?.anio}"
/>

<DataTable data={deciles_tabla} rows=all title="Decís e cuantís altos, {reparto_ult[0]?.anio} (euros de {reparto_ult[0]?.anio_base} agás o límite)">
    <Column id=cuantil_nombre title="Grupo" />
    <Column id=limite_eur title="Límite (€ do ano)" fmt='#,##0' />
    <Column id=rend_medio_eur_real title="Rendementos medios" fmt='#,##0' />
    <Column id=cuota_media_eur_real title="Cota media" fmt='#,##0' />
    <Column id=tipo_medio_pct title="Tipo medio" fmt='0.0"%"' />
    <Column id=rendimientos_pct title="% dos rendementos" fmt='0.0"%"' />
    <Column id=cuota_pct title="% da cota" fmt='0.0"%"' contentType=colorscale colorScale=negative />
    <Column id=trabajo_pct title="Do traballo" fmt='0"%"' />
    <Column id=capital_ganancias_pct title="Capital e ganancias" fmt='0"%"' />
    <Column id=actividades_pct title="Actividades económicas" fmt='0"%"' />
</DataTable>

<small>O límite do decil é o rendemento máis alto do grupo; no 1 %, o 0,1 % e o 0,01 % superior é o máis baixo. Eses tres grupos están dentro do decil 10. Rendementos: traballo, capital, actividades económicas, ganancias patrimoniais e imputacións de renda, antes de reducións. Cota: a cota resultante da autoliquidación, o que corresponde pagar polo ano antes de restar as retencións xa practicadas.</small>

## Cantas declaracións non pagan?

O reparto anterior só conta as declaracións que pagan. Se se contan todas, en {sin_cuota[0]?.anio} o {formatNumber(sin_cuota[0]?.sin_cuota_pct, 1)} % dos {formatNumber(sin_cuota[0]?.liquidaciones / 1e6, 1)} millóns de liquidacións do IRPF non tivo cota que pagar; entre as de menos de 6.000 euros de rendementos, o {formatNumber(sin_cuota[0]?.sin_cuota_bajos, 1)} %. A maioría presenta a declaración para que lle devolvan as retencións. Unha declaración conxunta conta unha soa vez.

<DataTable data={tramos_ult} rows=all title="Liquidacións do IRPF por tramo de rendementos, {tramos_ult[0]?.anio}">
    <Column id=tramo title="Rendementos e imputacións" />
    <Column id=liquidaciones title="Liquidacións" fmt='#,##0' />
    <Column id=liquidaciones_pct title="% do total" fmt='0.0"%"' />
    <Column id=sin_cuota_pct title="% sen cota" fmt='0.0"%"' contentType=colorscale colorScale=positive />
    <Column id=cuota_pct title="% da cota" fmt='0.0"%"' />
    <Column id=tipo_efectivo_pct title="Tipo efectivo sobre a base" fmt='0.0"%"' />
    <Column id=cuota_media_eur_real title="Cota por liquidación (€ de {tramos_ult[0]?.anio_base})" fmt='#,##0' />
</DataTable>

<LineChart
    data={tramos_total}
    x=anio_txt
    y=sin_cuota_pct
    yFmt='0.0"%"'
    yAxisTitle="% das liquidacións"
    startingAtZero={false}
    colorPalette={['#1d4ed8']}
    title="Liquidacións do IRPF sen cota que pagar (% do total)"
/>

## Canto se concentra o imposto

Elaboración propia a partir dos decís da AEAT. A curva une a porcentaxe acumulada de declaracións (de menos a máis rendementos) coa porcentaxe acumulada da cota que pagan. Se todos pagasen o mesmo, a curva sería a diagonal; se o imposto fose proporcional, coincidiría coa curva de rendementos. Canto máis se afunde por debaixo desta, máis progresivo é o imposto.

<LineChart
    data={curva}
    x=punto
    y=acumulado
    series=serie
    xFmt='0'
    yFmt='0"%"'
    xAxisTitle="% acumulada de declaracións (de menos a máis rendementos)"
    yAxisTitle="% acumulada"
    colorPalette={['#b91c1c', '#fca5a5', '#94a3b8', '#1d4ed8']}
    title="Curva de concentración do IRPF"
/>

Entre {reparto_ini[0]?.anio} e {reparto_ult[0]?.anio} a parte da cota que paga o 10 % superior pasou do {formatNumber(reparto_ini[0]?.top10_cuota, 1)} % ao {formatNumber(reparto_ult[0]?.top10_cuota, 1)} %, e a do 1 % superior, do {formatNumber(reparto_ini[0]?.top1_cuota, 1)} % ao {formatNumber(reparto_ult[0]?.top1_cuota, 1)} %.

<LineChart
    data={serie_grupos}
    x=anio_txt
    y=cuota_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% da cota do IRPF"
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c', '#f59e0b']}
    title="Parte da cota do IRPF que paga cada grupo de declaracións"
/>

O índice de Kakwani que calcula a AEAT resume a progresividade: é a diferenza entre a concentración da cota e a concentración da renda (índice de Gini). Canto máis alto, máis progresivo.

<LineChart
    data={indices}
    x=anio_txt
    y=valor
    series=indice
    yFmt='0.00'
    yAxisTitle="índice (0-1)"
    colorPalette={['#64748b', '#b91c1c']}
    title="Desigualdade dos rendementos declarados e progresividade do IRPF"
/>

## O tipo medio segundo a renda

Tipo medio de cada grupo: cota entre rendementos. Sobe coa renda, pero no 0,1 % e o 0,01 % superior estáncase ou baixa: neses grupos pesan máis os dividendos e as ganancias patrimoniais, que tributan na base do aforro a tipos máis baixos que o traballo. En 2012-2014 estivo vixente un gravame complementario.

<LineChart
    data={tipo_deciles}
    x=cuantil_nombre
    y=tipo_medio_pct
    series=anio_txt
    sort=false
    yFmt='0"%"'
    yAxisTitle="cota / rendementos"
    colorPalette={['#cbd5e1', '#94a3b8', '#64748b', '#b91c1c']}
    title="Tipo medio do IRPF por decil e cuantil alto"
/>

## A mesma renda, máis imposto

Elaboración propia. Os tramos da tarifa e os mínimos persoais do IRPF fíxanse en euros e case non se actualizaron coa inflación: coa mesma renda real acábase pagando un tipo máis alto (progresividade en frío). A gráfica estima, para cada ano, o tipo medio que corresponde a uns mesmos rendementos en euros de {renta_real_hitos[0]?.anio_base}, interpolando entre os grupos da AEAT; recolle á vez a inflación e os cambios de lei. Uns rendementos de 30.000 euros de {renta_real_hitos[0]?.anio_base} pagaban un tipo medio do {formatNumber(renta_real_hitos[0]?.t30_ini, 1)} % en 2007 e do {formatNumber(renta_real_hitos[0]?.t30_fin, 1)} % en {renta_real_hitos[0]?.anio_fin}; uns de 20.000 euros, do {formatNumber(renta_real_hitos[0]?.t20_ini, 1)} % e do {formatNumber(renta_real_hitos[0]?.t20_fin, 1)} %.

<LineChart
    data={renta_real}
    x=anio_txt
    y=tipo_medio_pct
    series=renta
    yFmt='0.0"%"'
    yAxisTitle="tipo medio estimado"
    colorPalette={['#93c5fd', '#60a5fa', '#2563eb', '#1e40af', '#b91c1c']}
    title="Tipo medio do IRPF para uns mesmos rendementos en euros de {renta_real_hitos[0]?.anio_base}"
/>

Os tramos da estatística tamén son fixos: o límite de 21.000 euros de 2007 equivale a {formatNumber(frio[0]?.l21_2007, 0)} euros de {frio[0]?.anio_base}, e o de {tramos_ult[0]?.anio}, a {formatNumber(frio[0]?.l21_ult, 0)}.

## Canto se recada por cada imposto

Ingresos tributarios do Estado antes de repartilos con comunidades e concellos (criterio de caixa, netos de devolucións), por habitante e en euros de {recaudacion_ult[0]?.anio_base}. En {recaudacion_ult[0]?.anio} o IRPF achegou {formatNumber(recaudacion_ult[0]?.irpf_hab, 0)} euros por habitante, o {formatNumber(recaudacion_ult[0]?.irpf_peso, 1)} % do total, e o IVE {formatNumber(recaudacion_ult[0]?.iva_hab, 0)} euros ({formatNumber(recaudacion_ult[0]?.iva_peso, 1)} %). Esta serie non inclúe as cotizacións sociais nin os tributos propios de comunidades e concellos, que si están en [Ingresos públicos](/gl/cuentas-publicas/ingresos).

<BarChart
    data={recaudacion_figuras}
    x=anio_txt
    y=recaudacion_eur_hab_real
    series=figura
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {recaudacion_ult[0]?.anio_base}"
    colorPalette={['#b91c1c', '#1d4ed8', '#f59e0b', '#0f766e', '#7c3aed', '#94a3b8']}
    title="Recadación tributaria por habitante e figura, descontada a inflación"
/>

A AEAT tamén calcula tipos efectivos: o que se recada de cada imposto entre a súa base na economía. Non son os tipos legais senón a media do que realmente se paga, con exencións, tipos reducidos e deducións.

<LineChart
    data={tipos_efectivos}
    x=anio_txt
    y=tipo_efectivo_pct
    series=impuesto
    yFmt='0.0"%"'
    yAxisTitle="% da base"
    colorPalette={['#b91c1c', '#1d4ed8', '#f59e0b', '#0f766e']}
    title="Tipos efectivos dos principais impostos (AEAT)"
/>

## Moito ou pouco? España fronte a Europa

En {ue_resumen[0]?.anio} os impostos e as cotizacións sociais de España sumaron o **{formatNumber(ue_resumen[0]?.es, 1)} % do PIB**, fronte ao {formatNumber(ue_resumen[0]?.ue, 1)} % da media da UE-27. España é o país número {ue_resumen[0]?.puesto} de {ue_resumen[0]?.paises} da UE por presión fiscal.

<BarChart
    data={ue_total_paises}
    x=pais
    y=pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Impostos e cotizacións sociais en % do PIB, {ue_resumen[0]?.anio}"
/>

<LineChart
    data={ue_serie}
    x=anio_txt
    y=pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="% do PIB"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Presión fiscal (impostos e cotizacións, % do PIB)"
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
    title="Recadación por figura en % do PIB, {ue_resumen[0]?.anio}"
/>

A Comisión Europea calcula tipos implícitos: o que se recada sobre o traballo ou o consumo entre a renda do traballo ou o gasto en consumo. En {implicitos_es[0]?.anio} o tipo implícito sobre o traballo era do {formatNumber(implicitos_es[0]?.es_trabajo, 1)} % en España e do {formatNumber(implicitos_es[0]?.ue_trabajo, 1)} % na UE; sobre o consumo, do {formatNumber(implicitos_es[0]?.es_consumo, 1)} % e do {formatNumber(implicitos_es[0]?.ue_consumo, 1)} %.

<BarChart
    data={implicitos_tipos}
    x=base
    y=tipo_implicito_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Tipos implícitos sobre o traballo e o consumo, {implicitos_es[0]?.anio}"
/>

## A cuña fiscal sobre o salario

A OCDE calcula que parte do custo laboral dun asalariado se vai en imposto sobre a renda e cotizacións do traballador e da empresa, menos as prestacións en efectivo. Para unha persoa soa sen fillos co salario medio, en {cuna_es[0]?.anio} a cuña en España foi do {formatNumber(cuna_es[0]?.es, 1)} %: {formatNumber(cuna_es[0]?.irpf, 1)} puntos de IRPF, {formatNumber(cuna_es[0]?.cot_trab, 1)} de cotizacións do traballador e {formatNumber(cuna_es[0]?.cot_emp, 1)} de cotizacións da empresa. A media da OCDE foi do {formatNumber(cuna_es[0]?.ocde, 1)} % e España ocupa o posto {cuna_es[0]?.puesto} de {cuna_es[0]?.paises} países.

<BarChart
    data={cuna_paises}
    x=pais
    y=cuna_fiscal_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Cuña fiscal dunha persoa soa sen fillos co salario medio, % do custo laboral, {cuna_es[0]?.anio}"
/>

<LineChart
    data={cuna_serie}
    x=anio_txt
    y=cuna_fiscal_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% do custo laboral"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'OCDE': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Cuña fiscal dunha persoa soa sen fillos co salario medio"
/>

<BarChart
    data={cuna_partes}
    x=anio_txt
    y=pct
    series=parte
    type=stacked
    yFmt='0"%"'
    yAxisTitle="% do custo laboral"
    colorPalette={['#f59e0b', '#1d4ed8', '#b91c1c']}
    title="España: de que se compón a cuña fiscal do salario medio"
/>

<DataTable data={cuna_hogares_es} rows=all title="Cuña fiscal en España por tipo de fogar, {cuna_es[0]?.anio}">
    <Column id=hogar title="Fogar" />
    <Column id=cuna_fiscal_pct title="Cuña fiscal (% do custo laboral)" fmt='0.0"%"' />
</DataTable>

## Por comunidade autónoma

Cota do IRPF por habitante en {ccaa[0]?.anio}, en euros de {ccaa[0]?.anio_base}. A cota inclúe a parte estatal e a autonómica do imposto, e depende sobre todo da renda de cada comunidade e, en menor medida, da súa tarifa autonómica. A máis alta é a de {ccaa_extremos[0]?.max_nombre} ({formatNumber(ccaa_extremos[0]?.max_valor, 0)} euros) e, sen contar Ceuta e Melilla, que teñen unha bonificación do 60 %, a máis baixa é a de {ccaa_extremos[0]?.min_nombre} ({formatNumber(ccaa_extremos[0]?.min_valor, 0)} euros). A media do réxime común é de {formatNumber(ccaa_es[0]?.cuota_eur_hab_real, 0)} euros. O País Vasco e Navarra non aparecen porque xestionan o seu propio IRPF.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: AEAT"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'cuota_eur_hab_real', title: 'Cota do IRPF por habitante', fmt: '#,##0" €"'},
        {id: 'tipo_medio_pct', title: 'Tipo medio', fmt: '0.0"%"'},
        {id: 'cuota_media_eur_real', title: 'Cota por declaración con cota', fmt: '#,##0" €"'}
    ]}
/>

<DataTable data={ccaa} rows=all link=ruta>
    <Column id=comunidad title="Comunidade" />
    <Column id=cuota_eur_hab_real title="Cota por habitante (€)" fmt='#,##0' contentType=colorscale colorScale=negative />
    <Column id=cuota_media_eur_real title="Cota por declaración con cota (€)" fmt='#,##0' />
    <Column id=rend_medio_eur_real title="Rendementos por declaración (€)" fmt='#,##0' />
    <Column id=tipo_medio_pct title="Tipo medio" fmt='0.0"%"' />
    <Column id=declarantes_por_100_hab title="Declaracións con cota por 100 hab." fmt='0.0' />
    <Column id=indice_kakwani title="Kakwani" fmt='0.000' />
</DataTable>

---

## Fontes e notas

- **Reparto do IRPF por decís, cuantís altos e comunidades:** [AEAT, Distribución das declaracións de IRPF](https://sede.agenciatributaria.gob.es/static_files/Sede/Tema/Estadisticas/Recaudacion_Tributaria/Informes_anuales/DistribucionesIRPF.xlsx), actualización da [nota 3 do Informe Anual de Recadación 2020](https://sede.agenciatributaria.gob.es/static_files/AEAT/Estudios/Estadisticas/Informes_Estadisticos/Informes_Anuales_de_Recaudacion_Tributaria/Ejercicio_2020/Nota3.pdf), cos índices de Gini e Kakwani. Inclúe as declaracións con cota positiva (a AEAT exclúe as que darían un tipo medio negativo).
- **Tramos de rendementos e declaracións sen cota:** [AEAT, Estatística dos declarantes do IRPF](https://sede.agenciatributaria.gob.es/Sede/datosabiertos/catalogo/hacienda/Estadistica_de_los_declarantes_del_IRPF.shtml), partidas de cota resultante da autoliquidación e bases impoñibles xeral e do aforro por tramos, desde 2007.
- **Recadación e tipos efectivos:** [AEAT, Informe Anual de Recadación Tributaria](https://sede.agenciatributaria.gob.es/Sede/datosabiertos/catalogo/hacienda/Informes_anuales_de_Recaudacion_Tributaria.shtml), cadros 1.6 e 1.3. Antes de 2005 o IRPF e Sociedades clasifícanse doutro xeito.
- **Presión fiscal en Europa:** [Eurostat, gov_10a_taxag](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_taxag/default/table) (administracións públicas e institucións da UE, % do PIB).
- **Tipos implícitos:** [Comisión Europea, Data on Taxation Trends](https://taxation-customs.ec.europa.eu/taxation/economic-analysis-taxation/data-taxation-trends_en), perfís de país.
- **Cuña fiscal:** [OCDE, Taxing Wages](https://www.oecd.org/en/publications/taxing-wages_20725124.html) (datos da API de OECD Data Explorer).
- **Elaboración propia:** a curva de concentración, o reparto por grupos, o tipo medio para unha mesma renda real e os límites dos tramos en euros constantes calcúlanse a partir das táboas da AEAT; o método está en `docs/elaboracion-propia/impuestos.md`. Euros constantes co IPC medio anual do INE; habitantes do padrón do INE (para o IRPF de España, sen o País Vasco nin Navarra).
