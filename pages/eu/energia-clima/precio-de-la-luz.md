---
title: Elektrizitatearen prezioa
description: "Elektrizitatearen handizkako merkatuko prezioa 2007tik euro konstantetan, eguzki-energiak eguerdiko prezioa nola jaisten duen, zero prezioko orduak, eguzki- eta eolo-energiek kobratzen duten prezioa, gasa eta CO2a, tarifa arautua (PVPC), etxe tipo batek ordaintzen duena, zergak, etxeak eta industria Europaren aldean eta pobrezia energetikoa."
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
        WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (osatu gabea)'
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
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (osatu gabea)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt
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

# ⚡ Elektrizitatearen prezioa

Zenbat balio duen elektrizitateak handizkako merkatuan, zergatik aldatzen den hainbeste ordu batetik bestera eta urte batetik bestera, zenbat ordaintzen duen etxe batek tarifa arautuarekin eta nola dagoen Espainia Europaren aldean. Teknologien araberako sorkuntza [Mix elektrikoa](/eu/energia-clima/mix-electrico) orrian dago eta sistema denbora errealean [Zuzenean](/eu/energia-clima/directo) orrian. Argiaren prezioa inflazioaren barruan [Inflazioa (KPI)](/eu/economia/ipc) orrian dago.

<Grid cols=4>
    <KpiCard
        title="Handizkako prezioa"
        value={ultimo[0]?.precio_medio_eur_mwh_real}
        formattedValue="{formatNumber(ultimo[0]?.precio_medio_eur_mwh, 1)} €/MWh"
        period="{ultimo[0]?.anio}ko batez bestekoa · {formatNumber(resumen[0]?.real_2022, 0)} €/MWh 2022an ({resumen[0]?.anio_base}ko eurotan)"
        direction="positive-down"
        source="OMIE"
        sparklineData={completos.filter(d => d.anio > 2007).map(d => ({...d, y: d.precio_medio_eur_mwh_real}))}
    />
    <KpiCard
        title="Zero edo prezio negatiboko orduak"
        value={ultimo[0]?.horas_cero_o_negativo}
        formattedValue="{formatNumber(ultimo[0]?.horas_cero_o_negativo, 0)} ordu"
        period="{ultimo[0]?.anio}an · {formatNumber(en_curso[0]?.horas_cero_o_negativo, 0)} {en_curso[0]?.anio}an orain arte · {formatNumber(resumen[0]?.cero_2022, 0)} 2022an"
        source="REE (ESIOS)"
        sparklineData={completos.filter(d => d.anio >= 2015).map(d => ({...d, y: d.horas_cero_o_negativo}))}
    />
    <KpiCard
        title="Etxe tipo baten energia"
        value={hogar_ult[0]?.coste_total_eur_real}
        formattedValue="{formatNumber(hogar_ult[0]?.coste_total_eur, 0)} € urtean"
        period="3.500 kWh PVPCrekin eta zergekin {hogar_ult[0]?.anio}an, potentzia-terminorik gabe · {formatNumber(hogar_ult[0]?.real_2022, 0)} € 2022an ({hogar_ult[0]?.anio_base}ko eurotan)"
        direction="positive-down"
        source="Norberak egina (ESIOS, BOE)"
        sparklineData={hogar.filter(d => !d.es_parcial).map(d => ({...d, y: d.coste_total_eur_real}))}
    />
    <KpiCard
        title="Etxeak: Espainia EBren aldean"
        value={ue_hogares_ult[0]?.es}
        formattedValue="{formatNumber(ue_hogares_ult[0]?.es / 0.01, 1)} zentimo/kWh"
        period="zergekin, {ue_hogares_ult[0]?.semestre} · EB-27: {formatNumber(ue_hogares_ult[0]?.ue / 0.01, 1)} zentimo/kWh"
        direction="positive-down"
        source="Eurostat"
        sparklineData={ue_hogares_serie.map(d => ({...d, y: d.cent_kwh}))}
    />
</Grid>

## Zenbat balio du elektrizitateak handizkako merkatuan?

Handizkako prezioa OMIEren eguneko merkatuan finkatzen da egunero ordu bakoitzerako (2025eko urritik, ordu-laurden bakoitzerako): eskaria betetzeko behar den azken zentralak ezartzen du guztien prezioa. Fakturaren osagairik aldakorrena da. Inflazioa kenduta, 2022ko batez bestekoa {formatNumber(resumen[0]?.real_2022, 0)} €/MWh izan zen ({resumen[0]?.anio_base}ko eurotan), 2019ko {formatNumber(resumen[0]?.real_2019, 0)} €/MWh-en eta 2020ko {formatNumber(resumen[0]?.real_2020, 0)} €/MWh-en aldean. {ultimo[0]?.anio}an batez bestekoa {formatNumber(ultimo[0]?.precio_medio_eur_mwh_real, 1)} €/MWh izan zen.

<BarChart
    data={anual}
    x=anio_txt
    y=precio_medio_eur_mwh_real
    yFmt=num0
    yAxisTitle="€/MWh ({resumen[0]?.anio_base}ko eurotan)"
    fillColor="#d97706"
    title="Eguneko merkatuaren batez besteko prezioa Espainian, inflazioa kenduta"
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
    seriesLabels={{precio_medio_eur_mwh: 'Urte bakoitzeko eurotan', precio_medio_eur_mwh_real: resumen[0]?.anio_base + 'ko eurotan'}}
    colorPalette={['#94a3b8', '#d97706']}
    legend=true
    yAxisTitle="€/MWh"
    title="Eguneko merkatuaren hileko batez besteko prezioa"
/>

<p class="text-xs text-gray-500">Espainiako eguneko merkatuko orduko prezioen batez besteko aritmetikoa (OMIE). OMIEk 2007ko uztailetik argitaratzen du seriea (2007 osatu gabe agertzen da); aurtengo urtea REEren orduko prezioekin kalkulatzen da datua duen azken egunera arte. Euro konstanteak INEren urteko KPIarekin.</p>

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
    seriesLabels={{precio_max_eur_mwh: 'Ordu garestiena', precio_medio_eur_mwh: 'Eguneko batez bestekoa', precio_min_eur_mwh: 'Ordu merkeena'}}
    colorPalette={['#dc2626', '#d97706', '#0284c7']}
    legend=true
    yAxisTitle="€/MWh"
    title="Azken urtea, egunez egun"
/>

## Eguzki-energiak eguerdiko prezioa jaisten du

```sql perfil
SELECT hora, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, precio_medio_eur_mwh_real
FROM mother.luz_perfil_horario
WHERE anio IN (2019, 2022, (SELECT max(anio) FROM mother.luz_mayorista_anual WHERE NOT es_parcial))
ORDER BY anio, hora
```

Gero eta eguzki-plaka gehiagorekin, eguneko erdiko orduak merkeenak bihurtu dira eta elektrizitate garestia ilunabarrean pilatzen da, eguzkia sartzen denean eta eskaria igotzen denean. {ultimo[0]?.anio}an 12:00etatik 16:00etara bitarteko orduak batez beste % {formatNumber(ultimo[0]?.descuento_solar_pct, 0)} merkeagoak izan ziren 19:00etatik 22:00etara bitartekoak baino; 2019an, % {formatNumber(resumen[0]?.descuento_2019, 0)}.

<LineChart
    data={perfil}
    x=hora
    y=precio_medio_eur_mwh_real
    series=anio_txt
    xFmt="0"
    yFmt=num0
    xAxisTitle="Eguneko ordua (penintsulako ordua)"
    yAxisTitle="€/MWh ({resumen[0]?.anio_base}ko eurotan)"
    colorPalette={['#94a3b8', '#dc2626', '#d97706']}
    title="Eguneko ordu bakoitzaren batez besteko prezioa"
/>

<BarChart
    data={anual.filter(d => d.anio >= 2015)}
    x=anio_txt
    y=descuento_solar_pct
    yFmt=num0
    yAxisTitle="%"
    fillColor="#eab308"
    title="«Eguzki-deskontua»: eguerdia (12-16 h) arratsaldeko puntako orduak (19-22 h) baino zenbat merkeagoa den"
/>

<p class="text-xs text-gray-500">Norberak egina, eguneko merkatuko orduko prezioetatik abiatuta (REE, ESIOS). Eguzki-deskontua = 1 − 12:00etatik 16:00etara bitarteko orduen batez besteko prezioa / 19:00etatik 22:00etara bitarteko orduen batez besteko prezioa, penintsulako orduan. Metodoa SpainFactsen dokumentazioan.</p>

### Ia doako orduak

```sql horas
SELECT anio_txt, 'Precio cero o negativo' AS tipo, horas_cero_o_negativo AS horas FROM ${anual} WHERE anio >= 2015
UNION ALL
SELECT anio_txt, 'Entre 0 y 10 €/MWh', horas_bajo_10 - horas_cero_o_negativo FROM ${anual} WHERE anio >= 2015
ORDER BY anio_txt
```

2022ra arte ia ez zegoen zero prezioko ordurik. {ultimo[0]?.anio}an {formatNumber(ultimo[0]?.horas_cero_o_negativo, 0)} ordu egon ziren zero edo prezio negatiboan eta {formatNumber(ultimo[0]?.horas_bajo_10, 0)} 10 €/MWh-tik behera (urtearen % {formatNumber(ultimo[0]?.horas_bajo_10_pct, 0)}), 2019ko {formatNumber(resumen[0]?.bajo10_2019, 0)} orduen aldean. Eguzki-energia gehien izan duten urteekin bat datoz: penintsulako sorkuntzan duen kuota % {formatNumber(resumen[0]?.cuota_solar_2019, 0)} izatetik (2019) % {formatNumber(ultimo[0]?.cuota_solar_pct, 0)} izatera igaro zen ({ultimo[0]?.anio}).

<BarChart
    data={horas}
    x=anio_txt
    y=horas
    series=tipo
    yFmt=num0
    yAxisTitle="Ordu urtean"
    colorPalette={['#0284c7', '#7dd3fc']}
    title="Elektrizitatea 10 €/MWh-tik behera dagoen orduak urtean"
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
    xAxisTitle="Eguzki- eta eolo-energia, penintsulako sorkuntzaren %"
    yAxisTitle="10 €/MWh-tik beherako orduak, urtearen %"
    title="Ia doako orduak eta eguzki- eta eolo-energiaren pisua, urteka"
/>

<p class="text-xs text-gray-500">Norberak egina: eguneko merkatuko prezioa 10 €/MWh-tik behera duten urteko orduak (REE, ESIOS) eta eguzki-energiaren (fotovoltaikoa eta termikoa) eta eolo-energiaren kuota penintsulako sorkuntzan, REEren eskari-ikustailetik. Ez du kausa-ondorioa neurtzen: urtegietako urak, eskariak, esportazioek eta biltegiratzeak ere eragiten dute.</p>

## Zenbat kobratzen dute eguzki- eta eolo-energiek?

```sql capturado
SELECT anio_txt, 'Media del mercado' AS serie, precio_medio_eur_mwh_real AS precio FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
UNION ALL
SELECT anio_txt, 'Solar', capturado_solar_eur_mwh_real FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
UNION ALL
SELECT anio_txt, 'Eólica', capturado_eolica_eur_mwh_real FROM ${anual} WHERE anio >= 2015 AND capturado_solar_eur_mwh IS NOT NULL
ORDER BY anio_txt
```

Harrapatutako prezioa teknologia bakoitzak merkatuan batez beste kobratzen duena da: ordu bakoitzeko prezioa, ordu horretan ekoizten duenaren arabera haztatuta. Eguzki-energia guztia aldi berean ekoizten denez, zenbat eta gehiago egon, orduan eta merkeago saltzen du. {ultimo[0]?.anio}an eguzki-energiak ordu horien batez besteko prezioaren % {formatNumber(ultimo[0]?.apuntamiento_solar_pct, 0)} kobratu zuen batez beste («apuntamendua»), 2019ko % {formatNumber(resumen[0]?.apuntamiento_2019, 0)}aren aldean; eolo-energiak, % {formatNumber(ultimo[0]?.apuntamiento_eolica_pct, 0)}.

<BarChart
    data={capturado}
    x=anio_txt
    y=precio
    series=serie
    type=grouped
    yFmt=num0
    yAxisTitle="€/MWh ({resumen[0]?.anio_base}ko eurotan)"
    colorPalette={['#94a3b8', '#eab308', '#0ea5e9']}
    title="Eguzki- eta eolo-energiek harrapatutako prezioa, inflazioa kenduta"
/>

<LineChart
    data={anual.filter(d => d.anio >= 2015 && d.apuntamiento_solar_pct)}
    x=anio_txt
    y={['apuntamiento_solar_pct', 'apuntamiento_eolica_pct']}
    yFmt=num0
    seriesLabels={{apuntamiento_solar_pct: 'Eguzkia', apuntamiento_eolica_pct: 'Haizea'}}
    colorPalette={['#eab308', '#0ea5e9']}
    legend=true
    yAxisTitle="Batez besteko prezioaren %"
    title="Apuntamendua: harrapatutako prezioa merkatuko batez besteko prezioaren % gisa"
/>

<p class="text-xs text-gray-500">Norberak egina: eguneko merkatuko orduko prezioaren batez bestekoa (REE, ESIOS), teknologia bakoitzaren penintsulako orduko sorkuntzaren arabera haztatuta (REEren eskari-ikustailea), 2015etik. Eguneko merkatua soilik: ez ditu sartzen diru-sarrera arautuak, kontratu bilateralak ezta doikuntza-zerbitzuak ere.</p>

## Gasa, CO2a eta «salbuespen iberiarra»

```sql gas
SELECT fecha AS mes, precio_medio_eur_mwh, gas_mibgas_eur_mwh, co2_eur_t
FROM mother.luz_mayorista_mensual
WHERE fecha >= DATE '2016-01-01'
ORDER BY fecha
```

Gas-zentralak izan ohi dira eguzkirik eta haizerik gabeko orduetan merkatua ixten dutenak; beraz, gasaren eta CO2 isurtzeko eskubideen prezioa argira igarotzen da. 2022an, Ukrainaren inbasioaren ondoren, MIBGAS gas-indizearen batez bestekoa {formatNumber(gas_anual.filter(d => d.anio === 2022)[0]?.gas, 0)} €/MWh izan zen. 2022ko ekainetik 2023ko abendura bitartean «salbuespen iberiarrak» (10/2022 Errege Lege-dekretua) zentral elektrikoen gasaren prezioa mugatu zuen eta konpentsazioa kontsumitzaileen artean banatu zuen.

```sql gas_anual
SELECT anio, round(gas_mibgas_eur_mwh, 1) AS gas FROM mother.luz_mayorista_anual WHERE gas_mibgas_eur_mwh IS NOT NULL ORDER BY anio
```

<LineChart
    data={gas}
    x=mes
    y={['precio_medio_eur_mwh', 'gas_mibgas_eur_mwh', 'co2_eur_t']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{precio_medio_eur_mwh: 'Elektrizitatea (€/MWh)', gas_mibgas_eur_mwh: 'Gasa, MIBGAS (€/MWh)', co2_eur_t: 'CO2 (€/t)'}}
    colorPalette={['#d97706', '#64748b', '#16a34a']}
    legend=true
    yAxisTitle="Urte bakoitzeko eurotan"
    title="Elektrizitatea, gasa eta CO2a, hileko batez bestekoa"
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

2022ko bigarren seihilekoan eguneko merkatuaren batez bestekoa {formatNumber(tope_resumen[0]?.mercado, 0)} €/MWh izan zen eta gas-zentralei emandako konpentsazioak {formatNumber(tope_resumen[0]?.ajuste, 0)} €/MWh gehitu zizkion batez beste eskariaren prezioari: guztira {formatNumber(tope_resumen[0]?.con_ajuste, 0)} €/MWh. Mugarik gabe, merkatuko prezioa beste bat izango zatekeen, eta hori ezin da behatu.

<LineChart
    data={tope}
    x=fecha
    y={['con_ajuste', 'precio_medio_eur_mwh', 'gas_mibgas_eur_mwh', 'gas_tope_iberico_eur_mwh']}
    yFmt=num0
    seriesLabels={{con_ajuste: 'Elektrizitatea doikuntzaren kostuarekin', precio_medio_eur_mwh: 'Eguneko merkatua', gas_mibgas_eur_mwh: 'Gasa MIBGASen', gas_tope_iberico_eur_mwh: 'Mugaren erreferentziako gasa'}}
    colorPalette={['#dc2626', '#d97706', '#64748b', '#94a3b8']}
    legend=true
    yAxisTitle="€/MWh"
    title="Salbuespen iberiarra, egunez egun (2022ko ekaina - 2023ko abendua)"
/>

## Tarifa arautua eta etxe batek ordaintzen duena

```sql pvpc
SELECT fecha AS mes, pvpc_eur_mwh, pvpc_eur_mwh_real
FROM mother.luz_mayorista_mensual
WHERE pvpc_eur_mwh IS NOT NULL
ORDER BY fecha
```

Kontsumitzaile txikiarentzako borondatezko prezioa (PVPC) 10 kW arteko potentzietarako tarifa arautua da. Bere energia-terminoa orduro aldatzen da handizkako merkatuarekin, eta kWh bakoitzeko ordaintzen diren bidesariak eta kargak gehitzen ditu. 2021eko ekainean 2.0A tarifak 2.0TD tarifari eman zion lekua, bidesari eta karga egitura desberdinarekin; beraz, bi aldiak ez dira guztiz konparagarriak.

<LineChart
    data={pvpc}
    x=mes
    y={['pvpc_eur_mwh', 'pvpc_eur_mwh_real']}
    yFmt=num0
    xFmt="mmm yyyy"
    seriesLabels={{pvpc_eur_mwh: 'Urte bakoitzeko eurotan', pvpc_eur_mwh_real: resumen[0]?.anio_base + 'ko eurotan'}}
    colorPalette={['#94a3b8', '#7c3aed']}
    legend=true
    yAxisTitle="€/MWh"
    title="PVPCren energia-terminoa, hileko batez bestekoa"
/>

```sql hogar_barras
SELECT anio_txt, 'Energía, peajes y cargos' AS concepto, energia_eur_real AS euros FROM ${hogar}
UNION ALL
SELECT anio_txt, 'Impuestos (IVA e impuesto eléctrico)', impuestos_eur_real FROM ${hogar}
ORDER BY anio_txt
```

Norberak egina: urtean 3.500 kWh PVPCrekin kontsumitzen dituen etxe batek {formatNumber(hogar_ult[0]?.coste_total_eur, 0)} € inguru ordaindu zituen {hogar_ult[0]?.anio}an energiagatik, zergak barne (hilean {formatNumber(hogar_ult[0]?.coste_total_eur / 12, 0)} €), 2019ko {formatNumber(hogar_ult[0]?.real_2019, 0)} €-en eta 2022ko {formatNumber(hogar_ult[0]?.real_2022, 0)} €-en aldean ({hogar_ult[0]?.anio_base}ko eurotan). 2021-2024ko BEZaren eta zerga elektrikoaren murrizketak igoera leundu zuen: 2023an aplikatutako batez besteko BEZa % {formatNumber(hogar.filter(d => d.anio === 2023)[0]?.iva_medio_pct, 0)} izan zen.

<BarChart
    data={hogar_barras}
    x=anio_txt
    y=euros
    series=concepto
    yFmt=num0
    yAxisTitle="€ urtean ({hogar_ult[0]?.anio_base}ko eurotan)"
    colorPalette={['#7c3aed', '#c4b5fd']}
    title="3.500 kWh-ko etxe baten energiaren urteko kostua PVPCrekin, inflazioa kenduta"
/>

<p class="text-xs text-gray-500">Norberak egina, PVPCren orduko energia-terminotik eta egun bakoitzeko BEZaren eta elektrizitatearen gaineko zerga bereziaren tasetatik abiatuta (BOE). Kontsumoa berdin banatzen da orduen artean. Ez ditu barne hartzen potentzia-terminoa, kontagailuaren alokairua eta gizarte-bonuaren deskontua. Aurtengo urtea orain arteko egunekin kalkulatzen da, urteko terminoetan.</p>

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
    <Column id=impuesto title="Zerga" />
    <Column id=desde_txt title="Noiztik" />
    <Column id=hasta_txt title="Noiz arte" />
    <Column id=tipo_pct title="Tasa (%)" fmt=num2 />
    <Column id=tipo_si_precio_bajo_pct title="Aurreko hileko handizkako prezioa 45 €/MWh-tik gorakoa ez bada (%)" fmt=num0 />
    <Column id=norma title="Araua" />
</DataTable>

## Etxeak eta industria Europaren aldean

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

Batez besteko kontsumoa duen etxe espainiar batek (urtean 2.500 eta 4.999 kWh artean) {formatNumber(ue_hogares_ult[0]?.es / 0.01, 1)} zentimo ordaindu zituen kWh bakoitzeko, zergak barne, {ue_hogares_ult[0]?.semestre} aldian, EBko {formatNumber(ue_hogares_ult[0]?.ue / 0.01, 1)} zentimoko batez bestekoaren aldean. Erosahalmenaren parekotasunean (Espainian prezioak orokorrean baxuagoak direla kontuan hartuta), {formatNumber(ue_hogares_ult[0]?.es_pps / 0.01, 1)}, {formatNumber(ue_hogares_ult[0]?.ue_pps / 0.01, 1)}en aldean.

<Grid cols=2>
    <LineChart
        data={ue_hogares}
        x=fecha
        y=cent_kwh
        series=pais
        yFmt=num1
        xFmt="yyyy"
        yAxisTitle="Zentimo/kWh ({ue_base[0]?.anio_base}ko eurotan)"
        title="Etxeak: prezioa zerga guztiekin"
    />
    <LineChart
        data={ue_industria}
        x=fecha
        y=cent_kwh
        series=pais
        yFmt=num1
        xFmt="yyyy"
        yAxisTitle="Zentimo/kWh ({ue_base[0]?.anio_base}ko eurotan)"
        title="Industria ertaina: prezioa BEZik gabe"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, seihilekoa. Etxeak: DC banda (urtean 2.500-4.999 kWh), zerga guztiekin. Industria: ID banda (urtean 2.000-19.999 MWh), BEZik eta zerga berreskuragarririk gabe, enpresak ez baititu jasaten. Euro konstanteak herrialde bakoitzaren KPIHarekin; azken seihilekoa Eurostatek urteko KPIH argitaratzen duenean agertzen da.</p>

```sql ue_mapa
SELECT cod_pais, pais, anio, pps_kwh * 100 AS valor
FROM mother.luz_europa_precios
WHERE consumidor = 'Hogares' AND impuestos = 'Con todos los impuestos'
  AND semestre = (SELECT max(semestre) FROM mother.luz_europa_precios WHERE consumidor = 'Hogares' AND cod_pais = 'ES')
  AND cod_pais NOT IN ('EU27_2020', 'EA') AND pps_kwh IS NOT NULL
```

<MapaMundo data={ue_mapa} vista="europa" decimales={1} unidad="PPS zentimo/kWh" sentido="negativo" title="Etxeak: elektrizitatearen prezioa erosahalmenaren parekotasunean, {ue_hogares_ult[0]?.semestre}" height={520} />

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
    title="Zerez osatzen den etxeetako argiaren prezioa, {componentes_anio[0]?.anio} (zentimo/kWh)"
/>

## Handizkako merkatua Europan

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

Espainiak eta Portugalek merkatua partekatzen dute (MIBEL) eta ia beti prezio bera dute. Penintsula gutxi dago Frantziarekin konektatuta; beraz, bere prezioa Europako gainerakoetatik bereiz daiteke: baxuagoa eguzki- eta eolo-energia soberan dagoenean, altuagoa falta denean.

<LineChart
    data={ue_mayorista}
    x=anio
    y=eur_mwh
    series=pais
    xFmt="0"
    yFmt=num0
    yAxisTitle="€/MWh (euro konstanteak)"
    title="Eguneko merkatuaren urteko batez besteko prezioa herrialdeka, inflazioa kenduta"
/>

<MapaMundo data={ue_mayorista_mapa} vista="europa" decimales={0} unidad="€/MWh" sentido="neutro" title="Eguneko merkatuaren batez besteko prezioa {ue_mayorista_mapa[0]?.anio}an (€/MWh)" height={520} />

<p class="text-xs text-gray-500"><em>Oharra: iturri ez-ofiziala (Ember azterketa-zentro bat da).</em> Ember, ENTSO-Eren gardentasun-plataformatik abiatuta (CC BY 4.0). Orduko prezioen batez bestekoa; prezio-eremu bat baino gehiago dituzten herrialdeetan, herrialdearen batez bestekoa. Euro konstanteak herrialde bakoitzaren KPIHarekin.</p>

## Pobrezia energetikoa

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

{pobreza_ult[0]?.anio}an, Espainiako biztanleriaren % {formatNumber(pobreza_ult[0]?.total, 1)}k zioen ezin zuela etxebizitza tenperatura egokian mantendu; pobrezia-ataritik behera daudenen artean, % {formatNumber(pobreza_ult[0]?.pobres, 1)}k. % {formatNumber(pobreza_ult[0]?.retrasos, 1)} atzeratu egin zen argiaren, uraren edo gasaren fakturak ordaintzen.

<Grid cols=2>
    <LineChart
        data={pobreza}
        x=anio
        y=no_calienta_pct
        series=pais
        xFmt="0"
        yFmt=num1
        yAxisTitle="Biztanleriaren %"
        title="Ezin du etxebizitza tenperatura egokian mantendu"
    />
    <LineChart
        data={pobreza_es}
        x=anio
        y=retrasos_facturas_pct
        series=poblacion
        xFmt="0"
        yFmt=num1
        yAxisTitle="Biztanleriaren %"
        colorPalette={['#dc2626', '#64748b']}
        title="Espainia: hornikuntza-fakturen ordainketan atzerapenak"
    />
</Grid>

<p class="text-xs text-gray-500">EBko bizi-baldintzen inkesta (EU-SILC), Eurostat. Urtea inkestarena da; atzerapenei buruzko galdera aurreko 12 hilabeteei dagokie. Pobrezia-ataria: herrialde bakoitzeko errenta baliokide medianaren % 60. Gizarte-bonuaren onuradun kopurua ez da serie ofizial deskargagarri gisa argitaratzen eta ez da sartzen.</p>

---

## Iturriak eta oharrak

- **[OMIE – Eguneko merkatuaren emaitzak](https://www.omie.es/es/market-results/interannual/daily-market/daily-prices?scope=interannual)**: Espainiako eguneko merkatuaren urteko eta hileko batez besteko prezio aritmetikoa, gehienezkoa eta gutxienekoa, 2007ko uztailetik.
- **[REE – ESIOS](https://www.esios.ree.es/)**: eguneko merkatuaren orduko prezioa Espainian (600 adierazlea, 2014ko apiriletik), PVPCren energia-terminoa (1013 eta 1001), 10/2022 EL-Dren doikuntza-mekanismoaren osagaia (10403) eta CO2 isurtzeko eskubideen prezioa (1391).
- **[REE – Eskaria denbora errealean](https://demanda.ree.es/visiona/)**: penintsulako sorkuntza teknologiaka, harrapatutako preziorako eta eguzki- eta eolo-kuotetarako.
- **[MIBGAS – Merkatuaren datuak](https://www.mibgas.es/)**: gasaren eguneko indizea Espainian (2016tik) eta doikuntza-mekanismoaren erreferentziako gas-prezioa.
- **[Ember – European wholesale electricity price data](https://ember-energy.org/data/european-wholesale-electricity-price-data/)** (CC BY 4.0), [ENTSO-Eren gardentasun-plataformatik](https://transparency.entsoe.eu/) abiatuta. <em>Oharra: iturri ez-ofiziala; Ember azterketa-zentro bat da, eta jatorrizko datuak ENTSO-Erenak dira.</em>
- **Eurostat**: [nrg_pc_204](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204/default/table) (etxeak), [nrg_pc_205](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_205/default/table) (ez-etxeak), [nrg_pc_204_c](https://ec.europa.eu/eurostat/databrowser/view/nrg_pc_204_c/default/table) (prezioaren osagaiak), [ilc_mdes01](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes01/default/table) eta [ilc_mdes07](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes07/default/table) (pobrezia energetikoa).
- **[BOE](https://www.boe.es/)**: BEZaren eta elektrizitatearen gaineko zerga bereziaren tasak (37/1992 Legea, 38/1992 Legea, 12/2021, 17/2021, 29/2021, 6/2022, 11/2022, 20/2022 eta 8/2023 EL-Dak).
- **Norberak egina**: 10 €/MWh-tik beherako orduak, «eguzki-deskontua», harrapatutako prezioa eta apuntamendua, eta etxe tipo baten energiaren kostua. Euro konstanteak INEren KPIarekin (Espainia) edo Eurostaten KPIHarekin (beste herrialdeak).

<LastRefreshed prefix="Datuak eguneratuta" />
