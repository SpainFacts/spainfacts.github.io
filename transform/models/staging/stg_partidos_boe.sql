-- Subvenciones estatales del BOE con el partido y la familia de cada formación.
-- Cada resolución cubre uno o varios trimestres (`trimestres`, p. ej. '1,2'); la
-- fecha del periodo es el primer día del primer trimestre cubierto. Las
-- resoluciones de ejercicio completo (sin trimestre) toman el 1 de enero.
with base as (
    select
        boe_id,
        fecha_publicacion,
        tipo,
        cast(ejercicio as integer) as anio,
        nullif(trimestres, '') as trimestres,
        formacion,
        regexp_replace(
            trim(regexp_replace(upper(strip_accents(formacion)), '[^A-Z0-9]+', ' ', 'g')),
            ' [0-9]+$', ''
        ) as clave,
        importe_eur
    from {{ source('raw_partidos', 'partidos_boe_subvenciones') }} r
    where importe_eur > 0
      -- una corrección de erratas que sustituye el listado entero sustituye a la
      -- resolución original del mismo tipo y periodo
      and (sustituye_listado or not exists (
          select 1 from {{ source('raw_partidos', 'partidos_boe_subvenciones') }} c
          where c.sustituye_listado and c.tipo = r.tipo and c.ejercicio = r.ejercicio
            and c.trimestres is not distinct from r.trimestres
      ))
)

select
    b.boe_id,
    b.fecha_publicacion,
    b.tipo,
    b.anio,
    b.trimestres,
    make_date(b.anio, 3 * coalesce(cast(split_part(b.trimestres, ',', 1) as integer), 1) - 2, 1) as fecha,
    -- número de trimestres que cubre la resolución
    case when b.trimestres is null then 4 else len(string_split(b.trimestres, ',')) end as n_trimestres,
    b.formacion,
    b.clave,
    f.partido,
    f.familia,
    b.importe_eur
from base b
left join {{ ref('partidos_formaciones') }} f using (clave)
