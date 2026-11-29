-- Fumadores diarios y obesidad por nivel de estudios, sexo y edad en las encuestas de salud del
-- INE (2009-2023). Los niveles de 2009 y 2011 (siete categorías) se agrupan en los tres que usa
-- el INE desde 2014: básico e inferior (hasta la ESO o equivalente), intermedio (bachillerato y
-- FP de grado medio) y superior (FP de grado superior y universidad). Porcentaje sobre la
-- población con respuesta. La edad 25-64 solo existe desde 2011; 2009 solo tiene el total.
with agg as (
    select
        edicion, encuesta, indicador, sexo, edad, nivel_estudios,
        sum(miles) filter (where categoria = 'total') as total,
        sum(miles) filter (where categoria = 'no_consta') as no_consta,
        sum(miles) filter (where categoria = 'fumador_diario') as fumador_diario,
        sum(miles) filter (where categoria = 'obesidad') as obesidad
    from {{ ref('stg_habitos_ine') }}
    where corte = 'estudios' and nivel_estudios <> 'No consta'
      and edad in ('Total', '25 a 64')
    group by edicion, encuesta, indicador, sexo, edad, nivel_estudios
)

select
    cast(edicion as integer) as anio,
    encuesta,
    sexo,
    case edad when 'Total' then 'Total' else 'De 25 a 64 años' end as edad,
    nivel_estudios,
    case nivel_estudios when 'Total' then 0 when 'Básico e inferior' then 1 when 'Intermedio' then 2 else 3 end as estudios_orden,
    round(max(100.0 * fumador_diario / (total - coalesce(no_consta, 0))) filter (where indicador = 'tabaco'), 2) as fumadores_diarios_pct,
    round(max(100.0 * obesidad / (total - coalesce(no_consta, 0))) filter (where indicador = 'imc'), 2) as obesidad_pct
from agg
group by edicion, encuesta, sexo, edad, nivel_estudios
