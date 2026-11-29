-- Coste y plazo de la deuda del Estado por año (Tesoro Público), desde 2001:
--   tipo_medio_viva_pct y vida_media_anios: dato del último mes del año con dato
--     (diciembre en los años cerrados);
--   tipo_nuevas_emisiones_pct: tipo efectivo medio de todo lo emitido en el año
--     (la media anual que publica el Tesoro, ponderada por importes);
--   es_parcial / ultimo_mes: el año en curso solo llega hasta el último mes
--     publicado.
with mensual as (
    select * from {{ ref('deuda_tesoro_mensual') }}
),

fin as (
    select
        anio,
        max(mes) as ultimo_mes,
        arg_max(tipo_medio_viva_pct, case when tipo_medio_viva_pct is not null then mes end) as tipo_medio_viva_pct,
        arg_max(vida_media_anios, case when vida_media_anios is not null then mes end) as vida_media_anios
    from mensual
    group by anio
),

emisiones as (
    select
        cast(anio as integer) as anio,
        arg_max(valor, case when fichero like 'historico%' then 0 else 1 end) as tipo_nuevas_emisiones_pct
    from {{ source('raw_deuda', 'deuda_tesoro') }}
    where indicador = 'tipo_nuevas_emisiones_pct' and mes is null
    group by 1
)

select
    f.anio,
    f.tipo_medio_viva_pct,
    e.tipo_nuevas_emisiones_pct,
    f.vida_media_anios,
    f.ultimo_mes,
    f.ultimo_mes < 12 as es_parcial
from fin f
left join emisiones e on e.anio = f.anio
order by f.anio
