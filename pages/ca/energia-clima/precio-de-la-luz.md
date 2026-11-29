---
title: El preu de l'electricitat
description: "Preu del mercat majorista d'electricitat des del 2007 en euros constants, com la solar enfonsa el preu del migdia, hores a preu zero, preu que cobren la solar i l'eòlica, gas i CO2, la tarifa regulada (PVPC), el que paga una llar tipus, impostos, llars i indústria davant d'Europa i pobresa energètica."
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
        WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incomplet)'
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
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incomplet)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt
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

# ⚡ El preu de l'electricitat

Quant val l'electricitat al mercat majorista, per què canvia tant d'una hora a una altra i d'un any a un altre, quant paga una llar amb la tarifa regulada i com queda Espanya davant d'Europa. La generació per tecnologies és a [Mix elèctric](/ca/energia-clima/mix-electrico) i el sistema en temps real a [Directe](/ca/energia-clima/directo). El preu de la llum dins de la inflació és a [Inflació (IPC)](/ca/economia/ipc).

<Grid cols=4>
    <KpiCard
        title="Preu majorista"
        value={ultimo[0]?.precio_medio_eur_mwh_real}
        formattedValue="{formatNumber(ultimo[0]?.precio_medio_eur_mwh, 1)} €/MWh"
        period="mitjana del {ultimo[0]?.anio} · {formatNumber(resumen[0]?.real_2022, 0)} €/MWh el 2022 (en euros del {resumen[0]?.anio_base})"
        direction="positive-down"
        source="OMIE"
        sparklineData={completos.filter(d => d.anio > 2007).map(d => ({...d, y: d.precio_medio_eur_mwh_real}))}
    />
    <KpiCard
        title="Hores a preu zero o negatiu"
        value={ultimo[0]?.horas_cero_o_negativo}
        formattedValue="{formatNumber(ultimo[0]?.horas_cero_o_negativo, 0)} hores"
        period="el {ultimo[0]?.anio} · {formatNumber(en_curso[0]?.horas_cero_o_negativo, 0)} el {en_curso[0]?.anio} fins ara · {formatNumber(resumen[0]?.cero_2022, 0)} el 2022"
        source="REE (ESIOS)"
        sparklineData={completos.filter(d => d.anio >= 2015).map(d => ({...d, y: d.horas_cero_o_negativo}))}
    />
    <KpiCard
        title="L'energia d'una llar tipus"
        value={hogar_ult[0]?.coste_total_eur_real}
        formattedValue="{formatNumber(hogar_ult[0]?.coste_total_eur, 0)} € l'any"
        period="3.500 kWh amb PVPC i impostos el {hogar_ult[0]?.anio}, sense terme de potència · {formatNumber(hogar_ult[0]?.real_2022, 0)} € el 2022 (euros del {hogar_ult[0]?.anio_base})"
        direction="positive-down"
        source="Elaboració pròpia (ESIOS, BOE)"
        sparklineData={hogar.filter(d => !d.es_parcial).map(d => ({...d, y: d.coste_total_eur_real}))}
    />
    <KpiCard
        title="Llars: Espanya davant de la UE"
        value={ue_hogares_ult[0]?.es}
        formattedValue="{formatNumber(ue_hogares_ult[0]?.es / 0.01, 1)} cèntims/kWh"
        period="amb impostos, {ue_hogares_ult[0]?.semestre} · UE-27: {formatNumber(ue_hogares_ult[0]?.ue / 0.01, 1)} cèntims/kWh"
        direction="positive-down"
        source="Eurostat"
        sparklineData={ue_hogares_serie.map(d => ({...d, y: d.cent_kwh}))}
    />
</Grid>

## Quant val l'electricitat al mercat majorista?

El preu majorista és el que es fixa cada dia al mercat diari d'OMIE per a cada hora (per a cada quart d'hora des d'octubre del 2025): l'última central necessària per cobrir la demanda marca el preu de totes. És el component de la factura que més es mou. Descomptada la inflació, la mitjana del 2022 va ser de {formatNumber(resumen[0]?.real_2022, 0)} €/MWh (euros del {resumen[0]?.anio_base}), davant de {formatNumber(resumen[0]?.real_2019, 0)} €/MWh el 2019 i {formatNumber(resumen[0]?.real_2020, 0)} €/MWh el 2020. El {ultimo[0]?.anio} la mitjana va ser de {formatNumber(ultimo[0]?.precio_medio_eur_mwh_real, 1)} €/MWh.

<BarChart
    data={anual}
    x=anio_txt
    y=precio_medio_eur_mwh_real
    yFmt=num0
    yAxisTitle="€/MWh (euros del {resumen[0]?.anio_base})"
    fillColor="#d97706"
    title="Preu mitjà del mercat diari a Espanya, descomptada la inflació"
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
    seriesLabels={{precio_medio_eur_mwh: 'Euros de cada any', precio_medio_eur_mwh_real: 'Euros del ' + resumen[0]?.anio_base}}
    colorPalette={['#94a3b8', '#d97706']}
    legend=true
    yAxisTitle="€/MWh"
    title="Preu mitjà mensual del mercat diari"
/>

<p class="text-xs text-gray-500">Mitjana aritmètica dels preus horaris del mercat diari espanyol (OMIE). OMIE publica la sèrie des de juliol del 2007 (el 2007 surt com a incomplet); l'any en curs es calcula amb els preus horaris de REE fins a l'últim dia amb dada. Euros constants amb l'IPC anual de l'INE.</p>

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
    seriesLabels={{precio_max_eur_mwh: 'Hora més cara', precio_medio_eur_mwh: 'Mitjana del dia', precio_min_eur_mwh: 'Hora més barata'}}
    colorPalette={['#dc2626', '#d97706', '#0284c7']}
    legend=true
    yAxisTitle="€/MWh"
    title="L'últim any, dia a dia"
/>

## La solar enfonsa el preu del migdia

```sql perfil
SELECT hora, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, precio_medio_eur_mwh_real
FROM mother.luz_perfil_horario
WHERE anio IN (2019, 2022, (SELECT max(anio) FROM mother.luz_mayorista_anual WHERE NOT es_parcial))
ORDER BY anio, hora
```

Amb cada cop més plaques solars, les hores centrals del dia s'han tornat les més barates i l'electricitat cara es concentra al vespre, quan es pon el sol i puja la demanda. El {ultimo[0]?.anio} les hores de 12 a 16 h van costar de mitjana un {formatNumber(ultimo[0]?.descuento_solar_pct, 0)} % menys que les de 19 a 22 h; el 2019, un {formatNumber(resumen[0]?.descuento_2019, 0)} % menys.

<LineChart
    data={perfil}
    x=hora
    y=precio_medio_eur_mwh_real
    series=anio_txt
    xFmt="0"
    yFmt=num0
    xAxisTitle="Hora del dia (hora peninsular)"
    yAxisTitle="€/MWh (euros del {resumen[0]?.anio_base})"
    colorPalette={['#94a3b8', '#dc2626', '#d97706']}
    title="Preu mitjà de cada hora del dia"
/>

<BarChart
    data={anual.filter(d => d.anio >= 2015)}
    x=anio_txt
    y=descuento_solar_pct
    yFmt=num0
    yAxisTitle="%"
    fillColor="#eab308"
    title="«Descompte solar»: quant més barat és el migdia (12-16 h) que la punta del vespre (19-22 h)"
/>

<p class="text-xs text-gray-500">Elaboració pròpia a partir dels preus horaris del mercat diari (REE, ESIOS). Descompte solar = 1 − preu mitjà de les hores de 12 a 16 h / preu mitjà de les hores de 19 a 22 h, en hora peninsular. Mètode a la documentació d'elaboració pròpia de SpainFacts.</p>

### Hores gairebé gratuïtes

```sql horas
SELECT anio_txt, 'Precio cero o negativo' AS tipo, horas_cero_o_negativo AS horas FROM ${anual} WHERE anio >= 2015
UNION ALL
SELECT anio_txt, 'Entre 0 y 10 €/MWh', horas_bajo_10 - horas_cero_o_negativo FROM ${anual} WHERE anio >= 2015
ORDER BY anio_txt
```

Fins al 2022 gairebé no hi havia hores a preu zero. El {ultimo[0]?.anio} hi va haver {formatNumber(ultimo[0]?.horas_cero_o_negativo, 0)} hores a preu zero o negatiu i {formatNumber(ultimo[0]?.horas_bajo_10, 0)} per sota de 10 €/MWh ({formatNumber(ultimo[0]?.horas_bajo_10_pct, 0)} % de l'any), davant de {formatNumber(resumen[0]?.bajo10_2019, 0)} el 2019. Coincideixen amb els anys de més solar: la seva quota en la generació peninsular va passar del {formatNumber(resumen[0]?.cuota_solar_2019, 0)} % el 2019 al {formatNumber(ultimo[0]?.cuota_solar_pct, 0)} % el {ultimo[0]?.anio}.

<BarChart
    data={horas}
    x=anio_txt
    y=horas
    series=tipo
    yFmt=num0
    yAxisTitle="Hores l'any"
    colorPalette={['#0284c7', '#7dd3fc']}
    title="Hores l'any amb l'electricitat a menys de 10 €/MWh"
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
    xAxisTitle="Solar i eòlica, % de la generació peninsular"
    yAxisTitle="Hores per sota de 10 €/MWh, % de l'any"
    title="Hores gairebé gratuïtes i pes de la solar i l'eòlica, per any"
/>

<p class="text-xs text-gray-500">Elaboració pròpia: hores de l'any amb el preu del mercat diari per sota de 10 €/MWh (REE, ESIOS) i quota de la solar (fotovoltaica i tèrmica) i l'eòlica en la generació peninsular del visor de demanda de REE. No mesura causa i efecte: també hi influeixen l'aigua dels embassaments, la demanda, les exportacions i l'emmagatzematge.</p>

## Quant cobren la solar i l'eòlica?

```sql capturado
SELECT anio_txt, 'Media del mercado' AS serie, precio_medio_eur_mwh_real AS precio FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
UNION ALL
SELECT anio_txt, 'Solar', capturado_solar_eur_mwh_real FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
UNION ALL
SELECT anio_txt, 'Eólica', capturado_eolica_eur_mwh_real FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
ORDER BY anio_txt
```

El preu capturat és el que cobra de mitjana cada tecnologia al mercat: el preu de cada hora ponderat pel que produeix en aquella hora. Com que la solar produeix tota alhora, com més n'hi ha, més barat ven. El {ultimo[0]?.anio} la solar va cobrar de mitjana el {formatNumber(ultimo[0]?.apuntamiento_solar_pct, 0)} % del preu mitjà d'aquelles hores (l'«apuntament»), davant del {formatNumber(resumen[0]?.apuntamiento_2019, 0)} % del 2019; l'eòlica, el {formatNumber(ultimo[0]?.apuntamiento_eolica_pct, 0)} %.

<BarChart
    data={capturado}
    x=anio_txt
    y=precio
    series=serie
    type=grouped
    yFmt=num0
    yAxisTitle="€/MWh (euros del {resumen[0]?.anio_base})"
    colorPalette={['#94a3b8', '#eab308', '#0ea5e9']}
    title="Preu capturat per la solar i l'eòlica, descomptada la inflació"
/>

<LineChart
    data={anual.filter(d => d.anio >= 2015 && d.apuntamiento_solar_pct)}
    x=anio_txt
    y={['apuntamiento_solar_pct', 'apuntamiento_eolica_pct']}
    yFmt=num0
    seriesLabels={{apuntamiento_solar_pct: 'Solar', apuntamiento_eolica_pct: 'Eòlica'}}
    colorPalette={['#eab308', '#0ea5e9']}
    legend=true
    yAxisTitle="% del preu mitjà"
    title="Apuntament: preu capturat en % del preu mitjà del mercat"
/>

<p class="text-xs text-gray-500">Elaboració pròpia: mitjana del preu horari del mercat diari (REE, ESIOS) ponderada per la generació peninsular horària de cada tecnologia (visor de demanda de REE), des del 2015. Només el mercat diari: no inclou ingressos regulats, contractes bilaterals ni serveis d'ajust.</p>

## Gas, CO2 i l'«excepció ibèrica»

```sql gas
SELECT fecha AS mes, precio_medio_eur_mwh, gas_mibgas_eur_mwh, co2_eur_t
FROM mother.luz_mayorista_mensual
WHERE fecha >= DATE '2016-01-01'
ORDER BY fecha
```

Les centrals de gas solen ser les que tanquen el mercat a les hores sense sol ni vent, així que el preu del gas i el dels drets d'emissió de CO2 es traslladen a la llum. El 2022, després de la invasió d'Ucraïna, l'índex MIBGAS del gas va fer una mitjana de {formatNumber(gas_anual.filter(d => d.anio === 2022)[0]?.gas, 0)} €/MWh. Entre juny del 2022 i desembre del 2023 l'«excepció ibèrica» (Reial decret llei 10/2022) va limitar el preu del gas de les centrals elèctriques i va repartir la compensació entre els consumidors.

```sql gas_anual
SELECT anio, round(gas_mibgas_eur_mwh, 1) AS gas FROM mother.luz_mayorista_anual WHERE gas_mibgas_eur_mwh IS NOT NULL ORDER BY anio
```

<LineChart
    data={gas}
    x=mes
    y={['precio_medio_eur_mwh', 'gas_mibgas_eur_mwh', 'co2_eur_t']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{precio_medio_eur_mwh: 'Electricitat (€/MWh)', gas_mibgas_eur_mwh: 'Gas, MIBGAS (€/MWh)', co2_eur_t: 'CO2 (€/t)'}}
    colorPalette={['#d97706', '#64748b', '#16a34a']}
    legend=true
    yAxisTitle="Euros de cada any"
    title="Electricitat, gas i CO2, mitjana mensual"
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

A la segona meitat del 2022 el mercat diari va fer una mitjana de {formatNumber(tope_resumen[0]?.mercado, 0)} €/MWh i la compensació a les centrals de gas va afegir {formatNumber(tope_resumen[0]?.ajuste, 0)} €/MWh de mitjana al preu de la demanda: {formatNumber(tope_resumen[0]?.con_ajuste, 0)} €/MWh en total. Sense el límit, el preu del mercat hauria estat un altre, que no s'observa.

<LineChart
    data={tope}
    x=fecha
    y={['con_ajuste', 'precio_medio_eur_mwh', 'gas_mibgas_eur_mwh', 'gas_tope_iberico_eur_mwh']}
    yFmt=num0
    seriesLabels={{con_ajuste: 'Electricitat amb el cost de l\'ajust', precio_medio_eur_mwh: 'Mercat diari', gas_mibgas_eur_mwh: 'Gas a MIBGAS', gas_tope_iberico_eur_mwh: 'Gas de referència del límit'}}
    colorPalette={['#dc2626', '#d97706', '#64748b', '#94a3b8']}
    legend=true
    yAxisTitle="€/MWh"
    title="L'excepció ibèrica, dia a dia (juny 2022 - desembre 2023)"
/>

## La tarifa regulada i el que paga una llar

```sql pvpc
SELECT fecha AS mes, pvpc_eur_mwh, pvpc_eur_mwh_real
FROM mother.luz_mayorista_mensual
WHERE pvpc_eur_mwh IS NOT NULL
ORDER BY fecha
```

El preu voluntari per al petit consumidor (PVPC) és la tarifa regulada per a potències de fins a 10 kW. El seu terme d'energia canvia cada hora amb el mercat majorista i suma els peatges i càrrecs que es paguen per kWh. El juny del 2021 la tarifa 2.0A va donar pas a la 2.0TD, amb una altra estructura de peatges i càrrecs, així que les dues etapes no són del tot comparables.

<LineChart
    data={pvpc}
    x=mes
    y={['pvpc_eur_mwh', 'pvpc_eur_mwh_real']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{pvpc_eur_mwh: 'Euros de cada any', pvpc_eur_mwh_real: 'Euros del ' + resumen[0]?.anio_base}}
    colorPalette={['#94a3b8', '#7c3aed']}
    legend=true
    yAxisTitle="€/MWh"
    title="Terme d'energia del PVPC, mitjana mensual"
/>

```sql hogar_barras
SELECT anio_txt, 'Energía, peajes y cargos' AS concepto, energia_eur_real AS euros FROM ${hogar}
UNION ALL
SELECT anio_txt, 'Impuestos (IVA e impuesto eléctrico)', impuestos_eur_real FROM ${hogar}
ORDER BY anio_txt
```

Elaboració pròpia: una llar que consumeix 3.500 kWh l'any amb PVPC va pagar el {hogar_ult[0]?.anio} uns {formatNumber(hogar_ult[0]?.coste_total_eur, 0)} € per l'energia amb impostos ({formatNumber(hogar_ult[0]?.coste_total_eur / 12, 0)} € al mes), davant de {formatNumber(hogar_ult[0]?.real_2019, 0)} € el 2019 i {formatNumber(hogar_ult[0]?.real_2022, 0)} € el 2022 en euros del {hogar_ult[0]?.anio_base}. La rebaixa de l'IVA i de l'impost elèctric del 2021-2024 va esmorteir la pujada: el 2023 l'IVA mitjà aplicat va ser del {formatNumber(hogar.filter(d => d.anio === 2023)[0]?.iva_medio_pct, 0)} %.

<BarChart
    data={hogar_barras}
    x=anio_txt
    y=euros
    series=concepto
    yFmt=num0
    yAxisTitle="€ l'any (euros del {hogar_ult[0]?.anio_base})"
    colorPalette={['#7c3aed', '#c4b5fd']}
    title="El que costa l'any l'energia d'una llar de 3.500 kWh amb PVPC, descomptada la inflació"
/>

<p class="text-xs text-gray-500">Elaboració pròpia a partir del terme d'energia horari del PVPC (REE, ESIOS) i dels tipus de l'IVA i de l'impost especial sobre l'electricitat de cada dia (BOE). El consum es reparteix per igual entre les hores. No inclou el terme de potència, el lloguer del comptador ni el descompte del bo social. L'any en curs es calcula amb els dies que porta, en termes anuals.</p>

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
    <Column id=impuesto title="Impost" />
    <Column id=desde_txt title="Des de" />
    <Column id=hasta_txt title="Fins a" />
    <Column id=tipo_pct title="Tipus (%)" fmt=num2 />
    <Column id=tipo_si_precio_bajo_pct title="Si el majorista del mes anterior no passa de 45 €/MWh (%)" fmt=num0 />
    <Column id=norma title="Norma" />
</DataTable>

## Llars i indústria davant d'Europa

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

Una llar espanyola amb un consum mitjà (de 2.500 a 4.999 kWh l'any) va pagar el {ue_hogares_ult[0]?.semestre} {formatNumber(ue_hogares_ult[0]?.es / 0.01, 1)} cèntims per kWh amb impostos, davant de {formatNumber(ue_hogares_ult[0]?.ue / 0.01, 1)} de mitjana a la UE. En paritat de poder de compra (descomptant que a Espanya els preus en general són més baixos), {formatNumber(ue_hogares_ult[0]?.es_pps / 0.01, 1)} davant de {formatNumber(ue_hogares_ult[0]?.ue_pps / 0.01, 1)}.

<Grid cols=2>
    <LineChart
        data={ue_hogares}
        x=fecha
        y=cent_kwh
        series=pais
        yFmt=num1
        xFmt="yyyy"
        yAxisTitle="Cèntims/kWh (euros del {ue_base[0]?.anio_base})"
        title="Llars: preu amb tots els impostos"
    />
    <LineChart
        data={ue_industria}
        x=fecha
        y=cent_kwh
        series=pais
        yFmt=num1
        xFmt="yyyy"
        yAxisTitle="Cèntims/kWh (euros del {ue_base[0]?.anio_base})"
        title="Indústria mitjana: preu sense IVA"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, semestral. Llars: banda DC (2.500-4.999 kWh l'any), amb tots els impostos. Indústria: banda ID (2.000-19.999 MWh l'any), sense IVA ni impostos recuperables, que l'empresa no suporta. Euros constants amb l'IPCH de cada país; l'últim semestre apareix quan Eurostat publica l'IPCH anual.</p>

```sql ue_mapa
SELECT cod_pais, pais, anio, pps_kwh * 100 AS valor
FROM mother.luz_europa_precios
WHERE consumidor = 'Hogares' AND impuestos = 'Con todos los impuestos'
  AND semestre = (SELECT max(semestre) FROM mother.luz_europa_precios WHERE consumidor = 'Hogares' AND cod_pais = 'ES')
  AND cod_pais NOT IN ('EU27_2020', 'EA') AND pps_kwh IS NOT NULL
```

<MapaMundo data={ue_mapa} vista="europa" decimales={1} unidad="cèntims PPS/kWh" sentido="negativo" title="Llars: preu de l'electricitat en paritat de poder de compra, {ue_hogares_ult[0]?.semestre}" height={520} />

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
    title="De què es compon el preu de la llum de les llars, {componentes_anio[0]?.anio} (cèntims/kWh)"
/>

## El mercat majorista a Europa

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

Espanya i Portugal comparteixen mercat (el MIBEL) i gairebé sempre el mateix preu. La península està poc connectada amb França, així que el seu preu es pot separar del de la resta d'Europa: més baix quan sobra solar i eòlica, més alt quan en falta.

<LineChart
    data={ue_mayorista}
    x=anio
    y=eur_mwh
    series=pais
    xFmt="0"
    yFmt=num0
    yAxisTitle="€/MWh (euros constants)"
    title="Preu mitjà anual del mercat diari per país, descomptada la inflació"
/>

<MapaMundo data={ue_mayorista_mapa} vista="europa" decimales={0} unidad="€/MWh" sentido="neutro" title="Preu mitjà del mercat diari el {ue_mayorista_mapa[0]?.anio} (€/MWh)" height={520} />

<p class="text-xs text-gray-500"><em>Avís: font no oficial (Ember és un centre d'estudis).</em> Ember a partir de la plataforma de transparència d'ENTSO-E (CC BY 4.0). Mitjana dels preus horaris; als països amb diverses zones de preu, mitjana del país. Euros constants amb l'IPCH de cada país.</p>

## Pobresa energètica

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

El {pobreza_ult[0]?.anio}, el {formatNumber(pobreza_ult[0]?.total, 1)} % de la població d'Espanya deia que no podia mantenir l'habitatge a una temperatura adequada; entre els qui són per sota del llindar de pobresa, el {formatNumber(pobreza_ult[0]?.pobres, 1)} %. Un {formatNumber(pobreza_ult[0]?.retrasos, 1)} % s'havia endarrerit en el pagament de factures de la llum, l'aigua o el gas.

<Grid cols=2>
    <LineChart
        data={pobreza}
        x=anio
        y=no_calienta_pct
        series=pais
        xFmt="0"
        yFmt=num1
        yAxisTitle="% de la població"
        title="No pot mantenir l'habitatge a una temperatura adequada"
    />
    <LineChart
        data={pobreza_es}
        x=anio
        y=retrasos_facturas_pct
        series=poblacion
        xFmt="0"
        yFmt=num1
        yAxisTitle="% de la població"
        colorPalette={['#dc2626', '#64748b']}
        title="Espanya: endarreriments en el pagament de factures de subministraments"
    />
</Grid>

<p class="text-xs text-gray-500">Enquesta de condicions de vida de la UE (EU-SILC), Eurostat. L'any és el de l'enquesta; la pregunta sobre endarreriments es refereix als 12 mesos anteriors. Llindar de pobresa: 60 % de la renda mediana equivalent de cada país. El nombre de beneficiaris del bo social no es publica com a sèrie oficial descarregable i no s'inclou.</p>

---

## Fonts i notes

- **[OMIE – Resultats del mercat diari](https://www.omie.es/es/market-results/interannual/daily-market/daily-prices?scope=interannual)**: preu mitjà aritmètic, màxim i mínim anual i mensual del mercat diari espanyol des de juliol del 2007.
- **[REE – ESIOS](https://www.esios.ree.es/)**: preu horari del mercat diari a Espanya (indicador 600, des d'abril del 2014), terme d'energia del PVPC (1013 i 1001), component del mecanisme d'ajust del RDL 10/2022 (10403) i preu dels drets d'emissió de CO2 (1391).
- **[REE – Demanda en temps real](https://demanda.ree.es/visiona/)**: generació peninsular per tecnologia, per al preu capturat i les quotes de solar i eòlica.
- **[MIBGAS – Dades del mercat](https://www.mibgas.es/)**: índex diari del gas a Espanya (des del 2016) i preu del gas de referència del mecanisme d'ajust.
- **[Ember – European wholesale electricity price data](https://ember-energy.org/data/european-wholesale-electricity-price-data/)** (CC BY 4.0), a partir de la [plataforma de transparència d'ENTSO-E](https://transparency.entsoe.eu/). <em>Avís: font no oficial; Ember és un centre d'estudis i les dades d'origen són d'ENTSO-E.</em>
- **Eurostat**: [nrg_pc_204](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204/default/table) (llars), [nrg_pc_205](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_205/default/table) (no llars), [nrg_pc_204_c](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204_c/default/table) (components del preu), [ilc_mdes01](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes01/default/table) i [ilc_mdes07](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes07/default/table) (pobresa energètica).
- **[BOE](https://www.boe.es/)**: tipus de l'IVA i de l'impost especial sobre l'electricitat (Llei 37/1992, Llei 38/1992, RDL 12/2021, 17/2021, 29/2021, 6/2022, 11/2022, 20/2022 i 8/2023).
- **Elaboració pròpia**: hores per sota de 10 €/MWh, «descompte solar», preu capturat i apuntament, i cost de l'energia d'una llar tipus. Euros constants amb l'IPC de l'INE (Espanya) o l'IPCH d'Eurostat (altres països).

<LastRefreshed prefix="Dades actualitzades" />
