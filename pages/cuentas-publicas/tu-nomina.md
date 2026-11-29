---
description: "Calcula tu nómina: coste laboral, cotizaciones, IRPF y salario neto según tu sueldo y comunidad, cuánto pagas en IVA, a qué se destinan tus impuestos y cómo se compara tu salario con el de España."
title: Tu nómina y tus impuestos
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import { formatNumber } from '../../../../../../src/lib/utils.js';
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import CalculadoraNomina from '../../../../../../src/lib/components/CalculadoraNomina.svelte';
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
        title="Neto del salario mediano"
        value={salarios_tipo_resumen[1]?.neto}
        formattedValue="{formatNumber(salarios_tipo_resumen[1]?.neto, 0)} €"
        period="de {formatNumber(salarios_tipo_resumen[1]?.bruto, 0)} € brutos · normativa {salarios_tipo_resumen[1]?.anio}"
        direction="neutral"
        source="Elaboración propia"
        sparklineData={evolucion_mediana.map(d => ({...d, y: d.neto_real}))}
    />
    <KpiCard
        title="Cuña fiscal del salario mediano"
        value={salarios_tipo_resumen[1]?.cuna}
        formattedValue="{formatNumber(salarios_tipo_resumen[1]?.cuna, 1)} %"
        period="del coste laboral · normativa {salarios_tipo_resumen[1]?.anio}"
        direction="neutral"
        source="Elaboración propia"
        sparklineData={evolucion_mediana.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
    <KpiCard
        title="Cuña fiscal del salario medio según la OCDE"
        value={ocde_resumen[0]?.es}
        formattedValue="{formatNumber(ocde_resumen[0]?.es, 1)} %"
        period="{ocde_resumen[0]?.anio} · media OCDE {formatNumber(ocde_resumen[0]?.ocde, 1)} %"
        direction="neutral"
        source="OCDE"
        sparklineData={ocde_es.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
</Grid>

# 💶 Tu nómina y tus impuestos

Cuánto cuesta un sueldo a la empresa, cuánto se va en cotizaciones a la Seguridad Social y en IRPF, cuánto llega a la cuenta y, aproximadamente, cuánto se paga después en IVA e impuestos especiales al gastarlo. La calculadora aplica las escalas, mínimos y tipos oficiales de cada año a un asalariado y reparte lo que paga entre las funciones del gasto público. Es una elaboración propia con supuestos simplificados (solo rendimientos del trabajo, sin deducciones autonómicas): sirve para hacerse una idea, no sustituye a la declaración ni al simulador de la Agencia Tributaria.

## Calcula tu nómina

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

## Cuánto se queda cada salario

```sql lista_ccaa
SELECT DISTINCT cod_ccaa, ccaa
FROM mother.nomina_curva
ORDER BY ccaa
```

<Dropdown name=comunidad data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunidad" defaultValue="13" />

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

Elaboración propia con la normativa de {curva_hitos[0]?.anio} para un asalariado indefinido, soltero, menor de 65 años y sin hijos que vive en {curva_hitos[0]?.ccaa}. Con 15.000 euros brutos al año, el IRPF y las cotizaciones del trabajador se llevan el {formatNumber(curva_hitos[0]?.te15, 1)} % del sueldo; con 30.000 euros, el {formatNumber(curva_hitos[0]?.te30, 1)} %; con 60.000, el {formatNumber(curva_hitos[0]?.te60, 1)} %, y con 150.000, el {formatNumber(curva_hitos[0]?.te150, 1)} %. Un sueldo de 30.000 euros brutos le cuesta a la empresa {formatNumber(curva_hitos[0]?.coste30, 0)} euros y deja {formatNumber(curva_hitos[0]?.neto30, 0)} euros netos. La cuña fiscal mide la parte del coste laboral total que se va en impuestos y cotizaciones; por encima de la base máxima de cotización deja de crecer y llega a bajar, porque las cotizaciones tienen tope.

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
    title="Impuestos y cotizaciones según el salario en {curva_hitos[0]?.ccaa}, normativa {curva_hitos[0]?.anio}"
/>

## El mismo salario en cada comunidad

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

La parte autonómica del IRPF cambia de una comunidad a otra: cada una fija su escala y algunas, sus mínimos personales y familiares. Los salarios tipo son el percentil 25 ({formatNumber(salarios_tipo_resumen[0]?.bruto, 0)} euros), la mediana ({formatNumber(salarios_tipo_resumen[1]?.bruto, 0)} euros) y el percentil 90 ({formatNumber(salarios_tipo_resumen[2]?.bruto, 0)} euros) del salario bruto anual en España en {salarios_tipo_resumen[0]?.anio_salario}, según la Encuesta Anual de Estructura Salarial del INE, con la normativa de {salarios_tipo_resumen[0]?.anio}. Con la mediana, el neto va de {formatNumber(salarios_tipo_resumen[1]?.neto_min, 0)} euros en {salarios_tipo_resumen[1]?.ccaa_min} a {formatNumber(salarios_tipo_resumen[1]?.neto_max, 0)} euros en {salarios_tipo_resumen[1]?.ccaa_max}; con el percentil 90, de {formatNumber(salarios_tipo_resumen[2]?.neto_min, 0)} euros en {salarios_tipo_resumen[2]?.ccaa_min} a {formatNumber(salarios_tipo_resumen[2]?.neto_max, 0)} euros en {salarios_tipo_resumen[2]?.ccaa_max}. No se incluyen las deducciones autonómicas (por alquiler, hijos, gastos educativos...), que pueden cambiar el resultado de cada caso. País Vasco y Navarra tienen su propio IRPF foral y no están en el cálculo.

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
    <Column id=ccaa title="Comunidad" />
    <Column id=salario_neto_eur title="Neto anual (€)" fmt='#,##0' />
    <Column id=diferencia_neto_media_ccaa_eur title="Frente a la media (€)" fmt='+#,##0;-#,##0' contentType=delta />
    <Column id=irpf_eur title="IRPF (€)" fmt='#,##0' />
    <Column id=tipo_irpf_pct title="IRPF (% del bruto)" fmt='0.0"%"' />
    <Column id=cuna_fiscal_pct title="Cuña fiscal" fmt='0.0"%"' />
</DataTable>

## El mismo salario real, año tras año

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

Elaboración propia. Para separar el efecto de los impuestos del de los sueldos, se fija cada salario tipo en euros de {evolucion_hitos[0]?.anio_base} y se pasa a euros de cada año con el IPC: es el mismo poder adquisitivo todos los años. Luego se aplica la normativa de ese año y el neto se vuelve a pasar a euros de {evolucion_hitos[0]?.anio_base}. Si la línea baja, los impuestos y cotizaciones se llevan más del mismo sueldo real: por ejemplo, porque los tramos del IRPF no se actualizan con la inflación o porque suben las cotizaciones. En {evolucion_hitos[0]?.ccaa}, el salario mediano ({formatNumber(evolucion_hitos[0]?.bruto_real, 0)} euros de {evolucion_hitos[0]?.anio_base}) dejaba {formatNumber(evolucion_hitos[0]?.neto_ini, 0)} euros netos con la normativa de {evolucion_hitos[0]?.ini} y {formatNumber(evolucion_hitos[0]?.neto_fin, 0)} con la de {evolucion_hitos[0]?.fin}; el IRPF y las cotizaciones del trabajador pasan del {formatNumber(evolucion_hitos[0]?.te_ini, 1)} % al {formatNumber(evolucion_hitos[0]?.te_fin, 1)} % del bruto. La comunidad se elige arriba, en la gráfica por salario.

<LineChart
    data={evolucion}
    x=anio_txt
    y=tipo_efectivo_pct
    series=salario_tipo
    yFmt='0.0"%"'
    yAxisTitle="% del salario bruto"
    startingAtZero={false}
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c']}
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
    title="IRPF y cotizaciones del trabajador sobre un mismo salario real en {evolucion[0]?.ccaa}"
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
    title="Salario neto de un mismo salario real en {evolucion[0]?.ccaa}, euros de {evolucion[0]?.anio_base}"
/>

## España frente a otros países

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

La OCDE calcula cada año, con la misma metodología para todos sus países, la cuña fiscal de un soltero sin hijos: impuesto sobre la renta y cotizaciones del trabajador y de la empresa, menos prestaciones, en porcentaje del coste laboral. En {ocde_resumen[0]?.anio}, con el salario medio ({formatNumber(ocde_resumen[0]?.es_bruto, 0)} euros brutos para España según la OCDE), la cuña en España fue del {formatNumber(ocde_resumen[0]?.es, 1)} %, frente al {formatNumber(ocde_resumen[0]?.ocde, 1)} % de media de la OCDE: España ocupa el puesto {ocde_resumen[0]?.puesto} de {ocde_resumen[0]?.n_paises} países. En porcentaje del salario bruto, las cotizaciones de la empresa suponen en España el {formatNumber(ocde_resumen[0]?.es_emp, 1)} % (media OCDE: {formatNumber(ocde_resumen[0]?.ocde_emp, 1)} %), el IRPF el {formatNumber(ocde_resumen[0]?.es_irpf, 1)} % (media: {formatNumber(ocde_resumen[0]?.ocde_irpf, 1)} %) y las cotizaciones del trabajador el {formatNumber(ocde_resumen[0]?.es_trab, 1)} % (media: {formatNumber(ocde_resumen[0]?.ocde_trab, 1)} %). Más detalle en [Impuestos](/cuentas-publicas/impuestos).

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
    title="Cuña fiscal del soltero sin hijos con el salario medio, % del coste laboral, {ocde_resumen[0]?.anio}"
/>

<LineChart
    data={ocde_serie}
    x=anio_txt
    y=cuna_fiscal_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% del coste laboral"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Cuña fiscal del soltero sin hijos con el salario medio"
/>

<DataTable data={ocde_niveles} rows=all title="Cuña fiscal según el nivel de salario, {ocde_resumen[0]?.anio} (% del coste laboral)">
    <Column id=nivel title="Salario" />
    <Column id=bruto_es title="Bruto en España (€)" fmt='#,##0' />
    <Column id=es title="España" fmt='0.0"%"' />
    <Column id=de title="Alemania" fmt='0.0"%"' />
    <Column id=fr title="Francia" fmt='0.0"%"' />
    <Column id=it title="Italia" fmt='0.0"%"' />
    <Column id=pt title="Portugal" fmt='0.0"%"' />
    <Column id=ocde title="Media OCDE" fmt='0.0"%"' />
</DataTable>

La OCDE no publica una media de la Unión Europea en esta serie. Su cálculo para España da un IRPF del {formatNumber(ocde_resumen[0]?.es_irpf, 1)} % del salario medio; la calculadora de esta página da un resultado muy parecido para ese mismo salario (la comparación está en el método).

## Lo que pagas al gastar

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

El IVA y los impuestos especiales (carburantes, alcohol, tabaco, electricidad...) no aparecen en la nómina, pero se pagan al gastar el sueldo. La calculadora los estima en dos pasos: el gasto medio de los hogares con unos ingresos netos parecidos, según la Encuesta de Presupuestos Familiares del INE, y el tipo implícito de esos impuestos sobre el consumo de los hogares, según las cuentas nacionales de Eurostat. En {consumo_resumen[0]?.anio}, el IVA y los impuestos especiales equivalían al {formatNumber(consumo_resumen[0]?.es, 1)} % del gasto en consumo de los hogares en España (el IVA solo, al {formatNumber(consumo_resumen[0]?.es_iva, 1)} %), frente al {formatNumber(consumo_resumen[0]?.ue, 1)} % en la UE-27. Es una aproximación: el tipo real depende de en qué se gaste (alimentos y alquiler pagan poco o nada; carburantes y tabaco, mucho) y parte del IVA recae sobre la compra de vivienda nueva y sobre las administraciones, no sobre el consumo.

<LineChart
    data={consumo_serie}
    x=anio_txt
    y=tipo_implicito_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% del consumo de los hogares"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="IVA e impuestos especiales en % del gasto en consumo de los hogares"
/>

<BarChart
    data={hogares_tramos}
    x=tramo_ingresos
    y=gasto_uc_eur
    sort=false
    yFmt='#,##0" €"'
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Gasto anual por unidad de consumo según los ingresos netos mensuales del hogar, {hogares_tramos[0]?.anio}"
/>

## Dónde está tu salario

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

En {distribucion_ccaa[0]?.anio}, la mitad de los asalariados de España ganó menos de {formatNumber(distribucion_ccaa[0]?.mediana_eur, 0)} euros brutos al año y la media fue de {formatNumber(distribucion_ccaa[0]?.salario_medio_eur, 0)} euros: la media es más alta porque los sueldos altos la tiran hacia arriba. El 10 % que menos gana (muchos, a tiempo parcial o parte del año) cobró menos de {formatNumber(distribucion_ccaa[0]?.percentil_10_eur, 0)} euros y el 10 % que más, más de {formatNumber(distribucion_ccaa[0]?.percentil_90_eur, 0)} euros. La serie está en euros de {distribucion_serie[0]?.anio_base}, descontada la inflación. Más datos en [Salarios](/economia/salarios).

<LineChart
    data={distribucion_serie}
    x=anio_txt
    y=eur_real
    series=medida
    yFmt='#,##0" €"'
    yAxisTitle="euros de {distribucion_serie[0]?.anio_base}"
    colorPalette={['#1d4ed8', '#b91c1c', '#94a3b8', '#64748b']}
    title="Salario bruto anual por trabajador en España, euros de {distribucion_serie[0]?.anio_base}"
/>

<DataTable data={distribucion_ccaa} rows=all title="Salario bruto anual por trabajador, {distribucion_ccaa[0]?.anio} (euros)">
    <Column id=nombre title="Territorio" />
    <Column id=percentil_10_eur title="Percentil 10" fmt='#,##0' />
    <Column id=percentil_25_eur title="Percentil 25" fmt='#,##0' />
    <Column id=mediana_eur title="Mediana" fmt='#,##0' />
    <Column id=salario_medio_eur title="Media" fmt='#,##0' />
    <Column id=percentil_75_eur title="Percentil 75" fmt='#,##0' />
    <Column id=percentil_90_eur title="Percentil 90" fmt='#,##0' />
</DataTable>

---

## Fuentes y notas

- **Escalas, mínimos y reducciones del IRPF:** [AEAT, Manual práctico de Renta](https://sede.agenciatributaria.gob.es/Sede/ayuda/manuales-videos-folletos/manuales-practicos.html) de cada ejercicio (2022 a 2025): capítulo 3 (reducción por obtención de rendimientos del trabajo), capítulo 14 (mínimo personal y familiar), capítulo 15 (escalas estatal y autonómicas) y capítulo 18 (deducción por obtención de rendimientos del trabajo de 2025).
- **Cotizaciones:** Órdenes anuales de cotización a la Seguridad Social ([PCM/244/2022](https://www.boe.es/buscar/act.php?id=BOE-A-2022-5063), [PCM/74/2023](https://www.boe.es/buscar/doc.php?id=BOE-A-2023-2472), [PJC/51/2024](https://www.boe.es/buscar/doc.php?id=BOE-A-2024-1691) y [PJC/178/2025](https://www.boe.es/buscar/doc.php?id=BOE-A-2025-3780)): tipos, bases mínima y máxima, mecanismo de equidad intergeneracional y cotización de solidaridad.
- **Salarios:** [INE, Encuesta Anual de Estructura Salarial](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177025&menu=resultados&idp=1254735976596), tabla 28191 (media y percentiles por comunidad y sexo).
- **Gasto de los hogares:** [INE, Encuesta de Presupuestos Familiares](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176806&menu=resultados&idp=1254735976608), tabla 73795 (gasto por nivel de ingresos mensuales netos del hogar).
- **Impuestos sobre el consumo:** [Eurostat, gov_10a_taxag](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_taxag/default/table) (IVA, D211, e impuestos especiales y sobre consumos concretos, D214A) y [nama_10_fcs](https://ec.europa.eu/eurostat/databrowser/view/nama_10_fcs/default/table) (consumo final de los hogares).
- **Cuña fiscal internacional:** [OCDE, Taxing Wages](https://www.oecd.org/en/publications/taxing-wages_20725124.html) (OECD Data Explorer, comparativa de tipos medios). Licencia CC BY 4.0.
- **Reparto del gasto público:** [Gasto público](/cuentas-publicas/gastos), clasificación por funciones (COFOG) de las administraciones públicas.
- **Elaboración propia:** el cálculo de la nómina, las gráficas por salario, por comunidad y por año, la estimación de los impuestos indirectos y el reparto por funciones son de SpainFacts a partir de las fuentes anteriores. Supuestos: rendimientos del trabajo como única renta; contrato indefinido (salvo que se elija temporal en la calculadora); accidentes de trabajo al 1 % (oficinas); la cotización se calcula sobre el salario anual entre doce con el tope de la base máxima y, si el salario no llega a la base mínima, se supone que es a tiempo parcial; sin deducciones autonómicas ni por discapacidad, maternidad o familia numerosa; el IRPF que se muestra es el anual, no la retención mensual, y no se tiene en cuenta el límite de la obligación de declarar. No se calculan País Vasco y Navarra (IRPF foral) ni Ceuta y Melilla (bonificación del 60 %). Euros constantes con el IPC medio anual del INE. El método completo está en `docs/elaboracion-propia/nomina.md`.
