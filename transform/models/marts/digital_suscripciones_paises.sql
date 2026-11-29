-- Suscripciones de banda ancha por 100 habitantes, fija por tecnología y móvil, y reparto
-- de la fija por tecnología, en España, la UE de la OCDE y otros países (OCDE, Broadband database).
with r as (
    select * from {{ source('raw_digital', 'digital_ocde_suscripciones') }}
    where velocidad = '_Z'
)

select
    p.cod_pais,
    p.pais,
    cast(r.anio as integer) as anio,
    case r.red when 'FBB' then 'Fija' else 'Móvil' end as red,
    r.tecnologia,
    case r.tecnologia
        when '_T' then 'Total'
        when 'FIB' then 'Fibra'
        when 'CAB' then 'Cable'
        when 'DSL' then 'DSL'
        when 'FWA' then 'Inalámbrica fija'
        when 'SAT' then 'Satélite'
        when 'OTH' then 'Otras'
        when '5GS' then '5G'
        when 'VD' then 'Voz y datos'
        when 'DO' then 'Solo datos'
        when 'M2M' then 'Máquinas (M2M)'
        else r.tecnologia
    end as tecnologia_nombre,
    round(max(r.valor) filter (where r.unidad = '100HB'), 2) as suscripciones_por_100_hab,
    round(max(r.valor) filter (where r.unidad = 'PT_SB_FBB'), 2) as cuota_fija_pct
from r
join {{ ref('paises_iso') }} p on (p.iso3 = r.ref_area or (r.ref_area = 'OECD' and p.cod_pais = 'OECD'))
where r.red in ('FBB', 'MBB')
group by p.cod_pais, p.pais, r.anio, r.red, r.tecnologia
