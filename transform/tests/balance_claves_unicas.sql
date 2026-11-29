-- Tema Balance del sector público: cada tabla publicada sin filas repetidas en su clave.
select 'balance_financiero' as tabla, cod_pais || '|' || anio || '|' || lado || '|' || cod_instrumento as clave, count(*) as n
from {{ ref('balance_financiero') }} group by 1, 2 having count(*) > 1
union all
select 'balance_capital', cod_pais || '|' || anio || '|' || cod_activo, count(*)
from {{ ref('balance_capital') }} group by 1, 2 having count(*) > 1
union all
select 'balance_cuenta', cod_pais || '|' || anio || '|' || cod_partida, count(*)
from {{ ref('balance_cuenta') }} group by 1, 2 having count(*) > 1
union all
select 'balance_inversion', cod_pais || '|' || anio, count(*)
from {{ ref('balance_inversion') }} group by 1, 2 having count(*) > 1
union all
select 'balance_contingentes', cod_pais || '|' || anio || '|' || cod_partida || '|' || cod_subsector, count(*)
from {{ ref('balance_contingentes') }} group by 1, 2 having count(*) > 1
union all
select 'balance_pensiones_devengadas', cod_pais || '|' || anio || '|' || cod_esquema, count(*)
from {{ ref('balance_pensiones_devengadas') }} group by 1, 2 having count(*) > 1
union all
select 'balance_resumen', anio || '|' || cod_concepto, count(*)
from {{ ref('balance_resumen') }} group by 1, 2 having count(*) > 1
