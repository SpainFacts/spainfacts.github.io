-- Tema Escuela: cada tabla publicada sin filas repetidas en su clave.
select 'escuela_idoneidad' as tabla, anio || '|' || cod || '|' || edad || '|' || sexo as clave, count(*) as n
from {{ ref('escuela_idoneidad') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_repetidores', anio || '|' || cod || '|' || etapa || '|' || curso_grado || '|' || titularidad, count(*)
from {{ ref('escuela_repetidores') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_graduado_eso', anio || '|' || cod || '|' || sexo, count(*)
from {{ ref('escuela_graduado_eso') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_infantil', anio || '|' || cod || '|' || edad || '|' || sexo, count(*)
from {{ ref('escuela_infantil') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_aulas', anio || '|' || cod || '|' || etapa || '|' || titularidad, count(*)
from {{ ref('escuela_aulas') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_profesorado', anio || '|' || cod || '|' || titularidad, count(*)
from {{ ref('escuela_profesorado') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_pisa_ccaa', anio || '|' || cod || '|' || competencia || '|' || grupo, count(*)
from {{ ref('escuela_pisa_ccaa') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_pisa_paises', anio || '|' || cod_pais || '|' || competencia || '|' || grupo, count(*)
from {{ ref('escuela_pisa_paises') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_ue_profesorado', anio || '|' || cod_pais || '|' || isced11, count(*)
from {{ ref('escuela_ue_profesorado') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_ue_infantil', anio || '|' || cod_pais, count(*)
from {{ ref('escuela_ue_infantil') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_ocde_docentes', anio || '|' || cod_pais || '|' || isced11, count(*)
from {{ ref('escuela_ocde_docentes') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_ocde_aulas', anio || '|' || cod_pais || '|' || nivel_educativo || '|' || titularidad, count(*)
from {{ ref('escuela_ocde_aulas') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_gasto_ccaa', anio || '|' || cod_ccaa, count(*)
from {{ ref('escuela_gasto_ccaa') }} group by 1, 2 having count(*) > 1
union all
select 'escuela_ccaa_resumen', cod, count(*)
from {{ ref('escuela_ccaa_resumen') }} group by 1, 2 having count(*) > 1
