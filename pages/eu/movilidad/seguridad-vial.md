---
title: Bide-segurtasuna
description: "Trafiko-istripuetako hildakoak eta zaurituak Espainian 1970etik: biztanleko, ibilgailuko eta egindako kilometroko; nor hiltzen den (oinezkoak, motoristak, txirrindulariak, gidariak), zer bidetan eta zer ordutan, alkohola eta drogak hildako gidarietan, probintziak eta erkidegoak, eta Europarekiko eta 2030eko helburuarekiko alderaketa."
i18n_origen: 2443b162e1c2
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import MapaMundo from '../../../../../../../src/lib/components/MapaMundo.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import Comparativa from '../../../../../../../src/lib/components/Comparativa.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Etiquetas visibles: aquí y no en el SQL, que es idéntico en todas las traducciones
    const TIPO_DIA = { laborable: 'Astelehenetik ostegunera', viernes: 'Ostirala', finde: 'Larunbata eta igandea' };
    const VEHICULO = { turismo: 'Turismoak', moto: 'Motoak eta ziklomotorrak' };
    const SUSTANCIA = { alcohol: 'Alkohola', drogas: 'Drogak', psicofarmacos: 'Psikofarmakoak' };
    const COMPUTO = { '24 horas': 'Lehen 24 orduetan', '30 días': 'Hurrengo 30 egunetan' };
    const USUARIO = {
        peaton: 'Oinezkoak', bicicleta: 'Bizikletak', vmp: 'Patineteak eta beste MPI batzuk', ciclomotor: 'Ziklomotorrak',
        motocicleta: 'Motozikletak', turismo: 'Turismoak', furgoneta: 'Furgonetak eta kamioi arinak',
        camion: '3.500 kg-tik gorako kamioiak', autobus: 'Autobusak', otro: 'Besteak'
    };
    const DIA = { 1: 'Astelehena', 2: 'Asteartea', 3: 'Asteazkena', 4: 'Osteguna', 5: 'Ostirala', 6: 'Larunbata', 7: 'Igandea' };
    const DIA_ART = { 1: 'astelehenetako', 2: 'asteartetako', 3: 'asteazkenetako', 4: 'ostegunetako', 5: 'ostiraletako', 6: 'larunbatetako', 7: 'igandetako' };
    const SERIE = {
        por_habitante: 'Biztanleko', por_vehiculo: 'Ibilgailuko', por_km: 'Egindako km-ko',
        fallecidos_esperados_tasa_2003: '2003ko tasarekin', fallecidos: 'Erregistratuak',
        interurbanas: 'Hiriarteko bideak', urbanas: 'Hiriko bideak', hombres: 'Gizonak', mujeres: 'Emakumeak',
        ES: 'Espainia', EU27_2020: 'EB-27'
    };
    const TIPO_VIA = {
        autopista: 'Autobideak eta autobiak', convencional: 'Errepide konbentzionalak',
        enlace: 'Lotune-adarrak eta zerbitzu-bideak', calle: 'Kaleak', ciclista: 'Bidegorriak eta txirrindulari-bideak',
        otra: 'Besteak (bideak, esparruak...)'
    };
    // Grupos de edad tal como salen del SQL: la clave es el texto del SQL
    const EDAD = {
        '0 a 14': '0-14', '15 a 24': '15-24', '25 a 34': '25-34', '35 a 44': '35-44', '45 a 54': '45-54',
        '55 a 64': '55-64', '65 y más': '65 eta gehiago', 'Menos de 15': '15 baino gutxiago', '15 a 17': '15-17',
        '18 a 24': '18-24', '25 a 49': '25-49', '50 a 64': '50-64'
    };
    const edadTexto = (g) => EDAD[g] ?? g;
    const etiquetar = (filas, columna, f) => Array.from(filas ?? []).map((d) => ({ ...d, [columna]: f(d) }));
    // De ancho a largo, con el nombre visible de cada serie
    const alargar = (filas, columnas) => Array.from(filas ?? []).flatMap((d) =>
        columnas.map((c) => ({ anio: d.anio, serie: SERIE[c], valor: d[c] })));
</script>

```sql espana
SELECT * FROM mother.vial_espana ORDER BY anio
```

```sql ultimo
SELECT e.*,
    lag_f.fallecidos AS fallecidos_anterior,
    100.0 * (e.fallecidos / lag_f.fallecidos - 1) AS variacion_pct,
    (SELECT fallecidos FROM mother.vial_espana WHERE anio = 1993) AS fallecidos_1993,
    (SELECT max(fallecidos) FROM mother.vial_espana) AS fallecidos_max,
    (SELECT arg_max(anio, fallecidos) FROM mother.vial_espana) AS anio_max,
    (SELECT sum(vidas_ahorradas_2003) FROM mother.vial_espana WHERE anio > 2003) AS vidas_ahorradas_total,
    (SELECT min(anio) FROM mother.vial_espana WHERE anio > 2003) AS vidas_desde
FROM mother.vial_espana e
LEFT JOIN mother.vial_espana lag_f ON lag_f.anio = e.anio - 1
WHERE e.anio = (SELECT max(anio) FROM mother.vial_espana)
```

```sql serie_30d
SELECT anio, fallecidos, fallecidos_por_millon_hab, heridos_hospitalizados_por_100k_hab
FROM mother.vial_espana
WHERE computo = '30 días'
ORDER BY anio
```

```sql ue_ultimo
SELECT e.anio, e.fallecidos_por_millon_hab AS espana, u.fallecidos_por_millon_hab AS ue,
    (SELECT count(*) + 1 FROM mother.vial_europa x
        WHERE x.anio = e.anio AND x.cod_pais <> 'EU27_2020' AND x.fallecidos_por_millon_hab < e.fallecidos_por_millon_hab
        AND x.cod_pais IN ('AT','BE','BG','CY','CZ','DE','DK','EE','GR','ES','FI','FR','HR','HU','IE','IT','LT','LU','LV','MT','NL','PL','PT','RO','SE','SI','SK')) AS puesto
FROM mother.vial_europa e
JOIN mother.vial_europa u ON u.anio = e.anio AND u.cod_pais = 'EU27_2020'
WHERE e.cod_pais = 'ES' AND e.fallecidos_por_millon_hab IS NOT NULL
ORDER BY e.anio DESC
LIMIT 1
```

# 🚦 Bide-segurtasuna: trafiko-istripuak

{ultimo[0]?.anio}. urtean {formatNumber(ultimo[0]?.fallecidos, 0)} pertsona hil ziren Espainiako errepide eta kaleetan, istripuaren ondorengo 30 egunetan hildakoak kontuan hartuta: {formatNumber(ultimo[0]?.fallecidos_por_millon_hab, 0)} milioi biztanleko. {ultimo[0]?.anio_max}. urtean {formatNumber(ultimo[0]?.fallecidos_max, 0)} izan ziren, lehen 24 orduak bakarrik kontatuta. Orri honek kontatzen du zenbat hiltzen diren eta zenbat amaitzen duten ospitalean, nortzuk diren, non eta noiz gertatzen den, zer eragin duten alkoholak eta drogek, eta nola dagoen Espainia Europaren aldean.

<Grid cols=4>
    <KpiCard
        title="Trafiko-istripuetako hildakoak"
        value={ultimo[0]?.fallecidos_por_millon_hab}
        formattedValue="{formatNumber(ultimo[0]?.fallecidos_por_millon_hab, 1)} milioi biztanleko"
        period="{formatNumber(ultimo[0]?.fallecidos, 0)} hildako 30 egunera {ultimo[0]?.anio}. urtean (% {formatNumber(ultimo[0]?.variacion_pct, 1)} aurreko urtearekiko)"
        direction="positive-down"
        source="DGT"
        sparklineData={serie_30d.map(d => ({...d, y: d.fallecidos_por_millon_hab}))}
    />
    <KpiCard
        title="Ospitaleratutako zaurituak"
        value={ultimo[0]?.heridos_hospitalizados_por_100k_hab}
        formattedValue="{formatNumber(ultimo[0]?.heridos_hospitalizados_por_100k_hab, 1)} 100.000 biztanleko"
        period="{formatNumber(ultimo[0]?.heridos_hospitalizados, 0)} zauritu 24 ordu baino gehiagoz ospitaleratuta {ultimo[0]?.anio}. urtean"
        direction="positive-down"
        source="DGT"
        sparklineData={serie_30d.map(d => ({...d, y: d.heridos_hospitalizados_por_100k_hab}))}
    />
    <KpiCard
        title="EBren aldean"
        value={ue_ultimo[0]?.espana}
        formattedValue="{formatNumber(ue_ultimo[0]?.espana, 0)} / {formatNumber(ue_ultimo[0]?.ue, 0)}"
        period="hildakoak milioi biztanleko Espainian eta EB-27n {ue_ultimo[0]?.anio}. urtean; 27tik {ue_ultimo[0]?.puesto}. postua (1 = hildako gutxien)"
        direction="positive-down"
        source="Eurostat"
    />
    <KpiCard
        title="2003ren aldean salbatutako bizitzak"
        value={ultimo[0]?.vidas_ahorradas_total}
        formattedValue={formatNumber(ultimo[0]?.vidas_ahorradas_total, 0)}
        period="hildako gutxiago {ultimo[0]?.vidas_desde} eta {ultimo[0]?.anio} artean, biztanleko arriskua 2003an bezala jarraitu izan balu baino · egileen kalkulua"
        direction="positive-up"
        source="DGT eta INE"
        sparklineData={espana.filter(d => d.vidas_ahorradas_2003 != null).map(d => ({...d, y: d.vidas_ahorradas_2003}))}
    />
</Grid>

## Zenbat hiltzen dira urtero?

<LineChart
    data={espana}
    x=anio
    y=fallecidos_por_millon_hab
    xFmt="0"
    yFmt=num0
    colorPalette={['#dc2626']}
    title="Trafiko-istripuetako hildakoak milioi biztanleko 1970etik"
/>

<p class="text-xs text-gray-500">1992ra arte lehen 24 orduetako hildakoak bakarrik kontatzen ziren (ELGA / Garraioaren Nazioarteko Foroa, DGTren datuekin); 1993tik, hurrengo 30 egunetan hiltzen direnak. DGTren kalkuluz, 30 egunera 80ko hamarkadako hildakoak % 30 gehiago izango lirateke (1989an, 9.344 inguru). Biztanleria: INEren erroldatik 1996tik, eta lehenago Eurostatetik.</p>

```sql serie_barras
SELECT anio, fallecidos, computo FROM mother.vial_espana ORDER BY anio
```

<BarChart
    data={etiquetar(serie_barras, 'computo_texto', (d) => COMPUTO[d.computo])}
    x=anio
    y=fallecidos
    series=computo_texto
    xFmt="0"
    yFmt=num0
    colorPalette={['#fca5a5', '#dc2626']}
    seriesOrder={[COMPUTO['24 horas'], COMPUTO['30 días']]}
    title="Hildakoak (guztira), zenbaketa-epearen arabera"
/>

Testuinguruko data batzuk, jaitsiera horietako bakar bati egotzi ezin zaiolarik: puntukako gidabaimena 2006ko uztailaren 1ean sartu zen indarrean; Zigor Kodearen erreforma, hirian mugatik 60 km/h baino gehiagora edo errepidean 80 km/h baino gehiagora gidatzea, edo odolean 1,2 g/l alkohol baino gehiagorekin gidatzea delitu bihurtu zuena, 2007ko abenduaren 2an; errepide konbentzional guztietan 90 km/h-ko muga, 2019ko urtarrilaren 29an; eta norabide bakoitzeko errei bakarreko kaleetan 30 km/h-ko muga, 2021eko maiatzaren 11n. 2020an konfinamenduak trafikoa murriztu zuen.

```sql heridos
SELECT anio, heridos_hospitalizados_por_100k_hab, 1e5 * heridos_no_hospitalizados / poblacion AS heridos_no_hospitalizados_por_100k_hab
FROM mother.vial_espana
WHERE heridos_hospitalizados IS NOT NULL AND poblacion IS NOT NULL
ORDER BY anio
```

<LineChart
    data={heridos}
    x=anio
    y=heridos_hospitalizados_por_100k_hab
    xFmt="0"
    yFmt=num0
    colorPalette={['#f97316']}
    title="Ospitaleratutako zaurituak 100.000 biztanleko 1993tik"
/>

<p class="text-xs text-gray-500">Ospitaleratutako zaurituak: 24 ordu baino gehiagoz ospitaleratuak (2013ra arte, «zauritu larriak»). Erregistratutako zauritu arinak igo egin dira jaitsi beharrean ({formatNumber(ultimo[0]?.heridos_no_hospitalizados, 0)} {ultimo[0]?.anio}. urtean), neurri batean lehen baino gehiago erregistratzen direlako.</p>

## Biztanleko, ibilgailuko eta kilometroko

```sql tasas
SELECT anio,
    100.0 * fallecidos_por_millon_hab / first_value(fallecidos_por_millon_hab) OVER (ORDER BY anio) AS por_habitante,
    100.0 * fallecidos_por_100k_vehiculos / first_value(fallecidos_por_100k_vehiculos) OVER (ORDER BY anio) AS por_vehiculo,
    100.0 * fallecidos_por_1000m_vehkm / first_value(fallecidos_por_1000m_vehkm) OVER (ORDER BY anio) AS por_km
FROM mother.vial_espana
WHERE anio >= 1995 AND fallecidos_por_1000m_vehkm IS NOT NULL
ORDER BY anio
```

```sql tasas_ultimo
SELECT anio, fallecidos_por_100k_vehiculos, fallecidos_por_1000m_vehkm, parque_vehiculos
FROM mother.vial_espana
WHERE fallecidos_por_1000m_vehkm IS NOT NULL
ORDER BY anio DESC
LIMIT 1
```

Hildakoak biztanleria, ibilgailuak eta egindako kilometroak hazten ziren baino askoz azkarrago jaitsi dira. {tasas_ultimo[0]?.anio}. urtean {formatNumber(tasas_ultimo[0]?.fallecidos_por_100k_vehiculos, 1)} pertsona hil ziren parkeko 100.000 ibilgailuko, eta {formatNumber(tasas_ultimo[0]?.fallecidos_por_1000m_vehkm, 1)} ibilgailuek egindako 1.000 milioi km-ko.

<LineChart
    data={alargar(tasas, ['por_habitante', 'por_vehiculo', 'por_km'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.por_habitante, SERIE.por_vehiculo, SERIE.por_km]}
    yFmt=num0
    xFmt="0"
    colorPalette={['#dc2626', '#2563eb', '#16a34a']}
    title="Errepidean hiltzeko arriskua: biztanleko, ibilgailuko eta egindako km-ko (1995 = 100)"
/>

<p class="text-xs text-gray-500">Biztanleko: INEren errolda. Ibilgailuko: DGTren parkea. Km-ko: hildakoak 1.000 milioi ibilgailu-km-ko, ELGA / Garraioaren Nazioarteko Foroaren arabera, Garraio Ministerioak kalkulatutako ibilgailu-km-ak erabiltzen dituena.</p>

## 2003ren aldean salbatutako bizitzak

```sql vidas
SELECT anio, fallecidos, fallecidos_esperados_tasa_2003, vidas_ahorradas_2003
FROM mother.vial_espana
WHERE anio >= 2003
ORDER BY anio
```

Urtero 2003an bezainbeste biztanleren proportzioa hil izan balitz, {ultimo[0]?.vidas_desde} eta {ultimo[0]?.anio} artean benetan hildakoak baino {formatNumber(ultimo[0]?.vidas_ahorradas_total, 0)} pertsona gehiago hilko ziren. {ultimo[0]?.anio}. urtean, 2003ko tasarekin, {formatNumber(ultimo[0]?.fallecidos_esperados_tasa_2003, 0)} pertsona hilko ziren; {formatNumber(ultimo[0]?.fallecidos, 0)} hil ziren.

<LineChart
    data={alargar(vidas, ['fallecidos_esperados_tasa_2003', 'fallecidos'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.fallecidos_esperados_tasa_2003, SERIE.fallecidos]}
    xFmt="0"
    yFmt=num0
    colorPalette={['#a3a3a3', '#dc2626']}
    title="Erregistratutako hildakoak eta 2003ko biztanleko tasarekin egongo liratekeenak"
/>

<p class="text-xs text-gray-500">Egileen kalkulua, DGTren eta INEren erroldaren datuetatik abiatuta. Ez da inongo neurriren ondorio kausala: aldi berean jasotzen ditu auto seguruagoak, autobiak, kontrol gehiago, osasun-arreta hobea, krisi ekonomikoak eta pandemia. Metodoa eta mugak: <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/vial.md">docs/elaboracion-propia/vial.md</a>.</p>

## Nor hiltzen da?

```sql usuarios_ultimo
SELECT anio, usuario, usuario_nombre, usuario_orden, vulnerable, fallecidos, heridos_hospitalizados,
    100.0 * fallecidos / sum(fallecidos) OVER () AS fallecidos_pct
FROM mother.vial_usuarios
WHERE zona = 'todas' AND anio = (SELECT max(anio) FROM mother.vial_usuarios)
ORDER BY usuario_orden
```

```sql vulnerables
SELECT anio,
    100.0 * sum(fallecidos) FILTER (WHERE vulnerable) / sum(fallecidos) AS vulnerables_pct,
    sum(fallecidos) FILTER (WHERE vulnerable) AS vulnerables
FROM mother.vial_usuarios
WHERE zona = 'todas'
GROUP BY anio
ORDER BY anio
```

{usuarios_ultimo[0]?.anio}. urtean, hildakoetatik {formatNumber(vulnerables[vulnerables.length - 1]?.vulnerables, 0)} (% {formatNumber(vulnerables[vulnerables.length - 1]?.vulnerables_pct, 0)}) oinezkoak, txirrindulariak, patinete-erabiltzaileak edo motoristak ziren: babesteko karrozeriarik ez dutenak. 1993an % {formatNumber(vulnerables[0]?.vulnerables_pct, 0)} ziren.

<BarChart
    data={etiquetar(usuarios_ultimo, 'usuario_texto', (d) => USUARIO[d.usuario])}
    x=usuario_texto
    y=fallecidos
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Hildakoak erabiltzaile motaren arabera, {usuarios_ultimo[0]?.anio}"
/>

```sql usuarios_serie
SELECT anio, usuario, usuario_orden, fallecidos
FROM mother.vial_usuarios
WHERE zona = 'todas' AND fallecidos IS NOT NULL
ORDER BY anio, usuario_orden
```

<BarChart
    data={etiquetar(usuarios_serie, 'usuario_texto', (d) => USUARIO[d.usuario])}
    x=anio
    y=fallecidos
    series=usuario_texto
    seriesOrder={Object.values(USUARIO)}
    type=stacked
    xFmt="0"
    yFmt=num0
    title="Hildakoak erabiltzaile motaren arabera 1993tik"
/>

<LineChart
    data={vulnerables}
    x=anio
    y=vulnerables_pct
    xFmt="0"
    yFmt=num0
    colorPalette={['#7c3aed']}
    title="Oinezkoak, txirrindulariak, patineteak eta motoristak: hildakoen %"
/>

<p class="text-xs text-gray-500">Ibilgailu bakoitzeko gidariak eta bidaiariak, eta oinezkoak. Patinete elektrikoak eta mugikortasun pertsonaleko beste ibilgailu batzuk (MPI) 2020tik aparte zenbatzen dira; lehenago «Besteak» atalean zeuden.</p>

### Motoz, egindako km bakoitzeko

```sql riesgo
SELECT anio, vehiculo, fallecidos, mio_vehkm, fallecidos_por_1000m_vehkm, riesgo_relativo_turismo
FROM mother.vial_riesgo_vehiculo
ORDER BY anio, vehiculo
```

```sql riesgo_ultimo
SELECT anio, max(riesgo_relativo_turismo) AS veces,
    max(fallecidos_por_1000m_vehkm) FILTER (WHERE vehiculo = 'moto') AS moto,
    max(fallecidos_por_1000m_vehkm) FILTER (WHERE vehiculo = 'turismo') AS turismo
FROM mother.vial_riesgo_vehiculo
WHERE anio = (SELECT max(anio) FROM mother.vial_riesgo_vehiculo)
GROUP BY anio
```

Egindako 1.000 milioi km-ko, {riesgo_ultimo[0]?.anio}. urtean motoz edo ziklomotorrez zihoazen {formatNumber(riesgo_ultimo[0]?.moto, 0)} pertsona hil ziren, eta turismoz zihoazen {formatNumber(riesgo_ultimo[0]?.turismo, 1)}: motoz km-ko arriskua autokoa baino {formatNumber(riesgo_ultimo[0]?.veces, 0)} aldiz handiagoa izan zen.

<LineChart
    data={etiquetar(riesgo, 'vehiculo_texto', (d) => VEHICULO[d.vehiculo])}
    x=anio
    y=fallecidos_por_1000m_vehkm
    series=vehiculo_texto
    xFmt="0"
    yFmt=num1
    colorPalette={['#2563eb', '#dc2626']}
    seriesOrder={[VEHICULO.turismo, VEHICULO.moto]}
    title="Hildakoak 1.000 milioi ibilgailu-km-ko, turismoz eta motoz"
/>

<p class="text-xs text-gray-500">Egileen kalkulua: hildako gidariak eta bidaiariak (DGT) zati Espainian ibilgailu mota bakoitzak egindako ibilgailu-km-ak (Eurostat, road_tf_vehmov, Garraio Ministerioaren kalkulua). 2016tik: lehenago moto-km-ak beste modu batera kalkulatzen ziren. Ez dago izendatzaile ofizialik oinezkoentzat, txirrindularientzat edo patineteentzat.</p>

### Adinaren eta sexuaren arabera

```sql edad
SELECT anio, grupo, grupo_orden, fallecidos, heridos_hospitalizados
FROM mother.vial_edad_sexo
WHERE dimension = 'edad' AND grupo <> 'No especifica'
    AND anio = (SELECT max(anio) FROM mother.vial_edad_sexo)
ORDER BY grupo_orden
```

```sql sexo
SELECT anio,
    sum(fallecidos) FILTER (WHERE grupo = 'Hombres') AS hombres,
    sum(fallecidos) FILTER (WHERE grupo = 'Mujeres') AS mujeres,
    100.0 * sum(fallecidos) FILTER (WHERE grupo = 'Hombres') / sum(fallecidos) AS hombres_pct
FROM mother.vial_edad_sexo
WHERE dimension = 'sexo'
GROUP BY anio
ORDER BY anio
```

```sql edad_europa
SELECT cod_pais, pais, edad, edad_orden, fallecidos_por_millon_hab
FROM mother.vial_europa_edad
WHERE cod_pais IN ('ES', 'EU27_2020') AND sexo = 'Total' AND edad_orden BETWEEN 1 AND 6
    AND anio = (SELECT max(anio) FROM mother.vial_europa_edad WHERE cod_pais = 'ES' AND fallecidos_por_millon_hab IS NOT NULL)
ORDER BY edad_orden, pais
```

```sql edad_max
SELECT arg_max(grupo, fallecidos) AS grupo, max(fallecidos) AS fallecidos FROM ${edad}
```

```sql edad_europa_max
SELECT arg_max(edad, fallecidos_por_millon_hab) AS edad, max(fallecidos_por_millon_hab) AS fallecidos_por_millon_hab
FROM ${edad_europa}
WHERE cod_pais = 'ES'
```

{sexo[sexo.length - 1]?.anio}. urteko 100 hildakotatik {formatNumber(sexo[sexo.length - 1]?.hombres_pct, 0)} gizonak ziren. Adinaren arabera, {edad[0]?.anio}. urtean hildako gehien izan zituen taldea {edadTexto(edad_max[0]?.grupo)} urtekoena izan zen ({formatNumber(edad_max[0]?.fallecidos, 0)}); adin bakoitzeko biztanleko, Eurostaten arabera, {edadTexto(edad_europa_max[0]?.edad)} urtekoena ({formatNumber(edad_europa_max[0]?.fallecidos_por_millon_hab, 0)} milioiko).

<BarChart
    data={etiquetar(edad, 'grupo_texto', (d) => edadTexto(d.grupo))}
    x=grupo_texto
    y=fallecidos
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Hildakoak adin-taldearen arabera, {edad[0]?.anio}"
/>

<BarChart
    data={etiquetar(etiquetar(edad_europa, 'edad_texto', (d) => edadTexto(d.edad)), 'pais_texto', (d) => SERIE[d.cod_pais])}
    x=edad_texto
    y=fallecidos_por_millon_hab
    series=pais_texto
    seriesOrder={[SERIE.ES, SERIE.EU27_2020]}
    type=grouped
    sort=false
    yFmt=num0
    colorPalette={['#dc2626', '#a3a3a3']}
    title="Hildakoak adin bakoitzeko milioi biztanleko: Espainia eta EB-27"
/>

<LineChart
    data={alargar(sexo, ['hombres', 'mujeres'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.hombres, SERIE.mujeres]}
    xFmt="0"
    yFmt=num0
    colorPalette={['#2563eb', '#db2777']}
    title="Hildakoak sexuaren arabera 1993tik"
/>

<p class="text-xs text-gray-500">Hildako kopurua adinaren eta sexuaren arabera: DGT. Adinaren araberako tasa: Eurostat (tran_sf_roadus), bere adin-taldeekin.</p>

## Non?

```sql zonas
SELECT anio, fallecidos_interurbanas AS interurbanas, fallecidos_urbanas AS urbanas,
    100.0 * fallecidos_urbanas / fallecidos AS urbanas_pct
FROM mother.vial_espana
WHERE fallecidos_urbanas IS NOT NULL
ORDER BY anio
```

Heriotza gehienak hirietatik kanpo gertatzen dira: {zonas[zonas.length - 1]?.anio}. urtean, hildakoen % {formatNumber(100 - zonas[zonas.length - 1]?.urbanas_pct, 0)} hiriarteko bideetan hil zen, eta % {formatNumber(zonas[zonas.length - 1]?.urbanas_pct, 0)} hiriko bideetan.

<BarChart
    data={alargar(zonas, ['interurbanas', 'urbanas'])}
    x=anio
    y=valor
    series=serie
    seriesOrder={[SERIE.interurbanas, SERIE.urbanas]}
    type=stacked
    xFmt="0"
    yFmt=num0
    colorPalette={['#dc2626', '#fca5a5']}
    title="Hildakoak hiriarteko eta hiriko bideetan 1993tik"
/>

```sql vias
SELECT tipo_via, tipo_via_orden, sum(accidentes) AS accidentes, sum(fallecidos) AS fallecidos,
    100.0 * sum(fallecidos) / sum(accidentes) AS fallecidos_por_100_accidentes, max(anio) AS anio
FROM mother.vial_tipo_via
WHERE anio = (SELECT max(anio) FROM mother.vial_tipo_via)
GROUP BY tipo_via, tipo_via_orden
ORDER BY tipo_via_orden
```

{vias[0]?.anio}. urtean, errepide konbentzionaletan {formatNumber(vias.find(d => d.tipo_via === 'convencional')?.fallecidos, 0)} pertsona hil ziren (biktimak eragindako 100 istripuko {formatNumber(vias.find(d => d.tipo_via === 'convencional')?.fallecidos_por_100_accidentes, 1)}); autobideetan eta autobietan, {formatNumber(vias.find(d => d.tipo_via === 'autopista')?.fallecidos, 0)} (100eko {formatNumber(vias.find(d => d.tipo_via === 'autopista')?.fallecidos_por_100_accidentes, 1)}), eta kaleetan, {formatNumber(vias.find(d => d.tipo_via === 'calle')?.fallecidos, 0)} (100eko {formatNumber(vias.find(d => d.tipo_via === 'calle')?.fallecidos_por_100_accidentes, 1)}).

<BarChart
    data={etiquetar(vias, 'tipo_via_texto', (d) => TIPO_VIA[d.tipo_via])}
    x=tipo_via_texto
    y=fallecidos
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    title="Hildakoak bide motaren arabera, {vias[0]?.anio}"
/>

<BarChart
    data={etiquetar(vias, 'tipo_via_texto', (d) => TIPO_VIA[d.tipo_via])}
    x=tipo_via_texto
    y=fallecidos_por_100_accidentes
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#7f1d1d"
    title="Hildakoak biktimak eragindako 100 istripuko, bide motaren arabera, {vias[0]?.anio}"
/>

<p class="text-xs text-gray-500">DGTren biktimak eragindako istripuen mikrodatuak. Errepide konbentzionalak: norabide bakoitzeko errei bakarrekoak (edo errei gehigarriarekin), norabideen artean bereizketa fisikorik gabe. Ez dago bide motaren araberako km-rik sare osorako, beraz ezin da bakoitzaren km-ko arriskua kalkulatu.</p>

## Noiz?

```sql horas
SELECT hora,
    CASE WHEN dia_semana <= 4 THEN 'laborable' WHEN dia_semana = 5 THEN 'viernes' ELSE 'finde' END AS tipo_dia,
    sum(fallecidos) / count(DISTINCT anio) / 52.18 / (CASE WHEN dia_semana <= 4 THEN 4 WHEN dia_semana = 5 THEN 1 ELSE 2 END) AS fallecidos_dia,
    min(anio) AS desde, max(anio) AS hasta
FROM mother.vial_horario
WHERE anio >= (SELECT max(anio) - 2 FROM mother.vial_horario)
GROUP BY hora, 2, CASE WHEN dia_semana <= 4 THEN 4 WHEN dia_semana = 5 THEN 1 ELSE 2 END
ORDER BY hora
```

```sql dias
SELECT dia_semana, sum(fallecidos) AS fallecidos, sum(accidentes) AS accidentes,
    100.0 * sum(fallecidos) / sum(accidentes) AS fallecidos_por_100_accidentes
FROM mother.vial_horario
WHERE anio >= (SELECT max(anio) - 2 FROM mother.vial_horario)
GROUP BY dia_semana
ORDER BY dia_semana
```

```sql horas_pico
SELECT tipo_dia, arg_max(hora, fallecidos_dia) AS hora
FROM ${horas}
GROUP BY tipo_dia
```

```sql dia_max
SELECT arg_max(dia_semana, fallecidos_por_100_accidentes) AS dia, max(fallecidos_por_100_accidentes) AS letalidad,
    arg_min(dia_semana, fallecidos_por_100_accidentes) AS dia_min, min(fallecidos_por_100_accidentes) AS letalidad_min
FROM ${dias}
```

Astelehenetik ostegunerako egun batean, hildako gehien dituen ordua {horas_pico.find(d => d.tipo_dia === 'laborable')?.hora}:00etakoa da; larunbat edo igande batean, {horas_pico.find(d => d.tipo_dia === 'finde')?.hora}:00etakoa. {DIA_ART[dia_max[0]?.dia]} istripuak dira larrienak (100eko {formatNumber(dia_max[0]?.letalidad, 1)} hildako), eta {DIA_ART[dia_max[0]?.dia_min]} istripuak, arinenak ({formatNumber(dia_max[0]?.letalidad_min, 1)}).

<BarChart
    data={etiquetar(horas, 'tipo_dia_texto', (d) => TIPO_DIA[d.tipo_dia])}
    x=hora
    y=fallecidos_dia
    series=tipo_dia_texto
    type=grouped
    xFmt="0"
    yFmt=num2
    seriesOrder={[TIPO_DIA.laborable, TIPO_DIA.viernes, TIPO_DIA.finde]}
    colorPalette={['#a3a3a3', '#f97316', '#dc2626']}
    title="Hildakoak istripuaren orduaren arabera: mota bakoitzeko egun baten batez bestekoa ({horas[0]?.desde}-{horas[0]?.hasta})"
/>

<BarChart
    data={etiquetar(dias, 'dia_texto', (d) => DIA[d.dia_semana])}
    x=dia_texto
    y=fallecidos_por_100_accidentes
    sort=false
    yFmt=num2
    fillColor="#7f1d1d"
    title="Hildakoak 100 istripuko, asteko egunaren arabera ({horas[0]?.desde}-{horas[0]?.hasta})"
/>

<p class="text-xs text-gray-500">DGTren biktimak eragindako istripuen mikrodatuak, argitaratutako azken hiru urteen batura. Egun baten batez bestekoa: ordu horretako hildakoak zati mota horretako egun kopuru gutxi gorabeherakoa (urtean 52,18 aste). 0 ordua = 0:00etatik 0:59ra.</p>

## Alkohola eta drogak

```sql toxicologia
SELECT * FROM mother.vial_toxicologia ORDER BY anio
```

```sql toxicologia_largo
SELECT anio, 'alcohol' AS sustancia, alcohol_pct AS porcentaje FROM mother.vial_toxicologia
UNION ALL
SELECT anio, 'drogas', drogas_pct FROM mother.vial_toxicologia
UNION ALL
SELECT anio, 'psicofarmacos', psicofarmacos_pct FROM mother.vial_toxicologia
ORDER BY anio
```

Toxikologiako Institutu Nazionalak {toxicologia[toxicologia.length - 1]?.anio}. urtean aztertutako {formatNumber(toxicologia[toxicologia.length - 1]?.conductores_analizados, 0)} gidari hildakoetatik, % {formatNumber(toxicologia[toxicologia.length - 1]?.positivos_pct, 1)}ek alkohola, drogak edo psikofarmakoak hartuak zituen: % {formatNumber(toxicologia[toxicologia.length - 1]?.alcohol_pct, 1)}ek alkohola, % {formatNumber(toxicologia[toxicologia.length - 1]?.drogas_pct, 1)}ek drogak eta % {formatNumber(toxicologia[toxicologia.length - 1]?.psicofarmacos_pct, 1)}ek psikofarmakoak.

<LineChart
    data={toxicologia}
    x=anio
    y=positivos_pct
    xFmt="0"
    yFmt=num1
    colorPalette={['#7c3aed']}
    title="Odolean alkohola, drogak edo psikofarmakoak zituzten gidari hildakoak (aztertutakoen %)"
/>

<BarChart
    data={etiquetar(toxicologia_largo, 'sustancia_texto', (d) => SUSTANCIA[d.sustancia])}
    x=anio
    y=porcentaje
    series=sustancia_texto
    type=grouped
    xFmt="0"
    yFmt=num1
    seriesOrder={[SUSTANCIA.alcohol, SUSTANCIA.drogas, SUSTANCIA.psicofarmacos]}
    colorPalette={['#dc2626', '#7c3aed', '#2563eb']}
    title="Substantzia bakoitzean positibo emandako gidari hildakoak (aztertutakoen %)"
/>

<p class="text-xs text-gray-500">Toxikologia eta Zientzia Forentseen Institutu Nazionalaren «Hallazgos toxicológicos en víctimas mortales de accidentes de tráfico» txostenak. Alkohola eta kokaina dituen gidari bat bi barretan zenbatzen da. 2021era arte alkohola odolean 0,3 g/l-tik aurrera zenbatzen zen; 2022tik, 0,1 g/l-tik aurrera, beraz 2022ko jauzia neurri batean irizpide-aldaketagatik da. Ez dira gidari hildako guztiak aztertzen: Kataluniak eta Euskadik beren zerbitzuak dituzte. 2016tik 2019ra guztizkoaren gaineko ehunekoa txostenak argitaratzen duenetik kalkulatzen da. DGTk ez du deskargatzeko tauletan argitaratzen hildakoek segurtasun-uhala edo kaskoa zeramaten ala ez, ezta abiadura ere.</p>

## Erkidegoka eta probintziaka

```sql provincias_mapa
SELECT cod AS cod_prov, nombre AS provincia, anio, fallecidos, fallecidos_por_millon_hab,
    fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM mother.vial_provincias
WHERE nivel = 'provincia' AND anio = (SELECT max(anio) FROM mother.vial_provincias)
```

```sql ccaa
SELECT cod AS cod_ccaa, nombre AS comunidad, anio, fallecidos, fallecidos_por_millon_hab,
    fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM mother.vial_provincias
WHERE nivel = 'ccaa' AND anio = (SELECT max(anio) FROM mother.vial_provincias)
ORDER BY fallecidos_por_millon_hab_3_anios DESC
```

<MapaEspana
    data={provincias_mapa}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="fallecidos_por_millon_hab_3_anios"
    valueFmt="num0"
    colorPalette={['#fef2f2', '#f87171', '#7f1d1d']}
    height={460}
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'fallecidos_por_millon_hab_3_anios', title: 'Hildakoak milioi biztanleko (3 urte)', fmt: 'num0'},
        {id: 'fallecidos_por_millon_hab', title: 'Milioi biztanleko (azken urtea)', fmt: 'num0'},
        {id: 'fallecidos', title: 'Hildakoak (azken urtea)', fmt: 'num0'},
        {id: 'heridos_hospitalizados_por_100k_hab', title: 'Ospitaleratutako zaurituak 100.000 biztanleko', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Hildakoak milioi biztanleko azken hiru urteetan ({provincias_mapa[0]?.anio - 2}-{provincias_mapa[0]?.anio}), istripuaren probintziaren arabera (ez bizilekuarenaren arabera). Errepide asko eta biztanle gutxi dituzten probintziak, eta igarobidekoak, altuago ateratzen dira: han beste probintzietako jendea ere hiltzen da.</p>

<BarChart
    data={ccaa}
    x=comunidad
    y=fallecidos_por_millon_hab_3_anios
    swapXY=true
    sort=false
    yFmt=num0
    fillColor="#dc2626"
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Hildakoak milioi biztanleko autonomia-erkidegoka ({ccaa[0]?.anio - 2}-{ccaa[0]?.anio})"
/>

```sql ccaa_serie
SELECT anio, nombre AS comunidad, fallecidos_por_millon_hab_3_anios
FROM mother.vial_provincias
WHERE nivel = 'ccaa' AND fallecidos_por_millon_hab_3_anios IS NOT NULL AND cod NOT IN ('18', '19')
ORDER BY anio, comunidad
```

<LineChart
    data={ccaa_serie}
    x=anio
    y=fallecidos_por_millon_hab_3_anios
    series=comunidad
    xFmt="0"
    yFmt=num0
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Hildakoak milioi biztanleko erkidegoka (hiru urteko batez bestekoa)"
/>

```sql provincias_tabla
SELECT provincia, fallecidos, fallecidos_por_millon_hab, fallecidos_por_millon_hab_3_anios, heridos_hospitalizados_por_100k_hab
FROM ${provincias_mapa}
ORDER BY fallecidos_por_millon_hab_3_anios DESC
```

<DataTable data={provincias_tabla} rows=10 search=true>
    <Column id=provincia title="Probintzia" />
    <Column id=fallecidos title="Hildakoak" fmt=num0 />
    <Column id=fallecidos_por_millon_hab title="Milioi biztanleko" fmt=num0 />
    <Column id=fallecidos_por_millon_hab_3_anios title="Milioiko (3 urte)" fmt=num0 contentType=bar barColor="#fecaca" />
    <Column id=heridos_hospitalizados_por_100k_hab title="Ospitaleratuak 100.000 biztanleko" fmt=num0 />
</DataTable>

<p class="text-xs text-gray-500">Ceuta eta Melilla, istripu gutxi eta errepide gutxi dituztenez, erkidegoen serietik kanpo geratzen dira. Biztanleria: INEren errolda (1996tik).</p>

## Espainia Europan

```sql comparativa_internacional
SELECT * FROM mother.internacional_ultimo
WHERE indicador_id = 'muertes_trafico'
```

{#if Array.from(comparativa_internacional ?? []).length > 0}

<Comparativa data={comparativa_internacional} decimales={1} />

{/if}

```sql europa_mapa
SELECT cod_pais, pais, anio, fallecidos_por_millon_hab AS valor
FROM mother.vial_europa
WHERE cod_pais <> 'EU27_2020' AND fallecidos_por_millon_hab IS NOT NULL
    AND anio = (SELECT max(anio) FROM mother.vial_europa WHERE cod_pais = 'ES' AND fallecidos_por_millon_hab IS NOT NULL)
```

<MapaMundo data={europa_mapa} vista="europa" decimales={0} unidad="hildako milioi biztanleko" sentido="negativo" title="Trafiko-istripuetako hildakoak milioi biztanleko, {europa_mapa[0]?.anio}" height={520} />

```sql europa_serie
SELECT anio, pais, fallecidos_por_millon_hab
FROM mother.vial_europa
WHERE cod_pais IN ('ES', 'DE', 'FR', 'IT', 'PT', 'EU27_2020') AND fallecidos_por_millon_hab IS NOT NULL
ORDER BY anio, pais
```

<LineChart
    data={europa_serie}
    x=anio
    y=fallecidos_por_millon_hab
    series=pais
    xFmt="0"
    yFmt=num0
    title="Hildakoak milioi biztanleko 2000tik"
/>

```sql objetivo
SELECT cod_pais, pais, anio, fallecidos, objetivo_2030, variacion_desde_2019_pct
FROM mother.vial_europa
WHERE anio = (SELECT max(anio) FROM mother.vial_europa WHERE cod_pais = 'ES' AND fallecidos IS NOT NULL)
    AND variacion_desde_2019_pct IS NOT NULL
    AND cod_pais IN ('EU27_2020','AT','BE','BG','CY','CZ','DE','DK','EE','GR','ES','FI','FR','HR','HU','IE','IT','LT','LU','LV','MT','NL','PL','PT','RO','SE','SI','SK')
ORDER BY variacion_desde_2019_pct
```

```sql objetivo_es
SELECT * FROM ${objetivo} WHERE cod_pais = 'ES'
```

Europar Batasunak errepideko hildakoak erdira murriztea du helburu 2019 eta 2030 artean. {objetivo_es[0]?.anio}. urtean Espainiak {formatNumber(objetivo_es[0]?.fallecidos, 0)} hildako izan zituen Eurostaten arabera, 2019an baino % {formatNumber(Math.abs(objetivo_es[0]?.variacion_desde_2019_pct), 1)} {objetivo_es[0]?.variacion_desde_2019_pct > 0 ? 'gehiago' : 'gutxiago'}; 2030erako helburua {formatNumber(objetivo_es[0]?.objetivo_2030, 0)} da. EB-27 osoan aldaketa % {formatNumber(objetivo.find(d => d.cod_pais === 'EU27_2020')?.variacion_desde_2019_pct, 1)} izan zen.

<BarChart
    data={objetivo}
    x=pais
    y=variacion_desde_2019_pct
    swapXY=true
    sort=false
    yFmt=num1
    fillColor="#2563eb"
    title="Hildakoen aldaketa 2019tik, %-tan (2030erako helburua: −% 50), {objetivo[0]?.anio}"
/>

```sql distancia
SELECT anio, pais, fallecidos_por_1000m_vehkm
FROM mother.vial_riesgo_distancia
WHERE cod_pais IN ('ES', 'DE', 'FR', 'GB', 'SE', 'US') AND anio >= 2000
ORDER BY anio, pais
```

<LineChart
    data={distancia}
    x=anio
    y=fallecidos_por_1000m_vehkm
    series=pais
    xFmt="0"
    yFmt=num1
    title="Hildakoak 1.000 milioi ibilgailu-km-ko: Espainia, beste herrialde batzuk eta Ameriketako Estatu Batuak"
/>

<p class="text-xs text-gray-500">Eurostat (sdg_11_40, Europako Batzordearen CARE datu-basetik abiatuta) Europako herrialdeentzat; ELGA / Garraioaren Nazioarteko Foroa egindako km-ko arriskurako, herrialde bakoitzak bere erara kalkulatzen duena. Italiak eta Portugalek ez dute ibilgailu-km-rik argitaratzen ELGAn.</p>

---

## Iturriak eta oharrak

- **Hildakoak, zaurituak eta istripuak 1993tik: [DGT, Istripuen Urtekari Estatistikoaren serie historikoak](https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Series-historicas-de-accidentes-con-victimas-fallecidos-30-dias-heridos-hospitalizados-y-heridos-no-hospitalizados-2024/)** (probintzia, erabiltzaile mota, adina, sexua eta eremua; ibilgailu-parkea). Hildakoak 30 egunera; 2010era arte, DGTk zuzenketa-faktoreekin kalkulatuak. Kataluniako eta Euskadiko datuak beren trafiko-zerbitzuek ematen dituzte.
- **Bide mota, eguna eta ordua: [DGT, biktimak eragindako istripuen mikrodatuak](https://www.dgt.es/menusecundario/dgt-en-cifras/dgt-en-cifras-resultados/dgt-en-cifras-detalle/Ficheros-de-microdatos-de-accidentes-con-victimas-2024/)** (errenkada bat istripu bakoitzeko, 2016tik), SpainFactsek bilduak.
- **1970etik 1992ra arteko hildakoak eta km-ko arriskua: [ELGA / Garraioaren Nazioarteko Foroa](https://data-explorer.oecd.org/)** (Annual road fatalities eta Transport safety indicators).
- **Alkohola eta drogak: [Toxikologia eta Zientzia Forentseen Institutu Nazionala](https://www.mjusticia.gob.es/es/institucional/organismos/instituto-nacional/documentacion/memorias)**, urteko txostenak: «Hallazgos toxicológicos en víctimas mortales de accidentes de tráfico».
- **Europa: [Eurostat](https://ec.europa.eu/eurostat/databrowser/view/sdg_11_40/default/table)** (sdg_11_40, tran_sf_roadus eta road_tf_vehmov). 2030eko helburua: [EBren bide-segurtasun esparrua 2021-2030](https://transport.ec.europa.eu/transport-themes/road-safety_es).
- **Biztanleria: INEren etengabeko errolda** (1996tik) eta Eurostat (lehenago).
- Egileen kalkuluak: 2003ren aldean salbatutako bizitzak eta km-ko arriskua motoz eta turismoz ([metodoa](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/vial.md)). INEren heriotza-ziurtagirien araberako trafiko-heriotzak (egoiliarrak, 30 eguneko eperik gabe) [Osasuna](/eu/sociedad/salud) orrian daude.

<LastRefreshed prefix="Datuak eguneratuta" />
