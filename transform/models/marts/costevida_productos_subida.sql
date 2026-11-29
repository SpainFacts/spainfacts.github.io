-- Resumen por producto (subclase del IPC) en el último mes publicado: variación anual,
-- subida acumulada desde la media de 2019 y de 2021, y diferencia con la del IPC general
-- en el mismo periodo (positiva: el producto se ha encarecido más que la media).
with ult as (
    select max(fecha) as fecha from {{ ref('costevida_precios_ipc') }}
),

p as (
    select x.*
    from {{ ref('costevida_precios_ipc') }} x
    join ult on x.fecha = ult.fecha
),

g as (
    select indice_2019, indice_2021 from p where es_general
)

select
    p.fecha,
    p.subclase,
    p.producto,
    p.categoria,
    p.es_general,
    p.destacado,
    p.orden,
    p.var_anual_pct,
    p.indice_2019 - 100 as subida_2019_pct,
    p.indice_2021 - 100 as subida_2021_pct,
    p.indice_2019 - g.indice_2019 as dif_general_2019_pp,
    p.indice_2021 - g.indice_2021 as dif_general_2021_pp,
    p.ponderacion_por_mil
from p
cross join g
