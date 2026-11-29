---
title: El precio de la electricidad
description: "Precio del mercado mayorista de electricidad desde 2007 en euros constantes, cómo la solar hunde el precio del mediodía, horas a precio cero, precio que cobran la solar y la eólica, gas y CO2, la tarifa regulada (PVPC), lo que paga un hogar tipo, impuestos, hogares e industria frente a Europa y pobreza energética."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import MapaMundo from '../../../../../../src/lib/components/MapaMundo.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# ⚡ El precio de la electricidad

Cuánto vale la electricidad en el mercado mayorista, por qué cambia tanto de una hora a otra y de un año a otro, cuánto paga un hogar con la tarifa regulada y cómo queda España frente a Europa. La generación por tecnologías está en [Mix eléctrico](/energia-clima/mix-electrico) y el sistema en tiempo real en [Directo](/energia-clima/directo). El precio de la luz dentro de la inflación está en [Inflación (IPC)](/economia/ipc).

<Grid cols=4>
    <KpiCard
        title="Precio mayorista"
        value={ultimo[0]?.precio_medio_eur_mwh_real}
        formattedValue="{formatNumber(ultimo[0]?.precio_medio_eur_mwh, 1)} €/MWh"
        period="media de {ultimo[0]?.anio} · {formatNumber(resumen[0]?.real_2022, 0)} €/MWh en 2022 (en euros de {resumen[0]?.anio_base})"
        direction="positive-down"
        source="OMIE"
        sparklineData={completos.filter(d => d.anio > 2007).map(d => ({...d, y: d.precio_medio_eur_mwh_real}))}
    />
    <KpiCard
        title="Horas a precio cero o negativo"
        value={ultimo[0]?.horas_cero_o_negativo}
        formattedValue="{formatNumber(ultimo[0]?.horas_cero_o_negativo, 0)} horas"
        period="en {ultimo[0]?.anio} · {formatNumber(en_curso[0]?.horas_cero_o_negativo, 0)} en {en_curso[0]?.anio} hasta la fecha · {formatNumber(resumen[0]?.cero_2022, 0)} en 2022"
        source="REE (ESIOS)"
        sparklineData={completos.filter(d => d.anio >= 2015).map(d => ({...d, y: d.horas_cero_o_negativo}))}
    />
    <KpiCard
        title="La energía de un hogar tipo"
        value={hogar_ult[0]?.coste_total_eur_real}
        formattedValue="{formatNumber(hogar_ult[0]?.coste_total_eur, 0)} € al año"
        period="3.500 kWh con PVPC e impuestos en {hogar_ult[0]?.anio}, sin término de potencia · {formatNumber(hogar_ult[0]?.real_2022, 0)} € en 2022 (euros de {hogar_ult[0]?.anio_base})"
        direction="positive-down"
        source="Elaboración propia (ESIOS, BOE)"
        sparklineData={hogar.filter(d => !d.es_parcial).map(d => ({...d, y: d.coste_total_eur_real}))}
    />
    <KpiCard
        title="Hogares: España frente a la UE"
        value={ue_hogares_ult[0]?.es}
        formattedValue="{formatNumber(ue_hogares_ult[0]?.es / 0.01, 1)} cént./kWh"
        period="con impuestos, {ue_hogares_ult[0]?.semestre} · UE-27: {formatNumber(ue_hogares_ult[0]?.ue / 0.01, 1)} cént./kWh"
        direction="positive-down"
        source="Eurostat"
        sparklineData={ue_hogares_serie.map(d => ({...d, y: d.cent_kwh}))}
    />
</Grid>

## ¿Cuánto vale la electricidad en el mercado mayorista?

El precio mayorista es el que se fija cada día en el mercado diario de OMIE para cada hora (para cada cuarto de hora desde octubre de 2025): la última central necesaria para cubrir la demanda marca el precio de todas. Es el componente que más se mueve de la factura. Descontada la inflación, la media de 2022 fue de {formatNumber(resumen[0]?.real_2022, 0)} €/MWh (euros de {resumen[0]?.anio_base}), frente a {formatNumber(resumen[0]?.real_2019, 0)} €/MWh en 2019 y {formatNumber(resumen[0]?.real_2020, 0)} €/MWh en 2020. En {ultimo[0]?.anio} la media fue de {formatNumber(ultimo[0]?.precio_medio_eur_mwh_real, 1)} €/MWh.

<BarChart
    data={anual}
    x=anio_txt
    y=precio_medio_eur_mwh_real
    yFmt=num0
    yAxisTitle="€/MWh (euros de {resumen[0]?.anio_base})"
    fillColor="#d97706"
    title="Precio medio del mercado diario en España, descontada la inflación"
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
    seriesLabels={{precio_medio_eur_mwh: 'Euros de cada año', precio_medio_eur_mwh_real: 'Euros de ' + resumen[0]?.anio_base}}
    colorPalette={['#94a3b8', '#d97706']}
    legend=true
    yAxisTitle="€/MWh"
    title="Precio medio mensual del mercado diario"
/>

<p class="text-xs text-gray-500">Media aritmética de los precios horarios del mercado diario español (OMIE). OMIE publica la serie desde julio de 2007 (2007 sale como incompleto); el año en curso se calcula con los precios horarios de REE hasta el último día con dato. Euros constantes con el IPC anual del INE.</p>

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
    seriesLabels={{precio_max_eur_mwh: 'Hora más cara', precio_medio_eur_mwh: 'Media del día', precio_min_eur_mwh: 'Hora más barata'}}
    colorPalette={['#dc2626', '#d97706', '#0284c7']}
    legend=true
    yAxisTitle="€/MWh"
    title="El último año, día a día"
/>

## La solar hunde el precio del mediodía

```sql perfil
SELECT hora, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, precio_medio_eur_mwh_real
FROM mother.luz_perfil_horario
WHERE anio IN (2019, 2022, (SELECT max(anio) FROM mother.luz_mayorista_anual WHERE NOT es_parcial))
ORDER BY anio, hora
```

Con cada vez más placas solares, las horas centrales del día se han vuelto las más baratas y la electricidad cara se concentra al anochecer, cuando el sol se pone y sube la demanda. En {ultimo[0]?.anio} las horas de 12 a 16 h costaron de media un {formatNumber(ultimo[0]?.descuento_solar_pct, 0)} % menos que las de 19 a 22 h; en 2019, un {formatNumber(resumen[0]?.descuento_2019, 0)} % menos.

<LineChart
    data={perfil}
    x=hora
    y=precio_medio_eur_mwh_real
    series=anio_txt
    xFmt="0"
    yFmt=num0
    xAxisTitle="Hora del día (hora peninsular)"
    yAxisTitle="€/MWh (euros de {resumen[0]?.anio_base})"
    colorPalette={['#94a3b8', '#dc2626', '#d97706']}
    title="Precio medio de cada hora del día"
/>

<BarChart
    data={anual.filter(d => d.anio >= 2015)}
    x=anio_txt
    y=descuento_solar_pct
    yFmt=num0
    yAxisTitle="%"
    fillColor="#eab308"
    title="«Descuento solar»: cuánto más barato es el mediodía (12-16 h) que la punta de la tarde (19-22 h)"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir de los precios horarios del mercado diario (REE, ESIOS). Descuento solar = 1 − precio medio de las horas de 12 a 16 h / precio medio de las horas de 19 a 22 h, en hora peninsular. Método en la documentación de elaboración propia de SpainFacts.</p>

### Horas casi gratis

```sql horas
SELECT anio_txt, 'Precio cero o negativo' AS tipo, horas_cero_o_negativo AS horas FROM ${anual} WHERE anio >= 2015
UNION ALL
SELECT anio_txt, 'Entre 0 y 10 €/MWh', horas_bajo_10 - horas_cero_o_negativo FROM ${anual} WHERE anio >= 2015
ORDER BY anio_txt
```

Hasta 2022 casi no había horas a precio cero. En {ultimo[0]?.anio} hubo {formatNumber(ultimo[0]?.horas_cero_o_negativo, 0)} horas a precio cero o negativo y {formatNumber(ultimo[0]?.horas_bajo_10, 0)} por debajo de 10 €/MWh ({formatNumber(ultimo[0]?.horas_bajo_10_pct, 0)} % del año), frente a {formatNumber(resumen[0]?.bajo10_2019, 0)} en 2019. Coinciden con los años de más solar: su cuota en la generación peninsular pasó del {formatNumber(resumen[0]?.cuota_solar_2019, 0)} % en 2019 al {formatNumber(ultimo[0]?.cuota_solar_pct, 0)} % en {ultimo[0]?.anio}.

<BarChart
    data={horas}
    x=anio_txt
    y=horas
    series=tipo
    yFmt=num0
    yAxisTitle="Horas al año"
    colorPalette={['#0284c7', '#7dd3fc']}
    title="Horas al año con la electricidad a menos de 10 €/MWh"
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
    xAxisTitle="Solar y eólica, % de la generación peninsular"
    yAxisTitle="Horas por debajo de 10 €/MWh, % del año"
    title="Horas casi gratis y peso de la solar y la eólica, por año"
/>

<p class="text-xs text-gray-500">Elaboración propia: horas del año con el precio del mercado diario por debajo de 10 €/MWh (REE, ESIOS) y cuota de la solar (fotovoltaica y térmica) y la eólica en la generación peninsular del visor de demanda de REE. No mide causa y efecto: también influyen el agua de los embalses, la demanda, las exportaciones y el almacenamiento.</p>

## ¿Cuánto cobran la solar y la eólica?

```sql capturado
SELECT anio_txt, 'Media del mercado' AS serie, precio_medio_eur_mwh_real AS precio FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
UNION ALL
SELECT anio_txt, 'Solar', capturado_solar_eur_mwh_real FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
UNION ALL
SELECT anio_txt, 'Eólica', capturado_eolica_eur_mwh_real FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
ORDER BY anio_txt
```

El precio capturado es lo que cobra de media cada tecnología en el mercado: el precio de cada hora pesado por lo que produce en esa hora. Como la solar produce toda a la vez, cuanta más hay, más barato vende. En {ultimo[0]?.anio} la solar cobró de media el {formatNumber(ultimo[0]?.apuntamiento_solar_pct, 0)} % del precio medio de esas horas (el «apuntamiento»), frente al {formatNumber(resumen[0]?.apuntamiento_2019, 0)} % de 2019; la eólica, el {formatNumber(ultimo[0]?.apuntamiento_eolica_pct, 0)} %.

<BarChart
    data={capturado}
    x=anio_txt
    y=precio
    series=serie
    type=grouped
    yFmt=num0
    yAxisTitle="€/MWh (euros de {resumen[0]?.anio_base})"
    colorPalette={['#94a3b8', '#eab308', '#0ea5e9']}
    title="Precio capturado por la solar y la eólica, descontada la inflación"
/>

<LineChart
    data={anual.filter(d => d.anio >= 2015 && d.apuntamiento_solar_pct)}
    x=anio_txt
    y={['apuntamiento_solar_pct', 'apuntamiento_eolica_pct']}
    yFmt=num0
    seriesLabels={{apuntamiento_solar_pct: 'Solar', apuntamiento_eolica_pct: 'Eólica'}}
    colorPalette={['#eab308', '#0ea5e9']}
    legend=true
    yAxisTitle="% del precio medio"
    title="Apuntamiento: precio capturado en % del precio medio del mercado"
/>

<p class="text-xs text-gray-500">Elaboración propia: media del precio horario del mercado diario (REE, ESIOS) ponderada por la generación peninsular horaria de cada tecnología (visor de demanda de REE), desde 2015. Solo el mercado diario: no incluye ingresos regulados, contratos bilaterales ni servicios de ajuste.</p>

## Gas, CO2 y la «excepción ibérica»

```sql gas
SELECT fecha AS mes, precio_medio_eur_mwh, gas_mibgas_eur_mwh, co2_eur_t
FROM mother.luz_mayorista_mensual
WHERE fecha >= DATE '2016-01-01'
ORDER BY fecha
```

Las centrales de gas suelen ser las que cierran el mercado en las horas sin sol ni viento, así que el precio del gas y el de los derechos de emisión de CO2 se trasladan a la luz. En 2022, tras la invasión de Ucrania, el índice MIBGAS del gas promedió {formatNumber(gas_anual.filter(d => d.anio === 2022)[0]?.gas, 0)} €/MWh. Entre junio de 2022 y diciembre de 2023 la «excepción ibérica» (Real Decreto-ley 10/2022) topó el precio del gas de las centrales eléctricas y repartió la compensación entre los consumidores.

```sql gas_anual
SELECT anio, round(gas_mibgas_eur_mwh, 1) AS gas FROM mother.luz_mayorista_anual WHERE gas_mibgas_eur_mwh IS NOT NULL ORDER BY anio
```

<LineChart
    data={gas}
    x=mes
    y={['precio_medio_eur_mwh', 'gas_mibgas_eur_mwh', 'co2_eur_t']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{precio_medio_eur_mwh: 'Electricidad (€/MWh)', gas_mibgas_eur_mwh: 'Gas, MIBGAS (€/MWh)', co2_eur_t: 'CO2 (€/t)'}}
    colorPalette={['#d97706', '#64748b', '#16a34a']}
    legend=true
    yAxisTitle="Euros de cada año"
    title="Electricidad, gas y CO2, media mensual"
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

En la segunda mitad de 2022 el mercado diario promedió {formatNumber(tope_resumen[0]?.mercado, 0)} €/MWh y la compensación a las centrales de gas añadió {formatNumber(tope_resumen[0]?.ajuste, 0)} €/MWh de media al precio de la demanda: {formatNumber(tope_resumen[0]?.con_ajuste, 0)} €/MWh en total. Sin el tope, el precio del mercado habría sido otro, que no se observa.

<LineChart
    data={tope}
    x=fecha
    y={['con_ajuste', 'precio_medio_eur_mwh', 'gas_mibgas_eur_mwh', 'gas_tope_iberico_eur_mwh']}
    yFmt=num0
    seriesLabels={{con_ajuste: 'Electricidad con el coste del ajuste', precio_medio_eur_mwh: 'Mercado diario', gas_mibgas_eur_mwh: 'Gas en MIBGAS', gas_tope_iberico_eur_mwh: 'Gas de referencia del tope'}}
    colorPalette={['#dc2626', '#d97706', '#64748b', '#94a3b8']}
    legend=true
    yAxisTitle="€/MWh"
    title="La excepción ibérica, día a día (junio 2022 - diciembre 2023)"
/>

## La tarifa regulada y lo que paga un hogar

```sql pvpc
SELECT fecha AS mes, pvpc_eur_mwh, pvpc_eur_mwh_real
FROM mother.luz_mayorista_mensual
WHERE pvpc_eur_mwh IS NOT NULL
ORDER BY fecha
```

El precio voluntario para el pequeño consumidor (PVPC) es la tarifa regulada para potencias de hasta 10 kW. Su término de energía cambia cada hora con el mercado mayorista y suma los peajes y cargos que se pagan por kWh. En junio de 2021 la tarifa 2.0A dio paso a la 2.0TD, con otra estructura de peajes y cargos, así que las dos etapas no son del todo comparables.

<LineChart
    data={pvpc}
    x=mes
    y={['pvpc_eur_mwh', 'pvpc_eur_mwh_real']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{pvpc_eur_mwh: 'Euros de cada año', pvpc_eur_mwh_real: 'Euros de ' + resumen[0]?.anio_base}}
    colorPalette={['#94a3b8', '#7c3aed']}
    legend=true
    yAxisTitle="€/MWh"
    title="Término de energía del PVPC, media mensual"
/>

```sql hogar_barras
SELECT anio_txt, 'Energía, peajes y cargos' AS concepto, energia_eur_real AS euros FROM ${hogar}
UNION ALL
SELECT anio_txt, 'Impuestos (IVA e impuesto eléctrico)', impuestos_eur_real FROM ${hogar}
ORDER BY anio_txt
```

Elaboración propia: un hogar que consume 3.500 kWh al año con PVPC pagó en {hogar_ult[0]?.anio} unos {formatNumber(hogar_ult[0]?.coste_total_eur, 0)} € por la energía con impuestos ({formatNumber(hogar_ult[0]?.coste_total_eur / 12, 0)} € al mes), frente a {formatNumber(hogar_ult[0]?.real_2019, 0)} € en 2019 y {formatNumber(hogar_ult[0]?.real_2022, 0)} € en 2022 en euros de {hogar_ult[0]?.anio_base}. La rebaja del IVA y del impuesto eléctrico de 2021-2024 amortiguó la subida: en 2023 el IVA medio aplicado fue del {formatNumber(hogar.filter(d => d.anio === 2023)[0]?.iva_medio_pct, 0)} %.

<BarChart
    data={hogar_barras}
    x=anio_txt
    y=euros
    series=concepto
    yFmt=num0
    yAxisTitle="€ al año (euros de {hogar_ult[0]?.anio_base})"
    colorPalette={['#7c3aed', '#c4b5fd']}
    title="Lo que cuesta al año la energía de un hogar de 3.500 kWh con PVPC, descontada la inflación"
/>

<p class="text-xs text-gray-500">Elaboración propia a partir del término de energía horario del PVPC (REE, ESIOS) y de los tipos del IVA y del impuesto especial sobre la electricidad de cada día (BOE). El consumo se reparte por igual entre las horas. No incluye el término de potencia, el alquiler del contador ni el descuento del bono social. El año en curso se calcula con los días que van, en términos anuales.</p>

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
    <Column id=impuesto title="Impuesto" />
    <Column id=desde_txt title="Desde" />
    <Column id=hasta_txt title="Hasta" />
    <Column id=tipo_pct title="Tipo (%)" fmt=num2 />
    <Column id=tipo_si_precio_bajo_pct title="Si el mayorista del mes anterior no pasa de 45 €/MWh (%)" fmt=num0 />
    <Column id=norma title="Norma" />
</DataTable>

## Hogares e industria frente a Europa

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

Un hogar español con un consumo medio (de 2.500 a 4.999 kWh al año) pagó en {ue_hogares_ult[0]?.semestre} {formatNumber(ue_hogares_ult[0]?.es / 0.01, 1)} céntimos por kWh con impuestos, frente a {formatNumber(ue_hogares_ult[0]?.ue / 0.01, 1)} de media en la UE. En paridad de poder de compra (descontando que en España los precios en general son más bajos), {formatNumber(ue_hogares_ult[0]?.es_pps / 0.01, 1)} frente a {formatNumber(ue_hogares_ult[0]?.ue_pps / 0.01, 1)}.

<Grid cols=2>
    <LineChart
        data={ue_hogares}
        x=fecha
        y=cent_kwh
        series=pais
        yFmt=num1
        xFmt="yyyy"
        yAxisTitle="Céntimos/kWh (euros de {ue_base[0]?.anio_base})"
        title="Hogares: precio con todos los impuestos"
    />
    <LineChart
        data={ue_industria}
        x=fecha
        y=cent_kwh
        series=pais
        yFmt=num1
        xFmt="yyyy"
        yAxisTitle="Céntimos/kWh (euros de {ue_base[0]?.anio_base})"
        title="Industria mediana: precio sin IVA"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, semestral. Hogares: banda DC (2.500-4.999 kWh al año), con todos los impuestos. Industria: banda ID (2.000-19.999 MWh al año), sin IVA ni impuestos recuperables, que la empresa no soporta. Euros constantes con el IPCA de cada país; el último semestre aparece cuando Eurostat publica el IPCA anual.</p>

```sql ue_mapa
SELECT cod_pais, pais, anio, pps_kwh * 100 AS valor
FROM mother.luz_europa_precios
WHERE consumidor = 'Hogares' AND impuestos = 'Con todos los impuestos'
  AND semestre = (SELECT max(semestre) FROM mother.luz_europa_precios WHERE consumidor = 'Hogares' AND cod_pais = 'ES')
  AND cod_pais NOT IN ('EU27_2020', 'EA') AND pps_kwh IS NOT NULL
```

<MapaMundo data={ue_mapa} vista="europa" decimales={1} unidad="cént. PPS/kWh" sentido="negativo" title="Hogares: precio de la electricidad en paridad de poder de compra, {ue_hogares_ult[0]?.semestre}" height={520} />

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
    title="De qué se compone el precio de la luz de los hogares, {componentes_anio[0]?.anio} (céntimos/kWh)"
/>

## El mercado mayorista en Europa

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

España y Portugal comparten mercado (el MIBEL) y casi siempre el mismo precio. La península está poco conectada con Francia, así que su precio puede separarse del del resto de Europa: más bajo cuando sobra solar y eólica, más alto cuando falta.

<LineChart
    data={ue_mayorista}
    x=anio
    y=eur_mwh
    series=pais
    xFmt="0"
    yFmt=num0
    yAxisTitle="€/MWh (euros constantes)"
    title="Precio medio anual del mercado diario por país, descontada la inflación"
/>

<MapaMundo data={ue_mayorista_mapa} vista="europa" decimales={0} unidad="€/MWh" sentido="neutro" title="Precio medio del mercado diario en {ue_mayorista_mapa[0]?.anio} (€/MWh)" height={520} />

<p class="text-xs text-gray-500"><em>Aviso: fuente no oficial (Ember es un centro de estudios).</em> Ember a partir de la plataforma de transparencia de ENTSO-E (CC BY 4.0). Media de los precios horarios; en los países con varias zonas de precio, media del país. Euros constantes con el IPCA de cada país.</p>

## Pobreza energética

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

En {pobreza_ult[0]?.anio}, el {formatNumber(pobreza_ult[0]?.total, 1)} % de la población de España decía no poder mantener su vivienda a una temperatura adecuada; entre quienes están por debajo del umbral de pobreza, el {formatNumber(pobreza_ult[0]?.pobres, 1)} %. Un {formatNumber(pobreza_ult[0]?.retrasos, 1)} % se había retrasado en el pago de facturas de la luz, el agua o el gas.

<Grid cols=2>
    <LineChart
        data={pobreza}
        x=anio
        y=no_calienta_pct
        series=pais
        xFmt="0"
        yFmt=num1
        yAxisTitle="% de la población"
        title="No puede mantener la vivienda a una temperatura adecuada"
    />
    <LineChart
        data={pobreza_es}
        x=anio
        y=retrasos_facturas_pct
        series=poblacion
        xFmt="0"
        yFmt=num1
        yAxisTitle="% de la población"
        colorPalette={['#dc2626', '#64748b']}
        title="España: retrasos en el pago de facturas de suministros"
    />
</Grid>

<p class="text-xs text-gray-500">Encuesta de condiciones de vida de la UE (EU-SILC), Eurostat. El año es el de la encuesta; la pregunta sobre retrasos se refiere a los 12 meses anteriores. Umbral de pobreza: 60 % de la renta mediana equivalente de cada país. El número de beneficiarios del bono social no se publica como serie oficial descargable y no se incluye.</p>

---

## Fuentes y notas

- **[OMIE – Resultados del mercado diario](https://www.omie.es/es/market-results/interannual/daily-market/daily-prices?scope=interannual)**: precio medio aritmético, máximo y mínimo anual y mensual del mercado diario español desde julio de 2007.
- **[REE – ESIOS](https://www.esios.ree.es/)**: precio horario del mercado diario en España (indicador 600, desde abril de 2014), término de energía del PVPC (1013 y 1001), componente del mecanismo de ajuste del RDL 10/2022 (10403) y precio de los derechos de emisión de CO2 (1391).
- **[REE – Demanda en tiempo real](https://demanda.ree.es/visiona/)**: generación peninsular por tecnología, para el precio capturado y las cuotas de solar y eólica.
- **[MIBGAS – Datos del mercado](https://www.mibgas.es/)**: índice diario del gas en España (desde 2016) y precio del gas de referencia del mecanismo de ajuste.
- **[Ember – European wholesale electricity price data](https://ember-energy.org/data/european-wholesale-electricity-price-data/)** (CC BY 4.0), a partir de la [plataforma de transparencia de ENTSO-E](https://transparency.entsoe.eu/). <em>Aviso: fuente no oficial; Ember es un centro de estudios y los datos de origen son de ENTSO-E.</em>
- **Eurostat**: [nrg_pc_204](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204/default/table) (hogares), [nrg_pc_205](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_205/default/table) (no hogares), [nrg_pc_204_c](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204_c/default/table) (componentes del precio), [ilc_mdes01](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes01/default/table) e [ilc_mdes07](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes07/default/table) (pobreza energética).
- **[BOE](https://www.boe.es/)**: tipos del IVA y del impuesto especial sobre la electricidad (Ley 37/1992, Ley 38/1992, RDL 12/2021, 17/2021, 29/2021, 6/2022, 11/2022, 20/2022 y 8/2023).
- **Elaboración propia**: horas por debajo de 10 €/MWh, «descuento solar», precio capturado y apuntamiento, y coste de la energía de un hogar tipo. Euros constantes con el IPC del INE (España) o el IPCA de Eurostat (otros países).

<LastRefreshed prefix="Datos actualizados" />
