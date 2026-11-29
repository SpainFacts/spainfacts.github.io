-- Impuestos por función económica en Europa (Comisión Europea, DG TAXUD, «Taxation Trends»,
-- perfiles de país, desde 2012): lo que se recauda sobre el consumo, el trabajo y el capital
-- en % del PIB, y el tipo implícito (impuestos sobre esa base entre la base macroeconómica:
-- consumo de los hogares, remuneración de asalariados) para consumo y trabajo. La Comisión no
-- publica en estos perfiles el tipo implícito sobre el capital.
with r as (
    select geo, seccion, indicador, cast(anio as integer) as anio, valor
    from {{ source('raw_impuestos', 'impuestos_taxud_perfiles') }}
    where indicador in ('Consumption', 'Labour', 'Capital')
      and seccion in ('Structure by economic function', 'Implicit tax rates')
),

ancho as (
    select
        geo,
        anio,
        case indicador when 'Consumption' then 'Consumo' when 'Labour' then 'Trabajo' else 'Capital' end as base,
        case indicador when 'Consumption' then 1 when 'Labour' then 2 else 3 end as orden,
        max(valor) filter (where seccion = 'Structure by economic function') as pct_pib,
        max(valor) filter (where seccion = 'Implicit tax rates') as tipo_implicito_pct
    from r
    group by geo, anio, indicador
)

select
    p.cod_pais,
    p.pais,
    a.anio,
    a.base,
    a.orden,
    a.pct_pib,
    a.tipo_implicito_pct,
    coalesce(p.es_ue, false) as es_ue,
    coalesce(p.es_agregado, false) as es_agregado
from ancho a
join {{ ref('paises_iso') }} p on p.eurostat = a.geo
where p.es_ue or p.cod_pais in ('EU27_2020', 'NO', 'IS')
