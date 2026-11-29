---
title: Residuos, reciclaxe e auga
description: "Canto lixo xera cada habitante e onde vai, se España chegará aos obxectivos de reciclaxe da UE, recollida separada por comunidade, envases e plásticos, consumo e perdas de auga por comunidade, custo da auga, quen a usa, depuración, augas de baño e espazos protexidos, comparado con Europa."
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

# ♻️ Residuos, reciclaxe e auga

Canto lixo xera cada habitante de España e que se fai con el, se o país chegará aos obxectivos de reciclaxe que fixa a Unión Europea, como recolle cada comunidade autónoma, canta auga chega aos fogares e canta se perde polo camiño, canto custa e quen a usa. As cifras van **por habitante** e os euros, **descontada a inflación**. As reservas dos encoros teñen a súa propia páxina: [encoros](/gl/energia-clima/embalses).

<Grid cols=4>
    <KpiCard
        title="Residuos municipais por habitante"
        value={kpi_mun[0]?.generados_kg_hab}
        formattedValue="{formatNumber(kpi_mun[0]?.generados_kg_hab, 0)} kg"
        period="xerados en {kpi_mun[0]?.anio} · UE-27: {formatNumber(kpi_mun[0]?.ue_kg_hab, 0)} kg"
        direction="positive-down"
        source="Eurostat"
        sparklineData={serie_mun_es.map(d => ({...d, y: d.generados_kg_hab}))}
    />
    <KpiCard
        title="Taxa de reciclaxe"
        value={kpi_mun[0]?.reciclaje_pct}
        formattedValue="{formatNumber(kpi_mun[0]?.reciclaje_pct, 1)} %"
        period="dos residuos municipais en {kpi_mun[0]?.anio} · obxectivo 2025: 55 % · UE-27: {formatNumber(kpi_mun[0]?.ue_reciclaje_pct, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={serie_mun_es.map(d => ({...d, y: d.reciclaje_pct}))}
    />
    <KpiCard
        title="Auga que consome cada habitante na casa"
        value={kpi_agua[0]?.hogares_l_hab_dia}
        formattedValue="{formatNumber(kpi_agua[0]?.hogares_l_hab_dia, 0)} litros ao día"
        period="distribuída aos fogares en {kpi_agua[0]?.anio} · en 2000: {formatNumber(kpi_agua[0]?.hogares_2000, 0)}"
        direction="positive-down"
        source="INE"
        sparklineData={serie_agua_es.map(d => ({...d, y: d.hogares_l_hab_dia}))}
    />
    <KpiCard
        title="Auga perdida en fugas da rede"
        value={kpi_agua[0]?.perdidas_reales_l_hab_dia}
        formattedValue="{formatNumber(kpi_agua[0]?.perdidas_reales_l_hab_dia, 0)} litros ao día"
        period="por habitante en {kpi_agua[0]?.anio}: o que gastan {formatNumber(kpi_agua[0]?.hogares_equivalentes_perdidas / 1e6, 1)} millóns de fogares. Elaboración propia"
        direction="positive-down"
        source="INE"
        sparklineData={serie_agua_es.map(d => ({...d, y: d.perdidas_reales_l_hab_dia}))}
    />
</Grid>

## Canto lixo xera cada habitante?

Residuos municipais: os dos fogares e os semellantes de comercios, oficinas e servizos que recollen os concellos. En {kpi_mun[0]?.anio} cada habitante de España xerou {formatNumber(kpi_mun[0]?.generados_kg_hab, 0)} quilos, fronte a {formatNumber(kpi_mun[0]?.kg_1995, 0)} en 1995 e {formatNumber(kpi_mun[0]?.ue_kg_hab, 0)} de media na UE-27.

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
    yAxisTitle="kg por habitante e ano"
    title="Residuos municipais xerados por habitante"
/>

## Onde vai o lixo?

Destino dos residuos municipais de España en porcentaxe do xerado. **Reciclaxe** é a reciclaxe de materiais (papel, vidro, metais, plásticos) máis a compostaxe e a dixestión da materia orgánica; é a taxa que conta para os obxectivos da UE. Os destinos non suman exactamente 100 porque parte dos residuos se exporta ou queda en existencias e algúns refugos cóntanse dúas veces.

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
    yAxisTitle="% dos residuos xerados"
    title="España: destino dos residuos municipais"
    colorPalette={['#16a34a', '#84cc16', '#f97316', '#78716c']}
/>

En {kpi_mun[0]?.anio}, o {formatNumber(kpi_mun[0]?.vertedero_pct, 1)} % dos residuos municipais de España acabou nun vertedoiro (UE-27: {formatNumber(kpi_mun[0]?.ue_vertedero_pct, 1)} %) e o {formatNumber(kpi_mun[0]?.reciclaje_pct, 1)} % reciclouse ou compostouse. A lei obriga a que en 2035 non vaia ao vertedoiro máis do 10 %.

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
    yAxisTitle="% reciclado ou compostado"
    title="Taxa de reciclaxe de residuos municipais en {ue_destinos[0]?.anio}"
    colorPalette={['#94a3b8', '#dc2626', '#2563eb']}
>
    <ReferenceLine y=55 label="Obxectivo 2025" color="#16a34a" />
</BarChart>

## Chegará España aos obxectivos de reciclaxe?

Elaboración propia, **aproximación**: recta de tendencia da taxa de reciclaxe de cada país nos seus últimos dez anos con datos e ano en que chegaría ao 55 % (obxectivo de 2025), ao 60 % (2030) e ao 65 % (2035); para o vertedoiro, ano en que baixaría ao 10 % (obxectivo de 2035). Os anos de atraso son a diferenza co ano do obxectivo. As taxas non soben en liña recta: dependen da recollida separada da materia orgánica (obrigatoria desde 2022 nos municipios de máis de 5.000 habitantes e desde 2024 no resto), das plantas de tratamento e de como se mide. É unha indicación de ritmo, non unha previsión.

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

Ao ritmo dos últimos dez anos (+{formatNumber(retraso_es[0]?.reciclaje_pend_puntos_anio, 2)} puntos ao ano), España chegaría ao 55 % de reciclaxe en {retraso_es[0]?.anio_reciclaje_55}, {retraso_es[0]?.retraso_2025_anios} anos tarde, e ao 60 % en {retraso_es[0]?.anio_reciclaje_60}. O vertido baixaría ao 10 % en {retraso_es[0]?.anio_vertedero_10}, {retraso_es[0]?.retraso_vertedero_2035_anios} anos despois de 2035. Dos {retraso_resumen[0]?.paises} países da UE, {retraso_resumen[0]?.ya_cumplen} xa superan o 55 % e {retraso_resumen[0]?.a_tiempo} chegarían a tempo ao seu ritmo actual.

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
    yAxisTitle="% dos residuos xerados"
    title="Taxa de reciclaxe de residuos municipais"
>
    <ReferenceLine y=55 label="Obxectivo 2025" color="#16a34a" />
    <ReferenceLine y=65 label="Obxectivo 2035" color="#15803d" />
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
    <Column id=reciclaje_pct title="Reciclaxe (%)" fmt="num1" />
    <Column id=reciclaje_pend_puntos_anio title="Tendencia (puntos ao ano)" fmt="num2" />
    <Column id=anio_reciclaje_55 title="Ano en que chegaría ao 55 %" fmt="0" />
    <Column id=retraso_2025_anios title="Anos de atraso" fmt="num0" contentType=delta downIsGood=true />
    <Column id=anio_reciclaje_65 title="Ano en que chegaría ao 65 %" fmt="0" />
    <Column id=vertedero_pct title="Vertedoiro (%)" fmt="num1" />
    <Column id=anio_vertedero_10 title="Ano en que baixaría ao 10 % de vertido" fmt="0" />
    <Column id=situacion_2025 title="Situación" />
</DataTable>

## Canto recolle cada comunidade e canto por separado?

Residuos municipais recollidos polos servizos públicos de cada comunidade (sen entullo de obras), en quilos por habitante. As comunidades turísticas recollen máis por habitante porque a súa poboación real é maior que a empadroada. A **recollida separada** (papel, vidro, envases, orgánica e outros) é o primeiro paso para reciclar; o que vai ao colector de resto (**mesturados**) pódese clasificar despois en planta, pero recupérase moito menos.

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

En {ccaa_ult[0]?.anio}, {ccaa_extremos[0]?.mas} recolleu {formatNumber(ccaa_extremos[0]?.mas_kg, 0)} quilos por habitante e {ccaa_extremos[0]?.menos}, {formatNumber(ccaa_extremos[0]?.menos_kg, 0)}. A recollida separada foi do {formatNumber(ccaa_extremos[0]?.espana_sep_pct, 1)} % en España, entre o {formatNumber(ccaa_extremos[0]?.mas_sep_pct, 1)} % de {ccaa_extremos[0]?.mas_sep} e o {formatNumber(ccaa_extremos[0]?.menos_sep_pct, 1)} % de {ccaa_extremos[0]?.menos_sep}.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE"
    title="Recollida separada en % dos residuos municipais, {ccaa_ult[0]?.anio} (sen Ceuta nin Melilla)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'separada_pct', title: 'Recollida separada (%)', fmt: 'num1'},
        {id: 'separada_kg_hab', title: 'Separada (kg por habitante)', fmt: 'num0'},
        {id: 'total_kg_hab', title: 'Total (kg por habitante)', fmt: 'num0'}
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
    yAxisTitle="kg por habitante"
    title="Residuos recollidos por habitante e tipo en {ccaa_ult[0]?.anio}"
    colorPalette={['#78716c', '#2563eb', '#16a34a', '#facc15', '#a16207', '#a855f7']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

### Cando chegaría cada comunidade ao 55 % de recollida separada?

Elaboración propia, **aproximación**: o INE non publica a taxa de reciclaxe por comunidade, só o que se recolle. Como indicador do ritmo úsase a recollida separada en porcentaxe do recollido, a súa recta de tendencia dos últimos dez anos e o ano en que chegaría ao 55 %. O 55 % é unha referencia tomada do obxectivo de reciclaxe de 2025 para España, non unha obriga de cada comunidade, e as dúas cifras non son iguais: parte do mesturado recíclase tras clasificalo en planta e parte do recollido por separado (impropios) non se recicla.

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
    yAxisTitle="% dos residuos recollidos"
    title="Recollida separada: España, as comunidades máis poboadas e a que máis separa"
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

```sql retraso_ccaa
SELECT nombre, separada_pct, separada_pct_hace_10, separada_kg_hab, pendiente_puntos_anio, anio_separada_55, situacion, CAST(anio_ultimo AS INTEGER) AS anio_ultimo
FROM mother.residuos_retraso_ccaa
ORDER BY CASE WHEN nivel = 'pais' THEN 0 ELSE 1 END, anio_separada_55 NULLS LAST, separada_pct DESC
```

<DataTable data={retraso_ccaa} rows=all>
    <Column id=nombre title="Territorio" />
    <Column id=separada_pct title="Recollida separada (%)" fmt="num1" />
    <Column id=separada_pct_hace_10 title="Hai dez anos (%)" fmt="num1" />
    <Column id=separada_kg_hab title="Separada (kg por habitante)" fmt="num0" />
    <Column id=pendiente_puntos_anio title="Tendencia (puntos ao ano)" fmt="num2" />
    <Column id=anio_separada_55 title="Ano en que chegaría ao 55 %" fmt="0" />
    <Column id=situacion title="Situación" />
</DataTable>

## Envases e plásticos

Porcentaxe dos envases postos no mercado que se recicla, por material, co método de cálculo que a UE esixe desde 2020. A directiva de envases fixa obxectivos por material para 2025 e 2030; o metal ten dous (70 % para o aceiro e 50 % para o aluminio en 2025).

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
    <Column id=espana title="España: reciclado (%)" fmt="num1" />
    <Column id=ue title="UE-27: reciclado (%)" fmt="num1" />
    <Column id=objetivo_2025 title="Obxectivo 2025 (%)" fmt="num0" />
    <Column id=objetivo_2030 title="Obxectivo 2030 (%)" fmt="num0" />
    <Column id=generados_es title="España: envases xerados (kg por habitante)" fmt="num1" />
    <Column id=generados_ue title="UE-27: envases xerados (kg por habitante)" fmt="num1" />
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

O plástico é o material máis lonxe do seu obxectivo: en {plastico_es[0]?.anio} reciclouse o {formatNumber(plastico_es[0]?.reciclado_pct, 1)} % dos envases de plástico, fronte ao 50 % esixido para 2025. Cada habitante xerou {formatNumber(plastico_es[0]?.generados_kg_hab, 1)} quilos de residuos de envases de plástico. A serie dá un salto en 2020, cando cambiou o método de cálculo (mídese o que entra na planta de reciclaxe, non o que se recolle).

<LineChart
    data={plastico}
    x=anio
    y=reciclado_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% reciclado"
    title="Envases de plástico: taxa de reciclaxe"
>
    <ReferenceLine y=50 label="Obxectivo 2025" color="#16a34a" />
    <ReferenceLine y=55 label="Obxectivo 2030" color="#15803d" />
</LineChart>

## Os residuos de toda a economía

Ademais do lixo dos fogares, xeran residuos a construción (entullo e terras), a industria, a minaría e as propias plantas de tratamento de auga e residuos. Quilos por habitante no último ano con datos (Eurostat publica esta estatística cada dous anos).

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

En {generacion_total[0]?.anio} xeráronse en España {formatNumber(generacion_total[0]?.es_kg, 0)} quilos de residuos de todo tipo por habitante, fronte a {formatNumber(generacion_total[0]?.ue_kg, 0)} de media na UE-27; deles, {formatNumber(generacion_total[0]?.es_pel, 0)} quilos eran perigosos (UE-27: {formatNumber(generacion_total[0]?.ue_pel, 0)}). A diferenza con Europa vén sobre todo da minaría e a construción.

<BarChart
    data={generacion}
    x=actividad
    y=total_kg_hab
    series=pais
    type=grouped
    swapXY=true
    sort=false
    yFmt='0'
    yAxisTitle="kg por habitante"
    title="Residuos xerados por actividade en {generacion[0]?.anio}"
    colorPalette={['#dc2626', '#2563eb']}
/>

```sql circularidad
SELECT anio, pais, circularidad_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND circularidad_pct IS NOT NULL
ORDER BY anio, pais
```

A **taxa de uso circular de materiais** mide que parte de todos os materiais que usa a economía procede de residuos reciclados. A UE propúxose duplicala entre 2020 e 2030.

<LineChart
    data={circularidad}
    x=anio
    y=circularidad_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% dos materiais usados"
    title="Taxa de uso circular de materiais"
/>

## Canta auga gastan os fogares e canta se perde?

Auga do abastecemento público, segundo a enquisa do INE ás empresas e concellos que a xestionan (anual ata 2020 e cada dous anos desde entón). As **perdas reais** son fugas e roturas na rede; as **aparentes**, auga que se consome pero non se mide nin se cobra (contadores que marcan de menos, fraudes, usos sen contador).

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
    yAxisTitle="litros por habitante e día"
    title="España: auga dos fogares e perdas na rede"
    colorPalette={['#0284c7', '#dc2626', '#f97316']}
/>

Cada habitante consumiu na casa {formatNumber(kpi_agua[0]?.hogares_l_hab_dia, 0)} litros ao día en {kpi_agua[0]?.anio}, fronte a {formatNumber(kpi_agua[0]?.hogares_2000, 0)} en 2000. Polas fugas da rede perdéronse {formatNumber(kpi_agua[0]?.perdidas_reales_l_hab_dia, 0)} litros por habitante e día, o {formatNumber(kpi_agua[0]?.perdidas_reales_pct, 1)} % da auga que entrou na rede ({formatNumber(kpi_agua[0]?.perdidas_reales_miles_m3 / 1000, 0)} hectómetros cúbicos ao ano). Contando tamén as perdas aparentes, o {formatNumber(kpi_agua[0]?.no_registrada_pct, 1)} % da auga non chega a rexistrarse. Elaboración propia: a auga perdida en fugas equivale ao consumo de **{formatNumber(kpi_agua[0]?.hogares_equivalentes_perdidas / 1e6, 1)} millóns de fogares** de tamaño medio.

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
    attribution="Tiles © Esri · Límites © Instituto Geográfico Nacional · Datos: INE"
    title="Auga distribuída aos fogares, litros por habitante e día, {agua_ccaa[0]?.anio} (sen Ceuta nin Melilla)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'hogares_l_hab_dia', title: 'Fogares (litros por habitante e día)', fmt: 'num0'},
        {id: 'perdidas_reales_l_hab_dia', title: 'Fugas (litros por habitante e día)', fmt: 'num0'},
        {id: 'perdidas_reales_pct', title: 'Fugas (% da auga subministrada)', fmt: 'num1'}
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
    yAxisTitle="litros por habitante e día"
    title="Auga que se perde na rede por habitante, {agua_ccaa[0]?.anio}"
    colorPalette={['#dc2626', '#f97316']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

<DataTable data={agua_ccaa} rows=all>
    <Column id=ccaa title="Comunidade" />
    <Column id=hogares_l_hab_dia title="Fogares (l/hab/día)" fmt="num0" />
    <Column id=perdidas_reales_l_hab_dia title="Fugas (l/hab/día)" fmt="num0" />
    <Column id=perdidas_reales_pct title="Fugas (% subministrado)" fmt="num1" />
    <Column id=no_registrada_pct title="Non rexistrada (%)" fmt="num1" />
    <Column id=hogares_equivalentes_perdidas title="Fogares equivalentes ás fugas" fmt="num0" />
</DataTable>

<p class="text-xs text-gray-500">Fogares equivalentes (elaboración propia): perdas reais do ano divididas polo consumo anual dun fogar medio da comunidade (litros por habitante e día dos fogares por 365 polo tamaño medio do fogar).</p>

## Canto custa a auga?

Custo unitario da auga: o que facturan as empresas e concellos polo subministro e polo saneamento e a depuración, dividido polos metros cúbicos facturados, en **euros de {kpi_agua[0]?.anio_base}**, descontada a inflación. Non é a factura dun fogar concreto: mestura tarifas domésticas e de empresas e non inclúe o IVE.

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
    yAxisTitle="€ por m³ (euros de {kpi_agua[0]?.anio_base})"
    title="España: custo unitario da auga descontada a inflación"
    colorPalette={['#0284c7', '#7c3aed']}
/>

En {kpi_agua[0]?.anio} o metro cúbico custou {formatNumber(kpi_agua[0]?.coste_eur_m3, 2)} € ({formatNumber(kpi_agua[0]?.coste_eur_m3_real, 2)} € de {kpi_agua[0]?.anio_base}), fronte a {formatNumber(kpi_agua[0]?.coste_real_2000, 2)} € de {kpi_agua[0]?.anio_base} en 2000. A suba vén sobre todo do saneamento: a depuración que esixe a directiva europea de augas residuais.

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
    yAxisTitle="€ por m³"
    title="Custo unitario da auga por comunidade, {agua_ccaa[0]?.anio} (euros de {agua_ccaa[0]?.anio_base})"
    colorPalette={['#0284c7', '#7c3aed']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

## Quen usa a auga?

Auga doce captada de ríos, encoros e acuíferos por sector, segundo os datos que España comunica a Eurostat (último ano: {captacion_es[0]?.anio}). A agricultura de regadío é con diferenza o maior usuario; a auga de refrixeración das centrais eléctricas devólvese case toda ao río.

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
    yAxisTitle="hectómetros cúbicos ao ano"
    title="España: auga doce captada por sector"
    colorPalette={['#65a30d', '#0284c7', '#a16207', '#94a3b8', '#a855f7']}
/>

En {captacion_es[0]?.anio} a agricultura levou o {formatNumber(captacion_es[0]?.agricultura_pct, 0)} % da auga captada e o abastecemento de vilas e cidades, o {formatNumber(captacion_es[0]?.abastecimiento_pct, 0)} %: en total, {formatNumber(captacion_es[0]?.total_m3_hab, 0)} m³ por habitante e ano.

### Estrés hídrico: España fronte a Europa

O **índice de explotación hídrica (WEI+)** compara a auga que se consome coa que se renova cada ano en ríos e acuíferos. Por riba do 20 % fálase de estrés hídrico e por riba do 40 %, de estrés grave. A media dun país agocha moito: o estrés concéntrase nalgunhas concas e nos meses secos.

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
    yAxisTitle="% dos recursos renovables"
    title="Índice de explotación hídrica (WEI+), media de cada país"
>
    <ReferenceLine y=20 label="Estrés hídrico" color="#f97316" />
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
    yAxisTitle="% da auga captada para abastecemento"
    title="Auga desalgada no abastecemento urbano, {agua_ccaa[0]?.anio}"
    colorPalette={['#0891b2']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

## Depuración, augas de baño e espazos protexidos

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

A **depuración** das augas residuais urbanas é obrigatoria na UE desde 1991 (Directiva 91/271/CEE). España foi condenada polo Tribunal de Xustiza da UE por aglomeracións que non depuraban como esixe a directiva (asunto C-205/17, de 2018, con multas coercitivas). En {naturaleza_ult[0]?.anio_depuracion} o {formatNumber(naturaleza_ult[0]?.depuracion_secundaria, 1)} % da poboación estaba conectada a unha depuradora con polo menos tratamento secundario (biolóxico).

<DataTable data={naturaleza_ult} rows=all>
    <Column id=pais title="País" />
    <Column id=depuracion_secundaria title="Poboación con depuración secundaria (%)" fmt="num1" />
    <Column id=banos_costa title="Augas de baño costeiras excelentes (%)" fmt="num1" />
    <Column id=banos_interior title="Augas de baño interiores excelentes (%)" fmt="num1" />
    <Column id=protegida_terrestre title="Superficie terrestre protexida (%)" fmt="num1" />
    <Column id=protegida_marina title="Superficie mariña protexida (%)" fmt="num1" />
    <Column id=nitratos title="Nitratos en augas subterráneas (mg/l)" fmt="num1" />
</DataTable>

<p class="text-xs text-gray-500">Último ano con datos de cada indicador e país: depuración e nitratos, ata {naturaleza_ult[0]?.anio_depuracion}; augas de baño, {naturaleza_ult[0]?.anio_banos}; espazos protexidos, {naturaleza_ult[0]?.anio_protegida}. Un oco significa que o país non informa a Eurostat. 50 mg/l de nitratos é o límite da auga potable.</p>

```sql banos_serie
SELECT anio, pais, banos_interior_excelente_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND banos_interior_excelente_pct IS NOT NULL
ORDER BY anio, pais
```

As praias españolas teñen auga de calidade excelente no {formatNumber(naturaleza_ult[0]?.banos_costa, 0)} % dos puntos de baño avaliados, pero en ríos, lagos e encoros a proporción baixa ao {formatNumber(naturaleza_ult[0]?.banos_interior, 0)} %, por debaixo da media europea.

<LineChart
    data={banos_serie}
    x=anio
    y=banos_interior_excelente_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% das zonas de baño"
    title="Zonas de baño interiores con calidade excelente"
/>

```sql nitratos_serie
SELECT anio, pais, nitratos_mg_l
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND nitratos_mg_l IS NOT NULL
ORDER BY anio, pais
```

Os **nitratos** dos abonos e dos xurros contaminan os acuíferos. A concentración media nas augas subterráneas de España está entre as máis altas dos países que informan a Eurostat.

<LineChart
    data={nitratos_serie}
    x=anio
    y=nitratos_mg_l
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="mg/l de nitratos"
    title="Nitratos en augas subterráneas (media dos puntos de control)"
/>

Relacionado: [encoros](/gl/energia-clima/embalses), [calidade do aire](/gl/energia-clima/calidad-del-aire), [emisións](/gl/energia-clima/emisiones) e [incendios](/gl/energia-clima/incendios).

---

## Fontes e notas

- **Residuos municipais por país**: Eurostat, [env_wasmun](https://ec.europa.eu/eurostat/databrowser/view/env_wasmun/default/table) (xeración e tratamento, kg por habitante e toneladas, desde 1995). A taxa de reciclaxe é reciclaxe de materiais máis compostaxe e dixestión sobre o xerado, como o indicador [sdg_11_60](https://ec.europa.eu/eurostat/databrowser/view/sdg_11_60/default/table). Obxectivos: [Directiva (UE) 2018/851](https://eur-lex.europa.eu/eli/dir/2018/851/oj) e [Lei 7/2022 de residuos](https://www.boe.es/eli/es/l/2022/04/08/7/con) (55 % en 2025, 60 % en 2030, 65 % en 2035); vertido máximo do 10 % en 2035: [Directiva (UE) 2018/850](https://eur-lex.europa.eu/eli/dir/2018/850/oj) e [Real Decreto 646/2020](https://www.boe.es/eli/es/rd/2020/07/07/646/con).
- **Residuos por comunidade**: INE, [Estatísticas sobre recollida e tratamento de residuos](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176844&menu=resultados&idp=1254735976612), [táboa 67547](https://www.ine.es/jaxi/Tabla.htm?tpx=67547) (toneladas recollidas por tipo e comunidade, desde 2010; sen Ceuta nin Melilla). Quilos por habitante co padrón a 1 de xaneiro (o INE usa a poboación a 1 de xullo, por iso as súas cifras difiren nuns poucos quilos). O total exclúe os residuos de construción e demolición e a categoría «outros», como fai o INE.
- **Envases**: Eurostat, [cei_wm020](https://ec.europa.eu/eurostat/databrowser/view/cei_wm020/default/table) (taxa de reciclaxe co método dos obxectivos de 2025) e [env_waspac](https://ec.europa.eu/eurostat/databrowser/view/env_waspac/default/table) (envases xerados por habitante). Obxectivos: [Directiva (UE) 2018/852](https://eur-lex.europa.eu/eli/dir/2018/852/oj) e [Real Decreto 1055/2022 de envases](https://www.boe.es/eli/es/rd/2022/12/27/1055/con).
- **Residuos por actividade**: Eurostat, [env_wasgen](https://ec.europa.eu/eurostat/databrowser/view/env_wasgen/default/table) (bienal). **Uso circular de materiais**: [env_ac_cur](https://ec.europa.eu/eurostat/databrowser/view/env_ac_cur/default/table).
- **Auga urbana por comunidade**: INE, [Estatística sobre o subministro e saneamento da auga](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176834&menu=resultados&idp=1254735976602), series 2000-2024: [indicadores por habitante](https://www.ine.es/jaxi/Tabla.htm?tpx=53454), [custo unitario](https://www.ine.es/jaxi/Tabla.htm?tpx=53456), [volumes por usuario](https://www.ine.es/jaxi/Tabla.htm?tpx=53448), [auga non rexistrada](https://www.ine.es/jaxi/Tabla.htm?tpx=53447) e [captación por orixe](https://www.ine.es/jaxi/Tabla.htm?tpx=53445). Ceuta e Melilla aparecen xuntas e non se inclúen. Euros constantes co IPC do INE. **Tamaño medio do fogar**: INE, Estatística Continua de Poboación (desde 2021).
- **Captación de auga por sector**: Eurostat, [env_wat_abs](https://ec.europa.eu/eurostat/databrowser/view/env_wat_abs/default/table) (España, ata 2020). **WEI+**: Eurostat e Axencia Europea de Medio Ambiente, [sdg_06_60](https://ec.europa.eu/eurostat/databrowser/view/sdg_06_60/default/table).
- **Depuración**: Eurostat, [env_ww_con](https://ec.europa.eu/eurostat/databrowser/view/env_ww_con/default/table). **Augas de baño**: [sdg_14_40](https://ec.europa.eu/eurostat/databrowser/view/sdg_14_40/default/table) (datos da Axencia Europea de Medio Ambiente). **Nitratos**: [sdg_06_40](https://ec.europa.eu/eurostat/databrowser/view/sdg_06_40/default/table). **Espazos protexidos**: [env_bio4](https://ec.europa.eu/eurostat/databrowser/view/env_bio4/default/table). Sentenza do Tribunal de Xustiza da UE de 25 de xullo de 2018, [asunto C-205/17](https://curia.europa.eu/juris/liste.jsf?num=C-205/17).
- **Elaboración propia**: anos de atraso de cada país respecto aos obxectivos de reciclaxe e vertido, ritmo da recollida separada de cada comunidade e auga perdida en fugas en fogares equivalentes; método, exclusións e limitacións en `docs/elaboracion-propia/residuos.md`.
- Licenzas: Eurostat, reutilización libre citando a fonte (CC BY 4.0); INE, reutilización libre citando a fonte.

<LastRefreshed prefix="Última sincronización de datos" />
