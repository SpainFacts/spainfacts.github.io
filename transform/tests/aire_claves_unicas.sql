-- Tema Aire: cada tabla sin filas repetidas en su clave.
select 'stg_aire_mediciones' as tabla, cod_estacion || '|' || anio || '|' || contaminante || '|' || metrica as clave, count(*) as n
from {{ ref('stg_aire_mediciones') }} group by 1, 2 having count(*) > 1
union all
select 'aire_estaciones_anual', cod_estacion || '|' || anio || '|' || contaminante, count(*)
from {{ ref('aire_estaciones_anual') }} group by 1, 2 having count(*) > 1
union all
select 'aire_espana_anual', anio || '|' || contaminante || '|' || grupo_estaciones, count(*)
from {{ ref('aire_espana_anual') }} group by 1, 2 having count(*) > 1
union all
select 'aire_municipios', cod_mun || '|' || anio || '|' || contaminante, count(*)
from {{ ref('aire_municipios') }} group by 1, 2 having count(*) > 1
union all
select 'aire_umbral_poblacion', anio || '|' || contaminante || '|' || umbral, count(*)
from {{ ref('aire_umbral_poblacion') }} group by 1, 2 having count(*) > 1
union all
select 'aire_ciudades_retraso', cod_mun || '|' || contaminante, count(*)
from {{ ref('aire_ciudades_retraso') }} group by 1, 2 having count(*) > 1
union all
select 'aire_salud_paises', cod_pais || '|' || anio || '|' || contaminante, count(*)
from {{ ref('aire_salud_paises') }} group by 1, 2 having count(*) > 1
union all
select 'aire_salud_provincias', cod_prov || '|' || anio || '|' || contaminante, count(*)
from {{ ref('aire_salud_provincias') }} group by 1, 2 having count(*) > 1
union all
select 'aire_ciudades_europa', cod_ciudad || '|' || anio || '|' || contaminante, count(*)
from {{ ref('aire_ciudades_europa') }} group by 1, 2 having count(*) > 1
union all
select 'aire_emisiones_sectores', anio || '|' || cod_contaminante || '|' || sector, count(*)
from {{ ref('aire_emisiones_sectores') }} group by 1, 2 having count(*) > 1
union all
select 'aire_emisiones_paises', cod_pais || '|' || anio || '|' || cod_contaminante, count(*)
from {{ ref('aire_emisiones_paises') }} group by 1, 2 having count(*) > 1
