-- Tema cargos: cada tabla sin filas repetidas en su clave.
select 'gobiernos_cargos' as tabla, nivel || '|' || cod || '|' || tipo || '|' || organo as clave, count(*) as n
from {{ ref('gobiernos_cargos') }} group by 1, 2 having count(*) > 1
union all
select 'parlamentarios', camara || '|' || legislatura || '|' || nombre || '|' || coalesce(cast(fecha_alta as varchar), '') || '|' || coalesce(cod_prov, '') || '|' || coalesce(cod_ccaa, ''), count(*)
from {{ ref('parlamentarios') }} group by 1, 2 having count(*) > 1
