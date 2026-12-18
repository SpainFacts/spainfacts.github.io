select nivel, cod, indicador, periodo
from {{ ref('comparador_territorios') }}
group by 1, 2, 3, 4
having count(*) > 1
