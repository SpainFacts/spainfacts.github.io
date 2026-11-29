---
title: Norekin egiten du merkataritza Espainiak eta nork inbertitzen du
description: "Espainiaren merkataritza-bazkideak herrialdez herrialde, zer saltzen eta erosten duen, nondik datorren energia, zenbateraino dagoen Txinaren edo hornitzaile bakar baten mende, zerbitzuak eta turismoa, ordainketa-balantza, atzerriko inbertsio zuzena herrialdeka eta erkidegoka, enpresa esportatzaileak eta igorpenak."
i18n_origen: 386cb846ec17
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql bienes
SELECT *, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt
FROM mother.exterior_bienes_anual
ORDER BY anio
```

```sql bienes_ult
SELECT
    b.*,
    p.exportaciones_eur_hab_real AS exp_hab_2000,
    p.export_ue_pct AS export_ue_2000,
    p.import_china_pct AS import_china_2000,
    p.anio AS anio_inicio
FROM mother.exterior_bienes_anual b
CROSS JOIN (SELECT * FROM mother.exterior_bienes_anual ORDER BY anio LIMIT 1) p
WHERE b.anio = (SELECT max(anio) FROM mother.exterior_bienes_anual)
```

```sql balanza_es
SELECT *, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    CASE WHEN cuenta_corriente_pct_pib >= 0 THEN 'Superávit' ELSE 'Déficit' END AS signo
FROM mother.exterior_balanza
WHERE cod_pais = 'ES' AND anio >= 1990
ORDER BY anio
```

```sql balanza_ult
SELECT
    max(anio) FILTER (WHERE capacidad_financiacion_pct_pib IS NOT NULL) AS anio,
    arg_max(capacidad_financiacion_pct_pib, anio) FILTER (WHERE capacidad_financiacion_pct_pib IS NOT NULL) AS capacidad,
    arg_max(cuenta_corriente_pct_pib, anio) FILTER (WHERE cuenta_corriente_pct_pib IS NOT NULL) AS cuenta_corriente,
    min(cuenta_corriente_pct_pib) AS cc_min,
    arg_min(anio, cuenta_corriente_pct_pib) AS cc_min_anio,
    min(anio) FILTER (WHERE cuenta_corriente_pct_pib >= 0 AND anio > 2008) AS primer_superavit,
    max(anio) FILTER (WHERE posicion_inversion_neta_pct_pib IS NOT NULL) AS anio_piin,
    arg_max(posicion_inversion_neta_pct_pib, anio) FILTER (WHERE posicion_inversion_neta_pct_pib IS NOT NULL) AS piin,
    min(posicion_inversion_neta_pct_pib) AS piin_min,
    arg_min(anio, posicion_inversion_neta_pct_pib) AS piin_min_anio
FROM mother.exterior_balanza
WHERE cod_pais = 'ES'
```

```sql ied
SELECT *, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt
FROM mother.exterior_ied
ORDER BY anio
```

```sql ied_recibida
SELECT * FROM ${ied} WHERE sentido = 'recibida' ORDER BY anio
```

```sql ied_resumen
SELECT
    max(anio) AS anio,
    arg_max(bruta_eur_hab_real, anio) FILTER (WHERE sentido = 'recibida') AS recibida_hab,
    arg_max(bruta_meur, anio) FILTER (WHERE sentido = 'recibida') AS recibida_meur,
    arg_max(neta_meur, anio) FILTER (WHERE sentido = 'recibida') AS recibida_neta_meur,
    arg_max(bruta_eur_hab_real, anio) FILTER (WHERE sentido = 'emitida') AS emitida_hab,
    arg_max(bruta_meur, anio) FILTER (WHERE sentido = 'emitida') AS emitida_meur,
    avg(bruta_eur_hab_real) FILTER (WHERE sentido = 'recibida' AND anio > (SELECT max(anio) FROM mother.exterior_ied) - 10) AS recibida_media10,
    max(anio_base) AS anio_base
FROM mother.exterior_ied
```

# 🤝 Norekin egiten du merkataritza Espainiak eta nork inbertitzen du

Nori saltzen dion eta nori erosten dion Espainiak, zer produktu, nondik datorren energia, zenbateraino dagoen herrialde gutxi batzuen mende eta nork inbertitzen duen bere enpresetan. Merkataritzak BPGan duen pisua eta kanpo-saldo osoa [Kanpo-merkataritza](/eu/economia/comercio-exterior) orrian daude; turismoa, [Turismoa](/eu/economia/turismo) orrian. Euroetako zifrak **inflazioa kenduta** daude ({bienes_ult[0]?.anio_base}ko euroak) eta, urteak alderatzean, **biztanleko**.

<Grid cols=4>
    <KpiCard
        title="Ondasunen esportazioak"
        value={bienes_ult[0]?.exportaciones_eur_hab_real}
        formattedValue="{formatNumber(bienes_ult[0]?.exportaciones_eur_hab_real, 0)} € biztanleko"
        period="{bienes_ult[0]?.anio} · {formatNumber(bienes_ult[0]?.exportaciones_meur / 1000, 0)} mila M€ guztira"
        source="Eurostat Comext"
        sparklineData={bienes.map(d => ({...d, y: d.exportaciones_eur_hab_real}))}
    />
    <KpiCard
        title="EBra doazen salmentak"
        value={bienes_ult[0]?.export_ue_pct}
        formattedValue="{formatNumber(bienes_ult[0]?.export_ue_pct, 1)} %"
        period="ondasunen esportazioetatik, {bienes_ult[0]?.anio}"
        source="Eurostat Comext"
        sparklineData={bienes.map(d => ({...d, y: d.export_ue_pct}))}
    />
    <KpiCard
        title="Finantzaketa-ahalmena"
        value={balanza_ult[0]?.capacidad}
        formattedValue="{balanza_ult[0]?.capacidad >= 0 ? '+' : ''}{formatNumber(balanza_ult[0]?.capacidad, 1)} % BPGarena"
        period="kontu korrontea eta kapital-kontua, {balanza_ult[0]?.anio}"
        direction="positive-up"
        source="Eurostat"
        sparklineData={balanza_es.filter(d => d.capacidad_financiacion_pct_pib != null).map(d => ({...d, y: d.capacidad_financiacion_pct_pib}))}
    />
    <KpiCard
        title="Atzerriko inbertsio zuzena"
        value={ied_resumen[0]?.recibida_hab}
        formattedValue="{formatNumber(ied_resumen[0]?.recibida_hab, 0)} € biztanleko"
        period="jasotako inbertsio gordina, {ied_resumen[0]?.anio} · {formatNumber(ied_resumen[0]?.recibida_meur / 1000, 1)} mila M€"
        source="DataInvex"
        sparklineData={ied_recibida.map(d => ({...d, y: d.bruta_eur_hab_real}))}
    />
</Grid>

## Nori saltzen eta nori erosten dio Espainiak?

```sql socios_ult
SELECT *
FROM mother.exterior_socios
WHERE anio = (SELECT max(anio) FROM mother.exterior_socios) AND cod_pais <> 'ZZ'
ORDER BY exportaciones_meur DESC
```

```sql socios_mapa
SELECT cod_pais, pais, cuota_export_pct AS valor, anio
FROM ${socios_ult}
WHERE cuota_export_pct > 0
```

```sql top_export
SELECT pais, cuota_export_pct, exportaciones_meur FROM ${socios_ult} ORDER BY exportaciones_meur DESC LIMIT 15
```

```sql top_import
SELECT pais, cuota_import_pct, importaciones_meur FROM ${socios_ult} ORDER BY importaciones_meur DESC LIMIT 15
```

```sql socios_resumen
SELECT
    arg_max(pais, exportaciones_meur) AS cliente1,
    max(cuota_export_pct) AS cliente1_pct,
    arg_max(pais, importaciones_meur) AS proveedor1,
    max(cuota_import_pct) AS proveedor1_pct,
    arg_min(pais, saldo_meur) AS deficit1,
    min(saldo_meur) AS deficit1_meur,
    arg_max(pais, saldo_meur) AS superavit1,
    max(saldo_meur) AS superavit1_meur,
    count(*) FILTER (WHERE exportaciones_meur > 0) AS n_destinos,
    max(anio) AS anio
FROM ${socios_ult}
```

{socios_resumen[0]?.anio}. urtean Espainiak {socios_resumen[0]?.n_destinos} herrialde eta lurraldetara saldu zituen ondasunak. Lehen bezeroa {socios_resumen[0]?.cliente1} da, esportazioen % {formatNumber(socios_resumen[0]?.cliente1_pct, 1)}rekin, eta lehen hornitzailea {socios_resumen[0]?.proveedor1}, inportazioen % {formatNumber(socios_resumen[0]?.proveedor1_pct, 1)}rekin. Defizit bilateral handiena {socios_resumen[0]?.deficit1}rekin dago ({formatNumber(socios_resumen[0]?.deficit1_meur / 1000, 1)} mila milioi euro) eta superabit handiena {socios_resumen[0]?.superavit1}rekin (+{formatNumber(socios_resumen[0]?.superavit1_meur / 1000, 1)} mila milioi). Herrialdeen izenak datuetatik datoz eta gaztelaniaz agertzen dira.

<MapaMundo data={socios_mapa} vista="mundo" decimales={2} unidad="Espainiako esportazioen %" sentido="neutro" title="Herrialde bakoitzaren pisua Espainiako ondasun-esportazioetan, {socios_resumen[0]?.anio} (%)" height={460} />

<Grid cols=2>
<BarChart
    data={top_export}
    x=pais
    y=cuota_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Lehen bezeroak: ondasun-esportazioen %, {socios_resumen[0]?.anio}"
/>
<BarChart
    data={top_import}
    x=pais
    y=cuota_import_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Lehen hornitzaileak: ondasun-inportazioen %, {socios_resumen[0]?.anio}"
/>
</Grid>

<DataTable data={socios_ult} rows=15 search=true>
    <Column id=pais title="Herrialdea" />
    <Column id=exportaciones_meur title="Esportazioak (M€)" fmt=num0 />
    <Column id=cuota_export_pct title="Esportazioen %" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=importaciones_meur title="Inportazioak (M€)" fmt=num0 />
    <Column id=cuota_import_pct title="Inportazioen %" fmt=num1 />
    <Column id=saldo_meur title="Saldoa (M€)" fmt=num0 contentType=delta />
</DataTable>

<p class="text-xs text-gray-500">Urteko euro korronteen milioiak. Kuota ehuneko bat da; beraz, ez dago inflazioaren ez biztanleriaren mende.</p>

## Zenbateraino dago Espainia Txinaren, Estatu Batuen, Erresuma Batuaren eta Marokoren mende?

```sql pesos_socios
SELECT anio, 'China' AS socio, export_china_pct AS exportaciones, import_china_pct AS importaciones FROM mother.exterior_bienes_anual
UNION ALL SELECT anio, 'Estados Unidos', export_eeuu_pct, import_eeuu_pct FROM mother.exterior_bienes_anual
UNION ALL SELECT anio, 'Reino Unido', export_reino_unido_pct, import_reino_unido_pct FROM mother.exterior_bienes_anual
UNION ALL SELECT anio, 'Marruecos', export_marruecos_pct, import_marruecos_pct FROM mother.exterior_bienes_anual
ORDER BY anio, socio
```

```sql china
SELECT anio, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, saldo_meur_real, exportaciones_meur_real, importaciones_meur_real
FROM mother.exterior_socios
WHERE cod_pais = 'CN'
ORDER BY anio
```

Europar Batasunak Espainiak saltzen duenaren % {formatNumber(bienes_ult[0]?.export_ue_pct, 1)} erosten du eta Espainiak erosten duenaren % {formatNumber(bienes_ult[0]?.import_ue_pct, 1)} saltzen dio (esportazioen % {formatNumber(bienes_ult[0]?.export_ue_2000, 1)} {bienes_ult[0]?.anio_inicio}. urtean). EBtik kanpo, aldaketa handia Txina da: {bienes_ult[0]?.anio_inicio}. urtean Espainiako inportazioen % {formatNumber(bienes_ult[0]?.import_china_2000, 1)} saltzen zion, eta {bienes_ult[0]?.anio}. urtean % {formatNumber(bienes_ult[0]?.import_china_pct, 1)}; aldiz, Espainiak esportatzen duenaren % {formatNumber(bienes_ult[0]?.export_china_pct, 1)} baino ez du erosten. Estatu Batuek salmenten % {formatNumber(bienes_ult[0]?.export_eeuu_pct, 1)} hartzen dute, Erresuma Batuak % {formatNumber(bienes_ult[0]?.export_reino_unido_pct, 1)} eta Marokok % {formatNumber(bienes_ult[0]?.export_marruecos_pct, 1)}.

<Grid cols=2>
<LineChart
    data={pesos_socios}
    x=anio
    y=importaciones
    series=socio
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="inportazioen %"
    title="Pisua Espainiako ondasun-inportazioetan (%)"
/>
<LineChart
    data={pesos_socios}
    x=anio
    y=exportaciones
    series=socio
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="esportazioen %"
    title="Pisua Espainiako ondasun-esportazioetan (%)"
/>
</Grid>

<BarChart
    data={china}
    x=anio_txt
    y=saldo_meur_real
    fillColor="#dc2626"
    yFmt='#,##0'
    yAxisTitle="{bienes_ult[0]?.anio_base}ko milioi euro"
    title="Txinarekiko ondasun-merkataritzaren saldoa ({bienes_ult[0]?.anio_base}ko milioi euro, inflazioa kenduta)"
/>

## Zer saltzen eta zer erosten du?

```sql capitulos_ult
SELECT *
FROM mother.exterior_capitulos
WHERE anio = (SELECT max(anio) FROM mother.exterior_capitulos)
ORDER BY exportaciones_meur DESC
```

```sql cap_export
SELECT capitulo_nombre, cuota_export_pct FROM ${capitulos_ult} ORDER BY exportaciones_meur DESC LIMIT 12
```

```sql cap_import
SELECT capitulo_nombre, cuota_import_pct FROM ${capitulos_ult} ORDER BY importaciones_meur DESC LIMIT 12
```

```sql secciones
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, seccion, sum(exportaciones_meur) AS exportaciones
FROM mother.exterior_capitulos
GROUP BY anio, seccion
ORDER BY anio_txt, seccion
```

```sql saldo_energia
SELECT anio_txt, 'Energía (petróleo, gas, electricidad)' AS tipo, saldo_energetico_meur_real AS saldo FROM ${bienes}
UNION ALL
SELECT anio_txt, 'Resto de bienes', saldo_no_energetico_meur_real FROM ${bienes}
ORDER BY anio_txt, tipo
```

```sql cap_resumen
SELECT
    arg_max(capitulo_nombre, exportaciones_meur) AS exp1,
    max(cuota_export_pct) AS exp1_pct,
    arg_max(capitulo_nombre, importaciones_meur) AS imp1,
    max(cuota_import_pct) AS imp1_pct,
    arg_max(capitulo_nombre, saldo_meur) AS sup1,
    max(saldo_meur) AS sup1_meur,
    arg_min(capitulo_nombre, saldo_meur) AS def1,
    min(saldo_meur) AS def1_meur
FROM ${capitulos_ult}
```

Muitzako kapituluen arabera, Espainiak gehien saltzen duena {cap_resumen[0]?.exp1} da (esportazioen % {formatNumber(cap_resumen[0]?.exp1_pct, 1)}) eta gehien erosten duena, {cap_resumen[0]?.imp1} (inportazioen % {formatNumber(cap_resumen[0]?.imp1_pct, 1)}). Superabit handiena {cap_resumen[0]?.sup1} kapituluan du ({formatNumber(cap_resumen[0]?.sup1_meur / 1000, 1)} mila milioi) eta defizit handiena, {cap_resumen[0]?.def1} kapituluan ({formatNumber(cap_resumen[0]?.def1_meur / 1000, 1)} mila milioi). Energia kenduta, {bienes_ult[0]?.anio}. urteko ondasunen saldoa {formatNumber(bienes_ult[0]?.saldo_no_energetico_meur_real / 1000, 1)} mila milioi eurokoa izan zen; energia-fakturak {formatNumber(-bienes_ult[0]?.saldo_energetico_meur_real / 1000, 1)} mila milioi kendu zituen. Kapituluen izenak datuetatik datoz eta gaztelaniaz agertzen dira.

<Grid cols=2>
<BarChart
    data={cap_export}
    x=capitulo_nombre
    y=cuota_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Gehien saltzen duena: ondasun-esportazioen %"
/>
<BarChart
    data={cap_import}
    x=capitulo_nombre
    y=cuota_import_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Gehien erosten duena: ondasun-inportazioen %"
/>
</Grid>

<BarChart
    data={saldo_energia}
    x=anio_txt
    y=saldo
    series=tipo
    colorPalette={['#f97316', '#2563eb']}
    yFmt='#,##0'
    yAxisTitle="{bienes_ult[0]?.anio_base}ko milioi euro"
    title="Ondasunen saldoa: energia gainerakoen aldean ({bienes_ult[0]?.anio_base}ko milioi euro, inflazioa kenduta)"
/>

<BarChart
    data={secciones}
    x=anio_txt
    y=exportaciones
    series=seccion
    type=stacked100
    title="Zer esportatzen du Espainiak: sektore handi bakoitzaren pisua ondasun-esportazioetan"
/>

<DataTable data={capitulos_ult} rows=15 search=true>
    <Column id=capitulo title="Kap." />
    <Column id=capitulo_nombre title="Kapitulua" />
    <Column id=exportaciones_meur title="Esportazioak (M€)" fmt=num0 />
    <Column id=importaciones_meur title="Inportazioak (M€)" fmt=num0 />
    <Column id=saldo_meur title="Saldoa (M€)" fmt=num0 contentType=delta />
    <Column id=export_fuera_ue_pct title="EBtik kanpo saldutako %" fmt=num1 />
</DataTable>

### Nondik dator energia?

```sql energia_ult
SELECT pais, cuota_pct, importaciones_meur
FROM mother.exterior_energia_origen
WHERE producto = '27' AND cod_pais <> 'ZZ' AND anio = (SELECT max(anio) FROM mother.exterior_energia_origen)
ORDER BY importaciones_meur DESC
LIMIT 12
```

```sql gas_series
WITH top AS (
    SELECT cod_pais
    FROM mother.exterior_energia_origen
    WHERE producto = '2711' AND cod_pais <> 'ZZ' AND anio >= (SELECT max(anio) - 4 FROM mother.exterior_energia_origen)
    GROUP BY cod_pais
    ORDER BY sum(importaciones_meur) DESC
    LIMIT 6
)
SELECT e.anio, e.pais, e.cuota_pct
FROM mother.exterior_energia_origen e
JOIN top t ON t.cod_pais = e.cod_pais
WHERE e.producto = '2711'
ORDER BY e.anio, e.pais
```

```sql energia_resumen
SELECT
    max(anio) AS anio,
    arg_max(pais, cuota_pct) FILTER (WHERE producto = '2709' AND cod_pais <> 'ZZ') AS crudo1,
    max(cuota_pct) FILTER (WHERE producto = '2709' AND cod_pais <> 'ZZ') AS crudo1_pct,
    arg_max(pais, cuota_pct) FILTER (WHERE producto = '2711' AND cod_pais <> 'ZZ') AS gas1,
    max(cuota_pct) FILTER (WHERE producto = '2711' AND cod_pais <> 'ZZ') AS gas1_pct
FROM mother.exterior_energia_origen
WHERE anio = (SELECT max(anio) FROM mother.exterior_energia_origen)
```

Energia Espainiak inportatzen duen guztiaren % {formatNumber(bienes_ult[0]?.import_energia_pct, 1)} da. {energia_resumen[0]?.anio}. urtean petrolio gordinaren lehen hornitzailea {energia_resumen[0]?.crudo1} izan zen (% {formatNumber(energia_resumen[0]?.crudo1_pct, 1)}) eta gasarena, {energia_resumen[0]?.gas1} (% {formatNumber(energia_resumen[0]?.gas1_pct, 1)}). Gasbidez eta itsasontziz datorren gasa, hilabetez hilabete, [Oliobideak eta gasbideak](/eu/movilidad/oleoductos) orrian dago.

<Grid cols=2>
<BarChart
    data={energia_ult}
    x=pais
    y=cuota_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Inportatutako energiaren jatorria (petrolioa, gasa, elektrizitatea), {energia_resumen[0]?.anio} (%)"
/>
<LineChart
    data={gas_series}
    x=anio
    y=cuota_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="gas-inportazioen %"
    title="Inportatutako gasaren jatorria: lehen sei hornitzaileen pisua (%)"
/>
</Grid>

## Bezero edo produktu gutxiren mende al dago Espainia?

```sql conc_socios
SELECT anio, pais, numero_equivalente, ihh
FROM mother.exterior_concentracion
WHERE dimension = 'socios'
ORDER BY anio, pais
```

```sql conc_productos
SELECT anio, pais, numero_equivalente, ihh
FROM mother.exterior_concentracion
WHERE dimension = 'productos'
ORDER BY anio, pais
```

```sql conc_ult
SELECT
    pais,
    max(ihh) FILTER (WHERE dimension = 'socios') AS ihh_socios,
    max(numero_equivalente) FILTER (WHERE dimension = 'socios') AS eq_socios,
    max(principal) FILTER (WHERE dimension = 'socios') AS principal_socio,
    max(cuota_principal_pct) FILTER (WHERE dimension = 'socios') AS principal_socio_pct,
    max(ihh) FILTER (WHERE dimension = 'productos') AS ihh_productos,
    max(numero_equivalente) FILTER (WHERE dimension = 'productos') AS eq_productos,
    max(anio) AS anio
FROM mother.exterior_concentracion
WHERE anio = (SELECT max(anio) FROM mother.exterior_concentracion)
GROUP BY pais
ORDER BY ihh_socios
```

```sql conc_es
SELECT
    max(anio) AS anio,
    arg_max(numero_equivalente, anio) FILTER (WHERE dimension = 'socios') AS eq_socios,
    arg_min(numero_equivalente, anio) FILTER (WHERE dimension = 'socios') AS eq_socios_inicio,
    min(anio) AS anio_inicio,
    arg_max(numero_equivalente, anio) FILTER (WHERE dimension = 'productos') AS eq_productos,
    arg_min(numero_equivalente, anio) FILTER (WHERE dimension = 'productos') AS eq_productos_inicio
FROM mother.exterior_concentracion
WHERE cod_pais = 'ES'
```

**Ekoizpen propioa.** Herfindahl-Hirschman indizeak neurtzen du salmentak bezero eta produktu askoren artean banatzen diren ala gutxi batzuetan pilatzen diren. Hobeto irakurtzen da «zenbaki baliokide» gisa: tamaina bereko zenbat bezerok (edo produktuk) emango luketen kontzentrazio bera. {conc_es[0]?.anio}. urtean Espainiako ondasun-esportazioak {formatNumber(conc_es[0]?.eq_socios, 1)} herrialde bezero berdin eta {formatNumber(conc_es[0]?.eq_productos, 0)} produktu berdin egongo balira bezala banatzen ziren (muitzako 4 zifrako partidak). Zenbakia zenbat eta handiagoa, orduan eta dibertsifikatuagoak dira salmentak eta gutxiago daude herrialde edo merkatu bakar batean gertatzen denaren mende.

<Grid cols=2>
<LineChart
    data={conc_socios}
    x=anio
    y=numero_equivalente
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="helmuga baliokideen kopurua"
    title="Helmugaren araberako dibertsifikazioa: herrialde bezero baliokideen kopurua"
/>
<LineChart
    data={conc_productos}
    x=anio
    y=numero_equivalente
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="produktu baliokideen kopurua"
    title="Produktuaren araberako dibertsifikazioa: HS4 partida baliokideen kopurua"
/>
</Grid>

<DataTable data={conc_ult} rows=all>
    <Column id=pais title="Herrialdea" />
    <Column id=eq_socios title="Helmuga baliokideak" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=principal_socio title="Lehen bezeroa" />
    <Column id=principal_socio_pct title="Lehen bezeroaren %" fmt=num1 />
    <Column id=eq_productos title="Produktu baliokideak" fmt=num0 />
    <Column id=ihh_socios title="HHI helmugak" fmt=num0 />
    <Column id=ihh_productos title="HHI produktuak" fmt=num0 />
</DataTable>

### EBtik kanpoko herrialde bakar batetik ia bakarrik datozen produktuak

```sql dep_resumen
SELECT
    max(anio) AS anio,
    count(*) AS productos,
    sum(importaciones_pais_meur) AS meur,
    count(*) FILTER (WHERE cod_pais = 'CN') AS productos_china,
    sum(importaciones_pais_meur) FILTER (WHERE cod_pais = 'CN') AS meur_china,
    count(*) FILTER (WHERE repetido_anio_anterior) AS persistentes
FROM mother.exterior_dependencias
```

```sql dep_paises
SELECT pais, count(*) AS productos, sum(importaciones_pais_meur) AS importaciones_meur
FROM mother.exterior_dependencias
GROUP BY pais
ORDER BY productos DESC
LIMIT 12
```

```sql dep_tabla
SELECT
    producto,
    capitulo_nombre,
    producto_en,
    pais,
    cuota_pct,
    importaciones_pais_meur,
    CASE WHEN repetido_anio_anterior THEN 'Sí' ELSE 'No' END AS persistente
FROM mother.exterior_dependencias
ORDER BY importaciones_pais_meur DESC
```

**Ekoizpen propioa.** {dep_resumen[0]?.anio}. urtean {dep_resumen[0]?.productos} produktu egon ziren (muitzako 6 zifrako azpipartidak, gutxienez milioi bat euro inportatuta) zeinetan Espainiak erosten duenaren erdia baino gehiago EBtik kanpoko herrialde bakar batetik etorri baitzen. Hornitzaile horri erositako {formatNumber(dep_resumen[0]?.meur / 1000, 1)} mila milioi euro dira guztira. Txina da hornitzaile nagusia horietako {dep_resumen[0]?.productos_china}tan ({formatNumber(dep_resumen[0]?.meur_china / 1000, 1)} mila milioi). {dep_resumen[0]?.persistentes} produktutan herrialde berak % 50 gainditzen zuen aurreko urtean ere.

<BarChart
    data={dep_paises}
    x=pais
    y=productos
    swapXY=true
    sort=false
    yFmt='0'
    title="EBtik kanpoko herrialde batek Espainiak inportatzen duenaren erdia baino gehiago saltzen duen produktuak, {dep_resumen[0]?.anio}"
/>

<DataTable data={dep_tabla} rows=15 search=true>
    <Column id=producto title="Kodea" />
    <Column id=capitulo_nombre title="Kapitulua" />
    <Column id=producto_en title="Produktua (Eurostaten deskribapena, ingelesez)" />
    <Column id=pais title="Hornitzailea" />
    <Column id=cuota_pct title="Inportazioaren %" fmt=num1 contentType=bar barColor="#fed7aa" />
    <Column id=importaciones_pais_meur title="Herrialde horri erosia (M€)" fmt=num1 />
    <Column id=persistente title="Aurreko urtean ere" />
</DataTable>

<p class="text-xs text-gray-500">Comext-ek EB barruko inportazio bakoitzari bidalketa-herrialdea esleitzen dio, ez jatorrizkoa: Herbehereetako portu batetik datorren produktu txinatarra Herbehereetako inportaziotzat hartzen da. Horregatik geratzen da zerrenda hau motz. Produktu bat herrialde bakar batetik etortzeak ez du esan nahi beste bati ezin zaionik erosi. «Sí»/«No» azken zutabean bai/ez dira. Metodo osoa (gaztelaniaz) <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/exterior.md">docs/elaboracion-propia/exterior.md</a>.</p>

## Zerbitzuak: turismoa eta gainerako guztia

```sql serv_es
SELECT anio, partida_nombre, exportaciones_meur_real
FROM mother.exterior_servicios
WHERE cod_pais = 'ES' AND partida IN ('SD', 'S_NO_TUR')
ORDER BY anio, partida_nombre
```

```sql serv_tipos
SELECT partida_nombre, peso_export_pct, exportaciones_meur
FROM mother.exterior_servicios
WHERE cod_pais = 'ES' AND partida NOT IN ('S', 'S_NO_TUR')
  AND anio = (SELECT max(anio) FROM mother.exterior_servicios WHERE cod_pais = 'ES')
ORDER BY exportaciones_meur DESC
```

```sql serv_comp
SELECT pais, partida_nombre, exportaciones_eur_hab_real
FROM mother.exterior_servicios
WHERE partida IN ('SD', 'S_NO_TUR') AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'NL', 'PL', 'EU27_2020')
  AND anio = (SELECT max(anio) FROM mother.exterior_servicios WHERE cod_pais = 'ES')
ORDER BY pais, partida_nombre
```

```sql serv_resumen
SELECT
    max(anio) AS anio,
    min(anio) AS anio_inicio,
    arg_max(exportaciones_meur, anio) FILTER (WHERE partida = 'S') AS total_meur,
    arg_max(peso_export_pct, anio) FILTER (WHERE partida = 'S_NO_TUR') AS no_tur_pct,
    arg_min(peso_export_pct, anio) FILTER (WHERE partida = 'S_NO_TUR') AS no_tur_pct_inicio,
    arg_max(exportaciones_eur_hab_real, anio) FILTER (WHERE partida = 'S_NO_TUR') AS no_tur_hab,
    max(anio_base) AS anio_base
FROM mother.exterior_servicios
WHERE cod_pais = 'ES'
```

Espainiak zerbitzu asko saltzen ditu atzerrira: {serv_resumen[0]?.anio}. urtean, {formatNumber(serv_resumen[0]?.total_meur / 1000, 0)} mila milioi euro. Turismoa (atzerriko bisitariek hemen gastatzen dutena) da partidarik ezagunena, baina % {formatNumber(serv_resumen[0]?.no_tur_pct, 1)} jada turismokoak ez diren zerbitzuak dira: aholkularitza, ingeniaritza, informatika, garraioa, finantzak... (% {formatNumber(serv_resumen[0]?.no_tur_pct_inicio, 1)} {serv_resumen[0]?.anio_inicio}. urtean). Biztanleko, turismokoak ez diren zerbitzuak {serv_resumen[0]?.anio_base}ko {formatNumber(serv_resumen[0]?.no_tur_hab, 0)} euro dira.

<Grid cols=2>
<LineChart
    data={serv_es}
    x=anio
    y=exportaciones_meur_real
    series=partida_nombre
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="{serv_resumen[0]?.anio_base}ko milioi euro"
    title="Espainiako zerbitzu-esportazioak: turismoa eta gainerakoa ({serv_resumen[0]?.anio_base}ko milioi euro)"
/>
<BarChart
    data={serv_tipos}
    x=partida_nombre
    y=peso_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Zer zerbitzu saltzen ditu Espainiak, {serv_resumen[0]?.anio} (zerbitzu-esportazioen %)"
/>
</Grid>

<BarChart
    data={serv_comp}
    x=pais
    y=exportaciones_eur_hab_real
    series=partida_nombre
    type=grouped
    swapXY=true
    yFmt='#,##0" €"'
    title="Zerbitzu-esportazioak biztanleko, {serv_resumen[0]?.anio}: turismoa eta gainerakoa (euroak, inflazioa kenduta)"
/>

## Ordainketa-balantza: munduko gainerakoei maileguan ematen die Espainiak ala maileguan hartzen du?

```sql balanza_comp
SELECT anio, pais, posicion_inversion_neta_pct_pib
FROM mother.exterior_balanza
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND posicion_inversion_neta_pct_pib IS NOT NULL
ORDER BY anio, pais
```

```sql balanza_tabla
SELECT
    pais,
    arg_max(cuenta_corriente_pct_pib, anio) FILTER (WHERE cuenta_corriente_pct_pib IS NOT NULL) AS cuenta_corriente,
    arg_max(capacidad_financiacion_pct_pib, anio) FILTER (WHERE capacidad_financiacion_pct_pib IS NOT NULL) AS capacidad,
    arg_max(posicion_inversion_neta_pct_pib, anio) FILTER (WHERE posicion_inversion_neta_pct_pib IS NOT NULL) AS piin
FROM mother.exterior_balanza
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'NL', 'PL', 'BE', 'GR', 'IE', 'EU27_2020')
GROUP BY pais
ORDER BY piin
```

Kontu korronteak batzen du Espainiak munduko gainerakoei ondasun, zerbitzu, errenta eta transferentziengatik kobratzen eta ordaintzen diena; kapital-kontuarekin (batez ere Europako funtsak), ekonomiak maileguan ematen duen ala hartzen duen adierazten du. Defizitak {balanza_ult[0]?.cc_min_anio}. urtean jo zuen hondoa, BPGaren % {formatNumber(balanza_ult[0]?.cc_min, 1)}rekin; {balanza_ult[0]?.primer_superavit}. urteaz geroztik kontu korronteak superabita du. Defizit-urteek kanpoarekiko zor garbia utzi zuten: nazioarteko inbertsio-posizio garbia (egoiliarrek kanpoan dutena ken atzerritarrek Espainian dutena) BPGaren % {formatNumber(balanza_ult[0]?.piin_min, 1)}ra iritsi zen {balanza_ult[0]?.piin_min_anio}. urtean, eta % {formatNumber(balanza_ult[0]?.piin, 1)} zen {balanza_ult[0]?.anio_piin}. urtean.

<BarChart
    data={balanza_es}
    x=anio_txt
    y=cuenta_corriente_pct_pib
    series=signo
    colorPalette={['#dc2626', '#16a34a']}
    yFmt='0.0"%"'
    yAxisTitle="% BPGarena"
    title="Espainiako kontu korrontearen saldoa (BPGaren %)"
/>

<LineChart
    data={balanza_comp}
    x=anio
    y=posicion_inversion_neta_pct_pib
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% BPGarena"
    title="Nazioarteko inbertsio-posizio garbia (BPGaren %; negatiboa = zorduna)"
/>

<DataTable data={balanza_tabla} rows=all>
    <Column id=pais title="Herrialdea" />
    <Column id=cuenta_corriente title="Kontu korrontea (BPGaren %)" fmt=num1 contentType=delta />
    <Column id=capacidad title="Finantzaketa-ahalmena (BPGaren %)" fmt=num1 contentType=delta />
    <Column id=piin title="Inbertsio-posizio garbia (BPGaren %)" fmt=num1 contentType=delta />
</DataTable>

<p class="text-xs text-gray-500">Herrialde bakoitzaren datudun azken urtea. Administrazio publikoen zorra <a href="/eu/cuentas-publicas/deuda">Zor publikoa</a> orrian dago.</p>

## Nork inbertitzen du Espainian eta non inbertitzen du Espainiak?

```sql ied_ccaa
SELECT
    i.cod_ccaa,
    i.ccaa,
    t.ruta,
    avg(i.bruta_eur_hab_real) AS media_eur_hab,
    sum(i.bruta_meur_real) AS total_meur,
    avg(i.cuota_pct) AS cuota_media
FROM mother.exterior_ied_ccaa i
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = i.cod_ccaa
WHERE i.anio > (SELECT max(anio) - 5 FROM mother.exterior_ied_ccaa)
GROUP BY i.cod_ccaa, i.ccaa, t.ruta
ORDER BY media_eur_hab DESC
```

```sql ied_inversores
SELECT pais, sum(bruta_meur_real) AS bruta_meur_real, sum(bruta_meur_real) * 100 / sum(sum(bruta_meur_real)) OVER () AS cuota
FROM mother.exterior_ied_paises
WHERE sentido = 'recibida' AND cod_pais NOT IN ('ES', 'ZZ') AND anio > (SELECT max(anio) - 5 FROM mother.exterior_ied_paises)
GROUP BY pais
ORDER BY bruta_meur_real DESC
LIMIT 15
```

```sql ied_destinos
SELECT pais, sum(bruta_meur_real) AS bruta_meur_real, sum(bruta_meur_real) * 100 / sum(sum(bruta_meur_real)) OVER () AS cuota
FROM mother.exterior_ied_paises
WHERE sentido = 'emitida' AND cod_pais <> 'ZZ' AND anio > (SELECT max(anio) - 5 FROM mother.exterior_ied_paises)
GROUP BY pais
ORDER BY bruta_meur_real DESC
LIMIT 15
```

```sql ied_periodo
SELECT max(anio) - 4 AS desde, max(anio) AS hasta FROM mother.exterior_ied_paises
```

```sql ied_comp
SELECT anio, pais, ied_entrada_pct_pib
FROM mother.exterior_balanza
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND anio >= 1990 AND ied_entrada_pct_pib IS NOT NULL
ORDER BY anio, pais
```

Atzerriko inbertsio zuzena iraupen-asmoz enpresak erosten edo sortzen dituena da (kapitalaren % 10 gutxienez). {ied_resumen[0]?.anio}. urtean {formatNumber(ied_resumen[0]?.recibida_meur / 1000, 1)} mila milioi euroko inbertsio gordina sartu zen Espainian, {formatNumber(ied_resumen[0]?.recibida_hab, 0)} euro biztanleko (azken hamar urteetako batez bestekoa {formatNumber(ied_resumen[0]?.recibida_media10, 0)} da), eta Espainiako enpresek {formatNumber(ied_resumen[0]?.emitida_meur / 1000, 1)} mila milioi inbertitu zituzten kanpoan. Desinbertsioak kenduta, jasotako inbertsio garbia {formatNumber(ied_resumen[0]?.recibida_neta_meur / 1000, 1)} mila milioikoa izan zen.

<BarChart
    data={ied}
    x=anio_txt
    y=bruta_eur_hab_real
    series=sentido_nombre
    type=grouped
    colorPalette={['#2563eb', '#16a34a']}
    yFmt='#,##0" €"'
    yAxisTitle="{ied_resumen[0]?.anio_base}ko euro biztanleko"
    title="Inbertsio zuzen gordina biztanleko ({ied_resumen[0]?.anio_base}ko euroak, inflazioa kenduta)"
/>

<Grid cols=2>
<BarChart
    data={ied_inversores}
    x=pais
    y=cuota
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Nork inbertitzen du Espainian: inbertsio gordinaren %, {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}"
/>
<BarChart
    data={ied_destinos}
    x=pais
    y=cuota
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#16a34a"
    title="Non inbertitzen du Espainiak: inbertsio gordinaren %, {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}"
/>
</Grid>

Inbertitzailearen herrialdea azken jabearena da (ez dirua igarotzen den tarteko sozietatearena, askotan Herbehereetan edo Luxenburgon). Atzerriko sozietateen bidez Espainiara itzultzen den kapital espainiarra kentzen da (DataInvex-ek «España» gisa zenbatzen du azken inbertitzaile), eta ehunekoak gainerakoaren gainean kalkulatzen dira. Espainiako inbertsioaren helmuga herrialde zuzena da.

### Autonomia-erkidegoka

Atzerriko batez besteko inbertsio gordina biztanleko {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta} aldian, {ied_resumen[0]?.anio_base}ko eurotan. Erkidegoa inbertsioa jasotzen duen enpresaren **egoitza sozialarena** da: Madrilek Espainia osoan lan egiten duten enpresa askorena biltzen du.

<MapaEspana
    data={ied_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod_ccaa"
    value="media_eur_hab"
    valueFmt="num0"
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: DataInvex"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'media_eur_hab', title: 'Urteko batez bestekoa biztanleko (€)', fmt: 'num0'},
        {id: 'cuota_media', title: 'Guztizkoaren %', fmt: 'num1'}
    ]}
/>

<DataTable data={ied_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=ccaa title="Erkidegoa" />
    <Column id=media_eur_hab title="Urteko batez bestekoa biztanleko (€)" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=cuota_media title="Guztizkoaren %" fmt=num1 />
    <Column id=total_meur title="Aldiko guztizkoa (M€)" fmt=num0 />
</DataTable>

### Beste herrialde batzuekin alderatuta

<LineChart
    data={ied_comp}
    x=anio
    y=ied_entrada_pct_pib
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% BPGarena"
    title="Atzerriko inbertsio zuzenaren sarrera garbia (BPGaren %)"
/>

<p class="text-xs text-gray-500">Munduko Bankua, ordainketa-balantzaren datuekin (NDF): inbertsio zuzenaren sarrera garbiak; ETVEen eragiketak barne hartzen dituzte eta ez datoz bat DataInvex-ekin. Balio negatiboa desinbertsio garbia da.</p>

## Enpresa esportatzaileak eta igorpenak

```sql exportadoras_es
SELECT anio, empresas, exportaciones_meur
FROM mother.exterior_exportadoras
WHERE cod_pais = 'ES' AND tamano = 'Total'
ORDER BY anio
```

```sql exportadoras_comp
SELECT pais, empresas_por_100k_hab, empresas, anio
FROM mother.exterior_exportadoras
WHERE tamano = 'Total' AND cod_pais <> 'EU27_2020' AND empresas_por_100k_hab IS NOT NULL
  AND anio = (SELECT max(anio) FROM mother.exterior_exportadoras WHERE cod_pais = 'ES')
ORDER BY empresas_por_100k_hab DESC
```

```sql exportadoras_tamano
SELECT tamano, peso_export_pct, empresas
FROM mother.exterior_exportadoras
WHERE cod_pais = 'ES' AND tamano NOT IN ('Total', 'Desconocido')
  AND anio = (SELECT max(anio) FROM mother.exterior_exportadoras WHERE cod_pais = 'ES')
ORDER BY orden_tamano
```

```sql exportadoras_resumen
SELECT
    max(anio) AS anio,
    arg_max(empresas, anio) AS empresas,
    arg_max(empresas_por_100k_hab, anio) AS por_100k,
    min(anio) AS anio_inicio,
    arg_min(empresas, anio) AS empresas_inicio,
    (SELECT empresas FROM mother.exterior_exportadoras e WHERE e.cod_pais = 'ES' AND e.tamano = '250 o más' ORDER BY anio DESC LIMIT 1) AS grandes,
    (SELECT peso_export_pct FROM mother.exterior_exportadoras e WHERE e.cod_pais = 'ES' AND e.tamano = '250 o más' ORDER BY anio DESC LIMIT 1) AS grandes_pct,
    (SELECT peso_export_pct FROM mother.exterior_exportadoras e WHERE e.cod_pais = 'ES' AND e.tamano = 'Menos de 10 empleados' ORDER BY anio DESC LIMIT 1) AS micro_pct,
    (SELECT empresas FROM mother.exterior_exportadoras e WHERE e.cod_pais = 'ES' AND e.tamano = 'Menos de 10 empleados' ORDER BY anio DESC LIMIT 1) AS micro
FROM mother.exterior_exportadoras
WHERE cod_pais = 'ES' AND tamano = 'Total'
```

```sql remesas_es
SELECT anio, 'Enviadas desde España' AS flujo, enviadas_eur_hab_real AS eur_hab FROM mother.exterior_remesas WHERE cod_pais = 'ES'
UNION ALL
SELECT anio, 'Recibidas en España', recibidas_eur_hab_real FROM mother.exterior_remesas WHERE cod_pais = 'ES'
ORDER BY anio, flujo
```

```sql remesas_comp
SELECT pais, enviadas_eur_hab_real, recibidas_eur_hab_real
FROM mother.exterior_remesas
WHERE enviadas_eur_hab_real IS NOT NULL
  AND anio = (SELECT max(anio) FROM mother.exterior_remesas WHERE cod_pais = 'ES' AND enviadas_meur IS NOT NULL)
ORDER BY enviadas_eur_hab_real DESC
```

```sql remesas_resumen
SELECT
    max(anio) AS anio,
    arg_max(enviadas_meur, anio) AS enviadas_meur,
    arg_max(recibidas_meur, anio) AS recibidas_meur,
    arg_max(enviadas_eur_hab_real, anio) AS enviadas_hab,
    max(anio_base) AS anio_base
FROM mother.exterior_remesas
WHERE cod_pais = 'ES' AND enviadas_meur IS NOT NULL
```

{exportadoras_resumen[0]?.anio}. urtean {formatNumber(exportadoras_resumen[0]?.empresas, 0)} enpresak esportatu zituzten ondasunak, {formatNumber(exportadoras_resumen[0]?.por_100k, 0)} 100.000 biztanleko ({formatNumber(exportadoras_resumen[0]?.empresas_inicio, 0)} {exportadoras_resumen[0]?.anio_inicio}. urtean). 250 langile edo gehiagoko {formatNumber(exportadoras_resumen[0]?.grandes, 0)} enpresek esportatutakoaren % {formatNumber(exportadoras_resumen[0]?.grandes_pct, 1)} egin zuten; 10 langile baino gutxiagoko {formatNumber(exportadoras_resumen[0]?.micro, 0)} enpresek, % {formatNumber(exportadoras_resumen[0]?.micro_pct, 1)}.

<Grid cols=2>
<LineChart
    data={exportadoras_es}
    x=anio
    y=empresas
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="enpresak"
    title="Espainian ondasunak esportatzen dituzten enpresak"
/>
<BarChart
    data={exportadoras_comp}
    x=pais
    y=empresas_por_100k_hab
    swapXY=true
    yFmt='#,##0'
    title="Enpresa esportatzaileak 100.000 biztanleko, {exportadoras_resumen[0]?.anio}"
/>
</Grid>

<BarChart
    data={exportadoras_tamano}
    x=tamano
    y=peso_export_pct
    sort=false
    yFmt='0"%"'
    title="Ondasun-esportazioen zatia enpresaren tamainaren arabera, {exportadoras_resumen[0]?.anio} (%)"
/>

Igorpenak etxeek beste herrialde bateko senideei bidaltzen dieten dirua dira. {remesas_resumen[0]?.anio}. urtean {formatNumber(remesas_resumen[0]?.enviadas_meur / 1000, 1)} mila milioi euro irten ziren Espainiatik, {remesas_resumen[0]?.anio_base}ko {formatNumber(remesas_resumen[0]?.enviadas_hab, 0)} euro biztanleko, eta {formatNumber(remesas_resumen[0]?.recibidas_meur / 1000, 1)} mila milioi sartu ziren.

<LineChart
    data={remesas_es}
    x=anio
    y=eur_hab
    series=flujo
    xFmt='0'
    yFmt='0" €"'
    yAxisTitle="{remesas_resumen[0]?.anio_base}ko euro biztanleko"
    title="Espainiako igorpenak biztanleko ({remesas_resumen[0]?.anio_base}ko euroak)"
/>

<BarChart
    data={remesas_comp}
    x=pais
    y=enviadas_eur_hab_real
    swapXY=true
    yFmt='0" €"'
    title="Bidalitako igorpenak biztanleko, {remesas_resumen[0]?.anio} (euroak, inflazioa kenduta)"
/>

<p class="text-xs text-gray-500">Igorpenak: etxeen arteko transferentzia pertsonalak (Eurostat bop_rem6, D752 partida; Espainiak ez du argitaratzen igorpen pertsonalen partida zabalagoa). Immigrazioa <a href="/eu/sociedad/inmigracion">Immigrazioa</a> orrian dago.</p>

---

**Iturriak eta oharrak.** [Eurostat Comext, DS-045409](https://ec.europa.eu/eurostat/comext/newxtweb/) (ondasunen merkataritza bazkidearen eta Sistema Harmonizatuko produktuaren arabera, kontzeptu komunitarioa; kapituluak gaztelaniaz izendatzen dira Nomenklatura Konbinatutik abiatuta; aurtengo urtea ez da erabiltzen, osatu gabe dagoelako). Eurostat, ordainketa-balantza: [bop_gdp6_q](https://ec.europa.eu/eurostat/databrowser/view/bop_gdp6_q/default/table) (saldoak BPGaren %tan), [tipsii10](https://ec.europa.eu/eurostat/databrowser/view/tipsii10/default/table) (nazioarteko inbertsio-posizio garbia), [bop_its6_det](https://ec.europa.eu/eurostat/databrowser/view/bop_its6_det/default/table) (zerbitzuak) eta [bop_rem6](https://ec.europa.eu/eurostat/databrowser/view/bop_rem6/default/table) (igorpenak); [ext_tec01](https://ec.europa.eu/eurostat/databrowser/view/ext_tec01/default/table) (enpresa esportatzaileak). [DataInvex](https://datainvex.comercio.es/), Merkataritzako Estatu Idazkaritza, Kanpo Inbertsioen Erregistroa: inbertsio zuzen gordinaren eta garbiaren fluxuak, ETVE ez diren eragiketak (atzerriko baloreen edukitza-sozietateak kanpo, igarotzeko inbertsioa baino ez baitute bideratzen). [Munduko Bankua, BX.KLT.DINV.WD.GD.ZS](https://data.worldbank.org/indicator/BX.KLT.DINV.WD.GD.ZS) (CC BY 4.0). Euro konstanteak INEren KPIarekin (Espainia) eta Eurostaten KPIHarekin (beste herrialde batzuk); biztanleria INEren erroldatik eta Eurostatetik. **Ekoizpen propioa:** kontzentrazio-indizea eta produktu menpekoak, metodoa (gaztelaniaz) [docs/elaboracion-propia/exterior.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/exterior.md).
