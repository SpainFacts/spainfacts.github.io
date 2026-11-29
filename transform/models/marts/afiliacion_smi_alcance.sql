-- Cuántos trabajadores cobran en torno al salario mínimo: % de trabajadores según su ganancia
-- bruta anual en múltiplos del SMI (INE, Encuesta Anual de Estructura Salarial, tabla 28182),
-- por sexo y jornada, desde 2008.
--   tramo: 'De 0 a 1 SMI', 'De 1 a 2 SMI', ..., 'Más de 8 SMI'; orden: 1-9.
--   jornada: 'Total' o 'Tiempo completo' (la tabla no trae tiempo parcial).
--   trabajadores_pct: % del total de trabajadores de ese sexo y jornada.
-- La ganancia es anual: quien trabajó solo una parte del año o a tiempo parcial puede ganar menos
-- de un SMI anual sin cobrar por debajo del mínimo por hora.
with base as (
    select
        cast(anyo as integer) as anio,
        split_part(serie, '. ', 1) as sexo,
        split_part(serie, '. ', 2) as jornada_ine,
        split_part(serie, '. ', 4) as tramo,
        valor
    from {{ source('raw_afiliacion', 'afiliacion_ine_smi_tramos') }}
    where split_part(serie, '. ', 5) = 'Total Nacional'
      and valor is not null
)

select
    anio,
    sexo,
    case
        when jornada_ine = 'Total' then 'Total'
        when jornada_ine ilike '%completo%' then 'Tiempo completo'
        when jornada_ine ilike '%parcial%' then 'Tiempo parcial'
    end as jornada,
    tramo,
    case
        when tramo ilike 'M_s de 8%' then 9
        else cast(regexp_extract(tramo, 'De (\d+) a', 1) as integer) + 1
    end as orden,
    valor as trabajadores_pct
from base
where tramo <> 'Total de trabajadores'
order by anio, sexo, jornada, orden
