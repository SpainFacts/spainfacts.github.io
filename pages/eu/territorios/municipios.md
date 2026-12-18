---
title: Udalerriak
description: "Bilatu Espainiako edozein udalerri: biztanleria, udalaren kontuak eta tamaina bereko udalerriekiko alderaketa."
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
    // Urteei euskal atzizkia eransten die (2021eko, 2023ko, 1979tik...)
    const urte = (n, s) => (n == null || n === '' ? '' : n + ([1, 5, 10, 15].includes(Number(n) % 20) ? 'e' : '') + s);
    // Datuetatik gaztelaniaz datozen datak euskaratzen ditu («mayo de 2024» → «2024ko maiatza»)
    const HILAK = {enero: 'urtarrila', febrero: 'otsaila', marzo: 'martxoa', abril: 'apirila', mayo: 'maiatza', junio: 'ekaina', julio: 'uztaila', agosto: 'abuztua', septiembre: 'iraila', octubre: 'urria', noviembre: 'azaroa', diciembre: 'abendua'};
    const dataEu = (t) => {
        const s = String(t ?? '');
        let m = s.match(/^(\d{1,2}) de (\p{L}+) de (\d{4})$/u);
        if (m && HILAK[m[2].toLowerCase()]) return urte(m[3], 'ko') + ' ' + HILAK[m[2].toLowerCase()].slice(0, -1) + 'aren ' + m[1];
        m = s.match(/^(\p{L}+) de (\d{4})$/u);
        if (m && HILAK[m[1].toLowerCase()]) return urte(m[2], 'ko') + ' ' + HILAK[m[1].toLowerCase()];
        return s;
    };
</script>

```sql lista_municipios
SELECT m.cod_mun, CASE WHEN m.cod_mun = '15030' THEN 'A Coruña' ELSE m.municipio END AS municipio, p.nombre AS provincia, m.poblacion
FROM mother.poblacion_municipios m
LEFT JOIN mother.territorios p ON p.nivel = 'provincia' AND p.cod = m.cod_prov
WHERE m.anio = (SELECT max(anio) FROM mother.poblacion_municipios)
ORDER BY m.poblacion DESC
```

# Udalerriaren datuak

Bilatu udalerri bat haren datuak ikusteko eta fitxa partekatzeko.

<BuscadorMunicipio opciones={lista_municipios} name="municipio" defecto="28079" listo={mun[0]?.cod_mun} />

```sql mun
SELECT
    m.cod_mun, CASE WHEN m.cod_mun = '15030' THEN 'A Coruña' ELSE m.municipio END AS municipio, m.poblacion, m.anio,
    p.nombre AS provincia, '/eu' || p.ruta AS provincia_ruta,
    c.nombre AS ccaa, '/eu' || c.ruta AS ccaa_ruta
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

<p class="mb-4 mt-2"><strong>Pertsona nabarmena:</strong> Jonatan.</p>

{:else if inputs.municipio === '15030'}

<p class="mb-4 mt-2"><strong>Pertsona nabarmena:</strong> Anabel.</p>

{/if}

<div class="sf-municipio-resumen not-prose">
    <KpiCard
        title="Biztanleria"
        value={mun[0]?.poblacion}
        formattedValue={formatNumber(mun[0]?.poblacion, 0)}
        unit="biz."
        period="{urte(mun[0]?.anio, 'ko')} urtarrilaren 1a"
        source="INE – Udal Erroldak"
        sparklineData={serie_poblacion}
    />
    <KpiCard
        title="Bilakaera 10 urtean"
        value={poblacion_contexto[0]?.crecimiento_10}
        formattedValue={formatNumber(poblacion_contexto[0]?.crecimiento_10, 1)}
        unit="%"
        direction="positive-up"
        sparklineData={serie_poblacion.slice(-10)}
        chartUnit="hab."
        chartMultiplier={1}
    />
    <KpiCard
        title="Postua Espainian biztanleriaren arabera"
        value={poblacion_contexto[0]?.puesto}
        formattedValue="{formatNumber(poblacion_contexto[0]?.puesto, 0)}."
        period="{formatNumber(lista_municipios.length, 0)} udaleritik"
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
    title="Biztanleria urtarrilaren 1ean (Udal Erroldak)"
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

## Udalaren kontuak

{#if cuentas_ultimo.length > 0}

{#if cuentas_ultimo[0].anio < cuentas_serie.filter(r => !r.provisional).slice(-1)[0]?.anio}

<div class="not-prose rounded-lg border border-amber-300 bg-amber-50 dark:bg-amber-950/40 dark:border-amber-700 p-3 my-3 text-sm text-amber-900 dark:text-amber-200">
Eskuragarri dagoen azken datua <b>{urte(cuentas_ultimo[0].anio, 'koa')}</b> da: harrezkero, udal honek ez dio Ogasunari bere aurrekontuen likidazioa bidali; beraz, zifrak oso zaharkituta egon daitezke.
</div>

{/if}

Udalaren aurrekontuaren likidazioa (benetan diru-sartu eta gastatu dena, ez aurrekontuan jasotakoa). Alderaketa bidezkoa izan dadin, **biztanleria-tarte bereko udalerrien medianarekin** alderatzen da ({cuentas_ultimo[0]?.tramo ?? '…'} biztanle). Zenbatekoak **biztanleko** eta **inflazioa kenduta** daude, {urte(base[0]?.anio_base, 'ko')} eurotan.

<Grid cols=3>
    <KpiCard
        title="Gastua biztanleko"
        value={cuentas_ultimo[0]?.gasto_hab_real}
        formattedValue={formatNumber(cuentas_ultimo[0]?.gasto_hab_real, 0)}
        unit="€"
        period="Bere tartearen mediana: {formatNumber(cuentas_ultimo[0]?.gasto_hab_tramo_real, 0)} € · {cuentas_ultimo[0]?.anio ?? '…'}{cuentas_ultimo[0]?.provisional ? ' (aurrerapena)' : ''}, {urte(base[0]?.anio_base, 'ko')} eurotan"
        source="Ogasun Ministerioa"
        sparklineData={cuentas_serie.filter(r => r.tiene_datos && r.gasto_hab_real != null && r.anio <= cuentas_ultimo[0]?.anio).map(r => ({anio: r.anio, valor: r.gasto_hab_real}))}
    />
    <KpiCard
        title="Diru-sarrerak biztanleko"
        value={cuentas_ultimo[0]?.ingreso_hab_real}
        formattedValue={formatNumber(cuentas_ultimo[0]?.ingreso_hab_real, 0)}
        unit="€"
        period="Bere tartearen mediana: {formatNumber(cuentas_ultimo[0]?.ingreso_hab_tramo_real, 0)} € · {urte(base[0]?.anio_base, 'ko')} eurotan"
        sparklineData={cuentas_serie.filter(r => r.tiene_datos && r.ingreso_hab_real != null && r.anio <= cuentas_ultimo[0]?.anio).map(r => ({anio: r.anio, valor: r.ingreso_hab_real}))}
    />
    <KpiCard
        title="Saldo ez-finantzarioa biztanleko"
        value={cuentas_ultimo[0]?.saldo_hab_real}
        formattedValue={formatNumber(cuentas_ultimo[0]?.saldo_hab_real, 0)}
        unit="€"
        period="1etik 7rako kapituluetako diru-sarrerak − gastuak, {urte(base[0]?.anio_base, 'ko')} eurotan · guztira: {formatCompact(cuentas_ultimo[0]?.saldo_no_financiero, 1)} € korronte"
        direction="positive-up"
        sparklineData={cuentas_serie.filter(r => r.tiene_datos && r.saldo_hab_real != null && r.anio <= cuentas_ultimo[0]?.anio).map(r => ({anio: r.anio, valor: r.saldo_hab_real}))}
    />
</Grid>

{#if personal_ayto.length > 0 && personal_ayto[0]?.gastos_c1 != null}

<Grid cols=2>
    <KpiCard
        title="Langile-gastua biztanleko"
        value={personal_ayto[0]?.por_habitante}
        formattedValue={formatNumber(personal_ayto[0]?.por_habitante, 0)}
        unit="€"
        period="Bere tartearen mediana: {formatNumber(personal_ayto[0]?.mediana_tramo, 0)} € · {personal_ayto[0]?.anio ?? '…'}, {urte(base[0]?.anio_base, 'ko')} eurotan"
        source="Ogasun Ministerioa (1. kapitulua)"
        href="/eu/cuentas-publicas/empleo-publico"
    />
    <KpiCard
        title="Langileen pisua gastuan"
        value={personal_ayto[0]?.peso}
        formattedValue="{formatNumber(personal_ayto[0]?.peso / 0.01, 0)} %"
        period="{formatCompact(personal_ayto[0]?.gastos_c1, 1)} € korronte soldatetan, kotizazioetan eta hautetsien ordainsarietan"
    />
</Grid>

{/if}

<LineChart
    data={cuentas_grafico}
    x=fecha
    y=euros
    series=serie
    yFmt=num0
    yAxisTitle="€ biztanleko"
    title="Gastua biztanleko ({urte(base[0]?.anio_base, 'ko')} eurotan, inflazioa kenduta)"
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
    title="Gastua biztanleko arloaren arabera, {cuentas_serie.filter(r => r.tiene_datos && !r.provisional).slice(-1)[0]?.anio ?? '…'} ({urte(base[0]?.anio_base, 'ko')} eurotan)"
    colorPalette={['#0f766e', '#94a3b8']}
/>

{/if}

{#if politicas_mun.length > 0}

<Details title="Gastua politiken arabera ({politicas_mun[0]?.anio ?? '…'})">

<DataTable data={politicas_mun} rows=all>
    <Column id=politica title="Gastu-politika" />
    <Column id=por_habitante title="€/biztanle ({urte(base[0]?.anio_base, 'ko')} eurotan)" fmt=num0 />
    <Column id=mediana_tramo title="Tartearen mediana (€/biz.)" fmt=num0 />
    <Column id=dif_pct title="Aldea (%)" fmt=num0 contentType=delta />
    <Column id=peso title="Pisua" fmt=pct1 contentType=bar barColor="#99f6e4" />
    <Column id=importe title="Gastua guztira (€ korronte)" fmt=num0 />
</DataTable>

</Details>

{/if}

{#if deuda_ayto.length > 0}

<LineChart
    data={deuda_ayto}
    x=fecha
    y=deuda_eur_hab_real
    yFmt=num0
    yAxisTitle="€ biztanleko"
    title="Udalaren zorra biztanleko ({urte(base[0]?.anio_base, 'ko')} eurotan, Espainiako Bankua)"
    lineColor="#b45309"
/>

<p class="text-xs text-gray-500">Zorra hiruhileko bakoitzaren amaieran: {formatCompact(deuda_ayto[deuda_ayto.length - 1]?.deuda_eur, 0)} € korronte azken datuan. Biztanleko, urte bakoitzeko Udal Erroldarekin eta inflazioa kenduta.</p>

{/if}

<p class="text-xs text-gray-500">Udala soilik (ez ditu barne hartzen diputazioa, mankomunitateak ezta udal-enpresak ere). Udalak Ogasunari likidazioa bidali ez zion urteak daturik gabe agertzen dira, ez zero gisa.</p>

{:else}

<p class="text-sm text-gray-500">Udal honek ez dio Ogasunari bere aurrekontuen likidazioa bidali eskuragarri dauden urteetan.</p>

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

## Gardentasuna

{#if tr_ent[0]?.n_incumplimientos_destacados > 0}
<div role="alert" class="not-prose my-4 rounded-xl border-2 border-red-600 bg-red-50 p-4 dark:border-red-500 dark:bg-red-950/50">
    <p class="text-sm font-bold uppercase tracking-wider text-red-700 dark:text-red-300">⚠ Ez da ageri erregistro ofizialean</p>
    <p class="mt-1 text-lg font-extrabold leading-snug text-red-700 dark:text-red-300">{tr_ent[0]?.incumplimientos ?? '…'}</p>
    <p class="mt-1 text-sm text-red-900 dark:text-red-100">Legezko epea duela hiru hilabete baino gehiago amaitu zen, eta ez da iturri ofizialean ageri azken deskargaren datan. Beste bide batetik bidali izan liteke: taulako errenkada bakoitzak bere iturrira eramaten du.</p>
</div>
{/if}

Bidaltzen al du udal honek garaiz legeak eskatzen diona? SpainFactsen **neurketa propioa** da, data duten erregistro ofizialekin egina. Ogasunak, Kontuen Auzitegiak, Diru-laguntzen Datu-base Nazionalak eta Kontratazio Plataformak adierazten dute betebehar bakoitza ageri den eta noiz iritsi zen bere epearekin alderatuta ([irizpideak eta kodea](/eu/fuentes#spainfactsen-neurketa-propioko-datuak)). Bere tamainako udalekin alderatzen da ({tr_ent[0]?.tramo_poblacion ?? '…'} biztanle).

<Grid cols=3>
    <KpiCard
        title="Betetze-indizea"
        value={tr_ent[0]?.indice}
        formattedValue={tr_ent[0]?.indice == null ? 'Indizerik gabe' : '100etik ' + formatNumber(tr_ent[0]?.indice, 1)}
        period="Bere tamainakoen batez bestekoa Espainian: {formatNumber(tr_ent[0]?.media_tramo_espana, 1)} · bere probintzian: {formatNumber(tr_ent[0]?.media_tramo_provincia, 1)}"
        source="SpainFacts (neurketa propioa)"
        sparklineData={tr_serie.filter(d => d.serie === 'Este ayuntamiento').map(d => ({...d, y: d.nota}))}
    />
    <KpiCard
        title="Epea amaituta ageri ez diren betebeharrak"
        value={tr_ent[0]?.n_incumplimientos_destacados}
        formattedValue={formatNumber(tr_ent[0]?.n_incumplimientos_destacados ?? 0, 0)}
        period="neurtutako {formatNumber(tr_ent[0]?.obligaciones_medidas, 0)} betebeharretatik, epea amaitu eta 3 hilabete baino gehiagora"
        source="SpainFacts (neurketa propioa)"
    />
    <KpiCard
        title="Postua udalen artean"
        value={tr_ent[0]?.puesto}
        formattedValue={tr_ent[0]?.puesto == null ? '—' : formatNumber(tr_ent[0]?.puesto, 0) + '.'}
        period="indizea duten {formatNumber(tr_ent[0]?.total_tipo, 0)} udaletatik (1.a = hobekien betetzen duena; asko berdinduta daude)"
        source="SpainFacts (neurketa propioa)"
    />
</Grid>

<DataTable data={tr_obl} rows=all link=url_fuente showLinkCol=false>
    <Column id=obligacion title="Betebeharra" />
    <Column id=periodo title="Aldia" />
    <Column id=plazo title="Epea" />
    <Column id=situacion title="Egoera" />
    <Column id=dias_retraso title="Atzerapen-egunak" fmt=num0 />
    <Column id=mediana_dias title="Behar dituen egunak (mediana)" fmt=num0 />
    <Column id=gobernante_en_plazo title="Alkatea epearen egunean" />
    <Column id=familia_en_plazo title="Alderdia" />
</DataTable>

<p class="text-xs text-gray-500">Betebehar bakoitzaren epea amaituta duen azken aldia erakusten da. «Sin registros» ez da ez-betetzea: baliteke diru-laguntzarik ez ematea edo diputazioak kontratatzea haren ordez. Egin klik errenkada batean iturri ofizialera joateko.</p>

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
    title="Betetzea urtez urte (0-100)"
/>
{/if}

{#if tr_eval.length > 0}
Gainera, udal honek bere gardentasun-atariaren **ebaluazio ofizial** bat du (beste metodo batekin; ez da neurketa propioarekin alderagarria):

<DataTable data={tr_eval} rows=all link=url_pagina showLinkCol=false>
    <Column id=evaluador title="Ebaluatzailea" />
    <Column id=indice title="Indizea" />
    <Column id=periodo title="Ebaluazioa" />
    <Column id=puntuacion title="Nota (100etik)" fmt=num1 contentType=colorscale colorMin=0 colorMax=100 />
</DataTable>
{/if}

Udal guztiak, metodoa eta alderdien araberako alderaketa [Publizitate aktiboa](/eu/transparencia/publicidad-activa#neurketa-propioa-administrazio-guztiak) orrian daude.

{/if}

{#if renta_mun.length > 0 || paro_mun.length > 0}

<span id="renta"></span>

## Errenta eta langabezia

<Grid cols=3>
{#if renta_mun.length > 0}
    <KpiCard
        title="Pertsonako errenta garbia"
        value={renta_mun.slice(-1)[0]?.renta_persona_real}
        formattedValue="{formatNumber(renta_mun.slice(-1)[0]?.renta_persona_real, 0)} €"
        period="urtean, {renta_mun.slice(-1)[0]?.anio ?? '…'}, 2025eko eurotan · {formatNumber(renta_mun.slice(-1)[0]?.puesto_espana, 0)}. postua {formatNumber(renta_mun.slice(-1)[0]?.municipios_con_dato, 0)} udaleritik · probintzia: {formatNumber(renta_mun.slice(-1)[0]?.renta_persona_provincia, 0)} €"
        direction="positive-up"
        source="INE / Errentaren Atlasa"
        href="/eu/sociedad/desigualdad"
        sparklineData={renta_mun.map(d => ({...d, y: d.renta_persona_real}))}
    />
    <KpiCard
        title="Etxeko errenta garbia"
        value={renta_mun.slice(-1)[0]?.renta_hogar_real}
        formattedValue="{formatNumber(renta_mun.slice(-1)[0]?.renta_hogar_real, 0)} €"
        period="urtean, {renta_mun.slice(-1)[0]?.anio ?? '…'}, 2025eko eurotan"
        direction="positive-up"
        source="INE / Errentaren Atlasa"
        href="/eu/sociedad/desigualdad"
        sparklineData={renta_mun.map(d => ({...d, y: d.renta_hogar_real}))}
    />
{/if}
{#if paro_mun.length > 0 && !paro_mun[0]?.oculto}
    <KpiCard
        title="Erregistratutako langabezia"
        value={paro_mun[0]?.por_100_hab}
        formattedValue="{formatNumber(paro_mun[0]?.por_100_hab, 1)} 100 biz. bakoitzeko"
        period="{paro_mun[0]?.mes_txt ?? '…'} · {formatNumber(paro_mun[0]?.paro_registrado, 0)} pertsona ({formatNumber(paro_mun[0]?.variacion_anual_pct, 1)} % urtebetean)"
        direction="positive-down"
        source="SEPE"
        href="/eu/economia/paro"
        sparklineData={[{x: paro_mun[0]?.mes_iso_hace_1_anio, y: paro_mun[0]?.por_100_hab_hace_1_anio}, {x: paro_mun[0]?.mes_iso, y: paro_mun[0]?.por_100_hab}]}
    />
{/if}
</Grid>

{#if renta_mun.length > 1}
<LineChart
    data={renta_mun}
    x=anio
    y={['renta_persona_real', 'renta_persona_provincia']}
    seriesLabels={{renta_persona_real: mun[0]?.municipio, renta_persona_provincia: 'Probintzia'}}
    colorPalette={['#b45309', '#94a3b8']}
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ pertsonako eta urteko (errealak)"
    title="Pertsonako batez besteko errenta garbia, 2025eko eurotan"
/>
{/if}

{#if renta_mun_distritos.length > 1}
<BarChart
    data={renta_mun_distritos}
    x=distrito
    y=renta_persona_real
    yFmt='#,##0" €"'
    title="Pertsonako errenta barruti bakoitzean ({renta_mun_distritos[0]?.anio ?? '…'}, 2025eko eurotan)"
/>
{/if}

<p class="text-xs text-gray-500">Errenta: INEren Etxeen Errenta Banaketaren Atlasa, zerga-datuetan oinarrituta. Langabezia: hilaren azken egunean SEPEn erregistratutako langabe eskatzaileak, udalerriko biztanleria osoaren gainean (udalerrika ez dago 16 eta 64 urte bitarteko biztanleriaren daturik).</p>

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

## Auzoz auzo

Orban bakoitza **errolda-sekzio** bat da, estatistika ofizialeko unitaterik txikiena: hautesleku berean bozkatzen duten 1.000-2.500 pertsona inguru. Pasatu sagua gainetik bakoitzaren zifra ikusteko.

<Details title="Errolda atalen mapak aztertu">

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
    tooltip={[{id: 'seccion', showColumnName: false, valueClass: 'font-semibold'}, {id: 'renta_persona_real', title: 'Errenta pertsonako', prefixCol: 'renta_persona_marca', fmt: '#,##0" €"'}, {id: 'renta_hogar_real', title: 'Etxeko', prefixCol: 'renta_hogar_marca', fmt: '#,##0" €"'}]}
    height=520
    title="Pertsonako batez besteko errenta garbia, {barrios_renta[0]?.anio ?? '…'} ({barrios_renta[0]?.anio_base ?? '…'}ko eurotan)"
/>

{/if}

{#if barrios_elecciones.length > 0}

<ButtonGroup name=barrio_eleccion title="Hauteskundeak">
    {#if barrios_elecciones.some(e => e.tipo === '02')}<ButtonGroupItem valueLabel="Orokorrak 2023" value="02" default />{/if}
    {#if barrios_elecciones.some(e => e.tipo === '04')}<ButtonGroupItem valueLabel="Udalekoak 2023" value="04" default={!barrios_elecciones.some(e => e.tipo === '02')} />{/if}
    {#if barrios_elecciones.some(e => e.tipo === '07')}<ButtonGroupItem valueLabel="Europakoak 2024" value="07" />{/if}
    {#if barrios_elecciones.some(e => e.tipo === '05')}<ButtonGroupItem valueLabel="Autonomikoak {barrios_elecciones.find(e => e.tipo === '05')?.anio}" value="05" />{/if}
</ButtonGroup>

<ButtonGroup name=barrio_capa title="Zer ikusi">
    <ButtonGroupItem valueLabel="Bozkatuena" value="ganador" default />
    <ButtonGroupItem valueLabel="Ezkerra" value="izquierda" />
    <ButtonGroupItem valueLabel="Eskuina" value="derecha" />
    <ButtonGroupItem valueLabel="Erdigunea" value="centro" />
    <ButtonGroupItem valueLabel="Abertzaleak" value="nacionalistas" />
    <ButtonGroupItem valueLabel="PSOE" value="psoe" />
    <ButtonGroupItem valueLabel="PP" value="pp" />
    <ButtonGroupItem valueLabel="Vox" value="vox" />
    <ButtonGroupItem valueLabel="IU, Podemos eta Sumar" value="ips" />
    <ButtonGroupItem valueLabel="Parte-hartzea" value="participacion" />
</ButtonGroup>

{#if barrios_voto[0]?.cobertura}

<p class="text-sm text-amber-700 dark:text-amber-400">Iturriaren oharra: {barrios_voto[0]?.cobertura ?? '…'}.</p>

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
    tooltip={[{id: 'seccion', showColumnName: false, valueClass: 'font-semibold'}, {id: 'ganador_siglas', title: 'Bozkatuena'}, {id: 'ganador_pct', title: 'Baliozkoen %', fmt: '0.0"%"'}, {id: 'participacion', title: 'Parte-hartzea', fmt: '0.0"%"'}]}
    height=520
    title="Sekzio bakoitzean bozkatuena · {barrios_voto[0]?.eleccion ?? '…'}"
/>


<p class="text-xs text-gray-500">Zenbat eta kolore biziagoa, orduan eta handiagoa da bozkatuenaren ehunekoa.</p>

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
    tooltip={[{id: 'seccion', showColumnName: false, valueClass: 'font-semibold'}, {id: 'valor', title: '%', fmt: '0.0"%"'}, {id: 'ganador_siglas', title: 'Bozkatuena'}]}
    height=520
    title="{inputs.barrio_capa === 'participacion' ? 'Parte-hartzea' : ({izquierda: 'Ezkerra', derecha: 'Eskuina', centro: 'Erdigunea', nacionalistas: 'Abertzaleak eta erregionalistak', psoe: 'PSOE', pp: 'PP', vox: 'Vox', ips: 'IU, Podemos eta Sumar'})[inputs.barrio_capa] + ', baliozkoen %'} sekzio bakoitzean · {barrios_voto[0]?.eleccion ?? '…'}"
/>

{/if}
{:else}

<p class="text-sm text-gray-500">Ez dago hauteskunde hauen emaitzarik sekzioka udalerri honetan (udal hauteskundeetan 250 biztanletik gorako eta zerrenda itxiak dituzten udalerrienak bakarrik argitaratzen dira).</p>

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
    title="Auzo aberatsek eta pobreek bestela bozkatzen dute? Botoa blokeka, sekzioaren errentaren arabera · {barrios_voto[0]?.eleccion ?? '…'}"
/>

<p class="text-xs text-gray-500">Udalerriko sekzioak pertsonako errentaren arabera ordenatzen dira eta sekzio kopuru bereko bost taldetan banatzen dira; talde bakoitzaren botoa bere sekzioen batez bestekoa da, bozkatzaileen arabera haztatua.</p>

{/if}
{/if}

<p class="text-xs text-gray-500">Errolda-sekzioak: datu bakoitzaren urteko INEren mugak, IGNren kale-mapa gainean. Errenta: INEren Etxeen Errenta Banaketaren Atlasa; sekzio aberatsenak eta pobreenak gehieneko eta gutxieneko balio berean mozten ditu (horregatik daramate aurrean «≥» edo «≤»). Botoak: Barne Ministerioaren emaitzak mahaika, sekzioka batuta, atzerrian bizi direnen botorik gabe. Botoen ehunekoak baliozko botoen gainekoak dira (hautagaitzak eta zuriak). Sekzioak zatitu edo berriro zenbakitzen dira biztanleria aldatzen denean; beraz, batzuk grisez ager daitezke urte horretako daturik ez badago. Autonomia-hauteskundeak: erkidego bakoitzaren mahaikako datuak (Barne Ministerioak ez ditu argitaratzen), sekzioka batuta. Asturiasek Gijóngoak baino ez ditu argitaratzen, eta Extremadurak Cácereskoak.</p>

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

## Etxebizitza turistikoak

<Grid cols=2>
    <KpiCard
        title="Etxebizitza turistikoak"
        value={tur_vut_mun.slice(-1)[0]?.pct_viviendas}
        formattedValue="Etxebizitzen {formatNumber(tur_vut_mun.slice(-1)[0]?.pct_viviendas, 2)} %"
        period="{dataEu(tur_vut_mun.slice(-1)[0]?.periodo_txt)} · Espainia: {formatNumber(tur_vut_mun.slice(-1)[0]?.pct_viviendas_espana, 2)} %"
        source="INE (esperimentala)"
        href="/eu/economia/turismo"
        sparklineData={tur_vut_mun.filter(d => d.pct_viviendas != null).map(d => ({x: d.periodo, y: d.pct_viviendas}))}
    />
    <KpiCard
        title="1.000 biztanleko"
        value={tur_vut_mun.slice(-1)[0]?.viviendas_1000hab}
        formattedValue="{formatNumber(tur_vut_mun.slice(-1)[0]?.viviendas_1000hab, 1)}"
        period="{formatNumber(tur_vut_mun.slice(-1)[0]?.viviendas, 0)} etxebizitza, {formatNumber(tur_vut_mun.slice(-1)[0]?.plazas, 0)} plazarekin · Espainia: {formatNumber(tur_vut_mun.slice(-1)[0]?.viviendas_1000hab_espana, 1)}"
        source="INE (esperimentala)"
        sparklineData={tur_vut_mun.filter(d => d.viviendas_1000hab != null).map(d => ({x: d.periodo, y: d.viviendas_1000hab}))}
    />
</Grid>

<p class="text-xs text-gray-500">Plataforma digital handietan ostatu turistiko gisa iragarritako etxebizitzak (INEren neurketa esperimentala, seihilekoa). {#if tur_vut_mun.slice(-1)[0]?.puesto}Etxebizitza turistikoen ehunekoaren arabera, {formatNumber(tur_vut_mun.slice(-1)[0]?.puesto, 0)}. udalerria da, 1.000 biztanle edo gehiago dituzten {formatNumber(tur_vut_mun.slice(-1)[0]?.n_ranking, 0)} udalerrien artean.{/if} Gehiago: <a href="/eu/economia/turismo">Turismoa</a>.</p>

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

## Nekazaritza-lurzorua

{#if suelo_toda.superficie_agraria_km2 > 0}

Udal-mugartearen {formatNumber(suelo_toda.pct_agraria, 0)} % nekazaritza-azalera da ({formatNumber(suelo_toda.superficie_agraria_km2, 1)} km²; probintzian, {formatNumber(suelo_prov?.pct_agraria, 0)} %). Lur horretan testura **{etiquetaSuelo('TEXTURA', suelo_toda.textura_dominante, idioma).toLowerCase()}** nagusitzen da, eta lurzoru mota hedatuena **{etiquetaSuelo('WRB', suelo_toda.wrb_dominante, idioma).toLowerCase()}** dira.

<Grid cols=3>
    <KpiCard
        title="Lur gogorrak (franko-buztintsuak eta buztintsuak)"
        value={suelo_toda.pct_fuertes}
        formattedValue="{formatNumber(suelo_toda.pct_fuertes, 0)} %"
        period="nekazaritza-azaleraren gainean · probintzia: {formatNumber(suelo_prov?.pct_fuertes, 0)} % · Espainia: {formatNumber(suelo_esp?.pct_fuertes, 0)} %"
        direction="neutral"
        source="SoilGrids · CORINE 2018"
    />
    <KpiCard
        title="Nekazaritza-lurzoruaren batez besteko pHa"
        value={suelo_toda.ph}
        formattedValue={formatNumber(suelo_toda.ph, 1)}
        period="{formatNumber(suelo_toda.pct_basico, 0)} % basikoa edo kareharritsua · probintzia: {formatNumber(suelo_prov?.ph, 1)} · Espainia: {formatNumber(suelo_esp?.ph, 1)}"
        direction="neutral"
        source="SoilGrids"
    />
    <KpiCard
        title="Batez besteko materia organikoa"
        value={suelo_toda.materia_organica_pct}
        formattedValue="{formatNumber(suelo_toda.materia_organica_pct, 1)} %"
        period="probintzia: {formatNumber(suelo_prov?.materia_organica_pct, 1)} % · Espainia: {formatNumber(suelo_esp?.materia_organica_pct, 1)} %"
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
        {id: 'arcilla_pct', title: 'Buztina (%)', fmt: 'num0'},
        {id: 'ph', title: 'pH', fmt: 'num1'},
        {id: 'materia_organica_pct', title: 'Materia organikoa (%)', fmt: 'num1'},
        {id: 'wrb_txt', title: 'Lurzoru mota'},
        {id: 'cultivo_txt', title: 'Labore nagusia'}
    ]}
/>

<p class="text-xs text-gray-500">Puntu bakoitza nekazaritza-azalera duen 250 × 250 m-ko gelaxka bat da, bere testuraren arabera koloreztatuta. pHaren, materia organikoaren, lurzoru motaren edo laborearen arabera, ikusi <a href="/eu/territorios/suelos?m={suelo_toda.cod_mun}">nekazaritza-lurzoruen mapa</a>.</p>

{/if}

{#if suelo_mun.length > 1}

<DataTable data={etiquetasSuelo(suelo_mun.filter((d) => d.cultivo !== 'Toda la superficie agraria'), idioma)} rows=10>
    <Column id=cultivo_txt title="Laborea" />
    <Column id=superficie_agraria_km2 title="Km²" fmt=num1 contentType=bar barColor="#e7d3b5" />
    <Column id=pct_de_la_agraria title="Nekazaritza-azaleraren %" fmt=num1 />
    <Column id=textura_txt title="Testura ohikoena" />
    <Column id=ph title="pH" fmt=num1 />
    <Column id=materia_organica_pct title="Materia organikoa (%)" fmt=num1 />
    <Column id=wrb_txt title="Lurzoru mota" />
</DataTable>

{/if}

{:else}

<p>CORINE 2018 lurzoru-erabileren mapak ez du nekazaritza-azalerarik markatzen udal-mugarte honetan: mendia edo hiria da, edo 25 ha baino gutxiagoko labore-lursailak ditu, eta CORINEk inguruan dutenarekin batzen ditu.</p>

{/if}

<p class="text-xs text-gray-500">SoilGrids ereduaren (ISRIC) goiko geruza landua (0-30 cm), 250 m-ko gelaxkekin, CORINE Land Cover 2018 maparen nekazaritza-azaleraren gainean. Udalerri txikietan zifra gelaxka gutxi batzuetatik ateratzen da: ideia bat egiteko balio du, ez du lursailaren lurzoru-analisirik ordezten. Espainiako gainerakoekin eta Europarekin alderaketa: <a href="/eu/territorios/suelos">nekazaritza-lurzoruak</a>.</p>

{/if}

<span id="seguridad"></span>

## Segurtasuna

<Grid cols=3>
    <KpiCard
        title="Arau-hauste penal ezagunak"
        value={crimen_mun[0]?.tasa}
        formattedValue={formatNumber(crimen_mun[0]?.tasa, 1)}
        period="1.000 biztanleko, {urte(crimen_mun[0]?.anio, 'an')} · Espainia: {formatNumber(crimen_mun[0]?.tasa_espana, 1)}"
        source="Barne Ministerioa"
        href="/eu/sociedad/criminalidad"
        sparklineData={crimen_mun_serie.filter(d => d.tasa != null).map(d => ({anio: d.anio, valor: d.tasa}))}
    />
    <KpiCard
        title="Indarkeriazko lapurretak"
        value={crimen_mun[0]?.robos_violencia}
        formattedValue={formatNumber(crimen_mun[0]?.robos_violencia, 2)}
        period="1.000 biztanleko"
        sparklineData={crimen_mun_serie.filter(d => d.robos_violencia != null).map(d => ({anio: d.anio, valor: d.robos_violencia}))}
    />
    <KpiCard
        title="Etxebizitzetako lapurretak"
        value={crimen_mun[0]?.robos_domicilios}
        formattedValue={formatNumber(crimen_mun[0]?.robos_domicilios, 2)}
        period="1.000 biztanleko"
        sparklineData={crimen_mun_serie.filter(d => d.robos_domicilios != null).map(d => ({anio: d.anio, valor: d.robos_domicilios}))}
    />
</Grid>

<p class="text-xs text-gray-500">Segurtasun-indarrek udal-mugartean ezagututako {formatNumber(crimen_mun[0]?.infracciones, 0)} arau-hauste penal (Kriminalitatearen Balantzea, 20.000 biztanletik gorako udalerriak). Udalerri turistikoetan edo aireportua dutenetan, erroldatutako biztanleko tasa altua ateratzen da, biktima asko bisitariak direlako.</p>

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

## Hauteskundeak

<Grid cols=2>
    <KpiCard title="Parte-hartzea hauteskunde orokorretan" value={elec_mun_gen.slice(-1)[0]?.participacion}
        formattedValue="{formatNumber(elec_mun_gen.slice(-1)[0]?.participacion, 1)} %"
        period="{elec_mun_gen.slice(-1)[0]?.anio ?? '…'} · atzerrian bizi direnen botorik gabe"
        source="Barne Ministerioa" href="/eu/sociedad/elecciones" sparklineData={elec_mun_gen} />
    <KpiCard title="Boto gehien hauteskunde orokorretan" value={elec_mun_gen.slice(-1)[0]?.ganador_pct}
        formattedValue="{elec_mun_gen.slice(-1)[0]?.ganador_siglas ?? '…'} · {formatNumber(elec_mun_gen.slice(-1)[0]?.ganador_pct, 1)} %"
        period="{elec_mun_gen.slice(-1)[0]?.anio ?? '…'}" source="Barne Ministerioa"
        sparklineData={elec_mun_gen.map(d => ({...d, valor: d.ganador_pct}))} />
</Grid>

<LineChart data={elec_mun_bloques} x=fecha y=pct series=bloque yFmt='0"%"' markers=true
    seriesColors={{'Izquierda': '#dc2626', 'Derecha': '#2563eb', 'Centro': '#f97316', 'Nacionalistas y regionalistas': '#ca8a04'}}
    title="Botoa blokeka hauteskunde orokorretan, baliozko botoen %" />

<DataTable data={elec_mun} rows=10>
    <Column id=anio title="Urtea" fmt='0' />
    <Column id=eleccion title="Hauteskundeak" />
    <Column id=ganador_siglas title="Boto gehien" />
    <Column id=ganador_pct title="Botoen %" fmt='0.0"%"' />
    <Column id=participacion title="Parte-hartzea" fmt='0.0"%"' />
</DataTable>

{/if}

<span id="alcaldia"></span>

## Nork gobernatzen du?

<div class="not-prose rounded-xl border border-gray-200 dark:border-gray-800 bg-white dark:bg-gray-900 p-5 my-4" style="border-left: 6px solid {alcalde[0].color}">
    <p class="text-xs uppercase tracking-wide text-gray-500 mb-1">{alcalde[0]?.cargo ?? '…'} · {alcalde[0]?.desde ?? '…'} datatik</p>
    <p class="text-2xl font-bold text-gray-900 dark:text-white capitalize mb-1">{alcalde[0]?.alcalde ?? '…'}</p>
    <p class="text-sm text-gray-700 dark:text-gray-300 mb-0">Zerrenda: <b>{alcalde[0]?.partido_original ?? '…'}</b> · Familia politikoa: <b>{alcalde[0]?.familia ?? '…'}</b></p>
</div>

<Grid cols=2>
    <KpiCard
        title="Urteak karguan"
        value={alcalde[0]?.anios_en_cargo}
        formattedValue={formatNumber(alcalde[0]?.anios_en_cargo, 1)}
        unit="urte"
        period="etenik gabe, aurreko agintaldiak barne"
    />
    <KpiCard
        title="{alcalde[0]?.familia ?? '…'} alkatetzan daramatzan urteak"
        value={alcalde[0]?.anios_partido}
        formattedValue={formatNumber(alcalde[0]?.anios_partido, 1)}
        unit="urte"
        period="etenik gabe gobernatzen du {urte(alcalde[0]?.primer_anio_familia, 'tik')}"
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
    title="Alkatetzaren familia politikoa agintaldi bakoitzaren hasieran"
    seriesColors={Object.fromEntries(familias_mandato.map(f => [f.familia, f.color]))}
/>

{/if}

<Details title="1979tik izan diren alkate guztiak">

<DataTable data={historia_alcaldes} rows=15>
    <Column id=mandato title="Agintaldia" />
    <Column id=alcalde title="Alkatea" />
    <Column id=toma_posesion title="Kargu-hartzea" />
    <Column id=lista title="Zerrenda" />
    <Column id=familia title="Familia" />
</DataTable>

</Details>

<p class="text-xs text-gray-500">Zerrendak familia politikotan biltzen dira (adibidez, PSC, PSOE-A edo PSdeG-PSOE «PSOE»n). Urteak agintaldien arteko izenaren eta familiaren jarraitutasunaren arabera kalkulatzen dira; 2007-2023 aldian, iturriak batzuetan koalizio-etiketa generikoak erabiltzen ditu («C. ELECTORAL», «OTROS»), eta ebatzi ezin direnean «Sin detalle en la fuente» gisa agertzen dira.</p>

{/if}

---

<span id="fuentes"></span>

## Iturri ofizialak

- **[INE – Udalerrien biztanleria-zifra ofizialak (Udal Erroldak)](https://www.ine.es/jaxiT3/Tabla.htm?t=29005)**
- **[Ogasun Ministerioa – Toki-erakundeen likidazioak (CONPREL)](https://serviciostelematicosext.hacienda.gob.es/SGFAL/CONPREL)**: udal bakoitzaren diru-sarrerak eta gastuak kapitulu, arlo eta politiken arabera, 2010etik.
- **[Espainiako Bankua – Buletin Estatistikoa, 14. kapitulua](https://www.bde.es/webbe/es/estadisticas/temas/administraciones-publicas.html)**: 300.000 biztanletik gorako udalen zorra.
- **[Lurralde Politikako Ministerioa – Alkateak eta zinegotziak](https://concejales.redsara.es/consulta/)**: egungo alkatea (2023-2027 agintaldia) eta Toki Informazio Sistemaren 1979tik aurreragoko alkate-zerrenda historikoak.
- **[INE – Etxeen Errenta Banaketaren Atlasa](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177088&menu=ultiDatos&idp=1254735976608)**: errenta udalerri, barruti eta errolda-sekzioka, zerga-datuetatik abiatuta.
- **[INE – Errolda-sekzioen kartografia](https://www.ine.es/ss/Satellite?L=es_ES&c=Page&cid=1259952026632&p=1259952026632&pagename=ProductosYServicios%2FPYSLayout)**: urte bakoitzeko sekzioen mugak (auzo-mapak).
- **[Barne Ministerioa – Hauteskunde-emaitzak mahaika](https://infoelectoral.interior.gob.es/es/elecciones-celebradas/area-de-descargas/)**: hauteskunde orokorrak, udalekoak eta Europakoak, errolda-sekzioka batuta.
- **[Institutu Geografiko Nazionala – Kale-mapa (IGN Base)](https://www.ign.es/web/ign/portal/ide-area-nodo-ide-ign)**: auzo-mapen kaleen hondoa.

<LastRefreshed prefix="Datuak eguneratuta" />
