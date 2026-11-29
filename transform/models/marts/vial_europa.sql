-- Fallecidos en carretera por país europeo y año (Eurostat sdg_11_40), por millón de habitantes,
-- por tipo de vía y frente al objetivo de la UE para 2030 (la mitad que en 2019).
with r as (
    select geo, cast(anio as integer) as anio, tipo_via, unidad, valor
    from {{ source('raw_vial', 'vial_eurostat_tasa') }}
),

p as (
    select
        geo,
        anio,
        max(case when tipo_via = 'TOTAL' and unidad = 'NR' then valor end) as fallecidos,
        max(case when tipo_via = 'TOTAL' and unidad = 'RT' then valor end) as tasa_100k,
        max(case when tipo_via = 'MWAY' and unidad = 'NR' then valor end) as fallecidos_autopistas,
        max(case when tipo_via = 'RD_RUR' and unidad = 'NR' then valor end) as fallecidos_interurbanas,
        max(case when tipo_via = 'RD_URB' and unidad = 'NR' then valor end) as fallecidos_urbanas
    from r
    group by geo, anio
),

base_2019 as (
    select geo, fallecidos as fallecidos_2019 from p where anio = 2019
)

select
    i.cod_pais,
    i.pais,
    p.anio,
    p.fallecidos,
    -- Tasa de Eurostat; si aún no la publica, fallecidos entre la población de Eurostat del año
    coalesce(10 * p.tasa_100k, 1e6 * p.fallecidos / h.poblacion) as fallecidos_por_millon_hab,
    p.fallecidos_autopistas,
    p.fallecidos_interurbanas,
    p.fallecidos_urbanas,
    b.fallecidos_2019 / 2 as objetivo_2030,
    100.0 * (p.fallecidos / b.fallecidos_2019 - 1) as variacion_desde_2019_pct
from p
join {{ ref('paises_iso') }} i on i.eurostat = p.geo
left join base_2019 b on b.geo = p.geo
left join {{ ref('poblacion_paises') }} h on h.cod_pais = i.cod_pais and h.anio = p.anio
where p.fallecidos is not null or p.tasa_100k is not null
order by i.cod_pais, p.anio
