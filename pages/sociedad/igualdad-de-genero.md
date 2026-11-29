---
title: "Mujeres y hombres: empleo, salarios y poder"
description: "Brecha salarial de género por hora y por año, por edad, ocupación y comunidad; cuánto se debe a las horas y cuánto al salario por hora; empleo, paro, jornada parcial y cuidados; mujeres en parlamentos, gobiernos, consejos y alcaldías; titulados en ciencias e ingenierías; e índice de igualdad del EIGE, comparados con la UE."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import MapaMundo from '../../../../../../src/lib/components/MapaMundo.svelte';
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# ⚖️ Mujeres y hombres: empleo, salarios y poder

Cuánto cobran las mujeres frente a los hombres en España y por qué, cuántas trabajan y cuántas dejan de hacerlo para cuidar, y cuántas ocupan escaños, gobiernos, alcaldías y consejos de administración. Cada dato se compara con la media de la UE y con Alemania, Francia, Italia y Portugal, y los euros van **descontada la inflación**. Dos cálculos son de elaboración propia: cuánto de la brecha anual se debe a las horas pagadas y cuánto al salario por hora, y cómo cambia la brecha con la edad.

<Grid cols=4>
    <KpiCard
        title="Brecha salarial por hora"
        value={brecha_hora_ult[0]?.es}
        formattedValue="{formatNumber(brecha_hora_ult[0]?.es, 1)} %"
        period="{brecha_hora_ult[0]?.anio} · media UE-27: {formatNumber(brecha_hora_ult[0]?.ue, 1)} %"
        direction="positive-down"
        source="Eurostat"
        sparklineData={brecha_hora_es.map(d => ({...d, y: d.brecha_pct}))}
    />
    <KpiCard
        title="Brecha en la ganancia anual"
        value={ganancia_ult[0]?.brecha}
        formattedValue="{formatNumber(ganancia_ult[0]?.brecha, 1)} %"
        period="{ganancia_ult[0]?.anio} · {formatNumber(ganancia_ult[0]?.diferencia, 0)} € al año en euros de {ganancia_ult[0]?.anio_base}"
        direction="positive-down"
        source="INE"
        sparklineData={ganancia_total.map(d => ({...d, y: d.brecha_pct}))}
    />
    <KpiCard
        title="Tasa de empleo de las mujeres"
        value={empleo_ult[0]?.emp_m}
        formattedValue="{formatNumber(empleo_ult[0]?.emp_m, 1)} %"
        period="{empleo_ult[0]?.anio} · 20 a 64 años · hombres: {formatNumber(empleo_ult[0]?.emp_h, 1)} %"
        direction="positive-up"
        source="Eurostat (EPA)"
        sparklineData={empleo_brecha_es.map(d => ({...d, y: d.mujeres_pct}))}
    />
    <KpiCard
        title="Índice de igualdad de género"
        value={eige_ult[0]?.es}
        formattedValue="{formatNumber(eige_ult[0]?.es, 1)}"
        period="{eige_ult[0]?.anio} · de 1 a 100 · media UE-27: {formatNumber(eige_ult[0]?.ue, 1)}"
        direction="positive-up"
        source="EIGE"
    />
</Grid>

## La brecha salarial por hora es menor que la media europea

La brecha salarial sin ajustar compara la ganancia bruta media por hora de las mujeres con la de los hombres en las empresas de 10 o más trabajadores. En {brecha_hora_ult[0]?.anio} las mujeres cobraban en España por hora un **{formatNumber(brecha_hora_ult[0]?.es, 1)} %** menos que los hombres, frente al {formatNumber(brecha_hora_ult[0]?.ue, 1)} % de media en la UE-27; en {brecha_hora_ult[0]?.anio_ini} la diferencia era del {formatNumber(brecha_hora_ult[0]?.es_2008, 1)} %. Es una brecha "sin ajustar": no compara a mujeres y hombres en el mismo puesto, sino a todas con todos, así que recoge también que trabajen en sectores y ocupaciones peor pagados.

<LineChart
    data={brecha_hora}
    x=anio_txt
    y=brecha_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% de la ganancia por hora de los hombres"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Brecha salarial de género sin ajustar (%)"
/>

<MapaMundo data={brecha_hora_mapa} vista="europa" decimales={1} unidad="%" sentido="negativo" title="Brecha salarial de género sin ajustar en la UE, {brecha_hora_mapa[0]?.anio} (%)" height={520} />

La brecha varía mucho según el sector de actividad (clasificación NACE) y crece con la edad y en la jornada parcial. Un valor negativo indica que en ese grupo las mujeres cobran más por hora. Eurostat no publica la media de la UE-27 con este detalle, así que la tabla compara con Alemania, Francia, Italia y Portugal.

<BarChart
    data={brecha_sector}
    x=grupo
    y=espana
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#b91c1c"
    title="Brecha salarial por hora por sector de actividad en España, {brecha_sector[0]?.anio} (%)"
/>

<DataTable data={brecha_edad_jornada} rows=all>
    <Column id=desglose title="Desglose"/>
    <Column id=grupo title="Grupo"/>
    <Column id=espana title="España" fmt='0.0"%"'/>
    <Column id=alemania title="Alemania" fmt='0.0"%"'/>
    <Column id=francia title="Francia" fmt='0.0"%"'/>
    <Column id=italia title="Italia" fmt='0.0"%"'/>
    <Column id=portugal title="Portugal" fmt='0.0"%"'/>
    <Column id=anio title="Año" fmt='0'/>
</DataTable>

Fuente: Eurostat, brecha salarial de género sin ajustar (earn_gr_gpgr2, earn_gr_gpgr2ag y earn_gr_gpgr2wt), a partir de la Encuesta de estructura salarial.

## Al año, la diferencia es mayor

La Encuesta anual de estructura salarial del INE mide la ganancia bruta anual por trabajador. En {ganancia_ult[0]?.anio} una mujer ganó de media **{formatNumber(ganancia_ult[0]?.mujeres, 0)} €** y un hombre **{formatNumber(ganancia_ult[0]?.hombres, 0)} €**, en euros de {ganancia_ult[0]?.anio_base} ({formatNumber(ganancia_ult[0]?.mujeres_nom, 0)} € y {formatNumber(ganancia_ult[0]?.hombres_nom, 0)} € corrientes). La brecha anual, del {formatNumber(ganancia_ult[0]?.brecha, 1)} %, era del {formatNumber(ganancia_ult[0]?.brecha_ini, 1)} % en {ganancia_ult[0]?.anio_ini}.

<LineChart
    data={ganancia_total_largo}
    x=anio_txt
    y=euros
    series=sexo
    yFmt='#,##0" €"'
    yAxisTitle="euros de {ganancia_ult[0]?.anio_base} al año"
    startingAtZero={false}
    seriesColors={{'Mujeres': '#b91c1c', 'Hombres': '#1d4ed8'}}
    title="Ganancia media anual por trabajador, en euros constantes"
/>

### Elaboración propia: cuánto se debe a las horas y cuánto al salario por hora

La ganancia anual es el salario por hora multiplicado por las horas pagadas en el año. Dividiendo una por otro se obtienen las horas pagadas de cada sexo y se puede repartir la brecha. En {descomp_ult[0]?.anio} a las mujeres se les pagaron de media el {formatNumber(descomp_ult[0]?.horas_relativas_pct, 0)} % de las horas que a los hombres. Del total de la brecha anual, el **{formatNumber(descomp_ult[0]?.parte_horas_pct, 0)} %** se debe a que se les pagan menos horas (más jornada parcial, contratos que no duran todo el año, menos horas extra y complementos) y el {formatNumber(descomp_ult[0]?.parte_hora_pct, 0)} % a que cobran menos por hora.

<LineChart
    data={descomp_es_largo}
    x=anio_txt
    y=brecha
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% de lo que ganan los hombres"
    seriesColors={{'Brecha en la ganancia anual': '#b91c1c', 'Brecha en la ganancia por hora': '#f59e0b'}}
    title="Brecha anual y brecha por hora en España (INE, %)"
/>

<DataTable data={descomp_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=ccaa title="Comunidad"/>
    <Column id=brecha_anual_pct title="Brecha anual" fmt='0.0"%"' contentType=bar barColor="#fecaca"/>
    <Column id=brecha_hora_pct title="Brecha por hora" fmt='0.0"%"'/>
    <Column id=horas_relativas_pct title="Horas pagadas de ellas (% de las de ellos)" fmt='0'/>
    <Column id=parte_horas_pct title="Parte de la brecha por horas" fmt='0"%"'/>
</DataTable>

Elaboración propia a partir del INE (Encuesta anual de estructura salarial, tablas 28191 y 30046). La parte de la brecha se reparte en logaritmos para que las dos sumen el 100 %; [método](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md). La encuesta no da Ceuta ni Melilla.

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
    title="Brecha en la ganancia media anual por comunidad, {ganancia_ccaa_mapa[0]?.anio} (%)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'brecha_media_pct', title: 'Brecha', fmt: '0.0"%"'},
        {id: 'media_mujeres_eur_real', title: 'Mujeres (€ constantes)', fmt: '#,##0'},
        {id: 'media_hombres_eur_real', title: 'Hombres (€ constantes)', fmt: '#,##0'}
    ]}
/>

## La brecha crece con la edad

En {ganancia_edad_resumen[0]?.anio} la brecha anual entre los 25 y los 29 años era del {formatNumber(ganancia_edad_resumen[0]?.joven, 1)} %, y entre los 55 y los 59 años del {formatNumber(ganancia_edad_resumen[0]?.mayor, 1)} %. Las mujeres de más edad acumulan más años de jornada parcial y de interrupciones por cuidados, y se concentran en ocupaciones con menos complementos de antigüedad y de puesto. La serie permite ver si la brecha de cada edad se cierra con el tiempo.

<LineChart
    data={ganancia_edad}
    x=anio_txt
    y=brecha_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% de lo que ganan los hombres"
    colorPalette={['#fca5a5', '#f87171', '#dc2626', '#991b1b', '#450a0a']}
    title="Brecha en la ganancia anual por edad (%)"
/>

Elaboración propia a partir del INE (Encuesta anual de estructura salarial, tabla 28189).

<BarChart
    data={ganancia_ocupacion}
    x=grupo
    y=brecha_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    fillColor="#b91c1c"
    title="Brecha en la ganancia anual por ocupación, {ganancia_ocupacion[0]?.anio} (%)"
/>

<LineChart
    data={ganancia_jornada}
    x=anio_txt
    y=brecha_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% de lo que ganan los hombres"
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Brecha en la ganancia anual por tipo de jornada (%)"
/>

Fuente: INE, Encuesta anual de estructura salarial (tablas 28186 y 28187). La evolución general de los sueldos está en [Salarios](/economia/salarios).

## Trabajan menos mujeres, y más a tiempo parcial para cuidar

En {empleo_ult[0]?.anio} trabajaba el **{formatNumber(empleo_ult[0]?.emp_m, 1)} %** de las mujeres de 20 a 64 años y el {formatNumber(empleo_ult[0]?.emp_h, 1)} % de los hombres; la media de las mujeres de la UE-27 era del {formatNumber(empleo_ult[0]?.emp_m_ue, 1)} %. La tasa de paro de las mujeres era del {formatNumber(empleo_ult[0]?.paro_m, 1)} %, frente al {formatNumber(empleo_ult[0]?.paro_h, 1)} % de los hombres.

<LineChart
    data={empleo_es}
    x=anio_txt
    y=tasa
    series=sexo
    yFmt='0"%"'
    yAxisTitle="% de la población de 20 a 64 años"
    startingAtZero={false}
    seriesColors={{'Mujeres': '#b91c1c', 'Hombres': '#1d4ed8'}}
    title="Tasa de empleo de 20 a 64 años en España"
/>

<LineChart
    data={empleo_brecha}
    x=anio_txt
    y=brecha_pp
    series=territorio
    yFmt='0.0'
    yAxisTitle="puntos"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Diferencia entre la tasa de empleo de hombres y mujeres (puntos)"
/>

El {formatNumber(empleo_ult[0]?.parc_m, 1)} % de las mujeres ocupadas trabaja a tiempo parcial, frente al {formatNumber(empleo_ult[0]?.parc_h, 1)} % de los hombres. Entre quienes trabajan a tiempo parcial, el {formatNumber(empleo_ult[0]?.cuid_m, 1)} % de las mujeres lo hace por cuidar de niños, mayores o personas dependientes; entre los hombres, el {formatNumber(empleo_ult[0]?.cuid_h, 1)} %. Y el {formatNumber(empleo_ult[0]?.inact_m, 1)} % de todas las mujeres de 15 a 64 años no trabaja ni busca empleo por esos cuidados ({formatNumber(empleo_ult[0]?.inact_h, 1)} % de los hombres; {formatNumber(empleo_ult[0]?.inact_m_ue, 1)} % de las mujeres en la UE-27).

<LineChart
    data={parcialidad}
    x=anio_txt
    y=tasa
    series=serie
    yFmt='0"%"'
    yAxisTitle="% de los ocupados de 15 a 64 años"
    seriesColors={{'España, mujeres': '#b91c1c', 'España, hombres': '#fca5a5', 'Media UE-27, mujeres': '#1d4ed8', 'Media UE-27, hombres': '#93c5fd'}}
    title="Ocupados a tiempo parcial por sexo (%)"
/>

<LineChart
    data={inactividad_cuidados}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% de las mujeres de 15 a 64 años"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Mujeres inactivas por cuidar de niños, mayores o dependientes (%)"
/>

<DataTable data={mercado_ult} rows=all>
    <Column id=indicador_nombre title="Indicador"/>
    <Column id=es_mujeres title="España, mujeres" fmt='0.0"%"'/>
    <Column id=es_hombres title="España, hombres" fmt='0.0"%"'/>
    <Column id=ue_mujeres title="UE-27, mujeres" fmt='0.0"%"'/>
    <Column id=ue_hombres title="UE-27, hombres" fmt='0.0"%"'/>
    <Column id=anio title="Año" fmt='0'/>
</DataTable>

Fuente: Eurostat, Encuesta de Población Activa (lfsi_emp_a, une_rt_a, lfsa_eppga, lfsa_epgar, lfsa_igar). Los permisos de nacimiento y cuidado del menor que publica la Seguridad Social distinguen entre primer y segundo progenitor, no por sexo, por lo que no se incluyen aquí. El paro registrado y la EPA están en [Paro](/economia/paro).

## Las pensiones de las mujeres son más bajas

La brecha en los salarios y en los años cotizados se arrastra a la jubilación. En {pensiones_ult[0]?.anio} la pensión media de las mujeres de 65 y más años era un **{formatNumber(pensiones_ult[0]?.es, 1)} %** inferior a la de los hombres, frente al {formatNumber(pensiones_ult[0]?.ue, 1)} % en la UE-27.

<LineChart
    data={pensiones}
    x=anio_txt
    y=brecha_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de la pensión media de los hombres"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Brecha de género en las pensiones, 65 y más años (%)"
/>

Fuente: Eurostat (ilc_pnp13), a partir de la Encuesta de condiciones de vida. Cuenta todas las pensiones que recibe cada persona, también las de viudedad. Las pensiones contributivas están en [Pensiones](/cuentas-publicas/pensiones).

## Cerca de la paridad en parlamentos y consejos, lejos en alcaldías y en la dirección de empresas

En {poder_ult[0]?.anio_parlamento} el {formatNumber(poder_ult[0]?.parlamento, 1)} % de los escaños del parlamento nacional eran de mujeres. En los consejos de administración de las mayores empresas cotizadas, el {formatNumber(poder_ult[0]?.consejos, 1)} % (media UE-27: {formatNumber(poder_ult[0]?.consejos_ue, 1)} %; {formatNumber(poder_ult[0]?.consejos_inicio, 1)} % en {poder_ult[0]?.consejos_anio_inicio}), y solo el {formatNumber(poder_ult[0]?.ceo, 1)} % de sus consejeros delegados eran mujeres. En {poder_ult[0]?.alcaldesas_anio} el **{formatNumber(poder_ult[0]?.alcaldesas, 1)} %** de los alcaldes eran alcaldesas ({formatNumber(poder_ult[0]?.alcaldesas_inicio, 1)} % en {poder_ult[0]?.alcaldesas_anio_inicio}; media UE-27: {formatNumber(poder_ult[0]?.alcaldesas_ue, 1)} %).

<DataTable data={poder_tabla} rows=all>
    <Column id=cargo title="Cargo"/>
    <Column id=espana title="España" fmt='0.0"%"'/>
    <Column id=ue title="UE-27" fmt='0.0"%"'/>
    <Column id=espana_inicio title="España, primer año" fmt='0.0"%"'/>
    <Column id=anio_inicio title="Primer año" fmt='0'/>
    <Column id=anio title="Año" fmt='0'/>
</DataTable>

<LineChart
    data={poder_parlamento}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de mujeres"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Mujeres en el parlamento nacional (%)"
/>

<LineChart
    data={poder_consejos}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de mujeres"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Mujeres en los consejos de administración de las mayores cotizadas (%)"
/>

<LineChart
    data={poder_alcaldias}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de los alcaldes"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Alcaldesas (%)"
/>

En los parlamentos autonómicos, el {formatNumber(ccaa_presidentas[0]?.diputadas, 1)} % de los escaños eran de mujeres en {ccaa_presidentas[0]?.anio}, y el {formatNumber(ccaa_presidentas[0]?.consejeras, 1)} % de los miembros de los gobiernos autonómicos. {ccaa_presidentas[0]?.presidentas_gobierno} de las 17 comunidades tenían presidenta.

<BarChart
    data={ccaa_parlamentos}
    x=ccaa
    y=mujeres_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    fillColor="#b91c1c"
    title="Mujeres en los parlamentos autonómicos, {ccaa_parlamentos[0]?.anio} (%)"
/>

Fuentes: Eurostat (sdg_05_50) para el parlamento y el gobierno nacionales, e Instituto Europeo de la Igualdad de Género (EIGE), base de datos de mujeres y hombres en la toma de decisiones, para consejos, alcaldías y comunidades. Los consejos son los de las mayores empresas cotizadas de cada país (hasta 50). Más sobre cargos públicos en [Elecciones](/sociedad/elecciones).

## Pocas mujeres en ciencias e ingenierías

En {stem_ult[0]?.anio} las mujeres eran el {formatNumber(stem_ult[0]?.total, 1)} % de quienes terminaron estudios superiores en España, pero solo el **{formatNumber(stem_ult[0]?.stem, 1)} %** de los titulados en ciencias naturales, matemáticas, estadística, informática, ingenierías, industria y construcción (media UE-27: {formatNumber(stem_ult[0]?.stem_ue, 1)} %).

<LineChart
    data={stem}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de mujeres entre los titulados"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Mujeres entre los titulados superiores en ciencias, informática e ingenierías (%)"
/>

Fuente: Eurostat (educ_uoe_grad02), titulados de educación superior (niveles CINE 5 a 8) en los campos 05, 06 y 07. Más sobre estudios en [Educación](/sociedad/educacion).

## Índice de igualdad de género: España, por encima de la media europea

El Instituto Europeo de la Igualdad de Género (EIGE) resume en un índice de 1 a 100 la igualdad en trabajo, dinero, conocimiento, uso del tiempo, poder y salud. En la edición de {eige_ult[0]?.anio}, España obtuvo **{formatNumber(eige_ult[0]?.es, 1)} puntos** frente a {formatNumber(eige_ult[0]?.ue, 1)} de media en la UE-27, y ocupa el puesto {eige_ult[0]?.puesto} de 27. El EIGE cambió el método en esta edición y no publica una serie comparable con las anteriores.

<BarChart
    data={eige_paises}
    x=territorio
    y=puntuacion
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Índice de igualdad de género, {eige_ult[0]?.anio} (1 a 100)"
/>

<DataTable data={eige_dominios} rows=all>
    <Column id=dominio title="Dominio"/>
    <Column id=espana title="España" fmt='0.0'/>
    <Column id=ue title="UE-27" fmt='0.0'/>
    <Column id=puesto title="Puesto de España en la UE" fmt='0'/>
</DataTable>

Fuente: EIGE, Gender Equality Index (base de datos de estadísticas de género). La violencia contra las mujeres tiene su propia página: [Violencia de género](/sociedad/violencia-de-genero).
