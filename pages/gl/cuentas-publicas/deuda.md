---
title: Débeda pública
description: "Débeda pública de España: canto debe cada habitante descontada a inflación, débeda por administración, canto custan os xuros, quen ten a débeda, prima de risco e comparación coa UE."
i18n_origen: 2d95fe13345e
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    const mesesGl = {enero: 'xaneiro', febrero: 'febreiro', marzo: 'marzo', abril: 'abril', mayo: 'maio', junio: 'xuño', julio: 'xullo', agosto: 'agosto', septiembre: 'setembro', octubre: 'outubro', noviembre: 'novembro', diciembre: 'decembro'};
    const mesGl = (t) => (t == null ? t : String(t).replace(/^(\S+) de /, (m, mes) => (mesesGl[mes] ?? mes) + ' de '));
    // Trimestre de SQL: 'T2 de 2026' -> '2.º trimestre de 2026'
    const trimGl = (t) => (t == null ? t : String(t).replace(/^T(\d) de (\d{4})$/, '$1.º trimestre de $2'));
</script>

```sql mensual
SELECT
    fecha,
    CAST(anio AS INTEGER) AS anio,
    CAST(mes AS INTEGER) AS mes,
    sector,
    orden,
    deuda_meur,
    deuda_eur_hab,
    deuda_eur_hab_real,
    CAST(anio_base AS INTEGER) AS anio_base,
    CASE CAST(mes AS INTEGER) WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(anio AS INTEGER) AS mes_texto
FROM mother.deuda_mensual
ORDER BY fecha, orden
```

```sql total_mensual
SELECT * FROM ${mensual} WHERE sector = 'Total AAPP' AND deuda_eur_hab_real IS NOT NULL ORDER BY fecha
```

```sql habitante_serie
SELECT fecha, 'Descontada la inflación' AS serie, deuda_eur_hab_real AS euros FROM ${total_mensual}
UNION ALL
SELECT fecha, 'Sin descontar (euros de cada mes)', deuda_eur_hab FROM ${total_mensual}
ORDER BY fecha, serie
```

```sql habitante
SELECT
    (SELECT mes_texto FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS mes_texto,
    (SELECT anio_base FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS anio_base,
    (SELECT deuda_eur_hab_real FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS hab_real,
    (SELECT deuda_eur_hab FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS hab_nominal,
    (SELECT deuda_meur FROM ${total_mensual} ORDER BY fecha DESC LIMIT 1) AS deuda_meur,
    (SELECT deuda_eur_hab_real FROM ${total_mensual} ORDER BY fecha LIMIT 1) AS hab_real_ini,
    (SELECT mes_texto FROM ${total_mensual} ORDER BY fecha LIMIT 1) AS mes_ini,
    (SELECT deuda_eur_hab_real FROM ${total_mensual} WHERE fecha = DATE '2007-12-01') AS hab_real_2007,
    (SELECT 100 * (a.deuda_eur_hab_real / b.deuda_eur_hab_real - 1)
        FROM ${total_mensual} a, ${total_mensual} b
        WHERE a.fecha = (SELECT max(fecha) FROM ${total_mensual})
          AND b.fecha = (SELECT max(fecha) FROM ${total_mensual}) - INTERVAL 1 YEAR) AS var_real_anual
```

```sql sectores
SELECT
    CAST(anio AS INTEGER) AS anio,
    sector,
    orden,
    deuda_meur,
    deuda_pib_pct,
    deuda_eur_hab_real,
    saldo_pib_pct
FROM mother.deuda_sectores
ORDER BY anio, orden
```

```sql total_anual
SELECT * FROM ${sectores} WHERE sector = 'Total AAPP' ORDER BY anio
```

```sql pib_hitos
SELECT
    (SELECT anio FROM ${total_anual} ORDER BY anio DESC LIMIT 1) AS anio,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY anio DESC LIMIT 1) AS ultimo,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY anio DESC LIMIT 1 OFFSET 1) AS anterior,
    (SELECT anio FROM ${total_anual} ORDER BY deuda_pib_pct LIMIT 1) AS anio_min,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY deuda_pib_pct LIMIT 1) AS minimo,
    (SELECT anio FROM ${total_anual} ORDER BY deuda_pib_pct DESC LIMIT 1) AS anio_max,
    (SELECT deuda_pib_pct FROM ${total_anual} ORDER BY deuda_pib_pct DESC LIMIT 1) AS maximo
```

```sql subsectores
SELECT anio, sector, deuda_pib_pct FROM ${sectores} WHERE sector <> 'Total AAPP' ORDER BY anio, orden
```

```sql ultimo_mes_sectores
SELECT
    sector,
    deuda_meur / 1000 AS deuda_mm,
    deuda_eur_hab_real,
    100 * deuda_meur / (SELECT deuda_meur FROM ${mensual} m2 WHERE m2.fecha = m.fecha AND m2.sector = 'Total AAPP') AS sobre_total_pct
FROM ${mensual} m
WHERE fecha = (SELECT max(fecha) FROM ${mensual})
ORDER BY orden
```

```sql ccaa_hitos
SELECT
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Comunidades autónomas' AND anio = 2007) AS ccaa_2007,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Comunidades autónomas' ORDER BY anio DESC LIMIT 1) AS ccaa_ult,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Seguridad Social' AND anio = 2007) AS ss_2007,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Seguridad Social' ORDER BY anio DESC LIMIT 1) AS ss_ult,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Corporaciones locales' AND anio = 2012) AS cl_2012,
    (SELECT deuda_pib_pct FROM ${sectores} WHERE sector = 'Corporaciones locales' ORDER BY anio DESC LIMIT 1) AS cl_ult
```

```sql dinamica
SELECT
    CAST(anio AS INTEGER) AS anio,
    deuda_pib_pct,
    variacion_pp,
    efecto_saldo_primario_pp,
    efecto_intereses_pp,
    efecto_crecimiento_pp,
    ajuste_stock_flujo_pp,
    crecimiento_nominal_pct,
    tipo_implicito_pct
FROM mother.deuda_dinamica
WHERE cod_pais = 'ES'
ORDER BY anio
```

```sql dinamica_desc
SELECT * FROM ${dinamica} ORDER BY anio DESC
```

```sql dinamica_largo
SELECT anio, 'Déficit primario (o superávit, si resta)' AS componente, efecto_saldo_primario_pp AS puntos FROM ${dinamica}
UNION ALL
SELECT anio, 'Intereses', efecto_intereses_pp FROM ${dinamica}
UNION ALL
SELECT anio, 'Crecimiento del PIB nominal', efecto_crecimiento_pp FROM ${dinamica}
UNION ALL
SELECT anio, 'Otros ajustes (stock-flujo)', ajuste_stock_flujo_pp FROM ${dinamica}
ORDER BY anio, componente
```

```sql tramos
SELECT
    CASE WHEN anio <= 2007 THEN 1 WHEN anio <= 2014 THEN 2 WHEN anio <= 2019 THEN 3 WHEN anio = 2020 THEN 4 ELSE 5 END AS orden,
    min(anio) AS desde,
    max(anio) AS hasta,
    sum(variacion_pp) AS variacion,
    sum(efecto_saldo_primario_pp) AS primario,
    sum(efecto_intereses_pp) AS intereses,
    sum(efecto_crecimiento_pp) AS crecimiento,
    sum(ajuste_stock_flujo_pp) AS ajustes
FROM ${dinamica}
GROUP BY 1
ORDER BY 1
```

```sql intereses_paises
SELECT
    CAST(anio AS INTEGER) AS anio,
    cod_pais,
    pais,
    intereses_pib_pct,
    intereses_eur_hab_real,
    deuda_pib_pct,
    deuda_eur_hab_real,
    dias_gasto_intereses
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, cod_pais
```

```sql intereses_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    intereses_meur,
    intereses_pib_pct,
    intereses_eur_hab_real,
    intereses_gasto_pct,
    dias_gasto_intereses,
    saldo_pib_pct,
    saldo_primario_pib_pct,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.deuda_paises
WHERE cod_pais = 'ES' AND intereses_pib_pct IS NOT NULL
ORDER BY anio
```

```sql intereses_ult
SELECT
    e.*,
    u.intereses_pib_pct AS ue_pib,
    u.dias_gasto_intereses AS ue_dias,
    (SELECT intereses_eur_hab_real FROM ${intereses_es} ORDER BY intereses_eur_hab_real DESC LIMIT 1) AS max_hab,
    (SELECT anio FROM ${intereses_es} ORDER BY intereses_eur_hab_real DESC LIMIT 1) AS anio_max_hab,
    (SELECT intereses_eur_hab_real FROM ${intereses_es} ORDER BY intereses_eur_hab_real LIMIT 1) AS min_hab,
    (SELECT anio FROM ${intereses_es} ORDER BY intereses_eur_hab_real LIMIT 1) AS anio_min_hab,
    (SELECT min(anio) FROM ${intereses_es} WHERE intereses_eur_hab_real IS NOT NULL) AS anio_ini_hab
FROM ${intereses_es} e
LEFT JOIN mother.deuda_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio
ORDER BY e.anio DESC
LIMIT 1
```

```sql partidas
SELECT CAST(anio AS INTEGER) AS anio, pais, 'Intereses de la deuda' AS partida, 1 AS orden, intereses_pib_pct AS pib_pct
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
UNION ALL
SELECT CAST(anio AS INTEGER), pais, 'Educación', 2, educacion_pib_pct FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
UNION ALL
SELECT CAST(anio AS INTEGER), pais, 'Sanidad', 3, sanidad_pib_pct FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
UNION ALL
SELECT CAST(anio AS INTEGER), pais, 'Defensa', 4, defensa_pib_pct FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND educacion_pib_pct IS NOT NULL)
ORDER BY orden, pais
```

```sql frente_educacion
SELECT
    CAST(anio AS INTEGER) AS anio,
    pais,
    intereses_frente_educacion_pct
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND intereses_frente_educacion_pct IS NOT NULL
ORDER BY anio, pais
```

```sql frente_educacion_es
SELECT anio, intereses_frente_educacion_pct
FROM ${frente_educacion}
WHERE pais = 'España'
ORDER BY anio DESC
LIMIT 1
```

```sql dias_paises
SELECT
    pais,
    dias_gasto_intereses,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_media_ue THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM mother.deuda_paises
WHERE anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES' AND dias_gasto_intereses IS NOT NULL)
  AND dias_gasto_intereses IS NOT NULL
  AND (es_ue OR es_media_ue)
ORDER BY dias_gasto_intereses DESC
```

```sql tesoro_mensual
SELECT fecha, 'Tipo medio de toda la deuda viva' AS serie, tipo_medio_viva_pct AS tipo FROM mother.deuda_tesoro_mensual WHERE tipo_medio_viva_pct IS NOT NULL
UNION ALL
SELECT fecha, 'Tipo de lo emitido cada mes', tipo_nuevas_emisiones_pct FROM mother.deuda_tesoro_mensual WHERE tipo_nuevas_emisiones_pct IS NOT NULL
ORDER BY fecha, serie
```

```sql tesoro_anual
SELECT
    CAST(anio AS INTEGER) AS anio,
    tipo_medio_viva_pct,
    tipo_nuevas_emisiones_pct,
    vida_media_anios,
    ultimo_mes,
    es_parcial
FROM mother.deuda_tesoro_anual
ORDER BY anio
```

```sql tesoro_ult
SELECT
    t.*,
    CASE ultimo_mes WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(CAST(anio AS INTEGER) AS VARCHAR) AS mes_texto,
    (SELECT tipo_medio_viva_pct FROM ${tesoro_anual} ORDER BY tipo_medio_viva_pct LIMIT 1) AS tipo_min,
    (SELECT anio FROM ${tesoro_anual} ORDER BY tipo_medio_viva_pct LIMIT 1) AS anio_tipo_min,
    (SELECT tipo_medio_viva_pct FROM ${tesoro_anual} ORDER BY anio LIMIT 1) AS tipo_ini,
    (SELECT anio FROM ${tesoro_anual} ORDER BY anio LIMIT 1) AS anio_ini
FROM ${tesoro_anual} t
ORDER BY anio DESC
LIMIT 1
```

```sql vida_media
SELECT anio, vida_media_anios FROM ${tesoro_anual} WHERE vida_media_anios IS NOT NULL ORDER BY anio
```

```sql tenedores
SELECT
    fecha,
    tenedor,
    orden,
    deuda_meur,
    cuota_pct
FROM mother.deuda_tenedores
WHERE tenedor <> 'Total'
ORDER BY fecha, orden
```

```sql tenedores_ult
SELECT
    'T' || CAST(max(trimestre) AS INTEGER) || ' de ' || CAST(max(anio) AS INTEGER) AS periodo,
    max(CASE WHEN tenedor = 'No residentes' THEN cuota_pct END) AS no_residentes,
    max(CASE WHEN tenedor = 'Banco de España' THEN cuota_pct END) AS banco_espana,
    max(CASE WHEN tenedor = 'Otras instituciones financieras residentes' THEN cuota_pct END) AS financieras,
    max(CASE WHEN tenedor = 'Otros residentes' THEN cuota_pct END) AS otros,
    max(CASE WHEN tenedor = 'Banco de España' THEN deuda_meur END) / 1000 AS banco_espana_mm,
    (SELECT cuota_pct FROM mother.deuda_tenedores WHERE tenedor = 'Banco de España' AND fecha = DATE '2014-10-01') AS banco_espana_2014
FROM mother.deuda_tenedores
WHERE fecha = (SELECT max(fecha) FROM mother.deuda_tenedores)
```

```sql prima
SELECT fecha, pais, diferencial_alemania_pb
FROM mother.deuda_bono_10
WHERE cod_pais IN ('ES', 'IT', 'PT', 'FR') AND fecha >= DATE '1995-01-01' AND diferencial_alemania_pb IS NOT NULL
ORDER BY fecha, pais
```

```sql rendimientos
SELECT fecha, pais, rendimiento_pct
FROM mother.deuda_bono_10
WHERE cod_pais IN ('ES', 'DE', 'IT', 'PT', 'FR') AND fecha >= DATE '1995-01-01'
ORDER BY fecha, pais
```

```sql prima_es
SELECT
    fecha,
    diferencial_alemania_pb,
    rendimiento_pct,
    CASE CAST(mes AS INTEGER) WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(anio AS INTEGER) AS mes_texto
FROM mother.deuda_bono_10
WHERE cod_pais = 'ES' AND diferencial_alemania_pb IS NOT NULL AND fecha >= DATE '1999-01-01'
ORDER BY fecha
```

```sql prima_hitos
SELECT
    (SELECT mes_texto FROM ${prima_es} ORDER BY fecha DESC LIMIT 1) AS mes_texto,
    (SELECT diferencial_alemania_pb FROM ${prima_es} ORDER BY fecha DESC LIMIT 1) AS ultimo,
    (SELECT rendimiento_pct FROM ${prima_es} ORDER BY fecha DESC LIMIT 1) AS rendimiento,
    (SELECT diferencial_alemania_pb FROM ${prima_es} ORDER BY fecha DESC LIMIT 1 OFFSET 12) AS hace_un_anio,
    (SELECT diferencial_alemania_pb FROM ${prima_es} ORDER BY diferencial_alemania_pb DESC LIMIT 1) AS maximo,
    (SELECT mes_texto FROM ${prima_es} ORDER BY diferencial_alemania_pb DESC LIMIT 1) AS mes_maximo,
    (SELECT diferencial_alemania_pb FROM mother.deuda_bono_10 WHERE cod_pais = 'IT' ORDER BY fecha DESC LIMIT 1) AS italia
```

```sql europa_ult
SELECT
    pais,
    cod_pais,
    deuda_pib_pct,
    deuda_eur_hab_real,
    intereses_pib_pct,
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN es_media_ue THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM mother.deuda_paises
WHERE anio = (SELECT max(anio) FROM mother.deuda_paises WHERE cod_pais = 'ES')
  AND (es_ue OR es_media_ue)
ORDER BY deuda_pib_pct DESC
```

```sql europa_hab
SELECT * FROM ${europa_ult} WHERE deuda_eur_hab_real IS NOT NULL ORDER BY deuda_eur_hab_real DESC
```

```sql europa_puesto
SELECT
    max(anio) AS anio,
    (SELECT count(*) + 1 FROM ${europa_ult} o WHERE o.cod_pais <> 'EU27_2020'
        AND o.deuda_pib_pct > (SELECT deuda_pib_pct FROM ${europa_ult} WHERE cod_pais = 'ES')) AS puesto_pib,
    (SELECT count(*) + 1 FROM ${europa_ult} o WHERE o.cod_pais <> 'EU27_2020'
        AND o.deuda_eur_hab_real > (SELECT deuda_eur_hab_real FROM ${europa_ult} WHERE cod_pais = 'ES')) AS puesto_hab,
    (SELECT count(*) FROM ${europa_ult} WHERE cod_pais <> 'EU27_2020') AS paises,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN deuda_pib_pct END) AS ue_pib,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN deuda_eur_hab_real END) AS ue_hab,
    max(CASE WHEN cod_pais = 'ES' THEN deuda_eur_hab_real END) AS es_hab,
    max(CASE WHEN cod_pais = 'DE' THEN deuda_eur_hab_real END) AS de_hab
FROM ${europa_ult}
```

```sql europa_serie
SELECT CAST(anio AS INTEGER) AS anio, pais, deuda_pib_pct, deuda_eur_hab_real
FROM mother.deuda_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

# 💳 Débeda pública

Canto deben as administracións públicas españolas (Estado, comunidades autónomas, concellos e Seguridade Social), canto custa pagar os seus xuros, quen presta ese diñeiro e como se compara España co resto de Europa. É a **débeda segundo o Protocolo de Déficit Excesivo (PDE)**, a que se usa na Unión Europea: valores, préstamos e depósitos ao seu valor nominal, sen contar a débeda que unhas administracións teñen con outras. As cifras en euros dánse **por habitante e descontada a inflación**, en euros de {habitante[0]?.anio_base}.

<Grid cols=4>
    <KpiCard
        title="Débeda por habitante"
        value={habitante[0]?.hab_real}
        formattedValue="{formatNumber(habitante[0]?.hab_real, 0)} €"
        period="{mesGl(habitante[0]?.mes_texto)}, euros de {habitante[0]?.anio_base} · total: {formatNumber(habitante[0]?.deuda_meur / 1e6, 2)} billóns de €"
        change={habitante[0]?.var_real_anual?.toFixed(1)}
        changeUnit="%"
        changePeriod="real vs un ano antes"
        direction="positive-down"
        source="Banco de España"
        sparklineData={total_mensual.map(d => ({...d, y: d.deuda_eur_hab_real}))}
    />
    <KpiCard
        title="Débeda en % do PIB"
        value={pib_hitos[0]?.ultimo}
        formattedValue="{formatNumber(pib_hitos[0]?.ultimo, 1)} %"
        period="{pib_hitos[0]?.anio} · media UE-27: {formatNumber(europa_puesto[0]?.ue_pib, 1)} %"
        change={(pib_hitos[0]?.ultimo - pib_hitos[0]?.anterior)?.toFixed(1)}
        changeUnit=" p.p."
        changePeriod="vs ano anterior"
        direction="positive-down"
        source="Eurostat (PDE)"
        sparklineData={total_anual.map(d => ({...d, y: d.deuda_pib_pct}))}
    />
    <KpiCard
        title="Xuros por habitante"
        value={intereses_ult[0]?.intereses_eur_hab_real}
        formattedValue="{formatNumber(intereses_ult[0]?.intereses_eur_hab_real, 0)} €"
        period="{intereses_ult[0]?.anio}, euros de {intereses_ult[0]?.anio_base} · {formatNumber(intereses_ult[0]?.intereses_pib_pct, 1)} % do PIB · {formatNumber(intereses_ult[0]?.dias_gasto_intereses, 0)} días de gasto público"
        direction="positive-down"
        source="Eurostat (PDE)"
        sparklineData={intereses_es.filter(d => d.intereses_eur_hab_real != null).map(d => ({...d, y: d.intereses_eur_hab_real}))}
    />
    <KpiCard
        title="Prima de risco"
        value={prima_hitos[0]?.ultimo}
        formattedValue="{formatNumber(prima_hitos[0]?.ultimo, 0)} p.b."
        period="{mesGl(prima_hitos[0]?.mes_texto)} · bono a 10 anos: {formatNumber(prima_hitos[0]?.rendimiento, 2)} %"
        change={(prima_hitos[0]?.ultimo - prima_hitos[0]?.hace_un_anio)?.toFixed(0)}
        changeUnit=" p.b."
        changePeriod="vs un ano antes"
        direction="positive-down"
        source="Eurostat"
        sparklineData={prima_es.map(d => ({...d, y: d.diferencial_alemania_pb}))}
    />
</Grid>

## Canto debe cada habitante?

En {mesGl(habitante[0]?.mes_texto)} a débeda das administracións públicas equivalía a {formatNumber(habitante[0]?.hab_real, 0)} € por habitante en euros de {habitante[0]?.anio_base} ({formatNumber(habitante[0]?.hab_nominal, 0)} € de hoxe sen axustar). Ao peche de 2007, antes da crise financeira, eran {formatNumber(habitante[0]?.hab_real_2007, 0)} € e en {mesGl(habitante[0]?.mes_ini)}, {formatNumber(habitante[0]?.hab_real_ini, 0)} €, tamén descontada a inflación. É unha división da débeda total entre a poboación (elaboración propia a partir do Banco de España e do padrón do INE): non é o que debe cada persoa, senón unha forma de poñer a cifra a escala.

<LineChart
    data={habitante_serie}
    x=fecha
    y=euros
    series=serie
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante"
    seriesColors={{'Descontada la inflación': '#b91c1c', 'Sin descontar (euros de cada mes)': '#94a3b8'}}
    title="Débeda pública por habitante, euros de {habitante[0]?.anio_base} fronte a euros de cada mes"
/>

Medida fronte ao tamaño da economía, a débeda pasou dun mínimo do {formatNumber(pib_hitos[0]?.minimo, 1)} % do PIB en {pib_hitos[0]?.anio_min} a un máximo do {formatNumber(pib_hitos[0]?.maximo, 1)} % en {pib_hitos[0]?.anio_max}, e pechou {pib_hitos[0]?.anio} no {formatNumber(pib_hitos[0]?.ultimo, 1)} %. A ratio pode baixar aínda que a débeda en euros siga subindo, se o PIB nominal crece máis axiña.

<LineChart
    data={total_anual}
    x=anio
    y=deuda_pib_pct
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% do PIB"
    colorPalette={['#b91c1c']}
    title="Débeda pública de España en % do PIB (31 de decembro de cada ano)"
/>

## Que administración debe máis?

A maior parte é débeda do Estado, que ademais presta ás comunidades autónomas (Fondo de Liquidez Autonómico e outros mecanismos) e á Seguridade Social. Eses préstamos entre administracións aparecen na débeda de quen os recibe e na de quen os dá, así que se restan para chegar ao total. A débeda das comunidades pasou do {formatNumber(ccaa_hitos[0]?.ccaa_2007, 1)} % do PIB en 2007 ao {formatNumber(ccaa_hitos[0]?.ccaa_ult, 1)} %; a da Seguridade Social, do {formatNumber(ccaa_hitos[0]?.ss_2007, 1)} % ao {formatNumber(ccaa_hitos[0]?.ss_ult, 1)} %, case toda en préstamos do Estado para pagar pensións. A dos concellos baixou do {formatNumber(ccaa_hitos[0]?.cl_2012, 1)} % en 2012 ao {formatNumber(ccaa_hitos[0]?.cl_ult, 1)} %.

<LineChart
    data={subsectores}
    x=anio
    y=deuda_pib_pct
    series=sector
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% do PIB"
    seriesColors={{'Administración central': '#b91c1c', 'Comunidades autónomas': '#1d4ed8', 'Corporaciones locales': '#0f766e', 'Seguridad Social': '#f59e0b'}}
    title="Débeda de cada administración en % do PIB (sen descontar a que deben a outras administracións)"
/>

Situación en {mesGl(habitante[0]?.mes_texto)}, último mes publicado polo Banco de España:

<DataTable data={ultimo_mes_sectores} rows=all>
    <Column id=sector title="Administración" />
    <Column id=deuda_mm title="Débeda (miles de millóns de €)" fmt='#,##0.0' />
    <Column id=deuda_eur_hab_real title="Por habitante (€ de {habitante[0]?.anio_base})" fmt='#,##0' />
    <Column id=sobre_total_pct title="% do total consolidado" fmt='0.0' />
</DataTable>

A débeda de cada comunidade autónoma e de cada concello está en [Territorios](/gl/territorios).

## Por que sobe ou baixa a débeda?

Elaboración propia a partir da notificación do Protocolo de Déficit Excesivo de Eurostat. Cada ano, a variación da débeda en % do PIB repártese en catro pezas: o **déficit primario** (gastar máis do que se ingresa sen contar xuros), os **xuros**, o **crecemento do PIB nominal** (que reduce a ratio porque agranda o denominador) e **outros axustes** (compras de activos, axudas á banca, variación dos depósitos do Tesouro). As barras por riba de cero soben a débeda; as de debaixo, báixana.

<BarChart
    data={dinamica_largo}
    x=anio
    y=puntos
    series=componente
    type=stacked
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="puntos do PIB"
    seriesColors={{'Déficit primario (o superávit, si resta)': '#b91c1c', 'Intereses': '#f59e0b', 'Crecimiento del PIB nominal': '#0f766e', 'Otros ajustes (stock-flujo)': '#94a3b8'}}
    title="De que se compón a variación anual da débeda en % do PIB"
/>

Entre {tramos[1]?.desde} e {tramos[1]?.hasta} a débeda subiu {formatNumber(tramos[1]?.variacion, 0)} puntos do PIB: {formatNumber(tramos[1]?.primario, 0)} polo déficit primario, {formatNumber(tramos[1]?.intereses, 0)} polos xuros, {formatNumber(tramos[1]?.crecimiento, 0)} polo efecto do PIB e {formatNumber(tramos[1]?.ajustes, 0)} por outros axustes, entre eles as axudas á banca de 2012. En {tramos[3]?.desde}, o ano da pandemia, subiu {formatNumber(tramos[3]?.variacion, 0)} puntos: {formatNumber(tramos[3]?.crecimiento, 0)} pola caída do PIB e {formatNumber(tramos[3]?.primario, 0)} polo déficit primario. Entre {tramos[4]?.desde} e {tramos[4]?.hasta} baixou {formatNumber(-tramos[4]?.variacion, 0)} puntos aínda que o déficit primario seguiu sumando ({formatNumber(tramos[4]?.primario, 0)} puntos) e os xuros outros {formatNumber(tramos[4]?.intereses, 0)}: o crecemento do PIB nominal, con inflación alta en 2022 e 2023, restou {formatNumber(-tramos[4]?.crecimiento, 0)} puntos.

<DataTable data={dinamica_desc} rows=10>
    <Column id=anio title="Ano" fmt='0' />
    <Column id=deuda_pib_pct title="Débeda (% PIB)" fmt='0.0' />
    <Column id=variacion_pp title="Variación (p.p.)" fmt='0.0' contentType=colorscale colorScale=negative />
    <Column id=efecto_saldo_primario_pp title="Déficit primario" fmt='0.0' />
    <Column id=efecto_intereses_pp title="Xuros" fmt='0.0' />
    <Column id=efecto_crecimiento_pp title="Crecemento do PIB" fmt='0.0' />
    <Column id=ajuste_stock_flujo_pp title="Outros axustes" fmt='0.0' />
    <Column id=crecimiento_nominal_pct title="PIB nominal (% anual)" fmt='0.0' />
</DataTable>

## Canto custan os xuros?

En {intereses_ult[0]?.anio} as administracións pagaron {formatNumber(intereses_ult[0]?.intereses_meur / 1000, 1)} miles de millóns de euros en xuros: o {formatNumber(intereses_ult[0]?.intereses_pib_pct, 1)} % do PIB (media da UE-27: {formatNumber(intereses_ult[0]?.ue_pib, 1)} %) e {formatNumber(intereses_ult[0]?.intereses_eur_hab_real, 0)} € por habitante en euros de {intereses_ult[0]?.anio_base}. Por habitante e descontada a inflación, desde {intereses_ult[0]?.anio_ini_hab} o máximo foi de {formatNumber(intereses_ult[0]?.max_hab, 0)} € en {intereses_ult[0]?.anio_max_hab} e o mínimo de {formatNumber(intereses_ult[0]?.min_hab, 0)} € en {intereses_ult[0]?.anio_min_hab}.

<LineChart
    data={intereses_paises}
    x=anio
    y=intereses_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% do PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Xuros da débeda pública en % do PIB"
/>

### Días de gasto público que se van en xuros

Elaboración propia: se todo o gasto das administracións dun ano se repartise por igual entre os seus 365 días, os xuros de {intereses_ult[0]?.anio} levarían **{formatNumber(intereses_ult[0]?.dias_gasto_intereses, 0)} días** ({formatNumber(intereses_ult[0]?.intereses_gasto_pct, 1)} % do gasto). Na media da UE-27 son {formatNumber(intereses_ult[0]?.ue_dias, 0)} días.

<BarChart
    data={dias_paises}
    x=pais
    y=dias_gasto_intereses
    series=grupo
    swapXY=true
    sort=false
    yFmt='0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Días do gasto público anual que equivalen aos xuros, {intereses_ult[0]?.anio}"
/>

### Xuros fronte a educación, sanidade e defensa

Coa clasificación do gasto por funcións (COFOG), que Eurostat publica un ano máis tarde. En {frente_educacion_es[0]?.anio}, o que España pagou en xuros equivalía ao {formatNumber(frente_educacion_es[0]?.intereses_frente_educacion_pct, 0)} % de todo o gasto público en educación (elaboración propia).

<BarChart
    data={partidas}
    x=partida
    y=pib_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% do PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8'}}
    title="Gasto público en xuros e noutras partidas, % do PIB, {partidas[0]?.anio}"
/>

<LineChart
    data={frente_educacion}
    x=anio
    y=intereses_frente_educacion_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% do gasto en educación"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Xuros da débeda en % do gasto público en educación"
/>

### O tipo de xuro que paga o Estado

O custo da débeda cambia amodo: cada mes só se renova unha parte. O tipo medio de toda a débeda do Estado en circulación baixou do {formatNumber(tesoro_ult[0]?.tipo_ini, 2)} % en {tesoro_ult[0]?.anio_ini} a un mínimo do {formatNumber(tesoro_ult[0]?.tipo_min, 2)} % en {tesoro_ult[0]?.anio_tipo_min}, e en {mesGl(tesoro_ult[0]?.mes_texto)} estaba no {formatNumber(tesoro_ult[0]?.tipo_medio_viva_pct, 2)} %. O emitido en {tesoro_ult[0]?.anio}{#if tesoro_ult[0]?.es_parcial} (ata {mesGl(tesoro_ult[0]?.mes_texto)}){/if} colocouse a un tipo medio do {formatNumber(tesoro_ult[0]?.tipo_nuevas_emisiones_pct, 2)} %: mentres sexa maior que o tipo medio da débeda viva, o custo medio seguirá subindo. A vida media da débeda do Estado é de {formatNumber(tesoro_ult[0]?.vida_media_anios, 1)} anos.

<LineChart
    data={tesoro_mensual}
    x=fecha
    y=tipo
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'Tipo medio de toda la deuda viva': '#b91c1c', 'Tipo de lo emitido cada mes': '#94a3b8'}}
    title="Débeda do Estado: tipo medio da débeda viva e das novas emisións"
/>

<LineChart
    data={vida_media}
    x=anio
    y=vida_media_anios
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="anos"
    startingAtZero={false}
    colorPalette={['#1d4ed8']}
    title="Vida media da débeda do Estado (anos, fin de ano)"
/>

## Quen ten a débeda?

No {trimGl(tenedores_ult[0]?.periodo)}, o {formatNumber(tenedores_ult[0]?.no_residentes, 0)} % da débeda das administracións estaba en mans de **non residentes** (investidores, bancos e bancos centrais de fóra de España). O **Banco de España** tiña o {formatNumber(tenedores_ult[0]?.banco_espana, 0)} % ({formatNumber(tenedores_ult[0]?.banco_espana_mm, 0)} miles de millóns de euros), fronte ao {formatNumber(tenedores_ult[0]?.banco_espana_2014, 0)} % de finais de 2014, antes de que o Eurosistema empezase a mercar débeda pública en 2015. Bancos, aseguradoras e fondos españois tiñan o {formatNumber(tenedores_ult[0]?.financieras, 0)} % e o resto de residentes (empresas, fogares e outras administracións), o {formatNumber(tenedores_ult[0]?.otros, 0)} %.

<AreaChart
    data={tenedores}
    x=fecha
    y=deuda_meur
    series=tenedor
    type=stacked100
    yAxisTitle="% da débeda"
    seriesColors={{'Banco de España': '#b91c1c', 'Otras instituciones financieras residentes': '#1d4ed8', 'Otros residentes': '#0f766e', 'No residentes': '#94a3b8'}}
    title="Quen ten a débeda das administracións públicas (% do total, fin de trimestre)"
/>

## A prima de risco

A prima de risco é a diferenza entre o que paga o bono español a 10 anos e o alemán, en puntos básicos (100 puntos básicos son 1 punto porcentual). En {mesGl(prima_hitos[0]?.mes_texto)} era de {formatNumber(prima_hitos[0]?.ultimo, 0)} puntos básicos, co bono a 10 anos ao {formatNumber(prima_hitos[0]?.rendimiento, 2)} %. Desde a entrada no euro en 1999, o máximo mensual foi de {formatNumber(prima_hitos[0]?.maximo, 0)} puntos en {mesGl(prima_hitos[0]?.mes_maximo)}. A de Italia estaba en {formatNumber(prima_hitos[0]?.italia, 0)} puntos.

<LineChart
    data={prima}
    x=fecha
    y=diferencial_alemania_pb
    series=pais
    yFmt='0'
    yAxisTitle="puntos básicos sobre Alemaña"
    seriesColors={{'España': '#b91c1c', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Prima de risco: diferenza co bono alemán a 10 anos (media mensual)"
/>

<LineChart
    data={rendimientos}
    x=fecha
    y=rendimiento_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Rendemento do bono a 10 anos"
/>

## España fronte a Europa

En {europa_puesto[0]?.anio}, España era o país número {europa_puesto[0]?.puesto_pib} dos {europa_puesto[0]?.paises} da UE por débeda en % do PIB ({formatNumber(pib_hitos[0]?.ultimo, 1)} % fronte ao {formatNumber(europa_puesto[0]?.ue_pib, 1)} % da media). Por habitante, o número {europa_puesto[0]?.puesto_hab}: {formatNumber(europa_puesto[0]?.es_hab, 0)} €, fronte a {formatNumber(europa_puesto[0]?.ue_hab, 0)} € da media da UE-27 e {formatNumber(europa_puesto[0]?.de_hab, 0)} € de Alemaña. A débeda por habitante depende tanto da débeda como da renda: Alemaña debe menos en proporción ao seu PIB, pero o seu PIB por habitante é maior.

<BarChart
    data={europa_ult}
    x=pais
    y=deuda_pib_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Débeda pública en % do PIB por país, {europa_puesto[0]?.anio}"
/>

<BarChart
    data={europa_hab}
    x=pais
    y=deuda_eur_hab_real
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0" €"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Débeda pública por habitante, {europa_puesto[0]?.anio} (euros)"
/>

<LineChart
    data={europa_serie}
    x=anio
    y=deuda_pib_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% do PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Débeda pública en % do PIB: España e países de referencia"
/>

<LineChart
    data={europa_serie.filter(d => d.deuda_eur_hab_real != null)}
    x=anio
    y=deuda_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, descontada a inflación"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Débeda pública por habitante en euros de {habitante[0]?.anio_base} (deflactada co IPCH de cada país)"
/>

<DataTable data={europa_ult} rows=all>
    <Column id=pais title="País" />
    <Column id=deuda_pib_pct title="Débeda (% PIB)" fmt='0.0' contentType=colorscale colorScale=negative />
    <Column id=deuda_eur_hab_real title="Débeda por habitante (€)" fmt='#,##0' />
    <Column id=intereses_pib_pct title="Xuros (% PIB)" fmt='0.0' />
</DataTable>

Máis sobre o déficit e as contas do conxunto das administracións en [Contas públicas](/gl/cuentas-publicas), sobre o gasto por funcións en [Gastos](/gl/cuentas-publicas/gastos) e sobre a Seguridade Social en [Pensións](/gl/cuentas-publicas/pensiones).

---

**Fontes e notas**

- [Banco de España, Boletín Estatístico, capítulo 11 «Administracións Públicas»](https://www.bde.es/webbe/es/estadisticas/temas/administraciones-publicas.html): débeda PDE mensual do total e de cada subsector (cadro 11.b) e débeda por tedores (cadro 11.13). Reutilización libre citando a fonte.
- [Eurostat, gov_10dd_edpt1](https://ec.europa.eu/eurostat/databrowser/view/gov_10dd_edpt1/default/table): notificación do Protocolo de Déficit Excesivo (débeda, déficit, xuros e PIB por país e subsector). [gov_10a_main](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_main/default/table): gasto total das administracións. [gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table): gasto por funcións (COFOG). [irt_lt_mcby_m](https://ec.europa.eu/eurostat/databrowser/view/irt_lt_mcby_m/default/table): rendemento do bono a 10 anos. Licenza CC BY 4.0.
- [Tesouro Público, estatísticas mensuais da débeda do Estado](https://www.tesoro.es/deuda-publica/estad%C3%ADsticas-mensuales): tipo de xuro medio da débeda en circulación, tipo das novas emisións e vida media (e os seus [históricos desde 2001](https://www.tesoro.es/deuda-publica/historico-de-estadisticas/tipo-inter%C3%A9s-medio)).
- Poboación: padrón do INE para España e poboación de Eurostat para a comparación entre países (por iso a débeda por habitante de España difire un pouco entre seccións). Inflación: IPC do INE para España e IPCH de cada país para a comparación. Na serie mensual, cada mes deflactase coa media anual do IPC do seu ano; no ano en curso, coa dos meses publicados. Os países sen euro convértense ao tipo de cambio de cada ano.
- A débeda de cada administración non está consolidada entre elas: a súa suma supera o total. O tipo medio e a vida media do Tesouro son da débeda do Estado, non de todas as administracións.
- Elaboración propia: débeda e xuros por habitante, días de gasto en xuros, xuros fronte ao gasto en educación, prima de risco e descomposición da variación da débeda. Método en [docs/elaboracion-propia/deuda.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/deuda.md).
