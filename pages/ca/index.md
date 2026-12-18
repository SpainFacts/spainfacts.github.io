---
title: SpainFacts · Espanya en xifres
description: "Explora les dades oficials d’Espanya. Descobreix el teu municipi, compara territoris i consulta els preus, els salaris i la població."
hide_toc: true
hide_breadcrumbs: true
og:
  image: https://spainfacts.org/og-spainfacts.png
i18n_origen: c6ad2ed5f309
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

## Espanya en xifres

<div class="sf-cifras not-prose">
    <KpiCard
        title="Població"
        value={poblacion.slice(-1)[0]?.valor}
        formattedValue={formatCompact(poblacion.slice(-1)[0]?.valor, 2)}
        unit="hab."
        period="1 de gener de {poblacion.slice(-1)[0]?.anio}"
        change={poblacion.slice(-2)[1]?.valor && poblacion.slice(-2)[0]?.valor ? (100 * (poblacion.slice(-2)[1].valor / poblacion.slice(-2)[0].valor - 1)).toFixed(1) : null}
        changeUnit="%"
        changePeriod="en un any"
        direction="neutral"
        source="INE · Padró"
        href="/ca/demografia"
        sparklineData={poblacion}
    />
    <KpiCard
        title="Taxa d'atur"
        value={ultimas_metricas.find(d => d.metrica_id === 'tasa_paro')?.valor}
        formattedValue="{formatNumber(ultimas_metricas.find(d => d.metrica_id === 'tasa_paro')?.valor, 1)} %"
        period={ultimas_metricas.find(d => d.metrica_id === 'tasa_paro')?.periodo_txt}
        change={metricas.filter(d => d.metrica_id === 'tasa_paro').slice(-5).length === 5 ? (metricas.filter(d => d.metrica_id === 'tasa_paro').slice(-1)[0].valor - metricas.filter(d => d.metrica_id === 'tasa_paro').slice(-5)[0].valor).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="en un any"
        direction="positive-down"
        source="INE (EPA)"
        href="/ca/economia/paro"
        sparklineData={metricas.filter(d => d.metrica_id === 'tasa_paro')}
    />
    <KpiCard
        title="Inflació"
        value={ultimas_metricas.find(d => d.metrica_id === 'ipc_variacion_anual')?.valor}
        formattedValue="{formatNumber(ultimas_metricas.find(d => d.metrica_id === 'ipc_variacion_anual')?.valor, 1)} %"
        period="IPC interanual · {ultimas_metricas.find(d => d.metrica_id === 'ipc_variacion_anual')?.periodo_txt}"
        change={metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-2).length === 2 ? (metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-1)[0].valor - metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-2)[0].valor).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="vs mes ant."
        direction="positive-down"
        source="INE"
        href="/ca/economia/ipc"
        sparklineData={metricas.filter(d => d.metrica_id === 'ipc_variacion_anual').slice(-60)}
    />
    <KpiCard
        title="Habitatge"
        value={precio.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(precio.slice(-1)[0]?.valor, 0)} €/m²"
        period="{precio.slice(-1)[0]?.periodo} · € {precio.slice(-1)[0]?.anio_base}"
        change={precio.slice(-1)[0]?.interanual_real?.toFixed(1)}
        changePeriod="en un any"
        direction="neutral"
        source="MIVAU"
        contexto={precio.slice(-1)[0]?.precio_90m2_real ? "90 m² ≈ " + formatNumber(precio.slice(-1)[0].precio_90m2_real, 0) + " €" : ""}
        href="/ca/vivienda"
        sparklineData={precio}
    />
</div>

<details class="sf-desplegable">
    <summary>Tots els indicadors</summary>
    <div class="sf-cifras not-prose">
    <KpiCard
        title="Deute públic"
        value={ultimas_metricas.find(d => d.metrica_id === 'deuda_publica_pib')?.valor}
        formattedValue="{formatNumber(ultimas_metricas.find(d => d.metrica_id === 'deuda_publica_pib')?.valor, 1)} % del PIB"
        period={ultimas_metricas.find(d => d.metrica_id === 'deuda_publica_pib')?.periodo_txt}
        change={metricas.filter(d => d.metrica_id === 'deuda_publica_pib').slice(-5).length === 5 ? (metricas.filter(d => d.metrica_id === 'deuda_publica_pib').slice(-1)[0].valor - metricas.filter(d => d.metrica_id === 'deuda_publica_pib').slice(-5)[0].valor).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="en un any"
        direction="positive-down"
        source="Eurostat / BdE"
        href="/ca/cuentas-publicas"
        sparklineData={metricas.filter(d => d.metrica_id === 'deuda_publica_pib')}
    />
    <KpiCard
        title="Electricitat renovable"
        value={renovables_30[0]?.cuota}
        formattedValue="{formatNumber(renovables_30[0]?.cuota / 0.01, 0)} %"
        period="{renovables_30[0]?.intervalo}"
        change={renovables_30[0]?.cambio?.toFixed(1)}
        changeUnit=" p.p."
        changePeriod="interanual"
        direction="positive-up"
        source="REE"
        href="/ca/energia-clima/mix-electrico"
        sparklineData={renovables_mes.slice(-36)}
    />
    <KpiCard
        title="Reserva d'aigua embassada"
        value={embalses_hoy[0]?.pct_llenado}
        formattedValue="{formatNumber(embalses_hoy[0]?.pct_llenado, 1)} %"
        period="{embalses_hoy[0]?.fecha_txt}"
        change={embalses_hoy[0]?.dif_vs_media_10_anios?.toFixed(1)}
        changeUnit=" p.p."
        changePeriod="vs mitjana 10 anys"
        direction="positive-up"
        source="MITECO"
        href="/ca/energia-clima/embalses"
        sparklineData={embalses}
    />
    <KpiCard
        title="Cotxes nous endollables"
        value={enchufables.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(enchufables.slice(-1)[0]?.valor / 0.01, 1)} %"
        period={enchufables.slice(-1)[0]?.mes_txt}
        change={enchufables.slice(-13).length === 13 ? (100 * (enchufables.slice(-1)[0].valor - enchufables.slice(-13)[0].valor)).toFixed(1) : null}
        changeUnit=" p.p."
        changePeriod="en un any"
        direction="positive-up"
        source="DGT"
        href="/ca/movilidad/coche-electrico"
        sparklineData={enchufables}
    />
    <KpiCard
        title="Esperança de vida"
        value={vida.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(vida.slice(-1)[0]?.valor, 1)} anys"
        period="en néixer · {vida.slice(-1)[0]?.anio}"
        change={vida.slice(-2).length === 2 ? (vida.slice(-1)[0].valor - vida.slice(-2)[0].valor).toFixed(1) : null}
        changeUnit=" anys"
        changePeriod="en un any"
        direction="positive-up"
        source="INE / Eurostat"
        href="/ca/sociedad/salud"
        sparklineData={vida}
    />
    </div>
    <p class="my-3 text-sm text-gray-600 dark:text-gray-400">
    La població destacada aquí prové del Padró de l'INE a 1 de gener. La secció de <a href="/ca/demografia">Demografia</a> també mostra l'Estadística Contínua de Població, una sèrie diferent; per això les xifres poden variar lleugerament.
</p>
</details>

## Espanya en mapes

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
SELECT c.cod, c.nombre, '/ca' || c.ruta AS ruta, x.valor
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
    <ButtonGroupItem valueLabel="Creixement de la població" value="crecimiento" default />
    <ButtonGroupItem valueLabel="Esperança de vida" value="vida" />
    <ButtonGroupItem valueLabel="Delictes" value="crimen" />
    <ButtonGroupItem valueLabel="Empleats públics" value="empleo" />
    <ButtonGroupItem valueLabel="Cotxes endollables" value="enchufables" />
    <ButtonGroupItem valueLabel="Deute" value="deuda" />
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
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional"
    tooltip={[
        {id: 'nombre', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'valor', title: 'Valor', fmt: 'num1'}
    ]}
/>

<p class="text-xs text-gray-500">
{#if inputs.indicador_mapa === 'crecimiento'}Creixement de la població en els últims 10 anys (%), padró de l'INE.{/if}
{#if inputs.indicador_mapa === 'vida'}Esperança de vida en néixer (anys), INE.{/if}
{#if inputs.indicador_mapa === 'crimen'}Infraccions penals conegudes per 1.000 habitants en l'últim any, Ministeri de l'Interior. Les comunitats turístiques surten més altes perquè els visitants no compten en el denominador.{/if}
{#if inputs.indicador_mapa === 'empleo'}Empleats de les tres administracions amb lloc de treball a la comunitat per 1.000 habitants, Registre Central de Personal.{/if}
{#if inputs.indicador_mapa === 'enchufables'}Percentatge d'elèctrics i híbrids endollables entre els turismes nous dels últims 12 mesos, DGT.{/if}
{#if inputs.indicador_mapa === 'deuda'}Deute de la comunitat autònoma en % del seu PIB, Banc d'Espanya. Ceuta i Melilla no tenen deute autonòmic propi.{/if}
Fes clic en una comunitat per obrir-ne la fitxa.
</p>
    </div>
    <Portada bloque="mapas" datos={mapa_ccaa} poblacion={poblacion} vida={vida} indicador={inputs.indicador_mapa} />
</div>

## La meva butxaca

<Portada bloque="bolsillo" datos={poblacion} />

## Històries que expliquen les dades

<div class="sf-historias not-prose">
    <a href="/ca/varios/diputados-caseros"><small>Parlament i Habitatge</small><strong class="font-editorial">Quants diputats són propietaris arrendadors?</strong><span>Encreuament de les 350 declaracions de béns del Congrés amb les estadístiques de l'IRPF: qui declara rendes de lloguer o diversos habitatges per partit.</span></a>
    <a href="/ca/analisis/brecha-vivienda-salarios"><small>Habitatge i Salaris</small><strong class="font-editorial">La bretxa entre habitatge i salaris</strong></a>
    <a href="/ca/movilidad/flotas-e-impuestos"><small>Mobilitat i Fiscalitat</small><strong class="font-editorial">Qui compra els cotxes nous i on tributen?</strong></a>
</div>

[__Totes les anàlisis →__](/ca/analisis)

## Explora per temes

<Portada bloque="temas" />

## Últimes dades disponibles

<Portada bloque="cambios" />

<LastRefreshed prefix="Última publicació del lloc" />

<EstadoDatos compacto />

## Pregunta a SpainFacts

<Chat perezoso />

<Portada bloque="fuentes" />
