-- Tanto la portada como el detalle deben publicar exactamente los mismos meses y tasas.
select coalesce(m.periodo, i.mes) as periodo
from (select periodo, valor from {{ ref('metricas_base') }} where metrica_id = 'ipc_variacion_anual') m
full join {{ ref('mercado_ipc_mensual') }} i on i.mes = m.periodo
where m.periodo is null or i.mes is null or abs(m.valor - i.var_anual) > 0.000001
