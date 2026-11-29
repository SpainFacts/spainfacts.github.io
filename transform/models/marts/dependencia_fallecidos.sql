-- Personas fallecidas cada año según la fase del procedimiento de dependencia
-- (IMSERSO, desde 2024), por España y comunidad. El libro de cada mes acumula el año
-- hasta ese mes: se usa el último libro de cada año (meses = meses acumulados;
-- es_parcial si el año no está completo).
--   fallecidos_sin_valorar: con la solicitud sin resolución de grado;
--   fallecidos_pendientes_prestacion: con grado reconocido y sin prestación;
--   fallecidos_en_espera: suma de los dos (la «lista de espera» en sentido amplio);
--   fallecidos_con_prestacion: personas que ya recibían una prestación.
with base as (
    select
        cast(anio as integer) as anio,
        cast(max(mes_hasta) as integer) as meses,
        cod,
        max(valor) filter (where variable = 'total') as fallecidos_solicitantes,
        max(valor) filter (where variable = 'sin_valorar') as fallecidos_sin_valorar,
        max(valor) filter (where variable = 'dependientes') as fallecidos_dependientes,
        max(valor) filter (where variable = 'con_prestacion') as fallecidos_con_prestacion,
        max(valor) filter (where variable = 'pendientes_prestacion') as fallecidos_pendientes_prestacion,
        max(valor) filter (where variable = 'sin_grado') as fallecidos_sin_grado
    from {{ source('raw_dependencia', 'dependencia_fallecidos') }}
    where cuadro = 'ccaa'
    group by 1, 3
),

poblacion as (
    select case when nivel = 'pais' then '00' else cod end as cod, anio, mayores_65
    from {{ ref('demografia_envejecimiento') }}
    where nivel in ('pais', 'ccaa')
)

select
    b.anio,
    b.meses,
    b.meses < 12 as es_parcial,
    case when b.cod = '00' then 'pais' else 'ccaa' end as nivel,
    b.cod,
    t.nombre,
    cast(b.fallecidos_solicitantes as bigint) as fallecidos_solicitantes,
    cast(b.fallecidos_sin_valorar as bigint) as fallecidos_sin_valorar,
    cast(b.fallecidos_pendientes_prestacion as bigint) as fallecidos_pendientes_prestacion,
    cast(b.fallecidos_sin_valorar + b.fallecidos_pendientes_prestacion as bigint) as fallecidos_en_espera,
    cast(b.fallecidos_con_prestacion as bigint) as fallecidos_con_prestacion,
    cast(b.fallecidos_sin_grado as bigint) as fallecidos_sin_grado,
    100.0 * (b.fallecidos_sin_valorar + b.fallecidos_pendientes_prestacion)
        / nullif(b.fallecidos_solicitantes, 0) as en_espera_pct,
    100000.0 * (b.fallecidos_sin_valorar + b.fallecidos_pendientes_prestacion)
        / nullif(p.mayores_65, 0) as en_espera_por_100k_mayores
from base b
join {{ ref('territorios') }} t
    on t.cod = b.cod and t.nivel = case when b.cod = '00' then 'pais' else 'ccaa' end
asof left join poblacion p on p.cod = b.cod and p.anio <= b.anio
where b.fallecidos_solicitantes is not null
order by b.anio, b.cod
