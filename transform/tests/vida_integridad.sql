select tabla, cod_serie, periodo
from {{ ref('vida_observaciones') }}
group by 1, 2, 3 having count(*) > 1
union all
select tabla, cod_serie, periodo
from {{ ref('vida_observaciones') }}
where valor < 0 or (tema = 'digital' and valor > 100)
