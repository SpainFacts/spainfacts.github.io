-- Claves compuestas únicas de las tablas del tema desahucios (devuelve las repetidas).
select 'desahucios_lanzamientos_anual' as tabla, nivel || cod || anio as clave, count(*) as n
from {{ ref('desahucios_lanzamientos_anual') }} group by nivel, cod, anio having count(*) > 1
union all
select 'desahucios_ocupacion', nivel || cod || anio, count(*)
from {{ ref('desahucios_ocupacion') }} group by nivel, cod, anio having count(*) > 1
union all
select 'desahucios_sinhogar', nivel || cod || anio || dimension || categoria, count(*)
from {{ ref('desahucios_sinhogar') }} group by nivel, cod, anio, dimension, categoria having count(*) > 1
union all
select 'desahucios_centros', nivel || cod || anio, count(*)
from {{ ref('desahucios_centros') }} group by nivel, cod, anio having count(*) > 1
union all
select 'desahucios_lanzamientos_trimestral', cast(anio as varchar) || trimestre, count(*)
from {{ ref('desahucios_lanzamientos_trimestral') }} group by anio, trimestre having count(*) > 1
