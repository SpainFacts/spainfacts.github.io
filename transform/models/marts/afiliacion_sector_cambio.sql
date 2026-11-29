-- Elaboración propia: empleo afiliado creado (o perdido) por actividad entre el primer y el
-- último año completo clasificados con la CNAE-2009 (2021 y 2025), Régimen General + Autónomos.
-- Método en docs/elaboracion-propia/afiliacion.md.
--   nivel: 'seccion' (letra CNAE) o 'division' (dos dígitos); codigo y nombre.
--   afiliados_inicio / afiliados_fin: media de los 12 meses de afiliados medios de cada año.
--   cambio: afiliados_fin - afiliados_inicio; cambio_pct: en % de afiliados_inicio.
--   contribucion_pct: cambio de la actividad / cambio del total x 100 (cuánto del empleo neto
--     creado se explica por esa actividad; puede ser negativo o pasar de 100).
--   mujeres_pct_fin: % de mujeres en el último año.
-- Solo años con los 12 meses. 2026 (CNAE-2025) queda fuera porque cambian las divisiones.
with anual as (
    select
        anio,
        division,
        any_value(division_nombre) as division_nombre,
        any_value(seccion) as seccion,
        any_value(seccion_nombre) as seccion_nombre,
        any_value(sector) as sector,
        count(*) as meses,
        avg(afiliados) as afiliados,
        avg(afiliados * mujeres_pct / 100) as mujeres
    from {{ ref('afiliacion_sector') }}
    where cnae = 'CNAE-2009'
    group by anio, division
),

anios as (
    select min(anio) as a0, max(anio) as a1
    from (select anio from anual group by anio having min(meses) = 12)
),

division as (
    select
        'division' as nivel,
        a.division as codigo,
        a.division_nombre as nombre,
        a.seccion,
        a.sector,
        i.anio as anio_inicio,
        a.anio as anio_fin,
        i.afiliados as afiliados_inicio,
        a.afiliados as afiliados_fin,
        a.mujeres as mujeres_fin
    from anual a
    cross join anios x
    join anual i on i.division = a.division and i.anio = x.a0
    where a.anio = x.a1
),

seccion as (
    select
        'seccion' as nivel,
        d.seccion as codigo,
        any_value(s.nombre) as nombre,
        d.seccion,
        any_value(d.sector) as sector,
        any_value(d.anio_inicio) as anio_inicio,
        any_value(d.anio_fin) as anio_fin,
        sum(d.afiliados_inicio) as afiliados_inicio,
        sum(d.afiliados_fin) as afiliados_fin,
        sum(d.mujeres_fin) as mujeres_fin
    from division d
    join {{ ref('afiliacion_cnae_secciones') }} s on s.cnae = 'CNAE-2009' and s.seccion = d.seccion
    group by d.seccion
),

todo as (
    select * from division
    union all
    select * from seccion
),

total as (
    select sum(afiliados_fin) - sum(afiliados_inicio) as cambio_total
    from division
)

select
    t.nivel,
    t.codigo,
    t.nombre,
    t.seccion,
    t.sector,
    t.anio_inicio,
    t.anio_fin,
    t.afiliados_inicio,
    t.afiliados_fin,
    t.afiliados_fin - t.afiliados_inicio as cambio,
    100.0 * (t.afiliados_fin / t.afiliados_inicio - 1) as cambio_pct,
    100.0 * (t.afiliados_fin - t.afiliados_inicio) / x.cambio_total as contribucion_pct,
    100.0 * t.mujeres_fin / t.afiliados_fin as mujeres_pct_fin
from todo t
cross join total x
order by t.nivel, t.codigo
