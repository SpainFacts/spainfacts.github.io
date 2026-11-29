-- Lanzamientos practicados (desahucios), ejecuciones hipotecarias presentadas y juicios
-- verbales por ocupación ilegal de viviendas, por año, en España, comunidades y provincias.
-- Fuente: CGPJ, «Efecto de la crisis en los órganos judiciales».
--   España: suma de los trimestres de la serie nacional (2013-; el año en curso con
--           trimestres < 4 y es_parcial); los verbales por ocupación y los concursos de
--           personas naturales no empresarias salen de los libros anuales (2020-).
--   Comunidades: libros anuales por Tribunal Superior de Justicia (2020-). El TSJ de
--           Andalucía incluye Ceuta y Melilla: su población y sus hogares en alquiler se
--           suman a los de Andalucía para las tasas (Ceuta y Melilla no tienen fila).
--   Provincias: hoja «Provincias» de los libros anuales (2021-), sin Ceuta ni Melilla.
-- Tasas: por 100.000 habitantes (padrón a 1 de enero del año; la última disponible para el
-- año en curso), por 1.000 hogares (viviendas principales del Ministerio de Vivienda a
-- 31 de diciembre del año, mart parquevivienda_parque; sin Ceuta ni Melilla) y, elaboración
-- propia, lanzamientos por la LAU por 1.000 hogares que viven de alquiler según el Censo
-- de 2021 (mart parquevivienda_censo; denominador fijo de 2021).
with nacional as (
    select
        'pais' as nivel, '00' as cod, anio,
        count(*) as trimestres,
        sum(lanzamientos) as lanzamientos,
        sum(lanzamientos_eh) as lanzamientos_eh,
        sum(lanzamientos_lau) as lanzamientos_lau,
        sum(lanzamientos_otros) as lanzamientos_otros,
        sum(ejecuciones_hipotecarias) as ejecuciones_hipotecarias
    from {{ ref('desahucios_lanzamientos_trimestral') }}
    where lanzamientos is not null
    group by anio
),

libros as (
    select nivel, cod, cast(anio as integer) as anio, 'tsj' as origen, indicador, valor
    from {{ source('raw_desahucios', 'desahucios_cgpj_tsj') }}
    union all
    select nivel, cod, cast(anio as integer) as anio, 'prov' as origen, indicador, valor
    from {{ source('raw_desahucios', 'desahucios_cgpj_provincias') }}
),

libros_ancho as (
    select
        nivel, cod, anio, origen,
        max(valor) filter (where indicador = 'lanzamientos_practicados') as lanzamientos,
        max(valor) filter (where indicador = 'lanzamientos_eh') as lanzamientos_eh,
        max(valor) filter (where indicador = 'lanzamientos_lau') as lanzamientos_lau,
        max(valor) filter (where indicador = 'lanzamientos_otros') as lanzamientos_otros,
        max(valor) filter (where indicador = 'ejecuciones_hipotecarias') as ejecuciones_hipotecarias,
        max(valor) filter (where indicador = 'verbales_ocupacion') as verbales_ocupacion,
        max(valor) filter (where indicador = 'concursos_pn_no_empresarios') as concursos_pn_no_empresarios
    from libros
    group by nivel, cod, anio, origen
),

-- verbales por ocupación y concursos de España: del libro por TSJ
nacional_libros as (
    select anio, verbales_ocupacion, concursos_pn_no_empresarios
    from libros_ancho
    where nivel = 'pais' and origen = 'tsj'
),

unido as (
    select n.nivel, n.cod, n.anio, n.trimestres, n.lanzamientos, n.lanzamientos_eh, n.lanzamientos_lau,
        n.lanzamientos_otros, n.ejecuciones_hipotecarias, l.verbales_ocupacion, l.concursos_pn_no_empresarios
    from nacional n
    left join nacional_libros l on l.anio = n.anio
    union all
    select nivel, cod, anio, 4 as trimestres, lanzamientos, lanzamientos_eh, lanzamientos_lau, lanzamientos_otros,
        ejecuciones_hipotecarias, verbales_ocupacion, concursos_pn_no_empresarios
    from libros_ancho
    where (origen = 'tsj' and nivel = 'ccaa') or (origen = 'prov' and nivel = 'provincia')
),

-- población: Andalucía (TSJ) con Ceuta y Melilla
pob_base as (
    select anio, nivel, case when nivel = 'ccaa' and cod in ('18', '19') then '01' else cod end as cod, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total' and nivel in ('pais', 'ccaa', 'provincia')
),

pob as (
    select anio, nivel, cod, sum(poblacion) as poblacion
    from pob_base
    group by anio, nivel, cod
),

pob_ultima as (
    select max(anio) as anio from pob
),

hogares as (
    select anio, nivel, cod, principales as hogares
    from {{ ref('parquevivienda_parque') }}
),

hogares_ultima as (
    select max(anio) as anio from hogares
),

alquiler as (
    select nivel, case when nivel = 'ccaa' and cod in ('18', '19') then '01' else cod end as cod,
        sum(viviendas) as hogares_alquiler_2021
    from {{ ref('parquevivienda_censo') }}
    where variable = 'Régimen de tenencia' and categoria = 'Alquiler'
    group by all
)

select
    u.nivel,
    u.cod,
    t.nombre,
    t.ruta,
    u.anio,
    u.trimestres,
    u.trimestres < 4 as es_parcial,
    u.lanzamientos,
    u.lanzamientos_eh,
    u.lanzamientos_lau,
    u.lanzamientos_otros,
    u.ejecuciones_hipotecarias,
    u.verbales_ocupacion,
    u.concursos_pn_no_empresarios,
    p.poblacion,
    p.anio as anio_poblacion,
    h.hogares,
    a.hogares_alquiler_2021,
    100000.0 * u.lanzamientos / p.poblacion as lanzamientos_por_100k_hab,
    100000.0 * u.lanzamientos_lau / p.poblacion as lanzamientos_lau_por_100k_hab,
    100000.0 * u.lanzamientos_eh / p.poblacion as lanzamientos_eh_por_100k_hab,
    100000.0 * u.ejecuciones_hipotecarias / p.poblacion as ejecuciones_hipotecarias_por_100k_hab,
    100000.0 * u.verbales_ocupacion / p.poblacion as verbales_ocupacion_por_100k_hab,
    1000.0 * u.lanzamientos / h.hogares as lanzamientos_por_1000_hogares,
    1000.0 * u.lanzamientos_lau / a.hogares_alquiler_2021 as lau_por_1000_hogares_alquiler,
    100.0 * u.lanzamientos_lau / nullif(u.lanzamientos, 0) as lau_pct,
    u.nivel || '-' || u.cod || '-' || cast(u.anio as varchar) as clave
from unido u
join {{ ref('territorios') }} t on t.nivel = u.nivel and t.cod = u.cod
cross join pob_ultima pu
cross join hogares_ultima hu
left join pob p on p.nivel = u.nivel and p.cod = u.cod and p.anio = least(u.anio, pu.anio)
left join hogares h on h.nivel = u.nivel and h.cod = u.cod and h.anio = least(u.anio, hu.anio)
left join alquiler a on a.nivel = u.nivel and a.cod = u.cod
where u.lanzamientos is not null or u.verbales_ocupacion is not null
