---
description: "Calcula a túa nómina: custo laboral, cotizacións, IRPF e salario neto segundo o teu soldo e comunidade, canto pagas de IVE, a que se destinan os teus impostos e como se compara o teu salario co de España."
title: A túa nómina e os teus impostos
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
        title="Neto do salario mediano"
        value={salarios_tipo_resumen[1]?.neto}
        formattedValue="{formatNumber(salarios_tipo_resumen[1]?.neto, 0)} €"
        period="de {formatNumber(salarios_tipo_resumen[1]?.bruto, 0)} € brutos · normativa {salarios_tipo_resumen[1]?.anio}"
        direction="neutral"
        source="Elaboración propia"
        sparklineData={evolucion_mediana.map(d => ({...d, y: d.neto_real}))}
    />
    <KpiCard
        title="Cuña fiscal do salario mediano"
        value={salarios_tipo_resumen[1]?.cuna}
        formattedValue="{formatNumber(salarios_tipo_resumen[1]?.cuna, 1)} %"
        period="do custo laboral · normativa {salarios_tipo_resumen[1]?.anio}"
        direction="neutral"
        source="Elaboración propia"
        sparklineData={evolucion_mediana.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
    <KpiCard
        title="Cuña fiscal do salario medio segundo a OCDE"
        value={ocde_resumen[0]?.es}
        formattedValue="{formatNumber(ocde_resumen[0]?.es, 1)} %"
        period="{ocde_resumen[0]?.anio} · media OCDE {formatNumber(ocde_resumen[0]?.ocde, 1)} %"
        direction="neutral"
        source="OCDE"
        sparklineData={ocde_es.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
</Grid>

# 💶 A túa nómina e os teus impostos

Canto lle custa un soldo á empresa, canto se vai en cotizacións á Seguridade Social e en IRPF, canto chega á conta e, aproximadamente, canto se paga despois en IVE e impostos especiais ao gastalo. A calculadora aplica as escalas, mínimos e tipos oficiais de cada ano a un asalariado e reparte o que paga entre as funcións do gasto público. É unha elaboración propia con supostos simplificados (só rendementos do traballo, sen deducións autonómicas): serve para facerse unha idea, non substitúe a declaración nin o simulador da Axencia Tributaria.

## Calcula a túa nómina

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

## Canto queda de cada salario

```sql lista_ccaa
SELECT DISTINCT cod_ccaa, ccaa
FROM mother.nomina_curva
ORDER BY ccaa
```

<Dropdown name=comunidad data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunidade" defaultValue="13" />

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

Elaboración propia coa normativa de {curva_hitos[0]?.anio} para un asalariado indefinido, solteiro, menor de 65 anos e sen fillos que vive en {curva_hitos[0]?.ccaa}. Con 15.000 euros brutos ao ano, o IRPF e as cotizacións do traballador levan o {formatNumber(curva_hitos[0]?.te15, 1)} % do soldo; con 30.000 euros, o {formatNumber(curva_hitos[0]?.te30, 1)} %; con 60.000, o {formatNumber(curva_hitos[0]?.te60, 1)} %, e con 150.000, o {formatNumber(curva_hitos[0]?.te150, 1)} %. Un soldo de 30.000 euros brutos cústalle á empresa {formatNumber(curva_hitos[0]?.coste30, 0)} euros e deixa {formatNumber(curva_hitos[0]?.neto30, 0)} euros netos. A cuña fiscal mide a parte do custo laboral total que se vai en impostos e cotizacións; por riba da base máxima de cotización deixa de medrar e mesmo baixa, porque as cotizacións teñen teito.

<LineChart
    data={curva}
    x=salario_bruto_eur
    y=pct
    series=medida
    xFmt='#,##0" €"'
    yFmt='0"%"'
    xAxisTitle="Salario bruto anual"
    yAxisTitle="%"
    colorPalette={['#b91c1c', '#1d4ed8', '#94a3b8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Impostos e cotizacións segundo o salario en {curva_hitos[0]?.ccaa}, normativa {curva_hitos[0]?.anio}"
/>

## O mesmo salario en cada comunidade

```sql lista_salario_tipo
SELECT DISTINCT salario_tipo, orden
FROM mother.nomina_ccaa_salarios_tipo
ORDER BY orden
```

<Dropdown name=salario_tipo data={lista_salario_tipo} value=salario_tipo title="Salario" defaultValue="Mediana" order="orden" />

```sql ccaa_salario
SELECT ccaa, salario_bruto_eur, salario_neto_eur, irpf_eur, diferencia_neto_media_ccaa_eur,
       tipo_irpf_pct, cuna_fiscal_pct, anio, anio_salario
FROM mother.nomina_ccaa_salarios_tipo
WHERE salario_tipo = '${inputs.salario_tipo.value}'
ORDER BY salario_neto_eur DESC
```

A parte autonómica do IRPF cambia dunha comunidade a outra: cada unha fixa a súa escala e algunhas, os seus mínimos persoais e familiares. Os salarios tipo son o percentil 25 ({formatNumber(salarios_tipo_resumen[0]?.bruto, 0)} euros), a mediana ({formatNumber(salarios_tipo_resumen[1]?.bruto, 0)} euros) e o percentil 90 ({formatNumber(salarios_tipo_resumen[2]?.bruto, 0)} euros) do salario bruto anual en España en {salarios_tipo_resumen[0]?.anio_salario}, segundo a Enquisa Anual de Estrutura Salarial do INE, coa normativa de {salarios_tipo_resumen[0]?.anio}. Coa mediana, o neto vai de {formatNumber(salarios_tipo_resumen[1]?.neto_min, 0)} euros en {salarios_tipo_resumen[1]?.ccaa_min} a {formatNumber(salarios_tipo_resumen[1]?.neto_max, 0)} euros en {salarios_tipo_resumen[1]?.ccaa_max}; co percentil 90, de {formatNumber(salarios_tipo_resumen[2]?.neto_min, 0)} euros en {salarios_tipo_resumen[2]?.ccaa_min} a {formatNumber(salarios_tipo_resumen[2]?.neto_max, 0)} euros en {salarios_tipo_resumen[2]?.ccaa_max}. Non se inclúen as deducións autonómicas (por aluguer, fillos, gastos educativos...), que poden cambiar o resultado de cada caso. O País Vasco e Navarra teñen o seu propio IRPF foral e non están no cálculo.

<BarChart
    data={ccaa_salario}
    x=ccaa
    y=salario_neto_eur
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    yMin={Math.floor((ccaa_salario[ccaa_salario.length - 1]?.salario_neto_eur ?? 0) * 0.98 / 100) * 100}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Salario neto anual de {formatNumber(ccaa_salario[0]?.salario_bruto_eur, 0)} € brutos, normativa {ccaa_salario[0]?.anio}"
/>

<DataTable data={ccaa_salario} rows=all>
    <Column id=ccaa title="Comunidade" />
    <Column id=salario_neto_eur title="Neto anual (€)" fmt='#,##0' />
    <Column id=diferencia_neto_media_ccaa_eur title="Fronte á media (€)" fmt='+#,##0;-#,##0' contentType=delta />
    <Column id=irpf_eur title="IRPF (€)" fmt='#,##0' />
    <Column id=tipo_irpf_pct title="IRPF (% do bruto)" fmt='0.0"%"' />
    <Column id=cuna_fiscal_pct title="Cuña fiscal" fmt='0.0"%"' />
</DataTable>

## O mesmo salario real, ano tras ano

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

Elaboración propia. Para separar o efecto dos impostos do dos soldos, fíxase cada salario tipo en euros de {evolucion_hitos[0]?.anio_base} e pásase a euros de cada ano co IPC: é o mesmo poder adquisitivo todos os anos. Despois aplícase a normativa dese ano e o neto vólvese pasar a euros de {evolucion_hitos[0]?.anio_base}. Se a liña baixa, os impostos e cotizacións levan máis do mesmo soldo real: por exemplo, porque os tramos do IRPF non se actualizan coa inflación ou porque soben as cotizacións. En {evolucion_hitos[0]?.ccaa}, o salario mediano ({formatNumber(evolucion_hitos[0]?.bruto_real, 0)} euros de {evolucion_hitos[0]?.anio_base}) deixaba {formatNumber(evolucion_hitos[0]?.neto_ini, 0)} euros netos coa normativa de {evolucion_hitos[0]?.ini} e {formatNumber(evolucion_hitos[0]?.neto_fin, 0)} coa de {evolucion_hitos[0]?.fin}; o IRPF e as cotizacións do traballador pasan do {formatNumber(evolucion_hitos[0]?.te_ini, 1)} % ao {formatNumber(evolucion_hitos[0]?.te_fin, 1)} % do bruto. A comunidade escóllese arriba, na gráfica por salario.

<LineChart
    data={evolucion}
    x=anio_txt
    y=tipo_efectivo_pct
    series=salario_tipo
    yFmt='0.0"%"'
    yAxisTitle="% do salario bruto"
    startingAtZero={false}
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c']}
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
    title="IRPF e cotizacións do traballador sobre un mesmo salario real en {evolucion[0]?.ccaa}"
/>

<LineChart
    data={evolucion}
    x=anio_txt
    y=salario_neto_eur_real
    series=salario_tipo
    yFmt='#,##0" €"'
    yAxisTitle="euros de {evolucion[0]?.anio_base}"
    startingAtZero={false}
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c']}
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
    title="Salario neto dun mesmo salario real en {evolucion[0]?.ccaa}, euros de {evolucion[0]?.anio_base}"
/>

## España fronte a outros países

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

A OCDE calcula cada ano, coa mesma metodoloxía para todos os seus países, a cuña fiscal dun solteiro sen fillos: imposto sobre a renda e cotizacións do traballador e da empresa, menos prestacións, en porcentaxe do custo laboral. En {ocde_resumen[0]?.anio}, co salario medio ({formatNumber(ocde_resumen[0]?.es_bruto, 0)} euros brutos para España segundo a OCDE), a cuña en España foi do {formatNumber(ocde_resumen[0]?.es, 1)} %, fronte ao {formatNumber(ocde_resumen[0]?.ocde, 1)} % de media da OCDE: España ocupa o posto {ocde_resumen[0]?.puesto} de {ocde_resumen[0]?.n_paises} países. En porcentaxe do salario bruto, as cotizacións da empresa supoñen en España o {formatNumber(ocde_resumen[0]?.es_emp, 1)} % (media OCDE: {formatNumber(ocde_resumen[0]?.ocde_emp, 1)} %), o IRPF o {formatNumber(ocde_resumen[0]?.es_irpf, 1)} % (media: {formatNumber(ocde_resumen[0]?.ocde_irpf, 1)} %) e as cotizacións do traballador o {formatNumber(ocde_resumen[0]?.es_trab, 1)} % (media: {formatNumber(ocde_resumen[0]?.ocde_trab, 1)} %). Máis detalle en [Impostos](/gl/cuentas-publicas/impuestos).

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
    title="Cuña fiscal do solteiro sen fillos co salario medio, % do custo laboral, {ocde_resumen[0]?.anio}"
/>

<LineChart
    data={ocde_serie}
    x=anio_txt
    y=cuna_fiscal_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% do custo laboral"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Cuña fiscal do solteiro sen fillos co salario medio"
/>

<DataTable data={ocde_niveles} rows=all title="Cuña fiscal segundo o nivel de salario, {ocde_resumen[0]?.anio} (% do custo laboral)">
    <Column id=nivel title="Salario" />
    <Column id=bruto_es title="Bruto en España (€)" fmt='#,##0' />
    <Column id=es title="España" fmt='0.0"%"' />
    <Column id=de title="Alemaña" fmt='0.0"%"' />
    <Column id=fr title="Francia" fmt='0.0"%"' />
    <Column id=it title="Italia" fmt='0.0"%"' />
    <Column id=pt title="Portugal" fmt='0.0"%"' />
    <Column id=ocde title="Media OCDE" fmt='0.0"%"' />
</DataTable>

A OCDE non publica unha media da Unión Europea nesta serie. O seu cálculo para España dá un IRPF do {formatNumber(ocde_resumen[0]?.es_irpf, 1)} % do salario medio; a calculadora desta páxina dá un resultado moi parecido para ese mesmo salario (a comparación está no método).

## O que pagas ao gastar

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

O IVE e os impostos especiais (carburantes, alcohol, tabaco, electricidade...) non aparecen na nómina, pero páganse ao gastar o soldo. A calculadora estímaos en dous pasos: o gasto medio dos fogares cuns ingresos netos parecidos, segundo a Enquisa de Orzamentos Familiares do INE, e o tipo implícito deses impostos sobre o consumo dos fogares, segundo as contas nacionais de Eurostat. En {consumo_resumen[0]?.anio}, o IVE e os impostos especiais equivalían ao {formatNumber(consumo_resumen[0]?.es, 1)} % do gasto en consumo dos fogares en España (o IVE só, ao {formatNumber(consumo_resumen[0]?.es_iva, 1)} %), fronte ao {formatNumber(consumo_resumen[0]?.ue, 1)} % na UE-27. É unha aproximación: o tipo real depende de en que se gaste (alimentos e aluguer pagan pouco ou nada; carburantes e tabaco, moito) e parte do IVE recae sobre a compra de vivenda nova e sobre as administracións, non sobre o consumo.

<LineChart
    data={consumo_serie}
    x=anio_txt
    y=tipo_implicito_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% do consumo dos fogares"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="IVE e impostos especiais en % do gasto en consumo dos fogares"
/>

<BarChart
    data={hogares_tramos}
    x=tramo_ingresos
    y=gasto_uc_eur
    sort=false
    yFmt='#,##0" €"'
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Gasto anual por unidade de consumo segundo os ingresos netos mensuais do fogar, {hogares_tramos[0]?.anio}"
/>

## Onde está o teu salario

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

En {distribucion_ccaa[0]?.anio}, a metade dos asalariados de España gañou menos de {formatNumber(distribucion_ccaa[0]?.mediana_eur, 0)} euros brutos ao ano e a media foi de {formatNumber(distribucion_ccaa[0]?.salario_medio_eur, 0)} euros: a media é máis alta porque os soldos altos tiran dela cara arriba. O 10 % que menos gaña (moitos, a tempo parcial ou parte do ano) cobrou menos de {formatNumber(distribucion_ccaa[0]?.percentil_10_eur, 0)} euros e o 10 % que máis, máis de {formatNumber(distribucion_ccaa[0]?.percentil_90_eur, 0)} euros. A serie está en euros de {distribucion_serie[0]?.anio_base}, descontada a inflación. Máis datos en [Salarios](/gl/economia/salarios).

<LineChart
    data={distribucion_serie}
    x=anio_txt
    y=eur_real
    series=medida
    yFmt='#,##0" €"'
    yAxisTitle="euros de {distribucion_serie[0]?.anio_base}"
    colorPalette={['#1d4ed8', '#b91c1c', '#94a3b8', '#64748b']}
    title="Salario bruto anual por traballador en España, euros de {distribucion_serie[0]?.anio_base}"
/>

<DataTable data={distribucion_ccaa} rows=all title="Salario bruto anual por traballador, {distribucion_ccaa[0]?.anio} (euros)">
    <Column id=nombre title="Territorio" />
    <Column id=percentil_10_eur title="Percentil 10" fmt='#,##0' />
    <Column id=percentil_25_eur title="Percentil 25" fmt='#,##0' />
    <Column id=mediana_eur title="Mediana" fmt='#,##0' />
    <Column id=salario_medio_eur title="Media" fmt='#,##0' />
    <Column id=percentil_75_eur title="Percentil 75" fmt='#,##0' />
    <Column id=percentil_90_eur title="Percentil 90" fmt='#,##0' />
</DataTable>

---

## Fontes e notas

- **Escalas, mínimos e reducións do IRPF:** [AEAT, Manual práctico de Renda](https://sede.agenciatributaria.gob.es/Sede/ayuda/manuales-videos-folletos/manuales-practicos.html) de cada exercicio (2022 a 2025): capítulo 3 (redución por obtención de rendementos do traballo), capítulo 14 (mínimo persoal e familiar), capítulo 15 (escalas estatal e autonómicas) e capítulo 18 (dedución por obtención de rendementos do traballo de 2025).
- **Cotizacións:** ordes anuais de cotización á Seguridade Social ([PCM/244/2022](https://www.boe.es/buscar/act.php?id=BOE-A-2022-5063), [PCM/74/2023](https://www.boe.es/buscar/doc.php?id=BOE-A-2023-2472), [PJC/51/2024](https://www.boe.es/buscar/doc.php?id=BOE-A-2024-1691) e [PJC/178/2025](https://www.boe.es/buscar/doc.php?id=BOE-A-2025-3780)): tipos, bases mínima e máxima, mecanismo de equidade interxeracional e cotización de solidariedade.
- **Salarios:** [INE, Enquisa Anual de Estrutura Salarial](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177025&menu=resultados&idp=1254735976596), táboa 28191 (media e percentís por comunidade e sexo).
- **Gasto dos fogares:** [INE, Enquisa de Orzamentos Familiares](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176806&menu=resultados&idp=1254735976608), táboa 73795 (gasto por nivel de ingresos mensuais netos do fogar).
- **Impostos sobre o consumo:** [Eurostat, gov_10a_taxag](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_taxag/default/table) (IVE, D211, e impostos especiais e sobre consumos concretos, D214A) e [nama_10_fcs](https://ec.europa.eu/eurostat/databrowser/view/nama_10_fcs/default/table) (consumo final dos fogares).
- **Cuña fiscal internacional:** [OCDE, Taxing Wages](https://www.oecd.org/en/publications/taxing-wages_20725124.html) (OECD Data Explorer, comparativa de tipos medios). Licenza CC BY 4.0.
- **Reparto do gasto público:** [Gasto público](/gl/cuentas-publicas/gastos), clasificación por funcións (COFOG) das administracións públicas.
- **Elaboración propia:** o cálculo da nómina, as gráficas por salario, por comunidade e por ano, a estimación dos impostos indirectos e o reparto por funcións son de SpainFacts a partir das fontes anteriores. Supostos: rendementos do traballo como única renda; contrato indefinido (salvo que se escolla temporal na calculadora); accidentes de traballo ao 1 % (oficinas); a cotización calcúlase sobre o salario anual entre doce co teito da base máxima e, se o salario non chega á base mínima, suponse que é a tempo parcial; sen deducións autonómicas nin por discapacidade, maternidade ou familia numerosa; o IRPF que se mostra é o anual, non a retención mensual, e non se ten en conta o límite da obriga de declarar. Non se calculan o País Vasco e Navarra (IRPF foral) nin Ceuta e Melilla (bonificación do 60 %). Euros constantes co IPC medio anual do INE. O método completo está en `docs/elaboracion-propia/nomina.md`.
