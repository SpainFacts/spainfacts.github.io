-- Afiliados medios a la Seguridad Social por mes y territorio (España, comunidad y provincia,
-- códigos INE) desde enero de 2021, por cada 100 habitantes de 16 a 64 años, con el peso de
-- los autónomos y, desde 2022, de los afiliados extranjeros.
--   afiliados: afiliados medios del mes de todos los regímenes, cuidadores no profesionales
--     incluidos (raw.ss_afiliados_provincia, provincia del centro de trabajo o domicilio de
--     cotización). La suma de provincias puede diferir del total nacional de la serie por
--     regímenes en unos cientos (afiliados sin provincia).
--   autonomos_pct: % de afiliados en el Régimen Especial de Trabajadores Autónomos (con SETA).
--   extranjeros, extranjeros_pct: afiliados de nacionalidad extranjera (UE y resto del mundo)
--     y su % del total (raw.afiliacion_ext_prov; desde enero de 2022).
--   afiliados_por_100_16_64: afiliados / población de 16 a 64 años a 1 de enero x 100 (INE,
--     Estadística Continua de Población; años sin publicar: el último). Mide cuánta gente
--     cotiza donde trabaja frente a la que vive allí: no es una tasa de empleo (hay quien
--     cotiza en una provincia y vive en otra, y quien tiene dos afiliaciones).
--   variacion_interanual_pct: frente al mismo mes del año anterior.
with prov as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        cod_prov,
        sum(afiliados) as afiliados,
        sum(afiliados) filter (where regimen = 'Autónomos') as autonomos
    from {{ source('raw_pensiones', 'ss_afiliados_provincia') }}
    group by 1, 2
),

ext as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        cod_prov,
        sum(afiliados) as extranjeros,
        sum(afiliados) filter (where origen = 'Unión Europea') as extranjeros_ue
    from {{ source('raw_afiliacion', 'afiliacion_ext_prov') }}
    group by 1, 2
),

pob as (
    select cast(anio as integer) as anio, cod_prov, sum(poblacion) as poblacion_16_64
    from {{ source('raw', 'ine_poblacion_provincias') }}
    where sexo = 'Total' and edad between 16 and 64 and cod_prov is not null
    group by 1, 2
),

base as (
    select
        p.fecha,
        p.cod_prov,
        tp.cod_ccaa,
        p.afiliados,
        p.autonomos,
        e.extranjeros,
        e.extranjeros_ue,
        b.poblacion_16_64
    from prov p
    join {{ ref('territorios_provincias') }} tp on tp.cod_prov = p.cod_prov
    left join ext e on e.fecha = p.fecha and e.cod_prov = p.cod_prov
    left join pob b on b.cod_prov = p.cod_prov
        and b.anio = greatest(least(year(p.fecha), (select max(anio) from pob)), (select min(anio) from pob))
),

niveles as (
    select 'provincia' as nivel, cod_prov as cod, fecha, afiliados, autonomos, extranjeros, extranjeros_ue,
        poblacion_16_64
    from base
    union all
    select 'ccaa', cod_ccaa, fecha, sum(afiliados), sum(autonomos), sum(extranjeros), sum(extranjeros_ue),
        sum(poblacion_16_64)
    from base
    group by cod_ccaa, fecha
    union all
    select 'pais', '00', fecha, sum(afiliados), sum(autonomos), sum(extranjeros), sum(extranjeros_ue),
        sum(poblacion_16_64)
    from base
    group by fecha
)

select
    n.nivel,
    n.cod,
    t.nombre,
    n.fecha,
    year(n.fecha) as anio,
    month(n.fecha) as mes,
    n.afiliados,
    100.0 * n.autonomos / n.afiliados as autonomos_pct,
    n.extranjeros,
    n.extranjeros_ue,
    100.0 * n.extranjeros / n.afiliados as extranjeros_pct,
    cast(n.poblacion_16_64 as bigint) as poblacion_16_64,
    100.0 * n.afiliados / n.poblacion_16_64 as afiliados_por_100_16_64,
    100.0 * (n.afiliados / lag(n.afiliados, 12) over (partition by n.nivel, n.cod order by n.fecha) - 1)
        as variacion_interanual_pct
from niveles n
join {{ ref('territorios') }} t on t.nivel = n.nivel and t.cod = n.cod
order by n.nivel, n.cod, n.fecha
