-- Tema Impuestos: cada tabla publicada sin filas repetidas en su clave.
select 'impuestos_irpf_deciles' as tabla, anio || '|' || cod || '|' || cuantil as clave, count(*) as n
from {{ ref('impuestos_irpf_deciles') }} group by 1, 2 having count(*) > 1
union all
select 'impuestos_irpf_territorios' as tabla, anio || '|' || cod as clave, count(*) as n
from {{ ref('impuestos_irpf_territorios') }} group by 1, 2 having count(*) > 1
union all
select 'impuestos_irpf_reparto' as tabla, anio || '|' || cod || '|' || grupo as clave, count(*) as n
from {{ ref('impuestos_irpf_reparto') }} group by 1, 2 having count(*) > 1
union all
select 'impuestos_irpf_curva' as tabla, anio || '|' || cod || '|' || punto as clave, count(*) as n
from {{ ref('impuestos_irpf_curva') }} group by 1, 2 having count(*) > 1
union all
select 'impuestos_irpf_tipo_renta_real' as tabla, anio || '|' || renta_eur_real as clave, count(*) as n
from {{ ref('impuestos_irpf_tipo_renta_real') }} group by 1, 2 having count(*) > 1
union all
select 'impuestos_irpf_tramos' as tabla, anio || '|' || orden as clave, count(*) as n
from {{ ref('impuestos_irpf_tramos') }} group by 1, 2 having count(*) > 1
union all
select 'impuestos_recaudacion' as tabla, anio || '|' || figura as clave, count(*) as n
from {{ ref('impuestos_recaudacion') }} group by 1, 2 having count(*) > 1
union all
select 'impuestos_tipos_efectivos' as tabla, anio || '|' || impuesto as clave, count(*) as n
from {{ ref('impuestos_tipos_efectivos') }} group by 1, 2 having count(*) > 1
union all
select 'impuestos_ue' as tabla, cod_pais || '|' || anio || '|' || figura as clave, count(*) as n
from {{ ref('impuestos_ue') }} group by 1, 2 having count(*) > 1
union all
select 'impuestos_ue_funcion' as tabla, cod_pais || '|' || anio || '|' || base as clave, count(*) as n
from {{ ref('impuestos_ue_funcion') }} group by 1, 2 having count(*) > 1
union all
select 'impuestos_cuna_fiscal' as tabla, cod_pais || '|' || anio || '|' || hogar as clave, count(*) as n
from {{ ref('impuestos_cuna_fiscal') }} group by 1, 2 having count(*) > 1
