-- Residuos municipales por país y año (Eurostat env_wasmun): kilos generados por habitante
-- y destino en % de lo generado: reciclaje (de materiales + compostaje y digestión, el
-- indicador sdg_11_60 y la base de los objetivos de la Directiva 2018/851), incineración
-- (con y sin valorización energética) y vertedero (incluye otras eliminaciones D1-D7, D12).
-- Los destinos no suman exactamente 100 (exportaciones, existencias, rechazos que se
-- cuentan en dos operaciones).
with base as (
    select r.anio, p.cod_pais, p.pais, r.operacion, r.unidad, r.valor
    from {{ source('raw_residuos', 'residuos_eurostat_municipales') }} r
    join {{ ref('paises_iso') }} p on p.eurostat = r.geo
    where r.valor is not null
),

ancho as (
    select
        cod_pais, pais, anio,
        max(valor) filter (where operacion = 'GEN' and unidad = 'KG_HAB') as generados_kg_hab,
        max(valor) filter (where operacion = 'GEN' and unidad = 'THS_T') as generados_kt,
        max(valor) filter (where operacion = 'RCY' and unidad = 'THS_T') as reciclaje_kt,
        max(valor) filter (where operacion = 'RCY_M' and unidad = 'THS_T') as reciclaje_material_kt,
        max(valor) filter (where operacion = 'RCY_C_D' and unidad = 'THS_T') as compostaje_kt,
        max(valor) filter (where operacion = 'DSP_I_RCV_E' and unidad = 'THS_T') as incineracion_kt,
        max(valor) filter (where operacion = 'DSP_L_OTH' and unidad = 'THS_T') as vertedero_kt
    from base
    group by cod_pais, pais, anio
)

select
    cod_pais,
    pais,
    anio,
    generados_kg_hab,
    generados_kt,
    round(100.0 * reciclaje_kt / generados_kt, 1) as reciclaje_pct,
    round(100.0 * reciclaje_material_kt / generados_kt, 1) as reciclaje_material_pct,
    round(100.0 * compostaje_kt / generados_kt, 1) as compostaje_pct,
    round(100.0 * incineracion_kt / generados_kt, 1) as incineracion_pct,
    round(100.0 * vertedero_kt / generados_kt, 1) as vertedero_pct,
    round(generados_kg_hab * vertedero_kt / generados_kt, 1) as vertedero_kg_hab,
    round(generados_kg_hab * reciclaje_kt / generados_kt, 1) as reciclaje_kg_hab
from ancho
where generados_kg_hab is not null
