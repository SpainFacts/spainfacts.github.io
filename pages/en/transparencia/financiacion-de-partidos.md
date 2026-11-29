---
title: What political parties live on
description: "How much public money Spanish political parties receive from the State, the regions and parliamentary groups, how much their members, office holders and donors contribute, how much they owe the banks and how much each party is paid per vote and per seat, according to the BOE and the Court of Audit."
i18n_origen: 3fa1926dc80f
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    const nombreOrigen = {
        'Estado': 'State',
        'Comunidades autónomas': 'Regional governments',
        'Grupos de las Cortes Generales': 'Groups in the Cortes Generales',
        'Grupos de los parlamentos autonómicos': 'Groups in regional parliaments',
        'Grupos de los ayuntamientos y diputaciones': 'Groups in town and provincial councils',
        'Otras subvenciones': 'Other grants',
        'Cuotas de afiliados': 'Membership fees',
        'Aportaciones de cargos públicos': 'Contributions from office holders',
        'Donaciones': 'Donations',
        'Otros ingresos privados': 'Other private income',
        'Públicos': 'Public',
        'Privados': 'Private'
    };
    const traducir = (filas, col) => (filas ?? []).map(d => ({...d, [col]: nombreOrigen[d[col]] ?? d[col]}));
    const coloresOrigen = {
        'State': '#1d4ed8',
        'Regional governments': '#0891b2',
        'Groups in the Cortes Generales': '#7c3aed',
        'Groups in regional parliaments': '#c026d3',
        'Groups in town and provincial councils': '#db2777',
        'Other grants': '#94a3b8'
    };
    const coloresPrivado = {
        'Membership fees': '#16a34a',
        'Contributions from office holders': '#ca8a04',
        'Donations': '#ea580c',
        'Other private income': '#94a3b8'
    };
</script>

```sql anual
SELECT
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incomplete)'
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

# 💶 What political parties live on

Spanish political parties are funded mainly with public money: an **annual State grant** shared out according to the votes and seats won at the last general election to the Congress (Organic Law 8/2007), grants from the regional governments, contributions from their parliamentary and municipal groups and, in election years, grants towards election expenses. On top of that come membership fees, contributions from their office holders and donations. This page brings together what the Ministry of the Interior publishes in the BOE every quarter and what the Court of Audit (Tribunal de Cuentas) checks in its annual reports. Following this website's principle, figures are **adjusted for inflation** (euros of {resumen[0]?.anio_base}) and, where it makes sense, **per inhabitant**.

<Grid cols=4>
    <KpiCard
        title="State grant in {resumen[0]?.ultimo_anio}"
        value={resumen[0]?.hab}
        formattedValue="€{formatNumber(resumen[0]?.hab, 2)}"
        unit="per inhabitant"
        period="€{formatNumber(resumen[0]?.meur_nominal, 1)} million · €{formatNumber(resumen[0]?.hab_0811, 2)} per inhabitant in 2008-2011"
        source="BOE (Ministry of the Interior)"
        sparklineData={anual_completo.map(d => ({...d, y: d.subv_eur_hab_real}))}
    />
    <KpiCard
        title="Per vote, term elected in {por_voto_resumen[0]?.legislatura}"
        value={por_voto_resumen[0]?.eur_voto}
        formattedValue="€{formatNumber(por_voto_resumen[0]?.eur_voto, 2)}"
        unit="a year"
        period="against €{formatNumber(por_voto_resumen[0]?.eur_voto_ini, 2)} in the term elected in {por_voto_resumen[0]?.legislatura_ini} · own calculation"
        source="BOE and Interior"
        sparklineData={por_voto_legislaturas.map(d => ({...d, y: d.eur_voto}))}
    />
    <KpiCard
        title="Public money in their income, {totales_resumen[0]?.ultimo_anio}"
        value={totales_resumen[0]?.dependencia}
        formattedValue="{formatNumber(totales_resumen[0]?.dependencia, 0)} %"
        period="of the ordinary income of the {totales_resumen[0]?.formaciones} audited parties · own calculation"
        source="Court of Audit"
        sparklineData={totales.map(d => ({...d, y: d.dependencia}))}
    />
    <KpiCard
        title="Bank debt, {totales_resumen[0]?.ultimo_anio}"
        value={totales_resumen[0]?.anios_deuda}
        formattedValue="{formatNumber(totales_resumen[0]?.anios_deuda / (1 / 12), 1)} months"
        unit="of income"
        period="€{formatNumber(totales_resumen[0]?.deuda_meur, 0)} million in {totales_resumen[0]?.anio_base} euros · {formatNumber(totales_resumen[0]?.anios_deuda_2011 / (1 / 12), 1)} months in 2011"
        source="Court of Audit"
        sparklineData={totales.filter(d => d.anios_ingresos_deuda != null).map(d => ({...d, y: d.anios_ingresos_deuda * 12}))}
    />
</Grid>

## How much does the State pay the parties each year?

The State grant for ordinary running costs (and, since 2007, a second one for security costs) is set every year in the General State Budget and paid quarterly to the parties with seats in the Congress. In {resumen[0]?.ultimo_anio} it came to €{formatNumber(resumen[0]?.meur, 1)} million, **€{formatNumber(resumen[0]?.hab, 2)} per inhabitant**. Between 2008 and 2011 it stood at around €{formatNumber(resumen[0]?.meur_0811, 0)} million a year at today's prices (€{formatNumber(resumen[0]?.hab_0811, 2)} per inhabitant); after the cuts of 2012 and 2013 and the freeze that followed, adjusted for inflation, the {resumen[0]?.ultimo_anio} grant is {formatNumber(resumen[0]?.meur / resumen[0]?.meur_0811 / 0.01, 0)} % of that level. Years with general elections can come out higher or lower than their neighbours because payments are suspended and caught up later.

<BarChart
    data={anual}
    x=anio_txt
    y=subv_eur_hab_real
    sort=false
    yFmt='0.00'
    yAxisTitle="€ per inhabitant"
    title="State grant to political parties per inhabitant ({resumen[0]?.anio_base} euros)"
    subtitle="Ordinary running costs and security, by financial year"
/>

<LineChart
    data={anual}
    x=anio
    y=subv_meur_real
    xFmt='0'
    yFmt='0'
    yAxisTitle="Million euros"
    title="Total State grant, million {resumen[0]?.anio_base} euros"
/>

2004 (only the first quarter was published), 2005 and the first half of 2006 are missing: the Ministry did not publish the resolutions for those quarters in the BOE. The series starts in {resumen[0]?.primer_anio}: resolutions before 1995 are only available as PDF.

## How much does each party receive?

The grant is shared among the parties represented in the Congress: one third according to seats and two thirds according to votes at the last general election. Coalitions appear under the name of each party that is paid (the PSC separately from the PSOE; the parties in Sumar or Unidas Podemos, each on its own).

<BarChart
    data={por_partido}
    x=partido
    y=meur_real
    swapXY=true
    yFmt='0.00'
    title="State grant by party in {por_partido[0]?.anio}, million euros"
/>

<BarChart
    data={por_familia_anual}
    x=anio_txt
    y=meur_real
    series=familia
    sort=false
    seriesColors={Object.fromEntries(colores_familia.map(d => [d.familia, d.color]))}
    yFmt='0'
    yAxisTitle="Million euros"
    title="State grant by political family, million {resumen[0]?.anio_base} euros"
    subtitle="Only years with all four quarters published"
/>

## How much is a party paid for each vote and each seat?

Own calculation based on the BOE and the Ministry of the Interior's results of the elections to the Congress. For each parliamentary term, what each political family received is added up, converted into {por_voto_resumen[0]?.anio_base} euros, divided by the years the term lasted and then by the votes and seats it won. In the term that began in {por_voto_resumen[0]?.legislatura}, each vote is worth **€{formatNumber(por_voto_resumen[0]?.eur_voto, 2)} a year** on average; in the one that began in {por_voto_resumen[0]?.legislatura_ini}, €{formatNumber(por_voto_resumen[0]?.eur_voto_ini, 2)}. As two thirds are shared out by votes, the money per vote is similar for all parties with seats (between €{formatNumber(por_voto_resumen[0]?.min_voto, 2)} and €{formatNumber(por_voto_resumen[0]?.max_voto, 2)} in the latest term); the differences come from the third shared out by seats and from parties paid separately within a coalition.

<DataTable data={por_voto} rows=all>
    <Column id=familia title="Political family"/>
    <Column id=votos title="Votes for the Congress" fmt='#,##0'/>
    <Column id=escanos title="Seats" fmt='0'/>
    <Column id=meur_anual title="Grant per year (€M)" fmt='0.00'/>
    <Column id=eur_voto title="€ per vote and year" fmt='0.00' contentType=bar barColor="#93c5fd"/>
    <Column id=miles_eur_escano title="Thousand € per seat and year" fmt='0'/>
</DataTable>

<BarChart
    data={por_voto_legislaturas}
    x=legislatura
    y=eur_voto
    sort=false
    yFmt='0.00'
    yAxisTitle="€ per vote and year"
    title="State grant per vote and year, by parliamentary term ({por_voto_resumen[0]?.anio_base} euros)"
    subtitle="Own calculation. Parties with votes and a grant; terms of at least one year"
/>

## All public money, not just the State's

The State grant is only part of it. In its audit reports the Court of Audit adds up the grants from the regional governments and the contributions that groups in the Cortes, in the regional parliaments and in town and provincial councils make to their parties (in turn, public money the groups receive). In {totales_resumen[0]?.ultimo_anio}, the latest audited year, the {totales_resumen[0]?.formaciones} audited parties received €{formatNumber(totales_resumen[0]?.pub_meur, 0)} million ({totales_resumen[0]?.anio_base} euros) in ordinary public funding, **€{formatNumber(totales_resumen[0]?.pub_hab, 2)} per inhabitant**, against €{formatNumber(totales_resumen[0]?.pub_hab_2008, 2)} in 2008.

<BarChart
    data={traducir(origen_publico, 'origen')}
    x=anio_txt
    y=meur_real
    series=origen
    sort=false
    seriesColors={coloresOrigen}
    yFmt='0'
    yAxisTitle="Million euros"
    title="Ordinary public funding of political parties by source, million {totales_resumen[0]?.anio_base} euros"
    subtitle="Parties audited by the Court of Audit. In 2016 the State share includes election grants"
/>

<LineChart
    data={traducir(ingresos_hab, 'origen')}
    x=anio
    y=eur_hab
    series=origen
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="€ per inhabitant"
    title="Ordinary income of political parties per inhabitant, {totales_resumen[0]?.anio_base} euros"
/>

Election grants are separate: they depend on the electoral calendar. In 2019, with two general elections plus regional, municipal and European elections, they came to €{formatNumber(totales_resumen[0]?.electoral_2019, 0)} million ({totales_resumen[0]?.anio_base} euros).

<BarChart
    data={totales.filter(d => d.electoral_meur != null)}
    x=anio_txt
    y=electoral_meur
    sort=false
    yFmt='0'
    yAxisTitle="Million euros"
    title="Election grants received, million {totales_resumen[0]?.anio_base} euros"
    subtitle="2016 is not reported separately: the Court includes it in the State grant"
/>

## What members, office holders and donors contribute

The private income of the audited parties was €{formatNumber(totales_resumen[0]?.priv_meur, 0)} million ({totales_resumen[0]?.anio_base} euros) in {totales_resumen[0]?.ultimo_anio}. Since 2014 the Court has reported contributions from office holders (MPs, councillors or senior officials who hand part of their salary to the party) separately from membership fees; before, they were reported together. Donations, which Organic Law 3/2015 restricted to individuals and to €50,000 a year per donor, went from a peak of €{formatNumber(totales_resumen[0]?.don_max_0815, 1)} million in 2008-2015 to €{formatNumber(totales_resumen[0]?.don_ult, 1)} million in {totales_resumen[0]?.ultimo_anio}.

<BarChart
    data={traducir(origen_privado, 'origen')}
    x=anio_txt
    y=meur_real
    series=origen
    sort=false
    seriesColors={coloresPrivado}
    yFmt='0'
    yAxisTitle="Million euros"
    title="Private funding of political parties by source, million {totales_resumen[0]?.anio_base} euros"
    subtitle="2008-2013: contributions from office holders are included in membership fees"
/>

## How dependent are they on public money?

Own calculation based on the Court of Audit's reports: ordinary public funding divided by the sum of public and private funding (excluding election grants). For all audited parties together, public money has made up between {formatNumber(totales_resumen[0]?.dep_min, 0)} % and {formatNumber(totales_resumen[0]?.dep_max, 0)} % of their ordinary income every year since 2007. The table shows each party as audited by the Court in {totales_resumen[0]?.ultimo_anio} (those that received at least one million euros of public money).

<DataTable data={cuentas_ultimo} rows=all>
    <Column id=formacion title="Party"/>
    <Column id=pub_meur title="Public (€M)" fmt='0.00'/>
    <Column id=priv_meur title="Private (€M)" fmt='0.00'/>
    <Column id=dependencia title="% public" fmt='0' contentType=bar barColor="#93c5fd"/>
    <Column id=cuotas_meur title="Fees (€M)" fmt='0.00'/>
    <Column id=cargos_meur title="Office holders (€M)" fmt='0.00'/>
    <Column id=donaciones_miles title="Donations (thousand €)" fmt='0'/>
</DataTable>

<LineChart
    data={dependencia_serie}
    x=anio
    y=dependencia
    series=partido
    xFmt='0'
    yFmt='0'
    yAxisTitle="% of ordinary income"
    title="Share of public money in each party's ordinary income (%)"
    subtitle="Own calculation. For each party, its main audited organisation"
/>

## Bank debt

At the end of {totales_resumen[0]?.ultimo_anio}, the audited parties owed €{formatNumber(totales_resumen[0]?.deuda_meur, 0)} million ({totales_resumen[0]?.anio_base} euros) to credit institutions, the equivalent of **{formatNumber(totales_resumen[0]?.anios_deuda / (1 / 12), 1)} months of their ordinary income** (own calculation: bank debt divided by the year's public and private income). In 2011 it was €{formatNumber(totales_resumen[0]?.deuda_meur_2011, 0)} million and {formatNumber(totales_resumen[0]?.anios_deuda_2011 / (1 / 12), 1)} months. The 2014, 2015 and 2018 reports have no debt table.

<BarChart
    data={totales.filter(d => d.deuda_meur != null)}
    x=anio_txt
    y=deuda_meur
    sort=false
    yFmt='0'
    yAxisTitle="Million euros"
    title="Political parties' debt with credit institutions at year end, million {totales_resumen[0]?.anio_base} euros"
/>

<LineChart
    data={deuda_partidos}
    x=anio
    y=deuda_meur
    series=partido
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="Million euros"
    title="Debt with credit institutions by party, million {totales_resumen[0]?.anio_base} euros"
    subtitle="Parties with the most bank debt in the series"
/>

## Sources and notes

- **State grant:** quarterly resolutions of the Directorate-General for Internal Policy (Ministry of the Interior) published in the [Official State Gazette (BOE)](https://www.boe.es/buscar/boe.php), «subvenciones estatales anuales» for ordinary running costs and security costs, since 1995. They are downloaded with the BOE search engine and read from the text of each resolution; amounts in pesetas are converted to euros (166.386). Each amount is counted in the financial year it pays for. Errata corrections that change a few lines are discarded and, when a correction replaces the whole list, it replaces the original resolution. Free reuse with attribution.
- **Party accounts:** audit reports on the accounts of political parties by the [Court of Audit](https://www.tcu.es/es/buscador?busqueda=partidos%20pol%C3%ADticos), financial years 2007 to 2020 (the 2021-2022 report had not been published when this page was made). The annexes with the summary tables of public and private funding, election grants and borrowing are read. In 2016 the State grant includes election grants; since 2014 contributions from office holders are reported separately from fees. The audited parties change every year: totals cover all of them, not every registered party.
- **Votes and seats:** results of the elections to the Congress from the Ministry of the Interior, grouped by political family as in the rest of the website (Right and Centre are kept separate). When a party runs in coalition with another (UPN with the PP, Compromís with Podemos), its votes go with the coalition and its grant with its family, so it has no per-vote figure.
- **Inflation and population:** CPI deflator (INE) and resident population (INE).
- **Own calculations:** money per vote and per seat, share of public money and debt in months of income. Method, exclusions and limits in `docs/elaboracion-propia/partidos.md`.
- **Not included:** party foundations, the Court of Audit's penalties and the list of parties that do not file accounts (they are in the reports, but as text, not tables), and an international comparison: the party funding data from IDEA and GRECO describe rules, not comparable amounts.
