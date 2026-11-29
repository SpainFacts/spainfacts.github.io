-- Afiliados medios a la Seguridad Social por sexo y tramo de edad, mes a mes desde enero de 2021
-- (todos los regímenes, cuidadores no profesionales incluidos).
--   sexo: 'Total', 'Mujeres', 'Hombres' (los «No consta» solo cuentan en Total).
--   tramo_edad: 'Total', '16-19', '20-24', ..., '60-64', '65 y más' (los «No consta», solo en Total).
--   afiliados_pct: % de los afiliados del mismo sexo (sobre el total de todas las edades).
--   variacion_interanual_pct: frente al mismo mes del año anterior.
with base as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        sexo,
        case
            when tramo_edad ilike 'mas de 64%' or tramo_edad ilike 'más de 64%' then '65 y más'
            when tramo_edad ilike 'entre%' then
                regexp_extract(tramo_edad, '(\d+) y (\d+)', 1) || '-' || regexp_extract(tramo_edad, '(\d+) y (\d+)', 2)
            else 'No consta'
        end as tramo_edad,
        afiliados
    from {{ source('raw_afiliacion', 'afiliacion_sexo_edad') }}
),

cubo as (
    select fecha, coalesce(sexo, 'Total') as sexo, coalesce(tramo_edad, 'Total') as tramo_edad,
        sum(afiliados) as afiliados
    from base
    group by grouping sets ((fecha, sexo, tramo_edad), (fecha, sexo), (fecha, tramo_edad), (fecha))
),

limpio as (
    select * from cubo
    where sexo <> 'No consta' and tramo_edad <> 'No consta'
)

select
    l.fecha,
    year(l.fecha) as anio,
    month(l.fecha) as mes,
    l.sexo,
    l.tramo_edad,
    l.afiliados,
    100.0 * l.afiliados / t.afiliados as afiliados_pct,
    100.0 * (l.afiliados / lag(l.afiliados, 12) over (partition by l.sexo, l.tramo_edad order by l.fecha) - 1)
        as variacion_interanual_pct
from limpio l
join limpio t on t.fecha = l.fecha and t.sexo = l.sexo and t.tramo_edad = 'Total'
order by l.sexo, l.tramo_edad, l.fecha
