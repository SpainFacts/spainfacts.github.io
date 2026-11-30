---
title: "El Govern de Sánchez en xifres (2018-2026)"
description: "Balanç en dades del període de Pedro Sánchez, de la presa de possessió del 2 de juny de 2018 a les eleccions del 29 de novembre de 2026: 74 indicadors oficials per habitant i en euros constants, el seu punt de partida i la seva última dada, el canvi de la UE en el mateix període, la tendència prèvia i la pandèmia."
i18n_origen: 9eff9495132c
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import DownloadCsvButton from '../../../../../../../src/lib/components/DownloadCsvButton.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Textos de la pàgina en català (el SQL i el marcatge són els mateixos que en castellà)
    const IDIOMA = 'ca';
    const ruta = (p) => '/ca' + p;
    const PUNTOS = 'p.p.';
    const MESES = ['gener', 'febrer', 'març', 'abril', 'maig', 'juny', 'juliol', 'agost', 'setembre', 'octubre', 'novembre', 'desembre'];
    const MESES_CORTOS = ['gen.', 'febr.', 'març', 'abr.', 'maig', 'juny', 'jul.', 'ag.', 'set.', 'oct.', 'nov.', 'des.'];
    const SENTIDO = { positivo: '↑ Pujar és millor', negativo: '↓ Baixar és millor', neutro: '○ Sense valoració' };
    const SENTIDO_TITULO = { positivo: 'Pujar és millor', negativo: 'Baixar és millor', neutro: 'Sense valoració' };
    const EVOLUCION = {
        'Mejora': 'Millora',
        'Empeora': 'Empitjora',
        'Estable': 'Estable',
        'Sin valoración': 'Sense valoració',
        'Sin dato': 'Sense dada anterior a 2018'
    };
    const PREVIA = {
        'Mejoraba': 'Millorava',
        'Empeoraba': 'Empitjorava',
        'Estable': 'Estable',
        'Sin valoración': 'Sense valoració',
        'Sin serie previa': 'Sense sèrie prèvia'
    };
    const UE = {
        'Mejor que la UE': 'Millor que la UE',
        'Peor que la UE': 'Pitjor que la UE',
        'Similar a la UE': 'Semblant a la UE',
        'Sin valoración': 'Sense valoració'
    };
    const T = {
        desde: 'des de',
        datoHasta: 'dada fins al',
        ue: 'UE',
        sinUe: 'sense comparació europea',
        marca: 'juny 2018',
        de: 'de'
    };

    $: filas = Array.from(fichas ?? []);
    $: porId = Object.fromEntries(filas.map((d) => [d.indicador_id, d]));
    $: textoDe = Object.fromEntries(Array.from(textos ?? []).filter((t) => t.idioma === IDIOMA).map((t) => [t.indicador_id, t]));
    $: total = Array.from(balance ?? []).find((b) => b.orden_tema === 0) ?? {};
    $: porTema = Object.fromEntries(Array.from(balance ?? []).map((b) => [b.orden_tema, b]));

    // Dates i períodes (amb apòstrof davant de vocal: «d'abril», «d'octubre»)
    const deMes = (m) => (/^[aeiou]/.test(MESES[m - 1] ?? '') ? "d'" : 'de ') + (MESES[m - 1] ?? '');
    const fecha = (d, m, a) => (a ? `${d} ${deMes(m)} de ${a}` : '');
    // Etiquetas de periodo de sanchez_indicadores: 'AAAA', 'AAAA-MM', 'AAAA-TN', 'AAAA-SN',
    // 'AAAA-M01-MMM' (de enero a MMM) y '12M-AAAA-MM' (doce meses hasta AAAA-MM)
    const SEMESTRES = ['1r sem.', '2n sem.'];
    const periodo = (p) => {
        const s = String(p ?? '');
        let r = s.match(/^(\d{4})-T(\d)$/);
        if (r) return `${r[2]}T ${r[1]}`;
        r = s.match(/^(\d{4})-S(\d)$/);
        if (r) return `${SEMESTRES[Number(r[2]) - 1]} ${r[1]}`;
        r = s.match(/^(\d{4})-M(\d{2})-M(\d{2})$/);
        if (r) return `${r[1]} (${MESES_CORTOS[Number(r[2]) - 1]}-${MESES_CORTOS[Number(r[3]) - 1]})`;
        r = s.match(/^12M-(\d{4})-(\d{2})$/);
        if (r) return `12 mesos fins a ${MESES_CORTOS[Number(r[2]) - 1]} ${r[1]}`;
        r = s.match(/^(\d{4})-(\d{2})$/);
        if (r) return `${MESES_CORTOS[Number(r[2]) - 1]} ${r[1]}`;
        return s;
    };

    // Noms, unitats i xifres
    const nombre = (d, tx) => tx[d?.indicador_id]?.nombre ?? d?.nombre ?? '';
    const unidad = (d, tx) => (tx[d?.indicador_id]?.unidad ?? d?.unidad ?? '').replace('euros constants', `euros de ${d?.anio_base}`);
    const motivo = (d, tx) => tx[d?.indicador_id]?.motivo_sentido ?? '';
    const sufijo = (d) => (d?.unidad?.startsWith('%') ? ' %' : d?.unidad?.startsWith('euros constantes') ? ' €' : '');
    const cifra = (v, d) => (v === null || v === undefined ? '-' : formatNumber(v, d?.decimales ?? 1) + sufijo(d));
    const signo = (v) => (v > 0 ? '+' : '');
    // Canvi en el període: diferència (indicadors 'absoluta') o variació en % ('relativa')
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
    // Canvi en la font europea (en % si l'indicador és 'relativa'; si no, en la seva unitat)
    const ueUnidad = (d) => (d?.variacion === 'relativa' ? '%' : d?.unidad_europa?.startsWith('%') ? PUNTOS : '');
    const ueCambio = (v, d) =>
        v === null || v === undefined ? '-' : `${signo(v)}${formatNumber(v, d?.variacion === 'relativa' ? 1 : (d?.decimales ?? 1))}${ueUnidad(d) ? ' ' + ueUnidad(d) : ''}`;
    const puesto = (p, n) => (p ? `${p} de ${n}` : '-');
    const direccion = (d) => (d?.sentido === 'positivo' ? 'positive-up' : d?.sentido === 'negativo' ? 'positive-down' : 'neutral');
    const colorEvolucion = (e) =>
        e === 'Mejora' || e === 'Mejoraba' || e === 'Mejor que la UE'
            ? 'text-emerald-700 dark:text-emerald-400'
            : e === 'Empeora' || e === 'Empeoraba' || e === 'Peor que la UE'
              ? 'text-rose-700 dark:text-rose-400'
              : 'text-gray-500 dark:text-gray-400';

    // Targetes
    const periodoTarjeta = (d, tx) => `${unidad(d, tx)} · ${periodo(d?.periodo_ultimo)}`;
    const cambioTarjeta = (d) =>
        d?.valor_partida === null || d?.valor_partida === undefined ? EVOLUCION['Sin dato'] : `${T.desde} ${periodo(d?.periodo_partida)}: ${cifra(d?.valor_partida, d)}`;
    const etiquetaTarjeta = (d) =>
        [
            SENTIDO[d?.sentido],
            EVOLUCION[d?.evolucion] ?? d?.evolucion,
            d?.cambio_ue !== null && d?.cambio_ue !== undefined ? `${T.ue} ${d.anio_ue_partida}-${d.anio_ue_fin}: ${ueCambio(d.cambio_ue, d)}` : null,
            d?.dato_hasta ? `${T.datoHasta} ${d.dato_hasta}` : null
        ].filter(Boolean).join(' · ');
    const serieDe = (id, s) => Array.from(s ?? []).filter((x) => x.indicador_id === id).map((x) => ({ ...x, y: x.valor }));

    // Paràgraf de cada bloc, generat amb les dades
    const plural = (n, uno, varios) => `${n ?? 0} ${n === 1 ? uno : varios}`;
    const parrafoTema = (o, b, f, tx) => {
        const r = b[o];
        if (!r) return '';
        const lista = f.filter((d) => d.orden_tema === o);
        const top = lista
            .filter((d) => d.evolucion === 'Mejora' || d.evolucion === 'Empeora')
            .sort((x, y) => (y.intensidad ?? 0) - (x.intensidad ?? 0))[0];
        let t = `Aquest bloc reuneix ${plural(r.indicadores, 'indicador', 'indicadors')}. `;
        if (r.valorables > 0) {
            t += `Dels ${r.valorables} que es valoren, ${plural(r.mejoran, 'millora', 'milloren')}, ${plural(r.empeoran, 'empitjora', 'empitjoren')} i ${plural(r.estables, 'es manté estable', 'es mantenen estables')}`;
            t += r.neutros > 0 ? `; ${plural(r.neutros, 'no es valora', 'no es valoren')}.` : '.';
        } else {
            t += 'Cap no es valora: que pugin o baixin no és en si millor ni pitjor.';
        }
        if (top) {
            t += ` El que més s'ha mogut respecte a la seva variació habitual és «${nombre(top, tx)}»: ${cifra(top.valor_partida, top)} el ${periodo(top.periodo_partida)} i ${cifra(top.valor_ultimo, top)} el ${periodo(top.periodo_ultimo)} (${(EVOLUCION[top.evolucion] ?? '').toLowerCase()}).`;
        }
        if (r.ue_valorables > 0) {
            t += ` Davant del canvi de la UE en els mateixos anys: ${r.ue_mejor} millor, ${r.ue_peor} pitjor i ${r.ue_similar} semblant.`;
        }
        if (r.dato_corto > 0) {
            t += ` En ${plural(r.dato_corto, 'indicador', 'indicadors')} l'última dada publicada és anterior a ${total.anio_fin_max}.`;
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
    <a href="/ca/analisis" class="text-blue-600 dark:text-blue-400 hover:underline no-underline">← Anàlisi en dades</a>
    <span>·</span>
    <span class="rounded-full bg-sky-100 dark:bg-sky-950/60 px-2.5 py-0.5 text-sky-800 dark:text-sky-300">Balanç d'un mandat</span>
    <span>·</span>
    <a href="/ca/analisis/espana-en-cifras" class="hover:underline text-gray-600 dark:text-gray-400 no-underline">Espanya en xifres: els últims deu anys →</a>
</div>

# 🏛️ El Govern de Sánchez en xifres (2018-2026)

Aquesta pàgina mesura com han canviat **{total.indicadores} indicadors oficials** d'Espanya entre la presa de possessió de {total.presidente}, el {fecha(total.dia_inicio, total.mes_inicio, total.anio_inicio)}, i les eleccions generals del {fecha(total.dia_fin, total.mes_fin, total.anio_fin)}. Són els mateixos indicadors d'[Espanya en xifres](/ca/analisis/espana-en-cifras) i {total.indicadores - 50} més d'afegits, de {total.fuentes} fonts: ocupació, preus i salaris, habitatge, comptes públics, salut, educació, seguretat i justícia, energia i medi ambient, mobilitat, institucions, protecció social i igualtat. Totes les xifres van **per habitant, en percentatge o en taxa**, i els imports en **euros de {total.anio_base}, descomptada la inflació**.

Per a cada indicador es dona el **punt de partida** (l'última dada tancada abans de juny de 2018: l'any {total.anio_partida}, o maig o el primer trimestre de 2018 en les sèries mensuals i trimestrals), l'**última dada publicada**, també del 2026 si ja n'hi ha, i el canvi entre totes dues, amb tres comparacions per posar-lo en context: el que va canviar la **Unió Europea** en els mateixos anys, la **tendència prèvia** (quant es movia el mateix indicador en un període igual de llarg abans del 2018) i els anys de la **pandèmia**.

Abans de llegir les xifres, tres avisos:

- **Que una dada canviï durant un Govern no vol dir que l'hagi canviat el Govern.** Molts indicadors depenen de la conjuntura internacional (preus de l'energia, tipus d'interès del Banc Central Europeu), de la Unió Europea (fons, normes, objectius climàtics), de decisions de Governs anteriors i de les comunitats autònomes.
- **La pandèmia del 2020 cau al mig del període.** Va enfonsar l'activitat, l'ocupació i la mobilitat el 2020 i va disparar la despesa i el deute públics; bona part del que es veu el 2020 i el 2021 es deu a ella.
- **La sanitat, l'educació i l'habitatge són competències de les comunitats autònomes.** El Govern central fixa les bases i part del finançament, però les llistes d'espera, els metges d'atenció primària, els professors o l'habitatge públic depenen sobretot dels governs autonòmics.

Aquest mateix mètode serveix per a qualsevol altre president: les dates són en un sol lloc i n'hi ha prou de canviar-les. És una elaboració pròpia de SpainFacts amb dades oficials; el mètode complet és al final.

## Com llegir aquesta pàgina

Cada indicador porta una d'aquestes tres etiquetes de **sentit**:

- **↑ Pujar és millor**: per exemple, la taxa d'ocupació, l'esperança de vida o el reciclatge.
- **↓ Baixar és millor**: per exemple, l'atur, el deute públic o les emissions.
- **○ Sense valoració**: que pugi o baixi no és en si millor ni pitjor, o depèn de per a qui (la inflació, el preu de l'habitatge, la despesa pública, la despesa en defensa, el salari mínim...).

**Qui decideix el sentit?** No el decideix SpainFacts segons les seves preferències: es pren de l'**objectiu declarat de les polítiques públiques** (la Constitució, una llei, una estratègia nacional o europea amb una meta concreta) o del **consens de l'organisme que publica la dada** (Eurostat, l'OCDE, l'OMS...). Quan no hi ha un objectiu clar, o el mateix canvi és bo per a uns i dolent per a uns altres, l'indicador queda **sense valoració**. La taula de sota dona el motiu de cadascun.

**Què vol dir «millora», «empitjora» o «estable»?** Es compara l'última dada amb la de partida. Si el canvi és menor que el que aquest indicador **sol moure's d'un any a l'altre** (la mediana dels seus canvis anuals en tota la sèrie), es considera **estable**. Si és més gran, és **millora** o **empitjora** segons el seu sentit. L'etiqueta només descriu cap a on s'ha mogut la dada: **no diu per què va canviar ni de qui és el mèrit o la culpa**.

**De quan és l'última dada?** Del període més recent publicat, també del 2026: l'últim mes o trimestre en les taxes, els preus i els saldos («oct. 2026», «2T 2026»); els dotze últims mesos en el que se suma al llarg de l'any, com els delictes o els viatges («12 mesos fins a juny 2026»); i de gener a l'últim mes, comparat amb els mateixos mesos del {total.anio_partida}, en les quotes que canvien molt d'un mes a l'altre, com la de cotxes elèctrics («2026 (gen.-set.)»). El que només es publica un cop l'any es queda en l'últim any publicat, i la targeta ho avisa amb «dada fins al».

<details class="my-4">
<summary class="cursor-pointer font-semibold">Tots els indicadors, agrupats pel seu sentit, amb el motiu de cadascun</summary>
<div class="not-prose overflow-x-auto my-3">
<table class="w-full text-sm">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 pl-2">Per què té aquest sentit</th>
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

A les targetes, l'etiqueta de color és el canvi en el període (verd si millora, vermell si empitjora, blau si no es valora); a sota hi ha el sentit, el resultat i el canvi de la UE en els mateixos anys. La línia discontínua de la minigràfica marca el 2018. Els canvis dels percentatges van en punts (p.p.) i els de les xifres en euros o per habitant, en % de variació.

## Resum: què ha millorat i què ha empitjorat

<Grid cols=4>
    <KpiCard
        title="Milloren"
        value={total.mejoran}
        formattedValue="{total.mejoran} de {total.valorables}"
        period="indicadors que es valoren"
        direction="positive-up"
    />
    <KpiCard
        title="Empitjoren"
        value={total.empeoran}
        formattedValue="{total.empeoran} de {total.valorables}"
        period="indicadors que es valoren"
        direction="positive-down"
    />
    <KpiCard
        title="Estables"
        value={total.estables}
        formattedValue="{total.estables} de {total.valorables}"
        period="canvi menor que la variació habitual d'un any"
    />
    <KpiCard
        title="Millor que la UE en el mateix període"
        value={total.ue_mejor}
        formattedValue="{total.ue_mejor} de {total.ue_valorables}"
        period="indicadors amb dada europea · {total.ue_peor} pitjor · {total.ue_similar} semblant"
        direction="positive-up"
    />
</Grid>

Dels {total.indicadores} indicadors, **{total.valorables} es valoren** i tenen dada al principi i al final del període: **{total.mejoran} milloren, {total.empeoran} empitjoren i {total.estables} es mantenen estables**. Uns altres {total.neutros} no es valoren i en {total.sin_dato} no hi ha dada anterior a 2018. En {total.dato_corto} indicadors l'última dada publicada és anterior a {total.anio_fin_max}, de manera que no cobreix tot el període: la targeta ho indica amb «dada fins al».

**Davant de la Unió Europea.** En {total.ue_valorables} dels indicadors que es valoren hi ha una dada europea comparable per als mateixos anys. Espanya va millorar més (o va empitjorar menys) que la mitjana de la UE en **{total.ue_mejor}**, menys en **{total.ue_peor}** i de manera semblant en {total.ue_similar}.

**Venia d'abans?** En el període de la mateixa durada anterior al 2018, {total.previa_mejoraba} d'aquests indicadors ja milloraven, {total.previa_empeoraba} empitjoraven i {total.previa_estable} estaven estables. Dels {total.mejoran} que milloren, **{total.mejoran_y_mejoraban} ja venien millorant**; dels {total.empeoran} que empitjoren, **{total.empeoran_y_empeoraban} ja venien empitjorant**. Canvien de tendència {total.mejoran_y_empeoraban} que empitjoraven i ara milloren i {total.empeoran_y_mejoraban} que milloraven i ara empitjoren. És només una dada per veure la inèrcia de cada sèrie: no atribueix res a ningú.

**La pandèmia.** Dels {pandemia[0]?.con_dato} indicadors valorables amb dada del 2019 i del 2020, {pandemia[0]?.peor_2020} van empitjorar el 2020 més del que solen moure's en un any i {pandemia[0]?.mejor_2020} van millorar; en {pandemia[0]?.recuperado_2021} dels que van empitjorar, la dada del 2021 ja era a menys d'una variació habitual de la del 2019. El valor del 2019, el 2020 i el 2021 de cada indicador és a la taula final.

<div class="not-prose grid gap-4 md:grid-cols-3 my-4">
    <div class="rounded-xl border border-emerald-200 dark:border-emerald-900 bg-emerald-50/60 dark:bg-emerald-950/30 p-4">
        <p class="text-sm font-bold text-emerald-800 dark:text-emerald-300 mb-2">Milloren ({total.mejoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each filas.filter((d) => d.evolucion === 'Mejora').sort((a, b) => (b.intensidad ?? 0) - (a.intensidad ?? 0)) as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_partida, d)} ({periodo(d.periodo_partida)}) → {cifra(d.valor_ultimo, d)} ({periodo(d.periodo_ultimo)})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-rose-200 dark:border-rose-900 bg-rose-50/60 dark:bg-rose-950/30 p-4">
        <p class="text-sm font-bold text-rose-800 dark:text-rose-300 mb-2">Empitjoren ({total.empeoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each filas.filter((d) => d.evolucion === 'Empeora').sort((a, b) => (b.intensidad ?? 0) - (a.intensidad ?? 0)) as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_partida, d)} ({periodo(d.periodo_partida)}) → {cifra(d.valor_ultimo, d)} ({periodo(d.periodo_ultimo)})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-[var(--sf-border)] bg-[var(--sf-bg-subtle)] p-4">
        <p class="text-sm font-bold text-gray-700 dark:text-gray-300 mb-2">Estables ({total.estables})</p>
        <ul class="space-y-1.5 text-sm">
            {#each filas.filter((d) => d.evolucion === 'Estable') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_partida, d)} ({periodo(d.periodo_partida)}) → {cifra(d.valor_ultimo, d)} ({periodo(d.periodo_ultimo)})</span></li>
            {/each}
        </ul>
    </div>
</div>

Cada llista va ordenada de més a menys canvi respecte a la variació habitual de l'indicador.

## 1. Població

{parrafoTema(1, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 1) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 2. Economia i ocupació

{parrafoTema(2, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 2) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

La taxa d'atur, l'atur juvenil i la temporalitat són trimestrals (EPA) i l'afiliació és mensual: el punt de partida és el primer trimestre o el maig de 2018 i l'última dada és l'últim trimestre o mes publicat. Com que aquestes sèries no estan desestacionalitzades, la descàrrega en CSV de la taula final dona també el canvi respecte al mateix trimestre o mes de l'últim any. El PIB per habitant és el dels quatre últims trimestres publicats (respecte als quatre que acaben el primer trimestre de 2018).

## 3. Preus, salaris i renda

{parrafoTema(3, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 3) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 4. Habitatge

{parrafoTema(4, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 4) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 5. Comptes públics

{parrafoTema(5, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 5) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 6. Salut

{parrafoTema(6, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 6) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 7. Educació

{parrafoTema(7, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 7) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

PISA es fa cada tres anys: el punt de partida és l'edició del 2015 i l'última dada, la del 2022.

## 8. Seguretat i justícia

{parrafoTema(8, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 8) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

Els ciberdelictes es compten a part des del 2019, de manera que no tenen punt de partida en aquest balanç.

## 9. Energia, clima i medi ambient

{parrafoTema(9, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 9) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 10. Mobilitat i connectivitat

{parrafoTema(10, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 10) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 11. Institucions i transparència

{parrafoTema(11, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 11) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

La participació compara les eleccions generals del 2016 amb les del 2023; les del {fecha(total.dia_fin, total.mes_fin, total.anio_fin)} encara no tenen resultats oficials publicats a la font (els fitxers de resultats del Ministeri de l'Interior, que solen trigar unes quantes setmanes), així que encara no entren a la sèrie. Els decrets llei i la pròrroga dels Pressupostos s'analitzen Govern a Govern a [Decrets llei](/ca/transparencia/decretos-ley) i [Pressupostos](/ca/transparencia/presupuestos).

## 12. Protecció social i igualtat

{parrafoTema(12, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 12) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## Espanya i la Unió Europea en el mateix període

Per a {total.con_ue} indicadors hi ha una sèrie europea comparable (Eurostat i, en corrupció percebuda, Transparency International). La taula compara el canvi d'Espanya amb el de la mitjana de la UE-27 entre els mateixos anys, amb la xifra de la font europea, que pot diferir una mica de la nacional de les targetes. «Semblant» vol dir que la diferència entre els dos canvis és menor que el que sol moure's la dada d'Espanya d'un any a l'altre. La posició 1 és la millor dada de la UE segons el sentit de l'indicador; en els que no es valoren, el valor més alt.

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Anys</th>
            <th class="py-2 px-2 text-right">Canvi d'Espanya</th>
            <th class="py-2 px-2 text-right">Canvi de la UE</th>
            <th class="py-2 px-2">Resultat</th>
            <th class="py-2 pl-2 text-right">Posició a la UE</th>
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

## Tots els indicadors

La taula reuneix totes les columnes del balanç: sentit, punt de partida, última dada, canvi i resultat; el canvi en un període igual de llarg abans del 2018; el canvi de la UE en els mateixos anys i els valors del 2019, el 2020 i el 2021. Es pot descarregar sencera en CSV.

<DownloadCsvButton data={fichas} filename="gobierno_sanchez_en_cifras" />

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Sentit</th>
            <th class="py-2 px-2 text-right">Partida</th>
            <th class="py-2 px-2 text-right">Última dada</th>
            <th class="py-2 px-2 text-right">Canvi</th>
            <th class="py-2 px-2">Resultat</th>
            <th class="py-2 px-2 text-right">Abans del 2018</th>
            <th class="py-2 px-2 text-right">UE</th>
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

A la columna UE, el primer número és el canvi d'Espanya i el segon, el de la UE-27, tots dos amb la font europea. «Abans del 2018» és el canvi del mateix indicador en un període de la mateixa durada que acaba el {total.anio_partida}.

---

**Mètode, fonts i notes**

- **Elaboració pròpia** a partir de taules que SpainFacts ja publica amb dades oficials: INE, Eurostat, Banc d'Espanya, IGAE, Seguretat Social, IMSERSO, Consell General del Poder Judicial, ministeris de Treball, Habitatge, Sanitat, Educació, Interior, Transició Ecològica i Transformació Digital, Red Eléctrica, AEMET, DGT, BOE, OTAN, Consell d'Europa, Agència Europea de Medi Ambient i Transparency International. Cada targeta enllaça a la pàgina amb la sèrie completa i, des de la seva etiqueta de font, a la fitxa de la font oficial.
- **Període:** del {fecha(total.dia_inicio, total.mes_inicio, total.anio_inicio)} al {fecha(total.dia_fin, total.mes_fin, total.anio_fin)}. **Punt de partida:** l'últim període tancat abans de la presa de possessió ({total.anio_partida} en les sèries anuals; maig de 2018 en les mensuals; primer trimestre de 2018 en les trimestrals; l'última dada dels tres anys anteriors en les que no són anuals, com PISA o les eleccions). **Última dada:** la més recent publicada abans del final del període, també del 2026: l'últim mes, trimestre o semestre en taxes, preus i saldos; els dotze últims mesos en els fluxos que se sumen per any (respecte als dotze mesos que acaben abans de juny de 2018, o l'any {total.anio_partida}); de gener a l'últim mes en les quotes mensuals estacionals (respecte als mateixos mesos del {total.anio_partida}); en el que només es publica per anys, l'últim any complet. Les minigràfiques només tenen anys complets.
- **Ajustos:** per habitant (població resident de l'INE), en percentatge o en taxa; els euros, en euros constants de {total.anio_base} amb l'IPC.
- **Millora, empitjora, estable:** segons el sentit de cada indicador i si el canvi supera la mediana dels seus canvis d'un any al següent. Els recomptes són només recomptes: no se sumen ni es ponderen els indicadors en una nota.
- **Tendència prèvia:** el canvi de l'indicador en un període de la mateixa durada que acaba el {total.anio_partida} (o el més semblant que permeti la sèrie, d'almenys tres anys). Es dona com a context, no per atribuir el canvi.
- **UE:** canvi d'Espanya i de la UE-27 entre l'últim any amb dada fins al {total.anio_partida} i l'últim disponible, amb la font europea; quan la font no dona l'agregat de la UE, mitjana simple dels estats membres amb dada (almenys 20).
- **Mateix tracte per a qualsevol Govern:** les dates del període són en un únic lloc (el fitxer `sanchez_mandato` del repositori); canviant-les, el mateix càlcul serveix per a un altre president.
- El mètode complet, amb les fórmules, els indicadors que han quedat fora i les limitacions, és al [repositori de SpainFacts](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/gobierno-sanchez.md) (en castellà). Per als deu últims anys de cada indicador, consulta [Espanya en xifres](/ca/analisis/espana-en-cifras).
