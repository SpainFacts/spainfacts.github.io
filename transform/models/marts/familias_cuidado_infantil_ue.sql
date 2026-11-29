-- Niños en educación o cuidado formal (escuela infantil, colegio, guardería, cuidadoras
-- profesionales) por país de la UE, año y grupo de edad (Eurostat ilc_caindformal, EU-SILC,
-- 2005-), en % de los niños de esa edad, según las horas semanales.
--   cuidado_formal_pct = 1-29 horas + 30 horas o más
with base as (
    select
        cod_pais, pais, anio, age,
        max(valor) filter (where duration = 'H0') as sin_cuidado_formal_pct,
        max(valor) filter (where duration = 'H1-29') as cuidado_1_29h_pct,
        max(valor) filter (where duration = 'H_GE30') as cuidado_30h_mas_pct
    from {{ ref('stg_familias_eurostat') }}
    where dataset = 'ilc_caindformal'
    group by cod_pais, pais, anio, age
)

select
    cod_pais,
    pais,
    anio,
    age as edad_cod,
    case age
        when 'Y_LT3' then 'Menos de 3 años'
        when 'Y3-CSA' then 'De 3 años a la edad de escolarización obligatoria'
        when 'CSA1-Y12' then 'De la escolarización obligatoria a 12 años'
    end as edad,
    sin_cuidado_formal_pct,
    cuidado_1_29h_pct,
    cuidado_30h_mas_pct,
    cuidado_1_29h_pct + cuidado_30h_mas_pct as cuidado_formal_pct
from base
order by cod_pais, anio, edad_cod
