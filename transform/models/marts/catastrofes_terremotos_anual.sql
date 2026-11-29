-- Terremotos de magnitud 4 o más por año desde 1900 con epicentro en España (tierra e islas) y en
-- el mar próximo, por clase de magnitud, y mayor magnitud del año. Fuente: catálogo del Instituto
-- Geográfico Nacional (ref('catastrofes_terremotos')). El catálogo es más completo cuanto más
-- reciente (la red sísmica se densificó a partir de los años ochenta): la serie no sirve para
-- medir tendencias de la actividad sísmica en el siglo XX.
with t as (
    select * from {{ ref('catastrofes_terremotos') }}
    where magnitud >= 4 and anio >= 1900 and ambito in ('España', 'Mar próximo a España')
),

anios as (
    select range as anio from range(1900, (select max(anio) + 1 from {{ ref('catastrofes_terremotos') }}))
)

select
    cast(a.anio as integer) as anio,
    count(t.evento) as terremotos_m4,
    count(case when t.ambito = 'España' then t.evento end) as terremotos_m4_tierra,
    count(case when t.magnitud >= 4 and t.magnitud < 5 then t.evento end) as terremotos_m4_49,
    count(case when t.magnitud >= 5 and t.magnitud < 6 then t.evento end) as terremotos_m5_59,
    count(case when t.magnitud >= 6 then t.evento end) as terremotos_m6,
    max(t.magnitud) as magnitud_max,
    a.anio = (select max(anio) from {{ ref('catastrofes_terremotos') }}) as es_parcial
from anios a
left join t on t.anio = a.anio
group by a.anio
order by a.anio
