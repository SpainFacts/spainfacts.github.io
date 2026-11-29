-- Corporaciones: cada tabla sin filas repetidas en su clave.
select 'concejales_actuales' as tabla, cod_mun || '|' || nombre || '|' || coalesce(cod_candidatura, '') as clave, count(*) as n
from {{ ref('concejales_actuales') }} group by 1, 2 having count(*) > 1
union all
select 'concejales_resumen', cod_mun || '|' || familia, count(*)
from {{ ref('concejales_resumen') }} group by 1, 2 having count(*) > 1
