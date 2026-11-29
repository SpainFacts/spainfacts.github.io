---
title: "Women and men: jobs, pay and power"
description: "The gender pay gap per hour and per year, by age, occupation and region; how much is due to hours and how much to hourly pay; employment, unemployment, part-time work and care; women in parliaments, governments, boards and mayoralties; science and engineering graduates; and the EIGE gender equality index, compared with the EU."
i18n_origen: f4d3c6bf75d0
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql brecha_hora
SELECT
    cod_pais,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    brecha_pct
FROM mother.genero_brecha_salarial_paises
WHERE desglose = 'Total' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, cod_pais
```

```sql brecha_hora_es
SELECT * FROM ${brecha_hora} WHERE cod_pais = 'ES' ORDER BY anio
```

```sql brecha_hora_ult
SELECT
    e.anio,
    e.brecha_pct AS es,
    u.brecha_pct AS ue,
    p.brecha_pct AS es_2008,
    p.anio AS anio_ini
FROM ${brecha_hora_es} e
LEFT JOIN ${brecha_hora} u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020'
LEFT JOIN (SELECT * FROM ${brecha_hora_es} ORDER BY anio LIMIT 1) p ON true
ORDER BY e.anio DESC
LIMIT 1
```

```sql brecha_hora_mapa
SELECT cod_pais, pais, anio, brecha_pct AS valor
FROM mother.genero_brecha_salarial_paises
WHERE desglose = 'Total' AND cod_pais <> 'EU27_2020' AND es_ue
  AND anio = (SELECT max(anio) FROM mother.genero_brecha_salarial_paises WHERE desglose = 'Total' AND cod_pais = 'ES')
```

```sql brecha_sector
SELECT
    grupo,
    orden,
    max(CASE WHEN cod_pais = 'ES' THEN brecha_pct END) AS espana,
    max(anio) AS anio
FROM mother.genero_brecha_salarial_paises
WHERE desglose = 'Sector' AND orden >= 10
  AND anio = (SELECT max(anio) FROM mother.genero_brecha_salarial_paises WHERE desglose = 'Sector' AND cod_pais = 'ES')
GROUP BY grupo, orden
HAVING max(CASE WHEN cod_pais = 'ES' THEN brecha_pct END) IS NOT NULL
ORDER BY espana DESC
```

```sql brecha_edad_jornada
SELECT
    desglose,
    grupo,
    orden,
    max(CASE WHEN cod_pais = 'ES' THEN brecha_pct END) AS espana,
    max(CASE WHEN cod_pais = 'DE' THEN brecha_pct END) AS alemania,
    max(CASE WHEN cod_pais = 'FR' THEN brecha_pct END) AS francia,
    max(CASE WHEN cod_pais = 'IT' THEN brecha_pct END) AS italia,
    max(CASE WHEN cod_pais = 'PT' THEN brecha_pct END) AS portugal,
    max(anio) AS anio
FROM mother.genero_brecha_salarial_paises
WHERE desglose IN ('Edad', 'Jornada')
  AND anio = (SELECT max(anio) FROM mother.genero_brecha_salarial_paises WHERE desglose = 'Edad' AND cod_pais = 'ES')
GROUP BY desglose, grupo, orden
ORDER BY orden
```

```sql ganancia
SELECT
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    dimension,
    grupo,
    orden,
    mujeres_eur,
    hombres_eur,
    mujeres_eur_real,
    hombres_eur_real,
    diferencia_eur_real,
    brecha_pct,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.genero_ganancia_anual
ORDER BY anio, orden
```

```sql ganancia_total
SELECT * FROM ${ganancia} WHERE dimension = 'Total' ORDER BY anio
```

```sql ganancia_total_largo
SELECT anio_txt, 'Mujeres' AS sexo, mujeres_eur_real AS euros FROM ${ganancia_total}
UNION ALL
SELECT anio_txt, 'Hombres', hombres_eur_real FROM ${ganancia_total}
ORDER BY anio_txt, sexo
```

```sql ganancia_ult
SELECT
    u.anio,
    u.anio_base,
    u.mujeres_eur_real AS mujeres,
    u.hombres_eur_real AS hombres,
    u.mujeres_eur AS mujeres_nom,
    u.hombres_eur AS hombres_nom,
    u.diferencia_eur_real AS diferencia,
    u.brecha_pct AS brecha,
    p.anio AS anio_ini,
    p.brecha_pct AS brecha_ini
FROM ${ganancia_total} u
LEFT JOIN (SELECT * FROM ${ganancia_total} ORDER BY anio LIMIT 1) p ON true
ORDER BY u.anio DESC
LIMIT 1
```

```sql ganancia_edad
SELECT anio_txt, grupo, orden, brecha_pct
FROM ${ganancia}
WHERE dimension = 'Edad' AND grupo IN ('De 20 a 24 años', 'De 30 a 34 años', 'De 40 a 44 años', 'De 50 a 54 años', 'De 60 a 64 años')
ORDER BY anio_txt, orden
```

```sql ganancia_edad_ult
SELECT grupo, orden, brecha_pct, mujeres_eur_real, hombres_eur_real
FROM ${ganancia}
WHERE dimension = 'Edad' AND anio = (SELECT max(anio) FROM ${ganancia} WHERE dimension = 'Edad')
ORDER BY orden
```

```sql ganancia_edad_resumen
SELECT
    max(CASE WHEN grupo = 'De 25 a 29 años' THEN brecha_pct END) AS joven,
    max(CASE WHEN grupo = 'De 55 a 59 años' THEN brecha_pct END) AS mayor,
    (SELECT max(anio) FROM ${ganancia} WHERE dimension = 'Edad') AS anio
FROM ${ganancia_edad_ult}
```

```sql ganancia_ocupacion
SELECT grupo, brecha_pct, mujeres_eur_real, hombres_eur_real, anio
FROM ${ganancia}
WHERE dimension = 'Ocupación' AND anio = (SELECT max(anio) FROM ${ganancia} WHERE dimension = 'Ocupación')
ORDER BY brecha_pct DESC
```

```sql ganancia_jornada
SELECT anio_txt, grupo, mujeres_eur_real, hombres_eur_real, brecha_pct
FROM ${ganancia}
WHERE dimension = 'Jornada'
ORDER BY anio_txt, orden
```

```sql descomp
SELECT
    cod_ccaa,
    ccaa,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    brecha_anual_pct,
    brecha_hora_pct,
    horas_relativas_pct,
    parte_hora_pct,
    parte_horas_pct
FROM mother.genero_brecha_descomposicion
ORDER BY anio, cod_ccaa
```

```sql descomp_es
SELECT * FROM ${descomp} WHERE cod_ccaa = '00' ORDER BY anio
```

```sql descomp_es_largo
SELECT anio_txt, 'Brecha en la ganancia anual' AS serie, brecha_anual_pct AS brecha FROM ${descomp_es}
UNION ALL
SELECT anio_txt, 'Brecha en la ganancia por hora', brecha_hora_pct FROM ${descomp_es}
ORDER BY anio_txt, serie
```

```sql descomp_ult
SELECT * FROM ${descomp_es} ORDER BY anio DESC LIMIT 1
```

```sql descomp_ccaa
SELECT
    d.ccaa,
    d.cod_ccaa,
    t.ruta,
    d.brecha_anual_pct,
    d.brecha_hora_pct,
    d.horas_relativas_pct,
    d.parte_horas_pct
FROM ${descomp} d
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = d.cod_ccaa
WHERE d.anio = (SELECT max(anio) FROM ${descomp}) AND d.cod_ccaa <> '00'
ORDER BY d.brecha_anual_pct DESC
```

```sql ganancia_ccaa_mapa
SELECT
    g.cod_ccaa AS cod,
    g.ccaa,
    t.ruta,
    g.brecha_media_pct,
    g.media_mujeres_eur_real,
    g.media_hombres_eur_real,
    g.anio
FROM mother.genero_ganancia_ccaa g
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = g.cod_ccaa
WHERE g.cod_ccaa <> '00' AND g.anio = (SELECT max(anio) FROM mother.genero_ganancia_ccaa)
```

```sql ind
SELECT
    indicador,
    indicador_nombre,
    tipo,
    cod_pais,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    mujeres_pct,
    hombres_pct,
    brecha_pp
FROM mother.genero_indicadores_paises
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, cod_pais
```

```sql empleo_es
SELECT anio_txt, 'Mujeres' AS sexo, mujeres_pct AS tasa FROM ${ind} WHERE indicador = 'empleo' AND cod_pais = 'ES'
UNION ALL
SELECT anio_txt, 'Hombres', hombres_pct FROM ${ind} WHERE indicador = 'empleo' AND cod_pais = 'ES'
ORDER BY anio_txt, sexo
```

```sql empleo_brecha
SELECT anio_txt, territorio, brecha_pp FROM ${ind} WHERE indicador = 'empleo' ORDER BY anio_txt, territorio
```

```sql empleo_brecha_es
SELECT * FROM ${ind} WHERE indicador = 'empleo' AND cod_pais = 'ES' ORDER BY anio
```

```sql mercado_ult
SELECT
    i.indicador,
    i.indicador_nombre,
    i.mujeres_pct AS es_mujeres,
    i.hombres_pct AS es_hombres,
    u.mujeres_pct AS ue_mujeres,
    u.hombres_pct AS ue_hombres,
    i.anio
FROM ${ind} i
LEFT JOIN ${ind} u ON u.indicador = i.indicador AND u.anio = i.anio AND u.cod_pais = 'EU27_2020'
WHERE i.cod_pais = 'ES' AND i.tipo = 'por_sexo'
  AND i.anio = (SELECT max(anio) FROM ${ind} x WHERE x.cod_pais = 'ES' AND x.indicador = i.indicador)
ORDER BY CASE i.indicador WHEN 'empleo' THEN 1 WHEN 'paro' THEN 2 WHEN 'parcialidad' THEN 3 WHEN 'parcialidad_cuidados' THEN 4 ELSE 5 END
```

```sql empleo_ult
SELECT
    max(CASE WHEN indicador = 'empleo' THEN es_mujeres END) AS emp_m,
    max(CASE WHEN indicador = 'empleo' THEN es_hombres END) AS emp_h,
    max(CASE WHEN indicador = 'empleo' THEN ue_mujeres END) AS emp_m_ue,
    max(CASE WHEN indicador = 'empleo' THEN anio END) AS anio,
    max(CASE WHEN indicador = 'paro' THEN es_mujeres END) AS paro_m,
    max(CASE WHEN indicador = 'paro' THEN es_hombres END) AS paro_h,
    max(CASE WHEN indicador = 'parcialidad' THEN es_mujeres END) AS parc_m,
    max(CASE WHEN indicador = 'parcialidad' THEN es_hombres END) AS parc_h,
    max(CASE WHEN indicador = 'parcialidad_cuidados' THEN es_mujeres END) AS cuid_m,
    max(CASE WHEN indicador = 'parcialidad_cuidados' THEN es_hombres END) AS cuid_h,
    max(CASE WHEN indicador = 'inactividad_cuidados' THEN es_mujeres END) AS inact_m,
    max(CASE WHEN indicador = 'inactividad_cuidados' THEN es_hombres END) AS inact_h,
    max(CASE WHEN indicador = 'inactividad_cuidados' THEN ue_mujeres END) AS inact_m_ue
FROM ${mercado_ult}
```

```sql parcialidad
SELECT anio_txt, territorio || ', ' || s.sexo AS serie,
    CASE WHEN s.sexo = 'mujeres' THEN mujeres_pct ELSE hombres_pct END AS tasa
FROM ${ind}
CROSS JOIN (VALUES ('mujeres'), ('hombres')) AS s(sexo)
WHERE indicador = 'parcialidad' AND cod_pais IN ('ES', 'EU27_2020') AND anio >= 2002
ORDER BY anio_txt, serie
```

```sql inactividad_cuidados
SELECT anio_txt, territorio, mujeres_pct FROM ${ind}
WHERE indicador = 'inactividad_cuidados'
ORDER BY anio_txt, territorio
```

```sql pensiones
SELECT
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    cod_pais,
    CAST(anio AS INTEGER) AS anio,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    brecha_pct
FROM mother.genero_brecha_salarial_paises
WHERE desglose = 'Pensiones' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, cod_pais
```

```sql pensiones_ult
SELECT e.anio, e.brecha_pct AS es, u.brecha_pct AS ue
FROM ${pensiones} e
LEFT JOIN ${pensiones} u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020'
WHERE e.cod_pais = 'ES'
ORDER BY e.anio DESC
LIMIT 1
```

```sql poder
SELECT anio_txt, territorio, indicador, mujeres_pct
FROM ${ind}
WHERE indicador IN ('parlamento', 'gobierno', 'consejos', 'alcaldias')
ORDER BY anio_txt, territorio
```

```sql poder_parlamento
SELECT * FROM ${poder} WHERE indicador = 'parlamento' ORDER BY anio_txt
```

```sql poder_gobierno
SELECT * FROM ${poder} WHERE indicador = 'gobierno' ORDER BY anio_txt
```

```sql poder_consejos
SELECT * FROM ${poder} WHERE indicador = 'consejos' ORDER BY anio_txt
```

```sql poder_alcaldias
SELECT * FROM ${poder} WHERE indicador = 'alcaldias' ORDER BY anio_txt
```

```sql poder_tabla
SELECT
    i.indicador_nombre AS cargo,
    i.mujeres_pct AS espana,
    u.mujeres_pct AS ue,
    p.mujeres_pct AS espana_inicio,
    p.anio AS anio_inicio,
    i.anio
FROM ${ind} i
LEFT JOIN ${ind} u ON u.indicador = i.indicador AND u.anio = i.anio AND u.cod_pais = 'EU27_2020'
LEFT JOIN (
    SELECT indicador, anio, mujeres_pct,
        row_number() OVER (PARTITION BY indicador ORDER BY anio) AS rn
    FROM ${ind} WHERE cod_pais = 'ES'
) p ON p.indicador = i.indicador AND p.rn = 1
WHERE i.cod_pais = 'ES' AND i.tipo = 'cuota' AND i.indicador NOT IN ('titulados_stem', 'titulados_total')
  AND i.anio = (SELECT max(anio) FROM ${ind} x WHERE x.cod_pais = 'ES' AND x.indicador = i.indicador)
ORDER BY CASE i.indicador WHEN 'parlamento' THEN 1 WHEN 'gobierno' THEN 2 WHEN 'alcaldias' THEN 3 WHEN 'concejos' THEN 4 WHEN 'consejos' THEN 5 WHEN 'presidencias_consejos' THEN 6 ELSE 7 END
```

```sql poder_ult
SELECT
    max(CASE WHEN cargo LIKE 'Mujeres en el parlamento%' THEN espana END) AS parlamento,
    max(CASE WHEN cargo LIKE 'Mujeres en el parlamento%' THEN anio END) AS anio_parlamento,
    max(CASE WHEN cargo = 'Alcaldesas' THEN espana END) AS alcaldesas,
    max(CASE WHEN cargo = 'Alcaldesas' THEN espana_inicio END) AS alcaldesas_inicio,
    max(CASE WHEN cargo = 'Alcaldesas' THEN anio_inicio END) AS alcaldesas_anio_inicio,
    max(CASE WHEN cargo = 'Alcaldesas' THEN anio END) AS alcaldesas_anio,
    max(CASE WHEN cargo = 'Alcaldesas' THEN ue END) AS alcaldesas_ue,
    max(CASE WHEN cargo LIKE 'Mujeres en los consejos%' THEN espana END) AS consejos,
    max(CASE WHEN cargo LIKE 'Mujeres en los consejos%' THEN ue END) AS consejos_ue,
    max(CASE WHEN cargo LIKE 'Mujeres en los consejos%' THEN espana_inicio END) AS consejos_inicio,
    max(CASE WHEN cargo LIKE 'Mujeres en los consejos%' THEN anio_inicio END) AS consejos_anio_inicio,
    max(CASE WHEN cargo LIKE 'Consejeras delegadas%' THEN espana END) AS ceo
FROM ${poder_tabla}
```

```sql ccaa_parlamentos
SELECT
    e.ccaa,
    e.cod_ccaa,
    t.ruta,
    e.mujeres_pct,
    e.anio
FROM mother.genero_eige_ccaa e
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = e.cod_ccaa
WHERE e.cargo = 'MEMB_PARL' AND e.cod_ccaa <> '00'
  AND e.anio = (SELECT max(anio) FROM mother.genero_eige_ccaa WHERE cargo = 'MEMB_PARL')
ORDER BY e.mujeres_pct DESC
```

```sql ccaa_presidentas
SELECT
    max(anio) AS anio,
    sum(CASE WHEN cargo = 'PRES_GOV' AND cod_ccaa <> '00' AND mujeres_pct >= 50 THEN 1 ELSE 0 END) AS presidentas_gobierno,
    sum(CASE WHEN cargo = 'PRES_PARL' AND cod_ccaa <> '00' AND mujeres_pct >= 50 THEN 1 ELSE 0 END) AS presidentas_parlamento,
    max(CASE WHEN cargo = 'MEMB_PARL' AND cod_ccaa = '00' THEN mujeres_pct END) AS diputadas,
    max(CASE WHEN cargo = 'MEMB_GOV' AND cod_ccaa = '00' THEN mujeres_pct END) AS consejeras
FROM mother.genero_eige_ccaa
WHERE anio = (SELECT max(anio) FROM mother.genero_eige_ccaa)
```

```sql stem
SELECT anio_txt, territorio, mujeres_pct FROM ${ind}
WHERE indicador = 'titulados_stem' AND anio >= 2013
ORDER BY anio_txt, territorio
```

```sql stem_ult
SELECT
    s.anio,
    s.mujeres_pct AS stem,
    t.mujeres_pct AS total,
    u.mujeres_pct AS stem_ue
FROM ${ind} s
LEFT JOIN ${ind} t ON t.cod_pais = 'ES' AND t.anio = s.anio AND t.indicador = 'titulados_total'
LEFT JOIN ${ind} u ON u.cod_pais = 'EU27_2020' AND u.anio = s.anio AND u.indicador = 'titulados_stem'
WHERE s.cod_pais = 'ES' AND s.indicador = 'titulados_stem'
ORDER BY s.anio DESC
LIMIT 1
```

```sql eige
SELECT
    cod_pais,
    CASE WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE pais END AS territorio,
    CAST(anio AS INTEGER) AS anio,
    dominio,
    dominio_nombre,
    orden,
    puntuacion,
    puesto_ue
FROM mother.genero_indice_eige
ORDER BY orden
```

```sql eige_paises
SELECT
    territorio,
    puntuacion,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'Media UE-27' ELSE 'Otros países de la UE' END AS grupo
FROM ${eige}
WHERE dominio = 'INDEX'
ORDER BY puntuacion DESC
```

```sql eige_dominios
SELECT
    e.dominio_nombre AS dominio,
    e.puntuacion AS espana,
    u.puntuacion AS ue,
    e.puesto_ue AS puesto
FROM ${eige} e
LEFT JOIN ${eige} u ON u.dominio = e.dominio AND u.cod_pais = 'EU27_2020'
WHERE e.cod_pais = 'ES'
ORDER BY e.orden
```

```sql eige_ult
SELECT e.anio, e.puntuacion AS es, u.puntuacion AS ue, e.puesto_ue AS puesto
FROM ${eige} e
LEFT JOIN ${eige} u ON u.dominio = 'INDEX' AND u.cod_pais = 'EU27_2020'
WHERE e.cod_pais = 'ES' AND e.dominio = 'INDEX'
```

# ⚖️ Women and men: jobs, pay and power

How much women earn compared with men in Spain and why, how many work and how many stop working to care for others, and how many hold seats, government posts, mayoralties and board positions. Every figure is compared with the EU average and with Germany, France, Italy and Portugal, and euros are **adjusted for inflation**. Two calculations are our own: how much of the annual gap is due to paid hours and how much to hourly pay, and how the gap changes with age.

<Grid cols=4>
    <KpiCard
        title="Hourly gender pay gap"
        value={brecha_hora_ult[0]?.es}
        formattedValue="{formatNumber(brecha_hora_ult[0]?.es, 1)} %"
        period="{brecha_hora_ult[0]?.anio} · EU-27 average: {formatNumber(brecha_hora_ult[0]?.ue, 1)} %"
        direction="positive-down"
        source="Eurostat"
        sparklineData={brecha_hora_es.map(d => ({...d, y: d.brecha_pct}))}
    />
    <KpiCard
        title="Annual earnings gap"
        value={ganancia_ult[0]?.brecha}
        formattedValue="{formatNumber(ganancia_ult[0]?.brecha, 1)} %"
        period="{ganancia_ult[0]?.anio} · {formatNumber(ganancia_ult[0]?.diferencia, 0)} € a year in {ganancia_ult[0]?.anio_base} euros"
        direction="positive-down"
        source="INE"
        sparklineData={ganancia_total.map(d => ({...d, y: d.brecha_pct}))}
    />
    <KpiCard
        title="Women's employment rate"
        value={empleo_ult[0]?.emp_m}
        formattedValue="{formatNumber(empleo_ult[0]?.emp_m, 1)} %"
        period="{empleo_ult[0]?.anio} · aged 20 to 64 · men: {formatNumber(empleo_ult[0]?.emp_h, 1)} %"
        direction="positive-up"
        source="Eurostat (LFS)"
        sparklineData={empleo_brecha_es.map(d => ({...d, y: d.mujeres_pct}))}
    />
    <KpiCard
        title="Gender equality index"
        value={eige_ult[0]?.es}
        formattedValue="{formatNumber(eige_ult[0]?.es, 1)}"
        period="{eige_ult[0]?.anio} · from 1 to 100 · EU-27 average: {formatNumber(eige_ult[0]?.ue, 1)}"
        direction="positive-up"
        source="EIGE"
    />
</Grid>

## The hourly pay gap is smaller than the European average

The unadjusted gender pay gap compares women's average gross hourly earnings with men's in firms with 10 or more employees. In {brecha_hora_ult[0]?.anio} women in Spain earned **{formatNumber(brecha_hora_ult[0]?.es, 1)} %** less per hour than men, against an EU-27 average of {formatNumber(brecha_hora_ult[0]?.ue, 1)} %; in {brecha_hora_ult[0]?.anio_ini} the difference was {formatNumber(brecha_hora_ult[0]?.es_2008, 1)} %. It is "unadjusted": it does not compare women and men in the same job but all women with all men, so it also reflects that women work in lower-paid sectors and occupations.

<LineChart
    data={brecha_hora}
    x=anio_txt
    y=brecha_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% of men's hourly earnings"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Unadjusted gender pay gap (%)"
/>

<MapaMundo data={brecha_hora_mapa} vista="europa" decimales={1} unidad="%" sentido="negativo" title="Unadjusted gender pay gap in the EU, {brecha_hora_mapa[0]?.anio} (%)" height={520} />

The gap varies widely by sector of activity (NACE classification) and widens with age and in part-time work. A negative value means that women in that group earn more per hour. Eurostat does not publish the EU-27 average at this level of detail, so the table compares Spain with Germany, France, Italy and Portugal.

<BarChart
    data={brecha_sector}
    x=grupo
    y=espana
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#b91c1c"
    title="Hourly pay gap by sector of activity in Spain, {brecha_sector[0]?.anio} (%)"
/>

<DataTable data={brecha_edad_jornada} rows=all>
    <Column id=desglose title="Breakdown"/>
    <Column id=grupo title="Group"/>
    <Column id=espana title="Spain" fmt='0.0"%"'/>
    <Column id=alemania title="Germany" fmt='0.0"%"'/>
    <Column id=francia title="France" fmt='0.0"%"'/>
    <Column id=italia title="Italy" fmt='0.0"%"'/>
    <Column id=portugal title="Portugal" fmt='0.0"%"'/>
    <Column id=anio title="Year" fmt='0'/>
</DataTable>

Source: Eurostat, unadjusted gender pay gap (earn_gr_gpgr2, earn_gr_gpgr2ag and earn_gr_gpgr2wt), based on the Structure of Earnings Survey.

## Over a year, the gap is wider

The INE's Annual Wage Structure Survey measures gross annual earnings per worker. In {ganancia_ult[0]?.anio} a woman earned on average **{formatNumber(ganancia_ult[0]?.mujeres, 0)} €** and a man **{formatNumber(ganancia_ult[0]?.hombres, 0)} €**, in {ganancia_ult[0]?.anio_base} euros ({formatNumber(ganancia_ult[0]?.mujeres_nom, 0)} € and {formatNumber(ganancia_ult[0]?.hombres_nom, 0)} € at current prices). The annual gap, {formatNumber(ganancia_ult[0]?.brecha, 1)} %, was {formatNumber(ganancia_ult[0]?.brecha_ini, 1)} % in {ganancia_ult[0]?.anio_ini}.

<LineChart
    data={ganancia_total_largo}
    x=anio_txt
    y=euros
    series=sexo
    yFmt='#,##0" €"'
    yAxisTitle="{ganancia_ult[0]?.anio_base} euros a year"
    startingAtZero={false}
    seriesColors={{'Mujeres': '#b91c1c', 'Hombres': '#1d4ed8'}}
    title="Average annual earnings per worker, constant euros"
/>

### Our calculation: how much is due to hours and how much to hourly pay

Annual earnings are hourly pay multiplied by the hours paid in the year. Dividing one by the other gives each sex's paid hours, so the gap can be split. In {descomp_ult[0]?.anio} women were paid on average for {formatNumber(descomp_ult[0]?.horas_relativas_pct, 0)} % of the hours men were paid for. Of the whole annual gap, **{formatNumber(descomp_ult[0]?.parte_horas_pct, 0)} %** comes from fewer paid hours (more part-time work, contracts that do not last the whole year, less overtime and fewer bonuses) and {formatNumber(descomp_ult[0]?.parte_hora_pct, 0)} % from lower hourly pay.

<LineChart
    data={descomp_es_largo}
    x=anio_txt
    y=brecha
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% of what men earn"
    seriesColors={{'Brecha en la ganancia anual': '#b91c1c', 'Brecha en la ganancia por hora': '#f59e0b'}}
    title="Annual gap and hourly gap in Spain (INE, %)"
/>

<DataTable data={descomp_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=ccaa title="Region"/>
    <Column id=brecha_anual_pct title="Annual gap" fmt='0.0"%"' contentType=bar barColor="#fecaca"/>
    <Column id=brecha_hora_pct title="Hourly gap" fmt='0.0"%"'/>
    <Column id=horas_relativas_pct title="Women's paid hours (% of men's)" fmt='0'/>
    <Column id=parte_horas_pct title="Share of the gap due to hours" fmt='0"%"'/>
</DataTable>

Our own calculation based on the INE (Annual Wage Structure Survey, tables 28191 and 30046). The gap is split in logarithms so that both parts add up to 100 %; [method](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md). The survey does not cover Ceuta and Melilla.

<MapaEspana
    data={ganancia_ccaa_mapa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="brecha_media_pct"
    valueFmt='0.0"%"'
    link="ruta"
    colorPalette={['#fef2f2', '#f87171', '#991b1b']}
    height={440}
    title="Gap in average annual earnings by region, {ganancia_ccaa_mapa[0]?.anio} (%)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'brecha_media_pct', title: 'Gap', fmt: '0.0"%"'},
        {id: 'media_mujeres_eur_real', title: 'Women (constant €)', fmt: '#,##0'},
        {id: 'media_hombres_eur_real', title: 'Men (constant €)', fmt: '#,##0'}
    ]}
/>

## The gap widens with age

In {ganancia_edad_resumen[0]?.anio} the annual gap was {formatNumber(ganancia_edad_resumen[0]?.joven, 1)} % for workers aged 25 to 29 and {formatNumber(ganancia_edad_resumen[0]?.mayor, 1)} % for those aged 55 to 59. Older women have accumulated more years of part-time work and career breaks to care for others, and are concentrated in occupations with fewer seniority and job-related bonuses. The series shows whether the gap at each age is closing over time.

<LineChart
    data={ganancia_edad}
    x=anio_txt
    y=brecha_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% of what men earn"
    colorPalette={['#fca5a5', '#f87171', '#dc2626', '#991b1b', '#450a0a']}
    title="Annual earnings gap by age (%)"
/>

Our own calculation based on the INE (Annual Wage Structure Survey, table 28189).

<BarChart
    data={ganancia_ocupacion}
    x=grupo
    y=brecha_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    fillColor="#b91c1c"
    title="Annual earnings gap by occupation, {ganancia_ocupacion[0]?.anio} (%)"
/>

<LineChart
    data={ganancia_jornada}
    x=anio_txt
    y=brecha_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% of what men earn"
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Annual earnings gap by type of working day (%)"
/>

Source: INE, Annual Wage Structure Survey (tables 28186 and 28187). The overall trend in pay is in [Wages](/en/economia/salarios).

## Fewer women work, and more work part time to care for others

In {empleo_ult[0]?.anio} **{formatNumber(empleo_ult[0]?.emp_m, 1)} %** of women aged 20 to 64 were in work, against {formatNumber(empleo_ult[0]?.emp_h, 1)} % of men; the EU-27 average for women was {formatNumber(empleo_ult[0]?.emp_m_ue, 1)} %. Women's unemployment rate was {formatNumber(empleo_ult[0]?.paro_m, 1)} %, against {formatNumber(empleo_ult[0]?.paro_h, 1)} % for men.

<LineChart
    data={empleo_es}
    x=anio_txt
    y=tasa
    series=sexo
    yFmt='0"%"'
    yAxisTitle="% of population aged 20 to 64"
    startingAtZero={false}
    seriesColors={{'Mujeres': '#b91c1c', 'Hombres': '#1d4ed8'}}
    title="Employment rate, ages 20 to 64, Spain"
/>

<LineChart
    data={empleo_brecha}
    x=anio_txt
    y=brecha_pp
    series=territorio
    yFmt='0.0'
    yAxisTitle="points"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Difference between men's and women's employment rates (points)"
/>

{formatNumber(empleo_ult[0]?.parc_m, 1)} % of employed women work part time, against {formatNumber(empleo_ult[0]?.parc_h, 1)} % of men. Among part-time workers, {formatNumber(empleo_ult[0]?.cuid_m, 1)} % of women do so to care for children, older people or dependants; among men, {formatNumber(empleo_ult[0]?.cuid_h, 1)} %. And {formatNumber(empleo_ult[0]?.inact_m, 1)} % of all women aged 15 to 64 neither work nor look for work because of such care ({formatNumber(empleo_ult[0]?.inact_h, 1)} % of men; {formatNumber(empleo_ult[0]?.inact_m_ue, 1)} % of women in the EU-27).

<LineChart
    data={parcialidad}
    x=anio_txt
    y=tasa
    series=serie
    yFmt='0"%"'
    yAxisTitle="% of employed people aged 15 to 64"
    seriesColors={{'España, mujeres': '#b91c1c', 'España, hombres': '#fca5a5', 'Media UE-27, mujeres': '#1d4ed8', 'Media UE-27, hombres': '#93c5fd'}}
    title="Part-time employment by sex (%)"
/>

<LineChart
    data={inactividad_cuidados}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% of women aged 15 to 64"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Women inactive because they care for children, older people or dependants (%)"
/>

<DataTable data={mercado_ult} rows=all>
    <Column id=indicador_nombre title="Indicator"/>
    <Column id=es_mujeres title="Spain, women" fmt='0.0"%"'/>
    <Column id=es_hombres title="Spain, men" fmt='0.0"%"'/>
    <Column id=ue_mujeres title="EU-27, women" fmt='0.0"%"'/>
    <Column id=ue_hombres title="EU-27, men" fmt='0.0"%"'/>
    <Column id=anio title="Year" fmt='0'/>
</DataTable>

Source: Eurostat, Labour Force Survey (lfsi_emp_a, une_rt_a, lfsa_eppga, lfsa_epgar, lfsa_igar). The birth and childcare leave published by Social Security is split by first and second parent, not by sex, so it is not included here. Registered unemployment and the LFS are in [Unemployment](/en/economia/paro).

## Women's pensions are lower

The gap in pay and in years of contributions carries over into retirement. In {pensiones_ult[0]?.anio} the average pension of women aged 65 and over was **{formatNumber(pensiones_ult[0]?.es, 1)} %** lower than men's, against {formatNumber(pensiones_ult[0]?.ue, 1)} % in the EU-27.

<LineChart
    data={pensiones}
    x=anio_txt
    y=brecha_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% of men's average pension"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Gender pension gap, ages 65 and over (%)"
/>

Source: Eurostat (ilc_pnp13), based on the Survey on Income and Living Conditions. It counts all the pensions each person receives, including survivors' pensions. Contributory pensions are in [Pensions](/en/cuentas-publicas/pensiones).

## Close to parity in parliaments and boards, far from it in town halls and company management

In {poder_ult[0]?.anio_parlamento} women held {formatNumber(poder_ult[0]?.parlamento, 1)} % of the seats in the national parliament. On the boards of the largest listed companies they held {formatNumber(poder_ult[0]?.consejos, 1)} % (EU-27 average: {formatNumber(poder_ult[0]?.consejos_ue, 1)} %; {formatNumber(poder_ult[0]?.consejos_inicio, 1)} % in {poder_ult[0]?.consejos_anio_inicio}), and only {formatNumber(poder_ult[0]?.ceo, 1)} % of their chief executives were women. In {poder_ult[0]?.alcaldesas_anio} **{formatNumber(poder_ult[0]?.alcaldesas, 1)} %** of mayors were women ({formatNumber(poder_ult[0]?.alcaldesas_inicio, 1)} % in {poder_ult[0]?.alcaldesas_anio_inicio}; EU-27 average: {formatNumber(poder_ult[0]?.alcaldesas_ue, 1)} %).

<DataTable data={poder_tabla} rows=all>
    <Column id=cargo title="Position"/>
    <Column id=espana title="Spain" fmt='0.0"%"'/>
    <Column id=ue title="EU-27" fmt='0.0"%"'/>
    <Column id=espana_inicio title="Spain, first year" fmt='0.0"%"'/>
    <Column id=anio_inicio title="First year" fmt='0'/>
    <Column id=anio title="Year" fmt='0'/>
</DataTable>

<LineChart
    data={poder_parlamento}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% women"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Women in the national parliament (%)"
/>

<LineChart
    data={poder_consejos}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% women"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Women on the boards of the largest listed companies (%)"
/>

<LineChart
    data={poder_alcaldias}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% of mayors"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Women mayors (%)"
/>

In regional parliaments, women held {formatNumber(ccaa_presidentas[0]?.diputadas, 1)} % of the seats in {ccaa_presidentas[0]?.anio}, and {formatNumber(ccaa_presidentas[0]?.consejeras, 1)} % of the members of regional governments. {ccaa_presidentas[0]?.presidentas_gobierno} of the 17 regions had a woman president.

<BarChart
    data={ccaa_parlamentos}
    x=ccaa
    y=mujeres_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    fillColor="#b91c1c"
    title="Women in regional parliaments, {ccaa_parlamentos[0]?.anio} (%)"
/>

Sources: Eurostat (sdg_05_50) for the national parliament and government, and the European Institute for Gender Equality (EIGE) database on women and men in decision-making for boards, mayoralties and regions. Boards are those of each country's largest listed companies (up to 50). More on public office in [Elections](/en/sociedad/elecciones).

## Few women in science and engineering

In {stem_ult[0]?.anio} women were {formatNumber(stem_ult[0]?.total, 1)} % of higher-education graduates in Spain, but only **{formatNumber(stem_ult[0]?.stem, 1)} %** of graduates in natural sciences, mathematics, statistics, computing, engineering, manufacturing and construction (EU-27 average: {formatNumber(stem_ult[0]?.stem_ue, 1)} %).

<LineChart
    data={stem}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% women among graduates"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Women among higher-education graduates in science, computing and engineering (%)"
/>

Source: Eurostat (educ_uoe_grad02), tertiary graduates (ISCED levels 5 to 8) in fields 05, 06 and 07. More on education in [Education](/en/sociedad/educacion).

## Gender equality index: Spain is above the European average

The European Institute for Gender Equality (EIGE) sums up equality in work, money, knowledge, use of time, power and health in an index from 1 to 100. In the {eige_ult[0]?.anio} edition Spain scored **{formatNumber(eige_ult[0]?.es, 1)} points** against an EU-27 average of {formatNumber(eige_ult[0]?.ue, 1)}, ranking {eige_ult[0]?.puesto} of 27. EIGE changed its method in this edition and does not publish a series comparable with earlier ones.

<BarChart
    data={eige_paises}
    x=territorio
    y=puntuacion
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Gender equality index, {eige_ult[0]?.anio} (1 to 100)"
/>

<DataTable data={eige_dominios} rows=all>
    <Column id=dominio title="Domain"/>
    <Column id=espana title="Spain" fmt='0.0'/>
    <Column id=ue title="EU-27" fmt='0.0'/>
    <Column id=puesto title="Spain's rank in the EU" fmt='0'/>
</DataTable>

Source: EIGE, Gender Equality Index (Gender Statistics Database). Violence against women has its own page: [Gender-based violence](/en/sociedad/violencia-de-genero).
