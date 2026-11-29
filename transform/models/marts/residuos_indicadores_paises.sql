-- Indicadores de economía circular, agua y naturaleza por país y año (Eurostat), uno por
-- columna: tasa de uso circular de materiales (env_ac_cur), índice de explotación hídrica
-- WEI+ (sdg_06_60, valor anual), población conectada a depuradora (env_ww_con), superficie
-- terrestre y marina protegida (env_bio4), zonas de baño de calidad excelente (sdg_14_40) y
-- nitratos en aguas subterráneas (sdg_06_40).
with base as (
    select r.anio, p.cod_pais, p.pais, r.indicador, r.valor
    from {{ source('raw_residuos', 'residuos_eurostat_indicadores') }} r
    join {{ ref('paises_iso') }} p on p.eurostat = r.geo
    where r.valor is not null
)

select
    cod_pais,
    pais,
    anio,
    max(valor) filter (where indicador = 'circularidad') as circularidad_pct,
    max(valor) filter (where indicador = 'wei') as wei_pct,
    max(valor) filter (where indicador = 'depuracion_total') as depuracion_pct,
    max(valor) filter (where indicador = 'depuracion_secundaria') as depuracion_secundaria_pct,
    max(valor) filter (where indicador = 'protegida_terrestre') as protegida_terrestre_pct,
    max(valor) filter (where indicador = 'protegida_marina') as protegida_marina_pct,
    max(valor) filter (where indicador = 'banos_costa_excelente') as banos_costa_excelente_pct,
    max(valor) filter (where indicador = 'banos_interior_excelente') as banos_interior_excelente_pct,
    max(valor) filter (where indicador = 'nitratos_subterraneas') as nitratos_mg_l
from base
where indicador <> 'reciclaje_municipal'
group by cod_pais, pais, anio
