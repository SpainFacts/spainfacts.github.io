-- Calidad del aire por municipio y año: estaciones del municipio (código INE sacado del
-- código nacional de la estación), media de sus estaciones y la peor estación, para NO2,
-- PM10 y PM2.5 (media anual, µg/m³). Población del padrón del mismo año (o la última).
with est as (
    select *
    from {{ ref('aire_estaciones_anual') }}
    where cod_mun is not null and contaminante in ('NO2', 'PM10', 'PM2.5') and media_ugm3 is not null
),

pob as (
    select cod_mun, anio, poblacion
    from {{ ref('poblacion_municipios') }}
    where sexo = 'Total'
),

pob_ult as (
    select cod_mun, arg_max(poblacion, anio) as poblacion
    from pob
    group by cod_mun
)

select
    e.anio,
    e.cod_mun,
    any_value(e.municipio) as municipio,
    any_value(e.cod_prov) as cod_prov,
    any_value(e.provincia) as provincia,
    any_value(e.cod_ccaa) as cod_ccaa,
    any_value(e.ccaa) as ccaa,
    e.contaminante,
    count(*) as n_estaciones,
    count(*) filter (where e.tipo_estacion = 'Tráfico') as n_estaciones_trafico,
    round(avg(e.media_ugm3), 1) as media_ugm3,
    max(e.media_ugm3) as max_ugm3,
    arg_max(e.estacion, e.media_ugm3) as estacion_peor,
    arg_max(e.tipo_estacion, e.media_ugm3) as tipo_estacion_peor,
    coalesce(any_value(p.poblacion), any_value(pu.poblacion)) as poblacion,
    bool_or(e.provisional) as provisional
from est e
left join pob p on p.cod_mun = e.cod_mun and p.anio = e.anio
left join pob_ult pu on pu.cod_mun = e.cod_mun
group by e.anio, e.cod_mun, e.contaminante
