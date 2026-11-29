-- Elaboración propia (docs/elaboracion-propia/catastrofes.md): sismicidad por provincia. Para
-- cada provincia, terremotos de magnitud 4 o más desde 1900 y desde 1975 con epicentro referido a
-- un municipio o isla de la provincia, terremotos con intensidad VI o más (daños leves en
-- edificios) desde el año 1000, y el mayor de cada clase. Fuente: catálogo de terremotos del IGN
-- (ref('catastrofes_terremotos')). Las provincias sin ningún terremoto de estas clases salen con 0.
with t as (
    select * from {{ ref('catastrofes_terremotos') }} where ambito = 'España'
),

provs as (
    select cod as cod_prov, nombre as provincia
    from {{ ref('territorios') }}
    where nivel = 'provincia'
),

mayor_mag as (
    select cod_prov, magnitud, fecha, localizacion,
        row_number() over (partition by cod_prov order by magnitud desc, fecha) as r
    from t where magnitud is not null
),

mayor_int as (
    select cod_prov, intensidad, intensidad_num, fecha, localizacion,
        row_number() over (partition by cod_prov order by intensidad_num desc, fecha) as r
    from t where intensidad_num is not null
)

select
    p.cod_prov,
    p.provincia,
    count(case when t.magnitud >= 4 and t.anio >= 1900 then t.evento end) as terremotos_m4_desde_1900,
    count(case when t.magnitud >= 4 and t.anio >= 1975 then t.evento end) as terremotos_m4_desde_1975,
    count(case when t.intensidad_num >= 6 then t.evento end) as terremotos_i6_desde_1000,
    max(mm.magnitud) as magnitud_max,
    max(mm.fecha) as fecha_magnitud_max,
    max(mm.localizacion) as localizacion_magnitud_max,
    max(mi.intensidad) as intensidad_max,
    max(mi.intensidad_num) as intensidad_max_num,
    max(mi.fecha) as fecha_intensidad_max,
    max(mi.localizacion) as localizacion_intensidad_max
from provs p
left join t on t.cod_prov = p.cod_prov
left join mayor_mag mm on mm.cod_prov = p.cod_prov and mm.r = 1
left join mayor_int mi on mi.cod_prov = p.cod_prov and mi.r = 1
group by p.cod_prov, p.provincia
order by p.cod_prov
