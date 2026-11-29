-- Residuos generados por actividad económica y hogares, por país y año (Eurostat
-- env_wasgen, todas las categorías de residuo, bienal desde 2004): total y peligrosos, en
-- kg por habitante (cifra de Eurostat) y toneladas.
with base as (
    select r.anio, p.cod_pais, p.pais, r.rama, r.peligrosidad, r.unidad, r.valor
    from {{ source('raw_residuos', 'residuos_eurostat_generacion') }} r
    join {{ ref('paises_iso') }} p on p.eurostat = r.geo
    where r.valor is not null
)

select
    cod_pais,
    pais,
    anio,
    rama as cod_actividad,
    case rama
        when 'TOTAL_HH' then 'Total (actividades y hogares)'
        when 'A' then 'Agricultura, ganadería y pesca'
        when 'B' then 'Minería'
        when 'C' then 'Industria manufacturera'
        when 'D' then 'Energía'
        when 'E' then 'Agua, saneamiento y gestión de residuos'
        when 'F' then 'Construcción'
        when 'G-U_X_G4677' then 'Servicios'
        when 'EP_HH' then 'Hogares'
    end as actividad,
    case rama when 'TOTAL_HH' then 0 when 'F' then 1 when 'B' then 2 when 'C' then 3 when 'E' then 4
        when 'EP_HH' then 5 when 'G-U_X_G4677' then 6 when 'D' then 7 when 'A' then 8 end as orden,
    max(valor) filter (where peligrosidad = 'HAZ_NHAZ' and unidad = 'KG_HAB') as total_kg_hab,
    max(valor) filter (where peligrosidad = 'HAZ' and unidad = 'KG_HAB') as peligrosos_kg_hab,
    max(valor) filter (where peligrosidad = 'HAZ_NHAZ' and unidad = 'T') as total_t,
    max(valor) filter (where peligrosidad = 'HAZ' and unidad = 'T') as peligrosos_t
from base
group by cod_pais, pais, anio, rama
having max(valor) filter (where peligrosidad = 'HAZ_NHAZ' and unidad = 'KG_HAB') is not null
