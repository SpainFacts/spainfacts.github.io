---
title: "Zergak: nork ordaintzen du eta zenbat"
description: "Nork ordaintzen duen PFEZa dezilka, zenbat aitorpenek ez duten ordaintzen, batez besteko tasa errentaren arabera, zerga bakoitzaren bilketa eta zerga-presioa eta zerga-ziria EB eta ELGArekin alderatuta."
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
    '/eu' || t.ruta AS ruta,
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

# 🧾 Zergak: nork ordaintzen du eta zenbat

Nork eusten dion errentaren gaineko zergari (PFEZ/IRPF), zenbat aitorpenek ez duten ezer ordaintzen, errenta-maila bakoitzak zer batez besteko tasa jasaten duen eta zenbat pisatzen duten zergek Espainian Europarekin alderatuta. Zerga motaren araberako bilketa osoa, gizarte-kotizazioekin, [Diru-sarrera publikoak](/eu/cuentas-publicas/ingresos) orrian dago. PFEZaren datuak **erregimen erkideko lurraldeko urteko aitorpenenak** dira: ez dute Euskadi eta Nafarroa barne hartzen, foru-PFEZ propioa baitute.

<Grid cols=3>
    <KpiCard
        title="Errenta handieneko % 10ak ordaintzen duen PFEZaren zatia"
        value={reparto_ult[0]?.top10_cuota}
        formattedValue="% {formatNumber(reparto_ult[0]?.top10_cuota, 1)}"
        period="{reparto_ult[0]?.anio} · etekinen % {formatNumber(reparto_ult[0]?.top10_rend, 1)} aitortzen du"
        direction="neutral"
        source="AEAT"
        sparklineData={serie_top10.map(d => ({...d, y: d.cuota_pct}))}
    />
    <KpiCard
        title="Errenta handieneko % 1ak ordaintzen duen PFEZaren zatia"
        value={reparto_ult[0]?.top1_cuota}
        formattedValue="% {formatNumber(reparto_ult[0]?.top1_cuota, 1)}"
        period="{reparto_ult[0]?.anio} · etekinen % {formatNumber(reparto_ult[0]?.top1_rend, 1)} aitortzen du"
        direction="neutral"
        source="AEAT"
        sparklineData={serie_top1.map(d => ({...d, y: d.cuota_pct}))}
    />
    <KpiCard
        title="PFEZik ordaintzen ez duten aitorpenak"
        value={sin_cuota[0]?.sin_cuota_pct}
        formattedValue="% {formatNumber(sin_cuota[0]?.sin_cuota_pct, 1)}"
        period="{sin_cuota[0]?.anio} · {formatNumber(sin_cuota[0]?.liquidaciones / 1e6, 1)} milioitik {formatNumber(sin_cuota[0]?.sin_cuota / 1e6, 1)} milioi ordaintzeko kuotarik gabe"
        direction="neutral"
        source="AEAT"
        sparklineData={tramos_total.map(d => ({...d, y: d.sin_cuota_pct}))}
    />
    <KpiCard
        title="Zerga-bilketa biztanleko"
        value={recaudacion_ult[0]?.total_hab}
        formattedValue="{formatNumber(recaudacion_ult[0]?.total_hab, 0)} €"
        period="{recaudacion_ult[0]?.anio}, {recaudacion_ult[0]?.anio_base}ko eurotan · guztira {formatNumber(recaudacion_ult[0]?.total_meur / 1000, 1)} mila M€ korronte"
        direction="neutral"
        source="AEAT"
        sparklineData={recaudacion_total.map(d => ({...d, y: d.recaudacion_eur_hab_real}))}
    />
    <KpiCard
        title="Zerga-presioa"
        value={ue_resumen[0]?.es}
        formattedValue="BPGaren % {formatNumber(ue_resumen[0]?.es, 1)}"
        period="{ue_resumen[0]?.anio} · zergak eta kotizazioak · EB-27ko batez bestekoa: % {formatNumber(ue_resumen[0]?.ue, 1)}"
        direction="neutral"
        source="Eurostat"
        sparklineData={ue_serie_es.map(d => ({...d, y: d.pct_pib}))}
    />
    <KpiCard
        title="Zerga-ziria batez besteko soldatan"
        value={cuna_es[0]?.es}
        formattedValue="% {formatNumber(cuna_es[0]?.es, 1)}"
        period="{cuna_es[0]?.anio} · seme-alabarik gabeko pertsona bakarra, lan-kostuaren % · ELGAko batez bestekoa: % {formatNumber(cuna_es[0]?.ocde, 1)}"
        direction="neutral"
        source="ELGA"
        sparklineData={cuna_serie_es.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
</Grid>

## Nork ordaintzen du PFEZa?

Zerga Agentziak kuota duten aitorpenak etekin txikienetik handienera ordenatzen ditu eta hamar talde berdinetan banatzen ditu (dezilak). {reparto_ult[0]?.anio}an, **etekin gehien zituzten aitorpenen % 10ak PFEZaren kuotaren % {formatNumber(reparto_ult[0]?.top10_cuota, 1)} ordaindu zuen**, aitortutako etekinen % {formatNumber(reparto_ult[0]?.top10_rend, 1)}rekin, eta goiko % 1ak % {formatNumber(reparto_ult[0]?.top1_cuota, 1)} ordaindu zuen ({reparto_ult[0]?.anio_base}ko {formatNumber(reparto_ult[0]?.top1_cuota_media, 0)} euroko batez besteko kuota). Etekin gutxien zituen erdiak errenten % {formatNumber(reparto_ult[0]?.mitad_rend, 1)} aitortu zuen eta zergaren % {formatNumber(reparto_ult[0]?.mitad_cuota, 1)} ordaindu zuen.

<BarChart
    data={deciles_barras}
    x=cuantil_nombre
    y=porcentaje
    series=reparto
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="guztizkoaren %"
    seriesColors={{'Parte de la cuota del IRPF': '#b91c1c', 'Parte de los rendimientos declarados': '#94a3b8'}}
    title="Etekinen eta PFEZaren kuotaren banaketa dezilka, {reparto_ult[0]?.anio}"
/>

<DataTable data={deciles_tabla} rows=all title="Dezilak eta kuantil altuak, {reparto_ult[0]?.anio} ({reparto_ult[0]?.anio_base}ko eurotan, muga izan ezik)">
    <Column id=cuantil_nombre title="Taldea" />
    <Column id=limite_eur title="Muga (urteko €)" fmt='#,##0' />
    <Column id=rend_medio_eur_real title="Batez besteko etekinak" fmt='#,##0' />
    <Column id=cuota_media_eur_real title="Batez besteko kuota" fmt='#,##0' />
    <Column id=tipo_medio_pct title="Batez besteko tasa" fmt='0.0"%"' />
    <Column id=rendimientos_pct title="Etekinen %" fmt='0.0"%"' />
    <Column id=cuota_pct title="Kuotaren %" fmt='0.0"%"' contentType=colorscale colorScale=negative />
    <Column id=trabajo_pct title="Lanetik" fmt='0"%"' />
    <Column id=capital_ganancias_pct title="Kapitala eta irabaziak" fmt='0"%"' />
    <Column id=actividades_pct title="Jarduera ekonomikoak" fmt='0"%"' />
</DataTable>

<small>Dezilaren muga taldeko etekinik handiena da; goiko % 1ean, % 0,1ean eta % 0,01ean, txikiena. Hiru talde horiek 10. dezilaren barruan daude. Etekinak: lana, kapitala, jarduera ekonomikoak, ondare-irabaziak eta errenta-egozpenak, murrizketen aurretik. Kuota: autolikidazioaren ondoriozko kuota, urteagatik ordaindu behar dena, dagoeneko egindako atxikipenak kendu aurretik.</small>

## Zenbat aitorpenek ez dute ordaintzen?

Aurreko banaketak ordaintzen duten aitorpenak baino ez ditu zenbatzen. Guztiak zenbatuz gero, {sin_cuota[0]?.anio}an PFEZaren {formatNumber(sin_cuota[0]?.liquidaciones / 1e6, 1)} milioi likidazioen % {formatNumber(sin_cuota[0]?.sin_cuota_pct, 1)}k ez zuen ordaintzeko kuotarik izan; 6.000 eurotik beherako etekinak zituztenen artean, % {formatNumber(sin_cuota[0]?.sin_cuota_bajos, 1)}k. Gehienek atxikipenak itzul diezazkieten aurkezten dute aitorpena. Baterako aitorpen batek behin bakarrik zenbatzen du.

<DataTable data={tramos_ult} rows=all title="PFEZaren likidazioak etekin-tarteka, {tramos_ult[0]?.anio}">
    <Column id=tramo title="Etekinak eta egozpenak" />
    <Column id=liquidaciones title="Likidazioak" fmt='#,##0' />
    <Column id=liquidaciones_pct title="Guztizkoaren %" fmt='0.0"%"' />
    <Column id=sin_cuota_pct title="Kuotarik gabeko %" fmt='0.0"%"' contentType=colorscale colorScale=positive />
    <Column id=cuota_pct title="Kuotaren %" fmt='0.0"%"' />
    <Column id=tipo_efectivo_pct title="Oinarriaren gaineko tasa efektiboa" fmt='0.0"%"' />
    <Column id=cuota_media_eur_real title="Kuota likidazioko ({tramos_ult[0]?.anio_base}ko €)" fmt='#,##0' />
</DataTable>

<LineChart
    data={tramos_total}
    x=anio_txt
    y=sin_cuota_pct
    yFmt='0.0"%"'
    yAxisTitle="likidazioen %"
    startingAtZero={false}
    colorPalette={['#1d4ed8']}
    title="Ordaintzeko kuotarik gabeko PFEZaren likidazioak (guztizkoaren %)"
/>

## Zenbat kontzentratzen den zerga

Egile propioaren lana, AEATren dezilak oinarri hartuta. Kurbak aitorpenen ehuneko metatua (etekin txikienetik handienera) eta ordaintzen duten kuotaren ehuneko metatua lotzen ditu. Denek gauza bera ordainduko balute, kurba diagonala izango litzateke; zerga proportzionala balitz, etekinen kurbarekin bat etorriko litzateke. Zenbat eta beherago egon azken horren azpitik, orduan eta progresiboagoa da zerga.

<LineChart
    data={curva}
    x=punto
    y=acumulado
    series=serie
    xFmt='0'
    yFmt='0"%"'
    xAxisTitle="aitorpenen % metatua (etekin txikienetik handienera)"
    yAxisTitle="% metatua"
    colorPalette={['#b91c1c', '#fca5a5', '#94a3b8', '#1d4ed8']}
    title="PFEZaren kontzentrazio-kurba"
/>

{reparto_ini[0]?.anio} eta {reparto_ult[0]?.anio} artean, goiko % 10ak ordaintzen duen kuotaren zatia % {formatNumber(reparto_ini[0]?.top10_cuota, 1)}tik % {formatNumber(reparto_ult[0]?.top10_cuota, 1)}ra pasatu zen, eta goiko % 1arena, % {formatNumber(reparto_ini[0]?.top1_cuota, 1)}tik % {formatNumber(reparto_ult[0]?.top1_cuota, 1)}ra.

<LineChart
    data={serie_grupos}
    x=anio_txt
    y=cuota_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="PFEZaren kuotaren %"
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c', '#f59e0b']}
    title="Aitorpen-talde bakoitzak ordaintzen duen PFEZaren kuotaren zatia"
/>

AEATk kalkulatzen duen Kakwani indizeak progresibitatea laburbiltzen du: kuotaren kontzentrazioaren eta errentaren kontzentrazioaren (Gini indizea) arteko aldea da. Zenbat eta handiagoa, orduan eta progresiboagoa.

<LineChart
    data={indices}
    x=anio_txt
    y=valor
    series=indice
    yFmt='0.00'
    yAxisTitle="indizea (0-1)"
    colorPalette={['#64748b', '#b91c1c']}
    title="Aitortutako etekinen desberdintasuna eta PFEZaren progresibitatea"
/>

## Batez besteko tasa errentaren arabera

Talde bakoitzaren batez besteko tasa: kuota zati etekinak. Errentarekin batera igotzen da, baina goiko % 0,1ean eta % 0,01ean geldiarazi edo jaitsi egiten da: talde horietan dibidenduek eta ondare-irabaziek pisu handiagoa dute, eta aurrezki-oinarrian lanak baino tasa txikiagoetan ordaintzen dute. 2012-2014an karga osagarri bat egon zen indarrean.

<LineChart
    data={tipo_deciles}
    x=cuantil_nombre
    y=tipo_medio_pct
    series=anio_txt
    sort=false
    yFmt='0"%"'
    yAxisTitle="kuota / etekinak"
    colorPalette={['#cbd5e1', '#94a3b8', '#64748b', '#b91c1c']}
    title="PFEZaren batez besteko tasa dezil eta kuantil altuka"
/>

## Errenta bera, zerga gehiago

Egile propioaren lana. PFEZaren tarifa-tarteak eta gutxieneko pertsonalak eurotan finkatzen dira eta ia ez dira inflazioaren arabera eguneratu: errenta erreal berarekin tasa handiagoa ordaintzen da azkenean (hotzeko progresibitatea). Grafikoak urte bakoitzerako kalkulatzen du {renta_real_hitos[0]?.anio_base}ko eurotan etekin berberei dagokien batez besteko tasa, AEATren taldeen artean interpolatuz; inflazioa eta lege-aldaketak batera jasotzen ditu. {renta_real_hitos[0]?.anio_base}ko 30.000 euroko etekinek % {formatNumber(renta_real_hitos[0]?.t30_ini, 1)}eko batez besteko tasa ordaintzen zuten 2007an eta % {formatNumber(renta_real_hitos[0]?.t30_fin, 1)}ekoa {renta_real_hitos[0]?.anio_fin}an; 20.000 eurokoek, % {formatNumber(renta_real_hitos[0]?.t20_ini, 1)} eta % {formatNumber(renta_real_hitos[0]?.t20_fin, 1)}.

<LineChart
    data={renta_real}
    x=anio_txt
    y=tipo_medio_pct
    series=renta
    yFmt='0.0"%"'
    yAxisTitle="batez besteko tasa estimatua"
    colorPalette={['#93c5fd', '#60a5fa', '#2563eb', '#1e40af', '#b91c1c']}
    title="PFEZaren batez besteko tasa {renta_real_hitos[0]?.anio_base}ko eurotan etekin berberetarako"
/>

Estatistikaren tarteak ere finkoak dira: 2007ko 21.000 euroko muga {frio[0]?.anio_base}ko {formatNumber(frio[0]?.l21_2007, 0)} euro dira, eta {tramos_ult[0]?.anio}koa, {formatNumber(frio[0]?.l21_ult, 0)}.

## Zenbat biltzen den zerga bakoitzeko

Estatuaren zerga-sarrerak, autonomia-erkidegoekin eta udalekin banatu aurretik (kutxa-irizpidea, itzulketak kenduta), biztanleko eta {recaudacion_ult[0]?.anio_base}ko eurotan. {recaudacion_ult[0]?.anio}an PFEZak {formatNumber(recaudacion_ult[0]?.irpf_hab, 0)} euro ekarri zituen biztanleko, guztizkoaren % {formatNumber(recaudacion_ult[0]?.irpf_peso, 1)}, eta BEZak {formatNumber(recaudacion_ult[0]?.iva_hab, 0)} euro (% {formatNumber(recaudacion_ult[0]?.iva_peso, 1)}). Serie honek ez ditu gizarte-kotizazioak ez erkidegoen eta udalen zerga propioak barne hartzen; horiek [Diru-sarrera publikoak](/eu/cuentas-publicas/ingresos) orrian daude.

<BarChart
    data={recaudacion_figuras}
    x=anio_txt
    y=recaudacion_eur_hab_real
    series=figura
    type=stacked
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko, {recaudacion_ult[0]?.anio_base}ko eurotan"
    colorPalette={['#b91c1c', '#1d4ed8', '#f59e0b', '#0f766e', '#7c3aed', '#94a3b8']}
    title="Zerga-bilketa biztanleko eta zerga motaka, inflazioa kenduta"
/>

AEATk tasa efektiboak ere kalkulatzen ditu: zerga bakoitzetik biltzen dena zati ekonomiako bere oinarria. Ez dira lege-tasak, benetan ordaintzen denaren batez bestekoa baizik, salbuespen, tasa murriztu eta kenkariekin.

<LineChart
    data={tipos_efectivos}
    x=anio_txt
    y=tipo_efectivo_pct
    series=impuesto
    yFmt='0.0"%"'
    yAxisTitle="oinarriaren %"
    colorPalette={['#b91c1c', '#1d4ed8', '#f59e0b', '#0f766e']}
    title="Zerga nagusien tasa efektiboak (AEAT)"
/>

## Asko ala gutxi? Espainia Europarekin alderatuta

{ue_resumen[0]?.anio}an Espainiako zergek eta gizarte-kotizazioek **BPGaren % {formatNumber(ue_resumen[0]?.es, 1)}** egin zuten, EB-27ko batez besteko % {formatNumber(ue_resumen[0]?.ue, 1)}aren aldean. Espainia EBko {ue_resumen[0]?.paises} herrialdeetatik {ue_resumen[0]?.puesto}. postuan dago zerga-presioari dagokionez.

<BarChart
    data={ue_total_paises}
    x=pais
    y=pct_pib
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Zergak eta gizarte-kotizazioak BPGaren %tan, {ue_resumen[0]?.anio}"
/>

<LineChart
    data={ue_serie}
    x=anio_txt
    y=pct_pib
    series=pais
    yFmt='0"%"'
    yAxisTitle="BPGaren %"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Zerga-presioa (zergak eta kotizazioak, BPGaren %)"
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
    title="Bilketa zerga motaka BPGaren %tan, {ue_resumen[0]?.anio}"
/>

Europako Batzordeak tasa inplizituak kalkulatzen ditu: lanaren edo kontsumoaren gainean biltzen dena zati lan-errenta edo kontsumo-gastua. {implicitos_es[0]?.anio}an lanaren gaineko tasa inplizitua % {formatNumber(implicitos_es[0]?.es_trabajo, 1)} zen Espainian eta % {formatNumber(implicitos_es[0]?.ue_trabajo, 1)} EBn; kontsumoaren gainekoa, % {formatNumber(implicitos_es[0]?.es_consumo, 1)} eta % {formatNumber(implicitos_es[0]?.ue_consumo, 1)}.

<BarChart
    data={implicitos_tipos}
    x=base
    y=tipo_implicito_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Lanaren eta kontsumoaren gaineko tasa inplizituak, {implicitos_es[0]?.anio}"
/>

## Zerga-ziria soldatan

ELGAk kalkulatzen du soldatapeko baten lan-kostuaren zer zati doan errentaren gaineko zergara eta langilearen eta enpresaren kotizazioetara, diruzko prestazioak kenduta. Batez besteko soldata duen seme-alabarik gabeko pertsona bakarrarentzat, {cuna_es[0]?.anio}an Espainiako ziria % {formatNumber(cuna_es[0]?.es, 1)} izan zen: PFEZaren {formatNumber(cuna_es[0]?.irpf, 1)} puntu, langilearen kotizazioen {formatNumber(cuna_es[0]?.cot_trab, 1)} eta enpresaren kotizazioen {formatNumber(cuna_es[0]?.cot_emp, 1)}. ELGAko batez bestekoa % {formatNumber(cuna_es[0]?.ocde, 1)} izan zen eta Espainia {cuna_es[0]?.paises} herrialdeetatik {cuna_es[0]?.puesto}. postuan dago.

<BarChart
    data={cuna_paises}
    x=pais
    y=cuna_fiscal_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Otros países': '#94a3b8'}}
    title="Batez besteko soldata duen seme-alabarik gabeko pertsona bakarraren zerga-ziria, lan-kostuaren %, {cuna_es[0]?.anio}"
/>

<LineChart
    data={cuna_serie}
    x=anio_txt
    y=cuna_fiscal_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="lan-kostuaren %"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'OCDE': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Batez besteko soldata duen seme-alabarik gabeko pertsona bakarraren zerga-ziria"
/>

<BarChart
    data={cuna_partes}
    x=anio_txt
    y=pct
    series=parte
    type=stacked
    yFmt='0"%"'
    yAxisTitle="lan-kostuaren %"
    colorPalette={['#f59e0b', '#1d4ed8', '#b91c1c']}
    title="Espainia: zerez osatzen den batez besteko soldataren zerga-ziria"
/>

<DataTable data={cuna_hogares_es} rows=all title="Zerga-ziria Espainian etxebizitza motaka, {cuna_es[0]?.anio}">
    <Column id=hogar title="Etxekoak" />
    <Column id=cuna_fiscal_pct title="Zerga-ziria (lan-kostuaren %)" fmt='0.0"%"' />
</DataTable>

## Autonomia-erkidegoka

PFEZaren kuota biztanleko {ccaa[0]?.anio}an, {ccaa[0]?.anio_base}ko eurotan. Kuotak zergaren estatuko zatia eta autonomia-zatia barne hartzen ditu, eta batez ere erkidego bakoitzaren errentaren araberakoa da, eta neurri txikiagoan bere autonomia-tarifaren araberakoa. Handiena {ccaa_extremos[0]?.max_nombre}rena da ({formatNumber(ccaa_extremos[0]?.max_valor, 0)} euro) eta, % 60ko hobaria duten Ceuta eta Melilla kontuan hartu gabe, txikiena {ccaa_extremos[0]?.min_nombre}rena ({formatNumber(ccaa_extremos[0]?.min_valor, 0)} euro). Erregimen erkideko batez bestekoa {formatNumber(ccaa_es[0]?.cuota_eur_hab_real, 0)} euro da. Euskadi eta Nafarroa ez dira agertzen, PFEZ propioa kudeatzen baitute.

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
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: AEAT"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'cuota_eur_hab_real', title: 'PFEZaren kuota biztanleko', fmt: '#,##0" €"'},
        {id: 'tipo_medio_pct', title: 'Batez besteko tasa', fmt: '0.0"%"'},
        {id: 'cuota_media_eur_real', title: 'Kuota kuotadun aitorpeneko', fmt: '#,##0" €"'}
    ]}
/>

<DataTable data={ccaa} rows=all link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=cuota_eur_hab_real title="Kuota biztanleko (€)" fmt='#,##0' contentType=colorscale colorScale=negative />
    <Column id=cuota_media_eur_real title="Kuota kuotadun aitorpeneko (€)" fmt='#,##0' />
    <Column id=rend_medio_eur_real title="Etekinak aitorpeneko (€)" fmt='#,##0' />
    <Column id=tipo_medio_pct title="Batez besteko tasa" fmt='0.0"%"' />
    <Column id=declarantes_por_100_hab title="Kuotadun aitorpenak 100 biz. bakoitzeko" fmt='0.0' />
    <Column id=indice_kakwani title="Kakwani" fmt='0.000' />
</DataTable>

---

## Iturriak eta oharrak

- **PFEZaren banaketa dezilka, kuantil altuka eta erkidegoka:** [AEAT, PFEZaren aitorpenen banaketa](https://sede.agenciatributaria.gob.es/static_files/Sede/Tema/Estadisticas/Recaudacion_Tributaria/Informes_anuales/DistribucionesIRPF.xlsx), [2020ko Bilketaren Urteko Txostenaren 3. oharraren](https://sede.agenciatributaria.gob.es/static_files/AEAT/Estudios/Estadisticas/Informes_Estadisticos/Informes_Anuales_de_Recaudacion_Tributaria/Ejercicio_2020/Nota3.pdf) eguneratzea, Gini eta Kakwani indizeekin. Kuota positiboa duten aitorpenak hartzen ditu (AEATk batez besteko tasa negatiboa emango luketenak kanpoan uzten ditu).
- **Etekin-tarteak eta kuotarik gabeko aitorpenak:** [AEAT, PFEZaren aitortzaileen estatistika](https://sede.agenciatributaria.gob.es/Sede/datosabiertos/catalogo/hacienda/Estadistica_de_los_declarantes_del_IRPF.shtml), autolikidazioaren ondoriozko kuotaren eta oinarri likidagarri orokorraren eta aurrezkiaren partidak tarteka, 2007tik.
- **Bilketa eta tasa efektiboak:** [AEAT, Zerga Bilketaren Urteko Txostena](https://sede.agenciatributaria.gob.es/Sede/datosabiertos/catalogo/hacienda/Informes_anuales_de_Recaudacion_Tributaria.shtml), 1.6 eta 1.3 taulak. 2005 aurretik PFEZa eta Sozietateak beste modu batera sailkatzen dira.
- **Zerga-presioa Europan:** [Eurostat, gov_10a_taxag](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_taxag/default/table) (administrazio publikoak eta EBko erakundeak, BPGaren %).
- **Tasa inplizituak:** [Europako Batzordea, Data on Taxation Trends](https://taxation-customs.ec.europa.eu/taxation/economic-analysis-taxation/data-taxation-trends_en), herrialde-profilak.
- **Zerga-ziria:** [ELGA, Taxing Wages](https://www.oecd.org/en/publications/taxing-wages_20725124.html) (OECD Data Explorer APIko datuak).
- **Egile propioaren lana:** kontzentrazio-kurba, taldekako banaketa, errenta erreal berarentzako batez besteko tasa eta tarte-mugak euro konstantetan AEATren tauletatik kalkulatzen dira; metodoa `docs/elaboracion-propia/impuestos.md` fitxategian dago. Euro konstanteak INEren urteko batez besteko KPIarekin; biztanleak INEren erroldatik (Espainiako PFEZerako, Euskadi eta Nafarroa gabe).
