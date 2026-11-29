-- Balanza de pagos y posición exterior por país y año, en % del PIB.
--   Eurostat bop_gdp6_q (anual, sin desestacionalizar, frente al resto del mundo):
--     cuenta_corriente_pct_pib (CA), cuenta_capital_pct_pib (KA, sobre todo fondos
--     europeos de capital), capacidad_financiacion_pct_pib (CKA = CA + KA: lo que la
--     economía presta (+) o pide (-) al resto del mundo), bienes, servicios, renta
--     primaria (intereses, dividendos, salarios) y secundaria (remesas, transferencias
--     a la UE...). Desde 1991 para España.
--   Eurostat tipsii10: posicion_inversion_neta_pct_pib, activos menos pasivos
--     financieros frente al resto del mundo (negativa = deudora). Desde 1995.
--   Banco Mundial BX.KLT.DINV.WD.GD.ZS: ied_entrada_pct_pib, entrada neta de
--     inversión extranjera directa (pasivos). Desde 1970.
with bop as (
    select
        anio, geo,
        max(pct_pib) filter (where partida = 'CA') as cuenta_corriente_pct_pib,
        max(pct_pib) filter (where partida = 'KA') as cuenta_capital_pct_pib,
        max(pct_pib) filter (where partida = 'CKA') as capacidad_financiacion_pct_pib,
        max(pct_pib) filter (where partida = 'G') as bienes_pct_pib,
        max(pct_pib) filter (where partida = 'S') as servicios_pct_pib,
        max(pct_pib) filter (where partida = 'IN1') as renta_primaria_pct_pib,
        max(pct_pib) filter (where partida = 'IN2') as renta_secundaria_pct_pib
    from {{ source('raw_exterior', 'exterior_eurostat_balanza') }}
    group by 1, 2
),

eurostat as (
    select coalesce(b.anio, i.anio) as anio, p.cod_pais, b.* exclude (anio, geo),
           i.pct_pib as posicion_inversion_neta_pct_pib
    from bop b
    full outer join {{ source('raw_exterior', 'exterior_eurostat_piin') }} i on i.geo = b.geo and i.anio = b.anio
    join {{ ref('paises_iso') }} p on p.eurostat = coalesce(b.geo, i.geo)
),

bm as (
    select b.anio, p.cod_pais, b.pct_pib as ied_entrada_pct_pib
    from {{ source('raw_exterior', 'exterior_bm_ied') }} b
    join {{ ref('paises_iso') }} p on p.iso3 = b.iso3
)

select
    coalesce(e.anio, m.anio) as anio,
    coalesce(e.cod_pais, m.cod_pais) as cod_pais,
    p.pais,
    e.cuenta_corriente_pct_pib,
    e.cuenta_capital_pct_pib,
    e.capacidad_financiacion_pct_pib,
    e.bienes_pct_pib,
    e.servicios_pct_pib,
    e.renta_primaria_pct_pib,
    e.renta_secundaria_pct_pib,
    e.posicion_inversion_neta_pct_pib,
    m.ied_entrada_pct_pib
from eurostat e
full outer join bm m on m.cod_pais = e.cod_pais and m.anio = e.anio
join {{ ref('paises_iso') }} p on p.cod_pais = coalesce(e.cod_pais, m.cod_pais)
order by 2, 1
