-- Eurostat del tema familias: país en ISO2 + nombre en castellano (paises_iso) y
-- dimensiones sacadas de la columna dims («clave=valor|clave=valor»).
with base as (
    select
        e.dataset,
        e.anio,
        e.geo,
        e.valor,
        e.dims,
        regexp_extract(e.dims, 'indic_de=([^|]+)', 1) as indic_de,
        regexp_extract(e.dims, 'sex=([^|]+)', 1) as sex,
        regexp_extract(e.dims, 'hhcomp=([^|]+)', 1) as hhcomp,
        regexp_extract(e.dims, '(?:^|\|)age=([^|]+)', 1) as age,
        regexp_extract(e.dims, 'duration=([^|]+)', 1) as duration
    from {{ source('raw_familias', 'familias_eurostat') }} e
)

select
    b.dataset,
    p.cod_pais,
    p.pais,
    b.anio,
    b.indic_de,
    b.sex,
    b.hhcomp,
    b.age,
    b.duration,
    b.valor
from base b
join {{ ref('paises_iso') }} p on p.eurostat = b.geo
