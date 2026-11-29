---
title: Amb qui comercia Espanya i qui hi inverteix
description: "Socis comercials d'Espanya país per país, què ven i què compra, d'on ve l'energia, quant depèn de la Xina o d'un sol proveïdor, serveis i turisme, balança de pagaments, inversió estrangera directa per país i comunitat, empreses exportadores i remeses."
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

# 🤝 Amb qui comercia Espanya i qui hi inverteix

A qui ven Espanya i a qui compra, quins productes, d'on ve l'energia, quant depèn d'uns pocs països i qui inverteix en les seves empreses. El pes del comerç sobre el PIB i el saldo exterior total són a [Comerç exterior](/ca/economia/comercio-exterior); el turisme, a [Turisme](/ca/economia/turismo). Les xifres en euros són **descomptada la inflació** (euros de {bienes_ult[0]?.anio_base}) i, quan es comparen anys, **per habitant**.

<Grid cols=4>
    <KpiCard
        title="Exportacions de béns"
        value={bienes_ult[0]?.exportaciones_eur_hab_real}
        formattedValue="{formatNumber(bienes_ult[0]?.exportaciones_eur_hab_real, 0)} € per habitant"
        period="{bienes_ult[0]?.anio} · {formatNumber(bienes_ult[0]?.exportaciones_meur / 1000, 0)} mil M€ en total"
        source="Eurostat Comext"
        sparklineData={bienes.map(d => ({...d, y: d.exportaciones_eur_hab_real}))}
    />
    <KpiCard
        title="Vendes que van a la UE"
        value={bienes_ult[0]?.export_ue_pct}
        formattedValue="{formatNumber(bienes_ult[0]?.export_ue_pct, 1)} %"
        period="de les exportacions de béns, {bienes_ult[0]?.anio}"
        source="Eurostat Comext"
        sparklineData={bienes.map(d => ({...d, y: d.export_ue_pct}))}
    />
    <KpiCard
        title="Capacitat de finançament"
        value={balanza_ult[0]?.capacidad}
        formattedValue="{balanza_ult[0]?.capacidad >= 0 ? '+' : ''}{formatNumber(balanza_ult[0]?.capacidad, 1)} % del PIB"
        period="compte corrent i de capital, {balanza_ult[0]?.anio}"
        direction="positive-up"
        source="Eurostat"
        sparklineData={balanza_es.filter(d => d.capacidad_financiacion_pct_pib != null).map(d => ({...d, y: d.capacidad_financiacion_pct_pib}))}
    />
    <KpiCard
        title="Inversió estrangera directa"
        value={ied_resumen[0]?.recibida_hab}
        formattedValue="{formatNumber(ied_resumen[0]?.recibida_hab, 0)} € per habitant"
        period="inversió bruta rebuda el {ied_resumen[0]?.anio} · {formatNumber(ied_resumen[0]?.recibida_meur / 1000, 1)} mil M€"
        source="DataInvex"
        sparklineData={ied_recibida.map(d => ({...d, y: d.bruta_eur_hab_real}))}
    />
</Grid>

## A qui ven i a qui compra Espanya?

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

El {socios_resumen[0]?.anio} Espanya va vendre béns a {socios_resumen[0]?.n_destinos} països i territoris. El primer client és {socios_resumen[0]?.cliente1}, amb el {formatNumber(socios_resumen[0]?.cliente1_pct, 1)} % de les exportacions, i el primer proveïdor {socios_resumen[0]?.proveedor1}, amb el {formatNumber(socios_resumen[0]?.proveedor1_pct, 1)} % de les importacions. El dèficit bilateral més gran és amb {socios_resumen[0]?.deficit1} ({formatNumber(socios_resumen[0]?.deficit1_meur / 1000, 1)} mil milions d'euros) i el superàvit més gran amb {socios_resumen[0]?.superavit1} (+{formatNumber(socios_resumen[0]?.superavit1_meur / 1000, 1)} mil milions). Els noms dels països surten de les dades i es mostren en castellà.

<MapaMundo data={socios_mapa} vista="mundo" decimales={2} unidad="% de les exportacions d'Espanya" sentido="neutro" title="Pes de cada país en les exportacions de béns d'Espanya, {socios_resumen[0]?.anio} (%)" height={460} />

<Grid cols=2>
<BarChart
    data={top_export}
    x=pais
    y=cuota_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Primers clients: % de les exportacions de béns, {socios_resumen[0]?.anio}"
/>
<BarChart
    data={top_import}
    x=pais
    y=cuota_import_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Primers proveïdors: % de les importacions de béns, {socios_resumen[0]?.anio}"
/>
</Grid>

<DataTable data={socios_ult} rows=15 search=true>
    <Column id=pais title="País" />
    <Column id=exportaciones_meur title="Exportacions (M€)" fmt=num0 />
    <Column id=cuota_export_pct title="% de les exportacions" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=importaciones_meur title="Importacions (M€)" fmt=num0 />
    <Column id=cuota_import_pct title="% de les importacions" fmt=num1 />
    <Column id=saldo_meur title="Saldo (M€)" fmt=num0 contentType=delta />
</DataTable>

<p class="text-xs text-gray-500">Milions d'euros corrents de l'any. La quota és un percentatge, així que no depèn de la inflació ni de la població.</p>

## Quant depèn Espanya de la Xina, els Estats Units, el Regne Unit i el Marroc?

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

La Unió Europea compra el {formatNumber(bienes_ult[0]?.export_ue_pct, 1)} % del que ven Espanya i li ven el {formatNumber(bienes_ult[0]?.import_ue_pct, 1)} % del que compra ({formatNumber(bienes_ult[0]?.export_ue_2000, 1)} % de les exportacions el {bienes_ult[0]?.anio_inicio}). Fora de la UE, el gran canvi és la Xina: el {bienes_ult[0]?.anio_inicio} venia a Espanya el {formatNumber(bienes_ult[0]?.import_china_2000, 1)} % de les seves importacions i el {bienes_ult[0]?.anio} el {formatNumber(bienes_ult[0]?.import_china_pct, 1)} %, mentre que només compra el {formatNumber(bienes_ult[0]?.export_china_pct, 1)} % del que Espanya exporta. Els Estats Units pesen el {formatNumber(bienes_ult[0]?.export_eeuu_pct, 1)} % en les vendes, el Regne Unit el {formatNumber(bienes_ult[0]?.export_reino_unido_pct, 1)} % i el Marroc el {formatNumber(bienes_ult[0]?.export_marruecos_pct, 1)} %.

<Grid cols=2>
<LineChart
    data={pesos_socios}
    x=anio
    y=importaciones
    series=socio
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de les importacions"
    title="Pes en les importacions de béns d'Espanya (%)"
/>
<LineChart
    data={pesos_socios}
    x=anio
    y=exportaciones
    series=socio
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% de les exportacions"
    title="Pes en les exportacions de béns d'Espanya (%)"
/>
</Grid>

<BarChart
    data={china}
    x=anio_txt
    y=saldo_meur_real
    fillColor="#dc2626"
    yFmt='#,##0'
    yAxisTitle="milions d'euros de {bienes_ult[0]?.anio_base}"
    title="Saldo comercial de béns amb la Xina (milions d'euros de {bienes_ult[0]?.anio_base}, descomptada la inflació)"
/>

## Què ven i què compra?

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

Per capítols de l'aranzel, el que més ven Espanya són {cap_resumen[0]?.exp1} ({formatNumber(cap_resumen[0]?.exp1_pct, 1)} % de les exportacions) i el que més compra, {cap_resumen[0]?.imp1} ({formatNumber(cap_resumen[0]?.imp1_pct, 1)} % de les importacions). On més guanya és en {cap_resumen[0]?.sup1} (superàvit de {formatNumber(cap_resumen[0]?.sup1_meur / 1000, 1)} mil milions) i on més perd, en {cap_resumen[0]?.def1} ({formatNumber(cap_resumen[0]?.def1_meur / 1000, 1)} mil milions). Sense l'energia, el saldo de béns del {bienes_ult[0]?.anio} va ser de {formatNumber(bienes_ult[0]?.saldo_no_energetico_meur_real / 1000, 1)} mil milions d'euros; la factura energètica va restar {formatNumber(-bienes_ult[0]?.saldo_energetico_meur_real / 1000, 1)} mil milions. Els noms dels capítols surten de les dades i es mostren en castellà.

<Grid cols=2>
<BarChart
    data={cap_export}
    x=capitulo_nombre
    y=cuota_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="El que més ven: % de les exportacions de béns"
/>
<BarChart
    data={cap_import}
    x=capitulo_nombre
    y=cuota_import_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="El que més compra: % de les importacions de béns"
/>
</Grid>

<BarChart
    data={saldo_energia}
    x=anio_txt
    y=saldo
    series=tipo
    colorPalette={['#f97316', '#2563eb']}
    yFmt='#,##0'
    yAxisTitle="milions d'euros de {bienes_ult[0]?.anio_base}"
    title="Saldo de béns: energia davant la resta (milions d'euros de {bienes_ult[0]?.anio_base}, descomptada la inflació)"
/>

<BarChart
    data={secciones}
    x=anio_txt
    y=exportaciones
    series=seccion
    type=stacked100
    title="Què exporta Espanya: pes de cada gran sector en les exportacions de béns"
/>

<DataTable data={capitulos_ult} rows=15 search=true>
    <Column id=capitulo title="Cap." />
    <Column id=capitulo_nombre title="Capítol" />
    <Column id=exportaciones_meur title="Exportacions (M€)" fmt=num0 />
    <Column id=importaciones_meur title="Importacions (M€)" fmt=num0 />
    <Column id=saldo_meur title="Saldo (M€)" fmt=num0 contentType=delta />
    <Column id=export_fuera_ue_pct title="% venut fora de la UE" fmt=num1 />
</DataTable>

### D'on ve l'energia?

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

L'energia és el {formatNumber(bienes_ult[0]?.import_energia_pct, 1)} % de tot el que importa Espanya. El {energia_resumen[0]?.anio} el primer proveïdor de petroli cru va ser {energia_resumen[0]?.crudo1} ({formatNumber(energia_resumen[0]?.crudo1_pct, 1)} %) i el de gas, {energia_resumen[0]?.gas1} ({formatNumber(energia_resumen[0]?.gas1_pct, 1)} %). El gas per gasoducte i per vaixell, mes a mes, és a [Oleoductes i gasoductes](/ca/movilidad/oleoductos).

<Grid cols=2>
<BarChart
    data={energia_ult}
    x=pais
    y=cuota_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#f97316"
    title="Origen de l'energia importada (petroli, gas, electricitat), {energia_resumen[0]?.anio} (%)"
/>
<LineChart
    data={gas_series}
    x=anio
    y=cuota_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de les importacions de gas"
    title="Origen del gas importat: pes dels sis primers proveïdors (%)"
/>
</Grid>

## Depèn Espanya de pocs clients o de pocs productes?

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

**Elaboració pròpia.** L'índex de Herfindahl-Hirschman mesura si les vendes es reparteixen entre molts clients i productes o s'ajunten en pocs. Es llegeix millor com a «nombre equivalent»: quants clients (o productes) de la mateixa mida donarien la mateixa concentració. El {conc_es[0]?.anio} les exportacions de béns d'Espanya es repartien com si hi hagués {formatNumber(conc_es[0]?.eq_socios, 1)} països clients iguals i {formatNumber(conc_es[0]?.eq_productos, 0)} productes iguals (partides de l'aranzel de 4 xifres). Com més alt és el nombre, més diversificades són les vendes i menys exposades a allò que passi en un sol país o mercat.

<Grid cols=2>
<LineChart
    data={conc_socios}
    x=anio
    y=numero_equivalente
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="nombre equivalent de destinacions"
    title="Diversificació per destinació: nombre equivalent de països clients"
/>
<LineChart
    data={conc_productos}
    x=anio
    y=numero_equivalente
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="nombre equivalent de productes"
    title="Diversificació per producte: nombre equivalent de partides HS4"
/>
</Grid>

<DataTable data={conc_ult} rows=all>
    <Column id=pais title="País" />
    <Column id=eq_socios title="Destinacions equivalents" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=principal_socio title="Primer client" />
    <Column id=principal_socio_pct title="% del primer client" fmt=num1 />
    <Column id=eq_productos title="Productes equivalents" fmt=num0 />
    <Column id=ihh_socios title="IHH destinacions" fmt=num0 />
    <Column id=ihh_productos title="IHH productes" fmt=num0 />
</DataTable>

### Productes que vénen gairebé només d'un país de fora de la UE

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

**Elaboració pròpia.** El {dep_resumen[0]?.anio} hi va haver {dep_resumen[0]?.productos} productes (subpartides de l'aranzel de 6 xifres, amb almenys 1 milió d'euros importat) en què més de la meitat del que compra Espanya va venir d'un sol país de fora de la UE. Sumen {formatNumber(dep_resumen[0]?.meur / 1000, 1)} mil milions d'euros comprats a aquest proveïdor. La Xina és el proveïdor dominant en {dep_resumen[0]?.productos_china} d'aquests productes ({formatNumber(dep_resumen[0]?.meur_china / 1000, 1)} mil milions). En {dep_resumen[0]?.persistentes} productes el mateix país ja superava el 50 % l'any anterior.

<BarChart
    data={dep_paises}
    x=pais
    y=productos
    swapXY=true
    sort=false
    yFmt='0'
    title="Productes en què un país de fora de la UE ven més de la meitat del que importa Espanya, {dep_resumen[0]?.anio}"
/>

<DataTable data={dep_tabla} rows=15 search=true>
    <Column id=producto title="Codi" />
    <Column id=capitulo_nombre title="Capítol" />
    <Column id=producto_en title="Producte (descripció d'Eurostat, en anglès)" />
    <Column id=pais title="Proveïdor" />
    <Column id=cuota_pct title="% de la importació" fmt=num1 contentType=bar barColor="#fed7aa" />
    <Column id=importaciones_pais_meur title="Comprat a aquest país (M€)" fmt=num1 />
    <Column id=persistente title="També l'any anterior" />
</DataTable>

<p class="text-xs text-gray-500">Comext assigna a cada importació de dins de la UE el país de procedència, no el d'origen: un producte xinès que arriba des d'un port dels Països Baixos compta com a importació dels Països Baixos. Per això aquesta llista es queda curta. Que un producte vingui d'un sol país no vol dir que no es pugui comprar a un altre. Mètode complet (en castellà) a <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/exterior.md">docs/elaboracion-propia/exterior.md</a>.</p>

## Serveis: el turisme i tota la resta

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

Espanya ven a l'estranger molts serveis: el {serv_resumen[0]?.anio}, {formatNumber(serv_resumen[0]?.total_meur / 1000, 0)} mil milions d'euros. El turisme (el que gasten aquí els visitants estrangers) és la partida més coneguda, però el {formatNumber(serv_resumen[0]?.no_tur_pct, 1)} % ja són serveis no turístics: consultoria, enginyeria, informàtica, transport, finances... ({formatNumber(serv_resumen[0]?.no_tur_pct_inicio, 1)} % el {serv_resumen[0]?.anio_inicio}). Per habitant, els serveis no turístics suposen {formatNumber(serv_resumen[0]?.no_tur_hab, 0)} euros de {serv_resumen[0]?.anio_base}.

<Grid cols=2>
<LineChart
    data={serv_es}
    x=anio
    y=exportaciones_meur_real
    series=partida_nombre
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milions d'euros de {serv_resumen[0]?.anio_base}"
    title="Exportacions de serveis d'Espanya: turisme i resta (milions d'euros de {serv_resumen[0]?.anio_base})"
/>
<BarChart
    data={serv_tipos}
    x=partida_nombre
    y=peso_export_pct
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Quins serveis ven Espanya, {serv_resumen[0]?.anio} (% de les exportacions de serveis)"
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
    title="Exportacions de serveis per habitant, {serv_resumen[0]?.anio}: turisme i resta (euros, descomptada la inflació)"
/>

## Balança de pagaments: presta o demana prestat Espanya a la resta del món?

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

El compte corrent suma el que Espanya cobra i paga a la resta del món per béns, serveis, rendes i transferències; amb el compte de capital (sobretot fons europeus), diu si l'economia presta o demana prestat. El dèficit va tocar fons el {balanza_ult[0]?.cc_min_anio}, amb un {formatNumber(balanza_ult[0]?.cc_min, 1)} % del PIB; des del {balanza_ult[0]?.primer_superavit} el compte corrent té superàvit. Els anys de dèficit van deixar un deute net amb l'exterior: la posició d'inversió internacional neta (el que els residents tenen fora menys el que els estrangers tenen a Espanya) va arribar al {formatNumber(balanza_ult[0]?.piin_min, 1)} % del PIB el {balanza_ult[0]?.piin_min_anio} i era del {formatNumber(balanza_ult[0]?.piin, 1)} % el {balanza_ult[0]?.anio_piin}.

<BarChart
    data={balanza_es}
    x=anio_txt
    y=cuenta_corriente_pct_pib
    series=signo
    colorPalette={['#dc2626', '#16a34a']}
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    title="Saldo del compte corrent d'Espanya (% del PIB)"
/>

<LineChart
    data={balanza_comp}
    x=anio
    y=posicion_inversion_neta_pct_pib
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    title="Posició d'inversió internacional neta (% del PIB; negativa = deutora)"
/>

<DataTable data={balanza_tabla} rows=all>
    <Column id=pais title="País" />
    <Column id=cuenta_corriente title="Compte corrent (% PIB)" fmt=num1 contentType=delta />
    <Column id=capacidad title="Capacitat de finançament (% PIB)" fmt=num1 contentType=delta />
    <Column id=piin title="Posició inversora neta (% PIB)" fmt=num1 contentType=delta />
</DataTable>

<p class="text-xs text-gray-500">Últim any amb dada de cada país. El deute de les administracions públiques és a <a href="/ca/cuentas-publicas/deuda">Deute públic</a>.</p>

## Qui inverteix a Espanya i on inverteix Espanya?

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

La inversió estrangera directa és la que compra o crea empreses amb intenció de durar (almenys el 10 % del capital). El {ied_resumen[0]?.anio} van entrar a Espanya {formatNumber(ied_resumen[0]?.recibida_meur / 1000, 1)} mil milions d'euros d'inversió bruta, {formatNumber(ied_resumen[0]?.recibida_hab, 0)} euros per habitant (la mitjana dels deu darrers anys és de {formatNumber(ied_resumen[0]?.recibida_media10, 0)}), i les empreses espanyoles van invertir fora {formatNumber(ied_resumen[0]?.emitida_meur / 1000, 1)} mil milions. Descomptades les desinversions, la inversió neta rebuda va ser de {formatNumber(ied_resumen[0]?.recibida_neta_meur / 1000, 1)} mil milions.

<BarChart
    data={ied}
    x=anio_txt
    y=bruta_eur_hab_real
    series=sentido_nombre
    type=grouped
    colorPalette={['#2563eb', '#16a34a']}
    yFmt='#,##0" €"'
    yAxisTitle="euros de {ied_resumen[0]?.anio_base} per habitant"
    title="Inversió directa bruta per habitant (euros de {ied_resumen[0]?.anio_base}, descomptada la inflació)"
/>

<Grid cols=2>
<BarChart
    data={ied_inversores}
    x=pais
    y=cuota
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    title="Qui inverteix a Espanya: % de la inversió bruta, {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}"
/>
<BarChart
    data={ied_destinos}
    x=pais
    y=cuota
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#16a34a"
    title="On inverteix Espanya: % de la inversió bruta, {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}"
/>
</Grid>

El país de l'inversor és el del propietari últim (no la societat intermèdia, sovint als Països Baixos o Luxemburg, per on passen els diners). Es treu el capital espanyol que torna a Espanya a través de societats estrangeres, que DataInvex compta amb «España» com a inversor últim, i els percentatges es calculen sobre la resta. La destinació de la inversió espanyola és el país immediat.

### Per comunitat autònoma

Inversió estrangera bruta mitjana per habitant el {ied_periodo[0]?.desde}-{ied_periodo[0]?.hasta}, en euros de {ied_resumen[0]?.anio_base}. La comunitat és la de la **seu social** de l'empresa que rep la inversió: Madrid recull la de moltes empreses que treballen a tota Espanya.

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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: DataInvex"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'media_eur_hab', title: 'Mitjana anual per habitant (€)', fmt: 'num0'},
        {id: 'cuota_media', title: '% del total', fmt: 'num1'}
    ]}
/>

<DataTable data={ied_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=ccaa title="Comunitat" />
    <Column id=media_eur_hab title="Mitjana anual per habitant (€)" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=cuota_media title="% del total" fmt=num1 />
    <Column id=total_meur title="Total del període (M€)" fmt=num0 />
</DataTable>

### Davant d'altres països

<LineChart
    data={ied_comp}
    x=anio
    y=ied_entrada_pct_pib
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    title="Entrada neta d'inversió estrangera directa (% del PIB)"
/>

<p class="text-xs text-gray-500">Banc Mundial, amb dades de la balança de pagaments (FMI): entrades netes d'inversió directa, que inclouen les operacions de les ETVE i no coincideixen amb DataInvex. Un valor negatiu és una desinversió neta.</p>

## Empreses exportadores i remeses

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

El {exportadoras_resumen[0]?.anio} van exportar béns {formatNumber(exportadoras_resumen[0]?.empresas, 0)} empreses, {formatNumber(exportadoras_resumen[0]?.por_100k, 0)} per cada 100.000 habitants ({formatNumber(exportadoras_resumen[0]?.empresas_inicio, 0)} el {exportadoras_resumen[0]?.anio_inicio}). Les {formatNumber(exportadoras_resumen[0]?.grandes, 0)} empreses de 250 empleats o més van fer el {formatNumber(exportadoras_resumen[0]?.grandes_pct, 1)} % del que es va exportar; les {formatNumber(exportadoras_resumen[0]?.micro, 0)} de menys de 10 empleats, el {formatNumber(exportadoras_resumen[0]?.micro_pct, 1)} %.

<Grid cols=2>
<LineChart
    data={exportadoras_es}
    x=anio
    y=empresas
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="empreses"
    title="Empreses que exporten béns a Espanya"
/>
<BarChart
    data={exportadoras_comp}
    x=pais
    y=empresas_por_100k_hab
    swapXY=true
    yFmt='#,##0'
    title="Empreses exportadores per 100.000 habitants, {exportadoras_resumen[0]?.anio}"
/>
</Grid>

<BarChart
    data={exportadoras_tamano}
    x=tamano
    y=peso_export_pct
    sort=false
    yFmt='0"%"'
    title="Part de les exportacions de béns segons la mida de l'empresa, {exportadoras_resumen[0]?.anio} (%)"
/>

Les remeses són els diners que les llars envien a familiars d'un altre país. El {remesas_resumen[0]?.anio} van sortir d'Espanya {formatNumber(remesas_resumen[0]?.enviadas_meur / 1000, 1)} mil milions d'euros, {formatNumber(remesas_resumen[0]?.enviadas_hab, 0)} euros per habitant de {remesas_resumen[0]?.anio_base}, i en van entrar {formatNumber(remesas_resumen[0]?.recibidas_meur / 1000, 1)} mil milions.

<LineChart
    data={remesas_es}
    x=anio
    y=eur_hab
    series=flujo
    xFmt='0'
    yFmt='0" €"'
    yAxisTitle="euros de {remesas_resumen[0]?.anio_base} per habitant"
    title="Remeses per habitant d'Espanya (euros de {remesas_resumen[0]?.anio_base})"
/>

<BarChart
    data={remesas_comp}
    x=pais
    y=enviadas_eur_hab_real
    swapXY=true
    yFmt='0" €"'
    title="Remeses enviades per habitant, {remesas_resumen[0]?.anio} (euros, descomptada la inflació)"
/>

<p class="text-xs text-gray-500">Remeses: transferències personals entre llars (Eurostat bop_rem6, partida D752; Espanya no publica la partida més àmplia de remeses personals). La immigració és a <a href="/ca/sociedad/inmigracion">Immigració</a>.</p>

---

**Fonts i notes.** [Eurostat Comext, DS-045409](https://ec.europa.eu/eurostat/comext/newxtweb/) (comerç de béns per soci i per producte del Sistema Harmonitzat, concepte comunitari; els capítols s'anomenen en castellà a partir de la Nomenclatura Combinada; l'any en curs no s'utilitza perquè és incomplet). Eurostat, balança de pagaments: [bop_gdp6_q](https://ec.europa.eu/eurostat/databrowser/view/bop_gdp6_q/default/table) (saldos en % del PIB), [tipsii10](https://ec.europa.eu/eurostat/databrowser/view/tipsii10/default/table) (posició d'inversió internacional neta), [bop_its6_det](https://ec.europa.eu/eurostat/databrowser/view/bop_its6_det/default/table) (serveis) i [bop_rem6](https://ec.europa.eu/eurostat/databrowser/view/bop_rem6/default/table) (remeses); [ext_tec01](https://ec.europa.eu/eurostat/databrowser/view/ext_tec01/default/table) (empreses exportadores). [DataInvex](https://datainvex.comercio.es/), Secretaria d'Estat de Comerç, Registre d'Inversions Exteriors: fluxos d'inversió directa bruta i neta, operacions no ETVE (sense les societats de tinença de valors estrangers, que només canalitzen inversió de pas). [Banc Mundial, BX.KLT.DINV.WD.GD.ZS](https://data.worldbank.org/indicator/BX.KLT.DINV.WD.GD.ZS) (CC BY 4.0). Euros constants amb l'IPC de l'INE (Espanya) i l'IPCA d'Eurostat (altres països); població del padró de l'INE i d'Eurostat. **Elaboració pròpia:** índex de concentració i productes dependents, mètode (en castellà) a [docs/elaboracion-propia/exterior.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/exterior.md).
