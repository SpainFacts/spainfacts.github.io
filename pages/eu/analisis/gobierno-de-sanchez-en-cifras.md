---
title: "Sánchezen Gobernua zifretan (2018-2026)"
description: "Pedro Sánchezen aldiaren balantzea datuetan, 2018ko ekainaren 2ko kargu-hartzetik 2026ko azaroaren 29ko hauteskundeetara: 74 adierazle ofizial biztanleko eta euro konstanteetan, haien abiapuntua eta azken datua, EBren aldaketa aldi berean, aurreko joera eta pandemia."
i18n_origen: 9eff9495132c
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import DownloadCsvButton from '../../../../../../../src/lib/components/DownloadCsvButton.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Orriaren testuak euskaraz (SQLa eta egitura gaztelaniazkoaren berdinak dira)
    const IDIOMA = 'eu';
    const ruta = (p) => '/eu' + p;
    const PUNTOS = 'p.p.';
    const MESES = ['urtarrila', 'otsaila', 'martxoa', 'apirila', 'maiatza', 'ekaina', 'uztaila', 'abuztua', 'iraila', 'urria', 'azaroa', 'abendua'];
    const SENTIDO = { positivo: '↑ Igotzea hobea da', negativo: '↓ Jaistea hobea da', neutro: '○ Balorazio gabe' };
    const EVOLUCION = {
        'Mejora': 'Hobera',
        'Empeora': 'Okerrera',
        'Estable': 'Egonkor',
        'Sin valoración': 'Balorazio gabe',
        'Sin dato': '2018 aurreko daturik gabe'
    };
    const PREVIA = {
        'Mejoraba': 'Hobera zihoan',
        'Empeoraba': 'Okerrera zihoan',
        'Estable': 'Egonkor',
        'Sin valoración': 'Balorazio gabe',
        'Sin serie previa': 'Aurreko seriarik gabe'
    };
    const UE = {
        'Mejor que la UE': 'EB baino hobeto',
        'Peor que la UE': 'EB baino okerrago',
        'Similar a la UE': 'EBren antzera',
        'Sin valoración': 'Balorazio gabe'
    };
    const T = {
        abiapuntua: 'abiapuntua',
        azkenDatua: 'azken datua',
        ue: 'EB',
        sinUe: 'Europako konparaziorik gabe',
        marca: '2018ko eka.'
    };

    $: filas = Array.from(fichas ?? []);
    $: porId = Object.fromEntries(filas.map((d) => [d.indicador_id, d]));
    $: textoDe = Object.fromEntries(Array.from(textos ?? []).filter((t) => t.idioma === IDIOMA).map((t) => [t.indicador_id, t]));
    $: total = Array.from(balance ?? []).find((b) => b.orden_tema === 0) ?? {};
    $: porTema = Object.fromEntries(Array.from(balance ?? []).map((b) => [b.orden_tema, b]));

    // Datak eta aldiak («2018ko ekainaren 2a»)
    const fecha = (d, m, a) => (a ? `${a}ko ${MESES[m - 1].slice(0, -1)}aren ${d}a` : '');
    // Etiquetas de periodo de sanchez_indicadores: 'AAAA', 'AAAA-MM', 'AAAA-TN', 'AAAA-SN',
    // 'AAAA-M01-MMM' (de enero a MMM) y '12M-AAAA-MM' (doce meses hasta AAAA-MM)
    const SEMESTRES = ['1. seihilekoa', '2. seihilekoa'];
    const periodo = (p) => {
        const s = String(p ?? '');
        let r = s.match(/^(\d{4})-T(\d)$/);
        if (r) return `${r[1]}ko ${r[2]}. hiruhilekoa`;
        r = s.match(/^(\d{4})-S(\d)$/);
        if (r) return `${r[1]}ko ${SEMESTRES[Number(r[2]) - 1]}`;
        r = s.match(/^(\d{4})-M(\d{2})-M(\d{2})$/);
        if (r) return `${r[1]} (${MESES[Number(r[2]) - 1]}-${MESES[Number(r[3]) - 1]})`;
        r = s.match(/^12M-(\d{4})-(\d{2})$/);
        if (r) return `12 hilabete (${r[1]}ko ${MESES[Number(r[2]) - 1]} arte)`;
        r = s.match(/^(\d{4})-(\d{2})$/);
        if (r) return `${r[1]}ko ${MESES[Number(r[2]) - 1]}`;
        return s;
    };

    // Izenak, unitateak eta zifrak
    const nombre = (d, tx) => tx[d?.indicador_id]?.nombre ?? d?.nombre ?? '';
    const unidad = (d, tx) => (tx[d?.indicador_id]?.unidad ?? d?.unidad ?? '').replace('euro konstanteak', `${d?.anio_base}ko euroak`);
    const motivo = (d, tx) => tx[d?.indicador_id]?.motivo_sentido ?? '';
    const sufijo = (d) => (d?.unidad?.startsWith('%') ? ' %' : d?.unidad?.startsWith('euros constantes') ? ' €' : '');
    const cifra = (v, d) => (v === null || v === undefined ? '-' : formatNumber(v, d?.decimales ?? 1) + sufijo(d));
    const signo = (v) => (v > 0 ? '+' : '');
    // Aldiko aldaketa: aldea ('absoluta' adierazleak) edo aldakuntza-ehunekoa ('relativa')
    const cambioValor = (d) => (d?.variacion === 'relativa' ? d?.var_pct : d?.dif);
    const cambioUnidad = (d) => (d?.variacion === 'relativa' ? '%' : d?.unidad?.startsWith('%') ? PUNTOS : d?.unidad?.startsWith('euros constantes') ? '€' : '');
    const cambioTexto = (d) => {
        const v = cambioValor(d);
        if (v === null || v === undefined) return '-';
        const u = cambioUnidad(d);
        return `${signo(v)}${formatNumber(v, d?.variacion === 'relativa' ? 1 : (d?.decimales ?? 1))}${u ? ' ' + u : ''}`;
    };
    const previaTexto = (d) => {
        const v = d?.variacion === 'relativa' ? d?.var_previa_pct : d?.dif_previa;
        if (v === null || v === undefined) return '-';
        const u = cambioUnidad(d);
        return `${signo(v)}${formatNumber(v, d?.variacion === 'relativa' ? 1 : (d?.decimales ?? 1))}${u ? ' ' + u : ''}`;
    };
    // Europako iturriko aldaketa (% 'relativa' bada; bestela, bere unitatean)
    const ueUnidad = (d) => (d?.variacion === 'relativa' ? '%' : d?.unidad_europa?.startsWith('%') ? PUNTOS : '');
    const ueCambio = (v, d) =>
        v === null || v === undefined ? '-' : `${signo(v)}${formatNumber(v, d?.variacion === 'relativa' ? 1 : (d?.decimales ?? 1))}${ueUnidad(d) ? ' ' + ueUnidad(d) : ''}`;
    const puesto = (p, n) => (p ? `${p}/${n}` : '-');
    const direccion = (d) => (d?.sentido === 'positivo' ? 'positive-up' : d?.sentido === 'negativo' ? 'positive-down' : 'neutral');
    const colorEvolucion = (e) =>
        e === 'Mejora' || e === 'Mejoraba' || e === 'Mejor que la UE'
            ? 'text-emerald-700 dark:text-emerald-400'
            : e === 'Empeora' || e === 'Empeoraba' || e === 'Peor que la UE'
              ? 'text-rose-700 dark:text-rose-400'
              : 'text-gray-500 dark:text-gray-400';

    // Txartelak
    const periodoTarjeta = (d, tx) => `${unidad(d, tx)} · ${periodo(d?.periodo_ultimo)}`;
    const cambioTarjeta = (d) =>
        d?.valor_partida === null || d?.valor_partida === undefined ? EVOLUCION['Sin dato'] : `${T.abiapuntua} (${periodo(d?.periodo_partida)}): ${cifra(d?.valor_partida, d)}`;
    const etiquetaTarjeta = (d) =>
        [
            SENTIDO[d?.sentido],
            EVOLUCION[d?.evolucion] ?? d?.evolucion,
            d?.cambio_ue !== null && d?.cambio_ue !== undefined ? `${T.ue} ${d.anio_ue_partida}-${d.anio_ue_fin}: ${ueCambio(d.cambio_ue, d)}` : null,
            d?.dato_hasta ? `${T.azkenDatua}: ${d.dato_hasta}` : null
        ].filter(Boolean).join(' · ');
    const serieDe = (id, s) => Array.from(s ?? []).filter((x) => x.indicador_id === id).map((x) => ({ ...x, y: x.valor }));

    // Bloke bakoitzeko paragrafoa, datuekin sortua
    const parrafoTema = (o, b, f, tx) => {
        const r = b[o];
        if (!r) return '';
        const lista = f.filter((d) => d.orden_tema === o);
        const top = lista
            .filter((d) => d.evolucion === 'Mejora' || d.evolucion === 'Empeora')
            .sort((x, y) => (y.intensidad ?? 0) - (x.intensidad ?? 0))[0];
        let t = `Bloke honetako adierazleak: ${r.indicadores ?? 0}. `;
        if (r.valorables > 0) {
            t += `Baloratzen diren ${r.valorables} adierazleetatik, hobera: ${r.mejoran}; okerrera: ${r.empeoran}; egonkor: ${r.estables}`;
            t += r.neutros > 0 ? `; baloratzen ez direnak: ${r.neutros}.` : '.';
        } else {
            t += 'Ez da bat ere baloratzen: igotzea edo jaistea ez da berez hobea edo txarragoa.';
        }
        if (top) {
            t += ` Bere ohiko aldaketarekiko gehien mugitu dena «${nombre(top, tx)}» da: ${cifra(top.valor_partida, top)} (${periodo(top.periodo_partida)}) eta ${cifra(top.valor_ultimo, top)} (${periodo(top.periodo_ultimo)}), ${(EVOLUCION[top.evolucion] ?? '').toLowerCase()}.`;
        }
        if (r.ue_valorables > 0) {
            t += ` Urte berberetan EBk izandako aldaketarekin alderatuta: hobeto ${r.ue_mejor}, okerrago ${r.ue_peor} eta antzera ${r.ue_similar}.`;
        }
        if (r.dato_corto > 0) {
            t += ` Azken datu argitaratua ${total.anio_fin_max} baino lehenagokoa duten adierazleak: ${r.dato_corto}.`;
        }
        return t;
    };
</script>

```sql fichas
SELECT
    indicador_id, tema, CAST(orden_tema AS INTEGER) AS orden_tema, orden, nombre, unidad, decimales, sentido, variacion,
    frecuencia, modo, sin_estacionalidad,
    periodo_partida, valor_partida, periodo_ultimo, valor_ultimo,
    CAST(CAST(anio_base AS INTEGER) AS VARCHAR) AS anio_base,
    CAST(CAST(dato_hasta AS INTEGER) AS VARCHAR) AS dato_hasta,
    dif, var_pct, cambio_tipico, evolucion,
    periodo_mismo, valor_mismo, dif_mismo,
    CAST(CAST(anio_previo_inicio AS INTEGER) AS VARCHAR) AS anio_previo_inicio, valor_previo_inicio,
    CAST(CAST(anio_previo_fin AS INTEGER) AS VARCHAR) AS anio_previo_fin, valor_previo_fin,
    dif_previa, var_previa_pct, evolucion_previa,
    valor_2019, valor_2020, valor_2021,
    CAST(CAST(anio_ue_partida AS INTEGER) AS VARCHAR) AS anio_ue_partida,
    CAST(CAST(anio_ue_fin AS INTEGER) AS VARCHAR) AS anio_ue_fin,
    es_ue_partida, es_ue_fin, ue_partida, ue_fin, ue_media_simple,
    cambio_es_ue, cambio_ue, dif_es_ue, comparacion_ue,
    puesto_ue_partida, n_paises_ue_partida, puesto_ue_fin, n_paises_ue_fin, unidad_europa,
    abs(dif) / nullif(cambio_tipico, 0) AS intensidad,
    fuente, url_fuente, pagina
FROM mother.sanchez_indicadores
ORDER BY orden
```

```sql serie
SELECT indicador_id, CAST(anio AS INTEGER) AS anio, valor
FROM mother.sanchez_series
WHERE anio >= 2005
ORDER BY orden, anio
```

```sql textos
SELECT indicador_id, idioma, tema, nombre, unidad, motivo_sentido
FROM mother.sanchez_textos
```

```sql balance
SELECT
    tema, CAST(orden_tema AS INTEGER) AS orden_tema,
    indicadores, valorables, mejoran, empeoran, estables, neutros, sin_dato, dato_corto,
    con_ue, ue_valorables, ue_mejor, ue_peor, ue_similar,
    previa_valorables, previa_mejoraba, previa_empeoraba, previa_estable,
    mejoran_y_mejoraban, empeoran_y_empeoraban, mejoran_y_empeoraban, empeoran_y_mejoraban,
    sentido_positivo, sentido_negativo, fuentes,
    CAST(CAST(anio_base AS INTEGER) AS VARCHAR) AS anio_base,
    CAST(day(fecha_inicio) AS INTEGER) AS dia_inicio, CAST(month(fecha_inicio) AS INTEGER) AS mes_inicio,
    CAST(CAST(year(fecha_inicio) AS INTEGER) AS VARCHAR) AS anio_inicio,
    CAST(day(fecha_fin) AS INTEGER) AS dia_fin, CAST(month(fecha_fin) AS INTEGER) AS mes_fin,
    CAST(CAST(year(fecha_fin) AS INTEGER) AS VARCHAR) AS anio_fin,
    CAST(CAST(year(fecha_inicio) - 1 AS INTEGER) AS VARCHAR) AS anio_partida,
    CAST(CAST(year(fecha_fin + INTERVAL 1 DAY) - 1 AS INTEGER) AS VARCHAR) AS anio_fin_max,
    presidente
FROM mother.sanchez_balance
ORDER BY orden_tema
```

```sql pandemia
WITH v AS (
    SELECT
        sentido, cambio_tipico,
        CASE WHEN sentido = 'positivo' THEN 1 WHEN sentido = 'negativo' THEN -1 END AS s,
        valor_2019, valor_2020, valor_2021, evolucion
    FROM mother.sanchez_indicadores
    WHERE sentido <> 'neutro' AND valor_2019 IS NOT NULL AND valor_2020 IS NOT NULL
)
SELECT
    count(*) AS con_dato,
    count(*) FILTER (WHERE (valor_2020 - valor_2019) * s <= -cambio_tipico) AS peor_2020,
    count(*) FILTER (WHERE (valor_2020 - valor_2019) * s >= cambio_tipico) AS mejor_2020,
    count(*) FILTER (WHERE valor_2021 IS NOT NULL AND (valor_2020 - valor_2019) * s <= -cambio_tipico
                     AND (valor_2021 - valor_2019) * s > -cambio_tipico) AS recuperado_2021
FROM v
```

<div class="not-prose mb-4 flex flex-wrap items-center gap-2 text-xs font-semibold text-gray-500 dark:text-gray-400">
    <a href="/eu/analisis" class="text-blue-600 dark:text-blue-400 hover:underline no-underline">← Datuetan oinarritutako analisia</a>
    <span>·</span>
    <span class="rounded-full bg-sky-100 dark:bg-sky-950/60 px-2.5 py-0.5 text-sky-800 dark:text-sky-300">Agintaldi baten balantzea</span>
    <span>·</span>
    <a href="/eu/analisis/espana-en-cifras" class="hover:underline text-gray-600 dark:text-gray-400 no-underline">Espainia zifretan: azken hamar urteak →</a>
</div>

# 🏛️ Sánchezen Gobernua zifretan (2018-2026)

Orri honek neurtzen du nola aldatu diren Espainiako **{total.indicadores} adierazle ofizial** bi data hauen artean: {total.presidente} kargu hartu zuen eguna ({fecha(total.dia_inicio, total.mes_inicio, total.anio_inicio)}) eta hauteskunde orokorrak ({fecha(total.dia_fin, total.mes_fin, total.anio_fin)}). [Espainia zifretan](/eu/analisis/espana-en-cifras) orriko adierazle berberak dira, gehi beste {total.indicadores - 50}, eta guztira {total.fuentes} iturritakoak: enplegua, prezioak eta soldatak, etxebizitza, kontu publikoak, osasuna, hezkuntza, segurtasuna eta justizia, energia eta ingurumena, mugikortasuna, erakundeak, gizarte-babesa eta berdintasuna. Zifra guztiak **biztanleko, ehunekotan edo tasatan** daude, eta zenbatekoak **{total.anio_base}ko eurotan, inflazioa kenduta**.

Adierazle bakoitzerako ematen dira **abiapuntua** (2018ko ekaina baino lehen itxitako azken datua: urteko serieetan, {total.anio_partida}. urtea; hileko eta hiruhileko serieetan, 2018ko maiatza edo lehen hiruhilekoa), **argitaratutako azken datua** (2026koa ere bai, baldin badago) eta bien arteko aldaketa, testuinguruan jartzeko hiru konparaziorekin: **Europar Batasunak** urte berberetan izandako aldaketa, **aurreko joera** (adierazle bera nola mugitzen zen 2018 aurreko iraupen bereko aldi batean) eta **pandemiako** urteak.

Zifrak irakurri aurretik, hiru ohar:

- **Gobernu baten garaian datu bat aldatzeak ez du esan nahi Gobernuak aldatu duenik.** Adierazle askok nazioarteko egoeraren (energiaren prezioak, Europako Banku Zentralaren interes-tasak), Europar Batasunaren (funtsak, arauak, klima-helburuak), aurreko Gobernuen erabakien eta autonomia-erkidegoen mende daude.
- **2020ko pandemia aldiaren erdian gertatu zen.** Jarduera, enplegua eta mugikortasuna hondoratu zituen 2020an, eta gastu eta zor publikoak gora egin zuten; 2020an eta 2021ean ikusten denaren zati handi bat pandemiaren ondorioa da.
- **Osasuna, hezkuntza eta etxebizitza autonomia-erkidegoen eskumenak dira.** Gobernu zentralak oinarriak eta finantzaketaren zati bat ezartzen ditu, baina itxaron-zerrendak, lehen mailako arretako medikuak, irakasleak edo etxebizitza publikoa batez ere gobernu autonomikoen mende daude.

Metodo bera edozein presidenterentzat balio du: aldiaren datak toki bakarrean daude, eta nahikoa da haiek aldatzea. SpainFactsen lan propioa da, datu ofizialekin; metodo osoa amaieran dago.

## Nola irakurri orri hau

Adierazle bakoitzak **noranzko** etiketa hauetako bat du:

- **↑ Igotzea hobea da**: adibidez, enplegu-tasa, bizi-itxaropena edo birziklapena.
- **↓ Jaistea hobea da**: adibidez, langabezia, zor publikoa edo isuriak.
- **○ Balorazio gabe**: igotzea edo jaistea ez da berez hobea edo txarragoa, edo norentzat den araberakoa da (inflazioa, etxebizitzaren prezioa, gastu publikoa, defentsako gastua, gutxieneko soldata...).

**Nork erabakitzen du noranzkoa?** SpainFactsek ez du bere lehentasunen arabera erabakitzen: **politika publikoen helburu adierazitik** (Konstituzioa, lege bat, helburu zehatza duen estrategia nazional edo europar bat) edo **datua argitaratzen duen erakundearen adostasunetik** (Eurostat, ELGA, OME...) hartzen da. Helburu argirik ez dagoenean, edo aldaketa bera batzuentzat ona eta besteentzat txarra denean, adierazlea **balorazio gabe** geratzen da. Beheko taulak bakoitzaren arrazoia ematen du.

**Zer esan nahi dute «hobera», «okerrera» eta «egonkor» hitzek?** Azken datua abiapuntukoarekin alderatzen da. Aldaketa adierazle horrek **urte batetik bestera mugitu ohi dena** baino txikiagoa bada (serie osoko urteko aldaketen mediana), **egonkortzat** hartzen da. Handiagoa bada, **hobera** edo **okerrera** da, noranzkoaren arabera. Etiketak datua nora mugitu den bakarrik deskribatzen du: **ez du esaten zergatik aldatu den, ezta merezimendua edo errua norena den ere**.

**Noizkoa da azken datua?** Argitaratutako aldirik berriena, 2026koa ere bai: tasetan, prezioetan eta saldoetan, azken hilabetea edo hiruhilekoa («2026ko urria», «2026ko 2. hiruhilekoa»); urtean zehar batzen direnetan, delituetan edo bidaietan kasu, azken hamabi hilabeteak («12 hilabete (2026ko ekaina arte)»); eta hilabete batetik bestera asko aldatzen diren kuotetan, auto elektrikoena kasu, urtarriletik azken hilabetera, {total.anio_partida}ko hilabete berberekin alderatuta («2026 (urtarrila-iraila)»). Urtean behin bakarrik argitaratzen dena argitaratutako azken urtean geratzen da, eta txartelak «azken datua» jartzen du.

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

Txarteletan, koloreko etiketa aldiko aldaketa da (berdea hobera badoa, gorria okerrera badoa, urdina baloratzen ez bada); azpian daude noranzkoa, emaitza eta EBk urte berberetan izandako aldaketa. Grafiko txikiko marra etenak 2018 markatzen du. Ehunekoen aldaketak puntutan (p.p.) daude, eta euroetako edo biztanleko zifrenak aldakuntza-ehunekotan.

## Laburpena: zer egin duen hobera eta zer okerrera

<Grid cols=4>
    <KpiCard
        title="Hobera"
        value={total.mejoran}
        formattedValue="{total.mejoran} / {total.valorables}"
        period="baloratzen diren adierazleak"
        direction="positive-up"
    />
    <KpiCard
        title="Okerrera"
        value={total.empeoran}
        formattedValue="{total.empeoran} / {total.valorables}"
        period="baloratzen diren adierazleak"
        direction="positive-down"
    />
    <KpiCard
        title="Egonkor"
        value={total.estables}
        formattedValue="{total.estables} / {total.valorables}"
        period="urte bateko ohiko aldaketa baino txikiagoa"
    />
    <KpiCard
        title="EB baino hobeto aldi berean"
        value={total.ue_mejor}
        formattedValue="{total.ue_mejor} / {total.ue_valorables}"
        period="Europako datua duten adierazleak · okerrago: {total.ue_peor} · antzera: {total.ue_similar}"
        direction="positive-up"
    />
</Grid>

Guztira {total.indicadores} adierazle daude. **Baloratzen direnak eta aldiaren hasieran eta amaieran datua dutenak: {total.valorables}.** Horietatik, **hobera: {total.mejoran}; okerrera: {total.empeoran}; egonkor: {total.estables}**. Baloratzen ez direnak: {total.neutros}; 2018 aurreko daturik gabeak: {total.sin_dato}. Adierazle batzuetan argitaratutako azken datua {total.anio_fin_max} baino lehenagokoa da, eta ez du aldi osoa hartzen (guztira {total.dato_corto}): txartelak «azken datua» oharrarekin adierazten du.

**Europar Batasunaren aldean.** Baloratzen diren adierazleetatik {total.ue_valorables}k urte berberetarako Europako datu konparagarria dute. Espainiak EBko batez bestekoak baino gehiago hobetu (edo gutxiago okertu) zuen adierazle hauetan: **{total.ue_mejor}**; gutxiago: **{total.ue_peor}**; antzera: {total.ue_similar}.

**Lehenagotik zetorren?** 2018 aurreko iraupen bereko aldian, adierazle hauetatik hobera zihoazenak: {total.previa_mejoraba}; okerrera zihoazenak: {total.previa_empeoraba}; egonkor zeudenak: {total.previa_estable}. Hobera egin duten {total.mejoran} adierazleetatik, **{total.mejoran_y_mejoraban} lehendik ere hobera zihoazen**; okerrera egin duten {total.empeoran} adierazleetatik, **{total.empeoran_y_empeoraban} lehendik ere okerrera zihoazen**. Joera aldatu dute okerrera joan eta orain hobera doazenek ({total.mejoran_y_empeoraban}) eta hobera joan eta orain okerrera doazenek ({total.empeoran_y_mejoraban}). Serie bakoitzaren inertzia ikusteko datu bat besterik ez da: ez dio ezer inori egozten.

**Pandemia.** 2019ko eta 2020ko datua duten adierazle baloragarriak: {pandemia[0]?.con_dato}. Horietatik, 2020an urte batean mugitu ohi direna baino gehiago okertu zirenak: {pandemia[0]?.peor_2020}; hobetu zirenak: {pandemia[0]?.mejor_2020}. Okertu zirenen artean, {pandemia[0]?.recuperado_2021} adierazletan 2021eko datua 2019koarengandik ohiko aldaketa bat baino gutxiagora zegoen jada. Adierazle bakoitzaren 2019ko, 2020ko eta 2021eko balioa amaierako taulan dago.

<div class="not-prose grid gap-4 md:grid-cols-3 my-4">
    <div class="rounded-xl border border-emerald-200 dark:border-emerald-900 bg-emerald-50/60 dark:bg-emerald-950/30 p-4">
        <p class="text-sm font-bold text-emerald-800 dark:text-emerald-300 mb-2">Hobera ({total.mejoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each filas.filter((d) => d.evolucion === 'Mejora').sort((a, b) => (b.intensidad ?? 0) - (a.intensidad ?? 0)) as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_partida, d)} ({periodo(d.periodo_partida)}) → {cifra(d.valor_ultimo, d)} ({periodo(d.periodo_ultimo)})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-rose-200 dark:border-rose-900 bg-rose-50/60 dark:bg-rose-950/30 p-4">
        <p class="text-sm font-bold text-rose-800 dark:text-rose-300 mb-2">Okerrera ({total.empeoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each filas.filter((d) => d.evolucion === 'Empeora').sort((a, b) => (b.intensidad ?? 0) - (a.intensidad ?? 0)) as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_partida, d)} ({periodo(d.periodo_partida)}) → {cifra(d.valor_ultimo, d)} ({periodo(d.periodo_ultimo)})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-[var(--sf-border)] bg-[var(--sf-bg-subtle)] p-4">
        <p class="text-sm font-bold text-gray-700 dark:text-gray-300 mb-2">Egonkor ({total.estables})</p>
        <ul class="space-y-1.5 text-sm">
            {#each filas.filter((d) => d.evolucion === 'Estable') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_partida, d)} ({periodo(d.periodo_partida)}) → {cifra(d.valor_ultimo, d)} ({periodo(d.periodo_ultimo)})</span></li>
            {/each}
        </ul>
    </div>
</div>

Zerrenda bakoitza adierazlearen ohiko aldaketarekiko aldaketarik handienetik txikienera ordenatuta dago.

## 1. Biztanleria

{parrafoTema(1, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 1) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 2. Ekonomia eta enplegua

{parrafoTema(2, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 2) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

Langabezia-tasa, gazteen langabezia eta behin-behinekotasuna hiruhilekokoak dira (BAI), eta afiliazioa hilekoa: abiapuntua 2018ko lehen hiruhilekoa edo maiatza da, eta azken datua argitaratutako azken hiruhilekoa edo hilabetea. Serie hauek desestazionalizatu gabe daudenez, azken urteko hiruhileko edo hilabete berarekiko aldaketa ere ematen da (deskargatzeko CSVan). Biztanleko BPGa argitaratutako azken lau hiruhilekoena da (2018ko lehen hiruhilekoan amaitzen diren lauekin alderatuta).

## 3. Prezioak, soldatak eta errenta

{parrafoTema(3, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 3) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 4. Etxebizitza

{parrafoTema(4, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 4) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 5. Kontu publikoak

{parrafoTema(5, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 5) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 6. Osasuna

{parrafoTema(6, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 6) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 7. Hezkuntza

{parrafoTema(7, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 7) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

PISA hiru urtetik behin egiten da: abiapuntua 2015eko edizioa da, eta azken datua 2022koa.

## 8. Segurtasuna eta justizia

{parrafoTema(8, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 8) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

Ziberdelituak 2019tik aurrera zenbatzen dira aparte; beraz, ez dute abiapunturik balantze honetan.

## 9. Energia, klima eta ingurumena

{parrafoTema(9, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 9) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 10. Mugikortasuna eta konektibitatea

{parrafoTema(10, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 10) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 11. Erakundeak eta gardentasuna

{parrafoTema(11, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 11) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

Parte-hartzeak 2016ko eta 2023ko hauteskunde orokorrak alderatzen ditu; hauteskunde hauek ({fecha(total.dia_fin, total.mes_fin, total.anio_fin)}) ez dute oraindik emaitza ofizialik argitaratuta iturrian (Barne Ministerioaren emaitza-fitxategiak, normalean zenbait aste behar izaten dituztenak), eta, beraz, ez daude oraindik seriean. Lege-dekretuak eta Aurrekontuen luzapena Gobernuz Gobernu aztertzen dira [Lege-dekretuak](/eu/transparencia/decretos-ley) eta [Luzatutako aurrekontuak](/eu/transparencia/presupuestos) orrietan.

## 12. Gizarte-babesa eta berdintasuna

{parrafoTema(12, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 12) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## Espainia eta Europar Batasuna aldi berean

{total.con_ue} adierazletarako Europako serie konparagarria dago (Eurostat eta, hautemandako ustelkerian, Transparency International). Taulak Espainiaren aldaketa EB-27ko batez bestekoaren aldaketarekin alderatzen du urte berberen artean, Europako iturriaren zifrarekin, txarteletako zifra nazionaletik zertxobait alda daitekeena. «Antzera» esan nahi du bi aldaketen arteko aldea Espainiako datua urte batetik bestera mugitu ohi dena baino txikiagoa dela. 1. postua EBko daturik onena da, adierazlearen noranzkoaren arabera; baloratzen ez direnetan, baliorik handiena.

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Adierazlea</th>
            <th class="py-2 px-2">Urteak</th>
            <th class="py-2 px-2 text-right">Espainiaren aldaketa</th>
            <th class="py-2 px-2 text-right">EBren aldaketa</th>
            <th class="py-2 px-2">Emaitza</th>
            <th class="py-2 pl-2 text-right">Postua EBn</th>
        </tr>
    </thead>
    <tbody>
        {#each filas.filter((d) => d.comparacion_ue) as d}
            <tr class="border-b border-[var(--sf-border)]">
                <td class="py-2 pr-3"><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a><br/><span class="text-xs text-gray-500 dark:text-gray-400">{SENTIDO[d.sentido]}</span></td>
                <td class="py-2 px-2 whitespace-nowrap">{d.anio_ue_partida}-{d.anio_ue_fin}</td>
                <td class="py-2 px-2 text-right font-semibold">{ueCambio(d.cambio_es_ue, d)}</td>
                <td class="py-2 px-2 text-right">{ueCambio(d.cambio_ue, d)}</td>
                <td class="py-2 px-2 {colorEvolucion(d.comparacion_ue)}">{UE[d.comparacion_ue] ?? d.comparacion_ue}</td>
                <td class="py-2 pl-2 text-right whitespace-nowrap">{puesto(d.puesto_ue_partida, d.n_paises_ue_partida)} → {puesto(d.puesto_ue_fin, d.n_paises_ue_fin)}</td>
            </tr>
        {/each}
    </tbody>
</table>
</div>

## Adierazle guztiak

Taulak balantzearen zutabe guztiak biltzen ditu: noranzkoa, abiapuntua, azken datua, aldaketa eta emaitza; 2018 aurreko iraupen bereko aldiko aldaketa; EBren aldaketa urte berberetan eta 2019ko, 2020ko eta 2021eko balioak. Osorik deskarga daiteke CSV formatuan.

<DownloadCsvButton data={fichas} filename="gobierno_sanchez_en_cifras" />

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Adierazlea</th>
            <th class="py-2 px-2">Noranzkoa</th>
            <th class="py-2 px-2 text-right">Abiapuntua</th>
            <th class="py-2 px-2 text-right">Azken datua</th>
            <th class="py-2 px-2 text-right">Aldaketa</th>
            <th class="py-2 px-2">Emaitza</th>
            <th class="py-2 px-2 text-right">2018 aurretik</th>
            <th class="py-2 px-2 text-right">EB</th>
            <th class="py-2 pl-2 text-right">2019 · 2020 · 2021</th>
        </tr>
    </thead>
    <tbody>
        {#each filas as d}
            <tr class="border-b border-[var(--sf-border)] align-top">
                <td class="py-2 pr-3"><span class="text-xs text-gray-500 dark:text-gray-400">{textoDe[d.indicador_id]?.tema ?? d.tema}</span><br/><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a><br/><span class="text-xs text-gray-500 dark:text-gray-400">{unidad(d, textoDe)}</span></td>
                <td class="py-2 px-2 whitespace-nowrap text-xs">{SENTIDO[d.sentido]}</td>
                <td class="py-2 px-2 text-right whitespace-nowrap">{cifra(d.valor_partida, d)}<br/><span class="text-xs text-gray-500 dark:text-gray-400">{periodo(d.periodo_partida)}</span></td>
                <td class="py-2 px-2 text-right whitespace-nowrap font-semibold">{cifra(d.valor_ultimo, d)}<br/><span class="text-xs font-normal text-gray-500 dark:text-gray-400">{periodo(d.periodo_ultimo)}</span></td>
                <td class="py-2 px-2 text-right whitespace-nowrap">{cambioTexto(d)}</td>
                <td class="py-2 px-2 {colorEvolucion(d.evolucion)}">{EVOLUCION[d.evolucion] ?? d.evolucion}</td>
                <td class="py-2 px-2 text-right whitespace-nowrap">{previaTexto(d)}<br/><span class="text-xs {colorEvolucion(d.evolucion_previa)}">{d.anio_previo_inicio ? `${d.anio_previo_inicio}-${d.anio_previo_fin} · ` : ''}{PREVIA[d.evolucion_previa] ?? d.evolucion_previa}</span></td>
                <td class="py-2 px-2 text-right whitespace-nowrap">{d.comparacion_ue ? `${ueCambio(d.cambio_es_ue, d)} / ${ueCambio(d.cambio_ue, d)}` : '-'}<br/><span class="text-xs {colorEvolucion(d.comparacion_ue)}">{d.comparacion_ue ? UE[d.comparacion_ue] : T.sinUe}</span></td>
                <td class="py-2 pl-2 text-right whitespace-nowrap">{cifra(d.valor_2019, d)} · {cifra(d.valor_2020, d)} · {cifra(d.valor_2021, d)}</td>
            </tr>
        {/each}
    </tbody>
</table>
</div>

EB zutabean, lehen zenbakia Espainiaren aldaketa da eta bigarrena EB-27rena, biak Europako iturriarekin. «2018 aurretik» adierazle beraren aldaketa da, {total.anio_partida}. urtean amaitzen den iraupen bereko aldi batean.

---

**Metodoa, iturriak eta oharrak**

- **SpainFactsen lan propioa**, SpainFactsek datu ofizialekin dagoeneko argitaratzen dituen tauletan oinarrituta: INE, Eurostat, Espainiako Bankua, IGAE, Gizarte Segurantza, IMSERSO, Botere Judizialaren Kontseilu Nagusia, Lan, Etxebizitza, Osasun, Hezkuntza, Barne, Trantsizio Ekologiko eta Eraldaketa Digitaleko ministerioak, Red Eléctrica, AEMET, DGT, BOE, NATO, Europako Kontseilua, Ingurumenaren Europako Agentzia eta Transparency International. Txartel bakoitzak serie osoa duen orrira darama, eta iturriaren etiketatik, iturri ofizialaren fitxara.
- **Aldia:** {fecha(total.dia_inicio, total.mes_inicio, total.anio_inicio)} - {fecha(total.dia_fin, total.mes_fin, total.anio_fin)}. **Abiapuntua:** kargu-hartzearen aurretik itxitako azken aldia (urteko serieetan, {total.anio_partida}; hilekoetan, 2018ko maiatza; hiruhilekoetan, 2018ko lehen hiruhilekoa; urtekoak ez diren serieetan, PISA edo hauteskundeak kasu, aurreko hiru urteetako azken datua). **Azken datua:** aldia amaitu aurretik argitaratutako berriena, 2026koa ere bai: tasetan, prezioetan eta saldoetan, azken hilabetea, hiruhilekoa edo seihilekoa; urtean batzen diren fluxuetan, azken hamabi hilabeteak (2018ko ekaina baino lehen amaitzen diren hamabi hilabeteekin edo {total.anio_partida}. urtearekin alderatuta); hileko kuota sasoikoetan, urtarriletik azken hilabetera ({total.anio_partida}ko hilabete berberekin alderatuta); urtero bakarrik argitaratzen denean, azken urte osoa. Grafiko txikiek urte osoak bakarrik dituzte.
- **Doikuntzak:** biztanleko (INEren biztanleria egoiliarra), ehunekotan edo tasatan; euroak, {total.anio_base}ko euro konstanteetan KPIarekin.
- **Hobera, okerrera, egonkor:** adierazle bakoitzaren noranzkoaren arabera eta aldaketak urte batetik hurrengorako aldaketen mediana gainditzen duen ala ez. Zenbaketak zenbaketak besterik ez dira: adierazleak ez dira batzen ezta haztatzen ere nota bakar batean.
- **Aurreko joera:** adierazlearen aldaketa {total.anio_partida}. urtean amaitzen den iraupen bereko aldi batean (edo serieak ahalbidetzen duen antzekoenean, gutxienez hiru urtekoa). Testuinguru gisa ematen da, ez aldaketa inori egozteko.
- **EB:** Espainiaren eta EB-27ren aldaketa, {total.anio_partida} arteko datua duen azken urtearen eta eskuragarri dagoen azkenaren artean, Europako iturriarekin; iturriak EBren agregatua ematen ez duenean, datua duten estatu kideen batez besteko soila (gutxienez 20).
- **Tratu bera edozein Gobernurentzat:** aldiaren datak toki bakarrean daude (biltegiko `sanchez_mandato` fitxategian); haiek aldatuta, kalkulu berak beste presidente batentzat balio du.
- Metodo osoa, formulekin, kanpoan geratu diren adierazleekin eta mugekin, [SpainFactsen biltegian](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/gobierno-sanchez.md) dago (gaztelaniaz). Adierazle bakoitzaren azken hamar urteetarako, ikus [Espainia zifretan](/eu/analisis/espana-en-cifras).
