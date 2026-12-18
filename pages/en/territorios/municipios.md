---
title: Municipalities
description: "Look up any municipality in Spain: population, town council accounts and comparison with municipalities of a similar size."
i18n_origen: 6613940e15cf
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import FichaMunicipio from '../../../../../../../src/lib/components/FichaMunicipio.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import BuscadorMunicipio from '../../../../../../../src/lib/components/BuscadorMunicipio.svelte';
    import MapaBarrios from '../../../../../../../src/lib/components/MapaBarrios.svelte';
    import { formatNumber, formatCompact } from '../../../../../../../src/lib/utils.js';
    import { etiquetaSuelo, etiquetasSuelo, puntosPorTextura, celdasMunicipio } from '../../../../../../../src/lib/suelos.js';
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import { idiomaDeRuta } from '../../../../../../../src/lib/i18n.js';
    import { page as paginaActual } from '$app/stores';
    $: idioma = idiomaDeRuta($paginaActual.url.pathname);
    $: suelo_toda = Array.from(suelo_mun ?? []).find((d) => d.cultivo === 'Toda la superficie agraria');
    $: suelo_prov = Array.from(suelo_ref ?? []).find((d) => d.nivel === 'provincia');
    $: suelo_esp = Array.from(suelo_ref ?? []).find((d) => d.nivel === 'pais');
    // Celdas de 250 m del municipio (fichero estático, ver tools/geo/suelos250.py)
    let celdas = [];
    $: cargarCeldas(suelo_toda?.cod_mun);
    function cargarCeldas(cod) {
        if (!cod) { celdas = []; return; }
        celdasMunicipio(cod).then((f) => { if (suelo_toda?.cod_mun === cod) celdas = f; });
    }
</script>

```sql lista_municipios
SELECT m.cod_mun, CASE WHEN m.cod_mun = '15030' THEN 'A Coruña' ELSE m.municipio END AS municipio, p.nombre AS provincia, m.poblacion
FROM mother.poblacion_municipios m
LEFT JOIN mother.territorios p ON p.nivel = 'provincia' AND p.cod = m.cod_prov
WHERE m.anio = (SELECT max(anio) FROM mother.poblacion_municipios)
ORDER BY m.poblacion DESC
```

# Municipality data

Search for a municipality to explore its data and share its profile.

<BuscadorMunicipio opciones={lista_municipios} name="municipio" defecto="28079" listo={mun[0]?.cod_mun} />

```sql mun
SELECT
    m.cod_mun, CASE WHEN m.cod_mun = '15030' THEN 'A Coruña' ELSE m.municipio END AS municipio, m.poblacion, m.anio,
    p.nombre AS provincia, '/en' || p.ruta AS provincia_ruta,
    c.nombre AS ccaa, '/en' || c.ruta AS ccaa_ruta
FROM mother.poblacion_municipios m
LEFT JOIN mother.territorios p ON p.nivel = 'provincia' AND p.cod = m.cod_prov
LEFT JOIN mother.territorios c ON c.nivel = 'ccaa' AND c.cod = m.cod_ccaa
WHERE m.cod_mun = '${inputs.municipio}'
  AND m.anio = (SELECT max(anio) FROM mother.poblacion_municipios)
```

```sql base
-- Año de los euros constantes (último año completo de IPC)
SELECT max(anio_base) AS anio_base FROM mother.deflactor
```

```sql serie_poblacion
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS fecha, poblacion AS valor
FROM mother.poblacion_municipios
WHERE cod_mun = '${inputs.municipio}'
ORDER BY anio
```

```sql poblacion_contexto
WITH actual AS (
    SELECT poblacion FROM mother.poblacion_municipios
    WHERE cod_mun = '${inputs.municipio}' AND anio = (SELECT max(anio) FROM mother.poblacion_municipios)
),
antes AS (
    SELECT poblacion FROM mother.poblacion_municipios
    WHERE cod_mun = '${inputs.municipio}' AND anio = (SELECT min(anio) FROM mother.poblacion_municipios WHERE anio >= (SELECT max(anio) - 10 FROM mother.poblacion_municipios))
),
ranking AS (
    SELECT cod_mun, rank() OVER (ORDER BY poblacion DESC) AS puesto
    FROM mother.poblacion_municipios
    WHERE anio = (SELECT max(anio) FROM mother.poblacion_municipios)
)
SELECT
    100.0 * ((SELECT poblacion FROM actual) - (SELECT poblacion FROM antes)) / nullif((SELECT poblacion FROM antes), 0) AS crecimiento_10,
    (SELECT puesto FROM ranking WHERE cod_mun = '${inputs.municipio}') AS puesto
```

## {mun[0]?.municipio ?? '…'}

<p class="text-sm text-gray-500"><a href={mun[0]?.provincia_ruta}>{mun[0]?.provincia ?? '…'}</a> · <a href={mun[0]?.ccaa_ruta}>{mun[0]?.ccaa ?? '…'}</a></p>

{#if inputs.municipio === '34120'}

<p class="mb-4 mt-2"><strong>Notable person:</strong> Jonatan.</p>

{:else if inputs.municipio === '15030'}

<p class="mb-4 mt-2"><strong>Notable person:</strong> Anabel.</p>

{/if}

<div class="sf-municipio-resumen not-prose">
    <KpiCard
        title="Population"
        value={mun[0]?.poblacion}
        formattedValue={formatNumber(mun[0]?.poblacion, 0)}
        unit="people"
        period="1 January {mun[0]?.anio ?? '…'}"
        source="INE – Municipal Register"
        sparklineData={serie_poblacion}
    />
    <KpiCard
        title="Change over 10 years"
        value={poblacion_contexto[0]?.crecimiento_10}
        formattedValue={formatNumber(poblacion_contexto[0]?.crecimiento_10, 1)}
        unit="%"
        direction="positive-up"
        sparklineData={serie_poblacion.slice(-10)}
        chartUnit="hab."
        chartMultiplier={1}
    />
    <KpiCard
        title="Rank in Spain by population"
        value={poblacion_contexto[0]?.puesto}
        formattedValue="No. {formatNumber(poblacion_contexto[0]?.puesto, 0)}"
        period="out of {formatNumber(lista_municipios.length, 0)} municipalities"
    />
</div>

<FichaMunicipio municipio={mun[0]} opciones={lista_municipios}
    disponibles={[cuentas_ultimo.length > 0, tr_obl.length > 0, renta_mun.length > 0 || paro_mun.length > 0, barrios_renta.length > 1 || barrios_elecciones.length > 0, tur_vut_mun.length > 0 && tur_vut_mun.slice(-1)[0]?.viviendas != null, !!suelo_toda, true, alcalde.length > 0 && elec_mun_gen.length > 0, alcalde.length > 0, true]} />

<span id="poblacion"></span>

<LineChart
    data={serie_poblacion}
    x=fecha
    y=valor
    yFmt=num0
    title="Population on 1 January (Municipal Register)"
    lineColor="#1d4ed8"
/>

```sql cuentas_serie
-- Serie del municipio junto a la mediana de los municipios de su mismo tramo de
-- población ese año (mediana por habitante: no la distorsionan las ciudades grandes).
-- Las columnas _real están en euros constantes del último año completo (deflactor).
WITH mia AS (
    SELECT *, tramo_poblacion AS tramo
    FROM mother.municipios_cuentas_serie
    WHERE cod_mun = '${inputs.municipio}'
)
SELECT
    make_date(CAST(m.anio AS INTEGER), 1, 1) AS fecha,
    m.anio, m.provisional, m.tiene_datos, m.tramo,
    m.gasto_hab, m.ingreso_hab, m.gastos_total, m.ingresos_total, m.saldo_no_financiero,
    t.gasto_hab_mediana AS gasto_hab_tramo,
    t.ingreso_hab_mediana AS ingreso_hab_tramo,
    t.n_municipios AS municipios_tramo,
    m.gasto_hab_real,
    m.ingreso_hab_real,
    m.saldo_hab_real,
    t.gasto_hab_mediana * f.factor AS gasto_hab_tramo_real,
    t.ingreso_hab_mediana * f.factor AS ingreso_hab_tramo_real,
    f.factor
FROM mia m
LEFT JOIN mother.municipios_cuentas_medias t
  ON t.anio = m.anio AND t.tramo_poblacion = m.tramo
LEFT JOIN mother.deflactor f ON f.anio = CAST(m.anio AS INTEGER)
ORDER BY m.anio
```

```sql cuentas_ultimo
SELECT * FROM ${cuentas_serie}
WHERE tiene_datos
ORDER BY provisional ASC, anio DESC
LIMIT 1
```

```sql cuentas_grafico
SELECT fecha, 'Este municipio' AS serie, gasto_hab_real AS euros FROM ${cuentas_serie} WHERE tiene_datos
UNION ALL
SELECT fecha, 'Mediana de municipios de su tamaño', gasto_hab_tramo_real FROM ${cuentas_serie}
ORDER BY fecha
```

```sql areas
-- Gasto por áreas del último año definitivo con datos, por habitante, frente a la mediana del tramo
-- (en euros constantes del último año completo)
WITH anio AS (SELECT max(anio) AS anio FROM ${cuentas_serie} WHERE tiene_datos AND NOT provisional),
defl AS (SELECT coalesce(max(factor), 1) AS factor FROM mother.deflactor WHERE anio = (SELECT CAST(anio AS INTEGER) FROM anio)),
mia AS (
    SELECT * FROM mother.municipios_cuentas
    WHERE cod_mun = '${inputs.municipio}' AND anio = (SELECT anio FROM anio)
),
tramo AS (
    SELECT t.* FROM mother.municipios_cuentas_medias t
    WHERE t.anio = (SELECT anio FROM anio)
      AND t.tramo_poblacion = (SELECT tramo FROM ${cuentas_serie} WHERE anio = (SELECT anio FROM anio))
)
SELECT area, este * (SELECT factor FROM defl) AS este, mediana * (SELECT factor FROM defl) AS mediana FROM (
    SELECT 'Deuda pública' AS area, 1 AS orden, m.gasto_area_0 / m.poblacion AS este, t.gasto_area_0_hab_mediana AS mediana FROM mia m, tramo t
    UNION ALL SELECT 'Servicios públicos básicos', 2, m.gasto_area_1 / m.poblacion, t.gasto_area_1_hab_mediana FROM mia m, tramo t
    UNION ALL SELECT 'Protección y promoción social', 3, m.gasto_area_2 / m.poblacion, t.gasto_area_2_hab_mediana FROM mia m, tramo t
    UNION ALL SELECT 'Bienes públicos preferentes', 4, m.gasto_area_3 / m.poblacion, t.gasto_area_3_hab_mediana FROM mia m, tramo t
    UNION ALL SELECT 'Actuaciones económicas', 5, m.gasto_area_4 / m.poblacion, t.gasto_area_4_hab_mediana FROM mia m, tramo t
    UNION ALL SELECT 'Actuaciones de carácter general', 6, m.gasto_area_9 / m.poblacion, t.gasto_area_9_hab_mediana FROM mia m, tramo t
)
ORDER BY orden
```

```sql areas_grafico
SELECT area, 'Este municipio' AS serie, este AS euros FROM ${areas}
UNION ALL
SELECT area, 'Mediana de su tramo', mediana FROM ${areas}
```

```sql politicas_mun
-- Gasto por políticas (último año con clasificación por programas) frente a la
-- mediana de los municipios del mismo tramo de población que la informan.
-- Importes por habitante en euros constantes del último año completo.
WITH anio AS (SELECT max(anio) AS anio FROM mother.municipios_politicas),
pob AS (
    SELECT cod_mun, tramo_orden AS tramo
    FROM mother.municipios_cuentas_serie
    WHERE anio = (SELECT anio FROM anio)
),
todas AS (
    SELECT p.cod_mun, p.cod_politica, p.politica_nombre, p.importe, p.importe_hab_real AS hab, b.tramo
    FROM mother.municipios_politicas p
    JOIN pob b USING (cod_mun)
    WHERE p.anio = (SELECT anio FROM anio)
),
mediana AS (
    SELECT tramo, cod_politica, median(hab) AS mediana_hab
    FROM todas GROUP BY ALL
)
SELECT
    t.politica_nombre AS politica,
    t.importe,
    t.hab AS por_habitante,
    m.mediana_hab AS mediana_tramo,
    100.0 * (t.hab - m.mediana_hab) / nullif(m.mediana_hab, 0) AS dif_pct,
    t.importe / sum(t.importe) OVER () AS peso,
    (SELECT anio FROM anio) AS anio
FROM todas t
JOIN mediana m USING (tramo, cod_politica)
WHERE t.cod_mun = '${inputs.municipio}' AND t.importe > 0
ORDER BY t.importe DESC
```

```sql personal_ayto
-- Gasto de personal (capítulo 1) del último año definitivo con datos, frente a
-- la mediana por habitante de los municipios de su mismo tramo de población
-- (por habitante en euros constantes del último año completo)
WITH anio AS (SELECT max(anio) AS anio FROM ${cuentas_serie} WHERE tiene_datos AND NOT provisional),
defl AS (SELECT coalesce(max(factor), 1) AS factor FROM mother.deflactor WHERE anio = (SELECT CAST(anio AS INTEGER) FROM anio)),
todos AS (
    SELECT cod_mun, poblacion, gastos_c1, gastos_total,
        CASE
            WHEN poblacion < 1000 THEN 1 WHEN poblacion < 5000 THEN 2 WHEN poblacion < 20000 THEN 3
            WHEN poblacion < 50000 THEN 4 WHEN poblacion < 100000 THEN 5 WHEN poblacion < 500000 THEN 6 ELSE 7
        END AS tramo
    FROM mother.municipios_cuentas
    WHERE anio = (SELECT anio FROM anio) AND tiene_datos AND NOT provisional AND poblacion > 0
)
SELECT
    (SELECT anio FROM anio) AS anio,
    m.gastos_c1,
    m.gastos_c1 / m.poblacion * (SELECT factor FROM defl) AS por_habitante,
    m.gastos_c1 / nullif(m.gastos_total, 0) AS peso,
    (SELECT median(t.gastos_c1 / t.poblacion) FROM todos t WHERE t.tramo = m.tramo) * (SELECT factor FROM defl) AS mediana_tramo
FROM todos m
WHERE m.cod_mun = '${inputs.municipio}'
```

```sql deuda_ayto
-- Deuda por habitante en euros constantes (el modelo ya trae población y deflactor)
SELECT
    fecha,
    deuda_eur,
    deuda_eur_hab_real
FROM mother.local_deuda_municipio
WHERE cod_mun = '${inputs.municipio}' AND deuda_eur_hab_real IS NOT NULL
ORDER BY fecha
```

<span id="cuentas"></span>

## Town council accounts

{#if cuentas_ultimo.length > 0}

{#if cuentas_ultimo[0].anio < cuentas_serie.filter(r => !r.provisional).slice(-1)[0]?.anio}

<div class="not-prose rounded-lg border border-amber-300 bg-amber-50 dark:bg-amber-950/40 dark:border-amber-700 p-3 my-3 text-sm text-amber-900 dark:text-amber-200">
The latest available data is from <b>{cuentas_ultimo[0]?.anio ?? '…'}</b>: since then this town council has not submitted its budget outturn to the Ministry of Finance, so the figures may be well out of date.
</div>

{/if}

Outturn of the town council budget (what was actually collected and spent, not what was budgeted). To make the comparison fair, it is set against the **median of municipalities in the same population band** ({cuentas_ultimo[0]?.tramo ?? '…'} inhabitants). Amounts are **per person** and **adjusted for inflation**, in {base[0]?.anio_base ?? '…'} euros.

<Grid cols=3>
    <KpiCard
        title="Spending per person"
        value={cuentas_ultimo[0]?.gasto_hab_real}
        formattedValue={formatNumber(cuentas_ultimo[0]?.gasto_hab_real, 0)}
        unit="€"
        period="Median for its band: €{formatNumber(cuentas_ultimo[0]?.gasto_hab_tramo_real, 0)} · {cuentas_ultimo[0]?.anio ?? '…'}{cuentas_ultimo[0]?.provisional ? ' (provisional)' : ''}, in {base[0]?.anio_base ?? '…'} euros"
        source="Ministry of Finance"
        sparklineData={cuentas_serie.filter(r => r.tiene_datos && r.gasto_hab_real != null && r.anio <= cuentas_ultimo[0]?.anio).map(r => ({anio: r.anio, valor: r.gasto_hab_real}))}
    />
    <KpiCard
        title="Revenue per person"
        value={cuentas_ultimo[0]?.ingreso_hab_real}
        formattedValue={formatNumber(cuentas_ultimo[0]?.ingreso_hab_real, 0)}
        unit="€"
        period="Median for its band: €{formatNumber(cuentas_ultimo[0]?.ingreso_hab_tramo_real, 0)} · in {base[0]?.anio_base ?? '…'} euros"
        sparklineData={cuentas_serie.filter(r => r.tiene_datos && r.ingreso_hab_real != null && r.anio <= cuentas_ultimo[0]?.anio).map(r => ({anio: r.anio, valor: r.ingreso_hab_real}))}
    />
    <KpiCard
        title="Non-financial balance per person"
        value={cuentas_ultimo[0]?.saldo_hab_real}
        formattedValue={formatNumber(cuentas_ultimo[0]?.saldo_hab_real, 0)}
        unit="€"
        period="Revenue − spending in chapters 1 to 7, in {base[0]?.anio_base ?? '…'} euros · total: €{formatCompact(cuentas_ultimo[0]?.saldo_no_financiero, 1)} in current euros"
        direction="positive-up"
        sparklineData={cuentas_serie.filter(r => r.tiene_datos && r.saldo_hab_real != null && r.anio <= cuentas_ultimo[0]?.anio).map(r => ({anio: r.anio, valor: r.saldo_hab_real}))}
    />
</Grid>

{#if personal_ayto.length > 0 && personal_ayto[0]?.gastos_c1 != null}

<Grid cols=2>
    <KpiCard
        title="Staff costs per person"
        value={personal_ayto[0]?.por_habitante}
        formattedValue={formatNumber(personal_ayto[0]?.por_habitante, 0)}
        unit="€"
        period="Median for its band: €{formatNumber(personal_ayto[0]?.mediana_tramo, 0)} · {personal_ayto[0]?.anio ?? '…'}, in {base[0]?.anio_base ?? '…'} euros"
        source="Ministry of Finance (chapter 1)"
        href="/en/cuentas-publicas/empleo-publico"
    />
    <KpiCard
        title="Staff share of spending"
        value={personal_ayto[0]?.peso}
        formattedValue="{formatNumber(personal_ayto[0]?.peso / 0.01, 0)}%"
        period="€{formatCompact(personal_ayto[0]?.gastos_c1, 1)} in current euros on salaries, social security contributions and pay for elected officials"
    />
</Grid>

{/if}

<LineChart
    data={cuentas_grafico}
    x=fecha
    y=euros
    series=serie
    yFmt=num0
    yAxisTitle="€ per person"
    title="Spending per person ({base[0]?.anio_base ?? '…'} euros, adjusted for inflation)"
    colorPalette={['#0f766e', '#94a3b8']}
/>

{#if areas.length > 0}

<BarChart
    data={areas_grafico}
    x=area
    y=euros
    series=serie
    type=grouped
    swapXY=true
    yFmt=num0
    title="Spending per person by area, {cuentas_serie.filter(r => r.tiene_datos && !r.provisional).slice(-1)[0]?.anio ?? '…'} ({base[0]?.anio_base ?? '…'} euros)"
    colorPalette={['#0f766e', '#94a3b8']}
/>

{/if}

{#if politicas_mun.length > 0}

<Details title="Spending by policy ({politicas_mun[0]?.anio ?? '…'})">

<DataTable data={politicas_mun} rows=all>
    <Column id=politica title="Spending policy" />
    <Column id=por_habitante title="€ per person ({base[0]?.anio_base ?? '…'} euros)" fmt=num0 />
    <Column id=mediana_tramo title="Band median (€ per person)" fmt=num0 />
    <Column id=dif_pct title="Difference (%)" fmt=num0 contentType=delta />
    <Column id=peso title="Share" fmt=pct1 contentType=bar barColor="#99f6e4" />
    <Column id=importe title="Total spending (current €)" fmt=num0 />
</DataTable>

</Details>

{/if}

{#if deuda_ayto.length > 0}

<LineChart
    data={deuda_ayto}
    x=fecha
    y=deuda_eur_hab_real
    yFmt=num0
    yAxisTitle="€ per person"
    title="Town council debt per person ({base[0]?.anio_base ?? '…'} euros, Banco de España)"
    lineColor="#b45309"
/>

<p class="text-xs text-gray-500">Debt at the end of each quarter: €{formatCompact(deuda_ayto[deuda_ayto.length - 1]?.deuda_eur, 0)} in current euros at the latest reading. Per person using each year's Municipal Register and adjusted for inflation.</p>

{/if}

<p class="text-xs text-gray-500">Town council only (excludes the provincial council, associations of municipalities and municipal companies). Years in which the council did not submit its outturn to the Ministry of Finance are shown as missing, not as zero.</p>

{:else}

<p class="text-sm text-gray-500">This town council has not submitted its budget outturn to the Ministry of Finance for any of the available years.</p>

{/if}

```sql crimen_mun
WITH u AS (SELECT max(anio) AS anio FROM mother.crimen_balance WHERE nivel = 'municipio')
SELECT
    b.anio,
    max(b.infracciones) FILTER (WHERE b.categoria = 'Total infracciones penales') AS infracciones,
    max(b.tasa_1000) FILTER (WHERE b.categoria = 'Total infracciones penales') AS tasa,
    max(b.tasa_1000) FILTER (WHERE b.categoria = 'Robos con violencia o intimidación') AS robos_violencia,
    max(b.tasa_1000) FILTER (WHERE b.categoria = 'Robos con fuerza en domicilios') AS robos_domicilios,
    (SELECT tasa_1000 FROM mother.crimen_balance e WHERE e.nivel = 'pais' AND e.categoria = 'Total infracciones penales' AND e.anio = b.anio) AS tasa_espana
FROM mother.crimen_balance b
JOIN u ON b.anio = u.anio
WHERE b.nivel = 'municipio' AND b.cod = '${inputs.municipio}'
GROUP BY b.anio
```

```sql crimen_mun_serie
SELECT
    anio,
    max(tasa_1000) FILTER (WHERE categoria = 'Total infracciones penales') AS tasa,
    max(tasa_1000) FILTER (WHERE categoria = 'Robos con violencia o intimidación') AS robos_violencia,
    max(tasa_1000) FILTER (WHERE categoria = 'Robos con fuerza en domicilios') AS robos_domicilios
FROM mother.crimen_balance
WHERE nivel = 'municipio' AND cod = '${inputs.municipio}'
GROUP BY anio
ORDER BY anio
```

{#if crimen_mun.length > 0 && crimen_mun[0]?.infracciones != null}

```sql renta_mun
SELECT
    CAST(m.anio AS INTEGER) AS anio,
    m.renta_persona_real, m.renta_hogar_real, m.renta_uc_mediana_real, m.renta_persona,
    m.puesto_espana, m.municipios_con_dato,
    p.renta_persona_real AS renta_persona_provincia,
    e.renta_persona_real AS renta_persona_espana
FROM mother.renta_municipios m
LEFT JOIN mother.renta_territorios p ON p.nivel = 'provincia' AND p.cod = m.cod_prov AND p.anio = m.anio
LEFT JOIN mother.renta_territorios e ON e.nivel = 'pais' AND e.anio = m.anio
WHERE m.cod_mun = '${inputs.municipio}' AND m.renta_persona_real IS NOT NULL
ORDER BY m.anio
```

```sql renta_mun_distritos
SELECT distrito, renta_persona_real, renta_hogar_real, CAST(anio AS INTEGER) AS anio
FROM mother.renta_distritos
WHERE cod_mun = '${inputs.municipio}' AND anio = (SELECT max(anio) FROM mother.renta_distritos)
ORDER BY cod_distrito
```

```sql paro_mun
SELECT
    municipio, paro_registrado, paro_registrado_hace_1_anio, por_100_hab, variacion_anual_pct, oculto,
    100.0 * paro_registrado_hace_1_anio / poblacion AS por_100_hab_hace_1_anio,
    strftime(mes, '%m/%Y') AS mes_txt,
    strftime(mes, '%Y-%m') AS mes_iso,
    strftime(mes - INTERVAL 1 YEAR, '%Y-%m') AS mes_iso_hace_1_anio
FROM mother.mercado_paro_municipios
WHERE cod_municipio = '${inputs.municipio}'
```

```sql tr_ent
SELECT * FROM mother.transparencia_cumplimiento_entidad
WHERE tipo_entidad = 'Ayuntamiento' AND cod_mun = '${inputs.municipio}'
```

```sql tr_obl
SELECT obligacion_nombre AS obligacion, periodo, strftime(fecha_plazo, '%d/%m/%Y') AS plazo, estado,
    CASE estado
        WHEN 'en_plazo' THEN 'En plazo'
        WHEN 'consta' THEN 'Consta'
        WHEN 'fuera_plazo' THEN 'Fuera de plazo'
        WHEN 'no_consta' THEN 'No consta'
        WHEN 'con_registros' THEN CASE WHEN n_fuera_plazo = 0 THEN 'Todo en plazo'
            ELSE '' || n_fuera_plazo || ' de ' || n_total || ' fuera de plazo' END
        WHEN 'sin_registros' THEN 'Sin registros'
        ELSE estado END AS situacion,
    dias_retraso, mediana_dias, gobernante_en_plazo, familia_en_plazo, url_fuente,
    100 * puntuacion AS nota
FROM mother.transparencia_cumplimiento
WHERE tipo_entidad = 'Ayuntamiento' AND cod_mun = '${inputs.municipio}' AND es_ultimo
ORDER BY puntuacion, fecha_plazo DESC
```

```sql tr_serie
-- Nota media por año del ayuntamiento frente a la de los de su tramo de población
WITH t AS (
    SELECT cod_mun, anio, tramo_poblacion, puntuacion
    FROM mother.transparencia_cumplimiento
    WHERE tipo_entidad = 'Ayuntamiento' AND puntuacion IS NOT NULL AND vencido IS DISTINCT FROM false
),
propio AS (
    SELECT anio, avg(puntuacion) AS nota, any_value(tramo_poblacion) AS tramo FROM t WHERE cod_mun = '${inputs.municipio}' GROUP BY anio
)
SELECT CAST(CAST(p.anio AS INTEGER) AS VARCHAR) AS anio, 'Este ayuntamiento' AS serie, 100 * p.nota AS nota FROM propio p
UNION ALL
SELECT CAST(CAST(t.anio AS INTEGER) AS VARCHAR), 'Media de su tamaño', 100 * avg(t.puntuacion)
FROM t JOIN propio p ON p.anio = t.anio AND p.tramo = t.tramo_poblacion
GROUP BY t.anio
ORDER BY 1, 2
```

```sql tr_eval
SELECT evaluador, indice, periodo, puntuacion, escala_original, puntuacion_original, estado, url_pagina
FROM mother.transparencia_publicidad_activa
WHERE cod_mun = '${inputs.municipio}' AND tipo_administracion = 'Ayuntamiento'
QUALIFY row_number() OVER (PARTITION BY evaluador ORDER BY orden_periodo DESC) = 1
```

{#if tr_obl.length > 0}

<span id="transparencia"></span>

## Transparency

{#if tr_ent[0]?.n_incumplimientos_destacados > 0}
<div role="alert" class="not-prose my-4 rounded-xl border-2 border-red-600 bg-red-50 p-4 dark:border-red-500 dark:bg-red-950/50">
    <p class="text-sm font-bold uppercase tracking-wider text-red-700 dark:text-red-300">⚠ Not on record in the official register</p>
    <p class="mt-1 text-lg font-extrabold leading-snug text-red-700 dark:text-red-300">{tr_ent[0]?.incumplimientos ?? '…'}</p>
    <p class="mt-1 text-sm text-red-900 dark:text-red-100">The legal deadline passed more than three months ago and it does not appear in the official source as of the date of the latest download. It may have been submitted through another channel: each row of the table links to its source.</p>
</div>
{/if}

Does this municipal council submit on time what the law requires of it? This is **SpainFacts' own measurement**, based on official registers that carry a date. The Ministry of Finance, the Court of Audit (Tribunal de Cuentas), the National Grants Database (BDNS) and the Public Sector Procurement Platform show whether each obligation is on record and when it arrived relative to its deadline ([criteria and code](/en/fuentes#data-from-spainfacts-own-measurement)). It is compared with municipal councils of its size ({tr_ent[0]?.tramo_poblacion ?? '…'} inhabitants).

<Grid cols=3>
    <KpiCard
        title="Compliance index"
        value={tr_ent[0]?.indice}
        formattedValue={tr_ent[0]?.indice == null ? 'No index' : formatNumber(tr_ent[0]?.indice, 1) + ' out of 100'}
        period="Average for its size in Spain: {formatNumber(tr_ent[0]?.media_tramo_espana, 1)} · in its province: {formatNumber(tr_ent[0]?.media_tramo_provincia, 1)}"
        source="SpainFacts (own measurement)"
        sparklineData={tr_serie.filter(d => d.serie === 'Este ayuntamiento').map(d => ({...d, y: d.nota}))}
    />
    <KpiCard
        title="Overdue obligations not on record"
        value={tr_ent[0]?.n_incumplimientos_destacados}
        formattedValue={formatNumber(tr_ent[0]?.n_incumplimientos_destacados ?? 0, 0)}
        period="out of {formatNumber(tr_ent[0]?.obligaciones_medidas, 0)} measured, more than 3 months after the deadline"
        source="SpainFacts (own measurement)"
    />
    <KpiCard
        title="Rank among municipal councils"
        value={tr_ent[0]?.puesto}
        formattedValue={tr_ent[0]?.puesto == null ? '—' : '#' + formatNumber(tr_ent[0]?.puesto, 0)}
        period="out of {formatNumber(tr_ent[0]?.total_tipo, 0)} with an index (#1 = best compliance; many are tied)"
        source="SpainFacts (own measurement)"
    />
</Grid>

<DataTable data={tr_obl} rows=all link=url_fuente showLinkCol=false>
    <Column id=obligacion title="Obligation" />
    <Column id=periodo title="Period" />
    <Column id=plazo title="Deadline" />
    <Column id=situacion title="Status" />
    <Column id=dias_retraso title="Days late" fmt=num0 />
    <Column id=mediana_dias title="Days taken (median)" fmt=num0 />
    <Column id=gobernante_en_plazo title="Mayor on the day of the deadline" />
    <Column id=familia_en_plazo title="Party" />
</DataTable>

<p class="text-xs text-gray-500">The latest period with the deadline passed is shown for each obligation. «Sin registros» (no records) is not non-compliance: the council may not award grants, or the provincial council may handle its procurement. Click on a row to go to the official source.</p>

{#if tr_serie.length > 2}
<LineChart
    data={tr_serie}
    x=anio
    y=nota
    series=serie
    yFmt=num0
    yMin=0
    yMax=100
    markers=true
    sort=false
    title="Compliance by year (0-100)"
/>
{/if}

{#if tr_eval.length > 0}

In addition, this municipal council has an **official assessment** of its transparency portal (with a different method, not comparable with SpainFacts' own measurement):

<DataTable data={tr_eval} rows=all link=url_pagina showLinkCol=false>
    <Column id=evaluador title="Assessor" />
    <Column id=indice title="Index" />
    <Column id=periodo title="Assessment" />
    <Column id=puntuacion title="Score (out of 100)" fmt=num1 contentType=colorscale colorMin=0 colorMax=100 />
</DataTable>
{/if}

All municipal councils, the method and the comparison by party are in [Proactive disclosure](/en/transparencia/publicidad-activa#own-measurement-all-administrations).

{/if}

{#if renta_mun.length > 0 || paro_mun.length > 0}

<span id="renta"></span>

## Income and unemployment

<Grid cols=3>
{#if renta_mun.length > 0}
    <KpiCard
        title="Net income per person"
        value={renta_mun.slice(-1)[0]?.renta_persona_real}
        formattedValue="€{formatNumber(renta_mun.slice(-1)[0]?.renta_persona_real, 0)}"
        period="per year in {renta_mun.slice(-1)[0]?.anio ?? '…'}, 2025 euros · ranked {formatNumber(renta_mun.slice(-1)[0]?.puesto_espana, 0)} of {formatNumber(renta_mun.slice(-1)[0]?.municipios_con_dato, 0)} municipalities · province €{formatNumber(renta_mun.slice(-1)[0]?.renta_persona_provincia, 0)}"
        direction="positive-up"
        source="INE / Household Income Atlas"
        href="/en/sociedad/desigualdad"
        sparklineData={renta_mun.map(d => ({...d, y: d.renta_persona_real}))}
    />
    <KpiCard
        title="Net income per household"
        value={renta_mun.slice(-1)[0]?.renta_hogar_real}
        formattedValue="€{formatNumber(renta_mun.slice(-1)[0]?.renta_hogar_real, 0)}"
        period="per year in {renta_mun.slice(-1)[0]?.anio ?? '…'}, 2025 euros"
        direction="positive-up"
        source="INE / Household Income Atlas"
        href="/en/sociedad/desigualdad"
        sparklineData={renta_mun.map(d => ({...d, y: d.renta_hogar_real}))}
    />
{/if}
{#if paro_mun.length > 0 && !paro_mun[0]?.oculto}
    <KpiCard
        title="Registered unemployment"
        value={paro_mun[0]?.por_100_hab}
        formattedValue="{formatNumber(paro_mun[0]?.por_100_hab, 1)} per 100 inhabitants"
        period="{paro_mun[0]?.mes_txt ?? '…'} · {formatNumber(paro_mun[0]?.paro_registrado, 0)} people ({formatNumber(paro_mun[0]?.variacion_anual_pct, 1)}% year on year)"
        direction="positive-down"
        source="SEPE"
        href="/en/economia/paro"
        sparklineData={[{x: paro_mun[0]?.mes_iso_hace_1_anio, y: paro_mun[0]?.por_100_hab_hace_1_anio}, {x: paro_mun[0]?.mes_iso, y: paro_mun[0]?.por_100_hab}]}
    />
{/if}
</Grid>

{#if renta_mun.length > 1}
<LineChart
    data={renta_mun}
    x=anio
    y={['renta_persona_real', 'renta_persona_provincia']}
    seriesLabels={{renta_persona_real: mun[0]?.municipio, renta_persona_provincia: 'Province'}}
    colorPalette={['#b45309', '#94a3b8']}
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per person per year (real terms)"
    title="Average net income per person, 2025 euros"
/>
{/if}

{#if renta_mun_distritos.length > 1}
<BarChart
    data={renta_mun_distritos}
    x=distrito
    y=renta_persona_real
    yFmt='#,##0" €"'
    title="Income per person in each district ({renta_mun_distritos[0]?.anio ?? '…'}, 2025 euros)"
/>
{/if}

<p class="text-xs text-gray-500">Income: INE Household Income Distribution Atlas, based on tax data. Unemployment: jobseekers registered as unemployed with SEPE on the last day of the month, relative to the municipality's total population (there is no 16-to-64 population figure by municipality).</p>

{/if}

```sql barrios_renta
SELECT cod_mun, cod_seccion, seccion, renta_persona_real, renta_hogar_real,
    CASE WHEN renta_persona_tope THEN '≥ ' WHEN renta_persona_suelo THEN '≤ ' ELSE '' END AS renta_persona_marca,
    CASE WHEN renta_hogar_tope THEN '≥ ' WHEN renta_hogar_suelo THEN '≤ ' ELSE '' END AS renta_hogar_marca,
    CAST(anio AS INTEGER) AS anio, CAST(anio_base AS INTEGER) AS anio_base, CAST(geo_anio AS INTEGER) AS geo_anio
FROM mother.renta_secciones
WHERE cod_mun = '${inputs.municipio}' AND renta_persona_real IS NOT NULL
```

```sql barrios_renta_espana
-- Escala de toda España para el mapa de renta por barrio: percentiles 5, 50 y 95 de todas las secciones
SELECT quantile_cont(renta_persona_real, 0.05) AS p05, quantile_cont(renta_persona_real, 0.5) AS p50,
    quantile_cont(renta_persona_real, 0.95) AS p95
FROM mother.renta_secciones
WHERE renta_persona_real IS NOT NULL
```

```sql barrios_elecciones
SELECT tipo, max(anio) AS anio FROM mother.elecciones_secciones WHERE cod_mun = '${inputs.municipio}' GROUP BY tipo
```

```sql barrios_voto
SELECT cod_mun, cod_seccion, seccion, eleccion, proceso, cobertura, CAST(geo_anio AS INTEGER) AS geo_anio,
    participacion, ganador_siglas, ganador_familia, ganador_color, ganador_pct, votantes,
    pct_izquierda, pct_derecha, pct_centro, pct_nacionalistas, pct_psoe, pct_pp, pct_vox, pct_iu_podemos_sumar,
    CASE '${inputs.barrio_capa}'
        WHEN 'izquierda' THEN pct_izquierda WHEN 'derecha' THEN pct_derecha
        WHEN 'centro' THEN pct_centro WHEN 'nacionalistas' THEN pct_nacionalistas
        WHEN 'psoe' THEN pct_psoe WHEN 'pp' THEN pct_pp WHEN 'vox' THEN pct_vox
        WHEN 'ips' THEN pct_iu_podemos_sumar WHEN 'participacion' THEN participacion
    END AS valor
FROM mother.elecciones_secciones
WHERE cod_mun = '${inputs.municipio}' AND tipo = '${inputs.barrio_eleccion}'
  -- autonómicas: la última de la comunidad (Cáceres tiene dos)
  AND proceso = (SELECT max(proceso) FROM mother.elecciones_secciones
                 WHERE cod_mun = '${inputs.municipio}' AND tipo = '${inputs.barrio_eleccion}')
```

```sql barrios_voto_espana
-- Escala de referencia de los mapas de voto por barrio: percentiles 5, 50 y 95 de todas las secciones
-- de cada elección (de España; en las autonómicas, de la comunidad) y capa
SELECT proceso, capa, quantile_cont(v, 0.05) AS p05, quantile_cont(v, 0.5) AS p50, quantile_cont(v, 0.95) AS p95
FROM (
    SELECT proceso,
        unnest(['izquierda', 'derecha', 'centro', 'nacionalistas', 'psoe', 'pp', 'vox', 'ips', 'participacion']) AS capa,
        unnest([pct_izquierda, pct_derecha, pct_centro, pct_nacionalistas, pct_psoe, pct_pp, pct_vox, pct_iu_podemos_sumar, participacion]) AS v
    FROM mother.elecciones_secciones
)
WHERE v IS NOT NULL
GROUP BY ALL
```

```sql barrios_quintiles
WITH s AS (
    SELECT v.*, ntile(5) OVER (ORDER BY r.renta_persona_real) AS quintil
    FROM ${barrios_voto} v
    JOIN ${barrios_renta} r USING (cod_seccion)
)
SELECT quintil,
    CASE quintil WHEN 1 THEN '20 % más pobre' WHEN 2 THEN '2.º' WHEN 3 THEN '3.º' WHEN 4 THEN '4.º' ELSE '20 % más rico' END AS grupo,
    bloque, sum(p * votantes) / sum(votantes) AS pct
FROM (
    SELECT quintil, votantes, unnest(['Izquierda', 'Derecha', 'Centro', 'Nacionalistas y regionalistas']) AS bloque,
        unnest([pct_izquierda, pct_derecha, pct_centro, pct_nacionalistas]) AS p
    FROM s
)
GROUP BY quintil, grupo, bloque
HAVING (SELECT count(*) FROM s) >= 10
QUALIFY max(sum(p * votantes) / sum(votantes)) OVER (PARTITION BY bloque) >= 1
ORDER BY quintil
```

{#if barrios_renta.length > 1 || barrios_elecciones.length > 0}

<span id="barrios"></span>

## Neighbourhood by neighbourhood

Each patch is a **census section**, the smallest unit of official statistics: some 1,000-2,500 people who vote at the same polling station. Hover over it to see its figure.

<Details title="Explore census section maps">

{#if barrios_renta.length > 1}

<MapaBarrios
    data={barrios_renta}
    geoJsonUrl="/geo/secciones/{barrios_renta[0]?.geo_anio}/{barrios_renta[0]?.cod_mun}.geojson"
    geoId=id
    areaCol=cod_seccion
    value=renta_persona_real
    referencia={barrios_renta_espana[0]}
    valueFmt='#,##0" €"'
    colorPalette={['#fef3c7', '#f59e0b', '#78350f']}
    tooltip={[{id: 'seccion', showColumnName: false, valueClass: 'font-semibold'}, {id: 'renta_persona_real', title: 'Income per person', prefixCol: 'renta_persona_marca', fmt: '#,##0" €"'}, {id: 'renta_hogar_real', title: 'Per household', prefixCol: 'renta_hogar_marca', fmt: '#,##0" €"'}]}
    height=520
    title="Average net income per person in {barrios_renta[0]?.anio ?? '…'} ({barrios_renta[0]?.anio_base ?? '…'} euros)"
/>

{/if}

{#if barrios_elecciones.length > 0}

<ButtonGroup name=barrio_eleccion title="Election">
    {#if barrios_elecciones.some(e => e.tipo === '02')}<ButtonGroupItem valueLabel="General 2023" value="02" default />{/if}
    {#if barrios_elecciones.some(e => e.tipo === '04')}<ButtonGroupItem valueLabel="Local 2023" value="04" default={!barrios_elecciones.some(e => e.tipo === '02')} />{/if}
    {#if barrios_elecciones.some(e => e.tipo === '07')}<ButtonGroupItem valueLabel="European 2024" value="07" />{/if}
    {#if barrios_elecciones.some(e => e.tipo === '05')}<ButtonGroupItem valueLabel="Regional {barrios_elecciones.find(e => e.tipo === '05')?.anio}" value="05" />{/if}
</ButtonGroup>

<ButtonGroup name=barrio_capa title="Show">
    <ButtonGroupItem valueLabel="Winner" value="ganador" default />
    <ButtonGroupItem valueLabel="Left" value="izquierda" />
    <ButtonGroupItem valueLabel="Right" value="derecha" />
    <ButtonGroupItem valueLabel="Centre" value="centro" />
    <ButtonGroupItem valueLabel="Nationalists" value="nacionalistas" />
    <ButtonGroupItem valueLabel="PSOE" value="psoe" />
    <ButtonGroupItem valueLabel="PP" value="pp" />
    <ButtonGroupItem valueLabel="Vox" value="vox" />
    <ButtonGroupItem valueLabel="IU, Podemos and Sumar" value="ips" />
    <ButtonGroupItem valueLabel="Turnout" value="participacion" />
</ButtonGroup>

{#if barrios_voto[0]?.cobertura}

<p class="text-sm text-amber-700 dark:text-amber-400">Source note: {barrios_voto[0]?.cobertura ?? '…'}.</p>

{/if}

{#if barrios_voto.length > 0}
{#if inputs.barrio_capa === 'ganador'}

<MapaBarrios
    data={barrios_voto}
    geoJsonUrl="/geo/secciones/{barrios_voto[0]?.geo_anio}/{barrios_voto[0]?.cod_mun}.geojson"
    geoId=id
    areaCol=cod_seccion
    value=ganador_familia
    colorCol=ganador_color
    intensidad=ganador_pct
    legendType=categorical
    tooltip={[{id: 'seccion', showColumnName: false, valueClass: 'font-semibold'}, {id: 'ganador_siglas', title: 'Winner'}, {id: 'ganador_pct', title: '% of valid votes', fmt: '0.0"%"'}, {id: 'participacion', title: 'Turnout', fmt: '0.0"%"'}]}
    height=520
    title="Most voted list in each section · {barrios_voto[0]?.eleccion ?? '…'}"
/>


<p class="text-xs text-gray-500">The stronger the colour, the higher the share of the most voted list.</p>

{:else}

<MapaBarrios
    data={barrios_voto}
    geoJsonUrl="/geo/secciones/{barrios_voto[0]?.geo_anio}/{barrios_voto[0]?.cod_mun}.geojson"
    geoId=id
    areaCol=cod_seccion
    value=valor
    referencia={barrios_voto_espana.find(e => e.proceso === barrios_voto[0]?.proceso && e.capa === inputs.barrio_capa)}
    referenciaNombre={inputs.barrio_eleccion === '05' ? 'comunidad' : 'espana'}
    valueFmt='0.0"%"'
    colorPalette={({izquierda: ['#fef2f2', '#dc2626', '#7f1d1d'], derecha: ['#eff6ff', '#2563eb', '#1e3a8a'], centro: ['#fff7ed', '#f97316', '#7c2d12'], nacionalistas: ['#fefce8', '#ca8a04', '#713f12'], psoe: ['#fef2f2', '#e30613', '#7f1d1d'], pp: ['#eff6ff', '#1d84ce', '#1e3a8a'], vox: ['#f0fdf4', '#5ac035', '#14532d'], ips: ['#faf5ff', '#7b2d8e', '#3b0764'], participacion: ['#f0fdfa', '#0d9488', '#134e4a']})[inputs.barrio_capa] ?? ['#eff6ff', '#3b82f6', '#1e3a8a']}
    tooltip={[{id: 'seccion', showColumnName: false, valueClass: 'font-semibold'}, {id: 'valor', title: '%', fmt: '0.0"%"'}, {id: 'ganador_siglas', title: 'Winner'}]}
    height=520
    title="{inputs.barrio_capa === 'participacion' ? 'Turnout' : ({izquierda: 'Left', derecha: 'Right', centro: 'Centre', nacionalistas: 'Nationalists and regionalists', psoe: 'PSOE', pp: 'PP', vox: 'Vox', ips: 'IU, Podemos and Sumar'})[inputs.barrio_capa] + ', % of valid votes'} in each section · {barrios_voto[0]?.eleccion ?? '…'}"
/>

{/if}
{:else}

<p class="text-sm text-gray-500">There are no section results for this election in this municipality (local election results are only published for municipalities of over 250 inhabitants with closed lists).</p>

{/if}

{#if barrios_quintiles.length > 0}

<BarChart
    data={barrios_quintiles}
    x=grupo
    y=pct
    series=bloque
    type=grouped
    sort=false
    yFmt='0"%"'
    seriesColors={{'Izquierda': '#dc2626', 'Derecha': '#2563eb', 'Centro': '#f97316', 'Nacionalistas y regionalistas': '#ca8a04'}}
    title="Do rich and poor neighbourhoods vote differently? Vote by bloc according to the income of the section · {barrios_voto[0]?.eleccion ?? '…'}"
/>

<p class="text-xs text-gray-500">The municipality's sections are ranked by income per person and split into five groups with the same number of sections; each group's vote is the average of its sections weighted by voters.</p>

{/if}
{/if}

<p class="text-xs text-gray-500">Census sections: INE boundaries for the year of each figure, over the IGN street map. Income: INE Household Income Distribution Atlas, which caps the richest and poorest sections at a common maximum and minimum (hence the «≥» or «≤» in front). Votes: Ministry of the Interior results by polling station added up by section, excluding the vote of residents abroad. Vote percentages are of valid votes (lists and blank). Sections are split or renumbered when their population changes, so some may appear grey if there is no figure for that year. Regional elections: polling-station data from each region (the Ministry of the Interior does not publish them), added up by section. Asturias only publishes Gijón and Extremadura only Cáceres.</p>

</Details>

{/if}

```sql tur_vut_mun
SELECT
    v.periodo, v.viviendas, v.plazas, v.pct_viviendas, v.viviendas_1000hab, v.puesto,
    e.pct_viviendas AS pct_viviendas_espana,
    e.viviendas_1000hab AS viviendas_1000hab_espana,
    (SELECT count(*) FROM mother.turismo_viviendas_municipios x WHERE x.periodo = v.periodo AND x.poblacion >= 1000) AS n_ranking,
    ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'][CAST(month(v.periodo) AS INTEGER)] || ' de ' || CAST(v.anio AS INTEGER) AS periodo_txt
FROM mother.turismo_viviendas_municipios v
JOIN mother.turismo_viviendas e ON e.nivel = 'pais' AND e.periodo = v.periodo
WHERE v.cod_mun = '${inputs.municipio}'
ORDER BY v.periodo
```

{#if tur_vut_mun.length > 0 && tur_vut_mun.slice(-1)[0]?.viviendas != null}

<span id="turismo"></span>

## Tourist accommodation

<Grid cols=2>
    <KpiCard
        title="Tourist dwellings"
        value={tur_vut_mun.slice(-1)[0]?.pct_viviendas}
        formattedValue="{formatNumber(tur_vut_mun.slice(-1)[0]?.pct_viviendas, 2)}% of dwellings"
        period="{new Date(tur_vut_mun.slice(-1)[0]?.periodo).toLocaleDateString('en-GB', {month: 'long', year: 'numeric', timeZone: 'UTC'})} · Spain: {formatNumber(tur_vut_mun.slice(-1)[0]?.pct_viviendas_espana, 2)}%"
        source="INE (experimental)"
        href="/en/economia/turismo"
        sparklineData={tur_vut_mun.filter(d => d.pct_viviendas != null).map(d => ({x: d.periodo, y: d.pct_viviendas}))}
    />
    <KpiCard
        title="Per 1,000 inhabitants"
        value={tur_vut_mun.slice(-1)[0]?.viviendas_1000hab}
        formattedValue="{formatNumber(tur_vut_mun.slice(-1)[0]?.viviendas_1000hab, 1)}"
        period="{formatNumber(tur_vut_mun.slice(-1)[0]?.viviendas, 0)} dwellings with {formatNumber(tur_vut_mun.slice(-1)[0]?.plazas, 0)} beds · Spain: {formatNumber(tur_vut_mun.slice(-1)[0]?.viviendas_1000hab_espana, 1)}"
        source="INE (experimental)"
        sparklineData={tur_vut_mun.filter(d => d.viviendas_1000hab != null).map(d => ({x: d.periodo, y: d.viviendas_1000hab}))}
    />
</Grid>

<p class="text-xs text-gray-500">Dwellings advertised as tourist accommodation on the major online platforms (experimental INE measurement, every six months). {#if tur_vut_mun.slice(-1)[0]?.puesto}It ranks {formatNumber(tur_vut_mun.slice(-1)[0]?.puesto, 0)} out of {formatNumber(tur_vut_mun.slice(-1)[0]?.n_ranking, 0)} municipalities with 1,000 or more inhabitants by share of tourist dwellings.{/if} More in <a href="/en/economia/turismo">Tourism</a>.</p>

{/if}

```sql suelo_mun
SELECT * FROM mother.suelos_municipio
WHERE cod_mun = '${inputs.municipio}'
ORDER BY superficie_agraria_km2 DESC
```

```sql suelo_ref
SELECT nivel, nombre, pct_agraria, pct_fuertes, ph, materia_organica_pct
FROM mother.suelos_territorio
WHERE cultivo = 'Toda la superficie agraria'
    AND ((nivel = 'provincia' AND cod = left('${inputs.municipio}', 2)) OR nivel = 'pais')
```

{#if suelo_toda}

<span id="suelo"></span>

## Farm soil

{#if suelo_toda.superficie_agraria_km2 > 0}

{formatNumber(suelo_toda.pct_agraria, 0)} % of the municipality is farmland ({formatNumber(suelo_toda.superficie_agraria_km2, 1)} km²; in the province, {formatNumber(suelo_prov?.pct_agraria, 0)} %). On that land the most common texture is **{etiquetaSuelo('TEXTURA', suelo_toda.textura_dominante, idioma).toLowerCase()}** and the most widespread soil type is **{etiquetaSuelo('WRB', suelo_toda.wrb_dominante, idioma).toLowerCase()}**.

<Grid cols=3>
    <KpiCard
        title="Heavy soils (clay loam and clay)"
        value={suelo_toda.pct_fuertes}
        formattedValue="{formatNumber(suelo_toda.pct_fuertes, 0)} %"
        period="of farmland · province: {formatNumber(suelo_prov?.pct_fuertes, 0)} % · Spain: {formatNumber(suelo_esp?.pct_fuertes, 0)} %"
        direction="neutral"
        source="SoilGrids · CORINE 2018"
    />
    <KpiCard
        title="Average pH of farm soil"
        value={suelo_toda.ph}
        formattedValue={formatNumber(suelo_toda.ph, 1)}
        period="{formatNumber(suelo_toda.pct_basico, 0)} % alkaline or calcareous · province: {formatNumber(suelo_prov?.ph, 1)} · Spain: {formatNumber(suelo_esp?.ph, 1)}"
        direction="neutral"
        source="SoilGrids"
    />
    <KpiCard
        title="Average organic matter"
        value={suelo_toda.materia_organica_pct}
        formattedValue="{formatNumber(suelo_toda.materia_organica_pct, 1)} %"
        period="province: {formatNumber(suelo_prov?.materia_organica_pct, 1)} % · Spain: {formatNumber(suelo_esp?.materia_organica_pct, 1)} %"
        direction="neutral"
        source="SoilGrids"
    />
</Grid>

{#if celdas.length > 0}

<MapaBarrios
    data={puntosPorTextura(celdas, idioma)}
    lat=lat
    long=lon
    value=categoria
    colorCol=color
    legendType=categorical
    geoJsonUrl="/geo/municipios/{suelo_toda.cod_ccaa}.geojson"
    filtroGeo={{cod_mun: suelo_toda.cod_mun}}
    celdaKm={0.25}
    height={420}
    tooltip={[
        {id: 'textura_txt', showColumnName: false, valueClass: 'font-semibold'},
        {id: 'arcilla_pct', title: 'Clay (%)', fmt: 'num0'},
        {id: 'ph', title: 'pH', fmt: 'num1'},
        {id: 'materia_organica_pct', title: 'Organic matter (%)', fmt: 'num1'},
        {id: 'wrb_txt', title: 'Soil type'},
        {id: 'cultivo_txt', title: 'Main crop'}
    ]}
/>

<p class="text-xs text-gray-500">Each dot is a 250 × 250 m cell with farmland, coloured by its texture. For pH, organic matter, soil type or crop, see <a href="/en/territorios/suelos?m={suelo_toda.cod_mun}">the farm soils map</a>.</p>

{/if}

{#if suelo_mun.length > 1}

<DataTable data={etiquetasSuelo(suelo_mun.filter((d) => d.cultivo !== 'Toda la superficie agraria'), idioma)} rows=10>
    <Column id=cultivo_txt title="Crop" />
    <Column id=superficie_agraria_km2 title="Km²" fmt=num1 contentType=bar barColor="#e7d3b5" />
    <Column id=pct_de_la_agraria title="% of farmland" fmt=num1 />
    <Column id=textura_txt title="Most common texture" />
    <Column id=ph title="pH" fmt=num1 />
    <Column id=materia_organica_pct title="Organic matter (%)" fmt=num1 />
    <Column id=wrb_txt title="Soil type" />
</DataTable>

{/if}

{:else}

<p>The CORINE 2018 land-use map shows no farmland in this municipality: it is woodland, urban land or has crop fields smaller than 25 ha, which CORINE merges with their surroundings.</p>

{/if}

<p class="text-xs text-gray-500">Topsoil (0-30 cm) from the SoilGrids model (ISRIC), in 250 m cells, over the farmland of the CORINE Land Cover 2018 map. In small municipalities the figure comes from very few cells: it gives a rough idea, but it is no substitute for a soil test of the field. Comparison with the rest of Spain and Europe in <a href="/en/territorios/suelos">farm soils</a>.</p>

{/if}

<span id="seguridad"></span>

## Crime

<Grid cols=3>
    <KpiCard
        title="Recorded criminal offences"
        value={crimen_mun[0]?.tasa}
        formattedValue={formatNumber(crimen_mun[0]?.tasa, 1)}
        period="per 1,000 inhabitants in {crimen_mun[0]?.anio ?? '…'} · Spain: {formatNumber(crimen_mun[0]?.tasa_espana, 1)}"
        source="Ministry of the Interior"
        href="/en/sociedad/criminalidad"
        sparklineData={crimen_mun_serie.filter(d => d.tasa != null).map(d => ({anio: d.anio, valor: d.tasa}))}
    />
    <KpiCard
        title="Violent robberies"
        value={crimen_mun[0]?.robos_violencia}
        formattedValue={formatNumber(crimen_mun[0]?.robos_violencia, 2)}
        period="per 1,000 inhabitants"
        sparklineData={crimen_mun_serie.filter(d => d.robos_violencia != null).map(d => ({anio: d.anio, valor: d.robos_violencia}))}
    />
    <KpiCard
        title="Burglaries"
        value={crimen_mun[0]?.robos_domicilios}
        formattedValue={formatNumber(crimen_mun[0]?.robos_domicilios, 2)}
        period="per 1,000 inhabitants"
        sparklineData={crimen_mun_serie.filter(d => d.robos_domicilios != null).map(d => ({anio: d.anio, valor: d.robos_domicilios}))}
    />
</Grid>

<p class="text-xs text-gray-500">{formatNumber(crimen_mun[0]?.infracciones, 0)} criminal offences known to the police within the municipality (Crime Report, municipalities with more than 20,000 inhabitants). In tourist municipalities or those with an airport the rate per registered resident comes out high because many victims are visitors.</p>

{/if}

```sql alcalde
SELECT
    lower(alcalde) AS alcalde,
    cargo,
    strftime(fecha_posesion, '%d/%m/%Y') AS desde,
    partido_original,
    familia,
    color,
    anios_en_cargo,
    anios_partido,
    primer_anio_familia,
    familia_anterior,
    cambio_ultimo_mandato
FROM mother.alcaldes_actuales
WHERE cod_mun = '${inputs.municipio}'
```

```sql historia_alcaldes
SELECT
    mandato,
    lower(alcalde) AS alcalde,
    strftime(fecha_posesion, '%d/%m/%Y') AS toma_posesion,
    partido_original AS lista,
    familia,
    color
FROM mother.alcaldes_historia
WHERE cod_mun = '${inputs.municipio}'
ORDER BY fecha_posesion DESC
```

```sql familias_mandato
SELECT mandato, familia, color, 1 AS mandatos
FROM mother.alcaldes_historia
WHERE cod_mun = '${inputs.municipio}'
QUALIFY row_number() OVER (PARTITION BY mandato ORDER BY fecha_posesion) = 1
ORDER BY mandato
```

{#if alcalde.length > 0}

```sql elec_mun
SELECT e.proceso, e.tipo, e.fecha, CAST(e.anio AS INTEGER) AS anio,
    CASE e.tipo WHEN '02' THEN 'Generales' ELSE 'Municipales' END AS eleccion,
    e.participacion, e.ganador_siglas, e.ganador_familia, b.color AS ganador_color, e.ganador_pct,
    e.pct_izquierda, e.pct_derecha, e.pct_centro, e.pct_nacionalistas, e.pct_psoe, e.pct_pp, e.pct_vox, e.pct_iu_podemos_sumar
FROM mother.elecciones_municipios e
LEFT JOIN (SELECT DISTINCT familia, color FROM mother.elecciones_familias) b ON b.familia = e.ganador_familia
WHERE e.cod_mun = '${inputs.municipio}'
ORDER BY e.fecha
```

```sql elec_mun_gen
SELECT *, participacion AS valor FROM ${elec_mun} WHERE tipo = '02' ORDER BY fecha
```

```sql elec_mun_bloques
SELECT fecha, bloque, pct FROM (
    SELECT fecha, unnest(['Izquierda', 'Derecha', 'Centro', 'Nacionalistas y regionalistas']) AS bloque,
        unnest([pct_izquierda, pct_derecha, pct_centro, pct_nacionalistas]) AS pct
    FROM ${elec_mun_gen})
ORDER BY fecha
```

{#if elec_mun_gen.length > 0}

<span id="elecciones"></span>

## Elections

<Grid cols=2>
    <KpiCard title="Turnout in general elections" value={elec_mun_gen.slice(-1)[0]?.participacion}
        formattedValue="{formatNumber(elec_mun_gen.slice(-1)[0]?.participacion, 1)}%"
        period="{elec_mun_gen.slice(-1)[0]?.anio ?? '…'} · excluding votes from residents abroad"
        source="Ministry of the Interior" href="/en/sociedad/elecciones" sparklineData={elec_mun_gen} />
    <KpiCard title="Most voted in general elections" value={elec_mun_gen.slice(-1)[0]?.ganador_pct}
        formattedValue="{elec_mun_gen.slice(-1)[0]?.ganador_siglas ?? '…'} · {formatNumber(elec_mun_gen.slice(-1)[0]?.ganador_pct, 1)}%"
        period="{elec_mun_gen.slice(-1)[0]?.anio ?? '…'}" source="Ministry of the Interior"
        sparklineData={elec_mun_gen.map(d => ({...d, valor: d.ganador_pct}))} />
</Grid>

<LineChart data={elec_mun_bloques} x=fecha y=pct series=bloque yFmt='0"%"' markers=true
    seriesColors={{'Izquierda': '#dc2626', 'Derecha': '#2563eb', 'Centro': '#f97316', 'Nacionalistas y regionalistas': '#ca8a04'}}
    title="Vote by bloc in general elections, % of valid votes" />

<DataTable data={elec_mun} rows=10>
    <Column id=anio title="Year" fmt='0' />
    <Column id=eleccion title="Election" />
    <Column id=ganador_siglas title="Most voted" />
    <Column id=ganador_pct title="% of vote" fmt='0.0"%"' />
    <Column id=participacion title="Turnout" fmt='0.0"%"' />
</DataTable>

{/if}

<span id="alcaldia"></span>

## Who governs?

<div class="not-prose rounded-xl border border-gray-200 dark:border-gray-800 bg-white dark:bg-gray-900 p-5 my-4" style="border-left: 6px solid {alcalde[0].color}">
    <p class="text-xs uppercase tracking-wide text-gray-500 mb-1">{alcalde[0]?.cargo ?? '…'} since {alcalde[0]?.desde ?? '…'}</p>
    <p class="text-2xl font-bold text-gray-900 dark:text-white capitalize mb-1">{alcalde[0]?.alcalde ?? '…'}</p>
    <p class="text-sm text-gray-700 dark:text-gray-300 mb-0">List: <b>{alcalde[0]?.partido_original ?? '…'}</b> · Political family: <b>{alcalde[0]?.familia ?? '…'}</b></p>
</div>

<Grid cols=2>
    <KpiCard
        title="Years in office"
        value={alcalde[0]?.anios_en_cargo}
        formattedValue={formatNumber(alcalde[0]?.anios_en_cargo, 1)}
        unit="years"
        period="continuously, including previous terms"
    />
    <KpiCard
        title="Years of {alcalde[0]?.familia ?? '…'} holding the mayoralty"
        value={alcalde[0]?.anios_partido}
        formattedValue={formatNumber(alcalde[0]?.anios_partido, 1)}
        unit="years"
        period="governing without interruption since {alcalde[0]?.primer_anio_familia ?? '…'}"
    />
</Grid>

{#if familias_mandato.length > 1}

<BarChart
    data={familias_mandato}
    x=mandato
    y=mandatos
    series=familia
    type=stacked
    yMax=1
    yAxisLabels=false
    yGridlines=false
    title="Political family holding the mayoralty at the start of each term"
    seriesColors={Object.fromEntries(familias_mandato.map(f => [f.familia, f.color]))}
/>

{/if}

<Details title="All mayors since 1979">

<DataTable data={historia_alcaldes} rows=15>
    <Column id=mandato title="Term" />
    <Column id=alcalde title="Mayor" />
    <Column id=toma_posesion title="Took office" />
    <Column id=lista title="List" />
    <Column id=familia title="Family" />
</DataTable>

</Details>

<p class="text-xs text-gray-500">Lists are grouped into political families (for example, PSC, PSOE-A or PSdeG-PSOE under «PSOE»). Years are calculated from the continuity of the name and the family across terms; in 2007-2023 the source sometimes uses generic coalition labels («C. ELECTORAL», «OTROS»), which appear as «Sin detalle en la fuente» (no detail in the source) when they cannot be resolved.</p>

{/if}

---

<span id="fuentes"></span>

## Official sources

- **[INE – Official population figures for municipalities (Municipal Register)](https://www.ine.es/jaxiT3/Tabla.htm?t=29005)**
- **[Ministry of Finance – Local authority budget outturns (CONPREL)](https://serviciostelematicosext.hacienda.gob.es/SGFAL/CONPREL)**: revenue and spending by chapter, area and policy for every town council since 2010.
- **[Banco de España – Statistical Bulletin, chapter 14](https://www.bde.es/webbe/es/estadisticas/temas/administraciones-publicas.html)**: debt of town councils with more than 300,000 inhabitants.
- **[Ministry of Territorial Policy – Mayors and councillors](https://concejales.redsara.es/consulta/)**: current mayor (2023-2027 term) and historical lists of mayors since 1979 from the Local Information System.
- **[INE – Household Income Distribution Atlas](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177088&menu=ultiDatos&idp=1254735976608)**: income by municipality, district and census section from tax data.
- **[INE – Census section maps](https://www.ine.es/ss/Satellite?L=es_ES&c=Page&cid=1259952026632&p=1259952026632&pagename=ProductosYServicios%2FPYSLayout)**: boundaries of the sections for each year (neighbourhood maps).
- **[Ministry of the Interior – Election results by polling station](https://infoelectoral.interior.gob.es/es/elecciones-celebradas/area-de-descargas/)**: general, local and European elections, added up by census section.
- **[National Geographic Institute – Street map (IGN Base)](https://www.ign.es/web/ign/portal/ide-area-nodo-ide-ign)**: street background of the neighbourhood maps.

<LastRefreshed prefix="Data updated" />
