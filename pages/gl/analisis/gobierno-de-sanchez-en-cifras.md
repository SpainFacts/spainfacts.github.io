---
title: "O Goberno de Sánchez en cifras (2018-2026)"
description: "Balance en datos do período de Pedro Sánchez, da toma de posesión do 2 de xuño de 2018 ás eleccións do 29 de novembro de 2026: 74 indicadores oficiais por habitante e en euros constantes, o seu punto de partida e o seu último dato, o cambio da UE no mesmo período, a tendencia previa e a pandemia."
i18n_origen: 9eff9495132c
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import DownloadCsvButton from '../../../../../../../src/lib/components/DownloadCsvButton.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Textos da páxina en galego (o SQL e o marcado son os mesmos ca en castelán)
    const IDIOMA = 'gl';
    const ruta = (p) => '/gl' + p;
    const PUNTOS = 'p.p.';
    const MESES = ['xaneiro', 'febreiro', 'marzo', 'abril', 'maio', 'xuño', 'xullo', 'agosto', 'setembro', 'outubro', 'novembro', 'decembro'];
    const MESES_CORTOS = ['xan.', 'feb.', 'mar.', 'abr.', 'maio', 'xuño', 'xul.', 'ago.', 'set.', 'out.', 'nov.', 'dec.'];
    const SENTIDO = { positivo: '↑ Subir é mellor', negativo: '↓ Baixar é mellor', neutro: '○ Sen valoración' };
    const SENTIDO_TITULO = { positivo: 'Subir é mellor', negativo: 'Baixar é mellor', neutro: 'Sen valoración' };
    const EVOLUCION = {
        'Mejora': 'Mellora',
        'Empeora': 'Empeora',
        'Estable': 'Estable',
        'Sin valoración': 'Sen valoración',
        'Sin dato': 'Sen dato anterior a 2018'
    };
    const PREVIA = {
        'Mejoraba': 'Melloraba',
        'Empeoraba': 'Empeoraba',
        'Estable': 'Estable',
        'Sin valoración': 'Sen valoración',
        'Sin serie previa': 'Sen serie previa'
    };
    const UE = {
        'Mejor que la UE': 'Mellor ca a UE',
        'Peor que la UE': 'Peor ca a UE',
        'Similar a la UE': 'Similar á UE',
        'Sin valoración': 'Sen valoración'
    };
    const T = {
        desde: 'desde',
        datoHasta: 'dato ata',
        ue: 'UE',
        sinUe: 'sen comparación europea',
        marca: 'xuño 2018',
        de: 'de'
    };

    $: filas = Array.from(fichas ?? []);
    $: porId = Object.fromEntries(filas.map((d) => [d.indicador_id, d]));
    $: textoDe = Object.fromEntries(Array.from(textos ?? []).filter((t) => t.idioma === IDIOMA).map((t) => [t.indicador_id, t]));
    $: total = Array.from(balance ?? []).find((b) => b.orden_tema === 0) ?? {};
    $: porTema = Object.fromEntries(Array.from(balance ?? []).map((b) => [b.orden_tema, b]));

    // Datas e períodos
    const fecha = (d, m, a) => (a ? `${d} de ${MESES[m - 1]} de ${a}` : '');
    // Etiquetas de periodo de sanchez_indicadores: 'AAAA', 'AAAA-MM', 'AAAA-TN', 'AAAA-SN',
    // 'AAAA-M01-MMM' (de enero a MMM) y '12M-AAAA-MM' (doce meses hasta AAAA-MM)
    const SEMESTRES = ['1.º sem.', '2.º sem.'];
    const periodo = (p) => {
        const s = String(p ?? '');
        let r = s.match(/^(\d{4})-T(\d)$/);
        if (r) return `${r[2]}T ${r[1]}`;
        r = s.match(/^(\d{4})-S(\d)$/);
        if (r) return `${SEMESTRES[Number(r[2]) - 1]} ${r[1]}`;
        r = s.match(/^(\d{4})-M(\d{2})-M(\d{2})$/);
        if (r) return `${r[1]} (${MESES_CORTOS[Number(r[2]) - 1]}-${MESES_CORTOS[Number(r[3]) - 1]})`;
        r = s.match(/^12M-(\d{4})-(\d{2})$/);
        if (r) return `12 meses ata ${MESES_CORTOS[Number(r[2]) - 1]} ${r[1]}`;
        r = s.match(/^(\d{4})-(\d{2})$/);
        if (r) return `${MESES_CORTOS[Number(r[2]) - 1]} ${r[1]}`;
        return s;
    };

    // Nomes, unidades e cifras
    const nombre = (d, tx) => tx[d?.indicador_id]?.nombre ?? d?.nombre ?? '';
    const unidad = (d, tx) => (tx[d?.indicador_id]?.unidad ?? d?.unidad ?? '').replace('euros constantes', `euros de ${d?.anio_base}`);
    const motivo = (d, tx) => tx[d?.indicador_id]?.motivo_sentido ?? '';
    const sufijo = (d) => (d?.unidad?.startsWith('%') ? ' %' : d?.unidad?.startsWith('euros constantes') ? ' €' : '');
    const cifra = (v, d) => (v === null || v === undefined ? '-' : formatNumber(v, d?.decimales ?? 1) + sufijo(d));
    const signo = (v) => (v > 0 ? '+' : '');
    // Cambio no período: diferenza (indicadores 'absoluta') ou variación en % ('relativa')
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
    // Cambio na fonte europea (en % se o indicador é 'relativa'; se non, na súa unidade)
    const ueUnidad = (d) => (d?.variacion === 'relativa' ? '%' : d?.unidad_europa?.startsWith('%') ? PUNTOS : '');
    const ueCambio = (v, d) =>
        v === null || v === undefined ? '-' : `${signo(v)}${formatNumber(v, d?.variacion === 'relativa' ? 1 : (d?.decimales ?? 1))}${ueUnidad(d) ? ' ' + ueUnidad(d) : ''}`;
    const puesto = (p, n) => (p ? `${p}.º de ${n}` : '-');
    const direccion = (d) => (d?.sentido === 'positivo' ? 'positive-up' : d?.sentido === 'negativo' ? 'positive-down' : 'neutral');
    const colorEvolucion = (e) =>
        e === 'Mejora' || e === 'Mejoraba' || e === 'Mejor que la UE'
            ? 'text-emerald-700 dark:text-emerald-400'
            : e === 'Empeora' || e === 'Empeoraba' || e === 'Peor que la UE'
              ? 'text-rose-700 dark:text-rose-400'
              : 'text-gray-500 dark:text-gray-400';

    // Tarxetas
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

    // Parágrafo de cada bloque, xerado cos datos
    const plural = (n, uno, varios) => `${n ?? 0} ${n === 1 ? uno : varios}`;
    const parrafoTema = (o, b, f, tx) => {
        const r = b[o];
        if (!r) return '';
        const lista = f.filter((d) => d.orden_tema === o);
        const top = lista
            .filter((d) => d.evolucion === 'Mejora' || d.evolucion === 'Empeora')
            .sort((x, y) => (y.intensidad ?? 0) - (x.intensidad ?? 0))[0];
        let t = `Este bloque reúne ${plural(r.indicadores, 'indicador', 'indicadores')}. `;
        if (r.valorables > 0) {
            t += `Dos ${r.valorables} que se valoran, ${plural(r.mejoran, 'mellora', 'melloran')}, ${plural(r.empeoran, 'empeora', 'empeoran')} e ${plural(r.estables, 'mantense estable', 'mantéñense estables')}`;
            t += r.neutros > 0 ? `; ${plural(r.neutros, 'non se valora', 'non se valoran')}.` : '.';
        } else {
            t += 'Ningún se valora: que suban ou baixen non é en si mellor nin peor.';
        }
        if (top) {
            t += ` O que máis se moveu respecto á súa variación habitual é «${nombre(top, tx)}»: ${cifra(top.valor_partida, top)} en ${periodo(top.periodo_partida)} e ${cifra(top.valor_ultimo, top)} en ${periodo(top.periodo_ultimo)} (${(EVOLUCION[top.evolucion] ?? '').toLowerCase()}).`;
        }
        if (r.ue_valorables > 0) {
            t += ` Fronte ao cambio da UE nos mesmos anos: ${r.ue_mejor} mellor, ${r.ue_peor} peor e ${r.ue_similar} parecido.`;
        }
        if (r.dato_corto > 0) {
            t += ` En ${plural(r.dato_corto, 'indicador', 'indicadores')} o último dato publicado é anterior a ${total.anio_fin_max}.`;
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
    <a href="/gl/analisis" class="text-blue-600 dark:text-blue-400 hover:underline no-underline">← Análise en datos</a>
    <span>·</span>
    <span class="rounded-full bg-sky-100 dark:bg-sky-950/60 px-2.5 py-0.5 text-sky-800 dark:text-sky-300">Balance dun mandato</span>
    <span>·</span>
    <a href="/gl/analisis/espana-en-cifras" class="hover:underline text-gray-600 dark:text-gray-400 no-underline">España en cifras: os últimos dez anos →</a>
</div>

# 🏛️ O Goberno de Sánchez en cifras (2018-2026)

Esta páxina mide como cambiaron **{total.indicadores} indicadores oficiais** de España entre a toma de posesión de {total.presidente}, o {fecha(total.dia_inicio, total.mes_inicio, total.anio_inicio)}, e as eleccións xerais do {fecha(total.dia_fin, total.mes_fin, total.anio_fin)}. Son os mesmos indicadores de [España en cifras](/gl/analisis/espana-en-cifras) e outros {total.indicadores - 50} engadidos, de {total.fuentes} fontes: emprego, prezos e salarios, vivenda, contas públicas, saúde, educación, seguridade e xustiza, enerxía e medio ambiente, mobilidade, institucións, protección social e igualdade. Todas as cifras van **por habitante, en porcentaxe ou en taxa**, e os importes en **euros de {total.anio_base}, descontada a inflación**.

Para cada indicador dáse o **punto de partida** (o último dato pechado antes de xuño de 2018: o ano {total.anio_partida}, ou maio ou o primeiro trimestre de 2018 nas series mensuais e trimestrais), o **último dato publicado**, tamén de 2026 se xa o hai, e o cambio entre os dous, con tres comparacións para poñelo en contexto: o que cambiou a **Unión Europea** nos mesmos anos, a **tendencia previa** (canto se movía o mesmo indicador nun período igual de longo antes de 2018) e os anos da **pandemia**.

Antes de ler as cifras, tres avisos:

- **Que un dato cambie durante un Goberno non quere dicir que o cambiase o Goberno.** Moitos indicadores dependen da conxuntura internacional (prezos da enerxía, tipos de xuro do Banco Central Europeo), da Unión Europea (fondos, normas, obxectivos climáticos), de decisións de Gobernos anteriores e das comunidades autónomas.
- **A pandemia de 2020 cae no medio do período.** Afundiu a actividade, o emprego e a mobilidade en 2020 e disparou o gasto e a débeda públicos; boa parte do que se ve en 2020 e 2021 débese a ela.
- **Sanidade, educación e vivenda son competencias das comunidades autónomas.** O Goberno central fixa as bases e parte do financiamento, pero as listas de espera, os médicos de atención primaria, os profesores ou a vivenda pública dependen sobre todo dos gobernos autonómicos.

Este mesmo método serve para calquera outro presidente: as datas están nun só sitio e abonda con cambialas. É unha elaboración propia de SpainFacts con datos oficiais; o método completo está ao final.

## Como ler esta páxina

Cada indicador leva unha destas tres etiquetas de **sentido**:

- **↑ Subir é mellor**: por exemplo, a taxa de emprego, a esperanza de vida ou a reciclaxe.
- **↓ Baixar é mellor**: por exemplo, o paro, a débeda pública ou as emisións.
- **○ Sen valoración**: que suba ou baixe non é en si mellor nin peor, ou depende de para quen (a inflación, o prezo da vivenda, o gasto público, o gasto en defensa, o salario mínimo...).

**Quen decide o sentido?** Non o decide SpainFacts segundo as súas preferencias: tómase do **obxectivo declarado das políticas públicas** (a Constitución, unha lei, unha estratexia nacional ou europea cunha meta concreta) ou do **consenso do organismo que publica o dato** (Eurostat, a OCDE, a OMS...). Cando non hai un obxectivo claro, ou o mesmo cambio é bo para uns e malo para outros, o indicador queda **sen valoración**. A táboa de embaixo dá o motivo de cada un.

**Que quere dicir «mellora», «empeora» ou «estable»?** Compárase o último dato co de partida. Se o cambio é menor do que ese indicador **adoita moverse dun ano a outro** (a mediana dos seus cambios anuais en toda a serie), considérase **estable**. Se é maior, é **mellora** ou **empeora** segundo o seu sentido. A etiqueta só describe cara a onde se moveu o dato: **non di por que cambiou nin de quen é o mérito ou a culpa**.

**De cando é o último dato?** Do período máis recente publicado, tamén de 2026: o último mes ou trimestre nas taxas, os prezos e os saldos («out. 2026», «2T 2026»); os doce últimos meses no que se suma ao longo do ano, como os delitos ou as viaxes («12 meses ata xuño 2026»); e de xaneiro ao último mes, comparado cos mesmos meses de {total.anio_partida}, nas cotas que cambian moito dun mes a outro, como a de coches eléctricos («2026 (xan.-set.)»). O que só se publica unha vez ao ano queda no último ano publicado, e a tarxeta avísao con «dato ata».

<details class="my-4">
<summary class="cursor-pointer font-semibold">Todos os indicadores, agrupados polo seu sentido, co motivo de cada un</summary>
<div class="not-prose overflow-x-auto my-3">
<table class="w-full text-sm">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 pl-2">Por que ten este sentido</th>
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

Nas tarxetas, a etiqueta de cor é o cambio no período (verde se mellora, vermello se empeora, azul se non se valora); debaixo van o sentido, o resultado e o cambio da UE nos mesmos anos. A liña descontinua da minigráfica marca 2018. Os cambios das porcentaxes van en puntos (p.p.) e os das cifras en euros ou por habitante, en % de variación.

## Resumo: que mellorou e que empeorou

<Grid cols=4>
    <KpiCard
        title="Melloran"
        value={total.mejoran}
        formattedValue="{total.mejoran} de {total.valorables}"
        period="indicadores que se valoran"
        direction="positive-up"
    />
    <KpiCard
        title="Empeoran"
        value={total.empeoran}
        formattedValue="{total.empeoran} de {total.valorables}"
        period="indicadores que se valoran"
        direction="positive-down"
    />
    <KpiCard
        title="Estables"
        value={total.estables}
        formattedValue="{total.estables} de {total.valorables}"
        period="cambio menor ca a variación habitual dun ano"
    />
    <KpiCard
        title="Mellor ca a UE no mesmo período"
        value={total.ue_mejor}
        formattedValue="{total.ue_mejor} de {total.ue_valorables}"
        period="indicadores con dato europeo · {total.ue_peor} peor · {total.ue_similar} parecido"
        direction="positive-up"
    />
</Grid>

Dos {total.indicadores} indicadores, **{total.valorables} valóranse** e teñen dato ao principio e ao final do período: **{total.mejoran} melloran, {total.empeoran} empeoran e {total.estables} mantéñense estables**. Outros {total.neutros} non se valoran e en {total.sin_dato} non hai dato anterior a 2018. En {total.dato_corto} indicadores o último dato publicado é anterior a {total.anio_fin_max}, así que non cobre todo o período: a tarxeta indícao con «dato ata».

**Fronte á Unión Europea.** En {total.ue_valorables} dos indicadores que se valoran hai un dato europeo comparable para os mesmos anos. España mellorou máis (ou empeorou menos) ca a media da UE en **{total.ue_mejor}**, menos en **{total.ue_peor}** e de forma parecida en {total.ue_similar}.

**Viña de antes?** No período da mesma duración anterior a 2018, {total.previa_mejoraba} destes indicadores xa melloraban, {total.previa_empeoraba} empeoraban e {total.previa_estable} estaban estables. Dos {total.mejoran} que melloran, **{total.mejoran_y_mejoraban} xa viñan mellorando**; dos {total.empeoran} que empeoran, **{total.empeoran_y_empeoraban} xa viñan empeorando**. Cambian de tendencia {total.mejoran_y_empeoraban} que empeoraban e agora melloran e {total.empeoran_y_mejoraban} que melloraban e agora empeoran. É só un dato para ver a inercia de cada serie: non atribúe nada a ninguén.

**A pandemia.** Dos {pandemia[0]?.con_dato} indicadores valorables con dato de 2019 e 2020, {pandemia[0]?.peor_2020} empeoraron en 2020 máis do que adoitan moverse nun ano e {pandemia[0]?.mejor_2020} melloraron; en {pandemia[0]?.recuperado_2021} dos que empeoraron, o dato de 2021 xa estaba a menos dunha variación habitual do de 2019. O valor de 2019, 2020 e 2021 de cada indicador está na táboa final.

<div class="not-prose grid gap-4 md:grid-cols-3 my-4">
    <div class="rounded-xl border border-emerald-200 dark:border-emerald-900 bg-emerald-50/60 dark:bg-emerald-950/30 p-4">
        <p class="text-sm font-bold text-emerald-800 dark:text-emerald-300 mb-2">Melloran ({total.mejoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each filas.filter((d) => d.evolucion === 'Mejora').sort((a, b) => (b.intensidad ?? 0) - (a.intensidad ?? 0)) as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_partida, d)} ({periodo(d.periodo_partida)}) → {cifra(d.valor_ultimo, d)} ({periodo(d.periodo_ultimo)})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-rose-200 dark:border-rose-900 bg-rose-50/60 dark:bg-rose-950/30 p-4">
        <p class="text-sm font-bold text-rose-800 dark:text-rose-300 mb-2">Empeoran ({total.empeoran})</p>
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

Cada lista vai ordenada de maior a menor cambio respecto á variación habitual do indicador.

## 1. Poboación

{parrafoTema(1, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 1) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 2. Economía e emprego

{parrafoTema(2, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 2) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

A taxa de paro, o paro xuvenil e a temporalidade son trimestrais (EPA) e a afiliación é mensual: o punto de partida é o primeiro trimestre ou maio de 2018 e o último dato é o último trimestre ou mes publicado. Como estas series non están desestacionalizadas, a descarga en CSV da táboa final dá tamén o cambio fronte ao mesmo trimestre ou mes do último ano. O PIB por habitante é o dos catro últimos trimestres publicados (fronte aos catro que rematan no primeiro trimestre de 2018).

## 3. Prezos, salarios e renda

{parrafoTema(3, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 3) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 4. Vivenda

{parrafoTema(4, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 4) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 5. Contas públicas

{parrafoTema(5, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 5) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 6. Saúde

{parrafoTema(6, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 6) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 7. Educación

{parrafoTema(7, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 7) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

PISA faise cada tres anos: o punto de partida é a edición de 2015 e o último dato, a de 2022.

## 8. Seguridade e xustiza

{parrafoTema(8, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 8) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

Os ciberdelitos cóntanse á parte desde 2019, así que non teñen punto de partida neste balance.

## 9. Enerxía, clima e medio ambiente

{parrafoTema(9, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 9) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 10. Mobilidade e conectividade

{parrafoTema(10, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 10) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 11. Institucións e transparencia

{parrafoTema(11, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 11) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

A participación compara as eleccións xerais de 2016 coas de 2023; as do {fecha(total.dia_fin, total.mes_fin, total.anio_fin)} aínda non teñen resultados oficiais publicados na fonte (os ficheiros de resultados do Ministerio do Interior, que adoitan tardar varias semanas), así que aínda non entran na serie. Os decretos lei e a prórroga dos Orzamentos analízanse Goberno a Goberno en [Decretos lei](/gl/transparencia/decretos-ley) e [Orzamentos](/gl/transparencia/presupuestos).

## 12. Protección social e igualdade

{parrafoTema(12, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 12) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## España e a Unión Europea no mesmo período

Para {total.con_ue} indicadores hai unha serie europea comparable (Eurostat e, en corrupción percibida, Transparency International). A táboa compara o cambio de España co da media da UE-27 entre os mesmos anos, coa cifra da fonte europea, que pode diferir algo da nacional das tarxetas. «Similar» quere dicir que a diferenza entre os dous cambios é menor do que adoita moverse o dato de España dun ano a outro. O posto 1 é o mellor dato da UE segundo o sentido do indicador; nos que non se valoran, o valor máis alto.

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Anos</th>
            <th class="py-2 px-2 text-right">Cambio de España</th>
            <th class="py-2 px-2 text-right">Cambio da UE</th>
            <th class="py-2 px-2">Resultado</th>
            <th class="py-2 pl-2 text-right">Posto na UE</th>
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

## Todos os indicadores

A táboa reúne todas as columnas do balance: sentido, punto de partida, último dato, cambio e resultado; o cambio nun período igual de longo antes de 2018; o cambio da UE nos mesmos anos e os valores de 2019, 2020 e 2021. Pódese descargar enteira en CSV.

<DownloadCsvButton data={fichas} filename="gobierno_sanchez_en_cifras" />

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Sentido</th>
            <th class="py-2 px-2 text-right">Partida</th>
            <th class="py-2 px-2 text-right">Último dato</th>
            <th class="py-2 px-2 text-right">Cambio</th>
            <th class="py-2 px-2">Resultado</th>
            <th class="py-2 px-2 text-right">Antes de 2018</th>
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

Na columna UE, o primeiro número é o cambio de España e o segundo, o da UE-27, os dous coa fonte europea. «Antes de 2018» é o cambio do mesmo indicador nun período da mesma duración que remata en {total.anio_partida}.

---

**Método, fontes e notas**

- **Elaboración propia** a partir de táboas que SpainFacts xa publica con datos oficiais: INE, Eurostat, Banco de España, IGAE, Seguridade Social, IMSERSO, Consello Xeral do Poder Xudicial, ministerios de Traballo, Vivenda, Sanidade, Educación, Interior, Transición Ecolóxica e Transformación Dixital, Red Eléctrica, AEMET, DGT, BOE, OTAN, Consello de Europa, Axencia Europea de Medio Ambiente e Transparency International. Cada tarxeta liga á páxina coa serie completa e, desde a súa etiqueta de fonte, á ficha da fonte oficial.
- **Período:** do {fecha(total.dia_inicio, total.mes_inicio, total.anio_inicio)} ao {fecha(total.dia_fin, total.mes_fin, total.anio_fin)}. **Punto de partida:** o último período pechado antes da toma de posesión ({total.anio_partida} nas series anuais; maio de 2018 nas mensuais; primeiro trimestre de 2018 nas trimestrais; o último dato dos tres anos anteriores nas que non son anuais, como PISA ou as eleccións). **Último dato:** o máis recente publicado antes do final do período, tamén de 2026: o último mes, trimestre ou semestre en taxas, prezos e saldos; os doce últimos meses nos fluxos que se suman por ano (fronte aos doce meses que rematan antes de xuño de 2018, ou o ano {total.anio_partida}); de xaneiro ao último mes nas cotas mensuais estacionais (fronte aos mesmos meses de {total.anio_partida}); no que só se publica por anos, o último ano completo. As minigráficas só teñen anos completos.
- **Axustes:** por habitante (poboación residente do INE), en porcentaxe ou en taxa; os euros, en euros constantes de {total.anio_base} co IPC.
- **Mellora, empeora, estable:** segundo o sentido de cada indicador e se o cambio supera a mediana dos seus cambios dun ano ao seguinte. As contas son só contas: os indicadores non se suman nin se ponderan nunha nota.
- **Tendencia previa:** o cambio do indicador nun período da mesma duración que remata en {total.anio_partida} (ou o máis parecido que permita a serie, de polo menos tres anos). Dáse como contexto, non para atribuír o cambio.
- **UE:** cambio de España e da UE-27 entre o último ano con dato ata {total.anio_partida} e o último dispoñible, coa fonte europea; cando a fonte non dá o agregado da UE, media simple dos Estados membros con dato (polo menos 20).
- **Mesmo trato para calquera Goberno:** as datas do período están nun único sitio (o ficheiro `sanchez_mandato` do repositorio); cambiándoas, o mesmo cálculo serve para outro presidente.
- O método completo, coas fórmulas, os indicadores que quedaron fóra e as limitacións, está no [repositorio de SpainFacts](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/gobierno-sanchez.md) (en castelán). Para os dez últimos anos de cada indicador, consulta [España en cifras](/gl/analisis/espana-en-cifras).
