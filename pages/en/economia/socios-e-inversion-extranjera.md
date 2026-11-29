---
title: Who Spain trades with and who invests
description: "Spain's trading partners country by country, what it sells and buys, where its energy comes from, how much it depends on China or on a single supplier, services and tourism, balance of payments, foreign direct investment by country and region, exporting firms and remittances."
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

# 🤝 Who Spain trades with and who invests

Who Spain sells to and buys from, which products, where its energy comes from, how much it depends on a few countries and who invests in its companies. The weight of trade in GDP and the overall external balance are in [Foreign trade](/en/economia/comercio-exterior); tourism, in [Tourism](/en/economia/turismo). Figures in euros are **adjusted for inflation** (euros of {bienes_ult[0]?.anio_base}) and, when years are compared, **per inhabitant**.

<Grid cols=4>
    <KpiCard
        title="Goods exports"
        value={bienes_ult[0]?.exportaciones_eur_hab_real}
        formattedValue="{formatNumber(bienes_ult[0]?.exportaciones_eur_hab_real, 0)} € per inhabitant"
        period="{bienes_ult[0]?.anio} · {formatNumber(bienes_ult[0]?.exportaciones_meur / 1000, 0)} bn € in total"
        source="Eurostat Comext"
        sparklineData={bienes.map(d => ({...d, y: d.exportaciones_eur_hab_real}))}
    />
    <KpiCard
        title="Sales going to the EU"
        value={bienes_ult[0]?.export_ue_pct}
        formattedValue="{formatNumber(bienes_ult[0]?.export_ue_pct, 1)} %"
        period="of goods exports, {bienes_ult[0]?.anio}"
        source="Eurostat Comext"
        sparklineData={bienes.map(d => ({...d, y: d.export_ue_pct}))}
    />
    <KpiCard
        title="Net lending"
        value={balanza_ult[0]?.capacidad}
        formattedValue="{balanza_ult[0]?.capacidad >= 0 ? '+' : ''}{formatNumber(balanza_ult[0]?.capacidad, 1)} % of GDP"
        period="current and capital account, {balanza_ult[0]?.anio}"
        direction="positive-up"
        source="Eurostat"
        sparklineData={balanza_es.filter(d => d.capacidad_financiacion_pct_pib != null).map(d => ({...d, y: d.capacidad_financiacion_pct_pib}))}
    />
    <KpiCard
        title="Foreign direct investment"
        value={ied_resumen[0]?.recibida_hab}
        formattedValue="{formatNumber(ied_resumen[0]?.recibida_hab, 0)} € per inhabitant"
        period="gross investment received in {ied_resumen[0]?.anio} · {formatNumber(ied_resumen[0]?.recibida_meur / 1000, 1)} bn €"
        source="DataInvex"
        sparklineData={ied_recibida.map(d => ({...d, y: d.bruta_eur_hab_real}))}
    />
</Grid>

## Who does Spain sell to and buy from?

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

In {socios_resumen[0]?.anio} Spain sold goods to {socios_resumen[0]?.n_destinos} countries and territories. Its first customer is {socios_resumen[0]?.cliente1}, with {formatNumber(socios_resumen[0]?.cliente1_pct, 1)} % of exports, and its first supplier {socios_resumen[0]?.proveedor1}, with {formatNumber(socios_resumen[0]?.proveedor1_pct, 1)} % of imports. The largest bilateral deficit is with {socios_resumen[0]?.deficit1} ({formatNumber(socios_resumen[0]?.deficit1_meur / 1000, 1)} billion euros) and the largest surplus with {socios_resumen[0]?.superavit1} (+{formatNumber(socios_resumen[0]?.superavit1_meur / 1000, 1)} billion). Country names come from the data and are shown in Spanish.

<MapaMundo data={socios_mapa} vista="mundo" decimales={2} unidad="% of Spain's exports" sentido="neutro" title="Share of each country in Spain's goods exports, {socios_resumen[0]?.anio} (%)" height={460} />

<Grid cols=2>
<BarChart
    data={top_export}
    x=pais
    y=cuota_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Top customers: % of goods exports, {socios_resumen[0]?.anio}"
/>
<BarChart
    data={top_import}
    x=pais
    y=cuota_import_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Top suppliers: % of goods imports, {socios_resumen[0]?.anio}"
/>
</Grid>

<DataTable data={socios_ult} rows=15 search=true>
    <Column id=pais title="Country" />
    <Column id=exportaciones_meur title="Exports (€m)" fmt=num0 />
    <Column id=cuota_export_pct title="% of exports" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=importaciones_meur title="Imports (€m)" fmt=num0 />
    <Column id=cuota_import_pct title="% of imports" fmt=num1 />
    <Column id=saldo_meur title="Balance (€m)" fmt=num0 contentType=delta />
</DataTable>

<p class="text-xs text-gray-500">Millions of current euros of the year. The share is a percentage, so it does not depend on inflation or population.</p>

## How much does Spain depend on China, the United States, the United Kingdom and Morocco?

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

The European Union buys {formatNumber(bienes_ult[0]?.export_ue_pct, 1)} % of what Spain sells and supplies {formatNumber(bienes_ult[0]?.import_ue_pct, 1)} % of what it buys ({formatNumber(bienes_ult[0]?.export_ue_2000, 1)} % of exports in {bienes_ult[0]?.anio_inicio}). Outside the EU, the big change is China: in {bienes_ult[0]?.anio_inicio} it supplied {formatNumber(bienes_ult[0]?.import_china_2000, 1)} % of Spain's imports and in {bienes_ult[0]?.anio} {formatNumber(bienes_ult[0]?.import_china_pct, 1)} %, while it buys only {formatNumber(bienes_ult[0]?.export_china_pct, 1)} % of what Spain exports. The United States accounts for {formatNumber(bienes_ult[0]?.export_eeuu_pct, 1)} % of sales, the United Kingdom for {formatNumber(bienes_ult[0]?.export_reino_unido_pct, 1)} % and Morocco for {formatNumber(bienes_ult[0]?.export_marruecos_pct, 1)} %.

<Grid cols=2>
<LineChart
    data={pesos_socios}
    x=anio
    y=importaciones
    series=socio
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of imports"
    title="Share of Spain's goods imports (%)"
/>
<LineChart
    data={pesos_socios}
    x=anio
    y=exportaciones
    series=socio
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of exports"
    title="Share of Spain's goods exports (%)"
/>
</Grid>

<BarChart
    data={china}
    x=anio_txt
    y=saldo_meur_real
    fillColor="#dc2626"
    yFmt='#,##0'
    yAxisTitle="millions of {bienes_ult[0]?.anio_base} euros"
    title="Goods trade balance with China (millions of {bienes_ult[0]?.anio_base} euros, adjusted for inflation)"
/>

## What does it sell and what does it buy?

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

By tariff chapter, what Spain sells most is {cap_resumen[0]?.exp1} ({formatNumber(cap_resumen[0]?.exp1_pct, 1)} % of exports) and what it buys most, {cap_resumen[0]?.imp1} ({formatNumber(cap_resumen[0]?.imp1_pct, 1)} % of imports). Its largest surplus is in {cap_resumen[0]?.sup1} ({formatNumber(cap_resumen[0]?.sup1_meur / 1000, 1)} billion) and its largest deficit in {cap_resumen[0]?.def1} ({formatNumber(cap_resumen[0]?.def1_meur / 1000, 1)} billion). Without energy, the goods balance in {bienes_ult[0]?.anio} was {formatNumber(bienes_ult[0]?.saldo_no_energetico_meur_real / 1000, 1)} billion euros; the energy bill took away {formatNumber(-bienes_ult[0]?.saldo_energetico_meur_real / 1000, 1)} billion. Chapter names come from the data and are shown in Spanish.

<Grid cols=2>
<BarChart
    data={cap_export}
    x=capitulo_nombre
    y=cuota_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="What it sells most: % of goods exports"
/>
<BarChart
    data={cap_import}
    x=capitulo_nombre
    y=cuota_import_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="What it buys most: % of goods imports"
/>
</Grid>

<BarChart
    data={saldo_energia}
    x=anio_txt
    y=saldo
    series=tipo
    colorPalette={['#f97316', '#2563eb']}
    yFmt='#,##0'
    yAxisTitle="millions of {bienes_ult[0]?.anio_base} euros"
    title="Goods balance: energy versus the rest (millions of {bienes_ult[0]?.anio_base} euros, adjusted for inflation)"
/>

<BarChart
    data={secciones}
    x=anio_txt
    y=exportaciones
    series=seccion
    type=stacked100
    title="What Spain exports: share of each broad sector in goods exports"
/>

<DataTable data={capitulos_ult} rows=15 search=true>
    <Column id=capitulo title="Ch." />
    <Column id=capitulo_nombre title="Chapter" />
    <Column id=exportaciones_meur title="Exports (€m)" fmt=num0 />
    <Column id=importaciones_meur title="Imports (€m)" fmt=num0 />
    <Column id=saldo_meur title="Balance (€m)" fmt=num0 contentType=delta />
    <Column id=export_fuera_ue_pct title="% sold outside the EU" fmt=num1 />
</DataTable>

### Where does the energy come from?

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

Energy is {formatNumber(bienes_ult[0]?.import_energia_pct, 1)} % of everything Spain imports. In {energia_resumen[0]?.anio} the first supplier of crude oil was {energia_resumen[0]?.crudo1} ({formatNumber(energia_resumen[0]?.crudo1_pct, 1)} %) and of gas, {energia_resumen[0]?.gas1} ({formatNumber(energia_resumen[0]?.gas1_pct, 1)} %). Gas by pipeline and by ship, month by month, is in [Oil and gas pipelines](/en/movilidad/oleoductos).

<Grid cols=2>
<BarChart
    data={energia_ult}
    x=pais
    y=cuota_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Origin of imported energy (oil, gas, electricity), {energia_resumen[0]?.anio} (%)"
/>
<LineChart
    data={gas_series}
    x=anio
    y=cuota_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of gas imports"
    title="Origin of imported gas: share of the top six suppliers (%)"
/>
</Grid>

## Does Spain depend on a few customers or a few products?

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

**SpainFacts calculation.** The Herfindahl-Hirschman index measures whether sales are spread across many customers and products or concentrated in a few. It is easier to read as an «equivalent number»: how many customers (or products) of equal size would give the same concentration. In {conc_es[0]?.anio} Spain's goods exports were spread as if there were {formatNumber(conc_es[0]?.eq_socios, 1)} equal customer countries and {formatNumber(conc_es[0]?.eq_productos, 0)} equal products (4-digit tariff headings). The higher the number, the more diversified sales are and the less exposed to what happens in a single country or market.

<Grid cols=2>
<LineChart
    data={conc_socios}
    x=anio
    y=numero_equivalente
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="equivalent number of destinations"
    title="Diversification by destination: equivalent number of customer countries"
/>
<LineChart
    data={conc_productos}
    x=anio
    y=numero_equivalente
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="equivalent number of products"
    title="Diversification by product: equivalent number of HS4 headings"
/>
</Grid>

<DataTable data={conc_ult} rows=all>
    <Column id=pais title="Country" />
    <Column id=eq_socios title="Equivalent destinations" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=principal_socio title="First customer" />
    <Column id=principal_socio_pct title="% of first customer" fmt=num1 />
    <Column id=eq_productos title="Equivalent products" fmt=num0 />
    <Column id=ihh_socios title="HHI destinations" fmt=num0 />
    <Column id=ihh_productos title="HHI products" fmt=num0 />
</DataTable>

### Products that come almost only from one non-EU country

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

**SpainFacts calculation.** In {dep_resumen[0]?.anio} there were {dep_resumen[0]?.productos} products (6-digit tariff subheadings, with at least 1 million euros imported) in which more than half of what Spain buys came from a single non-EU country. They add up to {formatNumber(dep_resumen[0]?.meur / 1000, 1)} billion euros bought from that supplier. China is the dominant supplier in {dep_resumen[0]?.productos_china} of them ({formatNumber(dep_resumen[0]?.meur_china / 1000, 1)} billion). In {dep_resumen[0]?.persistentes} products the same country already exceeded 50 % the previous year.

<BarChart
    data={dep_paises}
    x=pais
    y=productos
    swapXY=true
    sort=false
    yFmt='0'
    title="Products in which one non-EU country sells more than half of what Spain imports, {dep_resumen[0]?.anio}"
/>

<DataTable data={dep_tabla} rows=15 search=true>
    <Column id=producto title="Code" />
    <Column id=capitulo_nombre title="Chapter" />
    <Column id=producto_en title="Product (Eurostat description)" />
    <Column id=pais title="Supplier" />
    <Column id=cuota_pct title="% of imports" fmt=num1 contentType=bar barColor="#fed7aa" />
    <Column id=importaciones_pais_meur title="Bought from that country (€m)" fmt=num1 />
    <Column id=persistente title="Also the previous year" />
</DataTable>

<p class="text-xs text-gray-500">Comext assigns each import from within the EU to the country of consignment, not of origin: a Chinese product arriving from a Dutch port counts as an import from the Netherlands. That is why this list falls short. A product coming from a single country does not mean it cannot be bought elsewhere. «Sí»/«No» in the last column mean yes/no. Full method (in Spanish) in <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/exterior.md">docs/elaboracion-propia/exterior.md</a>.</p>

## Services: tourism and everything else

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

Spain sells many services abroad: in {serv_resumen[0]?.anio}, {formatNumber(serv_resumen[0]?.total_meur / 1000, 0)} billion euros. Tourism (what foreign visitors spend here) is the best known item, but {formatNumber(serv_resumen[0]?.no_tur_pct, 1)} % are now non-tourism services: consulting, engineering, IT, transport, finance... ({formatNumber(serv_resumen[0]?.no_tur_pct_inicio, 1)} % in {serv_resumen[0]?.anio_inicio}). Per inhabitant, non-tourism services amount to {formatNumber(serv_resumen[0]?.no_tur_hab, 0)} euros of {serv_resumen[0]?.anio_base}.

<Grid cols=2>
<LineChart
    data={serv_es}
    x=anio
    y=exportaciones_meur_real
    series=partida_nombre
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="millions of {serv_resumen[0]?.anio_base} euros"
    title="Spain's services exports: tourism and the rest (millions of {serv_resumen[0]?.anio_base} euros)"
/>
<BarChart
    data={serv_tipos}
    x=partida_nombre
    y=peso_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Which services Spain sells, {serv_resumen[0]?.anio} (% of services exports)"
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
    title="Services exports per inhabitant, {serv_resumen[0]?.anio}: tourism and the rest (euros, adjusted for inflation)"
/>

## Balance of payments: does Spain lend to or borrow from the rest of the world?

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

The current account adds up what Spain receives from and pays to the rest of the world for goods, services, income and transfers; with the capital account (mostly European funds), it shows whether the economy lends or borrows. The deficit bottomed out in {balanza_ult[0]?.cc_min_anio}, at {formatNumber(balanza_ult[0]?.cc_min, 1)} % of GDP; since {balanza_ult[0]?.primer_superavit} the current account has been in surplus. The deficit years left a net debt with the rest of the world: the net international investment position (what residents hold abroad minus what foreigners hold in Spain) reached {formatNumber(balanza_ult[0]?.piin_min, 1)} % of GDP in {balanza_ult[0]?.piin_min_anio} and stood at {formatNumber(balanza_ult[0]?.piin, 1)} % in {balanza_ult[0]?.anio_piin}.

<BarChart
    data={balanza_es}
    x=anio_txt
    y=cuenta_corriente_pct_pib
    series=signo
    colorPalette={['#dc2626', '#16a34a']}
    yFmt='0.0"%"'
    yAxisTitle="% of GDP"
    title="Spain's current account balance (% of GDP)"
/>

<LineChart
    data={balanza_comp}
    x=anio
    y=posicion_inversion_neta_pct_pib
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% of GDP"
    title="Net international investment position (% of GDP; negative = debtor)"
/>

<DataTable data={balanza_tabla} rows=all>
    <Column id=pais title="Country" />
    <Column id=cuenta_corriente title="Current account (% GDP)" fmt=num1 contentType=delta />
    <Column id=capacidad title="Net lending (% GDP)" fmt=num1 contentType=delta />
    <Column id=piin title="Net investment position (% GDP)" fmt=num1 contentType=delta />
</DataTable>

<p class="text-xs text-gray-500">Latest year with data for each country. Government debt is in <a href="/en/cuentas-publicas/deuda">Public debt</a>.</p>

## Who invests in Spain and where does Spain invest?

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

Foreign direct investment is investment that buys or creates companies with a lasting interest (at least 10 % of the capital). In {ied_resumen[0]?.anio}, {formatNumber(ied_resumen[0]?.recibida_meur / 1000, 1)} billion euros of gross investment entered Spain, {formatNumber(ied_resumen[0]?.recibida_hab, 0)} euros per inhabitant (the average of the last ten years is {formatNumber(ied_resumen[0]?.recibida_media10, 0)}), and Spanish companies invested {formatNumber(ied_resumen[0]?.emitida_meur / 1000, 1)} billion abroad. Net of divestments, the investment received was {formatNumber(ied_resumen[0]?.recibida_neta_meur / 1000, 1)} billion.

<BarChart
    data={ied}
    x=anio_txt
    y=bruta_eur_hab_real
    series=sentido_nombre
    type=grouped
    colorPalette={['#2563eb', '#16a34a']}
    yFmt='#,##0" €"'
    yAxisTitle="{ied_resumen[0]?.anio_base} euros per inhabitant"
    title="Gross direct investment per inhabitant ({ied_resumen[0]?.anio_base} euros, adjusted for inflation)"
/>

<Grid cols=2>
<BarChart
    data={ied_inversores}
    x=pais
    y=cuota
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Who invests in Spain: % of gross investment, {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}"
/>
<BarChart
    data={ied_destinos}
    x=pais
    y=cuota
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#16a34a"
    title="Where Spain invests: % of gross investment, {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}"
/>
</Grid>

The investor's country is that of the ultimate owner (not the intermediate company, often in the Netherlands or Luxembourg, through which the money passes). Spanish capital that returns to Spain through foreign companies, which DataInvex records with «España» as ultimate investor, is removed, and percentages are calculated on the rest. The destination of Spanish investment is the immediate country.

### By autonomous community

Average gross foreign investment per inhabitant in {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}, in {ied_resumen[0]?.anio_base} euros. The region is that of the **registered office** of the company receiving the investment: Madrid collects that of many companies that operate throughout Spain.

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
    attribution="Tiles © Esri · Boundaries © Instituto Geográfico Nacional · Data: DataInvex"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'media_eur_hab', title: 'Annual average per inhabitant (€)', fmt: 'num0'},
        {id: 'cuota_media', title: '% of total', fmt: 'num1'}
    ]}
/>

<DataTable data={ied_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=ccaa title="Region" />
    <Column id=media_eur_hab title="Annual average per inhabitant (€)" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=cuota_media title="% of total" fmt=num1 />
    <Column id=total_meur title="Total for the period (€m)" fmt=num0 />
</DataTable>

### Compared with other countries

<LineChart
    data={ied_comp}
    x=anio
    y=ied_entrada_pct_pib
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% of GDP"
    title="Net inflow of foreign direct investment (% of GDP)"
/>

<p class="text-xs text-gray-500">World Bank, with balance of payments data (IMF): net inflows of direct investment, which include holding companies (ETVE) and do not match DataInvex. A negative value is a net divestment.</p>

## Exporting firms and remittances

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

In {exportadoras_resumen[0]?.anio}, {formatNumber(exportadoras_resumen[0]?.empresas, 0)} firms exported goods, {formatNumber(exportadoras_resumen[0]?.por_100k, 0)} per 100,000 inhabitants ({formatNumber(exportadoras_resumen[0]?.empresas_inicio, 0)} in {exportadoras_resumen[0]?.anio_inicio}). The {formatNumber(exportadoras_resumen[0]?.grandes, 0)} firms with 250 or more employees made {formatNumber(exportadoras_resumen[0]?.grandes_pct, 1)} % of exports; the {formatNumber(exportadoras_resumen[0]?.micro, 0)} with fewer than 10 employees, {formatNumber(exportadoras_resumen[0]?.micro_pct, 1)} %.

<Grid cols=2>
<LineChart
    data={exportadoras_es}
    x=anio
    y=empresas
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="firms"
    title="Firms exporting goods in Spain"
/>
<BarChart
    data={exportadoras_comp}
    x=pais
    y=empresas_por_100k_hab
    swapXY=true
    yFmt='#,##0'
    title="Exporting firms per 100,000 inhabitants, {exportadoras_resumen[0]?.anio}"
/>
</Grid>

<BarChart
    data={exportadoras_tamano}
    x=tamano
    y=peso_export_pct
    sort=false
    yFmt='0"%"'
    title="Share of goods exports by firm size, {exportadoras_resumen[0]?.anio} (%)"
/>

Remittances are the money households send to relatives in another country. In {remesas_resumen[0]?.anio}, {formatNumber(remesas_resumen[0]?.enviadas_meur / 1000, 1)} billion euros left Spain, {formatNumber(remesas_resumen[0]?.enviadas_hab, 0)} euros of {remesas_resumen[0]?.anio_base} per inhabitant, and {formatNumber(remesas_resumen[0]?.recibidas_meur / 1000, 1)} billion came in.

<LineChart
    data={remesas_es}
    x=anio
    y=eur_hab
    series=flujo
    xFmt='0'
    yFmt='0" €"'
    yAxisTitle="{remesas_resumen[0]?.anio_base} euros per inhabitant"
    title="Remittances per inhabitant of Spain ({remesas_resumen[0]?.anio_base} euros)"
/>

<BarChart
    data={remesas_comp}
    x=pais
    y=enviadas_eur_hab_real
    swapXY=true
    yFmt='0" €"'
    title="Remittances sent per inhabitant, {remesas_resumen[0]?.anio} (euros, adjusted for inflation)"
/>

<p class="text-xs text-gray-500">Remittances: personal transfers between households (Eurostat bop_rem6, item D752; Spain does not publish the broader personal remittances item). Immigration is in <a href="/en/sociedad/inmigracion">Immigration</a>.</p>

---

**Sources and notes.** [Eurostat Comext, DS-045409](https://ec.europa.eu/eurostat/comext/newxtweb/) (trade in goods by partner and by Harmonised System product, Community concept; chapters are named in Spanish from the Combined Nomenclature; the current year is not used because it is incomplete). Eurostat, balance of payments: [bop_gdp6_q](https://ec.europa.eu/eurostat/databrowser/view/bop_gdp6_q/default/table) (balances in % of GDP), [tipsii10](https://ec.europa.eu/eurostat/databrowser/view/tipsii10/default/table) (net international investment position), [bop_its6_det](https://ec.europa.eu/eurostat/databrowser/view/bop_its6_det/default/table) (services) and [bop_rem6](https://ec.europa.eu/eurostat/databrowser/view/bop_rem6/default/table) (remittances); [ext_tec01](https://ec.europa.eu/eurostat/databrowser/view/ext_tec01/default/table) (exporting firms). [DataInvex](https://datainvex.comercio.es/), Secretaría de Estado de Comercio (Spanish trade ministry), Foreign Investment Register: gross and net direct investment flows, non-ETVE operations (excluding foreign-securities holding companies, which only channel investment in transit). [World Bank, BX.KLT.DINV.WD.GD.ZS](https://data.worldbank.org/indicator/BX.KLT.DINV.WD.GD.ZS) (CC BY 4.0). Constant euros with the INE CPI (Spain) and Eurostat HICP (other countries); population from the INE municipal register and Eurostat. **SpainFacts calculation:** concentration index and dependent products, method (in Spanish) in [docs/elaboracion-propia/exterior.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/exterior.md).
