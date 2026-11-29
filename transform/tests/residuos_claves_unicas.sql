-- Tema Residuos: cada tabla sin filas repetidas en su clave.
select 'residuos_municipales_paises' as tabla, cod_pais || '|' || anio as clave, count(*) as n
from {{ ref('residuos_municipales_paises') }} group by 1, 2 having count(*) > 1
union all
select 'residuos_ccaa', cod || '|' || anio || '|' || tipo, count(*)
from {{ ref('residuos_ccaa') }} group by 1, 2 having count(*) > 1
union all
select 'residuos_envases_paises', cod_pais || '|' || anio || '|' || cod_material, count(*)
from {{ ref('residuos_envases_paises') }} group by 1, 2 having count(*) > 1
union all
select 'residuos_generacion_paises', cod_pais || '|' || anio || '|' || cod_actividad, count(*)
from {{ ref('residuos_generacion_paises') }} group by 1, 2 having count(*) > 1
union all
select 'residuos_indicadores_paises', cod_pais || '|' || anio, count(*)
from {{ ref('residuos_indicadores_paises') }} group by 1, 2 having count(*) > 1
union all
select 'residuos_agua_captacion_paises', cod_pais || '|' || anio || '|' || cod_sector, count(*)
from {{ ref('residuos_agua_captacion_paises') }} group by 1, 2 having count(*) > 1
union all
select 'residuos_agua_ccaa', cod || '|' || anio, count(*)
from {{ ref('residuos_agua_ccaa') }} group by 1, 2 having count(*) > 1
