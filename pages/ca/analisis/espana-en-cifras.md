---
title: "Espanya en xifres: l'estat del país en 50 dades"
description: "Informe anual de SpainFacts: 50 indicadors de població, economia, preus i salaris, habitatge, comptes públics, salut, educació, seguretat, energia, mobilitat i institucions, per habitant i en euros constants, amb la seva evolució a 1, 5 i 10 anys i la posició d'Espanya a la UE."
i18n_origen: b0ba5041b61e
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../../src/lib/utils.js';

    // Textos de la pàgina en català (el SQL i el marcatge són els mateixos que en castellà)
    const ruta = (p) => '/ca' + p;
    const EVOLUCION = {
        'Mejora': 'Millora',
        'Empeora': 'Empitjora',
        'Estable': 'Sense canvi clar',
        'Sin valoración': 'Sense valoració',
        'Sin serie de diez años': 'Sense sèrie de deu anys'
    };
    const PUNTOS = 'p.p.';
    const SENTIDO = { positivo: '↑ Pujar és millor', negativo: '↓ Baixar és millor', neutro: '○ Sense valoració' };

    $: filas = Array.from(fichas ?? []);
    $: porId = Object.fromEntries(filas.map((d) => [d.indicador_id, d]));
    $: textoDe = Object.fromEntries(Array.from(textos ?? []).filter((t) => t.idioma === 'ca').map((t) => [t.indicador_id, t]));

    const nombre = (d, tx) => tx[d?.indicador_id]?.nombre ?? d?.nombre ?? '';
    const unidad = (d, tx) => (tx[d?.indicador_id]?.unidad ?? d?.unidad ?? '').replace('euros constants', `euros de ${d?.anio_base}`);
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
            ? `en 10 anys (des de ${d.anio_10}) · en un any: ${cambioTexto(d, 1)}`
            : `en un any`;
    const motivo = (d, tx) => tx[d?.indicador_id]?.motivo_sentido ?? '';
    // Sentit i resultat en deu anys, a sota del canvi de cada targeta
    const etiquetaTarjeta = (d) => `${SENTIDO[d?.sentido] ?? ''} · ${EVOLUCION[d?.evolucion_10] ?? d?.evolucion_10 ?? ''}`;
    const serieDe = (id, s) => Array.from(s ?? []).filter((x) => x.indicador_id === id).map((x) => ({ ...x, y: x.valor }));
    const puesto = (d) => (d?.puesto_ue ? `${d.puesto_ue} de ${d.n_paises_ue}` : '-');
    const unidadUE = (d) => (d?.indicador_id === 'eco_pib_hab' ? 'índex, UE-27 = 100 (paritat de poder adquisitiu)' : unidad(d, textoDe));

    const x = (id, p) => cifra(p[id]?.valor, p[id]);
    const x10 = (id, p) => cifra(p[id]?.valor_10, p[id]);
    const a = (id, p) => p[id]?.anio ?? '';
    const a10 = (id, p) => p[id]?.anio_10 ?? '';
    const var10 = (id, p) => `${formatNumber(Math.abs(p[id]?.var_10_pct ?? 0), 1)} % ${(p[id]?.dif_10 ?? 0) >= 0 ? 'més' : 'menys'}`;
    const ue = (id, p) =>
        p[id]?.puesto_ue
            ? `posició ${p[id].puesto_ue} de ${p[id].n_paises_ue} a la UE (1 = el valor més ${p[id].sentido === 'negativo' ? 'baix' : 'alt'})`
            : 'sense comparació europea';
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
    <a href="/ca/analisis" class="text-blue-600 dark:text-blue-400 hover:underline no-underline">← Anàlisi en dades</a>
    <span>·</span>
    <span class="rounded-full bg-sky-100 dark:bg-sky-950/60 px-2.5 py-0.5 text-sky-800 dark:text-sky-300">Informe anual</span>
    <span>·</span>
    <a href="/ca/varios/indicadores" class="hover:underline text-gray-600 dark:text-gray-400 no-underline">Veure totes les sèries de seguiment →</a>
</div>

# 🇪🇸 Espanya en xifres: l'estat del país en 50 dades

Aquest informe resumeix com està Espanya amb **{resumen[0]?.indicadores} indicadors** de {resumen[0]?.temas} temes, extrets de les taules oficials que SpainFacts ja publica. Les últimes dades són de {resumen[0]?.anio_min} a {resumen[0]?.anio_max}, segons quan publica cada font, i totes es comparen amb l'any anterior, amb fa cinc anys i amb fa deu. Les xifres van **per habitant, en percentatge o en taxa**, i els imports en **euros de {resumen[0]?.anio_base}, descomptada la inflació**. És una elaboració pròpia: el mètode és al final de la pàgina.

## Com llegir aquesta pàgina

Cada indicador porta una d'aquestes tres etiquetes de **sentit**:

- **↑ Pujar és millor**: per exemple, la taxa d'ocupació, l'esperança de vida o l'electricitat renovable.
- **↓ Baixar és millor**: per exemple, l'atur, el deute públic o les emissions.
- **○ Sense valoració**: que pugi o baixi no és en si millor ni pitjor, o depèn de per a qui (la inflació, el preu de l'habitatge, la despesa pública, la pressió fiscal...).

**Qui decideix el sentit?** No el decideix SpainFacts segons les seves preferències: es pren de l'**objectiu declarat de les polítiques públiques** (la Constitució, una llei, una estratègia nacional o europea amb una meta concreta) o del **consens de l'organisme que publica la dada** (Eurostat, l'OCDE, l'OMS...). Quan no hi ha un objectiu clar, o el mateix canvi és bo per a uns i dolent per a uns altres, l'indicador queda **sense valoració**. La taula de sota dona el motiu de cadascun.

**Què vol dir «millora», «empitjora» o «estable»?** Es compara l'última dada amb la de fa deu anys. Si el canvi és menor que el que aquest indicador **sol moure's d'un any a l'altre** (la mediana dels seus canvis anuals en tota la sèrie), es considera **estable** (sense canvi clar). Si és més gran, és **millora** o **empitjora** segons el seu sentit. L'etiqueta només descriu cap a on s'ha mogut la dada: **no diu per què va canviar ni de qui és el mèrit o la culpa**, que pot ser de la conjuntura internacional, de la pandèmia, de la Unió Europea, de les comunitats autònomes o de decisions preses anys abans.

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

<Grid cols=4>
    <KpiCard
        title="Han millorat en deu anys"
        value={resumen[0]?.mejoran}
        formattedValue="{resumen[0]?.mejoran} de {resumen[0]?.valorables}"
        period="indicadors amb valoració i sèrie de deu anys"
        direction="positive-up"
    />
    <KpiCard
        title="Han empitjorat en deu anys"
        value={resumen[0]?.empeoran}
        formattedValue="{resumen[0]?.empeoran} de {resumen[0]?.valorables}"
        period="indicadors amb valoració i sèrie de deu anys"
        direction="positive-down"
    />
    <KpiCard
        title="Sense canvi clar"
        value={resumen[0]?.estables}
        formattedValue="{resumen[0]?.estables} de {resumen[0]?.valorables}"
        period="canvi menor que la variació habitual d'un any"
    />
    <KpiCard
        title="Espanya al terç millor de la UE"
        value={resumen[0]?.ue_tercio_mejor}
        formattedValue="{resumen[0]?.ue_tercio_mejor} de {resumen[0]?.ue_valorables}"
        period="indicadors amb comparació europea · {resumen[0]?.ue_tercio_peor} al terç pitjor"
        direction="positive-up"
    />
</Grid>

Cada targeta dona l'última dada, la seva unitat i el seu any; l'etiqueta de color és el canvi en deu anys (verd si millora, vermell si empitjora, blau si l'indicador no es valora) i al costat hi ha el canvi en un any; a sota, el sentit de l'indicador i el seu resultat en deu anys. Els canvis dels percentatges van en punts (p.p.) i els de les xifres en euros o per habitant, en % de variació. La minigràfica és la sèrie completa i l'enllaç porta a la pàgina amb el detall.

## 1. Població

L'any {a('pob_mayores_65', porId)}, el {x('pob_mayores_65', porId)} dels residents a Espanya tenia 65 anys o més ({x10('pob_mayores_65', porId)} el {a10('pob_mayores_65', porId)}) i el {x('pob_nacidos_extranjero', porId)} havia nascut en un altre país ({x10('pob_nacidos_extranjero', porId)} el {a10('pob_nacidos_extranjero', porId)}). La fecunditat va ser de {x('pob_fecundidad', porId)} fills per dona el {a('pob_fecundidad', porId)}, davant de {x10('pob_fecundidad', porId)} el {a10('pob_fecundidad', porId)}: {ue('pob_fecundidad', porId)}.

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

## 2. Economia i ocupació

El PIB per habitant, descomptada la inflació, va ser de {x('eco_pib_hab', porId)} el {a('eco_pib_hab', porId)}, un {var10('eco_pib_hab', porId)} que el {a10('eco_pib_hab', porId)}; la productivitat per hora treballada és el {x('eco_productividad_hora', porId)} de la mitjana europea ({x10('eco_productividad_hora', porId)} el {a10('eco_productividad_hora', porId)}). La taxa d'atur va ser del {x('emp_tasa_paro', porId)} el {a('emp_tasa_paro', porId)} ({x10('emp_tasa_paro', porId)} el {a10('emp_tasa_paro', porId)}), {ue('emp_tasa_paro', porId)}, i la dels menors de 25 anys, del {x('emp_paro_juvenil', porId)}.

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

## 3. Preus, salaris i renda

El salari brut mitjà va ser de {x('pre_salario_real', porId)} l'any el {a('pre_salario_real', porId)}, en euros de {porId['pre_salario_real']?.anio_base}: un {var10('pre_salario_real', porId)} que el {a10('pre_salario_real', porId)} un cop descomptada la inflació. La renda mitjana per persona va ser de {x('pre_renta_persona', porId)} ({var10('pre_renta_persona', porId)} que el {a10('pre_renta_persona', porId)}) i el {x('pre_arope', porId)} de la població estava en risc de pobresa o exclusió social ({x10('pre_arope', porId)} el {a10('pre_arope', porId)}).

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

## 4. Habitatge

Comprar un pis de 90 m² costava {x('viv_anios_salario', porId)} anys de salari brut mitjà el {a('viv_anios_salario', porId)}, davant de {x10('viv_anios_salario', porId)} el {a10('viv_anios_salario', porId)}, i el lloguer medià s'enduia el {x('viv_alquiler_salario', porId)} del salari ({x10('viv_alquiler_salario', porId)} el {a10('viv_alquiler_salario', porId)}). Es van acabar {x('viv_terminadas', porId)} habitatges per cada 1.000 habitants ({x10('viv_terminadas', porId)} el {a10('viv_terminadas', porId)}).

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

## 5. Comptes públics

El deute públic va ser del {x('cp_deuda_pib', porId)} del PIB el {a('cp_deuda_pib', porId)} ({x10('cp_deuda_pib', porId)} el {a10('cp_deuda_pib', porId)}), {ue('cp_deuda_pib', porId)}; per habitant, {x('cp_deuda_hab', porId)}, un {var10('cp_deuda_hab', porId)} que el {a10('cp_deuda_hab', porId)} en euros constants. Les administracions van tancar l'any amb un saldo del {x('cp_saldo_pib', porId)} del PIB i van gastar {x('cp_gasto_hab', porId)} per habitant.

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

## 6. Salut

L'esperança de vida en néixer va ser de {x('sal_esperanza_vida', porId)} anys el {a('sal_esperanza_vida', porId)} ({x10('sal_esperanza_vida', porId)} el {a10('sal_esperanza_vida', porId)}), {ue('sal_esperanza_vida', porId)}. La despesa sanitària pública va ser de {x('sal_gasto_publico_hab', porId)} per habitant, un {var10('sal_gasto_publico_hab', porId)} que el {a10('sal_gasto_publico_hab', porId)}, i l'espera mitjana per operar-se, de {x('sal_espera_quirurgica', porId)} dies a final de {a('sal_espera_quirurgica', porId)} ({x10('sal_espera_quirurgica', porId)} el {a10('sal_espera_quirurgica', porId)}).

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

## 7. Educació

El {x('edu_abandono', porId)} dels joves de 18 a 24 anys havia deixat d'estudiar sense passar de l'ESO el {a('edu_abandono', porId)} ({x10('edu_abandono', porId)} el {a10('edu_abandono', porId)}), {ue('edu_abandono', porId)}. El {x('edu_superiores_25_34', porId)} dels de 25 a 34 anys té estudis superiors ({x10('edu_superiores_25_34', porId)} el {a10('edu_superiores_25_34', porId)}), i a PISA {a('edu_pisa_matematicas', porId)} el {x('edu_pisa_matematicas', porId)} dels alumnes de 15 anys no va arribar al nivell bàsic de matemàtiques ({x10('edu_pisa_matematicas', porId)} el {a10('edu_pisa_matematicas', porId)}).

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

## 8. Seguretat

Les forces de seguretat van conèixer {x('seg_infracciones', porId)} infraccions penals per cada 1.000 habitants el {a('seg_infracciones', porId)} ({x10('seg_infracciones', porId)} el {a10('seg_infracciones', porId)}); els ciberdelictes, que es compten a part des del {porId['seg_ciberdelitos']?.anio_inicio}, van ser {x('seg_ciberdelitos', porId)} per cada 1.000. Hi va haver {x('seg_homicidios', porId)} homicidis i assassinats consumats per cada 100.000 habitants ({x10('seg_homicidios', porId)} el {a10('seg_homicidios', porId)}), {ue('seg_homicidios', porId)}.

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

## 9. Energia i clima

Cada habitant va emetre {x('ene_gei_hab', porId)} tones de gasos d'efecte d'hivernacle el {a('ene_gei_hab', porId)} ({x10('ene_gei_hab', porId)} el {a10('ene_gei_hab', porId)}), {ue('ene_gei_hab', porId)}. Les renovables van produir el {x('ene_renovable_electricidad', porId)} de l'electricitat ({x10('ene_renovable_electricidad', porId)} el {a10('ene_renovable_electricidad', porId)}) i el {x('ene_renovable_final', porId)} de tota l'energia consumida. La temperatura mitjana de l'any va quedar {x('ene_anomalia_temperatura', porId)} graus per sobre de la normal de 1991-2020.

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

## 10. Mobilitat

El {x('mov_enchufables', porId)} dels cotxes nous matriculats el {a('mov_enchufables', porId)} van ser elèctrics o híbrids endollables ({x10('mov_enchufables', porId)} el {a10('mov_enchufables', porId)}). Cada habitant va fer {x('mov_transporte_publico', porId)} viatges en transport públic ({x10('mov_transporte_publico', porId)} el {a10('mov_transporte_publico', porId)}), i a les carreteres van morir {x('mov_muertes_trafico', porId)} persones per cada 100.000 habitants, {ue('mov_muertes_trafico', porId)}.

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

## 11. Institucions i transparència

L'any {a('ins_decretos_ley', porId)}, el {x('ins_decretos_ley', porId)} de les normes amb rang de llei es van aprovar per decret llei ({x10('ins_decretos_ley', porId)} el {a10('ins_decretos_ley', porId)}) i els Pressupostos de l'Estat van estar prorrogats {x('ins_prorroga', porId)} dies de l'any. Espanya va obtenir {x('ins_cpi', porId)} punts a l'Índex de Percepció de la Corrupció ({x10('ins_cpi', porId)} el {a10('ins_cpi', porId)}), {ue('ins_cpi', porId)}, i a les últimes eleccions generals va votar el {x('ins_participacion', porId)} del cens.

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

## 12. Què ha millorat i què ha empitjorat en deu anys

Dels {resumen[0]?.valorables} indicadors que es poden valorar i tenen una sèrie d'almenys deu anys, **{resumen[0]?.mejoran} han millorat**, **{resumen[0]?.empeoran} han empitjorat** i {resumen[0]?.estables} es mouen menys del que solen canviar d'un any a l'altre. Uns altres {resumen[0]?.neutros} indicadors no es valoren (que pugin o baixin no és en si millor ni pitjor) i en {resumen[0]?.sin_serie} la sèrie encara no arriba a deu anys. La classificació és automàtica: compara l'última dada amb la de fa deu anys i té en compte si pujar és bo o dolent en cada indicador. Cada llista va ordenada de més a menys canvi respecte a la variació habitual de l'indicador.

<div class="not-prose grid gap-4 md:grid-cols-3 my-4">
    <div class="rounded-xl border border-emerald-200 dark:border-emerald-900 bg-emerald-50/60 dark:bg-emerald-950/30 p-4">
        <p class="text-sm font-bold text-emerald-800 dark:text-emerald-300 mb-2">Han millorat ({resumen[0]?.mejoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Mejora') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-rose-200 dark:border-rose-900 bg-rose-50/60 dark:bg-rose-950/30 p-4">
        <p class="text-sm font-bold text-rose-800 dark:text-rose-300 mb-2">Han empitjorat ({resumen[0]?.empeoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Empeora') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-[var(--sf-border)] bg-[var(--sf-bg-subtle)] p-4">
        <p class="text-sm font-bold text-gray-700 dark:text-gray-300 mb-2">Sense canvi clar ({resumen[0]?.estables})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Estable') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
</div>

## 13. Espanya davant la Unió Europea

En {resumen[0]?.con_ue} dels indicadors hi ha una dada comparable dels 27 països de la UE (Eurostat i, en corrupció, Transparency International). Espanya és al terç millor de la UE en {resumen[0]?.ue_tercio_mejor} dels {resumen[0]?.ue_valorables} que es valoren i al terç pitjor en {resumen[0]?.ue_tercio_peor}. La posició 1 és la millor dada (la més baixa en atur, deute o emissions; la més alta en ocupació o esperança de vida); en els indicadors neutres, la posició 1 és només el valor més alt. La xifra d'Espanya en aquesta taula és la de la font europea i pot diferir una mica de la nacional de les targetes.

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Any</th>
            <th class="py-2 px-2 text-right">Espanya</th>
            <th class="py-2 px-2 text-right">UE-27</th>
            <th class="py-2 px-2 text-right">Alemanya</th>
            <th class="py-2 px-2 text-right">França</th>
            <th class="py-2 px-2 text-right">Itàlia</th>
            <th class="py-2 px-2 text-right">Portugal</th>
            <th class="py-2 pl-2 text-right">Posició a la UE</th>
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

## 14. Tot d'un cop d'ull

Els {resumen[0]?.indicadores} indicadors amb la seva última dada i el canvi respecte a fa un, cinc i deu anys (en punts si són percentatges; en % de variació si són euros o xifres per habitant).

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Sentit</th>
            <th class="py-2 px-2 text-right">Última dada</th>
            <th class="py-2 px-2">Any</th>
            <th class="py-2 px-2 text-right">1 any</th>
            <th class="py-2 px-2 text-right">5 anys</th>
            <th class="py-2 px-2 text-right">10 anys</th>
            <th class="py-2 px-2">Evolució</th>
            <th class="py-2 pl-2 text-right">UE</th>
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

**Mètode, fonts i notes**

- **Elaboració pròpia** a partir de taules que SpainFacts ja publica amb dades oficials: INE, Eurostat, Banc d'Espanya, IGAE, Seguretat Social, Ministeri d'Habitatge i Agenda Urbana, Ministeri de Sanitat, Ministeri de l'Interior, Red Eléctrica, AEMET, DGT, BOE, Consell d'Europa i Transparency International. Cada targeta enllaça a la pàgina de SpainFacts amb la sèrie completa i, des de la seva etiqueta de font, a la fitxa de la font oficial.
- **Selecció:** {resumen[0]?.indicadores} indicadors repartits entre {resumen[0]?.temas} temes, triats perquè són les mesures de referència de cada àrea i tenen sèrie oficial, sense mirar si milloren o empitjoren. Es pot ampliar: el catàleg és un fitxer que es manté a mà.
- **Ajustos:** les xifres van per habitant (població resident de l'INE), en percentatge o en taxa, i els euros, en euros constants de {resumen[0]?.anio_base} amb l'IPC (el PIB per habitant, amb el seu propi deflactor). Només s'usen anys complets: l'any en curs no hi entra.
- **Canvis:** «1 any» és la diferència amb l'any anterior; «5 anys» i «10 anys», amb l'última dada disponible en aquest termini (amb fins a dos anys de marge en sèries que no són anuals, com PISA o les eleccions).
- **Millora i empitjora:** cada indicador té un sentit (pujar és millor, baixar és millor o sense valoració), pres de l'objectiu declarat d'una política pública o del consens de l'organisme que publica la dada; el motiu de cadascun és a «Com llegir aquesta pàgina». Un canvi compta com a millora o empitjorament només si és més gran que la variació típica de l'indicador d'una dada a la següent (mediana d'aquestes variacions en tota la sèrie); si no, es classifica com a «sense canvi clar».
- **Comparació europea:** posició entre els països de la UE amb dada l'últim any en què n'hi ha almenys 20 (Eurostat; Transparency International en corrupció).
- El mètode complet, amb la fórmula de cada pas, les exclusions i les limitacions, és al [repositori de SpainFacts](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/cifras.md) (en castellà). Per al detall de cada tema, consulta [Indicadors](/ca/varios/indicadores) i [Espanya a Europa](/ca/varios/espana-en-europa).
