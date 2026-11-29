-- Ganancia media anual por trabajador de mujeres y hombres en España (INE,
-- Encuesta anual de estructura salarial), total y por ocupación, edad y jornada,
-- en euros corrientes y constantes, y brecha en %.
-- Fuentes: INE tablas 28191 (total nacional, media), 28186 (ocupación CNO-11),
-- 28189 (edad) y 28187 (tipo de jornada).
-- brecha_pct = (hombres − mujeres) / hombres × 100.
-- Euros constantes del año base del deflactor (IPC del INE): real = nominal × factor.
-- Se descartan valores no positivos (algunas celdas de la tabla de edad).
with ine as (
    select * from {{ source('raw_genero', 'genero_ine') }}
    where valor > 0
),
base as (
    select 'Total' as dimension, 'Total' as grupo, anio, sexo, valor
    from ine
    where tabla = '28191' and cod_ccaa = '00' and estadistico = 'Media'
    union all
    select 'Ocupación', grupo, anio, sexo, valor from ine
    where tabla = '28186' and grupo <> 'Todas las ocupaciones'
    union all
    select 'Edad', grupo, anio, sexo, valor from ine
    where tabla = '28189' and grupo <> 'Todas las edades'
    union all
    select 'Jornada', grupo, anio, sexo, valor from ine
    where tabla = '28187' and grupo <> 'Total'
),
ancho as (
    select
        dimension, grupo, anio,
        max(case when sexo = 'Mujeres' then valor end) as mujeres_eur,
        max(case when sexo = 'Hombres' then valor end) as hombres_eur,
        max(case when sexo = 'Total' then valor end) as total_eur
    from base
    group by 1, 2, 3
)
select
    cast(a.anio as integer) as anio,
    a.dimension,
    a.grupo,
    case
        when a.dimension = 'Edad' and a.grupo = 'Menos de 20 años' then 1
        when a.dimension = 'Edad' and a.grupo = '65 y más años' then 99
        when a.dimension = 'Edad' then cast(regexp_extract(a.grupo, '(\d+)', 1) as integer)
        when a.dimension = 'Jornada' and a.grupo = 'Jornada a tiempo completo' then 1
        when a.dimension = 'Jornada' then 2
        else 0
    end as orden,
    a.mujeres_eur,
    a.hombres_eur,
    a.total_eur,
    a.mujeres_eur * d.factor as mujeres_eur_real,
    a.hombres_eur * d.factor as hombres_eur_real,
    a.total_eur * d.factor as total_eur_real,
    100.0 * (a.hombres_eur - a.mujeres_eur) / a.hombres_eur as brecha_pct,
    a.hombres_eur - a.mujeres_eur as diferencia_eur,
    (a.hombres_eur - a.mujeres_eur) * d.factor as diferencia_eur_real,
    d.anio_base
from ancho a
left join {{ ref('deflactor') }} d on d.anio = a.anio
where a.mujeres_eur is not null and a.hombres_eur is not null
