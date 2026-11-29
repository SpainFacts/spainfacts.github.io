-- Cobertura de banda ancha por municipio y año con la población del padrón de ese año.
-- Un municipio que ya no existe en el padrón de ese año (fusiones) toma los habitantes
-- que trae el propio libro de cobertura.
with c as (
    select
        cod_mun,
        cast(anio as integer) as anio,
        tecnologia,
        cobertura,
        habitantes_fichero
    from {{ source('raw_digital', 'digital_cobertura_municipios') }}
),

p as (
    select cod_mun, anio, cod_prov, cod_ccaa, municipio, poblacion
    from {{ ref('poblacion_municipios') }}
    where sexo = 'Total'
)

select
    c.cod_mun,
    coalesce(p.municipio, m.municipio) as municipio,
    left(c.cod_mun, 2) as cod_prov,
    coalesce(p.cod_ccaa, m.cod_ccaa) as cod_ccaa,
    c.anio,
    c.tecnologia,
    least(greatest(c.cobertura, 0), 1) as cobertura,
    coalesce(p.poblacion, c.habitantes_fichero) as poblacion
from c
left join p on p.cod_mun = c.cod_mun and p.anio = c.anio
left join (
    select cod_mun, arg_max(municipio, anio) as municipio, arg_max(cod_ccaa, anio) as cod_ccaa
    from p group by cod_mun
) m on m.cod_mun = c.cod_mun
