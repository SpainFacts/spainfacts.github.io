-- Tema Universidad: cada tabla sin filas repetidas en su clave.
select 'universidad_estudiantes' as tabla, concat_ws('|', anio, cod, nivel_academico, tipo_universidad, sexo, rama) as clave, count(*) as n
from {{ ref('universidad_estudiantes') }} group by 1, 2 having count(*) > 1
union all
select 'universidad_campos', concat_ws('|', anio, cod_campo, sexo), count(*)
from {{ ref('universidad_campos') }} group by 1, 2 having count(*) > 1
union all
select 'universidad_precios', concat_ws('|', anio, cod, nivel_academico, rama), count(*)
from {{ ref('universidad_precios') }} group by 1, 2 having count(*) > 1
union all
select 'universidad_becas', concat_ws('|', anio, cod, nivel_academico), count(*)
from {{ ref('universidad_becas') }} group by 1, 2 having count(*) > 1
union all
select 'universidad_insercion', concat_ws('|', anio_egreso, anios_despues, tipo_universidad, sexo, cod_campo), count(*)
from {{ ref('universidad_insercion') }} group by 1, 2 having count(*) > 1
union all
select 'universidad_rendimiento', concat_ws('|', anio, tipo_universidad, sexo, nivel_ambito, ambito, indicador), count(*)
from {{ ref('universidad_rendimiento') }} group by 1, 2 having count(*) > 1
union all
select 'universidad_profesorado', concat_ws('|', anio, categoria, sexo, grupo_edad), count(*)
from {{ ref('universidad_profesorado') }} group by 1, 2 having count(*) > 1
union all
select 'universidad_ingresos', concat_ws('|', anio, cod, capitulo), count(*)
from {{ ref('universidad_ingresos') }} group by 1, 2 having count(*) > 1
union all
select 'universidad_internacional', concat_ws('|', anio, indicador, zona, nivel_academico), count(*)
from {{ ref('universidad_internacional') }} group by 1, 2 having count(*) > 1
union all
select 'universidad_europa', concat_ws('|', cod_pais, anio, indicador), count(*)
from {{ ref('universidad_europa') }} group by 1, 2 having count(*) > 1
