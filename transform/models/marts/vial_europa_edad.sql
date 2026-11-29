-- Fallecidos en carretera por millón de habitantes de cada edad y sexo, por país europeo y año
-- (Eurostat tran_sf_roadus, todas las categorías de usuario).
with r as (
    select geo, cast(anio as integer) as anio, sexo, edad, unidad, valor
    from {{ source('raw_vial', 'vial_eurostat_edad') }}
    where sexo in ('T', 'M', 'F') and edad <> 'UNK'
),

p as (
    select
        geo, anio, sexo, edad,
        max(case when unidad = 'NR' then valor end) as fallecidos,
        max(case when unidad = 'P_MHAB' then valor end) as fallecidos_por_millon_hab
    from r
    group by geo, anio, sexo, edad
)

select
    i.cod_pais,
    i.pais,
    p.anio,
    case p.sexo when 'T' then 'Total' when 'M' then 'Hombres' else 'Mujeres' end as sexo,
    case p.edad
        when 'TOTAL' then 'Todas las edades' when 'Y_LT15' then 'Menos de 15'
        when 'Y15-17' then '15 a 17' when 'Y18-24' then '18 a 24' when 'Y25-49' then '25 a 49'
        when 'Y50-64' then '50 a 64' when 'Y_GE65' then '65 y más' else p.edad
    end as edad,
    case p.edad
        when 'TOTAL' then 0 when 'Y_LT15' then 1 when 'Y15-17' then 2 when 'Y18-24' then 3
        when 'Y25-49' then 4 when 'Y50-64' then 5 when 'Y_GE65' then 6 else 9
    end as edad_orden,
    p.fallecidos,
    p.fallecidos_por_millon_hab
from p
join {{ ref('paises_iso') }} i on i.eurostat = p.geo
where p.fallecidos is not null or p.fallecidos_por_millon_hab is not null
order by i.cod_pais, p.anio, p.sexo, edad_orden
