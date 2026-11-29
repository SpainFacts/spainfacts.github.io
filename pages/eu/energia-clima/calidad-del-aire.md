---
title: Airearen kalitatea
description: "Airearen kutsadura Espainian 2001etik: nitrogeno dioxidoa, partikulak eta ozonoa neurketa-estazio bakoitzean, gaurko eta 2030eko mugak gainditzen dituzten hiriak, biztanleria esposatua, 100.000 biztanleko egotz daitezkeen heriotzak eta sektoreko isurketak, Europarekin alderatuta."
i18n_origen: 168869f5a798
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql ult
SELECT
    CAST(max(anio) AS INTEGER) AS anio,
    CAST(max(anio) FILTER (WHERE contaminante = 'PM2.5') AS INTEGER) AS anio_pm25
FROM mother.aire_espana_anual
```

```sql serie_no2_trafico
SELECT anio, media_ugm3, n_estaciones
FROM mother.aire_espana_anual
WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio >= 2001
ORDER BY anio
```

```sql serie_pm25_fondo
SELECT anio, media_ugm3, n_estaciones
FROM mother.aire_espana_anual
WHERE contaminante = 'PM2.5' AND grupo_estaciones = 'Fondo urbano' AND anio >= 2005
ORDER BY anio
```

```sql kpi_no2
SELECT
    CAST(anio AS INTEGER) AS anio,
    media_ugm3,
    n_estaciones,
    100 * (media_ugm3 / (SELECT media_ugm3 FROM mother.aire_espana_anual WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio = 2005) - 1) AS var_2005,
    (SELECT n_estaciones FROM mother.aire_espana_anual t WHERE t.contaminante = 'NO2' AND t.grupo_estaciones = 'Todas' AND t.anio = e.anio) AS n_estaciones_total
FROM mother.aire_espana_anual e
WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano'
ORDER BY anio DESC
LIMIT 1
```

```sql kpi_pm25
SELECT
    CAST(anio AS INTEGER) AS anio,
    media_ugm3,
    n_estaciones,
    100 * (media_ugm3 / (SELECT media_ugm3 FROM mother.aire_espana_anual WHERE contaminante = 'PM2.5' AND grupo_estaciones = 'Fondo urbano' AND anio = 2010) - 1) AS var_2010
FROM mother.aire_espana_anual
WHERE contaminante = 'PM2.5' AND grupo_estaciones = 'Fondo urbano'
ORDER BY anio DESC
LIMIT 1
```

```sql pob_umbral
SELECT anio, contaminante, umbral, poblacion_sobre_pct, poblacion_sobre, n_municipios_sobre, poblacion_cubierta_pct, estaciones_sobre_pct, n_estaciones_sobre, n_estaciones
FROM mother.aire_umbral_poblacion
WHERE anio >= 2005
ORDER BY anio
```

```sql kpi_pob
SELECT
    CAST(anio AS INTEGER) AS anio,
    max(poblacion_sobre_pct) FILTER (WHERE contaminante = 'PM2.5' AND umbral = 'Límite UE 2030') AS pm25_2030_pct,
    max(poblacion_sobre) FILTER (WHERE contaminante = 'PM2.5' AND umbral = 'Límite UE 2030') AS pm25_2030,
    max(poblacion_sobre_pct) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Límite UE 2030') AS no2_2030_pct,
    max(poblacion_sobre) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Límite UE 2030') AS no2_2030,
    max(poblacion_sobre_pct) FILTER (WHERE contaminante = 'PM2.5' AND umbral = 'Guía OMS 2021') AS pm25_oms_pct,
    max(poblacion_sobre_pct) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Guía OMS 2021') AS no2_oms_pct,
    max(poblacion_cubierta_pct) FILTER (WHERE contaminante = 'PM2.5' AND umbral = 'Guía OMS 2021') AS pm25_cubierta_pct,
    max(poblacion_cubierta_pct) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Guía OMS 2021') AS no2_cubierta_pct,
    max(poblacion_sobre_pct) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Límite vigente') AS no2_vig_pct,
    max(n_estaciones_sobre) FILTER (WHERE contaminante = 'NO2' AND umbral = 'Límite vigente') AS no2_vig_est,
    max(n_estaciones_sobre) FILTER (WHERE contaminante = 'PM10' AND umbral = 'Límite vigente') AS pm10_vig_est,
    max(n_estaciones_sobre) FILTER (WHERE contaminante = 'PM2.5' AND umbral = 'Límite vigente') AS pm25_vig_est,
    max(n_estaciones_sobre) FILTER (WHERE contaminante = 'O3' AND umbral = 'Límite vigente') AS o3_vig_est,
    max(n_estaciones) FILTER (WHERE contaminante = 'O3' AND umbral = 'Límite vigente') AS o3_est
FROM mother.aire_umbral_poblacion
WHERE anio = (SELECT max(anio) FROM mother.aire_umbral_poblacion)
GROUP BY anio
```

```sql serie_pob_pm25
SELECT anio, poblacion_sobre_pct
FROM mother.aire_umbral_poblacion
WHERE contaminante = 'PM2.5' AND umbral = 'Límite UE 2030' AND anio >= 2005
ORDER BY anio
```

```sql salud_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    muertes,
    muertes_por_100k_hab,
    (SELECT muertes_por_100k_hab FROM mother.aire_salud_paises u WHERE u.cod_pais = 'EU27_2020' AND u.contaminante = 'PM2.5' AND u.anio = s.anio) AS ue_100k,
    (SELECT muertes FROM mother.aire_salud_paises u WHERE u.cod_pais = 'ES' AND u.contaminante = 'PM2.5' AND u.anio = 2005) AS muertes_2005
FROM mother.aire_salud_paises s
WHERE cod_pais = 'ES' AND contaminante = 'PM2.5'
ORDER BY anio DESC
LIMIT 1
```

```sql serie_salud_es
SELECT anio, muertes_por_100k_hab
FROM mother.aire_salud_paises
WHERE cod_pais = 'ES' AND contaminante = 'PM2.5'
ORDER BY anio
```

# 🌫️ Airearen kalitatea Espainian

Zenbat nitrogeno dioxido (NO₂), partikula (PM10 eta PM2,5) eta ozono (O₃) arnasten den Espainian, sare autonomiko eta udal-sareetako estazioetan neurtuta ({kpi_no2[0]?.n_estaciones_total} NO₂ estazio {kpi_no2[0]?.anio}. urtean); haien datu baliozkotuak Ingurumenaren Europako Agentziak (EEA) biltzen ditu. Hiru erreferentziarekin alderatzen da: **indarreko lege-mugak**, **EBk 2030etik aurrera aplikatuko dituen mugak** (2024/2881 Zuzentaraua, NO₂ eta partikulen egungo balioak erdira edo gutxiagora jaisten dituena) eta **Osasunaren Mundu Erakundearen 2021eko gidalerroak**. Osasun- eta isurketa-zifrak **100.000 biztanleko** eta **biztanleko** ematen dira.

<Grid cols=4>
    <KpiCard
        title="NO₂ trafiko-estazioetan"
        value={kpi_no2[0]?.media_ugm3}
        formattedValue="{formatNumber(kpi_no2[0]?.media_ugm3, 1)} µg/m³"
        period="hiriko {kpi_no2[0]?.n_estaciones} trafiko-estazioren urteko batez bestekoa, {kpi_no2[0]?.anio} · 2030eko muga: 20"
        change={kpi_no2[0]?.var_2005?.toFixed(0)}
        changePeriod="2005ekin alderatuta"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_no2_trafico.map(d => ({...d, y: d.media_ugm3}))}
    />
    <KpiCard
        title="PM2,5 hiriko hondoan"
        value={kpi_pm25[0]?.media_ugm3}
        formattedValue="{formatNumber(kpi_pm25[0]?.media_ugm3, 1)} µg/m³"
        period="hiriko {kpi_pm25[0]?.n_estaciones} hondo-estazioren urteko batez bestekoa, {kpi_pm25[0]?.anio} · 2030eko muga: 10; OME: 5"
        change={kpi_pm25[0]?.var_2010?.toFixed(0)}
        changePeriod="2010ekin alderatuta"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_pm25_fondo.map(d => ({...d, y: d.media_ugm3}))}
    />
    <KpiCard
        title="2030eko mugaren gainetik PM2,5 duen biztanleria"
        value={kpi_pob[0]?.pm25_2030_pct}
        formattedValue="{formatNumber(kpi_pob[0]?.pm25_2030_pct, 1)} %"
        period="10 µg/m³-tik gorako estazioren bat duen udalerri batean bizi da {kpi_pob[0]?.anio}. urtean ({formatNumber(kpi_pob[0]?.pm25_2030 / 1e6, 1)} milioi). Egileen kalkulua"
        direction="positive-down"
        source="EEA eta INE"
        sparklineData={serie_pob_pm25.map(d => ({...d, y: d.poblacion_sobre_pct}))}
    />
    <KpiCard
        title="PM2,5ei egotz dakizkiekeen heriotzak"
        value={salud_es[0]?.muertes_por_100k_hab}
        formattedValue="{formatNumber(salud_es[0]?.muertes_por_100k_hab, 0)} 100.000 biztanleko"
        period="{formatNumber(salud_es[0]?.muertes, 0)} heriotza {salud_es[0]?.anio}. urtean, OMEren gidalerroaren gainetik · EB-27: {formatNumber(salud_es[0]?.ue_100k, 0)}"
        direction="positive-down"
        source="EEA"
        sparklineData={serie_salud_es.map(d => ({...d, y: d.muertes_por_100k_hab}))}
    />
</Grid>

## Hobetu al da airea?

Mota bakoitzeko estazioen urteko batez bestekoa. **Trafiko**-estazioak zirkulazio handiko kaleen ondoan daude; **hondo**-estazioek biztanle gehienek arnasten duten airea neurtzen dute, iturri jakin batetik urrun. Sarea aldatu egiten da urteekin (urtero PM2,5 estazio gehiago daude); beraz, puntu bakoitza urte horretan neurtu zuten estazioen batez bestekoa da. EEAk ez du Espainiako 2020ko daturik: urte hori falta da estazioen serie guztietan.

```sql opciones_contaminante
SELECT * FROM (VALUES ('NO2', 'Dióxido de nitrógeno (NO₂)', 1), ('PM2.5', 'Partículas finas (PM2,5)', 2), ('PM10', 'Partículas (PM10)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_contaminante} name=contaminante value=contaminante label=nombre order=orden title="Kutsatzailea" defaultValue="NO2" />

```sql evolucion
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, grupo_estaciones, media_ugm3, n_estaciones
FROM mother.aire_espana_anual
WHERE contaminante = '${inputs.contaminante.value}'
  AND grupo_estaciones IN ('Tráfico urbano', 'Fondo urbano', 'Fondo suburbano', 'Fondo rural', 'Industrial')
  AND anio >= 2001
  AND n_estaciones >= 3
ORDER BY anio, grupo_estaciones
```

```sql umbrales_sel
SELECT
    max(valor) FILTER (WHERE umbral = 'Límite vigente') AS vigente,
    max(valor) FILTER (WHERE umbral = 'Límite UE 2030') AS ue2030,
    max(valor) FILTER (WHERE umbral = 'Guía OMS 2021') AS oms
FROM (VALUES ('NO2', 'Límite vigente', 40), ('NO2', 'Límite UE 2030', 20), ('NO2', 'Guía OMS 2021', 10),
             ('PM10', 'Límite vigente', 40), ('PM10', 'Límite UE 2030', 20), ('PM10', 'Guía OMS 2021', 15),
             ('PM2.5', 'Límite vigente', 25), ('PM2.5', 'Límite UE 2030', 10), ('PM2.5', 'Guía OMS 2021', 5)) t(contaminante, umbral, valor)
WHERE contaminante = '${inputs.contaminante.value}'
```

<LineChart
    data={evolucion}
    x=año
    y=media_ugm3
    series=grupo_estaciones
    yFmt='0.0'
    yAxisTitle="µg/m³ (urteko batez bestekoa)"
    title="Urteko batez besteko kontzentrazioa estazio motaren arabera"
    colorPalette={['#dc2626', '#2563eb', '#60a5fa', '#16a34a', '#a16207']}
>
    <ReferenceLine y={umbrales_sel[0]?.vigente} label="Indarreko muga" color="#6b7280" />
    <ReferenceLine y={umbrales_sel[0]?.ue2030} label="EBko muga 2030" color="#f97316" />
    <ReferenceLine y={umbrales_sel[0]?.oms} label="OMEren gidalerroa 2021" color="#16a34a" />
</LineChart>

```sql bajada
SELECT
    max(media_ugm3) FILTER (WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio = 2005) AS no2_traf_2005,
    max(media_ugm3) FILTER (WHERE contaminante = 'NO2' AND grupo_estaciones = 'Tráfico urbano' AND anio = (SELECT max(anio) FROM mother.aire_espana_anual)) AS no2_traf_ult,
    max(media_ugm3) FILTER (WHERE contaminante = 'PM10' AND grupo_estaciones = 'Todas' AND anio = 2005) AS pm10_2005,
    max(media_ugm3) FILTER (WHERE contaminante = 'PM10' AND grupo_estaciones = 'Todas' AND anio = (SELECT max(anio) FROM mother.aire_espana_anual)) AS pm10_ult
FROM mother.aire_espana_anual
```

Hiriko trafiko-estazioetan, NO₂ 2005eko {formatNumber(bajada[0]?.no2_traf_2005, 1)} µg/m³-ko batez bestekotik {ult[0]?.anio}. urteko {formatNumber(bajada[0]?.no2_traf_ult, 1)}era jaitsi da; estazio guztietako PM10ak, {formatNumber(bajada[0]?.pm10_2005, 1)}etik {formatNumber(bajada[0]?.pm10_ult, 1)} µg/m³-ra. Espainiako PM10 eta PM2,5ek Saharako hautsa barne hartzen dute, eta urte eta eremu batzuetan (Kanariak, hego-ekialdea) asko igotzen du batez bestekoa.

## Zenbat estaziok gainditzen dituzte mugak?

Urteko batez bestekoak atalase bakoitza gainditzen duen estazioen ehunekoa. Indarreko mugaren gainetik dagoen estazio batek airearen kalitate-plan bat onartzera behartzen du administrazio arduraduna; 2030eko mugekin, langa erdira edo gehiago jaisten da.

```sql estaciones_sobre
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, umbral, estaciones_sobre_pct, n_estaciones_sobre, n_estaciones
FROM mother.aire_umbral_poblacion
WHERE contaminante = '${inputs.contaminante.value}' AND anio >= 2001
ORDER BY anio, orden
```

<LineChart
    data={estaciones_sobre}
    x=año
    y=estaciones_sobre_pct
    series=umbral
    yFmt='0'
    yAxisTitle="estazioen %"
    title="Atalase bakoitzaren gainetik dauden estazioak"
    colorPalette={['#16a34a', '#f97316', '#6b7280']}
/>

{kpi_pob[0]?.anio}. urtean, {kpi_pob[0]?.no2_vig_est} estaziok gainditu zuten NO₂aren indarreko muga, {kpi_pob[0]?.pm10_vig_est}k PM10ena eta {kpi_pob[0]?.pm25_vig_est}k PM2,5ena. Egungo legearekin geratzen den arazoa **ozonoa** da: {kpi_pob[0]?.o3_est} estaziotatik {kpi_pob[0]?.o3_vig_est}k gainditu zuten helburu-balioa (urtean 25 egun baino gehiago 120 µg/m³-tik gorako zortzi orduko gehienekoarekin, hiru urteko batez bestekoan). Inork ez du ozonoa zuzenean isurtzen: eguzkiarekin sortzen da NO₂tik eta konposatu organiko lurrunkorretatik abiatuta, eta handiagoa da udan eta hirigunetatik urrun.

```sql ozono
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, umbral, estaciones_sobre_pct
FROM mother.aire_umbral_poblacion
WHERE contaminante = 'O3'
ORDER BY anio, orden
```

<LineChart
    data={ozono}
    x=año
    y=estaciones_sobre_pct
    series=umbral
    yFmt='0'
    yAxisTitle="estazioen %"
    title="Ozonoa: helburu-balioaren gainetik dauden estazioak"
    colorPalette={['#f97316', '#6b7280']}
/>

## Zenbat jende bizi da mugen gainetiko airearekin?

Egileen kalkulua: atalase bakoitzaren gainetik **gutxienez estazio bat** duten udalerrietako biztanleria, Espainiako biztanleriaren ehuneko gisa (INEren erroldatik). Goi-muga bat da: udalerri osoak ez du arnasten bere estaziorik txarrenak neurtzen duena, eta estaziorik gabeko udalerriez ez da ezer jakiten (NO₂ estazioa duten udalerriek biztanleriaren % {formatNumber(kpi_pob[0]?.no2_cubierta_pct, 0)} biltzen dute, eta PM2,5ekoek % {formatNumber(kpi_pob[0]?.pm25_cubierta_pct, 0)}). Metodoa amaierako oharretan azaltzen da.

```sql pob_sel
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año, umbral, poblacion_sobre_pct, poblacion_sobre, n_municipios_sobre
FROM mother.aire_umbral_poblacion
WHERE contaminante = '${inputs.contaminante.value}' AND anio >= 2005
ORDER BY anio, orden
```

<LineChart
    data={pob_sel}
    x=año
    y=poblacion_sobre_pct
    series=umbral
    yFmt='0'
    yAxisTitle="Espainiako biztanleriaren %"
    title="Atalase bakoitzaren gainetik estazioren bat duten udalerrietako biztanleria"
    colorPalette={['#16a34a', '#f97316', '#6b7280']}
/>

{kpi_pob[0]?.anio}. urtean, biztanleriaren % {formatNumber(kpi_pob[0]?.no2_2030_pct, 1)} ({formatNumber(kpi_pob[0]?.no2_2030 / 1e6, 1)} milioi pertsona) 2030eko NO₂ mugaren gainetik estazioren bat zuen udalerri batean bizi zen, eta % {formatNumber(kpi_pob[0]?.pm25_2030_pct, 1)} PM2,5ekoaren gainetik zegoen batean. OMEren gidalerroekin, zifrak % {formatNumber(kpi_pob[0]?.no2_oms_pct, 0)}ra eta % {formatNumber(kpi_pob[0]?.pm25_oms_pct, 0)}ra igotzen dira: PM2,5 neurtzen duten ia udalerri guztiek gainditzen dituzte OMEk gomendatzen dituen 5 µg/m³.

## Estazioen mapa

```sql opciones_mapa
SELECT * FROM (VALUES ('NO2', 'Dióxido de nitrógeno (NO₂)', 1), ('PM2.5', 'Partículas finas (PM2,5)', 2), ('PM10', 'Partículas (PM10)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_mapa} name=contaminante_mapa value=contaminante label=nombre order=orden title="Maparen kutsatzailea" defaultValue="NO2" />

```sql mapa
-- Un punto de cada nivel primero (en orden) para fijar los colores de la leyenda;
-- luego el resto, de menos a más concentración para que las peores queden encima.
SELECT *
FROM (
    SELECT
        estacion, municipio, provincia, tipo_estacion, zona, lat, lon, media_ugm3,
        CAST(anio AS INTEGER) AS anio,
        CASE
            WHEN supera_limite_vigente THEN 'Por encima del límite vigente'
            WHEN supera_limite_2030 THEN 'Por encima del límite de 2030'
            WHEN supera_guia_oms THEN 'Por encima de la guía de la OMS'
            ELSE 'Dentro de la guía de la OMS'
        END AS nivel,
        CASE
            WHEN supera_limite_vigente THEN 4
            WHEN supera_limite_2030 THEN 3
            WHEN supera_guia_oms THEN 2
            ELSE 1
        END AS nivel_orden,
        row_number() OVER (PARTITION BY CASE WHEN supera_limite_vigente THEN 4 WHEN supera_limite_2030 THEN 3 WHEN supera_guia_oms THEN 2 ELSE 1 END ORDER BY media_ugm3 DESC) = 1 AS primera
    FROM mother.aire_estaciones_anual
    WHERE contaminante = '${inputs.contaminante_mapa.value}'
      AND media_ugm3 IS NOT NULL
      AND lat IS NOT NULL
      AND anio = (SELECT max(anio) FROM mother.aire_estaciones_anual WHERE contaminante = '${inputs.contaminante_mapa.value}')
)
ORDER BY primera DESC, CASE WHEN primera THEN nivel_orden END, media_ugm3
```

```sql colores_mapa
SELECT DISTINCT nivel, nivel_orden,
    CASE nivel_orden WHEN 1 THEN '#16a34a' WHEN 2 THEN '#facc15' WHEN 3 THEN '#f97316' ELSE '#991b1b' END AS color
FROM ${mapa}
ORDER BY nivel_orden
```

<MapaEspana
    data={mapa}
    lat=lat
    long=lon
    value=nivel
    legendType=categorical
    colorPalette={colores_mapa?.length ? colores_mapa.map(d => d.color) : ['#16a34a', '#facc15', '#f97316', '#991b1b']}
    maxSize={6}
    opacity={0.85}
    pointName=estacion
    height={600}
    tooltip={[
        {id: 'estacion', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'municipio', title: 'Udalerria'},
        {id: 'tipo_estacion', title: 'Mota'},
        {id: 'zona', title: 'Eremua'},
        {id: 'media_ugm3', title: 'Urteko batez bestekoa (µg/m³)', fmt: 'num1'},
        {id: 'anio', title: 'Urtea', fmt: '0'}
    ]}
/>

<p class="text-xs text-gray-500">Puntu bakoitza estazio bat da, datuak dituen azken urteko batez bestekoarekin. Berdea: OMEren gidalerroaren azpitik; horia: OMEren gidalerroaren eta 2030eko mugaren artean; laranja: 2030eko mugaren eta indarrekoaren artean; granatea: indarreko mugaren gainetik.</p>

## Hiri handiak

Estazioak dituzten 100.000 biztanletik gorako udalerriak, datuak dituen azken urtean: beren estazioen batez bestekoa eta beren **estaziorik txarrena**, legea betetzeko kontuan hartzen dena (muga neurketa-puntu bakoitzean aplikatzen da).

```sql ciudades
SELECT
    n.municipio,
    n.provincia,
    n.poblacion,
    n.n_estaciones AS est_no2,
    n.media_ugm3 AS no2_media,
    n.max_ugm3 AS no2_peor,
    n.estacion_peor AS no2_estacion_peor,
    p.media_ugm3 AS pm25_media,
    p.max_ugm3 AS pm25_peor,
    p.estacion_peor AS pm25_estacion_peor,
    CAST(n.anio AS INTEGER) AS anio
FROM mother.aire_municipios n
LEFT JOIN mother.aire_municipios p
    ON p.cod_mun = n.cod_mun AND p.anio = n.anio AND p.contaminante = 'PM2.5'
WHERE n.contaminante = 'NO2'
  AND n.anio = (SELECT max(anio) FROM mother.aire_municipios)
  AND n.poblacion >= 100000
ORDER BY n.max_ugm3 DESC
```

<DataTable data={ciudades} search=true rows=15>
    <Column id=municipio title="Udalerria" />
    <Column id=provincia title="Probintzia" />
    <Column id=no2_peor title="NO₂ estaziorik txarrena" fmt="num1" contentType=colorscale colorScale={['#dcfce7', '#fef08a', '#dc2626']} colorMin={5} colorMax={40} />
    <Column id=no2_estacion_peor title="Estazioa" />
    <Column id=no2_media title="NO₂ batez bestekoa" fmt="num1" />
    <Column id=pm25_peor title="PM2,5 estaziorik txarrena" fmt="num1" contentType=colorscale colorScale={['#dcfce7', '#fef08a', '#dc2626']} colorMin={3} colorMax={20} />
    <Column id=pm25_media title="PM2,5 batez bestekoa" fmt="num1" />
    <Column id=est_no2 title="NO₂ estazioak" fmt="num0" />
    <Column id=poblacion title="Biztanleria" fmt="num0" />
</DataTable>

### Madril eta Bartzelona: trafiko-estazioak

```sql mad_bcn
SELECT
    CAST(CAST(anio AS INTEGER) AS VARCHAR) AS año,
    municipio,
    round(avg(media_ugm3), 1) AS media_trafico,
    max(media_ugm3) AS peor_trafico
FROM mother.aire_estaciones_anual
WHERE cod_mun IN ('28079', '08019') AND contaminante = 'NO2' AND tipo_estacion = 'Tráfico' AND anio >= 2001
GROUP BY anio, municipio
ORDER BY anio, municipio
```

```sql mad_bcn_ult
SELECT
    municipio,
    CAST(max(anio) AS INTEGER) AS anio,
    arg_max(peor, anio) AS peor,
    max(peor) FILTER (WHERE anio = 2010) AS peor_2010
FROM (
    SELECT anio, municipio, max(media_ugm3) AS peor
    FROM mother.aire_estaciones_anual
    WHERE cod_mun IN ('28079', '08019') AND contaminante = 'NO2' AND tipo_estacion = 'Tráfico'
    GROUP BY anio, municipio
)
GROUP BY municipio
ORDER BY municipio
```

Bi hiri populatuenek NO₂aren urteko muga (40 µg/m³) gainditu zuten beren trafiko-estazioetan bi hamarkadaz, eta horrek eraman zuen Europako Batzordea Espainia EBko Justizia Auzitegiaren aurrean salatzera (2022ko abenduaren 22ko epaia, C-125/20 auzia). {mad_bcn_ult[0]?.municipio}ko trafiko-estaziorik txarrenak {formatNumber(mad_bcn_ult[0]?.peor_2010, 0)} µg/m³ markatu zituen 2010ean eta {formatNumber(mad_bcn_ult[0]?.peor, 0)} {mad_bcn_ult[0]?.anio}. urtean; {mad_bcn_ult[1]?.municipio}koak, {formatNumber(mad_bcn_ult[1]?.peor_2010, 0)} eta {formatNumber(mad_bcn_ult[1]?.peor, 0)}.

<LineChart
    data={mad_bcn}
    x=año
    y=peor_trafico
    series=municipio
    yFmt='0'
    yAxisTitle="µg/m³ (urteko batez bestekoa)"
    title="NO₂ Madrilgo eta Bartzelonako trafiko-estaziorik txarrenean"
    colorPalette={['#2563eb', '#dc2626']}
>
    <ReferenceLine y=40 label="Indarreko muga" color="#6b7280" />
    <ReferenceLine y=20 label="EBko muga 2030" color="#f97316" />
</LineChart>

## Noiz beteko du hiri bakoitzak 2030eko muga?

Egileen kalkulua, **hurbilketa**: udalerri bakoitzeko estaziorik txarrenaren azken hamar urteetako joera-zuzena marrazten da, eta zein urtetan jaitsiko litzatekeen 2030eko mugaren azpitik kalkulatzen da (NO₂ 20 µg/m³, PM2,5 10 µg/m³). «Atzerapen-urteak» 2030ekiko aldea dira (negatiboak: lehenago iritsiko litzateke). Kontzentrazioak ez dira lerro zuzenean jaisten: urte bakoitzeko eguraldiaren eta neurrien araberakoak dira (emisio txikiko eremuak, auto-parkearen berritzea); beraz, erritmoaren adierazle bat da, ez aurreikuspen bat.

```sql retraso_resumen
SELECT
    contaminante,
    count(*) AS municipios,
    count(*) FILTER (WHERE situacion = 'Ya cumple') AS ya_cumple,
    count(*) FILTER (WHERE situacion = 'Cumpliría a tiempo') AS a_tiempo,
    count(*) FILTER (WHERE situacion = 'Llegaría tarde') AS tarde,
    count(*) FILTER (WHERE situacion IN ('Sin tendencia a la baja', 'Sin serie suficiente')) AS sin_tendencia
FROM mother.aire_ciudades_retraso
WHERE poblacion >= 100000
GROUP BY contaminante
ORDER BY contaminante
```

NO₂ neurtzen duten 100.000 biztanletik gorako {retraso_resumen[0]?.municipios} udalerrietatik, {retraso_resumen[0]?.ya_cumple} jada 2030eko mugaren azpitik daude beren estazio guztietan, {retraso_resumen[0]?.a_tiempo} garaiz iritsiko lirateke egungo erritmoan eta {retraso_resumen[0]?.tarde} berandu iritsiko lirateke. PM2,5ekin ({retraso_resumen[1]?.municipios} udalerri), {retraso_resumen[1]?.ya_cumple}k jada betetzen dute, {retraso_resumen[1]?.a_tiempo} garaiz iritsiko lirateke, {retraso_resumen[1]?.tarde} berandu iritsiko lirateke eta {retraso_resumen[1]?.sin_tendencia}k ez dute beheranzko joera argirik edo ez dute serie nahikorik.

```sql retraso
SELECT
    municipio,
    provincia,
    contaminante,
    valor_ultimo,
    estacion_peor,
    CAST(anio_ultimo AS INTEGER) AS anio_ultimo,
    pendiente_anual,
    anio_cumple,
    retraso_anios,
    situacion,
    poblacion
FROM mother.aire_ciudades_retraso
WHERE poblacion >= 100000
ORDER BY contaminante, CASE situacion WHEN 'Llegaría tarde' THEN 1 WHEN 'Sin tendencia a la baja' THEN 2 WHEN 'Sin serie suficiente' THEN 3 WHEN 'Cumpliría a tiempo' THEN 4 ELSE 5 END, retraso_anios DESC NULLS LAST, valor_ultimo DESC
```

<DataTable data={retraso} search=true rows=15>
    <Column id=municipio title="Udalerria" />
    <Column id=contaminante title="Kutsatzailea" />
    <Column id=valor_ultimo title="Estaziorik txarrena (µg/m³)" fmt="num1" />
    <Column id=estacion_peor title="Estazioa" />
    <Column id=pendiente_anual title="Joera (µg/m³ urteko)" fmt="num2" />
    <Column id=anio_cumple title="Beteko lukeen urtea" fmt="0" />
    <Column id=retraso_anios title="Atzerapen-urteak" fmt="num0" contentType=delta downIsGood=true />
    <Column id=situacion title="Egoera" />
</DataTable>

## Espainia Europaren aurrean

Herrialdeen arteko alderaketak EEAk bere mapekin (estazioak eta ereduak) kalkulatzen duen **biztanleriaren arabera haztatutako batez besteko kontzentrazioa** erabiltzen du: biztanle bakoitzak batez beste arnasten duena, ez estazio batek neurtzen duena.

```sql paises_serie
SELECT anio, pais, conc_ponderada_ugm3
FROM mother.aire_salud_paises
WHERE contaminante = 'PM2.5' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

<LineChart
    data={paises_serie}
    x=anio
    y=conc_ponderada_ugm3
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="µg/m³ biztanleriaren arabera haztatuta"
    title="PM2,5: biztanleriaren arabera haztatutako batez besteko kontzentrazioa"
>
    <ReferenceLine y=10 label="EBko muga 2030" color="#f97316" />
    <ReferenceLine y=5 label="OMEren gidalerroa 2021" color="#16a34a" />
</LineChart>

```sql paises_no2
SELECT anio, pais, conc_ponderada_ugm3
FROM mother.aire_salud_paises
WHERE contaminante = 'NO2' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

<LineChart
    data={paises_no2}
    x=anio
    y=conc_ponderada_ugm3
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="µg/m³ biztanleriaren arabera haztatuta"
    title="NO₂: biztanleriaren arabera haztatutako batez besteko kontzentrazioa"
/>

```sql ciudades_ue
-- Capitales europeas y las cinco ciudades españolas más pobladas, último año
SELECT
    ciudad || CASE WHEN NOT es_espana THEN ' (' || pais || ')' ELSE '' END AS ciudad,
    conc_ponderada_ugm3,
    CASE WHEN es_espana THEN 'España' ELSE 'Otras capitales europeas' END AS grupo,
    CAST(anio AS INTEGER) AS anio
FROM mother.aire_ciudades_europa
WHERE contaminante = '${inputs.contaminante_ue.value}'
  AND anio = (SELECT max(anio) FROM mother.aire_ciudades_europa)
  AND (es_capital OR cod_mun IN ('28079', '08019', '46250', '41091', '50297'))
ORDER BY conc_ponderada_ugm3 DESC
```

```sql opciones_ue
SELECT * FROM (VALUES ('PM2.5', 'Partículas finas (PM2,5)', 1), ('NO2', 'Dióxido de nitrógeno (NO₂)', 2)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_ue} name=contaminante_ue value=contaminante label=nombre order=orden title="Kutsatzailea" defaultValue="PM2.5" />

<BarChart
    data={ciudades_ue}
    x=ciudad
    y=conc_ponderada_ugm3
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    yAxisTitle="µg/m³ biztanleriaren arabera haztatuta"
    title="Espainiako hiri handiak eta Europako hiriburuak {ciudades_ue[0]?.anio}. urtean"
    colorPalette={['#dc2626', '#94a3b8']}
/>

## Osasuna: kutsadurari egotz dakizkiokeen heriotzak

EEAk kalkulatzen du zenbat heriotza egotz dakizkiokeen OMEren gidalerroen gainetik PM2,5 eta NO₂ arnasteari (esposizio luzea, 30 urte edo gehiagoko pertsonak) eta ozono-gailurrei. Konfiantza-tarte zabaleko estimazio estatistikoak dira, ez kausa horrengatik ziurtatutako heriotzak, eta **ezin dira batu** kutsatzaileen artean, neurri batean gainjartzen direlako.

```sql salud_serie
SELECT anio, pais, muertes_por_100k_hab
FROM mother.aire_salud_paises
WHERE contaminante = '${inputs.contaminante_salud.value}' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020')
ORDER BY anio, pais
```

```sql opciones_salud
SELECT * FROM (VALUES ('PM2.5', 'Partículas finas (PM2,5)', 1), ('NO2', 'Dióxido de nitrógeno (NO₂)', 2), ('O3', 'Ozono (O₃)', 3)) t(contaminante, nombre, orden)
ORDER BY orden
```

<Dropdown data={opciones_salud} name=contaminante_salud value=contaminante label=nombre order=orden title="Kutsatzailea" defaultValue="PM2.5" />

<LineChart
    data={salud_serie}
    x=anio
    y=muertes_por_100k_hab
    series=pais
    xFmt='0'
    yFmt='0'
    yAxisTitle="heriotzak 100.000 biztanleko"
    title="Egotz daitezkeen heriotzak 100.000 biztanleko"
/>

```sql salud_resumen
SELECT
    CAST(anio AS INTEGER) AS anio,
    max(muertes) FILTER (WHERE contaminante = 'PM2.5') AS pm25,
    max(muertes_min) FILTER (WHERE contaminante = 'PM2.5') AS pm25_min,
    max(muertes_max) FILTER (WHERE contaminante = 'PM2.5') AS pm25_max,
    max(muertes) FILTER (WHERE contaminante = 'NO2') AS no2,
    max(muertes) FILTER (WHERE contaminante = 'O3') AS o3
FROM mother.aire_salud_paises
WHERE cod_pais = 'ES'
GROUP BY anio
ORDER BY anio DESC
LIMIT 1
```

{salud_resumen[0]?.anio}. urtean, EEAk {formatNumber(salud_resumen[0]?.pm25, 0)} heriotza egozten dizkie PM2,5ei Espainian ({formatNumber(salud_resumen[0]?.pm25_min, 0)} eta {formatNumber(salud_resumen[0]?.pm25_max, 0)} artean), 2005eko {formatNumber(salud_es[0]?.muertes_2005, 0)}en aldean; NO₂ari, {formatNumber(salud_resumen[0]?.no2, 0)}, eta ozonoari, {formatNumber(salud_resumen[0]?.o3, 0)}.

```sql provincias_salud
SELECT cod_prov, provincia, muertes_por_100k_hab, muertes, conc_ponderada_ugm3, CAST(anio AS INTEGER) AS anio
FROM mother.aire_salud_provincias
WHERE contaminante = '${inputs.contaminante_salud.value}'
  AND anio = (SELECT max(anio) FROM mother.aire_salud_provincias)
ORDER BY muertes_por_100k_hab DESC
```

<MapaEspana
    data={provincias_salud}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="muertes_por_100k_hab"
    valueFmt="num0"
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={460}
    title="Egotz daitezkeen heriotzak 100.000 biztanleko, {provincias_salud[0]?.anio}"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'muertes_por_100k_hab', title: '100.000 biztanleko', fmt: 'num0'},
        {id: 'muertes', title: 'Egotz daitezkeen heriotzak', fmt: 'num0'},
        {id: 'conc_ponderada_ugm3', title: 'Kontzentrazio haztatua (µg/m³)', fmt: 'num1'}
    ]}
/>

<p class="text-xs text-gray-500">EEAk ez du Kanarietako daturik ematen probintziaka. Ozonoan, esposizioa SOMO35 adierazlearekin neurtzen da eta ez da leihoan agertzen.</p>

## Nork kutsatzen du? Isurketak sektoreka

Espainian airera isurtzen den kutsatzaile bakoitzaren tonak, **kilo biztanleko**, Trantsizio Ekologikorako Ministerioak EBri jakinarazten dion inbentarioaren arabera. Nitrogeno oxidoak (NOx) batez ere trafikotik datoz; amoniakoa (NH₃), abeltzaintzatik eta ongarrietatik; sufre oxidoak (SOx), ikatz-zentraletatik eta findegietatik; metanoa ez diren konposatu organiko lurrunkorrak (KOLM), disolbatzaile eta pinturetatik. Guztiek laguntzen dute partikulak eta ozonoa sortzen.

```sql opciones_emis
SELECT DISTINCT cod_contaminante, contaminante,
    CASE cod_contaminante WHEN 'NOX' THEN 1 WHEN 'PM2_5' THEN 2 WHEN 'NH3' THEN 3 WHEN 'SOX' THEN 4 ELSE 5 END AS orden
FROM mother.aire_emisiones_sectores
ORDER BY orden
```

<Dropdown data={opciones_emis} name=emis value=cod_contaminante label=contaminante order=orden title="Kutsatzailea" defaultValue="NOX" />

```sql emis_sectores
SELECT anio, sector, kg_hab
FROM mother.aire_emisiones_sectores
WHERE cod_contaminante = '${inputs.emis.value}' AND anio >= 1990
ORDER BY anio, sector
```

<AreaChart
    data={emis_sectores}
    x=anio
    y=kg_hab
    series=sector
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="kg biztanleko"
    title="Isurketak sektoreka (kg biztanleko)"
/>

### Isurketa-sabaiak: betetzen al du Espainiak?

Isurketen sabai nazionalen Zuzentarauak (2016/2284) kutsatzaile bakoitza 2005ekiko ehuneko finko batean murriztera behartzen du Espainia, urtero 2020tik eta gehiago 2030etik.

```sql techos
SELECT
    contaminante,
    CAST(anio AS INTEGER) AS anio,
    kg_hab,
    var_2005_pct / 100.0 AS var_2005,
    compromiso_2020_pct / 100.0 AS compromiso_2020,
    compromiso_2030_pct / 100.0 AS compromiso_2030,
    CASE WHEN var_2005_pct <= compromiso_2030_pct THEN 'Ya cumple el de 2030'
         WHEN var_2005_pct <= compromiso_2020_pct THEN 'Cumple el de 2020; no aún el de 2030'
         ELSE 'No cumple el de 2020' END AS situacion
FROM mother.aire_emisiones_paises
WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM mother.aire_emisiones_paises WHERE cod_pais = 'ES')
ORDER BY var_2005_pct
```

<DataTable data={techos} search=false rows=10>
    <Column id=contaminante title="Kutsatzailea" />
    <Column id=kg_hab title="kg/hab" fmt="num1" />
    <Column id=var_2005 title="Aldaketa 2005etik" fmt="pct0" contentType=delta downIsGood=true />
    <Column id=compromiso_2020 title="Eskatua 2020-2029" fmt="pct0" />
    <Column id=compromiso_2030 title="Eskatua 2030etik" fmt="pct0" />
    <Column id=situacion title="Egoera" />
</DataTable>

```sql emis_paises
SELECT anio, pais, kg_hab
FROM mother.aire_emisiones_paises
WHERE cod_contaminante = '${inputs.emis.value}' AND cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND anio >= 1990
ORDER BY anio, pais
```

<LineChart
    data={emis_paises}
    x=anio
    y=kg_hab
    series=pais
    xFmt='0'
    yFmt='0.0'
    yAxisTitle="kg biztanleko"
    title="Isurketak biztanleko: Espainia eta Europa"
/>

Lotutakoak: [berotegi-efektuko gasen isurketak](/eu/energia-clima/emisiones), [mix elektrikoa](/eu/energia-clima/mix-electrico) eta [mugikortasuna](/eu/movilidad).

---

## Iturriak

- **Estazioko urteko estatistikak**: Ingurumenaren Europako Agentzia (EEA), [airearen kalitatearen estatistika-zerbitzua (AQ e-Reporting)](https://air.discomap.eea.europa.eu/arcgis/rest/services/AirQuality/AQ_Statistics_WM/MapServer), EEAk kalkulatuak Trantsizio Ekologikorako Ministerioak eta sare autonomiko eta udal-sareek jakinarazitako datu baliozkotuekin (2015etik), eta [AirBase](https://air.discomap.eea.europa.eu/arcgis/rest/services/Airbase), aurreko Europako datu-basea (2014ra arte). Datu baliozkoen % 75 gutxienez duten urteak soilik. EEAk ez du Espainiako 2020ko daturik argitaratzen. EEAren ikustailea: [Air Quality Statistics](https://www.eea.europa.eu/data-and-maps/dashboards/air-quality-statistics). CC BY 4.0 lizentzia.
- **Estazio bakoitzaren udalerria**: kode nazionalaren lehen bost zifrak udalerriaren INE kodea dira. **Biztanleria**: INEren etengabeko errolda.
- **Atalaseak**: 2008/50/EE Zuzentarauaren muga-balioak ([Real Decreto 102/2011](https://www.boe.es/eli/es/rd/2011/01/28/102/con)), [(EB) 2024/2881 Zuzentaraua](https://eur-lex.europa.eu/eli/dir/2024/2881/oj) 2030erako eta [OMEren 2021eko gidalerroak](https://www.who.int/publications/i/item/9789240034228).
- **Osasuna**: EEA, [airearen kutsaduraren gaixotasun-zama](https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.countries_and_nuts) herrialde eta NUTS3 eskualdeka eta [hiriko](https://discomap.eea.europa.eu/App/AQViewer/index.html?fqn=Airquality_Dissem.ebd.cities), OMEren 2021eko gidalerroen erreferentzia-agertokia; txostena [Harm to human health from air pollution](https://www.eea.europa.eu/en/analysis/publications/harm-to-human-health-from-air-pollution). 100.000 biztanleko tasak Eurostaten (herrialdeak) eta INEren (probintziak) biztanleriarekin.
- **Isurketak**: Eurostat [env_air_emis](https://ec.europa.eu/eurostat/databrowser/view/env_air_emis/default/table) (MITECOren kutsatzaile atmosferikoen inbentarioa). Murrizketa-konpromisoak: [Directiva (UE) 2016/2284](https://eur-lex.europa.eu/eli/dir/2016/2284/oj) y [Real Decreto 818/2018](https://www.boe.es/eli/es/rd/2018/07/06/818).
- **Egileen kalkulua**: atalase bakoitzaren gainetik dauden udalerrietako biztanleria eta hiri bakoitzaren atzerapen-urteak 2030eko mugarekiko; metodoa, salbuespenak eta mugak hemen: `docs/elaboracion-propia/aire.md`.

<LastRefreshed prefix="Datuen azken sinkronizazioa" />
