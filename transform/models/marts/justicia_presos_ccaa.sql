-- Población reclusa a 31 de diciembre por comunidad autónoma (donde está la cárcel) y España,
-- 2006-2023 (Secretaría General de Instituciones Penitenciarias; incluye las cárceles de Cataluña,
-- que gestiona la Generalitat, y desde octubre de 2021 las del País Vasco). Presos por 100.000
-- habitantes con el padrón del 1 de enero siguiente (el más cercano al 31 de diciembre).
with r as (
    select cast(anio as integer) as anio, nivel, cod,
           max(hombres) as hombres, max(mujeres) as mujeres, max(total) as presos
    from {{ source('raw_justicia', 'justicia_sgip_ccaa') }}
    group by 1, 2, 3
),

pob as (
    select anio, nivel, cod, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total' and nivel in ('pais', 'ccaa')
)

select
    r.anio,
    r.nivel,
    r.cod,
    t.nombre,
    cast(r.presos as bigint) as presos,
    cast(r.hombres as bigint) as hombres,
    cast(r.mujeres as bigint) as mujeres,
    100.0 * r.mujeres / nullif(r.presos, 0) as mujeres_pct,
    p.poblacion,
    100000.0 * r.presos / p.poblacion as presos_por_100k_hab
from r
join {{ ref('territorios') }} t on t.nivel = r.nivel and t.cod = r.cod
left join pob p on p.nivel = r.nivel and p.cod = r.cod
    and p.anio = (select max(anio) from pob x where x.anio <= r.anio + 1 and x.nivel = r.nivel and x.cod = r.cod)
order by r.nivel, r.cod, r.anio
