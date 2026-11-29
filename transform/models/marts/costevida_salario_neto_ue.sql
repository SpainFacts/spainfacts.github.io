-- Salario neto anual en paridad de poder de compra (PPS) de un soltero sin hijos que
-- gana un porcentaje del salario medio de su país (Eurostat earn_nt_net: modelo de
-- impuestos y prestaciones de la OCDE y la Comisión), desde 2000. El PPS descuenta las
-- diferencias de precios entre países: 1 PPS compra lo mismo en todos.
select
    p.cod_pais,
    p.pais,
    p.es_ue,
    p.es_agregado,
    cast(r.anio as integer) as anio,
    cast(replace(r.ecase, 'P1_NCH_AW', '') as integer) as pct_salario_medio,
    r.neto_pps as salario_neto_pps
from {{ source('raw_costevida', 'costevida_eurostat_salario_neto') }} r
join {{ ref('paises_iso') }} p on p.eurostat = r.geo
