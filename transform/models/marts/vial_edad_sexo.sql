-- Fallecidos a 30 días y heridos hospitalizados en todas las vías por grupo de edad y por sexo,
-- desde 1993 (DGT, tablas 12 y 13 del Anuario). Formato largo: `dimension` = edad o sexo.
with edad as (
    select
        cast(anio as integer) as anio,
        'edad' as dimension,
        edad as grupo,
        case edad
            when '0 a 14' then 1 when '15 a 24' then 2 when '25 a 34' then 3 when '35 a 44' then 4
            when '45 a 54' then 5 when '55 a 64' then 6 when '65 y más' then 7 when 'No especifica' then 8
        end as grupo_orden,
        max(case when medida = 'fallecidos' then valor end) as fallecidos,
        max(case when medida = 'heridos_hospitalizados' then valor end) as heridos_hospitalizados
    from {{ source('raw_vial', 'vial_dgt_edad') }}
    where edad <> 'Total'
    group by 1, 2, 3, 4
),

sexo as (
    select
        cast(anio as integer) as anio,
        'sexo' as dimension,
        case sexo when 'Hombre' then 'Hombres' when 'Mujer' then 'Mujeres' else 'Se desconoce' end as grupo,
        case sexo when 'Hombre' then 1 when 'Mujer' then 2 else 3 end as grupo_orden,
        max(case when medida = 'fallecidos' then valor end) as fallecidos,
        max(case when medida = 'heridos_hospitalizados' then valor end) as heridos_hospitalizados
    from {{ source('raw_vial', 'vial_dgt_sexo') }}
    group by 1, 2, 3, 4
)

select * from edad
union all
select * from sexo
order by anio, dimension, grupo_orden
