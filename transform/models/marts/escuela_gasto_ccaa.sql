-- ELABORACIÓN PROPIA (método en docs/elaboracion-propia/escuela.md).
-- Gasto de la consejería de educación de cada comunidad en enseñanza pública no universitaria
-- por alumno de centros públicos, en euros corrientes y en euros constantes del año base del
-- deflactor, desde 1992 (Ceuta y Melilla no tienen consejería: las gestiona el Ministerio).
--   gasto_publica = gasto público en instituciones no universitarias de la consejería
--                   (Estadística del Gasto Público en Educación, serie 2, sin capítulos
--                   financieros) - gasto en conciertos y subvenciones a la privada (serie 7)
--   alumnos_publica = media del alumnado de régimen general en centros públicos de los dos
--                   cursos que tocan el año natural (el que acaba y el que empieza)
--   gasto_por_alumno = gasto_publica / alumnos_publica
-- Limitaciones: no incluye el gasto de ayuntamientos ni del Ministerio en la comunidad; el
-- gasto en conciertos puede incluir pequeñas partidas de otros niveles; las competencias
-- de cada consejería (comedores, transporte, infantil 0-2) no son idénticas.
with g as (
    select anio, cod_ccaa, indicador, sum(valor) as miles_eur
    from {{ ref('stg_escuela_educabase') }}
    where indicador in ('gasto_no_universitario_miles_eur', 'gasto_conciertos_miles_eur')
      and territorio like '% - Consejer%'
      and cod_ccaa is not null and cod_ccaa <> '00'
      and (indicador = 'gasto_conciertos_miles_eur' or cobertura like 'Exclu%')
    group by 1, 2, 3
),

gasto as (
    select
        anio,
        cod_ccaa,
        max(miles_eur) filter (where indicador = 'gasto_no_universitario_miles_eur') * 1000 as gasto_no_universitario_eur,
        coalesce(max(miles_eur) filter (where indicador = 'gasto_conciertos_miles_eur'), 0) * 1000 as gasto_conciertos_eur
    from g
    group by 1, 2
),

alumnos as (
    select cod_ccaa, anio, valor as alumnos
    from {{ ref('stg_escuela_educabase') }}
    where indicador = 'alumnado_regimen_general' and titularidad = 'Pública' and not es_avance
),

alumnos_anio as (
    select g.anio, g.cod_ccaa, avg(a.alumnos) as alumnos_publica
    from gasto g
    join alumnos a on a.cod_ccaa = g.cod_ccaa and a.anio in (g.anio, g.anio + 1)
    group by 1, 2
)

select
    g.anio,
    g.cod_ccaa,
    t.nombre as ccaa,
    g.gasto_no_universitario_eur / 1e6 as gasto_no_universitario_meur,
    g.gasto_conciertos_eur / 1e6 as gasto_conciertos_meur,
    (g.gasto_no_universitario_eur - g.gasto_conciertos_eur) / 1e6 as gasto_publica_meur,
    (g.gasto_no_universitario_eur - g.gasto_conciertos_eur) * d.factor / 1e6 as gasto_publica_meur_real,
    a.alumnos_publica,
    (g.gasto_no_universitario_eur - g.gasto_conciertos_eur) / a.alumnos_publica as gasto_por_alumno_eur,
    (g.gasto_no_universitario_eur - g.gasto_conciertos_eur) * d.factor / a.alumnos_publica as gasto_por_alumno_eur_real,
    d.anio_base
from gasto g
join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = g.cod_ccaa
left join alumnos_anio a on a.anio = g.anio and a.cod_ccaa = g.cod_ccaa
left join {{ ref('deflactor') }} d on d.anio = g.anio
where g.gasto_no_universitario_eur is not null
