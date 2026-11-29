---
title: O prezo da electricidade
description: "Prezo do mercado por xunto de electricidade desde 2007 en euros constantes, como a solar afunde o prezo do mediodía, horas a prezo cero, prezo que cobran a solar e a eólica, gas e CO2, a tarifa regulada (PVPC), o que paga un fogar tipo, impostos, fogares e industria fronte a Europa e pobreza enerxética."
i18n_origen: bfb60162c2e2
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql anual
SELECT
    *,
    CASE
        WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)'
        ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR)
    END AS anio_txt
FROM mother.luz_mayorista_anual
ORDER BY anio
```

```sql completos
SELECT * FROM ${anual} WHERE NOT es_parcial ORDER BY anio
```

```sql ultimo
SELECT * FROM ${completos} ORDER BY anio DESC LIMIT 1
```

```sql en_curso
SELECT * FROM ${anual} ORDER BY anio DESC LIMIT 1
```

```sql resumen
SELECT
    max(precio_medio_eur_mwh_real) FILTER (WHERE anio = 2022) AS real_2022,
    max(precio_medio_eur_mwh_real) FILTER (WHERE anio = 2019) AS real_2019,
    max(precio_medio_eur_mwh_real) FILTER (WHERE anio = 2020) AS real_2020,
    max(horas_cero_o_negativo) FILTER (WHERE anio = 2022) AS cero_2022,
    max(horas_bajo_10) FILTER (WHERE anio = 2019) AS bajo10_2019,
    max(descuento_solar_pct) FILTER (WHERE anio = 2019) AS descuento_2019,
    max(apuntamiento_solar_pct) FILTER (WHERE anio = 2019) AS apuntamiento_2019,
    max(cuota_solar_pct) FILTER (WHERE anio = 2019) AS cuota_solar_2019,
    max(anio_base) AS anio_base
FROM ${anual}
```

```sql hogar
SELECT
    *,
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt
FROM mother.luz_hogar_tipo
ORDER BY anio
```

```sql hogar_ult
SELECT
    h.*,
    (SELECT coste_total_eur_real FROM mother.luz_hogar_tipo WHERE anio = 2019) AS real_2019,
    (SELECT coste_total_eur_real FROM mother.luz_hogar_tipo WHERE anio = 2022) AS real_2022
FROM mother.luz_hogar_tipo h
WHERE NOT es_parcial
ORDER BY anio DESC
LIMIT 1
```

```sql ue_hogares_ult
SELECT
    semestre,
    max(eur_kwh) FILTER (WHERE cod_pais = 'ES') AS es,
    max(eur_kwh) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
    max(pps_kwh) FILTER (WHERE cod_pais = 'ES') AS es_pps,
    max(pps_kwh) FILTER (WHERE cod_pais = 'EU27_2020') AS ue_pps
FROM mother.luz_europa_precios
WHERE consumidor = 'Hogares' AND impuestos = 'Con todos los impuestos'
GROUP BY semestre
HAVING es IS NOT NULL AND ue IS NOT NULL
ORDER BY semestre DESC
LIMIT 1
```

```sql ue_hogares_serie
SELECT fecha, eur_kwh_real * 100 AS cent_kwh
FROM mother.luz_europa_precios
WHERE consumidor = 'Hogares' AND impuestos = 'Con todos los impuestos' AND cod_pais = 'ES' AND eur_kwh_real IS NOT NULL
ORDER BY fecha
```

# ⚡ O prezo da electricidade

Canto vale a electricidade no mercado por xunto, por que cambia tanto dunha hora a outra e dun ano a outro, canto paga un fogar coa tarifa regulada e como queda España fronte a Europa. A xeración por tecnoloxías está en [Mix eléctrico](/gl/energia-clima/mix-electrico) e o sistema en tempo real en [Directo](/gl/energia-clima/directo). O prezo da luz dentro da inflación está en [Inflación (IPC)](/gl/economia/ipc).

<Grid cols=4>
    <KpiCard
        title="Prezo por xunto"
        value={ultimo[0]?.precio_medio_eur_mwh_real}
        formattedValue="{formatNumber(ultimo[0]?.precio_medio_eur_mwh, 1)} €/MWh"
        period="media de {ultimo[0]?.anio} · {formatNumber(resumen[0]?.real_2022, 0)} €/MWh en 2022 (en euros de {resumen[0]?.anio_base})"
        direction="positive-down"
        source="OMIE"
        sparklineData={completos.filter(d => d.anio > 2007).map(d => ({...d, y: d.precio_medio_eur_mwh_real}))}
    />
    <KpiCard
        title="Horas a prezo cero ou negativo"
        value={ultimo[0]?.horas_cero_o_negativo}
        formattedValue="{formatNumber(ultimo[0]?.horas_cero_o_negativo, 0)} horas"
        period="en {ultimo[0]?.anio} · {formatNumber(en_curso[0]?.horas_cero_o_negativo, 0)} en {en_curso[0]?.anio} ata agora · {formatNumber(resumen[0]?.cero_2022, 0)} en 2022"
        source="REE (ESIOS)"
        sparklineData={completos.filter(d => d.anio >= 2015).map(d => ({...d, y: d.horas_cero_o_negativo}))}
    />
    <KpiCard
        title="A enerxía dun fogar tipo"
        value={hogar_ult[0]?.coste_total_eur_real}
        formattedValue="{formatNumber(hogar_ult[0]?.coste_total_eur, 0)} € ao ano"
        period="3.500 kWh con PVPC e impostos en {hogar_ult[0]?.anio}, sen termo de potencia · {formatNumber(hogar_ult[0]?.real_2022, 0)} € en 2022 (euros de {hogar_ult[0]?.anio_base})"
        direction="positive-down"
        source="Elaboración propia (ESIOS, BOE)"
        sparklineData={hogar.filter(d => !d.es_parcial).map(d => ({...d, y: d.coste_total_eur_real}))}
    />
    <KpiCard
        title="Fogares: España fronte á UE"
        value={ue_hogares_ult[0]?.es}
        formattedValue="{formatNumber(ue_hogares_ult[0]?.es / 0.01, 1)} cént./kWh"
        period="con impostos, {ue_hogares_ult[0]?.semestre} · UE-27: {formatNumber(ue_hogares_ult[0]?.ue / 0.01, 1)} cént./kWh"
        direction="positive-down"
        source="Eurostat"
        sparklineData={ue_hogares_serie.map(d => ({...d, y: d.cent_kwh}))}
    />
</Grid>

## Canto vale a electricidade no mercado por xunto?

O prezo por xunto é o que se fixa cada día no mercado diario de OMIE para cada hora (para cada cuarto de hora desde outubro de 2025): a última central necesaria para cubrir a demanda marca o prezo de todas. É o compoñente da factura que máis se move. Descontada a inflación, a media de 2022 foi de {formatNumber(resumen[0]?.real_2022, 0)} €/MWh (euros de {resumen[0]?.anio_base}), fronte a {formatNumber(resumen[0]?.real_2019, 0)} €/MWh en 2019 e {formatNumber(resumen[0]?.real_2020, 0)} €/MWh en 2020. En {ultimo[0]?.anio} a media foi de {formatNumber(ultimo[0]?.precio_medio_eur_mwh_real, 1)} €/MWh.

<BarChart
    data={anual}
    x=anio_txt
    y=precio_medio_eur_mwh_real
    yFmt=num0
    yAxisTitle="€/MWh (euros de {resumen[0]?.anio_base})"
    fillColor="#d97706"
    title="Prezo medio do mercado diario en España, descontada a inflación"
/>

```sql mensual
SELECT fecha AS mes, precio_medio_eur_mwh, precio_medio_eur_mwh_real
FROM mother.luz_mayorista_mensual
ORDER BY fecha
```

<LineChart
    data={mensual}
    x=mes
    y={['precio_medio_eur_mwh', 'precio_medio_eur_mwh_real']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{precio_medio_eur_mwh: 'Euros de cada ano', precio_medio_eur_mwh_real: 'Euros de ' + resumen[0]?.anio_base}}
    colorPalette={['#94a3b8', '#d97706']}
    legend=true
    yAxisTitle="€/MWh"
    title="Prezo medio mensual do mercado diario"
/>

<p class="text-xs text-gray-500">Media aritmética dos prezos horarios do mercado diario español (OMIE). OMIE publica a serie desde xullo de 2007 (2007 sae como incompleto); o ano en curso calcúlase cos prezos horarios de REE ata o último día con dato. Euros constantes co IPC anual do INE.</p>

```sql diario
SELECT fecha, precio_medio_eur_mwh, precio_max_eur_mwh, precio_min_eur_mwh
FROM mother.luz_mayorista_diario
WHERE fecha >= (SELECT max(fecha) FROM mother.luz_mayorista_diario) - INTERVAL 365 DAY
ORDER BY fecha
```

<LineChart
    data={diario}
    x=fecha
    y={['precio_max_eur_mwh', 'precio_medio_eur_mwh', 'precio_min_eur_mwh']}
    yFmt=num0
    seriesLabels={{precio_max_eur_mwh: 'Hora máis cara', precio_medio_eur_mwh: 'Media do día', precio_min_eur_mwh: 'Hora máis barata'}}
    colorPalette={['#dc2626', '#d97706', '#0284c7']}
    legend=true
    yAxisTitle="€/MWh"
    title="O último ano, día a día"
/>

## A solar afunde o prezo do mediodía

```sql perfil
SELECT hora, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, precio_medio_eur_mwh_real
FROM mother.luz_perfil_horario
WHERE anio IN (2019, 2022, (SELECT max(anio) FROM mother.luz_mayorista_anual WHERE NOT es_parcial))
ORDER BY anio, hora
```

Con cada vez máis placas solares, as horas centrais do día volvéronse as máis baratas e a electricidade cara concéntrase ao serán, cando se pon o sol e sobe a demanda. En {ultimo[0]?.anio} as horas de 12 a 16 h custaron de media un {formatNumber(ultimo[0]?.descuento_solar_pct, 0)} % menos ca as de 19 a 22 h; en 2019, un {formatNumber(resumen[0]?.descuento_2019, 0)} % menos.

<LineChart
    data={perfil}
    x=hora
    y=precio_medio_eur_mwh_real
    series=anio_txt
    xFmt="0"
    yFmt=num0
    xAxisTitle="Hora do día (hora peninsular)"
    yAxisTitle="€/MWh (euros de {resumen[0]?.anio_base})"
    colorPalette={['#94a3b8', '#dc2626', '#d97706']}
    title="Prezo medio de cada hora do día"
/>

<BarChart
    data={anual.filter(d => d.anio >= 2015)}
    x=anio_txt
    y=descuento_solar_pct
    yFmt=num0
    yAxisTitle="%"
    fillColor="#eab308"
    title="«Desconto solar»: canto máis barato é o mediodía (12-16 h) ca a punta da tarde (19-22 h)"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir dos prezos horarios do mercado diario (REE, ESIOS). Desconto solar = 1 − prezo medio das horas de 12 a 16 h / prezo medio das horas de 19 a 22 h, en hora peninsular. Método na documentación de elaboración propia de SpainFacts.</p>

### Horas case gratis

```sql horas
SELECT anio_txt, 'Precio cero o negativo' AS tipo, horas_cero_o_negativo AS horas FROM ${anual} WHERE anio >= 2015
UNION ALL
SELECT anio_txt, 'Entre 0 y 10 €/MWh', horas_bajo_10 - horas_cero_o_negativo FROM ${anual} WHERE anio >= 2015
ORDER BY anio_txt
```

Ata 2022 case non había horas a prezo cero. En {ultimo[0]?.anio} houbo {formatNumber(ultimo[0]?.horas_cero_o_negativo, 0)} horas a prezo cero ou negativo e {formatNumber(ultimo[0]?.horas_bajo_10, 0)} por debaixo de 10 €/MWh ({formatNumber(ultimo[0]?.horas_bajo_10_pct, 0)} % do ano), fronte a {formatNumber(resumen[0]?.bajo10_2019, 0)} en 2019. Coinciden cos anos de máis solar: a súa cota na xeración peninsular pasou do {formatNumber(resumen[0]?.cuota_solar_2019, 0)} % en 2019 ao {formatNumber(ultimo[0]?.cuota_solar_pct, 0)} % en {ultimo[0]?.anio}.

<BarChart
    data={horas}
    x=anio_txt
    y=horas
    series=tipo
    yFmt=num0
    yAxisTitle="Horas ao ano"
    colorPalette={['#0284c7', '#7dd3fc']}
    title="Horas ao ano coa electricidade a menos de 10 €/MWh"
/>

```sql horas_cuota
SELECT anio, anio_txt, horas_bajo_10, horas_bajo_10_pct, cuota_solar_pct, cuota_eolica_pct,
    cuota_solar_pct + cuota_eolica_pct AS cuota_solar_eolica_pct
FROM ${anual}
WHERE anio >= 2015 AND cuota_solar_pct IS NOT NULL
ORDER BY anio
```

<ScatterPlot
    data={horas_cuota}
    x=cuota_solar_eolica_pct
    y=horas_bajo_10_pct
    series=anio_txt
    xFmt=num0
    yFmt=num1
    xAxisTitle="Solar e eólica, % da xeración peninsular"
    yAxisTitle="Horas por debaixo de 10 €/MWh, % do ano"
    title="Horas case gratis e peso da solar e a eólica, por ano"
/>

<p class="text-xs text-gray-500">Elaboración propia: horas do ano co prezo do mercado diario por debaixo de 10 €/MWh (REE, ESIOS) e cota da solar (fotovoltaica e térmica) e a eólica na xeración peninsular do visor de demanda de REE. Non mide causa e efecto: tamén inflúen a auga dos encoros, a demanda, as exportacións e o almacenamento.</p>

## Canto cobran a solar e a eólica?

```sql capturado
SELECT anio_txt, 'Media del mercado' AS serie, precio_medio_eur_mwh_real AS precio FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
UNION ALL
SELECT anio_txt, 'Solar', capturado_solar_eur_mwh_real FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
UNION ALL
SELECT anio_txt, 'Eólica', capturado_eolica_eur_mwh_real FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
ORDER BY anio_txt
```

O prezo capturado é o que cobra de media cada tecnoloxía no mercado: o prezo de cada hora ponderado polo que produce nesa hora. Como a solar produce toda á vez, canta máis hai, máis barato vende. En {ultimo[0]?.anio} a solar cobrou de media o {formatNumber(ultimo[0]?.apuntamiento_solar_pct, 0)} % do prezo medio desas horas (o «apuntamento»), fronte ao {formatNumber(resumen[0]?.apuntamiento_2019, 0)} % de 2019; a eólica, o {formatNumber(ultimo[0]?.apuntamiento_eolica_pct, 0)} %.

<BarChart
    data={capturado}
    x=anio_txt
    y=precio
    series=serie
    type=grouped
    yFmt=num0
    yAxisTitle="€/MWh (euros de {resumen[0]?.anio_base})"
    colorPalette={['#94a3b8', '#eab308', '#0ea5e9']}
    title="Prezo capturado pola solar e a eólica, descontada a inflación"
/>

<LineChart
    data={anual.filter(d => d.anio >= 2015 && d.apuntamiento_solar_pct)}
    x=anio_txt
    y={['apuntamiento_solar_pct', 'apuntamiento_eolica_pct']}
    yFmt=num0
    seriesLabels={{apuntamiento_solar_pct: 'Solar', apuntamiento_eolica_pct: 'Eólica'}}
    colorPalette={['#eab308', '#0ea5e9']}
    legend=true
    yAxisTitle="% do prezo medio"
    title="Apuntamento: prezo capturado en % do prezo medio do mercado"
/>

<p class="text-xs text-gray-500">Elaboración propia: media do prezo horario do mercado diario (REE, ESIOS) ponderada pola xeración peninsular horaria de cada tecnoloxía (visor de demanda de REE), desde 2015. Só o mercado diario: non inclúe ingresos regulados, contratos bilaterais nin servizos de axuste.</p>

## Gas, CO2 e a «excepción ibérica»

```sql gas
SELECT fecha AS mes, precio_medio_eur_mwh, gas_mibgas_eur_mwh, co2_eur_t
FROM mother.luz_mayorista_mensual
WHERE fecha >= DATE '2016-01-01'
ORDER BY fecha
```

As centrais de gas adoitan ser as que pechan o mercado nas horas sen sol nin vento, así que o prezo do gas e o dos dereitos de emisión de CO2 trasládanse á luz. En 2022, tras a invasión de Ucraína, o índice MIBGAS do gas promediou {formatNumber(gas_anual.filter(d => d.anio === 2022)[0]?.gas, 0)} €/MWh. Entre xuño de 2022 e decembro de 2023 a «excepción ibérica» (Real decreto lei 10/2022) limitou o prezo do gas das centrais eléctricas e repartiu a compensación entre os consumidores.

```sql gas_anual
SELECT anio, round(gas_mibgas_eur_mwh, 1) AS gas FROM mother.luz_mayorista_anual WHERE gas_mibgas_eur_mwh IS NOT NULL ORDER BY anio
```

<LineChart
    data={gas}
    x=mes
    y={['precio_medio_eur_mwh', 'gas_mibgas_eur_mwh', 'co2_eur_t']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{precio_medio_eur_mwh: 'Electricidade (€/MWh)', gas_mibgas_eur_mwh: 'Gas, MIBGAS (€/MWh)', co2_eur_t: 'CO2 (€/t)'}}
    colorPalette={['#d97706', '#64748b', '#16a34a']}
    legend=true
    yAxisTitle="Euros de cada ano"
    title="Electricidade, gas e CO2, media mensual"
/>

```sql tope
SELECT fecha, precio_medio_eur_mwh, ajuste_rdl_eur_mwh, precio_medio_eur_mwh + ajuste_rdl_eur_mwh AS con_ajuste, gas_mibgas_eur_mwh, gas_tope_iberico_eur_mwh
FROM mother.luz_mayorista_diario
WHERE fecha BETWEEN DATE '2022-06-01' AND DATE '2023-12-31'
ORDER BY fecha
```

```sql tope_resumen
SELECT
    avg(precio_medio_eur_mwh) AS mercado,
    avg(precio_medio_eur_mwh + ajuste_rdl_eur_mwh) AS con_ajuste,
    avg(ajuste_rdl_eur_mwh) AS ajuste
FROM ${tope}
WHERE fecha < DATE '2023-01-01'
```

Na segunda metade de 2022 o mercado diario promediou {formatNumber(tope_resumen[0]?.mercado, 0)} €/MWh e a compensación ás centrais de gas engadiu {formatNumber(tope_resumen[0]?.ajuste, 0)} €/MWh de media ao prezo da demanda: {formatNumber(tope_resumen[0]?.con_ajuste, 0)} €/MWh en total. Sen o límite, o prezo do mercado sería outro, que non se observa.

<LineChart
    data={tope}
    x=fecha
    y={['con_ajuste', 'precio_medio_eur_mwh', 'gas_mibgas_eur_mwh', 'gas_tope_iberico_eur_mwh']}
    yFmt=num0
    seriesLabels={{con_ajuste: 'Electricidade co custo do axuste', precio_medio_eur_mwh: 'Mercado diario', gas_mibgas_eur_mwh: 'Gas en MIBGAS', gas_tope_iberico_eur_mwh: 'Gas de referencia do límite'}}
    colorPalette={['#dc2626', '#d97706', '#64748b', '#94a3b8']}
    legend=true
    yAxisTitle="€/MWh"
    title="A excepción ibérica, día a día (xuño 2022 - decembro 2023)"
/>

## A tarifa regulada e o que paga un fogar

```sql pvpc
SELECT fecha AS mes, pvpc_eur_mwh, pvpc_eur_mwh_real
FROM mother.luz_mayorista_mensual
WHERE pvpc_eur_mwh IS NOT NULL
ORDER BY fecha
```

O prezo voluntario para o pequeno consumidor (PVPC) é a tarifa regulada para potencias de ata 10 kW. O seu termo de enerxía cambia cada hora co mercado por xunto e suma as peaxes e cargos que se pagan por kWh. En xuño de 2021 a tarifa 2.0A deu paso á 2.0TD, con outra estrutura de peaxes e cargos, así que as dúas etapas non son de todo comparables.

<LineChart
    data={pvpc}
    x=mes
    y={['pvpc_eur_mwh', 'pvpc_eur_mwh_real']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{pvpc_eur_mwh: 'Euros de cada ano', pvpc_eur_mwh_real: 'Euros de ' + resumen[0]?.anio_base}}
    colorPalette={['#94a3b8', '#7c3aed']}
    legend=true
    yAxisTitle="€/MWh"
    title="Termo de enerxía do PVPC, media mensual"
/>

```sql hogar_barras
SELECT anio_txt, 'Energía, peajes y cargos' AS concepto, energia_eur_real AS euros FROM ${hogar}
UNION ALL
SELECT anio_txt, 'Impuestos (IVA e impuesto eléctrico)', impuestos_eur_real FROM ${hogar}
ORDER BY anio_txt
```

Elaboración propia: un fogar que consome 3.500 kWh ao ano con PVPC pagou en {hogar_ult[0]?.anio} uns {formatNumber(hogar_ult[0]?.coste_total_eur, 0)} € pola enerxía con impostos ({formatNumber(hogar_ult[0]?.coste_total_eur / 12, 0)} € ao mes), fronte a {formatNumber(hogar_ult[0]?.real_2019, 0)} € en 2019 e {formatNumber(hogar_ult[0]?.real_2022, 0)} € en 2022 en euros de {hogar_ult[0]?.anio_base}. A rebaixa do IVE e do imposto eléctrico de 2021-2024 amorteceu a suba: en 2023 o IVE medio aplicado foi do {formatNumber(hogar.filter(d => d.anio === 2023)[0]?.iva_medio_pct, 0)} %.

<BarChart
    data={hogar_barras}
    x=anio_txt
    y=euros
    series=concepto
    yFmt=num0
    yAxisTitle="€ ao ano (euros de {hogar_ult[0]?.anio_base})"
    colorPalette={['#7c3aed', '#c4b5fd']}
    title="O que custa ao ano a enerxía dun fogar de 3.500 kWh con PVPC, descontada a inflación"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir do termo de enerxía horario do PVPC (REE, ESIOS) e dos tipos do IVE e do imposto especial sobre a electricidade de cada día (BOE). O consumo repártese por igual entre as horas. Non inclúe o termo de potencia, o aluguer do contador nin o desconto do bono social. O ano en curso calcúlase cos días que van, en termos anuais.</p>

```sql impuestos
SELECT
    impuesto,
    strftime(desde, '%d/%m/%Y') AS desde_txt,
    CASE WHEN hasta >= DATE '2099-01-01' THEN 'vigente' ELSE strftime(hasta, '%d/%m/%Y') END AS hasta_txt,
    tipo_pct,
    tipo_si_precio_bajo_pct,
    norma
FROM mother.luz_impuestos
WHERE hasta >= DATE '2010-01-01'
ORDER BY impuesto DESC, desde
```

<DataTable data={impuestos} rows=all>
    <Column id=impuesto title="Imposto" />
    <Column id=desde_txt title="Desde" />
    <Column id=hasta_txt title="Ata" />
    <Column id=tipo_pct title="Tipo (%)" fmt=num2 />
    <Column id=tipo_si_precio_bajo_pct title="Se o prezo por xunto do mes anterior non pasa de 45 €/MWh (%)" fmt=num0 />
    <Column id=norma title="Norma" />
</DataTable>

## Fogares e industria fronte a Europa

```sql ue_hogares
SELECT fecha, pais, eur_kwh_real * 100 AS cent_kwh
FROM mother.luz_europa_precios
WHERE consumidor = 'Hogares' AND impuestos = 'Con todos los impuestos'
  AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND eur_kwh_real IS NOT NULL
ORDER BY fecha, pais
```

```sql ue_industria
SELECT fecha, pais, eur_kwh_real * 100 AS cent_kwh
FROM mother.luz_europa_precios
WHERE consumidor = 'Industria' AND impuestos = 'Sin IVA ni impuestos recuperables'
  AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND eur_kwh_real IS NOT NULL
ORDER BY fecha, pais
```

```sql ue_base
SELECT max(anio_base) AS anio_base FROM mother.luz_europa_precios
```

Un fogar español cun consumo medio (de 2.500 a 4.999 kWh ao ano) pagou en {ue_hogares_ult[0]?.semestre} {formatNumber(ue_hogares_ult[0]?.es / 0.01, 1)} céntimos por kWh con impostos, fronte a {formatNumber(ue_hogares_ult[0]?.ue / 0.01, 1)} de media na UE. En paridade de poder de compra (descontando que en España os prezos en xeral son máis baixos), {formatNumber(ue_hogares_ult[0]?.es_pps / 0.01, 1)} fronte a {formatNumber(ue_hogares_ult[0]?.ue_pps / 0.01, 1)}.

<Grid cols=2>
    <LineChart
        data={ue_hogares}
        x=fecha
        y=cent_kwh
        series=pais
        yFmt=num1
        xFmt="yyyy"
        yAxisTitle="Céntimos/kWh (euros de {ue_base[0]?.anio_base})"
        title="Fogares: prezo con todos os impostos"
    />
    <LineChart
        data={ue_industria}
        x=fecha
        y=cent_kwh
        series=pais
        yFmt=num1
        xFmt="yyyy"
        yAxisTitle="Céntimos/kWh (euros de {ue_base[0]?.anio_base})"
        title="Industria mediana: prezo sen IVE"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, semestral. Fogares: banda DC (2.500-4.999 kWh ao ano), con todos os impostos. Industria: banda ID (2.000-19.999 MWh ao ano), sen IVE nin impostos recuperables, que a empresa non soporta. Euros constantes co IPCH de cada país; o último semestre aparece cando Eurostat publica o IPCH anual.</p>

```sql ue_mapa
SELECT cod_pais, pais, anio, pps_kwh * 100 AS valor
FROM mother.luz_europa_precios
WHERE consumidor = 'Hogares' AND impuestos = 'Con todos los impuestos'
  AND semestre = (SELECT max(semestre) FROM mother.luz_europa_precios WHERE consumidor = 'Hogares' AND cod_pais = 'ES')
  AND cod_pais NOT IN ('EU27_2020', 'EA') AND pps_kwh IS NOT NULL
```

<MapaMundo data={ue_mapa} vista="europa" decimales={1} unidad="cént. PPS/kWh" sentido="negativo" title="Fogares: prezo da electricidade en paridade de poder de compra, {ue_hogares_ult[0]?.semestre}" height={520} />

```sql componentes
SELECT pais, componente, eur_kwh * 100 AS cent_kwh
FROM mother.luz_europa_componentes
WHERE es_principal AND anio = (SELECT max(anio) FROM mother.luz_europa_componentes WHERE cod_pais = 'ES')
  AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY pais, componente
```

```sql componentes_anio
SELECT max(anio) AS anio FROM mother.luz_europa_componentes WHERE cod_pais = 'ES'
```

<BarChart
    data={componentes}
    x=pais
    y=cent_kwh
    series=componente
    swapXY=true
    yFmt=num1
    colorPalette={['#d97706', '#0ea5e9', '#94a3b8', '#7c3aed']}
    title="De que se compón o prezo da luz dos fogares, {componentes_anio[0]?.anio} (céntimos/kWh)"
/>

## O mercado por xunto en Europa

```sql ue_mayorista
SELECT anio, pais, avg(eur_mwh_real) AS eur_mwh
FROM mother.luz_europa_mayorista
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT') AND eur_mwh_real IS NOT NULL
GROUP BY anio, pais
ORDER BY anio, pais
```

```sql ue_mayorista_mapa
SELECT cod_pais, pais, anio, avg(eur_mwh) AS valor
FROM mother.luz_europa_mayorista
WHERE anio = (SELECT max(anio) FROM mother.luz_europa_mayorista WHERE eur_mwh_real IS NOT NULL)
GROUP BY cod_pais, pais, anio
```

España e Portugal comparten mercado (o MIBEL) e case sempre o mesmo prezo. A península está pouco conectada con Francia, así que o seu prezo pode separarse do do resto de Europa: máis baixo cando sobra solar e eólica, máis alto cando falta.

<LineChart
    data={ue_mayorista}
    x=anio
    y=eur_mwh
    series=pais
    xFmt="0"
    yFmt=num0
    yAxisTitle="€/MWh (euros constantes)"
    title="Prezo medio anual do mercado diario por país, descontada a inflación"
/>

<MapaMundo data={ue_mayorista_mapa} vista="europa" decimales={0} unidad="€/MWh" sentido="neutro" title="Prezo medio do mercado diario en {ue_mayorista_mapa[0]?.anio} (€/MWh)" height={520} />

<p class="text-xs text-gray-500"><em>Aviso: fonte non oficial (Ember é un centro de estudos).</em> Ember a partir da plataforma de transparencia de ENTSO-E (CC BY 4.0). Media dos prezos horarios; nos países con varias zonas de prezo, media do país. Euros constantes co IPCH de cada país.</p>

## Pobreza enerxética

```sql pobreza
SELECT anio, pais, no_calienta_pct
FROM mother.luz_pobreza_energetica
WHERE poblacion = 'Total' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND no_calienta_pct IS NOT NULL
ORDER BY anio, pais
```

```sql pobreza_es
SELECT anio, poblacion, no_calienta_pct, retrasos_facturas_pct
FROM mother.luz_pobreza_energetica
WHERE cod_pais = 'ES'
ORDER BY anio, poblacion
```

```sql pobreza_ult
SELECT
    max(anio) AS anio,
    max(no_calienta_pct) FILTER (WHERE poblacion = 'Total') AS total,
    max(no_calienta_pct) FILTER (WHERE poblacion <> 'Total') AS pobres,
    max(retrasos_facturas_pct) FILTER (WHERE poblacion = 'Total') AS retrasos
FROM mother.luz_pobreza_energetica
WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM mother.luz_pobreza_energetica WHERE cod_pais = 'ES')
```

En {pobreza_ult[0]?.anio}, o {formatNumber(pobreza_ult[0]?.total, 1)} % da poboación de España dicía non poder manter a súa vivenda a unha temperatura adecuada; entre quen está por debaixo do limiar de pobreza, o {formatNumber(pobreza_ult[0]?.pobres, 1)} %. Un {formatNumber(pobreza_ult[0]?.retrasos, 1)} % atrasárase no pagamento de facturas da luz, a auga ou o gas.

<Grid cols=2>
    <LineChart
        data={pobreza}
        x=anio
        y=no_calienta_pct
        series=pais
        xFmt="0"
        yFmt=num1
        yAxisTitle="% da poboación"
        title="Non pode manter a vivenda a unha temperatura adecuada"
    />
    <LineChart
        data={pobreza_es}
        x=anio
        y=retrasos_facturas_pct
        series=poblacion
        xFmt="0"
        yFmt=num1
        yAxisTitle="% da poboación"
        colorPalette={['#dc2626', '#64748b']}
        title="España: atrasos no pagamento de facturas de subministracións"
    />
</Grid>

<p class="text-xs text-gray-500">Enquisa de condicións de vida da UE (EU-SILC), Eurostat. O ano é o da enquisa; a pregunta sobre atrasos refírese aos 12 meses anteriores. Limiar de pobreza: 60 % da renda mediana equivalente de cada país. O número de beneficiarios do bono social non se publica como serie oficial descargable e non se inclúe.</p>

---

## Fontes e notas

- **[OMIE – Resultados do mercado diario](https://www.omie.es/es/market-results/interannual/daily-market/daily-prices?scope=interannual)**: prezo medio aritmético, máximo e mínimo anual e mensual do mercado diario español desde xullo de 2007.
- **[REE – ESIOS](https://www.esios.ree.es/)**: prezo horario do mercado diario en España (indicador 600, desde abril de 2014), termo de enerxía do PVPC (1013 e 1001), compoñente do mecanismo de axuste do RDL 10/2022 (10403) e prezo dos dereitos de emisión de CO2 (1391).
- **[REE – Demanda en tempo real](https://demanda.ree.es/visiona/)**: xeración peninsular por tecnoloxía, para o prezo capturado e as cotas de solar e eólica.
- **[MIBGAS – Datos do mercado](https://www.mibgas.es/)**: índice diario do gas en España (desde 2016) e prezo do gas de referencia do mecanismo de axuste.
- **[Ember – European wholesale electricity price data](https://ember-energy.org/data/european-wholesale-electricity-price-data/)** (CC BY 4.0), a partir da [plataforma de transparencia de ENTSO-E](https://transparency.entsoe.eu/). <em>Aviso: fonte non oficial; Ember é un centro de estudos e os datos de orixe son de ENTSO-E.</em>
- **Eurostat**: [nrg_pc_204](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204/default/table) (fogares), [nrg_pc_205](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_205/default/table) (non fogares), [nrg_pc_204_c](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204_c/default/table) (compoñentes do prezo), [ilc_mdes01](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes01/default/table) e [ilc_mdes07](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes07/default/table) (pobreza enerxética).
- **[BOE](https://www.boe.es/)**: tipos do IVE e do imposto especial sobre a electricidade (Lei 37/1992, Lei 38/1992, RDL 12/2021, 17/2021, 29/2021, 6/2022, 11/2022, 20/2022 e 8/2023).
- **Elaboración propia**: horas por debaixo de 10 €/MWh, «desconto solar», prezo capturado e apuntamento, e custo da enerxía dun fogar tipo. Euros constantes co IPC do INE (España) ou o IPCH de Eurostat (outros países).

<LastRefreshed prefix="Datos actualizados" />
