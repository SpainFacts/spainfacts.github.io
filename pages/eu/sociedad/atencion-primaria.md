---
title: Lehen mailako arreta, larrialdiak eta osasun-profesionalak
description: "Osasun publikoaren sarrera-atea: zenbat denbora behar den familia-medikuarekin hitzordua lortzeko, zenbat mediku eta erizain dauden osasun-zentroetan, egunean zenbat kontsulta artatzen dituen mediku bakoitzak, larrialdiak, lehen mailako arretan eta farmazian egindako gastua erkidegoka, erretiratzen diren medikuak eta BAME (MIR) plazak, Europarekin alderatuta."
i18n_origen: 0d1e46ae4067
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql ap_es
SELECT
    CAST(anio AS INTEGER) AS anio,
    medicos_ap_por_1000_asig, enfermeras_ap_por_1000_asig, enfermeras_por_medico_ap,
    consultas_medicina_por_hab, consultas_enfermeria_por_hab,
    urgencias_ap_por_1000_hab, urgencias_hosp_por_1000_hab,
    cita_24_48h_pct, valoracion_ap_pct, valoracion_ae_pct, satisfaccion_sistema,
    consultas_por_medico_dia
FROM mother.primaria_ccaa
WHERE cod_ccaa = '00'
ORDER BY anio
```

```sql ap_ultimo
SELECT
    (SELECT max(anio) FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL) AS anio_cita,
    (SELECT cita_24_48h_pct FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS cita,
    (SELECT cita_24_48h_pct FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL ORDER BY anio LIMIT 1) AS cita_ini,
    (SELECT min(anio) FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL) AS anio_cita_ini,
    (SELECT valoracion_ap_pct FROM ${ap_es} WHERE valoracion_ap_pct IS NOT NULL ORDER BY anio DESC LIMIT 1) AS valoracion_ap,
    (SELECT satisfaccion_sistema FROM ${ap_es} WHERE satisfaccion_sistema IS NOT NULL ORDER BY anio DESC LIMIT 1) AS satisfaccion,
    (SELECT max(anio) FROM ${ap_es} WHERE consultas_por_medico_dia IS NOT NULL) AS anio_presion,
    (SELECT consultas_por_medico_dia FROM ${ap_es} WHERE consultas_por_medico_dia IS NOT NULL ORDER BY anio DESC LIMIT 1) AS presion,
    (SELECT medicos_ap_por_1000_asig FROM ${ap_es} WHERE medicos_ap_por_1000_asig IS NOT NULL ORDER BY anio DESC LIMIT 1) AS medicos,
    (SELECT enfermeras_ap_por_1000_asig FROM ${ap_es} WHERE enfermeras_ap_por_1000_asig IS NOT NULL ORDER BY anio DESC LIMIT 1) AS enfermeras,
    (SELECT medicos_ap_por_1000_asig FROM ${ap_es} WHERE anio = 2004) AS medicos_2004,
    (SELECT max(anio) FROM ${ap_es} WHERE consultas_medicina_por_hab IS NOT NULL) AS anio_consultas,
    (SELECT consultas_medicina_por_hab FROM ${ap_es} WHERE consultas_medicina_por_hab IS NOT NULL ORDER BY anio DESC LIMIT 1) AS consultas_med,
    (SELECT consultas_enfermeria_por_hab FROM ${ap_es} WHERE consultas_enfermeria_por_hab IS NOT NULL ORDER BY anio DESC LIMIT 1) AS consultas_enf,
    (SELECT consultas_medicina_por_hab FROM ${ap_es} WHERE anio = 2007) AS consultas_med_2007,
    (SELECT max(anio) FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL) AS anio_urg,
    (SELECT urgencias_hosp_por_1000_hab FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL ORDER BY anio DESC LIMIT 1) AS urg_hosp,
    (SELECT urgencias_ap_por_1000_hab FROM ${ap_es} WHERE anio = (SELECT max(anio) FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL)) AS urg_ap,
    (SELECT urgencias_hosp_por_1000_hab FROM ${ap_es} WHERE anio = 2004) AS urg_hosp_2004
```

```sql cita_serie
SELECT anio, cita_24_48h_pct FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL ORDER BY anio
```

```sql presion_serie
SELECT anio, consultas_por_medico_dia FROM ${ap_es} WHERE consultas_por_medico_dia IS NOT NULL ORDER BY anio
```

```sql gasto_es
SELECT
    CAST(anio AS INTEGER) AS anio, provisional, gasto_ap_eur_hab_real, gasto_farmacia_eur_hab_real,
    gasto_hospital_eur_hab_real, gasto_total_eur_hab_real, ap_pct, farmacia_pct, hospital_pct,
    gasto_ap_meur, anio_base,
    CASE WHEN provisional THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (provisional)' ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_txt
FROM mother.primaria_gasto_ccaa
WHERE cod_ccaa = '00'
ORDER BY anio
```

```sql gasto_ultimo
SELECT
    u.anio, u.provisional, u.gasto_ap_eur_hab_real, u.ap_pct, u.farmacia_pct, u.hospital_pct,
    u.gasto_farmacia_eur_hab_real, u.gasto_ap_meur, u.anio_base,
    i.anio AS anio_ini, i.ap_pct AS ap_pct_ini, i.farmacia_pct AS farmacia_pct_ini, i.hospital_pct AS hospital_pct_ini,
    i.gasto_ap_eur_hab_real AS gasto_ap_ini,
    25 - u.ap_pct AS distancia_25
FROM ${gasto_es} u, ${gasto_es} i
WHERE u.anio = (SELECT max(anio) FROM ${gasto_es}) AND i.anio = (SELECT min(anio) FROM ${gasto_es})
```

```sql colegiados_es
SELECT anio, nombre, medicos, de_55_64, de_65_69, de_70_mas, menores_35, de_55_mas_pct, de_65_mas_pct, relevo_por_100, medicos_por_100k_hab, mujeres_pct
FROM mother.primaria_colegiados
WHERE nivel = 'pais' AND anio = (SELECT max(anio) FROM mother.primaria_colegiados)
```

# 🏥 Lehen mailako arreta, larrialdiak eta osasun-profesionalak

Osasun-zentroa da osasun publikoaren sarrera-atea: bertan artatzen dira kontsulta gehienak, eta handik bideratzen dira gaixoak espezialistarengana eta ospitalera. Orrialde honek Osasun Ministerioak, INEk eta Eurostatek argitaratzen dutena biltzen du: zenbat denbora behar den familia-medikua ikusteko, zenbat profesional dauden, zenbat lan egiten duten, zenbat gastatzen den eta nork ordezkatuko dituen erretiratzen diren medikuak. Espezialistaren eta ebakuntzen itxaron-zerrendak [Osasuna](/eu/sociedad/salud#itxaron-zerrendak) orrian daude; osasun pribatua, [Publikoa eta pribatua](/eu/sociedad/publico-privado#osasuna) orrian.

<Grid cols=3>
    <KpiCard
        title="Familia-medikuarekin hitzordua 24-48 ordutan"
        value={ap_ultimo[0]?.cita}
        formattedValue="{formatNumber(ap_ultimo[0]?.cita, 1)} %"
        period="hitzordua eskatu zutenek egun berean edo hurrengoan lortu zuten · {ap_ultimo[0]?.anio_cita}"
        direction="positive-up"
        source="Osasun Barometroa"
        sparklineData={cita_serie.map(d => ({...d, y: d.cita_24_48h_pct}))}
    />
    <KpiCard
        title="Kontsultak familia-mediku eta eguneko"
        value={ap_ultimo[0]?.presion}
        formattedValue="{formatNumber(ap_ultimo[0]?.presion, 1)}"
        period="kontsultak mediku eta lanegun bakoitzeko, {ap_ultimo[0]?.anio_presion}. urtean · lan propioa"
        source="Osasun Ministerioa (SIAP)"
        sparklineData={presion_serie.map(d => ({...d, y: d.consultas_por_medico_dia}))}
    />
    <KpiCard
        title="Lehen mailako arretako gastua"
        value={gasto_ultimo[0]?.gasto_ap_eur_hab_real}
        formattedValue="{formatNumber(gasto_ultimo[0]?.gasto_ap_eur_hab_real, 0)} € biztanleko"
        period="erkidegoen osasun-gastuaren % {formatNumber(gasto_ultimo[0]?.ap_pct, 1)}, {gasto_ultimo[0]?.anio}. urtean · {gasto_ultimo[0]?.anio_base}ko euroak"
        source="Osasun Ministerioa (EGSP)"
        sparklineData={gasto_es.map(d => ({...d, y: d.gasto_ap_eur_hab_real}))}
    />
    <KpiCard
        title="Lehen mailako arretako medikuak"
        value={ap_ultimo[0]?.medicos}
        formattedValue="{formatNumber(ap_ultimo[0]?.medicos, 2)} 1.000 biztanleko"
        period="familia-medikuak eta pediatrak esleitutako 1.000 pertsonako · {formatNumber(ap_ultimo[0]?.enfermeras, 2)} erizain"
        source="Osasun Ministerioa (SIAP)"
        sparklineData={ap_es.filter(d => d.medicos_ap_por_1000_asig != null).map(d => ({...d, y: d.medicos_ap_por_1000_asig}))}
    />
    <KpiCard
        title="Osasun publikoarekiko gogobetetasuna"
        value={ap_ultimo[0]?.satisfaccion}
        formattedValue="{formatNumber(ap_ultimo[0]?.satisfaccion, 2)} 10etik"
        period="% {formatNumber(ap_ultimo[0]?.valoracion_ap, 1)} ondo edo oso ondo baloratzen du bere familia-medikua"
        direction="positive-up"
        source="Osasun Barometroa"
        sparklineData={ap_es.filter(d => d.satisfaccion_sistema != null).map(d => ({...d, y: d.satisfaccion_sistema}))}
    />
    <KpiCard
        title="55 urte edo gehiagoko medikuak"
        value={colegiados_es[0]?.de_55_mas_pct}
        formattedValue="{formatNumber(colegiados_es[0]?.de_55_mas_pct, 1)} %"
        period="{colegiados_es[0]?.anio}. urteko {formatNumber(colegiados_es[0]?.medicos, 0)} mediku elkargokideetatik"
        source="INE"
    />
</Grid>

## Zenbat denbora behar da familia-medikua ikusteko?

Osasun Barometroak galdetzen die osasun publikoko familia-medikuarekin hitzordua eskatu zutenei noiz lortu zuten. {ap_ultimo[0]?.anio_cita}. urtean, % {formatNumber(ap_ultimo[0]?.cita, 1)}k egun berean edo hurrengo egunean lortu zuen; {ap_ultimo[0]?.anio_cita_ini}. urtean % {formatNumber(ap_ultimo[0]?.cita_ini, 1)} zen. Barometroa ez zen egin 2020an ez 2021ean.

```sql cita_bar
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, cita_24_48h_pct AS cita
FROM ${ap_es} WHERE cita_24_48h_pct IS NOT NULL ORDER BY anio
```

<BarChart
    data={cita_bar}
    x=anio_txt
    y=cita
    sort=false
    yFmt='0.0"%"'
    fillColor="#0f766e"
    yAxisTitle="hitzordua eskatu zutenen %"
    title="Familia-medikuarekin egun berean edo hurrengoan hitzordua lortu zutenak (%)"
/>

```sql cita_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.cita_24_48h_pct AS cita, p.valoracion_ap_pct AS valoracion, p.satisfaccion_sistema AS satisfaccion, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE cita_24_48h_pct IS NOT NULL)
ORDER BY cita DESC
```

```sql cita_extremos
SELECT
    arg_max(comunidad, cita) AS max_com, max(cita) AS max_cita,
    arg_min(comunidad, cita) AS min_com, min(cita) AS min_cita
FROM ${cita_ccaa}
```

<BarChart
    data={cita_ccaa}
    x=comunidad
    y=cita
    swapXY=true
    yFmt='0.0"%"'
    fillColor="#0f766e"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Familia-medikuarekin hitzordua 24-48 ordutan, erkidegoka ({cita_ccaa[0]?.anio}, %)"
/>

Erkidegoka, {cita_extremos[0]?.max_com}ko % {formatNumber(cita_extremos[0]?.max_cita, 1)}tik {cita_extremos[0]?.min_com}ko % {formatNumber(cita_extremos[0]?.min_cita, 1)}ra doa. Inkesta bat da: erkidego txikietan jende gutxik erantzuten du eta zifra urtetik urtera aldatzen da.

<DataTable data={cita_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=cita title="Hitzordua 24-48 ordutan (%)" fmt='0.0' contentType=bar barColor="#99f6e4" />
    <Column id=valoracion title="Familia-medikua ondo baloratzen du (%)" fmt='0.0' />
    <Column id=satisfaccion title="Osasun publikoarekiko gogobetetasuna (1-10)" fmt='0.00' />
</DataTable>

### Itxaron ezin dutenak

Eurostatek EB osoan galdetzen du ea azken urtean pertsonak behar zuen azterketa edo tratamendu mediko bat egin gabe geratu zen eta zergatik. Grafikoak itxaron-zerrendari egozten diotenen ehunekoa erakusten du.

```sql espera_ue
SELECT CAST(anio AS INTEGER) AS anio, cod_pais, pais, necesidades_no_cubiertas_espera_pct AS pct
FROM mother.primaria_europa
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND necesidades_no_cubiertas_espera_pct IS NOT NULL AND anio >= 2008
ORDER BY anio, pais
```

```sql espera_ue_ultimo
SELECT
    max(anio) AS anio,
    max(pct) FILTER (WHERE cod_pais = 'ES' AND anio = (SELECT max(anio) FROM ${espera_ue})) AS es,
    max(pct) FILTER (WHERE cod_pais = 'ES' AND anio = 2019) AS es_2019,
    max(pct) FILTER (WHERE cod_pais = 'EU27_2020' AND anio = (SELECT max(anio) FROM ${espera_ue})) AS ue
FROM ${espera_ue}
```

<LineChart
    data={espera_ue}
    x=anio
    y=pct
    series=pais
    xFmt="####"
    yFmt='0.0"%"'
    legend=true
    yAxisTitle="16 urte eta gehiagokoen %"
    title="Itxaron-zerrendagatik estali gabeko arreta medikoko beharrak (%)"
/>

<p class="text-xs text-gray-500">{espera_ue_ultimo[0]?.anio}. urtean, Espainiako 16 urtetik gorakoen % {formatNumber(espera_ue_ultimo[0]?.es, 1)}k esan zuen behar zuen azterketa mediko bat egin gabe geratu zela itxaron-zerrendagatik (% {formatNumber(espera_ue_ultimo[0]?.es_2019, 1)} 2019an; EBko batez bestekoa: % {formatNumber(espera_ue_ultimo[0]?.ue, 1)}). Bizi-baldintzen inkesta (EU-SILC), Eurostat hlth_silc_08. Edozein arreta mediko barne hartzen du, ez lehen mailakoa bakarrik.</p>

Ahal dutenen zati batek aseguru pribatu bat ordaintzen du: Osasun Barometroan, osasun-aseguru pribatua (indibiduala edo enpresakoa) duen biztanleria % {formatNumber(seguro_es[0]?.ini, 1)} izatetik ({seguro_es[0]?.anio_ini}) % {formatNumber(seguro_es[0]?.ult, 1)} izatera ({seguro_es[0]?.anio_ult}) igaro zen. Erkidegoz erkidegoko xehetasuna [Publikoa eta pribatua](/eu/sociedad/publico-privado#osasuna) orrian dago.

```sql seguro_es
SELECT
    min(anio) AS anio_ini, max(anio) AS anio_ult,
    arg_min(seguro_privado_pct, anio) AS ini, arg_max(seguro_privado_pct, anio) AS ult
FROM mother.sanidad_privada_seguros_barometro
WHERE cod_ccaa = '00'
```

## Zenbat mediku eta erizain daude osasun-zentroetan?

{ap_es.filter(d => d.medicos_ap_por_1000_asig != null).slice(-1)[0]?.anio}. urtean {formatNumber(ap_ultimo[0]?.medicos, 2)} familia-mediku eta pediatra zeuden osasun-txartela esleituta zuten 1.000 pertsonako, 2004an {formatNumber(ap_ultimo[0]?.medicos_2004, 2)} zeuden bitartean, eta {formatNumber(ap_ultimo[0]?.enfermeras, 2)} erizain. Hau da, {formatNumber(1000 / ap_ultimo[0]?.medicos, 0)} pertsona inguru lehen mailako arretako mediku bakoitzeko.

```sql personal_serie
SELECT anio, 'Médicos (familia y pediatría)' AS serie, medicos_ap_por_1000_asig AS valor FROM ${ap_es} WHERE medicos_ap_por_1000_asig IS NOT NULL
UNION ALL
SELECT anio, 'Enfermeras', enfermeras_ap_por_1000_asig FROM ${ap_es} WHERE enfermeras_ap_por_1000_asig IS NOT NULL
ORDER BY anio, serie
```

<LineChart
    data={personal_serie}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='0.00'
    legend=true
    colorPalette={['#1d4ed8', '#b45309']}
    yAxisTitle="esleitutako 1.000 pertsonako"
    title="Lehen mailako arretako medikuak eta erizainak esleitutako 1.000 pertsonako"
/>

```sql personal_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.medicos_ap_por_1000_asig AS medicos, p.enfermeras_ap_por_1000_asig AS enfermeras,
       p.enfermeras_por_medico_ap AS enf_medico, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE medicos_ap_por_1000_asig IS NOT NULL)
ORDER BY medicos DESC
```

<DataTable data={personal_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=medicos title="Medikuak esleitutako 1.000ko" fmt='0.00' contentType=bar barColor="#bfdbfe" />
    <Column id=enfermeras title="Erizainak esleitutako 1.000ko" fmt='0.00' contentType=bar barColor="#fde68a" />
    <Column id=enf_medico title="Erizainak mediku bakoitzeko" fmt='0.00' />
</DataTable>

<p class="text-xs text-gray-500">{personal_ccaa[0]?.anio}. urteko datuak. Lehen mailako arretako taldeetako familia-medikuak eta pediatrak, egoiliarrik eta larrialdietarako soilik diren plazarik gabe; biztanleria osasun-zentro bati esleitutako osasun-txartela duena da. Landa-biztanleria handia eta sakabanatua duten erkidegoek profesional gehiago behar dituzte biztanleko, kontsultategiak estaltzeko. 2020tik serie-haustura dago Katalunian, langileen datuak berrikusi zituelako.</p>

### Osasun-zentroak eta kontsultategiak

```sql centros_es
SELECT anio, centros_salud, consultorios, zonas_basicas, habitantes_por_zona_basica FROM mother.primaria_centros WHERE nivel = 'pais'
```

Osasun Ministerioaren {centros_es[0]?.anio}. urteko katalogoak {formatNumber(centros_es[0]?.centros_salud, 0)} osasun-zentro eta {formatNumber(centros_es[0]?.consultorios, 0)} tokiko kontsultategi zenbatzen ditu {formatNumber(centros_es[0]?.zonas_basicas, 0)} oinarrizko osasun-eremutan, {formatNumber(centros_es[0]?.habitantes_por_zona_basica, 0)} biztanle inguru eremu bakoitzeko. Kontsultategiak, txikiak eta ia beti herrietan, zentroen % {formatNumber(centros_es[0]?.consultorios / (centros_es[0]?.consultorios + centros_es[0]?.centros_salud) / 0.01, 0)} dira.

```sql centros_prov
SELECT c.cod AS cod_prov, c.nombre AS provincia, t.ruta, c.centros_salud, c.consultorios, c.consultorios_por_100k_hab, c.centros_salud_por_100k_hab
FROM mother.primaria_centros c
JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = c.cod
WHERE c.nivel = 'provincia'
ORDER BY c.consultorios_por_100k_hab DESC
```

<MapaEspana
    data={centros_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="consultorios_por_100k_hab"
    valueFmt='#,##0'
    link="ruta"
    colorPalette={['#f0fdfa', '#2dd4bf', '#115e59']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Osasun Ministerioa, INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'consultorios_por_100k_hab', title: 'Kontsultategiak 100.000 biztanleko', fmt: '#,##0'},
        {id: 'centros_salud_por_100k_hab', title: 'Osasun-zentroak 100.000 biztanleko', fmt: '#,##0.0'},
        {id: 'consultorios', title: 'Kontsultategiak', fmt: '#,##0'},
        {id: 'centros_salud', title: 'Osasun-zentroak', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Tokiko kontsultategiak 100.000 biztanleko, probintziaka ({centros_es[0]?.anio}). SNSko Lehen Mailako Arretako Zentroen Katalogoa; biztanleria INEren erroldatik.</p>

### Europarekin alderatuta

```sql europa_ultimo
SELECT
    e.pais,
    CASE WHEN e.cod_pais = 'ES' THEN 'España' WHEN e.cod_pais IN ('DE', 'FR', 'IT', 'PT') THEN 'Referencia' ELSE 'Otros países de la UE' END AS grupo,
    arg_max(e.generalistas_por_100k_hab, e.anio) FILTER (WHERE e.generalistas_por_100k_hab IS NOT NULL) AS generalistas,
    arg_max(e.enfermeras_por_medico, e.anio) FILTER (WHERE e.enfermeras_por_medico IS NOT NULL) AS enfermeras_por_medico,
    max(e.anio) FILTER (WHERE e.generalistas_por_100k_hab IS NOT NULL) AS anio_gen,
    max(e.anio) FILTER (WHERE e.enfermeras_por_medico IS NOT NULL) AS anio_enf
FROM mother.primaria_europa e
WHERE e.cod_pais <> 'EU27_2020' AND e.anio >= 2018
GROUP BY e.pais, e.cod_pais
```

```sql gen_paises
SELECT pais, grupo, generalistas, anio_gen FROM ${europa_ultimo} WHERE generalistas IS NOT NULL ORDER BY generalistas DESC
```

```sql enf_paises
SELECT pais, grupo, enfermeras_por_medico, anio_enf FROM ${europa_ultimo} WHERE enfermeras_por_medico IS NOT NULL ORDER BY enfermeras_por_medico DESC
```

```sql europa_es
SELECT
    max(generalistas) FILTER (WHERE pais = 'España') AS gen_es,
    max(anio_gen) FILTER (WHERE pais = 'España') AS anio_gen,
    max(enfermeras_por_medico) FILTER (WHERE pais = 'España') AS enf_es,
    max(anio_enf) FILTER (WHERE pais = 'España') AS anio_enf,
    count(*) FILTER (WHERE enfermeras_por_medico IS NOT NULL) AS n_enf,
    1 + count(*) FILTER (WHERE enfermeras_por_medico > (SELECT max(enfermeras_por_medico) FROM ${europa_ultimo} WHERE pais = 'España')) AS puesto_enf,
    count(*) FILTER (WHERE generalistas IS NOT NULL) AS n_gen,
    1 + count(*) FILTER (WHERE generalistas > (SELECT max(generalistas) FROM ${europa_ultimo} WHERE pais = 'España')) AS puesto_gen
FROM ${europa_ultimo}
```

100.000 biztanleko {formatNumber(europa_es[0]?.gen_es, 0)} mediku orokorrekin ({europa_es[0]?.anio_gen}), Espainia {europa_es[0]?.puesto_gen}. postuan dago datua duten EBko {europa_es[0]?.n_gen} herrialdeetatik. Erizaintzan, {formatNumber(europa_es[0]?.enf_es, 2)} erizain daude jardunean dagoen mediku bakoitzeko ({europa_es[0]?.anio_enf}), {europa_es[0]?.puesto_enf}. postua datua duten {europa_es[0]?.n_enf} herrialdeetatik.

<BarChart
    data={gen_paises}
    x=pais
    y=generalistas
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#b91c1c', '#1d4ed8', '#94a3b8']}
    yAxisTitle="100.000 biztanleko"
    title="Mediku orokorrak 100.000 biztanleko EBn (datua duen azken urtea)"
/>

<BarChart
    data={enf_paises}
    x=pais
    y=enfermeras_por_medico
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.00'
    colorPalette={['#b91c1c', '#1d4ed8', '#94a3b8']}
    yAxisTitle="erizainak mediku bakoitzeko"
    title="Erizainak jardunean dagoen mediku bakoitzeko EBn (datua duen azken urtea)"
/>

<p class="text-xs text-gray-500">Eurostat: mediku orokorrak (general practitioners) hlth_rs_physcat-etik eta jardunean dauden medikuak eta erizainak hlth_rs_prs2-tik. Herrialde bakoitzak bere erara sailkatzen ditu mediku orokorrak (herrialde batzuetan espezialitaterik gabeko medikuak ere sartzen dituzte), beraz alderaketak gutxi gorabeherakoak dira. Eurostatek ez du EBko batez bestekoa kalkulatzen adierazle hauetarako.</p>

## Zenbat kontsulta artatzen ditu mediku bakoitzak?

{ap_ultimo[0]?.anio_consultas}. urtean, osasun-zentro bati esleitutako pertsona bakoitzak batez beste {formatNumber(ap_ultimo[0]?.consultas_med, 1)} kontsulta izan zituen familia-medikuarekin edo pediatrarekin eta {formatNumber(ap_ultimo[0]?.consultas_enf, 1)} erizainarekin ({formatNumber(ap_ultimo[0]?.consultas_med_2007, 1)} kontsulta mediko 2007an). Datu horiekin SpainFactsek **laneko presioa** kalkulatzen du: lehen mailako arretako mediku bakoitzak lanegun batean batez beste zenbat kontsulta artatzen dituen. {ap_ultimo[0]?.anio_presion}. urtean {formatNumber(ap_ultimo[0]?.presion, 1)} ateratzen dira.

```sql consultas_serie
SELECT anio, 'Medicina (familia y pediatría)' AS serie, consultas_medicina_por_hab AS valor FROM ${ap_es} WHERE consultas_medicina_por_hab IS NOT NULL
UNION ALL
SELECT anio, 'Enfermería', consultas_enfermeria_por_hab FROM ${ap_es} WHERE consultas_enfermeria_por_hab IS NOT NULL
ORDER BY anio, serie
```

<LineChart
    data={consultas_serie}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='0.0'
    legend=true
    colorPalette={['#1d4ed8', '#b45309']}
    yAxisTitle="kontsultak pertsona eta urteko"
    title="Lehen mailako arretako kontsultak esleitutako pertsona eta urteko"
/>

```sql presion_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.consultas_por_medico_dia AS presion, p.consultas_medicina_por_hab AS consultas, p.medicos_ap_por_1000_asig AS medicos, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE consultas_por_medico_dia IS NOT NULL)
ORDER BY presion DESC
```

<BarChart
    data={presion_ccaa}
    x=comunidad
    y=presion
    swapXY=true
    yFmt='0.0'
    fillColor="#1d4ed8"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Kontsultak lehen mailako arretako mediku eta laneguneko, erkidegoka ({presion_ccaa[0]?.anio}, lan propioa)"
/>

<p class="text-xs text-gray-500">Lan propioa SIAPen datuetatik (SNSren Funtsezko Adierazleak): medikuntza-kontsultak esleitutako pertsonako ÷ familia-medikuak eta pediatrak esleitutako pertsonako ÷ urteko laneguna (astelehenetik ostiralera, 14 jai egun kenduta). Batez bestekoa da: zentroko eta etxeko kontsultak barne hartzen ditu, ez ditu bereizten familia-medikuntza eta pediatria, eta ez ditu kentzen oporrak, bajak ezta plaza hutsak ere; beraz, praktikan jardunean dagoen mediku bakoitzak kontsulta gehiago artatzen ditu. Kataluniako zifrak 2020tik bere langileen serie-haustura du. Metodoa: <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md">docs/elaboracion-propia/primaria.md</a> (gaztelaniaz).</p>

```sql consultas_ue
SELECT pais, CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais IN ('DE', 'FR', 'IT', 'PT') THEN 'Referencia' ELSE 'Otros países de la UE' END AS grupo,
       arg_max(consultas_medico_por_hab, anio) AS consultas, max(anio) AS anio
FROM mother.primaria_europa
WHERE consultas_medico_por_hab IS NOT NULL AND anio >= 2015 AND cod_pais <> 'EU27_2020'
GROUP BY pais, cod_pais
ORDER BY consultas DESC
```

<BarChart
    data={consultas_ue}
    x=pais
    y=consultas
    series=grupo
    swapXY=true
    sort=false
    yFmt='0.0'
    colorPalette={['#94a3b8', '#1d4ed8', '#b91c1c']}
    yAxisTitle="kontsultak biztanle eta urteko"
    title="Medikuarekiko kontsultak (familia edo espezialista) biztanle eta urteko EBn (2015etik datua duen azken urtea)"
/>

<p class="text-xs text-gray-500">Eurostat hlth_hc_phys (serie historikoa, 2021era arte): mediku orokorrekin eta espezialistekin egindako kontsultak, publikoak eta pribatuak, ospitaleratzetik kanpo. Ez da SIAPen maiztasunarekin alderagarria, hark lehen mailako arreta publikoa bakarrik zenbatzen baitu.</p>

## Larrialdiak

```sql urg_serie
SELECT anio, 'Urgencias de primaria (por 1.000 asignados)' AS serie, urgencias_ap_por_1000_hab AS valor FROM ${ap_es} WHERE urgencias_ap_por_1000_hab IS NOT NULL
UNION ALL
SELECT anio, 'Urgencias hospitalarias (por 1.000 habitantes)', urgencias_hosp_por_1000_hab FROM ${ap_es} WHERE urgencias_hosp_por_1000_hab IS NOT NULL
ORDER BY anio, serie
```

{ap_ultimo[0]?.anio_urg}. urtean ospitaleek {formatNumber(ap_ultimo[0]?.urg_hosp, 0)} larrialdi artatu zituzten 1.000 biztanleko ({formatNumber(ap_ultimo[0]?.urg_hosp_2004, 0)} 2004an), eta lehen mailako arretako larrialdi-zerbitzuek (etengabeko arretako guneak eta etxeko larrialdiak) {formatNumber(ap_ultimo[0]?.urg_ap, 0)} esleitutako 1.000 pertsonako. Biek behera egin zuten 2020an, pandemiarekin; 2019an {formatNumber(ap_es.find(d => d.anio === 2019)?.urgencias_hosp_por_1000_hab, 0)} eta {formatNumber(ap_es.find(d => d.anio === 2019)?.urgencias_ap_por_1000_hab, 0)} ziren.

<LineChart
    data={urg_serie}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='#,##0'
    legend=true
    colorPalette={['#0f766e', '#b91c1c']}
    yAxisTitle="1.000ko"
    title="Artatutako larrialdiak 1.000 biztanleko"
/>

```sql urg_ccaa
SELECT p.ccaa AS comunidad, t.ruta, p.urgencias_hosp_por_1000_hab AS hosp, p.urgencias_ap_por_1000_hab AS ap, CAST(p.anio AS INTEGER) AS anio
FROM mother.primaria_ccaa p
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = p.cod_ccaa
WHERE p.cod_ccaa <> '00' AND p.anio = (SELECT max(anio) FROM mother.primaria_ccaa WHERE urgencias_hosp_por_1000_hab IS NOT NULL)
ORDER BY hosp DESC
```

<DataTable data={urg_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=hosp title="Ospitaleko larrialdiak 1.000 biztanleko" fmt='#,##0' contentType=bar barColor="#fecaca" />
    <Column id=ap title="Lehen mailako arretako larrialdiak esleitutako 1.000ko" fmt='#,##0' contentType=bar barColor="#99f6e4" />
</DataTable>

<p class="text-xs text-gray-500">{urg_ccaa[0]?.anio}. urteko datuak. Ospitaleko larrialdiek ospitale publiko eta pribatuetakoak hartzen dituzte; lehen mailako arretakoek, osasun-zentroetako larrialdi- eta etengabeko arretako txandetakoak eta etxean artatutakoak. Erkidego bakoitzak bere erara antolatzen ditu ospitalez kanpoko larrialdiak (batzuek 061 edo 112 bidez), eta horrek desberdintasunen zati bat azaltzen du.</p>

## Zenbat gastatzen da lehen mailako arretan?

{gasto_ultimo[0]?.anio}. urtean (datua duen azken urtea{#if gasto_ultimo[0]?.provisional}, behin-behinekoa{/if}) autonomia-erkidegoek {formatNumber(gasto_ultimo[0]?.gasto_ap_eur_hab_real, 0)} euro gastatu zituzten biztanleko lehen mailako arretan ({gasto_ultimo[0]?.anio_base}ko euroak), beren osasun-gastuaren % {formatNumber(gasto_ultimo[0]?.ap_pct, 1)}. {gasto_ultimo[0]?.anio_ini}. urtean % {formatNumber(gasto_ultimo[0]?.ap_pct_ini, 1)} zen. Ospitaleen eta arreta espezializatuaren pisua % {formatNumber(gasto_ultimo[0]?.hospital_pct_ini, 1)}tik % {formatNumber(gasto_ultimo[0]?.hospital_pct, 1)}ra igo zen, eta errezetako farmaziarena % {formatNumber(gasto_ultimo[0]?.farmacia_pct_ini, 1)}tik % {formatNumber(gasto_ultimo[0]?.farmacia_pct, 1)}ra jaitsi zen.

Lurraldeen arteko Kontseiluak onartutako Lehen Mailako eta Komunitateko Arretaren Ekintza Plana 2022-2023k osasun-gastu publikoaren % 25 lehen mailako arretara bideratzeko helburua ezarri zuen. Osasun Gastu Publikoaren Estatistikaren sailkapen funtzionalarekin, erkidego guztiak batera zifra horretatik {formatNumber(gasto_ultimo[0]?.distancia_25, 1)} puntura daude.

```sql gasto_peso
SELECT anio, 'Atención primaria' AS partida, ap_pct AS valor FROM ${gasto_es}
UNION ALL SELECT anio, 'Farmacia (recetas)', farmacia_pct FROM ${gasto_es}
UNION ALL SELECT anio, 'Objetivo de primaria (25 %)', 25 FROM ${gasto_es}
ORDER BY anio, partida
```

<LineChart
    data={gasto_peso}
    x=anio
    y=valor
    series=partida
    xFmt="####"
    yFmt='0.0"%"'
    legend=true
    colorPalette={['#0f766e', '#7c3aed', '#94a3b8']}
    yAxisTitle="osasun-gastu publikoaren %"
    title="Lehen mailako arretaren eta farmaziaren pisua erkidegoen osasun-gastuan (%)"
/>

```sql gasto_hab
SELECT anio_txt, anio, 'Atención primaria' AS partida, gasto_ap_eur_hab_real AS eur FROM ${gasto_es}
UNION ALL SELECT anio_txt, anio, 'Farmacia (recetas)', gasto_farmacia_eur_hab_real FROM ${gasto_es}
ORDER BY anio, partida
```

<BarChart
    data={gasto_hab}
    x=anio_txt
    y=eur
    series=partida
    type=grouped
    sort=false
    yFmt='#,##0" €"'
    colorPalette={['#0f766e', '#7c3aed']}
    legend=true
    yAxisTitle="euro biztanleko"
    title="Erkidegoen gastua lehen mailako arretan eta farmazian biztanleko ({gasto_ultimo[0]?.anio_base}ko euroak, inflazioa kenduta)"
/>

```sql gasto_ccaa
SELECT g.ccaa AS comunidad, t.ruta, g.ap_pct, g.gasto_ap_eur_hab_real AS ap_hab, g.gasto_farmacia_eur_hab_real AS farmacia_hab, g.farmacia_pct, CAST(g.anio AS INTEGER) AS anio
FROM mother.primaria_gasto_ccaa g
JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = g.cod_ccaa
WHERE g.cod_ccaa <> '00' AND g.anio = (SELECT max(anio) FROM mother.primaria_gasto_ccaa)
ORDER BY g.ap_pct DESC
```

```sql gasto_extremos
SELECT arg_max(comunidad, ap_pct) AS max_com, max(ap_pct) AS max_pct, arg_min(comunidad, ap_pct) AS min_com, min(ap_pct) AS min_pct,
       arg_max(comunidad, ap_hab) AS max_hab_com, max(ap_hab) AS max_hab, arg_min(comunidad, ap_hab) AS min_hab_com, min(ap_hab) AS min_hab
FROM ${gasto_ccaa}
```

<BarChart
    data={gasto_ccaa}
    x=comunidad
    y=ap_pct
    swapXY=true
    yFmt='0.0"%"'
    fillColor="#0f766e"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Lehen mailako arretaren pisua osasun-gastu publikoan, erkidegoka ({gasto_ccaa[0]?.anio}, %)"
/>

Erkidegoka, lehen mailako arretari gehien eskaintzen diona {gasto_extremos[0]?.max_com} da (% {formatNumber(gasto_extremos[0]?.max_pct, 1)}) eta gutxien, {gasto_extremos[0]?.min_com} (% {formatNumber(gasto_extremos[0]?.min_pct, 1)}). Biztanleko, lehen mailako arretako gastua {formatNumber(gasto_extremos[0]?.min_hab, 0)} €-tik ({gasto_extremos[0]?.min_hab_com}) {formatNumber(gasto_extremos[0]?.max_hab, 0)} €-ra ({gasto_extremos[0]?.max_hab_com}) doa.

<DataTable data={gasto_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=ap_pct title="Lehen mailakoa, gastuaren %" fmt='0.0' contentType=bar barColor="#99f6e4" />
    <Column id=ap_hab title="Lehen mailakoa, € biztanleko" fmt='#,##0' />
    <Column id=farmacia_hab title="Farmazia, € biztanleko" fmt='#,##0' />
    <Column id=farmacia_pct title="Farmazia, gastuaren %" fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Osasun Ministerioaren Osasun Gastu Publikoaren Estatistika, erkidego bakoitzaren gastu bateratuaren sailkapen funtzionala: «osasun-zerbitzu primarioak» (osasun-zentroak, kontsultategiak eta etengabeko arreta) eta «farmazia» (farmazia-bulegoetan emandako errezetak; ospitaleetako sendagaiak ospitale-gastuan sartzen dira). Azken bi urteak behin-behinekoak dira. {gasto_ultimo[0]?.anio_base}ko euroak, inflazioa INEren KPIarekin kenduta; biztanleria erroldatik. Ceuta eta Melilla ez dira agertzen: haien osasuna Estatuak kudeatzen du (INGESA). % 25eko helburua sailkapen horrekin neurtu ohi da, baina txosten bakoitzak errezetako farmazia edo larrialdiak bezalako partidak sar ditzake edo ez.</p>

## Nork ordezkatuko ditu erretiratzen diren medikuak?

```sql colegiados_serie
SELECT CAST(anio AS INTEGER) AS anio, medicos_por_100k_hab, enfermeros_por_100k_hab, medicos_mujeres_pct
FROM mother.primaria_colegiados_serie
WHERE anio >= 1996
ORDER BY anio
```

```sql colegiados_serie_largo
SELECT anio, 'Médicos' AS serie, medicos_por_100k_hab AS valor FROM ${colegiados_serie}
UNION ALL SELECT anio, 'Enfermeros', enfermeros_por_100k_hab FROM ${colegiados_serie}
ORDER BY anio, serie
```

```sql edades
SELECT 'Menores de 35' AS edad, 1 AS orden, menores_35 AS medicos FROM ${colegiados_es}
UNION ALL SELECT '35 a 44', 2, (SELECT de_35_44 FROM mother.primaria_colegiados WHERE nivel = 'pais' AND anio = (SELECT max(anio) FROM mother.primaria_colegiados))
UNION ALL SELECT '45 a 54', 3, (SELECT de_45_54 FROM mother.primaria_colegiados WHERE nivel = 'pais' AND anio = (SELECT max(anio) FROM mother.primaria_colegiados))
UNION ALL SELECT '55 a 64', 4, de_55_64 FROM ${colegiados_es}
UNION ALL SELECT '65 a 69', 5, de_65_69 FROM ${colegiados_es}
UNION ALL SELECT '70 y más', 6, de_70_mas FROM ${colegiados_es}
ORDER BY orden
```

{colegiados_es[0]?.anio}. urtean {formatNumber(colegiados_es[0]?.medicos, 0)} mediku elkargokide zeuden Espainian, {formatNumber(colegiados_es[0]?.medicos_por_100k_hab, 0)} 100.000 biztanleko, % {formatNumber(colegiados_es[0]?.mujeres_pct, 1)} emakumeak. % {formatNumber(colegiados_es[0]?.de_55_mas_pct, 1)}k 55 urte edo gehiago ditu eta % {formatNumber(colegiados_es[0]?.de_65_mas_pct, 1)}k, 65 edo gehiago. Elkargoetan daude elkargokide jarraitzen duten mediku erretiratuak ere; beraz, zifra jardunean dauden medikuena baino handiagoa da.

<LineChart
    data={colegiados_serie_largo}
    x=anio
    y=valor
    series=serie
    xFmt="####"
    yFmt='#,##0'
    legend=true
    colorPalette={['#b45309', '#1d4ed8']}
    yAxisTitle="100.000 biztanleko"
    title="Mediku eta erizain elkargokideak 100.000 biztanleko"
/>

<BarChart
    data={edades}
    x=edad
    y=medicos
    sort=false
    yFmt='#,##0'
    fillColor="#1d4ed8"
    title="Mediku elkargokideak adinaren arabera ({colegiados_es[0]?.anio})"
/>

```sql relevo_prov
SELECT c.cod AS cod_prov, c.nombre AS provincia, t.ruta, c.de_55_mas_pct, c.de_65_mas_pct, c.relevo_por_100, c.medicos, c.medicos_por_100k_hab
FROM mother.primaria_colegiados c
JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = c.cod
WHERE c.nivel = 'provincia' AND c.anio = (SELECT max(anio) FROM mother.primaria_colegiados)
ORDER BY c.de_55_mas_pct DESC
```

```sql relevo_extremos
SELECT arg_max(provincia, de_55_mas_pct) AS max_prov, max(de_55_mas_pct) AS max_pct,
       arg_min(provincia, de_55_mas_pct) AS min_prov, min(de_55_mas_pct) AS min_pct,
       count(*) FILTER (WHERE relevo_por_100 < 100) AS n_bajo_100
FROM ${relevo_prov}
```

<MapaEspana
    data={relevo_prov}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="de_55_mas_pct"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fff7ed', '#fb923c', '#9a3412']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: INE"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'de_55_mas_pct', title: '55 urte edo gehiagokoen %', fmt: '0.0'},
        {id: 'de_65_mas_pct', title: '65 urte edo gehiagokoen %', fmt: '0.0'},
        {id: 'relevo_por_100', title: '35 urtetik beherakoak 55-64 urteko 100eko', fmt: '#,##0'},
        {id: 'medicos_por_100k_hab', title: 'Medikuak 100.000 biztanleko', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">55 urte edo gehiagoko mediku elkargokideen ehunekoa elkargoko probintziaka ({colegiados_es[0]?.anio}): {relevo_extremos[0]?.max_prov}ko % {formatNumber(relevo_extremos[0]?.max_pct, 1)}tik {relevo_extremos[0]?.min_prov}ko % {formatNumber(relevo_extremos[0]?.min_pct, 1)}ra. INE, Osasun Profesional Elkargokideen Estatistika.</p>

Belaunaldi-txandakatzea neurtzeko, SpainFactsek 35 urtetik beherako mediku elkargokideak alderatzen ditu 55 eta 64 urte bitartekoekin, hurrengo hamar urteetan erretiro-adinera iritsiko baitira. Espainian {formatNumber(colegiados_es[0]?.relevo_por_100, 0)} gazte daude erretiratzear dauden 100 bakoitzeko; {relevo_extremos[0]?.n_bajo_100} probintziatan 100 baino gutxiago daude. Mediku gazteak egoiliartza egiten duten tokian elkargoratzen dira, eta ospitale handiak dituzten probintzietan biltzen da hori.

<DataTable data={relevo_prov} link=ruta rows=10 search=true>
    <Column id=provincia title="Probintzia" />
    <Column id=de_55_mas_pct title="55 urte edo gehiago (%)" fmt='0.0' contentType=bar barColor="#fed7aa" />
    <Column id=de_65_mas_pct title="65 urte edo gehiago (%)" fmt='0.0' />
    <Column id=relevo_por_100 title="35 urtetik beherakoak 55-64 urteko 100eko" fmt='#,##0' />
    <Column id=medicos_por_100k_hab title="Medikuak 100.000 biztanleko" fmt='#,##0' />
</DataTable>

### MIR plazak

```sql mir
SELECT CAST(CAST(anio AS INTEGER) AS VARCHAR) AS anio_txt, CAST(anio AS INTEGER) AS anio, convocatoria, plazas_medicina, plazas_mfyc, mfyc_pct,
       medicos_55_64, plazas_mir_10_anios, cobertura_relevo_pct, anio_colegiados
FROM mother.primaria_mir
ORDER BY anio
```

```sql mir_ultimo
SELECT
    (SELECT anio FROM ${mir} ORDER BY anio DESC LIMIT 1) AS anio,
    (SELECT plazas_medicina FROM ${mir} ORDER BY anio DESC LIMIT 1) AS plazas,
    (SELECT cobertura_relevo_pct FROM ${mir} ORDER BY anio DESC LIMIT 1) AS cobertura,
    (SELECT medicos_55_64 FROM ${mir} ORDER BY anio DESC LIMIT 1) AS medicos_55_64,
    (SELECT anio_colegiados FROM ${mir} ORDER BY anio DESC LIMIT 1) AS anio_colegiados,
    (SELECT anio FROM ${mir} WHERE plazas_mfyc IS NOT NULL ORDER BY anio DESC LIMIT 1) AS anio_mfyc,
    (SELECT plazas_mfyc FROM ${mir} WHERE plazas_mfyc IS NOT NULL ORDER BY anio DESC LIMIT 1) AS mfyc,
    (SELECT mfyc_pct FROM ${mir} WHERE plazas_mfyc IS NOT NULL ORDER BY anio DESC LIMIT 1) AS mfyc_pct,
    (SELECT plazas_medicina FROM ${mir} ORDER BY anio LIMIT 1) AS plazas_ini,
    (SELECT anio FROM ${mir} ORDER BY anio LIMIT 1) AS anio_ini
```

```sql mir_largo
SELECT anio_txt, anio, 'Medicina Familiar y Comunitaria' AS especialidad, plazas_mfyc AS plazas FROM ${mir} WHERE plazas_mfyc IS NOT NULL
UNION ALL
SELECT anio_txt, anio, 'Otras especialidades', plazas_medicina - plazas_mfyc FROM ${mir} WHERE plazas_mfyc IS NOT NULL
UNION ALL
SELECT anio_txt, anio, 'Sin desglose', plazas_medicina FROM ${mir} WHERE plazas_mfyc IS NULL
ORDER BY anio, especialidad
```

{mir_ultimo[0]?.anio}. urteko MIR deialdiak mediku espezialistak prestatzeko {formatNumber(mir_ultimo[0]?.plazas, 0)} plaza eskaintzen ditu; {mir_ultimo[0]?.anio_ini}. urtean {formatNumber(mir_ultimo[0]?.plazas_ini, 0)} ziren. Familia eta Komunitateko Medikuntza da plaza gehien dituen espezialitatea: {formatNumber(mir_ultimo[0]?.mfyc, 0)} {mir_ultimo[0]?.anio_mfyc}. urtean, guztizkoaren % {formatNumber(mir_ultimo[0]?.mfyc_pct, 1)}.

<BarChart
    data={mir_largo}
    x=anio_txt
    y=plazas
    series=especialidad
    type=stacked
    sort=false
    yFmt='#,##0'
    colorPalette={['#0f766e', '#94a3b8', '#cbd5e1']}
    legend=true
    title="Eskainitako MIR plazak azterketa-urtearen arabera"
/>

{mir_ultimo[0]?.anio}. urtekoa bezalako hamar promoziok {formatNumber(mir_ultimo[0]?.plazas / 0.1, 0)} espezialista batuko lituzkete, {mir_ultimo[0]?.anio_colegiados}. urtean 55 eta 64 urte bitarteko {formatNumber(mir_ultimo[0]?.medicos_55_64, 0)} mediku elkargokideen % {formatNumber(mir_ultimo[0]?.cobertura, 0)}. Lan propioko kalkulu baikorra da: ez ditu kentzen uzten duten egoiliarrak, emigratzen dutenak ezta osasun publikoan jarduten ez dutenak ere, eta ez ditu zenbatzen atzerrian prestatu eta Espainiara etortzen diren medikuak.

<p class="text-xs text-gray-500"><em>Oharra: eskuz kopiatutako zifrak.</em> Plazak: Osasun Ministerioaren prentsa-oharrak, Osasun Prestakuntza Espezializatuko deialdi bakoitzaren eskaintzarekin ({mir_ultimo[0]?.anio}. urtekoak ez ditu ematen Familia eta Komunitateko Medikuntzako plazak). Lan propioa: MIR plazak × 10 ÷ 55 eta 64 urte bitarteko mediku elkargokideak (INE) × 100. Metodoa: <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md">docs/elaboracion-propia/primaria.md</a> (gaztelaniaz).</p>

Itxaron-zerrendei, medikuei eta osasun-gastu osoari buruz gehiago [Osasuna](/eu/sociedad/salud) orrian, eta osasun pribatuari eta itunei buruz [Publikoa eta pribatua](/eu/sociedad/publico-privado) orrian.

---

## Iturriak eta oharrak

- **[Osasun Ministerioa – SNSren Funtsezko Adierazleak (INCLASNS)](https://inclasns.sanidad.gob.es/)**: lehen mailako arretako medikuak eta erizainak esleitutako 1.000 pertsonako, kontsultak pertsonako, lehen mailako arretako eta ospitaleko larrialdiak, eta Osasun Barometroaren adierazleak (hitzordua 24-48 ordutan, arretaren balorazioa, gogobetetasuna), erkidegoka eta urteka. Lehen mailako arretako datuak **[Lehen Mailako Arretako Informazio Sistematik (SIAP)](https://www.sanidad.gob.es/estadEstudios/sistInfSanit/atPrimariaUrgExtraH/siapActividad/home.htm)** datoz; Barometrokoak, **[Osasun Barometrotik](https://www.sanidad.gob.es/estadEstudios/estadisticas/BarometroSanitario/home_BS.htm)** (Osasun Ministerioa eta CIS). Adierazle batek erkidego guztietan aurreko urteko balio bera errepikatzen badu, urte hori baztertu egiten da (lehen mailako arretako medikuekin gertatzen da azken urtean).
- **[Osasun Ministerioa – Osasun Gastu Publikoaren Estatistika](https://www.sanidad.gob.es/estadEstudios/estadisticas/inforRecopilaciones/gastoSanitario2005/home.htm)**: erkidego bakoitzaren gastu bateratua sailkapen funtzionalaren arabera (3.4.01 eta 3.4.17 bitarteko taulak).
- **[Osasun Ministerioa – SNSko Lehen Mailako Arretako Zentroen Katalogoa](https://www.sanidad.gob.es/estadEstudios/estadisticas/sisInfSanSNS/ofertaRecursos/centrosSalud/home.htm)**: osasun-zentroak, kontsultategiak eta oinarrizko eremuak.
- **[INE – Osasun Profesional Elkargokideen Estatistika](https://www.ine.es/dyngs/INEbase/operacion.htm?c=Estadistica_C&cid=1254736176781&idp=1254735573175)**: mediku elkargokideak probintzia, adin eta sexuaren arabera ([79766](https://www.ine.es/jaxi/Tabla.htm?tpx=79766) eta [75013](https://www.ine.es/jaxi/Tabla.htm?tpx=75013) taulak) eta mediku eta erizain elkargokideen serieak ([30719](https://www.ine.es/jaxi/Tabla.htm?tpx=30719), [30726](https://www.ine.es/jaxi/Tabla.htm?tpx=30726)).
- **Osasun Ministerioa – Osasun Prestakuntza Espezializatuko eskaintzari buruzko prentsa-oharrak** ([2021](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5277), [2022](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5642), [2023](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=5995), [2024](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6165), [2025](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6484), [2026](https://www.sanidad.gob.es/gabinete/notasPrensa.do?id=6723)). <em>Oharra: ministerioaren prentsa-oharretatik eskuz kopiatutako zifrak.</em>
- **Eurostat**: [hlth_rs_physcat](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_physcat/default/table) (mediku orokorrak), [hlth_rs_prs2](https://ec.europa.eu/eurostat/databrowser/view/hlth_rs_prs2/default/table) (jardunean dauden medikuak eta erizainak), [hlth_hc_phys](https://ec.europa.eu/eurostat/databrowser/view/hlth_hc_phys/default/table) (medikuarekiko kontsultak) eta [hlth_silc_08](https://ec.europa.eu/eurostat/databrowser/view/hlth_silc_08/default/table) (estali gabeko behar medikoak).
- **Lan propioa:** laneko presioa (kontsultak lehen mailako arretako mediku eta laneguneko), txandakatze-indizea (35 urtetik beherako medikuak 55-64 urteko 100eko) eta MIR plazek txandakatzea zenbat estaltzen duten; metodoa eta mugak [docs/elaboracion-propia/primaria.md](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/primaria.md) fitxategian (gaztelaniaz). Euroak INEren KPI orokorrarekin deflatatuta; biztanleriak INEren erroldatik.

<LastRefreshed prefix="Datuak eguneratuta" />
