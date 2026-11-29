-- Accidentes de trabajo en Europa: tasa de incidencia estandarizada por 100.000
-- trabajadores (Eurostat, Estadísticas Europeas de Accidentes de Trabajo, ESAW),
-- todas las actividades: mortales (hsw_n2_02) y no mortales con más de 3 días de baja (hsw_n2_01).
with e as (
    select geo, cast(anio as integer) as anio, indicador, valor
    from {{ source('raw_condiciones', 'condiciones_eurostat') }}
    where indicador in ('mortales_por_100k', 'no_mortales_por_100k')
)

select
    p.cod_pais,
    p.pais,
    e.anio,
    max(e.valor) filter (where e.indicador = 'mortales_por_100k') as mortales_por_100k,
    max(e.valor) filter (where e.indicador = 'no_mortales_por_100k') as no_mortales_por_100k,
    p.cod_pais || '-' || e.anio as clave
from e
inner join {{ ref('paises_iso') }} as p on p.eurostat = e.geo
group by p.cod_pais, p.pais, e.anio
