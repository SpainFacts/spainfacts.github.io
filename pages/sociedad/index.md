---
title: Sociedad
description: "Criminalidad, salud, inmigración, renta y pobreza, educación y elecciones en España con datos oficiales, por habitante y comparados con la UE."
og:
  image: https://spainfacts.org/og-spainfacts.png
---

<script>
    import KpiCard from '../../../../../src/lib/components/KpiCard.svelte';
    import { formatNumber, formatCompact } from '../../../../../src/lib/utils.js';
</script>

```sql crimen
SELECT anio, infracciones, tasa_1000
FROM mother.crimen_balance
WHERE nivel = 'pais' AND categoria = 'Total infracciones penales'
ORDER BY anio DESC
LIMIT 1
```

```sql crimen_serie
-- Tasa por 1.000 habitantes: Balance (2019-) y, antes, la serie larga (2010-2018), en orden cronológico
WITH b AS (
    SELECT anio, tasa_1000
    FROM mother.crimen_balance
    WHERE nivel = 'pais' AND categoria = 'Total infracciones penales'
),
l AS (
    SELECT anio, max(tasa_1000) AS tasa_1000
    FROM mother.crimen_serie_larga
    WHERE nivel = 'pais' AND tipologia = 'TOTAL INFRACCIONES PENALES'
    GROUP BY 1
)
SELECT anio, tasa_1000 AS valor FROM b
UNION ALL
SELECT anio, tasa_1000 AS valor FROM l WHERE anio < (SELECT min(anio) FROM b)
ORDER BY anio
```

```sql vida
SELECT CAST(anio AS INTEGER) AS anio, anios AS valor
FROM mother.salud_esperanza_vida
WHERE (nivel = 'pais' OR cod = '00') AND sexo = 'Ambos sexos'
ORDER BY anio
```

```sql nacionalizaciones
SELECT CAST(anio AS INTEGER) AS anio, nacionalizaciones, por_1000_extranjeros AS valor
FROM mother.inmigracion_nacionalizaciones
WHERE cod = '00' AND nacionalidad_previa = 'Total'
ORDER BY anio
```

```sql renta
SELECT CAST(anio AS INTEGER) AS anio, CAST(anio_renta AS INTEGER) AS anio_renta, renta_persona_real AS valor
FROM mother.renta_ecv_ccaa
WHERE cod = '00' AND renta_persona_real IS NOT NULL
ORDER BY anio
```

```sql abandono
SELECT CAST(anio AS INTEGER) AS anio, valor
FROM mother.educacion_indicadores
WHERE nivel = 'pais' AND indicador = 'abandono'
ORDER BY anio
```

```sql participacion
SELECT fecha, CAST(anio AS INTEGER) AS anio, participacion AS valor
FROM mother.elecciones_participacion
WHERE nivel = 'pais' AND tipo = '02'
ORDER BY fecha
```

<div class="sf-topic-banner not-prose">
    <div class="mb-3 flex flex-wrap items-center gap-2 text-xs font-medium text-slate-500 dark:text-slate-400">
        <a href="/" class="hover:underline text-slate-500 dark:text-slate-400 no-underline">Inicio</a>
        <span>/</span>
        <span class="font-semibold" style="color: var(--sf-topic-color)">Sociedad</span>
    </div>
    <div class="flex items-start gap-3.5">
        <div class="sf-icon-box mt-1">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
        </div>
        <div>
            <h1 class="font-editorial text-2xl sm:text-3xl font-bold tracking-tight text-slate-900 dark:text-white m-0">Sociedad</h1>
            <p class="mt-1.5 text-sm sm:text-base text-slate-600 dark:text-slate-300 leading-relaxed m-0">
                Cómo vivimos en España: la seguridad, la salud, la población que llega de fuera, la renta, la educación y el voto, con las cifras oficiales y el contexto necesario para leerlas bien.
            </p>
        </div>
    </div>
    <div class="mt-4 pt-3 border-t border-slate-200/80 dark:border-slate-800 flex flex-wrap items-center gap-2 text-xs text-slate-500 dark:text-slate-400">
        <span class="inline-flex items-center gap-1 rounded-md bg-slate-100 dark:bg-slate-800/80 px-2 py-0.5 font-medium text-slate-700 dark:text-slate-300">Por habitante</span>
        <span class="inline-flex items-center gap-1 rounded-md bg-slate-100 dark:bg-slate-800/80 px-2 py-0.5 font-medium text-slate-700 dark:text-slate-300">Comparativa UE</span>
        <span class="inline-flex items-center gap-1 rounded-md bg-slate-100 dark:bg-slate-800/80 px-2 py-0.5 font-medium text-slate-700 dark:text-slate-300">INE · Interior · Sanidad · Eurostat</span>
    </div>
</div>

<Grid cols=3>
    <KpiCard
        title="Infracciones penales conocidas"
        value={crimen[0]?.infracciones}
        formattedValue="{formatNumber(crimen[0]?.tasa_1000, 1)} por 1.000 hab."
        period="{formatCompact(crimen[0]?.infracciones, 2)} en total · {crimen[0]?.anio}"
        source="Ministerio del Interior"
        href="/sociedad/criminalidad"
        sparklineData={crimen_serie}
    />
    <KpiCard
        title="Esperanza de vida al nacer"
        value={vida.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(vida.slice(-1)[0]?.valor, 1)} años"
        period="en {vida.slice(-1)[0]?.anio}, una de las más altas del mundo"
        change={vida.length > 1 ? vida.slice(-1)[0]?.valor - vida.slice(-2)[0]?.valor : null}
        changeUnit="años"
        changePeriod="vs año anterior"
        direction="positive-up"
        source="INE"
        href="/sociedad/salud"
        sparklineData={vida}
    />
    <KpiCard
        title="Adquisiciones de nacionalidad"
        value={nacionalizaciones.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(nacionalizaciones.slice(-1)[0]?.valor, 1)} por 1.000 extranjeros"
        period="{formatNumber(nacionalizaciones.slice(-1)[0]?.nacionalizaciones, 0)} residentes obtuvieron la nacionalidad en {nacionalizaciones.slice(-1)[0]?.anio}"
        direction="positive-up"
        source="INE"
        href="/sociedad/inmigracion"
        sparklineData={nacionalizaciones}
    />
    <KpiCard
        title="Renta media por persona"
        value={renta.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(renta.slice(-1)[0]?.valor, 0)} € al año"
        period="renta de {renta.slice(-1)[0]?.anio_renta}, descontada la inflación"
        change={renta.length > 1 ? 100 * (renta.slice(-1)[0]?.valor / renta.slice(-2)[0]?.valor - 1) : null}
        changePeriod="real vs año anterior"
        direction="positive-up"
        source="INE / ECV"
        href="/sociedad/desigualdad"
        sparklineData={renta}
    />
    <KpiCard
        title="Abandono escolar temprano"
        value={abandono.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(abandono.slice(-1)[0]?.valor, 1)} %"
        period="de los jóvenes de 18 a 24 años en {abandono.slice(-1)[0]?.anio} · en {abandono[0]?.anio} era el {formatNumber(abandono[0]?.valor, 1)} %"
        direction="positive-down"
        source="Eurostat / EPA"
        href="/sociedad/educacion"
        sparklineData={abandono}
    />
    <KpiCard
        title="Participación en las generales"
        value={participacion.slice(-1)[0]?.valor}
        formattedValue="{formatNumber(participacion.slice(-1)[0]?.valor, 1)} %"
        period="del censo votó en {participacion.slice(-1)[0]?.anio}"
        direction="positive-up"
        source="Ministerio del Interior"
        href="/sociedad/elecciones"
        sparklineData={participacion}
    />
</Grid>

## Explora en detalle

<div class="grid grid-cols-1 md:grid-cols-3 gap-4 not-prose my-6">
    <a href="/sociedad/criminalidad" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Criminalidad</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Delitos conocidos por tipo, comunidad, provincia y municipio desde 2010, cibercriminalidad y condenados por nacionalidad con su contexto.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/salud" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Salud</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Esperanza de vida, causas de muerte y exceso de mortalidad, y el sistema sanitario: listas de espera, médicos, camas y gasto.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/inmigracion" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><line x1="2" y1="12" x2="22" y2="12"/><path d="M12 2a15.3 15.3 0 0 1 4 10 15.3 15.3 0 0 1-4 10 15.3 15.3 0 0 1-4-10 15.3 15.3 0 0 1 4-10z"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Inmigración</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Población extranjera por comunidad y origen, saldo migratorio, llegadas irregulares, asilo y nacionalizaciones.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/desigualdad" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="1" x2="12" y2="23"/><path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Renta, pobreza y desigualdad</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Renta de los hogares descontada la inflación, riesgo de pobreza, AROPE, Gini y S80/S20 por comunidad, edad y municipio, y comparación con la UE.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/educacion" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M22 10v6M2 10l10-5 10 5-10 5z"/><path d="M6 12v5c3 3 9 3 12 0v-5"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Educación</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Abandono escolar temprano, nivel de estudios de los adultos, jóvenes que ni estudian ni trabajan, gasto por habitante y por alumno, FP y PISA, frente a la UE y por comunidad.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/publico-privado" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="2" width="16" height="20" rx="2" ry="2"/><path d="M9 22v-4h6v4"/><path d="M12 6v4"/><path d="M10 8h4"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Público y privado</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Cuánto de la sanidad y la educación públicas se presta a través de empresas y centros privados: conciertos, hospitales de concesión, seguros, concertada, FP y universidades privadas.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/elecciones" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m9 12 2 2 4-4"/><path d="M5 7c0-1.1.9-2 2-2h10a2 2 0 0 1 2 2v12H5V7Z"/><path d="M22 19H2"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Elecciones</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Generales desde 1977, europeas y municipales: participación, voto por partido y bloque, fragmentación, votos por escaño y ganador en cada provincia y municipio.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/justicia-y-prisiones" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m14.5 12.5-8 8a2.119 2.119 0 1 1-3-3l8-8"/><path d="m16 16 6-6"/><path d="m8 8 6-6"/><path d="m9 7 8 8"/><path d="m21 11-8-8"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Justicia, policía y prisiones</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Asuntos que entran y se quedan pendientes en los juzgados, meses de espera por jurisdicción y comunidad, jueces y policías por habitante, presos por 100.000 habitantes y gasto en orden público, frente a Europa.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/proteccion-social" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Protección social: ayudas y prestaciones</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Ingreso Mínimo Vital, rentas mínimas autonómicas, prestaciones por desempleo y pensiones no contributivas por comunidad y provincia, gasto social frente a la UE y cuánta pobreza reducen las transferencias.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/dependencia-y-cuidados" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="16" cy="4" r="1"/><path d="m18 19 1-7-6 1"/><path d="m5 8 3-3 5.5 3-2.36 3.5"/><path d="M4.24 14.5a5 5 0 0 0 6.88 6"/><path d="M13.76 17.5a5 5 0 0 0-6.88-6"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Dependencia y cuidado de los mayores</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Personas atendidas y en lista de espera por cada 1.000 mayores, tiempo de espera real, residencias y quién paga.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/igualdad-de-genero" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="5" y1="9" x2="19" y2="9"/><line x1="5" y1="15" x2="19" y2="15"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Mujeres y hombres: empleo, salarios y poder</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Brecha salarial por hora y anual, empleo y cuidados, pensiones, mujeres en parlamentos, consejos y alcaldías, e índice de igualdad del EIGE.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/violencia-de-genero" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="M12 8v4"/><path d="M12 16h.01"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Violencia de género</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Mujeres asesinadas desde 2003 por comunidad y provincia, denuncias, órdenes de protección denegadas, VioGén, pulseras, 016 y comparación europea.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/jovenes" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Jóvenes: la brecha entre generaciones</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Emancipación, paro, salarios por edad, renta, vivienda, gasto público por edad e índice de brecha generacional.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/habitos-y-salud-mental" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><path d="M8 14s1.5 2 4 2 4-2 4-2"/><line x1="9" y1="9" x2="9.01" y2="9"/><line x1="15" y1="9" x2="15.01" y2="9"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Hábitos de vida, drogas y salud mental</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Tabaco, obesidad, alcohol, drogas, depresión, suicidio, aborto y vacunación por comunidad, nivel de estudios y frente a Europa.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/universidad" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z"/><path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Universidad</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Estudiantes desde 1985, qué se estudia, precio de la matrícula por comunidad, becas, empleo y base de cotización de cada carrera, abandono, financiación y profesorado.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/escuela-y-profesorado" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 22v-4a2 2 0 1 0-4 0v4"/><path d="m18 10 4 2v8a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2v-8l4-2"/><path d="M18 5v17"/><path d="m4 6 8-4 8 4"/><path d="M6 5v17"/><circle cx="12" cy="9" r="2"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">La escuela por dentro</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">PISA por comunidad, repetición, alumnos por aula y por profesor, salario del profesorado, escuela infantil 0-2 y gasto por alumno.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/atencion-primaria" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4.8 2.3A.3.3 0 1 0 5 2H4a2 2 0 0 0-2 2v5a6 6 0 0 0 6 6 6 6 0 0 0 6-6V4a2 2 0 0 0-2-2h-1a.2.2 0 1 0 .3.3"/><path d="M8 15v1a6 6 0 0 0 6 6 6 6 0 0 0 6-6v-4"/><circle cx="20" cy="10" r="2"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Atención primaria</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Cita con el médico de familia, médicos y enfermeras, consultas por médico, urgencias, gasto en primaria y relevo de los médicos.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/internet-y-banda-ancha" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.55a11 11 0 0 1 14.08 0"/><path d="M1.42 9a16 16 0 0 1 21.16 0"/><path d="M8.53 16.11a6 6 0 0 1 6.95 0"/><line x1="12" y1="20" x2="12.01" y2="20"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">Internet, banda ancha y brecha digital</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Cobertura de fibra y 5G por municipio, habitantes sin conexión rápida, brecha rural, uso de internet por edad, operadores y uso de la IA en las empresas.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
    <a href="/sociedad/congreso" class="sf-subtopic-card no-underline">
        <div class="sf-icon-box">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="3" y1="22" x2="21" y2="22"/><line x1="6" y1="18" x2="6" y2="11"/><line x1="10" y1="18" x2="10" y2="11"/><line x1="14" y1="18" x2="14" y2="11"/><line x1="18" y1="18" x2="18" y2="11"/><polygon points="12 2 20 7 4 7"/></svg>
        </div>
        <p class="text-base font-bold text-slate-900 dark:text-white mt-3 mb-0">El Congreso en datos</p>
        <p class="text-sm text-slate-600 dark:text-slate-400 mt-1 mb-0">Quién se sienta en el Congreso, qué vota, con quién gana el Gobierno, cuántas leyes aprueba y si contesta a tiempo las preguntas.</p>
        <span class="sf-card-cta">Explorar datos →</span>
    </a>
</div>

<div class="sf-sources-footer">
<LastRefreshed prefix="Datos actualizados" />
</div>
