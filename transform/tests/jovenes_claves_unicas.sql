-- Tema Jóvenes: cada tabla publicada sin filas repetidas en su clave.
select 'jovenes_emancipacion' as tabla, cod_pais || '|' || anio as clave, count(*) as n
from {{ ref('jovenes_emancipacion') }} group by 1, 2 having count(*) > 1
union all
select 'jovenes_indicadores_ue', cod_pais || '|' || anio || '|' || indicador || '|' || cod_edad, count(*)
from {{ ref('jovenes_indicadores_ue') }} group by 1, 2 having count(*) > 1
union all
select 'jovenes_renta_ue', cod_pais || '|' || anio || '|' || cod_edad, count(*)
from {{ ref('jovenes_renta_ue') }} group by 1, 2 having count(*) > 1
union all
select 'jovenes_salarios_edad', anio || '|' || sexo || '|' || grupo_edad, count(*)
from {{ ref('jovenes_salarios_edad') }} group by 1, 2 having count(*) > 1
union all
select 'jovenes_tenencia_edad', anio || '|' || grupo_edad || '|' || regimen, count(*)
from {{ ref('jovenes_tenencia_edad') }} group by 1, 2 having count(*) > 1
union all
select 'jovenes_gasto_edad_ue', cod_pais || '|' || anio, count(*)
from {{ ref('jovenes_gasto_edad_ue') }} group by 1, 2 having count(*) > 1
union all
select 'jovenes_migraciones', cod_pais || '|' || anio || '|' || nacionalidad || '|' || grupo_edad, count(*)
from {{ ref('jovenes_migraciones') }} group by 1, 2 having count(*) > 1
union all
select 'jovenes_peso_electoral', anio || '|' || serie || '|' || grupo_edad, count(*)
from {{ ref('jovenes_peso_electoral') }} group by 1, 2 having count(*) > 1
union all
select 'jovenes_brecha_generacional', cod_pais || '|' || anio || '|' || componente, count(*)
from {{ ref('jovenes_brecha_generacional') }} group by 1, 2 having count(*) > 1
