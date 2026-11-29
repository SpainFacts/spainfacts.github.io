---
title: "Dones i homes: ocupació, salaris i poder"
description: "Bretxa salarial de gènere per hora i per any, per edat, ocupació i comunitat; quina part es deu a les hores i quina al salari per hora; ocupació, atur, jornada parcial i cures; dones als parlaments, governs, consells i alcaldies; titulades en ciències i enginyeries; i índex d'igualtat de l'EIGE, comparats amb la UE."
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

# ⚖️ Dones i homes: ocupació, salaris i poder

Quant cobren les dones respecte als homes a Espanya i per què, quantes treballen i quantes ho deixen per tenir cura d'altres persones, i quantes ocupen escons, governs, alcaldies i consells d'administració. Cada dada es compara amb la mitjana de la UE i amb Alemanya, França, Itàlia i Portugal, i els euros van **descomptada la inflació**. Dos càlculs són d'elaboració pròpia: quina part de la bretxa anual es deu a les hores pagades i quina al salari per hora, i com canvia la bretxa amb l'edat.

<Grid cols=4>
    <KpiCard
        title="Bretxa salarial per hora"
        value={brecha_hora_ult[0]?.es}
        formattedValue="{formatNumber(brecha_hora_ult[0]?.es, 1)} %"
        period="{brecha_hora_ult[0]?.anio} · mitjana UE-27: {formatNumber(brecha_hora_ult[0]?.ue, 1)} %"
        direction="positive-down"
        source="Eurostat"
        sparklineData={brecha_hora_es.map(d => ({...d, y: d.brecha_pct}))}
    />
    <KpiCard
        title="Bretxa en el guany anual"
        value={ganancia_ult[0]?.brecha}
        formattedValue="{formatNumber(ganancia_ult[0]?.brecha, 1)} %"
        period="{ganancia_ult[0]?.anio} · {formatNumber(ganancia_ult[0]?.diferencia, 0)} € l'any en euros de {ganancia_ult[0]?.anio_base}"
        direction="positive-down"
        source="INE"
        sparklineData={ganancia_total.map(d => ({...d, y: d.brecha_pct}))}
    />
    <KpiCard
        title="Taxa d'ocupació de les dones"
        value={empleo_ult[0]?.emp_m}
        formattedValue="{formatNumber(empleo_ult[0]?.emp_m, 1)} %"
        period="{empleo_ult[0]?.anio} · 20 a 64 anys · homes: {formatNumber(empleo_ult[0]?.emp_h, 1)} %"
        direction="positive-up"
        source="Eurostat (EPA)"
        sparklineData={empleo_brecha_es.map(d => ({...d, y: d.mujeres_pct}))}
    />
    <KpiCard
        title="Índex d'igualtat de gènere"
        value={eige_ult[0]?.es}
        formattedValue="{formatNumber(eige_ult[0]?.es, 1)}"
        period="{eige_ult[0]?.anio} · d'1 a 100 · mitjana UE-27: {formatNumber(eige_ult[0]?.ue, 1)}"
        direction="positive-up"
        source="EIGE"
    />
</Grid>

## La bretxa salarial per hora és menor que la mitjana europea

La bretxa salarial sense ajustar compara el guany brut mitjà per hora de les dones amb el dels homes a les empreses de 10 o més treballadors. El {brecha_hora_ult[0]?.anio} les dones cobraven a Espanya per hora un **{formatNumber(brecha_hora_ult[0]?.es, 1)} %** menys que els homes, davant del {formatNumber(brecha_hora_ult[0]?.ue, 1)} % de mitjana a la UE-27; el {brecha_hora_ult[0]?.anio_ini} la diferència era del {formatNumber(brecha_hora_ult[0]?.es_2008, 1)} %. És una bretxa "sense ajustar": no compara dones i homes en el mateix lloc de treball, sinó totes amb tots, de manera que també recull que treballin en sectors i ocupacions pitjor pagats.

<LineChart
    data={brecha_hora}
    x=anio_txt
    y=brecha_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% del guany per hora dels homes"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Bretxa salarial de gènere sense ajustar (%)"
/>

<MapaMundo data={brecha_hora_mapa} vista="europa" decimales={1} unidad="%" sentido="negativo" title="Bretxa salarial de gènere sense ajustar a la UE, {brecha_hora_mapa[0]?.anio} (%)" height={520} />

La bretxa varia molt segons el sector d'activitat (classificació NACE) i creix amb l'edat i en la jornada parcial. Un valor negatiu indica que en aquell grup les dones cobren més per hora. Eurostat no publica la mitjana de la UE-27 amb aquest detall, per això la taula compara amb Alemanya, França, Itàlia i Portugal.

<BarChart
    data={brecha_sector}
    x=grupo
    y=espana
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#b91c1c"
    title="Bretxa salarial per hora per sector d'activitat a Espanya, {brecha_sector[0]?.anio} (%)"
/>

<DataTable data={brecha_edad_jornada} rows=all>
    <Column id=desglose title="Desglossament"/>
    <Column id=grupo title="Grup"/>
    <Column id=espana title="Espanya" fmt='0.0"%"'/>
    <Column id=alemania title="Alemanya" fmt='0.0"%"'/>
    <Column id=francia title="França" fmt='0.0"%"'/>
    <Column id=italia title="Itàlia" fmt='0.0"%"'/>
    <Column id=portugal title="Portugal" fmt='0.0"%"'/>
    <Column id=anio title="Any" fmt='0'/>
</DataTable>

Font: Eurostat, bretxa salarial de gènere sense ajustar (earn_gr_gpgr2, earn_gr_gpgr2ag i earn_gr_gpgr2wt), a partir de l'Enquesta d'estructura salarial.

## A l'any, la diferència és més gran

L'Enquesta anual d'estructura salarial de l'INE mesura el guany brut anual per treballador. El {ganancia_ult[0]?.anio} una dona va guanyar de mitjana **{formatNumber(ganancia_ult[0]?.mujeres, 0)} €** i un home **{formatNumber(ganancia_ult[0]?.hombres, 0)} €**, en euros de {ganancia_ult[0]?.anio_base} ({formatNumber(ganancia_ult[0]?.mujeres_nom, 0)} € i {formatNumber(ganancia_ult[0]?.hombres_nom, 0)} € corrents). La bretxa anual, del {formatNumber(ganancia_ult[0]?.brecha, 1)} %, era del {formatNumber(ganancia_ult[0]?.brecha_ini, 1)} % el {ganancia_ult[0]?.anio_ini}.

<LineChart
    data={ganancia_total_largo}
    x=anio_txt
    y=euros
    series=sexo
    yFmt='#,##0" €"'
    yAxisTitle="euros de {ganancia_ult[0]?.anio_base} l'any"
    startingAtZero={false}
    seriesColors={{'Mujeres': '#b91c1c', 'Hombres': '#1d4ed8'}}
    title="Guany mitjà anual per treballador, en euros constants"
/>

### Elaboració pròpia: quina part es deu a les hores i quina al salari per hora

El guany anual és el salari per hora multiplicat per les hores pagades durant l'any. Dividint l'un per l'altre s'obtenen les hores pagades de cada sexe i es pot repartir la bretxa. El {descomp_ult[0]?.anio} a les dones se'ls van pagar de mitjana el {formatNumber(descomp_ult[0]?.horas_relativas_pct, 0)} % de les hores que als homes. Del total de la bretxa anual, el **{formatNumber(descomp_ult[0]?.parte_horas_pct, 0)} %** es deu al fet que se'ls paguen menys hores (més jornada parcial, contractes que no duren tot l'any, menys hores extra i complements) i el {formatNumber(descomp_ult[0]?.parte_hora_pct, 0)} % al fet que cobren menys per hora.

<LineChart
    data={descomp_es_largo}
    x=anio_txt
    y=brecha
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="% del que guanyen els homes"
    seriesColors={{'Brecha en la ganancia anual': '#b91c1c', 'Brecha en la ganancia por hora': '#f59e0b'}}
    title="Bretxa anual i bretxa per hora a Espanya (INE, %)"
/>

<DataTable data={descomp_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=ccaa title="Comunitat"/>
    <Column id=brecha_anual_pct title="Bretxa anual" fmt='0.0"%"' contentType=bar barColor="#fecaca"/>
    <Column id=brecha_hora_pct title="Bretxa per hora" fmt='0.0"%"'/>
    <Column id=horas_relativas_pct title="Hores pagades a elles (% de les d'ells)" fmt='0'/>
    <Column id=parte_horas_pct title="Part de la bretxa per hores" fmt='0"%"'/>
</DataTable>

Elaboració pròpia a partir de l'INE (Enquesta anual d'estructura salarial, taules 28191 i 30046). La part de la bretxa es reparteix en logaritmes perquè les dues sumin el 100 %; [mètode](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md). L'enquesta no dona Ceuta ni Melilla.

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
    title="Bretxa en el guany mitjà anual per comunitat, {ganancia_ccaa_mapa[0]?.anio} (%)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'brecha_media_pct', title: 'Bretxa', fmt: '0.0"%"'},
        {id: 'media_mujeres_eur_real', title: 'Dones (€ constants)', fmt: '#,##0'},
        {id: 'media_hombres_eur_real', title: 'Homes (€ constants)', fmt: '#,##0'}
    ]}
/>

## La bretxa creix amb l'edat

El {ganancia_edad_resumen[0]?.anio} la bretxa anual entre els 25 i els 29 anys era del {formatNumber(ganancia_edad_resumen[0]?.joven, 1)} %, i entre els 55 i els 59 anys del {formatNumber(ganancia_edad_resumen[0]?.mayor, 1)} %. Les dones de més edat acumulen més anys de jornada parcial i d'interrupcions per cures, i es concentren en ocupacions amb menys complements d'antiguitat i de lloc. La sèrie permet veure si la bretxa de cada edat es tanca amb el temps.

<LineChart
    data={ganancia_edad}
    x=anio_txt
    y=brecha_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% del que guanyen els homes"
    colorPalette={['#fca5a5', '#f87171', '#dc2626', '#991b1b', '#450a0a']}
    title="Bretxa en el guany anual per edat (%)"
/>

Elaboració pròpia a partir de l'INE (Enquesta anual d'estructura salarial, taula 28189).

<BarChart
    data={ganancia_ocupacion}
    x=grupo
    y=brecha_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    fillColor="#b91c1c"
    title="Bretxa en el guany anual per ocupació, {ganancia_ocupacion[0]?.anio} (%)"
/>

<LineChart
    data={ganancia_jornada}
    x=anio_txt
    y=brecha_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="% del que guanyen els homes"
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Bretxa en el guany anual per tipus de jornada (%)"
/>

Font: INE, Enquesta anual d'estructura salarial (taules 28186 i 28187). L'evolució general dels sous és a [Salaris](/ca/economia/salarios).

## Treballen menys dones, i més a temps parcial per tenir cura d'altres persones

El {empleo_ult[0]?.anio} treballava el **{formatNumber(empleo_ult[0]?.emp_m, 1)} %** de les dones de 20 a 64 anys i el {formatNumber(empleo_ult[0]?.emp_h, 1)} % dels homes; la mitjana de les dones de la UE-27 era del {formatNumber(empleo_ult[0]?.emp_m_ue, 1)} %. La taxa d'atur de les dones era del {formatNumber(empleo_ult[0]?.paro_m, 1)} %, davant del {formatNumber(empleo_ult[0]?.paro_h, 1)} % dels homes.

<LineChart
    data={empleo_es}
    x=anio_txt
    y=tasa
    series=sexo
    yFmt='0"%"'
    yAxisTitle="% de la població de 20 a 64 anys"
    startingAtZero={false}
    seriesColors={{'Mujeres': '#b91c1c', 'Hombres': '#1d4ed8'}}
    title="Taxa d'ocupació de 20 a 64 anys a Espanya"
/>

<LineChart
    data={empleo_brecha}
    x=anio_txt
    y=brecha_pp
    series=territorio
    yFmt='0.0'
    yAxisTitle="punts"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Diferència entre la taxa d'ocupació d'homes i dones (punts)"
/>

El {formatNumber(empleo_ult[0]?.parc_m, 1)} % de les dones ocupades treballa a temps parcial, davant del {formatNumber(empleo_ult[0]?.parc_h, 1)} % dels homes. Entre els qui treballen a temps parcial, el {formatNumber(empleo_ult[0]?.cuid_m, 1)} % de les dones ho fa per tenir cura d'infants, gent gran o persones dependents; entre els homes, el {formatNumber(empleo_ult[0]?.cuid_h, 1)} %. I el {formatNumber(empleo_ult[0]?.inact_m, 1)} % de totes les dones de 15 a 64 anys no treballa ni busca feina per aquestes cures ({formatNumber(empleo_ult[0]?.inact_h, 1)} % dels homes; {formatNumber(empleo_ult[0]?.inact_m_ue, 1)} % de les dones a la UE-27).

<LineChart
    data={parcialidad}
    x=anio_txt
    y=tasa
    series=serie
    yFmt='0"%"'
    yAxisTitle="% dels ocupats de 15 a 64 anys"
    seriesColors={{'España, mujeres': '#b91c1c', 'España, hombres': '#fca5a5', 'Media UE-27, mujeres': '#1d4ed8', 'Media UE-27, hombres': '#93c5fd'}}
    title="Ocupats a temps parcial per sexe (%)"
/>

<LineChart
    data={inactividad_cuidados}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="% de les dones de 15 a 64 anys"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Dones inactives per tenir cura d'infants, gent gran o dependents (%)"
/>

<DataTable data={mercado_ult} rows=all>
    <Column id=indicador_nombre title="Indicador"/>
    <Column id=es_mujeres title="Espanya, dones" fmt='0.0"%"'/>
    <Column id=es_hombres title="Espanya, homes" fmt='0.0"%"'/>
    <Column id=ue_mujeres title="UE-27, dones" fmt='0.0"%"'/>
    <Column id=ue_hombres title="UE-27, homes" fmt='0.0"%"'/>
    <Column id=anio title="Any" fmt='0'/>
</DataTable>

Font: Eurostat, Enquesta de població activa (lfsi_emp_a, une_rt_a, lfsa_eppga, lfsa_epgar, lfsa_igar). Els permisos de naixement i cura del menor que publica la Seguretat Social distingeixen entre primer i segon progenitor, no per sexe, i per això no s'inclouen aquí. L'atur registrat i l'EPA són a [Atur](/ca/economia/paro).

## Les pensions de les dones són més baixes

La bretxa en els salaris i en els anys cotitzats s'arrossega a la jubilació. El {pensiones_ult[0]?.anio} la pensió mitjana de les dones de 65 anys o més era un **{formatNumber(pensiones_ult[0]?.es, 1)} %** inferior a la dels homes, davant del {formatNumber(pensiones_ult[0]?.ue, 1)} % a la UE-27.

<LineChart
    data={pensiones}
    x=anio_txt
    y=brecha_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de la pensió mitjana dels homes"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Bretxa de gènere en les pensions, 65 anys o més (%)"
/>

Font: Eurostat (ilc_pnp13), a partir de l'Enquesta de condicions de vida. Compta totes les pensions que rep cada persona, també les de viduïtat. Les pensions contributives són a [Pensions](/ca/cuentas-publicas/pensiones).

## A prop de la paritat als parlaments i als consells, lluny a les alcaldies i a la direcció d'empreses

El {poder_ult[0]?.anio_parlamento} el {formatNumber(poder_ult[0]?.parlamento, 1)} % dels escons del parlament nacional eren de dones. Als consells d'administració de les principals empreses cotitzades, el {formatNumber(poder_ult[0]?.consejos, 1)} % (mitjana UE-27: {formatNumber(poder_ult[0]?.consejos_ue, 1)} %; {formatNumber(poder_ult[0]?.consejos_inicio, 1)} % el {poder_ult[0]?.consejos_anio_inicio}), i només el {formatNumber(poder_ult[0]?.ceo, 1)} % dels seus consellers delegats eren dones. El {poder_ult[0]?.alcaldesas_anio} el **{formatNumber(poder_ult[0]?.alcaldesas, 1)} %** dels alcaldes eren alcaldesses ({formatNumber(poder_ult[0]?.alcaldesas_inicio, 1)} % el {poder_ult[0]?.alcaldesas_anio_inicio}; mitjana UE-27: {formatNumber(poder_ult[0]?.alcaldesas_ue, 1)} %).

<DataTable data={poder_tabla} rows=all>
    <Column id=cargo title="Càrrec"/>
    <Column id=espana title="Espanya" fmt='0.0"%"'/>
    <Column id=ue title="UE-27" fmt='0.0"%"'/>
    <Column id=espana_inicio title="Espanya, primer any" fmt='0.0"%"'/>
    <Column id=anio_inicio title="Primer any" fmt='0'/>
    <Column id=anio title="Any" fmt='0'/>
</DataTable>

<LineChart
    data={poder_parlamento}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de dones"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Dones al parlament nacional (%)"
/>

<LineChart
    data={poder_consejos}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de dones"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Dones als consells d'administració de les principals cotitzades (%)"
/>

<LineChart
    data={poder_alcaldias}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% dels alcaldes"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Alcaldesses (%)"
/>

Als parlaments autonòmics, el {formatNumber(ccaa_presidentas[0]?.diputadas, 1)} % dels escons eren de dones el {ccaa_presidentas[0]?.anio}, i el {formatNumber(ccaa_presidentas[0]?.consejeras, 1)} % dels membres dels governs autonòmics. {ccaa_presidentas[0]?.presidentas_gobierno} de les 17 comunitats tenien presidenta.

<BarChart
    data={ccaa_parlamentos}
    x=ccaa
    y=mujeres_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    fillColor="#b91c1c"
    title="Dones als parlaments autonòmics, {ccaa_parlamentos[0]?.anio} (%)"
/>

Fonts: Eurostat (sdg_05_50) per al parlament i el govern nacionals, i Institut Europeu de la Igualtat de Gènere (EIGE), base de dades de dones i homes en la presa de decisions, per a consells, alcaldies i comunitats. Els consells són els de les principals empreses cotitzades de cada país (fins a 50). Més sobre càrrecs públics a [Eleccions](/ca/sociedad/elecciones).

## Poques dones en ciències i enginyeries

El {stem_ult[0]?.anio} les dones eren el {formatNumber(stem_ult[0]?.total, 1)} % dels qui van acabar estudis superiors a Espanya, però només el **{formatNumber(stem_ult[0]?.stem, 1)} %** dels titulats en ciències naturals, matemàtiques, estadística, informàtica, enginyeries, indústria i construcció (mitjana UE-27: {formatNumber(stem_ult[0]?.stem_ue, 1)} %).

<LineChart
    data={stem}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="% de dones entre els titulats"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Dones entre els titulats superiors en ciències, informàtica i enginyeries (%)"
/>

Font: Eurostat (educ_uoe_grad02), titulats d'educació superior (nivells CINE 5 a 8) en els camps 05, 06 i 07. Més sobre estudis a [Educació](/ca/sociedad/educacion).

## Índex d'igualtat de gènere: Espanya, per sobre de la mitjana europea

L'Institut Europeu de la Igualtat de Gènere (EIGE) resumeix en un índex d'1 a 100 la igualtat en treball, diners, coneixement, ús del temps, poder i salut. En l'edició de {eige_ult[0]?.anio}, Espanya va obtenir **{formatNumber(eige_ult[0]?.es, 1)} punts** davant de {formatNumber(eige_ult[0]?.ue, 1)} de mitjana a la UE-27, i ocupa el lloc {eige_ult[0]?.puesto} de 27. L'EIGE va canviar el mètode en aquesta edició i no publica una sèrie comparable amb les anteriors.

<BarChart
    data={eige_paises}
    x=territorio
    y=puntuacion
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Índex d'igualtat de gènere, {eige_ult[0]?.anio} (1 a 100)"
/>

<DataTable data={eige_dominios} rows=all>
    <Column id=dominio title="Àmbit"/>
    <Column id=espana title="Espanya" fmt='0.0'/>
    <Column id=ue title="UE-27" fmt='0.0'/>
    <Column id=puesto title="Lloc d'Espanya a la UE" fmt='0'/>
</DataTable>

Font: EIGE, Gender Equality Index (base de dades d'estadístiques de gènere). La violència contra les dones té la seva pròpia pàgina: [Violència de gènere](/ca/sociedad/violencia-de-genero).
