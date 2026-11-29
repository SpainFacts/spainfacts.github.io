-- Tema Digital: cada tabla sin filas repetidas en su clave.
select 'digital_cobertura_territorios' as tabla, concat_ws('|', nivel, cod, anio, tecnologia) as clave, count(*) as n
from {{ ref('digital_cobertura_territorios') }} group by 1, 2 having count(*) > 1
union all
select 'digital_cobertura_tamano', concat_ws('|', anio, tramo, tecnologia), count(*)
from {{ ref('digital_cobertura_tamano') }} group by 1, 2 having count(*) > 1
union all
select 'digital_sin_cobertura', concat_ws('|', nivel, cod, anio, tecnologia), count(*)
from {{ ref('digital_sin_cobertura') }} group by 1, 2 having count(*) > 1
union all
select 'digital_uso_paises', concat_ws('|', cod_pais, anio, indicador, grupo), count(*)
from {{ ref('digital_uso_paises') }} group by 1, 2 having count(*) > 1
union all
select 'digital_uso_ccaa', concat_ws('|', cod, anio, indicador), count(*)
from {{ ref('digital_uso_ccaa') }} group by 1, 2 having count(*) > 1
union all
select 'digital_empresas_paises', concat_ws('|', cod_pais, anio, indicador, tamano), count(*)
from {{ ref('digital_empresas_paises') }} group by 1, 2 having count(*) > 1
union all
select 'digital_cobertura_ue', concat_ws('|', cod_pais, anio, indicador, zona), count(*)
from {{ ref('digital_cobertura_ue') }} group by 1, 2 having count(*) > 1
union all
select 'digital_suscripciones_paises', concat_ws('|', cod_pais, anio, red, tecnologia), count(*)
from {{ ref('digital_suscripciones_paises') }} group by 1, 2 having count(*) > 1
union all
select 'digital_lineas_provincias', concat_ws('|', anio, cod_prov, tecnologia), count(*)
from {{ ref('digital_lineas_provincias') }} group by 1, 2 having count(*) > 1
union all
select 'digital_telecom_operadores', concat_ws('|', fecha, servicio, operador), count(*)
from {{ ref('digital_telecom_operadores') }} group by 1, 2 having count(*) > 1
union all
select 'digital_telecom_anual', concat_ws('|', anio, concepto, servicio), count(*)
from {{ ref('digital_telecom_anual') }} group by 1, 2 having count(*) > 1
