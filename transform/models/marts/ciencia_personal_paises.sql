-- Investigadores por país, sector de ejecución y sexo (Eurostat rd_p_persocc y rd_p_perslf):
-- investigadores en equivalencia a jornada completa (EJC) y en personas, investigadoras en personas,
-- porcentaje de mujeres y investigadores (EJC) por 1.000 ocupados.
with persocc as (
    select
        cast(anio as integer) as anio,
        geo,
        sectperf,
        max(case when unit = 'FTE' and sex = 'T' then valor end) as investigadores_ejc,
        max(case when unit = 'HC' and sex = 'T' then valor end) as investigadores_personas,
        max(case when unit = 'HC' and sex = 'F' then valor end) as investigadoras_personas
    from {{ source('raw_ciencia', 'ciencia_personal') }}
    where dataset = 'rd_p_persocc'
    group by 1, 2, 3
),

perslf as (
    select cast(anio as integer) as anio, geo, sectperf, max(valor) * 10 as investigadores_por_1000_ocupados
    from {{ source('raw_ciencia', 'ciencia_personal') }}
    where dataset = 'rd_p_perslf' and unit = 'PC_EMP_FTE' and sex = 'T'
    group by 1, 2, 3
),

junto as (
    select
        coalesce(a.anio, b.anio) as anio,
        coalesce(a.geo, b.geo) as geo,
        coalesce(a.sectperf, b.sectperf) as sectperf,
        a.investigadores_ejc,
        a.investigadores_personas,
        a.investigadoras_personas,
        b.investigadores_por_1000_ocupados
    from persocc a
    full outer join perslf b on b.anio = a.anio and b.geo = a.geo and b.sectperf = a.sectperf
)

select
    j.anio,
    p.cod_pais,
    p.pais,
    p.es_ue,
    case j.sectperf
        when 'TOTAL' then 'Total'
        when 'BES' then 'Empresas'
        when 'GOV' then 'Administraciones públicas'
        when 'HES' then 'Educación superior'
        when 'PNP' then 'Instituciones sin fines de lucro'
    end as sector,
    j.investigadores_ejc,
    j.investigadores_personas,
    j.investigadoras_personas,
    100.0 * j.investigadoras_personas / nullif(j.investigadores_personas, 0) as mujeres_pct,
    j.investigadores_por_1000_ocupados
from junto j
join {{ ref('stg_ciencia_paises') }} p on p.geo = j.geo
where coalesce(j.investigadores_ejc, j.investigadores_personas, j.investigadores_por_1000_ocupados) is not null
