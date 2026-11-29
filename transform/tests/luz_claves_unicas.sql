-- Claves únicas de las tablas del precio de la electricidad (devuelve las filas duplicadas).
select 'luz_perfil_horario' as tabla, cast(anio as varchar) || '|' || cast(hora as varchar) as clave, count(*) as n
from {{ ref('luz_perfil_horario') }} group by 1, 2 having count(*) > 1
union all
select 'luz_europa_precios', cod_pais || '|' || semestre || '|' || consumidor || '|' || impuestos, count(*)
from {{ ref('luz_europa_precios') }} group by 1, 2 having count(*) > 1
union all
select 'luz_europa_componentes', cod_pais || '|' || cast(anio as varchar) || '|' || cod_componente, count(*)
from {{ ref('luz_europa_componentes') }} group by 1, 2 having count(*) > 1
union all
select 'luz_europa_mayorista', cod_pais || '|' || cast(fecha as varchar), count(*)
from {{ ref('luz_europa_mayorista') }} group by 1, 2 having count(*) > 1
union all
select 'luz_pobreza_energetica', cod_pais || '|' || cast(anio as varchar) || '|' || poblacion, count(*)
from {{ ref('luz_pobreza_energetica') }} group by 1, 2 having count(*) > 1
union all
select 'luz_impuestos', impuesto || '|' || cast(desde as varchar), count(*)
from {{ ref('luz_impuestos') }} group by 1, 2 having count(*) > 1
