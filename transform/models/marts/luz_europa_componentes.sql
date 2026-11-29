-- Componentes del precio de la electricidad de los hogares (banda DC, 2.500-4.999 kWh
-- al año) por país y año desde 2017 (Eurostat nrg_pc_204_c), en € por kWh corrientes y
-- constantes (IPCA de cada país, ref('deflactor_paises')).
--   'Energía y suministro' (NRG_SUP), 'Redes' (NETC: transporte y distribución),
--   'Impuestos y cargos' (TAX_FEE_LEV_CHRG: impuestos, tasas y cargos sin el IVA),
--   'IVA' (VAT), y los desgloses de impuestos y las ayudas (allowances, negativas)
--   que publica Eurostat. es_principal marca las cuatro primeras, que suman el precio
--   final (salvo las ayudas).
with c as (
    select geo, anio, componente, max(valor_kwh) as eur_kwh
    from {{ source('raw_luz', 'luz_eurostat_componentes') }}
    where moneda = 'EUR'
    group by all
)

select
    c.anio,
    i.cod_pais,
    i.pais,
    c.componente as cod_componente,
    case c.componente
        when 'NRG_SUP' then 'Energía y suministro'
        when 'NETC' then 'Redes'
        when 'TAX_FEE_LEV_CHRG' then 'Impuestos y cargos (sin IVA)'
        when 'VAT' then 'IVA'
        when 'TAX_RNW' then 'Cargos de renovables'
        when 'TAX_CAP' then 'Cargos de capacidad'
        when 'TAX_ENV' then 'Impuestos ambientales'
        when 'TAX_NUC' then 'Impuestos nucleares'
        when 'OTH' then 'Otros impuestos y cargos'
        when 'TAX_FEE_LEV_CHRG_ALLOW' then 'Ayudas sobre impuestos y cargos'
        when 'TAX_RNW_ALLOW' then 'Ayudas sobre cargos de renovables'
        when 'TAX_CAP_ALLOW' then 'Ayudas sobre cargos de capacidad'
        when 'TAX_ENV_ALLOW' then 'Ayudas sobre impuestos ambientales'
        when 'TAX_NUC_ALLOW' then 'Ayudas sobre impuestos nucleares'
        when 'OTH_ALLOW' then 'Otras ayudas'
        when 'ALLOW_OTH' then 'Otras ayudas'
        else c.componente
    end as componente,
    c.componente in ('NRG_SUP', 'NETC', 'TAX_FEE_LEV_CHRG', 'VAT') as es_principal,
    c.eur_kwh,
    c.eur_kwh * d.factor as eur_kwh_real,
    d.anio_base
from c
join {{ ref('paises_iso') }} i on i.eurostat = c.geo
left join {{ ref('deflactor_paises') }} d on d.cod_pais = i.cod_pais and d.anio = c.anio
