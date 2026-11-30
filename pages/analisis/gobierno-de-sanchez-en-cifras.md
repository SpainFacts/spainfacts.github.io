---
title: "El Gobierno de Sánchez en cifras (2018-2026)"
description: "Balance en datos del periodo de Pedro Sánchez, de la toma de posesión del 2 de junio de 2018 a las elecciones del 29 de noviembre de 2026: 74 indicadores oficiales por habitante y en euros constantes, su punto de partida y su último dato, el cambio de la UE en el mismo periodo, la tendencia previa y la pandemia."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../../src/lib/components/KpiCard.svelte';
    import DownloadCsvButton from '../../../../../../src/lib/components/DownloadCsvButton.svelte';
    import { formatNumber } from '../../../../../../src/lib/utils.js';

    // Textos de la página en castellano (las traducciones cambian solo este bloque y la prosa)
    const IDIOMA = 'es';
    const ruta = (p) => p;
    const PUNTOS = 'p.p.';
    const MESES = ['enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'];
    const MESES_CORTOS = ['ene.', 'feb.', 'mar.', 'abr.', 'may.', 'jun.', 'jul.', 'ago.', 'sept.', 'oct.', 'nov.', 'dic.'];
    const SENTIDO = { positivo: '↑ Subir es mejor', negativo: '↓ Bajar es mejor', neutro: '○ Sin valoración' };
    const SENTIDO_TITULO = { positivo: 'Subir es mejor', negativo: 'Bajar es mejor', neutro: 'Sin valoración' };
    const EVOLUCION = {
        'Mejora': 'Mejora',
        'Empeora': 'Empeora',
        'Estable': 'Estable',
        'Sin valoración': 'Sin valoración',
        'Sin dato': 'Sin dato anterior a 2018'
    };
    const PREVIA = {
        'Mejoraba': 'Mejoraba',
        'Empeoraba': 'Empeoraba',
        'Estable': 'Estable',
        'Sin valoración': 'Sin valoración',
        'Sin serie previa': 'Sin serie previa'
    };
    const UE = {
        'Mejor que la UE': 'Mejor que la UE',
        'Peor que la UE': 'Peor que la UE',
        'Similar a la UE': 'Similar a la UE',
        'Sin valoración': 'Sin valoración'
    };
    const T = {
        desde: 'desde',
        datoHasta: 'dato hasta',
        ue: 'UE',
        sinUe: 'sin comparación europea',
        marca: 'jun. 2018',
        de: 'de'
    };

    $: filas = Array.from(fichas ?? []);
    $: porId = Object.fromEntries(filas.map((d) => [d.indicador_id, d]));
    $: textoDe = Object.fromEntries(Array.from(textos ?? []).filter((t) => t.idioma === IDIOMA).map((t) => [t.indicador_id, t]));
    $: total = Array.from(balance ?? []).find((b) => b.orden_tema === 0) ?? {};
    $: porTema = Object.fromEntries(Array.from(balance ?? []).map((b) => [b.orden_tema, b]));

    // Fechas y periodos
    const fecha = (d, m, a) => (a ? `${d} de ${MESES[m - 1]} de ${a}` : '');
    // Etiquetas de periodo de sanchez_indicadores: 'AAAA', 'AAAA-MM', 'AAAA-TN', 'AAAA-SN',
    // 'AAAA-M01-MMM' (de enero a MMM) y '12M-AAAA-MM' (doce meses hasta AAAA-MM)
    const SEMESTRES = ['1.er sem.', '2.º sem.'];
    const periodo = (p) => {
        const s = String(p ?? '');
        let r = s.match(/^(\d{4})-T(\d)$/);
        if (r) return `${r[2]}T ${r[1]}`;
        r = s.match(/^(\d{4})-S(\d)$/);
        if (r) return `${SEMESTRES[Number(r[2]) - 1]} ${r[1]}`;
        r = s.match(/^(\d{4})-M(\d{2})-M(\d{2})$/);
        if (r) return `${r[1]} (${MESES_CORTOS[Number(r[2]) - 1]}-${MESES_CORTOS[Number(r[3]) - 1]})`;
        r = s.match(/^12M-(\d{4})-(\d{2})$/);
        if (r) return `12 meses hasta ${MESES_CORTOS[Number(r[2]) - 1]} ${r[1]}`;
        r = s.match(/^(\d{4})-(\d{2})$/);
        if (r) return `${MESES_CORTOS[Number(r[2]) - 1]} ${r[1]}`;
        return s;
    };

    // Nombres, unidades y cifras
    const nombre = (d, tx) => tx[d?.indicador_id]?.nombre ?? d?.nombre ?? '';
    const unidad = (d, tx) => (tx[d?.indicador_id]?.unidad ?? d?.unidad ?? '').replace('euros constantes', `euros de ${d?.anio_base}`);
    const motivo = (d, tx) => tx[d?.indicador_id]?.motivo_sentido ?? '';
    const sufijo = (d) => (d?.unidad?.startsWith('%') ? ' %' : d?.unidad?.startsWith('euros constantes') ? ' €' : '');
    const cifra = (v, d) => (v === null || v === undefined ? '-' : formatNumber(v, d?.decimales ?? 1) + sufijo(d));
    const signo = (v) => (v > 0 ? '+' : '');
    // Cambio en el periodo: diferencia (indicadores 'absoluta') o variación en % ('relativa')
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
    // Cambio en la fuente europea (en % si el indicador es 'relativa'; si no, en su unidad)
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

    // Tarjetas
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

    // Párrafo de cada bloque, generado con los datos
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
            t += `De los ${r.valorables} que se valoran, ${plural(r.mejoran, 'mejora', 'mejoran')}, ${plural(r.empeoran, 'empeora', 'empeoran')} y ${plural(r.estables, 'se mantiene estable', 'se mantienen estables')}`;
            t += r.neutros > 0 ? `; ${plural(r.neutros, 'no se valora', 'no se valoran')}.` : '.';
        } else {
            t += 'Ninguno se valora: que suban o bajen no es en sí mejor ni peor.';
        }
        if (top) {
            t += ` El que más se ha movido respecto a su variación habitual es «${nombre(top, tx)}»: ${cifra(top.valor_partida, top)} en ${periodo(top.periodo_partida)} y ${cifra(top.valor_ultimo, top)} en ${periodo(top.periodo_ultimo)} (${(EVOLUCION[top.evolucion] ?? '').toLowerCase()}).`;
        }
        if (r.ue_valorables > 0) {
            t += ` Frente al cambio de la UE en los mismos años: ${r.ue_mejor} mejor, ${r.ue_peor} peor y ${r.ue_similar} parecido.`;
        }
        if (r.dato_corto > 0) {
            t += ` En ${plural(r.dato_corto, 'indicador', 'indicadores')} el último dato publicado es anterior a ${total.anio_fin_max}.`;
        }
        return t;
    };

    // Filtros y ordenación de la tabla maestra
    let filtroResultado = 'todos';
    let busquedaTabla = '';
    let ordenCol = 'orden';
    let ordenDir = 1;
    const alternarOrden = (col) => {
        if (ordenCol === col) {
            ordenDir = -ordenDir;
        } else {
            ordenCol = col;
            ordenDir = col === 'cambio' ? -1 : 1;
        }
    };
    const indicadorOrden = (col) => (ordenCol === col ? (ordenDir === 1 ? ' ↑' : ' ↓') : '');
    const normalizar = (s) => String(s ?? '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
    $: filasFiltradas = filas
        .filter((d) => {
            if (filtroResultado !== 'todos' && d.evolucion !== filtroResultado) return false;
            if (!busquedaTabla.trim()) return true;
            const q = normalizar(busquedaTabla);
            return normalizar(nombre(d, textoDe)).includes(q) || normalizar(textoDe[d.indicador_id]?.tema ?? d.tema).includes(q);
        })
        .sort((a, b) => {
            if (ordenCol === 'orden') return (a.orden - b.orden) * ordenDir;
            if (ordenCol === 'nombre') return nombre(a, textoDe).localeCompare(nombre(b, textoDe), IDIOMA) * ordenDir;
            if (ordenCol === 'resultado') return String(a.evolucion ?? '').localeCompare(String(b.evolucion ?? ''), IDIOMA) * ordenDir;
            if (ordenCol === 'cambio') {
                const va = Math.abs(cambioValor(a) ?? -Infinity);
                const vb = Math.abs(cambioValor(b) ?? -Infinity);
                return (va - vb) * ordenDir;
            }
            if (ordenCol === 'ue') return String(a.comparacion_ue ?? 'zzz').localeCompare(String(b.comparacion_ue ?? 'zzz'), IDIOMA) * ordenDir;
            return 0;
        });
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
    <a href="/analisis" class="text-blue-600 dark:text-blue-400 hover:underline no-underline">← Análisis en datos</a>
    <span>·</span>
    <span class="rounded-full bg-sky-100 dark:bg-sky-950/60 px-2.5 py-0.5 text-sky-800 dark:text-sky-300">Balance de un mandato</span>
    <span>·</span>
    <span>Datos cerrados hasta {fecha(total.dia_fin, total.mes_fin, total.anio_fin)}</span>
    <span>·</span>
    <a href="/analisis/espana-en-cifras" class="hover:underline text-gray-600 dark:text-gray-400 no-underline">España en cifras: los últimos diez años →</a>
</div>

# 🏛️ El Gobierno de Sánchez en cifras (2018-2026)

Esta página mide cómo han cambiado **{total.indicadores} indicadores oficiales** de España entre la toma de posesión de {total.presidente}, el {fecha(total.dia_inicio, total.mes_inicio, total.anio_inicio)}, y las elecciones generales del {fecha(total.dia_fin, total.mes_fin, total.anio_fin)}. Son los mismos indicadores de [España en cifras](/analisis/espana-en-cifras) y otros {total.indicadores - 50} añadidos, de {total.fuentes} fuentes: empleo, precios y salarios, vivienda, cuentas públicas, salud, educación, seguridad y justicia, energía y medio ambiente, movilidad, instituciones, protección social e igualdad. Todas las cifras van **por habitante, en porcentaje o en tasa**, y los importes en **euros de {total.anio_base}, descontada la inflación**.

Para cada indicador se da el **punto de partida** (el último dato cerrado antes de junio de 2018: el año {total.anio_partida}, o mayo o el primer trimestre de 2018 en las series mensuales y trimestrales), el **último dato publicado**, también de 2026 si ya lo hay, y el cambio entre los dos, con tres comparaciones para ponerlo en contexto: lo que cambió la **Unión Europea** en los mismos años, la **tendencia previa** (cuánto se movía el mismo indicador en un periodo igual de largo antes de 2018) y los años de la **pandemia**.

Antes de leer las cifras, tres avisos:

- **Que un dato cambie durante un Gobierno no quiere decir que lo haya cambiado el Gobierno.** Muchos indicadores dependen de la coyuntura internacional (precios de la energía, tipos de interés del Banco Central Europeo), de la Unión Europea (fondos, normas, objetivos climáticos), de decisiones de Gobiernos anteriores y de las comunidades autónomas.
- **La pandemia de 2020 cae en mitad del periodo.** Hundió la actividad, el empleo y la movilidad en 2020 y disparó el gasto y la deuda públicos; buena parte de lo que se ve en 2020 y 2021 se debe a ella.
- **Sanidad, educación y vivienda son competencias de las comunidades autónomas.** El Gobierno central fija las bases y parte de la financiación, pero las listas de espera, los médicos de atención primaria, los profesores o la vivienda pública dependen sobre todo de los gobiernos autonómicos.

Este mismo método sirve para cualquier otro presidente: las fechas están en un solo sitio y basta con cambiarlas. Es una elaboración propia de SpainFacts con datos oficiales; el método completo está al final.

## Cómo leer esta página

Cada indicador lleva una de estas tres etiquetas de **sentido**:

- **↑ Subir es mejor**: por ejemplo, la tasa de empleo, la esperanza de vida o el reciclaje.
- **↓ Bajar es mejor**: por ejemplo, el paro, la deuda pública o las emisiones.
- **○ Sin valoración**: que suba o baje no es en sí mejor ni peor, o depende de para quién (la inflación, el precio de la vivienda, el gasto público, el gasto en defensa, el salario mínimo...).

**¿Quién decide el sentido?** No lo decide SpainFacts según sus preferencias: se toma del **objetivo declarado de las políticas públicas** (la Constitución, una ley, una estrategia nacional o europea con una meta concreta) o del **consenso del organismo que publica el dato** (Eurostat, la OCDE, la OMS...). Cuando no hay un objetivo claro, o el mismo cambio es bueno para unos y malo para otros, el indicador queda **sin valoración**. La tabla de abajo da el motivo de cada uno.

**¿Qué quiere decir «mejora», «empeora» o «estable»?** Se compara el último dato con el de partida. Si el cambio es menor que lo que ese indicador **suele moverse de un año a otro** (la mediana de sus cambios anuales en toda la serie), se considera **estable**. Si es mayor, es **mejora** o **empeora** según su sentido. La etiqueta solo describe hacia dónde se ha movido el dato: **no dice por qué cambió ni de quién es el mérito o la culpa**.

**¿De cuándo es el último dato?** Del periodo más reciente publicado, también de 2026: el último mes o trimestre en las tasas, los precios y los saldos («oct. 2026», «2T 2026»); los doce últimos meses en lo que se suma a lo largo del año, como los delitos o los viajes («12 meses hasta jun. 2026»); y de enero al último mes, comparado con los mismos meses de {total.anio_partida}, en las cuotas que cambian mucho de un mes a otro, como la de coches eléctricos («2026 (ene.-sept.)»). Lo que solo se publica una vez al año se queda en el último año publicado, y la tarjeta lo avisa con «dato hasta».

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

En las tarjetas, la etiqueta de color es el cambio en el periodo (verde si mejora, rojo si empeora, azul si no se valora); debajo van el sentido, el resultado y el cambio de la UE en los mismos años. La línea discontinua de la mini-gráfica marca 2018. Los cambios de los porcentajes van en puntos (p.p.) y los de las cifras en euros o por habitante, en % de variación.

## Resumen: qué ha mejorado y qué ha empeorado

<Grid cols=4>
    <KpiCard
        title="Mejoran"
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
        period="cambio menor que la variación habitual de un año"
    />
    <KpiCard
        title="Mejor que la UE en el mismo periodo"
        value={total.ue_mejor}
        formattedValue="{total.ue_mejor} de {total.ue_valorables}"
        period="indicadores con dato europeo · {total.ue_peor} peor · {total.ue_similar} parecido"
        direction="positive-up"
    />
</Grid>

De los {total.indicadores} indicadores, **{total.valorables} se valoran** y tienen dato al principio y al final del periodo: **{total.mejoran} mejoran, {total.empeoran} empeoran y {total.estables} se mantienen estables**. Cada indicador cuenta igual: es un recuento, no una nota ponderada. Otros {total.neutros} no se valoran y en {total.sin_dato} no hay dato anterior a 2018. En {total.dato_corto} indicadores el último dato publicado es anterior a {total.anio_fin_max}, así que no cubre todo el periodo: la tarjeta lo indica con «dato hasta».

**Frente a la Unión Europea.** En {total.ue_valorables} de los indicadores que se valoran hay un dato europeo comparable para los mismos años. España mejoró más (o empeoró menos) que la media de la UE en **{total.ue_mejor}**, menos en **{total.ue_peor}** y de forma parecida en {total.ue_similar}.

**¿Venía de antes?** En el periodo de la misma duración anterior a 2018, {total.previa_mejoraba} de estos indicadores ya mejoraban, {total.previa_empeoraba} empeoraban y {total.previa_estable} estaban estables. De los {total.mejoran} que mejoran, **{total.mejoran_y_mejoraban} ya venían mejorando**; de los {total.empeoran} que empeoran, **{total.empeoran_y_empeoraban} ya venían empeorando**. Cambian de tendencia {total.mejoran_y_empeoraban} que empeoraban y ahora mejoran y {total.empeoran_y_mejoraban} que mejoraban y ahora empeoran. Es solo un dato para ver la inercia de cada serie: no atribuye nada a nadie.

**La pandemia.** De los {pandemia[0]?.con_dato} indicadores valorables con dato de 2019 y 2020, {pandemia[0]?.peor_2020} empeoraron en 2020 más de lo que suelen moverse en un año y {pandemia[0]?.mejor_2020} mejoraron; en {pandemia[0]?.recuperado_2021} de los que empeoraron, el dato de 2021 ya estaba a menos de una variación habitual del de 2019. El valor de 2019, 2020 y 2021 de cada indicador está en la tabla final.

<div class="not-prose grid gap-4 md:grid-cols-3 my-4">
    <div class="rounded-xl border border-emerald-200 dark:border-emerald-900 bg-emerald-50/60 dark:bg-emerald-950/30 p-4">
        <p class="text-sm font-bold text-emerald-800 dark:text-emerald-300 mb-2">Mejoran ({total.mejoran})</p>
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

Cada lista va ordenada de mayor a menor cambio respecto a la variación habitual del indicador.

## 1. Población

{parrafoTema(1, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 1) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 2. Economía y empleo

{parrafoTema(2, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 2) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

La tasa de paro, el paro juvenil y la temporalidad son trimestrales (EPA) y la afiliación es mensual: el punto de partida es el primer trimestre o mayo de 2018 y el último dato es el último trimestre o mes publicado. Como estas series no están desestacionalizadas, la descarga en CSV de la tabla final da también el cambio frente al mismo trimestre o mes del último año. El PIB por habitante es el de los cuatro últimos trimestres publicados (frente a los cuatro que acaban en el primer trimestre de 2018).

## 3. Precios, salarios y renta

{parrafoTema(3, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 3) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 4. Vivienda

{parrafoTema(4, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 4) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

Las competencias de vivienda y suelo están en gran parte en manos de comunidades autónomas y ayuntamientos; las diferencias por territorio se pueden consultar en [Vivienda](/vivienda) y [Territorios](/territorios).

## 5. Cuentas públicas

{parrafoTema(5, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 5) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 6. Salud

{parrafoTema(6, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 6) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

La gestión sanitaria, las listas de espera y los recursos de atención primaria dependen de cada comunidad autónoma; el desglose autonómico está en [Salud](/sociedad/salud) y [Atención primaria](/sociedad/atencion-primaria).

## 7. Educación

{parrafoTema(7, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 7) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

PISA se hace cada tres años: el punto de partida es la edición de 2015 y el último dato, la de 2022. La gestión educativa y del profesorado es competencia autonómica; las diferencias por comunidad están en [Educación](/sociedad/educacion).

## 8. Seguridad y justicia

{parrafoTema(8, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 8) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

Los ciberdelitos se cuentan aparte desde 2019, así que no tienen punto de partida en este balance.

## 9. Energía, clima y medio ambiente

{parrafoTema(9, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 9) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 10. Movilidad y conectividad

{parrafoTema(10, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 10) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## 11. Instituciones y transparencia

{parrafoTema(11, porTema, filas, textoDe)}

<Grid cols=4>
{#each filas.filter((d) => d.orden_tema === 11) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

La participación compara las elecciones generales de 2016 con las de 2023: las del {fecha(total.dia_fin, total.mes_fin, total.anio_fin)} aún no tienen resultados oficiales publicados en la fuente (los ficheros de resultados del Ministerio del Interior, que suelen tardar varias semanas), así que todavía no entran en la serie. Los decretos-ley y la prórroga de los Presupuestos se analizan Gobierno a Gobierno en [Decretos-ley](/transparencia/decretos-ley) y [Presupuestos](/transparencia/presupuestos).

## 12. Protección social e igualdad

{parrafoTema(12, porTema, filas, textoDe)}

<Grid cols=3>
{#each filas.filter((d) => d.orden_tema === 12) as d}
    <KpiCard title={nombre(d, textoDe)} value={d.valor_ultimo} formattedValue={cifra(d.valor_ultimo, d)} period={periodoTarjeta(d, textoDe)} change={cambioValor(d)} changeUnit={cambioUnidad(d)} changePeriod={cambioTarjeta(d)} direction={direccion(d)} etiqueta={etiquetaTarjeta(d)} source={d.fuente} href={d.pagina} sparklineData={serieDe(d.indicador_id, serie)} marca={2018} marcaTexto={T.marca} />
{/each}
</Grid>

## España y la Unión Europea en el mismo periodo

Para {total.con_ue} indicadores hay una serie europea comparable (Eurostat y, en corrupción percibida, Transparency International). La tabla compara el cambio de España con el de la media de la UE-27 entre los mismos años, con la cifra de la fuente europea, para comparar igual con igual. **Por eso algunos cambios de España aquí difieren de los de las tarjetas:** en unos casos la serie europea cierra un año antes que la nacional (por ejemplo, PIB por habitante o gasto en defensa, hasta 2024 frente a 2025) y en otros usa valores nominales sin deflactar (como el precio de la electricidad de Eurostat frente a la tarifa en euros constantes de la tarjeta). «Similar» quiere decir que la diferencia entre los dos cambios es menor que lo que suele moverse el dato de España de un año a otro. El puesto 1 es el mejor dato de la UE según el sentido del indicador; en los que no se valoran, el valor más alto.

<div class="not-prose overflow-x-auto my-4">
<table class="w-full text-sm tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-xs uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-3">Indicador</th>
            <th class="py-2 px-2">Años</th>
            <th class="py-2 px-2 text-right">Cambio de España</th>
            <th class="py-2 px-2 text-right">Cambio de la UE</th>
            <th class="py-2 px-2">Resultado</th>
            <th class="py-2 pl-2 text-right">Puesto en la UE</th>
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

## Todos los indicadores

La tabla reúne todas las columnas del balance: sentido, punto de partida, último dato, cambio y resultado; el cambio en un periodo igual de largo antes de 2018; el cambio de la UE en los mismos años y los valores de 2019, 2020 y 2021. Se puede descargar entera en CSV.

<DownloadCsvButton data={fichas} filename="gobierno_sanchez_en_cifras" />

<div class="not-prose my-3 flex flex-wrap items-center justify-between gap-2">
    <div class="flex flex-wrap gap-1.5" role="group" aria-label="Filtrar por resultado">
        {#each [
            { id: 'todos', etiqueta: `Todos (${filas.length})` },
            { id: 'Mejora', etiqueta: `Mejoran (${total.mejoran ?? 0})` },
            { id: 'Empeora', etiqueta: `Empeoran (${total.empeoran ?? 0})` },
            { id: 'Estable', etiqueta: `Estables (${total.estables ?? 0})` },
            { id: 'Sin valoración', etiqueta: `Sin valoración (${total.neutros ?? 0})` }
        ] as opcion}
            <button
                type="button"
                on:click={() => (filtroResultado = opcion.id)}
                class="rounded-full border px-2.5 py-1 text-xs font-medium transition-colors {filtroResultado === opcion.id
                    ? 'border-[var(--sf-accent)] bg-[var(--sf-accent)] text-white'
                    : 'border-[var(--sf-border)] bg-[var(--sf-bg-subtle)] text-gray-700 hover:border-[var(--sf-accent)] dark:text-gray-300'}"
            >{opcion.etiqueta}</button>
        {/each}
    </div>
    <input
        type="search"
        bind:value={busquedaTabla}
        placeholder="Buscar indicador o tema…"
        aria-label="Buscar indicador o tema"
        class="w-full rounded-lg border border-[var(--sf-border)] bg-[var(--sf-bg-card)] px-3 py-1.5 text-xs text-gray-900 placeholder:text-gray-400 focus:border-[var(--sf-accent)] focus:outline-none dark:text-gray-100 sm:w-56"
    />
</div>

<div class="not-prose overflow-x-auto my-3">
<table class="w-full text-xs tabular-nums">
    <thead>
        <tr class="border-b border-[var(--sf-border)] text-left text-[11px] uppercase tracking-wider text-gray-500 dark:text-gray-400">
            <th class="py-2 pr-2"><button type="button" on:click={() => alternarOrden('nombre')} class="font-semibold uppercase hover:text-[var(--sf-accent)]">Indicador{indicadorOrden('nombre')}</button></th>
            <th class="py-2 px-1.5">Sentido</th>
            <th class="py-2 px-1.5 text-right">Partida</th>
            <th class="py-2 px-1.5 text-right">Último</th>
            <th class="py-2 px-1.5 text-right"><button type="button" on:click={() => alternarOrden('cambio')} class="font-semibold uppercase hover:text-[var(--sf-accent)]">Cambio{indicadorOrden('cambio')}</button></th>
            <th class="py-2 px-1.5"><button type="button" on:click={() => alternarOrden('resultado')} class="font-semibold uppercase hover:text-[var(--sf-accent)]">Resultado{indicadorOrden('resultado')}</button></th>
            <th class="py-2 px-1.5 text-right">Antes de 2018</th>
            <th class="py-2 px-1.5 text-right"><button type="button" on:click={() => alternarOrden('ue')} class="font-semibold uppercase hover:text-[var(--sf-accent)]">UE{indicadorOrden('ue')}</button></th>
            <th class="py-2 pl-1.5 text-right">2019 · 20 · 21</th>
        </tr>
    </thead>
    <tbody>
        {#each filasFiltradas as d}
            <tr class="border-b border-[var(--sf-border)] align-top">
                <td class="py-2 pr-2 max-w-[210px]"><span class="text-[11px] text-gray-500 dark:text-gray-400">{textoDe[d.indicador_id]?.tema ?? d.tema}</span><br/><a href={ruta(d.pagina)} class="text-sm font-medium text-gray-800 dark:text-gray-200 hover:underline">{nombre(d, textoDe)}</a><br/><span class="text-[11px] text-gray-500 dark:text-gray-400">{unidad(d, textoDe)}</span></td>
                <td class="py-2 px-1.5 whitespace-nowrap">{SENTIDO[d.sentido]}</td>
                <td class="py-2 px-1.5 text-right whitespace-nowrap">{cifra(d.valor_partida, d)}<br/><span class="text-[11px] text-gray-500 dark:text-gray-400">{periodo(d.periodo_partida)}</span></td>
                <td class="py-2 px-1.5 text-right whitespace-nowrap font-semibold">{cifra(d.valor_ultimo, d)}<br/><span class="text-[11px] font-normal text-gray-500 dark:text-gray-400">{periodo(d.periodo_ultimo)}</span></td>
                <td class="py-2 px-1.5 text-right whitespace-nowrap">{cambioTexto(d)}</td>
                <td class="py-2 px-1.5 {colorEvolucion(d.evolucion)}">{EVOLUCION[d.evolucion] ?? d.evolucion}</td>
                <td class="py-2 px-1.5 text-right whitespace-nowrap">{previaTexto(d)}<br/><span class="text-[11px] {colorEvolucion(d.evolucion_previa)}">{d.anio_previo_inicio ? `${d.anio_previo_inicio}-${d.anio_previo_fin} · ` : ''}{PREVIA[d.evolucion_previa] ?? d.evolucion_previa}</span></td>
                <td class="py-2 px-1.5 text-right whitespace-nowrap">{d.comparacion_ue ? `${ueCambio(d.cambio_es_ue, d)} / ${ueCambio(d.cambio_ue, d)}` : '-'}<br/><span class="text-[11px] {colorEvolucion(d.comparacion_ue)}">{d.comparacion_ue ? UE[d.comparacion_ue] : T.sinUe}</span></td>
                <td class="py-2 pl-1.5 text-right text-[11px] leading-snug">{cifra(d.valor_2019, d)}<br/>{cifra(d.valor_2020, d)} · {cifra(d.valor_2021, d)}</td>
            </tr>
        {/each}
    </tbody>
</table>
</div>

En la columna UE, el primer número es el cambio de España y el segundo, el de la UE-27, los dos con la fuente europea. «Antes de 2018» es el cambio del mismo indicador en un periodo de la misma duración que termina en {total.anio_partida}.

---

**Método, fuentes y notas**

- **Elaboración propia** a partir de tablas que SpainFacts ya publica con datos oficiales: INE, Eurostat, Banco de España, IGAE, Seguridad Social, IMSERSO, Consejo General del Poder Judicial, ministerios de Trabajo, Vivienda, Sanidad, Educación, Interior, Transición Ecológica y Transformación Digital, Red Eléctrica, AEMET, DGT, BOE, OTAN, Consejo de Europa, Agencia Europea de Medio Ambiente y Transparency International. Cada tarjeta enlaza a la página con la serie completa y, desde su etiqueta de fuente, a la ficha de la fuente oficial.
- **Periodo:** del {fecha(total.dia_inicio, total.mes_inicio, total.anio_inicio)} al {fecha(total.dia_fin, total.mes_fin, total.anio_fin)}. **Punto de partida:** el último periodo cerrado antes de la toma de posesión ({total.anio_partida} en las series anuales; mayo de 2018 en las mensuales; primer trimestre de 2018 en las trimestrales; el último dato de los tres años anteriores en las que no son anuales, como PISA o las elecciones). **Último dato:** el más reciente publicado antes del final del periodo, también de 2026: el último mes, trimestre o semestre en tasas, precios y saldos; los doce últimos meses en los flujos que se suman por año (frente a los doce meses que acaban antes de junio de 2018, o el año {total.anio_partida}); de enero al último mes en las cuotas mensuales estacionales (frente a los mismos meses de {total.anio_partida}); en lo que solo se publica por años, el último año completo. Las mini-gráficas solo tienen años completos.
- **Ajustes:** por habitante (población residente del INE), en porcentaje o en tasa; los euros, en euros constantes de {total.anio_base} con el IPC.
- **Mejora, empeora, estable:** según el sentido de cada indicador y si el cambio supera la mediana de sus cambios de un año al siguiente. Los recuentos son solo recuentos: no se suman ni se ponderan los indicadores en una nota.
- **Tendencia previa:** el cambio del indicador en un periodo de la misma duración que acaba en {total.anio_partida} (o el más parecido que permita la serie, de al menos tres años). Se da como contexto, no para atribuir el cambio.
- **UE:** cambio de España y de la UE-27 entre el último año con dato hasta {total.anio_partida} y el último disponible, con la fuente europea; cuando la fuente no da el agregado de la UE, media simple de los Estados miembros con dato (al menos 20).
- **Mismo trato para cualquier Gobierno:** las fechas del periodo están en un único sitio (el fichero `sanchez_mandato` del repositorio); cambiándolas, el mismo cálculo sirve para otro presidente.
- El método completo, con las fórmulas, los indicadores que se han quedado fuera y las limitaciones, está en el [repositorio de SpainFacts](https://github.com/SpainFacts/spainfacts.github.io/blob/main/docs/elaboracion-propia/gobierno-sanchez.md). Para los diez últimos años de cada indicador, consulta [España en cifras](/analisis/espana-en-cifras).
