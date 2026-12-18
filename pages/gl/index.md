---
title: SpainFacts · España en cifras
description: "Explora os datos oficiais de España. Descubre o teu concello, compara territorios e consulta os prezos, os salarios e a poboación."
hide_toc: true
hide_breadcrumbs: true
i18n_origen: c6ad2ed5f309
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import Portada from '../../../../../src/lib/components/Portada.svelte';
    import EstadoDatos from '../../../../../src/lib/components/EstadoDatos.svelte';
    import MapaEspana from '../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber, formatCompact } from '../../../../../src/lib/utils.js';
    import KpiCard from '../../../../../src/lib/components/KpiCard.svelte';
    import Chat from '../../../../../src/lib/components/Chat.svelte';
</script>

```sql lista_municipios
SELECT m.cod_mun, CASE WHEN m.cod_mun = '15030' THEN 'A Coruña' ELSE m.municipio END AS municipio, p.nombre AS provincia, m.poblacion
FROM mother.poblacion_municipios m
JOIN mother.territorios p ON p.nivel = 'provincia' AND p.cod = m.cod_prov
WHERE m.anio = (SELECT max(anio) FROM mother.poblacion_municipios)
```

```sql poblacion
SELECT CAST(anio AS INTEGER) AS anio, poblacion AS valor
FROM mother.poblacion_territorios
WHERE nivel = 'pais' AND sexo = 'Total' AND anio >= 2000
ORDER BY anio
```

```sql metricas
SELECT metrica_id, periodo, valor
FROM mother.metricas
WHERE metrica_id IN ('tasa_paro', 'ipc_variacion_anual', 'deuda_publica_pib')
ORDER BY periodo
```

```sql ultimas_metricas
SELECT
    metrica_id,
    arg_max(valor, periodo) AS valor,
    arg_max(periodo, periodo) AS periodo,
    CASE WHEN metrica_id = 'ipc_variacion_anual' THEN strftime(max(periodo), '%m/%Y')
         ELSE CAST(CAST(year(max(periodo)) AS INTEGER) AS VARCHAR) || '-T' || CAST(CAST(quarter(max(periodo)) AS INTEGER) AS VARCHAR) END AS periodo_txt
FROM ${metricas}
GROUP BY metrica_id
```

```sql renovables_mes
SELECT
    date_trunc('month', fecha) AS mes,
    sum(renovable_mwh) / sum(generacion_total_mwh) AS valor
FROM mother.electricidad_diaria
WHERE fecha < date_trunc('month', (SELECT max(fecha) FROM mother.electricidad_diaria))
GROUP BY 1
ORDER BY 1
```

```sql renovables_30
WITH fin AS (SELECT max(fecha) AS hasta FROM mother.electricidad_diaria),
ventanas AS (
    SELECT 'actual' AS ventana, hasta FROM fin
    UNION ALL SELECT 'anterior', hasta - INTERVAL 1 YEAR FROM fin
), resumen AS (
    SELECT v.ventana, v.hasta, min(e.fecha) AS desde, count(DISTINCT e.fecha) AS dias,
        sum(e.renovable_mwh) / nullif(sum(e.generacion_total_mwh), 0) AS cuota
    FROM ventanas v LEFT JOIN mother.electricidad_diaria e
      ON e.fecha > v.hasta - INTERVAL 30 DAY AND e.fecha <= v.hasta
    GROUP BY 1, 2
)
SELECT a.cuota, a.hasta, a.dias,
    strftime(a.desde, '%d/%m/%Y') || ' – ' || strftime(a.hasta, '%d/%m/%Y') AS intervalo,
    CASE WHEN a.dias = 30 AND b.dias = 30 THEN 100 * (a.cuota - b.cuota) END AS cambio
FROM resumen a LEFT JOIN resumen b ON b.ventana = 'anterior'
WHERE a.ventana = 'actual'
```

```sql embalses
SELECT fecha, pct_llenado AS valor
FROM mother.embalses_semanal
WHERE nivel = 'pais' AND fecha >= (SELECT max(fecha) FROM mother.embalses_semanal WHERE nivel = 'pais') - INTERVAL 3 YEAR
ORDER BY fecha
```

```sql embalses_hoy
SELECT pct_llenado, dif_vs_media_10_anios, strftime(fecha, '%d/%m/%Y') AS fecha_txt
FROM mother.embalses_estado_actual
WHERE nivel = 'pais'
```

```sql enchufables
SELECT
    mes, strftime(mes, '%m/%Y') AS mes_txt,
    sum(matriculaciones) FILTER (WHERE energia IN ('bev', 'phev')) / sum(matriculaciones) AS valor
FROM mother.movilidad_matriculaciones_mensual
WHERE grupo = 'turismo' AND nuevo_usado = 'N' AND mes >= (SELECT max(mes) FROM mother.movilidad_matriculaciones_mensual) - INTERVAL 36 MONTH
GROUP BY mes
ORDER BY mes
```

```sql vida
SELECT anio, anios AS valor
FROM mother.salud_esperanza_vida
WHERE nivel = 'pais' AND sexo = 'Ambos sexos' AND anio >= 2000
ORDER BY anio
```

```sql precio
SELECT fecha, periodo, precio_90m2_real, euros_m2_real AS valor, interanual_real, anio_base
FROM mother.vivienda_precio_tasado
WHERE nivel = 'pais' AND euros_m2_real IS NOT NULL
ORDER BY fecha
```

<Portada bloque="inicio" datos={lista_municipios} />

## España en cifras

<div class="sf-cifras not-prose">
    <KpiCard
        title="Poboación"
        value={poblacion.slice(-1)[0]?.valor}
        formattedValue={formatCompact(poblacion.slice(-1)[0]?.valor, 2)}
        unit="hab."
        period="1 de xaneiro de {poblacion.slice(-1)[0]?.anio}"
        change={poblacion.slice(-2)[1]?.valor && poblacion.slice(-2)[0]?.valor ? (100 * (poblacion.slice(-2)[1].valor / poblacion.slice(-2)[0].valor - 1)).toFixed(1) : null}
        changeUnit="%"
        changePeriod="nun ano"
        direction="neutral"
        source="INE · Padrón"
        href="/gl/demografia"
        sparklineData={poblacion}
    />
    <KpiCard
        title="Taxa de paro"
        value={ultimas_metricas.find(d => d.metrica_id === 'tasa_paro')?.valor}
        formattedValue="{formatNumber(ultimas_metricas.find(d => d.metrica_id === 'tasa_paro')?.valor, 1)} %"
        period={ultimas_metricas.find(d => d.metrica_id === 'tasa_paro')?.periodo_txt}
        change={metricas.filter(d => d.metrica_id === 'tasa_paro').slice(-5).length === 5 ? (metricas.filter(d => d.metrica_id === 'tasa_paro').slice(-1)[0].valor - metricas.filter(d => d.metrica_id === 'tasa_paro').slice(-5)[0].valor).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="nun ano"
        direction="positive-down"
        source="INE (EPA)"
        href="/gl/economia/paro"
        sparklineData={metricas.filter(d => d.metrica_id === 'tasa_paro')}
    />
    <KpiCard
        title="Inflación"
        value={ultimas_metricas.find(d => d.metrica_id === 'ipc_variacion_anual')?.valor}
        formattedValue="{formatNumber(ultimas_metricas.find(d => d.metrica_id === 'ipc_variacion_anual')?.valor, 1)} %"
        period="IPC interanual · {ultimas_metricas.find(d => d.metrica_id === 'ipc_variacion_anual')?.periodo_txt}"
        change={metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-2).length === 2 ? (metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-1)[0].valor - metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-2)[0].valor).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="vs mes ant."
        direction="positive-down"
        source="INE"
        href="/gl/economia/ipc"
        sparklineData={metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-60)}
    />
    <KpiCard
        title="Vivenda"
        value={precio.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(precio.slice(-1)[0]?.valor, 0)} €/m²"
        period="{precio.slice(-1)[0]?.periodo} · € {precio.slice(-1)[0]?.anio_base}"
        change={precio.slice(-1)[0]?.interanual_real?.toFixed(1)}
        changePeriod="nun ano"
        direction="neutral"
        source="MIVAU"
        contexto={precio.slice(-1)[0]?.precio_90m2_real ? "90 m² ≈ " + formatNumber(precio.slice(-1)[0].precio_90m2_real, 0) + " €" : ""}
        href="/gl/vivienda"
        sparklineData={precio}
    />
</div>

<details class="sf-desplegable">
    <summary>Ver todos os indicadores</summary>
    <div class="sf-cifras not-prose">
    <KpiCard
        title="Débeda pública"
        value={ultimas_metricas.find(d => d.metrica_id === 'deuda_publica_pib')?.valor}
        formattedValue="{formatNumber(ultimas_metricas.find(d => d.metrica_id === 'deuda_publica_pib')?.valor, 1)} % do PIB"
        period={ultimas_metricas.find(d => d.metrica_id === 'deuda_publica_pib')?.periodo_txt}
        change={metricas.filter(d => d.metrica_id === 'deuda_publica_pib').slice(-5).length === 5 ? (metricas.filter(d => d.metrica_id === 'deuda_publica_pib').slice(-1)[0].valor - metricas.filter(d => d.metrica_id === 'deuda_publica_pib').slice(-5)[0].valor).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="nun ano"
        direction="positive-down"
        source="Eurostat / BdE"
        href="/gl/cuentas-publicas"
        sparklineData={metricas.filter(d => d.metrica_id === 'deuda_publica_pib')}
    />
    <KpiCard
        title="Electricidade renovable"
        value={renovables_30[0]?.cuota}
        formattedValue="{formatNumber(renovables_30[0]?.cuota / 0.01, 0)} %"
        period="{renovables_30[0]?.intervalo}"
        change={renovables_30[0]?.cambio?.toFixed(1)}
        changeUnit=" p.p."
        changePeriod="interanual"
        direction="positive-up"
        source="REE"
        href="/gl/energia-clima/mix-electrico"
        sparklineData={renovables_mes.slice(-36)}
    />
    <KpiCard
        title="Reserva de auga encorada"
        value={embalses_hoy[0]?.pct_llenado}
        formattedValue="{formatNumber(embalses_hoy[0]?.pct_llenado, 1)} %"
        period="{embalses_hoy[0]?.fecha_txt}"
        change={embalses_hoy[0]?.dif_vs_media_10_anios?.toFixed(1)}
        changeUnit=" p.p."
        changePeriod="vs media 10 anos"
        direction="positive-up"
        source="MITECO"
        href="/gl/energia-clima/embalses"
        sparklineData={embalses}
    />
    <KpiCard
        title="Coches novos enchufables"
        value={enchufables.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(enchufables.slice(-1)[0]?.valor / 0.01, 1)} %"
        period={enchufables.slice(-1)[0]?.mes_txt}
        change={enchufables.slice(-13).length === 13 ? (100 * (enchufables.slice(-1)[0].valor - enchufables.slice(-13)[0].valor)).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="nun ano"
        direction="positive-up"
        source="DGT"
        href="/gl/movilidad/coche-electrico"
        sparklineData={enchufables}
    />
    <KpiCard
        title="Esperanza de vida"
        value={vida.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(vida.slice(-1)[0]?.valor, 1)} anos"
        period="ao nacer · {vida.slice(-1)[0]?.anio}"
        change={vida.slice(-2).length === 2 ? (vida.slice(-1)[0].valor - vida.slice(-2)[0].valor).toFixed(1) : null}
        changeUnit=" anos"
        changePeriod="nun ano"
        direction="positive-up"
        source="INE / Eurostat"
        href="/gl/sociedad/salud"
        sparklineData={vida}
    />
    </div>
    <p class="my-3 text-sm text-gray-600 dark:text-gray-400">
    A poboación destacada aquí procede do Padrón do INE a 1 de xaneiro. A sección de <a href="/gl/demografia">Demografía</a> tamén mostra a Estatística Continua de Poboación, unha serie distinta; por iso as cifras poden diferir lixeiramente.
</p>
</details>

## España en mapas

```sql mapa_ccaa
WITH ccaa AS (
    SELECT cod, nombre, ruta FROM mother.territorios WHERE nivel = 'ccaa'
),
crimen AS (
    SELECT cod, tasa_1000 AS valor FROM mother.crimen_balance
    WHERE nivel = 'ccaa' AND categoria = 'Total infracciones penales' AND anio = (SELECT max(anio) FROM mother.crimen_balance)
),
vida AS (
    SELECT cod, anios AS valor FROM mother.salud_esperanza_vida
    WHERE nivel = 'ccaa' AND sexo = 'Ambos sexos' AND anio = (SELECT max(anio) FROM mother.salud_esperanza_vida WHERE nivel = 'ccaa')
),
empleo AS (
    SELECT cod, por_1000_hab AS valor FROM mother.empleo_territorio
    WHERE nivel = 'ccaa' AND administracion = 'Total' AND fecha = (SELECT max(fecha) FROM mother.empleo_territorio)
),
deuda AS (
    SELECT cod_ccaa AS cod, deuda_pct_pib AS valor FROM mother.ccaa_deuda WHERE fecha = (SELECT max(fecha) FROM mother.ccaa_deuda)
),
enchufables AS (
    SELECT cod_ccaa AS cod,
        100.0 * sum(matriculaciones) FILTER (WHERE energia IN ('bev', 'phev')) / sum(matriculaciones) AS valor
    FROM mother.movilidad_matriculaciones_provincia
    WHERE nuevo_usado = 'N' AND mes > (SELECT max(mes) FROM mother.movilidad_matriculaciones_provincia) - INTERVAL 12 MONTH
    GROUP BY cod_ccaa
),
crecimiento AS (
    SELECT a.cod, 100.0 * (a.poblacion / b.poblacion - 1) AS valor
    FROM mother.poblacion_territorios a
    JOIN mother.poblacion_territorios b ON b.nivel = a.nivel AND b.cod = a.cod AND b.sexo = a.sexo AND b.anio = a.anio - 10
    WHERE a.nivel = 'ccaa' AND a.sexo = 'Total' AND a.anio = (SELECT max(anio) FROM mother.poblacion_territorios)
)
SELECT c.cod, c.nombre, '/gl' || c.ruta AS ruta, x.valor
FROM ccaa c
LEFT JOIN (
    SELECT 'crimen' AS indicador, * FROM crimen
    UNION ALL SELECT 'vida', * FROM vida
    UNION ALL SELECT 'empleo', * FROM empleo
    UNION ALL SELECT 'deuda', * FROM deuda
    UNION ALL SELECT 'enchufables', * FROM enchufables
    UNION ALL SELECT 'crecimiento', * FROM crecimiento
) x ON x.cod = c.cod AND x.indicador = '${inputs.indicador_mapa}'
```

<ButtonGroup name=indicador_mapa>
    <ButtonGroupItem valueLabel="Crecemento da poboación" value="crecimiento" default />
    <ButtonGroupItem valueLabel="Esperanza de vida" value="vida" />
    <ButtonGroupItem valueLabel="Delitos" value="crimen" />
    <ButtonGroupItem valueLabel="Empregados públicos" value="empleo" />
    <ButtonGroupItem valueLabel="Coches enchufables" value="enchufables" />
    <ButtonGroupItem valueLabel="Débeda" value="deuda" />
</ButtonGroup>

<div class="sf-mapas">
    <div>
    <MapaEspana
    data={mapa_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="valor"
    valueFmt="num1"
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={365}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Teselas © Esri · Límites © Instituto Geográfico Nacional"
    tooltip={[
        {id: 'nombre', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'valor', title: 'Valor', fmt: 'num1'}
    ]}
/>

<p class="text-xs text-gray-500">
{#if inputs.indicador_mapa === 'crecimiento'}Crecemento da poboación nos últimos 10 anos (%), padrón do INE.{/if}
{#if inputs.indicador_mapa === 'vida'}Esperanza de vida ao nacer (anos), INE.{/if}
{#if inputs.indicador_mapa === 'crimen'}Infraccións penais coñecidas por 1.000 habitantes no último ano, Ministerio do Interior. As comunidades turísticas saen máis altas porque os visitantes non contan no denominador.{/if}
{#if inputs.indicador_mapa === 'empleo'}Empregados das tres administracións con posto na comunidade por 1.000 habitantes, Rexistro Central de Persoal.{/if}
{#if inputs.indicador_mapa === 'enchufables'}Porcentaxe de eléctricos e híbridos enchufables entre os turismos novos dos últimos 12 meses, DGT.{/if}
{#if inputs.indicador_mapa === 'deuda'}Débeda da comunidade autónoma en % do seu PIB, Banco de España. Ceuta e Melilla non teñen débeda autonómica propia.{/if}
Preme nunha comunidade para abrir a súa ficha.
</p>
    </div>
    <Portada bloque="mapas" datos={mapa_ccaa} poblacion={poblacion} vida={vida} indicador={inputs.indicador_mapa} />
</div>

## O meu peto

<Portada bloque="bolsillo" datos={poblacion} />

## Historias que contan os datos

<div class="sf-historias not-prose">
    <a href="/gl/varios/diputados-caseros"><small>Parlamento e Vivenda</small><strong class="font-editorial">Cantos deputados son caseiros?</strong><span>Cruzamento das 350 declaracións de bens do Congreso coas estatísticas do IRPF: quen declara rendas de alugueiro ou varias vivendas por partido.</span></a>
    <a href="/gl/analisis/brecha-vivienda-salarios"><small>Vivenda e Salarios</small><strong class="font-editorial">A fenda entre vivenda e salarios</strong></a>
    <a href="/gl/movilidad/flotas-e-impuestos"><small>Mobilidade e Fiscalidade</small><strong class="font-editorial">Quen merca os coches novos e onde tributan?</strong></a>
</div>

[__Todas as análises →__](/gl/analisis)

## Explora por temas

<Portada bloque="temas" />

## Últimos datos dispoñibles

<Portada bloque="cambios" />

<LastRefreshed prefix="Última publicación do sitio" />

<EstadoDatos compacto />

## Pregunta a SpainFacts

<Chat perezoso />

<Portada bloque="fuentes" />
