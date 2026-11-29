---
title: Zertatik bizi dira alderdi politikoak
description: "Zenbat diru publiko jasotzen duten Espainiako alderdiek Estatutik, erkidegoetatik eta talde parlamentarioetatik, zenbat jartzen duten afiliatuek, kargudunek eta emaileek, zenbat zor dieten bankuei eta zenbat kobratzen duen alderdi bakoitzak boto eta eserleku bakoitzeko, BOEren eta Kontuen Auzitegiaren arabera."
i18n_origen: 3fa1926dc80f
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    const nombreOrigen = {
        'Estado': 'Estatua',
        'Comunidades autónomas': 'Autonomia erkidegoak',
        'Grupos de las Cortes Generales': 'Gorte Nagusietako taldeak',
        'Grupos de los parlamentos autonómicos': 'Legebiltzar autonomikoetako taldeak',
        'Grupos de los ayuntamientos y diputaciones': 'Udal eta diputazioetako taldeak',
        'Otras subvenciones': 'Beste diru-laguntza batzuk',
        'Cuotas de afiliados': 'Afiliatuen kuotak',
        'Aportaciones de cargos públicos': 'Kargu publikoen ekarpenak',
        'Donaciones': 'Dohaintzak',
        'Otros ingresos privados': 'Beste diru-sarrera pribatu batzuk',
        'Públicos': 'Publikoak',
        'Privados': 'Pribatuak'
    };
    const traducir = (filas, col) => (filas ?? []).map(d => ({...d, [col]: nombreOrigen[d[col]] ?? d[col]}));
    const coloresOrigen = {
        'Estatua': '#1d4ed8',
        'Autonomia erkidegoak': '#0891b2',
        'Gorte Nagusietako taldeak': '#7c3aed',
        'Legebiltzar autonomikoetako taldeak': '#c026d3',
        'Udal eta diputazioetako taldeak': '#db2777',
        'Beste diru-laguntza batzuk': '#94a3b8'
    };
    const coloresPrivado = {
        'Afiliatuen kuotak': '#16a34a',
        'Kargu publikoen ekarpenak': '#ca8a04',
        'Dohaintzak': '#ea580c',
        'Beste diru-sarrera pribatu batzuk': '#94a3b8'
    };
</script>

```sql anual
SELECT
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (osatu gabea)'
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

# 💶 Zertatik bizi dira alderdi politikoak

Espainiako alderdiak batez ere diru publikoarekin finantzatzen dira: **Estatuaren urteko diru-laguntza** bat, Kongresurako azken hauteskundeetan lortutako boto eta eserlekuen arabera banatzen dena (8/2007 Lege Organikoa), autonomia erkidegoen diru-laguntzak, beren talde parlamentario eta udal taldeen ekarpenak eta, hauteskunde urteetan, hauteskunde gastuetarako diru-laguntzak. Horri gehitzen zaizkio afiliatuen kuotak, kargu publikoen ekarpenak eta dohaintzak. Orri honek biltzen ditu Barne Ministerioak hiruhileko bakoitzean BOEn argitaratzen duena eta Kontuen Auzitegiak bere urteko txostenetan egiaztatzen duena. Webgune honen printzipioari jarraituz, zifrak **inflazioa kenduta** daude ({resumen[0]?.anio_base}ko eurotan) eta, zentzua duenean, **biztanleko**.

<Grid cols=4>
    <KpiCard
        title="Estatuaren diru-laguntza, {resumen[0]?.ultimo_anio}"
        value={resumen[0]?.hab}
        formattedValue="{formatNumber(resumen[0]?.hab, 2)} €"
        unit="biztanleko"
        period="{formatNumber(resumen[0]?.meur_nominal, 1)} milioi euro · {formatNumber(resumen[0]?.hab_0811, 2)} € biztanleko 2008-2011n"
        source="BOE (Barne Ministerioa)"
        sparklineData={anual_completo.map(d => ({...d, y: d.subv_eur_hab_real}))}
    />
    <KpiCard
        title="Botoko, {por_voto_resumen[0]?.legislatura}ko legegintzaldia"
        value={por_voto_resumen[0]?.eur_voto}
        formattedValue="{formatNumber(por_voto_resumen[0]?.eur_voto, 2)} €"
        unit="urtean"
        period="{formatNumber(por_voto_resumen[0]?.eur_voto_ini, 2)} € {por_voto_resumen[0]?.legislatura_ini}ko legegintzaldian · elaborazio propioa"
        source="BOE eta Barne Ministerioa"
        sparklineData={por_voto_legislaturas.map(d => ({...d, y: d.eur_voto}))}
    />
    <KpiCard
        title="Diru publikoa diru-sarreretan, {totales_resumen[0]?.ultimo_anio}"
        value={totales_resumen[0]?.dependencia}
        formattedValue="{formatNumber(totales_resumen[0]?.dependencia, 0)} %"
        period="fiskalizatutako {totales_resumen[0]?.formaciones} formazioen diru-sarrera arruntena · elaborazio propioa"
        source="Kontuen Auzitegia"
        sparklineData={totales.map(d => ({...d, y: d.dependencia}))}
    />
    <KpiCard
        title="Bankuekiko zorra, {totales_resumen[0]?.ultimo_anio}"
        value={totales_resumen[0]?.anios_deuda}
        formattedValue="{formatNumber(totales_resumen[0]?.anios_deuda / (1 / 12), 1)} hilabete"
        unit="diru-sarrerena"
        period="{formatNumber(totales_resumen[0]?.deuda_meur, 0)} milioi euro ({totales_resumen[0]?.anio_base}) · {formatNumber(totales_resumen[0]?.anios_deuda_2011 / (1 / 12), 1)} hilabete 2011n"
        source="Kontuen Auzitegia"
        sparklineData={totales.filter(d => d.anios_ingresos_deuda != null).map(d => ({...d, y: d.anios_ingresos_deuda * 12}))}
    />
</Grid>

## Zenbat ordaintzen die Estatuak alderdiei urtero?

Funtzionamendu arrunteko gastuetarako Estatuaren diru-laguntza (eta, 2007tik, segurtasun gastuetarako bigarren bat) urtero finkatzen da Estatuaren Aurrekontu Orokorretan, eta hiruhilekoka ordaintzen zaie Kongresuan eserlekua duten alderdiei. {resumen[0]?.ultimo_anio}an {formatNumber(resumen[0]?.meur, 1)} milioi euro izan ziren, **{formatNumber(resumen[0]?.hab, 2)} € biztanleko**. 2008tik 2011ra urtean {formatNumber(resumen[0]?.meur_0811, 0)} milioi ingurukoa izan zen gaurko prezioetan ({formatNumber(resumen[0]?.hab_0811, 2)} € biztanleko); 2012ko eta 2013ko murrizketaren eta ondorengo izozketaren ondoren, inflazioa kenduta, {resumen[0]?.ultimo_anio}koa haren % {formatNumber(resumen[0]?.meur / resumen[0]?.meur_0811 / 0.01, 0)} da. Hauteskunde orokorrak dituzten urteak inguruko urteak baino altuagoak edo baxuagoak izan daitezke, ordainketa eten eta gero eguneratzen delako.

<BarChart
    data={anual}
    x=anio_txt
    y=subv_eur_hab_real
    sort=false
    yFmt='0.00'
    yAxisTitle="€ biztanleko"
    title="Estatuaren diru-laguntza alderdiei biztanleko ({resumen[0]?.anio_base}ko eurotan)"
    subtitle="Funtzionamendu arrunta eta segurtasuna, ekitaldika"
/>

<LineChart
    data={anual}
    x=anio
    y=subv_meur_real
    xFmt='0'
    yFmt='0'
    yAxisTitle="Milioi euro"
    title="Estatuaren diru-laguntza guztira, {resumen[0]?.anio_base}ko milioi eurotan"
/>

Falta dira 2004 (lehen hiruhilekoa bakarrik argitaratu zen), 2005 eta 2006ko lehen erdia: Ministerioak ez zituen BOEn argitaratu hiruhileko horietako ebazpenak. Seriea {resumen[0]?.primer_anio}an hasten da: 1995 aurreko ebazpenak PDFn bakarrik daude.

## Zenbat jasotzen du alderdi bakoitzak?

Diru-laguntza Kongresuan ordezkaritza duten alderdien artean banatzen da: herena eserlekuen arabera eta bi heren azken hauteskunde orokorretako botoen arabera. Koalizioak kobratzen duen alderdi bakoitzaren izenarekin agertzen dira (PSC PSOEtik bereizita; Sumar edo Unidas Podemoseko formazioak, bakoitza bere aldetik).

<BarChart
    data={por_partido}
    x=partido
    y=meur_real
    swapXY=true
    yFmt='0.00'
    title="Estatuaren diru-laguntza alderdika, {por_partido[0]?.anio}, milioi euro"
/>

<BarChart
    data={por_familia_anual}
    x=anio_txt
    y=meur_real
    series=familia
    sort=false
    seriesColors={Object.fromEntries(colores_familia.map(d => [d.familia, d.color]))}
    yFmt='0'
    yAxisTitle="Milioi euro"
    title="Estatuaren diru-laguntza familia politikoka, {resumen[0]?.anio_base}ko milioi eurotan"
    subtitle="Lau hiruhilekoak argitaratuta dituzten urteak bakarrik"
/>

## Zenbat kobratzen du alderdi batek boto eta eserleku bakoitzeko?

Elaborazio propioa, BOEtik eta Barne Ministerioaren Kongresurako hauteskundeen emaitzetatik abiatuta. Legegintzaldi bakoitzean familia politiko bakoitzak kobratutakoa batzen da, {por_voto_resumen[0]?.anio_base}ko eurotara pasatzen da, iraun zituen urteen artean zatitzen da eta gero lortutako boto eta eserlekuen artean. {por_voto_resumen[0]?.legislatura}an hasitako legegintzaldian, boto bakoitzak **{formatNumber(por_voto_resumen[0]?.eur_voto, 2)} € urtean** ematen ditu batez beste; {por_voto_resumen[0]?.legislatura_ini}koan, {formatNumber(por_voto_resumen[0]?.eur_voto_ini, 2)} €. Bi heren botoen arabera banatzen direnez, botoko dirua antzekoa da eserlekua duten alderdi guztientzat ({formatNumber(por_voto_resumen[0]?.min_voto, 2)} eta {formatNumber(por_voto_resumen[0]?.max_voto, 2)} € artean azken legegintzaldian); aldeak eserlekuen arabera banatzen den herenetik eta koalizio baten barruan bereizita kobratzen duten alderdietatik datoz.

<DataTable data={por_voto} rows=all>
    <Column id=familia title="Familia politikoa"/>
    <Column id=votos title="Kongresurako botoak" fmt='#,##0'/>
    <Column id=escanos title="Eserlekuak" fmt='0'/>
    <Column id=meur_anual title="Urteko diru-laguntza (M€)" fmt='0.00'/>
    <Column id=eur_voto title="€ botoko eta urteko" fmt='0.00' contentType=bar barColor="#93c5fd"/>
    <Column id=miles_eur_escano title="Mila € eserlekuko eta urteko" fmt='0'/>
</DataTable>

<BarChart
    data={por_voto_legislaturas}
    x=legislatura
    y=eur_voto
    sort=false
    yFmt='0.00'
    yAxisTitle="€ botoko eta urteko"
    title="Estatuaren diru-laguntza botoko eta urteko, legegintzaldika ({por_voto_resumen[0]?.anio_base}ko eurotan)"
    subtitle="Elaborazio propioa. Botoak eta diru-laguntza dituzten alderdiak; gutxienez urtebeteko legegintzaldiak"
/>

## Diru publiko guztia, ez Estatuarena bakarrik

Estatuaren diru-laguntza zati bat besterik ez da. Kontuen Auzitegiak, bere fiskalizazio txostenetan, autonomia erkidegoen diru-laguntzak eta Gorteetako, legebiltzar autonomikoetako eta udal eta diputazioetako taldeek beren alderdiei egiten dizkieten ekarpenak batzen ditu (aldi berean, taldeek jasotzen duten diru publikoa). {totales_resumen[0]?.ultimo_anio}an, fiskalizatutako azken ekitaldian, fiskalizatutako {totales_resumen[0]?.formaciones} formazioek {formatNumber(totales_resumen[0]?.pub_meur, 0)} milioi euro jaso zituzten ({totales_resumen[0]?.anio_base}ko eurotan) baliabide publiko arruntetan, **{formatNumber(totales_resumen[0]?.pub_hab, 2)} € biztanleko**; 2008an, {formatNumber(totales_resumen[0]?.pub_hab_2008, 2)} €.

<BarChart
    data={traducir(origen_publico, 'origen')}
    x=anio_txt
    y=meur_real
    series=origen
    sort=false
    seriesColors={coloresOrigen}
    yFmt='0'
    yAxisTitle="Milioi euro"
    title="Alderdien baliabide publiko arruntak jatorriaren arabera, {totales_resumen[0]?.anio_base}ko milioi eurotan"
    subtitle="Kontuen Auzitegiak fiskalizatutako formazioak. 2016an Estatuaren zatiak hauteskunde diru-laguntzak barne hartzen ditu"
/>

<LineChart
    data={traducir(ingresos_hab, 'origen')}
    x=anio
    y=eur_hab
    series=origen
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="€ biztanleko"
    title="Alderdien diru-sarrera arruntak biztanleko, {totales_resumen[0]?.anio_base}ko eurotan"
/>

Hauteskunde diru-laguntzak aparte doaz: hauteskunde egutegiaren mende daude. 2019an, bi hauteskunde orokor, autonomikoak, udalekoak eta europarrak izan zirenean, {formatNumber(totales_resumen[0]?.electoral_2019, 0)} milioi euro izan ziren ({totales_resumen[0]?.anio_base}ko eurotan).

<BarChart
    data={totales.filter(d => d.electoral_meur != null)}
    x=anio_txt
    y=electoral_meur
    sort=false
    yFmt='0'
    yAxisTitle="Milioi euro"
    title="Jasotako hauteskunde diru-laguntzak, {totales_resumen[0]?.anio_base}ko milioi eurotan"
    subtitle="2016koa ez da aparte argitaratzen: Auzitegiak Estatuaren diru-laguntzan sartzen du"
/>

## Zenbat jartzen dute afiliatuek, kargudunek eta emaileek

Fiskalizatutako formazioen diru-sarrera pribatuak {formatNumber(totales_resumen[0]?.priv_meur, 0)} milioi euro izan ziren ({totales_resumen[0]?.anio_base}ko eurotan) {totales_resumen[0]?.ultimo_anio}an. 2014tik Auzitegiak bereizten ditu kargu publikoen ekarpenak (soldataren zati bat alderdiari ematen dioten diputatuak, zinegotziak edo goi karguak) eta afiliatuen kuotak; lehen batera zihoazen. Dohaintzak, 3/2015 Lege Organikoak pertsona fisikoetara eta emaile bakoitzeko urtean 50.000 eurora mugatu zituenak, 2008-2015eko gehienezko {formatNumber(totales_resumen[0]?.don_max_0815, 1)} milioitik {totales_resumen[0]?.ultimo_anio}ko {formatNumber(totales_resumen[0]?.don_ult, 1)} milioira pasatu ziren.

<BarChart
    data={traducir(origen_privado, 'origen')}
    x=anio_txt
    y=meur_real
    series=origen
    sort=false
    seriesColors={coloresPrivado}
    yFmt='0'
    yAxisTitle="Milioi euro"
    title="Alderdien baliabide pribatuak jatorriaren arabera, {totales_resumen[0]?.anio_base}ko milioi eurotan"
    subtitle="2008-2013: kargu publikoen ekarpenak kuotetan sartuta daude"
/>

## Zenbateraino daude diru publikoaren mende?

Elaborazio propioa, Kontuen Auzitegiaren txostenetatik abiatuta: baliabide publiko arruntak zati publikoen eta pribatuen batura (hauteskunde diru-laguntzak kanpo). Fiskalizatutako formazio guztiak batera hartuta, diru publikoa beren diru-sarrera arrunten % {formatNumber(totales_resumen[0]?.dep_min, 0)} eta % {formatNumber(totales_resumen[0]?.dep_max, 0)} artean izan da urtero 2007tik. Taulak formazio bakoitza ematen du Auzitegiak {totales_resumen[0]?.ultimo_anio}an fiskalizatu zuen bezala (gutxienez milioi bat euro diru publiko jaso zutenak).

<DataTable data={cuentas_ultimo} rows=all>
    <Column id=formacion title="Formazioa"/>
    <Column id=pub_meur title="Publikoak (M€)" fmt='0.00'/>
    <Column id=priv_meur title="Pribatuak (M€)" fmt='0.00'/>
    <Column id=dependencia title="% publikoa" fmt='0' contentType=bar barColor="#93c5fd"/>
    <Column id=cuotas_meur title="Kuotak (M€)" fmt='0.00'/>
    <Column id=cargos_meur title="Kargudunak (M€)" fmt='0.00'/>
    <Column id=donaciones_miles title="Dohaintzak (mila €)" fmt='0'/>
</DataTable>

<LineChart
    data={dependencia_serie}
    x=anio
    y=dependencia
    series=partido
    xFmt='0'
    yFmt='0'
    yAxisTitle="Diru-sarrera arrunten %"
    title="Diru publikoaren pisua alderdi bakoitzaren diru-sarrera arruntetan (%)"
    subtitle="Elaborazio propioa. Alderdi bakoitzeko, fiskalizatutako formazio nagusia"
/>

## Bankuekiko zorra

{totales_resumen[0]?.ultimo_anio}ko itxieran, fiskalizatutako formazioek {formatNumber(totales_resumen[0]?.deuda_meur, 0)} milioi euro zor zizkieten kreditu-erakundeei ({totales_resumen[0]?.anio_base}ko eurotan), **beren diru-sarrera arrunten {formatNumber(totales_resumen[0]?.anios_deuda / (1 / 12), 1)} hilabeteren** baliokidea (elaborazio propioa: banku-zorra zati urteko diru-sarrera publiko eta pribatuak). 2011n {formatNumber(totales_resumen[0]?.deuda_meur_2011, 0)} milioi eta {formatNumber(totales_resumen[0]?.anios_deuda_2011 / (1 / 12), 1)} hilabete ziren. 2014ko, 2015eko eta 2018ko txostenek ez dute zorraren koadroa.

<BarChart
    data={totales.filter(d => d.deuda_meur != null)}
    x=anio_txt
    y=deuda_meur
    sort=false
    yFmt='0'
    yAxisTitle="Milioi euro"
    title="Alderdien zorra kreditu-erakundeekin urte amaieran, {totales_resumen[0]?.anio_base}ko milioi eurotan"
/>

<LineChart
    data={deuda_partidos}
    x=anio
    y=deuda_meur
    series=partido
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="Milioi euro"
    title="Kreditu-erakundeekiko zorra alderdika, {totales_resumen[0]?.anio_base}ko milioi eurotan"
    subtitle="Seriean banku-zor handiena duten alderdiak"
/>

## Iturriak eta oharrak

- **Estatuaren diru-laguntza:** Barne Politikako Zuzendaritza Nagusiaren (Barne Ministerioa) hiruhileko ebazpenak, [Estatuko Aldizkari Ofizialean](https://www.boe.es/buscar/boe.php) argitaratuak, «subvenciones estatales anuales» funtzionamendu arrunteko eta segurtasuneko gastuetarako, 1995etik. BOEren bilatzailearekin deskargatzen dira eta ebazpen bakoitzaren testutik irakurtzen dira; pezetako zenbatekoak eurotara pasatzen dira (166,386). Zenbateko bakoitza ordaintzen duen ekitaldiaren urtean zenbatzen da. Lerro batzuk aldatzen dituzten akats-zuzenketak baztertzen dira eta, zuzenketa batek zerrenda osoa ordezten duenean, jatorrizko ebazpena ordezten du. Berrerabilpen librea, iturria aipatuta.
- **Alderdien kontuak:** alderdi politikoen kontabilitate-egoeren fiskalizazio txostenak, [Kontuen Auzitegia](https://www.tcu.es/es/buscador?busqueda=partidos%20pol%C3%ADticos), 2007tik 2020ra bitarteko ekitaldiak (2021-2022ko txostena ez zegoen argitaratuta orri hau egin zenean). Baliabide publiko eta pribatuen, hauteskunde diru-laguntzen eta zorpetzearen laburpen-koadroak dituzten eranskinak irakurtzen dira. 2016an Estatuaren diru-laguntzak hauteskundekoak barne hartzen ditu; 2014tik kargu publikoen ekarpenak kuotetatik bereizita doaz. Fiskalizatutako formazioak urtero aldatzen dira: guztizkoek horiek guztiak hartzen dituzte, ez inskribatutako alderdi guztiak.
- **Botoak eta eserlekuak:** Barne Ministerioaren Kongresurako hauteskundeen emaitzak, familia politikoka taldekatuta webgunearen gainerakoan bezala (Eskuina eta Zentroa bereizita). Alderdi bat beste batekin koalizioan aurkezten denean (UPN PPrekin, Compromís Podemosekin), bere botoak koalizioarekin doaz eta bere diru-laguntza bere familiarekin; beraz, ez du botoko zifrarik.
- **Inflazioa eta biztanleria:** KPIaren deflatorea (INE) eta biztanleria egoiliarra (INE).
- **Elaborazio propioa:** botoko eta eserlekuko dirua, diru publikoaren pisua eta zorra diru-sarrera hilabetetan. Metodoa, bazterketak eta mugak: `docs/elaboracion-propia/partidos.md`.
- **Ez dago sartuta:** alderdien fundazioak, Kontuen Auzitegiaren zigorrak eta kontuak ematen ez dituzten formazioen zerrenda (txostenetan daude, baina testuan, ez koadroetan), eta nazioarteko konparazio bat: IDEAren eta GRECOren alderdien finantzaketari buruzko datuek arauak deskribatzen dituzte, ez zenbateko konparagarriak.
