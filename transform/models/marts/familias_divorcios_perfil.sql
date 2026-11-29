-- Perfil de los divorcios por territorio (España y comunidades) y año desde 2013 (INE, ENSD):
--   dimension 'duracion'  duración del matrimonio (21477); % sobre el total de divorcios
--   dimension 'hijos'     hijos dependientes (21478); % sobre el total de divorcios
--   dimension 'custodia'  quién ejerce la custodia de los hijos menores (21549, solo
--                         matrimonios de distinto sexo); % sobre los divorcios en los que hay
--                         que decidir la custodia (se excluye «No procede»)
with s as (
    select * from {{ ref('stg_familias_ine') }}
),

duracion as (
    select nivel, cod, anio, 'duracion' as dimension, p4 as categoria,
        case p4
            when 'Menos de 1 año' then 1 when 'De 1 año' then 2 when 'De 2 a 4 años' then 3
            when 'De 5 a 9 años' then 4 when 'De 10 a 14 años' then 5
            when 'De 15 a 19 años' then 6 when '20 y más años' then 7
        end as orden,
        valor as divorcios,
        sum(valor) filter (where p4 = 'Total') over (partition by nivel, cod, anio) as base
    from s where tabla = '21477'
),

hijos_base as (
    select nivel, cod, anio,
        case
            when p4 = 'Total' then 'Total'
            when p4 = 'Sin hijos dependientes' then 'Sin hijos dependientes'
            when p4 in ('Sólo hijos menores: Total', 'Con hijos menores y mayores dependientes: Total') then 'Con hijos menores'
            when p4 = 'Sólo hijos mayores dependientes: Total' then 'Solo hijos mayores dependientes'
        end as categoria,
        valor
    from s where tabla = '21478'
),

hijos as (
    select nivel, cod, anio, 'hijos' as dimension, categoria,
        case categoria when 'Sin hijos dependientes' then 1 when 'Con hijos menores' then 2
            when 'Solo hijos mayores dependientes' then 3 end as orden,
        sum(valor) as divorcios,
        sum(sum(valor) filter (where categoria = 'Total')) over (partition by nivel, cod, anio) as base
    from hijos_base
    where categoria is not null
    group by nivel, cod, anio, categoria
),

custodia as (
    select nivel, cod, anio, 'custodia' as dimension, p5 as categoria,
        case p5 when 'Madre' then 1 when 'Custodia compartida' then 2 when 'Padre' then 3
            when 'Otros' then 4 end as orden,
        valor as divorcios,
        sum(valor) filter (where p5 in ('Madre', 'Padre', 'Custodia compartida', 'Otros'))
            over (partition by nivel, cod, anio) as base
    from s where tabla = '21549'
),

todo as (
    select * from duracion
    union all select * from hijos
    union all select * from custodia
)

select
    td.nivel,
    td.cod,
    t.nombre,
    td.anio,
    td.dimension,
    td.categoria,
    td.orden,
    cast(td.divorcios as integer) as divorcios,
    round(100.0 * td.divorcios / nullif(td.base, 0), 2) as divorcios_pct
from todo td
left join {{ ref('territorios') }} t on t.nivel = td.nivel and t.cod = td.cod
where td.orden is not null
order by td.nivel, td.cod, td.anio, td.dimension, td.orden
