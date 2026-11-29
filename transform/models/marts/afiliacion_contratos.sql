-- Afiliados del Régimen General por tipo de contrato, mes y territorio (España, comunidad y
-- provincia, códigos INE) desde enero de 2021 (Seguridad Social, libros de afiliación, tabla 9).
-- Es el número de contratos vivos (afiliados medios del mes), no los contratos firmados.
--   afiliados_rg: afiliados medios del Régimen General con sus sistemas especiales (agrario y
--     hogar); los autónomos no tienen contrato.
--   indefinidos_completo, indefinidos_parcial, fijos_discontinuos, temporales_completo,
--   temporales_parcial, formativos (aprendizaje, formación y prácticas), otros: afiliados.
--   indefinidos_pct: (indefinidos a tiempo completo + parcial + fijos discontinuos) / afiliados_rg.
--   temporales_pct: temporales / afiliados_rg; fijos_discontinuos_pct; parcial_pct: contratos a
--     tiempo parcial (indefinidos y temporales) / afiliados_rg.
with prov as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        cod_prov,
        sum(afiliados) as afiliados_rg,
        sum(afiliados) filter (where contrato = 'INDEFINIDO-TIEMPOCOMPLETO') as indefinidos_completo,
        sum(afiliados) filter (where contrato = 'INDEFINIDO-TIEMPOPARCIAL') as indefinidos_parcial,
        sum(afiliados) filter (where contrato = 'INDEFINIDO-FIJO/DISCONTINUO') as fijos_discontinuos,
        sum(afiliados) filter (where contrato = 'TEMPORAL-TIEMPOCOMPLETO') as temporales_completo,
        sum(afiliados) filter (where contrato = 'TEMPORAL-TIEMPOPARCIAL') as temporales_parcial,
        sum(afiliados) filter (where contrato = 'APREND-FORM-PRACT') as formativos,
        sum(afiliados) filter (where contrato = 'Otros-Otros') as otros
    from {{ source('raw_afiliacion', 'afiliacion_contrato_prov') }}
    group by 1, 2
),

base as (
    select p.*, tp.cod_ccaa
    from prov p
    join {{ ref('territorios_provincias') }} tp on tp.cod_prov = p.cod_prov
),

niveles as (
    select 'provincia' as nivel, cod_prov as cod, fecha, afiliados_rg, indefinidos_completo, indefinidos_parcial,
        fijos_discontinuos, temporales_completo, temporales_parcial, formativos, otros
    from base
    union all
    select 'ccaa', cod_ccaa, fecha, sum(afiliados_rg), sum(indefinidos_completo), sum(indefinidos_parcial),
        sum(fijos_discontinuos), sum(temporales_completo), sum(temporales_parcial), sum(formativos), sum(otros)
    from base
    group by cod_ccaa, fecha
    union all
    select 'pais', '00', fecha, sum(afiliados_rg), sum(indefinidos_completo), sum(indefinidos_parcial),
        sum(fijos_discontinuos), sum(temporales_completo), sum(temporales_parcial), sum(formativos), sum(otros)
    from base
    group by fecha
)

select
    n.nivel,
    n.cod,
    t.nombre,
    n.fecha,
    year(n.fecha) as anio,
    month(n.fecha) as mes,
    n.afiliados_rg,
    n.indefinidos_completo,
    n.indefinidos_parcial,
    n.fijos_discontinuos,
    n.temporales_completo,
    n.temporales_parcial,
    n.formativos,
    n.otros,
    100.0 * (coalesce(n.indefinidos_completo, 0) + coalesce(n.indefinidos_parcial, 0)
        + coalesce(n.fijos_discontinuos, 0)) / n.afiliados_rg as indefinidos_pct,
    100.0 * (coalesce(n.temporales_completo, 0) + coalesce(n.temporales_parcial, 0)) / n.afiliados_rg
        as temporales_pct,
    100.0 * n.fijos_discontinuos / n.afiliados_rg as fijos_discontinuos_pct,
    100.0 * (coalesce(n.indefinidos_parcial, 0) + coalesce(n.temporales_parcial, 0)) / n.afiliados_rg
        as parcial_pct
from niveles n
join {{ ref('territorios') }} t on t.nivel = n.nivel and t.cod = n.cod
order by n.nivel, n.cod, n.fecha
