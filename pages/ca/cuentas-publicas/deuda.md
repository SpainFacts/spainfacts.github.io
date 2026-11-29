---
title: Deute públic
description: "Deute públic d'Espanya: quant deu cada habitant descomptada la inflació, deute per administració, quant costen els interessos, qui té el deute, prima de risc i comparació amb la UE."
i18n_origen: 2d95fe13345e
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    // Els mesos arriben de SQL en castellà ('enero de 2025')
    const MESOS = {enero: 'gener', febrero: 'febrer', marzo: 'març', abril: 'abril', mayo: 'maig', junio: 'juny', julio: 'juliol', agosto: 'agost', septiembre: 'setembre', octubre: 'octubre', noviembre: 'novembre', diciembre: 'desembre'};
    const mesCa = (s) => s == null ? s : String(s).replace(/^[a-z]+/, (m) => MESOS[m] ?? m);
    // Trimestre de SQL: 'T2 de 2026' -> '2n trimestre del 2026'
    const ORD = {1: '1r', 2: '2n', 3: '3r', 4: '4t'};
    const trimCa = (t) => (t == null ? t : String(t).replace(/^T(\d) de (\d{4})$/, (m, q, a) => `${ORD[q]} trimestre del ${a}`));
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

# 💳 Deute públic

Quant deuen les administracions públiques espanyoles (Estat, comunitats autònomes, ajuntaments i Seguretat Social), quant costa pagar-ne els interessos, qui presta aquests diners i com es compara Espanya amb la resta d'Europa. És el **deute segons el Protocol de Dèficit Excessiu (PDE)**, el que es fa servir a la Unió Europea: valors, préstecs i dipòsits al valor nominal, sense comptar el deute que unes administracions tenen amb altres. Les xifres en euros es donen **per habitant i descomptada la inflació**, en euros del {habitante[0]?.anio_base}.

<Grid cols=4>
    <KpiCard
        title="Deute per habitant"
        value={habitante[0]?.hab_real}
        formattedValue="{formatNumber(habitante[0]?.hab_real, 0)} €"
        period="{mesCa(habitante[0]?.mes_texto)}, euros del {habitante[0]?.anio_base} · total: {formatNumber(habitante[0]?.deuda_meur / 1e6, 2)} bilions d'€"
        change={habitante[0]?.var_real_anual?.toFixed(1)}
        changeUnit="%"
        changePeriod="real vs un any abans"
        direction="positive-down"
        source="Banc d'Espanya"
        sparklineData={total_mensual.map(d => ({...d, y: d.deuda_eur_hab_real}))}
    />
    <KpiCard
        title="Deute en % del PIB"
        value={pib_hitos[0]?.ultimo}
        formattedValue="{formatNumber(pib_hitos[0]?.ultimo, 1)} %"
        period="{pib_hitos[0]?.anio} · mitjana UE-27: {formatNumber(europa_puesto[0]?.ue_pib, 1)} %"
        change={(pib_hitos[0]?.ultimo - pib_hitos[0]?.anterior)?.toFixed(1)}
        changeUnit=" p.p."
        changePeriod="vs any anterior"
        direction="positive-down"
        source="Eurostat (PDE)"
        sparklineData={total_anual.map(d => ({...d, y: d.deuda_pib_pct}))}
    />
    <KpiCard
        title="Interessos per habitant"
        value={intereses_ult[0]?.intereses_eur_hab_real}
        formattedValue="{formatNumber(intereses_ult[0]?.intereses_eur_hab_real, 0)} €"
        period="{intereses_ult[0]?.anio}, euros del {intereses_ult[0]?.anio_base} · {formatNumber(intereses_ult[0]?.intereses_pib_pct, 1)} % del PIB · {formatNumber(intereses_ult[0]?.dias_gasto_intereses, 0)} dies de despesa pública"
        direction="positive-down"
        source="Eurostat (PDE)"
        sparklineData={intereses_es.filter(d => d.intereses_eur_hab_real != null).map(d => ({...d, y: d.intereses_eur_hab_real}))}
    />
    <KpiCard
        title="Prima de risc"
        value={prima_hitos[0]?.ultimo}
        formattedValue="{formatNumber(prima_hitos[0]?.ultimo, 0)} p.b."
        period="{mesCa(prima_hitos[0]?.mes_texto)} · bo a 10 anys: {formatNumber(prima_hitos[0]?.rendimiento, 2)} %"
        change={(prima_hitos[0]?.ultimo - prima_hitos[0]?.hace_un_anio)?.toFixed(0)}
        changeUnit=" p.b."
        changePeriod="vs un any abans"
        direction="positive-down"
        source="Eurostat"
        sparklineData={prima_es.map(d => ({...d, y: d.diferencial_alemania_pb}))}
    />
</Grid>

## Quant deu cada habitant?

A {mesCa(habitante[0]?.mes_texto)} el deute de les administracions públiques equivalia a {formatNumber(habitante[0]?.hab_real, 0)} € per habitant en euros del {habitante[0]?.anio_base} ({formatNumber(habitante[0]?.hab_nominal, 0)} € d'avui sense ajustar). Al tancament del 2007, abans de la crisi financera, eren {formatNumber(habitante[0]?.hab_real_2007, 0)} € i a {mesCa(habitante[0]?.mes_ini)}, {formatNumber(habitante[0]?.hab_real_ini, 0)} €, també descomptada la inflació. És una divisió del deute total entre la població (elaboració pròpia a partir del Banc d'Espanya i del padró de l'INE): no és el que deu cada persona, sinó una manera de posar la xifra a escala.

<LineChart
    data={habitante_serie}
    x=fecha
    y=euros
    series=serie
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant"
    seriesColors={{'Descontada la inflación': '#b91c1c', 'Sin descontar (euros de cada mes)': '#94a3b8'}}
    title="Deute públic per habitant, euros del {habitante[0]?.anio_base} davant euros de cada mes"
/>

Mesurat davant la mida de l'economia, el deute va passar d'un mínim del {formatNumber(pib_hitos[0]?.minimo, 1)} % del PIB el {pib_hitos[0]?.anio_min} a un màxim del {formatNumber(pib_hitos[0]?.maximo, 1)} % el {pib_hitos[0]?.anio_max}, i va tancar el {pib_hitos[0]?.anio} en el {formatNumber(pib_hitos[0]?.ultimo, 1)} %. La ràtio pot baixar encara que el deute en euros continuï pujant, si el PIB nominal creix més de pressa.

<LineChart
    data={total_anual}
    x=anio
    y=deuda_pib_pct
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    colorPalette={['#b91c1c']}
    title="Deute públic d'Espanya en % del PIB (31 de desembre de cada any)"
/>

## Quina administració deu més?

La major part és deute de l'Estat, que a més presta a les comunitats autònomes (Fons de Liquiditat Autonòmic i altres mecanismes) i a la Seguretat Social. Aquests préstecs entre administracions apareixen en el deute de qui els rep i en el de qui els dona, de manera que es resten per arribar al total. El deute de les comunitats va passar del {formatNumber(ccaa_hitos[0]?.ccaa_2007, 1)} % del PIB el 2007 al {formatNumber(ccaa_hitos[0]?.ccaa_ult, 1)} %; el de la Seguretat Social, del {formatNumber(ccaa_hitos[0]?.ss_2007, 1)} % al {formatNumber(ccaa_hitos[0]?.ss_ult, 1)} %, gairebé tot en préstecs de l'Estat per pagar pensions. El dels ajuntaments va baixar del {formatNumber(ccaa_hitos[0]?.cl_2012, 1)} % el 2012 al {formatNumber(ccaa_hitos[0]?.cl_ult, 1)} %.

<LineChart
    data={subsectores}
    x=anio
    y=deuda_pib_pct
    series=sector
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'Administración central': '#b91c1c', 'Comunidades autónomas': '#1d4ed8', 'Corporaciones locales': '#0f766e', 'Seguridad Social': '#f59e0b'}}
    title="Deute de cada administració en % del PIB (sense descomptar el que deuen a altres administracions)"
/>

Situació a {mesCa(habitante[0]?.mes_texto)}, últim mes publicat pel Banc d'Espanya:

<DataTable data={ultimo_mes_sectores} rows=all>
    <Column id=sector title="Administració" />
    <Column id=deuda_mm title="Deute (milers de milions d'€)" fmt='#,##0.0' />
    <Column id=deuda_eur_hab_real title="Per habitant (€ del {habitante[0]?.anio_base})" fmt='#,##0' />
    <Column id=sobre_total_pct title="% del total consolidat" fmt='0.0' />
</DataTable>

El deute de cada comunitat autònoma i de cada ajuntament és a [Territoris](/ca/territorios).

## Per què puja o baixa el deute?

Elaboració pròpia a partir de la notificació del Protocol de Dèficit Excessiu d'Eurostat. Cada any, la variació del deute en % del PIB es reparteix en quatre peces: el **dèficit primari** (gastar més del que s'ingressa sense comptar interessos), els **interessos**, el **creixement del PIB nominal** (que redueix la ràtio perquè fa més gran el denominador) i **altres ajustos** (compres d'actius, ajudes a la banca, variació dels dipòsits del Tresor). Les barres per sobre de zero fan pujar el deute; les de sota, el fan baixar.

<BarChart
    data={dinamica_largo}
    x=anio
    y=puntos
    series=componente
    type=stacked
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="punts del PIB"
    seriesColors={{'Déficit primario (o superávit, si resta)': '#b91c1c', 'Intereses': '#f59e0b', 'Crecimiento del PIB nominal': '#0f766e', 'Otros ajustes (stock-flujo)': '#94a3b8'}}
    title="De què es compon la variació anual del deute en % del PIB"
/>

Entre el {tramos[1]?.desde} i el {tramos[1]?.hasta} el deute va pujar {formatNumber(tramos[1]?.variacion, 0)} punts del PIB: {formatNumber(tramos[1]?.primario, 0)} pel dèficit primari, {formatNumber(tramos[1]?.intereses, 0)} pels interessos, {formatNumber(tramos[1]?.crecimiento, 0)} per l'efecte del PIB i {formatNumber(tramos[1]?.ajustes, 0)} per altres ajustos, entre els quals les ajudes a la banca del 2012. El {tramos[3]?.desde}, l'any de la pandèmia, va pujar {formatNumber(tramos[3]?.variacion, 0)} punts: {formatNumber(tramos[3]?.crecimiento, 0)} per la caiguda del PIB i {formatNumber(tramos[3]?.primario, 0)} pel dèficit primari. Entre el {tramos[4]?.desde} i el {tramos[4]?.hasta} va baixar {formatNumber(-tramos[4]?.variacion, 0)} punts tot i que el dèficit primari va continuar sumant ({formatNumber(tramos[4]?.primario, 0)} punts) i els interessos uns altres {formatNumber(tramos[4]?.intereses, 0)}: el creixement del PIB nominal, amb inflació alta el 2022 i el 2023, en va restar {formatNumber(-tramos[4]?.crecimiento, 0)} punts.

<DataTable data={dinamica_desc} rows=10>
    <Column id=anio title="Any" fmt='0' />
    <Column id=deuda_pib_pct title="Deute (% PIB)" fmt='0.0' />
    <Column id=variacion_pp title="Variació (p.p.)" fmt='0.0' contentType=colorscale colorScale=negative />
    <Column id=efecto_saldo_primario_pp title="Dèficit primari" fmt='0.0' />
    <Column id=efecto_intereses_pp title="Interessos" fmt='0.0' />
    <Column id=efecto_crecimiento_pp title="Creixement del PIB" fmt='0.0' />
    <Column id=ajuste_stock_flujo_pp title="Altres ajustos" fmt='0.0' />
    <Column id=crecimiento_nominal_pct title="PIB nominal (% anual)" fmt='0.0' />
</DataTable>

## Quant costen els interessos?

El {intereses_ult[0]?.anio} les administracions van pagar {formatNumber(intereses_ult[0]?.intereses_meur / 1000, 1)} milers de milions d'euros en interessos: el {formatNumber(intereses_ult[0]?.intereses_pib_pct, 1)} % del PIB (mitjana de la UE-27: {formatNumber(intereses_ult[0]?.ue_pib, 1)} %) i {formatNumber(intereses_ult[0]?.intereses_eur_hab_real, 0)} € per habitant en euros del {intereses_ult[0]?.anio_base}. Per habitant i descomptada la inflació, des del {intereses_ult[0]?.anio_ini_hab} el màxim va ser de {formatNumber(intereses_ult[0]?.max_hab, 0)} € el {intereses_ult[0]?.anio_max_hab} i el mínim de {formatNumber(intereses_ult[0]?.min_hab, 0)} € el {intereses_ult[0]?.anio_min_hab}.

<LineChart
    data={intereses_paises}
    x=anio
    y=intereses_pib_pct
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="% del PIB"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Interessos del deute públic en % del PIB"
/>

### Dies de despesa pública que se'n van en interessos

Elaboració pròpia: si tota la despesa de les administracions d'un any es repartís per igual entre els seus 365 dies, els interessos del {intereses_ult[0]?.anio} s'haurien endut **{formatNumber(intereses_ult[0]?.dias_gasto_intereses, 0)} dies** ({formatNumber(intereses_ult[0]?.intereses_gasto_pct, 1)} % de la despesa). En la mitjana de la UE-27 són {formatNumber(intereses_ult[0]?.ue_dias, 0)} dies.

<BarChart
    data={dias_paises}
    x=pais
    y=dias_gasto_intereses
    series=grupo
    swapXY=true
    sort=false
    yFmt='0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Dies de la despesa pública anual que equivalen als interessos, {intereses_ult[0]?.anio}"
/>

### Interessos davant educació, sanitat i defensa

Amb la classificació de la despesa per funcions (COFOG), que Eurostat publica un any més tard. El {frente_educacion_es[0]?.anio}, el que Espanya va pagar en interessos equivalia al {formatNumber(frente_educacion_es[0]?.intereses_frente_educacion_pct, 0)} % de tota la despesa pública en educació (elaboració pròpia).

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
    title="Despesa pública en interessos i en altres partides, % del PIB, {partidas[0]?.anio}"
/>

<LineChart
    data={frente_educacion}
    x=anio
    y=intereses_frente_educacion_pct
    series=pais
    xFmt='0'
    yFmt='0"%"'
    yAxisTitle="% de la despesa en educació"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Interessos del deute en % de la despesa pública en educació"
/>

### El tipus d'interès que paga l'Estat

El cost del deute canvia a poc a poc: cada mes només se'n renova una part. El tipus mitjà de tot el deute de l'Estat en circulació va baixar del {formatNumber(tesoro_ult[0]?.tipo_ini, 2)} % el {tesoro_ult[0]?.anio_ini} a un mínim del {formatNumber(tesoro_ult[0]?.tipo_min, 2)} % el {tesoro_ult[0]?.anio_tipo_min}, i a {mesCa(tesoro_ult[0]?.mes_texto)} era del {formatNumber(tesoro_ult[0]?.tipo_medio_viva_pct, 2)} %. El que es va emetre el {tesoro_ult[0]?.anio}{#if tesoro_ult[0]?.es_parcial} (fins a {mesCa(tesoro_ult[0]?.mes_texto)}){/if} es va col·locar a un tipus mitjà del {formatNumber(tesoro_ult[0]?.tipo_nuevas_emisiones_pct, 2)} %: mentre sigui més alt que el tipus mitjà del deute viu, el cost mitjà continuarà pujant. La vida mitjana del deute de l'Estat és de {formatNumber(tesoro_ult[0]?.vida_media_anios, 1)} anys.

<LineChart
    data={tesoro_mensual}
    x=fecha
    y=tipo
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'Tipo medio de toda la deuda viva': '#b91c1c', 'Tipo de lo emitido cada mes': '#94a3b8'}}
    title="Deute de l'Estat: tipus mitjà del deute viu i de les noves emissions"
/>

<LineChart
    data={vida_media}
    x=anio
    y=vida_media_anios
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="anys"
    startingAtZero={false}
    colorPalette={['#1d4ed8']}
    title="Vida mitjana del deute de l'Estat (anys, final d'any)"
/>

## Qui té el deute?

Al {trimCa(tenedores_ult[0]?.periodo)}, el {formatNumber(tenedores_ult[0]?.no_residentes, 0)} % del deute de les administracions era en mans de **no residents** (inversors, bancs i bancs centrals de fora d'Espanya). El **Banc d'Espanya** en tenia el {formatNumber(tenedores_ult[0]?.banco_espana, 0)} % ({formatNumber(tenedores_ult[0]?.banco_espana_mm, 0)} milers de milions d'euros), davant del {formatNumber(tenedores_ult[0]?.banco_espana_2014, 0)} % de finals del 2014, abans que l'Eurosistema comencés a comprar deute públic el 2015. Bancs, asseguradores i fons espanyols en tenien el {formatNumber(tenedores_ult[0]?.financieras, 0)} % i la resta de residents (empreses, llars i altres administracions), el {formatNumber(tenedores_ult[0]?.otros, 0)} %.

<AreaChart
    data={tenedores}
    x=fecha
    y=deuda_meur
    series=tenedor
    type=stacked100
    yAxisTitle="% del deute"
    seriesColors={{'Banco de España': '#b91c1c', 'Otras instituciones financieras residentes': '#1d4ed8', 'Otros residentes': '#0f766e', 'No residentes': '#94a3b8'}}
    title="Qui té el deute de les administracions públiques (% del total, final de trimestre)"
/>

## La prima de risc

La prima de risc és la diferència entre el que paga el bo espanyol a 10 anys i l'alemany, en punts bàsics (100 punts bàsics són 1 punt percentual). A {mesCa(prima_hitos[0]?.mes_texto)} era de {formatNumber(prima_hitos[0]?.ultimo, 0)} punts bàsics, amb el bo a 10 anys al {formatNumber(prima_hitos[0]?.rendimiento, 2)} %. Des de l'entrada a l'euro el 1999, el màxim mensual va ser de {formatNumber(prima_hitos[0]?.maximo, 0)} punts a {mesCa(prima_hitos[0]?.mes_maximo)}. La d'Itàlia era de {formatNumber(prima_hitos[0]?.italia, 0)} punts.

<LineChart
    data={prima}
    x=fecha
    y=diferencial_alemania_pb
    series=pais
    yFmt='0'
    yAxisTitle="punts bàsics sobre Alemanya"
    seriesColors={{'España': '#b91c1c', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Prima de risc: diferència amb el bo alemany a 10 anys (mitjana mensual)"
/>

<LineChart
    data={rendimientos}
    x=fecha
    y=rendimiento_pct
    series=pais
    yFmt='0.0"%"'
    yAxisTitle="% anual"
    seriesColors={{'España': '#b91c1c', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Rendiment del bo a 10 anys"
/>

## Espanya davant d'Europa

El {europa_puesto[0]?.anio}, Espanya era el país número {europa_puesto[0]?.puesto_pib} dels {europa_puesto[0]?.paises} de la UE per deute en % del PIB ({formatNumber(pib_hitos[0]?.ultimo, 1)} % davant del {formatNumber(europa_puesto[0]?.ue_pib, 1)} % de la mitjana). Per habitant, el número {europa_puesto[0]?.puesto_hab}: {formatNumber(europa_puesto[0]?.es_hab, 0)} €, davant de {formatNumber(europa_puesto[0]?.ue_hab, 0)} € de la mitjana de la UE-27 i {formatNumber(europa_puesto[0]?.de_hab, 0)} € d'Alemanya. El deute per habitant depèn tant del deute com de la renda: Alemanya deu menys en proporció al seu PIB, però el seu PIB per habitant és més alt.

<BarChart
    data={europa_ult}
    x=pais
    y=deuda_pib_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0"%"'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Deute públic en % del PIB per país, {europa_puesto[0]?.anio}"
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
    title="Deute públic per habitant, {europa_puesto[0]?.anio} (euros)"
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
    title="Deute públic en % del PIB: Espanya i països de referència"
/>

<LineChart
    data={europa_serie.filter(d => d.deuda_eur_hab_real != null)}
    x=anio
    y=deuda_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ per habitant, descomptada la inflació"
    seriesColors={{'España': '#b91c1c', 'UE-27': '#94a3b8', 'Alemania': '#1f2937', 'Francia': '#1d4ed8', 'Italia': '#0f766e', 'Portugal': '#f59e0b'}}
    title="Deute públic per habitant en euros del {habitante[0]?.anio_base} (deflactat amb l'IPCH de cada país)"
/>

<DataTable data={europa_ult} rows=all>
    <Column id=pais title="País" />
    <Column id=deuda_pib_pct title="Deute (% PIB)" fmt='0.0' contentType=colorscale colorScale=negative />
    <Column id=deuda_eur_hab_real title="Deute per habitant (€)" fmt='#,##0' />
    <Column id=intereses_pib_pct title="Interessos (% PIB)" fmt='0.0' />
</DataTable>

Més sobre el dèficit i els comptes del conjunt de les administracions a [Comptes públics](/ca/cuentas-publicas), sobre la despesa per funcions a [Despeses](/ca/cuentas-publicas/gastos) i sobre la Seguretat Social a [Pensions](/ca/cuentas-publicas/pensiones).

---

**Fonts i notes**

- [Banc d'Espanya, Butlletí Estadístic, capítol 11 «Administracions Públiques»](https://www.bde.es/webbe/es/estadisticas/temas/administraciones-publicas.html): deute PDE mensual del total i de cada subsector (quadre 11.b) i deute per tenidors (quadre 11.13). Reutilització lliure citant la font.
- [Eurostat, gov_10dd_edpt1](https://ec.europa.eu/eurostat/databrowser/view/gov_10dd_edpt1/default/table): notificació del Protocol de Dèficit Excessiu (deute, dèficit, interessos i PIB per país i subsector). [gov_10a_main](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_main/default/table): despesa total de les administracions. [gov_10a_exp](https://ec.europa.eu/eurostat/databrowser/view/gov_10a_exp/default/table): despesa per funcions (COFOG). [irt_lt_mcby_m](https://ec.europa.eu/eurostat/databrowser/view/irt_lt_mcby_m/default/table): rendiment del bo a 10 anys. Llicència CC BY 4.0.
- [Tresor Públic, estadístiques mensuals del deute de l'Estat](https://www.tesoro.es/deuda-publica/estad%C3%ADsticas-mensuales): tipus d'interès mitjà del deute en circulació, tipus de les noves emissions i vida mitjana (i els seus [històrics des del 2001](https://www.tesoro.es/deuda-publica/historico-de-estadisticas/tipo-inter%C3%A9s-medio)).
- Població: padró de l'INE per a Espanya i població d'Eurostat per a la comparació entre països (per això el deute per habitant d'Espanya difereix una mica entre seccions). Inflació: IPC de l'INE per a Espanya i IPCH de cada país per a la comparació. A la sèrie mensual, cada mes es deflacta amb la mitjana anual de l'IPC del seu any; a l'any en curs, amb la dels mesos publicats. Els països sense euro es converteixen al tipus de canvi de cada any.
- El deute de cada administració no està consolidat entre elles: la seva suma supera el total. El tipus mitjà i la vida mitjana del Tresor són del deute de l'Estat, no de totes les administracions.
- Elaboració pròpia: deute i interessos per habitant, dies de despesa en interessos, interessos davant la despesa en educació, prima de risc i descomposició de la variació del deute. Mètode a [docs/elaboracion-propia/deuda.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/deuda.md).
