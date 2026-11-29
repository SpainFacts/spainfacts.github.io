---
description: "Calcula la teva nòmina: cost laboral, cotitzacions, IRPF i salari net segons el teu sou i comunitat, quant pagues d'IVA, a què es destinen els teus impostos i com es compara el teu salari amb el d'Espanya."
title: La teva nòmina i els teus impostos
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
        title="Net del salari medià"
        value={salarios_tipo_resumen[1]?.neto}
        formattedValue="{formatNumber(salarios_tipo_resumen[1]?.neto, 0)} €"
        period="de {formatNumber(salarios_tipo_resumen[1]?.bruto, 0)} € bruts · normativa {salarios_tipo_resumen[1]?.anio}"
        direction="neutral"
        source="Elaboració pròpia"
        sparklineData={evolucion_mediana.map(d => ({...d, y: d.neto_real}))}
    />
    <KpiCard
        title="Falca fiscal del salari medià"
        value={salarios_tipo_resumen[1]?.cuna}
        formattedValue="{formatNumber(salarios_tipo_resumen[1]?.cuna, 1)} %"
        period="del cost laboral · normativa {salarios_tipo_resumen[1]?.anio}"
        direction="neutral"
        source="Elaboració pròpia"
        sparklineData={evolucion_mediana.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
    <KpiCard
        title="Falca fiscal del salari mitjà segons l'OCDE"
        value={ocde_resumen[0]?.es}
        formattedValue="{formatNumber(ocde_resumen[0]?.es, 1)} %"
        period="{ocde_resumen[0]?.anio} · mitjana OCDE {formatNumber(ocde_resumen[0]?.ocde, 1)} %"
        direction="neutral"
        source="OCDE"
        sparklineData={ocde_es.map(d => ({...d, y: d.cuna_fiscal_pct}))}
    />
</Grid>

# 💶 La teva nòmina i els teus impostos

Quant costa un sou a l'empresa, quant se'n va en cotitzacions a la Seguretat Social i en IRPF, quant arriba al compte i, aproximadament, quant es paga després en IVA i impostos especials en gastar-lo. La calculadora aplica les escales, els mínims i els tipus oficials de cada any a un assalariat i reparteix el que paga entre les funcions de la despesa pública. És una elaboració pròpia amb supòsits simplificats (només rendiments del treball, sense deduccions autonòmiques): serveix per fer-se'n una idea, no substitueix la declaració ni el simulador de l'Agència Tributària.

## Calcula la teva nòmina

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

## Quant es queda cada salari

```sql lista_ccaa
SELECT DISTINCT cod_ccaa, ccaa
FROM mother.nomina_curva
ORDER BY ccaa
```

<Dropdown name=comunidad data={lista_ccaa} value=cod_ccaa label=ccaa title="Comunitat" defaultValue="13" />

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

Elaboració pròpia amb la normativa de {curva_hitos[0]?.anio} per a un assalariat indefinit, solter, menor de 65 anys i sense fills que viu a {curva_hitos[0]?.ccaa}. Amb 15.000 euros bruts l'any, l'IRPF i les cotitzacions del treballador s'emporten el {formatNumber(curva_hitos[0]?.te15, 1)} % del sou; amb 30.000 euros, el {formatNumber(curva_hitos[0]?.te30, 1)} %; amb 60.000, el {formatNumber(curva_hitos[0]?.te60, 1)} %, i amb 150.000, el {formatNumber(curva_hitos[0]?.te150, 1)} %. Un sou de 30.000 euros bruts costa a l'empresa {formatNumber(curva_hitos[0]?.coste30, 0)} euros i deixa {formatNumber(curva_hitos[0]?.neto30, 0)} euros nets. La falca fiscal mesura la part del cost laboral total que se'n va en impostos i cotitzacions; per sobre de la base màxima de cotització deixa de créixer i fins i tot baixa, perquè les cotitzacions tenen límit.

<LineChart
    data={curva}
    x=salario_bruto_eur
    y=pct
    series=medida
    xFmt='#,##0" €"'
    yFmt='0"%"'
    xAxisTitle="Salari brut anual"
    yAxisTitle="%"
    colorPalette={['#b91c1c', '#1d4ed8', '#94a3b8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Impostos i cotitzacions segons el salari a {curva_hitos[0]?.ccaa}, normativa {curva_hitos[0]?.anio}"
/>

## El mateix salari a cada comunitat

```sql lista_salario_tipo
SELECT DISTINCT salario_tipo, orden
FROM mother.nomina_ccaa_salarios_tipo
ORDER BY orden
```

<Dropdown name=salario_tipo data={lista_salario_tipo} value=salario_tipo title="Salari" defaultValue="Mediana" order="orden" />

```sql ccaa_salario
SELECT ccaa, salario_bruto_eur, salario_neto_eur, irpf_eur, diferencia_neto_media_ccaa_eur,
       tipo_irpf_pct, cuna_fiscal_pct, anio, anio_salario
FROM mother.nomina_ccaa_salarios_tipo
WHERE salario_tipo = '${inputs.salario_tipo.value}'
ORDER BY salario_neto_eur DESC
```

La part autonòmica de l'IRPF canvia d'una comunitat a una altra: cadascuna fixa la seva escala i algunes, els seus mínims personals i familiars. Els salaris tipus són el percentil 25 ({formatNumber(salarios_tipo_resumen[0]?.bruto, 0)} euros), la mediana ({formatNumber(salarios_tipo_resumen[1]?.bruto, 0)} euros) i el percentil 90 ({formatNumber(salarios_tipo_resumen[2]?.bruto, 0)} euros) del salari brut anual a Espanya el {salarios_tipo_resumen[0]?.anio_salario}, segons l'Enquesta Anual d'Estructura Salarial de l'INE, amb la normativa de {salarios_tipo_resumen[0]?.anio}. Amb la mediana, el net va de {formatNumber(salarios_tipo_resumen[1]?.neto_min, 0)} euros a {salarios_tipo_resumen[1]?.ccaa_min} a {formatNumber(salarios_tipo_resumen[1]?.neto_max, 0)} euros a {salarios_tipo_resumen[1]?.ccaa_max}; amb el percentil 90, de {formatNumber(salarios_tipo_resumen[2]?.neto_min, 0)} euros a {salarios_tipo_resumen[2]?.ccaa_min} a {formatNumber(salarios_tipo_resumen[2]?.neto_max, 0)} euros a {salarios_tipo_resumen[2]?.ccaa_max}. No s'hi inclouen les deduccions autonòmiques (per lloguer, fills, despeses educatives...), que poden canviar el resultat de cada cas. El País Basc i Navarra tenen el seu propi IRPF foral i no són al càlcul.

<BarChart
    data={ccaa_salario}
    x=ccaa
    y=salario_neto_eur
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    yMin={Math.floor((ccaa_salario[ccaa_salario.length - 1]?.salario_neto_eur ?? 0) * 0.98 / 100) * 100}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Salari net anual de {formatNumber(ccaa_salario[0]?.salario_bruto_eur, 0)} € bruts, normativa {ccaa_salario[0]?.anio}"
/>

<DataTable data={ccaa_salario} rows=all>
    <Column id=ccaa title="Comunitat" />
    <Column id=salario_neto_eur title="Net anual (€)" fmt='#,##0' />
    <Column id=diferencia_neto_media_ccaa_eur title="Respecte a la mitjana (€)" fmt='+#,##0;-#,##0' contentType=delta />
    <Column id=irpf_eur title="IRPF (€)" fmt='#,##0' />
    <Column id=tipo_irpf_pct title="IRPF (% del brut)" fmt='0.0"%"' />
    <Column id=cuna_fiscal_pct title="Falca fiscal" fmt='0.0"%"' />
</DataTable>

## El mateix salari real, any rere any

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

Elaboració pròpia. Per separar l'efecte dels impostos del dels sous, es fixa cada salari tipus en euros de {evolucion_hitos[0]?.anio_base} i es passa a euros de cada any amb l'IPC: és el mateix poder adquisitiu tots els anys. Després s'aplica la normativa d'aquell any i el net es torna a passar a euros de {evolucion_hitos[0]?.anio_base}. Si la línia baixa, els impostos i les cotitzacions s'emporten més del mateix sou real: per exemple, perquè els trams de l'IRPF no s'actualitzen amb la inflació o perquè pugen les cotitzacions. A {evolucion_hitos[0]?.ccaa}, el salari medià ({formatNumber(evolucion_hitos[0]?.bruto_real, 0)} euros de {evolucion_hitos[0]?.anio_base}) deixava {formatNumber(evolucion_hitos[0]?.neto_ini, 0)} euros nets amb la normativa de {evolucion_hitos[0]?.ini} i {formatNumber(evolucion_hitos[0]?.neto_fin, 0)} amb la de {evolucion_hitos[0]?.fin}; l'IRPF i les cotitzacions del treballador passen del {formatNumber(evolucion_hitos[0]?.te_ini, 1)} % al {formatNumber(evolucion_hitos[0]?.te_fin, 1)} % del brut. La comunitat es tria a dalt, al gràfic per salari.

<LineChart
    data={evolucion}
    x=anio_txt
    y=tipo_efectivo_pct
    series=salario_tipo
    yFmt='0.0"%"'
    yAxisTitle="% del salari brut"
    startingAtZero={false}
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c']}
    echartsOptions={{ eventos: { ccaa: inputs.comunidad.value } }}
    title="IRPF i cotitzacions del treballador sobre un mateix salari real a {evolucion[0]?.ccaa}"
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
    title="Salari net d'un mateix salari real a {evolucion[0]?.ccaa}, euros de {evolucion[0]?.anio_base}"
/>

## Espanya davant d'altres països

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

L'OCDE calcula cada any, amb la mateixa metodologia per a tots els seus països, la falca fiscal d'un solter sense fills: impost sobre la renda i cotitzacions del treballador i de l'empresa, menys prestacions, en percentatge del cost laboral. El {ocde_resumen[0]?.anio}, amb el salari mitjà ({formatNumber(ocde_resumen[0]?.es_bruto, 0)} euros bruts per a Espanya segons l'OCDE), la falca a Espanya va ser del {formatNumber(ocde_resumen[0]?.es, 1)} %, davant del {formatNumber(ocde_resumen[0]?.ocde, 1)} % de mitjana de l'OCDE: Espanya ocupa el lloc {ocde_resumen[0]?.puesto} de {ocde_resumen[0]?.n_paises} països. En percentatge del salari brut, les cotitzacions de l'empresa suposen a Espanya el {formatNumber(ocde_resumen[0]?.es_emp, 1)} % (mitjana OCDE: {formatNumber(ocde_resumen[0]?.ocde_emp, 1)} %), l'IRPF el {formatNumber(ocde_resumen[0]?.es_irpf, 1)} % (mitjana: {formatNumber(ocde_resumen[0]?.ocde_irpf, 1)} %) i les cotitzacions del treballador el {formatNumber(ocde_resumen[0]?.es_trab, 1)} % (mitjana: {formatNumber(ocde_resumen[0]?.ocde_trab, 1)} %). Més detall a [Impostos](/ca/cuentas-publicas/impuestos).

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
    title="Falca fiscal del solter sense fills amb el salari mitjà, % del cost laboral, {ocde_resumen[0]?.anio}"
/>

<LineChart
    data={ocde_serie}
    x=anio_txt
    y=cuna_fiscal_pct
    series=pais
    yFmt='0"%"'
    yAxisTitle="% del cost laboral"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media OCDE': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="Falca fiscal del solter sense fills amb el salari mitjà"
/>

<DataTable data={ocde_niveles} rows=all title="Falca fiscal segons el nivell de salari, {ocde_resumen[0]?.anio} (% del cost laboral)">
    <Column id=nivel title="Salari" />
    <Column id=bruto_es title="Brut a Espanya (€)" fmt='#,##0' />
    <Column id=es title="Espanya" fmt='0.0"%"' />
    <Column id=de title="Alemanya" fmt='0.0"%"' />
    <Column id=fr title="França" fmt='0.0"%"' />
    <Column id=it title="Itàlia" fmt='0.0"%"' />
    <Column id=pt title="Portugal" fmt='0.0"%"' />
    <Column id=ocde title="Mitjana OCDE" fmt='0.0"%"' />
</DataTable>

L'OCDE no publica una mitjana de la Unió Europea en aquesta sèrie. El seu càlcul per a Espanya dona un IRPF del {formatNumber(ocde_resumen[0]?.es_irpf, 1)} % del salari mitjà; la calculadora d'aquesta pàgina dona un resultat molt semblant per a aquest mateix salari (la comparació és al mètode).

## El que pagues en gastar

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

L'IVA i els impostos especials (carburants, alcohol, tabac, electricitat...) no apareixen a la nòmina, però es paguen en gastar el sou. La calculadora els estima en dos passos: la despesa mitjana de les llars amb uns ingressos nets semblants, segons l'Enquesta de Pressupostos Familiars de l'INE, i el tipus implícit d'aquests impostos sobre el consum de les llars, segons els comptes nacionals d'Eurostat. El {consumo_resumen[0]?.anio}, l'IVA i els impostos especials equivalien al {formatNumber(consumo_resumen[0]?.es, 1)} % de la despesa en consum de les llars a Espanya (l'IVA sol, al {formatNumber(consumo_resumen[0]?.es_iva, 1)} %), davant del {formatNumber(consumo_resumen[0]?.ue, 1)} % a la UE-27. És una aproximació: el tipus real depèn d'en què es gasti (aliments i lloguer paguen poc o res; carburants i tabac, molt) i part de l'IVA recau sobre la compra d'habitatge nou i sobre les administracions, no sobre el consum.

<LineChart
    data={consumo_serie}
    x=anio_txt
    y=tipo_implicito_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% del consum de les llars"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Unión Europea (27)': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#cbd5e1', 'Italia': '#64748b', 'Portugal': '#f59e0b'}}
    title="IVA i impostos especials en % de la despesa en consum de les llars"
/>

<BarChart
    data={hogares_tramos}
    x=tramo_ingresos
    y=gasto_uc_eur
    sort=false
    yFmt='#,##0" €"'
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Despesa anual per unitat de consum segons els ingressos nets mensuals de la llar, {hogares_tramos[0]?.anio}"
/>

## On és el teu salari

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

El {distribucion_ccaa[0]?.anio}, la meitat dels assalariats d'Espanya va guanyar menys de {formatNumber(distribucion_ccaa[0]?.mediana_eur, 0)} euros bruts l'any i la mitjana va ser de {formatNumber(distribucion_ccaa[0]?.salario_medio_eur, 0)} euros: la mitjana és més alta perquè els sous alts l'estiren cap amunt. El 10 % que menys guanya (molts, a temps parcial o part de l'any) va cobrar menys de {formatNumber(distribucion_ccaa[0]?.percentil_10_eur, 0)} euros i el 10 % que més, més de {formatNumber(distribucion_ccaa[0]?.percentil_90_eur, 0)} euros. La sèrie és en euros de {distribucion_serie[0]?.anio_base}, descomptada la inflació. Més dades a [Salaris](/ca/economia/salarios).

<LineChart
    data={distribucion_serie}
    x=anio_txt
    y=eur_real
    series=medida
    yFmt='#,##0" €"'
    yAxisTitle="euros de {distribucion_serie[0]?.anio_base}"
    colorPalette={['#1d4ed8', '#b91c1c', '#94a3b8', '#64748b']}
    title="Salari brut anual per treballador a Espanya, euros de {distribucion_serie[0]?.anio_base}"
/>

<DataTable data={distribucion_ccaa} rows=all title="Salari brut anual per treballador, {distribucion_ccaa[0]?.anio} (euros)">
    <Column id=nombre title="Territori" />
    <Column id=percentil_10_eur title="Percentil 10" fmt='#,##0' />
    <Column id=percentil_25_eur title="Percentil 25" fmt='#,##0' />
    <Column id=mediana_eur title="Mediana" fmt='#,##0' />
    <Column id=salario_medio_eur title="Mitjana" fmt='#,##0' />
    <Column id=percentil_75_eur title="Percentil 75" fmt='#,##0' />
    <Column id=percentil_90_eur title="Percentil 90" fmt='#,##0' />
</DataTable>

---

## Fonts i notes

- **Escales, mínims i reduccions de l'IRPF:** [AEAT, Manual pràctic de Renda](https://sede.agenciatributaria.gob.es/Sede/ayuda/manuales-videos-folletos/manuales-practicos.html) de cada exercici (2022 a 2025): capítol 3 (reducció per obtenció de rendiments del treball), capítol 14 (mínim personal i familiar), capítol 15 (escales estatal i autonòmiques) i capítol 18 (deducció per obtenció de rendiments del treball del 2025).
- **Cotitzacions:** ordres anuals de cotització a la Seguretat Social ([PCM/244/2022](https://www.boe.es/buscar/act.php?id=BOE-A-2022-5063), [PCM/74/2023](https://www.boe.es/buscar/doc.php?id=BOE-A-2023-2472), [PJC/51/2024](https://www.boe.es/buscar/doc.php?id=BOE-A-2024-1691) i [PJC/178/2025](https://www.boe.es/buscar/doc.php?id=BOE-A-2025-3780)): tipus, bases mínima i màxima, mecanisme d'equitat intergeneracional i cotització de solidaritat.
- **Salaris:** [INE, Enquesta Anual d'Estructura Salarial](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177025&menu=resultados&idp=1254735976596), taula 28191 (mitjana i percentils per comunitat i sexe).
- **Despesa de les llars:** [INE, Enquesta de Pressupostos Familiars](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176806&menu=resultados&idp=1254735976608), taula 73795 (despesa per nivell d'ingressos mensuals nets de la llar).
- **Impostos sobre el consum:** [Eurostat, gov_10a_taxag](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_taxag/default/table) (IVA, D211, i impostos especials i sobre consums concrets, D214A) i [nama_10_fcs](https://ec.europa.eu/eurostat/databrowser/view/nama_10_fcs/default/table) (consum final de les llars).
- **Falca fiscal internacional:** [OCDE, Taxing Wages](https://www.oecd.org/en/publications/taxing-wages_20725124.html) (OECD Data Explorer, comparativa de tipus mitjans). Llicència CC BY 4.0.
- **Repartiment de la despesa pública:** [Despesa pública](/ca/cuentas-publicas/gastos), classificació per funcions (COFOG) de les administracions públiques.
- **Elaboració pròpia:** el càlcul de la nòmina, els gràfics per salari, per comunitat i per any, l'estimació dels impostos indirectes i el repartiment per funcions són de SpainFacts a partir de les fonts anteriors. Supòsits: rendiments del treball com a única renda; contracte indefinit (tret que es triï temporal a la calculadora); accidents de treball a l'1 % (oficines); la cotització es calcula sobre el salari anual entre dotze amb el límit de la base màxima i, si el salari no arriba a la base mínima, se suposa que és a temps parcial; sense deduccions autonòmiques ni per discapacitat, maternitat o família nombrosa; l'IRPF que es mostra és l'anual, no la retenció mensual, i no es té en compte el límit de l'obligació de declarar. No es calculen el País Basc i Navarra (IRPF foral) ni Ceuta i Melilla (bonificació del 60 %). Euros constants amb l'IPC mitjà anual de l'INE. El mètode complet és a `docs/elaboracion-propia/nomina.md`.
