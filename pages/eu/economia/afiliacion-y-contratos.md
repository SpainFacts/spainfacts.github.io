---
title: Afiliazioa, kontratuak eta gutxieneko soldata
description: "Gizarte Segurantzako afiliatuak hilez hil sektore, lurralde, sexu, adin eta nazionalitatearen arabera; kontratu mugagabeak eta aldi baterakoak lan-erreformaren aurretik eta ondoren; behin-behinekotasun publikoa eta pribatua EBrekin alderatuta; gutxieneko soldata euro konstantetan 1980az geroztik, Kaitz indizea eta ABEEE (ERTE)."
i18n_origen: 9adb8baebf57
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql mensual
SELECT
    fecha,
    strftime(fecha, '%m/%Y') AS mes_txt,
    afiliados,
    afiliados_desest,
    variacion_interanual,
    variacion_interanual_pct,
    afiliados_por_100_16_64
FROM mother.afiliacion_mensual
WHERE sector = 'Total'
ORDER BY fecha
```

```sql mensual_largo
SELECT fecha, 'Afiliados medios' AS serie, afiliados / 1000000 AS millones
FROM mother.afiliacion_mensual WHERE sector = 'Total'
UNION ALL
SELECT fecha, 'Desestacionalizados' AS serie, afiliados_desest / 1000000 AS millones
FROM mother.afiliacion_mensual WHERE sector = 'Total' AND afiliados_desest IS NOT NULL
ORDER BY fecha, serie
```

```sql mensual_hitos
SELECT
    (SELECT strftime(fecha, '%m/%Y') FROM mother.afiliacion_mensual WHERE sector = 'Total' AND fecha < DATE '2014-01-01' ORDER BY afiliados DESC LIMIT 1) AS mes_max_precrisis,
    (SELECT afiliados FROM mother.afiliacion_mensual WHERE sector = 'Total' AND fecha < DATE '2014-01-01' ORDER BY afiliados DESC LIMIT 1) AS max_precrisis,
    (SELECT strftime(fecha, '%m/%Y') FROM mother.afiliacion_mensual WHERE sector = 'Total' AND fecha >= DATE '2008-01-01' AND fecha < DATE '2016-01-01' ORDER BY afiliados ASC LIMIT 1) AS mes_min_crisis,
    (SELECT afiliados FROM mother.afiliacion_mensual WHERE sector = 'Total' AND fecha >= DATE '2008-01-01' AND fecha < DATE '2016-01-01' ORDER BY afiliados ASC LIMIT 1) AS min_crisis
```

```sql sectores_desest
SELECT fecha, sector, afiliados_desest / 1000000 AS millones, variacion_interanual_pct
FROM mother.afiliacion_mensual
WHERE sector <> 'Total' AND afiliados_desest IS NOT NULL
ORDER BY fecha, sector
```

```sql cambio_seccion
SELECT
    nombre,
    sector,
    cambio,
    cambio_pct,
    contribucion_pct,
    afiliados_fin,
    CAST(CAST(anio_inicio AS INTEGER) AS VARCHAR) AS anio_inicio,
    CAST(CAST(anio_fin AS INTEGER) AS VARCHAR) AS anio_fin
FROM mother.afiliacion_sector_cambio
WHERE nivel = 'seccion'
ORDER BY cambio DESC
```

```sql cambio_division
SELECT
    nombre,
    sector,
    afiliados_inicio,
    afiliados_fin,
    cambio,
    cambio_pct / 100 AS cambio_pct,
    mujeres_pct_fin / 100 AS mujeres_pct_fin
FROM mother.afiliacion_sector_cambio
WHERE nivel = 'division' AND afiliados_inicio >= 10000
ORDER BY cambio DESC
```

```sql cambio_resumen
SELECT
    max(anio_inicio) AS anio_inicio,
    max(anio_fin) AS anio_fin,
    sum(cambio) AS cambio_total,
    max(nombre) FILTER (WHERE rk = 1) AS div1,
    max(cambio) FILTER (WHERE rk = 1) AS div1_cambio,
    max(nombre) FILTER (WHERE rk = 2) AS div2,
    max(cambio) FILTER (WHERE rk = 2) AS div2_cambio
FROM (
    SELECT *, row_number() OVER (ORDER BY cambio DESC) AS rk
    FROM mother.afiliacion_sector_cambio
    WHERE nivel = 'division'
)
```

```sql terr_ccaa
SELECT
    a.cod,
    a.nombre AS comunidad,
    t.ruta,
    a.afiliados,
    a.afiliados_por_100_16_64,
    a.variacion_interanual_pct / 100 AS variacion_interanual,
    a.autonomos_pct / 100 AS autonomos,
    a.extranjeros_pct / 100 AS extranjeros,
    strftime(a.fecha, '%m/%Y') AS mes_txt
FROM mother.afiliacion_territorio a
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = a.cod
WHERE a.nivel = 'ccaa' AND a.fecha = (SELECT max(fecha) FROM mother.afiliacion_territorio)
ORDER BY a.afiliados_por_100_16_64 DESC
```

```sql terr_prov
SELECT
    a.cod,
    a.nombre AS provincia,
    t.ruta,
    a.afiliados,
    a.afiliados_por_100_16_64,
    a.variacion_interanual_pct / 100 AS variacion_interanual,
    a.extranjeros_pct / 100 AS extranjeros
FROM mother.afiliacion_territorio a
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = a.cod
WHERE a.nivel = 'provincia' AND a.fecha = (SELECT max(fecha) FROM mother.afiliacion_territorio)
ORDER BY a.afiliados_por_100_16_64 DESC
```

```sql terr_resumen
SELECT
    (SELECT comunidad FROM ${terr_ccaa} ORDER BY afiliados_por_100_16_64 DESC LIMIT 1) AS max_nombre,
    (SELECT afiliados_por_100_16_64 FROM ${terr_ccaa} ORDER BY afiliados_por_100_16_64 DESC LIMIT 1) AS max_valor,
    (SELECT comunidad FROM ${terr_ccaa} ORDER BY afiliados_por_100_16_64 ASC LIMIT 1) AS min_nombre,
    (SELECT afiliados_por_100_16_64 FROM ${terr_ccaa} ORDER BY afiliados_por_100_16_64 ASC LIMIT 1) AS min_valor,
    (SELECT max(mes_txt) FROM ${terr_ccaa}) AS mes_txt,
    (SELECT afiliados_por_100_16_64 FROM mother.afiliacion_territorio WHERE nivel = 'pais' ORDER BY fecha DESC LIMIT 1) AS espana
```

```sql perfil_edad
SELECT tramo_edad, sexo, afiliados, strftime(fecha, '%m/%Y') AS mes_txt
FROM mother.afiliacion_perfil
WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_perfil)
  AND sexo <> 'Total' AND tramo_edad <> 'Total'
ORDER BY tramo_edad, sexo
```

```sql perfil_resumen
SELECT
    strftime(max(fecha), '%m/%Y') AS mes_txt,
    max(afiliados_pct) FILTER (WHERE sexo = 'Mujeres' AND tramo_edad = 'Total') AS mujeres_pct,
    sum(afiliados) FILTER (WHERE sexo = 'Total' AND tramo_edad IN ('55-59', '60-64', '65 y más'))
        / max(afiliados) FILTER (WHERE sexo = 'Total' AND tramo_edad = 'Total') * 100 AS mayores55_pct,
    sum(afiliados) FILTER (WHERE sexo = 'Total' AND tramo_edad IN ('16-19', '20-24', '25-29'))
        / max(afiliados) FILTER (WHERE sexo = 'Total' AND tramo_edad = 'Total') * 100 AS menores30_pct
FROM mother.afiliacion_perfil
WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_perfil)
```

```sql extranjeros_serie
SELECT fecha, extranjeros_pct, extranjeros / 1000000 AS extranjeros_millones
FROM mother.afiliacion_territorio
WHERE nivel = 'pais'
ORDER BY fecha
```

```sql extranjeros_paises
SELECT
    pais,
    afiliados,
    pct_extranjeros / 100 AS pct_extranjeros,
    variacion_interanual_pct / 100 AS variacion_interanual,
    mujeres_pct / 100 AS mujeres,
    strftime(fecha, '%m/%Y') AS mes_txt
FROM mother.afiliacion_extranjeros
WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_extranjeros) AND cod_pais <> 'ES'
ORDER BY afiliados DESC
```

```sql contratos_anual
SELECT
    CASE WHEN count(DISTINCT mes) < 12
        THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)'
        ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt,
    anio,
    sum(contratos) AS contratos,
    100.0 * sum(indefinidos) / sum(contratos) AS indefinidos_pct,
    sum(contratos) / 1000000 AS contratos_millones
FROM mother.afiliacion_contratos_registrados
WHERE nivel = 'pais'
GROUP BY anio
ORDER BY anio
```

```sql contratos_resumen
SELECT
    max(indefinidos_pct) FILTER (WHERE anio = 2021) AS pct_2021,
    max(indefinidos_pct) FILTER (WHERE anio = 2022) AS pct_2022,
    max(indefinidos_pct) FILTER (WHERE anio = (SELECT max(anio) FROM ${contratos_anual})) AS pct_ultimo,
    max(anio_txt) FILTER (WHERE anio = (SELECT max(anio) FROM ${contratos_anual})) AS anio_ultimo
FROM ${contratos_anual}
```

```sql stock_tipo
SELECT fecha, 'Temporales' AS tipo, temporales_pct AS pct FROM mother.afiliacion_contratos WHERE nivel = 'pais'
UNION ALL
SELECT fecha, 'Fijos discontinuos' AS tipo, fijos_discontinuos_pct AS pct FROM mother.afiliacion_contratos WHERE nivel = 'pais'
UNION ALL
SELECT fecha, 'Tiempo parcial (indefinidos y temporales)' AS tipo, parcial_pct AS pct FROM mother.afiliacion_contratos WHERE nivel = 'pais'
ORDER BY fecha, tipo
```

```sql stock_resumen
SELECT
    strftime(min(fecha), '%m/%Y') AS mes_ini,
    strftime(max(fecha), '%m/%Y') AS mes_fin,
    arg_min(temporales_pct, fecha) AS temp_ini,
    arg_max(temporales_pct, fecha) AS temp_fin,
    arg_min(fijos_discontinuos_pct, fecha) AS fd_ini,
    arg_max(fijos_discontinuos_pct, fecha) AS fd_fin,
    arg_max(parcial_pct, fecha) AS parcial_fin
FROM mother.afiliacion_contratos
WHERE nivel = 'pais'
```

```sql contratos_edad
SELECT tramo_edad, temporales_pct, fijos_discontinuos_pct, parcial_pct
FROM mother.afiliacion_contratos_edad
WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_contratos_edad)
  AND sexo = 'Total' AND tramo_edad <> 'Total'
ORDER BY tramo_edad
```

```sql temporalidad
SELECT fecha, sector, tasa_temporalidad_pct
FROM mother.afiliacion_temporalidad
WHERE sexo = 'Ambos sexos'
ORDER BY fecha, sector
```

```sql temporalidad_resumen
SELECT
    max(anio) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad)) AS anio,
    max(trimestre) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad)) AS trimestre,
    max(tasa_temporalidad_pct) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad) AND sector = 'Público') AS publico,
    max(tasa_temporalidad_pct) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad) AND sector = 'Privado') AS privado,
    max(tasa_temporalidad_pct) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad) AND sector = 'Total') AS total,
    max(fijos_discontinuos_pct) FILTER (WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_temporalidad) AND sector = 'Total') AS fijos_discontinuos
FROM mother.afiliacion_temporalidad
WHERE sexo = 'Ambos sexos'
```

```sql temporalidad_ue
SELECT
    pais,
    temporales_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio
FROM mother.afiliacion_temporalidad_ue
WHERE nacionalidad = 'Total'
  AND anio = (SELECT max(anio) FROM mother.afiliacion_temporalidad_ue WHERE cod_pais = 'ES')
  AND temporales_pct IS NOT NULL
ORDER BY temporales_pct DESC
```

```sql temporalidad_ue_serie
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS anio, pais, temporales_pct
FROM mother.afiliacion_temporalidad_ue
WHERE nacionalidad = 'Total' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

```sql temporalidad_ue_resumen
SELECT
    max(anio) AS anio,
    max(temporales_pct) FILTER (WHERE cod_pais = 'ES' AND nacionalidad = 'Total') AS es,
    max(temporales_pct) FILTER (WHERE cod_pais = 'EU27_2020' AND nacionalidad = 'Total') AS ue,
    max(temporales_pct) FILTER (WHERE cod_pais = 'ES' AND nacionalidad = 'Extranjeros') AS es_ext,
    max(temporales_pct) FILTER (WHERE cod_pais = 'ES' AND nacionalidad = 'Nacionales') AS es_nac
FROM mother.afiliacion_temporalidad_ue
WHERE anio = (SELECT max(anio) FROM mother.afiliacion_temporalidad_ue WHERE cod_pais = 'ES')
```

```sql smi
SELECT
    make_date(CAST(anio AS INTEGER), 1, 1) AS anio_fecha,
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    anio,
    smi_mes,
    smi_mes_real,
    smi_anual,
    smi_anual_real,
    incremento_pct / 100 AS incremento,
    incremento_real_pct / 100 AS incremento_real,
    norma,
    anio_base,
    origen_deflactor
FROM mother.afiliacion_smi
ORDER BY anio
```

```sql smi_largo
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS anio, 'En euros de ' || CAST(CAST(anio_base AS INTEGER) AS VARCHAR) AS serie, smi_mes_real AS euros
FROM mother.afiliacion_smi
UNION ALL
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS anio, 'Nominal' AS serie, smi_mes AS euros
FROM mother.afiliacion_smi
ORDER BY anio, serie
```

```sql smi_resumen
SELECT
    max(smi_mes) FILTER (WHERE anio = (SELECT max(anio) FROM mother.afiliacion_smi)) AS ultimo,
    max(smi_mes_real) FILTER (WHERE anio = (SELECT max(anio) FROM mother.afiliacion_smi)) AS ultimo_real,
    max(anio) AS anio_ultimo,
    max(norma) FILTER (WHERE anio = (SELECT max(anio) FROM mother.afiliacion_smi)) AS norma_ultima,
    max(smi_mes_real) FILTER (WHERE anio = 1980) AS real_1980,
    max(smi_mes_real) FILTER (WHERE anio = 2018) AS real_2018,
    max(smi_mes_real) FILTER (WHERE anio = 2019) AS real_2019,
    min(smi_mes_real) FILTER (WHERE anio BETWEEN 1980 AND 2017) AS real_min,
    arg_min(anio, smi_mes_real) FILTER (WHERE anio BETWEEN 1980 AND 2017) AS anio_min,
    max(anio_base) AS anio_base,
    max(incremento_pct) FILTER (WHERE anio = (SELECT max(anio) FROM mother.afiliacion_smi)) AS incremento_ultimo
FROM mother.afiliacion_smi
```

```sql kaitz
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS anio, pais, kaitz_mediana_pct
FROM mother.afiliacion_smi_kaitz
WHERE cod_pais IN ('ES', 'DE', 'FR', 'PT', 'GB', 'NL', 'US') AND kaitz_mediana_pct IS NOT NULL
ORDER BY anio, pais
```

```sql kaitz_ult
SELECT pais, kaitz_mediana_pct, CASE WHEN cod_pais = 'ES' THEN 'España' ELSE 'Otros' END AS grupo, CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio
FROM mother.afiliacion_smi_kaitz
WHERE anio = (SELECT max(anio) FROM mother.afiliacion_smi_kaitz WHERE cod_pais = 'ES') AND kaitz_mediana_pct IS NOT NULL
ORDER BY kaitz_mediana_pct DESC
```

```sql smi_ue
SELECT pais, smi_eur, smi_pps, CASE WHEN cod_pais = 'ES' THEN 'España' ELSE 'Otros' END AS grupo, strftime(fecha, '%m/%Y') AS mes_txt
FROM mother.afiliacion_smi_ue
WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_smi_ue WHERE cod_pais = 'ES') AND smi_pps IS NOT NULL
ORDER BY smi_pps DESC
```

```sql smi_ue_serie
SELECT fecha, pais, smi_eur_real
FROM mother.afiliacion_smi_ue
WHERE cod_pais IN ('ES', 'DE', 'FR', 'PT', 'NL', 'GR', 'PL') AND smi_eur_real IS NOT NULL
ORDER BY fecha, pais
```

```sql smi_ue_resumen
SELECT
    max(mes_txt) AS mes_txt,
    max(smi_eur) FILTER (WHERE pais = 'España') AS es_eur,
    max(smi_pps) FILTER (WHERE pais = 'España') AS es_pps,
    (SELECT count(*) FROM ${smi_ue} WHERE smi_pps > (SELECT smi_pps FROM ${smi_ue} WHERE pais = 'España')) + 1 AS puesto_pps,
    count(*) AS paises
FROM ${smi_ue}
```

```sql alcance
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt,
    anio,
    jornada,
    trabajadores_pct
FROM mother.afiliacion_smi_alcance
WHERE sexo = 'Ambos sexos' AND orden = 1
ORDER BY anio, jornada
```

```sql alcance_resumen
SELECT
    max(anio) AS anio,
    max(trabajadores_pct) FILTER (WHERE jornada = 'Total' AND sexo = 'Ambos sexos') AS total,
    max(trabajadores_pct) FILTER (WHERE jornada = 'Tiempo completo' AND sexo = 'Ambos sexos') AS completo,
    max(trabajadores_pct) FILTER (WHERE jornada = 'Total' AND sexo = 'Mujeres') AS mujeres,
    max(trabajadores_pct) FILTER (WHERE jornada = 'Total' AND sexo = 'Hombres') AS hombres
FROM mother.afiliacion_smi_alcance
WHERE orden = 1 AND anio = (SELECT max(anio) FROM mother.afiliacion_smi_alcance)
```

```sql kaitz_ccaa
SELECT
    s.cod,
    s.nombre AS comunidad,
    t.ruta,
    s.smi_sobre_mediana_pct / 100 AS smi_sobre_mediana,
    s.smi_sobre_media_pct / 100 AS smi_sobre_media,
    s.ganancia_mediana,
    s.smi_anual,
    CAST(CAST(s.anio AS INTEGER) AS VARCHAR) AS anio
FROM mother.afiliacion_smi_ccaa s
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = s.cod
WHERE s.nivel = 'ccaa' AND s.anio = (SELECT max(anio) FROM mother.afiliacion_smi_ccaa)
ORDER BY smi_sobre_mediana DESC
```

```sql kaitz_espana
SELECT make_date(CAST(anio AS INTEGER), 1, 1) AS anio, smi_sobre_mediana_pct, smi_sobre_media_pct
FROM mother.afiliacion_smi_ccaa
WHERE nivel = 'pais'
ORDER BY anio
```

```sql kaitz_ccaa_resumen
SELECT
    max(anio) AS anio,
    (SELECT comunidad FROM ${kaitz_ccaa} ORDER BY smi_sobre_mediana DESC LIMIT 1) AS max_nombre,
    (SELECT smi_sobre_mediana FROM ${kaitz_ccaa} ORDER BY smi_sobre_mediana DESC LIMIT 1) * 100 AS max_valor,
    (SELECT comunidad FROM ${kaitz_ccaa} ORDER BY smi_sobre_mediana ASC LIMIT 1) AS min_nombre,
    (SELECT smi_sobre_mediana FROM ${kaitz_ccaa} ORDER BY smi_sobre_mediana ASC LIMIT 1) * 100 AS min_valor,
    (SELECT smi_sobre_mediana_pct FROM mother.afiliacion_smi_ccaa WHERE nivel = 'pais' ORDER BY anio DESC LIMIT 1) AS espana
FROM ${kaitz_ccaa}
```

```sql erte
SELECT fecha, etapa, trabajadores_erte, erte_por_100_afiliados
FROM mother.afiliacion_erte
ORDER BY fecha, etapa
```

```sql erte_resumen
SELECT
    (SELECT strftime(fecha, '%m/%Y') FROM mother.afiliacion_erte ORDER BY trabajadores_erte DESC LIMIT 1) AS mes_max,
    (SELECT trabajadores_erte FROM mother.afiliacion_erte ORDER BY trabajadores_erte DESC LIMIT 1) AS max,
    (SELECT erte_por_100_afiliados FROM mother.afiliacion_erte ORDER BY trabajadores_erte DESC LIMIT 1) AS max_100,
    (SELECT strftime(max(fecha), '%m/%Y') FROM mother.afiliacion_erte) AS mes_ult,
    (SELECT sum(trabajadores_erte) FROM mother.afiliacion_erte WHERE fecha = (SELECT max(fecha) FROM mother.afiliacion_erte)) AS ultimo
```

# 📋 Afiliazioa, kontratuak eta gutxieneko soldata

Zenbat pertsonak kotizatzen duten Gizarte Segurantzan hilero, zein sektore eta lurraldetan, zein kontraturekin, eta zenbatekoa den gutxieneko soldata. **Afiliazioak** altan dauden langileak (soldatapekoak eta autonomoak) zenbatzen ditu hileko batez bestekoan: hilero argitaratzen da, probintziaraino iristen da eta enpleguari buruzko daturik azkarrena da. Kontratuak SEPEn erregistratutakoak dira; behin-behinekotasuna, INEren Biztanleria Aktiboaren Inkestakoa (EPA). Iraganeko urteetako euroak {smi_resumen[0]?.anio_base}ko euro konstantetan daude.

<Grid cols=4>
    <KpiCard
        title="Gizarte Segurantzako afiliatuak"
        value={mensual.slice(-1)[0]?.afiliados}
        formattedValue="{formatNumber(mensual.slice(-1)[0]?.afiliados / 1000000, 2)} milioi"
        period="{mensual.slice(-1)[0]?.mes_txt} hileko batez bestekoa"
        change={mensual.slice(-1)[0]?.variacion_interanual_pct?.toFixed(1)}
        changePeriod="urtebete lehenagorekin alderatuta"
        direction="positive-up"
        source="Gizarte Segurantza"
        sparklineData={mensual.slice(-60).map(d => ({...d, y: d.afiliados}))}
    />
    <KpiCard
        title="Afiliatuak 16-64 urteko 100 biztanleko"
        value={mensual.slice(-1)[0]?.afiliados_por_100_16_64}
        formattedValue="{formatNumber(mensual.slice(-1)[0]?.afiliados_por_100_16_64, 1)}"
        period="{mensual.slice(-1)[0]?.mes_txt}"
        direction="positive-up"
        source="Gizarte Segurantza eta INE"
        sparklineData={mensual.filter(d => d.afiliados_por_100_16_64 != null).slice(-60).map(d => ({...d, y: d.afiliados_por_100_16_64}))}
    />
    <KpiCard
        title="Behin-behinekotasuna"
        value={temporalidad_resumen[0]?.total}
        formattedValue="{formatNumber(temporalidad_resumen[0]?.total, 1)} %"
        period="soldatapekoen artean, {temporalidad_resumen[0]?.anio}ko {temporalidad_resumen[0]?.trimestre}. hiruhilekoa · sektore publikoa {formatNumber(temporalidad_resumen[0]?.publico, 1)} %"
        direction="positive-down"
        source="INE / EPA"
        sparklineData={temporalidad.filter(d => d.sector === 'Total').map(d => ({...d, y: d.tasa_temporalidad_pct}))}
    />
    <KpiCard
        title="Gutxieneko soldata"
        value={smi_resumen[0]?.ultimo}
        formattedValue="{formatNumber(smi_resumen[0]?.ultimo, 0)} € hilean"
        period="14 ordainsaritan, {smi_resumen[0]?.anio_ultimo}"
        change={smi_resumen[0]?.incremento_ultimo?.toFixed(1)}
        changePeriod="aurreko urtearekin alderatuta (nominala)"
        direction="positive-up"
        source="BOE / Lan Ministerioa"
        sparklineData={smi.map(d => ({...d, y: d.smi_mes_real}))}
    />
</Grid>

## Zenbat pertsonak kotizatzen duten hilero

{mensual.slice(-1)[0]?.mes_txt} hilean afiliatuen batez bestekoa {formatNumber(mensual.slice(-1)[0]?.afiliados, 0)} izan zen, urtebete lehenago baino {formatNumber(mensual.slice(-1)[0]?.variacion_interanual, 0)} gehiago. Finantza-krisiaren aurretik gehienekoa {formatNumber(mensual_hitos[0]?.max_precrisis, 0)} izan zen ({mensual_hitos[0]?.mes_max_precrisis}); ondorengo gutxienekoa, {formatNumber(mensual_hitos[0]?.min_crisis, 0)} ({mensual_hitos[0]?.mes_min_crisis}). Desestazionalizatutako serieak, Gizarte Segurantzak 2022tik argitaratzen duenak, udaren eta Gabonetako kanpainaren eragina kentzen du. ABEEEn (ERTE) dauden langileak afiliatuta jarraitzen dute eta hemen zenbatzen dira.

<LineChart
    data={mensual_largo}
    x=fecha
    y=millones
    series=serie
    yFmt='0.0'
    yAxisTitle="afiliatuen milioiak"
    title="Gizarte Segurantzako afiliatuak (hileko batez bestekoa, erregimen guztiak)"
/>

16 eta 64 urte bitarteko 100 biztanleko {formatNumber(mensual.slice(-1)[0]?.afiliados_por_100_16_64, 1)} afiliatu daude gaur. Ez da enplegu-tasa bat: lanean jarraitzen duten 64 urtetik gorakoak barne hartzen ditu, eta bi aldiz zenbatzen du erregimen desberdinetan bi lan dituena.

<LineChart
    data={mensual.filter(d => d.afiliados_por_100_16_64 != null)}
    x=fecha
    y=afiliados_por_100_16_64
    yFmt='0.0'
    yAxisTitle="afiliatuak 16-64 urteko 100 biztanleko"
    title="Afiliatuak 16 eta 64 urte bitarteko 100 biztanleko"
/>

## Zein sektoretan sortu den enplegua

<LineChart
    data={sectores_desest}
    x=fecha
    y=variacion_interanual_pct
    series=sector
    yFmt='0.0"%"'
    yAxisTitle="% aurreko urteko hilabete berarekin alderatuta"
    title="Afiliatuen urte arteko aldakuntza sektore handien arabera"
/>

Lan propioa, Gizarte Segurantzaren jardueraren araberako afiliatuetatik abiatuta (CNAE-2009): {cambio_resumen[0]?.anio_inicio}ko eta {cambio_resumen[0]?.anio_fin}ko batez bestekoen arteko aldea; azken hori sailkapen horrekin osorik dagoen azken urtea da. Aldi horretan afiliazioa {formatNumber(cambio_resumen[0]?.cambio_total, 0)} pertsonatan hazi zen; gehien gehitu zuten bi jarduerak {cambio_resumen[0]?.div1} ({formatNumber(cambio_resumen[0]?.div1_cambio, 0)}) eta {cambio_resumen[0]?.div2} ({formatNumber(cambio_resumen[0]?.div2_cambio, 0)}) izan ziren. Kontuz abiapuntuko urtearekin: 2021ean ostalaritza eta aisia ez ziren oraindik pandemiatik suspertu, beraz haien igoeraren zati bat suspertzea da. Jardueren izenak gaztelaniaz ageri dira, argitaratzen diren bezala.

<BarChart
    data={cambio_seccion}
    x=nombre
    y=cambio
    series=sector
    swapXY=true
    sort=false
    yFmt='#,##0'
    yAxisTitle="afiliatuak"
    title="Afiliatu kopuruaren aldaketa jarduera-atalen arabera, {cambio_seccion[0]?.anio_inicio}-{cambio_seccion[0]?.anio_fin}"
/>

<DataTable data={cambio_division} rows=10 search=true>
    <Column id=nombre title="Jarduera (CNAE dibisioa)" />
    <Column id=sector title="Sektorea" />
    <Column id=afiliados_inicio title="Afiliatuak hasieran" fmt=num0 />
    <Column id=afiliados_fin title="Afiliatuak amaieran" fmt=num0 />
    <Column id=cambio title="Aldaketa" fmt=num0 contentType=bar barColor="#bbf7d0" />
    <Column id=cambio_pct title="Aldaketa %" fmt=pct1 contentType=delta />
    <Column id=mujeres_pct_fin title="Emakumeak" fmt=pct0 />
</DataTable>

## Non dauden biztanleko afiliatu gehien

Afiliatuak 16 eta 64 urte bitarteko 100 biztanleko {terr_resumen[0]?.mes_txt} hilean, kotizazio-kontuaren probintziaren arabera. {terr_resumen[0]?.max_nombre} lurraldeko {formatNumber(terr_resumen[0]?.max_valor, 1)}etik {terr_resumen[0]?.min_nombre} lurraldeko {formatNumber(terr_resumen[0]?.min_valor, 1)}era doa; Espainiako batez bestekoa {formatNumber(terr_resumen[0]?.espana, 1)} da. Enpresa-egoitza asko (Madril) edo denboraldiko enplegu asko (Balearrak) dituzten erkidegoak altu ateratzen dira, kotizatzen den lekuan zenbatzen delako, ez bizi den lekuan. Sakatu lurralde batean haren fitxa ikusteko.

<MapaEspana
    data={terr_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="afiliados_por_100_16_64"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Gizarte Segurantza, INE"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'afiliados_por_100_16_64', title: 'Afiliatuak 16-64ko 100 biztanleko', fmt: '0.0'},
        {id: 'afiliados', title: 'Afiliatuak', fmt: '#,##0'},
        {id: 'variacion_interanual', title: 'Aldaketa urtebetean', fmt: 'pct1'}
    ]}
/>

<DataTable data={terr_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=afiliados_por_100_16_64 title="16-64ko 100 biztanleko" fmt=num1 contentType=bar barColor="#bfdbfe" />
    <Column id=afiliados title="Afiliatuak" fmt=num0 />
    <Column id=variacion_interanual title="Aldaketa urtebetean" fmt=pct1 contentType=delta />
    <Column id=autonomos title="Autonomoak" fmt=pct1 />
    <Column id=extranjeros title="Atzerritarrak" fmt=pct1 />
</DataTable>

<MapaEspana
    data={terr_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod"
    value="afiliados_por_100_16_64"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Gizarte Segurantza, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'afiliados_por_100_16_64', title: 'Afiliatuak 16-64ko 100 biztanleko', fmt: '0.0'},
        {id: 'afiliados', title: 'Afiliatuak', fmt: '#,##0'},
        {id: 'extranjeros', title: 'Atzerritarrak', fmt: 'pct1'}
    ]}
/>

## Nork kotizatzen duen: sexua, adina eta nazionalitatea

{perfil_resumen[0]?.mes_txt} hilean emakumeak afiliatuen {formatNumber(perfil_resumen[0]?.mujeres_pct, 1)} % ziren. 30 urtetik beherakoak {formatNumber(perfil_resumen[0]?.menores30_pct, 1)} % dira, eta 55 urtekoak edo gehiagokoak, {formatNumber(perfil_resumen[0]?.mayores55_pct, 1)} %.

<BarChart
    data={perfil_edad}
    x=tramo_edad
    y=afiliados
    series=sexo
    type=grouped
    sort=false
    yFmt='#,##0'
    yAxisTitle="afiliatuak"
    title="Afiliatuak adinaren eta sexuaren arabera, {perfil_edad[0]?.mes_txt}"
/>

Afiliatu atzerritarrak gaur guztizkoaren {formatNumber(extranjeros_serie.slice(-1)[0]?.extranjeros_pct, 1)} % dira. Nazionalitatearen arabera, {extranjeros_paises[0]?.mes_txt} hilean ugarienak hauek ziren: {extranjeros_paises[0]?.pais} ({formatNumber(extranjeros_paises[0]?.afiliados, 0)}), {extranjeros_paises[1]?.pais} ({formatNumber(extranjeros_paises[1]?.afiliados, 0)}) eta {extranjeros_paises[2]?.pais} ({formatNumber(extranjeros_paises[2]?.afiliados, 0)}).

<LineChart
    data={extranjeros_serie}
    x=fecha
    y=extranjeros_pct
    yFmt='0.0"%"'
    yAxisTitle="afiliatuen %"
    title="Afiliatu atzerritarrak guztizkoaren gainean"
/>

<DataTable data={extranjeros_paises} rows=15 search=true>
    <Column id=pais title="Nazionalitatea" />
    <Column id=afiliados title="Afiliatuak" fmt=num0 contentType=bar barColor="#bfdbfe" />
    <Column id=pct_extranjeros title="atzerritarren %" fmt=pct1 />
    <Column id=variacion_interanual title="Aldaketa urtebetean" fmt=pct1 contentType=delta />
    <Column id=mujeres title="Emakumeak" fmt=pct0 />
</DataTable>

## Zer aldatu zen 2022ko lan-erreformarekin

Lan-erreformak (32/2021 Errege Lege-dekretua) aldi baterako kontratuak mugatu zituen 2022ko martxoaren 30etik aurrera, eta kontratu mugagabera eta finko etenera bultzatu zuen. Sinatutako kontratuetan, mugagabeak 2021eko {formatNumber(contratos_resumen[0]?.pct_2021, 1)} %etik 2022ko {formatNumber(contratos_resumen[0]?.pct_2022, 1)} %era eta {contratos_resumen[0]?.anio_ultimo} urteko {formatNumber(contratos_resumen[0]?.pct_ultimo, 1)} %era igaro ziren. Oraindik ere aldi baterako kontratu askoz gehiago daude mugagabeak baino, aldi baterako bakoitzak gutxi irauten duelako eta urtean hainbat aldiz sinatzen delako.

<BarChart
    data={contratos_anual}
    x=anio_txt
    y=indefinidos_pct
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="erregistratutako kontratuen %"
    title="Kontratu mugagabeak sinatutako kontratu guztien gainean"
/>

Stockak hobeto azaltzen du egoera: Erregimen Orokorrean kontratua duten afiliatuen artean, aldi baterakoak {formatNumber(stock_resumen[0]?.temp_ini, 1)} % ziren {stock_resumen[0]?.mes_ini} hilean eta {formatNumber(stock_resumen[0]?.temp_fin, 1)} % {stock_resumen[0]?.mes_fin} hilean. Finko etenak, urtearen zati batean bakarrik lan egiten dutenak eta jarduerarik gabeko aldietan erregistratutako langabe gisa zenbatzen ez direnak, {formatNumber(stock_resumen[0]?.fd_ini, 1)} %etik {formatNumber(stock_resumen[0]?.fd_fin, 1)} %era igaro ziren.

<LineChart
    data={stock_tipo}
    x=fecha
    y=pct
    series=tipo
    yFmt='0.0"%"'
    yAxisTitle="Erregimen Orokorrean kontratua duten afiliatuen %"
    title="Erregimen Orokorreko afiliatuak kontratu motaren arabera"
/>

<BarChart
    data={contratos_edad}
    x=tramo_edad
    y=temporales_pct
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="% aldi baterako kontratuarekin"
    title="Aldi baterako kontratua duten afiliatuak adinaren arabera (Erregimen Orokorra, azken hilabetea)"
/>

Gizarte Segurantzak ez du argitaratzen zenbat kontratu amaitzen diren proba-aldia ez gainditzeagatik: bajen fitxategiek ez dute arrazoia jasotzen.

## Behin-behinekotasuna: handiagoa sektore publikoan pribatuan baino

EParen arabera, {temporalidad_resumen[0]?.anio}ko {temporalidad_resumen[0]?.trimestre}. hiruhilekoan sektore publikoko soldatapekoen {formatNumber(temporalidad_resumen[0]?.publico, 1)} %ek eta pribatukoen {formatNumber(temporalidad_resumen[0]?.privado, 1)} %ek zuten aldi baterako kontratua. Urte bakoitzeko hirugarren hiruhilekoa alderatuta, 2018ra arte behin-behinekotasuna handiagoa zen sektore pribatuan eta 2019tik publikoan da handiagoa. 2022ko erreformak, administrazioko bitarteko langileen arauak aldatu ez zituenak, pribatua murriztu zuen eta aldea handitu.

<LineChart
    data={temporalidad}
    x=fecha
    y=tasa_temporalidad_pct
    series=sector
    yFmt='0.0"%"'
    yAxisTitle="soldatapekoen %"
    title="Behin-behinekotasun tasa sektorearen arabera (EPA, hiruhilekoa)"
/>

{temporalidad_ue_resumen[0]?.anio} urtean Espainiako behin-behinekotasuna (15 eta 64 urte bitarteko soldatapekoak, Eurostaten irizpidea) {formatNumber(temporalidad_ue_resumen[0]?.es, 1)} % zen, EB-27ko {formatNumber(temporalidad_ue_resumen[0]?.ue, 1)} %aren aldean. Soldatapeko atzerritarren artean {formatNumber(temporalidad_ue_resumen[0]?.es_ext, 1)} %era iristen da, espainiarren {formatNumber(temporalidad_ue_resumen[0]?.es_nac, 1)} %aren aldean.

<LineChart
    data={temporalidad_ue_serie}
    x=anio
    y=temporales_pct
    series=pais
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="15-64 urteko soldatapekoen %"
    title="Behin-behinekotasuna Espainian eta EBn (Eurostat, urtekoa)"
/>

<BarChart
    data={temporalidad_ue}
    x=pais
    y=temporales_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="15-64 urteko soldatapekoen %"
    title="Behin-behinekotasuna Europan, {temporalidad_ue[0]?.anio}"
/>

## Gutxieneko soldata: 1980az geroztiko balio erreal handiena

{smi_resumen[0]?.anio_ultimo} urteko gutxieneko soldata {formatNumber(smi_resumen[0]?.ultimo, 0)} € da hilean, 14 ordainsaritan ({smi_resumen[0]?.norma_ultima}). {smi_resumen[0]?.anio_base}ko eurotan, 1980koak {formatNumber(smi_resumen[0]?.real_1980, 0)} € balio zuen; {smi_resumen[0]?.anio_min} urtean jo zuen hondoa ({formatNumber(smi_resumen[0]?.real_min, 0)} €), 2018ko {formatNumber(smi_resumen[0]?.real_2018, 0)} €etik 2019ko {formatNumber(smi_resumen[0]?.real_2019, 0)} €era igaro zen % 22ko igoerarekin, eta gaur {formatNumber(smi_resumen[0]?.ultimo_real, 0)} € balio du. 1998ra arte 18 urtetik beherakoentzat gutxieneko soldata desberdinak egon ziren; hemen beti orokorra ageri da. Urte batean bi igoera egon zirenean, grafikoak azken zenbatekoa erakusten du eta taulak, urteko batez bestekoa.

<LineChart
    data={smi_largo}
    x=anio
    y=euros
    series=serie
    xFmt='yyyy'
    yFmt='#,##0" €"'
    yAxisTitle="€ hilean (14 ordainsari)"
    title="Lanbide arteko gutxieneko soldata hilean, nominala eta euro konstantetan"
/>

<DataTable data={smi} rows=10 sort="anio desc">
    <Column id=anio_txt title="Urtea" />
    <Column id=smi_mes title="€ hilean" fmt='#,##0.00' />
    <Column id=smi_mes_real title="{smi_resumen[0]?.anio_base}ko €" fmt=num0 />
    <Column id=incremento title="Igoera nominala" fmt=pct1 />
    <Column id=incremento_real title="Igoera erreala" fmt=pct1 contentType=delta />
    <Column id=norma title="Araua" />
</DataTable>

### Soldata medianoarekin alderatuta

Kaitz indizeak gutxieneko soldata lanaldi osoko langileen soldata medianoaz zatitzen du: lan-merkatu bakoitzean gutxienekoak duen pisua neurtzen du. ELGAren datuekin, Espainiakoa {kaitz_ult[0]?.anio} urtean {formatNumber(kaitz_ult.find(d => d.pais === 'España')?.kaitz_mediana_pct, 1)} % da.

<LineChart
    data={kaitz}
    x=anio
    y=kaitz_mediana_pct
    series=pais
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="lanaldi osoko soldata medianoaren %"
    title="Gutxieneko soldata soldata medianoaren gainean (Kaitz indizea, ELGA)"
/>

<BarChart
    data={kaitz_ult}
    x=pais
    y=kaitz_mediana_pct
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="soldata medianoaren %"
    title="Kaitz indizea ELGAn, {kaitz_ult[0]?.anio}"
/>

### Europarekin alderatuta

Eurostatek hileko gutxieneko soldata argitaratzen du (aparteko ordainsariak 12 hilabetetan banatuta) eurotan eta erosahalmen-parekotasunean (PPS), herrialdeen arteko prezio-aldeak zuzentzen dituena. {smi_ue_resumen[0]?.mes_txt} hilean Espainiakoa {formatNumber(smi_ue_resumen[0]?.es_eur, 0)} € eta {formatNumber(smi_ue_resumen[0]?.es_pps, 0)} PPS zen: {smi_ue_resumen[0]?.puesto_pps}. postua erosahalmenean, lege bidezko gutxieneko soldata duten {smi_ue_resumen[0]?.paises} herrialdeen artean. Italiak, Austriak, Danimarkak, Finlandiak eta Suediak ez dute lege bidezko gutxieneko soldatarik: hitzarmenek finkatzen dute.

<BarChart
    data={smi_ue}
    x=pais
    y=smi_pps
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    yAxisTitle="PPS hilean"
    title="Hileko gutxieneko soldata erosahalmen-parekotasunean, {smi_ue[0]?.mes_txt}"
/>

<LineChart
    data={smi_ue_serie}
    x=fecha
    y=smi_eur_real
    series=pais
    yFmt='#,##0" €"'
    yAxisTitle="€ konstante hilean (12 ordainsari)"
    title="Hileko gutxieneko soldata euro konstantetan (Eurostat, herrialde bakoitzaren KPIarekin deflaktatuta)"
/>

### Zenbat langileri iristen zaien

INEren Soldata Egituraren Inkestak soldatapekoak banatzen ditu urteko irabazien arabera, gutxieneko soldataren multiplotan. {alcance_resumen[0]?.anio} urtean soldatapekoen {formatNumber(alcance_resumen[0]?.total, 1)} %ek urteko gutxieneko soldata bat baino gutxiago irabazi zuen urtean (emakumeen {formatNumber(alcance_resumen[0]?.mujeres, 1)} %ek eta gizonen {formatNumber(alcance_resumen[0]?.hombres, 1)} %ek); lanaldi osoan lan egiten dutenen artean, {formatNumber(alcance_resumen[0]?.completo, 1)} %ek. Ez dira gutxienekoaren azpitik kobratzen duten langileak: gehienek lanaldi partzialean edo urtearen zati batean bakarrik egin zuten lan.

<BarChart
    data={alcance}
    x=anio_txt
    y=trabajadores_pct
    series=jornada
    type=grouped
    sort=false
    yFmt='0.0"%"'
    yAxisTitle="soldatapekoen %"
    title="Urtean urteko gutxieneko soldata bat arte irabazten duten soldatapekoak"
/>

### Erkidegoka: gutxieneko berak pisu desberdina du

Lan propioa, INEren Soldata Egituraren Inkestatik abiatuta: urteko gutxieneko soldata erkidego bakoitzeko urteko irabazi medianoaz zatituta. {kaitz_ccaa_resumen[0]?.anio} urtean {kaitz_ccaa_resumen[0]?.max_nombre} erkidegoko {formatNumber(kaitz_ccaa_resumen[0]?.max_valor, 1)} %etik {kaitz_ccaa_resumen[0]?.min_nombre} erkidegoko {formatNumber(kaitz_ccaa_resumen[0]?.min_valor, 1)} %era doa; Espainia osoan, {formatNumber(kaitz_ccaa_resumen[0]?.espana, 1)} %. Ez da ELGAren indizearekin alderagarria, hark lanaldi osoko langileak bakarrik erabiltzen baititu: hemen lanaldi partzialekoak ere sartzen dira.

<MapaEspana
    data={kaitz_ccaa}
    geoJsonUrl="/geo/ccaa.geojson"
    geoId="cod_ccaa"
    areaCol="cod"
    value="smi_sobre_mediana"
    valueFmt='0.0%'
    link="ruta"
    colorPalette={['#fef3c7', '#f59e0b', '#92400e']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE (EES), BOE. Lan propioa"
    tooltip={[
        {id: 'comunidad', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'smi_sobre_mediana', title: 'Gutxieneko soldata / irabazi medianoa', fmt: '0.0%'},
        {id: 'ganancia_mediana', title: 'Urteko irabazi medianoa', fmt: '#,##0" €"'},
        {id: 'smi_anual', title: 'Urteko gutxieneko soldata', fmt: '#,##0" €"'}
    ]}
/>

<LineChart
    data={kaitz_espana}
    x=anio
    y=smi_sobre_mediana_pct
    xFmt='yyyy'
    yFmt='0.0"%"'
    yAxisTitle="urteko irabazi medianoaren %"
    title="Urteko gutxieneko soldata irabazi medianoaren gainean Espainian (EES)"
/>

## ABEEE (ERTE): 3,5 milioitik ia ezer ez izatera

Enplegua aldi baterako erregulatzeko espedienteek kontratua eteten dute edo lanaldia murrizten dute kaleratzerik gabe; langileak afiliatuta jarraitzen du. Gehienekoa {formatNumber(erte_resumen[0]?.max, 0)} langile izan zen {erte_resumen[0]?.mes_max} hilean, {formatNumber(erte_resumen[0]?.max_100, 1)} 100 afiliatuko. {erte_resumen[0]?.mes_ult} hilean {formatNumber(erte_resumen[0]?.ultimo, 0)} ziren.

<LineChart
    data={erte}
    x=fecha
    y=trabajadores_erte
    series=etapa
    yFmt='#,##0'
    yAxisTitle="ABEEEn dauden langileak (hilaren azken eguna)"
    title="ABEEEn dauden langileak"
/>

Langabezia [Langabezia eta enplegua](/eu/economia/paro) orrian dago, soldatak [Soldatak](/eu/economia/salarios) orrian eta afiliatuen eta pentsiodunen arteko erlazioa [Pentsioak](/eu/cuentas-publicas/pensiones) orrian.

---

## Iturriak eta oharrak

Gizarte Segurantza, [hileko batez besteko afiliatuak](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST291), [afiliatu atzerritarrak](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/EST10/EST290/EST292) eta [ABEEEn dauden langileak](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/EST8/22bfb5ae-8eba-4c44-a258-93a26194e11b). [SEPE, udalerriko erregistratutako kontratuak (datu irekiak)](https://sede.sepe.gob.es/es/portaltrabaja/resources/sede/datos_abiertos/datos/Contratos_por_municipios_2026_csv.csv). Lan Ministerioa, [Lan Estatistiken Buletina, lanbide arteko gutxieneko soldata](https://www.mites.gob.es/estadisticas/bel/SMI/index.htm). INE, EPA: [sektore pribatuko soldatapekoak kontratu motaren arabera (65195)](https://www.ine.es/jaxiT3/Tabla.htm?t=65195) eta [sektore publikokoak (65196)](https://www.ine.es/jaxiT3/Tabla.htm?t=65196); Soldata Egituraren Inkesta: [langileak irabaziaren arabera, GSaren multiplotan (28182)](https://www.ine.es/jaxiT3/Tabla.htm?t=28182) eta [irabazia erkidegoka (28191)](https://www.ine.es/jaxiT3/Tabla.htm?t=28191). Eurostat, [earn_mw_cur](https://ec.europa.eu/eurostat/databrowser/view/earn_mw_cur/default/table) eta [lfsa_etpgan](https://ec.europa.eu/eurostat/databrowser/view/lfsa_etpgan/default/table). [ELGA, gutxieneko soldata medianoaren gainean](https://data-explorer.oecd.org/?lc=en&df[ds]=dsDisseminateFinalDMZ&df[id]=DSD_EARNINGS%40MIN2AVE). Euro konstanteak SpainFactsen deflatorearekin (INEren KPI) 1996tik, eta 1980-1995 aldirako Munduko Bankuaren Espainiako KPIarekin lotuta. 16 eta 64 urte bitarteko biztanleria INEren Biztanleriaren Etengabeko Estatistikatik.

2013ko kontratuek urtarriletik apirilera bakarrik hartzen dute eta 2020koek ez dute abendua, SEPEren fitxategiak horrela daudelako; 2022tik SEPEk bost kontratu baino gutxiagoko udal-gelaxkak ezkutatzen ditu, eta hemen bi gisa zenbatzen dira. Sektore, lurralde, sexu, adin eta kontratu motaren araberako xehetasuna 2021ean hasten da (2022an atzerritarrena nazionalitatearen arabera). 2026ko urtarriletik Gizarte Segurantzak CNAE-2025 erabiltzen du jarduera sailkatzeko; horregatik sektoreko aldaketa 2025era arte neurtzen da. Lan propioen metodoa: [docs/elaboracion-propia/afiliacion.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/afiliacion.md).
