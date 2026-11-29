---
title: Con quién comercia España y quién invierte
description: "Socios comerciales de España país a país, qué vende y qué compra, de dónde viene la energía, cuánto depende de China o de un solo proveedor, servicios y turismo, balanza de pagos, inversión extranjera directa por país y comunidad, empresas exportadoras y remesas."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# 🤝 Con quién comercia España y quién invierte

A quién vende España y a quién compra, qué productos, de dónde viene la energía, cuánto depende de unos pocos países y quién invierte en sus empresas. El peso del comercio sobre el PIB y el saldo exterior total están en [Comercio exterior](/economia/comercio-exterior); el turismo, en [Turismo](/economia/turismo). Las cifras en euros van **descontada la inflación** (euros de {bienes_ult[0]?.anio_base}) y, cuando se comparan años, **por habitante**.

<Grid cols=4>
    <KpiCard
        title="Exportaciones de bienes"
        value={bienes_ult[0]?.exportaciones_eur_hab_real}
        formattedValue="{formatNumber(bienes_ult[0]?.exportaciones_eur_hab_real, 0)} € por habitante"
        period="{bienes_ult[0]?.anio} · {formatNumber(bienes_ult[0]?.exportaciones_meur / 1000, 0)} mil M€ en total"
        source="Eurostat Comext"
        sparklineData={bienes.map(d => ({...d, y: d.exportaciones_eur_hab_real}))}
    />
    <KpiCard
        title="Ventas que van a la UE"
        value={bienes_ult[0]?.export_ue_pct}
        formattedValue="{formatNumber(bienes_ult[0]?.export_ue_pct, 1)} %"
        period="de las exportaciones de bienes, {bienes_ult[0]?.anio}"
        source="Eurostat Comext"
        sparklineData={bienes.map(d => ({...d, y: d.export_ue_pct}))}
    />
    <KpiCard
        title="Capacidad de financiación"
        value={balanza_ult[0]?.capacidad}
        formattedValue="{balanza_ult[0]?.capacidad >= 0 ? '+' : ''}{formatNumber(balanza_ult[0]?.capacidad, 1)} % del PIB"
        period="cuenta corriente y de capital, {balanza_ult[0]?.anio}"
        direction="positive-up"
        source="Eurostat"
        sparklineData={balanza_es.filter(d => d.capacidad_financiacion_pct_pib != null).map(d => ({...d, y: d.capacidad_financiacion_pct_pib}))}
    />
    <KpiCard
        title="Inversión extranjera directa"
        value={ied_resumen[0]?.recibida_hab}
        formattedValue="{formatNumber(ied_resumen[0]?.recibida_hab, 0)} € por habitante"
        period="inversión bruta recibida en {ied_resumen[0]?.anio} · {formatNumber(ied_resumen[0]?.recibida_meur / 1000, 1)} mil M€"
        source="DataInvex"
        sparklineData={ied_recibida.map(d => ({...d, y: d.bruta_eur_hab_real}))}
    />
</Grid>

## ¿A quién vende y a quién compra España?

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

En {socios_resumen[0]?.anio} España vendió bienes a {socios_resumen[0]?.n_destinos} países y territorios. El primer cliente es {socios_resumen[0]?.cliente1}, con el {formatNumber(socios_resumen[0]?.cliente1_pct, 1)} % de las exportaciones, y el primer proveedor {socios_resumen[0]?.proveedor1}, con el {formatNumber(socios_resumen[0]?.proveedor1_pct, 1)} % de las importaciones. El mayor déficit bilateral es con {socios_resumen[0]?.deficit1} ({formatNumber(socios_resumen[0]?.deficit1_meur / 1000, 1)} mil millones de euros) y el mayor superávit con {socios_resumen[0]?.superavit1} (+{formatNumber(socios_resumen[0]?.superavit1_meur / 1000, 1)} mil millones).

<MapaMundo data={socios_mapa} vista="mundo" decimales={2} unidad="% de las exportaciones de España" sentido="neutro" title="Peso de cada país en las exportaciones de bienes de España, {socios_resumen[0]?.anio} (%)" height={460} />

<Grid cols=2>
<BarChart
    data={top_export}
    x=pais
    y=cuota_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Primeros clientes: % de las exportaciones de bienes, {socios_resumen[0]?.anio}"
/>
<BarChart
    data={top_import}
    x=pais
    y=cuota_import_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Primeros proveedores: % de las importaciones de bienes, {socios_resumen[0]?.anio}"
/>
</Grid>

<DataTable data={socios_ult} rows=15 search=true>
    <Column id=pais title="País" />
    <Column id=exportaciones_meur title="Exportaciones (M€)" fmt=num0 />
    <Column id=cuota_export_pct title="% de las exportaciones" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=importaciones_meur title="Importaciones (M€)" fmt=num0 />
    <Column id=cuota_import_pct title="% de las importaciones" fmt=num1 />
    <Column id=saldo_meur title="Saldo (M€)" fmt=num0 contentType=delta />
</DataTable>

<p class="text-xs text-gray-500">Millones de euros corrientes del año. La cuota es un porcentaje, así que no depende de la inflación ni de la población.</p>

## ¿Cuánto depende España de China, Estados Unidos, el Reino Unido y Marruecos?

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

La Unión Europea compra el {formatNumber(bienes_ult[0]?.export_ue_pct, 1)} % de lo que vende España y le vende el {formatNumber(bienes_ult[0]?.import_ue_pct, 1)} % de lo que compra ({formatNumber(bienes_ult[0]?.export_ue_2000, 1)} % de las exportaciones en {bienes_ult[0]?.anio_inicio}). Fuera de la UE, el gran cambio es China: en {bienes_ult[0]?.anio_inicio} vendía a España el {formatNumber(bienes_ult[0]?.import_china_2000, 1)} % de sus importaciones y en {bienes_ult[0]?.anio} el {formatNumber(bienes_ult[0]?.import_china_pct, 1)} %, mientras solo compra el {formatNumber(bienes_ult[0]?.export_china_pct, 1)} % de lo que España exporta. Estados Unidos pesa el {formatNumber(bienes_ult[0]?.export_eeuu_pct, 1)} % en las ventas, el Reino Unido el {formatNumber(bienes_ult[0]?.export_reino_unido_pct, 1)} % y Marruecos el {formatNumber(bienes_ult[0]?.export_marruecos_pct, 1)} %.

<Grid cols=2>
<LineChart
    data={pesos_socios}
    x=anio
    y=importaciones
    series=socio
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de las importaciones"
    title="Peso en las importaciones de bienes de España (%)"
/>
<LineChart
    data={pesos_socios}
    x=anio
    y=exportaciones
    series=socio
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de las exportaciones"
    title="Peso en las exportaciones de bienes de España (%)"
/>
</Grid>

<BarChart
    data={china}
    x=anio_txt
    y=saldo_meur_real
    fillColor="#dc2626"
    yFmt='#,##0'
    yAxisTitle="millones de euros de {bienes_ult[0]?.anio_base}"
    title="Saldo comercial de bienes con China (millones de euros de {bienes_ult[0]?.anio_base}, descontada la inflación)"
/>

## ¿Qué vende y qué compra?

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

Por capítulos del arancel, lo que más vende España son {cap_resumen[0]?.exp1} ({formatNumber(cap_resumen[0]?.exp1_pct, 1)} % de las exportaciones) y lo que más compra, {cap_resumen[0]?.imp1} ({formatNumber(cap_resumen[0]?.imp1_pct, 1)} % de las importaciones). Donde más gana es en {cap_resumen[0]?.sup1} (superávit de {formatNumber(cap_resumen[0]?.sup1_meur / 1000, 1)} mil millones) y donde más pierde, en {cap_resumen[0]?.def1} ({formatNumber(cap_resumen[0]?.def1_meur / 1000, 1)} mil millones). Sin la energía, el saldo de bienes de {bienes_ult[0]?.anio} fue de {formatNumber(bienes_ult[0]?.saldo_no_energetico_meur_real / 1000, 1)} mil millones de euros; la factura energética restó {formatNumber(-bienes_ult[0]?.saldo_energetico_meur_real / 1000, 1)} mil millones.

<Grid cols=2>
<BarChart
    data={cap_export}
    x=capitulo_nombre
    y=cuota_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Lo que más vende: % de las exportaciones de bienes"
/>
<BarChart
    data={cap_import}
    x=capitulo_nombre
    y=cuota_import_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Lo que más compra: % de las importaciones de bienes"
/>
</Grid>

<BarChart
    data={saldo_energia}
    x=anio_txt
    y=saldo
    series=tipo
    colorPalette={['#f97316', '#2563eb']}
    yFmt='#,##0'
    yAxisTitle="millones de euros de {bienes_ult[0]?.anio_base}"
    title="Saldo de bienes: energía frente al resto (millones de euros de {bienes_ult[0]?.anio_base}, descontada la inflación)"
/>

<BarChart
    data={secciones}
    x=anio_txt
    y=exportaciones
    series=seccion
    type=stacked100
    title="Qué exporta España: peso de cada gran sector en las exportaciones de bienes"
/>

<DataTable data={capitulos_ult} rows=15 search=true>
    <Column id=capitulo title="Cap." />
    <Column id=capitulo_nombre title="Capítulo" />
    <Column id=exportaciones_meur title="Exportaciones (M€)" fmt=num0 />
    <Column id=importaciones_meur title="Importaciones (M€)" fmt=num0 />
    <Column id=saldo_meur title="Saldo (M€)" fmt=num0 contentType=delta />
    <Column id=export_fuera_ue_pct title="% vendido fuera de la UE" fmt=num1 />
</DataTable>

### ¿De dónde viene la energía?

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

La energía es el {formatNumber(bienes_ult[0]?.import_energia_pct, 1)} % de todo lo que importa España. En {energia_resumen[0]?.anio} el primer proveedor de petróleo crudo fue {energia_resumen[0]?.crudo1} ({formatNumber(energia_resumen[0]?.crudo1_pct, 1)} %) y el de gas, {energia_resumen[0]?.gas1} ({formatNumber(energia_resumen[0]?.gas1_pct, 1)} %). El gas por gasoducto y por barco, mes a mes, está en [Oleoductos y gasoductos](/movilidad/oleoductos).

<Grid cols=2>
<BarChart
    data={energia_ult}
    x=pais
    y=cuota_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Origen de la energía importada (petróleo, gas, electricidad), {energia_resumen[0]?.anio} (%)"
/>
<LineChart
    data={gas_series}
    x=anio
    y=cuota_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de las importaciones de gas"
    title="Origen del gas importado: peso de los seis primeros proveedores (%)"
/>
</Grid>

## ¿Depende España de pocos clientes o de pocos productos?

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

**Elaboración propia.** El índice de Herfindahl-Hirschman mide si las ventas se reparten entre muchos clientes y productos o se juntan en pocos. Se lee mejor como «número equivalente»: cuántos clientes (o productos) del mismo tamaño darían la misma concentración. En {conc_es[0]?.anio} las exportaciones de bienes de España se repartían como si hubiera {formatNumber(conc_es[0]?.eq_socios, 1)} países clientes iguales y {formatNumber(conc_es[0]?.eq_productos, 0)} productos iguales (partidas del arancel de 4 cifras). Cuanto más alto el número, más diversificadas están las ventas y menos expuestas a lo que pase en un solo país o mercado.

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
    yAxisTitle="número equivalente de productos"
    title="Diversificación por producto: número equivalente de partidas HS4"
/>
</Grid>

<DataTable data={conc_ult} rows=all>
    <Column id=pais title="País" />
    <Column id=eq_socios title="Destinos equivalentes" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=principal_socio title="Primer cliente" />
    <Column id=principal_socio_pct title="% del primer cliente" fmt=num1 />
    <Column id=eq_productos title="Productos equivalentes" fmt=num0 />
    <Column id=ihh_socios title="IHH destinos" fmt=num0 />
    <Column id=ihh_productos title="IHH productos" fmt=num0 />
</DataTable>

### Productos que vienen casi solo de un país de fuera de la UE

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

**Elaboración propia.** En {dep_resumen[0]?.anio} hubo {dep_resumen[0]?.productos} productos (subpartidas del arancel de 6 cifras, con al menos 1 millón de euros importado) en los que más de la mitad de lo que compra España vino de un solo país de fuera de la UE. Suman {formatNumber(dep_resumen[0]?.meur / 1000, 1)} mil millones de euros comprados a ese proveedor. China es el proveedor dominante en {dep_resumen[0]?.productos_china} de ellos ({formatNumber(dep_resumen[0]?.meur_china / 1000, 1)} mil millones). En {dep_resumen[0]?.persistentes} productos el mismo país ya superaba el 50 % el año anterior.

<BarChart
    data={dep_paises}
    x=pais
    y=productos
    swapXY=true
    sort=false
    yFmt='0'
    title="Productos en los que un país de fuera de la UE vende más de la mitad de lo que importa España, {dep_resumen[0]?.anio}"
/>

<DataTable data={dep_tabla} rows=15 search=true>
    <Column id=producto title="Código" />
    <Column id=capitulo_nombre title="Capítulo" />
    <Column id=producto_en title="Producto (descripción de Eurostat, en inglés)" />
    <Column id=pais title="Proveedor" />
    <Column id=cuota_pct title="% de la importación" fmt=num1 contentType=bar barColor="#fed7aa" />
    <Column id=importaciones_pais_meur title="Comprado a ese país (M€)" fmt=num1 />
    <Column id=persistente title="También el año anterior" />
</DataTable>

<p class="text-xs text-gray-500">Comext asigna a cada importación de dentro de la UE el país de procedencia, no el de origen: un producto chino que llega desde un puerto de los Países Bajos cuenta como importación de los Países Bajos. Por eso esta lista se queda corta. Que un producto venga de un solo país no quiere decir que no se pueda comprar a otro. Método completo en <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/exterior.md">docs/elaboracion-propia/exterior.md</a>.</p>

## Servicios: el turismo y todo lo demás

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

España vende al extranjero muchos servicios: en {serv_resumen[0]?.anio}, {formatNumber(serv_resumen[0]?.total_meur / 1000, 0)} mil millones de euros. El turismo (lo que gastan aquí los visitantes extranjeros) es la partida más conocida, pero el {formatNumber(serv_resumen[0]?.no_tur_pct, 1)} % ya son servicios no turísticos: consultoría, ingeniería, informática, transporte, finanzas... ({formatNumber(serv_resumen[0]?.no_tur_pct_inicio, 1)} % en {serv_resumen[0]?.anio_inicio}). Por habitante, los servicios no turísticos suponen {formatNumber(serv_resumen[0]?.no_tur_hab, 0)} euros de {serv_resumen[0]?.anio_base}.

<Grid cols=2>
<LineChart
    data={serv_es}
    x=anio
    y=exportaciones_meur_real
    series=partida_nombre
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="millones de euros de {serv_resumen[0]?.anio_base}"
    title="Exportaciones de servicios de España: turismo y resto (millones de euros de {serv_resumen[0]?.anio_base})"
/>
<BarChart
    data={serv_tipos}
    x=partida_nombre
    y=peso_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Qué servicios vende España, {serv_resumen[0]?.anio} (% de las exportaciones de servicios)"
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
    title="Exportaciones de servicios por habitante, {serv_resumen[0]?.anio}: turismo y resto (euros, descontada la inflación)"
/>

## Balanza de pagos: ¿presta o pide prestado España al resto del mundo?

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

La cuenta corriente suma lo que España cobra y paga al resto del mundo por bienes, servicios, rentas y transferencias; con la cuenta de capital (sobre todo fondos europeos), dice si la economía presta o pide prestado. El déficit tocó fondo en {balanza_ult[0]?.cc_min_anio}, con un {formatNumber(balanza_ult[0]?.cc_min, 1)} % del PIB; desde {balanza_ult[0]?.primer_superavit} la cuenta corriente tiene superávit. Los años de déficit dejaron una deuda neta con el exterior: la posición de inversión internacional neta (lo que los residentes tienen fuera menos lo que los extranjeros tienen en España) llegó al {formatNumber(balanza_ult[0]?.piin_min, 1)} % del PIB en {balanza_ult[0]?.piin_min_anio} y era del {formatNumber(balanza_ult[0]?.piin, 1)} % en {balanza_ult[0]?.anio_piin}.

<BarChart
    data={balanza_es}
    x=anio_txt
    y=cuenta_corriente_pct_pib
    series=signo
    colorPalette={['#dc2626', '#16a34a']}
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    title="Saldo de la cuenta corriente de España (% del PIB)"
/>

<LineChart
    data={balanza_comp}
    x=anio
    y=posicion_inversion_neta_pct_pib
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    title="Posición de inversión internacional neta (% del PIB; negativa = deudora)"
/>

<DataTable data={balanza_tabla} rows=all>
    <Column id=pais title="País" />
    <Column id=cuenta_corriente title="Cuenta corriente (% PIB)" fmt=num1 contentType=delta />
    <Column id=capacidad title="Capacidad de financiación (% PIB)" fmt=num1 contentType=delta />
    <Column id=piin title="Posición inversora neta (% PIB)" fmt=num1 contentType=delta />
</DataTable>

<p class="text-xs text-gray-500">Último año con dato de cada país. La deuda de las administraciones públicas está en <a href="/cuentas-publicas/deuda">Deuda pública</a>.</p>

## ¿Quién invierte en España y dónde invierte España?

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

La inversión extranjera directa es la que compra o crea empresas con intención de durar (al menos el 10 % del capital). En {ied_resumen[0]?.anio} entraron en España {formatNumber(ied_resumen[0]?.recibida_meur / 1000, 1)} mil millones de euros de inversión bruta, {formatNumber(ied_resumen[0]?.recibida_hab, 0)} euros por habitante (la media de los diez últimos años es de {formatNumber(ied_resumen[0]?.recibida_media10, 0)}), y las empresas españolas invirtieron fuera {formatNumber(ied_resumen[0]?.emitida_meur / 1000, 1)} mil millones. Descontadas las desinversiones, la inversión neta recibida fue de {formatNumber(ied_resumen[0]?.recibida_neta_meur / 1000, 1)} mil millones.

<BarChart
    data={ied}
    x=anio_txt
    y=bruta_eur_hab_real
    series=sentido_nombre
    type=grouped
    colorPalette={['#2563eb', '#16a34a']}
    yFmt='#,##0" €"'
    yAxisTitle="euros de {ied_resumen[0]?.anio_base} por habitante"
    title="Inversión directa bruta por habitante (euros de {ied_resumen[0]?.anio_base}, descontada la inflación)"
/>

<Grid cols=2>
<BarChart
    data={ied_inversores}
    x=pais
    y=cuota
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Quién invierte en España: % de la inversión bruta, {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}"
/>
<BarChart
    data={ied_destinos}
    x=pais
    y=cuota
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#16a34a"
    title="Dónde invierte España: % de la inversión bruta, {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}"
/>
</Grid>

El país del inversor es el del dueño último (no la sociedad intermedia, a menudo en los Países Bajos o Luxemburgo, por la que pasa el dinero). Se quita el capital español que vuelve a España a través de sociedades extranjeras, que DataInvex cuenta con «España» como inversor último, y los porcentajes se calculan sobre el resto. El destino de la inversión española es el país inmediato.

### Por comunidad autónoma

Inversión extranjera bruta media por habitante en {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}, en euros de {ied_resumen[0]?.anio_base}. La comunidad es la de la **sede social** de la empresa que recibe la inversión: Madrid recoge la de muchas empresas que trabajan en toda España.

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
        {id: 'cuota_media', title: '% del total', fmt: 'num1'}
    ]}
/>

<DataTable data={ied_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=ccaa title="Comunidad" />
    <Column id=media_eur_hab title="Media anual por habitante (€)" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=cuota_media title="% del total" fmt=num1 />
    <Column id=total_meur title="Total del periodo (M€)" fmt=num0 />
</DataTable>

### Frente a otros países

<LineChart
    data={ied_comp}
    x=anio
    y=ied_entrada_pct_pib
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    title="Entrada neta de inversión extranjera directa (% del PIB)"
/>

<p class="text-xs text-gray-500">Banco Mundial, con datos de la balanza de pagos (FMI): entradas netas de inversión directa, que incluyen las operaciones de las ETVE y no coinciden con DataInvex. Un valor negativo es una desinversión neta.</p>

## Empresas exportadoras y remesas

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

En {exportadoras_resumen[0]?.anio} exportaron bienes {formatNumber(exportadoras_resumen[0]?.empresas, 0)} empresas, {formatNumber(exportadoras_resumen[0]?.por_100k, 0)} por cada 100.000 habitantes ({formatNumber(exportadoras_resumen[0]?.empresas_inicio, 0)} en {exportadoras_resumen[0]?.anio_inicio}). Las {formatNumber(exportadoras_resumen[0]?.grandes, 0)} empresas de 250 empleados o más hicieron el {formatNumber(exportadoras_resumen[0]?.grandes_pct, 1)} % de lo exportado; las {formatNumber(exportadoras_resumen[0]?.micro, 0)} de menos de 10 empleados, el {formatNumber(exportadoras_resumen[0]?.micro_pct, 1)} %.

<Grid cols=2>
<LineChart
    data={exportadoras_es}
    x=anio
    y=empresas
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="empresas"
    title="Empresas que exportan bienes en España"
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
    title="Parte de las exportaciones de bienes según el tamaño de la empresa, {exportadoras_resumen[0]?.anio} (%)"
/>

Las remesas son el dinero que los hogares mandan a familiares de otro país. En {remesas_resumen[0]?.anio} salieron de España {formatNumber(remesas_resumen[0]?.enviadas_meur / 1000, 1)} mil millones de euros, {formatNumber(remesas_resumen[0]?.enviadas_hab, 0)} euros por habitante de {remesas_resumen[0]?.anio_base}, y entraron {formatNumber(remesas_resumen[0]?.recibidas_meur / 1000, 1)} mil millones.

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
    title="Remesas enviadas por habitante, {remesas_resumen[0]?.anio} (euros, descontada la inflación)"
/>

<p class="text-xs text-gray-500">Remesas: transferencias personales entre hogares (Eurostat bop_rem6, partida D752; España no publica la partida más amplia de remesas personales). La inmigración está en <a href="/sociedad/inmigracion">Inmigración</a>.</p>

---

**Fuentes y notas.** [Eurostat Comext, DS-045409](https://ec.europa.eu/eurostat/comext/newxtweb/) (comercio de bienes por socio y por producto del Sistema Armonizado, concepto comunitario; los capítulos se nombran en castellano a partir de la Nomenclatura Combinada; el año en curso no se usa porque está incompleto). Eurostat, balanza de pagos: [bop_gdp6_q](https://ec.europa.eu/eurostat/databrowser/view/bop_gdp6_q/default/table) (saldos en % del PIB), [tipsii10](https://ec.europa.eu/eurostat/databrowser/view/tipsii10/default/table) (posición de inversión internacional neta), [bop_its6_det](https://ec.europa.eu/eurostat/databrowser/view/bop_its6_det/default/table) (servicios) y [bop_rem6](https://ec.europa.eu/eurostat/databrowser/view/bop_rem6/default/table) (remesas); [ext_tec01](https://ec.europa.eu/eurostat/databrowser/view/ext_tec01/default/table) (empresas exportadoras). [DataInvex](https://datainvex.comercio.es/), Secretaría de Estado de Comercio, Registro de Inversiones Exteriores: flujos de inversión directa bruta y neta, operaciones no ETVE (sin las sociedades de tenencia de valores extranjeros, que solo canalizan inversión de paso). [Banco Mundial, BX.KLT.DINV.WD.GD.ZS](https://data.worldbank.org/indicator/BX.KLT.DINV.WD.GD.ZS) (CC BY 4.0). Euros constantes con el IPC del INE (España) y el IPCA de Eurostat (otros países); población del padrón del INE y de Eurostat. **Elaboración propia:** índice de concentración y productos dependientes, método en [docs/elaboracion-propia/exterior.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/exterior.md).
