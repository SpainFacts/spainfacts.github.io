-- Precio de la electricidad para hogares e industria en Europa, semestral desde 2007
-- (Eurostat):
--   consumidor 'Hogares': nrg_pc_204, banda DC (2.500-4.999 kWh al año, el consumo
--     medio de un hogar);
--   consumidor 'Industria': nrg_pc_205, banda ID (2.000-19.999 MWh al año, una
--     industria mediana).
--   impuestos: 'Sin impuestos' (X_TAX), 'Sin IVA ni impuestos recuperables' (X_VAT) y
--     'Con todos los impuestos' (I_TAX). Para la industria la cifra relevante es la
--     X_VAT (el IVA se recupera); para los hogares, la I_TAX.
--   eur_kwh (euros corrientes), eur_kwh_real (euros constantes de anio_base con el
--   IPCA anual de cada país, ref('deflactor_paises'); NULL si aún no hay IPCA del año)
--   y pps_kwh (estándar de poder adquisitivo: descuenta el nivel de precios de cada
--   país, sin deflactar).
with p as (
    select
        case dataset when 'nrg_pc_204' then 'Hogares' else 'Industria' end as consumidor,
        banda,
        geo,
        semestre,
        case impuestos
            when 'X_TAX' then 'Sin impuestos'
            when 'X_VAT' then 'Sin IVA ni impuestos recuperables'
            when 'I_TAX' then 'Con todos los impuestos'
        end as impuestos,
        max(valor_kwh) filter (where moneda = 'EUR') as eur_kwh,
        max(valor_kwh) filter (where moneda = 'PPS') as pps_kwh
    from {{ source('raw_luz', 'luz_eurostat_precios') }}
    where moneda in ('EUR', 'PPS')
    group by all
)

select
    make_date(cast(left(p.semestre, 4) as integer), case when right(p.semestre, 1) = '1' then 1 else 7 end, 1) as fecha,
    cast(left(p.semestre, 4) as integer) as anio,
    p.semestre,
    p.consumidor,
    p.banda,
    p.impuestos,
    i.cod_pais,
    i.pais,
    p.eur_kwh,
    p.eur_kwh * d.factor as eur_kwh_real,
    p.pps_kwh,
    d.anio_base
from p
join {{ ref('paises_iso') }} i on i.eurostat = p.geo
left join {{ ref('deflactor_paises') }} d on d.cod_pais = i.cod_pais and d.anio = cast(left(p.semestre, 4) as integer)
where p.eur_kwh is not null or p.pps_kwh is not null
