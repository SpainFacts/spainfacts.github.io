-- Residuos municipales recogidos por comunidad autónoma, tipo y año (INE, Estadísticas
-- sobre Recogida y Tratamiento de Residuos, tabla 67547), en toneladas y kg por habitante
-- (padrón a 1 de enero). Total = «TOTAL RESIDUOS (sin RCD ni otros)», el que usa el INE
-- para el kg por habitante; recogida separada sin residuos de construcción ni otros.
-- «Otros de recogida separada» = recogida separada - papel - vidrio - envases - orgánica.
with crudo as (
    select c.cod_ccaa as cod, r.anio, r.tipo, r.toneladas
    from {{ source('raw_residuos', 'residuos_ine_recogida') }} r
    join {{ ref('stg_residuos_ccaa_codigos') }} c on c.nombre_ine = lower(replace(r.ccaa_ine, ' - ', '-'))
),

ancho as (
    select
        cod, anio,
        max(toneladas) filter (where tipo = 'TOTAL RESIDUOS (sin RCD ni otros)') as total,
        max(toneladas) filter (where tipo = 'TOTAL RESIDUOS MEZCLADOS') as mezclados,
        max(toneladas) filter (where tipo = 'TOTAL RESIDUOS DE RECOGIDA SEPARADA (sin RCD ni Otros)') as separada,
        max(toneladas) filter (where tipo like '07.2 %') as papel,
        max(toneladas) filter (where tipo like '07.1 %') as vidrio,
        max(toneladas) filter (where tipo like '10.21 %') as envases,
        max(toneladas) filter (where tipo like '09.%') as organica
    from crudo
    group by cod, anio
),

largo as (
    select cod, anio, 'Total' as tipo, 1 as orden, total as toneladas, total from ancho
    union all select cod, anio, 'Mezclados', 2, mezclados, total from ancho
    union all select cod, anio, 'Recogida separada', 3, separada, total from ancho
    union all select cod, anio, 'Papel y cartón', 4, papel, total from ancho
    union all select cod, anio, 'Vidrio', 5, vidrio, total from ancho
    union all select cod, anio, 'Envases', 6, envases, total from ancho
    union all select cod, anio, 'Orgánica', 7, organica, total from ancho
    union all select cod, anio, 'Otros de recogida separada', 8,
        separada - coalesce(papel, 0) - coalesce(vidrio, 0) - coalesce(envases, 0) - coalesce(organica, 0), total from ancho
)

select
    case when l.cod = '00' then 'pais' else 'ccaa' end as nivel,
    l.cod,
    t.nombre,
    l.anio,
    l.tipo,
    l.orden,
    l.toneladas,
    round(1000.0 * l.toneladas / p.poblacion, 1) as kg_hab,
    round(100.0 * l.toneladas / nullif(l.total, 0), 1) as cuota_pct
from largo l
join {{ ref('territorios') }} t on t.cod = l.cod and t.nivel = case when l.cod = '00' then 'pais' else 'ccaa' end
left join {{ ref('poblacion_territorios') }} p
    on p.cod = l.cod and p.anio = l.anio and p.sexo = 'Total'
    and p.nivel = case when l.cod = '00' then 'pais' else 'ccaa' end
where l.toneladas is not null
