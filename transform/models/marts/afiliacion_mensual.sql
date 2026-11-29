-- Afiliados medios a la Seguridad Social en España mes a mes: total desde enero de 2001 y
-- por gran sector (agricultura, industria, construcción, servicios) desde enero de 2022,
-- con la serie desestacionalizada que publica la Seguridad Social.
--   afiliados: afiliados medios del mes (media de los días del mes), incluidos los cuidadores
--     no profesionales. Total: serie por regímenes (raw.ss_afiliados_regimen, total del sistema).
--     Sectores: hoja Medias_afi_desest de los libros anuales (raw.afiliacion_desest).
--   afiliados_desest: serie desestacionalizada (suma de asalariados y no asalariados de cada
--     sector; el total es la suma de los cuatro sectores). Solo desde 2022. Cada libro trae los
--     meses de su año y la Seguridad Social no republica los años pasados: la serie no es una
--     única estimación revisada.
--   variacion_mensual_desest: afiliados desestacionalizados frente al mes anterior.
--   variacion_interanual / _pct: afiliados frente al mismo mes del año anterior.
--   afiliados_por_100_16_64 (solo Total): afiliados por cada 100 habitantes de 16 a 64 años
--     (INE, población a 1 de enero; para los años sin publicar, la última).
with total as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        'Total' as sector,
        afiliados
    from {{ source('raw_pensiones', 'ss_afiliados_regimen') }}
    where regimen = 'Total'
),

sectores_raw as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        case
            when sector ilike 'agricultura%' then 'Agricultura'
            when sector ilike 'industria%' then 'Industria'
            when sector ilike 'construcci%' then 'Construcción'
            when sector ilike 'servicios%' then 'Servicios'
        end as sector,
        afiliados,
        afiliados_desest
    from {{ source('raw_afiliacion', 'afiliacion_desest') }}
),

sectores as (
    select fecha, sector, sum(afiliados) as afiliados, sum(afiliados_desest) as afiliados_desest
    from sectores_raw
    where sector is not null
    group by fecha, sector
),

desest_total as (
    select fecha, sum(afiliados) as afiliados, sum(afiliados_desest) as afiliados_desest
    from sectores
    group by fecha
    having count(*) = 4
),

-- el total sale de la serie por regímenes; los meses que esa serie aún no trae (se carga en
-- otra ingesta) se completan con la suma de los cuatro sectores, que es el mismo total
todo as (
    select t.fecha, t.sector, t.afiliados, d.afiliados_desest
    from total t
    left join desest_total d using (fecha)
    union all
    select d.fecha, 'Total', d.afiliados, d.afiliados_desest
    from desest_total d
    where d.fecha > (select max(fecha) from total)
    union all
    select fecha, sector, afiliados, afiliados_desest from sectores
),

pob as (
    select cast(anio as integer) as anio, sum(poblacion) as poblacion_16_64
    from {{ source('raw', 'ine_poblacion_provincias') }}
    where sexo = 'Total' and edad between 16 and 64 and cod_prov is not null
    group by 1
)

select
    t.fecha,
    year(t.fecha) as anio,
    month(t.fecha) as mes,
    t.sector,
    t.afiliados,
    t.afiliados_desest,
    t.afiliados_desest - lag(t.afiliados_desest) over w as variacion_mensual_desest,
    t.afiliados - lag(t.afiliados, 12) over w as variacion_interanual,
    100.0 * (t.afiliados / lag(t.afiliados, 12) over w - 1) as variacion_interanual_pct,
    case when t.sector = 'Total' then 100.0 * t.afiliados / p.poblacion_16_64 end as afiliados_por_100_16_64
from todo t
left join pob p
    on p.anio = greatest(least(year(t.fecha), (select max(anio) from pob)), (select min(anio) from pob))
window w as (partition by t.sector order by t.fecha)
order by t.sector, t.fecha
