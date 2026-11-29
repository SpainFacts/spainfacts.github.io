-- Rendimiento de la deuda pública a 10 años por país y mes (Eurostat
-- irt_lt_mcby_m, criterio de convergencia de Maastricht), países de la UE, zona
-- euro, UE-27 y Reino Unido, desde 1980.
--   diferencial_alemania_pb: diferencia con el bono alemán del mismo mes, en
--   puntos básicos (la «prima de riesgo»). Elaboración propia a partir de Eurostat.
with b as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        cast(anio as integer) as anio,
        cast(mes as integer) as mes,
        geo,
        rendimiento_pct
    from {{ source('raw_deuda', 'deuda_eurostat_bono10') }}
),

alemania as (
    select fecha, rendimiento_pct as de from b where geo = 'DE'
)

select
    b.fecha,
    b.anio,
    b.mes,
    i.cod_pais,
    case when i.cod_pais = 'EU27_2020' then 'UE-27' else i.pais end as pais,
    coalesce(i.es_ue, false) as es_ue,
    b.rendimiento_pct,
    round(100 * (b.rendimiento_pct - a.de), 1) as diferencial_alemania_pb
from b
join {{ ref('paises_iso') }} i on i.eurostat = b.geo
left join alemania a on a.fecha = b.fecha
order by i.cod_pais, b.fecha
