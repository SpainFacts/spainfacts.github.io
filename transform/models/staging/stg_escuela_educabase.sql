-- EDUCAbase en formato largo, limpio: curso «AAAA-AA», año de fin de curso, avance,
-- titularidad, sexo y curso normalizados. Las series de gasto son anuales (anio = periodo).
with base as (
    select
        tabla,
        indicador,
        territorio,
        cod_ccaa,
        trim(periodo) as periodo,
        upper(coalesce(titularidad, '')) as tit,
        upper(coalesce(sexo, 'AMBOS SEXOS')) as sx,
        upper(coalesce(curso, '')) as cur,
        cobertura,
        valor
    from {{ source('raw_escuela', 'escuela_educabase') }}
)

select
    tabla,
    indicador,
    territorio,
    cod_ccaa,
    case when regexp_matches(periodo, '^\d{4}$') then null
         else left(periodo, 4) || '-' || right(cast(cast(left(periodo, 4) as integer) + 1 as varchar), 2)
    end as curso,
    case when regexp_matches(periodo, '^\d{4}$') then cast(periodo as integer)
         else cast(left(periodo, 4) as integer) + 1
    end as anio,
    periodo like '%(*)%' as es_avance,
    case
        when tit in ('', 'TODOS LOS CENTROS', 'TOTAL') then 'Todos'
        when tit like '%NO CONCERTAD%' then 'Privada no concertada'
        when tit like '%CONCERTAD%' then 'Privada concertada'
        when tit like '%PRIVAD%' then 'Privada'
        when tit like '%BLIC%' then 'Pública'
    end as titularidad,
    case when sx like 'AMBOS%' then 'Total' when sx like 'HOMBRE%' then 'Hombres' when sx like 'MUJER%' then 'Mujeres' end as sexo,
    case
        when cur = '' or cur like 'TODOS%' then 'Todos'
        when cur = 'PRIMERO' then '1.º'
        when cur = 'SEGUNDO' then '2.º'
        when cur = 'TERCERO' then '3.º'
        when cur = 'CUARTO' then '4.º'
        when cur = 'QUINTO' then '5.º'
        when cur = 'SEXTO' then '6.º'
    end as curso_grado,
    cobertura,
    valor
from base
