---
title: "Gizarte babesa: laguntzak eta prestazioak"
description: "Bizitzeko Gutxieneko Diru-sarrera, autonomia-erkidegoetako gutxieneko errentak, langabezia-prestazioak eta kotizazio gabeko pentsioak Espainian, erkidegoka eta probintziaka; gizarte-gastua funtzioka EBren aldean eta transferentziek zenbat pobrezia murrizten duten."
i18n_origen: 8e0b7a9a5b8b
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import MapaEspana from '../../../../../../../src/lib/components/MapaEspana.svelte';
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';
</script>

```sql gasto_es
SELECT anio, gasto_pib_pct, gasto_pps_hab, gasto_eur_hab_real, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.proteccion_gasto_funcion
WHERE cod_pais = 'ES' AND funcion = 'TOTAL' AND gasto_pib_pct IS NOT NULL
ORDER BY anio
```

```sql gasto_hitos
WITH es AS (SELECT * FROM mother.proteccion_gasto_funcion WHERE cod_pais = 'ES' AND funcion = 'TOTAL'),
ue AS (SELECT * FROM mother.proteccion_gasto_funcion WHERE cod_pais = 'EU27_2020' AND funcion = 'TOTAL'),
anio_comun AS (SELECT max(es.anio) AS anio FROM es JOIN ue USING (anio) WHERE es.gasto_pps_hab IS NOT NULL AND ue.gasto_pps_hab IS NOT NULL)
SELECT
    CAST(a.anio AS INTEGER) AS anio,
    es.gasto_pib_pct AS es_pib, ue.gasto_pib_pct AS ue_pib,
    es.gasto_pps_hab AS es_pps, ue.gasto_pps_hab AS ue_pps,
    100 * es.gasto_pps_hab / ue.gasto_pps_hab AS es_sobre_ue_pct,
    es.gasto_eur_hab_real AS es_eur_real, CAST(es.anio_base AS INTEGER) AS anio_base
FROM anio_comun a
JOIN es ON es.anio = a.anio
JOIN ue ON ue.anio = a.anio
```

```sql imv_es
SELECT fecha, anio, mes, hogares, beneficiarios, beneficiarios_menores, hogares_capi,
    cuantia_media_hogar_eur, cuantia_media_hogar_eur_real, beneficiarios_por_1000_hab, titulares_mujeres_pct,
    CASE mes WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(CAST(anio AS INTEGER) AS VARCHAR) AS mes_texto
FROM mother.proteccion_imv_mensual
WHERE nivel = 'pais'
ORDER BY fecha
```

```sql imv_hitos
SELECT
    u.mes_texto, u.hogares, u.beneficiarios, u.beneficiarios_menores, u.hogares_capi, u.cuantia_media_hogar_eur,
    u.beneficiarios_por_1000_hab, u.titulares_mujeres_pct,
    100 * u.beneficiarios_menores / u.beneficiarios AS menores_pct,
    u.mes AS mes_num, CAST(u.anio AS INTEGER) AS anio_num, p.mes AS mes_num_ini, CAST(p.anio AS INTEGER) AS anio_num_ini,
    p.mes_texto AS mes_ini, p.beneficiarios AS beneficiarios_ini,
    100 * (u.beneficiarios / p.beneficiarios - 1) AS var_beneficiarios_pct
FROM (SELECT * FROM ${imv_es} ORDER BY fecha DESC LIMIT 1) u,
     (SELECT * FROM ${imv_es} ORDER BY fecha LIMIT 1) p
```

```sql pobreza_es
SELECT anio, anio_renta, tasa_antes_todas_pct, tasa_antes_otras_pct, tasa_despues_pct,
    reduccion_pensiones_pp, reduccion_otras_pp, reduccion_otras_pct
FROM mother.proteccion_pobreza_transferencias
WHERE cod_pais = 'ES' AND edad = 'Total'
ORDER BY anio
```

```sql pobreza_hitos
SELECT
    CAST(es.anio AS INTEGER) AS anio, CAST(es.anio_renta AS INTEGER) AS anio_renta,
    es.tasa_antes_todas_pct AS es_antes_todas, es.tasa_antes_otras_pct AS es_antes_otras, es.tasa_despues_pct AS es_despues,
    es.reduccion_pensiones_pp AS es_red_pensiones, es.reduccion_otras_pp AS es_red_otras, es.reduccion_otras_pct AS es_red_otras_pct,
    ue.tasa_antes_otras_pct AS ue_antes_otras, ue.tasa_despues_pct AS ue_despues,
    ue.reduccion_otras_pp AS ue_red_otras, ue.reduccion_otras_pct AS ue_red_otras_pct
FROM mother.proteccion_pobreza_transferencias es
JOIN mother.proteccion_pobreza_transferencias ue ON ue.anio = es.anio AND ue.edad = es.edad AND ue.cod_pais = 'EU27_2020'
WHERE es.cod_pais = 'ES' AND es.edad = 'Total'
ORDER BY es.anio DESC
LIMIT 1
```

```sql paro_es
SELECT anio, meses, es_parcial, beneficiarios, contributiva, asistencial, rai, pae, tasa_cobertura_pct,
    gasto_meur_real, gasto_eur_hab_real, beneficiarios_por_1000_hab, cuantia_media_contributiva_eur_real,
    CAST(anio_base AS INTEGER) AS anio_base,
    CASE WHEN es_parcial THEN CAST(CAST(anio AS INTEGER) AS VARCHAR) || ' (incompleto)'
         ELSE CAST(CAST(anio AS INTEGER) AS VARCHAR) END AS anio_etiqueta
FROM mother.proteccion_desempleo_anual
ORDER BY anio
```

```sql paro_completos
SELECT * FROM ${paro_es} WHERE NOT es_parcial ORDER BY anio
```

```sql paro_hitos
SELECT
    CAST(u.anio AS INTEGER) AS anio, u.beneficiarios, u.contributiva, u.asistencial, u.tasa_cobertura_pct,
    u.gasto_meur_real, u.gasto_eur_hab_real, u.anio_base,
    CAST(m.anio AS INTEGER) AS anio_max, m.beneficiarios AS beneficiarios_max,
    (SELECT CAST(anio AS INTEGER) FROM ${paro_es} WHERE es_parcial) AS anio_parcial,
    (SELECT meses FROM ${paro_es} WHERE es_parcial) AS meses_parcial,
    (SELECT tasa_cobertura_pct FROM ${paro_es} WHERE es_parcial) AS cobertura_parcial,
    (SELECT CAST(anio AS INTEGER) FROM ${paro_completos} ORDER BY tasa_cobertura_pct LIMIT 1) AS anio_cobertura_min,
    (SELECT min(tasa_cobertura_pct) FROM ${paro_completos}) AS cobertura_min
FROM (SELECT * FROM ${paro_completos} ORDER BY anio DESC LIMIT 1) u,
     (SELECT * FROM ${paro_completos} ORDER BY beneficiarios DESC LIMIT 1) m
```

# 🤝 Gizarte babesa: laguntzak eta prestazioak

Etxeek zer laguntza jasotzen dituzten errenta falta zaienean (Bizitzeko Gutxieneko Diru-sarrera, erkidegoetako gutxieneko errentak, langabezia-prestazioak eta kotizazio gabeko pentsioak), Espainiak zenbat gastatzen duen gizarte babesean Europaren aldean eta transferentzia horiek zenbat pobrezia kentzen duten. Kotizaziopeko pentsioek beren orria dute: [Pentsioak](/eu/cuentas-publicas/pensiones).

<Grid cols=4>
    <KpiCard
        title="Gizarte babeseko gastua"
        value={gasto_hitos[0]?.es_pib}
        formattedValue="BPGaren % {formatNumber(gasto_hitos[0]?.es_pib, 1)}"
        period="{gasto_hitos[0]?.anio} · EB-27: % {formatNumber(gasto_hitos[0]?.ue_pib, 1)} · {formatNumber(gasto_hitos[0]?.es_eur_real, 0)} € biztanleko ({gasto_hitos[0]?.anio_base}ko eurotan)"
        source="Eurostat – ESSPROS"
        sparklineData={gasto_es.map(d => ({...d, y: d.gasto_pib_pct}))}
    />
    <KpiCard
        title="Bizitzeko Gutxieneko Diru-sarreraren onuradunak"
        value={imv_hitos[0]?.beneficiarios_por_1000_hab}
        formattedValue="{formatNumber(imv_hitos[0]?.beneficiarios_por_1000_hab, 1)} 1.000 biztanleko"
        period="{imv_hitos[0]?.anio_num}/{imv_hitos[0]?.mes_num} nomina · {formatNumber(imv_hitos[0]?.beneficiarios, 0)} pertsona {formatNumber(imv_hitos[0]?.hogares, 0)} etxetan"
        change={imv_hitos[0]?.var_beneficiarios_pct}
        changeUnit="%"
        changePeriod="{imv_hitos[0]?.anio_num_ini}/{imv_hitos[0]?.mes_num_ini}-rekin alderatuta"
        direction="neutral"
        source="Gizarte Segurantza"
        sparklineData={imv_es.map(d => ({...d, y: d.beneficiarios_por_1000_hab}))}
    />
    <KpiCard
        title="Langabezia-prestazioen estaldura"
        value={paro_hitos[0]?.cobertura_parcial}
        formattedValue="% {formatNumber(paro_hitos[0]?.cobertura_parcial, 1)}"
        period="{paro_hitos[0]?.anio_parcial}ko lehen {paro_hitos[0]?.meses_parcial} hilabeteen batez bestekoa · {paro_hitos[0]?.anio}: % {formatNumber(paro_hitos[0]?.tasa_cobertura_pct, 1)} eta {formatNumber(paro_hitos[0]?.beneficiarios, 0)} onuradun"
        source="Lan Ministerioa – PRD"
        sparklineData={paro_completos.map(d => ({...d, y: d.tasa_cobertura_pct}))}
    />
    <KpiCard
        title="Laguntzek kentzen duten pobrezia (pentsiorik gabe)"
        value={pobreza_hitos[0]?.es_red_otras_pct}
        formattedValue="% {formatNumber(pobreza_hitos[0]?.es_red_otras_pct, 0)}"
        period="aurreko pobrezia-arriskuarena ({pobreza_hitos[0]?.anio_renta}ko errenta) · EB-27: % {formatNumber(pobreza_hitos[0]?.ue_red_otras_pct, 0)}"
        direction="positive-up"
        source="Eurostat – EU-SILC"
        sparklineData={pobreza_es.map(d => ({...d, y: d.reduccion_otras_pct}))}
    />
</Grid>

<p class="text-xs text-gray-500">Urteen artean alderatzen diren euro-zifra guztiak inflaziotik deskontatuta daude (INEren KPIa Espainiarako, Eurostaten KPIHa herrialde bakoitzerako), eta lurraldeen artean alderatzen direnak biztanleko daude. Herrialdeak alderatzeko Eurostaten erosahalmen-estandarra (PPS) erabiltzen da, prezio-aldeak deskontatzen dituena.</p>

## Zenbat gastatzen du Espainiak gizarte babesean, eta zertan?

```sql gasto_paises_serie
SELECT anio, pais, gasto_pib_pct
FROM mother.proteccion_gasto_funcion
WHERE funcion = 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT') AND gasto_pib_pct IS NOT NULL
ORDER BY anio, pais
```

```sql gasto_funciones
SELECT funcion_nombre, orden, pais, gasto_pps_hab, gasto_pib_pct
FROM mother.proteccion_gasto_funcion
WHERE funcion <> 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT anio FROM ${gasto_hitos})
ORDER BY orden, pais
```

```sql gasto_diferencias
SELECT
    max(CASE WHEN cod_pais = 'ES' THEN gasto_pps_hab END) / max(CASE WHEN cod_pais = 'EU27_2020' THEN gasto_pps_hab END) * 100 AS ratio,
    funcion_nombre
FROM mother.proteccion_gasto_funcion
WHERE funcion IN ('FAM', 'UNE', 'HOU', 'EXCL') AND cod_pais IN ('ES', 'EU27_2020') AND anio = (SELECT anio FROM ${gasto_hitos})
GROUP BY funcion_nombre
ORDER BY funcion_nombre
```

```sql gasto_ranking
SELECT pais, gasto_pps_hab,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_gasto_funcion
WHERE funcion = 'TOTAL' AND (es_miembro_ue OR es_ue) AND anio = (SELECT anio FROM ${gasto_hitos}) AND gasto_pps_hab IS NOT NULL
ORDER BY gasto_pps_hab DESC
```

{gasto_hitos[0]?.anio}an, Espainiak bere BPGaren % {formatNumber(gasto_hitos[0]?.es_pib, 1)} eman zuen gizarte babeseko prestazioetara, EB-27ko batez besteko % {formatNumber(gasto_hitos[0]?.ue_pib, 1)}aren aldean. Biztanleko eta prezio-aldeak deskontatuta, Espainiako gastua Europakoaren % {formatNumber(gasto_hitos[0]?.es_sobre_ue_pct, 0)} da. Gehiena pentsioetara (zahartzaroa eta biziraupena) eta osasunera doa; familian eta seme-alabetan eta etxebizitzan dago Espainia batez bestekotik urrunen.

<LineChart
    data={gasto_paises_serie}
    x=anio
    y=gasto_pib_pct
    series=pais
    xFmt="0"
    yFmt='0.0"%"'
    yMin=15
    colorPalette={['#64748b', '#b91c1c', '#0f766e', '#7c3aed', '#f59e0b', '#1d4ed8']}
    title="Gizarte babeseko prestazioetako gastua, BPGaren %"
/>

<BarChart
    data={gasto_funciones}
    x=funcion_nombre
    y=gasto_pps_hab
    series=pais
    type=grouped
    sort=false
    swapXY=true
    yFmt='#,##0" PPS"'
    colorPalette={['#b91c1c', '#94a3b8']}
    height={420}
    title="Biztanleko gastua funtzioka {gasto_hitos[0]?.anio}an, erosahalmen-estandarrean (PPS)"
/>

<DataTable data={gasto_diferencias} rows=all>
    <Column id=funcion_nombre title="Funtzioa" />
    <Column id=ratio title="Espainiako biztanleko gastua, EB-27ko batez bestekoaren %" fmt='0"%"' contentType=bar barColor="#fecaca" />
</DataTable>

<BarChart
    data={gasto_ranking}
    x=pais
    y=gasto_pps_hab
    series=grupo
    swapXY=true
    sort=false
    yFmt='#,##0'
    colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
    height={560}
    title="Gizarte babeseko gastua biztanleko EBn ({gasto_hitos[0]?.anio}, PPS)"
/>

<p class="text-xs text-gray-500">Eurostat, Gizarte Babeseko Estatistika Integratuen Europako Sistema (ESSPROS). Prestazio guztiak barne, dirutan eta gauzatan, araubide guztietakoak (Gizarte Segurantza, administrazioak, mutualitateak eta derrigorrezko enpresa-planak). Gaixotasunak osasun-laguntza publikoa barne hartzen du. Azken urtea behin-behinekoa izan daiteke.</p>

## Zenbat pobrezia kentzen dute gizarte-transferentziek?

```sql pobreza_grafico
SELECT anio, 'Sin ninguna transferencia (ni pensiones)' AS medida, tasa_antes_todas_pct AS pct FROM ${pobreza_es}
UNION ALL
SELECT anio, 'Con las pensiones, sin las demás ayudas', tasa_antes_otras_pct FROM ${pobreza_es}
UNION ALL
SELECT anio, 'Con todas las transferencias', tasa_despues_pct FROM ${pobreza_es}
ORDER BY anio, medida
```

```sql pobreza_edades
SELECT edad, orden, pais, reduccion_otras_pct
FROM mother.proteccion_pobreza_transferencias
WHERE cod_pais IN ('ES', 'EU27_2020') AND edad <> 'Total' AND anio = (SELECT anio FROM ${pobreza_hitos})
ORDER BY orden, pais
```

```sql pobreza_paises
SELECT pais, reduccion_otras_pct,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_pobreza_transferencias
WHERE edad = 'Total' AND (es_miembro_ue OR es_ue) AND anio = (SELECT anio FROM ${pobreza_hitos}) AND reduccion_otras_pct IS NOT NULL
ORDER BY reduccion_otras_pct DESC
```

Gizarte-transferentziarik gabe, Espainiako biztanleriaren % {formatNumber(pobreza_hitos[0]?.es_antes_todas, 1)} pobrezia-arriskuan egongo zen {pobreza_hitos[0]?.anio_renta}ko errentarekin. Erretiro- eta biziraupen-pentsioek tasa hori {formatNumber(pobreza_hitos[0]?.es_red_pensiones, 1)} puntu jaisten dute, % {formatNumber(pobreza_hitos[0]?.es_antes_otras, 1)} arte. Gainerako laguntzek (langabezia, familia, desgaitasuna, Bizitzeko Gutxieneko Diru-sarrera, gutxieneko errentak, etxebizitza...) beste {formatNumber(pobreza_hitos[0]?.es_red_otras, 1)} puntu jaisten dute, % {formatNumber(pobreza_hitos[0]?.es_despues, 1)} arte: geratzen zen pobreziaren % {formatNumber(pobreza_hitos[0]?.es_red_otras_pct, 0)} kentzen dute, EB-27ko batez besteko % {formatNumber(pobreza_hitos[0]?.ue_red_otras_pct, 0)}aren aldean.

<LineChart
    data={pobreza_grafico}
    x=anio
    y=pct
    series=medida
    xFmt="0"
    yFmt='0.0"%"'
    colorPalette={['#64748b', '#f59e0b', '#b91c1c']}
    title="Espainia: pobrezia-arriskua transferentzien aurretik eta ondoren, biztanleriaren % (inkestaren urtea)"
/>

<Grid cols=2>
    <BarChart
        data={pobreza_edades}
        x=edad
        y=reduccion_otras_pct
        series=pais
        type=grouped
        sort=false
        yFmt='0"%"'
        colorPalette={['#b91c1c', '#94a3b8']}
        title="Pentsioez bestelako laguntzek kentzen duten pobreziaren %, adinaren arabera ({pobreza_hitos[0]?.anio})"
    />
    <BarChart
        data={pobreza_paises}
        x=pais
        y=reduccion_otras_pct
        series=grupo
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="Pentsioez bestelako laguntzek kentzen duten pobreziaren % ({pobreza_hitos[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Pobrezia-arriskua: kontsumo-unitateko errenta herrialde bakoitzeko medianaren % 60tik behera. Urte bateko inkestak (EU-SILC; Espainian, INEren Bizi Baldintzen Inkesta) aurreko urteko errenta neurtzen du. «Transferentzien aurreko» tasak kalkulu kontablea dira: prestazioak errentatik kentzen dituzte jokabide-aldaketarik suposatu gabe; beraz, laguntzen pisua neurtzen dute, ez existituko ez balira zer gertatuko litzatekeen.</p>

## Zenbat pobrezia kentzen du BPGaren puntu bakoitzak? (egileen kalkulua)

```sql eficacia
SELECT pais, cod_pais, pp_por_punto_pib, reduccion_otras_pp, gasto_otras_pib_pct, puesto_ue, CAST(anio AS INTEGER) AS anio,
    CAST(anio_renta AS INTEGER) AS anio_renta,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_eficacia
WHERE (es_miembro_ue OR es_ue) AND anio = (SELECT max(anio) FROM mother.proteccion_eficacia WHERE cod_pais = 'ES')
ORDER BY pp_por_punto_pib DESC
```

```sql eficacia_hitos
SELECT
    max(CASE WHEN cod_pais = 'ES' THEN pp_por_punto_pib END) AS es, max(CASE WHEN cod_pais = 'EU27_2020' THEN pp_por_punto_pib END) AS ue,
    max(CASE WHEN cod_pais = 'ES' THEN puesto_ue END) AS puesto, count(*) FILTER (WHERE puesto_ue IS NOT NULL) AS n,
    max(CASE WHEN cod_pais = 'ES' THEN gasto_otras_pib_pct END) AS es_gasto, max(CASE WHEN cod_pais = 'EU27_2020' THEN gasto_otras_pib_pct END) AS ue_gasto,
    max(CASE WHEN cod_pais = 'ES' THEN reduccion_otras_pp END) AS es_red, max(CASE WHEN cod_pais = 'EU27_2020' THEN reduccion_otras_pp END) AS ue_red,
    max(anio) AS anio, max(anio_renta) AS anio_renta
FROM ${eficacia}
```

```sql eficacia_serie
SELECT anio, pais, pp_por_punto_pib
FROM mother.proteccion_eficacia
WHERE cod_pais IN ('ES', 'EU27_2020', 'DE', 'FR', 'IT', 'PT')
ORDER BY anio, pais
```

Kopuru desberdinak gastatzen dituzten herrialdeak alderatzeko, pentsioez bestelako laguntzek kentzen dituzten pobrezia-puntuak laguntza horiek dirutan kostatzen dutenarekin zatitzen ditugu, BPGaren %tan. {eficacia_hitos[0]?.anio_renta}ko errentarekin, Espainiak {formatNumber(eficacia_hitos[0]?.es, 2)} pobrezia-puntu murriztu zituen gastatutako BPGaren puntu bakoitzeko ({formatNumber(eficacia_hitos[0]?.es_red, 1)} puntu, BPGaren % {formatNumber(eficacia_hitos[0]?.es_gasto, 1)}eko gastuarekin), EB-27ko batez besteko {formatNumber(eficacia_hitos[0]?.ue, 2)}aren aldean ({formatNumber(eficacia_hitos[0]?.ue_red, 1)} puntu % {formatNumber(eficacia_hitos[0]?.ue_gasto, 1)}arekin). EBko {eficacia_hitos[0]?.n} herrialdeetatik {eficacia_hitos[0]?.puesto}. postuan dago.

<Grid cols=2>
    <BarChart
        data={eficacia}
        x=pais
        y=pp_por_punto_pib
        series=grupo
        swapXY=true
        sort=false
        yFmt="0.00"
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="Laguntzetan gastatutako BPGaren puntu bakoitzeko murriztutako pobrezia-puntuak ({eficacia_hitos[0]?.anio}ko inkesta)"
    />
    <LineChart
        data={eficacia_serie}
        x=anio
        y=pp_por_punto_pib
        series=pais
        xFmt="0"
        yFmt="0.00"
        colorPalette={['#64748b', '#b91c1c', '#0f766e', '#7c3aed', '#f59e0b', '#1d4ed8']}
        title="BPGaren puntu bakoitzeko murriztutako pobrezia-puntuak, seriea"
    />
</Grid>

<p class="text-xs text-gray-500">Egileen kalkulua Eurostaten datuetatik abiatuta (ilc_li10, ilc_li02 eta ESSPROS). Gastua: gaixotasun, desgaitasun, familia eta seme-alaba, langabezia eta gizarte-bazterketako diru-prestazioak, gehi etxebizitza-laguntzak, errentaren urtekoak. Balio altu bat etxe pobreei ondo zuzendutako laguntzengatik izan daiteke, edo etxe asko atalasearen azpitik justu daudelako. Metodoa eta mugak: <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/proteccion.md">docs/elaboracion-propia/proteccion.md</a>.</p>

## Errentaren araberako laguntzak

```sql condicionadas_paises
SELECT pais, condicionadas_cuota_pct AS cuota,
    CASE WHEN cod_pais = 'ES' THEN 'España' WHEN cod_pais = 'EU27_2020' THEN 'UE-27' ELSE 'Otros' END AS grupo
FROM mother.proteccion_condicionadas
WHERE funcion = 'TOTAL' AND (es_miembro_ue OR es_ue)
    AND anio = (SELECT max(anio) FROM mother.proteccion_condicionadas WHERE funcion = 'TOTAL' AND cod_pais = 'EU27_2020')
ORDER BY condicionadas_cuota_pct DESC
```

```sql condicionadas_funcion
SELECT funcion_nombre, orden, pais, condicionadas_cuota_pct AS cuota, CAST(anio AS INTEGER) AS anio
FROM mother.proteccion_condicionadas
WHERE funcion <> 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020')
    AND anio = (SELECT max(anio) FROM mother.proteccion_condicionadas WHERE funcion = 'TOTAL' AND cod_pais = 'EU27_2020')
ORDER BY orden, pais
```

```sql condicionadas_hitos
SELECT CAST(anio AS INTEGER) AS anio,
    max(CASE WHEN cod_pais = 'ES' THEN condicionadas_cuota_pct END) AS es_cuota,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN condicionadas_cuota_pct END) AS ue_cuota,
    max(CASE WHEN cod_pais = 'ES' THEN condicionadas_pib_pct END) AS es_pib,
    max(CASE WHEN cod_pais = 'EU27_2020' THEN condicionadas_pib_pct END) AS ue_pib
FROM mother.proteccion_condicionadas
WHERE funcion = 'TOTAL' AND cod_pais IN ('ES', 'EU27_2020')
    AND anio = (SELECT max(anio) FROM mother.proteccion_condicionadas WHERE funcion = 'TOTAL' AND cod_pais = 'EU27_2020')
GROUP BY anio
```

Europako gizarte babesaren zatirik handiena ez dago jasotzen duenaren errentaren mende: kotizatu izanagatik jasotzen da (pentsioak, kotizaziopeko langabezia) edo talde bateko kide izateagatik (osasuna, seme-alabengatiko prestazio unibertsalak). {condicionadas_hitos[0]?.anio}an, Espainiako gizarte-gastuaren % {formatNumber(condicionadas_hitos[0]?.es_cuota, 1)} errenta-maila jakin bat ez gainditzearen baldintzapean zegoen (BPGaren % {formatNumber(condicionadas_hitos[0]?.es_pib, 1)}), EB-27ko % {formatNumber(condicionadas_hitos[0]?.ue_cuota, 1)}aren aldean.

<Grid cols=2>
    <BarChart
        data={condicionadas_funcion}
        x=funcion_nombre
        y=cuota
        series=pais
        type=grouped
        swapXY=true
        sort=false
        yFmt='0"%"'
        colorPalette={['#b91c1c', '#94a3b8']}
        height={420}
        title="Funtzio bakoitzeko gastuaren % errentaren araberakoa ({condicionadas_hitos[0]?.anio})"
    />
    <BarChart
        data={condicionadas_paises}
        x=pais
        y=cuota
        series=grupo
        swapXY=true
        sort=false
        yFmt='0.0"%"'
        colorPalette={['#94a3b8', '#b91c1c', '#1d4ed8']}
        height={560}
        title="Gizarte-gastuaren % errentaren araberakoa ({condicionadas_hitos[0]?.anio})"
    />
</Grid>

<p class="text-xs text-gray-500">Eurostat, ESSPROS funtzioka eta baliabide-baldintzaren arabera («means-tested»). Guztizkoa zortzi funtzioen batura da, Eurostatek ez baitu jada agregatua argitaratzen.</p>

## Bizitzeko Gutxieneko Diru-sarrera

```sql imv_grafico
SELECT fecha, 'Beneficiarios' AS medida, beneficiarios AS personas FROM ${imv_es}
UNION ALL
SELECT fecha, 'De ellos, menores de 18 años', beneficiarios_menores FROM ${imv_es}
UNION ALL
SELECT fecha, 'Hogares', hogares FROM ${imv_es}
ORDER BY fecha, medida
```

```sql imv_provincias
SELECT i.cod AS cod_prov, i.nombre AS provincia, '/eu' || t.ruta AS ruta, i.beneficiarios_por_1000_hab, i.beneficiarios, i.hogares,
    i.cuantia_media_hogar_eur
FROM mother.proteccion_imv_mensual i
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = i.cod
WHERE i.nivel = 'provincia' AND i.fecha = (SELECT max(fecha) FROM mother.proteccion_imv_mensual)
ORDER BY i.beneficiarios_por_1000_hab DESC
```

```sql imv_ccaa
SELECT i.nombre AS comunidad, '/eu' || t.ruta AS ruta, i.beneficiarios_por_1000_hab, i.beneficiarios, i.hogares, i.hogares_capi,
    i.cuantia_media_hogar_eur, i.titulares_mujeres_pct
FROM mother.proteccion_imv_mensual i
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = i.cod
WHERE i.nivel = 'ccaa' AND i.fecha = (SELECT max(fecha) FROM mother.proteccion_imv_mensual)
ORDER BY i.beneficiarios_por_1000_hab DESC
```

```sql imv_extremos
SELECT arg_max(provincia, beneficiarios_por_1000_hab) AS prov_max, max(beneficiarios_por_1000_hab) AS max_tasa,
    arg_min(provincia, beneficiarios_por_1000_hab) AS prov_min, min(beneficiarios_por_1000_hab) AS min_tasa
FROM ${imv_provincias}
```

Bizitzeko Gutxieneko Diru-sarrera (IMV) diru-sarrera nahikorik ez duten etxeentzako estatuko prestazioa da, 2020ko ekainetik indarrean. {imv_hitos[0]?.anio_num}/{imv_hitos[0]?.mes_num} nominan {formatNumber(imv_hitos[0]?.hogares, 0)} etxek jasotzen zuten, eta haietan {formatNumber(imv_hitos[0]?.beneficiarios, 0)} pertsona bizi dira, 1.000 biztanletik {formatNumber(imv_hitos[0]?.beneficiarios_por_1000_hab, 1)}. Onuradunen % {formatNumber(imv_hitos[0]?.menores_pct, 0)} adingabeak dira eta {formatNumber(imv_hitos[0]?.hogares_capi, 0)} etxek haurrentzako laguntza-osagarria jasotzen dute. Batez besteko zenbatekoa {formatNumber(imv_hitos[0]?.cuantia_media_hogar_eur, 0)} € izan zen hilean etxeko, eta titularren % {formatNumber(imv_hitos[0]?.titulares_mujeres_pct, 0)} emakumeak dira.

<LineChart
    data={imv_grafico}
    x=fecha
    y=personas
    series=medida
    yFmt='#,##0'
    colorPalette={['#b91c1c', '#f59e0b', '#1d4ed8']}
    title="Bizitzeko Gutxieneko Diru-sarrera: hilero nominan dauden etxeak eta onuradunak"
/>

IMV jasotzen duten biztanleen proportzioa 1.000ko {formatNumber(imv_extremos[0]?.min_tasa, 1)}tik ({imv_extremos[0]?.prov_min}) {formatNumber(imv_extremos[0]?.max_tasa, 1)}ra ({imv_extremos[0]?.prov_max}) doa.

<MapaEspana
    data={imv_provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="beneficiarios_por_1000_hab"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#fef2f2', '#f87171', '#991b1b']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Gizarte Segurantza"
    title="IMVren onuradunak 1.000 biztanleko ({imv_hitos[0]?.anio_num}/{imv_hitos[0]?.mes_num})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_1000_hab', title: '1.000 biztanleko', fmt: '0.0'},
        {id: 'beneficiarios', title: 'Onuradunak', fmt: 'num0'},
        {id: 'hogares', title: 'Etxeak', fmt: 'num0'},
        {id: 'cuantia_media_hogar_eur', title: 'Batez besteko zenbatekoa etxeko', fmt: '#,##0" €"'}
    ]}
/>

<DataTable data={imv_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=beneficiarios_por_1000_hab title="Onuradunak 1.000 biztanleko" fmt='0.0' contentType=bar barColor="#fecaca" />
    <Column id=beneficiarios title="Onuradunak" fmt=num0 />
    <Column id=hogares title="Etxeak" fmt=num0 />
    <Column id=hogares_capi title="Haurrentzako osagarria duten etxeak" fmt=num0 />
    <Column id=cuantia_media_hogar_eur title="Batez besteko zenbatekoa etxeko (€/hilean)" fmt='#,##0' />
    <Column id=titulares_mujeres_pct title="Emakume titularrak" fmt='0"%"' />
</DataTable>

<p class="text-xs text-gray-500">Gizarte Segurantza, IMVren estatistika (hileko nomina erkidegoka eta probintziaka). Gizarte Segurantzaren webguneak 2024ko urtarriletik argitaratzen ditu liburuak (2024ko uztaila falta da). Euskadik eta Nafarroak 2022tik kudeatzen dute IMV: haien datuak diru-sarrerak bermatzeko zerbitzuek ematen dituzte. Batez besteko zenbatekoak ez ditu atzerapenak barne hartzen eta hilabete bakoitzeko eurotan dago.</p>

### Errenta baxuko zenbat pertsonarengana iristen da IMV? (egileen kalkulua)

```sql cobertura
SELECT c.cod AS cod_prov, c.nombre AS provincia, '/eu' || t.ruta AS ruta, c.cobertura_40_pct, c.cobertura_60_pct, c.bajo_40_pct,
    c.personas_bajo_40, c.beneficiarios_imv, CAST(c.anio AS INTEGER) AS anio, c.meses_imv
FROM mother.proteccion_imv_cobertura c
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = c.cod
WHERE c.nivel = 'provincia' AND c.anio = (SELECT max(anio) FROM mother.proteccion_imv_cobertura)
ORDER BY c.cobertura_40_pct DESC
```

```sql cobertura_hitos
SELECT CAST(anio AS INTEGER) AS anio, cobertura_40_pct, cobertura_60_pct, bajo_40_pct, personas_bajo_40, beneficiarios_imv, meses_imv,
    (SELECT arg_max(provincia, cobertura_40_pct) FROM ${cobertura}) AS prov_max,
    (SELECT max(cobertura_40_pct) FROM ${cobertura}) AS max_cob,
    (SELECT arg_min(provincia, cobertura_40_pct) FROM ${cobertura}) AS prov_min,
    (SELECT min(cobertura_40_pct) FROM ${cobertura}) AS min_cob
FROM mother.proteccion_imv_cobertura
WHERE nivel = 'pais' AND anio = (SELECT max(anio) FROM mother.proteccion_imv_cobertura)
```

INEren Etxeetako Errenta Banaketaren Atlasak, Ogasunaren datuekin egina, probintzia bakoitzeko biztanleriaren zer zatik duen kontsumo-unitateko diru-sarrera Espainiako medianaren % 40tik behera kalkulatzen du, pobrezia larriaren atalasea. {cobertura_hitos[0]?.anio}an biztanleriaren % {formatNumber(cobertura_hitos[0]?.bajo_40_pct, 1)} ziren, {formatNumber(cobertura_hitos[0]?.personas_bajo_40, 0)} biztanle inguru. Urte horretan IMV batez beste {formatNumber(cobertura_hitos[0]?.beneficiarios_imv, 0)} pertsonarengana iritsi zen: {formatNumber(cobertura_hitos[0]?.cobertura_40_pct, 0)} atalase horren azpiko 100 pertsonako (eta {formatNumber(cobertura_hitos[0]?.cobertura_60_pct, 0)} % 60aren azpiko 100eko). Probintzien artean, proportzioa {formatNumber(cobertura_hitos[0]?.min_cob, 0)}tik ({cobertura_hitos[0]?.prov_min}) {formatNumber(cobertura_hitos[0]?.max_cob, 0)}ra ({cobertura_hitos[0]?.prov_max}) doa.

<MapaEspana
    data={cobertura}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="cobertura_40_pct"
    valueFmt='0'
    link="ruta"
    colorPalette={['#fff7ed', '#fb923c', '#9a3412']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Gizarte Segurantza eta INE"
    title="IMVren onuradunak medianaren % 40aren azpiko 100 pertsonako ({cobertura_hitos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'cobertura_40_pct', title: 'IMV % 40aren azpiko 100 pertsonako', fmt: '0'},
        {id: 'bajo_40_pct', title: '% 40aren azpiko biztanleria (%)', fmt: '0.0"%"'},
        {id: 'beneficiarios_imv', title: 'IMVren onuradunak (batez bestekoa)', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Egileen kalkulua Gizarte Segurantzaren (IMV, urtean argitaratutako {cobertura_hitos[0]?.meses_imv} hilabeteen batez bestekoa) eta INEren (Etxeetako Errenta Banaketaren Atlasa, 53694 taula, eta errolda) datuetatik abiatuta. Ez da estaldura-tasa zentzu hertsian: IMVk errenta eta ondarea beste modu batera neurtzen ditu, laguntzarekin berarekin atalasea gainditzen duten pertsonak barne hartzen ditu eta Atlasak ez ditu salbuetsitako errentak jasotzen. Probintziak elkarren artean alderatzeko balio du. Metodoa: <a href="https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/proteccion.md">docs/elaboracion-propia/proteccion.md</a>.</p>

## Autonomia-erkidegoetako gutxieneko errentak

```sql rmi_es
SELECT anio, titulares, perceptores, gasto_eur_real / 1e6 AS gasto_meur_real, gasto_eur_hab_real, perceptores_por_1000_hab,
    cuantia_basica_eur_real, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.proteccion_rentas_minimas
WHERE nivel = 'pais'
ORDER BY anio
```

```sql rmi_hitos
SELECT CAST(u.anio AS INTEGER) AS anio, u.perceptores, u.titulares, u.gasto_meur_real, u.perceptores_por_1000_hab, u.anio_base,
    CAST(m.anio AS INTEGER) AS anio_max, m.perceptores AS perceptores_max, m.gasto_meur_real AS gasto_max
FROM (SELECT * FROM ${rmi_es} ORDER BY anio DESC LIMIT 1) u,
     (SELECT * FROM ${rmi_es} ORDER BY gasto_meur_real DESC LIMIT 1) m
```

```sql rmi_ccaa
SELECT r.nombre AS comunidad, '/eu' || t.ruta AS ruta, r.gasto_eur_hab_real, r.perceptores_por_1000_hab, r.perceptores, r.titulares,
    r.cuantia_basica_eur, i.beneficiarios_por_1000_hab AS imv_por_1000_hab, CAST(r.anio AS INTEGER) AS anio
FROM mother.proteccion_rentas_minimas r
LEFT JOIN mother.territorios t ON t.nivel = 'ccaa' AND t.cod = r.cod
LEFT JOIN (
    SELECT cod, anio, avg(beneficiarios_por_1000_hab) AS beneficiarios_por_1000_hab
    FROM mother.proteccion_imv_mensual WHERE nivel = 'ccaa' GROUP BY cod, anio
) i ON i.cod = r.cod AND i.anio = r.anio
WHERE r.nivel = 'ccaa' AND r.anio = (SELECT max(anio) FROM mother.proteccion_rentas_minimas WHERE nivel = 'ccaa')
ORDER BY r.gasto_eur_hab_real DESC
```

```sql rmi_ccaa_grafico
SELECT comunidad, 'Renta mínima autonómica (perceptores)' AS prestacion, perceptores_por_1000_hab AS por_1000 FROM ${rmi_ccaa}
UNION ALL
SELECT comunidad, 'Ingreso Mínimo Vital (beneficiarios, media del año)', imv_por_1000_hab FROM ${rmi_ccaa}
ORDER BY comunidad, prestacion
```

IMVren aurretik, erkidego bakoitzak bere gizarteratzeko gutxieneko errenta zuen, eta osagarri gisa edo prestazio propio gisa mantentzen dute. {rmi_hitos[0]?.anio}an autonomia-erkidegoetako gutxieneko errentek {formatNumber(rmi_hitos[0]?.perceptores, 0)} pertsona artatu zituzten ({formatNumber(rmi_hitos[0]?.titulares, 0)} titular), {rmi_hitos[0]?.anio_base}ko {formatNumber(rmi_hitos[0]?.gasto_meur_real, 0)} milioi euroko gastuarekin. Gasturik handiena {rmi_hitos[0]?.anio_max}an izan zen: {formatNumber(rmi_hitos[0]?.gasto_max, 0)} milioi gaurko eurotan. Erkidegoen arteko aldeak oso handiak dira.

<Grid cols=2>
    <BarChart
        data={rmi_es}
        x=anio
        y=gasto_meur_real
        xFmt="0"
        yFmt='#,##0'
        fillColor="#0f766e"
        title="Autonomia-erkidegoetako gutxieneko errentetako gastua, {rmi_hitos[0]?.anio_base}ko milioi eurotan"
    />
    <LineChart
        data={rmi_es}
        x=anio
        y=perceptores_por_1000_hab
        xFmt="0"
        yFmt="0.0"
        lineColor="#0f766e"
        title="Gutxieneko errenten hartzaileak 1.000 biztanleko"
    />
</Grid>

<BarChart
    data={rmi_ccaa_grafico}
    x=comunidad
    y=por_1000
    series=prestacion
    type=grouped
    swapXY=true
    yFmt='0.0'
    colorPalette={['#0f766e', '#b91c1c']}
    height={560}
    echartsOptions={{ eventos: { gobiernos: false } }}
    title="Autonomia-erkidegoko gutxieneko errenta eta IMV dituzten pertsonak 1.000 biztanleko ({rmi_ccaa[0]?.anio})"
/>

<DataTable data={rmi_ccaa} link=ruta rows=all showLinkCol=false>
    <Column id=comunidad title="Erkidegoa" />
    <Column id=gasto_eur_hab_real title="Gastua biztanleko (€)" fmt='#,##0.0' contentType=bar barColor="#99f6e4" />
    <Column id=perceptores_por_1000_hab title="Hartzaileak 1.000 biztanleko" fmt='0.0' />
    <Column id=perceptores title="Hartzaileak" fmt=num0 />
    <Column id=titulares title="Titularrak" fmt=num0 />
    <Column id=cuantia_basica_eur title="Oinarrizko zenbatekoa (€/hilean)" fmt='#,##0' />
    <Column id=imv_por_1000_hab title="IMV 1.000 biztanleko" fmt='0.0' />
</DataTable>

<p class="text-xs text-gray-500">Gizarte Eskubideen Ministerioa, Gizarteratzeko Gutxieneko Errenten Txostena. Pertsonak urtean zehar artatutakoak dira, ez data jakin batean, beraz ezin dira besterik gabe IMVkoekin batu (hileko nomina bakoitzekoak). Erkidego batzuek ez dute etxeko kide menpekoen berri ematen. Oinarrizko zenbatekoa: pertsona bakar batek hilean jasotzen duena, urteko eurotan.</p>

## Langabezia-prestazioak

```sql paro_tipos
SELECT anio_etiqueta, anio, 'Contributiva' AS tipo, contributiva AS beneficiarios FROM ${paro_es}
UNION ALL
SELECT anio_etiqueta, anio, 'Subsidio (asistencial)', asistencial FROM ${paro_es}
UNION ALL
SELECT anio_etiqueta, anio, 'Renta activa de inserción', rai FROM ${paro_es}
UNION ALL
SELECT anio_etiqueta, anio, 'Programa de activación', pae FROM ${paro_es}
ORDER BY anio, tipo
```

```sql paro_gasto
SELECT anio, gasto_meur_real, gasto_eur_hab_real FROM ${paro_completos} WHERE gasto_meur_real IS NOT NULL ORDER BY anio
```

{paro_hitos[0]?.anio}an {formatNumber(paro_hitos[0]?.beneficiarios, 0)} pertsonak jaso zuten batez beste langabezia-prestazio bat ({formatNumber(paro_hitos[0]?.contributiva, 0)}k kotizaziopekoa eta {formatNumber(paro_hitos[0]?.asistencial, 0)}k sorospen bat), {paro_hitos[0]?.anio_max}ko {formatNumber(paro_hitos[0]?.beneficiarios_max, 0)}ko gehienekotik urrun. Estaldura-tasa ofiziala, onuradunak aurretik lan egin duten erregistratutako langabeekin alderatzen dituena, % {formatNumber(paro_hitos[0]?.tasa_cobertura_pct, 1)} izan zen (seriearen minimoa: % {formatNumber(paro_hitos[0]?.cobertura_min, 1)}, {paro_hitos[0]?.anio_cobertura_min}an). Gastua {paro_hitos[0]?.anio_base}ko {formatNumber(paro_hitos[0]?.gasto_meur_real, 0)} milioi euro izan zen, {formatNumber(paro_hitos[0]?.gasto_eur_hab_real, 0)} € biztanleko.

<BarChart
    data={paro_tipos}
    x=anio_etiqueta
    y=beneficiarios
    series=tipo
    type=stacked
    sort=false
    yFmt='#,##0'
    colorPalette={['#1d4ed8', '#f59e0b', '#7c3aed', '#94a3b8']}
    title="Langabezia-prestazioen onuradunak, urteko batez bestekoa"
/>

<Grid cols=2>
    <LineChart
        data={paro_completos}
        x=anio
        y=tasa_cobertura_pct
        xFmt="0"
        yFmt='0.0"%"'
        lineColor="#1d4ed8"
        title="Langabezia-prestazioen estaldura-tasa ofiziala"
    />
    <BarChart
        data={paro_gasto}
        x=anio
        y=gasto_eur_hab_real
        xFmt="0"
        yFmt='#,##0" €"'
        fillColor="#1d4ed8"
        title="Langabezia-prestazioetako gastua biztanleko, {paro_hitos[0]?.anio_base}ko eurotan"
    />
</Grid>

```sql paro_provincias
SELECT d.cod AS cod_prov, d.nombre AS provincia, '/eu' || t.ruta AS ruta, d.beneficiarios_por_100_parados, d.beneficiarios_por_1000_hab,
    d.beneficiarios, d.asistencial_pct, d.paro_registrado, d.mes AS mes_num, CAST(d.anio AS INTEGER) AS anio_num,
    CASE d.mes WHEN 1 THEN 'enero' WHEN 2 THEN 'febrero' WHEN 3 THEN 'marzo' WHEN 4 THEN 'abril'
        WHEN 5 THEN 'mayo' WHEN 6 THEN 'junio' WHEN 7 THEN 'julio' WHEN 8 THEN 'agosto' WHEN 9 THEN 'septiembre'
        WHEN 10 THEN 'octubre' WHEN 11 THEN 'noviembre' ELSE 'diciembre' END || ' de ' || CAST(CAST(d.anio AS INTEGER) AS VARCHAR) AS mes_texto
FROM mother.proteccion_desempleo_territorio d
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = d.cod
WHERE d.nivel = 'provincia' AND d.beneficiarios_por_100_parados IS NOT NULL
    AND d.fecha = (SELECT max(fecha) FROM mother.proteccion_desempleo_territorio WHERE beneficiarios_por_100_parados IS NOT NULL)
ORDER BY d.beneficiarios_por_100_parados DESC
```

```sql paro_prov_extremos
SELECT arg_max(provincia, beneficiarios_por_100_parados) AS prov_max, max(beneficiarios_por_100_parados) AS max_v,
    arg_min(provincia, beneficiarios_por_100_parados) AS prov_min, min(beneficiarios_por_100_parados) AS min_v,
    max(mes_texto) AS mes_texto, max(mes_num) AS mes_num, max(anio_num) AS anio_num
FROM ${paro_provincias}
```

Probintzien artean, {paro_prov_extremos[0]?.anio_num}/{paro_prov_extremos[0]?.mes_num}an erregistratutako 100 langabeko {formatNumber(paro_prov_extremos[0]?.min_v, 0)} onuradun zeuden {paro_prov_extremos[0]?.prov_min}n eta {formatNumber(paro_prov_extremos[0]?.max_v, 0)} {paro_prov_extremos[0]?.prov_max}n. Zifrarik altuenak probintzia turistikoetan daude, aldizkako finkoek denboraldi baxuan prestazioa jasotzen baitute erregistratutako langabe gisa zenbatu gabe, eta landako aldi baterako langileen sorospena eta nekazaritza-errenta dauden lekuetan (Andaluzia eta Extremadura).

<MapaEspana
    data={paro_provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="beneficiarios_por_100_parados"
    valueFmt='0'
    link="ruta"
    colorPalette={['#eff6ff', '#60a5fa', '#1e3a8a']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Lan Ministerioa eta SEPE"
    title="Langabezia-prestazioen onuradunak erregistratutako 100 langabeko ({paro_prov_extremos[0]?.anio_num}/{paro_prov_extremos[0]?.mes_num})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_100_parados', title: 'Erregistratutako 100 langabeko', fmt: '0'},
        {id: 'beneficiarios_por_1000_hab', title: '1.000 biztanleko', fmt: '0.0'},
        {id: 'asistencial_pct', title: 'Sorospena dutenen %', fmt: '0"%"'},
        {id: 'beneficiarios', title: 'Onuradunak', fmt: 'num0'}
    ]}
/>

<p class="text-xs text-gray-500">Lan Ministerioa, Langabezia Prestazioen Estatistika (SEPEren datuak). Gastuak SEPEk ordaintzen dituen Gizarte Segurantzako kotizazioak barne hartzen ditu. 2024ko azaroaz geroztik sorospenen datuak behin-behinekoak dira laguntza-mailaren erreformagatik (2/2024 Errege Lege-dekretua); gizarteratzeko errenta aktiboa desagertzen ari da sorospenean integratzean. Mapa egileen kalkulua da (onuradunak hilabete bereko erregistratutako langabeekin zatituta) eta ez dator bat estaldura-tasa ofizialarekin, Espainia osorako soilik argitaratzen baita.</p>

## Kotizazio gabeko pentsioak

```sql pnc_es
SELECT anio, beneficiarios, beneficiarios_invalidez, beneficiarios_jubilacion, pension_media_eur_real, pension_media_eur,
    beneficiarios_por_1000_hab, mujeres_pct, CAST(anio_base AS INTEGER) AS anio_base
FROM mother.proteccion_pnc
WHERE nivel = 'pais'
ORDER BY anio
```

```sql pnc_hitos
SELECT CAST(u.anio AS INTEGER) AS anio, u.beneficiarios, u.beneficiarios_invalidez, u.beneficiarios_jubilacion,
    u.pension_media_eur, u.pension_media_eur_real, u.beneficiarios_por_1000_hab, u.mujeres_pct, u.anio_base,
    CAST(p.anio AS INTEGER) AS anio_ini, 100 * (u.pension_media_eur_real / p.pension_media_eur_real - 1) AS var_real_pct
FROM (SELECT * FROM ${pnc_es} ORDER BY anio DESC LIMIT 1) u,
     (SELECT * FROM ${pnc_es} ORDER BY anio LIMIT 1) p
```

```sql pnc_tipos
SELECT anio, 'Jubilación' AS clase, beneficiarios_jubilacion AS beneficiarios FROM ${pnc_es}
UNION ALL
SELECT anio, 'Invalidez', beneficiarios_invalidez FROM ${pnc_es}
ORDER BY anio, clase
```

```sql pnc_provincias
SELECT p.cod AS cod_prov, p.nombre AS provincia, '/eu' || t.ruta AS ruta, p.beneficiarios_por_1000_hab, p.beneficiarios, p.pension_media_eur
FROM mother.proteccion_pnc p
LEFT JOIN mother.territorios t ON t.nivel = 'provincia' AND t.cod = p.cod
WHERE p.nivel = 'provincia' AND p.anio = (SELECT max(anio) FROM mother.proteccion_pnc)
ORDER BY p.beneficiarios_por_1000_hab DESC
```

Kotizazio gabeko pentsioak 65 urtetik gorakoentzat edo % 65eko edo gehiagoko desgaitasuna duten pertsonentzat dira, behar adina kotizatu ez dutenentzat eta diru-sarrerarik ez dutenentzat. {pnc_hitos[0]?.anio}an batez beste {formatNumber(pnc_hitos[0]?.beneficiarios, 0)} pertsonak jasotzen zituzten ({formatNumber(pnc_hitos[0]?.beneficiarios_por_1000_hab, 1)} 1.000 biztanleko), % {formatNumber(pnc_hitos[0]?.mujeres_pct, 0)} emakumeak. Batez besteko pentsioa {formatNumber(pnc_hitos[0]?.pension_media_eur, 0)} € izan zen hilean, hamalau ordainketatan; inflazioa deskontatuta, {pnc_hitos[0]?.anio_ini}an baino % {formatNumber(pnc_hitos[0]?.var_real_pct, 1)} gehiago.

<Grid cols=2>
    <BarChart
        data={pnc_tipos}
        x=anio
        y=beneficiarios
        series=clase
        type=stacked
        xFmt="0"
        yFmt='#,##0'
        colorPalette={['#7c3aed', '#c4b5fd']}
        title="Kotizazio gabeko pentsioen onuradunak, urteko batez bestekoa"
    />
    <LineChart
        data={pnc_es}
        x=anio
        y=pension_media_eur_real
        xFmt="0"
        yFmt='#,##0" €"'
        lineColor="#7c3aed"
        title="Kotizazio gabeko batez besteko pentsioa, hileko {pnc_hitos[0]?.anio_base}ko eurotan"
    />
</Grid>

<MapaEspana
    data={pnc_provincias}
    geoJsonUrl="/geo/provincias.geojson"
    geoId="cod_prov"
    areaCol="cod_prov"
    value="beneficiarios_por_1000_hab"
    valueFmt='0.0'
    link="ruta"
    colorPalette={['#f5f3ff', '#a78bfa', '#5b21b6']}
    height={440}
    basemap="https://server.arcgisonline.com/ArcGIS/rest/services/Canvas/World_Light_Gray_Base/MapServer/tile/{'{z}'}/{'{y}'}/{'{x}'}"
    attribution="Tiles © Esri · Mugak © Instituto Geográfico Nacional · Datuak: Lan Ministerioa (IMSERSO)"
    title="Kotizazio gabeko pentsioen onuradunak 1.000 biztanleko ({pnc_hitos[0]?.anio})"
    tooltip={[
        {id: 'provincia', showColumnName: false, valueClass: 'text-base font-semibold'},
        {id: 'beneficiarios_por_1000_hab', title: '1.000 biztanleko', fmt: '0.0'},
        {id: 'beneficiarios', title: 'Onuradunak', fmt: 'num0'},
        {id: 'pension_media_eur', title: 'Batez besteko pentsioa (€/hilean)', fmt: '#,##0'}
    ]}
/>

<p class="text-xs text-gray-500">Lan Ministerioa, Estatistika Urtekaria, kotizazio gabeko prestazioen kapitulua (IMSERSOren eta haiek kudeatzen dituzten erkidegoen datuak). Batez besteko pentsioa: nominaren hileko batez besteko zenbatekoa onuradunen artean, alokairu-osagarririk gabe.</p>

---

## Iturri ofizialak

- **[Eurostat – Gizarte babesa (ESSPROS)](https://ec.europa.eu/eurostat/web/social-protection)**: gastua funtzioka ([spr_exp_func](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_func/default/table)) eta baliabide-baldintzaren arabera ([spr_exp_fol](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fol/default/table), [spr_exp_ffa](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_ffa/default/table), [spr_exp_fun](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fun/default/table), [spr_exp_fex](https://ec.europa.eu/eurostat/databrowser/view/spr_exp_fex/default/table) eta gainerako funtzioak).
- **[Eurostat – EU-SILC](https://ec.europa.eu/eurostat/web/income-and-living-conditions)**: pobrezia-arriskua transferentzien ondoren ([ilc_li02](https://ec.europa.eu/eurostat/databrowser/view/ilc_li02/default/table)) eta aurretik ([ilc_li09](https://ec.europa.eu/eurostat/databrowser/view/ilc_li09/default/table), [ilc_li10](https://ec.europa.eu/eurostat/databrowser/view/ilc_li10/default/table)).
- **[Gizarte Segurantza – Bizitzeko Gutxieneko Diru-sarreraren estatistika](https://www.seg-social.es/wps/portal/wss/internet/EstadisticasPresupuestosEstudios/Estadisticas/cbe2fda1-3ac7-4bc8-a5ec-06c178839e11)**: hileko nominak erkidegoka eta probintziaka.
- **[Lan Ministerioa – Langabezia Prestazioen Estatistika](https://www.mites.gob.es/es/estadisticas/prestaciones_SS_otra_proteccion/PRD/welcome.htm)**: PRD-E1, PRD-E2 eta PRD-7 taulak.
- **[Lan Ministerioa – Estatistika Urtekaria](https://www.mites.gob.es/es/estadisticas/anuarios/index.htm)**: kotizazio gabeko prestazioak (PNC-12 eta PNC-15).
- **[Gizarte Eskubideen Ministerioa – Gizarteratzeko Gutxieneko Errenten Txostena](https://www.dsca.gob.es/es/derechos-sociales/servicios-sociales/rentas-minimas)**: 2.1 eta 9 taulak.
- **[INE – Etxeetako Errenta Banaketaren Atlasa](https://www.ine.es/jaxiT3/Tabla.htm?t=53694)**: errenta-atalaseen azpiko biztanleria (53694 taula).
- **SEPE – Erregistratutako langabezia** (ikus [Langabezia](/eu/economia/paro)), **INE – Errolda** eta **KPIa** biztanleko tasetarako eta euro konstanteetarako; **Eurostat – KPIHa** beste herrialdeetarako.
- Lotutakoak: [Errenta, pobrezia eta desberdintasuna](/eu/sociedad/desigualdad) eta [Pentsioak](/eu/cuentas-publicas/pensiones).

<LastRefreshed prefix="Datuak eguneratuta" />
