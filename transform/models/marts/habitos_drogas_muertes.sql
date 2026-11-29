-- Defunciones por reacción aguda tras el consumo de sustancias psicoactivas en España, 1983-2023
-- (OEDA, Ministerio de Sanidad), con la tasa por 100.000 habitantes. Fuente «Estimación nacional»
-- (estimación del OEDA para toda España a partir de su Registro Específico de Mortalidad y del
-- registro del INE) y «Registro General de Mortalidad (INE)» (CIE-10 F11, F12, F14-F16, F19, X42,
-- X44, X62, Y12; desde 1999). La definición del registro del OEDA cambió en 1996, 2003 y 2020
-- (edades y sustancias incluidas). Población: mother.poblacion_paises (España).
with d as (
    select
        cast(anio as integer) as anio,
        case
            when categoria = 'Estimación nacional' then 'Estimación nacional (OEDA)'
            when categoria like 'Registro General%' then 'Registro de defunciones del INE'
        end as fuente,
        valor as defunciones
    from {{ source('raw_habitos', 'habitos_oeda') }}
    where tabla = '2.3.1' and valor is not null
)

select
    d.anio,
    d.fuente,
    cast(d.defunciones as integer) as defunciones,
    round(100000.0 * d.defunciones / p.poblacion, 3) as defunciones_por_100k_hab
from d
left join {{ ref('poblacion_paises') }} p on p.cod_pais = 'ES' and p.anio = d.anio
where d.fuente is not null
