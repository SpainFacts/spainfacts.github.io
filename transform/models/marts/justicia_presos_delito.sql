-- Penados en prisión a 31 de diciembre por grupo de delito (Código Penal de 1995) y sexo, España,
-- 2006-2023 (Secretaría General de Instituciones Penitenciarias). Cada penado cuenta una vez, por su
-- delito principal. Incluye a los penados con causas preventivas pendientes.
-- «Violencia de género» se separa desde 2012 (antes sus penados iban sobre todo en lesiones y
-- relaciones familiares), así que la serie de esos grupos tiene un salto ese año.
with r as (
    select
        cast(anio as integer) as anio,
        case
            when lower(delito) like 'resto de delitos%' then 'Resto de delitos'
            when lower(delito) like 'totales%' then 'Total'
            when lower(delito) like '%violencia de g%' then 'Violencia de género'
            when lower(delito) like 'contra la administ%justicia' then 'Contra la Administración de Justicia'
            when lower(delito) like 'contra la administ%hacienda%' then 'Contra la Administración y la Hacienda Pública'
            when lower(delito) like 'contra el patrimonio%' then 'Contra el patrimonio y el orden socioeconómico'
            when lower(delito) like 'contra la seguridad del tr%' then 'Contra la seguridad vial'
            when lower(delito) like 'no consta%' then 'No consta el delito'
            else upper(left(delito, 1)) || lower(substr(delito, 2))
        end as delito,
        sum(hombres) as hombres, sum(mujeres) as mujeres, sum(total) as penados
    from {{ source('raw_justicia', 'justicia_sgip_delito') }}
    group by 1, 2
),

tot as (
    select anio, penados as total from r where delito = 'Total'
)

select
    r.anio,
    r.delito,
    cast(r.penados as bigint) as penados,
    cast(r.hombres as bigint) as hombres,
    cast(r.mujeres as bigint) as mujeres,
    100.0 * r.penados / nullif(t.total, 0) as pct_del_total,
    100.0 * r.mujeres / nullif(r.penados, 0) as mujeres_pct
from r
join tot t using (anio)
order by r.anio, r.penados desc
