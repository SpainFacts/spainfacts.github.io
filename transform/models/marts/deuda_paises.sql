-- Deuda pública e intereses de las administraciones públicas (S13) por país y año
-- desde 1995: España, los países de la UE y la media de la UE-27 (Eurostat).
--   deuda_*: deuda bruta consolidada PDE a 31 de diciembre (gov_10dd_edpt1, GD).
--   intereses_*: intereses pagados en el año (gov_10dd_edpt1, D41PAY).
--   saldo_pib_pct / saldo_primario_pib_pct: capacidad (+) o necesidad (-) de
--     financiación, con y sin intereses (B9 y B9 + D41PAY).
--   intereses_gasto_pct y dias_gasto_intereses (elaboración propia): intereses
--     frente al gasto total de las AAPP (gov_10a_main, TE), ambos en moneda
--     nacional; los días son esa proporción por 365.
--   educacion/sanidad/defensa_pib_pct: gasto de las AAPP por función COFOG
--     (gov_10a_exp), que se publica un año más tarde que la deuda.
--   intereses_frente_educacion_pct (elaboración propia): intereses en % del
--     gasto público en educación.
-- Por habitante: población de Eurostat (poblacion_paises). Euros reales: IPCA de
-- cada país (deflactor_paises). En los países sin euro, los euros son al tipo de
-- cambio de cada año.
with pde as (
    select
        cast(anio as integer) as anio,
        geo,
        max(case when na_item = 'GD' and unidad = 'MIO_EUR' then valor end) as deuda_meur,
        max(case when na_item = 'GD' and unidad = 'PC_GDP' then valor end) as deuda_pib_pct,
        max(case when na_item = 'D41PAY' and unidad = 'MIO_EUR' then valor end) as intereses_meur,
        max(case when na_item = 'D41PAY' and unidad = 'MIO_NAC' then valor end) as intereses_mnac,
        max(case when na_item = 'D41PAY' and unidad = 'PC_GDP' then valor end) as intereses_pib_pct,
        max(case when na_item = 'B9' and unidad = 'PC_GDP' then valor end) as saldo_pib_pct
    from {{ source('raw_deuda', 'deuda_eurostat_pde') }}
    where sector = 'S13'
    group by 1, 2
),

gasto as (
    select cast(anio as integer) as anio, geo, max(case when unidad = 'MIO_NAC' then valor end) as gasto_total_mnac,
        max(case when unidad = 'MIO_EUR' then valor end) as gasto_total_meur
    from {{ source('raw_deuda', 'deuda_eurostat_gasto') }}
    group by 1, 2
),

cofog as (
    select
        cast(anio as integer) as anio,
        geo,
        max(case when cofog = 'GF09' and unidad = 'PC_GDP' then valor end) as educacion_pib_pct,
        max(case when cofog = 'GF07' and unidad = 'PC_GDP' then valor end) as sanidad_pib_pct,
        max(case when cofog = 'GF02' and unidad = 'PC_GDP' then valor end) as defensa_pib_pct
    from {{ source('raw_deuda', 'deuda_eurostat_cofog') }}
    group by 1, 2
)

select
    p.anio,
    i.cod_pais,
    case when i.cod_pais = 'EU27_2020' then 'UE-27' else i.pais end as pais,
    coalesce(i.es_ue, false) as es_ue,
    i.cod_pais = 'EU27_2020' as es_media_ue,
    p.deuda_meur,
    p.deuda_pib_pct,
    p.deuda_meur * 1e6 / pob.poblacion as deuda_eur_hab,
    p.deuda_meur * 1e6 / pob.poblacion * d.factor as deuda_eur_hab_real,
    p.intereses_meur,
    p.intereses_pib_pct,
    p.intereses_meur * 1e6 / pob.poblacion * d.factor as intereses_eur_hab_real,
    p.saldo_pib_pct,
    p.saldo_pib_pct + p.intereses_pib_pct as saldo_primario_pib_pct,
    g.gasto_total_meur,
    100 * p.intereses_mnac / g.gasto_total_mnac as intereses_gasto_pct,
    365 * p.intereses_mnac / g.gasto_total_mnac as dias_gasto_intereses,
    c.educacion_pib_pct,
    c.sanidad_pib_pct,
    c.defensa_pib_pct,
    100 * p.intereses_pib_pct / nullif(c.educacion_pib_pct, 0) as intereses_frente_educacion_pct,
    d.anio_base
from pde p
join {{ ref('paises_iso') }} i on i.eurostat = p.geo
left join gasto g on g.anio = p.anio and g.geo = p.geo
left join cofog c on c.anio = p.anio and c.geo = p.geo
left join {{ ref('poblacion_paises') }} pob on pob.cod_pais = i.cod_pais and pob.anio = p.anio
left join {{ ref('deflactor_paises') }} d on d.cod_pais = i.cod_pais and d.anio = p.anio
where p.deuda_pib_pct is not null
order by i.cod_pais, p.anio
