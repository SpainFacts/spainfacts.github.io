-- Población reclusa a 31 de diciembre por situación procesal-penal y sexo, España, 2006-2023
-- (Secretaría General de Instituciones Penitenciarias).
-- Trampas del libro anual: la fila «Totales» de 2010 está mal (no suma sus componentes) y la hoja
-- de 2011 repite los datos de 2012. Por eso el total se recalcula sumando las situaciones y solo se
-- publican los años en que esa suma coincide (±1 %) con el total de la distribución por comunidades.
-- «Penados con preventivas» (penados que además tienen alguna causa pendiente) se separa desde 2012;
-- antes iba en «Otras».
with r as (
    select
        cast(anio as integer) as anio,
        case
            when lower(situacion) like 'preventiv%' then 'Preventivos'
            when lower(situacion) like 'penados con%' then 'Penados con preventivas'
            when lower(situacion) like 'penad%' then 'Penados'
            when lower(situacion) like 'medida%' then 'Medidas de seguridad'
            when lower(situacion) like 'total%' then 'Total'
            else 'Otras'
        end as situacion,
        sum(hombres) as hombres, sum(mujeres) as mujeres, sum(total) as presos
    from {{ source('raw_justicia', 'justicia_sgip_situacion') }}
    group by 1, 2
),

componentes as (
    select * from r where situacion <> 'Total'
),

tot as (
    select anio, sum(presos) as total, sum(hombres) as hombres, sum(mujeres) as mujeres
    from componentes group by 1
),

ccaa as (
    select cast(anio as integer) as anio, max(total) as total_ccaa
    from {{ source('raw_justicia', 'justicia_sgip_ccaa') }}
    where nivel = 'pais'
    group by 1
),

validos as (
    select t.* from tot t join ccaa c using (anio)
    where abs(t.total - c.total_ccaa) <= 0.01 * c.total_ccaa
),

todo as (
    select anio, situacion, hombres, mujeres, presos from componentes
    union all
    select anio, 'Total', hombres, mujeres, total from tot
)

select
    x.anio,
    x.situacion,
    case x.situacion when 'Preventivos' then 1 when 'Penados' then 2 when 'Penados con preventivas' then 3
        when 'Medidas de seguridad' then 4 when 'Otras' then 5 else 9 end as orden,
    cast(x.presos as bigint) as presos,
    cast(x.hombres as bigint) as hombres,
    cast(x.mujeres as bigint) as mujeres,
    100.0 * x.presos / nullif(v.total, 0) as pct_del_total
from todo x
join validos v using (anio)
order by x.anio, orden
