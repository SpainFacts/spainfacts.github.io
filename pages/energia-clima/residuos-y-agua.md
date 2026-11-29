---
title: Residuos, reciclaje y agua
description: "Cuánta basura genera cada habitante y adónde va, si España llegará a los objetivos de reciclaje de la UE, recogida separada por comunidad, envases y plásticos, consumo y pérdidas de agua por comunidad, coste del agua, quién la usa, depuración, aguas de baño y espacios protegidos, comparado con Europa."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import MapaEspana from '../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';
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

# ♻️ Residuos, reciclaje y agua

Cuánta basura genera cada habitante de España y qué se hace con ella, si el país llegará a los objetivos de reciclaje que fija la Unión Europea, cómo recoge cada comunidad autónoma, cuánta agua llega a los hogares y cuánta se pierde por el camino, cuánto cuesta y quién la usa. Las cifras van **por habitante** y los euros, **descontada la inflación**. Las reservas de los embalses están en su propia página: [embalses](/energia-clima/embalses).

<Grid cols=4>
    <KpiCard
        title="Residuos municipales por habitante"
        value={kpi_mun[0]?.generados_kg_hab}
        formattedValue="{formatNumber(kpi_mun[0]?.generados_kg_hab, 0)} kg"
        period="generados en {kpi_mun[0]?.anio} · UE-27: {formatNumber(kpi_mun[0]?.ue_kg_hab, 0)} kg"
        direction="positive-down"
        source="Eurostat"
        sparklineData={serie_mun_es.map(d => ({...d, y: d.generados_kg_hab}))}
    />
    <KpiCard
        title="Tasa de reciclaje"
        value={kpi_mun[0]?.reciclaje_pct}
        formattedValue="{formatNumber(kpi_mun[0]?.reciclaje_pct, 1)} %"
        period="de los residuos municipales en {kpi_mun[0]?.anio} · objetivo 2025: 55 % · UE-27: {formatNumber(kpi_mun[0]?.ue_reciclaje_pct, 1)} %"
        direction="positive-up"
        source="Eurostat"
        sparklineData={serie_mun_es.map(d => ({...d, y: d.reciclaje_pct}))}
    />
    <KpiCard
        title="Agua que consume cada habitante en casa"
        value={kpi_agua[0]?.hogares_l_hab_dia}
        formattedValue="{formatNumber(kpi_agua[0]?.hogares_l_hab_dia, 0)} litros al día"
        period="distribuida a los hogares en {kpi_agua[0]?.anio} · en 2000: {formatNumber(kpi_agua[0]?.hogares_2000, 0)}"
        direction="positive-down"
        source="INE"
        sparklineData={serie_agua_es.map(d => ({...d, y: d.hogares_l_hab_dia}))}
    />
    <KpiCard
        title="Agua perdida en fugas de la red"
        value={kpi_agua[0]?.perdidas_reales_l_hab_dia}
        formattedValue="{formatNumber(kpi_agua[0]?.perdidas_reales_l_hab_dia, 0)} litros al día"
        period="por habitante en {kpi_agua[0]?.anio}: lo que gastan {formatNumber(kpi_agua[0]?.hogares_equivalentes_perdidas / 1e6, 1)} millones de hogares. Elaboración propia"
        direction="positive-down"
        source="INE"
        sparklineData={serie_agua_es.map(d => ({...d, y: d.perdidas_reales_l_hab_dia}))}
    />
</Grid>

## ¿Cuánta basura genera cada habitante?

Residuos municipales: los de los hogares y los parecidos de comercios, oficinas y servicios que recogen los ayuntamientos. En {kpi_mun[0]?.anio} cada habitante de España generó {formatNumber(kpi_mun[0]?.generados_kg_hab, 0)} kilos, frente a {formatNumber(kpi_mun[0]?.kg_1995, 0)} en 1995 y {formatNumber(kpi_mun[0]?.ue_kg_hab, 0)} de media en la UE-27.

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
    yAxisTitle="kg por habitante y año"
    title="Residuos municipales generados por habitante"
/>

## ¿Adónde va la basura?

Destino de los residuos municipales de España en porcentaje de lo generado. **Reciclaje** es el reciclaje de materiales (papel, vidrio, metales, plásticos) más el compostaje y la digestión de la materia orgánica; es la tasa que cuenta para los objetivos de la UE. Los destinos no suman exactamente 100 porque parte de los residuos se exporta o se queda en existencias y algunos rechazos se cuentan dos veces.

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
    yAxisTitle="% de los residuos generados"
    title="España: destino de los residuos municipales"
    colorPalette={['#16a34a', '#84cc16', '#f97316', '#78716c']}
/>

En {kpi_mun[0]?.anio}, el {formatNumber(kpi_mun[0]?.vertedero_pct, 1)} % de los residuos municipales de España acabó en un vertedero (UE-27: {formatNumber(kpi_mun[0]?.ue_vertedero_pct, 1)} %) y el {formatNumber(kpi_mun[0]?.reciclaje_pct, 1)} % se recicló o se compostó. La ley obliga a que en 2035 no vaya al vertedero más del 10 %.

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
    yAxisTitle="% reciclado o compostado"
    title="Tasa de reciclaje de residuos municipales en {ue_destinos[0]?.anio}"
    colorPalette={['#94a3b8', '#dc2626', '#2563eb']}
>
    <ReferenceLine y=55 label="Objetivo 2025" color="#16a34a" />
</BarChart>

## ¿Llegará España a los objetivos de reciclaje?

Elaboración propia, **aproximación**: recta de tendencia de la tasa de reciclaje de cada país en sus últimos diez años con dato y año en que llegaría al 55 % (objetivo de 2025), al 60 % (2030) y al 65 % (2035); para el vertedero, año en que bajaría al 10 % (objetivo de 2035). Los años de retraso son la diferencia con el año del objetivo. Las tasas no suben en línea recta: dependen de la recogida separada de la materia orgánica (obligatoria desde 2022 en los municipios de más de 5.000 habitantes y desde 2024 en el resto), de las plantas de tratamiento y de cómo se mide. Es una indicación de ritmo, no una previsión.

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

Al ritmo de los últimos diez años (+{formatNumber(retraso_es[0]?.reciclaje_pend_puntos_anio, 2)} puntos al año), España llegaría al 55 % de reciclaje en {retraso_es[0]?.anio_reciclaje_55}, {retraso_es[0]?.retraso_2025_anios} años tarde, y al 60 % en {retraso_es[0]?.anio_reciclaje_60}. El vertido bajaría al 10 % en {retraso_es[0]?.anio_vertedero_10}, {retraso_es[0]?.retraso_vertedero_2035_anios} años después de 2035. De los {retraso_resumen[0]?.paises} países de la UE, {retraso_resumen[0]?.ya_cumplen} ya superan el 55 % y {retraso_resumen[0]?.a_tiempo} llegarían a tiempo a su ritmo actual.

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
    yAxisTitle="% de los residuos generados"
    title="Tasa de reciclaje de residuos municipales"
>
    <ReferenceLine y=55 label="Objetivo 2025" color="#16a34a" />
    <ReferenceLine y=65 label="Objetivo 2035" color="#15803d" />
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
    <Column id=reciclaje_pct title="Reciclaje (%)" fmt="num1" />
    <Column id=reciclaje_pend_puntos_anio title="Tendencia (puntos al año)" fmt="num2" />
    <Column id=anio_reciclaje_55 title="Año en que llegaría al 55 %" fmt="0" />
    <Column id=retraso_2025_anios title="Años de retraso" fmt="num0" contentType=delta downIsGood=true />
    <Column id=anio_reciclaje_65 title="Año en que llegaría al 65 %" fmt="0" />
    <Column id=vertedero_pct title="Vertedero (%)" fmt="num1" />
    <Column id=anio_vertedero_10 title="Año en que bajaría al 10 % de vertido" fmt="0" />
    <Column id=situacion_2025 title="Situación" />
</DataTable>

## ¿Cuánto recoge cada comunidad y cuánto por separado?

Residuos municipales recogidos por los servicios públicos de cada comunidad (sin escombros de obras), en kilos por habitante. Las comunidades turísticas recogen más por habitante porque su población real es mayor que la empadronada. La **recogida separada** (papel, vidrio, envases, orgánica y otros) es el primer paso para reciclar; lo que va al contenedor de resto (**mezclados**) se puede clasificar después en planta, pero se recupera mucho menos.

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

En {ccaa_ult[0]?.anio}, {ccaa_extremos[0]?.mas} recogió {formatNumber(ccaa_extremos[0]?.mas_kg, 0)} kilos por habitante y {ccaa_extremos[0]?.menos}, {formatNumber(ccaa_extremos[0]?.menos_kg, 0)}. La recogida separada fue del {formatNumber(ccaa_extremos[0]?.espana_sep_pct, 1)} % en España, entre el {formatNumber(ccaa_extremos[0]?.mas_sep_pct, 1)} % de {ccaa_extremos[0]?.mas_sep} y el {formatNumber(ccaa_extremos[0]?.menos_sep_pct, 1)} % de {ccaa_extremos[0]?.menos_sep}.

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
    title="Recogida separada en % de los residuos municipales, {ccaa_ult[0]?.anio} (sin Ceuta ni Melilla)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'separada_pct', title: 'Recogida separada (%)', fmt: 'num1'},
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
    title="Residuos recogidos por habitante y tipo en {ccaa_ult[0]?.anio}"
    colorPalette={['#78716c', '#2563eb', '#16a34a', '#facc15', '#a16207', '#a855f7']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

### ¿Cuándo llegaría cada comunidad al 55 % de recogida separada?

Elaboración propia, **aproximación**: el INE no publica la tasa de reciclaje por comunidad, solo lo que se recoge. Como indicador del ritmo se usa la recogida separada en porcentaje de lo recogido, su recta de tendencia de los últimos diez años y el año en que llegaría al 55 %. El 55 % es una referencia tomada del objetivo de reciclaje de 2025 para España, no una obligación de cada comunidad, y las dos cifras no son iguales: parte de lo mezclado se recicla tras clasificarlo en planta y parte de lo recogido por separado (impropios) no se recicla.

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
    yAxisTitle="% de los residuos recogidos"
    title="Recogida separada: España y las comunidades más pobladas y la que más separa"
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

```sql retraso_ccaa
SELECT nombre, separada_pct, separada_pct_hace_10, separada_kg_hab, pendiente_puntos_anio, anio_separada_55, situacion, CAST(anio_ultimo AS INTEGER) AS anio_ultimo
FROM mother.residuos_retraso_ccaa
ORDER BY CASE WHEN nivel = 'pais' THEN 0 ELSE 1 END, anio_separada_55 NULLS LAST, separada_pct DESC
```

<DataTable data={retraso_ccaa} rows=all>
    <Column id=nombre title="Territorio" />
    <Column id=separada_pct title="Recogida separada (%)" fmt="num1" />
    <Column id=separada_pct_hace_10 title="Hace diez años (%)" fmt="num1" />
    <Column id=separada_kg_hab title="Separada (kg por habitante)" fmt="num0" />
    <Column id=pendiente_puntos_anio title="Tendencia (puntos al año)" fmt="num2" />
    <Column id=anio_separada_55 title="Año en que llegaría al 55 %" fmt="0" />
    <Column id=situacion title="Situación" />
</DataTable>

## Envases y plásticos

Porcentaje de los envases puestos en el mercado que se recicla, por material, con el método de cálculo que la UE exige desde 2020. La directiva de envases fija objetivos por material para 2025 y 2030; el metal tiene dos (70 % para el acero y 50 % para el aluminio en 2025).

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
    <Column id=objetivo_2025 title="Objetivo 2025 (%)" fmt="num0" />
    <Column id=objetivo_2030 title="Objetivo 2030 (%)" fmt="num0" />
    <Column id=generados_es title="España: envases generados (kg por habitante)" fmt="num1" />
    <Column id=generados_ue title="UE-27: envases generados (kg por habitante)" fmt="num1" />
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

El plástico es el material más lejos de su objetivo: en {plastico_es[0]?.anio} se recicló el {formatNumber(plastico_es[0]?.reciclado_pct, 1)} % de los envases de plástico, frente al 50 % exigido para 2025. Cada habitante generó {formatNumber(plastico_es[0]?.generados_kg_hab, 1)} kilos de residuos de envases de plástico. La serie da un salto en 2020, cuando cambió el método de cálculo (se mide lo que entra en la planta de reciclaje, no lo que se recoge).

<LineChart
    data={plastico}
    x=anio
    y=reciclado_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% reciclado"
    title="Envases de plástico: tasa de reciclado"
>
    <ReferenceLine y=50 label="Objetivo 2025" color="#16a34a" />
    <ReferenceLine y=55 label="Objetivo 2030" color="#15803d" />
</LineChart>

## Los residuos de toda la economía

Además de la basura de los hogares, generan residuos la construcción (escombros y tierras), la industria, la minería y las propias plantas de tratamiento de agua y residuos. Kilos por habitante en el último año con dato (Eurostat publica esta estadística cada dos años).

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

En {generacion_total[0]?.anio} se generaron en España {formatNumber(generacion_total[0]?.es_kg, 0)} kilos de residuos de todo tipo por habitante, frente a {formatNumber(generacion_total[0]?.ue_kg, 0)} de media en la UE-27; de ellos, {formatNumber(generacion_total[0]?.es_pel, 0)} kilos eran peligrosos (UE-27: {formatNumber(generacion_total[0]?.ue_pel, 0)}). La diferencia con Europa viene sobre todo de la minería y la construcción.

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
    title="Residuos generados por actividad en {generacion[0]?.anio}"
    colorPalette={['#dc2626', '#2563eb']}
/>

```sql circularidad
SELECT anio, pais, circularidad_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND circularidad_pct IS NOT NULL
ORDER BY anio, pais
```

La **tasa de uso circular de materiales** mide qué parte de todos los materiales que usa la economía procede de residuos reciclados. La UE se ha propuesto duplicarla entre 2020 y 2030.

<LineChart
    data={circularidad}
    x=anio
    y=circularidad_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="% de los materiales usados"
    title="Tasa de uso circular de materiales"
/>

## ¿Cuánta agua gastan los hogares y cuánta se pierde?

Agua del abastecimiento público, según la encuesta del INE a las empresas y ayuntamientos que la gestionan (anual hasta 2020 y cada dos años desde entonces). Las **pérdidas reales** son fugas y roturas en la red; las **aparentes**, agua que se consume pero no se mide ni se cobra (contadores que marcan de menos, fraudes, usos sin contador).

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
    yAxisTitle="litros por habitante y día"
    title="España: agua de los hogares y pérdidas en la red"
    colorPalette={['#0284c7', '#dc2626', '#f97316']}
/>

Cada habitante consumió en casa {formatNumber(kpi_agua[0]?.hogares_l_hab_dia, 0)} litros al día en {kpi_agua[0]?.anio}, frente a {formatNumber(kpi_agua[0]?.hogares_2000, 0)} en 2000. Por las fugas de la red se perdieron {formatNumber(kpi_agua[0]?.perdidas_reales_l_hab_dia, 0)} litros por habitante y día, el {formatNumber(kpi_agua[0]?.perdidas_reales_pct, 1)} % del agua que entró en la red ({formatNumber(kpi_agua[0]?.perdidas_reales_miles_m3 / 1000, 0)} hectómetros cúbicos al año). Contando también las pérdidas aparentes, el {formatNumber(kpi_agua[0]?.no_registrada_pct, 1)} % del agua no llega a registrarse. Elaboración propia: el agua perdida en fugas equivale al consumo de **{formatNumber(kpi_agua[0]?.hogares_equivalentes_perdidas / 1e6, 1)} millones de hogares** de tamaño medio.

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
    title="Agua distribuida a los hogares, litros por habitante y día, {agua_ccaa[0]?.anio} (sin Ceuta ni Melilla)"
    tooltip={[
        {id: 'ccaa', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'hogares_l_hab_dia', title: 'Hogares (litros por habitante y día)', fmt: 'num0'},
        {id: 'perdidas_reales_l_hab_dia', title: 'Fugas (litros por habitante y día)', fmt: 'num0'},
        {id: 'perdidas_reales_pct', title: 'Fugas (% del agua suministrada)', fmt: 'num1'}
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
    yAxisTitle="litros por habitante y día"
    title="Agua que se pierde en la red por habitante, {agua_ccaa[0]?.anio}"
    colorPalette={['#dc2626', '#f97316']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

<DataTable data={agua_ccaa} rows=all>
    <Column id=ccaa title="Comunidad" />
    <Column id=hogares_l_hab_dia title="Hogares (l/hab/día)" fmt="num0" />
    <Column id=perdidas_reales_l_hab_dia title="Fugas (l/hab/día)" fmt="num0" />
    <Column id=perdidas_reales_pct title="Fugas (% suministrado)" fmt="num1" />
    <Column id=no_registrada_pct title="No registrada (%)" fmt="num1" />
    <Column id=hogares_equivalentes_perdidas title="Hogares equivalentes a las fugas" fmt="num0" />
</DataTable>

<p class="text-xs text-gray-500">Hogares equivalentes (elaboración propia): pérdidas reales del año divididas por el consumo anual de un hogar medio de la comunidad (litros por habitante y día de los hogares por 365 por el tamaño medio del hogar).</p>

## ¿Cuánto cuesta el agua?

Coste unitario del agua: lo que facturan las empresas y ayuntamientos por el suministro y por el alcantarillado y la depuración, dividido por los metros cúbicos facturados, en **euros de {kpi_agua[0]?.anio_base}**, descontada la inflación. No es la factura de un hogar concreto: mezcla tarifas domésticas y de empresas y no incluye el IVA.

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
    title="España: coste unitario del agua descontada la inflación"
    colorPalette={['#0284c7', '#7c3aed']}
/>

En {kpi_agua[0]?.anio} el metro cúbico costó {formatNumber(kpi_agua[0]?.coste_eur_m3, 2)} € ({formatNumber(kpi_agua[0]?.coste_eur_m3_real, 2)} € de {kpi_agua[0]?.anio_base}), frente a {formatNumber(kpi_agua[0]?.coste_real_2000, 2)} € de {kpi_agua[0]?.anio_base} en 2000. La subida viene sobre todo del saneamiento: la depuración que exige la directiva europea de aguas residuales.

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
    title="Coste unitario del agua por comunidad, {agua_ccaa[0]?.anio} (euros de {agua_ccaa[0]?.anio_base})"
    colorPalette={['#0284c7', '#7c3aed']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

## ¿Quién usa el agua?

Agua dulce captada de ríos, embalses y acuíferos por sector, según los datos que España comunica a Eurostat (último año: {captacion_es[0]?.anio}). La agricultura de regadío es con diferencia el mayor usuario; el agua de refrigeración de las centrales eléctricas se devuelve casi toda al río.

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
    yAxisTitle="hectómetros cúbicos al año"
    title="España: agua dulce captada por sector"
    colorPalette={['#65a30d', '#0284c7', '#a16207', '#94a3b8', '#a855f7']}
/>

En {captacion_es[0]?.anio} la agricultura se llevó el {formatNumber(captacion_es[0]?.agricultura_pct, 0)} % del agua captada y el abastecimiento de pueblos y ciudades, el {formatNumber(captacion_es[0]?.abastecimiento_pct, 0)} %: en total, {formatNumber(captacion_es[0]?.total_m3_hab, 0)} m³ por habitante y año.

### Estrés hídrico: España frente a Europa

El **índice de explotación hídrica (WEI+)** compara el agua que se consume con la que se renueva cada año en ríos y acuíferos. Por encima del 20 % se habla de estrés hídrico y por encima del 40 %, de estrés grave. La media de un país esconde mucho: el estrés se concentra en algunas cuencas y en los meses secos.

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
    yAxisTitle="% de los recursos renovables"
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
    yAxisTitle="% del agua captada para abastecimiento"
    title="Agua desalada en el abastecimiento urbano, {agua_ccaa[0]?.anio}"
    colorPalette={['#0891b2']}
    echartsOptions={{ eventos: { gobiernos: false } }}
/>

## Depuración, aguas de baño y espacios protegidos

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

La **depuración** de las aguas residuales urbanas es obligatoria en la UE desde 1991 (Directiva 91/271/CEE). España ha sido condenada por el Tribunal de Justicia de la UE por aglomeraciones que no depuraban como exige la directiva (asunto C-205/17, de 2018, con multas coercitivas). En {naturaleza_ult[0]?.anio_depuracion} el {formatNumber(naturaleza_ult[0]?.depuracion_secundaria, 1)} % de la población estaba conectada a una depuradora con al menos tratamiento secundario (biológico).

<DataTable data={naturaleza_ult} rows=all>
    <Column id=pais title="País" />
    <Column id=depuracion_secundaria title="Población con depuración secundaria (%)" fmt="num1" />
    <Column id=banos_costa title="Aguas de baño costeras excelentes (%)" fmt="num1" />
    <Column id=banos_interior title="Aguas de baño interiores excelentes (%)" fmt="num1" />
    <Column id=protegida_terrestre title="Superficie terrestre protegida (%)" fmt="num1" />
    <Column id=protegida_marina title="Superficie marina protegida (%)" fmt="num1" />
    <Column id=nitratos title="Nitratos en aguas subterráneas (mg/l)" fmt="num1" />
</DataTable>

<p class="text-xs text-gray-500">Último año con dato de cada indicador y país: depuración y nitratos, hasta {naturaleza_ult[0]?.anio_depuracion}; aguas de baño, {naturaleza_ult[0]?.anio_banos}; espacios protegidos, {naturaleza_ult[0]?.anio_protegida}. Un hueco es que el país no informa a Eurostat. 50 mg/l de nitratos es el límite del agua potable.</p>

```sql banos_serie
SELECT anio, pais, banos_interior_excelente_pct
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND banos_interior_excelente_pct IS NOT NULL
ORDER BY anio, pais
```

Las playas españolas tienen agua de calidad excelente en el {formatNumber(naturaleza_ult[0]?.banos_costa, 0)} % de los puntos de baño evaluados, pero en ríos, lagos y embalses la proporción baja al {formatNumber(naturaleza_ult[0]?.banos_interior, 0)} %, por debajo de la media europea.

<LineChart
    data={banos_serie}
    x=anio
    y=banos_interior_excelente_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="% de las zonas de baño"
    title="Zonas de baño interiores con calidad excelente"
/>

```sql nitratos_serie
SELECT anio, pais, nitratos_mg_l
FROM mother.residuos_indicadores_paises
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND nitratos_mg_l IS NOT NULL
ORDER BY anio, pais
```

Los **nitratos** de los abonos y los purines contaminan los acuíferos. La concentración media en las aguas subterráneas de España es de las más altas entre los países que informan a Eurostat.

<LineChart
    data={nitratos_serie}
    x=anio
    y=nitratos_mg_l
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="mg/l de nitratos"
    title="Nitratos en aguas subterráneas (media de los puntos de control)"
/>

Relacionado: [embalses](/energia-clima/embalses), [calidad del aire](/energia-clima/calidad-del-aire), [emisiones](/energia-clima/emisiones) e [incendios](/energia-clima/incendios).

---

## Fuentes y notas

- **Residuos municipales por país**: Eurostat, [env_wasmun](https://ec.europa.eu/eurostat/databrowser/view/env_wasmun/default/table) (generación y tratamiento, kg por habitante y toneladas, desde 1995). La tasa de reciclaje es reciclaje de materiales más compostaje y digestión sobre lo generado, como el indicador [sdg_11_60](https://ec.europa.eu/eurostat/databrowser/view/sdg_11_60/default/table). Objetivos: [Directiva (UE) 2018/851](https://eur-lex.europa.eu/eli/dir/2018/851/oj) y [Ley 7/2022 de residuos](https://www.boe.es/eli/es/l/2022/04/08/7/con) (55 % en 2025, 60 % en 2030, 65 % en 2035); vertido máximo del 10 % en 2035: [Directiva (UE) 2018/850](https://eur-lex.europa.eu/eli/dir/2018/850/oj) y [Real Decreto 646/2020](https://www.boe.es/eli/es/rd/2020/07/07/646/con).
- **Residuos por comunidad**: INE, [Estadísticas sobre recogida y tratamiento de residuos](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176844&menu=resultados&idp=1254735976612), [tabla 67547](https://www.ine.es/jaxi/Tabla.htm?tpx=67547) (toneladas recogidas por tipo y comunidad, desde 2010; sin Ceuta ni Melilla). Kilos por habitante con el padrón a 1 de enero (el INE usa la población a 1 de julio, por eso sus cifras difieren en unos pocos kilos). El total excluye los residuos de construcción y demolición y la categoría «otros», como hace el INE.
- **Envases**: Eurostat, [cei_wm020](https://ec.europa.eu/eurostat/databrowser/view/cei_wm020/default/table) (tasa de reciclado con el método de los objetivos de 2025) y [env_waspac](https://ec.europa.eu/eurostat/databrowser/view/env_waspac/default/table) (envases generados por habitante). Objetivos: [Directiva (UE) 2018/852](https://eur-lex.europa.eu/eli/dir/2018/852/oj) y [Real Decreto 1055/2022 de envases](https://www.boe.es/eli/es/rd/2022/12/27/1055/con).
- **Residuos por actividad**: Eurostat, [env_wasgen](https://ec.europa.eu/eurostat/databrowser/view/env_wasgen/default/table) (bienal). **Uso circular de materiales**: [env_ac_cur](https://ec.europa.eu/eurostat/databrowser/view/env_ac_cur/default/table).
- **Agua urbana por comunidad**: INE, [Estadística sobre el suministro y saneamiento del agua](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176834&menu=resultados&idp=1254735976602), series 2000-2024: [indicadores por habitante](https://www.ine.es/jaxi/Tabla.htm?tpx=53454), [coste unitario](https://www.ine.es/jaxi/Tabla.htm?tpx=53456), [volúmenes por usuario](https://www.ine.es/jaxi/Tabla.htm?tpx=53448), [agua no registrada](https://www.ine.es/jaxi/Tabla.htm?tpx=53447) y [captación por origen](https://www.ine.es/jaxi/Tabla.htm?tpx=53445). Ceuta y Melilla aparecen juntas y no se incluyen. Euros constantes con el IPC del INE. **Tamaño medio del hogar**: INE, Estadística Continua de Población (desde 2021).
- **Captación de agua por sector**: Eurostat, [env_wat_abs](https://ec.europa.eu/eurostat/databrowser/view/env_wat_abs/default/table) (España, hasta 2020). **WEI+**: Eurostat y Agencia Europea de Medio Ambiente, [sdg_06_60](https://ec.europa.eu/eurostat/databrowser/view/sdg_06_60/default/table).
- **Depuración**: Eurostat, [env_ww_con](https://ec.europa.eu/eurostat/databrowser/view/env_ww_con/default/table). **Aguas de baño**: [sdg_14_40](https://ec.europa.eu/eurostat/databrowser/view/sdg_14_40/default/table) (datos de la Agencia Europea de Medio Ambiente). **Nitratos**: [sdg_06_40](https://ec.europa.eu/eurostat/databrowser/view/sdg_06_40/default/table). **Espacios protegidos**: [env_bio4](https://ec.europa.eu/eurostat/databrowser/view/env_bio4/default/table). Sentencia del Tribunal de Justicia de la UE de 25 de julio de 2018, [asunto C-205/17](https://curia.europa.eu/juris/liste.jsf?num=C-205/17).
- **Elaboración propia**: años de retraso de cada país respecto a los objetivos de reciclaje y vertido, ritmo de la recogida separada de cada comunidad y agua perdida en fugas en hogares equivalentes; método, exclusiones y limitaciones en `docs/elaboracion-propia/residuos.md`.
- Licencias: Eurostat, reutilización libre citando la fuente (CC BY 4.0); INE, reutilización libre citando la fuente.

<LastRefreshed prefix="Última sincronización de datos" />
