---
title: De qué viven los partidos políticos
description: "Cuánto dinero público reciben los partidos españoles del Estado, de las comunidades y de los grupos parlamentarios, cuánto ponen sus afiliados, cargos y donantes, cuánto deben a los bancos y cuánto cobra cada partido por voto y por escaño, según el BOE y el Tribunal de Cuentas."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
    const coloresOrigen = {
        'Estado': '#1d4ed8',
        'Comunidades autónomas': '#0891b2',
        'Grupos de las Cortes Generales': '#7c3aed',
        'Grupos de los parlamentos autonómicos': '#c026d3',
        'Grupos de los ayuntamientos y diputaciones': '#db2777',
        'Otras subvenciones': '#94a3b8'
    };
    const coloresPrivado = {
        'Cuotas de afiliados': '#16a34a',
        'Aportaciones de cargos públicos': '#ca8a04',
        'Donaciones': '#ea580c',
        'Otros ingresos privados': '#94a3b8'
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

# 💶 De qué viven los partidos políticos

Los partidos españoles se financian sobre todo con dinero público: una **subvención anual del Estado** que se reparte según los votos y escaños obtenidos en las últimas elecciones al Congreso (Ley Orgánica 8/2007), subvenciones de las comunidades autónomas, aportaciones de sus grupos parlamentarios y municipales y, en los años de elecciones, subvenciones por los gastos electorales. A eso suman cuotas de afiliados, aportaciones de sus cargos públicos y donaciones. Esta página reúne lo que el Ministerio del Interior publica en el BOE cada trimestre y lo que el Tribunal de Cuentas comprueba en sus informes anuales. Siguiendo el principio de esta web, las cifras van **descontada la inflación** (euros de {resumen[0]?.anio_base}) y, cuando tiene sentido, **por habitante**.

<Grid cols=4>
    <KpiCard
        title="Subvención estatal en {resumen[0]?.ultimo_anio}"
        value={resumen[0]?.hab}
        formattedValue="{formatNumber(resumen[0]?.hab, 2)} €"
        unit="por habitante"
        period="{formatNumber(resumen[0]?.meur_nominal, 1)} millones de euros · {formatNumber(resumen[0]?.hab_0811, 2)} € por habitante en 2008-2011"
        source="BOE (Ministerio del Interior)"
        sparklineData={anual_completo.map(d => ({...d, y: d.subv_eur_hab_real}))}
    />
    <KpiCard
        title="Por voto, legislatura de {por_voto_resumen[0]?.legislatura}"
        value={por_voto_resumen[0]?.eur_voto}
        formattedValue="{formatNumber(por_voto_resumen[0]?.eur_voto, 2)} €"
        unit="al año"
        period="frente a {formatNumber(por_voto_resumen[0]?.eur_voto_ini, 2)} € en la legislatura de {por_voto_resumen[0]?.legislatura_ini} · elaboración propia"
        source="BOE e Interior"
        sparklineData={por_voto_legislaturas.map(d => ({...d, y: d.eur_voto}))}
    />
    <KpiCard
        title="Dinero público en sus ingresos, {totales_resumen[0]?.ultimo_anio}"
        value={totales_resumen[0]?.dependencia}
        formattedValue="{formatNumber(totales_resumen[0]?.dependencia, 0)} %"
        period="de los ingresos ordinarios de las {totales_resumen[0]?.formaciones} formaciones fiscalizadas · elaboración propia"
        source="Tribunal de Cuentas"
        sparklineData={totales.map(d => ({...d, y: d.dependencia}))}
    />
    <KpiCard
        title="Deuda con los bancos, {totales_resumen[0]?.ultimo_anio}"
        value={totales_resumen[0]?.anios_deuda}
        formattedValue="{formatNumber(totales_resumen[0]?.anios_deuda / (1 / 12), 1)} meses"
        unit="de ingresos"
        period="{formatNumber(totales_resumen[0]?.deuda_meur, 0)} millones de euros de {totales_resumen[0]?.anio_base} · {formatNumber(totales_resumen[0]?.anios_deuda_2011 / (1 / 12), 1)} meses en 2011"
        source="Tribunal de Cuentas"
        sparklineData={totales.filter(d => d.anios_ingresos_deuda != null).map(d => ({...d, y: d.anios_ingresos_deuda * 12}))}
    />
</Grid>

## ¿Cuánto paga el Estado a los partidos cada año?

La subvención estatal para gastos de funcionamiento ordinario (y, desde 2007, una segunda para gastos de seguridad) se fija cada año en los Presupuestos Generales del Estado y se abona por trimestres a los partidos con escaño en el Congreso. En {resumen[0]?.ultimo_anio} fueron {formatNumber(resumen[0]?.meur, 1)} millones de euros, **{formatNumber(resumen[0]?.hab, 2)} € por habitante**. Entre 2008 y 2011 rondó los {formatNumber(resumen[0]?.meur_0811, 0)} millones al año a precios de hoy ({formatNumber(resumen[0]?.hab_0811, 2)} € por habitante); tras el recorte de 2012 y 2013 y la congelación posterior, descontada la inflación, la de {resumen[0]?.ultimo_anio} es el {formatNumber(resumen[0]?.meur / resumen[0]?.meur_0811 / 0.01, 0)} % de aquella. Los años con elecciones generales pueden salir más altos o más bajos que sus vecinos porque el pago se suspende y se pone al día después.

<BarChart
    data={anual}
    x=anio_txt
    y=subv_eur_hab_real
    sort=false
    yFmt='0.00'
    yAxisTitle="€ por habitante"
    title="Subvención estatal a los partidos por habitante (euros de {resumen[0]?.anio_base})"
    subtitle="Funcionamiento ordinario y seguridad, por ejercicio"
/>

<LineChart
    data={anual}
    x=anio
    y=subv_meur_real
    xFmt='0'
    yFmt='0'
    yAxisTitle="Millones de euros"
    title="Subvención estatal total, millones de euros de {resumen[0]?.anio_base}"
/>

Faltan 2004 (solo se publicó el primer trimestre), 2005 y la primera mitad de 2006: el Ministerio no publicó en el BOE las resoluciones de esos trimestres. La serie empieza en {resumen[0]?.primer_anio}: las resoluciones anteriores a 1995 solo están en PDF.

## ¿Cuánto recibe cada partido?

La subvención se reparte entre los partidos con representación en el Congreso: un tercio según los escaños y dos tercios según los votos de las últimas elecciones generales. Las coaliciones aparecen con el nombre de cada partido que cobra (el PSC aparte del PSOE; las formaciones que forman parte de Sumar o de Unidas Podemos, cada una por su lado).

<BarChart
    data={por_partido}
    x=partido
    y=meur_real
    swapXY=true
    yFmt='0.00'
    title="Subvención estatal por partido en {por_partido[0]?.anio}, millones de euros"
/>

<BarChart
    data={por_familia_anual}
    x=anio_txt
    y=meur_real
    series=familia
    sort=false
    seriesColors={Object.fromEntries(colores_familia.map(d => [d.familia, d.color]))}
    yFmt='0'
    yAxisTitle="Millones de euros"
    title="Subvención estatal por familia política, millones de euros de {resumen[0]?.anio_base}"
    subtitle="Solo años con los cuatro trimestres publicados"
/>

## ¿Cuánto cobra un partido por cada voto y cada escaño?

Elaboración propia a partir del BOE y de los resultados de las elecciones al Congreso del Ministerio del Interior. Para cada legislatura se suma lo que cobró cada familia política, se pasa a euros de {por_voto_resumen[0]?.anio_base}, se divide entre los años que duró y luego entre los votos y escaños que obtuvo. En la legislatura que empezó en {por_voto_resumen[0]?.legislatura}, cada voto supone **{formatNumber(por_voto_resumen[0]?.eur_voto, 2)} € al año** de media; en la de {por_voto_resumen[0]?.legislatura_ini}, {formatNumber(por_voto_resumen[0]?.eur_voto_ini, 2)} €. Como dos tercios se reparten por votos, el dinero por voto es parecido para todos los partidos con escaño (entre {formatNumber(por_voto_resumen[0]?.min_voto, 2)} y {formatNumber(por_voto_resumen[0]?.max_voto, 2)} € en la última legislatura); las diferencias vienen del tercio que se reparte por escaños y de los partidos que cobran por separado dentro de una coalición.

<DataTable data={por_voto} rows=all>
    <Column id=familia title="Familia política"/>
    <Column id=votos title="Votos al Congreso" fmt='#,##0'/>
    <Column id=escanos title="Escaños" fmt='0'/>
    <Column id=meur_anual title="Subvención al año (M€)" fmt='0.00'/>
    <Column id=eur_voto title="€ por voto y año" fmt='0.00' contentType=bar barColor="#93c5fd"/>
    <Column id=miles_eur_escano title="Miles de € por escaño y año" fmt='0'/>
</DataTable>

<BarChart
    data={por_voto_legislaturas}
    x=legislatura
    y=eur_voto
    sort=false
    yFmt='0.00'
    yAxisTitle="€ por voto y año"
    title="Subvención estatal por voto y año, por legislatura (euros de {por_voto_resumen[0]?.anio_base})"
    subtitle="Elaboración propia. Partidos con votos y subvención; legislaturas de al menos un año"
/>

## Todo el dinero público, no solo el del Estado

La subvención estatal es solo una parte. El Tribunal de Cuentas suma, en sus informes de fiscalización, las subvenciones de las comunidades autónomas y las aportaciones que los grupos de las Cortes, de los parlamentos autonómicos y de los ayuntamientos y diputaciones hacen a sus partidos (a su vez, dinero público que reciben los grupos). En {totales_resumen[0]?.ultimo_anio}, último ejercicio fiscalizado, las {totales_resumen[0]?.formaciones} formaciones fiscalizadas recibieron {formatNumber(totales_resumen[0]?.pub_meur, 0)} millones de euros de {totales_resumen[0]?.anio_base} de recursos públicos ordinarios, **{formatNumber(totales_resumen[0]?.pub_hab, 2)} € por habitante**, frente a {formatNumber(totales_resumen[0]?.pub_hab_2008, 2)} € en 2008.

<BarChart
    data={origen_publico}
    x=anio_txt
    y=meur_real
    series=origen
    sort=false
    seriesColors={coloresOrigen}
    yFmt='0'
    yAxisTitle="Millones de euros"
    title="Recursos públicos ordinarios de los partidos por origen, millones de euros de {totales_resumen[0]?.anio_base}"
    subtitle="Formaciones fiscalizadas por el Tribunal de Cuentas. En 2016 la parte del Estado incluye subvenciones electorales"
/>

<LineChart
    data={ingresos_hab}
    x=anio
    y=eur_hab
    series=origen
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="€ por habitante"
    title="Ingresos ordinarios de los partidos por habitante, euros de {totales_resumen[0]?.anio_base}"
/>

Las subvenciones electorales van aparte: dependen del calendario. En 2019, con dos elecciones generales, autonómicas, municipales y europeas, sumaron {formatNumber(totales_resumen[0]?.electoral_2019, 0)} millones de euros de {totales_resumen[0]?.anio_base}.

<BarChart
    data={totales.filter(d => d.electoral_meur != null)}
    x=anio_txt
    y=electoral_meur
    sort=false
    yFmt='0'
    yAxisTitle="Millones de euros"
    title="Subvenciones electorales percibidas, millones de euros de {totales_resumen[0]?.anio_base}"
    subtitle="2016 no se publica aparte: el Tribunal la incluye en la subvención estatal"
/>

## Cuánto ponen afiliados, cargos y donantes

Los ingresos privados de las formaciones fiscalizadas fueron {formatNumber(totales_resumen[0]?.priv_meur, 0)} millones de euros de {totales_resumen[0]?.anio_base} en {totales_resumen[0]?.ultimo_anio}. Desde 2014 el Tribunal separa las aportaciones de los cargos públicos (diputados, concejales o altos cargos que entregan parte de su sueldo al partido) de las cuotas de los afiliados; antes iban juntas. Las donaciones, que la Ley Orgánica 3/2015 limitó a personas físicas y a 50.000 euros al año por donante, pasaron de un máximo de {formatNumber(totales_resumen[0]?.don_max_0815, 1)} millones en 2008-2015 a {formatNumber(totales_resumen[0]?.don_ult, 1)} millones en {totales_resumen[0]?.ultimo_anio}.

<BarChart
    data={origen_privado}
    x=anio_txt
    y=meur_real
    series=origen
    sort=false
    seriesColors={coloresPrivado}
    yFmt='0'
    yAxisTitle="Millones de euros"
    title="Recursos privados de los partidos por origen, millones de euros de {totales_resumen[0]?.anio_base}"
    subtitle="2008-2013: las aportaciones de cargos públicos van dentro de las cuotas"
/>

## ¿Cuánto dependen del dinero público?

Elaboración propia a partir de los informes del Tribunal de Cuentas: recursos públicos ordinarios entre la suma de públicos y privados (sin las subvenciones electorales). Para el conjunto de las formaciones fiscalizadas, el dinero público ha supuesto entre el {formatNumber(totales_resumen[0]?.dep_min, 0)} % y el {formatNumber(totales_resumen[0]?.dep_max, 0)} % de sus ingresos ordinarios cada año desde 2007. La tabla da cada formación tal como la fiscaliza el Tribunal en {totales_resumen[0]?.ultimo_anio} (las que recibieron al menos un millón de euros de dinero público).

<DataTable data={cuentas_ultimo} rows=all>
    <Column id=formacion title="Formación"/>
    <Column id=pub_meur title="Públicos (M€)" fmt='0.00'/>
    <Column id=priv_meur title="Privados (M€)" fmt='0.00'/>
    <Column id=dependencia title="% público" fmt='0' contentType=bar barColor="#93c5fd"/>
    <Column id=cuotas_meur title="Cuotas (M€)" fmt='0.00'/>
    <Column id=cargos_meur title="Cargos (M€)" fmt='0.00'/>
    <Column id=donaciones_miles title="Donaciones (miles €)" fmt='0'/>
</DataTable>

<LineChart
    data={dependencia_serie}
    x=anio
    y=dependencia
    series=partido
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de los ingresos ordinarios"
    title="Peso del dinero público en los ingresos ordinarios de cada partido (%)"
    subtitle="Elaboración propia. Cada partido, su formación principal fiscalizada"
/>

## Deuda con los bancos

Al cierre de {totales_resumen[0]?.ultimo_anio}, las formaciones fiscalizadas debían {formatNumber(totales_resumen[0]?.deuda_meur, 0)} millones de euros de {totales_resumen[0]?.anio_base} a entidades de crédito, el equivalente a **{formatNumber(totales_resumen[0]?.anios_deuda / (1 / 12), 1)} meses de sus ingresos ordinarios** (elaboración propia: deuda bancaria entre ingresos públicos y privados del año). En 2011 eran {formatNumber(totales_resumen[0]?.deuda_meur_2011, 0)} millones y {formatNumber(totales_resumen[0]?.anios_deuda_2011 / (1 / 12), 1)} meses. Los informes de 2014, 2015 y 2018 no traen el cuadro de deuda.

<BarChart
    data={totales.filter(d => d.deuda_meur != null)}
    x=anio_txt
    y=deuda_meur
    sort=false
    yFmt='0'
    yAxisTitle="Millones de euros"
    title="Deuda de los partidos con entidades de crédito al cierre del año, millones de euros de {totales_resumen[0]?.anio_base}"
/>

<LineChart
    data={deuda_partidos}
    x=anio
    y=deuda_meur
    series=partido
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="Millones de euros"
    title="Deuda con entidades de crédito por partido, millones de euros de {totales_resumen[0]?.anio_base}"
    subtitle="Partidos con más deuda bancaria en la serie"
/>

## Fuentes y notas

- **Subvención estatal:** resoluciones trimestrales de la Dirección General de Política Interior (Ministerio del Interior) publicadas en el [Boletín Oficial del Estado](https://www.boe.es/buscar/boe.php), «subvenciones estatales anuales» para gastos de funcionamiento ordinario y de seguridad, desde 1995. Se descargan con el buscador del BOE y se leen del texto de cada resolución; las cantidades en pesetas se pasan a euros (166,386). Cada importe se cuenta en el año del ejercicio que paga. Se descartan las correcciones de erratas que cambian unas líneas y, cuando una corrección sustituye el listado entero, sustituye a la resolución original. Reutilización libre citando la fuente.
- **Cuentas de los partidos:** informes de fiscalización de los estados contables de los partidos políticos del [Tribunal de Cuentas](https://www.tcu.es/es/buscador?busqueda=partidos%20pol%C3%ADticos), ejercicios 2007 a 2020 (el informe de 2021-2022 no se había publicado al hacer esta página). Se leen los anexos con los cuadros resumen de recursos públicos, privados, subvenciones electorales y endeudamiento. En 2016 la subvención estatal incluye las electorales; desde 2014 las aportaciones de cargos públicos van aparte de las cuotas. Las formaciones fiscalizadas cambian cada año: los totales cubren a todas ellas, no a todos los partidos inscritos.
- **Votos y escaños:** resultados de las elecciones al Congreso del Ministerio del Interior, agrupados por familia política como en el resto de la web (Derecha y Centro van por separado). Cuando un partido concurre en coalición con otro (UPN con el PP, Compromís con Podemos), sus votos van con la coalición y su subvención con su familia, por lo que no tiene cifra por voto.
- **Inflación y población:** deflactor del IPC (INE) y población residente (INE).
- **Elaboración propia:** dinero por voto y por escaño, peso del dinero público y deuda en meses de ingresos. Método, exclusiones y límites en `docs/elaboracion-propia/partidos.md`.
- **No incluido:** las fundaciones de los partidos, las sanciones del Tribunal de Cuentas y la lista de formaciones que no rinden cuentas (están en los informes, pero en texto, no en cuadros), y una comparación internacional: los datos de financiación de partidos de IDEA y del GRECO describen reglas, no importes comparables.
