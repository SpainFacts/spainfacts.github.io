-- Profesorado de enseñanzas de régimen general no universitarias por titularidad del centro,
-- España y comunidades, desde 1990-91: profesores, alumnado, alumnos por profesor, % de
-- profesoras y, desde 2008-09 (cuando existe la tabla anual), % de profesorado de 50 años o
-- más y de menos de 30 sobre el profesorado con edad conocida.
-- Fuente: Ministerio de Educación, EDUCAbase (series de profesorado 03, 06 y 07; alumnado
-- AlumnadoGen 1_01; resultados detallados de cada curso, tabla «por sexo y edad»).
with s as (
    select * from {{ ref('stg_escuela_educabase') }}
    where indicador in ('profesorado', 'profesorado_mujeres_pct', 'alumnos_por_profesor', 'alumnado_regimen_general')
      and cod_ccaa is not null
      and titularidad in ('Todos', 'Pública', 'Privada')
),

series as (
    select
        anio,
        any_value(curso) as curso,
        bool_or(es_avance) as es_avance,
        cod_ccaa as cod,
        titularidad,
        max(valor) filter (where indicador = 'profesorado') as profesores,
        max(valor) filter (where indicador = 'alumnado_regimen_general') as alumnos,
        max(valor) filter (where indicador = 'alumnos_por_profesor') as alumnos_por_profesor,
        max(valor) filter (where indicador = 'profesorado_mujeres_pct') as mujeres_pct
    from s
    group by anio, cod_ccaa, titularidad
),

edad as (
    select
        cast(left(curso, 4) as integer) + 1 as anio,
        cod_ccaa as cod,
        case
            when upper(titularidad) like '%BLIC%' then 'Pública'
            when upper(titularidad) like '%PRIVAD%' then 'Privada'
            else 'Todos'
        end as titularidad,
        sum(profesores) filter (where edad not in ('TOTAL', 'No consta edad')) as con_edad,
        sum(profesores) filter (where edad in ('De 50 a 59', 'De 60 a 64', '65 y más')) as de_50_mas,
        sum(profesores) filter (where edad = 'Menos de 30 años') as menos_30
    from {{ source('raw_escuela', 'escuela_profesorado_edad') }}
    group by 1, 2, 3
)

select
    s.anio,
    s.curso,
    s.es_avance,
    case when s.cod = '00' then 'pais' else 'ccaa' end as nivel,
    s.cod,
    t.nombre,
    s.titularidad,
    s.profesores,
    s.alumnos,
    s.alumnos_por_profesor,
    s.mujeres_pct,
    100.0 * e.de_50_mas / nullif(e.con_edad, 0) as mayores_50_pct,
    100.0 * e.menos_30 / nullif(e.con_edad, 0) as menores_30_pct
from series s
join {{ ref('territorios') }} t
  on t.cod = s.cod and t.nivel = case when s.cod = '00' then 'pais' else 'ccaa' end
left join edad e on e.anio = s.anio and e.cod = s.cod and e.titularidad = s.titularidad
