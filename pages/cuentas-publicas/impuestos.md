---
title: "Impuestos: quién paga y cuánto"
description: "Quién paga el IRPF en España: reparto de la cuota por deciles y por el 1 % de mayor renta, declaraciones que no pagan, tipo medio por renta, progresividad en frío, recaudación por figura por habitante, presión fiscal frente a la UE y cuña fiscal frente a la OCDE."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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
    t.ruta,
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

# 🧾 Impuestos: quién paga y cuánto

Quién sostiene el impuesto sobre la renta (IRPF), cuántas declaraciones no pagan nada, qué tipo medio soporta cada nivel de renta y cuánto pesan los impuestos en España frente a Europa. La recaudación agregada por tipo de tributo, con las cotizaciones sociales, está en [Ingresos públicos](/cuentas-publicas/ingresos). Los datos del IRPF son de las **declaraciones anuales del territorio de régimen común**: no incluyen País Vasco ni Navarra, que tienen su propio IRPF foral.

<Grid cols=3>
    <KpiCard
        title="Parte del IRPF que paga el 10 % de mayor renta"
        value={reparto_ult[0]?.top10_cuota}
        formattedValue="{formatNumber(reparto_ult[0]?.top10_cuota, 1)} %"
        period="{reparto_ult[0]?.anio} · declara el {formatNumber(reparto_ult[0]?.top10_rend, 1)} % de los rendimientos"
        direction="neutral"
        source="AEAT"
        sparklineData={serie_top10.map(d => ({...d, y: d.cuota_pct}))}
    />
    <KpiCard
        title="Parte del IRPF que paga el 1 % de mayor renta"
        value={reparto_ult[0]?.top1_cuota}
        formattedValue="{formatNumber(reparto_ult[0]?.top1_cuota, 1)} %"
        period="{reparto_ult[0]?.anio} · declara el {formatNumber(reparto_ult[0]?.top1_rend, 1)} % de los rendimientos"
        direction="neutral"
        source="AEAT"
        sparklineData={serie_top1.map(d => ({...d, y: d.cuota_pct}))}
    />
    <KpiCard
        title="Declaraciones que no pagan IRPF"
        value={sin_cuota[0]?.sin_cuota_pct}
        formattedValue="{formatNumber(sin_cuota[0]?.sin_cuota_pct, 1)} %"
        period="{sin_cuota[0]?.anio} · {formatNumber(sin_cuota[0]?.sin_cuota / 1e6, 1)} millones de {formatNumber(sin_cuota[0]?.liquidaciones / 1e6, 1)} sin cuota a pagar"
        direction="neutral"
        source="AEAT"
        sparklineData={tramos_total.map(d => ({...d, y: d.sin_cuota_pct}))}
    />
    <KpiCard
        title="Recaudación tributaria por habitante"
        value={recaudacion_ult[0]?.total_hab}
        formattedValue="{formatNumber(recaudacion_ult[0]?.total_hab, 0)} €"
        period="{recaudacion_ult[0]?.anio}, euros de {recaudacion_ult[0]?.anio_base} · {formatNumber(recaudacion_ult[0]?.total_meur / 1000, 1)} mil M€ corrientes en total"
        direction="neutral"
        source="AEAT"
        sparklineData={recaudacion_total.map(d => ({...d, y: d.recaudacion_eur_hab_real}))}
    />
    <KpiCard
        title="Presión fiscal"
        value={ue_resumen[0]?.es}
        formattedValue="{formatNumber(ue_resumen[0]?.es, 1)} % del PIB"
        period="{ue_resumen[0]?.anio} · impuestos y cotizaciones · media UE-27: {formatNumber(ue_resumen[0]?.ue, 1)} %"
        direction="neutral"
        source="Eurostat"
        sparklineData={ue_serie_es.map(d => ({...d, y: d.pct_pib}))}
    />
    <KpiCard
        title="Cuña fiscal sobre el salario medio"
        value={cuna_es[0]?.es}
        formattedValue="{formatNumber(cuna_es[0]?.es, 1)} %"
        period="{cuna_es[0]?.anio} · soltero sin hijos, % del coste laboral · media OCDE: {formatNumber(cuna_es[0]?.ocde, 1)} %"
        direction="neutral"
        source="OCDE"
        sparklineData={cuna_serie_es.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
</Grid>

## ¿Quién paga el IRPF?

La Agencia Tributaria ordena las declaraciones con cuota de menor a mayor rendimiento y las divide en diez grupos iguales (deciles). En {reparto_ult[0]?.anio}, el **10 % de declaraciones con más rendimientos pagó el {formatNumber(reparto_ult[0]?.top10_cuota, 1)} % de la cuota del IRPF** con el {formatNumber(reparto_ult[0]?.top10_rend, 1)} % de los rendimientos declarados, y el 1 % superior pagó el {formatNumber(reparto_ult[0]?.top1_cuota, 1)} % (una cuota media de {formatNumber(reparto_ult[0]?.top1_cuota_media, 0)} euros de {reparto_ult[0]?.anio_base}). La mitad con menos rendimientos declaró el {formatNumber(reparto_ult[0]?.mitad_rend, 1)} % de las rentas y pagó el {formatNumber(reparto_ult[0]?.mitad_cuota, 1)} % del impuesto.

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
    title="Reparto de los rendimientos y de la cuota del IRPF por deciles, {reparto_ult[0]?.anio}"
/>

<DataTable data={deciles_tabla} rows=all title="Deciles y cuantiles altos, {reparto_ult[0]?.anio} (euros de {reparto_ult[0]?.anio_base} salvo el límite)">
    <Column id=cuantil_nombre title="Grupo" />
    <Column id=limite_eur title="Límite (€ del año)" fmt='#,##0' />
    <Column id=rend_medio_eur_real title="Rendimientos medios" fmt='#,##0' />
    <Column id=cuota_media_eur_real title="Cuota media" fmt='#,##0' />
    <Column id=tipo_medio_pct title="Tipo medio" fmt='0.0"%"' />
    <Column id=rendimientos_pct title="% de los rendimientos" fmt='0.0"%"' />
    <Column id=cuota_pct title="% de la cuota" fmt='0.0"%"' contentType=colorscale colorScale=negative />
    <Column id=trabajo_pct title="Del trabajo" fmt='0"%"' />
    <Column id=capital_ganancias_pct title="Capital y ganancias" fmt='0"%"' />
    <Column id=actividades_pct title="Actividades económicas" fmt='0"%"' />
</DataTable>

<small>El límite del decil es el rendimiento más alto del grupo; en el 1 %, 0,1 % y 0,01 % superior es el más bajo. Esos tres grupos están dentro del decil 10. Rendimientos: trabajo, capital, actividades económicas, ganancias patrimoniales e imputaciones de renta, antes de reducciones. Cuota: la cuota resultante de la autoliquidación, lo que corresponde pagar por el año antes de restar las retenciones ya practicadas.</small>

## ¿Cuántas declaraciones no pagan?

El reparto anterior solo cuenta las declaraciones que pagan. Si se cuentan todas, en {sin_cuota[0]?.anio} el {formatNumber(sin_cuota[0]?.sin_cuota_pct, 1)} % de los {formatNumber(sin_cuota[0]?.liquidaciones / 1e6, 1)} millones de liquidaciones del IRPF no tuvo cuota a pagar; entre las de menos de 6.000 euros de rendimientos, el {formatNumber(sin_cuota[0]?.sin_cuota_bajos, 1)} %. La mayoría presenta la declaración para que le devuelvan las retenciones. Una declaración conjunta cuenta una sola vez.

<DataTable data={tramos_ult} rows=all title="Liquidaciones del IRPF por tramo de rendimientos, {tramos_ult[0]?.anio}">
    <Column id=tramo title="Rendimientos e imputaciones" />
    <Column id=liquidaciones title="Liquidaciones" fmt='#,##0' />
    <Column id=liquidaciones_pct title="% del total" fmt='0.0"%"' />
    <Column id=sin_cuota_pct title="% sin cuota" fmt='0.0"%"' contentType=colorscale colorScale=positive />
    <Column id=cuota_pct title="% de la cuota" fmt='0.0"%"' />
    <Column id=tipo_efectivo_pct title="Tipo efectivo sobre la base" fmt='0.0"%"' />
    <Column id=cuota_media_eur_real title="Cuota por liquidación (€ de {tramos_ult[0]?.anio_base})" fmt='#,##0' />
</DataTable>

<LineChart
    data={tramos_total}
    x=anio_txt
    y=sin_cuota_pct
    yFmt='0.0"%"'
    yAxisTitle="% de las liquidaciones"
    startingAtZero={false}
    colorPalette={['#1d4ed8']}
    title="Liquidaciones del IRPF sin cuota a pagar (% del total)"
/>

## Cuánto se concentra el impuesto

Elaboración propia a partir de los deciles de la AEAT. La curva une el porcentaje acumulado de declaraciones (de menos a más rendimientos) con el porcentaje acumulado de la cuota que pagan. Si todos pagaran lo mismo, la curva sería la diagonal; si el impuesto fuera proporcional, coincidiría con la curva de rendimientos. Cuanto más se hunde por debajo de esta, más progresivo es el impuesto.

<LineChart
    data={curva}
    x=punto
    y=acumulado
    series=serie
    xFmt='0'
    yFmt='0"%"'
    xAxisTitle="% acumulado de declaraciones (de menos a más rendimientos)"
    yAxisTitle="% acumulado"
    colorPalette={['#b91c1c', '#fca5a5', '#94a3b8', '#1d4ed8']}
    title="Curva de concentración del IRPF"
/>

Entre {reparto_ini[0]?.anio} y {reparto_ult[0]?.anio} la parte de la cuota que paga el 10 % superior pasó del {formatNumber(reparto_ini[0]?.top10_cuota, 1)} % al {formatNumber(reparto_ult[0]?.top10_cuota, 1)} %, y la del 1 % superior, del {formatNumber(reparto_ini[0]?.top1_cuota, 1)} % al {formatNumber(reparto_ult[0]?.top1_cuota, 1)} %.

<LineChart
    data={serie_grupos}
    x=anio_txt
    y=cuota_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% de la cuota del IRPF"
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c', '#f59e0b']}
    title="Parte de la cuota del IRPF que paga cada grupo de declaraciones"
/>

El índice de Kakwani que calcula la AEAT resume la progresividad: es la diferencia entre lo concentrada que está la cuota y lo concentrada que está la renta (índice de Gini). Cuanto más alto, más progresivo.

<LineChart
    data={indices}
    x=anio_txt
    y=valor
    series=indice
    yFmt='0.00'
    yAxisTitle="índice (0-1)"
    colorPalette={['#64748b', '#b91c1c']}
    title="Desigualdad de los rendimientos declarados y progresividad del IRPF"
/>

## El tipo medio según la renta

Tipo medio de cada grupo: cuota entre rendimientos. Sube con la renta, pero en el 0,1 % y el 0,01 % superior se estanca o baja: en esos grupos pesan más los dividendos y las ganancias patrimoniales, que tributan en la base del ahorro a tipos más bajos que el trabajo. En 2012-2014 estuvo en vigor un gravamen complementario.

<LineChart
    data={tipo_deciles}
    x=cuantil_nombre
    y=tipo_medio_pct
    series=anio_txt
    sort=false
    yFmt='0"%"'
    yAxisTitle="cuota / rendimientos"
    colorPalette={['#cbd5e1', '#94a3b8', '#64748b', '#b91c1c']}
    title="Tipo medio del IRPF por decil y cuantil alto"
/>

## La misma renta, más impuesto

Elaboración propia. Los tramos de la tarifa y los mínimos personales del IRPF se fijan en euros y apenas se han actualizado con la inflación: con la misma renta real se acaba pagando un tipo mayor (progresividad en frío). La gráfica estima, para cada año, el tipo medio que corresponde a unos mismos rendimientos en euros de {renta_real_hitos[0]?.anio_base}, interpolando entre los grupos de la AEAT; recoge a la vez la inflación y los cambios de ley. Unos rendimientos de 30.000 euros de {renta_real_hitos[0]?.anio_base} pagaban un tipo medio del {formatNumber(renta_real_hitos[0]?.t30_ini, 1)} % en 2007 y del {formatNumber(renta_real_hitos[0]?.t30_fin, 1)} % en {renta_real_hitos[0]?.anio_fin}; unos de 20.000 euros, del {formatNumber(renta_real_hitos[0]?.t20_ini, 1)} % y del {formatNumber(renta_real_hitos[0]?.t20_fin, 1)} %.

<LineChart
    data={renta_real}
    x=anio_txt
    y=tipo_medio_pct
    series=renta
    yFmt='0.0"%"'
    yAxisTitle="tipo medio estimado"
    colorPalette={['#93c5fd', '#60a5fa', '#2563eb', '#1e40af', '#b91c1c']}
    title="Tipo medio del IRPF para unos mismos rendimientos en euros de {renta_real_hitos[0]?.anio_base}"
/>

Los tramos de la estadística también son fijos: el límite de 21.000 euros de 2007 equivale a {formatNumber(frio[0]?.l21_2007, 0)} euros de {frio[0]?.anio_base}, y el de {tramos_ult[0]?.anio}, a {formatNumber(frio[0]?.l21_ult, 0)}.

## Cuánto se recauda por cada impuesto

Ingresos tributarios del Estado antes de repartirlos con comunidades y ayuntamientos (criterio de caja, netos de devoluciones), por habitante y en euros de {recaudacion_ult[0]?.anio_base}. En {recaudacion_ult[0]?.anio} el IRPF aportó {formatNumber(recaudacion_ult[0]?.irpf_hab, 0)} euros por habitante, el {formatNumber(recaudacion_ult[0]?.irpf_peso, 1)} % del total, y el IVA {formatNumber(recaudacion_ult[0]?.iva_hab, 0)} euros ({formatNumber(recaudacion_ult[0]?.iva_peso, 1)} %). Esta serie no incluye las cotizaciones sociales ni los tributos propios de comunidades y ayuntamientos, que sí están en [Ingresos públicos](/cuentas-publicas/ingresos).

<BarChart
    data={recaudacion_figuras}
    x=anio_txt
    y=recaudacion_eur_hab_real
    series=figura
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, euros de {recaudacion_ult[0]?.anio_base}"
    colorPalette={['#b91c1c', '#1d4ed8', '#f59e0b', '#0f766e', '#7c3aed', '#94a3b8']}
    title="Recaudación tributaria por habitante y figura, descontada la inflación"
/>

La AEAT calcula también tipos efectivos: lo que se recauda de cada impuesto entre su base en la economía. No son los tipos legales sino la media de lo que realmente se paga, con exenciones, tipos reducidos y deducciones.

<LineChart
    data={tipos_efectivos}
    x=anio_txt
    y=tipo_efectivo_pct
    series=impuesto
    yFmt='0.0"%"'
    yAxisTitle="% de la base"
    colorPalette={['#b91c1c', '#1d4ed8', '#f59e0b', '#0f766e']}
    title="Tipos efectivos de los principales impuestos (AEAT)"
/>

## ¿Mucho o poco? España frente a Europa

En {ue_resumen[0]?.anio} los impuestos y cotizaciones sociales de España sumaron el **{formatNumber(ue_resumen[0]?.es, 1)} % del PIB**, frente al {formatNumber(ue_resumen[0]?.ue, 1)} % de la media de la UE-27. España es el país número {ue_resumen[0]?.puesto} de {ue_resumen[0]?.paises} de la UE por presión fiscal.

<BarChart
    data={ue_total_paises}
    x=pais
    y=pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Impuestos y cotizaciones sociales en % del PIB, {ue_resumen[0]?.anio}"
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
    title="Presión fiscal (impuestos y cotizaciones, % del PIB)"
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
    title="Recaudación por figura en % del PIB, {ue_resumen[0]?.anio}"
/>

La Comisión Europea calcula tipos implícitos: lo recaudado sobre el trabajo o el consumo entre la renta del trabajo o el gasto en consumo. En {implicitos_es[0]?.anio} el tipo implícito sobre el trabajo era del {formatNumber(implicitos_es[0]?.es_trabajo, 1)} % en España y del {formatNumber(implicitos_es[0]?.ue_trabajo, 1)} % en la UE; sobre el consumo, del {formatNumber(implicitos_es[0]?.es_consumo, 1)} % y del {formatNumber(implicitos_es[0]?.ue_consumo, 1)} %.

<BarChart
    data={implicitos_tipos}
    x=base
    y=tipo_implicito_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Tipos implícitos sobre el trabajo y el consumo, {implicitos_es[0]?.anio}"
/>

## La cuña fiscal sobre el salario

La OCDE calcula qué parte del coste laboral de un asalariado se va en impuesto sobre la renta y cotizaciones del trabajador y de la empresa, menos las prestaciones en efectivo. Para un soltero sin hijos con el salario medio, en {cuna_es[0]?.anio} la cuña en España fue del {formatNumber(cuna_es[0]?.es, 1)} %: {formatNumber(cuna_es[0]?.irpf, 1)} puntos de IRPF, {formatNumber(cuna_es[0]?.cot_trab, 1)} de cotizaciones del trabajador y {formatNumber(cuna_es[0]?.cot_emp, 1)} de cotizaciones de la empresa. La media de la OCDE fue del {formatNumber(cuna_es[0]?.ocde, 1)} % y España ocupa el puesto {cuna_es[0]?.puesto} de {cuna_es[0]?.paises} países.

<BarChart
    data={cuna_paises}
    x=pais
    y=cuna_fiscal_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Cuña fiscal del soltero sin hijos con el salario medio, % del coste laboral, {cuna_es[0]?.anio}"
/>

<LineChart
    data={cuna_serie}
    x=anio_txt
    y=cuna_fiscal_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% del coste laboral"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'OCDE': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Cuña fiscal del soltero sin hijos con el salario medio"
/>

<BarChart
    data={cuna_partes}
    x=anio_txt
    y=pct
    series=parte
    type=stacked
    yFmt='0"%"'
    yAxisTitle="% del coste laboral"
    colorPalette={['#f59e0b', '#1d4ed8', '#b91c1c']}
    title="España: de qué se compone la cuña fiscal del salario medio"
/>

<DataTable data={cuna_hogares_es} rows=all title="Cuña fiscal en España por tipo de hogar, {cuna_es[0]?.anio}">
    <Column id=hogar title="Hogar" />
    <Column id=cuna_fiscal_pct title="Cuña fiscal (% del coste laboral)" fmt='0.0"%"' />
</DataTable>

## Por comunidad autónoma

Cuota del IRPF por habitante en {ccaa[0]?.anio}, en euros de {ccaa[0]?.anio_base}. La cuota incluye la parte estatal y la autonómica del impuesto, y depende sobre todo de la renta de cada comunidad y, en menor medida, de su tarifa autonómica. La más alta es la de {ccaa_extremos[0]?.max_nombre} ({formatNumber(ccaa_extremos[0]?.max_valor, 0)} euros) y, sin contar Ceuta y Melilla, que tienen una bonificación del 60 %, la más baja la de {ccaa_extremos[0]?.min_nombre} ({formatNumber(ccaa_extremos[0]?.min_valor, 0)} euros). La media del régimen común es de {formatNumber(ccaa_es[0]?.cuota_eur_hab_real, 0)} euros. País Vasco y Navarra no aparecen porque gestionan su propio IRPF.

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
        {id: 'cuota_eur_hab_real', title: 'Cuota del IRPF por habitante', fmt: '#,##0" €"'},
        {id: 'tipo_medio_pct', title: 'Tipo medio', fmt: '0.0"%"'},
        {id: 'cuota_media_eur_real', title: 'Cuota por declaración con cuota', fmt: '#,##0" €"'}
    ]}
/>

<DataTable data={ccaa} rows=all link=ruta>
    <Column id=comunidad title="Comunidad" />
    <Column id=cuota_eur_hab_real title="Cuota por habitante (€)" fmt='#,##0' contentType=colorscale colorScale=negative />
    <Column id=cuota_media_eur_real title="Cuota por declaración con cuota (€)" fmt='#,##0' />
    <Column id=rend_medio_eur_real title="Rendimientos por declaración (€)" fmt='#,##0' />
    <Column id=tipo_medio_pct title="Tipo medio" fmt='0.0"%"' />
    <Column id=declarantes_por_100_hab title="Declaraciones con cuota por 100 hab." fmt='0.0' />
    <Column id=indice_kakwani title="Kakwani" fmt='0.000' />
</DataTable>

---

## Fuentes y notas

- **Reparto del IRPF por deciles, cuantiles altos y comunidades:** [AEAT, Distribución de las declaraciones de IRPF](https://sede.agenciatributaria.gob.es/static_files/Sede/Tema/Estadisticas/Recaudacion_Tributaria/Informes_anuales/DistribucionesIRPF.xlsx), actualización de la [nota 3 del Informe Anual de Recaudación 2020](https://sede.agenciatributaria.gob.es/static_files/AEAT/Estudios/Estadisticas/Informes_Estadisticos/Informes_Anuales_de_Recaudacion_Tributaria/Ejercicio_2020/Nota3.pdf), con los índices de Gini y Kakwani. Incluye las declaraciones con cuota positiva (la AEAT excluye las que darían tipo medio negativo).
- **Tramos de rendimientos y declaraciones sin cuota:** [AEAT, Estadística de los declarantes del IRPF](https://sede.agenciatributaria.gob.es/Sede/datosabiertos/catalogo/hacienda/Estadistica_de_los_declarantes_del_IRPF.shtml), partidas de cuota resultante de la autoliquidación y bases imponibles general y del ahorro por tramos, desde 2007.
- **Recaudación y tipos efectivos:** [AEAT, Informe Anual de Recaudación Tributaria](https://sede.agenciatributaria.gob.es/Sede/datosabiertos/catalogo/hacienda/Informes_anuales_de_Recaudacion_Tributaria.shtml), cuadros 1.6 y 1.3. Antes de 2005 IRPF y Sociedades se clasifican de otra manera.
- **Presión fiscal en Europa:** [Eurostat, gov_10a_taxag](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_taxag/default/table) (administraciones públicas e instituciones de la UE, % del PIB).
- **Tipos implícitos:** [Comisión Europea, Data on Taxation Trends](https://taxation-customs.ec.europa.eu/taxation/economic-analysis-taxation/data-taxation-trends_en), perfiles de país.
- **Cuña fiscal:** [OCDE, Taxing Wages](https://www.oecd.org/en/publications/taxing-wages_20725124.html) (datos de la API de OECD Data Explorer).
- **Elaboración propia:** la curva de concentración, el reparto por grupos, el tipo medio para una misma renta real y los límites de los tramos en euros constantes se calculan a partir de las tablas de la AEAT; el método está en `docs/elaboracion-propia/impuestos.md`. Euros constantes con el IPC medio anual del INE; habitantes del padrón del INE (para el IRPF de España, sin País Vasco ni Navarra).
