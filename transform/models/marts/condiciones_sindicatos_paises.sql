-- Afiliación sindical y cobertura de la negociación colectiva por país (OCDE/AIAS,
-- base ICTWSS): % de asalariados afiliados a un sindicato (DF_TUD) y % de asalariados
-- cubiertos por convenio colectivo (DF_CBC).
with o as (
    select
        case ref_area when 'OECD' then 'OED' else ref_area end as iso3,
        cast(anio as integer) as anio,
        flujo,
        valor
    from {{ source('raw_condiciones', 'condiciones_ocde_sindicatos') }}
)

select
    p.cod_pais,
    p.pais,
    o.anio,
    round(max(o.valor) filter (where o.flujo = 'DF_TUD'), 1) as afiliacion_sindical_pct,
    round(max(o.valor) filter (where o.flujo = 'DF_CBC'), 1) as cobertura_convenios_pct,
    p.cod_pais || '-' || o.anio as clave
from o
inner join {{ ref('paises_iso') }} as p on p.iso3 = o.iso3
group by p.cod_pais, p.pais, o.anio
