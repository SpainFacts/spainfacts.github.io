---
title: The price of electricity
description: "Wholesale electricity price since 2007 in constant euros, how solar sinks the midday price, zero-price hours, the price captured by solar and wind, gas and CO2, the regulated tariff (PVPC), what a typical household pays, taxes, households and industry compared with Europe, and energy poverty."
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
        WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incomplete)'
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
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incomplete)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt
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

# ⚡ The price of electricity

How much electricity costs on the wholesale market, why it changes so much from one hour to the next and from one year to the next, what a household pays on the regulated tariff and how Spain compares with Europe. Generation by technology is in [Electricity mix](/en/energia-clima/mix-electrico) and the system in real time in [Live](/en/energia-clima/directo). The price of electricity within inflation is in [Inflation (CPI)](/en/economia/ipc).

<Grid cols=4>
    <KpiCard
        title="Wholesale price"
        value={ultimo[0]?.precio_medio_eur_mwh_real}
        formattedValue="{formatNumber(ultimo[0]?.precio_medio_eur_mwh, 1)} €/MWh"
        period="average for {ultimo[0]?.anio} · {formatNumber(resumen[0]?.real_2022, 0)} €/MWh in 2022 (in {resumen[0]?.anio_base} euros)"
        direction="positive-down"
        source="OMIE"
        sparklineData={completos.filter(d => d.anio > 2007).map(d => ({...d, y: d.precio_medio_eur_mwh_real}))}
    />
    <KpiCard
        title="Hours at zero or negative price"
        value={ultimo[0]?.horas_cero_o_negativo}
        formattedValue="{formatNumber(ultimo[0]?.horas_cero_o_negativo, 0)} hours"
        period="in {ultimo[0]?.anio} · {formatNumber(en_curso[0]?.horas_cero_o_negativo, 0)} in {en_curso[0]?.anio} so far · {formatNumber(resumen[0]?.cero_2022, 0)} in 2022"
        source="REE (ESIOS)"
        sparklineData={completos.filter(d => d.anio >= 2015).map(d => ({...d, y: d.horas_cero_o_negativo}))}
    />
    <KpiCard
        title="Energy for a typical household"
        value={hogar_ult[0]?.coste_total_eur_real}
        formattedValue="{formatNumber(hogar_ult[0]?.coste_total_eur, 0)} € a year"
        period="3,500 kWh on the PVPC with taxes in {hogar_ult[0]?.anio}, without the capacity charge · {formatNumber(hogar_ult[0]?.real_2022, 0)} € in 2022 ({hogar_ult[0]?.anio_base} euros)"
        direction="positive-down"
        source="SpainFacts calculation (ESIOS, BOE)"
        sparklineData={hogar.filter(d => !d.es_parcial).map(d => ({...d, y: d.coste_total_eur_real}))}
    />
    <KpiCard
        title="Households: Spain vs the EU"
        value={ue_hogares_ult[0]?.es}
        formattedValue="{formatNumber(ue_hogares_ult[0]?.es / 0.01, 1)} cents/kWh"
        period="including taxes, {ue_hogares_ult[0]?.semestre} · EU-27: {formatNumber(ue_hogares_ult[0]?.ue / 0.01, 1)} cents/kWh"
        direction="positive-down"
        source="Eurostat"
        sparklineData={ue_hogares_serie.map(d => ({...d, y: d.cent_kwh}))}
    />
</Grid>

## How much does electricity cost on the wholesale market?

The wholesale price is set every day on OMIE's day-ahead market for each hour (for each quarter of an hour since October 2025): the last plant needed to cover demand sets the price for all of them. It is the most volatile component of the bill. Adjusted for inflation, the 2022 average was {formatNumber(resumen[0]?.real_2022, 0)} €/MWh ({resumen[0]?.anio_base} euros), compared with {formatNumber(resumen[0]?.real_2019, 0)} €/MWh in 2019 and {formatNumber(resumen[0]?.real_2020, 0)} €/MWh in 2020. In {ultimo[0]?.anio} the average was {formatNumber(ultimo[0]?.precio_medio_eur_mwh_real, 1)} €/MWh.

<BarChart
    data={anual}
    x=anio_txt
    y=precio_medio_eur_mwh_real
    yFmt=num0
    yAxisTitle="€/MWh ({resumen[0]?.anio_base} euros)"
    fillColor="#d97706"
    title="Average day-ahead market price in Spain, adjusted for inflation"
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
    seriesLabels={{precio_medio_eur_mwh: 'Euros of each year', precio_medio_eur_mwh_real: resumen[0]?.anio_base + ' euros'}}
    colorPalette={['#94a3b8', '#d97706']}
    legend=true
    yAxisTitle="€/MWh"
    title="Monthly average day-ahead market price"
/>

<p class="text-xs text-gray-500">Arithmetic mean of hourly prices on the Spanish day-ahead market (OMIE). OMIE publishes the series from July 2007 (2007 is shown as incomplete); the current year is calculated from REE hourly prices up to the last day with data. Constant euros with INE annual CPI.</p>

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
    seriesLabels={{precio_max_eur_mwh: 'Most expensive hour', precio_medio_eur_mwh: 'Daily average', precio_min_eur_mwh: 'Cheapest hour'}}
    colorPalette={['#dc2626', '#d97706', '#0284c7']}
    legend=true
    yAxisTitle="€/MWh"
    title="The last year, day by day"
/>

## Solar sinks the midday price

```sql perfil
SELECT hora, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, precio_medio_eur_mwh_real
FROM mother.luz_perfil_horario
WHERE anio IN (2019, 2022, (SELECT max(anio) FROM mother.luz_mayorista_anual WHERE NOT es_parcial))
ORDER BY anio, hora
```

With more and more solar panels, the middle hours of the day have become the cheapest and expensive electricity is concentrated at dusk, when the sun sets and demand rises. In {ultimo[0]?.anio} the hours from 12:00 to 16:00 cost on average {formatNumber(ultimo[0]?.descuento_solar_pct, 0)} % less than those from 19:00 to 22:00; in 2019, {formatNumber(resumen[0]?.descuento_2019, 0)} % less.

<LineChart
    data={perfil}
    x=hora
    y=precio_medio_eur_mwh_real
    series=anio_txt
    xFmt="0"
    yFmt=num0
    xAxisTitle="Hour of the day (mainland time)"
    yAxisTitle="€/MWh ({resumen[0]?.anio_base} euros)"
    colorPalette={['#94a3b8', '#dc2626', '#d97706']}
    title="Average price for each hour of the day"
/>

<BarChart
    data={anual.filter(d => d.anio >= 2015)}
    x=anio_txt
    y=descuento_solar_pct
    yFmt=num0
    yAxisTitle="%"
    fillColor="#eab308"
    title="«Solar discount»: how much cheaper midday (12-16 h) is than the evening peak (19-22 h)"
/>

<p class="text-xs text-gray-500">SpainFacts calculation from hourly day-ahead market prices (REE, ESIOS). Solar discount = 1 − average price of the hours from 12:00 to 16:00 / average price of the hours from 19:00 to 22:00, mainland time. Method in the SpainFacts documentation of its own indicators.</p>

### Almost free hours

```sql horas
SELECT anio_txt, 'Precio cero o negativo' AS tipo, horas_cero_o_negativo AS horas FROM ${anual} WHERE anio >= 2015
UNION ALL
SELECT anio_txt, 'Entre 0 y 10 €/MWh', horas_bajo_10 - horas_cero_o_negativo FROM ${anual} WHERE anio >= 2015
ORDER BY anio_txt
```

Until 2022 there were almost no zero-price hours. In {ultimo[0]?.anio} there were {formatNumber(ultimo[0]?.horas_cero_o_negativo, 0)} hours at zero or negative prices and {formatNumber(ultimo[0]?.horas_bajo_10, 0)} below 10 €/MWh ({formatNumber(ultimo[0]?.horas_bajo_10_pct, 0)} % of the year), compared with {formatNumber(resumen[0]?.bajo10_2019, 0)} in 2019. They coincide with the years with most solar: its share of mainland generation rose from {formatNumber(resumen[0]?.cuota_solar_2019, 0)} % in 2019 to {formatNumber(ultimo[0]?.cuota_solar_pct, 0)} % in {ultimo[0]?.anio}.

<BarChart
    data={horas}
    x=anio_txt
    y=horas
    series=tipo
    yFmt=num0
    yAxisTitle="Hours per year"
    colorPalette={['#0284c7', '#7dd3fc']}
    title="Hours per year with electricity below 10 €/MWh"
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
    xAxisTitle="Solar and wind, % of mainland generation"
    yAxisTitle="Hours below 10 €/MWh, % of the year"
    title="Almost free hours and the weight of solar and wind, by year"
/>

<p class="text-xs text-gray-500">SpainFacts calculation: hours of the year with the day-ahead market price below 10 €/MWh (REE, ESIOS) and share of solar (photovoltaic and thermal) and wind in mainland generation from REE's demand viewer. It does not measure cause and effect: reservoir water, demand, exports and storage also play a part.</p>

## How much do solar and wind earn?

```sql capturado
SELECT anio_txt, 'Media del mercado' AS serie, precio_medio_eur_mwh_real AS precio FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
UNION ALL
SELECT anio_txt, 'Solar', capturado_solar_eur_mwh_real FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
UNION ALL
SELECT anio_txt, 'Eólica', capturado_eolica_eur_mwh_real FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
ORDER BY anio_txt
```

The captured price is what each technology earns on average in the market: the price of each hour weighted by what it produces in that hour. Because solar all produces at the same time, the more there is, the cheaper it sells. In {ultimo[0]?.anio} solar earned on average {formatNumber(ultimo[0]?.apuntamiento_solar_pct, 0)} % of the average price of those hours (its «capture rate»), compared with {formatNumber(resumen[0]?.apuntamiento_2019, 0)} % in 2019; wind, {formatNumber(ultimo[0]?.apuntamiento_eolica_pct, 0)} %.

<BarChart
    data={capturado}
    x=anio_txt
    y=precio
    series=serie
    type=grouped
    yFmt=num0
    yAxisTitle="€/MWh ({resumen[0]?.anio_base} euros)"
    colorPalette={['#94a3b8', '#eab308', '#0ea5e9']}
    title="Price captured by solar and wind, adjusted for inflation"
/>

<LineChart
    data={anual.filter(d => d.anio >= 2015 && d.apuntamiento_solar_pct)}
    x=anio_txt
    y={['apuntamiento_solar_pct', 'apuntamiento_eolica_pct']}
    yFmt=num0
    seriesLabels={{apuntamiento_solar_pct: 'Solar', apuntamiento_eolica_pct: 'Wind'}}
    colorPalette={['#eab308', '#0ea5e9']}
    legend=true
    yAxisTitle="% of the average price"
    title="Capture rate: captured price as % of the average market price"
/>

<p class="text-xs text-gray-500">SpainFacts calculation: average hourly day-ahead price (REE, ESIOS) weighted by each technology's hourly mainland generation (REE demand viewer), since 2015. Day-ahead market only: it excludes regulated income, bilateral contracts and balancing services.</p>

## Gas, CO2 and the «Iberian exception»

```sql gas
SELECT fecha AS mes, precio_medio_eur_mwh, gas_mibgas_eur_mwh, co2_eur_t
FROM mother.luz_mayorista_mensual
WHERE fecha >= DATE '2016-01-01'
ORDER BY fecha
```

Gas plants are usually the ones that close the market in hours without sun or wind, so the price of gas and of CO2 emission allowances passes through to electricity. In 2022, after the invasion of Ukraine, the MIBGAS gas index averaged {formatNumber(gas_anual.filter(d => d.anio === 2022)[0]?.gas, 0)} €/MWh. Between June 2022 and December 2023 the «Iberian exception» (Royal Decree-law 10/2022) capped the gas price for power plants and spread the compensation among consumers.

```sql gas_anual
SELECT anio, round(gas_mibgas_eur_mwh, 1) AS gas FROM mother.luz_mayorista_anual WHERE gas_mibgas_eur_mwh IS NOT NULL ORDER BY anio
```

<LineChart
    data={gas}
    x=mes
    y={['precio_medio_eur_mwh', 'gas_mibgas_eur_mwh', 'co2_eur_t']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{precio_medio_eur_mwh: 'Electricity (€/MWh)', gas_mibgas_eur_mwh: 'Gas, MIBGAS (€/MWh)', co2_eur_t: 'CO2 (€/t)'}}
    colorPalette={['#d97706', '#64748b', '#16a34a']}
    legend=true
    yAxisTitle="Euros of each year"
    title="Electricity, gas and CO2, monthly average"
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

In the second half of 2022 the day-ahead market averaged {formatNumber(tope_resumen[0]?.mercado, 0)} €/MWh and the compensation to gas plants added {formatNumber(tope_resumen[0]?.ajuste, 0)} €/MWh on average to the price paid by demand: {formatNumber(tope_resumen[0]?.con_ajuste, 0)} €/MWh in total. Without the cap, the market price would have been different, and that price cannot be observed.

<LineChart
    data={tope}
    x=fecha
    y={['con_ajuste', 'precio_medio_eur_mwh', 'gas_mibgas_eur_mwh', 'gas_tope_iberico_eur_mwh']}
    yFmt=num0
    seriesLabels={{con_ajuste: 'Electricity including the adjustment cost', precio_medio_eur_mwh: 'Day-ahead market', gas_mibgas_eur_mwh: 'Gas on MIBGAS', gas_tope_iberico_eur_mwh: 'Reference gas price of the cap'}}
    colorPalette={['#dc2626', '#d97706', '#64748b', '#94a3b8']}
    legend=true
    yAxisTitle="€/MWh"
    title="The Iberian exception, day by day (June 2022 - December 2023)"
/>

## The regulated tariff and what a household pays

```sql pvpc
SELECT fecha AS mes, pvpc_eur_mwh, pvpc_eur_mwh_real
FROM mother.luz_mayorista_mensual
WHERE pvpc_eur_mwh IS NOT NULL
ORDER BY fecha
```

The voluntary price for small consumers (PVPC) is the regulated tariff for contracted power of up to 10 kW. Its energy charge changes every hour with the wholesale market and adds the network tolls and system charges paid per kWh. In June 2021 the 2.0A tariff gave way to the 2.0TD, with a different structure of tolls and charges, so the two periods are not fully comparable.

<LineChart
    data={pvpc}
    x=mes
    y={['pvpc_eur_mwh', 'pvpc_eur_mwh_real']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{pvpc_eur_mwh: 'Euros of each year', pvpc_eur_mwh_real: resumen[0]?.anio_base + ' euros'}}
    colorPalette={['#94a3b8', '#7c3aed']}
    legend=true
    yAxisTitle="€/MWh"
    title="PVPC energy charge, monthly average"
/>

```sql hogar_barras
SELECT anio_txt, 'Energía, peajes y cargos' AS concepto, energia_eur_real AS euros FROM ${hogar}
UNION ALL
SELECT anio_txt, 'Impuestos (IVA e impuesto eléctrico)', impuestos_eur_real FROM ${hogar}
ORDER BY anio_txt
```

SpainFacts calculation: a household using 3,500 kWh a year on the PVPC paid about {formatNumber(hogar_ult[0]?.coste_total_eur, 0)} € for energy including taxes in {hogar_ult[0]?.anio} ({formatNumber(hogar_ult[0]?.coste_total_eur / 12, 0)} € a month), compared with {formatNumber(hogar_ult[0]?.real_2019, 0)} € in 2019 and {formatNumber(hogar_ult[0]?.real_2022, 0)} € in 2022 in {hogar_ult[0]?.anio_base} euros. The 2021-2024 cuts in VAT and in the electricity tax cushioned the rise: in 2023 the average VAT rate applied was {formatNumber(hogar.filter(d => d.anio === 2023)[0]?.iva_medio_pct, 0)} %.

<BarChart
    data={hogar_barras}
    x=anio_txt
    y=euros
    series=concepto
    yFmt=num0
    yAxisTitle="€ a year ({hogar_ult[0]?.anio_base} euros)"
    colorPalette={['#7c3aed', '#c4b5fd']}
    title="Annual cost of energy for a 3,500 kWh household on the PVPC, adjusted for inflation"
/>

<p class="text-xs text-gray-500">SpainFacts calculation from the hourly PVPC energy charge (REE, ESIOS) and the VAT and special electricity tax rates in force each day (BOE). Consumption is spread evenly across the hours. It excludes the capacity charge, meter rental and the social bonus discount. The current year is calculated with the days so far, in annual terms.</p>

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
    <Column id=impuesto title="Tax" />
    <Column id=desde_txt title="From" />
    <Column id=hasta_txt title="To" />
    <Column id=tipo_pct title="Rate (%)" fmt=num2 />
    <Column id=tipo_si_precio_bajo_pct title="If the previous month's wholesale price does not exceed 45 €/MWh (%)" fmt=num0 />
    <Column id=norma title="Legal basis" />
</DataTable>

## Households and industry compared with Europe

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

A Spanish household with average consumption (2,500 to 4,999 kWh a year) paid {formatNumber(ue_hogares_ult[0]?.es / 0.01, 1)} cents per kWh including taxes in {ue_hogares_ult[0]?.semestre}, compared with an EU average of {formatNumber(ue_hogares_ult[0]?.ue / 0.01, 1)}. In purchasing power parity (allowing for generally lower prices in Spain), {formatNumber(ue_hogares_ult[0]?.es_pps / 0.01, 1)} compared with {formatNumber(ue_hogares_ult[0]?.ue_pps / 0.01, 1)}.

<Grid cols=2>
    <LineChart
        data={ue_hogares}
        x=fecha
        y=cent_kwh
        series=pais
        yFmt=num1
        xFmt="yyyy"
        yAxisTitle="Cents/kWh ({ue_base[0]?.anio_base} euros)"
        title="Households: price including all taxes"
    />
    <LineChart
        data={ue_industria}
        x=fecha
        y=cent_kwh
        series=pais
        yFmt=num1
        xFmt="yyyy"
        yAxisTitle="Cents/kWh ({ue_base[0]?.anio_base} euros)"
        title="Medium-sized industry: price excluding VAT"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, half-yearly. Households: band DC (2,500-4,999 kWh a year), including all taxes. Industry: band ID (2,000-19,999 MWh a year), excluding VAT and recoverable taxes, which the company does not bear. Constant euros with each country's HICP; the latest half-year appears when Eurostat publishes the annual HICP.</p>

```sql ue_mapa
SELECT cod_pais, pais, anio, pps_kwh * 100 AS valor
FROM mother.luz_europa_precios
WHERE consumidor = 'Hogares' AND impuestos = 'Con todos los impuestos'
  AND semestre = (SELECT max(semestre) FROM mother.luz_europa_precios WHERE consumidor = 'Hogares' AND cod_pais = 'ES')
  AND cod_pais NOT IN ('EU27_2020', 'EA') AND pps_kwh IS NOT NULL
```

<MapaMundo data={ue_mapa} vista="europa" decimales={1} unidad="PPS cents/kWh" sentido="negativo" title="Households: electricity price in purchasing power parity, {ue_hogares_ult[0]?.semestre}" height={520} />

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
    title="What makes up the household electricity price, {componentes_anio[0]?.anio} (cents/kWh)"
/>

## The wholesale market in Europe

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

Spain and Portugal share a market (MIBEL) and almost always the same price. The peninsula has limited interconnection with France, so its price can diverge from the rest of Europe: lower when there is surplus solar and wind, higher when there is a shortfall.

<LineChart
    data={ue_mayorista}
    x=anio
    y=eur_mwh
    series=pais
    xFmt="0"
    yFmt=num0
    yAxisTitle="€/MWh (constant euros)"
    title="Annual average day-ahead market price by country, adjusted for inflation"
/>

<MapaMundo data={ue_mayorista_mapa} vista="europa" decimales={0} unidad="€/MWh" sentido="neutro" title="Average day-ahead market price in {ue_mayorista_mapa[0]?.anio} (€/MWh)" height={520} />

<p class="text-xs text-gray-500"><em>Caveat: unofficial source (Ember is a think tank).</em> Ember, based on the ENTSO-E transparency platform (CC BY 4.0). Average of hourly prices; in countries with several bidding zones, country average. Constant euros with each country's HICP.</p>

## Energy poverty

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

In {pobreza_ult[0]?.anio}, {formatNumber(pobreza_ult[0]?.total, 1)} % of Spain's population said they could not keep their home adequately warm; among those below the poverty line, {formatNumber(pobreza_ult[0]?.pobres, 1)} %. Some {formatNumber(pobreza_ult[0]?.retrasos, 1)} % had fallen behind on electricity, water or gas bills.

<Grid cols=2>
    <LineChart
        data={pobreza}
        x=anio
        y=no_calienta_pct
        series=pais
        xFmt="0"
        yFmt=num1
        yAxisTitle="% of the population"
        title="Unable to keep the home adequately warm"
    />
    <LineChart
        data={pobreza_es}
        x=anio
        y=retrasos_facturas_pct
        series=poblacion
        xFmt="0"
        yFmt=num1
        yAxisTitle="% of the population"
        colorPalette={['#dc2626', '#64748b']}
        title="Spain: arrears on utility bills"
    />
</Grid>

<p class="text-xs text-gray-500">EU Statistics on Income and Living Conditions (EU-SILC), Eurostat. The year is the survey year; the arrears question refers to the previous 12 months. Poverty line: 60 % of each country's median equivalised income. The number of social bonus beneficiaries is not published as a downloadable official series and is not included.</p>

---

## Sources and notes

- **[OMIE – Day-ahead market results](https://www.omie.es/es/market-results/interannual/daily-market/daily-prices?scope=interannual)**: annual and monthly arithmetic average, maximum and minimum price of the Spanish day-ahead market since July 2007.
- **[REE – ESIOS](https://www.esios.ree.es/)**: hourly day-ahead market price in Spain (indicator 600, since April 2014), PVPC energy charge (1013 and 1001), adjustment mechanism component of RDL 10/2022 (10403) and price of CO2 emission allowances (1391).
- **[REE – Real-time demand](https://demanda.ree.es/visiona/)**: mainland generation by technology, for the captured price and the solar and wind shares.
- **[MIBGAS – Market data](https://www.mibgas.es/)**: daily gas index in Spain (since 2016) and reference gas price of the adjustment mechanism.
- **[Ember – European wholesale electricity price data](https://ember-energy.org/data/european-wholesale-electricity-price-data/)** (CC BY 4.0), based on the [ENTSO-E transparency platform](https://transparency.entsoe.eu/). <em>Caveat: unofficial source; Ember is a think tank and the original data come from ENTSO-E.</em>
- **Eurostat**: [nrg_pc_204](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204/default/table) (households), [nrg_pc_205](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_205/default/table) (non-households), [nrg_pc_204_c](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204_c/default/table) (price components), [ilc_mdes01](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes01/default/table) and [ilc_mdes07](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes07/default/table) (energy poverty).
- **[BOE](https://www.boe.es/)**: VAT and special electricity tax rates (Law 37/1992, Law 38/1992, RDL 12/2021, 17/2021, 29/2021, 6/2022, 11/2022, 20/2022 and 8/2023).
- **SpainFacts calculation**: hours below 10 €/MWh, «solar discount», captured price and capture rate, and the energy cost of a typical household. Constant euros with INE CPI (Spain) or Eurostat HICP (other countries).

<LastRefreshed prefix="Data updated" />
