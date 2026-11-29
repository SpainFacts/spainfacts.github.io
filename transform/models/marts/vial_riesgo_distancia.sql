-- Fallecidos en carretera por 1.000 millones de vehículos-km recorridos, por país y año
-- (OCDE / Foro Internacional del Transporte, desde 1990).
select
    i.cod_pais,
    i.pais,
    cast(r.anio as integer) as anio,
    r.fallecidos_por_1000m_vehkm
from {{ source('raw_vial', 'vial_itf_vehkm') }} r
join {{ ref('paises_iso') }} i on i.iso3 = r.iso3
order by i.cod_pais, anio
