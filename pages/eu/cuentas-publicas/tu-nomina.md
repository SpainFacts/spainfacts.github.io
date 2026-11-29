---
description: "Kalkulatu zure nomina: lan-kostua, kotizazioak, PFEZ eta soldata garbia zure soldataren eta erkidegoaren arabera, zenbat ordaintzen duzun BEZetan, zertara bideratzen diren zure zergak eta nola alderatzen den zure soldata Espainiakoarekin."
title: Zure nomina eta zure zergak
i18n_origen: 7a60794c2ef7
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import CalculadoraNomina from '../../../../../../../src/lib/components/CalculadoraNomina.svelte';
</script>

```sql nomina_escalas
SELECT anio, cod_ccaa, ccaa, tramo, base_desde_eur, tipo_pct
FROM mother.nomina_escalas
ORDER BY anio, cod_ccaa, tramo
```

```sql nomina_parametros
SELECT anio, cod_ccaa, parametro, valor
FROM mother.nomina_parametros
```

```sql nomina_cotizaciones
SELECT anio, concepto, concepto_nombre, contrato, tipo_empresa_pct, tipo_trabajador_pct,
       desde_x_base_maxima, hasta_x_base_maxima
FROM mother.nomina_tipos_cotizacion
```

```sql gasto_funciones
-- Reparto del gasto público por funciones del último año (para repartir lo que pagas)
SELECT anio, funcion_cofog, porcentaje_gasto_total
FROM mother.cuentas_gastos
WHERE anio = (SELECT max(anio) FROM mother.cuentas_gastos)
```

```sql nomina_distribucion
SELECT anio, cod, nombre, salario_medio_eur, percentil_10_eur, percentil_25_eur, mediana_eur,
       percentil_75_eur, percentil_90_eur
FROM mother.nomina_salarios_distribucion
WHERE sexo = 'Ambos sexos'
  AND anio = (SELECT max(anio) FROM mother.nomina_salarios_distribucion)
```

```sql nomina_hogares
SELECT anio, tramo_ingresos, orden, ingreso_mensual_desde_eur, ingreso_mensual_hasta_eur, gasto_uc_eur
FROM mother.nomina_gasto_hogares
WHERE anio = (SELECT max(anio) FROM mother.nomina_gasto_hogares)
```

```sql nomina_consumo
SELECT anio, tipo_implicito_pct
FROM mother.nomina_tipo_consumo
WHERE cod_pais = 'ES' AND tipo_implicito_pct IS NOT NULL
ORDER BY anio DESC
LIMIT 1
```

```sql salarios_tipo_resumen
-- Media simple de las 15 comunidades de régimen común para cada salario tipo
SELECT
    salario_tipo,
    orden,
    max(anio) AS anio,
    max(anio_salario) AS anio_salario,
    max(salario_bruto_eur) AS bruto,
    avg(salario_neto_eur) AS neto,
    avg(coste_laboral_eur) AS coste,
    avg(cuna_fiscal_pct) AS cuna,
    min(salario_neto_eur) AS neto_min,
    max(salario_neto_eur) AS neto_max,
    arg_min(ccaa, salario_neto_eur) AS ccaa_min,
    arg_max(ccaa, salario_neto_eur) AS ccaa_max
FROM mother.nomina_ccaa_salarios_tipo
GROUP BY salario_tipo, orden
ORDER BY orden
```

```sql evolucion_mediana
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    anio,
    avg(salario_neto_eur_real) AS neto_real,
    avg(tipo_efectivo_pct) AS tipo_efectivo_pct,
    avg(cuna_fiscal_pct) AS cuna_fiscal_pct,
    max(anio_base) AS anio_base
FROM mother.nomina_evolucion
WHERE salario_tipo = 'Mediana'
GROUP BY anio
ORDER BY anio
```

```sql ocde_es
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    anio,
    cuna_fiscal_pct
FROM mother.nomina_ocde_cuna
WHERE cod_pais = 'ES' AND nivel_salario_pct = 100
ORDER BY anio
```

```sql ocde_resumen
WITH ultimo AS (
    SELECT max(anio) AS anio FROM mother.nomina_ocde_cuna WHERE cod_pais = 'ES' AND cuna_fiscal_pct IS NOT NULL
),
paises AS (
    SELECT o.cod_pais, o.cuna_fiscal_pct,
           rank() OVER (ORDER BY o.cuna_fiscal_pct DESC) AS puesto
    FROM mother.nomina_ocde_cuna o, ultimo u
    WHERE o.anio = u.anio AND o.nivel_salario_pct = 100 AND NOT o.es_agregado AND o.cuna_fiscal_pct IS NOT NULL
)
SELECT
    u.anio,
    max(CASE WHEN o.cod_pais = 'ES' THEN o.cuna_fiscal_pct END) AS es,
    max(CASE WHEN o.cod_pais = 'OECD' THEN o.cuna_fiscal_pct END) AS ocde,
    max(CASE WHEN o.cod_pais = 'ES' THEN o.irpf_pct END) AS es_irpf,
    max(CASE WHEN o.cod_pais = 'ES' THEN o.cotizacion_trabajador_pct END) AS es_trab,
    max(CASE WHEN o.cod_pais = 'ES' THEN o.cotizacion_empresa_pct END) AS es_emp,
    max(CASE WHEN o.cod_pais = 'OECD' THEN o.cotizacion_empresa_pct END) AS ocde_emp,
    max(CASE WHEN o.cod_pais = 'OECD' THEN o.irpf_pct END) AS ocde_irpf,
    max(CASE WHEN o.cod_pais = 'OECD' THEN o.cotizacion_trabajador_pct END) AS ocde_trab,
    max(CASE WHEN o.cod_pais = 'ES' THEN o.salario_bruto_eur END) AS es_bruto,
    max(CASE WHEN o.cod_pais = 'ES' THEN o.salario_neto_eur END) AS es_neto,
    (SELECT puesto FROM paises WHERE cod_pais = 'ES') AS puesto,
    (SELECT count(*) FROM paises) AS n_paises
FROM mother.nomina_ocde_cuna o, ultimo u
WHERE o.anio = u.anio AND o.nivel_salario_pct = 100
GROUP BY u.anio
```

<Grid cols=3>
    <KpiCard
        title="Soldata medianaren garbia"
        value={salarios_tipo_resumen[1]?.neto}
        formattedValue="{formatNumber(salarios_tipo_resumen[1]?.neto, 0)} €"
        period="{formatNumber(salarios_tipo_resumen[1]?.bruto, 0)} € gordinetatik · {salarios_tipo_resumen[1]?.anio}ko araudia"
        direction="neutral"
        source="Egileen lanketa"
        sparklineData={evolucion_mediana.map(d => ({...d, y: d.neto_real}))}
    />
    <KpiCard
        title="Soldata medianaren zerga-ziria"
        value={salarios_tipo_resumen[1]?.cuna}
        formattedValue="{formatNumber(salarios_tipo_resumen[1]?.cuna, 1)} %"
        period="lan-kostuaren gainean · {salarios_tipo_resumen[1]?.anio}ko araudia"
        direction="neutral"
        source="Egileen lanketa"
        sparklineData={evolucion_mediana.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
    <KpiCard
        title="Batez besteko soldataren zerga-ziria, ELGAren arabera"
        value={ocde_resumen[0]?.es}
        formattedValue="{formatNumber(ocde_resumen[0]?.es, 1)} %"
        period="{ocde_resumen[0]?.anio} · ELGAko batez bestekoa {formatNumber(ocde_resumen[0]?.ocde, 1)} %"
        direction="neutral"
        source="ELGA"
        sparklineData={ocde_es.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
</Grid>

# 💶 Zure nomina eta zure zergak

Zenbat kostatzen zaion soldata bat enpresari, zenbat doan Gizarte Segurantzako kotizazioetara eta PFEZera, zenbat iristen den kontura eta, gutxi gorabehera, zenbat ordaintzen den gero BEZetan eta zerga berezietan hura gastatzean. Kalkulagailuak urte bakoitzeko eskala, gutxieneko eta tasa ofizialak aplikatzen dizkio soldatapeko bati, eta ordaintzen duena gastu publikoaren funtzioen artean banatzen du. Egileen lanketa da, hipotesi sinplifikatuekin (lan-etekinak bakarrik, kenkari autonomikorik gabe): ideia bat egiteko balio du, baina ez du ordezten aitorpena ezta Zerga Agentziaren simulagailua ere.

## Kalkulatu zure nomina

<CalculadoraNomina
    escalas={nomina_escalas}
    parametros={nomina_parametros}
    cotizaciones={nomina_cotizaciones}
    gastos={gasto_funciones}
    distribucion={nomina_distribucion}
    hogares={nomina_hogares}
    consumo={nomina_consumo}
    salarioInicial={30000}
/>

## Zenbat geratzen den soldata bakoitzetik

```sql lista_ccaa
SELECT DISTINCT cod_ccaa, ccaa
FROM mother.nomina_curva
ORDER BY ccaa
```

<Dropdown name=comunidad data={lista_ccaa} value=cod_ccaa label=ccaa title="Erkidegoa" defaultValue="13" />

```sql curva
SELECT salario_bruto_eur, 'Cuña fiscal (% del coste laboral)' AS medida, cuna_fiscal_pct AS pct
FROM mother.nomina_curva
WHERE cod_ccaa = '${inputs.comunidad.value}' AND anio = (SELECT max(anio) FROM mother.nomina_curva)
UNION ALL
SELECT salario_bruto_eur, 'IRPF y cotizaciones del trabajador (% del bruto)', tipo_efectivo_pct
FROM mother.nomina_curva
WHERE cod_ccaa = '${inputs.comunidad.value}' AND anio = (SELECT max(anio) FROM mother.nomina_curva)
UNION ALL
SELECT salario_bruto_eur, 'Solo IRPF (% del bruto)', tipo_irpf_pct
FROM mother.nomina_curva
WHERE cod_ccaa = '${inputs.comunidad.value}' AND anio = (SELECT max(anio) FROM mother.nomina_curva)
ORDER BY 1
```

```sql curva_hitos
SELECT
    max(anio) AS anio,
    max(ccaa) AS ccaa,
    max(CASE WHEN salario_bruto_eur = 15000 THEN tipo_efectivo_pct END) AS te15,
    max(CASE WHEN salario_bruto_eur = 30000 THEN tipo_efectivo_pct END) AS te30,
    max(CASE WHEN salario_bruto_eur = 60000 THEN tipo_efectivo_pct END) AS te60,
    max(CASE WHEN salario_bruto_eur = 150000 THEN tipo_efectivo_pct END) AS te150,
    max(CASE WHEN salario_bruto_eur = 30000 THEN salario_neto_eur END) AS neto30,
    max(CASE WHEN salario_bruto_eur = 30000 THEN coste_laboral_eur END) AS coste30
FROM mother.nomina_curva
WHERE cod_ccaa = '${inputs.comunidad.value}' AND anio = (SELECT max(anio) FROM mother.nomina_curva)
```

Egileen lanketa, {curva_hitos[0]?.anio}ko araudiarekin, kontratu mugagabea duen soldatapeko ezkongabe batentzat, 65 urtetik beherakoa eta seme-alabarik gabea, {curva_hitos[0]?.ccaa} erkidegoan bizi dena. Urtean 15.000 euro gordinekin, PFEZak eta langilearen kotizazioek soldataren % {formatNumber(curva_hitos[0]?.te15, 1)} eramaten dute; 30.000 eurorekin, % {formatNumber(curva_hitos[0]?.te30, 1)}; 60.000rekin, % {formatNumber(curva_hitos[0]?.te60, 1)}, eta 150.000rekin, % {formatNumber(curva_hitos[0]?.te150, 1)}. 30.000 euro gordineko soldata batek {formatNumber(curva_hitos[0]?.coste30, 0)} euro kostatzen dio enpresari eta {formatNumber(curva_hitos[0]?.neto30, 0)} euro garbi uzten ditu. Zerga-ziriak lan-kostu osoaren zer zati doan zergetara eta kotizazioetara neurtzen du; kotizazio-oinarri maximotik gora ez da hazten eta jaitsi ere egiten da, kotizazioek muga dutelako.

<LineChart
    data={curva}
    x=salario_bruto_eur
    y=pct
    series=medida
    xFmt='#,##0" €"'
    yFmt='0"%"'
    xAxisTitle="Urteko soldata gordina"
    yAxisTitle="%"
    colorPalette={['#b91c1c', '#1d4ed8', '#94a3b8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Zergak eta kotizazioak soldataren arabera: {curva_hitos[0]?.ccaa}, {curva_hitos[0]?.anio}ko araudia"
/>

## Soldata bera erkidego bakoitzean

```sql lista_salario_tipo
SELECT DISTINCT salario_tipo, orden
FROM mother.nomina_ccaa_salarios_tipo
ORDER BY orden
```

<Dropdown name=salario_tipo data={lista_salario_tipo} value=salario_tipo title="Soldata" defaultValue="Mediana" order="orden" />

```sql ccaa_salario
SELECT ccaa, salario_bruto_eur, salario_neto_eur, irpf_eur, diferencia_neto_media_ccaa_eur,
       tipo_irpf_pct, cuna_fiscal_pct, anio, anio_salario
FROM mother.nomina_ccaa_salarios_tipo
WHERE salario_tipo = '${inputs.salario_tipo.value}'
ORDER BY salario_neto_eur DESC
```

PFEZaren zati autonomikoa erkidego batetik bestera aldatzen da: bakoitzak bere eskala finkatzen du, eta batzuek baita norberaren eta familiaren gutxienekoak ere. Soldata tipikoak Espainiako urteko soldata gordinaren 25. pertzentila ({formatNumber(salarios_tipo_resumen[0]?.bruto, 0)} euro), mediana ({formatNumber(salarios_tipo_resumen[1]?.bruto, 0)} euro) eta 90. pertzentila ({formatNumber(salarios_tipo_resumen[2]?.bruto, 0)} euro) dira, {salarios_tipo_resumen[0]?.anio_salario}. urtean, INEren Soldata Egituraren Urteko Inkestaren arabera, {salarios_tipo_resumen[0]?.anio}ko araudiarekin. Medianarekin, garbia {formatNumber(salarios_tipo_resumen[1]?.neto_min, 0)} eurotik ({salarios_tipo_resumen[1]?.ccaa_min}) {formatNumber(salarios_tipo_resumen[1]?.neto_max, 0)} eurora ({salarios_tipo_resumen[1]?.ccaa_max}) doa; 90. pertzentilarekin, {formatNumber(salarios_tipo_resumen[2]?.neto_min, 0)} eurotik ({salarios_tipo_resumen[2]?.ccaa_min}) {formatNumber(salarios_tipo_resumen[2]?.neto_max, 0)} eurora ({salarios_tipo_resumen[2]?.ccaa_max}). Ez dira sartzen kenkari autonomikoak (alokairua, seme-alabak, hezkuntza-gastuak...), eta horiek kasu bakoitzaren emaitza alda dezakete. Euskadik eta Nafarroak beren PFEZ forala dute, eta ez daude kalkuluan.

<BarChart
    data={ccaa_salario}
    x=ccaa
    y=salario_neto_eur
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    yMin={Math.floor((ccaa_salario[ccaa_salario.length - 1]?.salario_neto_eur ?? 0) * 0.98 / 100) * 100}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="{formatNumber(ccaa_salario[0]?.salario_bruto_eur, 0)} € gordinen urteko soldata garbia, {ccaa_salario[0]?.anio}ko araudia"
/>

<DataTable data={ccaa_salario} rows=all>
    <Column id=ccaa title="Erkidegoa" />
    <Column id=salario_neto_eur title="Urteko garbia (€)" fmt='#,##0' />
    <Column id=diferencia_neto_media_ccaa_eur title="Batez bestekoarekiko (€)" fmt='+#,##0;-#,##0' contentType=delta />
    <Column id=irpf_eur title="PFEZ (€)" fmt='#,##0' />
    <Column id=tipo_irpf_pct title="PFEZ (gordinaren %)" fmt='0.0"%"' />
    <Column id=cuna_fiscal_pct title="Zerga-ziria" fmt='0.0"%"' />
</DataTable>

## Soldata erreal bera, urtez urte

```sql evolucion
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    salario_tipo,
    orden,
    ccaa,
    salario_neto_eur_real,
    tipo_efectivo_pct,
    anio_base
FROM mother.nomina_evolucion
WHERE cod_ccaa = '${inputs.comunidad.value}'
ORDER BY anio, orden
```

```sql evolucion_hitos
SELECT
    min(anio) AS ini,
    max(anio) AS fin,
    max(anio_base) AS anio_base,
    arg_min(salario_neto_eur_real, anio) FILTER (WHERE salario_tipo = 'Mediana') AS neto_ini,
    arg_max(salario_neto_eur_real, anio) FILTER (WHERE salario_tipo = 'Mediana') AS neto_fin,
    arg_min(tipo_efectivo_pct, anio) FILTER (WHERE salario_tipo = 'Mediana') AS te_ini,
    arg_max(tipo_efectivo_pct, anio) FILTER (WHERE salario_tipo = 'Mediana') AS te_fin,
    arg_max(salario_bruto_eur_real, anio) FILTER (WHERE salario_tipo = 'Mediana') AS bruto_real,
    max(ccaa) AS ccaa
FROM mother.nomina_evolucion
WHERE cod_ccaa = '${inputs.comunidad.value}'
```

Egileen lanketa. Zergen eragina soldatenetik bereizteko, soldata tipiko bakoitza {evolucion_hitos[0]?.anio_base}ko eurotan finkatzen da eta urte bakoitzeko eurotara pasatzen da KPIarekin: erosteko ahalmen bera urte guztietan. Gero urte horretako araudia aplikatzen da, eta garbia berriro {evolucion_hitos[0]?.anio_base}ko eurotara pasatzen da. Lerroa jaisten bada, zergek eta kotizazioek soldata erreal beraren zati handiagoa eramaten dute: adibidez, PFEZaren tarteak inflazioarekin eguneratzen ez direlako edo kotizazioak igotzen direlako. {evolucion_hitos[0]?.ccaa} erkidegoan, soldata medianak ({formatNumber(evolucion_hitos[0]?.bruto_real, 0)} euro, {evolucion_hitos[0]?.anio_base}ko eurotan) {formatNumber(evolucion_hitos[0]?.neto_ini, 0)} euro garbi uzten zituen {evolucion_hitos[0]?.ini}ko araudiarekin eta {formatNumber(evolucion_hitos[0]?.neto_fin, 0)} {evolucion_hitos[0]?.fin}koarekin; PFEZa eta langilearen kotizazioak gordinaren % {formatNumber(evolucion_hitos[0]?.te_ini, 1)}etik % {formatNumber(evolucion_hitos[0]?.te_fin, 1)}era igarotzen dira. Erkidegoa goian aukeratzen da, soldataren araberako grafikoan.

<LineChart
    data={evolucion}
    x=anio_txt
    y=tipo_efectivo_pct
    series=salario_tipo
    yFmt='0.0"%"'
    yAxisTitle="soldata gordinaren %"
    startingAtZero={false}
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c']}
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
    title="PFEZa eta langilearen kotizazioak soldata erreal beraren gainean: {evolucion[0]?.ccaa}"
/>

<LineChart
    data={evolucion}
    x=anio_txt
    y=salario_neto_eur_real
    series=salario_tipo
    yFmt='#,##0" €"'
    yAxisTitle="{evolucion[0]?.anio_base}ko euroak"
    startingAtZero={false}
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c']}
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
    title="Soldata erreal beraren soldata garbia: {evolucion[0]?.ccaa}, {evolucion[0]?.anio_base}ko euroak"
/>

## Espainia beste herrialde batzuen aldean

```sql ocde_paises
SELECT
    pais,
    cuna_fiscal_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'OECD' THEN 'Media OCDE'
         WHEN es_ue THEN 'Países de la UE' ELSE 'Otros países de la OCDE' END AS grupo
FROM mother.nomina_ocde_cuna
WHERE nivel_salario_pct = 100 AND cuna_fiscal_pct IS NOT NULL
  AND anio = (SELECT max(anio) FROM mother.nomina_ocde_cuna WHERE cod_pais = 'ES' AND cuna_fiscal_pct IS NOT NULL)
ORDER BY cuna_fiscal_pct DESC
```

```sql ocde_serie
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    CASE WHEN cod_pais = 'OECD' THEN 'Media OCDE' ELSE pais END AS pais,
    cuna_fiscal_pct
FROM mother.nomina_ocde_cuna
WHERE nivel_salario_pct = 100 AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'OECD')
ORDER BY anio
```

```sql ocde_niveles
SELECT
    nivel_salario_pct || ' % del salario medio' AS nivel,
    max(CASE WHEN cod_pais = 'ES' THEN salario_bruto_eur END) AS bruto_es,
    max(CASE WHEN cod_pais = 'ES' THEN cuna_fiscal_pct END) AS es,
    max(CASE WHEN cod_pais = 'DE' THEN cuna_fiscal_pct END) AS de,
    max(CASE WHEN cod_pais = 'FR' THEN cuna_fiscal_pct END) AS fr,
    max(CASE WHEN cod_pais = 'IT' THEN cuna_fiscal_pct END) AS it,
    max(CASE WHEN cod_pais = 'PT' THEN cuna_fiscal_pct END) AS pt,
    max(CASE WHEN cod_pais = 'OECD' THEN cuna_fiscal_pct END) AS ocde
FROM mother.nomina_ocde_cuna
WHERE anio = (SELECT max(anio) FROM mother.nomina_ocde_cuna WHERE cod_pais = 'ES' AND cuna_fiscal_pct IS NOT NULL)
GROUP BY nivel_salario_pct
ORDER BY nivel_salario_pct
```

ELGAk urtero kalkulatzen du, metodologia berarekin bere herrialde guztientzat, seme-alabarik gabeko ezkongabe baten zerga-ziria: errentaren gaineko zerga eta langilearen eta enpresaren kotizazioak, prestazioak kenduta, lan-kostuaren ehunekotan. {ocde_resumen[0]?.anio}an, batez besteko soldatarekin ({formatNumber(ocde_resumen[0]?.es_bruto, 0)} euro gordin Espainiarentzat, ELGAren arabera), Espainiako zerga-ziria % {formatNumber(ocde_resumen[0]?.es, 1)} izan zen, ELGAko batez besteko % {formatNumber(ocde_resumen[0]?.ocde, 1)}en aldean: Espainia {ocde_resumen[0]?.n_paises} herrialdetatik {ocde_resumen[0]?.puesto}. postuan dago. Soldata gordinaren ehunekotan, enpresaren kotizazioak % {formatNumber(ocde_resumen[0]?.es_emp, 1)} dira Espainian (ELGAko batez bestekoa: % {formatNumber(ocde_resumen[0]?.ocde_emp, 1)}), PFEZa % {formatNumber(ocde_resumen[0]?.es_irpf, 1)} (batez bestekoa: % {formatNumber(ocde_resumen[0]?.ocde_irpf, 1)}) eta langilearen kotizazioak % {formatNumber(ocde_resumen[0]?.es_trab, 1)} (batez bestekoa: % {formatNumber(ocde_resumen[0]?.ocde_trab, 1)}). Xehetasun gehiago: [Zergak](/eu/cuentas-publicas/impuestos).

<BarChart
    data={ocde_paises}
    x=pais
    y=cuna_fiscal_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Países de la UE': '#94a3b8', 'Otros países de la OCDE': '#cbd5e1'}}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Seme-alabarik gabeko ezkongabearen zerga-ziria batez besteko soldatarekin, lan-kostuaren %, {ocde_resumen[0]?.anio}"
/>

<LineChart
    data={ocde_serie}
    x=anio_txt
    y=cuna_fiscal_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="lan-kostuaren %"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Seme-alabarik gabeko ezkongabearen zerga-ziria batez besteko soldatarekin"
/>

<DataTable data={ocde_niveles} rows=all title="Zerga-ziria soldata-mailaren arabera, {ocde_resumen[0]?.anio} (lan-kostuaren %)">
    <Column id=nivel title="Soldata" />
    <Column id=bruto_es title="Gordina Espainian (€)" fmt='#,##0' />
    <Column id=es title="Espainia" fmt='0.0"%"' />
    <Column id=de title="Alemania" fmt='0.0"%"' />
    <Column id=fr title="Frantzia" fmt='0.0"%"' />
    <Column id=it title="Italia" fmt='0.0"%"' />
    <Column id=pt title="Portugal" fmt='0.0"%"' />
    <Column id=ocde title="ELGAko batez bestekoa" fmt='0.0"%"' />
</DataTable>

ELGAk ez du Europar Batasunaren batez bestekorik argitaratzen serie honetan. Espainiarako egiten duen kalkuluak batez besteko soldataren % {formatNumber(ocde_resumen[0]?.es_irpf, 1)}eko PFEZa ematen du; orrialde honetako kalkulagailuak oso antzeko emaitza ematen du soldata berarentzat (alderaketa metodoan dago).

## Gastatzean ordaintzen duzuna

```sql consumo_serie
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    pais,
    tipo_implicito_pct
FROM mother.nomina_tipo_consumo
WHERE tipo_implicito_pct IS NOT NULL
ORDER BY anio
```

```sql consumo_resumen
SELECT
    max(anio) AS anio,
    max(CASE WHEN cod_pais = 'ES' THEN tipo_implicito_pct END) AS es,
    max(CASE WHEN cod_pais = 'ES' THEN iva_consumo_pct END) AS es_iva,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN tipo_implicito_pct END) AS ue
FROM mother.nomina_tipo_consumo
WHERE anio = (SELECT max(anio) FROM mother.nomina_tipo_consumo WHERE cod_pais = 'ES' AND tipo_implicito_pct IS NOT NULL)
```

```sql hogares_tramos
SELECT tramo_ingresos, orden, gasto_uc_eur, gasto_hogar_eur, anio
FROM mother.nomina_gasto_hogares
WHERE anio = (SELECT max(anio) FROM mother.nomina_gasto_hogares) AND orden > 0
ORDER BY orden
```

BEZa eta zerga bereziak (erregaiak, alkohola, tabakoa, elektrizitatea...) ez dira nominan agertzen, baina soldata gastatzean ordaintzen dira. Kalkulagailuak bi urratsetan kalkulatzen ditu: antzeko diru-sarrera garbiak dituzten etxeen batez besteko gastua, INEren Familia Aurrekontuen Inkestaren arabera, eta zerga horiek etxeen kontsumoaren gainean duten tasa inplizitua, Eurostaten kontu nazionalen arabera. {consumo_resumen[0]?.anio}an, BEZa eta zerga bereziak Espainiako etxeen kontsumo-gastuaren % {formatNumber(consumo_resumen[0]?.es, 1)} ziren (BEZa bakarrik, % {formatNumber(consumo_resumen[0]?.es_iva, 1)}), EB-27ko % {formatNumber(consumo_resumen[0]?.ue, 1)}en aldean. Hurbilketa bat da: benetako tasa zertan gastatzen den araberakoa da (elikagaiek eta alokairuak gutxi edo ezer ez dute ordaintzen; erregaiek eta tabakoak, asko), eta BEZaren zati bat etxebizitza berrien erosketaren eta administrazioen gainean erortzen da, ez kontsumoaren gainean.

<LineChart
    data={consumo_serie}
    x=anio_txt
    y=tipo_implicito_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="etxeen kontsumoaren %"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="BEZa eta zerga bereziak, etxeen kontsumo-gastuaren %"
/>

<BarChart
    data={hogares_tramos}
    x=tramo_ingresos
    y=gasto_uc_eur
    sort=false
    yFmt='#,##0" €"'
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Kontsumo-unitateko urteko gastua, etxearen hileko diru-sarrera garbien arabera, {hogares_tramos[0]?.anio}"
/>

## Non dagoen zure soldata

```sql distribucion_serie
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    'Media' AS medida, salario_medio_eur_real AS eur_real, anio_base
FROM mother.nomina_salarios_distribucion WHERE cod = '00' AND sexo = 'Ambos sexos'
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR), 'Mediana', mediana_eur_real, anio_base
FROM mother.nomina_salarios_distribucion WHERE cod = '00' AND sexo = 'Ambos sexos'
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR), 'Percentil 10', percentil_10_eur_real, anio_base
FROM mother.nomina_salarios_distribucion WHERE cod = '00' AND sexo = 'Ambos sexos'
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR), 'Percentil 90', percentil_90_eur_real, anio_base
FROM mother.nomina_salarios_distribucion WHERE cod = '00' AND sexo = 'Ambos sexos'
ORDER BY 1
```

```sql distribucion_ccaa
SELECT nombre, salario_medio_eur, percentil_10_eur, percentil_25_eur, mediana_eur, percentil_75_eur, percentil_90_eur, anio
FROM mother.nomina_salarios_distribucion
WHERE sexo = 'Ambos sexos' AND anio = (SELECT max(anio) FROM mother.nomina_salarios_distribucion)
ORDER BY CASE WHEN cod = '00' THEN 0 ELSE 1 END, mediana_eur DESC
```

{distribucion_ccaa[0]?.anio}an, Espainiako soldatapekoen erdiek {formatNumber(distribucion_ccaa[0]?.mediana_eur, 0)} euro gordin baino gutxiago irabazi zuten urtean, eta batez bestekoa {formatNumber(distribucion_ccaa[0]?.salario_medio_eur, 0)} euro izan zen: batez bestekoa handiagoa da soldata altuek gora tiratzen dutelako. Gutxien irabazten duen % 10ek (asko, lanaldi partzialean edo urtearen zati batean) {formatNumber(distribucion_ccaa[0]?.percentil_10_eur, 0)} euro baino gutxiago kobratu zuen, eta gehien irabazten duen % 10ek {formatNumber(distribucion_ccaa[0]?.percentil_90_eur, 0)} euro baino gehiago. Seriea {distribucion_serie[0]?.anio_base}ko eurotan dago, inflazioa kenduta. Datu gehiago: [Soldatak](/eu/economia/salarios).

<LineChart
    data={distribucion_serie}
    x=anio_txt
    y=eur_real
    series=medida
    yFmt='#,##0" €"'
    yAxisTitle="{distribucion_serie[0]?.anio_base}ko euroak"
    colorPalette={['#1d4ed8', '#b91c1c', '#94a3b8', '#64748b']}
    title="Langile bakoitzeko urteko soldata gordina Espainian, {distribucion_serie[0]?.anio_base}ko euroak"
/>

<DataTable data={distribucion_ccaa} rows=all title="Langile bakoitzeko urteko soldata gordina, {distribucion_ccaa[0]?.anio} (euroak)">
    <Column id=nombre title="Lurraldea" />
    <Column id=percentil_10_eur title="10. pertzentila" fmt='#,##0' />
    <Column id=percentil_25_eur title="25. pertzentila" fmt='#,##0' />
    <Column id=mediana_eur title="Mediana" fmt='#,##0' />
    <Column id=salario_medio_eur title="Batez bestekoa" fmt='#,##0' />
    <Column id=percentil_75_eur title="75. pertzentila" fmt='#,##0' />
    <Column id=percentil_90_eur title="90. pertzentila" fmt='#,##0' />
</DataTable>

---

## Iturriak eta oharrak

- **PFEZaren eskalak, gutxienekoak eta murrizketak:** [AEAT, Errentaren eskuliburu praktikoa](https://sede.agenciatributaria.gob.es/Sede/ayuda/manuales-videos-folletos/manuales-practicos.html) ekitaldi bakoitzekoa (2022tik 2025era): 3. kapitulua (lan-etekinak lortzeagatiko murrizketa), 14. kapitulua (norberaren eta familiaren gutxienekoa), 15. kapitulua (estatuko eta autonomia-erkidegoetako eskalak) eta 18. kapitulua (2025eko lan-etekinak lortzeagatiko kenkaria).
- **Kotizazioak:** Gizarte Segurantzako kotizazioaren urteko aginduak ([PCM/244/2022](https://www.boe.es/buscar/act.php?id=BOE-A-2022-5063), [PCM/74/2023](https://www.boe.es/buscar/doc.php?id=BOE-A-2023-2472), [PJC/51/2024](https://www.boe.es/buscar/doc.php?id=BOE-A-2024-1691) eta [PJC/178/2025](https://www.boe.es/buscar/doc.php?id=BOE-A-2025-3780)): tasak, oinarri minimoa eta maximoa, belaunaldien arteko ekitate-mekanismoa eta elkartasun-kotizazioa.
- **Soldatak:** [INE, Soldata Egituraren Urteko Inkesta](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177025&menu=resultados&idp=1254735976596), 28191 taula (batez bestekoa eta pertzentilak erkidegoaren eta sexuaren arabera).
- **Etxeen gastua:** [INE, Familia Aurrekontuen Inkesta](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176806&menu=resultados&idp=1254735976608), 73795 taula (gastua etxearen hileko diru-sarrera garbien mailaren arabera).
- **Kontsumoaren gaineko zergak:** [Eurostat, gov_10a_taxag](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_taxag/default/table) (BEZa, D211, eta zerga bereziak eta kontsumo zehatzen gainekoak, D214A) eta [nama_10_fcs](https://ec.europa.eu/eurostat/databrowser/view/nama_10_fcs/default/table) (etxeen azken kontsumoa).
- **Nazioarteko zerga-ziria:** [ELGA, Taxing Wages](https://www.oecd.org/en/publications/taxing-wages_20725124.html) (OECD Data Explorer, batez besteko tasen alderaketa). CC BY 4.0 lizentzia.
- **Gastu publikoaren banaketa:** [Gastu publikoa](/eu/cuentas-publicas/gastos), administrazio publikoen funtzioen araberako sailkapena (COFOG).
- **Egileen lanketa:** nominaren kalkulua, soldataren, erkidegoaren eta urtearen araberako grafikoak, zeharkako zergen estimazioa eta funtzioen araberako banaketa SpainFactsenak dira, aurreko iturrietatik abiatuta. Hipotesiak: lan-etekinak errenta bakar gisa; kontratu mugagabea (kalkulagailuan aldi baterakoa aukeratzen ez bada); lan-istripuak % 1ean (bulegoak); kotizazioa urteko soldata hamabiz zatituta kalkulatzen da, oinarri maximoaren mugarekin, eta soldata oinarri minimora iristen ez bada, lanaldi partziala dela suposatzen da; kenkari autonomikorik gabe, ezta desgaitasunagatik, amatasunagatik edo familia ugariagatik ere; erakusten den PFEZa urtekoa da, ez hileko atxikipena, eta ez da kontuan hartzen aitortzeko betebeharraren muga. Ez dira kalkulatzen Euskadi eta Nafarroa (PFEZ forala), ezta Ceuta eta Melilla ere (% 60ko hobaria). Euro konstanteak INEren urteko batez besteko KPIarekin. Metodo osoa: `docs/elaboracion-propia/nomina.md`.
