-- Lanzamientos (desahucios practicados) y ejecuciones hipotecarias en España por trimestre.
-- Fuente: CGPJ, «Efecto de la crisis en los órganos judiciales», hoja «Resumen» del último
-- libro trimestral (series nacionales completas; el CGPJ revisa los trimestres anteriores).
--   lanzamientos            lanzamientos practicados por los juzgados de primera instancia
--                           (dato exhaustivo, desde 2013-T1)
--   lanzamientos_eh / _lau  derivados de una ejecución hipotecaria / de la Ley de
--                           Arrendamientos Urbanos (impago del alquiler, fin de contrato...)
--   lanzamientos_otros      resto (ocupación, precario...): total - EH - LAU
--   ejecuciones_hipotecarias  demandas de ejecución hipotecaria presentadas (todo tipo de
--                           fincas, desde 2007-T1)
--   lanzamientos_sc_*       lanzamientos recibidos y cumplidos por los servicios comunes de
--                           notificaciones y embargos (no existen en todos los partidos
--                           judiciales: solo valen para la evolución, desde 2008)
-- Tasas por 100.000 habitantes con la población a 1 de enero del año (la última disponible
-- para el año en curso).
with series as (
    select
        anio, trimestre,
        max(valor) filter (where serie = 'Lanzamientos practicados') as lanzamientos,
        max(valor) filter (where serie = 'Lanzamientos practicados derivados Ej. Hipotecarias') as lanzamientos_eh,
        max(valor) filter (where serie = 'Lanzamientos practicados derivados LAU') as lanzamientos_lau,
        max(valor) filter (where serie = 'Ej. Hipotecarias') as ejecuciones_hipotecarias,
        max(valor) filter (where serie = 'Lanzamientos') as lanzamientos_sc_recibidos,
        max(valor) filter (where serie = 'Lanzamientos con cumplimiento positivo') as lanzamientos_sc_cumplidos
    from {{ source('raw_desahucios', 'desahucios_cgpj_trimestral') }}
    group by anio, trimestre
),

pob as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
),

ultima as (
    select max(anio) as anio from pob
)

select
    make_date(cast(s.anio as integer), cast((s.trimestre - 1) * 3 + 1 as integer), 1) as fecha,
    cast(s.anio as integer) as anio,
    cast(s.trimestre as integer) as trimestre,
    cast(s.anio as varchar) || '-T' || cast(s.trimestre as varchar) as periodo,
    s.lanzamientos,
    s.lanzamientos_eh,
    s.lanzamientos_lau,
    s.lanzamientos - s.lanzamientos_eh - s.lanzamientos_lau as lanzamientos_otros,
    s.ejecuciones_hipotecarias,
    s.lanzamientos_sc_recibidos,
    s.lanzamientos_sc_cumplidos,
    100000.0 * s.lanzamientos / p.poblacion as lanzamientos_por_100k_hab,
    100000.0 * s.lanzamientos_lau / p.poblacion as lanzamientos_lau_por_100k_hab,
    100000.0 * s.lanzamientos_eh / p.poblacion as lanzamientos_eh_por_100k_hab,
    100000.0 * s.ejecuciones_hipotecarias / p.poblacion as ejecuciones_hipotecarias_por_100k_hab,
    100.0 * s.lanzamientos_lau / s.lanzamientos as lau_pct,
    p.poblacion
from series s
cross join ultima u
left join pob p on p.anio = least(s.anio, u.anio)
where coalesce(s.lanzamientos, s.ejecuciones_hipotecarias, s.lanzamientos_sc_recibidos) is not null
