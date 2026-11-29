-- Afiliados medios a la Seguridad Social por actividad económica (división CNAE a dos dígitos)
-- y mes, Régimen General + Autónomos (sin Mar ni Minería del carbón), desde enero de 2021.
--   cnae: CNAE-2009 hasta diciembre de 2025; desde enero de 2026 la Seguridad Social clasifica
--     con la CNAE-2025, cuyas divisiones no siempre equivalen: no compares divisiones entre 2025
--     y 2026 sin mirar la correspondencia.
--   seccion / seccion_nombre: sección (letra) de la división; sector: agricultura, industria,
--     construcción o servicios (solo CNAE-2009).
--   mujeres_pct: % de mujeres; autonomos_pct: % de autónomos.
with base as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        cnae,
        division,
        sum(afiliados) as afiliados,
        sum(afiliados) filter (where sexo = 'Mujeres') as mujeres,
        sum(afiliados) filter (where regimen = 'Autónomos') as autonomos
    from {{ source('raw_afiliacion', 'afiliacion_cnae') }}
    where division <> '00'
    group by 1, 2, 3
),

nombres as (
    select cnae, division, any_value(seccion) as seccion, any_value(nombre) as nombre
    from {{ source('raw_afiliacion', 'afiliacion_cnae_nombres') }}
    group by 1, 2
),

-- la sección solo aparece en la primera división de cada una: se arrastra hacia abajo
nombres_seccion as (
    select
        cnae,
        division,
        nombre,
        last_value(seccion ignore nulls) over (partition by cnae order by division
            rows between unbounded preceding and current row) as seccion
    from nombres
)

select
    b.fecha,
    year(b.fecha) as anio,
    month(b.fecha) as mes,
    b.cnae,
    b.division,
    coalesce(n.nombre, 'División ' || b.division) as division_nombre,
    n.seccion,
    s.nombre as seccion_nombre,
    s.sector,
    b.afiliados,
    100.0 * b.mujeres / b.afiliados as mujeres_pct,
    100.0 * b.autonomos / b.afiliados as autonomos_pct
from base b
left join nombres_seccion n on n.cnae = b.cnae and n.division = b.division
left join {{ ref('afiliacion_cnae_secciones') }} s on s.cnae = b.cnae and s.seccion = n.seccion
order by b.cnae, b.division, b.fecha
