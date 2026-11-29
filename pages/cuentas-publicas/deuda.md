---
title: Deuda pública
description: "Deuda pública de España: cuánto debe cada habitante descontada la inflación, deuda por administración, cuánto cuestan los intereses, quién tiene la deuda, prima de riesgo y comparación con la UE."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# 💳 Deuda pública

Cuánto deben las administraciones públicas españolas (Estado, comunidades autónomas, ayuntamientos y Seguridad Social), cuánto cuesta pagar sus intereses, quién presta ese dinero y cómo se compara España con el resto de Europa. Es la **deuda según el Protocolo de Déficit Excesivo (PDE)**, la que se usa en la Unión Europea: valores, préstamos y depósitos a su valor nominal, sin contar la deuda que unas administraciones tienen de otras. Las cifras en euros se dan **por habitante y descontada la inflación**, en euros de {habitante[0]?.anio_base}.

<Grid cols=4>
    <KpiCard
        title="Deuda por habitante"
        value={habitante[0]?.hab_real}
        formattedValue="{formatNumber(habitante[0]?.hab_real, 0)} €"
        period="{habitante[0]?.mes_texto}, euros de {habitante[0]?.anio_base} · total: {formatNumber(habitante[0]?.deuda_meur / 1e6, 2)} billones de €"
        change={habitante[0]?.var_real_anual?.toFixed(1)}
        changeUnit="%"
        changePeriod="real vs un año antes"
        direction="positive-down"
        source="Banco de España"
        sparklineData={total_mensual.map(d => ({...d, y: d.deuda_eur_hab_real}))}
    />
    <KpiCard
        title="Deuda en % del PIB"
        value={pib_hitos[0]?.ultimo}
        formattedValue="{formatNumber(pib_hitos[0]?.ultimo, 1)} %"
        period="{pib_hitos[0]?.anio} · media UE-27: {formatNumber(europa_puesto[0]?.ue_pib, 1)} %"
        change={(pib_hitos[0]?.ultimo - pib_hitos[0]?.anterior)?.toFixed(1)}
        changeUnit=" p.p."
        changePeriod="vs año anterior"
        direction="positive-down"
        source="Eurostat (PDE)"
        sparklineData={total_anual.map(d => ({...d, y: d.deuda_pib_pct}))}
    />
    <KpiCard
        title="Intereses por habitante"
        value={intereses_ult[0]?.intereses_eur_hab_real}
        formattedValue="{formatNumber(intereses_ult[0]?.intereses_eur_hab_real, 0)} €"
        period="{intereses_ult[0]?.anio}, euros de {intereses_ult[0]?.anio_base} · {formatNumber(intereses_ult[0]?.intereses_pib_pct, 1)} % del PIB · {formatNumber(intereses_ult[0]?.dias_gasto_intereses, 0)} días de gasto público"
        direction="positive-down"
        source="Eurostat (PDE)"
        sparklineData={intereses_es.filter(d => d.intereses_eur_hab_real != null).map(d => ({...d, y: d.intereses_eur_hab_real}))}
    />
    <KpiCard
        title="Prima de riesgo"
        value={prima_hitos[0]?.ultimo}
        formattedValue="{formatNumber(prima_hitos[0]?.ultimo, 0)} p.b."
        period="{prima_hitos[0]?.mes_texto} · bono a 10 años: {formatNumber(prima_hitos[0]?.rendimiento, 2)} %"
        change={(prima_hitos[0]?.ultimo - prima_hitos[0]?.hace_un_anio)?.toFixed(0)}
        changeUnit=" p.b."
        changePeriod="vs un año antes"
        direction="positive-down"
        source="Eurostat"
        sparklineData={prima_es.map(d => ({...d, y: d.diferencial_alemania_pb}))}
    />
</Grid>

## ¿Cuánto debe cada habitante?

En {habitante[0]?.mes_texto} la deuda de las administraciones públicas equivalía a {formatNumber(habitante[0]?.hab_real, 0)} € por habitante en euros de {habitante[0]?.anio_base} ({formatNumber(habitante[0]?.hab_nominal, 0)} € de hoy sin ajustar). Al cierre de 2007, antes de la crisis financiera, eran {formatNumber(habitante[0]?.hab_real_2007, 0)} € y en {habitante[0]?.mes_ini}, {formatNumber(habitante[0]?.hab_real_ini, 0)} €, también descontada la inflación. Es una división de la deuda total entre la población (elaboración propia a partir del Banco de España y del padrón del INE): no es lo que debe cada persona, sino una forma de poner la cifra a escala.

<LineChart
    data={habitante_serie}
    x=fecha
    y=euros
    series=serie
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante"
    seriesColors={{'Descontada la inflación': '#b91c1c', 'Sin descontar (euros de cada mes)': '#94a3b8'}}
    title="Deuda pública por habitante, euros de {habitante[0]?.anio_base} frente a euros de cada mes"
/>

Medida frente al tamaño de la economía, la deuda pasó de un mínimo del {formatNumber(pib_hitos[0]?.minimo, 1)} % del PIB en {pib_hitos[0]?.anio_min} a un máximo del {formatNumber(pib_hitos[0]?.maximo, 1)} % en {pib_hitos[0]?.anio_max}, y cerró {pib_hitos[0]?.anio} en el {formatNumber(pib_hitos[0]?.ultimo, 1)} %. La ratio puede bajar aunque la deuda en euros siga subiendo, si el PIB nominal crece más deprisa.

<LineChart
    data={total_anual}
    x=anio
    y=deuda_pib_pct
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    colorPalette={['#b91c1c']}
    title="Deuda pública de España en % del PIB (31 de diciembre de cada año)"
/>

## ¿Qué administración debe más?

La mayor parte es deuda del Estado, que además presta a las comunidades autónomas (Fondo de Liquidez Autonómica y otros mecanismos) y a la Seguridad Social. Esos préstamos entre administraciones aparecen en la deuda de quien los recibe y en la de quien los da, así que se restan para llegar al total. La deuda de las comunidades pasó del {formatNumber(ccaa_hitos[0]?.ccaa_2007, 1)} % del PIB en 2007 al {formatNumber(ccaa_hitos[0]?.ccaa_ult, 1)} %; la de la Seguridad Social, del {formatNumber(ccaa_hitos[0]?.ss_2007, 1)} % al {formatNumber(ccaa_hitos[0]?.ss_ult, 1)} %, casi toda en préstamos del Estado para pagar pensiones. La de los ayuntamientos bajó del {formatNumber(ccaa_hitos[0]?.cl_2012, 1)} % en 2012 al {formatNumber(ccaa_hitos[0]?.cl_ult, 1)} %.

<LineChart
    data={subsectores}
    x=anio
    y=deuda_pib_pct
    series=sector
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'Administración central': '#b91c1c', 'Comunidades autónomas': '#1d4ed8', 'Corporaciones locales': '#0f766e', 'Seguridad Social': '#f59e0b'}}
    title="Deuda de cada administración en % del PIB (sin descontar la que deben a otras administraciones)"
/>

Situación en {habitante[0]?.mes_texto}, último mes publicado por el Banco de España:

<DataTable data={ultimo_mes_sectores} rows=all>
    <Column id=sector title="Administración" />
    <Column id=deuda_mm title="Deuda (miles de millones de €)" fmt='#,##0.0' />
    <Column id=deuda_eur_hab_real title="Por habitante (€ de {habitante[0]?.anio_base})" fmt='#,##0' />
    <Column id=sobre_total_pct title="% del total consolidado" fmt='0.0' />
</DataTable>

La deuda de cada comunidad autónoma y de cada ayuntamiento está en [Territorios](/territorios).

## ¿Por qué sube o baja la deuda?

Elaboración propia a partir de la notificación del Protocolo de Déficit Excesivo de Eurostat. Cada año, la variación de la deuda en % del PIB se reparte en cuatro piezas: el **déficit primario** (gastar más de lo que se ingresa sin contar intereses), los **intereses**, el **crecimiento del PIB nominal** (que reduce la ratio porque agranda el denominador) y **otros ajustes** (compras de activos, ayudas a la banca, variación de los depósitos del Tesoro). Las barras por encima de cero suben la deuda; las de debajo, la bajan.

<BarChart
    data={dinamica_largo}
    x=anio
    y=puntos
    series=componente
    type=stacked
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="puntos del PIB"
    seriesColors={{'Déficit primario (o superávit, si resta)': '#b91c1c', 'Intereses': '#f59e0b', 'Crecimiento del PIB nominal': '#0f766e', 'Otros ajustes (stock-flujo)': '#94a3b8'}}
    title="De qué se compone la variación anual de la deuda en % del PIB"
/>

Entre {tramos[1]?.desde} y {tramos[1]?.hasta} la deuda subió {formatNumber(tramos[1]?.variacion, 0)} puntos del PIB: {formatNumber(tramos[1]?.primario, 0)} por el déficit primario, {formatNumber(tramos[1]?.intereses, 0)} por los intereses, {formatNumber(tramos[1]?.crecimiento, 0)} por el efecto del PIB y {formatNumber(tramos[1]?.ajustes, 0)} por otros ajustes, entre ellos las ayudas a la banca de 2012. En {tramos[3]?.desde}, el año de la pandemia, subió {formatNumber(tramos[3]?.variacion, 0)} puntos: {formatNumber(tramos[3]?.crecimiento, 0)} por la caída del PIB y {formatNumber(tramos[3]?.primario, 0)} por el déficit primario. Entre {tramos[4]?.desde} y {tramos[4]?.hasta} bajó {formatNumber(-tramos[4]?.variacion, 0)} puntos aunque el déficit primario siguió sumando ({formatNumber(tramos[4]?.primario, 0)} puntos) y los intereses otros {formatNumber(tramos[4]?.intereses, 0)}: el crecimiento del PIB nominal, con alta inflación en 2022 y 2023, restó {formatNumber(-tramos[4]?.crecimiento, 0)} puntos.

<DataTable data={dinamica_desc} rows=10>
    <Column id=anio title="Año" fmt='0' />
    <Column id=deuda_pib_pct title="Deuda (% PIB)" fmt='0.0' />
    <Column id=variacion_pp title="Variación (p.p.)" fmt='0.0' contentType=colorscale colorScale=negative />
    <Column id=efecto_saldo_primario_pp title="Déficit primario" fmt='0.0' />
    <Column id=efecto_intereses_pp title="Intereses" fmt='0.0' />
    <Column id=efecto_crecimiento_pp title="Crecimiento del PIB" fmt='0.0' />
    <Column id=ajuste_stock_flujo_pp title="Otros ajustes" fmt='0.0' />
    <Column id=crecimiento_nominal_pct title="PIB nominal (% anual)" fmt='0.0' />
</DataTable>

## ¿Cuánto cuestan los intereses?

En {intereses_ult[0]?.anio} las administraciones pagaron {formatNumber(intereses_ult[0]?.intereses_meur / 1000, 1)} miles de millones de euros en intereses: el {formatNumber(intereses_ult[0]?.intereses_pib_pct, 1)} % del PIB (media de la UE-27: {formatNumber(intereses_ult[0]?.ue_pib, 1)} %) y {formatNumber(intereses_ult[0]?.intereses_eur_hab_real, 0)} € por habitante en euros de {intereses_ult[0]?.anio_base}. Por habitante y descontada la inflación, desde {intereses_ult[0]?.anio_ini_hab} el máximo fue de {formatNumber(intereses_ult[0]?.max_hab, 0)} € en {intereses_ult[0]?.anio_max_hab} y el mínimo de {formatNumber(intereses_ult[0]?.min_hab, 0)} € en {intereses_ult[0]?.anio_min_hab}.

<LineChart
    data={intereses_paises}
    x=anio
    y=intereses_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Intereses de la deuda pública en % del PIB"
/>

### Días de gasto público que se van en intereses

Elaboración propia: si todo el gasto de las administraciones de un año se repartiera por igual entre sus 365 días, los intereses de {intereses_ult[0]?.anio} se habrían llevado **{formatNumber(intereses_ult[0]?.dias_gasto_intereses, 0)} días** ({formatNumber(intereses_ult[0]?.intereses_gasto_pct, 1)} % del gasto). En la media de la UE-27 son {formatNumber(intereses_ult[0]?.ue_dias, 0)} días.

<BarChart
    data={dias_paises}
    x=pais
    y=dias_gasto_intereses
    series=grupo
    swapXY=true
    sort=false
    yFmt='0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Días del gasto público anual que equivalen a los intereses, {intereses_ult[0]?.anio}"
/>

### Intereses frente a educación, sanidad y defensa

Con la clasificación del gasto por funciones (COFOG), que Eurostat publica un año más tarde. En {frente_educacion_es[0]?.anio}, lo que España pagó en intereses equivalía al {formatNumber(frente_educacion_es[0]?.intereses_frente_educacion_pct, 0)} % de todo el gasto público en educación (elaboración propia).

<BarChart
    data={partidas}
    x=partida
    y=pib_pct
    series=pais
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8'}}
    title="Gasto público en intereses y en otras partidas, % del PIB, {partidas[0]?.anio}"
/>

<LineChart
    data={frente_educacion}
    x=anio
    y=intereses_frente_educacion_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% del gasto en educación"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Intereses de la deuda en % del gasto público en educación"
/>

### El tipo de interés que paga el Estado

El coste de la deuda cambia despacio: cada mes solo se renueva una parte. El tipo medio de toda la deuda del Estado en circulación bajó del {formatNumber(tesoro_ult[0]?.tipo_ini, 2)} % en {tesoro_ult[0]?.anio_ini} a un mínimo del {formatNumber(tesoro_ult[0]?.tipo_min, 2)} % en {tesoro_ult[0]?.anio_tipo_min}, y en {tesoro_ult[0]?.mes_texto} estaba en el {formatNumber(tesoro_ult[0]?.tipo_medio_viva_pct, 2)} %. Lo emitido en {tesoro_ult[0]?.anio}{#if tesoro_ult[0]?.es_parcial} (hasta {tesoro_ult[0]?.mes_texto}){/if} se colocó a un tipo medio del {formatNumber(tesoro_ult[0]?.tipo_nuevas_emisiones_pct, 2)} %: mientras sea mayor que el tipo medio de la deuda viva, el coste medio seguirá subiendo. La vida media de la deuda del Estado es de {formatNumber(tesoro_ult[0]?.vida_media_anios, 1)} años.

<LineChart
    data={tesoro_mensual}
    x=fecha
    y=tipo
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'Tipo medio de toda la deuda viva': '#b91c1c', 'Tipo de lo emitido cada mes': '#94a3b8'}}
    title="Deuda del Estado: tipo medio de la deuda viva y de las nuevas emisiones"
/>

<LineChart
    data={vida_media}
    x=anio
    y=vida_media_anios
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="años"
    startingAtZero={false}
    colorPalette={['#1d4ed8']}
    title="Vida media de la deuda del Estado (años, fin de año)"
/>

## ¿Quién tiene la deuda?

En el {tenedores_ult[0]?.periodo}, el {formatNumber(tenedores_ult[0]?.no_residentes, 0)} % de la deuda de las administraciones estaba en manos de **no residentes** (inversores, bancos y bancos centrales de fuera de España). El **Banco de España** tenía el {formatNumber(tenedores_ult[0]?.banco_espana, 0)} % ({formatNumber(tenedores_ult[0]?.banco_espana_mm, 0)} miles de millones de euros), frente al {formatNumber(tenedores_ult[0]?.banco_espana_2014, 0)} % de finales de 2014, antes de que el Eurosistema empezara a comprar deuda pública en 2015. Bancos, aseguradoras y fondos españoles tenían el {formatNumber(tenedores_ult[0]?.financieras, 0)} % y el resto de residentes (empresas, hogares y otras administraciones), el {formatNumber(tenedores_ult[0]?.otros, 0)} %.

<AreaChart
    data={tenedores}
    x=fecha
    y=deuda_meur
    series=tenedor
    type=stacked100
    yAxisTitle="% de la deuda"
    seriesColors={{'Banco de España': '#b91c1c', 'Otras instituciones financieras residentes': '#1d4ed8', 'Otros residentes': '#0f766e', 'No residentes': '#94a3b8'}}
    title="Quién tiene la deuda de las administraciones públicas (% del total, fin de trimestre)"
/>

## La prima de riesgo

La prima de riesgo es la diferencia entre lo que paga el bono español a 10 años y el alemán, en puntos básicos (100 puntos básicos son 1 punto porcentual). En {prima_hitos[0]?.mes_texto} era de {formatNumber(prima_hitos[0]?.ultimo, 0)} puntos básicos, con el bono a 10 años al {formatNumber(prima_hitos[0]?.rendimiento, 2)} %. Desde la entrada en el euro en 1999, el máximo mensual fue de {formatNumber(prima_hitos[0]?.maximo, 0)} puntos en {prima_hitos[0]?.mes_maximo}. La de Italia estaba en {formatNumber(prima_hitos[0]?.italia, 0)} puntos.

<LineChart
    data={prima}
    x=fecha
    y=diferencial_alemania_pb
    series=pais
    yFmt='0'
    yAxisTitle="puntos básicos sobre Alemania"
    seriesColors={{'España': '#b91c1c', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Prima de riesgo: diferencia con el bono alemán a 10 años (media mensual)"
/>

<LineChart
    data={rendimientos}
    x=fecha
    y=rendimiento_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Rendimiento del bono a 10 años"
/>

## España frente a Europa

En {europa_puesto[0]?.anio}, España era el país número {europa_puesto[0]?.puesto_pib} de los {europa_puesto[0]?.paises} de la UE por deuda en % del PIB ({formatNumber(pib_hitos[0]?.ultimo, 1)} % frente al {formatNumber(europa_puesto[0]?.ue_pib, 1)} % de la media). Por habitante, el número {europa_puesto[0]?.puesto_hab}: {formatNumber(europa_puesto[0]?.es_hab, 0)} €, frente a {formatNumber(europa_puesto[0]?.ue_hab, 0)} € de la media de la UE-27 y {formatNumber(europa_puesto[0]?.de_hab, 0)} € de Alemania. La deuda por habitante depende tanto de la deuda como de la renta: Alemania debe menos en proporción a su PIB, pero su PIB por habitante es mayor.

<BarChart
    data={europa_ult}
    x=pais
    y=deuda_pib_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Deuda pública en % del PIB por país, {europa_puesto[0]?.anio}"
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
    title="Deuda pública por habitante, {europa_puesto[0]?.anio} (euros)"
/>

<LineChart
    data={europa_serie}
    x=anio
    y=deuda_pib_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Deuda pública en % del PIB: España y países de referencia"
/>

<LineChart
    data={europa_serie.filter(d => d.deuda_eur_hab_real != null)}
    x=anio
    y=deuda_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ por habitante, descontada la inflación"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Deuda pública por habitante en euros de {habitante[0]?.anio_base} (deflactada con el IPCA de cada país)"
/>

<DataTable data={europa_ult} rows=all>
    <Column id=pais title="País" />
    <Column id=deuda_pib_pct title="Deuda (% PIB)" fmt='0.0' contentType=colorscale colorScale=negative />
    <Column id=deuda_eur_hab_real title="Deuda por habitante (€)" fmt='#,##0' />
    <Column id=intereses_pib_pct title="Intereses (% PIB)" fmt='0.0' />
</DataTable>

Más sobre el déficit y las cuentas del conjunto de las administraciones en [Cuentas públicas](/cuentas-publicas), sobre el gasto por funciones en [Gastos](/cuentas-publicas/gastos) y sobre la Seguridad Social en [Pensiones](/cuentas-publicas/pensiones).

---

**Fuentes y notas**

- [Banco de España, Boletín Estadístico, capítulo 11 «Administraciones Públicas»](https://www.bde.es/webbe/es/estadisticas/temas/administraciones-publicas.html): deuda PDE mensual del total y de cada subsector (cuadro 11.b) y deuda por tenedores (cuadro 11.13). Reutilización libre citando la fuente.
- [Eurostat, gov_10dd_edpt1](https://ec.europa.eu/eurostat/databrowser/view/gov_10dd_edpt1/default/table): notificación del Procedimiento de Déficit Excesivo (deuda, déficit, intereses y PIB por país y subsector). [gov_10a_main](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_main/default/table): gasto total de las administraciones. [gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table): gasto por funciones (COFOG). [irt_lt_mcby_m](https://ec.europa.eu/eurostat/databrowser/view/irt_lt_mcby_m/default/table): rendimiento del bono a 10 años. Licencia CC BY 4.0.
- [Tesoro Público, estadísticas mensuales de la deuda del Estado](https://www.tesoro.es/deuda-publica/estad%C3%ADsticas-mensuales): tipo de interés medio de la deuda en circulación, tipo de las nuevas emisiones y vida media (y sus [históricos desde 2001](https://www.tesoro.es/deuda-publica/historico-de-estadisticas/tipo-inter%C3%A9s-medio)).
- Población: padrón del INE para España y población de Eurostat para la comparación entre países (por eso la deuda por habitante de España difiere un poco entre secciones). Inflación: IPC del INE para España e IPCA de cada país para la comparación. En la serie mensual, cada mes se deflacta con la media anual del IPC de su año; en el año en curso, con la de los meses publicados. Los países sin euro se convierten al tipo de cambio de cada año.
- La deuda de cada administración no está consolidada entre ellas: su suma supera al total. El tipo medio y la vida media del Tesoro son de la deuda del Estado, no de todas las administraciones.
- Elaboración propia: deuda e intereses por habitante, días de gasto en intereses, intereses frente al gasto en educación, prima de riesgo y descomposición de la variación de la deuda. Método en [docs/elaboracion-propia/deuda.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/deuda.md).
