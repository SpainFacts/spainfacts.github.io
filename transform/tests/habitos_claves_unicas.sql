-- Tema Hábitos: cada tabla publicada sin filas repetidas en su clave.
select 'habitos_factores_ccaa' as tabla, anio || '|' || cod || '|' || sexo as clave, count(*) as n
from {{ ref('habitos_factores_ccaa') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_factores_estudios', anio || '|' || sexo || '|' || edad || '|' || nivel_estudios, count(*)
from {{ ref('habitos_factores_estudios') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_gradiente_social', anio || '|' || sexo || '|' || edad || '|' || indicador, count(*)
from {{ ref('habitos_gradiente_social') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_factores_ue', cod_pais || '|' || anio || '|' || indicador || '|' || sexo || '|' || cod_edad || '|' || nivel_estudios, count(*)
from {{ ref('habitos_factores_ue') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_drogas_consumo', anio || '|' || sustancia || '|' || periodo, count(*)
from {{ ref('habitos_drogas_consumo') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_drogas_muertes', anio || '|' || fuente, count(*)
from {{ ref('habitos_drogas_muertes') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_drogas_admisiones', anio || '|' || droga, count(*)
from {{ ref('habitos_drogas_admisiones') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_mortalidad_ue', cod_pais || '|' || anio || '|' || causa || '|' || sexo, count(*)
from {{ ref('habitos_mortalidad_ue') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_salud_mental_ue', cod_pais || '|' || anio || '|' || indicador, count(*)
from {{ ref('habitos_salud_mental_ue') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_vacunacion_ue', cod_pais || '|' || anio, count(*)
from {{ ref('habitos_vacunacion_ue') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_ive_ue', cod_pais || '|' || anio, count(*)
from {{ ref('habitos_ive_ue') }} group by 1, 2 having count(*) > 1
union all
select 'habitos_ive_ccaa', anio || '|' || cod, count(*)
from {{ ref('habitos_ive_ccaa') }} group by 1, 2 having count(*) > 1
