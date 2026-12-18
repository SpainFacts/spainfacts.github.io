select metrica_id, periodo, count(*) as filas
from {{ ref('metricas') }}
group by 1, 2 having count(*) > 1
