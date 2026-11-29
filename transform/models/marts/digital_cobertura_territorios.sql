-- Cobertura de banda ancha oficial (Secretaría de Estado de Telecomunicaciones) por
-- provincia, comunidad y España, en % de viviendas/hogares, de 2013 a 2024.
-- 2013-2015: diciembre; desde 2016: junio. Desde 2021 el cálculo es por parcela catastral
-- (antes por entidad singular de población): salto de método en 2021.
with r as (
    select nivel, cod, cast(anio as integer) as anio, tecnologia, cobertura
    from {{ source('raw_digital', 'digital_cobertura_territorios') }}
)

select
    r.nivel,
    r.cod,
    t.nombre,
    r.anio,
    r.tecnologia,
    case r.tecnologia
        when 'ftth' then 'Fibra hasta el hogar (FTTH)'
        when 'hfc' then 'Cable (HFC)'
        when 'mbps30' then '30 Mbps o más'
        when 'mbps100' then '100 Mbps o más'
        when 'gbps1' then '1 Gbps o más'
        when 'movil_4g' then 'Móvil 4G'
        when 'movil_5g' then 'Móvil 5G'
    end as tecnologia_nombre,
    round(100 * least(greatest(r.cobertura, 0), 1), 2) as cobertura_pct,
    r.anio >= 2021 as metodo_parcela
from r
join {{ ref('territorios') }} t on t.nivel = r.nivel and t.cod = r.cod
