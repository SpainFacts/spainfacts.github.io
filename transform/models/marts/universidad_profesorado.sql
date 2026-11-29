-- Personal docente e investigador (PDI) de los centros propios de las universidades públicas
-- por curso, categoría, sexo y grupo de edad, cursos 2015-16 a 2024-25 (SIIU, Estadística de
-- Personal de las Universidades). Personas (no equivalentes a tiempo completo).
-- grupo: Total, Funcionarios, Contratados o Eméritos; es_total_grupo marca las filas de
-- totales (Todas las categorías, Total Funcionarios, Total Contratados, Total Profesor
-- Emérito) para no sumarlas con sus categorías.
-- pct_categoria = personas / total de la misma categoría, sexo y curso (todas las edades) * 100.
with r as (
    select
        curso,
        cast(anio as integer) as anio,
        case when categoria = 'Todas las categorias' then 'Todas las categorías' else categoria end as categoria,
        sexo,
        grupo_edad,
        personas
    from {{ source('raw_universidad', 'universidad_siiu_pdi') }}
)

select
    curso,
    anio,
    categoria,
    case when categoria = 'Todas las categorías' then 'Total'
         when categoria like 'Funcionario%' or categoria = 'Total Funcionarios' then 'Funcionarios'
         when categoria like 'Contratado%' or categoria = 'Total Contratados' then 'Contratados'
         else 'Eméritos' end as grupo,
    categoria in ('Todas las categorías', 'Total Funcionarios', 'Total Contratados', 'Total Profesor Emérito') as es_total_grupo,
    sexo,
    grupo_edad,
    cast(personas as integer) as personas,
    round(personas / nullif(max(personas) filter (where grupo_edad = 'Total')
        over (partition by anio, categoria, sexo), 0) * 100, 1) as pct_categoria
from r
