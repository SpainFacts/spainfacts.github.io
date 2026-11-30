---
title: "España en cifras: el estado del país en 50 datos"
description: "Informe anual de SpainFacts: 50 indicadores de población, economía, precios y salarios, vivienda, cuentas públicas, salud, educación, seguridad, energía, movilidad e instituciones, por habitante y en euros constantes, con su evolución a 1, 5 y 10 años y la posición de España en la UE."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';

    // Textos de la página en castellano (las traducciones cambian solo este bloque)
    const ruta = (p) => p;
    const EVOLUCION = {
        'Mejora': 'Mejora',
        'Empeora': 'Empeora',
        'Estable': 'Estable',
        'Sin valoración': 'Sin valoración',
        'Sin serie de diez años': 'Sin serie de diez años'
    };
    const PUNTOS = 'p.p.';
    const SENTIDO = { positivo: '↑ Subir es mejor', negativo: '↓ Bajar es mejor', neutro: '○ Sin valoración' };

    $: filas = Array.from(fichas ?? []);
    $: porId = Object.fromEntries(filas.map((d) => [d.indicador_id, d]));
    $: textoDe = Object.fromEntries(Array.from(textos ?? []).filter((t) => t.idioma === 'es').map((t) => [t.indicador_id, t]));

    const nombre = (d, tx) => tx[d?.indicador_id]?.nombre ?? d?.nombre ?? '';
    // La unidad con el año de los euros constantes
    const unidad = (d, tx) => (tx[d?.indicador_id]?.unidad ?? d?.unidad ?? '').replace('euros constantes', `euros de ${d?.anio_base}`);
    const sufijo = (d) => (d?.unidad?.startsWith('%') ? ' %' : d?.unidad?.startsWith('euros constantes') ? ' €' : '');
    const cifra = (v, d) => (v === null || v === undefined ? '-' : formatNumber(v, d?.decimales ?? 1) + sufijo(d));
    // Cambio a k años: diferencia (indicadores 'absoluta') o variación relativa en % ('relativa')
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
            ? `en 10 años (desde ${d.anio_10}) · en un año: ${cambioTexto(d, 1)}`
            : `en un año`;
    const motivo = (d, tx) => tx[d?.indicador_id]?.motivo_sentido ?? '';
    // Sentido y resultado en diez años, debajo del cambio de cada tarjeta
    const etiquetaTarjeta = (d) => `${SENTIDO[d?.sentido] ?? ''} · ${EVOLUCION[d?.evolucion_10] ?? d?.evolucion_10 ?? ''}`;
    const serieDe = (id, s) => Array.from(s ?? []).filter((x) => x.indicador_id === id).map((x) => ({ ...x, y: x.valor }));
    const puesto = (d) => (d?.puesto_ue ? `${d.puesto_ue} de ${d.n_paises_ue}` : '-');
    const unidadUE = (d) => d?.unidad_europa ?? '';

    // Ayudas para los párrafos: valor actual, de hace diez años, años y puesto en la UE
    const x = (id, p) => cifra(p[id]?.valor, p[id]);
    const x10 = (id, p) => cifra(p[id]?.valor_10, p[id]);
    const a = (id, p) => p[id]?.anio ?? '';
    const a10 = (id, p) => p[id]?.anio_10 ?? '';
    const var10 = (id, p) => `${formatNumber(Math.abs(p[id]?.var_10_pct ?? 0), 1)} % ${(p[id]?.dif_10 ?? 0) >= 0 ? 'más' : 'menos'}`;
    const ue = (id, p) =>
        p[id]?.puesto_ue
            ? `puesto ${p[id].puesto_ue} de ${p[id].n_paises_ue} en la UE (1 = el valor más ${p[id].sentido === 'negativo' ? 'bajo' : 'alto'})`
            : 'sin comparación europea';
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
    <a href="/analisis" class="text-blue-600 dark:text-blue-400 hover:underline no-underline">← Análisis en datos</a>
    <span>·</span>
    <span class="rounded-full bg-sky-100 dark:bg-sky-950/60 px-2.5 py-0.5 text-sky-800 dark:text-sky-300">Informe anual</span>
    <span>·</span>
    <a href="/varios/indicadores" class="hover:underline text-gray-600 dark:text-gray-400 no-underline">Ver todas las series de seguimiento →</a>
</div>

# 🇪🇸 España en cifras: el estado del país en 50 datos

Este informe resume cómo está España con **{resumen[0]?.indicadores} indicadores** de {resumen[0]?.temas} temas, sacados de las tablas oficiales que SpainFacts ya publica. Los últimos datos son de {resumen[0]?.anio_min} a {resumen[0]?.anio_max}, según cuándo publica cada fuente, y todos se comparan con el año anterior, con hace cinco años y con hace diez. Las cifras van **por habitante, en porcentaje o en tasa**, y los importes en **euros de {resumen[0]?.anio_base}, descontada la inflación**. Es una elaboración propia: el método está al final de la página.

## Cómo leer esta página

Cada indicador lleva una de estas tres etiquetas de **sentido**:

- **↑ Subir es mejor**: por ejemplo, la tasa de empleo, la esperanza de vida o la electricidad renovable.
- **↓ Bajar es mejor**: por ejemplo, el paro, la deuda pública o las emisiones.
- **○ Sin valoración**: que suba o baje no es en sí mejor ni peor, o depende de para quién (la inflación, el precio de la vivienda, el gasto público, la presión fiscal...).

**¿Quién decide el sentido?** No lo decide SpainFacts según sus preferencias: se toma del **objetivo declarado de las políticas públicas** (la Constitución, una ley, una estrategia nacional o europea con una meta concreta) o del **consenso del organismo que publica el dato** (Eurostat, la OCDE, la OMS...). Cuando no hay un objetivo claro, o el mismo cambio es bueno para unos y malo para otros, el indicador queda **sin valoración**. La tabla de abajo da el motivo de cada uno.

**¿Qué quiere decir «mejora», «empeora» o «estable»?** Se compara el último dato con el de hace diez años. Si el cambio es menor que lo que ese indicador **suele moverse de un año a otro** (la mediana de sus cambios anuales en toda la serie), se considera **estable** (sin cambio claro). Si es mayor, es **mejora** o **empeora** según su sentido. La etiqueta solo describe hacia dónde se ha movido el dato: **no dice por qué cambió ni de quién es el mérito o la culpa**, que puede ser de la coyuntura internacional, de la pandemia, de la Unión Europea, de las comunidades autónomas o de decisiones tomadas años antes.

<details class="my-4">
<summary class="cursor-pointer font-semibold">Todos los indicadores, agrupados por su sentido, con el motivo de cada uno</summary>
<div class="not-prose overflow-x-auto my-3">
<table class="w-full text-sm">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 pl-2">Por qué tiene este sentido</th>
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
        title="Han mejorado en diez años"
        value={resumen[0]?.mejoran}
        formattedValue="{resumen[0]?.mejoran} de {resumen[0]?.valorables}"
        period="indicadores con valoración y serie de diez años"
        direction="positive-up"
    />
    <KpiCard
        title="Han empeorado en diez años"
        value={resumen[0]?.empeoran}
        formattedValue="{resumen[0]?.empeoran} de {resumen[0]?.valorables}"
        period="indicadores con valoración y serie de diez años"
        direction="positive-down"
    />
    <KpiCard
        title="Sin cambio claro"
        value={resumen[0]?.estables}
        formattedValue="{resumen[0]?.estables} de {resumen[0]?.valorables}"
        period="cambio menor que la variación habitual de un año"
    />
    <KpiCard
        title="España en el tercio mejor de la UE"
        value={resumen[0]?.ue_tercio_mejor}
        formattedValue="{resumen[0]?.ue_tercio_mejor} de {resumen[0]?.ue_valorables}"
        period="indicadores con comparación europea · {resumen[0]?.ue_tercio_peor} en el tercio peor"
        direction="positive-up"
    />
</Grid>

Cada tarjeta da el último dato, su unidad y su año; la etiqueta de color es el cambio en diez años (verde si mejora, rojo si empeora, azul si el indicador no se valora) y al lado va el cambio en un año; debajo, el sentido del indicador y su resultado en diez años. Los cambios de los porcentajes van en puntos (p.p.) y los de las cifras en euros o por habitante, en % de variación. La mini-gráfica es la serie completa y el enlace lleva a la página con el detalle.

## 1. Población

En {a('pob_mayores_65', porId)}, el {x('pob_mayores_65', porId)} de los residentes en España tenía 65 años o más ({x10('pob_mayores_65', porId)} en {a10('pob_mayores_65', porId)}) y el {x('pob_nacidos_extranjero', porId)} había nacido en otro país ({x10('pob_nacidos_extranjero', porId)} en {a10('pob_nacidos_extranjero', porId)}). La fecundidad fue de {x('pob_fecundidad', porId)} hijos por mujer en {a('pob_fecundidad', porId)}, frente a {x10('pob_fecundidad', porId)} en {a10('pob_fecundidad', porId)}: {ue('pob_fecundidad', porId)}.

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

## 2. Economía y empleo

El PIB por habitante, descontada la inflación, fue de {x('eco_pib_hab', porId)} en {a('eco_pib_hab', porId)}, un {var10('eco_pib_hab', porId)} que en {a10('eco_pib_hab', porId)}; la productividad por hora trabajada está en el {x('eco_productividad_hora', porId)} de la media europea ({x10('eco_productividad_hora', porId)} en {a10('eco_productividad_hora', porId)}). La tasa de paro fue del {x('emp_tasa_paro', porId)} en {a('emp_tasa_paro', porId)} ({x10('emp_tasa_paro', porId)} en {a10('emp_tasa_paro', porId)}), {ue('emp_tasa_paro', porId)}, y la de los menores de 25 años, del {x('emp_paro_juvenil', porId)}.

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

## 3. Precios, salarios y renta

El salario bruto medio fue de {x('pre_salario_real', porId)} al año en {a('pre_salario_real', porId)}, en euros de {porId['pre_salario_real']?.anio_base}: un {var10('pre_salario_real', porId)} que en {a10('pre_salario_real', porId)} una vez descontada la inflación. La renta media por persona fue de {x('pre_renta_persona', porId)} ({var10('pre_renta_persona', porId)} que en {a10('pre_renta_persona', porId)}) y el {x('pre_arope', porId)} de la población estaba en riesgo de pobreza o exclusión social ({x10('pre_arope', porId)} en {a10('pre_arope', porId)}).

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

## 4. Vivienda

Comprar un piso de 90 m² costaba {x('viv_anios_salario', porId)} años de salario bruto medio en {a('viv_anios_salario', porId)}, frente a {x10('viv_anios_salario', porId)} en {a10('viv_anios_salario', porId)}, y el alquiler mediano se llevaba el {x('viv_alquiler_salario', porId)} del salario ({x10('viv_alquiler_salario', porId)} en {a10('viv_alquiler_salario', porId)}). Se terminaron {x('viv_terminadas', porId)} viviendas por cada 1.000 habitantes ({x10('viv_terminadas', porId)} en {a10('viv_terminadas', porId)}).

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

## 5. Cuentas públicas

La deuda pública fue del {x('cp_deuda_pib', porId)} del PIB en {a('cp_deuda_pib', porId)} ({x10('cp_deuda_pib', porId)} en {a10('cp_deuda_pib', porId)}), {ue('cp_deuda_pib', porId)}; por habitante, {x('cp_deuda_hab', porId)}, un {var10('cp_deuda_hab', porId)} que en {a10('cp_deuda_hab', porId)} en euros constantes. Las administraciones cerraron el año con un saldo del {x('cp_saldo_pib', porId)} del PIB y gastaron {x('cp_gasto_hab', porId)} por habitante.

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

## 6. Salud

La esperanza de vida al nacer fue de {x('sal_esperanza_vida', porId)} años en {a('sal_esperanza_vida', porId)} ({x10('sal_esperanza_vida', porId)} en {a10('sal_esperanza_vida', porId)}), {ue('sal_esperanza_vida', porId)}. El gasto sanitario público fue de {x('sal_gasto_publico_hab', porId)} por habitante, un {var10('sal_gasto_publico_hab', porId)} que en {a10('sal_gasto_publico_hab', porId)}, y la espera media para operarse, de {x('sal_espera_quirurgica', porId)} días a final de {a('sal_espera_quirurgica', porId)} ({x10('sal_espera_quirurgica', porId)} en {a10('sal_espera_quirurgica', porId)}).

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

## 7. Educación

El {x('edu_abandono', porId)} de los jóvenes de 18 a 24 años había dejado de estudiar sin pasar de la ESO en {a('edu_abandono', porId)} ({x10('edu_abandono', porId)} en {a10('edu_abandono', porId)}), {ue('edu_abandono', porId)}. El {x('edu_superiores_25_34', porId)} de los de 25 a 34 años tiene estudios superiores ({x10('edu_superiores_25_34', porId)} en {a10('edu_superiores_25_34', porId)}), y en PISA {a('edu_pisa_matematicas', porId)} el {x('edu_pisa_matematicas', porId)} de los alumnos de 15 años no llegó al nivel básico de matemáticas ({x10('edu_pisa_matematicas', porId)} en {a10('edu_pisa_matematicas', porId)}).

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

## 8. Seguridad

Las fuerzas de seguridad conocieron {x('seg_infracciones', porId)} infracciones penales por cada 1.000 habitantes en {a('seg_infracciones', porId)} ({x10('seg_infracciones', porId)} en {a10('seg_infracciones', porId)}); los ciberdelitos, que se cuentan aparte desde {porId['seg_ciberdelitos']?.anio_inicio}, fueron {x('seg_ciberdelitos', porId)} por cada 1.000. Hubo {x('seg_homicidios', porId)} homicidios y asesinatos consumados por cada 100.000 habitantes ({x10('seg_homicidios', porId)} en {a10('seg_homicidios', porId)}), {ue('seg_homicidios', porId)}.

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

## 9. Energía y clima

Cada habitante emitió {x('ene_gei_hab', porId)} toneladas de gases de efecto invernadero en {a('ene_gei_hab', porId)} ({x10('ene_gei_hab', porId)} en {a10('ene_gei_hab', porId)}), {ue('ene_gei_hab', porId)}. Las renovables dieron el {x('ene_renovable_electricidad', porId)} de la electricidad ({x10('ene_renovable_electricidad', porId)} en {a10('ene_renovable_electricidad', porId)}) y el {x('ene_renovable_final', porId)} de toda la energía consumida. La temperatura media del año quedó {x('ene_anomalia_temperatura', porId)} grados por encima de la normal de 1991-2020.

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

## 10. Movilidad

El {x('mov_enchufables', porId)} de los coches nuevos matriculados en {a('mov_enchufables', porId)} fueron eléctricos o híbridos enchufables ({x10('mov_enchufables', porId)} en {a10('mov_enchufables', porId)}). Cada habitante hizo {x('mov_transporte_publico', porId)} viajes en transporte público ({x10('mov_transporte_publico', porId)} en {a10('mov_transporte_publico', porId)}), y en las carreteras murieron {x('mov_muertes_trafico', porId)} personas por cada 100.000 habitantes, {ue('mov_muertes_trafico', porId)}.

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

## 11. Instituciones y transparencia

En {a('ins_decretos_ley', porId)}, el {x('ins_decretos_ley', porId)} de las normas con rango de ley se aprobaron por decreto-ley ({x10('ins_decretos_ley', porId)} en {a10('ins_decretos_ley', porId)}) y los Presupuestos del Estado estuvieron prorrogados {x('ins_prorroga', porId)} días del año. España obtuvo {x('ins_cpi', porId)} puntos en el Índice de Percepción de la Corrupción ({x10('ins_cpi', porId)} en {a10('ins_cpi', porId)}), {ue('ins_cpi', porId)}, y en las últimas elecciones generales votó el {x('ins_participacion', porId)} del censo.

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

## 12. Qué ha mejorado y qué ha empeorado en diez años

De los {resumen[0]?.valorables} indicadores que se pueden valorar y tienen una serie de al menos diez años, **{resumen[0]?.mejoran} han mejorado**, **{resumen[0]?.empeoran} han empeorado** y {resumen[0]?.estables} se mueven menos de lo que suelen cambiar de un año a otro. Otros {resumen[0]?.neutros} indicadores no se valoran (que suban o bajen no es en sí mejor ni peor) y en {resumen[0]?.sin_serie} la serie todavía no llega a diez años. La clasificación es automática: compara el último dato con el de hace diez años y tiene en cuenta si subir es bueno o malo en cada indicador. Cada lista va ordenada de mayor a menor cambio respecto a la variación habitual del indicador.

<div class="not-prose grid gap-4 md:grid-cols-3 my-4">
    <div class="rounded-xl border border-emerald-200 dark:border-emerald-900 bg-emerald-50/60 dark:bg-emerald-950/30 p-4">
        <p class="text-sm font-bold text-emerald-800 dark:text-emerald-300 mb-2">Han mejorado ({resumen[0]?.mejoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Mejora') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-rose-200 dark:border-rose-900 bg-rose-50/60 dark:bg-rose-950/30 p-4">
        <p class="text-sm font-bold text-rose-800 dark:text-rose-300 mb-2">Han empeorado ({resumen[0]?.empeoran})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Empeora') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
    <div class="rounded-xl border border-[var(--sf-border)] bg-[var(--sf-bg-subtle)] p-4">
        <p class="text-sm font-bold text-gray-700 dark:text-gray-300 mb-2">Sin cambio claro ({resumen[0]?.estables})</p>
        <ul class="space-y-1.5 text-sm">
            {#each Array.from(evolucion ?? []).filter((d) => d.evolucion_10 === 'Estable') as d}
                <li><a href={ruta(d.pagina)} class="text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a> <span class="text-gray-500 dark:text-gray-400 tabular-nums">{cifra(d.valor_10, d)} ({d.anio_10}) → {cifra(d.valor, d)} ({d.anio})</span></li>
            {/each}
        </ul>
    </div>
</div>

## 13. España frente a la Unión Europea

En {resumen[0]?.con_ue} de los indicadores hay un dato comparable de los 27 países de la UE (Eurostat y, en corrupción, Transparency International). España está en el tercio mejor de la UE en {resumen[0]?.ue_tercio_mejor} de los {resumen[0]?.ue_valorables} que se valoran y en el tercio peor en {resumen[0]?.ue_tercio_peor}. El puesto 1 es el mejor dato (el más bajo en paro, deuda o emisiones; el más alto en empleo o esperanza de vida); en los indicadores neutros, el puesto 1 es solo el valor más alto. La cifra de España en esta tabla es la de la fuente europea y puede diferir algo de la nacional de las tarjetas.

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Año</th>
            <th class="py-2 px-2 text-right">España</th>
            <th class="py-2 px-2 text-right">UE-27</th>
            <th class="py-2 px-2 text-right">Alemania</th>
            <th class="py-2 px-2 text-right">Francia</th>
            <th class="py-2 px-2 text-right">Italia</th>
            <th class="py-2 px-2 text-right">Portugal</th>
            <th class="py-2 pl-2 text-right">Puesto en la UE</th>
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

## 14. Todo de un vistazo

Los {resumen[0]?.indicadores} indicadores con su último dato y el cambio frente a hace uno, cinco y diez años (en puntos si son porcentajes; en % de variación si son euros o cifras por habitante).

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Sentido</th>
            <th class="py-2 px-2 text-right">Último dato</th>
            <th class="py-2 px-2">Año</th>
            <th class="py-2 px-2 text-right">1 año</th>
            <th class="py-2 px-2 text-right">5 años</th>
            <th class="py-2 px-2 text-right">10 años</th>
            <th class="py-2 px-2">Evolución</th>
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

**Método, fuentes y notas**

- **Elaboración propia** a partir de tablas que SpainFacts ya publica con datos oficiales: INE, Eurostat, Banco de España, IGAE, Seguridad Social, Ministerio de Vivienda y Agenda Urbana, Ministerio de Sanidad, Ministerio del Interior, Red Eléctrica, AEMET, DGT, BOE, Consejo de Europa y Transparency International. Cada tarjeta enlaza a la página de SpainFacts con la serie completa, y desde su etiqueta de fuente, a la ficha de la fuente oficial.
- **Selección:** {resumen[0]?.indicadores} indicadores repartidos entre {resumen[0]?.temas} temas, elegidos por ser las medidas de referencia de cada área y tener serie oficial, sin mirar si mejoran o empeoran. Se puede ampliar: el catálogo es un fichero que se mantiene a mano.
- **Ajustes:** las cifras van por habitante (población residente del INE), en porcentaje o en tasa, y los euros, en euros constantes de {resumen[0]?.anio_base} con el IPC (el PIB por habitante, con su propio deflactor). Solo se usan años completos: el año en curso no entra.
- **Cambios:** «1 año» es la diferencia con el año anterior; «5 años» y «10 años», con el último dato disponible en ese plazo (con hasta dos años de margen en series que no son anuales, como PISA o las elecciones).
- **Mejora y empeora:** cada indicador tiene un sentido (subir es mejor, bajar es mejor o sin valoración), tomado del objetivo declarado de una política pública o del consenso del organismo que publica el dato; el motivo de cada uno está en «Cómo leer esta página». Un cambio cuenta como mejora o empeoramiento solo si es mayor que la variación típica del indicador de un dato al siguiente (mediana de esas variaciones en toda la serie); si no, se clasifica como «sin cambio claro».
- **Comparación europea:** puesto entre los países de la UE con dato en el último año en que hay al menos 20 (Eurostat; Transparency International en corrupción).
- El método completo, con la fórmula de cada paso, las exclusiones y las limitaciones, está en el [repositorio de SpainFacts](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/cifras.md). Para el detalle de cada tema, consulta [Indicadores](/varios/indicadores) y [España en Europa](/varios/espana-en-europa).
