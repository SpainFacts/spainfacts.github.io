-- Duración media estimada de los asuntos terminados cada año, en meses, por tipo de órgano judicial
-- y Tribunal Superior de Justicia (CGPJ, «Estimación de los tiempos medios»). Es la cifra oficial
-- con la que se contrasta la estimación propia de justicia_asuntos.meses_espera.
-- El TSJ de Andalucía incluye Ceuta y Melilla.
select
    cast(d.anio as integer) as anio,
    d.nivel,
    d.cod,
    t.nombre,
    d.organo,
    d.meses
from {{ source('raw_justicia', 'justicia_cgpj_duraciones') }} d
join {{ ref('territorios') }} t on t.nivel = d.nivel and t.cod = d.cod
where d.meses > 0
order by d.organo, d.nivel, d.cod, d.anio
