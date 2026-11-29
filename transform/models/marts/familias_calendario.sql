-- Calendario familiar en España por año (elaboración propia, ver
-- docs/elaboracion-propia/familias.md): edades medias de tres hitos en una sola tabla.
--   edad_emancipacion(_mujeres|_hombres)  Eurostat yth_demo_030 (2000-), edad media estimada
--                                         de salida del hogar de los padres
--   edad_primer_matrimonio_(mujeres|hombres)  INE IDB 1430 (1976-)
--   edad_primer_hijo                      INE IDB, edad media de la madre al primer hijo
--                                         (de demografia_anual, 1975-)
with eman as (
    select
        anio,
        max(valor) filter (where sex = 'T') as edad_emancipacion,
        max(valor) filter (where sex = 'F') as edad_emancipacion_mujeres,
        max(valor) filter (where sex = 'M') as edad_emancipacion_hombres
    from {{ ref('stg_familias_eurostat') }}
    where dataset = 'yth_demo_030' and cod_pais = 'ES'
    group by anio
),

mat as (
    select anio, edad_primer_matrimonio_mujeres, edad_primer_matrimonio_hombres
    from {{ ref('familias_matrimonios') }}
    where nivel = 'pais'
),

hijo as (
    select cast(anio as integer) as anio, edad_primer_hijo
    from {{ ref('demografia_anual') }}
    where nivel = 'pais'
),

anios as (
    select anio from eman
    union select anio from mat where edad_primer_matrimonio_mujeres is not null
    union select anio from hijo where edad_primer_hijo is not null
)

select
    a.anio,
    e.edad_emancipacion,
    e.edad_emancipacion_mujeres,
    e.edad_emancipacion_hombres,
    m.edad_primer_matrimonio_mujeres,
    m.edad_primer_matrimonio_hombres,
    h.edad_primer_hijo
from anios a
left join eman e using (anio)
left join mat m using (anio)
left join hijo h using (anio)
order by a.anio
