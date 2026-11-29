-- Claves únicas de las tablas de coste de la vida (devuelve las filas duplicadas).
select 'costevida_precios_ipc' as tabla, cast(fecha as varchar) || '|' || subclase as clave, count(*) as n
from {{ ref('costevida_precios_ipc') }} group by 1, 2 having count(*) > 1
union all
select 'costevida_productos_subida', subclase, count(*)
from {{ ref('costevida_productos_subida') }} group by 1, 2 having count(*) > 1
union all
select 'costevida_precios_euros', cast(anio as varchar) || '|' || producto_epf, count(*)
from {{ ref('costevida_precios_euros') }} group by 1, 2 having count(*) > 1
union all
select 'costevida_nivel_precios_ue', cod_pais || '|' || cast(anio as varchar) || '|' || cod_categoria, count(*)
from {{ ref('costevida_nivel_precios_ue') }} group by 1, 2 having count(*) > 1
union all
select 'costevida_salario_neto_ue', cod_pais || '|' || cast(anio as varchar) || '|' || cast(pct_salario_medio as varchar), count(*)
from {{ ref('costevida_salario_neto_ue') }} group by 1, 2 having count(*) > 1
union all
select 'costevida_gasto_hogares', cast(anio as varchar) || '|' || quintil || '|' || grupo, count(*)
from {{ ref('costevida_gasto_hogares') }} group by 1, 2 having count(*) > 1
union all
select 'costevida_gasto_ccaa', cast(anio as varchar) || '|' || cod || '|' || grupo, count(*)
from {{ ref('costevida_gasto_ccaa') }} group by 1, 2 having count(*) > 1
union all
select 'costevida_inflacion_ingresos', cast(fecha as varchar) || '|' || nivel_ingresos, count(*)
from {{ ref('costevida_inflacion_ingresos') }} group by 1, 2 having count(*) > 1
union all
select 'costevida_minutos_trabajo', cast(anio as varchar) || '|' || concepto, count(*)
from {{ ref('costevida_minutos_trabajo') }} group by 1, 2 having count(*) > 1
