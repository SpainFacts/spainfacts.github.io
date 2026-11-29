-- Médicos y enfermeros colegiados en España por año desde 1966 (INE, Estadística de
-- Profesionales Sanitarios Colegiados, tablas 30719 y 30726), por 100.000 habitantes
-- (padrón del INE, desde 1996), porcentaje de mujeres y enfermeros por médico.
-- Colegiados = todos los inscritos en un colegio profesional (en ejercicio o no).
with s as (
    select
        cast(anio as integer) as anio,
        max(colegiados) filter (where profesion = 'medicos' and sexo = 'Total') as medicos,
        max(colegiados) filter (where profesion = 'medicos' and sexo = 'Mujeres') as medicas,
        max(colegiados) filter (where profesion = 'enfermeros' and sexo = 'Total') as enfermeros
    from {{ source('raw_primaria', 'primaria_colegiados_serie') }}
    group by 1
),

pob as (
    select cast(anio as integer) as anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
)

select
    s.anio,
    s.medicos,
    s.enfermeros,
    100.0 * s.medicas / s.medicos as medicos_mujeres_pct,
    s.enfermeros / s.medicos as enfermeros_por_medico,
    1e5 * s.medicos / p.poblacion as medicos_por_100k_hab,
    1e5 * s.enfermeros / p.poblacion as enfermeros_por_100k_hab
from s
left join pob p on p.anio = s.anio
where s.medicos is not null
order by s.anio
