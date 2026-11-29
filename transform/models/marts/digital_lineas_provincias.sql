-- Líneas de banda ancha fija por provincia y tecnología (CNMC, datos geográficos anuales),
-- en total y por 100 habitantes (padrón del INE a 1 de enero de ese año).
-- Las provincias de la CNMC vienen con el nombre del INE («Coruña, A», «Araba/Álava»...):
-- se casan con mother.territorios reordenando el artículo y probando cada parte del nombre doble.
with r as (
    select
        cast(anio as integer) as anio,
        provincia,
        case
            when tecnologia like '%FTTH%' then 'FTTH'
            when tecnologia like '%HFC%' then 'HFC'
            when tecnologia like '%xDSL%' then 'xDSL'
            else 'Otras'
        end as tecnologia,
        lineas
    from {{ source('raw_digital', 'digital_cnmc_provincias') }}
    where servicio = 'Banda ancha fija' and lineas is not null
),

nombres as (
    select distinct
        provincia,
        lower(strip_accents(
            case when provincia like '%, %'
                then split_part(provincia, ', ', 2) || ' ' || split_part(provincia, ', ', 1)
                else provincia end
        )) as n
    from r
),

prov as (
    select cod, nombre, lower(strip_accents(nombre)) as n from {{ ref('territorios') }} where nivel = 'provincia'
),

casado as (
    select nombres.provincia, prov.cod, prov.nombre
    from nombres
    join prov on prov.n = nombres.n
        or prov.n = split_part(nombres.n, '/', 1)
        or prov.n = split_part(nombres.n, '/', 2)
),

pob as (
    select anio, cod, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'provincia' and sexo = 'Total'
),

agregado as (
    select r.anio, c.cod, c.nombre, r.tecnologia, sum(r.lineas) as lineas
    from r join casado c on c.provincia = r.provincia
    group by r.anio, c.cod, c.nombre, r.tecnologia
    union all
    select r.anio, c.cod, c.nombre, 'Total', sum(r.lineas)
    from r join casado c on c.provincia = r.provincia
    group by r.anio, c.cod, c.nombre
)

select
    a.anio,
    a.cod as cod_prov,
    a.nombre as provincia,
    a.tecnologia,
    cast(a.lineas as bigint) as lineas,
    p.poblacion,
    round(100.0 * a.lineas / p.poblacion, 2) as lineas_por_100_hab
from agregado a
left join pob p on p.anio = a.anio and p.cod = a.cod
