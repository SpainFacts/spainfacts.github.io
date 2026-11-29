---
title: Con quen comercia España e quen inviste
description: "Socios comerciais de España país a país, que vende e que compra, de onde vén a enerxía, canto depende da China ou dun só provedor, servizos e turismo, balanza de pagamentos, investimento estranxeiro directo por país e comunidade, empresas exportadoras e remesas."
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

# 🤝 Con quen comercia España e quen inviste

A quen vende España e a quen compra, que produtos, de onde vén a enerxía, canto depende duns poucos países e quen inviste nas súas empresas. O peso do comercio sobre o PIB e o saldo exterior total están en [Comercio exterior](/gl/economia/comercio-exterior); o turismo, en [Turismo](/gl/economia/turismo). As cifras en euros van **descontada a inflación** (euros de {bienes_ult[0]?.anio_base}) e, cando se comparan anos, **por habitante**.

<Grid cols=4>
    <KpiCard
        title="Exportacións de bens"
        value={bienes_ult[0]?.exportaciones_eur_hab_real}
        formattedValue="{formatNumber(bienes_ult[0]?.exportaciones_eur_hab_real, 0)} € por habitante"
        period="{bienes_ult[0]?.anio} · {formatNumber(bienes_ult[0]?.exportaciones_meur / 1000, 0)} mil M€ en total"
        source="Eurostat Comext"
        sparklineData={bienes.map(d => ({...d, y: d.exportaciones_eur_hab_real}))}
    />
    <KpiCard
        title="Vendas que van á UE"
        value={bienes_ult[0]?.export_ue_pct}
        formattedValue="{formatNumber(bienes_ult[0]?.export_ue_pct, 1)} %"
        period="das exportacións de bens, {bienes_ult[0]?.anio}"
        source="Eurostat Comext"
        sparklineData={bienes.map(d => ({...d, y: d.export_ue_pct}))}
    />
    <KpiCard
        title="Capacidade de financiamento"
        value={balanza_ult[0]?.capacidad}
        formattedValue="{balanza_ult[0]?.capacidad >= 0 ? '+' : ''}{formatNumber(balanza_ult[0]?.capacidad, 1)} % do PIB"
        period="conta corrente e de capital, {balanza_ult[0]?.anio}"
        direction="positive-up"
        source="Eurostat"
        sparklineData={balanza_es.filter(d => d.capacidad_financiacion_pct_pib != null).map(d => ({...d, y: d.capacidad_financiacion_pct_pib}))}
    />
    <KpiCard
        title="Investimento estranxeiro directo"
        value={ied_resumen[0]?.recibida_hab}
        formattedValue="{formatNumber(ied_resumen[0]?.recibida_hab, 0)} € por habitante"
        period="investimento bruto recibido en {ied_resumen[0]?.anio} · {formatNumber(ied_resumen[0]?.recibida_meur / 1000, 1)} mil M€"
        source="DataInvex"
        sparklineData={ied_recibida.map(d => ({...d, y: d.bruta_eur_hab_real}))}
    />
</Grid>

## A quen vende e a quen compra España?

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

En {socios_resumen[0]?.anio} España vendeu bens a {socios_resumen[0]?.n_destinos} países e territorios. O primeiro cliente é {socios_resumen[0]?.cliente1}, co {formatNumber(socios_resumen[0]?.cliente1_pct, 1)} % das exportacións, e o primeiro provedor {socios_resumen[0]?.proveedor1}, co {formatNumber(socios_resumen[0]?.proveedor1_pct, 1)} % das importacións. O maior déficit bilateral é con {socios_resumen[0]?.deficit1} ({formatNumber(socios_resumen[0]?.deficit1_meur / 1000, 1)} mil millóns de euros) e o maior superávit con {socios_resumen[0]?.superavit1} (+{formatNumber(socios_resumen[0]?.superavit1_meur / 1000, 1)} mil millóns). Os nomes dos países saen dos datos e móstranse en castelán.

<MapaMundo data={socios_mapa} vista="mundo" decimales={2} unidad="% das exportacións de España" sentido="neutro" title="Peso de cada país nas exportacións de bens de España, {socios_resumen[0]?.anio} (%)" height={460} />

<Grid cols=2>
<BarChart
    data={top_export}
    x=pais
    y=cuota_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Primeiros clientes: % das exportacións de bens, {socios_resumen[0]?.anio}"
/>
<BarChart
    data={top_import}
    x=pais
    y=cuota_import_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Primeiros provedores: % das importacións de bens, {socios_resumen[0]?.anio}"
/>
</Grid>

<DataTable data={socios_ult} rows=15 search=true>
    <Column id=pais title="País" />
    <Column id=exportaciones_meur title="Exportacións (M€)" fmt=num0 />
    <Column id=cuota_export_pct title="% das exportacións" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=importaciones_meur title="Importacións (M€)" fmt=num0 />
    <Column id=cuota_import_pct title="% das importacións" fmt=num1 />
    <Column id=saldo_meur title="Saldo (M€)" fmt=num0 contentType=delta />
</DataTable>

<p class="text-xs text-gray-500">Millóns de euros correntes do ano. A cota é unha porcentaxe, así que non depende da inflación nin da poboación.</p>

## Canto depende España da China, os Estados Unidos, o Reino Unido e Marrocos?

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

A Unión Europea compra o {formatNumber(bienes_ult[0]?.export_ue_pct, 1)} % do que vende España e véndelle o {formatNumber(bienes_ult[0]?.import_ue_pct, 1)} % do que compra ({formatNumber(bienes_ult[0]?.export_ue_2000, 1)} % das exportacións en {bienes_ult[0]?.anio_inicio}). Fóra da UE, o gran cambio é a China: en {bienes_ult[0]?.anio_inicio} vendíalle a España o {formatNumber(bienes_ult[0]?.import_china_2000, 1)} % das súas importacións e en {bienes_ult[0]?.anio} o {formatNumber(bienes_ult[0]?.import_china_pct, 1)} %, mentres só compra o {formatNumber(bienes_ult[0]?.export_china_pct, 1)} % do que España exporta. Os Estados Unidos pesan o {formatNumber(bienes_ult[0]?.export_eeuu_pct, 1)} % nas vendas, o Reino Unido o {formatNumber(bienes_ult[0]?.export_reino_unido_pct, 1)} % e Marrocos o {formatNumber(bienes_ult[0]?.export_marruecos_pct, 1)} %.

<Grid cols=2>
<LineChart
    data={pesos_socios}
    x=anio
    y=importaciones
    series=socio
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% das importacións"
    title="Peso nas importacións de bens de España (%)"
/>
<LineChart
    data={pesos_socios}
    x=anio
    y=exportaciones
    series=socio
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% das exportacións"
    title="Peso nas exportacións de bens de España (%)"
/>
</Grid>

<BarChart
    data={china}
    x=anio_txt
    y=saldo_meur_real
    fillColor="#dc2626"
    yFmt='#,##0'
    yAxisTitle="millóns de euros de {bienes_ult[0]?.anio_base}"
    title="Saldo comercial de bens coa China (millóns de euros de {bienes_ult[0]?.anio_base}, descontada a inflación)"
/>

## Que vende e que compra?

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

Por capítulos do arancel, o que máis vende España son {cap_resumen[0]?.exp1} ({formatNumber(cap_resumen[0]?.exp1_pct, 1)} % das exportacións) e o que máis compra, {cap_resumen[0]?.imp1} ({formatNumber(cap_resumen[0]?.imp1_pct, 1)} % das importacións). Onde máis gaña é en {cap_resumen[0]?.sup1} (superávit de {formatNumber(cap_resumen[0]?.sup1_meur / 1000, 1)} mil millóns) e onde máis perde, en {cap_resumen[0]?.def1} ({formatNumber(cap_resumen[0]?.def1_meur / 1000, 1)} mil millóns). Sen a enerxía, o saldo de bens de {bienes_ult[0]?.anio} foi de {formatNumber(bienes_ult[0]?.saldo_no_energetico_meur_real / 1000, 1)} mil millóns de euros; a factura enerxética restou {formatNumber(-bienes_ult[0]?.saldo_energetico_meur_real / 1000, 1)} mil millóns. Os nomes dos capítulos saen dos datos e móstranse en castelán.

<Grid cols=2>
<BarChart
    data={cap_export}
    x=capitulo_nombre
    y=cuota_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="O que máis vende: % das exportacións de bens"
/>
<BarChart
    data={cap_import}
    x=capitulo_nombre
    y=cuota_import_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="O que máis compra: % das importacións de bens"
/>
</Grid>

<BarChart
    data={saldo_energia}
    x=anio_txt
    y=saldo
    series=tipo
    colorPalette={['#f97316', '#2563eb']}
    yFmt='#,##0'
    yAxisTitle="millóns de euros de {bienes_ult[0]?.anio_base}"
    title="Saldo de bens: enerxía fronte ao resto (millóns de euros de {bienes_ult[0]?.anio_base}, descontada a inflación)"
/>

<BarChart
    data={secciones}
    x=anio_txt
    y=exportaciones
    series=seccion
    type=stacked100
    title="Que exporta España: peso de cada gran sector nas exportacións de bens"
/>

<DataTable data={capitulos_ult} rows=15 search=true>
    <Column id=capitulo title="Cap." />
    <Column id=capitulo_nombre title="Capítulo" />
    <Column id=exportaciones_meur title="Exportacións (M€)" fmt=num0 />
    <Column id=importaciones_meur title="Importacións (M€)" fmt=num0 />
    <Column id=saldo_meur title="Saldo (M€)" fmt=num0 contentType=delta />
    <Column id=export_fuera_ue_pct title="% vendido fóra da UE" fmt=num1 />
</DataTable>

### De onde vén a enerxía?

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

A enerxía é o {formatNumber(bienes_ult[0]?.import_energia_pct, 1)} % de todo o que importa España. En {energia_resumen[0]?.anio} o primeiro provedor de petróleo cru foi {energia_resumen[0]?.crudo1} ({formatNumber(energia_resumen[0]?.crudo1_pct, 1)} %) e o de gas, {energia_resumen[0]?.gas1} ({formatNumber(energia_resumen[0]?.gas1_pct, 1)} %). O gas por gasoduto e por barco, mes a mes, está en [Oleodutos e gasodutos](/gl/movilidad/oleoductos).

<Grid cols=2>
<BarChart
    data={energia_ult}
    x=pais
    y=cuota_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Orixe da enerxía importada (petróleo, gas, electricidade), {energia_resumen[0]?.anio} (%)"
/>
<LineChart
    data={gas_series}
    x=anio
    y=cuota_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% das importacións de gas"
    title="Orixe do gas importado: peso dos seis primeiros provedores (%)"
/>
</Grid>

## Depende España de poucos clientes ou de poucos produtos?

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

**Elaboración propia.** O índice de Herfindahl-Hirschman mide se as vendas se reparten entre moitos clientes e produtos ou se xuntan en poucos. Lese mellor como «número equivalente»: cantos clientes (ou produtos) do mesmo tamaño darían a mesma concentración. En {conc_es[0]?.anio} as exportacións de bens de España repartíanse coma se houbese {formatNumber(conc_es[0]?.eq_socios, 1)} países clientes iguais e {formatNumber(conc_es[0]?.eq_productos, 0)} produtos iguais (partidas do arancel de 4 cifras). Canto máis alto é o número, máis diversificadas están as vendas e menos expostas ao que pase nun só país ou mercado.

<Grid cols=2>
<LineChart
    data={conc_socios}
    x=anio
    y=numero_equivalente
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="número equivalente de destinos"
    title="Diversificación por destino: número equivalente de países clientes"
/>
<LineChart
    data={conc_productos}
    x=anio
    y=numero_equivalente
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="número equivalente de produtos"
    title="Diversificación por produto: número equivalente de partidas HS4"
/>
</Grid>

<DataTable data={conc_ult} rows=all>
    <Column id=pais title="País" />
    <Column id=eq_socios title="Destinos equivalentes" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=principal_socio title="Primeiro cliente" />
    <Column id=principal_socio_pct title="% do primeiro cliente" fmt=num1 />
    <Column id=eq_productos title="Produtos equivalentes" fmt=num0 />
    <Column id=ihh_socios title="IHH destinos" fmt=num0 />
    <Column id=ihh_productos title="IHH produtos" fmt=num0 />
</DataTable>

### Produtos que veñen case só dun país de fóra da UE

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

**Elaboración propia.** En {dep_resumen[0]?.anio} houbo {dep_resumen[0]?.productos} produtos (subpartidas do arancel de 6 cifras, con polo menos 1 millón de euros importado) nos que máis da metade do que compra España veu dun só país de fóra da UE. Suman {formatNumber(dep_resumen[0]?.meur / 1000, 1)} mil millóns de euros comprados a ese provedor. A China é o provedor dominante en {dep_resumen[0]?.productos_china} deles ({formatNumber(dep_resumen[0]?.meur_china / 1000, 1)} mil millóns). En {dep_resumen[0]?.persistentes} produtos o mesmo país xa superaba o 50 % o ano anterior.

<BarChart
    data={dep_paises}
    x=pais
    y=productos
    swapXY=true
    sort=false
    yFmt='0'
    title="Produtos nos que un país de fóra da UE vende máis da metade do que importa España, {dep_resumen[0]?.anio}"
/>

<DataTable data={dep_tabla} rows=15 search=true>
    <Column id=producto title="Código" />
    <Column id=capitulo_nombre title="Capítulo" />
    <Column id=producto_en title="Produto (descrición de Eurostat, en inglés)" />
    <Column id=pais title="Provedor" />
    <Column id=cuota_pct title="% da importación" fmt=num1 contentType=bar barColor="#fed7aa" />
    <Column id=importaciones_pais_meur title="Comprado a ese país (M€)" fmt=num1 />
    <Column id=persistente title="Tamén o ano anterior" />
</DataTable>

<p class="text-xs text-gray-500">Comext asigna a cada importación de dentro da UE o país de procedencia, non o de orixe: un produto chinés que chega desde un porto dos Países Baixos conta como importación dos Países Baixos. Por iso esta lista quédase curta. Que un produto veña dun só país non quere dicir que non se poida comprar a outro. Método completo (en castelán) en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/exterior.md">docs/elaboracion-propia/exterior.md</a>.</p>

## Servizos: o turismo e todo o demais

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

España vende no estranxeiro moitos servizos: en {serv_resumen[0]?.anio}, {formatNumber(serv_resumen[0]?.total_meur / 1000, 0)} mil millóns de euros. O turismo (o que gastan aquí os visitantes estranxeiros) é a partida máis coñecida, pero o {formatNumber(serv_resumen[0]?.no_tur_pct, 1)} % xa son servizos non turísticos: consultoría, enxeñaría, informática, transporte, finanzas... ({formatNumber(serv_resumen[0]?.no_tur_pct_inicio, 1)} % en {serv_resumen[0]?.anio_inicio}). Por habitante, os servizos non turísticos supoñen {formatNumber(serv_resumen[0]?.no_tur_hab, 0)} euros de {serv_resumen[0]?.anio_base}.

<Grid cols=2>
<LineChart
    data={serv_es}
    x=anio
    y=exportaciones_meur_real
    series=partida_nombre
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="millóns de euros de {serv_resumen[0]?.anio_base}"
    title="Exportacións de servizos de España: turismo e resto (millóns de euros de {serv_resumen[0]?.anio_base})"
/>
<BarChart
    data={serv_tipos}
    x=partida_nombre
    y=peso_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Que servizos vende España, {serv_resumen[0]?.anio} (% das exportacións de servizos)"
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
    title="Exportacións de servizos por habitante, {serv_resumen[0]?.anio}: turismo e resto (euros, descontada a inflación)"
/>

## Balanza de pagamentos: presta ou pide prestado España ao resto do mundo?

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

A conta corrente suma o que España cobra e paga ao resto do mundo por bens, servizos, rendas e transferencias; coa conta de capital (sobre todo fondos europeos), di se a economía presta ou pide prestado. O déficit tocou fondo en {balanza_ult[0]?.cc_min_anio}, cun {formatNumber(balanza_ult[0]?.cc_min, 1)} % do PIB; desde {balanza_ult[0]?.primer_superavit} a conta corrente ten superávit. Os anos de déficit deixaron unha débeda neta co exterior: a posición de investimento internacional neta (o que os residentes teñen fóra menos o que os estranxeiros teñen en España) chegou ao {formatNumber(balanza_ult[0]?.piin_min, 1)} % do PIB en {balanza_ult[0]?.piin_min_anio} e era do {formatNumber(balanza_ult[0]?.piin, 1)} % en {balanza_ult[0]?.anio_piin}.

<BarChart
    data={balanza_es}
    x=anio_txt
    y=cuenta_corriente_pct_pib
    series=signo
    colorPalette={['#dc2626', '#16a34a']}
    yFmt='0.0"%"'
    yAxisTitle="% do PIB"
    title="Saldo da conta corrente de España (% do PIB)"
/>

<LineChart
    data={balanza_comp}
    x=anio
    y=posicion_inversion_neta_pct_pib
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% do PIB"
    title="Posición de investimento internacional neta (% do PIB; negativa = debedora)"
/>

<DataTable data={balanza_tabla} rows=all>
    <Column id=pais title="País" />
    <Column id=cuenta_corriente title="Conta corrente (% PIB)" fmt=num1 contentType=delta />
    <Column id=capacidad title="Capacidade de financiamento (% PIB)" fmt=num1 contentType=delta />
    <Column id=piin title="Posición investidora neta (% PIB)" fmt=num1 contentType=delta />
</DataTable>

<p class="text-xs text-gray-500">Último ano con dato de cada país. A débeda das administracións públicas está en <a href="/gl/cuentas-publicas/deuda">Débeda pública</a>.</p>

## Quen inviste en España e onde inviste España?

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

O investimento estranxeiro directo é o que compra ou crea empresas con intención de durar (polo menos o 10 % do capital). En {ied_resumen[0]?.anio} entraron en España {formatNumber(ied_resumen[0]?.recibida_meur / 1000, 1)} mil millóns de euros de investimento bruto, {formatNumber(ied_resumen[0]?.recibida_hab, 0)} euros por habitante (a media dos dez últimos anos é de {formatNumber(ied_resumen[0]?.recibida_media10, 0)}), e as empresas españolas investiron fóra {formatNumber(ied_resumen[0]?.emitida_meur / 1000, 1)} mil millóns. Descontadas as desinversións, o investimento neto recibido foi de {formatNumber(ied_resumen[0]?.recibida_neta_meur / 1000, 1)} mil millóns.

<BarChart
    data={ied}
    x=anio_txt
    y=bruta_eur_hab_real
    series=sentido_nombre
    type=grouped
    colorPalette={['#2563eb', '#16a34a']}
    yFmt='#,##0" €"'
    yAxisTitle="euros de {ied_resumen[0]?.anio_base} por habitante"
    title="Investimento directo bruto por habitante (euros de {ied_resumen[0]?.anio_base}, descontada a inflación)"
/>

<Grid cols=2>
<BarChart
    data={ied_inversores}
    x=pais
    y=cuota
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Quen inviste en España: % do investimento bruto, {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}"
/>
<BarChart
    data={ied_destinos}
    x=pais
    y=cuota
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#16a34a"
    title="Onde inviste España: % do investimento bruto, {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}"
/>
</Grid>

O país do investidor é o do dono último (non a sociedade intermedia, a miúdo nos Países Baixos ou Luxemburgo, pola que pasa o diñeiro). Quítase o capital español que volve a España a través de sociedades estranxeiras, que DataInvex conta con «España» como investidor último, e as porcentaxes calcúlanse sobre o resto. O destino do investimento español é o país inmediato.

### Por comunidade autónoma

Investimento estranxeiro bruto medio por habitante en {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}, en euros de {ied_resumen[0]?.anio_base}. A comunidade é a da **sede social** da empresa que recibe o investimento: Madrid recolle a de moitas empresas que traballan en toda España.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: DataInvex"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'media_eur_hab', title: 'Media anual por habitante (€)', fmt: 'num0'},
        {id: 'cuota_media', title: '% do total', fmt: 'num1'}
    ]}
/>

<DataTable data={ied_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=ccaa title="Comunidade" />
    <Column id=media_eur_hab title="Media anual por habitante (€)" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=cuota_media title="% do total" fmt=num1 />
    <Column id=total_meur title="Total do período (M€)" fmt=num0 />
</DataTable>

### Fronte a outros países

<LineChart
    data={ied_comp}
    x=anio
    y=ied_entrada_pct_pib
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% do PIB"
    title="Entrada neta de investimento estranxeiro directo (% do PIB)"
/>

<p class="text-xs text-gray-500">Banco Mundial, con datos da balanza de pagamentos (FMI): entradas netas de investimento directo, que inclúen as operacións das ETVE e non coinciden con DataInvex. Un valor negativo é unha desinversión neta.</p>

## Empresas exportadoras e remesas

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

En {exportadoras_resumen[0]?.anio} exportaron bens {formatNumber(exportadoras_resumen[0]?.empresas, 0)} empresas, {formatNumber(exportadoras_resumen[0]?.por_100k, 0)} por cada 100.000 habitantes ({formatNumber(exportadoras_resumen[0]?.empresas_inicio, 0)} en {exportadoras_resumen[0]?.anio_inicio}). As {formatNumber(exportadoras_resumen[0]?.grandes, 0)} empresas de 250 empregados ou máis fixeron o {formatNumber(exportadoras_resumen[0]?.grandes_pct, 1)} % do exportado; as {formatNumber(exportadoras_resumen[0]?.micro, 0)} de menos de 10 empregados, o {formatNumber(exportadoras_resumen[0]?.micro_pct, 1)} %.

<Grid cols=2>
<LineChart
    data={exportadoras_es}
    x=anio
    y=empresas
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="empresas"
    title="Empresas que exportan bens en España"
/>
<BarChart
    data={exportadoras_comp}
    x=pais
    y=empresas_por_100k_hab
    swapXY=true
    yFmt='#,##0'
    title="Empresas exportadoras por 100.000 habitantes, {exportadoras_resumen[0]?.anio}"
/>
</Grid>

<BarChart
    data={exportadoras_tamano}
    x=tamano
    y=peso_export_pct
    sort=false
    yFmt='0"%"'
    title="Parte das exportacións de bens segundo o tamaño da empresa, {exportadoras_resumen[0]?.anio} (%)"
/>

As remesas son o diñeiro que os fogares mandan a familiares doutro país. En {remesas_resumen[0]?.anio} saíron de España {formatNumber(remesas_resumen[0]?.enviadas_meur / 1000, 1)} mil millóns de euros, {formatNumber(remesas_resumen[0]?.enviadas_hab, 0)} euros por habitante de {remesas_resumen[0]?.anio_base}, e entraron {formatNumber(remesas_resumen[0]?.recibidas_meur / 1000, 1)} mil millóns.

<LineChart
    data={remesas_es}
    x=anio
    y=eur_hab
    series=flujo
    xFmt='0'
    yFmt='0" €"'
    yAxisTitle="euros de {remesas_resumen[0]?.anio_base} por habitante"
    title="Remesas por habitante de España (euros de {remesas_resumen[0]?.anio_base})"
/>

<BarChart
    data={remesas_comp}
    x=pais
    y=enviadas_eur_hab_real
    swapXY=true
    yFmt='0" €"'
    title="Remesas enviadas por habitante, {remesas_resumen[0]?.anio} (euros, descontada a inflación)"
/>

<p class="text-xs text-gray-500">Remesas: transferencias persoais entre fogares (Eurostat bop_rem6, partida D752; España non publica a partida máis ampla de remesas persoais). A inmigración está en <a href="/gl/sociedad/inmigracion">Inmigración</a>.</p>

---

**Fontes e notas.** [Eurostat Comext, DS-045409](https://ec.europa.eu/eurostat/comext/newxtweb/) (comercio de bens por socio e por produto do Sistema Harmonizado, concepto comunitario; os capítulos nómeanse en castelán a partir da Nomenclatura Combinada; o ano en curso non se usa porque está incompleto). Eurostat, balanza de pagamentos: [bop_gdp6_q](https://ec.europa.eu/eurostat/databrowser/view/bop_gdp6_q/default/table) (saldos en % do PIB), [tipsii10](https://ec.europa.eu/eurostat/databrowser/view/tipsii10/default/table) (posición de investimento internacional neta), [bop_its6_det](https://ec.europa.eu/eurostat/databrowser/view/bop_its6_det/default/table) (servizos) e [bop_rem6](https://ec.europa.eu/eurostat/databrowser/view/bop_rem6/default/table) (remesas); [ext_tec01](https://ec.europa.eu/eurostat/databrowser/view/ext_tec01/default/table) (empresas exportadoras). [DataInvex](https://datainvex.comercio.es/), Secretaría de Estado de Comercio, Rexistro de Investimentos Exteriores: fluxos de investimento directo bruto e neto, operacións non ETVE (sen as sociedades de tenencia de valores estranxeiros, que só canalizan investimento de paso). [Banco Mundial, BX.KLT.DINV.WD.GD.ZS](https://data.worldbank.org/indicator/BX.KLT.DINV.WD.GD.ZS) (CC BY 4.0). Euros constantes co IPC do INE (España) e o IPCH de Eurostat (outros países); poboación do padrón do INE e de Eurostat. **Elaboración propia:** índice de concentración e produtos dependentes, método (en castelán) en [docs/elaboracion-propia/exterior.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/exterior.md).
