---
title: De que viven os partidos políticos
description: "Canto diñeiro público reciben os partidos españois do Estado, das comunidades e dos grupos parlamentarios, canto poñen os seus afiliados, cargos e doadores, canto lles deben aos bancos e canto cobra cada partido por voto e por escano, segundo o BOE e o Tribunal de Contas."
i18n_origen: 3fa1926dc80f
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
    const nombreOrigen = {
        'Estado': 'Estado',
        'Comunidades autónomas': 'Comunidades autónomas',
        'Grupos de las Cortes Generales': 'Grupos das Cortes Xerais',
        'Grupos de los parlamentos autonómicos': 'Grupos dos parlamentos autonómicos',
        'Grupos de los ayuntamientos y diputaciones': 'Grupos dos concellos e deputacións',
        'Otras subvenciones': 'Outras subvencións',
        'Cuotas de afiliados': 'Cotas de afiliados',
        'Aportaciones de cargos públicos': 'Achegas de cargos públicos',
        'Donaciones': 'Doazóns',
        'Otros ingresos privados': 'Outros ingresos privados',
        'Públicos': 'Públicos',
        'Privados': 'Privados'
    };
    const traducir = (filas, col) => (filas ?? []).map(d => ({...d, [col]: nombreOrigen[d[col]] ?? d[col]}));
    const coloresOrigen = {
        'Estado': '#1d4ed8',
        'Comunidades autónomas': '#0891b2',
        'Grupos das Cortes Xerais': '#7c3aed',
        'Grupos dos parlamentos autonómicos': '#c026d3',
        'Grupos dos concellos e deputacións': '#db2777',
        'Outras subvencións': '#94a3b8'
    };
    const coloresPrivado = {
        'Cotas de afiliados': '#16a34a',
        'Achegas de cargos públicos': '#ca8a04',
        'Doazóns': '#ea580c',
        'Outros ingresos privados': '#94a3b8'
    };
</script>

```sql anual
SELECT
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)'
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

# 💶 De que viven os partidos políticos

Os partidos españois financíanse sobre todo con diñeiro público: unha **subvención anual do Estado** que se reparte segundo os votos e escanos obtidos nas últimas eleccións ao Congreso (Lei orgánica 8/2007), subvencións das comunidades autónomas, achegas dos seus grupos parlamentarios e municipais e, nos anos de eleccións, subvencións polos gastos electorais. A iso súmanlles cotas de afiliados, achegas dos seus cargos públicos e doazóns. Esta páxina reúne o que o Ministerio do Interior publica no BOE cada trimestre e o que o Tribunal de Contas comproba nos seus informes anuais. Seguindo o principio desta web, as cifras van **descontada a inflación** (euros de {resumen[0]?.anio_base}) e, cando ten sentido, **por habitante**.

<Grid cols=4>
    <KpiCard
        title="Subvención estatal en {resumen[0]?.ultimo_anio}"
        value={resumen[0]?.hab}
        formattedValue="{formatNumber(resumen[0]?.hab, 2)} €"
        unit="por habitante"
        period="{formatNumber(resumen[0]?.meur_nominal, 1)} millóns de euros · {formatNumber(resumen[0]?.hab_0811, 2)} € por habitante en 2008-2011"
        source="BOE (Ministerio do Interior)"
        sparklineData={anual_completo.map(d => ({...d, y: d.subv_eur_hab_real}))}
    />
    <KpiCard
        title="Por voto, lexislatura de {por_voto_resumen[0]?.legislatura}"
        value={por_voto_resumen[0]?.eur_voto}
        formattedValue="{formatNumber(por_voto_resumen[0]?.eur_voto, 2)} €"
        unit="ao ano"
        period="fronte a {formatNumber(por_voto_resumen[0]?.eur_voto_ini, 2)} € na lexislatura de {por_voto_resumen[0]?.legislatura_ini} · elaboración propia"
        source="BOE e Interior"
        sparklineData={por_voto_legislaturas.map(d => ({...d, y: d.eur_voto}))}
    />
    <KpiCard
        title="Diñeiro público nos seus ingresos, {totales_resumen[0]?.ultimo_anio}"
        value={totales_resumen[0]?.dependencia}
        formattedValue="{formatNumber(totales_resumen[0]?.dependencia, 0)} %"
        period="dos ingresos ordinarios das {totales_resumen[0]?.formaciones} formacións fiscalizadas · elaboración propia"
        source="Tribunal de Contas"
        sparklineData={totales.map(d => ({...d, y: d.dependencia}))}
    />
    <KpiCard
        title="Débeda cos bancos, {totales_resumen[0]?.ultimo_anio}"
        value={totales_resumen[0]?.anios_deuda}
        formattedValue="{formatNumber(totales_resumen[0]?.anios_deuda / (1 / 12), 1)} meses"
        unit="de ingresos"
        period="{formatNumber(totales_resumen[0]?.deuda_meur, 0)} millóns de euros de {totales_resumen[0]?.anio_base} · {formatNumber(totales_resumen[0]?.anios_deuda_2011 / (1 / 12), 1)} meses en 2011"
        source="Tribunal de Contas"
        sparklineData={totales.filter(d => d.anios_ingresos_deuda != null).map(d => ({...d, y: d.anios_ingresos_deuda * 12}))}
    />
</Grid>

## Canto lles paga o Estado aos partidos cada ano?

A subvención estatal para gastos de funcionamento ordinario (e, desde 2007, unha segunda para gastos de seguridade) fíxase cada ano nos Orzamentos Xerais do Estado e abónase por trimestres aos partidos con escano no Congreso. En {resumen[0]?.ultimo_anio} foron {formatNumber(resumen[0]?.meur, 1)} millóns de euros, **{formatNumber(resumen[0]?.hab, 2)} € por habitante**. Entre 2008 e 2011 rondou os {formatNumber(resumen[0]?.meur_0811, 0)} millóns ao ano a prezos de hoxe ({formatNumber(resumen[0]?.hab_0811, 2)} € por habitante); tras o recorte de 2012 e 2013 e a conxelación posterior, descontada a inflación, a de {resumen[0]?.ultimo_anio} é o {formatNumber(resumen[0]?.meur / resumen[0]?.meur_0811 / 0.01, 0)} % daquela. Os anos con eleccións xerais poden saír máis altos ou máis baixos que os veciños porque o pagamento se suspende e se pon ao día despois.

<BarChart
    data={anual}
    x=anio_txt
    y=subv_eur_hab_real
    sort=false
    yFmt='0.00'
    yAxisTitle="€ por habitante"
    title="Subvención estatal aos partidos por habitante (euros de {resumen[0]?.anio_base})"
    subtitle="Funcionamento ordinario e seguridade, por exercicio"
/>

<LineChart
    data={anual}
    x=anio
    y=subv_meur_real
    xFmt='0'
    yFmt='0'
    yAxisTitle="Millóns de euros"
    title="Subvención estatal total, millóns de euros de {resumen[0]?.anio_base}"
/>

Faltan 2004 (só se publicou o primeiro trimestre), 2005 e a primeira metade de 2006: o Ministerio non publicou no BOE as resolucións deses trimestres. A serie comeza en {resumen[0]?.primer_anio}: as resolucións anteriores a 1995 só están en PDF.

## Canto recibe cada partido?

A subvención repártese entre os partidos con representación no Congreso: un terzo segundo os escanos e dous terzos segundo os votos das últimas eleccións xerais. As coalicións aparecen co nome de cada partido que cobra (o PSC á parte do PSOE; as formacións de Sumar ou de Unidas Podemos, cada unha polo seu lado).

<BarChart
    data={por_partido}
    x=partido
    y=meur_real
    swapXY=true
    yFmt='0.00'
    title="Subvención estatal por partido en {por_partido[0]?.anio}, millóns de euros"
/>

<BarChart
    data={por_familia_anual}
    x=anio_txt
    y=meur_real
    series=familia
    sort=false
    seriesColors={Object.fromEntries(colores_familia.map(d => [d.familia, d.color]))}
    yFmt='0'
    yAxisTitle="Millóns de euros"
    title="Subvención estatal por familia política, millóns de euros de {resumen[0]?.anio_base}"
    subtitle="Só anos cos catro trimestres publicados"
/>

## Canto cobra un partido por cada voto e cada escano?

Elaboración propia a partir do BOE e dos resultados das eleccións ao Congreso do Ministerio do Interior. Para cada lexislatura súmase o que cobrou cada familia política, pásase a euros de {por_voto_resumen[0]?.anio_base}, divídese entre os anos que durou e logo entre os votos e escanos que obtivo. Na lexislatura que comezou en {por_voto_resumen[0]?.legislatura}, cada voto supón **{formatNumber(por_voto_resumen[0]?.eur_voto, 2)} € ao ano** de media; na de {por_voto_resumen[0]?.legislatura_ini}, {formatNumber(por_voto_resumen[0]?.eur_voto_ini, 2)} €. Como dous terzos se reparten por votos, o diñeiro por voto é parecido para todos os partidos con escano (entre {formatNumber(por_voto_resumen[0]?.min_voto, 2)} e {formatNumber(por_voto_resumen[0]?.max_voto, 2)} € na última lexislatura); as diferenzas veñen do terzo que se reparte por escanos e dos partidos que cobran por separado dentro dunha coalición.

<DataTable data={por_voto} rows=all>
    <Column id=familia title="Familia política"/>
    <Column id=votos title="Votos ao Congreso" fmt='#,##0'/>
    <Column id=escanos title="Escanos" fmt='0'/>
    <Column id=meur_anual title="Subvención anual (M€)" fmt='0.00'/>
    <Column id=eur_voto title="€ por voto e ano" fmt='0.00' contentType=bar barColor="#93c5fd"/>
    <Column id=miles_eur_escano title="Miles de € por escano e ano" fmt='0'/>
</DataTable>

<BarChart
    data={por_voto_legislaturas}
    x=legislatura
    y=eur_voto
    sort=false
    yFmt='0.00'
    yAxisTitle="€ por voto e ano"
    title="Subvención estatal por voto e ano, por lexislatura (euros de {por_voto_resumen[0]?.anio_base})"
    subtitle="Elaboración propia. Partidos con votos e subvención; lexislaturas de polo menos un ano"
/>

## Todo o diñeiro público, non só o do Estado

A subvención estatal é só unha parte. O Tribunal de Contas suma, nos seus informes de fiscalización, as subvencións das comunidades autónomas e as achegas que os grupos das Cortes, dos parlamentos autonómicos e dos concellos e deputacións fan aos seus partidos (á súa vez, diñeiro público que reciben os grupos). En {totales_resumen[0]?.ultimo_anio}, último exercicio fiscalizado, as {totales_resumen[0]?.formaciones} formacións fiscalizadas recibiron {formatNumber(totales_resumen[0]?.pub_meur, 0)} millóns de euros de {totales_resumen[0]?.anio_base} de recursos públicos ordinarios, **{formatNumber(totales_resumen[0]?.pub_hab, 2)} € por habitante**, fronte a {formatNumber(totales_resumen[0]?.pub_hab_2008, 2)} € en 2008.

<BarChart
    data={traducir(origen_publico, 'origen')}
    x=anio_txt
    y=meur_real
    series=origen
    sort=false
    seriesColors={coloresOrigen}
    yFmt='0'
    yAxisTitle="Millóns de euros"
    title="Recursos públicos ordinarios dos partidos por orixe, millóns de euros de {totales_resumen[0]?.anio_base}"
    subtitle="Formacións fiscalizadas polo Tribunal de Contas. En 2016 a parte do Estado inclúe subvencións electorais"
/>

<LineChart
    data={traducir(ingresos_hab, 'origen')}
    x=anio
    y=eur_hab
    series=origen
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="€ por habitante"
    title="Ingresos ordinarios dos partidos por habitante, euros de {totales_resumen[0]?.anio_base}"
/>

As subvencións electorais van á parte: dependen do calendario. En 2019, con dúas eleccións xerais, autonómicas, municipais e europeas, sumaron {formatNumber(totales_resumen[0]?.electoral_2019, 0)} millóns de euros de {totales_resumen[0]?.anio_base}.

<BarChart
    data={totales.filter(d => d.electoral_meur != null)}
    x=anio_txt
    y=electoral_meur
    sort=false
    yFmt='0'
    yAxisTitle="Millóns de euros"
    title="Subvencións electorais percibidas, millóns de euros de {totales_resumen[0]?.anio_base}"
    subtitle="2016 non se publica á parte: o Tribunal inclúea na subvención estatal"
/>

## Canto poñen afiliados, cargos e doadores

Os ingresos privados das formacións fiscalizadas foron {formatNumber(totales_resumen[0]?.priv_meur, 0)} millóns de euros de {totales_resumen[0]?.anio_base} en {totales_resumen[0]?.ultimo_anio}. Desde 2014 o Tribunal separa as achegas dos cargos públicos (deputados, concelleiros ou altos cargos que lle entregan parte do soldo ao partido) das cotas dos afiliados; antes ían xuntas. As doazóns, que a Lei orgánica 3/2015 limitou a persoas físicas e a 50.000 euros ao ano por doador, pasaron dun máximo de {formatNumber(totales_resumen[0]?.don_max_0815, 1)} millóns en 2008-2015 a {formatNumber(totales_resumen[0]?.don_ult, 1)} millóns en {totales_resumen[0]?.ultimo_anio}.

<BarChart
    data={traducir(origen_privado, 'origen')}
    x=anio_txt
    y=meur_real
    series=origen
    sort=false
    seriesColors={coloresPrivado}
    yFmt='0'
    yAxisTitle="Millóns de euros"
    title="Recursos privados dos partidos por orixe, millóns de euros de {totales_resumen[0]?.anio_base}"
    subtitle="2008-2013: as achegas de cargos públicos van dentro das cotas"
/>

## Canto dependen do diñeiro público?

Elaboración propia a partir dos informes do Tribunal de Contas: recursos públicos ordinarios entre a suma de públicos e privados (sen as subvencións electorais). Para o conxunto das formacións fiscalizadas, o diñeiro público supuxo entre o {formatNumber(totales_resumen[0]?.dep_min, 0)} % e o {formatNumber(totales_resumen[0]?.dep_max, 0)} % dos seus ingresos ordinarios cada ano desde 2007. A táboa dá cada formación tal como a fiscaliza o Tribunal en {totales_resumen[0]?.ultimo_anio} (as que recibiron polo menos un millón de euros de diñeiro público).

<DataTable data={cuentas_ultimo} rows=all>
    <Column id=formacion title="Formación"/>
    <Column id=pub_meur title="Públicos (M€)" fmt='0.00'/>
    <Column id=priv_meur title="Privados (M€)" fmt='0.00'/>
    <Column id=dependencia title="% público" fmt='0' contentType=bar barColor="#93c5fd"/>
    <Column id=cuotas_meur title="Cotas (M€)" fmt='0.00'/>
    <Column id=cargos_meur title="Cargos (M€)" fmt='0.00'/>
    <Column id=donaciones_miles title="Doazóns (miles €)" fmt='0'/>
</DataTable>

<LineChart
    data={dependencia_serie}
    x=anio
    y=dependencia
    series=partido
    xFmt='0'
    yFmt='0'
    yAxisTitle="% dos ingresos ordinarios"
    title="Peso do diñeiro público nos ingresos ordinarios de cada partido (%)"
    subtitle="Elaboración propia. Cada partido, a súa formación principal fiscalizada"
/>

## Débeda cos bancos

Ao peche de {totales_resumen[0]?.ultimo_anio}, as formacións fiscalizadas debían {formatNumber(totales_resumen[0]?.deuda_meur, 0)} millóns de euros de {totales_resumen[0]?.anio_base} a entidades de crédito, o equivalente a **{formatNumber(totales_resumen[0]?.anios_deuda / (1 / 12), 1)} meses dos seus ingresos ordinarios** (elaboración propia: débeda bancaria entre ingresos públicos e privados do ano). En 2011 eran {formatNumber(totales_resumen[0]?.deuda_meur_2011, 0)} millóns e {formatNumber(totales_resumen[0]?.anios_deuda_2011 / (1 / 12), 1)} meses. Os informes de 2014, 2015 e 2018 non traen o cadro de débeda.

<BarChart
    data={totales.filter(d => d.deuda_meur != null)}
    x=anio_txt
    y=deuda_meur
    sort=false
    yFmt='0'
    yAxisTitle="Millóns de euros"
    title="Débeda dos partidos con entidades de crédito ao peche do ano, millóns de euros de {totales_resumen[0]?.anio_base}"
/>

<LineChart
    data={deuda_partidos}
    x=anio
    y=deuda_meur
    series=partido
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="Millóns de euros"
    title="Débeda con entidades de crédito por partido, millóns de euros de {totales_resumen[0]?.anio_base}"
    subtitle="Partidos con máis débeda bancaria na serie"
/>

## Fontes e notas

- **Subvención estatal:** resolucións trimestrais da Dirección Xeral de Política Interior (Ministerio do Interior) publicadas no [Boletín Oficial do Estado](https://www.boe.es/buscar/boe.php), «subvenciones estatales anuales» para gastos de funcionamento ordinario e de seguridade, desde 1995. Descárganse co buscador do BOE e lense do texto de cada resolución; as cantidades en pesetas pásanse a euros (166,386). Cada importe cóntase no ano do exercicio que paga. Descártanse as correccións de erratas que cambian unhas liñas e, cando unha corrección substitúe a listaxe enteira, substitúe a resolución orixinal. Reutilización libre citando a fonte.
- **Contas dos partidos:** informes de fiscalización dos estados contables dos partidos políticos do [Tribunal de Contas](https://www.tcu.es/es/buscador?busqueda=partidos%20pol%C3%ADticos), exercicios 2007 a 2020 (o informe de 2021-2022 non se publicara ao facer esta páxina). Lense os anexos cos cadros resumo de recursos públicos, privados, subvencións electorais e endebedamento. En 2016 a subvención estatal inclúe as electorais; desde 2014 as achegas de cargos públicos van á parte das cotas. As formacións fiscalizadas cambian cada ano: os totais cobren todas elas, non todos os partidos inscritos.
- **Votos e escanos:** resultados das eleccións ao Congreso do Ministerio do Interior, agrupados por familia política como no resto da web (Dereita e Centro van por separado). Cando un partido concorre en coalición con outro (UPN co PP, Compromís con Podemos), os seus votos van coa coalición e a súa subvención coa súa familia, polo que non ten cifra por voto.
- **Inflación e poboación:** deflactor do IPC (INE) e poboación residente (INE).
- **Elaboración propia:** diñeiro por voto e por escano, peso do diñeiro público e débeda en meses de ingresos. Método, exclusións e límites en `docs/elaboracion-propia/partidos.md`.
- **Non incluído:** as fundacións dos partidos, as sancións do Tribunal de Contas e a lista de formacións que non renden contas (están nos informes, pero en texto, non en cadros), e unha comparación internacional: os datos de financiamento de partidos de IDEA e do GRECO describen regras, non importes comparables.
