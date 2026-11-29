-- Tema Nómina: cada tabla publicada sin filas repetidas en su clave.
select 'nomina_escalas' as tabla, anio || '|' || cod_ccaa || '|' || tramo as clave, count(*) as n
from {{ ref('nomina_escalas') }} group by 1, 2 having count(*) > 1
union all
select 'nomina_parametros', anio || '|' || cod_ccaa || '|' || parametro, count(*)
from {{ ref('nomina_parametros') }} group by 1, 2 having count(*) > 1
union all
select 'nomina_tipos_cotizacion', anio || '|' || concepto || '|' || contrato || '|' || coalesce(cast(desde_x_base_maxima as varchar), ''), count(*)
from {{ ref('nomina_tipos_cotizacion') }} group by 1, 2 having count(*) > 1
union all
select 'nomina_curva', anio || '|' || cod_ccaa || '|' || salario_bruto_eur, count(*)
from {{ ref('nomina_curva') }} group by 1, 2 having count(*) > 1
union all
select 'nomina_ccaa_salarios_tipo', salario_tipo || '|' || cod_ccaa, count(*)
from {{ ref('nomina_ccaa_salarios_tipo') }} group by 1, 2 having count(*) > 1
union all
select 'nomina_evolucion', anio || '|' || cod_ccaa || '|' || salario_tipo, count(*)
from {{ ref('nomina_evolucion') }} group by 1, 2 having count(*) > 1
union all
select 'nomina_salarios_distribucion', anio || '|' || cod || '|' || sexo, count(*)
from {{ ref('nomina_salarios_distribucion') }} group by 1, 2 having count(*) > 1
union all
select 'nomina_gasto_hogares', anio || '|' || tramo_ingresos, count(*)
from {{ ref('nomina_gasto_hogares') }} group by 1, 2 having count(*) > 1
union all
select 'nomina_tipo_consumo', cod_pais || '|' || anio, count(*)
from {{ ref('nomina_tipo_consumo') }} group by 1, 2 having count(*) > 1
union all
select 'nomina_ocde_cuna', cod_pais || '|' || anio || '|' || nivel_salario_pct, count(*)
from {{ ref('nomina_ocde_cuna') }} group by 1, 2 having count(*) > 1
