-- Claves compuestas únicas de las tablas de catástrofes (sin dbt_utils).
select 'catastrofes_perdidas_paises' as tabla, cast(anio as varchar) || '|' || cod_pais as clave, count(*) as n
from {{ ref('catastrofes_perdidas_paises') }}
group by 1, 2 having count(*) > 1
union all
select 'catastrofes_fallecidos', cast(anio as varchar) || '|' || cod_pais || '|' || causa_cie, count(*)
from {{ ref('catastrofes_fallecidos') }}
group by 1, 2 having count(*) > 1
