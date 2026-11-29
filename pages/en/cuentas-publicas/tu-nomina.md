---
description: "Payslip calculator: labour cost, social security contributions, income tax (IRPF) and take-home pay by salary and region, how much you pay in VAT, what your taxes fund and how your salary compares with Spain's."
title: Your Payslip and Your Taxes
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
        title="Take-home pay of the median salary"
        value={salarios_tipo_resumen[1]?.neto}
        formattedValue="{formatNumber(salarios_tipo_resumen[1]?.neto, 0)} €"
        period="from {formatNumber(salarios_tipo_resumen[1]?.bruto, 0)} € gross · {salarios_tipo_resumen[1]?.anio} rules"
        direction="neutral"
        source="Own calculation"
        sparklineData={evolucion_mediana.map(d => ({...d, y: d.neto_real}))}
    />
    <KpiCard
        title="Tax wedge on the median salary"
        value={salarios_tipo_resumen[1]?.cuna}
        formattedValue="{formatNumber(salarios_tipo_resumen[1]?.cuna, 1)} %"
        period="of labour cost · {salarios_tipo_resumen[1]?.anio} rules"
        direction="neutral"
        source="Own calculation"
        sparklineData={evolucion_mediana.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
    <KpiCard
        title="Tax wedge on the average wage (OECD)"
        value={ocde_resumen[0]?.es}
        formattedValue="{formatNumber(ocde_resumen[0]?.es, 1)} %"
        period="{ocde_resumen[0]?.anio} · OECD average {formatNumber(ocde_resumen[0]?.ocde, 1)} %"
        direction="neutral"
        source="OECD"
        sparklineData={ocde_es.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
</Grid>

# 💶 Your payslip and your taxes

What a salary costs the employer, how much goes to Social Security contributions and personal income tax (IRPF), how much reaches your bank account and, roughly, how much you then pay in VAT and excise duties when you spend it. The calculator applies each year's official tax scales, allowances and rates to an employee and splits what they pay across the functions of public spending. It is our own calculation with simplified assumptions (employment income only, no regional tax credits): it gives an idea, but it does not replace the tax return or the Tax Agency's simulator.

## Calculate your payslip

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

## How much of each salary you keep

```sql lista_ccaa
SELECT DISTINCT cod_ccaa, ccaa
FROM mother.nomina_curva
ORDER BY ccaa
```

<Dropdown name=comunidad data={lista_ccaa} value=cod_ccaa label=ccaa title="Region" defaultValue="13" />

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

Own calculation with the {curva_hitos[0]?.anio} rules for a single employee on a permanent contract, under 65 and without children, living in {curva_hitos[0]?.ccaa}. With 15,000 euros gross a year, income tax and employee contributions take {formatNumber(curva_hitos[0]?.te15, 1)} % of the salary; with 30,000 euros, {formatNumber(curva_hitos[0]?.te30, 1)} %; with 60,000, {formatNumber(curva_hitos[0]?.te60, 1)} %, and with 150,000, {formatNumber(curva_hitos[0]?.te150, 1)} %. A gross salary of 30,000 euros costs the employer {formatNumber(curva_hitos[0]?.coste30, 0)} euros and leaves {formatNumber(curva_hitos[0]?.neto30, 0)} euros net. The tax wedge is the share of total labour cost that goes in taxes and contributions; above the maximum contribution base it stops rising and even falls, because contributions are capped.

<LineChart
    data={curva}
    x=salario_bruto_eur
    y=pct
    series=medida
    xFmt='#,##0" €"'
    yFmt='0"%"'
    xAxisTitle="Annual gross salary"
    yAxisTitle="%"
    colorPalette={['#b91c1c', '#1d4ed8', '#94a3b8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Taxes and contributions by salary in {curva_hitos[0]?.ccaa}, {curva_hitos[0]?.anio} rules"
/>

## The same salary in each region

```sql lista_salario_tipo
SELECT DISTINCT salario_tipo, orden
FROM mother.nomina_ccaa_salarios_tipo
ORDER BY orden
```

<Dropdown name=salario_tipo data={lista_salario_tipo} value=salario_tipo title="Salary" defaultValue="Mediana" order="orden" />

```sql ccaa_salario
SELECT ccaa, salario_bruto_eur, salario_neto_eur, irpf_eur, diferencia_neto_media_ccaa_eur,
       tipo_irpf_pct, cuna_fiscal_pct, anio, anio_salario
FROM mother.nomina_ccaa_salarios_tipo
WHERE salario_tipo = '${inputs.salario_tipo.value}'
ORDER BY salario_neto_eur DESC
```

The regional part of income tax varies from one autonomous community to another: each sets its own scale and some set their own personal and family allowances. The typical salaries are the 25th percentile ({formatNumber(salarios_tipo_resumen[0]?.bruto, 0)} euros), the median ({formatNumber(salarios_tipo_resumen[1]?.bruto, 0)} euros) and the 90th percentile ({formatNumber(salarios_tipo_resumen[2]?.bruto, 0)} euros) of annual gross pay in Spain in {salarios_tipo_resumen[0]?.anio_salario}, according to the INE Annual Wage Structure Survey, with the {salarios_tipo_resumen[0]?.anio} rules. With the median salary, take-home pay ranges from {formatNumber(salarios_tipo_resumen[1]?.neto_min, 0)} euros in {salarios_tipo_resumen[1]?.ccaa_min} to {formatNumber(salarios_tipo_resumen[1]?.neto_max, 0)} euros in {salarios_tipo_resumen[1]?.ccaa_max}; with the 90th percentile, from {formatNumber(salarios_tipo_resumen[2]?.neto_min, 0)} euros in {salarios_tipo_resumen[2]?.ccaa_min} to {formatNumber(salarios_tipo_resumen[2]?.neto_max, 0)} euros in {salarios_tipo_resumen[2]?.ccaa_max}. Regional tax credits (for rent, children, school expenses...) are not included and can change the result in each case. The Basque Country and Navarre have their own (foral) income tax and are not in the calculation.

<BarChart
    data={ccaa_salario}
    x=ccaa
    y=salario_neto_eur
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    yMin={Math.floor((ccaa_salario[ccaa_salario.length - 1]?.salario_neto_eur ?? 0) * 0.98 / 100) * 100}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Annual take-home pay from {formatNumber(ccaa_salario[0]?.salario_bruto_eur, 0)} € gross, {ccaa_salario[0]?.anio} rules"
/>

<DataTable data={ccaa_salario} rows=all>
    <Column id=ccaa title="Region" />
    <Column id=salario_neto_eur title="Annual net (€)" fmt='#,##0' />
    <Column id=diferencia_neto_media_ccaa_eur title="Vs. average (€)" fmt='+#,##0;-#,##0' contentType=delta />
    <Column id=irpf_eur title="Income tax (€)" fmt='#,##0' />
    <Column id=tipo_irpf_pct title="Income tax (% of gross)" fmt='0.0"%"' />
    <Column id=cuna_fiscal_pct title="Tax wedge" fmt='0.0"%"' />
</DataTable>

## The same real salary, year after year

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

Own calculation. To separate the effect of taxes from that of wages, each typical salary is fixed in {evolucion_hitos[0]?.anio_base} euros and converted to each year's euros with the CPI: the same purchasing power every year. Each year's rules are then applied and take-home pay is converted back to {evolucion_hitos[0]?.anio_base} euros. If the line falls, taxes and contributions take more of the same real salary: for example, because income tax brackets are not updated for inflation or because contributions rise. In {evolucion_hitos[0]?.ccaa}, the median salary ({formatNumber(evolucion_hitos[0]?.bruto_real, 0)} euros of {evolucion_hitos[0]?.anio_base}) left {formatNumber(evolucion_hitos[0]?.neto_ini, 0)} euros net under the {evolucion_hitos[0]?.ini} rules and {formatNumber(evolucion_hitos[0]?.neto_fin, 0)} under the {evolucion_hitos[0]?.fin} rules; income tax and employee contributions go from {formatNumber(evolucion_hitos[0]?.te_ini, 1)} % to {formatNumber(evolucion_hitos[0]?.te_fin, 1)} % of gross pay. The region is chosen above, in the chart by salary.

<LineChart
    data={evolucion}
    x=anio_txt
    y=tipo_efectivo_pct
    series=salario_tipo
    yFmt='0.0"%"'
    yAxisTitle="% of gross salary"
    startingAtZero={false}
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c']}
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
    title="Income tax and employee contributions on the same real salary in {evolucion[0]?.ccaa}"
/>

<LineChart
    data={evolucion}
    x=anio_txt
    y=salario_neto_eur_real
    series=salario_tipo
    yFmt='#,##0" €"'
    yAxisTitle="{evolucion[0]?.anio_base} euros"
    startingAtZero={false}
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c']}
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
    title="Take-home pay of the same real salary in {evolucion[0]?.ccaa}, {evolucion[0]?.anio_base} euros"
/>

## Spain compared with other countries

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

Every year the OECD calculates, with the same method for all its members, the tax wedge of a single person without children: income tax plus employee and employer contributions, minus cash benefits, as a percentage of labour cost. In {ocde_resumen[0]?.anio}, on the average wage ({formatNumber(ocde_resumen[0]?.es_bruto, 0)} euros gross for Spain according to the OECD), the wedge in Spain was {formatNumber(ocde_resumen[0]?.es, 1)} %, against an OECD average of {formatNumber(ocde_resumen[0]?.ocde, 1)} %: Spain ranks {ocde_resumen[0]?.puesto} out of {ocde_resumen[0]?.n_paises} countries. As a share of gross pay, employer contributions in Spain amount to {formatNumber(ocde_resumen[0]?.es_emp, 1)} % (OECD average: {formatNumber(ocde_resumen[0]?.ocde_emp, 1)} %), income tax to {formatNumber(ocde_resumen[0]?.es_irpf, 1)} % (average: {formatNumber(ocde_resumen[0]?.ocde_irpf, 1)} %) and employee contributions to {formatNumber(ocde_resumen[0]?.es_trab, 1)} % (average: {formatNumber(ocde_resumen[0]?.ocde_trab, 1)} %). More detail in [Taxes](/en/cuentas-publicas/impuestos).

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
    title="Tax wedge of a single person without children on the average wage, % of labour cost, {ocde_resumen[0]?.anio}"
/>

<LineChart
    data={ocde_serie}
    x=anio_txt
    y=cuna_fiscal_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% of labour cost"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Tax wedge of a single person without children on the average wage"
/>

<DataTable data={ocde_niveles} rows=all title="Tax wedge by wage level, {ocde_resumen[0]?.anio} (% of labour cost)">
    <Column id=nivel title="Wage" />
    <Column id=bruto_es title="Gross in Spain (€)" fmt='#,##0' />
    <Column id=es title="Spain" fmt='0.0"%"' />
    <Column id=de title="Germany" fmt='0.0"%"' />
    <Column id=fr title="France" fmt='0.0"%"' />
    <Column id=it title="Italy" fmt='0.0"%"' />
    <Column id=pt title="Portugal" fmt='0.0"%"' />
    <Column id=ocde title="OECD average" fmt='0.0"%"' />
</DataTable>

The OECD does not publish a European Union average in this series. Its calculation for Spain gives income tax of {formatNumber(ocde_resumen[0]?.es_irpf, 1)} % of the average wage; this page's calculator gives a very similar result for the same salary (the comparison is in the method).

## What you pay when you spend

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

VAT and excise duties (fuel, alcohol, tobacco, electricity...) do not appear on the payslip, but they are paid when the salary is spent. The calculator estimates them in two steps: the average spending of households with a similar net income, from the INE Household Budget Survey, and the implicit rate of those taxes on household consumption, from Eurostat's national accounts. In {consumo_resumen[0]?.anio}, VAT and excise duties were equivalent to {formatNumber(consumo_resumen[0]?.es, 1)} % of household consumption spending in Spain (VAT alone, {formatNumber(consumo_resumen[0]?.es_iva, 1)} %), against {formatNumber(consumo_resumen[0]?.ue, 1)} % in the EU-27. It is an approximation: the real rate depends on what the money is spent on (food and rent pay little or nothing; fuel and tobacco, a lot) and part of VAT falls on new housing and on public administrations, not on consumption.

<LineChart
    data={consumo_serie}
    x=anio_txt
    y=tipo_implicito_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% of household consumption"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="VAT and excise duties as % of household consumption spending"
/>

<BarChart
    data={hogares_tramos}
    x=tramo_ingresos
    y=gasto_uc_eur
    sort=false
    yFmt='#,##0" €"'
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Annual spending per consumption unit by the household's net monthly income, {hogares_tramos[0]?.anio}"
/>

## Where your salary stands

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

In {distribucion_ccaa[0]?.anio}, half of the employees in Spain earned less than {formatNumber(distribucion_ccaa[0]?.mediana_eur, 0)} euros gross a year and the average was {formatNumber(distribucion_ccaa[0]?.salario_medio_eur, 0)} euros: the average is higher because high salaries pull it up. The lowest-paid 10 % (many of them part-time or working part of the year) earned less than {formatNumber(distribucion_ccaa[0]?.percentil_10_eur, 0)} euros and the highest-paid 10 % more than {formatNumber(distribucion_ccaa[0]?.percentil_90_eur, 0)} euros. The series is in {distribucion_serie[0]?.anio_base} euros, adjusted for inflation. More data in [Wages](/en/economia/salarios).

<LineChart
    data={distribucion_serie}
    x=anio_txt
    y=eur_real
    series=medida
    yFmt='#,##0" €"'
    yAxisTitle="{distribucion_serie[0]?.anio_base} euros"
    colorPalette={['#1d4ed8', '#b91c1c', '#94a3b8', '#64748b']}
    title="Annual gross salary per worker in Spain, {distribucion_serie[0]?.anio_base} euros"
/>

<DataTable data={distribucion_ccaa} rows=all title="Annual gross salary per worker, {distribucion_ccaa[0]?.anio} (euros)">
    <Column id=nombre title="Territory" />
    <Column id=percentil_10_eur title="10th percentile" fmt='#,##0' />
    <Column id=percentil_25_eur title="25th percentile" fmt='#,##0' />
    <Column id=mediana_eur title="Median" fmt='#,##0' />
    <Column id=salario_medio_eur title="Average" fmt='#,##0' />
    <Column id=percentil_75_eur title="75th percentile" fmt='#,##0' />
    <Column id=percentil_90_eur title="90th percentile" fmt='#,##0' />
</DataTable>

---

## Sources and notes

- **Income tax scales, allowances and reductions:** [Tax Agency (AEAT), Practical Income Tax Manual](https://sede.agenciatributaria.gob.es/Sede/ayuda/manuales-videos-folletos/manuales-practicos.html) for each tax year (2022 to 2025): chapter 3 (reduction for employment income), chapter 14 (personal and family allowance), chapter 15 (state and regional scales) and chapter 18 (2025 credit for employment income).
- **Contributions:** annual Social Security contribution orders ([PCM/244/2022](https://www.boe.es/buscar/act.php?id=BOE-A-2022-5063), [PCM/74/2023](https://www.boe.es/buscar/doc.php?id=BOE-A-2023-2472), [PJC/51/2024](https://www.boe.es/buscar/doc.php?id=BOE-A-2024-1691) and [PJC/178/2025](https://www.boe.es/buscar/doc.php?id=BOE-A-2025-3780)): rates, minimum and maximum bases, intergenerational equity mechanism and solidarity contribution.
- **Wages:** [INE, Annual Wage Structure Survey](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177025&menu=resultados&idp=1254735976596), table 28191 (average and percentiles by region and sex).
- **Household spending:** [INE, Household Budget Survey](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176806&menu=resultados&idp=1254735976608), table 73795 (spending by the household's net monthly income).
- **Consumption taxes:** [Eurostat, gov_10a_taxag](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_taxag/default/table) (VAT, D211, and excise duties and taxes on specific consumption, D214A) and [nama_10_fcs](https://ec.europa.eu/eurostat/databrowser/view/nama_10_fcs/default/table) (household final consumption).
- **International tax wedge:** [OECD, Taxing Wages](https://www.oecd.org/en/publications/taxing-wages_20725124.html) (OECD Data Explorer, comparative average tax rates). Licence CC BY 4.0.
- **Breakdown of public spending:** [Public spending](/en/cuentas-publicas/gastos), classification of the functions of government (COFOG).
- **Own calculation:** the payslip calculation, the charts by salary, by region and by year, the estimate of indirect taxes and the breakdown by function are SpainFacts' own work based on the sources above. Assumptions: employment income only; permanent contract (unless a temporary one is chosen in the calculator); work accidents at 1 % (office work); contributions are calculated on the annual salary divided by twelve, capped at the maximum base, and if the salary is below the minimum base it is assumed to be part-time; no regional credits nor credits for disability, maternity or large families; the income tax shown is the annual tax, not the monthly withholding, and the threshold of the obligation to file a return is not taken into account. The Basque Country and Navarre (foral income tax) and Ceuta and Melilla (60 % tax credit) are not calculated. Constant euros with the INE annual average CPI. The full method is in `docs/elaboracion-propia/nomina.md`.
