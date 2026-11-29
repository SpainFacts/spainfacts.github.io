---
title: Etxebizitza-parkea eta edukitza
description: "Zenbat etxebizitza dauden Espainian 1.000 biztanleko eta etxeko, zenbat dauden hutsik 2021eko Zentsuko elektrizitate-kontsumoaren arabera, zein urtetakoak diren, nor bizi den jabetzan edo alokairuan, Europarekin nola alderatzen den eta zenbat etxe sortzen diren amaitutako etxebizitzen aldean."
i18n_origen: 7447fda05716
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../../../src/lib/utils.js';
    // Urteen atzizkiak (euskara): 2021ean, 2022an, 2011n · 2021eko, 2022ko · 2010etik, 2020tik
    const urteK = (y) => { const n = Number(y) % 100, k = n < 20 ? n : n % 20; return [1, 5, 10, 15].includes(k); };
    const urteN = (y) => { const n = Number(y) % 100, k = n < 20 ? n : n % 20; return k === 11 || (n === 0 && Number(y) % 1000 === 0); };
    const urtean = (y) => (y == null ? String() : `${y}${urteN(y) ? 'n' : urteK(y) ? 'ean' : 'an'}`);
    const urteko = (y) => (y == null ? String() : `${y}${urteK(y) ? 'eko' : 'ko'}`);
    const urtetik = (y) => (y == null ? String() : `${y}${urteK(y) ? 'etik' : 'tik'}`);
    const urtera = (y) => (y == null ? String() : `${y}${urteK(y) ? 'era' : 'ra'}`);
</script>

```sql parque
SELECT anio, viviendas, principales, no_principales, no_principales_pct, viviendas_por_1000_hab,
       no_principales_por_1000_hab, viviendas_por_hogar, es_provisional
FROM mother.parquevivienda_parque
WHERE nivel = 'pais'
ORDER BY anio
```

```sql parque_hitos
SELECT
    max(anio) AS anio_ult,
    arg_max(viviendas, anio) AS viviendas_ult,
    arg_max(principales, anio) AS principales_ult,
    arg_max(viviendas_por_1000_hab, anio) AS por_1000_ult,
    arg_max(viviendas_por_hogar, anio) AS por_hogar_ult,
    arg_max(no_principales_pct, anio) AS no_princ_pct_ult,
    min(anio) AS anio_ini,
    arg_min(viviendas_por_1000_hab, anio) AS por_1000_ini,
    arg_min(viviendas_por_hogar, anio) AS por_hogar_ini,
    max(viviendas_por_1000_hab) AS por_1000_max,
    arg_max(anio, viviendas_por_1000_hab) AS anio_por_1000_max
FROM mother.parquevivienda_parque
WHERE nivel = 'pais'
```

```sql parque_tipo
SELECT anio, 'Principales (hogares)' AS tipo, 1000.0 * principales / poblacion AS por_1000
FROM mother.parquevivienda_parque WHERE nivel = 'pais'
UNION ALL
SELECT anio, 'No principales (segunda residencia, vacías y otras)' AS tipo, no_principales_por_1000_hab AS por_1000
FROM mother.parquevivienda_parque WHERE nivel = 'pais'
ORDER BY anio, tipo
```

```sql parque_ccaa
SELECT p.cod, p.nombre AS comunidad, t.ruta, p.anio, p.viviendas_por_1000_hab, p.viviendas_por_hogar,
       p.no_principales_pct, p.viviendas
FROM mother.parquevivienda_parque p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod
WHERE p.nivel = 'ccaa' AND p.anio = (SELECT max(anio) FROM mother.parquevivienda_parque)
ORDER BY p.viviendas_por_1000_hab DESC
```

```sql parque_ccaa_serie
SELECT anio, nombre AS comunidad, viviendas_por_1000_hab
FROM mother.parquevivienda_parque
WHERE nivel = 'ccaa' AND cod IN ('13', '09', '01', '07', '10', '16')
ORDER BY anio, comunidad
```

```sql parque_prov
SELECT p.cod AS cod_prov, p.nombre AS provincia, t.ruta, p.viviendas_por_1000_hab, p.viviendas_por_hogar,
       p.no_principales_pct, p.viviendas, p.principales
FROM mother.parquevivienda_parque p
JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = p.cod
WHERE p.nivel = 'provincia' AND p.anio = (SELECT max(anio) FROM mother.parquevivienda_parque)
ORDER BY p.viviendas_por_1000_hab DESC
```

```sql vacias_es
SELECT viviendas, vacias, bajo_consumo, esporadicas, vacias_pct, bajo_consumo_pct, esporadicas_pct,
       vacias_por_1000_hab, mediana_consumo_kwh, vacias_2011_pct,
       100 - vacias_pct - bajo_consumo_pct - esporadicas_pct AS resto_pct
FROM mother.parquevivienda_vacias
WHERE nivel = 'pais'
```

```sql vacias_tipo
SELECT 'Vacías' AS tipo, 1 AS orden, vacias_pct AS pct, vacias AS viviendas FROM mother.parquevivienda_vacias WHERE nivel = 'pais'
UNION ALL SELECT 'Bajo consumo', 2, bajo_consumo_pct, bajo_consumo FROM mother.parquevivienda_vacias WHERE nivel = 'pais'
UNION ALL SELECT 'Uso esporádico', 3, esporadicas_pct, esporadicas FROM mother.parquevivienda_vacias WHERE nivel = 'pais'
UNION ALL SELECT 'Uso habitual (más de 750 kWh al año)', 4, 100 - vacias_pct - bajo_consumo_pct - esporadicas_pct,
    viviendas - vacias - bajo_consumo - esporadicas FROM mother.parquevivienda_vacias WHERE nivel = 'pais'
ORDER BY orden
```

```sql vacias_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta, vacias_pct, esporadicas_pct, bajo_consumo_pct, vacias,
       vacias_por_1000_hab, vacias_2011_pct, viviendas
FROM mother.parquevivienda_vacias
WHERE nivel = 'provincia'
ORDER BY vacias_pct DESC
```

```sql vacias_ccaa
SELECT nombre AS comunidad, ruta, vacias_pct, esporadicas_pct, vacias_2011_pct, vacias
FROM mother.parquevivienda_vacias
WHERE nivel = 'ccaa'
ORDER BY vacias_pct DESC
```

```sql vacias_extremos
SELECT
    arg_max(provincia, vacias_pct) AS prov_max, max(vacias_pct) AS pct_max,
    arg_min(provincia, vacias_pct) AS prov_min, min(vacias_pct) AS pct_min
FROM ${vacias_prov}
```

```sql vacias_tramo
SELECT substr(tramo_poblacion, 4) AS tramo, tramo_poblacion AS orden, count(*) AS municipios,
       100.0 * sum(vacias) / sum(viviendas) AS vacias,
       100.0 * sum(esporadicas) / sum(viviendas) AS esporadicas
FROM mother.parquevivienda_vacias
WHERE nivel = 'municipio' AND tramo_poblacion IS NOT NULL
GROUP BY tramo_poblacion
ORDER BY orden
```

```sql vacias_tramo_largo
SELECT tramo, orden, 'Vacías' AS tipo, vacias AS pct FROM ${vacias_tramo}
UNION ALL
SELECT tramo, orden, 'Uso esporádico' AS tipo, esporadicas AS pct FROM ${vacias_tramo}
ORDER BY orden, tipo
```

```sql vacias_mun
SELECT v.nombre AS municipio, p.nombre AS provincia, v.poblacion, v.vacias_pct, v.esporadicas_pct,
       v.vacias, v.viviendas, v.vacias_por_1000_hab, v.mediana_consumo_kwh
FROM mother.parquevivienda_vacias v
LEFT JOIN mother.territorios p ON p.nivel = 'provincia' AND p.cod = v.cod_prov
WHERE v.nivel = 'municipio' AND v.poblacion > 10000
ORDER BY v.vacias_pct DESC
```

```sql vacias_mun_hitos
SELECT count(*) AS municipios,
       arg_max(municipio, vacias_pct) AS mun_max, max(vacias_pct) AS pct_max,
       arg_min(municipio, vacias_pct) AS mun_min, min(vacias_pct) AS pct_min
FROM ${vacias_mun}
```

```sql antig
SELECT categoria AS periodo, orden, viviendas, viviendas_pct
FROM mother.parquevivienda_censo
WHERE nivel = 'pais' AND variable = 'Año de construcción'
ORDER BY orden
```

```sql antig_hitos
SELECT
    sum(viviendas_pct) FILTER (WHERE orden <= 7) AS pct_antes_1981,
    sum(viviendas_pct) FILTER (WHERE orden = 10) AS pct_2001_2010,
    sum(viviendas_pct) FILTER (WHERE orden = 11) AS pct_2011_2020,
    sum(viviendas_pct) FILTER (WHERE orden <= 4) AS pct_antes_1951
FROM mother.parquevivienda_censo
WHERE nivel = 'pais' AND variable = 'Año de construcción'
```

```sql antig_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta,
       sum(viviendas_pct) FILTER (WHERE orden <= 7) AS pct_antes_1981,
       sum(viviendas_pct) FILTER (WHERE orden IN (8, 9)) AS pct_1981_2000,
       sum(viviendas_pct) FILTER (WHERE orden IN (10, 11)) AS pct_2001_2020,
       sum(viviendas_pct) FILTER (WHERE orden = 12) AS pct_no_consta
FROM mother.parquevivienda_censo
WHERE nivel = 'provincia' AND variable = 'Año de construcción'
GROUP BY cod, nombre, ruta
ORDER BY pct_antes_1981 DESC
```

```sql tenencia
SELECT anio, regimen, orden, hogares_pct
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Total' AND NOT es_subtotal
ORDER BY anio, orden
```

```sql tenencia_hitos
SELECT
    max(anio) AS anio_ult,
    arg_max(hogares_pct, anio) FILTER (WHERE regimen = 'Propiedad') AS prop_ult,
    arg_min(hogares_pct, anio) FILTER (WHERE regimen = 'Propiedad') AS prop_ini,
    min(anio) AS anio_ini,
    arg_max(hogares_pct, anio) FILTER (WHERE regimen = 'Alquiler a precio de mercado') AS alq_ult,
    arg_min(hogares_pct, anio) FILTER (WHERE regimen = 'Alquiler a precio de mercado') AS alq_ini,
    arg_max(hogares_pct, anio) FILTER (WHERE regimen = 'Propiedad con hipoteca') AS hip_ult,
    arg_max(hogares_pct, anio) FILTER (WHERE regimen = 'Propiedad sin hipoteca') AS sinhip_ult
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Total'
```

```sql tenencia_prop
SELECT anio, hogares_pct
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Total' AND regimen = 'Propiedad'
ORDER BY anio
```

```sql tenencia_edad
SELECT grupo, regimen, orden, hogares_pct
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Edad de la persona de referencia' AND NOT es_subtotal
  AND anio = (SELECT max(anio) FROM mother.parquevivienda_tenencia)
ORDER BY grupo, orden
```

```sql tenencia_jovenes
SELECT anio, grupo, hogares_pct
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Edad de la persona de referencia' AND regimen = 'Propiedad'
ORDER BY anio, grupo
```

```sql tenencia_jovenes_hitos
SELECT
    max(anio) AS anio_ult,
    arg_max(hogares_pct, anio) FILTER (WHERE grupo = 'De 16 a 29 años') AS jov_ult,
    arg_min(hogares_pct, anio) FILTER (WHERE grupo = 'De 16 a 29 años') AS jov_ini,
    arg_max(hogares_pct, anio) FILTER (WHERE grupo = '65 y más años') AS may_ult,
    min(anio) AS anio_ini
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Edad de la persona de referencia' AND regimen = 'Propiedad'
```

```sql tenencia_nac
SELECT grupo, regimen, orden, hogares_pct
FROM mother.parquevivienda_tenencia
WHERE dimension = 'Nacionalidad de la persona de referencia' AND NOT es_subtotal
  AND anio = (SELECT max(anio) FROM mother.parquevivienda_tenencia)
ORDER BY grupo, orden
```

```sql tenencia_ccaa
SELECT cod, nombre AS comunidad, ruta,
       max(hogares_pct) FILTER (WHERE regimen = 'Propiedad') AS propiedad,
       max(hogares_pct) FILTER (WHERE regimen = 'Alquiler a precio de mercado') AS alquiler_mercado,
       max(hogares_pct) FILTER (WHERE regimen = 'Alquiler inferior al precio de mercado') AS alquiler_reducido,
       max(hogares_pct) FILTER (WHERE regimen = 'Cesión') AS cesion
FROM mother.parquevivienda_tenencia_ccaa
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.parquevivienda_tenencia_ccaa)
GROUP BY cod, nombre, ruta
ORDER BY alquiler_mercado DESC
```

```sql tenencia_censo_tramo
SELECT split_part(categoria, ' | ', 1) AS tramo, orden, split_part(categoria, ' | ', 2) AS regimen, viviendas_pct AS pct
FROM mother.parquevivienda_censo
WHERE nivel = 'pais' AND variable = 'Régimen de tenencia por tamaño de municipio'
ORDER BY orden
```

```sql tenencia_censo_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta,
       max(viviendas_pct) FILTER (WHERE categoria = 'Alquiler') AS alquiler_pct,
       max(viviendas_pct) FILTER (WHERE categoria = 'Propiedad') AS propiedad_pct
FROM mother.parquevivienda_censo
WHERE nivel = 'provincia' AND variable = 'Régimen de tenencia'
GROUP BY cod, nombre, ruta
ORDER BY alquiler_pct DESC
```

```sql ue_prop
SELECT pais, valor_pct AS valor, anio,
       CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros países' END AS grupo
FROM mother.parquevivienda_ue
WHERE indicador = 'Propietarios' AND grupo = 'Total'
  AND anio = (SELECT max(anio) FROM mother.parquevivienda_ue WHERE indicador = 'Propietarios' AND cod_pais = 'ES')
  AND (cod_pais IN (SELECT cod_pais FROM mother.paises_iso WHERE es_ue) OR cod_pais = 'EU27_2020')
ORDER BY valor DESC
```

```sql ue_serie
SELECT anio, pais, indicador, valor_pct
FROM mother.parquevivienda_ue
WHERE grupo = 'Total' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql ue_hitos
SELECT
    max(anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Propietarios') AS anio_ult,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Propietarios') AS es_prop,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'Propietarios') AS ue_prop,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'DE' AND indicador = 'Propietarios') AS de_prop,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Alquiler a precio de mercado') AS es_alq,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'Alquiler a precio de mercado') AS ue_alq,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Hacinamiento') AS es_hac,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'Hacinamiento') AS ue_hac,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'Sobrecarga del coste de la vivienda') AS es_sob,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'Sobrecarga del coste de la vivienda') AS ue_sob,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'ES' AND indicador = 'No puede mantener la casa caliente') AS es_frio,
    arg_max(valor_pct, anio) FILTER (WHERE cod_pais = 'EU27_2020' AND indicador = 'No puede mantener la casa caliente') AS ue_frio
FROM mother.parquevivienda_ue
WHERE grupo = 'Total'
```

```sql ue_prop_serie
SELECT anio, pais, valor_pct FROM ${ue_serie} WHERE indicador = 'Propietarios' ORDER BY anio, pais
```

```sql ue_alq_serie
SELECT anio, pais, valor_pct FROM ${ue_serie} WHERE indicador = 'Alquiler a precio de mercado' ORDER BY anio, pais
```

```sql ue_hac_serie
SELECT anio, pais, valor_pct FROM ${ue_serie} WHERE indicador = 'Hacinamiento' ORDER BY anio, pais
```

```sql ue_sob_serie
SELECT anio, pais, valor_pct FROM ${ue_serie} WHERE indicador = 'Sobrecarga del coste de la vivienda' ORDER BY anio, pais
```

```sql ue_frio_serie
SELECT anio, pais, valor_pct FROM ${ue_serie} WHERE indicador = 'No puede mantener la casa caliente' ORDER BY anio, pais
```

```sql ue_pobreza
SELECT indicador, grupo, valor_pct
FROM mother.parquevivienda_ue
WHERE cod_pais = 'ES' AND indicador IN ('Hacinamiento', 'Sobrecarga del coste de la vivienda', 'No puede mantener la casa caliente')
  AND anio = (SELECT max(anio) FROM mother.parquevivienda_ue WHERE cod_pais = 'ES' AND indicador = 'Hacinamiento')
ORDER BY indicador, grupo
```

```sql hv_espana
SELECT anio, fuente_hogares, hogares_netos, viviendas_terminadas, deficit, hogares_netos_por_1000_hab,
       viviendas_terminadas_por_1000_hab, deficit_por_1000_hab
FROM mother.parquevivienda_hogares_viviendas
WHERE nivel = 'pais'
ORDER BY anio
```

```sql hv_largo
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, 'Hogares netos creados' AS serie, hogares_netos_por_1000_hab AS por_1000 FROM ${hv_espana}
UNION ALL
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio, 'Viviendas terminadas (libres y protegidas)' AS serie, viviendas_terminadas_por_1000_hab AS por_1000 FROM ${hv_espana}
ORDER BY anio, serie
```

```sql deficit_es
SELECT periodo, desde, hasta, hogares_netos, viviendas_terminadas, deficit, deficit_por_1000_hab,
       viviendas_por_hogar_nuevo, vacias_2021, vacias_por_hogar_nuevo
FROM mother.parquevivienda_deficit
WHERE nivel = 'pais'
ORDER BY desde, hasta
```

```sql deficit_reciente
SELECT * FROM ${deficit_es} WHERE desde = 2021
```

```sql deficit_ech
SELECT * FROM ${deficit_es} WHERE desde = 2015 AND hasta = 2020
```

```sql deficit_prov
SELECT cod AS cod_prov, nombre AS provincia, ruta, grupo, periodo, hogares_netos, viviendas_terminadas, deficit,
       deficit_por_1000_hab, viviendas_por_hogar_nuevo, vacias_2021, vacias_por_hogar_nuevo, alquiler_m2_mediana
FROM mother.parquevivienda_deficit
WHERE nivel = 'provincia' AND desde = 2021
ORDER BY deficit_por_1000_hab DESC
```

```sql deficit_grupos
SELECT grupo, count(*) AS provincias,
       sum(hogares_netos) AS hogares_netos,
       sum(viviendas_terminadas) AS viviendas_terminadas,
       1000.0 * sum(deficit) / sum(poblacion) AS deficit_por_1000_hab,
       sum(viviendas_terminadas) / sum(hogares_netos) AS viviendas_por_hogar_nuevo,
       sum(vacias_2021) / sum(hogares_netos) AS vacias_por_hogar_nuevo
FROM mother.parquevivienda_deficit
WHERE nivel = 'provincia' AND desde = 2021
GROUP BY grupo
ORDER BY CASE grupo WHEN 'Tensionada' THEN 1 WHEN 'Resto' THEN 2 ELSE 3 END
```

```sql deficit_grupos_hitos
SELECT
    max(vacias_por_hogar_nuevo) FILTER (WHERE grupo = 'Tensionada') AS vac_tens,
    max(vacias_por_hogar_nuevo) FILTER (WHERE grupo = 'Interior') AS vac_int,
    max(deficit_por_1000_hab) FILTER (WHERE grupo = 'Tensionada') AS def_tens,
    max(deficit_por_1000_hab) FILTER (WHERE grupo = 'Interior') AS def_int
FROM ${deficit_grupos}
```

```sql deficit_ccaa
SELECT cod, nombre AS comunidad, ruta, deficit_por_1000_hab, hogares_netos, viviendas_terminadas, deficit,
       viviendas_por_hogar_nuevo, vacias_por_hogar_nuevo
FROM mother.parquevivienda_deficit
WHERE nivel = 'ccaa' AND desde = 2021
ORDER BY deficit_por_1000_hab DESC
```

# 🏘️ Etxebizitza-parkea eta edukitza

Zenbat etxebizitza dauden Espainian, zenbat dauden hutsik edo gutxi erabiltzen diren, zein urtetakoak diren, nor bizi den etxe propioan edo alokairuan eta etxebizitzak etxeak sortzen diren erritmoan eraikitzen diren. Zifrak **1.000 biztanleko**, **etxeko** edo **parkearen %** gisa ematen dira, tamaina desberdineko lurraldeak alderatu ahal izateko.

<Grid cols=4>
    <KpiCard
        title="Etxebizitzak 1.000 biztanleko"
        value={parque_hitos[0]?.por_1000_ult}
        formattedValue="{formatNumber(parque_hitos[0]?.por_1000_ult, 0)}"
        period="{parque_hitos[0]?.anio_ult} · {formatCompact(parque_hitos[0]?.viviendas_ult, 1)} etxebizitza"
        source="Etxebizitza Ministerioa"
        sparklineData={parque.map(d => ({...d, y: d.viviendas_por_1000_hab}))}
    />
    <KpiCard
        title="Etxebizitza hutsak"
        value={vacias_es[0]?.vacias_pct}
        formattedValue="{formatNumber(vacias_es[0]?.vacias_pct, 1)} %"
        period="parkearena 2021ean · {formatCompact(vacias_es[0]?.vacias, 1)} etxebizitza"
        source="INE, 2021eko Zentsua"
    />
    <KpiCard
        title="Jabetzako etxeak"
        value={tenencia_hitos[0]?.prop_ult}
        formattedValue="{formatNumber(tenencia_hitos[0]?.prop_ult, 1)} %"
        period="{tenencia_hitos[0]?.anio_ult} · % {formatNumber(tenencia_hitos[0]?.prop_ini, 1)} {urtean(tenencia_hitos[0]?.anio_ini)}"
        source="INE, BBI"
        sparklineData={tenencia_prop.map(d => ({...d, y: d.hogares_pct}))}
    />
    <KpiCard
        title="Etxebizitza berririk gabeko etxe berriak"
        value={deficit_reciente[0]?.deficit_por_1000_hab}
        formattedValue="{formatNumber(deficit_reciente[0]?.deficit_por_1000_hab, 1)} 1.000 biz.ko"
        period="{deficit_reciente[0]?.periodo} · norberak landua"
        source="INE eta Etxebizitza Ministerioa"
    />
</Grid>

## Zenbat etxebizitza daude?

Etxebizitza Ministerioaren kalkuluz, {urteko(parque_hitos[0]?.anio_ult)} amaieran **{formatNumber(parque_hitos[0]?.viviendas_ult, 0)} etxebizitza** zeuden Espainian: {formatNumber(parque_hitos[0]?.por_1000_ult, 0)} 1.000 biztanleko eta {formatNumber(parque_hitos[0]?.por_hogar_ult, 2)} etxeko. {urtean(parque_hitos[0]?.anio_ini)} {formatNumber(parque_hitos[0]?.por_1000_ini, 0)} ziren 1.000 biztanleko eta {formatNumber(parque_hitos[0]?.por_hogar_ini, 2)} etxeko. Biztanleko gehienezkoa {urtean(parque_hitos[0]?.anio_por_1000_max)} lortu zen ({formatNumber(parque_hitos[0]?.por_1000_max, 0)}); harrezkero biztanleria parkea baino azkarrago hazi da.

<LineChart
    data={parque}
    x=anio
    y=viviendas_por_1000_hab
    xFmt='0'
    yFmt='0'
    yAxisTitle="etxebizitzak 1.000 biztanleko"
    title="Etxebizitzak 1.000 biztanleko Espainian"
/>

Etxebizitza **nagusia** etxe baten ohiko bizilekua da; gainerakoak (**ez-nagusiak**) bigarren etxebizitzak, etxebizitza hutsak eta bestelakoak dira. {urtean(parque_hitos[0]?.anio_ult)} ez-nagusiak parkearen % {formatNumber(parque_hitos[0]?.no_princ_pct_ult, 1)} ziren.

<AreaChart
    data={parque_tipo}
    x=anio
    y=por_1000
    series=tipo
    xFmt='0'
    yFmt='0'
    yAxisTitle="1.000 biztanleko"
    title="Etxebizitza nagusiak eta ez-nagusiak 1.000 biztanleko"
/>

<LineChart
    data={parque}
    x=anio
    y=viviendas_por_hogar
    xFmt='0'
    yFmt='0.00'
    yAxisTitle="etxebizitzak etxeko"
    title="Etxebizitzak etxe bakoitzeko (etxebizitza nagusia)"
/>

### Erkidego eta probintziaka

Etxebizitzak 1.000 biztanleko {urtean(parque_ccaa[0]?.anio)}, probintziaka.

<MapaEspana
    data={parque_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="viviendas_por_1000_hab"
    valueFmt='0'
    link="ruta"
    colorPalette={['#eff6ff', '#3b82f6', '#1e3a8a']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Etxebizitza Ministerioa"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'viviendas_por_1000_hab', title: 'Etxebizitzak 1.000 biz.ko', fmt: '0'},
        {id: 'viviendas_por_hogar', title: 'Etxebizitzak etxeko', fmt: '0.00'},
        {id: 'no_principales_pct', title: '% ez-nagusiak', fmt: '0.0'},
        {id: 'viviendas', title: 'Etxebizitzak', fmt: '#,##0'}
    ]}
/>

<LineChart
    data={parque_ccaa_serie}
    x=anio
    y=viviendas_por_1000_hab
    series=comunidad
    xFmt='0'
    yFmt='0'
    yAxisTitle="1.000 biztanleko"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Etxebizitzak 1.000 biztanleko erkidego jendetsuenetan"
/>

<DataTable data={parque_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=viviendas_por_1000_hab title="Etxebizitzak 1.000 biz.ko" fmt='0' />
    <Column id=viviendas_por_hogar title="Etxebizitzak etxeko" fmt='0.00' />
    <Column id=no_principales_pct title="% ez-nagusiak" fmt='0.0' />
    <Column id=viviendas title="Etxebizitzak" fmt='#,##0' />
</DataTable>

<DataTable data={parque_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Probintzia" />
    <Column id=viviendas_por_1000_hab title="Etxebizitzak 1.000 biz.ko" fmt='0' />
    <Column id=viviendas_por_hogar title="Etxebizitzak etxeko" fmt='0.00' />
    <Column id=no_principales_pct title="% ez-nagusiak" fmt='0.0' />
    <Column id=viviendas title="Etxebizitzak" fmt='#,##0' />
</DataTable>

## Zenbat daude hutsik?

2021eko Zentsuak lehen aldiz sailkatu zituen etxebizitzak aurreko urteko **elektrizitate-kontsumoaren** arabera. INEren ustez, **hutsik** dago argi-kontraturik ez duena edo udalerriko batez besteko etxebizitza batek hilabete batez okupatuta kontsumituko lukeena baino gutxiago kontsumitzen duena, eta **noizbehinkako erabilerakoa** da urtean 251 eta 750 kWh artean kontsumitzen duena (aste batzuetako erabilera). Irizpide horrekin, etxebizitzen % {formatNumber(vacias_es[0]?.vacias_pct, 1)} hutsik zegoen ({formatNumber(vacias_es[0]?.vacias, 0)}), beste % {formatNumber(vacias_es[0]?.bajo_consumo_pct, 1)} batek oso kontsumo txikia zuen eta % {formatNumber(vacias_es[0]?.esporadicas_pct, 1)} noizean behin erabiltzen zen. {formatNumber(vacias_es[0]?.vacias_por_1000_hab, 0)} etxebizitza huts dira 1.000 biztanleko.

<BarChart
    data={vacias_tipo}
    x=tipo
    y=pct
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="etxebizitzen %"
    title="Etxebizitzak elektrizitate-kontsumoaren arabera, parkearen % (2021eko Zentsua)"
/>

Etxebizitza hutsen proportzioa % {formatNumber(vacias_extremos[0]?.pct_min, 1)} ({vacias_extremos[0]?.prov_min}) eta % {formatNumber(vacias_extremos[0]?.pct_max, 1)} ({vacias_extremos[0]?.prov_max}) artean dago.

<MapaEspana
    data={vacias_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="vacias_pct"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fff7ed', '#f97316', '#7c2d12']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE, 2021eko Zentsua"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'vacias_pct', title: '% hutsik (2021)', fmt: '0.0'},
        {id: 'esporadicas_pct', title: '% noizbehinkako erabilera', fmt: '0.0'},
        {id: 'vacias_por_1000_hab', title: 'Hutsak 1.000 biz.ko', fmt: '0'},
        {id: 'vacias', title: 'Etxebizitza hutsak', fmt: '#,##0'}
    ]}
/>

Zenbat eta txikiagoa izan udalerria, orduan eta handiagoa da etxebizitza hutsen eta noizbehinkakoen zatia:

<BarChart
    data={vacias_tramo_largo}
    x=tramo
    y=pct
    series=tipo
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="etxebizitzen %"
    title="Etxebizitza hutsak eta noizbehinkakoak udalerriaren tamainaren arabera (%, 2021)"
/>

2011ko Zentsuak ere zenbatu zituen etxebizitza hutsak, baina eraikinak ibili eta galdetuz, ez argi-kontsumoaren bidez: bi zifrak ezin dira kendu duela hamar urte baino huts gehiago edo gutxiago dagoen jakiteko. Espainian % {formatNumber(vacias_es[0]?.vacias_2011_pct, 1)} ateratzen zen.

<DataTable data={vacias_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=vacias_pct title="% hutsik 2021" fmt='0.0' />
    <Column id=esporadicas_pct title="% noizbehinkakoak 2021" fmt='0.0' />
    <Column id=vacias_2011_pct title="% hutsik 2011 (beste metodo bat)" fmt='0.0' />
    <Column id=vacias title="Hutsak 2021" fmt='#,##0' />
</DataTable>

### 10.000 biztanletik gorako udalerriak

10.000 biztanletik gorako {vacias_mun_hitos[0]?.municipios} udalerrietatik, proportzioz etxebizitza huts gehien dituena {vacias_mun_hitos[0]?.mun_max} da (% {formatNumber(vacias_mun_hitos[0]?.pct_max, 1)}) eta gutxien dituena {vacias_mun_hitos[0]?.mun_min} (% {formatNumber(vacias_mun_hitos[0]?.pct_min, 1)}). INEk bereiz zenbatzen dituen etxebizitza turistikoak [Turismoa](/eu/economia/turismo) atalean daude.

<DataTable data={vacias_mun} rows=15 search=true>
    <Column id=municipio title="Udalerria" />
    <Column id=provincia title="Probintzia" />
    <Column id=poblacion title="Biztanleak (2021)" fmt='#,##0' />
    <Column id=vacias_pct title="% hutsik" fmt='0.0' />
    <Column id=esporadicas_pct title="% noizbehinkakoak" fmt='0.0' />
    <Column id=vacias_por_1000_hab title="Hutsak 1.000 biz.ko" fmt='0' />
    <Column id=vacias title="Hutsak" fmt='#,##0' />
    <Column id=mediana_consumo_kwh title="Kontsumo mediana (kWh/urte)" fmt='#,##0' />
</DataTable>

## Zein urtetakoak dira etxebizitzak?

Etxebizitzen % {formatNumber(antig_hitos[0]?.pct_antes_1981, 1)} 1981 aurretik eraikitako eraikinetan dago (eraikinen isolamendu termikoari buruzko lehen araua, NBE-CT-79, 1979koa da). % {formatNumber(antig_hitos[0]?.pct_2001_2010, 1)} 2001etik 2010era bitarteko hamarkadan eraiki zen eta % {formatNumber(antig_hitos[0]?.pct_2011_2020, 1)} 2011 eta 2020 artean.

<BarChart
    data={antig}
    x=periodo
    y=viviendas_pct
    sort=false
    yFmt='0.0'
    yAxisTitle="etxebizitzen %"
    title="Etxebizitzak eraikinaren eraikuntza-urtearen arabera (parkearen %, 2021eko Zentsua)"
/>

<DataTable data={antig_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Probintzia" />
    <Column id=pct_antes_1981 title="% 1981 aurretik" fmt='0.0' />
    <Column id=pct_1981_2000 title="% 1981-2000" fmt='0.0' />
    <Column id=pct_2001_2020 title="% 2001-2020" fmt='0.0' />
    <Column id=pct_no_consta title="% ez da jasotzen" fmt='0.0' />
</DataTable>

## Nor bizi da etxe propioan eta nor alokairuan?

Bizi Baldintzen Inkestaren arabera, {urtean(tenencia_hitos[0]?.anio_ult)} etxeen % {formatNumber(tenencia_hitos[0]?.prop_ult, 1)} bere jabetzako etxebizitza batean bizi zen (% {formatNumber(tenencia_hitos[0]?.sinhip_ult, 1)} hipotekarik gabe eta % {formatNumber(tenencia_hitos[0]?.hip_ult, 1)} hipotekarekin), {urteko(tenencia_hitos[0]?.anio_ini)} % {formatNumber(tenencia_hitos[0]?.prop_ini, 1)}aren aldean. Merkatuko prezioko alokairua etxeen % {formatNumber(tenencia_hitos[0]?.alq_ini, 1)}etik % {formatNumber(tenencia_hitos[0]?.alq_ult, 1)}era igaro zen.

<AreaChart
    data={tenencia}
    x=anio
    y=hogares_pct
    series=regimen
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="etxeen %"
    title="Etxeak etxebizitzaren edukitza-erregimenaren arabera (%)"
/>

Jabetza adinaren araberakoa da neurri handi batean. {urtean(tenencia_jovenes_hitos[0]?.anio_ult)} erreferentziako pertsona 16 eta 29 urte bitartekoa zuten etxeen % {formatNumber(tenencia_jovenes_hitos[0]?.jov_ult, 1)} bizi zen etxe propioan (% {formatNumber(tenencia_jovenes_hitos[0]?.jov_ini, 1)} {urtean(tenencia_jovenes_hitos[0]?.anio_ini)}), eta 65 urtekoak edo gehiagokoak zituztenen % {formatNumber(tenencia_jovenes_hitos[0]?.may_ult, 1)}.

<BarChart
    data={tenencia_edad}
    x=grupo
    y=hogares_pct
    series=regimen
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="etxeen %"
    title="Edukitza-erregimena erreferentziako pertsonaren adinaren arabera (etxeen %, azken urtea)"
/>

<LineChart
    data={tenencia_jovenes}
    x=anio
    y=hogares_pct
    series=grupo
    xFmt='0'
    yFmt='0'
    yAxisTitle="jabetzako etxeen %"
    title="Jabetzako etxeak erreferentziako pertsonaren adinaren arabera (%)"
/>

<BarChart
    data={tenencia_nac}
    x=grupo
    y=hogares_pct
    series=regimen
    type=stacked
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="etxeen %"
    title="Edukitza-erregimena erreferentziako pertsonaren nazionalitatearen arabera (etxeen %, azken urtea)"
/>

### Erkidego eta probintziaka

Merkatuko prezioko alokairuaren pisua asko aldatzen da erkidegoen artean (Bizi Baldintzen Inkesta, azken urtea; erkidego txikietan lagina txikia da).

<MapaEspana
    data={tenencia_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="alquiler_mercado"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#f5f3ff', '#8b5cf6', '#4c1d95']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE, BBI"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'alquiler_mercado', title: '% merkatuko prezioko alokairua', fmt: '0.0'},
        {id: 'alquiler_reducido', title: '% merkatuaren azpiko alokairua', fmt: '0.0'},
        {id: 'propiedad', title: '% jabetzan', fmt: '0.0'}
    ]}
/>

<DataTable data={tenencia_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=propiedad title="% jabetza" fmt='0.0' />
    <Column id=alquiler_mercado title="% merkatuko alokairua" fmt='0.0' />
    <Column id=alquiler_reducido title="% alokairu murriztua" fmt='0.0' />
    <Column id=cesion title="% lagapena" fmt='0.0' />
</DataTable>

2021eko Zentsuak probintziara eta udalerriaren tamainara jaisteko aukera ematen du: alokairua askoz ohikoagoa da hiri handietan.

<BarChart
    data={tenencia_censo_tramo}
    x=tramo
    y=pct
    series=regimen
    type=stacked
    sort=false
    yFmt='0.0'
    yAxisTitle="etxebizitza nagusien %"
    title="Edukitza-erregimena udalerriaren tamainaren arabera (etxebizitza nagusien %, 2021eko Zentsua)"
/>

<DataTable data={tenencia_censo_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Probintzia" />
    <Column id=alquiler_pct title="% alokairuan (2021)" fmt='0.0' />
    <Column id=propiedad_pct title="% jabetzan (2021)" fmt='0.0' />
</DataTable>

## Espainia Europaren aurrean

EBko inkesta harmonizatuarekin (pertsonak zenbatzen ditu, ez etxeak), {urtean(ue_hitos[0]?.anio_ult)} Espainiako biztanleriaren % {formatNumber(ue_hitos[0]?.es_prop, 1)} jabetzako etxe batean bizi zen, EBko batez besteko % {formatNumber(ue_hitos[0]?.ue_prop, 1)}aren eta Alemaniako % {formatNumber(ue_hitos[0]?.de_prop, 1)}aren aldean. Merkatuko prezioko alokairuan % {formatNumber(ue_hitos[0]?.es_alq, 1)} bizi zen (EB: % {formatNumber(ue_hitos[0]?.ue_alq, 1)}).

<BarChart
    data={ue_prop}
    x=pais
    y=valor
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="biztanleriaren %"
    seriesColors={{'España': '#dc2626', 'UE-27': '#64748b', 'Otros países': '#93c5fd'}}
    title="Jabetzako etxebizitzan bizi den biztanleria, EBko herrialdeak (%, azken urtea)"
/>

<LineChart
    data={ue_prop_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="biztanleriaren %"
    title="Jabetzako etxebizitzan bizi den biztanleria: Espainia eta erreferentziako herrialdeak (%)"
/>

<LineChart
    data={ue_alq_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="biztanleriaren %"
    title="Merkatuko prezioko alokairuan bizi den biztanleria: Espainia eta erreferentziako herrialdeak (%)"
/>

## Pilaketa, kostua eta hotza

Etxebizitzaren baldintzei buruzko hiru adierazle europar, biztanleriaren %tan:

- **Pilaketa**: etxebizitzak ez ditu etxearen tamainarako gutxieneko gelak. Espainia % {formatNumber(ue_hitos[0]?.es_hac, 1)}, EB % {formatNumber(ue_hitos[0]?.ue_hac, 1)}.
- **Kostuaren gainkarga**: etxeak bere errenta erabilgarriaren % 40 baino gehiago bideratzen du etxebizitzara. Espainia % {formatNumber(ue_hitos[0]?.es_sob, 1)}, EB % {formatNumber(ue_hitos[0]?.ue_sob, 1)}.
- **Ezin du etxea bero mantendu** neguan. Espainia % {formatNumber(ue_hitos[0]?.es_frio, 1)}, EB % {formatNumber(ue_hitos[0]?.ue_frio, 1)}.

<LineChart
    data={ue_sob_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="biztanleriaren %"
    title="Etxebizitzaren kostuaren gainkarga (errentaren % 40 baino gehiago), biztanleriaren %"
/>

<LineChart
    data={ue_hac_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="biztanleriaren %"
    title="Pilaketa, biztanleriaren %"
/>

<LineChart
    data={ue_frio_serie}
    x=anio
    y=valor_pct
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="biztanleriaren %"
    title="Ezin du etxebizitza tenperatura egokian mantendu, biztanleriaren %"
/>

Hiru arazoak errenta txikiko pertsonengan biltzen dira (medianaren % 60tik behera):

<BarChart
    data={ue_pobreza}
    x=indicador
    y=valor_pct
    series=grupo
    type=grouped
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="biztanleriaren %"
    title="Espainia: etxebizitzaren baldintzak, biztanleria osoa eta pobrezia-ataritik behera dagoena (%, azken urtea)"
/>

## Etxeak sortzen diren adina etxebizitza eraikitzen al dira?

Norberak landua, INEren (etxeak) eta Etxebizitza Ministerioaren (amaitutako etxebizitzak) datuetatik abiatuta. Urtero **etxe-kopuruaren igoera garbia** **amaitzen diren etxebizitzekin** (libreak eta babestuak) alderatzen da. Etxebizitza berriak baino etxe gehiago sortzen badira, aldea lehendik zegoen parketik atera behar da (nagusi bihurtzen diren etxebizitza hutsak edo bigarren etxebizitzak) edo etxebizitza pertsona gehiagok partekatzetik.

{urtetik(deficit_reciente[0]?.desde)} {urtera(deficit_reciente[0]?.hasta)}, termino garbietan **{formatNumber(deficit_reciente[0]?.hogares_netos, 0)} etxe** sortu ziren eta **{formatNumber(deficit_reciente[0]?.viviendas_terminadas, 0)} etxebizitza** amaitu ziren: {formatNumber(deficit_reciente[0]?.viviendas_por_hogar_nuevo, 2)} etxebizitza berri etxe berri bakoitzeko. Aldea 1.000 biztanleko {formatNumber(deficit_reciente[0]?.deficit_por_1000_hab, 1)} etxebizitzaren baliokidea da. 2015 eta 2020 artean (etxeen beste iturri batekin) {formatNumber(deficit_ech[0]?.deficit_por_1000_hab, 1)} izan zen 1.000 biztanleko.

<BarChart
    data={hv_largo}
    x=anio
    y=por_1000
    series=serie
    type=grouped
    sort=false
    yFmt='0.0'
    yAxisTitle="1.000 biztanleko"
    title="Urtero sortutako etxe garbiak eta amaitutako etxebizitzak, 1.000 biztanleko"
/>

2020ra arte etxeak Etxeen Etengabeko Inkestatik ateratzen dira eta 2021etik aurrera INEren Biztanleriaren Etengabeko Estatistikatik; bien artean metodo-aldaketa bat dago, eta, beraz, 2020tik 2021erako jauzia neurri batean iturriari zor zaio, ez soilik biztanleriaren etorrerari.

### Probintziaka

Sortutako etxeen eta amaitutako etxebizitzen arteko alde metatua {deficit_reciente[0]?.periodo} aldian, 1.000 biztanleko. Gorriz, etxebizitza berriak baino etxe gehiago sortu ziren probintziak; urdinez, etxe berriak baino etxebizitza gehiago amaitu zirenak (edo etxe-kopurua jaitsi zenekoak).

<MapaEspana
    data={deficit_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="deficit_por_1000_hab"
    valueFmt='0.0'
    link="ruta"
    min={-40}
    max={40}
    colorPalette={['#2563eb', '#f8fafc', '#dc2626']}
    height={460}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE eta Etxebizitza Ministerioa (norberak landua)"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'deficit_por_1000_hab', title: 'Etxebizitza berririk gabeko etxeak 1.000 biz.ko', fmt: '0.0'},
        {id: 'hogares_netos', title: 'Sortutako etxe garbiak', fmt: '#,##0'},
        {id: 'viviendas_terminadas', title: 'Amaitutako etxebizitzak', fmt: '#,##0'},
        {id: 'vacias_por_hogar_nuevo', title: 'Hutsak (2021) etxe berriko', fmt: '0.0'},
        {id: 'grupo', title: 'Taldea'}
    ]}
/>

### Etxebizitza hutsak etxe berri bakoitzeko

2021etik sortu den etxe bakoitzeko, zenbat etxebizitza huts zeuden Zentsuan? Alokairu garestiena duten hamar probintzietan (**tentsionatuak**) {formatNumber(deficit_grupos_hitos[0]?.vac_tens, 1)} huts zeuden etxe berri bakoitzeko; itsasertzik gabeko **barnealdeko** probintzietan, {formatNumber(deficit_grupos_hitos[0]?.vac_int, 1)}. Etxebizitza hutsak ugari dira etxe gutxi sortzen diren lekuetan eta urri etxe asko sortzen diren lekuetan.

<DataTable data={deficit_grupos}>
    <Column id=grupo title="Probintzia-taldea" />
    <Column id=provincias title="Probintziak" fmt='0' />
    <Column id=hogares_netos title="Sortutako etxe garbiak" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Amaitutako etxebizitzak" fmt='#,##0' />
    <Column id=deficit_por_1000_hab title="Aldea 1.000 biz.ko" fmt='0.0' />
    <Column id=viviendas_por_hogar_nuevo title="Etxebizitza berriak etxe berriko" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Hutsak (2021) etxe berriko" fmt='0.0' />
</DataTable>

<DataTable data={deficit_prov} rows=10 search=true link=ruta>
    <Column id=provincia title="Probintzia" />
    <Column id=grupo title="Taldea" />
    <Column id=deficit_por_1000_hab title="Aldea 1.000 biz.ko" fmt='0.0' />
    <Column id=hogares_netos title="Etxe garbiak" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Amaitutako etxebizitzak" fmt='#,##0' />
    <Column id=viviendas_por_hogar_nuevo title="Etxebizitza berriak etxe berriko" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Hutsak (2021) etxe berriko" fmt='0.0' />
    <Column id=alquiler_m2_mediana title="Alokairua €/m² (SERPAVI)" fmt='0.0' />
</DataTable>

<DataTable data={deficit_ccaa} rows=19 link=ruta>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=deficit_por_1000_hab title="Aldea 1.000 biz.ko" fmt='0.0' />
    <Column id=hogares_netos title="Etxe garbiak" fmt='#,##0' />
    <Column id=viviendas_terminadas title="Amaitutako etxebizitzak" fmt='#,##0' />
    <Column id=viviendas_por_hogar_nuevo title="Etxebizitza berriak etxe berriko" fmt='0.00' />
    <Column id=vacias_por_hogar_nuevo title="Hutsak (2021) etxe berriko" fmt='0.0' />
</DataTable>

**Probintzia-taldeak**: tentsionatuak (Tensionada) dira Alokairuaren Prezioaren Erreferentziako Estatu Sistemaren azken urtean metro koadroko alokairu mediana handiena duten hamarrak (etxebizitza kolektiboa; Ceuta eta Melilla kontuan hartu gabe); barnealdekoak (Interior), itsasertzik gabeko probintziak, Madril izan ezik; gainerakoak (Resto), beste guztiak. Adierazleak ez ditu kentzen eraisten diren etxebizitzak, erabilera aldatzen dutenak ezta birgaitzen direnak ere, eta Zentsuko etxebizitza huts guztiak ez daude eskuragarri (asko hondatuta daude edo eskaririk gabeko herrixketan). Metodo osoa biltegian (docs/elaboracion-propia/parquevivienda.md).

Etxebizitzari buruz gehiago: [obra berria](/eu/vivienda/construccion), [prezioak](/eu/vivienda/precios), [alokairua](/eu/vivienda/alquiler), [etxebizitza publikoa](/eu/vivienda/vivienda-publica) eta [etxebizitza turistikoak](/eu/economia/turismo).

---

**Iturriak:**

- [Etxebizitza eta Hiri Agenda Ministerioa, buletin estatistikoa: etxebizitza-parkearen estimazioa](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=33000000) (guztira, nagusiak eta ez-nagusiak erkidego eta probintziaka, 2001etik; t urtea abenduaren 31ko parkea da; azken urtea behin-behinekoa da; Ceuta eta Melilla batera datoz eta ez dute errenkada propiorik), [amaitutako etxebizitza libreak](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=32000000) eta [babes ofizialeko etxebizitzen behin betiko kalifikazioak](https://apps.fomento.gob.es/BoletinOnline2/?nivel=2&orden=31000000). Berrerabilpen librea iturria aipatuz.
- [INE, 2021eko Biztanleriaren eta Etxebizitzen Zentsua](https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736176992&menu=resultados&idp=1254735572981): [etxebizitzak elektrizitate-kontsumoaren arabera](https://www.ine.es/jaxi/Tabla.htm?tpx=59531) (Espainia, erkidegoak, probintziak eta argitaratutako udalerriak; txikiak INEk «probintziako gainerakoak» multzoan biltzen ditu), [eraikuntza-urtea](https://www.ine.es/jaxi/Tabla.htm?tpx=59521) eta [edukitza-erregimena](https://www.ine.es/jaxi/Tabla.htm?tpx=59523); [2011ko Zentsua, etxebizitzak motaren arabera](https://www.ine.es/jaxiT3/Tabla.htm?t=3457).
- [INE, Bizi Baldintzen Inkesta](https://www.ine.es/jaxiT3/Tabla.htm?t=9994): etxeak edukitza-erregimenaren arabera, adinaren ([9994](https://www.ine.es/jaxiT3/Tabla.htm?t=9994)), nazionalitatearen ([9995](https://www.ine.es/jaxiT3/Tabla.htm?t=9995)) eta erkidegoaren ([76845](https://www.ine.es/jaxiT3/Tabla.htm?t=76845)) arabera.
- INE, etxeak: [Etxeen Etengabeko Inkesta](https://www.ine.es/dynt3/inebase/index.htm?type=pcaxis&path=/t20/p274/serie/def/p03&file=pcaxis) (2014-2020, probintziaka) eta [Biztanleriaren Etengabeko Estatistika](https://www.ine.es/jaxiT3/Tabla.htm?t=60133) (2021etik). INEren lizentzia: berrerabilpen librea iturria aipatuz.
- Eurostat, EU-SILC: [ilc_lvho02](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho02/default/table) (edukitza), [ilc_lvho05a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho05a/default/table) (pilaketa), [ilc_lvho07a](https://ec.europa.eu/eurostat/databrowser/view/ilc_lvho07a/default/table) (kostuaren gainkarga) eta [ilc_mdes01](https://ec.europa.eu/eurostat/databrowser/view/ilc_mdes01/default/table) (etxebizitzaren tenperatura). CC BY 4.0 lizentzia.
- Metro koadroko alokairua, probintzia tentsionatuak zehazteko: [Etxebizitza Ministerioa, SERPAVI](https://www.mivau.gob.es/vivienda/alquila-bien-es-tu-derecho/serpavi).
