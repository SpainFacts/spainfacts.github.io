---
title: Residus, reciclatge i aigua
description: "Quantes escombraries genera cada habitant i on van, si Espanya arribarà als objectius de reciclatge de la UE, recollida selectiva per comunitat, envasos i plàstics, consum i pèrdues d'aigua per comunitat, cost de l’aigua, qui la fa servir, depuració, aigües de bany i espais protegits, comparat amb Europa."
i18n_origen: faea1bf9bab2
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql kpi_mun
SELECT
    CAST(e.anio AS INTEGER) AS anio,
    e.generados_kg_hab,
    e.reciclaje_pct,
    e.vertedero_pct,
    u.generados_kg_hab AS ue_kg_hab,
    u.reciclaje_pct AS ue_reciclaje_pct,
    u.vertedero_pct AS ue_vertedero_pct,
    (SELECT reciclaje_pct FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES' AND anio = 2014) AS reciclaje_2014,
    (SELECT generados_kg_hab FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES' AND anio = 1995) AS kg_1995
FROM mother.residuos_municipales_paises e
LEFT JOIN mother.residuos_municipales_paises u ON u.cod_pais = 'EU27_2020' AND u.anio = e.anio
WHERE e.cod_pais = 'ES'
ORDER BY e.anio DESC
LIMIT 1
```

```sql serie_mun_es
SELECT anio, generados_kg_hab, reciclaje_pct, vertedero_pct
FROM mother.residuos_municipales_paises
WHERE cod_pais = 'ES'
ORDER BY anio
```

```sql kpi_agua
SELECT
    CAST(anio AS INTEGER) AS anio,
    hogares_l_hab_dia,
    perdidas_reales_l_hab_dia,
    perdidas_aparentes_l_hab_dia,
    perdidas_reales_pct,
    no_registrada_pct,
    hogares_equivalentes_perdidas,
    perdidas_reales_miles_m3,
    coste_eur_m3,
    coste_eur_m3_real,
    anio_base,
    (SELECT hogares_l_hab_dia FROM mother.residuos_agua_ccaa WHERE cod = '00' AND anio = 2000) AS hogares_2000,
    (SELECT coste_eur_m3_real FROM mother.residuos_agua_ccaa WHERE cod = '00' AND anio = 2000) AS coste_real_2000
FROM mother.residuos_agua_ccaa
WHERE cod = '00'
ORDER BY anio DESC
LIMIT 1
```

```sql serie_agua_es
SELECT anio, hogares_l_hab_dia, perdidas_reales_l_hab_dia, coste_eur_m3_real
FROM mother.residuos_agua_ccaa
WHERE cod = '00'
ORDER BY anio
```

# ♻️ Residus, reciclatge i aigua

Quantes escombraries genera cada habitant d'Espanya i què se'n fa, si el país arribarà als objectius de reciclatge que fixa la Unió Europea, com recull cada comunitat autònoma, quanta aigua arriba a les llars i quanta se'n perd pel camí, quant costa i qui la fa servir. Les xifres van **per habitant** i els euros, **descomptada la inflació**. Les reserves dels embassaments tenen la seva pròpia pàgina: [embassaments](/ca/energia-clima/embalses).

<Grid cols=4>
    <KpiCard
        title="Residus municipals per habitant"
        value={kpi_mun[0]?.generados_kg_hab}
        formattedValue="{formatNumber(kpi_mun[0]?.generados_kg_hab, 0)} kg"
        period="generats el {kpi_mun[0]?.anio} · UE-27: {formatNumber(kpi_mun[0]?.ue_kg_hab, 0)} kg"
        direction="positive-down"
        source="Eurostat"
        sparklineData={serie_mun_es.map(d => ({...d, y: d.generados_kg_hab}))}
    />
    <KpiCard
        title="Taxa de reciclatge"
        value={kpi_mun[0]?.reciclaje_pct}
        formattedValue="{formatNumber(kpi_mun[0]?.reciclaje_pct, 1)} %"
        period="dels residus municipals el {kpi_mun[0]?.anio} · objectiu 2025: 55 % · UE-27: {formatNumber(kpi_mun[0]?.ue_reciclaje_pct, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={serie_mun_es.map(d => ({...d, y: d.reciclaje_pct}))}
    />
    <KpiCard
        title="Aigua que consumeix cada habitant a casa"
        value={kpi_agua[0]?.hogares_l_hab_dia}
        formattedValue="{formatNumber(kpi_agua[0]?.hogares_l_hab_dia, 0)} litres al dia"
        period="distribuïda a les llars el {kpi_agua[0]?.anio} · el 2000: {formatNumber(kpi_agua[0]?.hogares_2000, 0)}"
        direction="positive-down"
        source="INE"
        sparklineData={serie_agua_es.map(d => ({...d, y: d.hogares_l_hab_dia}))}
    />
    <KpiCard
        title="Aigua perduda en fuites de la xarxa"
        value={kpi_agua[0]?.perdidas_reales_l_hab_dia}
        formattedValue="{formatNumber(kpi_agua[0]?.perdidas_reales_l_hab_dia, 0)} litres al dia"
        period="per habitant el {kpi_agua[0]?.anio}: el que gasten {formatNumber(kpi_agua[0]?.hogares_equivalentes_perdidas / 1e6, 1)} milions de llars. Elaboració pròpia"
        direction="positive-down"
        source="INE"
        sparklineData={serie_agua_es.map(d => ({...d, y: d.perdidas_reales_l_hab_dia}))}
    />
</Grid>

## Quantes escombraries genera cada habitant?

Residus municipals: els de les llars i els semblants de comerços, oficines i serveis que recullen els ajuntaments. El {kpi_mun[0]?.anio} cada habitant d'Espanya va generar {formatNumber(kpi_mun[0]?.generados_kg_hab, 0)} quilos, davant de {formatNumber(kpi_mun[0]?.kg_1995, 0)} el 1995 i {formatNumber(kpi_mun[0]?.ue_kg_hab, 0)} de mitjana a la UE-27.

```sql paises_kg
SELECT anio, pais, generados_kg_hab
FROM mother.residuos_municipales_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

<LineChart
    data={paises_kg}
    x=anio
    y=generados_kg_hab
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="kg per habitant i any"
    title="Residus municipals generats per habitant"
/>

## On van les escombraries?

Destinació dels residus municipals d'Espanya en percentatge del que s'ha generat. **Reciclatge** és el reciclatge de materials (paper, vidre, metalls, plàstics) més el compostatge i la digestió de la matèria orgànica; és la taxa que compta per als objectius de la UE. Les destinacions no sumen exactament 100 perquè una part dels residus s'exporta o queda en existències i alguns rebutjos es compten dues vegades.

```sql destinos_es
SELECT anio, destino, pct, orden
FROM (
    SELECT anio, 'Reciclaje de materiales' AS destino, reciclaje_material_pct AS pct, 1 AS orden FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES'
    UNION ALL SELECT anio, 'Compostaje y digestión', compostaje_pct, 2 FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES'
    UNION ALL SELECT anio, 'Incineración', incineracion_pct, 3 FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES'
    UNION ALL SELECT anio, 'Vertedero', vertedero_pct, 4 FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES'
)
WHERE pct IS NOT NULL
ORDER BY anio, orden
```

<AreaChart
    data={destinos_es}
    x=anio
    y=pct
    series=destino
    xFmt='0'
    yFmt='0'
    yAxisTitle="% dels residus generats"
    title="Espanya: destinació dels residus municipals"
    colorPalette={['#16a34a', '#84cc16', '#f97316', '#78716c']}
/>

El {kpi_mun[0]?.anio}, el {formatNumber(kpi_mun[0]?.vertedero_pct, 1)} % dels residus municipals d'Espanya va acabar en un abocador (UE-27: {formatNumber(kpi_mun[0]?.ue_vertedero_pct, 1)} %) i el {formatNumber(kpi_mun[0]?.reciclaje_pct, 1)} % es va reciclar o compostar. La llei obliga que el 2035 no vagi a l'abocador més del 10 %.

```sql ue_destinos
SELECT
    pais,
    reciclaje_pct AS reciclaje,
    incineracion_pct AS incineracion,
    vertedero_pct AS vertedero,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros países' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.residuos_municipales_paises
WHERE anio = (SELECT max(anio) FROM mother.residuos_municipales_paises WHERE cod_pais = 'ES')
  AND cod_pais IN (SELECT cod_pais FROM mother.residuos_retraso_paises)
  AND reciclaje_pct IS NOT NULL
ORDER BY reciclaje_pct DESC
```

<BarChart
    data={ue_destinos}
    x=pais
    y=reciclaje
    series=grupo
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="% reciclat o compostat"
    title="Taxa de reciclatge de residus municipals el {ue_destinos[0]?.anio}"
    colorPalette={['#94a3b8', '#dc2626', '#2563eb']}
>
    <ReferenceLine y=55 label="Objectiu 2025" color="#16a34a" />
</BarChart>

## Arribarà Espanya als objectius de reciclatge?

Elaboració pròpia, **aproximació**: recta de tendència de la taxa de reciclatge de cada país en els seus últims deu anys amb dades i any en què arribaria al 55 % (objectiu del 2025), al 60 % (2030) i al 65 % (2035); per a l'abocador, any en què baixaria al 10 % (objectiu del 2035). Els anys de retard són la diferència amb l'any de l'objectiu. Les taxes no pugen en línia recta: depenen de la recollida selectiva de la matèria orgànica (obligatòria des del 2022 als municipis de més de 5.000 habitants i des del 2024 a la resta), de les plantes de tractament i de com es mesura. És una indicació de ritme, no una previsió.

```sql retraso_es
SELECT
    CAST(anio_ultimo AS INTEGER) AS anio_ultimo,
    reciclaje_pct,
    reciclaje_pend_puntos_anio,
    anio_reciclaje_55,
    retraso_2025_anios,
    anio_reciclaje_60,
    retraso_2030_anios,
    vertedero_pct,
    vertedero_pend_puntos_anio,
    anio_vertedero_10,
    retraso_vertedero_2035_anios
FROM mother.residuos_retraso_paises
WHERE cod_pais = 'ES'
```

```sql retraso_resumen
SELECT
    count(*) FILTER (WHERE es_ue) AS paises,
    count(*) FILTER (WHERE es_ue AND situacion_2025 = 'Ya cumple el de 2025') AS ya_cumplen,
    count(*) FILTER (WHERE es_ue AND situacion_2025 = 'Llegaría a tiempo') AS a_tiempo
FROM (
    SELECT r.situacion_2025, r.cod_pais NOT IN ('EU27_2020') AND r.cod_pais IN ('AT','BE','BG','CY','CZ','DE','DK','EE','ES','FI','FR','GR','HR','HU','IE','IT','LT','LU','LV','MT','NL','PL','PT','RO','SE','SI','SK') AS es_ue
    FROM mother.residuos_retraso_paises r
)
```

Al ritme dels últims deu anys (+{formatNumber(retraso_es[0]?.reciclaje_pend_puntos_anio, 2)} punts l'any), Espanya arribaria al 55 % de reciclatge el {retraso_es[0]?.anio_reciclaje_55}, {retraso_es[0]?.retraso_2025_anios} anys tard, i al 60 % el {retraso_es[0]?.anio_reciclaje_60}. L'abocament baixaria al 10 % el {retraso_es[0]?.anio_vertedero_10}, {retraso_es[0]?.retraso_vertedero_2035_anios} anys després del 2035. Dels {retraso_resumen[0]?.paises} països de la UE, {retraso_resumen[0]?.ya_cumplen} ja superen el 55 % i {retraso_resumen[0]?.a_tiempo} hi arribarien a temps al seu ritme actual.

```sql reciclaje_serie
SELECT anio, pais, reciclaje_pct
FROM mother.residuos_municipales_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND reciclaje_pct IS NOT NULL
ORDER BY anio, pais
```

<LineChart
    data={reciclaje_serie}
    x=anio
    y=reciclaje_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% dels residus generats"
    title="Taxa de reciclatge de residus municipals"
>
    <ReferenceLine y=55 label="Objectiu 2025" color="#16a34a" />
    <ReferenceLine y=65 label="Objectiu 2035" color="#15803d" />
</LineChart>

```sql retraso_tabla
SELECT
    pais,
    reciclaje_pct,
    reciclaje_pend_puntos_anio,
    anio_reciclaje_55,
    retraso_2025_anios,
    anio_reciclaje_65,
    vertedero_pct,
    anio_vertedero_10,
    situacion_2025,
    CAST(anio_ultimo AS INTEGER) AS anio_ultimo
FROM mother.residuos_retraso_paises
ORDER BY CASE situacion_2025 WHEN 'Ya cumple el de 2025' THEN 1 WHEN 'Llegaría a tiempo' THEN 2 WHEN 'Llegaría tarde' THEN 3 WHEN 'Llegaría después de 2100' THEN 4 ELSE 5 END, retraso_2025_anios, reciclaje_pct DESC
```

<DataTable data={retraso_tabla} search=true rows=15>
    <Column id=pais title="País" />
    <Column id=reciclaje_pct title="Reciclatge (%)" fmt="num1" />
    <Column id=reciclaje_pend_puntos_anio title="Tendència (punts l'any)" fmt="num2" />
    <Column id=anio_reciclaje_55 title="Any en què arribaria al 55 %" fmt="0" />
    <Column id=retraso_2025_anios title="Anys de retard" fmt="num0" contentType=delta downIsGood=true />
    <Column id=anio_reciclaje_65 title="Any en què arribaria al 65 %" fmt="0" />
    <Column id=vertedero_pct title="Abocador (%)" fmt="num1" />
    <Column id=anio_vertedero_10 title="Any en què baixaria al 10 % d'abocament" fmt="0" />
    <Column id=situacion_2025 title="Situació" />
</DataTable>

## Quant recull cada comunitat i quant de manera selectiva?

Residus municipals recollits pels serveis públics de cada comunitat (sense runa d'obres), en quilos per habitant. Les comunitats turístiques recullen més per habitant perquè la seva població real és més gran que l'empadronada. La **recollida selectiva** (paper, vidre, envasos, orgànica i altres) és el primer pas per reciclar; el que va al contenidor de rebuig (**barrejats**) es pot classificar després en planta, però se'n recupera molt menys.

```sql ccaa_ult
SELECT
    cod AS cod_ccaa,
    nombre AS ccaa,
    CAST(anio AS INTEGER) AS anio,
    max(kg_hab) FILTER (WHERE tipo = 'Total') AS total_kg_hab,
    max(kg_hab) FILTER (WHERE tipo = 'Recogida separada') AS separada_kg_hab,
    max(cuota_pct) FILTER (WHERE tipo = 'Recogida separada') AS separada_pct,
    max(toneladas) FILTER (WHERE tipo = 'Total') AS toneladas
FROM mother.residuos_ccaa
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.residuos_ccaa)
GROUP BY cod, nombre, anio
ORDER BY total_kg_hab DESC
```

```sql ccaa_extremos
SELECT
    (SELECT ccaa FROM ${ccaa_ult} ORDER BY total_kg_hab DESC LIMIT 1) AS mas,
    (SELECT total_kg_hab FROM ${ccaa_ult} ORDER BY total_kg_hab DESC LIMIT 1) AS mas_kg,
    (SELECT ccaa FROM ${ccaa_ult} ORDER BY total_kg_hab LIMIT 1) AS menos,
    (SELECT total_kg_hab FROM ${ccaa_ult} ORDER BY total_kg_hab LIMIT 1) AS menos_kg,
    (SELECT ccaa FROM ${ccaa_ult} ORDER BY separada_pct DESC LIMIT 1) AS mas_sep,
    (SELECT separada_pct FROM ${ccaa_ult} ORDER BY separada_pct DESC LIMIT 1) AS mas_sep_pct,
    (SELECT ccaa FROM ${ccaa_ult} ORDER BY separada_pct LIMIT 1) AS menos_sep,
    (SELECT separada_pct FROM ${ccaa_ult} ORDER BY separada_pct LIMIT 1) AS menos_sep_pct,
    (SELECT cuota_pct FROM mother.residuos_ccaa WHERE cod = '00' AND tipo = 'Recogida separada' AND anio = (SELECT max(anio) FROM mother.residuos_ccaa)) AS espana_sep_pct
```

El {ccaa_ult[0]?.anio}, {ccaa_extremos[0]?.mas} va recollir {formatNumber(ccaa_extremos[0]?.mas_kg, 0)} quilos per habitant i {ccaa_extremos[0]?.menos}, {formatNumber(ccaa_extremos[0]?.menos_kg, 0)}. La recollida selectiva va ser del {formatNumber(ccaa_extremos[0]?.espana_sep_pct, 1)} % a Espanya, entre el {formatNumber(ccaa_extremos[0]?.mas_sep_pct, 1)} % de {ccaa_extremos[0]?.mas_sep} i el {formatNumber(ccaa_extremos[0]?.menos_sep_pct, 1)} % de {ccaa_extremos[0]?.menos_sep}.

<MapaEspana
    data={ccaa_ult}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod_ccaa"
    value="separada_pct"
    valueFmt="num1"
    colorPalette={['#fef3c7', '#86efac', '#166534']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE"
    title="Recollida selectiva en % dels residus municipals, {ccaa_ult[0]?.anio} (sense Ceuta ni Melilla)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'separada_pct', title: 'Recollida selectiva (%)', fmt: 'num1'},
        {id: 'separada_kg_hab', title: 'Selectiva (kg per habitant)', fmt: 'num0'},
        {id: 'total_kg_hab', title: 'Total (kg per habitant)', fmt: 'num0'}
    ]}
/>

```sql ccaa_tipos
SELECT nombre AS ccaa, tipo, kg_hab, orden,
    (SELECT max(kg_hab) FROM mother.residuos_ccaa t WHERE t.cod = r.cod AND t.anio = r.anio AND t.tipo = 'Total') AS total
FROM mother.residuos_ccaa r
WHERE anio = (SELECT max(anio) FROM mother.residuos_ccaa)
  AND tipo IN ('Mezclados', 'Papel y cartón', 'Vidrio', 'Envases', 'Orgánica', 'Otros de recogida separada')
ORDER BY total DESC, orden
```

<BarChart
    data={ccaa_tipos}
    x=ccaa
    y=kg_hab
    series=tipo
    type=stacked
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="kg per habitant"
    title="Residus recollits per habitant i tipus el {ccaa_ult[0]?.anio}"
    colorPalette={['#78716c', '#2563eb', '#16a34a', '#facc15', '#a16207', '#a855f7']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

### Quan arribaria cada comunitat al 55 % de recollida selectiva?

Elaboració pròpia, **aproximació**: l'INE no publica la taxa de reciclatge per comunitat, només el que es recull. Com a indicador del ritme es fa servir la recollida selectiva en percentatge del que s'ha recollit, la seva recta de tendència dels últims deu anys i l'any en què arribaria al 55 %. El 55 % és una referència presa de l'objectiu de reciclatge del 2025 per a Espanya, no una obligació de cada comunitat, i les dues xifres no són iguals: una part del que es recull barrejat es recicla després de classificar-ho en planta i una part del que es recull selectivament (impropis) no es recicla.

```sql separada_serie
SELECT anio, nombre AS territorio, cuota_pct AS separada_pct
FROM mother.residuos_ccaa
WHERE tipo = 'Recogida separada' AND cod IN ('00', '09', '13', '01', '10', '15')
ORDER BY anio, nombre
```

<LineChart
    data={separada_serie}
    x=anio
    y=separada_pct
    series=territorio
    xFmt='0'
    yFmt='0'
    yAxisTitle="% dels residus recollits"
    title="Recollida selectiva: Espanya, les comunitats més poblades i la que més separa"
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

```sql retraso_ccaa
SELECT nombre, separada_pct, separada_pct_hace_10, separada_kg_hab, pendiente_puntos_anio, anio_separada_55, situacion, CAST(anio_ultimo AS INTEGER) AS anio_ultimo
FROM mother.residuos_retraso_ccaa
ORDER BY CASE WHEN nivel = 'pais' THEN 0 ELSE 1 END, anio_separada_55 NULLS LAST, separada_pct DESC
```

<DataTable data={retraso_ccaa} rows=all>
    <Column id=nombre title="Territori" />
    <Column id=separada_pct title="Recollida selectiva (%)" fmt="num1" />
    <Column id=separada_pct_hace_10 title="Fa deu anys (%)" fmt="num1" />
    <Column id=separada_kg_hab title="Selectiva (kg per habitant)" fmt="num0" />
    <Column id=pendiente_puntos_anio title="Tendència (punts l'any)" fmt="num2" />
    <Column id=anio_separada_55 title="Any en què arribaria al 55 %" fmt="0" />
    <Column id=situacion title="Situació" />
</DataTable>

## Envasos i plàstics

Percentatge dels envasos posats al mercat que es recicla, per material, amb el mètode de càlcul que la UE exigeix des del 2020. La directiva d'envasos fixa objectius per material per al 2025 i el 2030; el metall en té dos (70 % per a l'acer i 50 % per a l'alumini el 2025).

```sql envases_ult
SELECT
    material,
    max(reciclado_pct) FILTER (WHERE cod_pais = 'ES') AS espana,
    max(reciclado_pct) FILTER (WHERE cod_pais = 'EU27_2020') AS ue,
    max(objetivo_2025_pct) AS objetivo_2025,
    max(objetivo_2030_pct) AS objetivo_2030,
    max(generados_kg_hab) FILTER (WHERE cod_pais = 'ES') AS generados_es,
    max(generados_kg_hab) FILTER (WHERE cod_pais = 'EU27_2020') AS generados_ue,
    max(anio) AS anio,
    orden
FROM mother.residuos_envases_paises
WHERE cod_pais IN ('ES', 'EU27_2020')
  AND anio = (SELECT max(anio) FROM mother.residuos_envases_paises WHERE cod_pais = 'ES' AND reciclado_pct IS NOT NULL)
GROUP BY material, orden
ORDER BY orden
```

<DataTable data={envases_ult} rows=all>
    <Column id=material title="Material" />
    <Column id=espana title="Espanya: reciclat (%)" fmt="num1" />
    <Column id=ue title="UE-27: reciclat (%)" fmt="num1" />
    <Column id=objetivo_2025 title="Objectiu 2025 (%)" fmt="num0" />
    <Column id=objetivo_2030 title="Objectiu 2030 (%)" fmt="num0" />
    <Column id=generados_es title="Espanya: envasos generats (kg per habitant)" fmt="num1" />
    <Column id=generados_ue title="UE-27: envasos generats (kg per habitant)" fmt="num1" />
</DataTable>

```sql plastico
SELECT anio, pais, reciclado_pct
FROM mother.residuos_envases_paises
WHERE cod_material = 'W150102' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND reciclado_pct IS NOT NULL
ORDER BY anio, pais
```

```sql plastico_es
SELECT CAST(anio AS INTEGER) AS anio, reciclado_pct, generados_kg_hab
FROM mother.residuos_envases_paises
WHERE cod_material = 'W150102' AND cod_pais = 'ES' AND reciclado_pct IS NOT NULL
ORDER BY anio DESC
LIMIT 1
```

El plàstic és el material més lluny del seu objectiu: el {plastico_es[0]?.anio} es va reciclar el {formatNumber(plastico_es[0]?.reciclado_pct, 1)} % dels envasos de plàstic, davant del 50 % exigit per al 2025. Cada habitant va generar {formatNumber(plastico_es[0]?.generados_kg_hab, 1)} quilos de residus d'envasos de plàstic. La sèrie fa un salt el 2020, quan va canviar el mètode de càlcul (es mesura el que entra a la planta de reciclatge, no el que es recull).

<LineChart
    data={plastico}
    x=anio
    y=reciclado_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% reciclat"
    title="Envasos de plàstic: taxa de reciclatge"
>
    <ReferenceLine y=50 label="Objectiu 2025" color="#16a34a" />
    <ReferenceLine y=55 label="Objectiu 2030" color="#15803d" />
</LineChart>

## Els residus de tota l'economia

A més de les escombraries de les llars, generen residus la construcció (runa i terres), la indústria, la mineria i les mateixes plantes de tractament d'aigua i residus. Quilos per habitant l'últim any amb dades (Eurostat publica aquesta estadística cada dos anys).

```sql generacion
SELECT actividad, pais, total_kg_hab, peligrosos_kg_hab, orden, CAST(anio AS INTEGER) AS anio
FROM mother.residuos_generacion_paises
WHERE cod_pais IN ('ES', 'EU27_2020')
  AND anio = (SELECT max(anio) FROM mother.residuos_generacion_paises WHERE cod_pais = 'ES')
  AND cod_actividad <> 'TOTAL_HH'
ORDER BY orden, pais
```

```sql generacion_total
SELECT
    CAST(anio AS INTEGER) AS anio,
    max(total_kg_hab) FILTER (WHERE cod_pais = 'ES') AS es_kg,
    max(total_kg_hab) FILTER (WHERE cod_pais = 'EU27_2020') AS ue_kg,
    max(peligrosos_kg_hab) FILTER (WHERE cod_pais = 'ES') AS es_pel,
    max(peligrosos_kg_hab) FILTER (WHERE cod_pais = 'EU27_2020') AS ue_pel
FROM mother.residuos_generacion_paises
WHERE cod_actividad = 'TOTAL_HH' AND anio = (SELECT max(anio) FROM mother.residuos_generacion_paises WHERE cod_pais = 'ES')
GROUP BY anio
```

El {generacion_total[0]?.anio} es van generar a Espanya {formatNumber(generacion_total[0]?.es_kg, 0)} quilos de residus de tota mena per habitant, davant de {formatNumber(generacion_total[0]?.ue_kg, 0)} de mitjana a la UE-27; d'aquests, {formatNumber(generacion_total[0]?.es_pel, 0)} quilos eren perillosos (UE-27: {formatNumber(generacion_total[0]?.ue_pel, 0)}). La diferència amb Europa ve sobretot de la mineria i la construcció.

<BarChart
    data={generacion}
    x=actividad
    y=total_kg_hab
    series=pais
    type=grouped
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="kg per habitant"
    title="Residus generats per activitat el {generacion[0]?.anio}"
    colorPalette={['#dc2626', '#2563eb']}
/>

```sql circularidad
SELECT anio, pais, circularidad_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND circularidad_pct IS NOT NULL
ORDER BY anio, pais
```

La **taxa d'ús circular de materials** mesura quina part de tots els materials que fa servir l'economia procedeix de residus reciclats. La UE s'ha proposat duplicar-la entre el 2020 i el 2030.

<LineChart
    data={circularidad}
    x=anio
    y=circularidad_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% dels materials utilitzats"
    title="Taxa d'ús circular de materials"
/>

## Quanta aigua gasten les llars i quanta se'n perd?

Aigua de l'abastament públic, segons l'enquesta de l'INE a les empreses i ajuntaments que la gestionen (anual fins al 2020 i cada dos anys des d'aleshores). Les **pèrdues reals** són fuites i trencaments a la xarxa; les **aparents**, aigua que es consumeix però no es mesura ni es cobra (comptadors que marquen de menys, fraus, usos sense comptador).

```sql agua_serie
SELECT anio, serie, litros, orden
FROM (
    SELECT anio, 'Consumo de los hogares' AS serie, hogares_l_hab_dia AS litros, 1 AS orden FROM mother.residuos_agua_ccaa WHERE cod = '00'
    UNION ALL SELECT anio, 'Pérdidas reales (fugas)', perdidas_reales_l_hab_dia, 2 FROM mother.residuos_agua_ccaa WHERE cod = '00'
    UNION ALL SELECT anio, 'Pérdidas aparentes', perdidas_aparentes_l_hab_dia, 3 FROM mother.residuos_agua_ccaa WHERE cod = '00'
)
WHERE litros IS NOT NULL
ORDER BY anio, orden
```

<LineChart
    data={agua_serie}
    x=anio
    y=litros
    series=serie
    xFmt='0'
    yFmt='0'
    yAxisTitle="litres per habitant i dia"
    title="Espanya: aigua de les llars i pèrdues a la xarxa"
    colorPalette={['#0284c7', '#dc2626', '#f97316']}
/>

Cada habitant va consumir a casa {formatNumber(kpi_agua[0]?.hogares_l_hab_dia, 0)} litres al dia el {kpi_agua[0]?.anio}, davant de {formatNumber(kpi_agua[0]?.hogares_2000, 0)} el 2000. Per les fuites de la xarxa es van perdre {formatNumber(kpi_agua[0]?.perdidas_reales_l_hab_dia, 0)} litres per habitant i dia, el {formatNumber(kpi_agua[0]?.perdidas_reales_pct, 1)} % de l’aigua que va entrar a la xarxa ({formatNumber(kpi_agua[0]?.perdidas_reales_miles_m3 / 1000, 0)} hectòmetres cúbics l'any). Comptant també les pèrdues aparents, el {formatNumber(kpi_agua[0]?.no_registrada_pct, 1)} % de l’aigua no arriba a registrar-se. Elaboració pròpia: l'aigua perduda en fuites equival al consum de **{formatNumber(kpi_agua[0]?.hogares_equivalentes_perdidas / 1e6, 1)} milions de llars** de mida mitjana.

```sql agua_ccaa
SELECT
    cod AS cod_ccaa,
    nombre AS ccaa,
    CAST(anio AS INTEGER) AS anio,
    hogares_l_hab_dia,
    perdidas_reales_l_hab_dia,
    perdidas_aparentes_l_hab_dia,
    perdidas_reales_pct,
    no_registrada_pct,
    hogares_equivalentes_perdidas,
    coste_eur_m3_real,
    coste_suministro_eur_m3_real,
    coste_saneamiento_eur_m3_real,
    desalada_pct,
    anio_base
FROM mother.residuos_agua_ccaa
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.residuos_agua_ccaa)
ORDER BY hogares_l_hab_dia DESC
```

<MapaEspana
    data={agua_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod_ccaa"
    value="hogares_l_hab_dia"
    valueFmt="num0"
    colorPalette={['#e0f2fe', '#38bdf8', '#075985']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Límits © Instituto Geográfico Nacional · Dades: INE"
    title="Aigua distribuïda a les llars, litres per habitant i dia, {agua_ccaa[0]?.anio} (sense Ceuta ni Melilla)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'hogares_l_hab_dia', title: 'Llars (litres per habitant i dia)', fmt: 'num0'},
        {id: 'perdidas_reales_l_hab_dia', title: 'Fuites (litres per habitant i dia)', fmt: 'num0'},
        {id: 'perdidas_reales_pct', title: 'Fuites (% de l’aigua subministrada)', fmt: 'num1'}
    ]}
/>

```sql perdidas_ccaa
SELECT ccaa, tipo, litros, orden, total
FROM (
    SELECT ccaa, 'Pérdidas reales (fugas)' AS tipo, perdidas_reales_l_hab_dia AS litros, 1 AS orden, perdidas_reales_l_hab_dia + coalesce(perdidas_aparentes_l_hab_dia, 0) AS total FROM ${agua_ccaa}
    UNION ALL
    SELECT ccaa, 'Pérdidas aparentes', perdidas_aparentes_l_hab_dia, 2, perdidas_reales_l_hab_dia + coalesce(perdidas_aparentes_l_hab_dia, 0) FROM ${agua_ccaa}
)
ORDER BY total DESC, orden
```

<BarChart
    data={perdidas_ccaa}
    x=ccaa
    y=litros
    series=tipo
    type=stacked
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="litres per habitant i dia"
    title="Aigua que es perd a la xarxa per habitant, {agua_ccaa[0]?.anio}"
    colorPalette={['#dc2626', '#f97316']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

<DataTable data={agua_ccaa} rows=all>
    <Column id=ccaa title="Comunitat" />
    <Column id=hogares_l_hab_dia title="Llars (l/hab/dia)" fmt="num0" />
    <Column id=perdidas_reales_l_hab_dia title="Fuites (l/hab/dia)" fmt="num0" />
    <Column id=perdidas_reales_pct title="Fuites (% subministrat)" fmt="num1" />
    <Column id=no_registrada_pct title="No registrada (%)" fmt="num1" />
    <Column id=hogares_equivalentes_perdidas title="Llars equivalents a les fuites" fmt="num0" />
</DataTable>

<p class="text-xs text-gray-500">Llars equivalents (elaboració pròpia): pèrdues reals de l'any dividides pel consum anual d'una llar mitjana de la comunitat (litres per habitant i dia de les llars per 365 per la mida mitjana de la llar).</p>

## Quant costa l'aigua?

Cost unitari de l’aigua: el que facturen les empreses i ajuntaments pel subministrament i pel clavegueram i la depuració, dividit pels metres cúbics facturats, en **euros del {kpi_agua[0]?.anio_base}**, descomptada la inflació. No és la factura d'una llar concreta: barreja tarifes domèstiques i d'empreses i no inclou l'IVA.

```sql coste_serie
SELECT anio, componente, eur_m3, orden
FROM (
    SELECT anio, 'Suministro' AS componente, coste_suministro_eur_m3_real AS eur_m3, 1 AS orden FROM mother.residuos_agua_ccaa WHERE cod = '00'
    UNION ALL SELECT anio, 'Alcantarillado y depuración', coste_saneamiento_eur_m3_real, 2 FROM mother.residuos_agua_ccaa WHERE cod = '00'
)
WHERE eur_m3 IS NOT NULL
ORDER BY anio, orden
```

<AreaChart
    data={coste_serie}
    x=anio
    y=eur_m3
    series=componente
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="€ per m³ (euros del {kpi_agua[0]?.anio_base})"
    title="Espanya: cost unitari de l’aigua descomptada la inflació"
    colorPalette={['#0284c7', '#7c3aed']}
/>

El {kpi_agua[0]?.anio} el metre cúbic va costar {formatNumber(kpi_agua[0]?.coste_eur_m3, 2)} € ({formatNumber(kpi_agua[0]?.coste_eur_m3_real, 2)} € del {kpi_agua[0]?.anio_base}), davant de {formatNumber(kpi_agua[0]?.coste_real_2000, 2)} € del {kpi_agua[0]?.anio_base} el 2000. La pujada ve sobretot del sanejament: la depuració que exigeix la directiva europea d'aigües residuals.

```sql coste_ccaa
SELECT ccaa, componente, eur_m3, orden, total
FROM (
    SELECT ccaa, 'Suministro' AS componente, coste_suministro_eur_m3_real AS eur_m3, 1 AS orden, coste_eur_m3_real AS total FROM ${agua_ccaa}
    UNION ALL
    SELECT ccaa, 'Alcantarillado y depuración', coste_saneamiento_eur_m3_real, 2, coste_eur_m3_real FROM ${agua_ccaa}
)
ORDER BY total DESC, orden
```

<BarChart
    data={coste_ccaa}
    x=ccaa
    y=eur_m3
    series=componente
    type=stacked
    swapXY=true
    sort=false
    yFmt='0.00'
    yAxisTitle="€ per m³"
    title="Cost unitari de l’aigua per comunitat, {agua_ccaa[0]?.anio} (euros del {agua_ccaa[0]?.anio_base})"
    colorPalette={['#0284c7', '#7c3aed']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

## Qui fa servir l'aigua?

Aigua dolça captada de rius, embassaments i aqüífers per sector, segons les dades que Espanya comunica a Eurostat (últim any: {captacion_es[0]?.anio}). L'agricultura de regadiu és de lluny el principal usuari; l'aigua de refrigeració de les centrals elèctriques es retorna gairebé tota al riu.

```sql captacion_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    max(cuota_pct) FILTER (WHERE cod_sector = 'ABS_AGR') AS agricultura_pct,
    max(cuota_pct) FILTER (WHERE cod_sector = 'ABS_PWS') AS abastecimiento_pct,
    max(m3_hab) FILTER (WHERE cod_sector = 'ABST') AS total_m3_hab
FROM mother.residuos_agua_captacion_paises
WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM mother.residuos_agua_captacion_paises WHERE cod_pais = 'ES' AND cod_sector = 'ABST')
GROUP BY anio
```

```sql captacion_serie
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, sector, hm3, orden
FROM mother.residuos_agua_captacion_paises
WHERE cod_pais = 'ES' AND cod_sector <> 'ABST' AND anio >= 2000 AND hm3 IS NOT NULL
ORDER BY anio, orden
```

<BarChart
    data={captacion_serie}
    x=año
    y=hm3
    series=sector
    type=stacked
    sort=false
    yFmt='#,##0'
    yAxisTitle="hectòmetres cúbics l'any"
    title="Espanya: aigua dolça captada per sector"
    colorPalette={['#65a30d', '#0284c7', '#a16207', '#94a3b8', '#a855f7']}
/>

El {captacion_es[0]?.anio} l'agricultura es va endur el {formatNumber(captacion_es[0]?.agricultura_pct, 0)} % de l’aigua captada i l'abastament de pobles i ciutats, el {formatNumber(captacion_es[0]?.abastecimiento_pct, 0)} %: en total, {formatNumber(captacion_es[0]?.total_m3_hab, 0)} m³ per habitant i any.

### Estrès hídric: Espanya davant d'Europa

L'**índex d'explotació hídrica (WEI+)** compara l'aigua que es consumeix amb la que es renova cada any en rius i aqüífers. Per sobre del 20 % es parla d'estrès hídric i per sobre del 40 %, d'estrès greu. La mitjana d'un país amaga molt: l'estrès es concentra en algunes conques i en els mesos secs.

```sql wei
SELECT anio, pais, wei_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND wei_pct IS NOT NULL
ORDER BY anio, pais
```

<LineChart
    data={wei}
    x=anio
    y=wei_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% dels recursos renovables"
    title="Índex d'explotació hídrica (WEI+), mitjana de cada país"
>
    <ReferenceLine y=20 label="Estrès hídric" color="#f97316" />
</LineChart>

```sql desalada
SELECT ccaa, desalada_pct
FROM ${agua_ccaa}
WHERE desalada_pct > 0
ORDER BY desalada_pct DESC
```

<BarChart
    data={desalada}
    x=ccaa
    y=desalada_pct
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="% de l’aigua captada per a abastament"
    title="Aigua dessalada en l'abastament urbà, {agua_ccaa[0]?.anio}"
    colorPalette={['#0891b2']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

## Depuració, aigües de bany i espais protegits

```sql naturaleza_ult
SELECT
    pais,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros países' END AS grupo,
    arg_max(depuracion_secundaria_pct, anio) FILTER (WHERE depuracion_secundaria_pct IS NOT NULL) AS depuracion_secundaria,
    arg_max(banos_costa_excelente_pct, anio) FILTER (WHERE banos_costa_excelente_pct IS NOT NULL) AS banos_costa,
    arg_max(banos_interior_excelente_pct, anio) FILTER (WHERE banos_interior_excelente_pct IS NOT NULL) AS banos_interior,
    arg_max(protegida_terrestre_pct, anio) FILTER (WHERE protegida_terrestre_pct IS NOT NULL) AS protegida_terrestre,
    arg_max(protegida_marina_pct, anio) FILTER (WHERE protegida_marina_pct IS NOT NULL) AS protegida_marina,
    arg_max(nitratos_mg_l, anio) FILTER (WHERE nitratos_mg_l IS NOT NULL) AS nitratos,
    CAST(max(anio) FILTER (WHERE depuracion_secundaria_pct IS NOT NULL) AS INTEGER) AS anio_depuracion,
    CAST(max(anio) FILTER (WHERE banos_costa_excelente_pct IS NOT NULL) AS INTEGER) AS anio_banos,
    CAST(max(anio) FILTER (WHERE protegida_terrestre_pct IS NOT NULL) AS INTEGER) AS anio_protegida
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
GROUP BY pais, cod_pais
ORDER BY CASE grupo WHEN 'España' THEN 0 WHEN 'UE-27' THEN 1 ELSE 2 END, pais
```

La **depuració** de les aigües residuals urbanes és obligatòria a la UE des del 1991 (Directiva 91/271/CEE). Espanya ha estat condemnada pel Tribunal de Justícia de la UE per aglomeracions que no depuraven com exigeix la directiva (assumpte C-205/17, del 2018, amb multes coercitives). El {naturaleza_ult[0]?.anio_depuracion} el {formatNumber(naturaleza_ult[0]?.depuracion_secundaria, 1)} % de la població estava connectada a una depuradora amb almenys tractament secundari (biològic).

<DataTable data={naturaleza_ult} rows=all>
    <Column id=pais title="País" />
    <Column id=depuracion_secundaria title="Població amb depuració secundària (%)" fmt="num1" />
    <Column id=banos_costa title="Aigües de bany costaneres excel·lents (%)" fmt="num1" />
    <Column id=banos_interior title="Aigües de bany interiors excel·lents (%)" fmt="num1" />
    <Column id=protegida_terrestre title="Superfície terrestre protegida (%)" fmt="num1" />
    <Column id=protegida_marina title="Superfície marina protegida (%)" fmt="num1" />
    <Column id=nitratos title="Nitrats en aigües subterrànies (mg/l)" fmt="num1" />
</DataTable>

<p class="text-xs text-gray-500">Últim any amb dades de cada indicador i país: depuració i nitrats, fins al {naturaleza_ult[0]?.anio_depuracion}; aigües de bany, {naturaleza_ult[0]?.anio_banos}; espais protegits, {naturaleza_ult[0]?.anio_protegida}. Un buit vol dir que el país no informa Eurostat. 50 mg/l de nitrats és el límit de l’aigua potable.</p>

```sql banos_serie
SELECT anio, pais, banos_interior_excelente_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND banos_interior_excelente_pct IS NOT NULL
ORDER BY anio, pais
```

Les platges espanyoles tenen aigua de qualitat excel·lent en el {formatNumber(naturaleza_ult[0]?.banos_costa, 0)} % dels punts de bany avaluats, però en rius, llacs i embassaments la proporció baixa al {formatNumber(naturaleza_ult[0]?.banos_interior, 0)} %, per sota de la mitjana europea.

<LineChart
    data={banos_serie}
    x=anio
    y=banos_interior_excelente_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de les zones de bany"
    title="Zones de bany interiors amb qualitat excel·lent"
/>

```sql nitratos_serie
SELECT anio, pais, nitratos_mg_l
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND nitratos_mg_l IS NOT NULL
ORDER BY anio, pais
```

Els **nitrats** dels adobs i els purins contaminen els aqüífers. La concentració mitjana a les aigües subterrànies d'Espanya és de les més altes entre els països que informen Eurostat.

<LineChart
    data={nitratos_serie}
    x=anio
    y=nitratos_mg_l
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="mg/l de nitrats"
    title="Nitrats en aigües subterrànies (mitjana dels punts de control)"
/>

Relacionat: [embassaments](/ca/energia-clima/embalses), [qualitat de l'aire](/ca/energia-clima/calidad-del-aire), [emissions](/ca/energia-clima/emisiones) i [incendis](/ca/energia-clima/incendios).

---

## Fonts i notes

- **Residus municipals per país**: Eurostat, [env_wasmun](https://ec.europa.eu/eurostat/databrowser/view/env_wasmun/default/table) (generació i tractament, kg per habitant i tones, des del 1995). La taxa de reciclatge és reciclatge de materials més compostatge i digestió sobre el que s'ha generat, com l'indicador [sdg_11_60](https://ec.europa.eu/eurostat/databrowser/view/sdg_11_60/default/table). Objectius: [Directiva (UE) 2018/851](https://eur-lex.europa.eu/eli/dir/2018/851/oj) i [Llei 7/2022 de residus](https://www.boe.es/eli/es/l/2022/04/08/7/con) (55 % el 2025, 60 % el 2030, 65 % el 2035); abocament màxim del 10 % el 2035: [Directiva (UE) 2018/850](https://eur-lex.europa.eu/eli/dir/2018/850/oj) i [Reial decret 646/2020](https://www.boe.es/eli/es/rd/2020/07/07/646/con).
- **Residus per comunitat**: INE, [Estadístiques sobre recollida i tractament de residus](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176844&menu=resultados&idp=1254735976612), [taula 67547](https://www.ine.es/jaxi/Tabla.htm?tpx=67547) (tones recollides per tipus i comunitat, des del 2010; sense Ceuta ni Melilla). Quilos per habitant amb el padró a 1 de gener (l'INE fa servir la població a 1 de juliol, per això les seves xifres difereixen en uns quants quilos). El total exclou els residus de construcció i demolició i la categoria «altres», com fa l'INE.
- **Envasos**: Eurostat, [cei_wm020](https://ec.europa.eu/eurostat/databrowser/view/cei_wm020/default/table) (taxa de reciclatge amb el mètode dels objectius del 2025) i [env_waspac](https://ec.europa.eu/eurostat/databrowser/view/env_waspac/default/table) (envasos generats per habitant). Objectius: [Directiva (UE) 2018/852](https://eur-lex.europa.eu/eli/dir/2018/852/oj) i [Reial decret 1055/2022 d'envasos](https://www.boe.es/eli/es/rd/2022/12/27/1055/con).
- **Residus per activitat**: Eurostat, [env_wasgen](https://ec.europa.eu/eurostat/databrowser/view/env_wasgen/default/table) (biennal). **Ús circular de materials**: [env_ac_cur](https://ec.europa.eu/eurostat/databrowser/view/env_ac_cur/default/table).
- **Aigua urbana per comunitat**: INE, [Estadística sobre el subministrament i sanejament de l’aigua](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176834&menu=resultados&idp=1254735976602), sèries 2000-2024: [indicadors per habitant](https://www.ine.es/jaxi/Tabla.htm?tpx=53454), [cost unitari](https://www.ine.es/jaxi/Tabla.htm?tpx=53456), [volums per usuari](https://www.ine.es/jaxi/Tabla.htm?tpx=53448), [aigua no registrada](https://www.ine.es/jaxi/Tabla.htm?tpx=53447) i [captació per origen](https://www.ine.es/jaxi/Tabla.htm?tpx=53445). Ceuta i Melilla apareixen juntes i no s'inclouen. Euros constants amb l'IPC de l'INE. **Mida mitjana de la llar**: INE, Estadística Contínua de Població (des del 2021).
- **Captació d'aigua per sector**: Eurostat, [env_wat_abs](https://ec.europa.eu/eurostat/databrowser/view/env_wat_abs/default/table) (Espanya, fins al 2020). **WEI+**: Eurostat i Agència Europea de Medi Ambient, [sdg_06_60](https://ec.europa.eu/eurostat/databrowser/view/sdg_06_60/default/table).
- **Depuració**: Eurostat, [env_ww_con](https://ec.europa.eu/eurostat/databrowser/view/env_ww_con/default/table). **Aigües de bany**: [sdg_14_40](https://ec.europa.eu/eurostat/databrowser/view/sdg_14_40/default/table) (dades de l'Agència Europea de Medi Ambient). **Nitrats**: [sdg_06_40](https://ec.europa.eu/eurostat/databrowser/view/sdg_06_40/default/table). **Espais protegits**: [env_bio4](https://ec.europa.eu/eurostat/databrowser/view/env_bio4/default/table). Sentència del Tribunal de Justícia de la UE de 25 de juliol de 2018, [assumpte C-205/17](https://curia.europa.eu/juris/liste.jsf?num=C-205/17).
- **Elaboració pròpia**: anys de retard de cada país respecte als objectius de reciclatge i abocament, ritme de la recollida selectiva de cada comunitat i aigua perduda en fuites en llars equivalents; mètode, exclusions i limitacions a `docs/elaboracion-propia/residuos.md`.
- Llicències: Eurostat, reutilització lliure citant la font (CC BY 4.0); INE, reutilització lliure citant la font.

<LastRefreshed prefix="Última sincronització de dades" />
