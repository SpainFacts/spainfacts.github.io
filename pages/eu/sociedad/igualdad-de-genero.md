---
title: "Emakumeak eta gizonak: enplegua, soldatak eta boterea"
description: "Genero-soldata arrakala orduko eta urteko, adinaren, lanbidearen eta erkidegoaren arabera; zenbat dagokion orduei eta zenbat orduko soldatari; enplegua, langabezia, lanaldi partziala eta zaintza; emakumeak parlamentuetan, gobernuetan, kontseiluetan eta alkatetzetan; zientzia eta ingeniaritzako tituludunak; eta EIGEren berdintasun-indizea, EBrekin alderatuta."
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

# ⚖️ Emakumeak eta gizonak: enplegua, soldatak eta boterea

Espainian emakumeek gizonen aldean zenbat kobratzen duten eta zergatik, zenbatek egiten duten lan eta zenbatek uzten duten zaintzeko, eta zenbatek dituzten eserlekuak, gobernu-karguak, alkatetzak eta administrazio-kontseiluetako postuak. Datu bakoitza EBko batez bestekoarekin eta Alemania, Frantzia, Italia eta Portugalekin alderatzen da, eta euroak **inflazioa kenduta** daude. Bi kalkulu geureak dira: urteko arrakalaren zenbat dagokien ordaindutako orduei eta zenbat orduko soldatari, eta nola aldatzen den arrakala adinarekin.

<Grid cols=4>
    <KpiCard
        title="Orduko soldata-arrakala"
        value={brecha_hora_ult[0]?.es}
        formattedValue="{formatNumber(brecha_hora_ult[0]?.es, 1)} %"
        period="{brecha_hora_ult[0]?.anio} · EB-27ko batez bestekoa: {formatNumber(brecha_hora_ult[0]?.ue, 1)} %"
        direction="positive-down"
        source="Eurostat"
        sparklineData={brecha_hora_es.map(d => ({...d, y: d.brecha_pct}))}
    />
    <KpiCard
        title="Urteko irabazien arrakala"
        value={ganancia_ult[0]?.brecha}
        formattedValue="{formatNumber(ganancia_ult[0]?.brecha, 1)} %"
        period="{ganancia_ult[0]?.anio} · {formatNumber(ganancia_ult[0]?.diferencia, 0)} € urtean, {ganancia_ult[0]?.anio_base}ko eurotan"
        direction="positive-down"
        source="INE"
        sparklineData={ganancia_total.map(d => ({...d, y: d.brecha_pct}))}
    />
    <KpiCard
        title="Emakumeen enplegu-tasa"
        value={empleo_ult[0]?.emp_m}
        formattedValue="{formatNumber(empleo_ult[0]?.emp_m, 1)} %"
        period="{empleo_ult[0]?.anio} · 20 eta 64 urte bitartean · gizonak: {formatNumber(empleo_ult[0]?.emp_h, 1)} %"
        direction="positive-up"
        source="Eurostat (EPA)"
        sparklineData={empleo_brecha_es.map(d => ({...d, y: d.mujeres_pct}))}
    />
    <KpiCard
        title="Genero-berdintasunaren indizea"
        value={eige_ult[0]?.es}
        formattedValue="{formatNumber(eige_ult[0]?.es, 1)}"
        period="{eige_ult[0]?.anio} · 1etik 100era · EB-27ko batez bestekoa: {formatNumber(eige_ult[0]?.ue, 1)}"
        direction="positive-up"
        source="EIGE"
    />
</Grid>

## Orduko soldata-arrakala Europako batez bestekoa baino txikiagoa da

Doitu gabeko genero-soldata arrakalak emakumeen orduko batez besteko irabazi gordina gizonenarekin alderatzen du, 10 langile edo gehiagoko enpresetan. {brecha_hora_ult[0]?.anio}an Espainian emakumeek orduko **{formatNumber(brecha_hora_ult[0]?.es, 1)} %** gutxiago kobratzen zuten gizonek baino; EB-27n batez bestekoa {formatNumber(brecha_hora_ult[0]?.ue, 1)} % zen; {brecha_hora_ult[0]?.anio_ini}an aldea {formatNumber(brecha_hora_ult[0]?.es_2008, 1)} % zen. Arrakala "doitu gabea" da: ez ditu lanpostu bereko emakumeak eta gizonak alderatzen, emakume guztiak gizon guztiekin baizik; beraz, soldata txikiagoko sektore eta lanbideetan lan egiten dutela ere jasotzen du.

<LineChart
    data={brecha_hora}
    x=anio_txt
    y=brecha_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="gizonen orduko irabaziaren %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Doitu gabeko genero-soldata arrakala (%)"
/>

<MapaMundo data={brecha_hora_mapa} vista="europa" decimales={1} unidad="%" sentido="negativo" title="Doitu gabeko genero-soldata arrakala EBn, {brecha_hora_mapa[0]?.anio} (%)" height={520} />

Arrakala asko aldatzen da jarduera-sektorearen arabera (NACE sailkapena), eta handitu egiten da adinarekin eta lanaldi partzialean. Balio negatibo batek esan nahi du talde horretan emakumeek orduko gehiago kobratzen dutela. Eurostatek ez du EB-27ko batez bestekoa xehetasun honekin argitaratzen; horregatik, taulak Alemania, Frantzia, Italia eta Portugalekin alderatzen du.

<BarChart
    data={brecha_sector}
    x=grupo
    y=espana
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    fillColor="#b91c1c"
    title="Orduko soldata-arrakala jarduera-sektorearen arabera Espainian, {brecha_sector[0]?.anio} (%)"
/>

<DataTable data={brecha_edad_jornada} rows=all>
    <Column id=desglose title="Banakapena"/>
    <Column id=grupo title="Taldea"/>
    <Column id=espana title="Espainia" fmt='0.0"%"'/>
    <Column id=alemania title="Alemania" fmt='0.0"%"'/>
    <Column id=francia title="Frantzia" fmt='0.0"%"'/>
    <Column id=italia title="Italia" fmt='0.0"%"'/>
    <Column id=portugal title="Portugal" fmt='0.0"%"'/>
    <Column id=anio title="Urtea" fmt='0'/>
</DataTable>

Iturria: Eurostat, doitu gabeko genero-soldata arrakala (earn_gr_gpgr2, earn_gr_gpgr2ag eta earn_gr_gpgr2wt), Soldaten Egituraren Inkestatik abiatuta.

## Urtean, aldea handiagoa da

INEren Soldaten Egituraren urteko Inkestak langile bakoitzaren urteko irabazi gordina neurtzen du. {ganancia_ult[0]?.anio}an emakume batek batez beste **{formatNumber(ganancia_ult[0]?.mujeres, 0)} €** irabazi zituen eta gizon batek **{formatNumber(ganancia_ult[0]?.hombres, 0)} €**, {ganancia_ult[0]?.anio_base}ko eurotan ({formatNumber(ganancia_ult[0]?.mujeres_nom, 0)} € eta {formatNumber(ganancia_ult[0]?.hombres_nom, 0)} € korronte). Urteko arrakala {formatNumber(ganancia_ult[0]?.brecha, 1)} % da; {ganancia_ult[0]?.anio_ini}an {formatNumber(ganancia_ult[0]?.brecha_ini, 1)} % zen.

<LineChart
    data={ganancia_total_largo}
    x=anio_txt
    y=euros
    series=sexo
    yFmt='#,##0" €"'
    yAxisTitle="{ganancia_ult[0]?.anio_base}ko euroak urtean"
    startingAtZero={false}
    seriesColors={{'Mujeres': '#b91c1c', 'Hombres': '#1d4ed8'}}
    title="Langile bakoitzaren urteko batez besteko irabazia, euro konstantetan"
/>

### Kalkulu propioa: zenbat dagokien orduei eta zenbat orduko soldatari

Urteko irabazia orduko soldata bider urtean ordaindutako orduak da. Bata bestearekin zatituta, sexu bakoitzaren ordaindutako orduak lortzen dira, eta arrakala bana daiteke. {descomp_ult[0]?.anio}an emakumeei gizonei ordaindutako orduen {formatNumber(descomp_ult[0]?.horas_relativas_pct, 0)} % ordaindu zitzaien batez beste. Urteko arrakala osoaren **{formatNumber(descomp_ult[0]?.parte_horas_pct, 0)} %** ordu gutxiago ordaintzen zaizkielako da (lanaldi partzial gehiago, urte osoa irauten ez duten kontratuak, aparteko ordu eta osagarri gutxiago), eta {formatNumber(descomp_ult[0]?.parte_hora_pct, 0)} % orduko gutxiago kobratzen dutelako.

<LineChart
    data={descomp_es_largo}
    x=anio_txt
    y=brecha
    series=serie
    yFmt='0.0"%"'
    yAxisTitle="gizonek irabazten dutenaren %"
    seriesColors={{'Brecha en la ganancia anual': '#b91c1c', 'Brecha en la ganancia por hora': '#f59e0b'}}
    title="Urteko arrakala eta orduko arrakala Espainian (INE, %)"
/>

<DataTable data={descomp_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=ccaa title="Erkidegoa"/>
    <Column id=brecha_anual_pct title="Urteko arrakala" fmt='0.0"%"' contentType=bar barColor="#fecaca"/>
    <Column id=brecha_hora_pct title="Orduko arrakala" fmt='0.0"%"'/>
    <Column id=horas_relativas_pct title="Emakumeei ordaindutako orduak (gizonenen %)" fmt='0'/>
    <Column id=parte_horas_pct title="Orduei dagokien arrakala-zatia" fmt='0"%"'/>
</DataTable>

Kalkulu propioa, INEren datuetatik abiatuta (Soldaten Egituraren urteko Inkesta, 28191 eta 30046 taulak). Arrakala logaritmotan banatzen da, bi zatiek 100 % batu dezaten; [metodoa](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/genero.md). Inkestak ez ditu Ceuta eta Melilla ematen.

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
    title="Urteko batez besteko irabaziaren arrakala erkidegoka, {ganancia_ccaa_mapa[0]?.anio} (%)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'brecha_media_pct', title: 'Arrakala', fmt: '0.0"%"'},
        {id: 'media_mujeres_eur_real', title: 'Emakumeak (€ konstanteak)', fmt: '#,##0'},
        {id: 'media_hombres_eur_real', title: 'Gizonak (€ konstanteak)', fmt: '#,##0'}
    ]}
/>

## Arrakala handitu egiten da adinarekin

{ganancia_edad_resumen[0]?.anio}an urteko arrakala {formatNumber(ganancia_edad_resumen[0]?.joven, 1)} % zen 25 eta 29 urte bitartekoen artean, eta {formatNumber(ganancia_edad_resumen[0]?.mayor, 1)} % 55 eta 59 urte bitartekoen artean. Adin handiagoko emakumeek lanaldi partzialeko eta zaintzagatiko etenaldietako urte gehiago metatzen dituzte, eta antzinatasun- eta lanpostu-osagarri gutxiagoko lanbideetan biltzen dira. Serieak erakusten du adin bakoitzeko arrakala denborarekin ixten ari den.

<LineChart
    data={ganancia_edad}
    x=anio_txt
    y=brecha_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="gizonek irabazten dutenaren %"
    colorPalette={['#fca5a5', '#f87171', '#dc2626', '#991b1b', '#450a0a']}
    title="Urteko irabazien arrakala adinaren arabera (%)"
/>

Kalkulu propioa, INEren datuetatik abiatuta (Soldaten Egituraren urteko Inkesta, 28189 taula).

<BarChart
    data={ganancia_ocupacion}
    x=grupo
    y=brecha_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    fillColor="#b91c1c"
    title="Urteko irabazien arrakala lanbidearen arabera, {ganancia_ocupacion[0]?.anio} (%)"
/>

<LineChart
    data={ganancia_jornada}
    x=anio_txt
    y=brecha_pct
    series=grupo
    yFmt='0"%"'
    yAxisTitle="gizonek irabazten dutenaren %"
    colorPalette={['#b91c1c', '#f59e0b']}
    title="Urteko irabazien arrakala lanaldi motaren arabera (%)"
/>

Iturria: INE, Soldaten Egituraren urteko Inkesta (28186 eta 28187 taulak). Soldaten bilakaera orokorra [Soldatak](/eu/economia/salarios) orrian dago.

## Emakume gutxiagok egiten dute lan, eta gehiagok lanaldi partzialean zaintzeko

{empleo_ult[0]?.anio}an 20 eta 64 urte bitarteko emakumeen **{formatNumber(empleo_ult[0]?.emp_m, 1)} %** ari zen lanean, eta gizonen {formatNumber(empleo_ult[0]?.emp_h, 1)} %; EB-27ko emakumeen batez bestekoa {formatNumber(empleo_ult[0]?.emp_m_ue, 1)} % zen. Emakumeen langabezia-tasa {formatNumber(empleo_ult[0]?.paro_m, 1)} % zen, eta gizonena {formatNumber(empleo_ult[0]?.paro_h, 1)} %.

<LineChart
    data={empleo_es}
    x=anio_txt
    y=tasa
    series=sexo
    yFmt='0"%"'
    yAxisTitle="20 eta 64 urte bitarteko biztanleen %"
    startingAtZero={false}
    seriesColors={{'Mujeres': '#b91c1c', 'Hombres': '#1d4ed8'}}
    title="20 eta 64 urte bitartekoen enplegu-tasa Espainian"
/>

<LineChart
    data={empleo_brecha}
    x=anio_txt
    y=brecha_pp
    series=territorio
    yFmt='0.0'
    yAxisTitle="puntuak"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Gizonen eta emakumeen enplegu-tasen arteko aldea (puntuak)"
/>

Emakume langileen {formatNumber(empleo_ult[0]?.parc_m, 1)} % lanaldi partzialean ari da, eta gizonen {formatNumber(empleo_ult[0]?.parc_h, 1)} %. Lanaldi partzialean ari direnen artean, emakumeen {formatNumber(empleo_ult[0]?.cuid_m, 1)} % haurrak, adinekoak edo mendeko pertsonak zaintzeko ari da horrela; gizonen artean, {formatNumber(empleo_ult[0]?.cuid_h, 1)} %. Eta 15 eta 64 urte bitarteko emakume guztien {formatNumber(empleo_ult[0]?.inact_m, 1)} %-k ez du lanik egiten ezta bilatzen ere zaintza horiengatik (gizonen {formatNumber(empleo_ult[0]?.inact_h, 1)} %; EB-27ko emakumeen {formatNumber(empleo_ult[0]?.inact_m_ue, 1)} %).

<LineChart
    data={parcialidad}
    x=anio_txt
    y=tasa
    series=serie
    yFmt='0"%"'
    yAxisTitle="15 eta 64 urte bitarteko langileen %"
    seriesColors={{'España, mujeres': '#b91c1c', 'España, hombres': '#fca5a5', 'Media UE-27, mujeres': '#1d4ed8', 'Media UE-27, hombres': '#93c5fd'}}
    title="Lanaldi partzialeko langileak sexuaren arabera (%)"
/>

<LineChart
    data={inactividad_cuidados}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0.0"%"'
    yAxisTitle="15 eta 64 urte bitarteko emakumeen %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Haurrak, adinekoak edo mendekoak zaintzeagatik inaktibo dauden emakumeak (%)"
/>

<DataTable data={mercado_ult} rows=all>
    <Column id=indicador_nombre title="Adierazlea"/>
    <Column id=es_mujeres title="Espainia, emakumeak" fmt='0.0"%"'/>
    <Column id=es_hombres title="Espainia, gizonak" fmt='0.0"%"'/>
    <Column id=ue_mujeres title="EB-27, emakumeak" fmt='0.0"%"'/>
    <Column id=ue_hombres title="EB-27, gizonak" fmt='0.0"%"'/>
    <Column id=anio title="Urtea" fmt='0'/>
</DataTable>

Iturria: Eurostat, Biztanleria Aktiboaren Inkesta (lfsi_emp_a, une_rt_a, lfsa_eppga, lfsa_epgar, lfsa_igar). Gizarte Segurantzak argitaratzen dituen jaiotza- eta adingabeen zaintzarako baimenek lehen eta bigarren gurasoa bereizten dituzte, ez sexua; horregatik ez dira hemen sartzen. Erregistratutako langabezia eta BAI [Langabezia](/eu/economia/paro) orrian daude.

## Emakumeen pentsioak txikiagoak dira

Soldatetako eta kotizatutako urteetako arrakala erretiroraino iristen da. {pensiones_ult[0]?.anio}an 65 urte edo gehiagoko emakumeen batez besteko pentsioa gizonena baino **{formatNumber(pensiones_ult[0]?.es, 1)} %** txikiagoa zen; EB-27n, {formatNumber(pensiones_ult[0]?.ue, 1)} %.

<LineChart
    data={pensiones}
    x=anio_txt
    y=brecha_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="gizonen batez besteko pentsioaren %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Pentsioetako genero-arrakala, 65 urte edo gehiago (%)"
/>

Iturria: Eurostat (ilc_pnp13), Bizi Baldintzen Inkestatik abiatuta. Pertsona bakoitzak jasotzen dituen pentsio guztiak zenbatzen ditu, alarguntasunekoak barne. Kotizaziopeko pentsioak [Pentsioak](/eu/cuentas-publicas/pensiones) orrian daude.

## Parekidetasunetik gertu parlamentuetan eta kontseiluetan, urrun alkatetzetan eta enpresen zuzendaritzan

{poder_ult[0]?.anio_parlamento}an parlamentu nazionaleko eserlekuen {formatNumber(poder_ult[0]?.parlamento, 1)} % emakumeena zen. Burtsan kotizatzen duten enpresa handienen administrazio-kontseiluetan, {formatNumber(poder_ult[0]?.consejos, 1)} % (EB-27ko batez bestekoa: {formatNumber(poder_ult[0]?.consejos_ue, 1)} %; {formatNumber(poder_ult[0]?.consejos_inicio, 1)} % {poder_ult[0]?.consejos_anio_inicio}an), eta kontseilari ordezkarien {formatNumber(poder_ult[0]?.ceo, 1)} % baino ez ziren emakumeak. {poder_ult[0]?.alcaldesas_anio}an alkateen **{formatNumber(poder_ult[0]?.alcaldesas, 1)} %** emakumeak ziren ({formatNumber(poder_ult[0]?.alcaldesas_inicio, 1)} % {poder_ult[0]?.alcaldesas_anio_inicio}ean; EB-27ko batez bestekoa: {formatNumber(poder_ult[0]?.alcaldesas_ue, 1)} %).

<DataTable data={poder_tabla} rows=all>
    <Column id=cargo title="Kargua"/>
    <Column id=espana title="Espainia" fmt='0.0"%"'/>
    <Column id=ue title="EB-27" fmt='0.0"%"'/>
    <Column id=espana_inicio title="Espainia, lehen urtea" fmt='0.0"%"'/>
    <Column id=anio_inicio title="Lehen urtea" fmt='0'/>
    <Column id=anio title="Urtea" fmt='0'/>
</DataTable>

<LineChart
    data={poder_parlamento}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="emakumeen %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Emakumeak parlamentu nazionalean (%)"
/>

<LineChart
    data={poder_consejos}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="emakumeen %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Emakumeak burtsan kotizatzen duten enpresa handienen administrazio-kontseiluetan (%)"
/>

<LineChart
    data={poder_alcaldias}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="alkateen %"
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Emakume alkateak (%)"
/>

Legebiltzar autonomikoetan, eserlekuen {formatNumber(ccaa_presidentas[0]?.diputadas, 1)} % emakumeena zen {ccaa_presidentas[0]?.anio}an, eta gobernu autonomikoetako kideen {formatNumber(ccaa_presidentas[0]?.consejeras, 1)} %. 17 erkidegoetatik {ccaa_presidentas[0]?.presidentas_gobierno}k zuten emakume bat buru.

<BarChart
    data={ccaa_parlamentos}
    x=ccaa
    y=mujeres_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    fillColor="#b91c1c"
    title="Emakumeak legebiltzar autonomikoetan, {ccaa_parlamentos[0]?.anio} (%)"
/>

Iturriak: Eurostat (sdg_05_50) parlamentu eta gobernu nazionalerako, eta Genero Berdintasunerako Europako Institutua (EIGE), erabakiak hartzeko guneetako emakume eta gizonen datu-basea, kontseilu, alkatetza eta erkidegoetarako. Kontseiluak herrialde bakoitzean burtsan kotizatzen duten enpresa handienenak dira (50 arte). Kargu publikoei buruz gehiago [Hauteskundeak](/eu/sociedad/elecciones) orrian.

## Emakume gutxi zientzietan eta ingeniaritzetan

{stem_ult[0]?.anio}an emakumeak Espainian goi-mailako ikasketak amaitu zituztenen {formatNumber(stem_ult[0]?.total, 1)} % ziren, baina natur zientzietako, matematikako, estatistikako, informatikako, ingeniaritzako, industriako eta eraikuntzako tituludunen **{formatNumber(stem_ult[0]?.stem, 1)} %** baino ez (EB-27ko batez bestekoa: {formatNumber(stem_ult[0]?.stem_ue, 1)} %).

<LineChart
    data={stem}
    x=anio_txt
    y=mujeres_pct
    series=territorio
    yFmt='0"%"'
    yAxisTitle="emakumeen % tituludunen artean"
    startingAtZero={false}
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Alemania': '#94a3b8', 'Francia': '#64748b', 'Italia': '#f59e0b', 'Portugal': '#0f766e'}}
    title="Emakumeak zientzia, informatika eta ingeniaritzako goi-mailako tituludunen artean (%)"
/>

Iturria: Eurostat (educ_uoe_grad02), goi-mailako hezkuntzako tituludunak (ISCED 5etik 8rako mailak) 05, 06 eta 07 arloetan. Ikasketei buruz gehiago [Hezkuntza](/eu/sociedad/educacion) orrian.

## Genero-berdintasunaren indizea: Espainia Europako batez bestekoaren gainetik

Genero Berdintasunerako Europako Institutuak (EIGE) 1etik 100erako indize batean laburbiltzen du berdintasuna lanean, diruan, ezagutzan, denboraren erabileran, boterean eta osasunean. {eige_ult[0]?.anio}ko edizioan Espainiak **{formatNumber(eige_ult[0]?.es, 1)} puntu** lortu zituen, EB-27ko batez bestekoaren {formatNumber(eige_ult[0]?.ue, 1)} puntuen aldean, eta 27tik {eige_ult[0]?.puesto}. postuan dago. EIGEk metodoa aldatu zuen edizio honetan, eta ez du aurrekoekin alderatzeko moduko seriea argitaratzen.

<BarChart
    data={eige_paises}
    x=territorio
    y=puntuacion
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    seriesColors={{'España': '#b91c1c', 'Media UE-27': '#1d4ed8', 'Otros países de la UE': '#94a3b8'}}
    title="Genero-berdintasunaren indizea, {eige_ult[0]?.anio} (1etik 100era)"
/>

<DataTable data={eige_dominios} rows=all>
    <Column id=dominio title="Esparrua"/>
    <Column id=espana title="Espainia" fmt='0.0'/>
    <Column id=ue title="EB-27" fmt='0.0'/>
    <Column id=puesto title="Espainiaren postua EBn" fmt='0'/>
</DataTable>

Iturria: EIGE, Gender Equality Index (genero-estatistiken datu-basea). Emakumeen aurkako indarkeriak bere orria du: [Genero-indarkeria](/eu/sociedad/violencia-de-genero).
