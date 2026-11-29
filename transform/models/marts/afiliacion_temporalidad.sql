-- Temporalidad de los asalariados por sector público y privado (INE, EPA, tablas 65195 y 65196),
-- trimestral desde 2002.
--   sector: 'Público', 'Privado', 'Total' (suma de los dos).
--   sexo: 'Ambos sexos', 'Hombres', 'Mujeres'.
--   asalariados / temporales / indefinidos / fijos_discontinuos: miles de personas.
--   tasa_temporalidad_pct: temporales / asalariados x 100.
--   fijos_discontinuos_pct: indefinidos discontinuos / asalariados x 100 (la EPA los cuenta
--     como indefinidos).
with crudo as (
    select 'Privado' as sector, * from {{ source('raw_afiliacion', 'afiliacion_ine_temp_privado') }}
    union all
    select 'Público', * from {{ source('raw_afiliacion', 'afiliacion_ine_temp_publico') }}
),

base as (
    select
        sector,
        make_date(cast(anyo as integer), (cast(periodo as integer) - 19) * 3 + 1, 1) as fecha,
        split_part(serie, '. ', 3) as sexo,
        split_part(serie, '. ', 4) as tipo,
        valor
    from crudo
    where split_part(serie, '. ', 5) = 'Valor absoluto'
      and cast(periodo as integer) between 19 and 22
      and valor is not null
),

ancho as (
    select
        sector,
        fecha,
        sexo,
        max(valor) filter (where tipo = 'Total') as asalariados,
        max(valor) filter (where tipo = 'Temporal: Total') as temporales,
        max(valor) filter (where tipo = 'De duración indefinida: Total') as indefinidos,
        max(valor) filter (where tipo = 'De duración indefinida: Discontinuo') as fijos_discontinuos
    from base
    group by sector, fecha, sexo
),

con_total as (
    select * from ancho
    union all
    select 'Total', fecha, sexo, sum(asalariados), sum(temporales), sum(indefinidos), sum(fijos_discontinuos)
    from ancho
    group by fecha, sexo
    having count(*) = 2
)

select
    fecha,
    year(fecha) as anio,
    quarter(fecha) as trimestre,
    sector,
    sexo,
    asalariados,
    temporales,
    indefinidos,
    fijos_discontinuos,
    100.0 * temporales / asalariados as tasa_temporalidad_pct,
    100.0 * fijos_discontinuos / asalariados as fijos_discontinuos_pct
from con_total
where asalariados is not null
order by sector, sexo, fecha
