---
title: De què viuen els partits polítics
description: "Quants diners públics reben els partits espanyols de l'Estat, de les comunitats i dels grups parlamentaris, quant hi posen els afiliats, els càrrecs i els donants, quant deuen als bancs i quant cobra cada partit per vot i per escó, segons el BOE i el Tribunal de Comptes."
i18n_origen: 3fa1926dc80f
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    const nombreOrigen = {
        'Estado': 'Estat',
        'Comunidades autónomas': 'Comunitats autònomes',
        'Grupos de las Cortes Generales': 'Grups de les Corts Generals',
        'Grupos de los parlamentos autonómicos': 'Grups dels parlaments autonòmics',
        'Grupos de los ayuntamientos y diputaciones': 'Grups dels ajuntaments i diputacions',
        'Otras subvenciones': 'Altres subvencions',
        'Cuotas de afiliados': 'Quotes d\'afiliats',
        'Aportaciones de cargos públicos': 'Aportacions de càrrecs públics',
        'Donaciones': 'Donacions',
        'Otros ingresos privados': 'Altres ingressos privats',
        'Públicos': 'Públics',
        'Privados': 'Privats'
    };
    const traducir = (filas, col) => (filas ?? []).map(d => ({...d, [col]: nombreOrigen[d[col]] ?? d[col]}));
    const coloresOrigen = {
        'Estat': '#1d4ed8',
        'Comunitats autònomes': '#0891b2',
        'Grups de les Corts Generals': '#7c3aed',
        'Grups dels parlaments autonòmics': '#c026d3',
        'Grups dels ajuntaments i diputacions': '#db2777',
        'Altres subvencions': '#94a3b8'
    };
    const coloresPrivado = {
        'Quotes d\'afiliats': '#16a34a',
        'Aportacions de càrrecs públics': '#ca8a04',
        'Donacions': '#ea580c',
        'Altres ingressos privats': '#94a3b8'
    };
</script>

```sql anual
SELECT
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incomplet)'
         ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt,
    subv_total_eur,
    subv_total_eur_real / 1e6 AS subv_meur_real,
    subv_eur_hab_real,
    subv_funcionamiento_eur,
    subv_seguridad_eur,
    CAST(anio_base AS INTEGER) AS anio_base,
    CAST(trimestres_con_dato AS INTEGER) AS trimestres,
    es_completo,
    es_parcial
FROM mother.partidos_subvenciones_anual
WHERE es_completo OR es_parcial
ORDER BY anio
```

```sql anual_completo
SELECT * FROM ${anual} WHERE es_completo
```

```sql resumen
WITH u AS (SELECT max(anio) AS anio FROM ${anual_completo})
SELECT
    u.anio AS ultimo_anio,
    max(a.subv_eur_hab_real) FILTER (WHERE a.anio = u.anio) AS hab,
    max(a.subv_meur_real) FILTER (WHERE a.anio = u.anio) AS meur,
    max(a.subv_total_eur) FILTER (WHERE a.anio = u.anio) / 1e6 AS meur_nominal,
    avg(a.subv_eur_hab_real) FILTER (WHERE a.anio BETWEEN 2008 AND 2011) AS hab_0811,
    avg(a.subv_meur_real) FILTER (WHERE a.anio BETWEEN 2008 AND 2011) AS meur_0811,
    avg(a.subv_eur_hab_real) FILTER (WHERE a.anio BETWEEN 1996 AND 2003) AS hab_9603,
    max(a.anio_base) AS anio_base,
    min(a.anio) AS primer_anio
FROM ${anual_completo} a, u
GROUP BY u.anio
```

```sql por_partido
WITH u AS (SELECT max(anio) AS anio FROM mother.partidos_subvenciones_estado WHERE es_completo)
SELECT
    e.partido,
    e.familia,
    e.subv_total_eur_real / 1e6 AS meur_real,
    e.subv_total_eur / 1e6 AS meur,
    e.subv_seguridad_eur / 1e6 AS seguridad_meur,
    CAST(e.anio AS INTEGER) AS anio
FROM mother.partidos_subvenciones_estado e, u
WHERE e.anio = u.anio
ORDER BY meur_real DESC
```

```sql por_familia_anual
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    familia,
    sum(subv_total_eur_real) / 1e6 AS meur_real
FROM mother.partidos_subvenciones_estado
WHERE es_completo
GROUP BY anio, familia
ORDER BY anio, meur_real DESC
```

```sql colores_familia
SELECT DISTINCT familia, color FROM mother.partidos_subvenciones_estado WHERE color IS NOT NULL
```

```sql por_voto
WITH u AS (SELECT max(fecha_eleccion) AS f FROM mother.partidos_subvenciones_por_voto)
SELECT
    familia,
    CAST(anio_eleccion AS INTEGER) AS anio_eleccion,
    CAST(votos AS BIGINT) AS votos,
    CAST(escanos AS INTEGER) AS escanos,
    subv_anual_eur_real / 1e6 AS meur_anual,
    eur_real_por_voto_anio AS eur_voto,
    eur_real_por_escano_anio / 1e3 AS miles_eur_escano,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.partidos_subvenciones_por_voto p, u
WHERE p.fecha_eleccion = u.f AND escanos > 0
ORDER BY eur_voto DESC
```

```sql por_voto_legislaturas
SELECT
    CAST(CAST(anio_eleccion AS INTEGER) AS VARCHAR) AS legislatura,
    sum(subv_anual_eur_real) FILTER (WHERE votos > 0) / sum(votos) AS eur_voto,
    sum(subv_anual_eur_real) FILTER (WHERE escanos > 0) / sum(escanos) / 1e3 AS miles_eur_escano,
    CAST(max(trimestres) AS INTEGER) AS trimestres
FROM mother.partidos_subvenciones_por_voto
GROUP BY anio_eleccion
ORDER BY anio_eleccion
```

```sql por_voto_resumen
SELECT
    (SELECT eur_voto FROM ${por_voto_legislaturas} ORDER BY legislatura DESC LIMIT 1) AS eur_voto,
    (SELECT legislatura FROM ${por_voto_legislaturas} ORDER BY legislatura DESC LIMIT 1) AS legislatura,
    (SELECT eur_voto FROM ${por_voto_legislaturas} ORDER BY legislatura LIMIT 1) AS eur_voto_ini,
    (SELECT legislatura FROM ${por_voto_legislaturas} ORDER BY legislatura LIMIT 1) AS legislatura_ini,
    min(eur_voto) AS min_voto,
    max(eur_voto) AS max_voto,
    max(anio_base) AS anio_base
FROM ${por_voto}
```

```sql totales
SELECT
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    CAST(formaciones AS INTEGER) AS formaciones,
    ingresos_publicos_eur_hab_real AS pub_hab,
    ingresos_privados_eur_hab_real AS priv_hab,
    ingresos_publicos_eur_real / 1e6 AS pub_meur,
    ingresos_privados_eur_real / 1e6 AS priv_meur,
    subv_electoral_eur_real / 1e6 AS electoral_meur,
    donaciones_eur_real / 1e6 AS donaciones_meur,
    deuda_credito_eur_real / 1e6 AS deuda_meur,
    deuda_credito_eur_hab_real AS deuda_hab,
    dependencia_publica_pct AS dependencia,
    anios_ingresos_deuda,
    incluye_electorales,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.partidos_cuentas_totales
ORDER BY anio
```

```sql ingresos_hab
SELECT anio, 'Públicos' AS origen, pub_hab AS eur_hab FROM ${totales}
UNION ALL
SELECT anio, 'Privados' AS origen, priv_hab AS eur_hab FROM ${totales}
ORDER BY anio, origen
```

```sql totales_resumen
WITH u AS (SELECT max(anio) AS anio FROM ${totales})
SELECT
    u.anio AS ultimo_anio,
    max(t.formaciones) FILTER (WHERE t.anio = u.anio) AS formaciones,
    max(t.pub_hab) FILTER (WHERE t.anio = u.anio) AS pub_hab,
    max(t.pub_meur) FILTER (WHERE t.anio = u.anio) AS pub_meur,
    max(t.priv_meur) FILTER (WHERE t.anio = u.anio) AS priv_meur,
    max(t.dependencia) FILTER (WHERE t.anio = u.anio) AS dependencia,
    max(t.deuda_meur) FILTER (WHERE t.anio = u.anio) AS deuda_meur,
    max(t.anios_ingresos_deuda) FILTER (WHERE t.anio = u.anio) AS anios_deuda,
    max(t.pub_hab) FILTER (WHERE t.anio = 2008) AS pub_hab_2008,
    max(t.deuda_meur) FILTER (WHERE t.anio = 2011) AS deuda_meur_2011,
    max(t.anios_ingresos_deuda) FILTER (WHERE t.anio = 2011) AS anios_deuda_2011,
    min(t.dependencia) AS dep_min,
    max(t.dependencia) AS dep_max,
    max(t.donaciones_meur) FILTER (WHERE t.anio BETWEEN 2008 AND 2015) AS don_max_0815,
    max(t.donaciones_meur) FILTER (WHERE t.anio = u.anio) AS don_ult,
    max(t.electoral_meur) FILTER (WHERE t.anio = 2019) AS electoral_2019,
    max(t.anio_base) AS anio_base
FROM ${totales} t, u
GROUP BY u.anio
```

```sql origen_publico
SELECT anio_txt, origen, meur_real, orden FROM (
    SELECT CAST(CAST(t.anio AS INTEGER) AS VARCHAR) AS anio_txt, v.*
    FROM mother.partidos_cuentas_totales t
    CROSS JOIN LATERAL (VALUES
        ('Estado', 1, t.subv_estatal_eur * t.ingresos_publicos_eur_real / t.ingresos_publicos_eur / 1e6),
        ('Comunidades autónomas', 2, t.subv_autonomica_eur * t.ingresos_publicos_eur_real / t.ingresos_publicos_eur / 1e6),
        ('Grupos de las Cortes Generales', 3, t.cortes_generales_eur * t.ingresos_publicos_eur_real / t.ingresos_publicos_eur / 1e6),
        ('Grupos de los parlamentos autonómicos', 4, t.asambleas_autonomicas_eur * t.ingresos_publicos_eur_real / t.ingresos_publicos_eur / 1e6),
        ('Grupos de los ayuntamientos y diputaciones', 5, t.entidades_locales_eur * t.ingresos_publicos_eur_real / t.ingresos_publicos_eur / 1e6),
        ('Otras subvenciones', 6, t.otras_subvenciones_eur * t.ingresos_publicos_eur_real / t.ingresos_publicos_eur / 1e6)
    ) AS v(origen, orden, meur_real)
)
WHERE meur_real IS NOT NULL
ORDER BY anio_txt, orden
```

```sql origen_privado
SELECT anio_txt, origen, meur_real, orden FROM (
    SELECT CAST(CAST(t.anio AS INTEGER) AS VARCHAR) AS anio_txt, v.*
    FROM mother.partidos_cuentas_totales t
    CROSS JOIN LATERAL (VALUES
        ('Cuotas de afiliados', 1, t.cuotas_afiliados_eur * t.ingresos_privados_eur_real / t.ingresos_privados_eur / 1e6),
        ('Aportaciones de cargos públicos', 2, t.aportaciones_cargos_eur * t.ingresos_privados_eur_real / t.ingresos_privados_eur / 1e6),
        ('Donaciones', 3, t.donaciones_eur * t.ingresos_privados_eur_real / t.ingresos_privados_eur / 1e6),
        ('Otros ingresos privados', 4, (t.ingresos_privados_eur - coalesce(t.cuotas_afiliados_eur, 0) - coalesce(t.aportaciones_cargos_eur, 0) - coalesce(t.donaciones_eur, 0)) * t.ingresos_privados_eur_real / t.ingresos_privados_eur / 1e6)
    ) AS v(origen, orden, meur_real)
    WHERE t.cuotas_afiliados_eur IS NOT NULL
)
WHERE meur_real IS NOT NULL
ORDER BY anio_txt, orden
```

```sql cuentas_ultimo
WITH u AS (SELECT max(anio) AS anio FROM mother.partidos_cuentas)
SELECT
    c.formacion,
    c.partido,
    c.familia,
    c.ingresos_publicos_eur_real / 1e6 AS pub_meur,
    c.ingresos_privados_eur_real / 1e6 AS priv_meur,
    c.dependencia_publica_pct AS dependencia,
    c.cuotas_afiliados_eur / 1e6 AS cuotas_meur,
    c.aportaciones_cargos_eur / 1e6 AS cargos_meur,
    c.donaciones_eur / 1e3 AS donaciones_miles,
    c.deuda_credito_eur / 1e6 AS deuda_meur,
    c.anios_ingresos_deuda,
    CAST(c.anio AS INTEGER) AS anio
FROM mother.partidos_cuentas c, u
WHERE c.anio = u.anio AND c.ingresos_publicos_eur >= 1e6
ORDER BY pub_meur DESC
```

```sql dependencia_serie
SELECT
    CAST(anio AS INTEGER) AS anio,
    partido,
    dependencia_publica_pct AS dependencia
FROM mother.partidos_cuentas
WHERE partido IN ('PP', 'PSOE', 'Podemos', 'IU', 'Ciudadanos', 'Vox', 'PNV', 'ERC')
  AND dependencia_publica_pct IS NOT NULL
QUALIFY row_number() OVER (PARTITION BY anio, partido ORDER BY ingresos_publicos_eur DESC NULLS LAST) = 1
ORDER BY anio, partido
```

```sql deuda_partidos
SELECT
    CAST(anio AS INTEGER) AS anio,
    partido,
    deuda_credito_eur_real / 1e6 AS deuda_meur
FROM mother.partidos_cuentas
WHERE partido IN ('PP', 'PSOE', 'PSC', 'IU', 'PNV', 'CDC / PDeCAT / Junts', 'CiU')
  AND deuda_credito_eur IS NOT NULL
QUALIFY row_number() OVER (PARTITION BY anio, partido ORDER BY deuda_credito_eur DESC) = 1
ORDER BY anio, partido
```

# 💶 De què viuen els partits polítics

Els partits espanyols es financen sobretot amb diners públics: una **subvenció anual de l'Estat** que es reparteix segons els vots i els escons obtinguts a les últimes eleccions al Congrés (Llei orgànica 8/2007), subvencions de les comunitats autònomes, aportacions dels seus grups parlamentaris i municipals i, els anys d'eleccions, subvencions per les despeses electorals. A això hi sumen quotes d'afiliats, aportacions dels seus càrrecs públics i donacions. Aquesta pàgina reuneix el que el Ministeri de l'Interior publica al BOE cada trimestre i el que el Tribunal de Comptes comprova en els seus informes anuals. Seguint el principi d'aquest web, les xifres van **descomptada la inflació** (euros de {resumen[0]?.anio_base}) i, quan té sentit, **per habitant**.

<Grid cols=4>
    <KpiCard
        title="Subvenció estatal el {resumen[0]?.ultimo_anio}"
        value={resumen[0]?.hab}
        formattedValue="{formatNumber(resumen[0]?.hab, 2)} €"
        unit="per habitant"
        period="{formatNumber(resumen[0]?.meur_nominal, 1)} milions d'euros · {formatNumber(resumen[0]?.hab_0811, 2)} € per habitant el 2008-2011"
        source="BOE (Ministeri de l'Interior)"
        sparklineData={anual_completo.map(d => ({...d, y: d.subv_eur_hab_real}))}
    />
    <KpiCard
        title="Per vot, legislatura de {por_voto_resumen[0]?.legislatura}"
        value={por_voto_resumen[0]?.eur_voto}
        formattedValue="{formatNumber(por_voto_resumen[0]?.eur_voto, 2)} €"
        unit="l'any"
        period="davant de {formatNumber(por_voto_resumen[0]?.eur_voto_ini, 2)} € a la legislatura de {por_voto_resumen[0]?.legislatura_ini} · elaboració pròpia"
        source="BOE i Interior"
        sparklineData={por_voto_legislaturas.map(d => ({...d, y: d.eur_voto}))}
    />
    <KpiCard
        title="Diners públics en els seus ingressos, {totales_resumen[0]?.ultimo_anio}"
        value={totales_resumen[0]?.dependencia}
        formattedValue="{formatNumber(totales_resumen[0]?.dependencia, 0)} %"
        period="dels ingressos ordinaris de les {totales_resumen[0]?.formaciones} formacions fiscalitzades · elaboració pròpia"
        source="Tribunal de Comptes"
        sparklineData={totales.map(d => ({...d, y: d.dependencia}))}
    />
    <KpiCard
        title="Deute amb els bancs, {totales_resumen[0]?.ultimo_anio}"
        value={totales_resumen[0]?.anios_deuda}
        formattedValue="{formatNumber(totales_resumen[0]?.anios_deuda / (1 / 12), 1)} mesos"
        unit="d'ingressos"
        period="{formatNumber(totales_resumen[0]?.deuda_meur, 0)} milions d'euros de {totales_resumen[0]?.anio_base} · {formatNumber(totales_resumen[0]?.anios_deuda_2011 / (1 / 12), 1)} mesos el 2011"
        source="Tribunal de Comptes"
        sparklineData={totales.filter(d => d.anios_ingresos_deuda != null).map(d => ({...d, y: d.anios_ingresos_deuda * 12}))}
    />
</Grid>

## Quant paga l'Estat als partits cada any?

La subvenció estatal per a despeses de funcionament ordinari (i, des del 2007, una segona per a despeses de seguretat) es fixa cada any als Pressupostos Generals de l'Estat i s'abona per trimestres als partits amb escó al Congrés. El {resumen[0]?.ultimo_anio} van ser {formatNumber(resumen[0]?.meur, 1)} milions d'euros, **{formatNumber(resumen[0]?.hab, 2)} € per habitant**. Entre el 2008 i el 2011 va rondar els {formatNumber(resumen[0]?.meur_0811, 0)} milions l'any a preus d'avui ({formatNumber(resumen[0]?.hab_0811, 2)} € per habitant); després de la retallada del 2012 i el 2013 i la congelació posterior, descomptada la inflació, la del {resumen[0]?.ultimo_anio} és el {formatNumber(resumen[0]?.meur / resumen[0]?.meur_0811 / 0.01, 0)} % d'aquella. Els anys amb eleccions generals poden sortir més alts o més baixos que els veïns perquè el pagament se suspèn i es posa al dia després.

<BarChart
    data={anual}
    x=anio_txt
    y=subv_eur_hab_real
    sort=false
    yFmt='0.00'
    yAxisTitle="€ per habitant"
    title="Subvenció estatal als partits per habitant (euros de {resumen[0]?.anio_base})"
    subtitle="Funcionament ordinari i seguretat, per exercici"
/>

<LineChart
    data={anual}
    x=anio
    y=subv_meur_real
    xFmt='0'
    yFmt='0'
    yAxisTitle="Milions d'euros"
    title="Subvenció estatal total, milions d'euros de {resumen[0]?.anio_base}"
/>

Falten el 2004 (només se'n va publicar el primer trimestre), el 2005 i la primera meitat del 2006: el Ministeri no va publicar al BOE les resolucions d'aquests trimestres. La sèrie comença el {resumen[0]?.primer_anio}: les resolucions anteriors al 1995 només són en PDF.

## Quant rep cada partit?

La subvenció es reparteix entre els partits amb representació al Congrés: un terç segons els escons i dos terços segons els vots de les últimes eleccions generals. Les coalicions apareixen amb el nom de cada partit que cobra (el PSC a part del PSOE; les formacions de Sumar o d'Unidas Podemos, cadascuna pel seu costat).

<BarChart
    data={por_partido}
    x=partido
    y=meur_real
    swapXY=true
    yFmt='0.00'
    title="Subvenció estatal per partit el {por_partido[0]?.anio}, milions d'euros"
/>

<BarChart
    data={por_familia_anual}
    x=anio_txt
    y=meur_real
    series=familia
    sort=false
    seriesColors={Object.fromEntries(colores_familia.map(d => [d.familia, d.color]))}
    yFmt='0'
    yAxisTitle="Milions d'euros"
    title="Subvenció estatal per família política, milions d'euros de {resumen[0]?.anio_base}"
    subtitle="Només anys amb els quatre trimestres publicats"
/>

## Quant cobra un partit per cada vot i cada escó?

Elaboració pròpia a partir del BOE i dels resultats de les eleccions al Congrés del Ministeri de l'Interior. Per a cada legislatura se suma el que va cobrar cada família política, es passa a euros de {por_voto_resumen[0]?.anio_base}, es divideix entre els anys que va durar i després entre els vots i escons que va obtenir. A la legislatura que va començar el {por_voto_resumen[0]?.legislatura}, cada vot suposa **{formatNumber(por_voto_resumen[0]?.eur_voto, 2)} € l'any** de mitjana; a la del {por_voto_resumen[0]?.legislatura_ini}, {formatNumber(por_voto_resumen[0]?.eur_voto_ini, 2)} €. Com que dos terços es reparteixen per vots, els diners per vot són semblants per a tots els partits amb escó (entre {formatNumber(por_voto_resumen[0]?.min_voto, 2)} i {formatNumber(por_voto_resumen[0]?.max_voto, 2)} € a l'última legislatura); les diferències vénen del terç que es reparteix per escons i dels partits que cobren per separat dins d'una coalició.

<DataTable data={por_voto} rows=all>
    <Column id=familia title="Família política"/>
    <Column id=votos title="Vots al Congrés" fmt='#,##0'/>
    <Column id=escanos title="Escons" fmt='0'/>
    <Column id=meur_anual title="Subvenció anual (M€)" fmt='0.00'/>
    <Column id=eur_voto title="€ per vot i any" fmt='0.00' contentType=bar barColor="#93c5fd"/>
    <Column id=miles_eur_escano title="Milers d'€ per escó i any" fmt='0'/>
</DataTable>

<BarChart
    data={por_voto_legislaturas}
    x=legislatura
    y=eur_voto
    sort=false
    yFmt='0.00'
    yAxisTitle="€ per vot i any"
    title="Subvenció estatal per vot i any, per legislatura (euros de {por_voto_resumen[0]?.anio_base})"
    subtitle="Elaboració pròpia. Partits amb vots i subvenció; legislatures d'almenys un any"
/>

## Tots els diners públics, no només els de l'Estat

La subvenció estatal només n'és una part. El Tribunal de Comptes suma, en els seus informes de fiscalització, les subvencions de les comunitats autònomes i les aportacions que els grups de les Corts, dels parlaments autonòmics i dels ajuntaments i diputacions fan als seus partits (al seu torn, diners públics que reben els grups). El {totales_resumen[0]?.ultimo_anio}, últim exercici fiscalitzat, les {totales_resumen[0]?.formaciones} formacions fiscalitzades van rebre {formatNumber(totales_resumen[0]?.pub_meur, 0)} milions d'euros de {totales_resumen[0]?.anio_base} de recursos públics ordinaris, **{formatNumber(totales_resumen[0]?.pub_hab, 2)} € per habitant**, davant de {formatNumber(totales_resumen[0]?.pub_hab_2008, 2)} € el 2008.

<BarChart
    data={traducir(origen_publico, 'origen')}
    x=anio_txt
    y=meur_real
    series=origen
    sort=false
    seriesColors={coloresOrigen}
    yFmt='0'
    yAxisTitle="Milions d'euros"
    title="Recursos públics ordinaris dels partits per origen, milions d'euros de {totales_resumen[0]?.anio_base}"
    subtitle="Formacions fiscalitzades pel Tribunal de Comptes. El 2016 la part de l'Estat inclou subvencions electorals"
/>

<LineChart
    data={traducir(ingresos_hab, 'origen')}
    x=anio
    y=eur_hab
    series=origen
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="€ per habitant"
    title="Ingressos ordinaris dels partits per habitant, euros de {totales_resumen[0]?.anio_base}"
/>

Les subvencions electorals van a part: depenen del calendari. El 2019, amb dues eleccions generals, autonòmiques, municipals i europees, van sumar {formatNumber(totales_resumen[0]?.electoral_2019, 0)} milions d'euros de {totales_resumen[0]?.anio_base}.

<BarChart
    data={totales.filter(d => d.electoral_meur != null)}
    x=anio_txt
    y=electoral_meur
    sort=false
    yFmt='0'
    yAxisTitle="Milions d'euros"
    title="Subvencions electorals percebudes, milions d'euros de {totales_resumen[0]?.anio_base}"
    subtitle="El 2016 no es publica a part: el Tribunal la inclou en la subvenció estatal"
/>

## Quant hi posen afiliats, càrrecs i donants

Els ingressos privats de les formacions fiscalitzades van ser {formatNumber(totales_resumen[0]?.priv_meur, 0)} milions d'euros de {totales_resumen[0]?.anio_base} el {totales_resumen[0]?.ultimo_anio}. Des del 2014 el Tribunal separa les aportacions dels càrrecs públics (diputats, regidors o alts càrrecs que lliuren part del sou al partit) de les quotes dels afiliats; abans anaven juntes. Les donacions, que la Llei orgànica 3/2015 va limitar a persones físiques i a 50.000 euros l'any per donant, van passar d'un màxim de {formatNumber(totales_resumen[0]?.don_max_0815, 1)} milions el 2008-2015 a {formatNumber(totales_resumen[0]?.don_ult, 1)} milions el {totales_resumen[0]?.ultimo_anio}.

<BarChart
    data={traducir(origen_privado, 'origen')}
    x=anio_txt
    y=meur_real
    series=origen
    sort=false
    seriesColors={coloresPrivado}
    yFmt='0'
    yAxisTitle="Milions d'euros"
    title="Recursos privats dels partits per origen, milions d'euros de {totales_resumen[0]?.anio_base}"
    subtitle="2008-2013: les aportacions de càrrecs públics van dins de les quotes"
/>

## Quant depenen dels diners públics?

Elaboració pròpia a partir dels informes del Tribunal de Comptes: recursos públics ordinaris entre la suma de públics i privats (sense les subvencions electorals). Per al conjunt de les formacions fiscalitzades, els diners públics han suposat entre el {formatNumber(totales_resumen[0]?.dep_min, 0)} % i el {formatNumber(totales_resumen[0]?.dep_max, 0)} % dels seus ingressos ordinaris cada any des del 2007. La taula dona cada formació tal com la fiscalitza el Tribunal el {totales_resumen[0]?.ultimo_anio} (les que van rebre almenys un milió d'euros de diners públics).

<DataTable data={cuentas_ultimo} rows=all>
    <Column id=formacion title="Formació"/>
    <Column id=pub_meur title="Públics (M€)" fmt='0.00'/>
    <Column id=priv_meur title="Privats (M€)" fmt='0.00'/>
    <Column id=dependencia title="% públic" fmt='0' contentType=bar barColor="#93c5fd"/>
    <Column id=cuotas_meur title="Quotes (M€)" fmt='0.00'/>
    <Column id=cargos_meur title="Càrrecs (M€)" fmt='0.00'/>
    <Column id=donaciones_miles title="Donacions (milers €)" fmt='0'/>
</DataTable>

<LineChart
    data={dependencia_serie}
    x=anio
    y=dependencia
    series=partido
    xFmt='0'
    yFmt='0'
    yAxisTitle="% dels ingressos ordinaris"
    title="Pes dels diners públics en els ingressos ordinaris de cada partit (%)"
    subtitle="Elaboració pròpia. Cada partit, la seva formació principal fiscalitzada"
/>

## Deute amb els bancs

Al tancament del {totales_resumen[0]?.ultimo_anio}, les formacions fiscalitzades devien {formatNumber(totales_resumen[0]?.deuda_meur, 0)} milions d'euros de {totales_resumen[0]?.anio_base} a entitats de crèdit, l'equivalent a **{formatNumber(totales_resumen[0]?.anios_deuda / (1 / 12), 1)} mesos dels seus ingressos ordinaris** (elaboració pròpia: deute bancari entre ingressos públics i privats de l'any). El 2011 eren {formatNumber(totales_resumen[0]?.deuda_meur_2011, 0)} milions i {formatNumber(totales_resumen[0]?.anios_deuda_2011 / (1 / 12), 1)} mesos. Els informes del 2014, el 2015 i el 2018 no porten el quadre de deute.

<BarChart
    data={totales.filter(d => d.deuda_meur != null)}
    x=anio_txt
    y=deuda_meur
    sort=false
    yFmt='0'
    yAxisTitle="Milions d'euros"
    title="Deute dels partits amb entitats de crèdit al tancament de l'any, milions d'euros de {totales_resumen[0]?.anio_base}"
/>

<LineChart
    data={deuda_partidos}
    x=anio
    y=deuda_meur
    series=partido
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="Milions d'euros"
    title="Deute amb entitats de crèdit per partit, milions d'euros de {totales_resumen[0]?.anio_base}"
    subtitle="Partits amb més deute bancari a la sèrie"
/>

## Fonts i notes

- **Subvenció estatal:** resolucions trimestrals de la Direcció General de Política Interior (Ministeri de l'Interior) publicades al [Butlletí Oficial de l'Estat](https://www.boe.es/buscar/boe.php), «subvenciones estatales anuales» per a despeses de funcionament ordinari i de seguretat, des del 1995. Es descarreguen amb el cercador del BOE i es llegeixen del text de cada resolució; les quantitats en pessetes es passen a euros (166,386). Cada import es compta a l'any de l'exercici que paga. Es descarten les correccions d'errates que canvien unes línies i, quan una correcció substitueix el llistat sencer, substitueix la resolució original. Reutilització lliure citant la font.
- **Comptes dels partits:** informes de fiscalització dels estats comptables dels partits polítics del [Tribunal de Comptes](https://www.tcu.es/es/buscador?busqueda=partidos%20pol%C3%ADticos), exercicis 2007 a 2020 (l'informe del 2021-2022 no s'havia publicat quan es va fer aquesta pàgina). Es llegeixen els annexos amb els quadres resum de recursos públics, privats, subvencions electorals i endeutament. El 2016 la subvenció estatal inclou les electorals; des del 2014 les aportacions de càrrecs públics van a part de les quotes. Les formacions fiscalitzades canvien cada any: els totals les cobreixen totes, no tots els partits inscrits.
- **Vots i escons:** resultats de les eleccions al Congrés del Ministeri de l'Interior, agrupats per família política com a la resta del web (Dreta i Centre van per separat). Quan un partit es presenta en coalició amb un altre (UPN amb el PP, Compromís amb Podemos), els seus vots van amb la coalició i la seva subvenció amb la seva família, de manera que no té xifra per vot.
- **Inflació i població:** deflactor de l'IPC (INE) i població resident (INE).
- **Elaboració pròpia:** diners per vot i per escó, pes dels diners públics i deute en mesos d'ingressos. Mètode, exclusions i límits a `docs/elaboracion-propia/partidos.md`.
- **No inclòs:** les fundacions dels partits, les sancions del Tribunal de Comptes i la llista de formacions que no reten comptes (són als informes, però en text, no en quadres), i una comparació internacional: les dades de finançament de partits d'IDEA i del GRECO descriuen regles, no imports comparables.
