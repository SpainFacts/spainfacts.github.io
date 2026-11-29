-- Tema fondosue (España y el dinero de la UE): cada tabla publicada sin filas repetidas en su clave.
select 'fondosue_saldo_paises' as tabla, cod_pais || '|' || anio as clave, count(*) as n
from {{ ref('fondosue_saldo_paises') }} group by 1, 2 having count(*) > 1
union all
select 'fondosue_gasto_politicas', cod_pais || '|' || anio || '|' || politica_cod, count(*)
from {{ ref('fondosue_gasto_politicas') }} group by 1, 2 having count(*) > 1
union all
select 'fondosue_rrf_paises', cod_pais || '|' || anio || '|' || instrumento_cod, count(*)
from {{ ref('fondosue_rrf_paises') }} group by 1, 2 having count(*) > 1
union all
select 'fondosue_mrr_ejecucion', cast(anio as varchar), count(*)
from {{ ref('fondosue_mrr_ejecucion') }} group by 1, 2 having count(*) > 1
union all
select 'fondosue_mrr_ministerios', anio || '|' || ministerio, count(*)
from {{ ref('fondosue_mrr_ministerios') }} group by 1, 2 having count(*) > 1
union all
select 'fondosue_mrr_componentes', anio || '|' || componente_cod, count(*)
from {{ ref('fondosue_mrr_componentes') }} group by 1, 2 having count(*) > 1
union all
select 'fondosue_mrr_capitulos', anio || '|' || capitulo_cod, count(*)
from {{ ref('fondosue_mrr_capitulos') }} group by 1, 2 having count(*) > 1
union all
select 'fondosue_cohesion_paises', periodo || '|' || anio || '|' || cod_pais || '|' || fondo_cod, count(*)
from {{ ref('fondosue_cohesion_paises') }} group by 1, 2 having count(*) > 1
union all
select 'fondosue_cohesion_ccaa', periodo || '|' || anio || '|' || cod_ccaa || '|' || fondo_cod, count(*)
from {{ ref('fondosue_cohesion_ccaa') }} group by 1, 2 having count(*) > 1
