-- Estudiantes universitarios matriculados y egresados por curso, territorio (España y
-- comunidad de la universidad), nivel académico, tipo de universidad, sexo y rama, desde
-- 1985-86 (SIIU, series del Sistema Universitario Español).
-- anio = año del final del curso (2024-2025 -> 2025).
-- Las universidades del Estado (UNED, UIMP) cuentan en España pero no en ninguna comunidad.
-- matriculados_por_1000_jovenes = matriculados / población de 18 a 24 años a 1 de enero del
-- año del final del curso (Eurostat) * 1.000. Es una ratio, no una tasa de escolarización:
-- hay estudiantes de todas las edades y estudian en otra comunidad.
with r as (
    select
        curso,
        cast(anio as integer) as anio,
        cod_ccaa,
        nivel_academico,
        tipo_universidad,
        sexo,
        rama,
        sum(estudiantes) filter (where medida = 'matriculados') as matriculados,
        sum(estudiantes) filter (where medida = 'egresados') as egresados
    from {{ source('raw_universidad', 'universidad_siiu_estudiantes') }}
    where cod_ccaa not in ('EST', 'ND')
    group by all
)

select
    r.curso,
    r.anio,
    case when r.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    r.cod_ccaa as cod,
    t.nombre,
    case when r.nivel_academico = '1º y 2º ciclo' then 'Licenciaturas y diplomaturas'
         else r.nivel_academico end as nivel_academico,
    r.tipo_universidad,
    r.sexo,
    r.rama,
    cast(r.matriculados as bigint) as matriculados,
    cast(r.egresados as bigint) as egresados,
    p.poblacion_18_24,
    round(r.matriculados / p.poblacion_18_24 * 1000, 1) as matriculados_por_1000_jovenes
from r
join {{ ref('territorios') }} t
  on t.cod = r.cod_ccaa and t.nivel = case when r.cod_ccaa = '00' then 'pais' else 'ccaa' end
left join {{ ref('stg_universidad_poblacion_18_24') }} p
  on p.cod = r.cod_ccaa and p.anio = r.anio
where r.matriculados is not null or r.egresados is not null
