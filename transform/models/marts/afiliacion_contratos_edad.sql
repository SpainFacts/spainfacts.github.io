-- Tipo de contrato de los afiliados del Régimen General por tramo de edad y sexo, mes a mes desde
-- enero de 2021 (Seguridad Social, libros de afiliación, tabla 7). España.
--   sexo: 'Total', 'Mujeres', 'Hombres'; tramo_edad: 'Total', '16-19', ..., '60-64', '65 y más'
--     (los «No consta» solo cuentan en los totales).
--   afiliados_rg: afiliados medios del Régimen General.
--   indefinidos_pct (incluye fijos discontinuos), temporales_pct, fijos_discontinuos_pct,
--   parcial_pct (indefinidos y temporales a tiempo parcial): % de afiliados_rg.
with base as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        sexo,
        case
            when tramo_edad ilike 'mas de 64%' or tramo_edad ilike 'más de 64%' then '65 y más'
            when tramo_edad ilike 'entre%' then
                regexp_extract(tramo_edad, '(\d+) y (\d+)', 1) || '-' || regexp_extract(tramo_edad, '(\d+) y (\d+)', 2)
            else 'No consta'
        end as tramo_edad,
        contrato,
        afiliados
    from {{ source('raw_afiliacion', 'afiliacion_contrato_edad') }}
),

cubo as (
    select
        fecha,
        coalesce(sexo, 'Total') as sexo,
        coalesce(tramo_edad, 'Total') as tramo_edad,
        sum(afiliados) as afiliados_rg,
        sum(afiliados) filter (where contrato like 'INDEFINIDO%') as indefinidos,
        sum(afiliados) filter (where contrato like 'TEMPORAL%') as temporales,
        sum(afiliados) filter (where contrato = 'INDEFINIDO-FIJO/DISCONTINUO') as fijos_discontinuos,
        sum(afiliados) filter (where contrato like '%TIEMPOPARCIAL') as parcial
    from base
    group by grouping sets ((fecha, sexo, tramo_edad), (fecha, sexo), (fecha, tramo_edad), (fecha))
)

select
    fecha,
    year(fecha) as anio,
    month(fecha) as mes,
    sexo,
    tramo_edad,
    afiliados_rg,
    100.0 * indefinidos / afiliados_rg as indefinidos_pct,
    100.0 * temporales / afiliados_rg as temporales_pct,
    100.0 * fijos_discontinuos / afiliados_rg as fijos_discontinuos_pct,
    100.0 * parcial / afiliados_rg as parcial_pct
from cubo
where sexo <> 'No consta' and tramo_edad <> 'No consta'
order by sexo, tramo_edad, fecha
