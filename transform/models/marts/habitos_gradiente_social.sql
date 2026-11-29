-- Elaboración propia: gradiente social de los hábitos. Para cada edición de las encuestas de
-- salud del INE, sexo y edad, cociente entre el porcentaje de fumadores diarios (u obesos) con
-- estudios básicos o inferiores y el de los que tienen estudios superiores, y diferencia en
-- puntos. Cociente 1 = sin diferencia social. Método en docs/elaboracion-propia/habitos.md.
with base as (
    select anio, encuesta, sexo, edad, nivel_estudios, 'tabaco' as indicador, fumadores_diarios_pct as pct
    from {{ ref('habitos_factores_estudios') }}
    union all
    select anio, encuesta, sexo, edad, nivel_estudios, 'obesidad', obesidad_pct
    from {{ ref('habitos_factores_estudios') }}
)

select
    anio,
    encuesta,
    sexo,
    edad,
    indicador,
    case indicador when 'tabaco' then 'Fumadores diarios' else 'Obesidad' end as indicador_nombre,
    max(pct) filter (where nivel_estudios = 'Básico e inferior') as basico_pct,
    max(pct) filter (where nivel_estudios = 'Superior') as superior_pct,
    max(pct) filter (where nivel_estudios = 'Total') as total_pct,
    round(max(pct) filter (where nivel_estudios = 'Básico e inferior')
        / nullif(max(pct) filter (where nivel_estudios = 'Superior'), 0), 3) as cociente_basico_superior,
    round(max(pct) filter (where nivel_estudios = 'Básico e inferior')
        - max(pct) filter (where nivel_estudios = 'Superior'), 2) as diferencia_pp
from base
where pct is not null
group by anio, encuesta, sexo, edad, indicador
