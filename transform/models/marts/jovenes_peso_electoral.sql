-- Peso de cada generación entre los adultos de 20 años o más, a 1 de enero (INE).
--   serie 'Españoles': población de nacionalidad española (Estadística continua de
--     población, tabla 59585), aproximación al censo electoral de las generales (que
--     además incluye a los españoles residentes en el extranjero, CERA, y no a los
--     residentes extranjeros).
--   serie 'Residentes': toda la población residente, misma tabla.
--   serie 'Residentes (proyección)': Proyecciones de población del INE (tabla 36643),
--     sin nacionalidad.
-- Se parte de 20 años porque la tabla con nacionalidad solo da grupos quinquenales y el de
-- 15-19 mezcla menores y mayores de edad: «jóvenes» = 20 a 29 años.
with hist as (
    select
        anio,
        case d2 when 'Española' then 'Españoles' else 'Residentes' end as serie,
        cast(regexp_extract(d3, '(\d+)', 1) as integer) as edad,
        valor
    from {{ ref('stg_jovenes_ine') }}
    where tabla = '59585'
      and d1 = 'Total Nacional'
      and d2 in ('Total', 'Española')
      and d4 = 'Total'
      and d3 <> 'Todas las edades'
      and month(fecha) = 1
),

proy as (
    select
        anio,
        'Residentes (proyección)' as serie,
        cast(regexp_extract(d5, '(\d+)', 1) as integer) as edad,
        valor
    from {{ ref('stg_jovenes_ine') }}
    where tabla = '36643'
      and d1 = 'Total'
      and d5 <> 'Todas las edades'
      and month(fecha) = 1
      and anio > (select max(anio) from hist)
),

todo as (
    select * from hist
    union all
    select * from proy
),

grupos as (
    select
        anio,
        serie,
        case
            when edad between 20 and 29 then '20 a 29 años'
            when edad between 30 and 44 then '30 a 44 años'
            when edad between 45 and 64 then '45 a 64 años'
            when edad >= 65 then '65 años o más'
        end as grupo_edad,
        case
            when edad between 20 and 29 then 1
            when edad between 30 and 44 then 2
            when edad between 45 and 64 then 3
            when edad >= 65 then 4
        end as edad_orden,
        sum(valor) as poblacion
    from todo
    where edad >= 20
    group by 1, 2, 3, 4
)

select
    anio,
    serie,
    serie = 'Residentes (proyección)' as es_proyeccion,
    grupo_edad,
    edad_orden,
    cast(round(poblacion) as bigint) as poblacion,
    100 * poblacion / sum(poblacion) over (partition by anio, serie) as cuota_pct
from grupos
order by serie, anio, edad_orden
