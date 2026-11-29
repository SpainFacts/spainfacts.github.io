-- Captación de agua dulce (superficial y subterránea) por sector, país y año (Eurostat
-- env_wat_abs): hectómetros cúbicos (millones de m³), m³ por habitante (cifra de Eurostat) y
-- % del total captado. Los sectores no suman el total en todos los países (no todos
-- informan de todos los usos).
with base as (
    select r.anio, p.cod_pais, p.pais, r.sector, r.unidad, r.valor
    from {{ source('raw_residuos', 'residuos_eurostat_agua_captacion') }} r
    join {{ ref('paises_iso') }} p on p.eurostat = r.geo
    where r.valor is not null
),

ancho as (
    select cod_pais, pais, anio, sector,
        max(valor) filter (where unidad = 'MIO_M3') as hm3,
        max(valor) filter (where unidad = 'M3_HAB') as m3_hab
    from base
    group by cod_pais, pais, anio, sector
)

select
    a.cod_pais,
    a.pais,
    a.anio,
    a.sector as cod_sector,
    case a.sector
        when 'ABST' then 'Total'
        when 'ABS_AGR' then 'Agricultura'
        when 'ABS_PWS' then 'Abastecimiento público'
        when 'ABS_IND' then 'Industria'
        when 'ABS_ELC_CL' then 'Refrigeración de centrales eléctricas'
        when 'ABS_SER' then 'Servicios'
    end as sector,
    case a.sector when 'ABST' then 0 when 'ABS_AGR' then 1 when 'ABS_PWS' then 2 when 'ABS_IND' then 3
        when 'ABS_ELC_CL' then 4 else 5 end as orden,
    a.hm3,
    a.m3_hab,
    round(100.0 * a.hm3 / nullif(t.hm3, 0), 1) as cuota_pct
from ancho a
left join ancho t on t.cod_pais = a.cod_pais and t.anio = a.anio and t.sector = 'ABST'
