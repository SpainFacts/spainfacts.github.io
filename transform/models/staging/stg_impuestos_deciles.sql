-- Deciles y cuantiles altos del IRPF (AEAT, DistribucionesIRPF.xlsx) con el territorio en
-- código INE. Solo régimen común: no hay País Vasco ni Navarra. La AEAT escribe Murcia de dos
-- maneras según el año; se normalizan los nombres quitando tildes y paréntesis.
with base as (
    select
        cast(anio as integer) as anio,
        ambito,
        comunidad,
        regexp_replace(lower(strip_accents(comunidad)), '[^a-z]', '', 'g') as clave,
        cuantil,
        limite_eur,
        declarantes,
        rendimientos_eur,
        rend_trabajo_eur,
        rend_capital_mobiliario_eur,
        rend_capital_inmobiliario_eur,
        rend_actividades_eur,
        ganancias_patrimoniales_eur,
        rend_imputados_eur,
        cuota_eur
    from {{ source('raw_impuestos', 'impuestos_aeat_deciles') }}
    where anio is not null
),

cod as (
    select
        *,
        case
            when ambito = 'Nacional' then '00'
            when clave like 'andaluc%' then '01'
            when clave like 'aragon%' then '02'
            when clave like 'asturias%' then '03'
            when clave like 'balears%' then '04'
            when clave like 'canarias%' then '05'
            when clave like 'cantabria%' then '06'
            when clave like 'castillayleon%' then '07'
            when clave like 'castillalamancha%' then '08'
            when clave like 'catalu%' then '09'
            when clave like 'comunitatvalenciana%' then '10'
            when clave like 'extremadura%' then '11'
            when clave like 'galicia%' then '12'
            when clave like 'madrid%' then '13'
            when clave like 'murcia%' then '14'
            when clave like 'rioja%' then '17'
            when clave like 'ceuta%' then '18'
            when clave like 'melilla%' then '19'
        end as cod
    from base
)

select
    c.anio,
    case when c.cod = '00' then 'pais' else 'ccaa' end as nivel,
    c.cod,
    t.nombre,
    c.cuantil,
    c.limite_eur,
    c.declarantes,
    c.rendimientos_eur,
    c.rend_trabajo_eur,
    c.rend_capital_mobiliario_eur,
    c.rend_capital_inmobiliario_eur,
    c.rend_actividades_eur,
    c.ganancias_patrimoniales_eur,
    c.rend_imputados_eur,
    c.cuota_eur
from cod c
join {{ ref('territorios') }} t
  on t.cod = c.cod and t.nivel = case when c.cod = '00' then 'pais' else 'ccaa' end
where c.cod is not null
