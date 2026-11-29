-- Internacionalización de la universidad española por curso (SIIU): estudiantes extranjeros
-- matriculados por zona de nacionalidad y nivel (desde 2015-16) y estudiantes de programas
-- de movilidad (Erasmus y otros) entrantes y salientes por zona (desde 2015-16).
-- anio = año del final del curso. pct_matriculados = estudiantes / matriculados en el mismo
-- curso y nivel en todo el sistema * 100 (nivel Total de movilidad entrante: todos los
-- matriculados; «Grado y 1.º y 2.º ciclo»: grado más licenciaturas y diplomaturas).
with r as (
    select
        curso,
        cast(anio as integer) as anio,
        indicador,
        zona,
        case when nivel_academico = 'Grado y 1º y 2º ciclo' then 'Grado' else nivel_academico end as nivel_academico,
        estudiantes
    from {{ source('raw_universidad', 'universidad_siiu_internacional') }}
),

m as (
    select
        anio,
        case when nivel_academico = 'Licenciaturas y diplomaturas' then 'Grado' else nivel_academico end as nivel_academico,
        sum(matriculados) as matriculados
    from {{ ref('universidad_estudiantes') }}
    where nivel = 'pais' and tipo_universidad = 'Total' and sexo = 'Ambos sexos' and rama = 'Total'
    group by all
)

select
    r.curso,
    r.anio,
    r.indicador,
    r.zona,
    r.nivel_academico,
    cast(r.estudiantes as integer) as estudiantes,
    round(r.estudiantes / nullif(m.matriculados, 0) * 100, 2) as pct_matriculados
from r
left join m on m.anio = r.anio and m.nivel_academico = r.nivel_academico
