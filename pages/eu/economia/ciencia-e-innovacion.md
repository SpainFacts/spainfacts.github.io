---
title: Zientzia eta berrikuntza
description: "Nork ordaintzen duen ikerketa Espainian, I+G+B arloko aurrekontu publikotik zenbat onartzen den eta zenbat gastatzen den benetan, zenbat urteko atzerapena duen Espainiak Europarekiko, ikertzaileak, doktoregoak, patenteak, artikulu zientifikoak eta enpresa berritzaileak."
i18n_origen: 340aa93f39fe
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql retraso
SELECT
    CAST(anio AS INTEGER) AS anio,
    es_pct_pib,
    ue_pct_pib,
    diferencia_pp,
    es_sobre_ue_pct,
    ritmo_es_pp_anual,
    ritmo_ue_pp_anual,
    anios_hasta_ue_actual,
    anios_hasta_3pct,
    anios_hasta_alcanzar_ue,
    anios_retraso_minimo
FROM mother.ciencia_retraso_ue
ORDER BY anio
```

```sql retraso_ult
SELECT * FROM ${retraso} ORDER BY anio DESC LIMIT 1
```

```sql pg46
SELECT
    CAST(anio AS INTEGER) AS anio,
    CASE WHEN es_provisional THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (provisional)'
         ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS ejercicio,
    es_provisional,
    partida,
    creditos_iniciales_meur_real,
    creditos_definitivos_meur_real,
    obligaciones_meur_real,
    sin_ejecutar_meur_real,
    ejecucion_inicial_pct,
    ejecucion_pct,
    creditos_iniciales_eur_hab_real,
    obligaciones_eur_hab_real,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.ciencia_presupuesto_estado
WHERE grupo = 'Política de gasto 46' AND tipo_partida IN ('total', 'operaciones')
ORDER BY anio, partida
```

```sql pg46_total
SELECT * FROM ${pg46} WHERE partida = 'Total' ORDER BY anio
```

```sql pg46_ult
SELECT
    t.anio,
    t.anio_base,
    t.ejecucion_inicial_pct AS total_pct,
    t.creditos_iniciales_meur_real AS aprobado,
    t.obligaciones_meur_real AS gastado,
    t.sin_ejecutar_meur_real AS sin_gastar,
    t.obligaciones_eur_hab_real AS gastado_hab,
    t.creditos_iniciales_eur_hab_real AS aprobado_hab,
    f.ejecucion_inicial_pct AS fin_pct,
    f.creditos_iniciales_meur_real AS fin_aprobado,
    n.ejecucion_inicial_pct AS nofin_pct,
    n.creditos_iniciales_meur_real AS nofin_aprobado,
    100 * f.creditos_iniciales_meur_real / t.creditos_iniciales_meur_real AS fin_peso_pct
FROM ${pg46} t
JOIN ${pg46} f ON f.anio = t.anio AND f.partida = 'Operaciones financieras'
JOIN ${pg46} n ON n.anio = t.anio AND n.partida = 'Operaciones no financieras'
WHERE t.partida = 'Total' AND NOT t.es_provisional
ORDER BY t.anio DESC
LIMIT 1
```

```sql pg46_acum
SELECT
    min(anio) AS desde,
    max(anio) AS hasta,
    sum(sin_ejecutar_meur_real) FILTER (WHERE partida = 'Total') AS sin_gastar,
    sum(sin_ejecutar_meur_real) FILTER (WHERE partida = 'Operaciones financieras') AS sin_gastar_fin,
    100 * sum(obligaciones_meur_real) FILTER (WHERE partida = 'Operaciones financieras')
        / sum(creditos_iniciales_meur_real) FILTER (WHERE partida = 'Operaciones financieras') AS fin_pct,
    100 * sum(obligaciones_meur_real) FILTER (WHERE partida = 'Operaciones no financieras')
        / sum(creditos_iniciales_meur_real) FILTER (WHERE partida = 'Operaciones no financieras') AS nofin_pct
FROM ${pg46}
WHERE NOT es_provisional
```

```sql personal_ult
SELECT
    CAST(e.anio AS INTEGER) AS anio,
    e.investigadores_por_1000_ocupados AS es,
    u.investigadores_por_1000_ocupados AS ue,
    e.investigadores_ejc AS es_ejc,
    e.mujeres_pct AS es_mujeres,
    u.mujeres_pct AS ue_mujeres
FROM mother.ciencia_personal_paises e
JOIN mother.ciencia_personal_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.sector = 'Total'
WHERE e.cod_pais = 'ES' AND e.sector = 'Total'
  AND e.investigadores_por_1000_ocupados IS NOT NULL AND u.investigadores_por_1000_ocupados IS NOT NULL
ORDER BY e.anio DESC
LIMIT 1
```

```sql personal_es
SELECT CAST(anio AS INTEGER) AS anio, investigadores_por_1000_ocupados
FROM mother.ciencia_personal_paises
WHERE cod_pais = 'ES' AND sector = 'Total' AND investigadores_por_1000_ocupados IS NOT NULL
ORDER BY anio
```

```sql patentes_es
SELECT CAST(anio AS INTEGER) AS anio, valor, valor_total
FROM mother.ciencia_resultados_paises
WHERE cod_pais = 'ES' AND indicador = 'patentes_epo'
ORDER BY anio
```

```sql patentes_ult
SELECT
    CAST(e.anio AS INTEGER) AS anio,
    e.valor AS es,
    e.valor_total AS es_total,
    u.valor AS ue,
    d.valor AS de
FROM mother.ciencia_resultados_paises e
JOIN mother.ciencia_resultados_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.indicador = e.indicador
LEFT JOIN mother.ciencia_resultados_paises d ON d.cod_pais = 'DE' AND d.anio = e.anio AND d.indicador = e.indicador
WHERE e.cod_pais = 'ES' AND e.indicador = 'patentes_epo'
ORDER BY e.anio DESC
LIMIT 1
```

# 🔬 Zientzia eta berrikuntza

Zenbat ikertzen duen Espainiak, nork ordaintzen duen, ikerketarako aurrekontu publikotik zenbat gastatzen den benetan eta zer ateratzen den horretatik guztitik: ikertzaileak, doktoreak, patenteak, artikulu zientifikoak eta berritzen duten enpresak. Zifrak BPGaren ehunekotan, biztanleko edo, euroak badira, inflazioa kenduta ematen dira, eta beti Europar Batasunarekin alderatuta. I+Gko gastu osoa sektoreka eta erkidegoka [Enpresak, ekintzailetza eta I+G](/eu/economia/empresas) atalean ere badago.

<Grid cols=4>
    <KpiCard
        title="I+Gko gastua"
        value={retraso_ult[0]?.es_pct_pib}
        formattedValue="BPGaren % {formatNumber(retraso_ult[0]?.es_pct_pib, 2)}"
        period="{retraso_ult[0]?.anio}an · EB-27: % {formatNumber(retraso_ult[0]?.ue_pct_pib, 2)} · Europako helburua: % 3"
        direction="positive-up"
        source="Eurostat / INE"
        sparklineData={retraso.map(d => ({...d, y: d.es_pct_pib}))}
    />
    <KpiCard
        title="Gastatutako I+G+B aurrekontua"
        value={pg46_ult[0]?.total_pct}
        formattedValue="Onartutakoaren % {formatNumber(pg46_ult[0]?.total_pct, 1)}"
        period="Estatuaren 46. gastu-politika {pg46_ult[0]?.anio}an · maileguak: % {formatNumber(pg46_ult[0]?.fin_pct, 1)} · gainerakoa: % {formatNumber(pg46_ult[0]?.nofin_pct, 1)}"
        direction="positive-up"
        source="Lan propioa, Zientzia Ministerioa / IGAE oinarri"
        sparklineData={pg46_total.filter(d => !d.es_provisional).map(d => ({...d, y: d.ejecucion_inicial_pct}))}
    />
    <KpiCard
        title="Ikertzaileak"
        value={personal_ult[0]?.es}
        formattedValue="{formatNumber(personal_ult[0]?.es, 1)} 1.000 langileko"
        period="lanaldi osokoak {personal_ult[0]?.anio}an · EB-27: {formatNumber(personal_ult[0]?.ue, 1)}"
        direction="positive-up"
        source="Eurostat / INE"
        sparklineData={personal_es.map(d => ({...d, y: d.investigadores_por_1000_ocupados}))}
    />
    <KpiCard
        title="Europako patenteak"
        value={patentes_ult[0]?.es}
        formattedValue="{formatNumber(patentes_ult[0]?.es, 1)} milioi biztanleko"
        period="eskaerak {patentes_ult[0]?.anio}an · EB-27: {formatNumber(patentes_ult[0]?.ue, 1)} · {formatNumber(patentes_ult[0]?.es_total, 0)} eskaera"
        direction="positive-up"
        source="Eurostat / Europako Patente Bulegoa"
        sparklineData={patentes_es.map(d => ({...d, y: d.valor}))}
    />
</Grid>

## Zenbat urteko atzerapena du Espainiak Europarekiko?

```sql retraso_lineas
SELECT anio, 'España' AS serie, es_pct_pib AS pct_pib FROM ${retraso}
UNION ALL
SELECT anio, 'UE-27', ue_pct_pib FROM ${retraso}
UNION ALL
SELECT anio, 'Objetivo europeo (3 %)', 3.0 FROM ${retraso}
ORDER BY anio, serie
```

{retraso_ult[0]?.anio}an, Espainiak bere BPGaren % {formatNumber(retraso_ult[0]?.es_pct_pib, 2)} eman zion ikerketari eta garapenari, EB-27ko batez bestekoaren % {formatNumber(retraso_ult[0]?.es_sobre_ue_pct, 0)} (% {formatNumber(retraso_ult[0]?.ue_pct_pib, 2)}). EBk hori baino gehiago gastatzen zuen jada 1995ean, Europako seriearen lehen urtean: atzerapena {retraso_ult[0]?.anios_retraso_minimo} urte baino handiagoa da.

Lan propioa: azken hamar urteetan Espainia batez beste BPGaren {formatNumber(retraso_ult[0]?.ritmo_es_pp_anual, 3)} puntu igo da urtean, eta EB-27 {formatNumber(retraso_ult[0]?.ritmo_ue_pp_anual, 3)}. Erritmo horretan, Espainiak **{formatNumber(retraso_ult[0]?.anios_hasta_ue_actual, 0)} urte** beharko lituzke EBk gaur duen mailara iristeko, **{formatNumber(retraso_ult[0]?.anios_hasta_3pct, 0)} urte** % 3ko Europako helburura iristeko eta {formatNumber(retraso_ult[0]?.anios_hasta_alcanzar_ue, 0)} urte igotzen jarraitzen duen EB harrapatzeko.

<LineChart
    data={retraso_lineas}
    x=anio
    y=pct_pib
    series=serie
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="BPGaren %"
    colorPalette={['#dc2626', '#94a3b8', '#1d4ed8']}
    title="I+Gko gastua BPGaren %tan: Espainia, EB-27 eta % 3ko helburua"
/>

```sql ventaja
SELECT
    pais,
    anios_ventaja,
    CAST(anio_nivel_espana AS INTEGER) AS anio_nivel_espana,
    pct_pib,
    CASE WHEN ventaja_minima THEN 'Ya lo superaba en su primer dato (al menos)' ELSE 'Año en que lo alcanzó' END AS medida,
    CAST(anio AS INTEGER) AS anio,
    espana_pct_pib
FROM mother.ciencia_retraso_paises
WHERE (es_ue OR cod_pais IN ('NO', 'CH', 'GB', 'US', 'JP', 'KR')) AND anios_ventaja IS NOT NULL
ORDER BY anios_ventaja DESC
```

```sql ventaja_pt
SELECT anios_ventaja, CAST(anio_nivel_espana AS INTEGER) AS anio_nivel_espana
FROM mother.ciencia_retraso_paises
WHERE cod_pais = 'PT'
```

Duela zenbat urte gastatzen zuten beste herrialde batzuek Espainiak gaur gastatzen duena? Portugalek, adibidez, BPGaren % {formatNumber(ventaja[0]?.espana_pct_pib, 2)} gainditu zuen {ventaja_pt[0]?.anio_nivel_espana}an, duela {ventaja_pt[0]?.anios_ventaja} urte. «al menos» (gutxienez) markatutako herrialdeak maila horren gainetik zeuden jada datuak dituzten lehen urtean; beraz, haien benetako abantaila handiagoa da.

<BarChart
    data={ventaja}
    x=pais
    y=anios_ventaja
    series=medida
    swapXY=true
    sort=false
    yFmt='0'
    colorPalette={['#1d4ed8', '#94a3b8']}
    title="Herrialde bakoitzak Espainiak {ventaja[0]?.anio}an gastatu zuena (BPGaren % {formatNumber(ventaja[0]?.espana_pct_pib, 2)}) I+Gn gastatzen duenetik igarotako urteak"
/>

## Nork ordaintzen du ikerketa?

```sql fin_es
SELECT CAST(anio AS INTEGER) AS anio, origen, gasto_pct_pib, orden
FROM mother.ciencia_financiacion_paises
WHERE cod_pais = 'ES' AND origen NOT IN ('Total', 'Extranjero: Comisión Europea') AND gasto_pct_pib IS NOT NULL
ORDER BY anio, orden
```

```sql fin_anio
SELECT max(anio) AS anio
FROM mother.ciencia_financiacion_paises
WHERE cod_pais = 'EU27_2020' AND origen = 'Empresas' AND gasto_eur_hab_real IS NOT NULL
```

```sql fin_comp
SELECT
    CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais,
    origen,
    orden,
    gasto_eur_hab_real,
    gasto_pct_pib,
    CAST(anio AS INTEGER) AS anio,
    CAST(anio_base AS INTEGER) AS anio_base
FROM mother.ciencia_financiacion_paises
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
  AND origen NOT IN ('Total', 'Extranjero: Comisión Europea')
  AND anio = (SELECT anio FROM ${fin_anio})
ORDER BY orden, pais
```

```sql fin_txt
SELECT
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'ES' AND origen = 'Empresas') AS es_emp,
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'EU27_2020' AND origen = 'Empresas') AS ue_emp,
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'ES' AND origen = 'Administraciones públicas') AS es_aapp,
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'EU27_2020' AND origen = 'Administraciones públicas') AS ue_aapp,
    100 * max(gasto_pct_pib) FILTER (WHERE cod_pais = 'ES' AND origen = 'Empresas')
        / max(gasto_pct_pib) FILTER (WHERE cod_pais = 'ES' AND origen = 'Total') AS es_emp_pct,
    100 * max(gasto_pct_pib) FILTER (WHERE cod_pais = 'EU27_2020' AND origen = 'Empresas')
        / max(gasto_pct_pib) FILTER (WHERE cod_pais = 'EU27_2020' AND origen = 'Total') AS ue_emp_pct,
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'ES' AND origen = 'Extranjero: Comisión Europea') AS es_ce,
    max(gasto_eur_hab_real) FILTER (WHERE cod_pais = 'EU27_2020' AND origen = 'Extranjero: Comisión Europea') AS ue_ce,
    max(anio) AS anio,
    max(anio_base) AS anio_base
FROM mother.ciencia_financiacion_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT anio FROM ${fin_anio})
```

Gauza bat da nork egiten duen ikerketa (enpresek, unibertsitateek, erakunde publikoek) eta beste bat nork ordaintzen duen. {fin_txt[0]?.anio}an, enpresek I+Gko gastuaren % {formatNumber(fin_txt[0]?.es_emp_pct, 0)} ordaindu zuten Espainian eta % {formatNumber(fin_txt[0]?.ue_emp_pct, 0)} EB-27n. Biztanleko, Espainiako enpresek {formatNumber(fin_txt[0]?.es_emp, 0)} € jarri zituzten, EBko batez besteko {formatNumber(fin_txt[0]?.ue_emp, 0)} €-en aldean, eta administrazio publikoek {formatNumber(fin_txt[0]?.es_aapp, 0)} €, {formatNumber(fin_txt[0]?.ue_aapp, 0)} €-en aldean ({fin_txt[0]?.anio_base}ko euroak). Europako Batzordearen funtsek {formatNumber(fin_txt[0]?.es_ce, 0)} € eman zituzten biztanleko Espainian eta {formatNumber(fin_txt[0]?.ue_ce, 0)} € batez beste EBn.

<BarChart
    data={fin_comp}
    x=pais
    y=gasto_eur_hab_real
    series=origen
    type=stacked
    swapXY=true
    yFmt='#,##0" €"'
    colorPalette={['#0f766e', '#1d4ed8', '#f59e0b', '#a855f7', '#94a3b8']}
    title="I+Gko gastua biztanleko, nork ordaintzen duen, {fin_comp[0]?.anio} ({fin_comp[0]?.anio_base}ko euroak)"
/>

<BarChart
    data={fin_es}
    x=anio
    y=gasto_pct_pib
    series=origen
    type=stacked
    xFmt='0'
    yFmt='0.00"%"'
    yAxisTitle="BPGaren %"
    colorPalette={['#0f766e', '#1d4ed8', '#f59e0b', '#a855f7', '#94a3b8']}
    title="I+Gko gastua Espainian, nork ordaintzen duen, BPGaren %"
/>

## I+G+B aurrekontua: onartutakotik zenbat gastatzen da?

```sql pg46_barras
SELECT anio, ejercicio, 'Aprobado (créditos iniciales)' AS concepto, creditos_iniciales_meur_real AS meur_real, anio_base
FROM ${pg46} WHERE partida = 'Total'
UNION ALL
SELECT anio, ejercicio, 'Gastado (obligaciones reconocidas)', obligaciones_meur_real, anio_base
FROM ${pg46} WHERE partida = 'Total'
ORDER BY anio, concepto
```

```sql pg46_lineas
SELECT anio, ejercicio,
    CASE partida WHEN 'Operaciones financieras' THEN 'Préstamos y aportaciones de capital (cap. 8)'
                 WHEN 'Operaciones no financieras' THEN 'Subvenciones y gasto directo (cap. 1 a 7)'
                 ELSE 'Total' END AS tipo,
    ejecucion_inicial_pct
FROM ${pg46}
ORDER BY anio, tipo
```

46. gastu-politikak, «Ikerketa, garapena, berrikuntza eta digitalizazioa», Estatuak I+G+Brako duen diru ia guztia biltzen du. Lan propioa: {pg46_ult[0]?.anio}an, itxitako azken ekitaldian, {formatNumber(pg46_ult[0]?.aprobado, 0)} milioi euro onartu ziren (biztanleko {formatNumber(pg46_ult[0]?.aprobado_hab, 0)} €) eta {formatNumber(pg46_ult[0]?.gastado, 0)} milioi gastatu (biztanleko {formatNumber(pg46_ult[0]?.gastado_hab, 0)} €), onartutakoaren **% {formatNumber(pg46_ult[0]?.total_pct, 1)}** ({pg46_ult[0]?.anio_base}ko euroak).

Aldea batez ere maileguetan dago. Onartutako aurrekontuaren % {formatNumber(pg46_ult[0]?.fin_peso_pct, 0)} finantza-eragiketak ziren (8. kapitulua: enpresei eta zentroei maileguak eta kapital-ekarpenak); norbaitek eskatu behar ditu, eta neurri handi batean ez dira ematen. {pg46_acum[0]?.desde} eta {pg46_acum[0]?.hasta} artean onartutako maileguen % {formatNumber(pg46_acum[0]?.fin_pct, 1)} gastatu zen, eta diru-laguntzen eta gastu zuzenaren % {formatNumber(pg46_acum[0]?.nofin_pct, 1)}. Guztira, onartutakotik {formatNumber(pg46_acum[0]?.sin_gastar / 1000, 1)} mila milioi euro geratu ziren gastatu gabe, horietatik {formatNumber(pg46_acum[0]?.sin_gastar_fin / 1000, 1)} maileguetan.

<BarChart
    data={pg46_barras}
    x=ejercicio
    y=meur_real
    series=concepto
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="milioi euro"
    colorPalette={['#94a3b8', '#1d4ed8']}
    title="Estatuaren 46. gastu-politika: onartua eta gastatua, {pg46[0]?.anio_base}ko milioi euro"
/>

<LineChart
    data={pg46_lineas}
    x=ejercicio
    y=ejecucion_inicial_pct
    series=tipo
    sort=false
    yFmt='0"%"'
    yAxisTitle="onartutakoaren %"
    colorPalette={['#f59e0b', '#0f766e', '#1d4ed8']}
    title="Gastatua onartutakoaren %tan, gastu motaren arabera"
/>

2021etik aurrekontua hazi egin zen Europako suspertze-funtsekin (MRR), eta 2024ko eta 2025eko aurrekontuak 2023koaren luzapenak izan ziren. 2025ean (behin-behineko datua), aurrekontua luzatuta, gauzatutako maileguek hasieran onartutakoak gainditu zituzten, urtean zehar kredituak gehitu zirelako.

<DataTable data={pg46} rows=30>
    <Column id=ejercicio title="Urtea"/>
    <Column id=partida title="Partida"/>
    <Column id=creditos_iniciales_meur_real title="Onartua (M€ errealak)" fmt='#,##0'/>
    <Column id=creditos_definitivos_meur_real title="Behin betikoa (M€ errealak)" fmt='#,##0'/>
    <Column id=obligaciones_meur_real title="Gastatua (M€ errealak)" fmt='#,##0'/>
    <Column id=ejecucion_inicial_pct title="Onartutakoaren %" fmt='0.0'/>
    <Column id=ejecucion_pct title="Behin betikoaren %" fmt='0.0'/>
</DataTable>

## Zenbat gordetzen dute aurrekontuek I+Grako Europan?

```sql gbard
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais,
    gbard_eur_hab_real, gbard_pct_pib, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.ciencia_gbard_paises
WHERE objetivo = 'Total' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND gbard_eur_hab_real IS NOT NULL
ORDER BY anio, pais
```

```sql gbard_ult
SELECT
    CAST(e.anio AS INTEGER) AS anio,
    e.gbard_pct_pib AS es_pib,
    u.gbard_pct_pib AS ue_pib,
    e.gbard_eur_hab_real AS es_hab,
    u.gbard_eur_hab_real AS ue_hab,
    d.gbard_pct_pib AS es_def
FROM mother.ciencia_gbard_paises e
JOIN mother.ciencia_gbard_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.objetivo = 'Total'
LEFT JOIN mother.ciencia_gbard_paises d ON d.cod_pais = 'ES' AND d.anio = e.anio AND d.objetivo = 'Defensa'
WHERE e.cod_pais = 'ES' AND e.objetivo = 'Total' AND u.gbard_pct_pib IS NOT NULL
ORDER BY e.anio DESC
LIMIT 1
```

Eurostatek administrazio guztien (Estatuaren eta erkidegoen) aurrekontuek I+Grako gordetzen dituzten kredituak alderatzen ditu, herrialde guztietan metodo berarekin (GBARD). {gbard_ult[0]?.anio}an, Espainiak BPGaren % {formatNumber(gbard_ult[0]?.es_pib, 2)} aurrekontuan jarri zuen, biztanleko {formatNumber(gbard_ult[0]?.es_hab, 0)} €, EB-27ko % {formatNumber(gbard_ult[0]?.ue_pib, 2)} eta {formatNumber(gbard_ult[0]?.ue_hab, 0)} €-en aldean ({gbard[0]?.anio_base}ko euroak, herrialde bakoitzeko inflazioa kenduta). Defentsako I+G BPGaren % {formatNumber(gbard_ult[0]?.es_def, 2)} izan zen. Zifra hauek onartutako kredituak dira, ez gauzatutako gastua.

<LineChart
    data={gbard}
    x=anio
    y=gbard_eur_hab_real
    series=pais
    xFmt='0'
    yFmt='#,##0" €"'
    yAxisTitle="€ biztanleko"
    title="I+Grako kreditu publikoak biztanleko ({gbard[0]?.anio_base}ko euroak)"
/>

## Ikertzen duten pertsonak

```sql personal_sector
SELECT CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, sector, investigadores_por_1000_ocupados,
    CAST(anio AS INTEGER) AS anio
FROM mother.ciencia_personal_paises
WHERE cod_pais IN ('ES', 'EU27_2020') AND sector NOT IN ('Total', 'Instituciones sin fines de lucro')
  AND anio = (SELECT anio FROM ${personal_ult})
ORDER BY sector, pais
```

```sql personal_evol
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais,
    investigadores_por_1000_ocupados
FROM mother.ciencia_personal_paises
WHERE sector = 'Total' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
  AND investigadores_por_1000_ocupados IS NOT NULL AND anio >= 2000
ORDER BY anio, pais
```

{personal_ult[0]?.anio}an Espainian lanaldi osoko {formatNumber(personal_ult[0]?.es, 1)} ikertzaile zeuden 1.000 langileko, EB-27ko {formatNumber(personal_ult[0]?.ue, 1)}en aldean. Aldea enpresetan dago: unibertsitateetan eta administrazioetan Espainia Europako batez bestekoaren parean edo gainetik dago. Emakumeak dira Espainian ikertzen dutenen % {formatNumber(personal_ult[0]?.es_mujeres, 0)} eta EBn % {formatNumber(personal_ult[0]?.ue_mujeres, 0)}.

<BarChart
    data={personal_sector}
    x=sector
    y=investigadores_por_1000_ocupados
    series=pais
    type=grouped
    yFmt='0.0'
    colorPalette={['#dc2626', '#94a3b8']}
    title="Ikertzaileak (lanaldi osoa) 1.000 langileko, non lan egiten duten ({personal_sector[0]?.anio})"
/>

<LineChart
    data={personal_evol}
    x=anio
    y=investigadores_por_1000_ocupados
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="1.000 langileko"
    title="Ikertzaileak (lanaldi osoa) 1.000 langileko"
/>

```sql doctorados
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor
FROM mother.ciencia_resultados_paises
WHERE indicador = 'doctorados' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql doct_ult
SELECT
    CAST(e.anio AS INTEGER) AS anio, e.valor AS es, e.valor_total AS es_total, u.valor AS ue, m.valor AS es_mujeres
FROM mother.ciencia_resultados_paises e
JOIN mother.ciencia_resultados_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.indicador = 'doctorados'
LEFT JOIN mother.ciencia_resultados_paises m ON m.cod_pais = 'ES' AND m.anio = e.anio AND m.indicador = 'doctoras_pct'
WHERE e.cod_pais = 'ES' AND e.indicador = 'doctorados'
ORDER BY e.anio DESC
LIMIT 1
```

{doct_ult[0]?.anio}an {formatNumber(doct_ult[0]?.es_total, 0)} pertsonak lortu zuten doktoregoa Espainian, {formatNumber(doct_ult[0]?.es, 1)} 100.000 biztanleko, EB-27ko {formatNumber(doct_ult[0]?.ue, 1)}en aldean. % {formatNumber(doct_ult[0]?.es_mujeres, 0)} emakumeak izan ziren. 2016tik 2018ra bitarteko gailurra bat dator 2011ko erreformaren aurreko doktorego-programetako tesiak aurkezteko epearen amaierarekin (99/2011 Errege Dekretua).

<LineChart
    data={doctorados}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="100.000 biztanleko"
    title="Doktore berriak 100.000 biztanleko"
/>

## Emaitzak: patenteak, artikuluak eta goi-teknologia

```sql patentes
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor
FROM mother.ciencia_resultados_paises
WHERE indicador = 'patentes_epo' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql patentes_paises
SELECT CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.ciencia_resultados_paises
WHERE indicador = 'patentes_epo' AND (es_ue OR cod_pais = 'EU27_2020')
  AND anio = (SELECT anio FROM ${patentes_ult})
ORDER BY valor DESC
```

{patentes_ult[0]?.anio}an, Espainiako enpresek, unibertsitateek eta zentroek {formatNumber(patentes_ult[0]?.es_total, 0)} patente eskatu zizkioten Europako Patente Bulegoari: {formatNumber(patentes_ult[0]?.es, 1)} milioi biztanleko, EB-27ko batez besteko {formatNumber(patentes_ult[0]?.ue, 1)}en eta Alemaniako {formatNumber(patentes_ult[0]?.de, 1)}en aldean.

<BarChart
    data={patentes_paises}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    yFmt='0.0'
    colorPalette={['#94a3b8', '#dc2626', '#1d4ed8']}
    title="Europako patente-eskaerak milioi biztanleko ({patentes_paises[0]?.anio})"
/>

<LineChart
    data={patentes}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="milioi biztanleko"
    title="Europako patente-eskaerak milioi biztanleko"
/>

```sql articulos
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor
FROM mother.ciencia_resultados_paises
WHERE indicador = 'articulos' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql art_ult
SELECT CAST(e.anio AS INTEGER) AS anio, e.valor AS es, e.valor_total AS es_total, u.valor AS ue
FROM mother.ciencia_resultados_paises e
JOIN mother.ciencia_resultados_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.indicador = e.indicador
WHERE e.cod_pais = 'ES' AND e.indicador = 'articulos'
ORDER BY e.anio DESC
LIMIT 1
```

Argitalpenetan, aldiz, Espainia Europako batez bestekoan dago: {art_ult[0]?.anio}an bere ikertzaileek {formatNumber(art_ult[0]?.es_total, 0)} artikulu sinatu zituzten aldizkari zientifiko eta teknikoetan, {formatNumber(art_ult[0]?.es, 0)} milioi biztanleko, EB-27ko {formatNumber(art_ult[0]?.ue, 0)}en aldean. Adierazleak artikuluak zenbatzen ditu, ez haien eragina.

<LineChart
    data={articulos}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='#,##0'
    yAxisTitle="milioi biztanleko"
    title="Artikulu zientifiko eta teknikoak milioi biztanleko"
/>

```sql alta_tec
SELECT CAST(anio AS INTEGER) AS anio, CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais, valor
FROM mother.ciencia_resultados_paises
WHERE indicador = 'alta_tecnologia_pct' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql alta_ult
SELECT CAST(e.anio AS INTEGER) AS anio, e.valor AS es, u.valor AS ue
FROM mother.ciencia_resultados_paises e
JOIN mother.ciencia_resultados_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio AND u.indicador = e.indicador
WHERE e.cod_pais = 'ES' AND e.indicador = 'alta_tecnologia_pct'
ORDER BY e.anio DESC
LIMIT 1
```

Goi-teknologiako produktuak (aeronautika, farmazia, elektronika, tresna zientifikoak...) Espainiako esportazioen % {formatNumber(alta_ult[0]?.es, 1)} izan ziren {alta_ult[0]?.anio}an, eta EB-27koen % {formatNumber(alta_ult[0]?.ue, 1)}. Esportazioak sektoreka [Kanpo-merkataritza](/eu/economia/comercio-exterior) atalean daude.

<LineChart
    data={alta_tec}
    x=anio
    y=valor
    series=pais
    xFmt='0'
    yFmt='0.0"%"'
    yAxisTitle="esportazioen %"
    title="Goi-teknologiako esportazioak, esportazioen %"
/>

## Zenbat enpresak berritzen dute?

```sql innova
SELECT
    CASE WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE pais END AS pais,
    CASE indicador
        WHEN 'innovadoras_pct' THEN 'Todas'
        WHEN 'innovadoras_10_49_pct' THEN '10 a 49 asalariados'
        WHEN 'innovadoras_50_249_pct' THEN '50 a 249 asalariados'
        WHEN 'innovadoras_250_pct' THEN '250 o más asalariados'
    END AS tamano,
    CASE indicador WHEN 'innovadoras_pct' THEN 0 WHEN 'innovadoras_10_49_pct' THEN 1
        WHEN 'innovadoras_50_249_pct' THEN 2 ELSE 3 END AS orden,
    valor,
    CAST(anio AS INTEGER) AS anio
FROM mother.ciencia_resultados_paises
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
  AND indicador IN ('innovadoras_pct', 'innovadoras_10_49_pct', 'innovadoras_50_249_pct', 'innovadoras_250_pct')
  AND anio = (SELECT max(anio) FROM mother.ciencia_resultados_paises WHERE cod_pais = 'ES' AND indicador = 'innovadoras_pct')
ORDER BY orden, pais
```

```sql innova_txt
SELECT
    max(valor) FILTER (WHERE pais = 'España' AND orden = 0) AS es,
    max(valor) FILTER (WHERE pais = 'UE-27' AND orden = 0) AS ue,
    max(valor) FILTER (WHERE pais = 'España' AND orden = 1) AS es_peq,
    max(valor) FILTER (WHERE pais = 'UE-27' AND orden = 1) AS ue_peq,
    max(valor) FILTER (WHERE pais = 'España' AND orden = 3) AS es_gr,
    max(valor) FILTER (WHERE pais = 'UE-27' AND orden = 3) AS ue_gr,
    max(anio) AS anio
FROM ${innova}
```

Berrikuntzari buruzko Europako inkestak 10 soldatapeko edo gehiagoko enpresei galdetzen die aurreko hiru urteetan berrikuntza-jardueraren bat izan duten (produktu edo prozesu berriak, I+G propioa edo erosia...). {innova_txt[0]?.anio}ko txandan, Espainiako enpresen % {formatNumber(innova_txt[0]?.es, 1)}ek eta Europakoen % {formatNumber(innova_txt[0]?.ue, 1)}ek erantzun zuten baietz. Handien artean aldea txikia da (% {formatNumber(innova_txt[0]?.es_gr, 1)}, % {formatNumber(innova_txt[0]?.ue_gr, 1)}en aldean); 10 eta 49 soldatapeko artekoen artean, gehienak baitira, handia da (% {formatNumber(innova_txt[0]?.es_peq, 1)}, % {formatNumber(innova_txt[0]?.ue_peq, 1)}en aldean).

<BarChart
    data={innova}
    x=tamano
    y=valor
    series=pais
    type=grouped
    sort=false
    yFmt='0"%"'
    title="Berrikuntza-jarduera duten enpresak tamainaren arabera, % ({innova[0]?.anio})"
/>

## Autonomia-erkidegoka

```sql ccaa
SELECT
    t.nombre AS comunidad,
    t.ruta,
    p.cod_ccaa AS cod,
    p.obligaciones_eur_hab_real,
    p.creditos_iniciales_eur_hab_real,
    p.ejecucion_inicial_pct,
    i.eur_hab_real AS gasto_id_eur_hab_real,
    i.pct_pib AS gasto_id_pct_pib,
    i.investigadores_1000ocup,
    CAST(p.anio AS INTEGER) AS anio,
    CAST(i.anio AS INTEGER) AS anio_ine,
    CAST(p.anio_base AS INTEGER) AS anio_base
FROM mother.ciencia_presupuesto_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
LEFT JOIN mother.empresas_id_ccaa i ON i.cod = p.cod_ccaa AND i.sector = 'Total'
    AND i.anio = (SELECT max(anio) FROM mother.empresas_id_ccaa WHERE cod <> '00' AND sector = 'Total' AND pct_pib IS NOT NULL)
WHERE p.grupo = 'Total I+D+I' AND p.partida = 'Total'
  AND p.anio = (SELECT max(anio) FROM mother.ciencia_presupuesto_ccaa WHERE NOT es_provisional)
ORDER BY p.obligaciones_eur_hab_real DESC
```

Erkidegoek ere ikerketa finantzatzen dute beren aurrekontuekin, batez ere unibertsitateen bidez (unibertsitateen funts orokorrak hemen kontatzen dira) eta beren berrikuntza-agentzien bidez. {ccaa[0]?.anio}an, {ccaa[0]?.comunidad} erkidegoak {formatNumber(ccaa[0]?.obligaciones_eur_hab_real, 0)} € gastatu zituen biztanleko I+G+Bn bere aurrekontuarekin, eta {ccaa.slice(-1)[0]?.comunidad} erkidegoak {formatNumber(ccaa.slice(-1)[0]?.obligaciones_eur_hab_real, 0)} € ({ccaa[0]?.anio_base}ko euroak, Europako suspertze-funtsik gabe). Taulak erkidego bakoitzeko I+Gko gastu osoa gehitzen du, enpresena eta Estatuak ordaintzen duena barne.

<MapaEspana
    data={ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="obligaciones_eur_hab_real"
    valueFmt='#,##0" €"'
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Zientzia Ministerioa"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'obligaciones_eur_hab_real', title: 'Gastatutako I+G+B aurrekontua, € biztanleko', fmt: '#,##0'},
        {id: 'ejecucion_inicial_pct', title: 'Onartutakoaren %', fmt: '0.0'}
    ]}
/>

<BarChart
    data={ccaa}
    x=comunidad
    y=ejecucion_inicial_pct
    swapXY=true
    sort=false
    yFmt='0"%"'
    colorPalette={['#1d4ed8']}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Erkidegoetako I+G+B aurrekontu gastatua, onartutakoaren % ({ccaa[0]?.anio})"
/>

<DataTable data={ccaa} rows=20 link=ruta>
    <Column id=comunidad title="Erkidegoa"/>
    <Column id=creditos_iniciales_eur_hab_real title="Onartutako aurrekontua (€/biz.)" fmt='#,##0'/>
    <Column id=obligaciones_eur_hab_real title="Gastatutako aurrekontua (€/biz.)" fmt='#,##0'/>
    <Column id=ejecucion_inicial_pct title="Gastatutako %" fmt='0.0'/>
    <Column id=gasto_id_eur_hab_real title="I+Gko gastu osoa (€/biz.)" fmt='#,##0'/>
    <Column id=gasto_id_pct_pib title="I+Gko gastu osoa (BPGaren %)" fmt='0.00'/>
    <Column id=investigadores_1000ocup title="Ikertzaileak 1.000 langileko" fmt='0.0'/>
</DataTable>

---

## Iturriak eta oharrak

- **I+G+B aurrekontua**: Zientzia, Berrikuntza eta Unibertsitate Ministerioa, Zientzia, Teknologia eta Berrikuntzari buruzko Informazio Sistema, [I+G+Bko aurrekontu-kredituen estatistika](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi.html), [Estatuko Administrazio Orokorrarena](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age.html) (IGAEren gauzatze-datuekin; erakunde autonomoak eta agentziak barne) eta [autonomia-erkidegoena](https://www.ciencia.gob.es/Ministerio/Estadisticas/sicti/presupuestos_idi/presupuestos_age_ccaa.html) (MRR funtsik gabe; Ceuta eta Melilla gabe). Hasierako kredituak, behin betikoak eta aitortutako betebehar garbiak, 2017tik aurrera; azken urtea behin-behinekoa da.
- **Eurostat** (CC BY 4.0, Espainiaren kasuan INEren I+G Jarduerei buruzko Estatistikarekin egina): I+Gko gastua funtsen jatorriaren arabera [rd_e_gerdfund](https://ec.europa.eu/eurostat/databrowser/view/rd_e_gerdfund/default/table), I+Grako aurrekontu-kreditu publikoak [gba_nabsfin07](https://ec.europa.eu/eurostat/databrowser/view/gba_nabsfin07/default/table), ikertzaileak [rd_p_persocc](https://ec.europa.eu/eurostat/databrowser/view/rd_p_persocc/default/table) eta [rd_p_perslf](https://ec.europa.eu/eurostat/databrowser/view/rd_p_perslf/default/table), patenteak [pat_ep_tot](https://ec.europa.eu/eurostat/databrowser/view/pat_ep_tot/default/table) (Europako Patente Bulegoa, eskatzailearen herrialdea), doktoregoak [educ_uoe_grad02](https://ec.europa.eu/eurostat/databrowser/view/educ_uoe_grad02/default/table), goi-teknologiako esportazioak [htec_si_exp4](https://ec.europa.eu/eurostat/databrowser/view/htec_si_exp4/default/table) eta berrikuntzari buruzko Europako inkesta [inn_cis11_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis11_bas/default/table), [inn_cis12_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis12_bas/default/table) eta [inn_cis13_bas](https://ec.europa.eu/eurostat/databrowser/view/inn_cis13_bas/default/table).
- **Munduko Bankua**, Munduko Garapen Adierazleak: [artikulu zientifiko eta teknikoak](https://data.worldbank.org/indicator/IP.JRN.ARTC.SC) (National Science Foundation, Scopusen datuekin), CC BY 4.0.
- I+Gko gastu osoa erkidegoka: INE, I+G Jarduerei buruzko Estatistika, Eurostaten bidez ([Enpresak, ekintzailetza eta I+G](/eu/economia/empresas) orriko taula).
- Euro konstanteak: INEren KPIa Espainiarako eta herrialde bakoitzeko kontsumo-prezioen indize harmonizatua (Eurostat) nazioarteko konparazioetan. Biztanleko: INEren erroldaren eta Eurostaten eta Munduko Bankuaren biztanleria.
- **Lan propioa**: I+G+B aurrekontuan gastatutakoa onartutakoaren aldean (aitortutako betebeharrak zati hasierako kredituak, finantza-eragiketak eta finantzazkoak ez direnak bereizita) eta EBrekiko atzerapen-urteak (azken hamar urteetako batez besteko erritmoa eta herrialde bakoitzak Espainiaren gaur egungo mailara iritsi zen urtea). Metodoa, formulak eta mugak: [docs/elaboracion-propia/ciencia.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/ciencia.md).
- Estatuaren aurrekontua (Zientzia Ministerioa) eta Eurostaten kredituak (GBARD) ez datoz bat: lehena Estatuarena eta haren erakundeena baino ez da eta gauzatutakoa jasotzen du; bigarrenak Estatua eta erkidegoak batzen ditu eta onartutakoa baino ez du jasotzen, beste metodo batekin.
