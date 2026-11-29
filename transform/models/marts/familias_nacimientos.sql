-- Nacimientos según la situación y la edad de la madre, por territorio (España y
-- comunidades) y año desde 1975 (INE):
--   nacidos_madre_no_casada_pct  Indicadores Demográficos Básicos, tabla 1444
--   nacimientos, nacimientos de madre de 40 o más años y de menos de 20 años
--                                MNP, tabla 6511 (residencia de la madre, grupos de edad)
-- La edad media a la maternidad, al primer hijo y los nacidos de madre extranjera ya están
-- en demografia_anual (página /demografia/natalidad): no se repiten aquí.
with s as (
    select * from {{ ref('stg_familias_ine') }}
),

no_casada as (
    select nivel, cod, anio, valor as nacidos_madre_no_casada_pct
    from s where tabla = '1444'
),

edad as (
    select
        nivel, cod, anio,
        sum(valor) as nacimientos,
        sum(valor) filter (where p4 in ('De 40 a 44 años', 'De 45 a 49 años', '50 y más años')) as madre_40_mas,
        sum(valor) filter (where p4 in ('Menos de 15 años', 'De 15 a 19 años')) as madre_menor_20
    from s
    where tabla = '6511' and p3 = 'Total'
    group by nivel, cod, anio
)

select
    coalesce(e.nivel, n.nivel) as nivel,
    coalesce(e.cod, n.cod) as cod,
    t.nombre,
    coalesce(e.anio, n.anio) as anio,
    cast(e.nacimientos as integer) as nacimientos,
    n.nacidos_madre_no_casada_pct,
    cast(e.madre_40_mas as integer) as nacimientos_madre_40_mas,
    round(100.0 * e.madre_40_mas / e.nacimientos, 2) as nacimientos_madre_40_mas_pct,
    round(100.0 * e.madre_menor_20 / e.nacimientos, 2) as nacimientos_madre_menor_20_pct
from edad e
full outer join no_casada n on n.nivel = e.nivel and n.cod = e.cod and n.anio = e.anio
left join {{ ref('territorios') }} t on t.nivel = coalesce(e.nivel, n.nivel) and t.cod = coalesce(e.cod, n.cod)
order by 1, 2, 4
