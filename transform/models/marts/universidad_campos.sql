-- Matriculados y egresados de grado (y licenciaturas, diplomaturas e ingenierías anteriores)
-- por campo de estudio CINE-F 2013 de 6 cifras y sexo, España, desde 1985-86 (SIIU).
-- Ámbito = las 2 primeras cifras del campo (nombres del SIIU). es_stem: ámbitos 05 Ciencias,
-- 06 Informática y 07 Ingeniería, industria y construcción (definición habitual de Eurostat).
with r as (
    select
        curso,
        cast(anio as integer) as anio,
        campo,
        sexo,
        sum(estudiantes) filter (where medida = 'matriculados') as matriculados,
        sum(estudiantes) filter (where medida = 'egresados') as egresados
    from {{ source('raw_universidad', 'universidad_siiu_campos') }}
    where campo <> 'Total'
    group by all
),

ambitos as (
    select distinct left(campo, 2) as cod_ambito, regexp_replace(trim(substr(campo, 6)), '\s+', ' ', 'g') as ambito
    from {{ source('raw_universidad', 'universidad_siiu_insercion') }}
    where regexp_matches(campo, '^\d\d - ')
)

select
    r.curso,
    r.anio,
    left(r.campo, 6) as cod_campo,
    trim(substr(r.campo, 10)) as campo,
    left(r.campo, 2) as cod_ambito,
    case when left(r.campo, 2) = '99' then 'No consta' else a.ambito end as ambito,
    left(r.campo, 2) in ('05', '06', '07') as es_stem,
    r.sexo,
    cast(r.matriculados as bigint) as matriculados,
    cast(r.egresados as bigint) as egresados
from r
left join ambitos a on a.cod_ambito = left(r.campo, 2)
