---
title: "Espainia zifretan: herrialdearen egoera 50 datutan"
description: "SpainFactsen urteko txostena: biztanleria, ekonomia, prezioak eta soldatak, etxebizitza, kontu publikoak, osasuna, hezkuntza, segurtasuna, energia, mugikortasuna eta erakundeei buruzko 50 adierazle, biztanleko eta euro konstanteetan, 1, 5 eta 10 urteko bilakaerarekin eta Espainiak EBn duen postuarekin."
i18n_origen: b0ba5041b61e
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Orriaren testuak euskaraz (SQLa eta markaketa gaztelaniazkoaren berdinak dira)
    const ruta = (p) => '/eu' + p;
    const EVOLUCION = {
        'Mejora': 'Hobera',
        'Empeora': 'Okerrera',
        'Estable': 'Aldaketa argirik gabe',
        'Sin valoración': 'Balorazio gabe',
        'Sin serie de diez años': 'Hamar urteko seriarik gabe'
    };
    const PUNTOS = 'p.p.';
    const SENTIDO = { positivo: '↑ Igotzea hobea da', negativo: '↓ Jaistea hobea da', neutro: '○ Balorazio gabe' };

    $: filas = Array.from(fichas ?? []);
    $: porId = Object.fromEntries(filas.map((d) => [d.indicador_id, d]));
    $: textoDe = Object.fromEntries(Array.from(textos ?? []).filter((t) => t.idioma === 'eu').map((t) => [t.indicador_id, t]));

    const nombre = (d, tx) => tx[d?.indicador_id]?.nombre ?? d?.nombre ?? '';
    const unidad = (d, tx) => (tx[d?.indicador_id]?.unidad ?? d?.unidad ?? '').replace('euro konstanteak', `${d?.anio_base}ko euroak`);
    const sufijo = (d) => (d?.unidad?.startsWith('%') ? ' %' : d?.unidad?.startsWith('euros constantes') ? ' €' : '');
    const cifra = (v, d) => (v === null || v === undefined ? '-' : formatNumber(v, d?.decimales ?? 1) + sufijo(d));
    const cambioValor = (d, k) => (d?.variacion === 'relativa' ? d?.[`var_${k}_pct`] : d?.[`dif_${k}`]);
    const cambioUnidad = (d) => (d?.variacion === 'relativa' ? '%' : d?.unidad?.startsWith('%') ? PUNTOS : '');
    const cambioTexto = (d, k) => {
        const v = cambioValor(d, k);
        if (v === null || v === undefined) return '-';
        const dec = d?.variacion === 'relativa' ? 1 : (d?.decimales ?? 1);
        const u = cambioUnidad(d);
        return `${v > 0 ? '+' : ''}${formatNumber(v, dec)}${u ? ' ' + u : ''}`;
    };
    const direccion = (d) => (d?.sentido === 'positivo' ? 'positive-up' : d?.sentido === 'negativo' ? 'positive-down' : 'neutral');
    const periodo = (d, tx) => `${unidad(d, tx)} · ${d?.anio}`;
    const etiquetaCambio = (d) =>
        d?.valor_10 !== null && d?.valor_10 !== undefined
            ? `10 urtean (${d.anio_10}tik) · urte batean: ${cambioTexto(d, 1)}`
            : `urte batean`;
    const motivo = (d, tx) => tx[d?.indicador_id]?.motivo_sentido ?? '';
    // Noranzkoa eta hamar urteko emaitza, txartel bakoitzeko aldaketaren azpian
    const etiquetaTarjeta = (d) => `${SENTIDO[d?.sentido] ?? ''} · ${EVOLUCION[d?.evolucion_10] ?? d?.evolucion_10 ?? ''}`;
    const serieDe = (id, s) => Array.from(s ?? []).filter((x) => x.indicador_id === id).map((x) => ({ ...x, y: x.valor }));
    const puesto = (d) => (d?.puesto_ue ? `${d.puesto_ue}/${d.n_paises_ue}` : '-');
    const unidadUE = (d) => (d?.indicador_id === 'eco_pib_hab' ? 'indizea, EB-27 = 100 (erosahalmen-parekotasuna)' : unidad(d, textoDe));

    const x = (id, p) => cifra(p[id]?.valor, p[id]);
    const x10 = (id, p) => cifra(p[id]?.valor_10, p[id]);
    const a = (id, p) => p[id]?.anio ?? '';
    const a10 = (id, p) => p[id]?.anio_10 ?? '';
    const var10 = (id, p) => `%${formatNumber(Math.abs(p[id]?.var_10_pct ?? 0), 1)} ${(p[id]?.dif_10 ?? 0) >= 0 ? 'gehiago' : 'gutxiago'}`;
    const ue = (id, p) =>
        p[id]?.puesto_ue
            ? `EBn ${p[id].puesto_ue}. postua ${p[id].n_paises_ue} herrialdetatik (1 = baliorik ${p[id].sentido === 'negativo' ? 'txikiena' : 'handiena'})`
            : 'Europako konparaziorik gabe';
</script>

```sql fichas
SELECT
    indicador_id, tema, orden_tema, orden, nombre, unidad, decimales, sentido, variacion,
    CAST(anio AS INTEGER) AS anio, valor, CAST(anio_base AS INTEGER) AS anio_base,
    valor_1, CAST(anio_5 AS INTEGER) AS anio_5, valor_5, CAST(anio_10 AS INTEGER) AS anio_10, valor_10,
    dif_1, dif_5, dif_10, var_1_pct, var_5_pct, var_10_pct,
    CAST(anio_inicio AS INTEGER) AS anio_inicio, maximo, CAST(anio_maximo AS INTEGER) AS anio_maximo,
    minimo, CAST(anio_minimo AS INTEGER) AS anio_minimo, evolucion_10,
    CAST(anio_ue AS INTEGER) AS anio_ue, valor_espana_ue, puesto_ue, n_paises_ue, valor_ue27,
    valor_alemania, valor_francia, valor_italia, valor_portugal, unidad_europa,
    fuente, url_fuente, pagina
FROM mother.cifras_ultimo
ORDER BY orden
```

```sql serie
SELECT indicador_id, CAST(anio AS INTEGER) AS anio, valor
FROM mother.cifras_indicadores
ORDER BY orden, anio
```

```sql textos
SELECT indicador_id, idioma, tema, nombre, unidad, motivo_sentido
FROM mother.cifras_textos
```

```sql resumen
SELECT
    count(*) AS indicadores,
    count(DISTINCT tema) AS temas,
    count(DISTINCT fuente) AS fuentes,
    CAST(min(anio) AS INTEGER) AS anio_min,
    CAST(max(anio) AS INTEGER) AS anio_max,
    CAST(min(anio_inicio) AS INTEGER) AS anio_inicio,
    count(*) FILTER (WHERE evolucion_10 = 'Mejora') AS mejoran,
    count(*) FILTER (WHERE evolucion_10 = 'Empeora') AS empeoran,
    count(*) FILTER (WHERE evolucion_10 = 'Estable') AS estables,
    count(*) FILTER (WHERE evolucion_10 = 'Sin valoración') AS neutros,
    count(*) FILTER (WHERE evolucion_10 = 'Sin serie de diez años') AS sin_serie,
    count(*) FILTER (WHERE evolucion_10 IN ('Mejora', 'Empeora', 'Estable')) AS valorables,
    count(*) FILTER (WHERE puesto_ue IS NOT NULL) AS con_ue,
    count(*) FILTER (WHERE puesto_ue IS NOT NULL AND puesto_ue <= n_paises_ue / 3.0 AND sentido <> 'neutro') AS ue_tercio_mejor,
    count(*) FILTER (WHERE puesto_ue IS NOT NULL AND puesto_ue > 2 * n_paises_ue / 3.0 AND sentido <> 'neutro') AS ue_tercio_peor,
    count(*) FILTER (WHERE puesto_ue IS NOT NULL AND sentido <> 'neutro') AS ue_valorables,
    CAST(max(anio_base) AS INTEGER) AS anio_base
FROM mother.cifras_ultimo
```

```sql evolucion
SELECT
    indicador_id, tema, orden_tema, nombre, unidad, decimales, variacion, evolucion_10,
    CAST(anio AS INTEGER) AS anio, CAST(anio_10 AS INTEGER) AS anio_10, valor, valor_10, dif_10, var_10_pct,
    abs(dif_10) / nullif(cambio_tipico, 0) AS intensidad,
    pagina
FROM mother.cifras_ultimo
WHERE evolucion_10 IN ('Mejora', 'Empeora', 'Estable')
ORDER BY evolucion_10, abs(dif_10) / nullif(cambio_tipico, 0) DESC
```

```sql europa
SELECT
    indicador_id, orden, nombre, unidad_europa, sentido, CAST(anio_ue AS INTEGER) AS anio_ue,
    valor_espana_ue, valor_ue27, valor_alemania, valor_francia, valor_italia, valor_portugal,
    puesto_ue, n_paises_ue, decimales, pagina
FROM mother.cifras_ultimo
WHERE puesto_ue IS NOT NULL
ORDER BY orden
```

<div class="not-prose mb-4 flex flex-wrap items-center gap-2 text-xs font-semibold text-gray-500 dark:text-gray-400">
    <a href="/eu/analisis" class="text-blue-600 dark:text-blue-400 hover:underline no-underline">← Datuetan oinarritutako analisia</a>
    <span>·</span>
    <span class="rounded-full bg-sky-100 dark:bg-sky-950/60 px-2.5 py-0.5 text-sky-800 dark:text-sky-300">Urteko txostena</span>
    <span>·</span>
    <a href="/eu/varios/indicadores" class="hover:underline text-gray-600 dark:text-gray-400 no-underline">Ikusi jarraipeneko serie guztiak →</a>
</div>

# 🇪🇸 Espainia zifretan: herrialdearen egoera 50 datutan

Txosten honek Espainiaren egoera laburtzen du {resumen[0]?.temas} gaitako **{resumen[0]?.indicadores} adierazlerekin**, SpainFactsek dagoeneko argitaratzen dituen taula ofizialetatik ateraak. Azken datuak {resumen[0]?.anio_min} eta {resumen[0]?.anio_max} artekoak dira, iturri bakoitzak noiz argitaratzen duen, eta guztiak aurreko urtearekin, duela bost urterekin eta duela hamar urterekin alderatzen dira. Zifrak **biztanleko, ehunekotan edo tasatan** daude, eta zenbatekoak **{resumen[0]?.anio_base}ko eurotan, inflazioa kenduta**. SpainFactsen lan propioa da: metodoa orriaren amaieran dago.

## Nola irakurri orri hau

Adierazle bakoitzak **noranzko** etiketa hauetako bat du:

- **↑ Igotzea hobea da**: adibidez, enplegu-tasa, bizi-itxaropena edo elektrizitate berriztagarria.
- **↓ Jaistea hobea da**: adibidez, langabezia, zor publikoa edo isuriak.
- **○ Balorazio gabe**: igotzea edo jaistea ez da berez hobea edo txarragoa, edo norentzat den araberakoa da (inflazioa, etxebizitzaren prezioa, gastu publikoa, zerga-presioa...).

**Nork erabakitzen du noranzkoa?** SpainFactsek ez du bere lehentasunen arabera erabakitzen: **politika publikoen helburu adierazitik** (Konstituzioa, lege bat, helburu zehatza duen estrategia nazional edo europar bat) edo **datua argitaratzen duen erakundearen adostasunetik** (Eurostat, ELGA, OME...) hartzen da. Helburu argirik ez dagoenean, edo aldaketa bera batzuentzat ona eta besteentzat txarra denean, adierazlea **balorazio gabe** geratzen da. Beheko taulak bakoitzaren arrazoia ematen du.

**Zer esan nahi dute «hobera», «okerrera» eta «egonkor» hitzek?** Azken datua duela hamar urtekoarekin alderatzen da. Aldaketa adierazle horrek **urte batetik bestera mugitu ohi dena** baino txikiagoa bada (serie osoko urteko aldaketen mediana), **egonkortzat** hartzen da (aldaketa argirik gabe). Handiagoa bada, **hobera** edo **okerrera** da, noranzkoaren arabera. Etiketak datua nora mugitu den bakarrik deskribatzen du: **ez du esaten zergatik aldatu den, ezta merezimendua edo errua norena den ere**; nazioarteko egoerarena, pandemiarena, Europar Batasunarena, autonomia-erkidegoena edo urte batzuk lehenago hartutako erabakiena izan daiteke.

<details class="my-4">
<summary class="cursor-pointer font-semibold">Adierazle guztiak, noranzkoaren arabera multzokatuta, bakoitzaren arrazoiarekin</summary>
<div class="not-prose overflow-x-auto my-3">
<table class="w-full text-sm">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Adierazlea</th>
            <th class="py-2 pl-2">Zergatik du noranzko hori</th>
        </tr>
    </thead>
    <tbody>
        {#each ['positivo', 'negativo', 'neutro'] as s}
            <tr class="border-b border-[var(--sf-border)] bg-[var(--sf-bg-subtle)]">
                <td colspan="2" class="py-2 pr-3 font-bold text-gray-800 dark:text-gray-200">{SENTIDO[s]} ({filas.filter((d) => d.sentido === s).length})</td>
            </tr>
            {#each filas.filter((d) => d.sentido === s) as d}
                <tr class="border-b border-[var(--sf-border)] align-top">
                    <td class="py-1.5 pr-3"><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a></td>
                    <td class="py-1.5 pl-2 text-gray-600 dark:text-gray-400">{motivo(d, textoDe)}</td>
                </tr>
            {/each}
        {/each}
    </tbody>
</table>
</div>
</details>

<Grid cols=4>
    <KpiCard
        title="Hobera egin dute hamar urtean"
        value={resumen[0]?.mejoran}
        formattedValue="{resumen[0]?.mejoran} / {resumen[0]?.valorables}"
        period="balorazioa eta hamar urteko seriea duten adierazleak"
        direction="positive-up"
    />
    <KpiCard
        title="Okerrera egin dute hamar urtean"
        value={resumen[0]?.empeoran}
        formattedValue="{resumen[0]?.empeoran} / {resumen[0]?.valorables}"
        period="balorazioa eta hamar urteko seriea duten adierazleak"
        direction="positive-down"
    />
    <KpiCard
        title="Aldaketa argirik gabe"
        value={resumen[0]?.estables}
        formattedValue="{resumen[0]?.estables} / {resumen[0]?.valorables}"
        period="urte bateko ohiko aldaketa baino txikiagoa"
    />
    <KpiCard
        title="Espainia EBko herenik onenean"
        value={resumen[0]?.ue_tercio_mejor}
        formattedValue="{resumen[0]?.ue_tercio_mejor} / {resumen[0]?.ue_valorables}"
        period="Europako konparazioa duten adierazleak · {resumen[0]?.ue_tercio_peor} herenik txarrenean"
        direction="positive-up"
    />
</Grid>

Txartel bakoitzak azken datua, haren unitatea eta urtea ematen ditu; koloreko etiketa hamar urteko aldaketa da (berdea hobera badoa, gorria okerrera badoa, urdina adierazlea baloratzen ez bada) eta ondoan urte bateko aldaketa dago; azpian, adierazlearen noranzkoa eta hamar urteko emaitza. Ehunekoen aldaketak puntutan (p.p.) daude, eta euroetako edo biztanleko zifrenak aldakuntza-ehunekotan. Grafiko txikia serie osoa da, eta estekak xehetasunak dituen orrira darama.

## 1. Biztanleria

Urtea: {a('pob_mayores_65', porId)}. Espainiako egoiliarren {x('pob_mayores_65', porId)}k 65 urte edo gehiago zituen ({x10('pob_mayores_65', porId)}, {a10('pob_mayores_65', porId)}an), eta {x('pob_nacidos_extranjero', porId)} beste herrialde batean jaioa zen ({x10('pob_nacidos_extranjero', porId)}, {a10('pob_nacidos_extranjero', porId)}an). Ugalkortasuna {x('pob_fecundidad', porId)} seme-alaba izan zen emakumeko {a('pob_fecundidad', porId)}an, {a10('pob_fecundidad', porId)}ko {x10('pob_fecundidad', porId)}en aldean: {ue('pob_fecundidad', porId)}.

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 1) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 2. Ekonomia eta enplegua

Biztanleko BPGa, inflazioa kenduta, {x('eco_pib_hab', porId)} izan zen {a('eco_pib_hab', porId)}an, {a10('eco_pib_hab', porId)}an baino {var10('eco_pib_hab', porId)}; lan-orduko produktibitatea Europako batez bestekoaren {x('eco_productividad_hora', porId)} da ({x10('eco_productividad_hora', porId)}, {a10('eco_productividad_hora', porId)}an). Langabezia-tasa {x('emp_tasa_paro', porId)} izan zen {a('emp_tasa_paro', porId)}an ({x10('emp_tasa_paro', porId)}, {a10('emp_tasa_paro', porId)}an), {ue('emp_tasa_paro', porId)}, eta 25 urtetik beherakoena, {x('emp_paro_juvenil', porId)}.

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 2) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 3. Prezioak, soldatak eta errenta

Batez besteko soldata gordina {x('pre_salario_real', porId)} izan zen urtean {a('pre_salario_real', porId)}an, {porId['pre_salario_real']?.anio_base}ko eurotan: {a10('pre_salario_real', porId)}an baino {var10('pre_salario_real', porId)}, inflazioa kenduta. Pertsonako batez besteko errenta {x('pre_renta_persona', porId)} izan zen ({a10('pre_renta_persona', porId)}an baino {var10('pre_renta_persona', porId)}), eta biztanleriaren {x('pre_arope', porId)} pobrezia- edo gizarte-bazterkeria-arriskuan zegoen ({x10('pre_arope', porId)}, {a10('pre_arope', porId)}an).

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 3) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 4. Etxebizitza

90 m²-ko etxebizitza bat erosteak batez besteko soldata gordinaren {x('viv_anios_salario', porId)} urte balio zuen {a('viv_anios_salario', porId)}an, {a10('viv_anios_salario', porId)}ko {x10('viv_anios_salario', porId)}en aldean, eta alokairu medianoak soldataren {x('viv_alquiler_salario', porId)} eramaten zuen ({x10('viv_alquiler_salario', porId)}, {a10('viv_alquiler_salario', porId)}an). {x('viv_terminadas', porId)} etxebizitza amaitu ziren 1.000 biztanleko ({x10('viv_terminadas', porId)}, {a10('viv_terminadas', porId)}an).

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 4) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 5. Kontu publikoak

Zor publikoa BPGaren {x('cp_deuda_pib', porId)} izan zen {a('cp_deuda_pib', porId)}an ({x10('cp_deuda_pib', porId)}, {a10('cp_deuda_pib', porId)}an), {ue('cp_deuda_pib', porId)}; biztanleko, {x('cp_deuda_hab', porId)}, {a10('cp_deuda_hab', porId)}an baino {var10('cp_deuda_hab', porId)} euro konstanteetan. Administrazioek BPGaren {x('cp_saldo_pib', porId)}ko saldoarekin itxi zuten urtea eta {x('cp_gasto_hab', porId)} gastatu zuten biztanleko.

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 5) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 6. Osasuna

Jaiotzako bizi-itxaropena {x('sal_esperanza_vida', porId)} urtekoa izan zen {a('sal_esperanza_vida', porId)}an ({x10('sal_esperanza_vida', porId)}, {a10('sal_esperanza_vida', porId)}an), {ue('sal_esperanza_vida', porId)}. Osasun-gastu publikoa {x('sal_gasto_publico_hab', porId)} izan zen biztanleko, {a10('sal_gasto_publico_hab', porId)}an baino {var10('sal_gasto_publico_hab', porId)}, eta ebakuntza egiteko batez besteko itxaronaldia {x('sal_espera_quirurgica', porId)} egunekoa {a('sal_espera_quirurgica', porId)}aren amaieran ({x10('sal_espera_quirurgica', porId)}, {a10('sal_espera_quirurgica', porId)}an).

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 6) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 7. Hezkuntza

Urtea: {a('edu_abandono', porId)}. 18 eta 24 urte bitarteko gazteen {x('edu_abandono', porId)}k DBHtik aurrera egin gabe utzi zituen ikasketak ({x10('edu_abandono', porId)}, {a10('edu_abandono', porId)}an), {ue('edu_abandono', porId)}. 25 eta 34 urte bitartekoen {x('edu_superiores_25_34', porId)}k goi-mailako ikasketak ditu ({x10('edu_superiores_25_34', porId)}, {a10('edu_superiores_25_34', porId)}an), eta PISA {a('edu_pisa_matematicas', porId)}n 15 urteko ikasleen {x('edu_pisa_matematicas', porId)} ez zen matematikako oinarrizko mailara iritsi ({x10('edu_pisa_matematicas', porId)}, {a10('edu_pisa_matematicas', porId)}an).

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 7) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 8. Segurtasuna

Segurtasun-indarrek {x('seg_infracciones', porId)} arau-hauste penal ezagutu zituzten 1.000 biztanleko {a('seg_infracciones', porId)}an ({x10('seg_infracciones', porId)}, {a10('seg_infracciones', porId)}an); ziberdelituak, {porId['seg_ciberdelitos']?.anio_inicio}tik aparte zenbatzen direnak, {x('seg_ciberdelitos', porId)} izan ziren 1.000 biztanleko. {x('seg_homicidios', porId)} hilketa eta erailketa burutu izan ziren 100.000 biztanleko ({x10('seg_homicidios', porId)}, {a10('seg_homicidios', porId)}an), {ue('seg_homicidios', porId)}.

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 8) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 9. Energia eta klima

Biztanle bakoitzak {x('ene_gei_hab', porId)} tona berotegi-efektuko gas isuri zituen {a('ene_gei_hab', porId)}an ({x10('ene_gei_hab', porId)}, {a10('ene_gei_hab', porId)}an), {ue('ene_gei_hab', porId)}. Berriztagarriek elektrizitatearen {x('ene_renovable_electricidad', porId)} eman zuten ({x10('ene_renovable_electricidad', porId)}, {a10('ene_renovable_electricidad', porId)}an) eta kontsumitutako energia guztiaren {x('ene_renovable_final', porId)}. Urteko batez besteko tenperatura 1991-2020ko normala baino {x('ene_anomalia_temperatura', porId)} gradu handiagoa izan zen.

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 9) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 10. Mugikortasuna

Urtea: {a('mov_enchufables', porId)}. Matrikulatutako auto berrien {x('mov_enchufables', porId)} elektrikoak edo hibrido entxufagarriak izan ziren ({x10('mov_enchufables', porId)}, {a10('mov_enchufables', porId)}an). Biztanle bakoitzak {x('mov_transporte_publico', porId)} bidaia egin zituen garraio publikoan ({x10('mov_transporte_publico', porId)}, {a10('mov_transporte_publico', porId)}an), eta errepideetan {x('mov_muertes_trafico', porId)} pertsona hil ziren 100.000 biztanleko, {ue('mov_muertes_trafico', porId)}.

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 10) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 11. Erakundeak eta gardentasuna

Urtea: {a('ins_decretos_ley', porId)}. Lege-maila duten arauen {x('ins_decretos_ley', porId)} lege-dekretu bidez onartu ziren ({x10('ins_decretos_ley', porId)}, {a10('ins_decretos_ley', porId)}an), eta Estatuko Aurrekontuak {x('ins_prorroga', porId)} egunez egon ziren luzatuta. Espainiak {x('ins_cpi', porId)} puntu lortu zituen Ustelkeriaren Pertzepzio Indizean ({x10('ins_cpi', porId)}, {a10('ins_cpi', porId)}an), {ue('ins_cpi', porId)}, eta azken hauteskunde orokorretan erroldaren {x('ins_participacion', porId)}k bozkatu zuen.

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 11) as d}
    <KpiCard
        title={nombre(d, textoDe)}
        value={d.valor}
        formattedValue={cifra(d.valor, d)}
        period={periodo(d, textoDe)}
        change={cambioValor(d, d.valor_10 !== null && d.valor_10 !== undefined ? 10 : 1)}
        changeUnit={cambioUnidad(d)}
        changePeriod={etiquetaCambio(d)}
        direction={direccion(d)}
        etiqueta={etiquetaTarjeta(d)}
        source={d.fuente}
        href={d.pagina}
        sparklineData={serieDe(d.indicador_id, serie)}
    />
{/each}
</Grid>

## 12. Zer egin duen hobera eta zer okerrera hamar urtean

Baloratu daitezkeen eta gutxienez hamar urteko seriea duten {resumen[0]?.valorables} adierazleetatik, **{resumen[0]?.mejoran}k hobera egin dute**, **{resumen[0]?.empeoran}k okerrera** eta {resumen[0]?.estables} urte batetik bestera ohi baino gutxiago mugitzen dira. Beste {resumen[0]?.neutros} adierazle ez dira baloratzen (igotzea edo jaistea ez da berez hobea edo txarragoa), eta {resumen[0]?.sin_serie}en seriea ez da oraindik hamar urtera iristen. Sailkapena automatikoa da: azken datua duela hamar urtekoarekin alderatzen du eta kontuan hartzen du adierazle bakoitzean igotzea ona ala txarra den. Zerrenda bakoitza adierazlearen ohiko aldaketarekiko aldaketarik handienetik txikienera ordenatuta dago.

<div class="not-prose grid gap-4 md:grid-cols-3 my-4">
    <div class="rounded-xl border border-emerald-200 dark:border-emerald-900 bg-emerald-50/60 dark:bg-emerald-950/30 p-4">
        <p class="text-sm font-bold text-emerald-800 dark:text-emerald-300 mb-2">Hobera ({resumen[0]?.mejoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Mejora') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-rose-200 dark:border-rose-900 bg-rose-50/60 dark:bg-rose-950/30 p-4">
        <p class="text-sm font-bold text-rose-800 dark:text-rose-300 mb-2">Okerrera ({resumen[0]?.empeoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Empeora') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-[var(--sf-border)] bg-[var(--sf-bg-subtle)] p-4">
        <p class="text-sm font-bold text-gray-700 dark:text-gray-300 mb-2">Aldaketa argirik gabe ({resumen[0]?.estables})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Estable') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
</div>

## 13. Espainia Europar Batasunaren aldean

Adierazleetatik {resumen[0]?.con_ue}etan EBko 27 herrialdeen datu konparagarria dago (Eurostat eta, ustelkerian, Transparency International). Espainia EBko herenik onenean dago baloratzen diren {resumen[0]?.ue_valorables} adierazleetatik {resumen[0]?.ue_tercio_mejor}etan, eta herenik txarrenean {resumen[0]?.ue_tercio_peor}etan. 1. postua daturik onena da (txikiena langabezian, zorrean edo isurietan; handiena enpleguan edo bizi-itxaropenean); adierazle neutroetan, 1. postua balio handiena da, besterik ez. Taula honetako Espainiaren zifra Europako iturriarena da, eta txarteletako zifra nazionaletik zertxobait alda daiteke.

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Adierazlea</th>
            <th class="py-2 px-2">Urtea</th>
            <th class="py-2 px-2 text-right">Espainia</th>
            <th class="py-2 px-2 text-right">EB-27</th>
            <th class="py-2 px-2 text-right">Alemania</th>
            <th class="py-2 px-2 text-right">Frantzia</th>
            <th class="py-2 px-2 text-right">Italia</th>
            <th class="py-2 px-2 text-right">Portugal</th>
            <th class="py-2 pl-2 text-right">Postua EBn</th>
        </tr>
    </thead>
    <tbody>
        {#each Array.from(europa ?? []) as d}
            <tr class="border-b border-[var(--sf-border)]">
                <td class="py-2 pr-3"><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a><br/><span class="text-xs text-gray-500 dark:text-gray-400">{unidadUE(d)} · {SENTIDO[d.sentido]}</span></td>
                <td class="py-2 px-2">{d.anio_ue}</td>
                <td class="py-2 px-2 text-right font-semibold">{formatNumber(d.valor_espana_ue, d.decimales)}</td>
                <td class="py-2 px-2 text-right">{formatNumber(d.valor_ue27, d.decimales)}</td>
                <td class="py-2 px-2 text-right">{formatNumber(d.valor_alemania, d.decimales)}</td>
                <td class="py-2 px-2 text-right">{formatNumber(d.valor_francia, d.decimales)}</td>
                <td class="py-2 px-2 text-right">{formatNumber(d.valor_italia, d.decimales)}</td>
                <td class="py-2 px-2 text-right">{formatNumber(d.valor_portugal, d.decimales)}</td>
                <td class="py-2 pl-2 text-right">{puesto(d)}</td>
            </tr>
        {/each}
    </tbody>
</table>
</div>

## 14. Dena begirada batean

Hona hemen {resumen[0]?.indicadores} adierazleak, azken datuarekin eta duela bat, bost eta hamar urterekiko aldaketarekin (puntutan ehunekoak badira; aldakuntza-ehunekotan euroak edo biztanleko zifrak badira).

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Adierazlea</th>
            <th class="py-2 px-2">Noranzkoa</th>
            <th class="py-2 px-2 text-right">Azken datua</th>
            <th class="py-2 px-2">Urtea</th>
            <th class="py-2 px-2 text-right">Urte 1</th>
            <th class="py-2 px-2 text-right">5 urte</th>
            <th class="py-2 px-2 text-right">10 urte</th>
            <th class="py-2 px-2">Bilakaera</th>
            <th class="py-2 pl-2 text-right">EB</th>
        </tr>
    </thead>
    <tbody>
        {#each filas as d}
            <tr class="border-b border-[var(--sf-border)]">
                <td class="py-2 pr-3"><span class="text-xs text-gray-500 dark:text-gray-400">{textoDe[d.indicador_id]?.tema ?? d.tema}</span><br/><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a><br/><span class="text-xs text-gray-500 dark:text-gray-400">{unidad(d, textoDe)}</span></td>
                <td class="py-2 px-2 whitespace-nowrap text-xs">{SENTIDO[d.sentido]}</td>
                <td class="py-2 px-2 text-right font-semibold">{cifra(d.valor, d)}</td>
                <td class="py-2 px-2">{d.anio}</td>
                <td class="py-2 px-2 text-right">{cambioTexto(d, 1)}</td>
                <td class="py-2 px-2 text-right">{cambioTexto(d, 5)}</td>
                <td class="py-2 px-2 text-right">{cambioTexto(d, 10)}</td>
                <td class="py-2 px-2 {d.evolucion_10 === 'Mejora' ? 'text-emerald-700 dark:text-emerald-400' : d.evolucion_10 === 'Empeora' ? 'text-rose-700 dark:text-rose-400' : 'text-gray-500 dark:text-gray-400'}">{EVOLUCION[d.evolucion_10] ?? d.evolucion_10}</td>
                <td class="py-2 pl-2 text-right">{puesto(d)}</td>
            </tr>
        {/each}
    </tbody>
</table>
</div>

---

**Metodoa, iturriak eta oharrak**

- **SpainFactsen lan propioa**, SpainFactsek datu ofizialekin dagoeneko argitaratzen dituen tauletan oinarrituta: INE, Eurostat, Espainiako Bankua, IGAE, Gizarte Segurantza, Etxebizitza eta Hiri Agenda Ministerioa, Osasun Ministerioa, Barne Ministerioa, Red Eléctrica, AEMET, DGT, BOE, Europako Kontseilua eta Transparency International. Txartel bakoitzak serie osoa duen SpainFactsen orrira darama, eta iturriaren etiketatik, iturri ofizialaren fitxara.
- **Hautaketa:** {resumen[0]?.indicadores} adierazle {resumen[0]?.temas} gaitan banatuta, arlo bakoitzeko erreferentziazko neurriak direlako eta serie ofiziala dutelako aukeratuak, hobera ala okerrera doazen begiratu gabe. Zabaldu daiteke: katalogoa eskuz mantentzen den fitxategi bat da.
- **Doikuntzak:** zifrak biztanleko (INEren biztanleria egoiliarra), ehunekotan edo tasatan daude, eta euroak {resumen[0]?.anio_base}ko euro konstanteetan KPIarekin (biztanleko BPGa, bere deflatorearekin). Urte osoak bakarrik erabiltzen dira: aurtengo urtea ez da sartzen.
- **Aldaketak:** «Urte 1» aurreko urtearekiko aldea da; «5 urte» eta «10 urte», epe horretan eskuragarri dagoen azken datuarekikoa (urtekoak ez diren serieetan bi urteko tartearekin, PISA edo hauteskundeak kasu).
- **Hobera eta okerrera:** adierazle bakoitzak noranzko bat du (igotzea hobea da, jaistea hobea da edo balorazio gabe), politika publiko baten helburu adierazitik edo datua argitaratzen duen erakundearen adostasunetik hartua; bakoitzaren arrazoia «Nola irakurri orri hau» atalean dago. Aldaketa bat hobekuntza edo okertzea da soilik adierazlearen datu batetik hurrengorako aldaketa tipikoa baino handiagoa bada (serie osoko aldaketa horien mediana); bestela, «aldaketa argirik gabe» gisa sailkatzen da.
- **Europako konparazioa:** EBko herrialdeen arteko postua, gutxienez 20 herrialdek datua duten azken urtean (Eurostat; Transparency International ustelkerian).
- Metodo osoa, urrats bakoitzeko formularekin, salbuespenekin eta mugekin, [SpainFactsen biltegian](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/cifras.md) dago (gaztelaniaz). Gai bakoitzaren xehetasunetarako, ikus [Adierazleak](/eu/varios/indicadores) eta [Espainia Europan](/eu/varios/espana-en-europa).
