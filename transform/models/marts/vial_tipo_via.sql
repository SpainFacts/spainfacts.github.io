-- Accidentes con víctimas, fallecidos a 30 días y heridos hospitalizados por tipo de vía y zona
-- (microdatos de la DGT, desde 2016), con la letalidad: fallecidos por cada 100 accidentes.
with r as (
    select
        cast(anio as integer) as anio,
        zona,
        case
            when tipo_via in (1, 2, 3) then 'autopista'
            when tipo_via in (4, 5, 6) then 'convencional'
            when tipo_via in (7, 8) then 'enlace'
            when tipo_via = 9 then 'calle'
            when tipo_via in (12, 13) then 'ciclista'
            else 'otra'
        end as tipo_via,
        accidentes, fallecidos, heridos_hospitalizados
    from {{ source('raw_vial', 'vial_micro_via') }}
    where zona in ('interurbanas', 'urbanas')
)

select
    anio,
    zona,
    tipo_via,
    case tipo_via
        when 'autopista' then 'Autopistas y autovías'
        when 'convencional' then 'Carreteras convencionales'
        when 'enlace' then 'Ramales de enlace y vías de servicio'
        when 'calle' then 'Calles'
        when 'ciclista' then 'Vías y sendas ciclistas'
        else 'Otras (caminos, recintos...)'
    end as tipo_via_nombre,
    case tipo_via
        when 'autopista' then 1 when 'convencional' then 2 when 'enlace' then 3
        when 'calle' then 4 when 'ciclista' then 5 else 6
    end as tipo_via_orden,
    sum(accidentes) as accidentes,
    sum(fallecidos) as fallecidos,
    sum(heridos_hospitalizados) as heridos_hospitalizados,
    100.0 * sum(fallecidos) / sum(accidentes) as fallecidos_por_100_accidentes
from r
group by anio, zona, tipo_via
order by anio, zona, tipo_via_orden
