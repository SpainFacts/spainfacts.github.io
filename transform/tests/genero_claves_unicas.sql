-- Tema Género: cada tabla publicada sin filas repetidas en su clave.
select 'genero_brecha_salarial_paises' as tabla, cod_pais || '|' || anio || '|' || desglose || '|' || cod_grupo as clave, count(*) as n
from {{ ref('genero_brecha_salarial_paises') }} group by 1, 2 having count(*) > 1
union all
select 'genero_indicadores_paises', indicador || '|' || cod_pais || '|' || anio, count(*)
from {{ ref('genero_indicadores_paises') }} group by 1, 2 having count(*) > 1
union all
select 'genero_indice_eige', cod_pais || '|' || anio || '|' || dominio, count(*)
from {{ ref('genero_indice_eige') }} group by 1, 2 having count(*) > 1
union all
select 'genero_eige_ccaa', cod_ccaa || '|' || anio || '|' || cargo, count(*)
from {{ ref('genero_eige_ccaa') }} group by 1, 2 having count(*) > 1
union all
select 'genero_ganancia_anual', anio || '|' || dimension || '|' || grupo, count(*)
from {{ ref('genero_ganancia_anual') }} group by 1, 2 having count(*) > 1
union all
select 'genero_ganancia_ccaa', cod_ccaa || '|' || anio, count(*)
from {{ ref('genero_ganancia_ccaa') }} group by 1, 2 having count(*) > 1
union all
select 'genero_brecha_descomposicion', cod_ccaa || '|' || anio, count(*)
from {{ ref('genero_brecha_descomposicion') }} group by 1, 2 having count(*) > 1
union all
select 'genero_vg_territorio', nivel || '|' || cod || '|' || anio, count(*)
from {{ ref('genero_vg_territorio') }} group by 1, 2 having count(*) > 1
union all
select 'genero_vg_ine', cod_ccaa || '|' || anio || '|' || rol || '|' || desglose || '|' || grupo, count(*)
from {{ ref('genero_vg_ine') }} group by 1, 2 having count(*) > 1
union all
select 'genero_vg_paises', cod_pais || '|' || anio || '|' || indicador || '|' || sexo || '|' || unidad, count(*)
from {{ ref('genero_vg_paises') }} group by 1, 2 having count(*) > 1
