-- Terremotos del catálogo del Instituto Geográfico Nacional en el recuadro 26-45 N, 20 O-6 E:
-- los de magnitud 4 o más desde 1900 y los de intensidad VI o más desde el año 1000 (los
-- históricos no tienen magnitud instrumental). Se asigna la provincia por la abreviatura con que
-- el IGN termina la localización (seed catastrofes_ign_sufijos) y un ámbito: «España» (epicentro
-- referido a un municipio o isla de España), «Mar próximo a España» (golfo de Cádiz, Alborán,
-- Baleares, Canarias, Cantábrico...) u «Otros países y mar abierto» (norte de África, Portugal,
-- Francia, Azores...).
with base as (
    select
        evento,
        cast(fecha as date) as fecha,
        latitud,
        longitud,
        profundidad_km,
        nullif(trim(intensidad), '') as intensidad,
        magnitud,
        trim(localizacion) as localizacion,
        regexp_extract(trim(localizacion), '\.\s*([A-Za-z]{1,3})\s*(,[^.]*)?$', 1) as sufijo
    from {{ source('raw_catastrofes', 'catastrofes_ign_terremotos') }}
    where latitud is not null and longitud is not null
),

con_prov as (
    select
        b.*,
        coalesce(
            s.cod_prov,
            case
                when s.cod_prov is null and regexp_matches(b.localizacion, '(?i)La Palma|El Hierro|Tenerife|La Gomera') then '38'
                when s.cod_prov is null and regexp_matches(b.localizacion, '(?i)Gran Canaria|Lanzarote|Fuerteventura') then '35'
                -- terremotos históricos localizados solo con el nombre de la ciudad
                when s.cod_prov is null and regexp_matches(b.localizacion, '(?i)^(S\.?\s*)?Granada$') then '18'
                when s.cod_prov is null and regexp_matches(b.localizacion, '(?i)^Almer[íi]a$') then '04'
            end
        ) as cod_prov
    from base b
    left join {{ ref('catastrofes_ign_sufijos') }} s on s.sufijo = upper(b.sufijo)
),

romanos as (
    select * from (values
        ('I', 1), ('II', 2), ('III', 3), ('IV', 4), ('V', 5), ('VI', 6),
        ('VII', 7), ('VIII', 8), ('IX', 9), ('X', 10), ('XI', 11), ('XII', 12)
    ) as t(romano, valor)
)

select
    c.evento,
    c.fecha,
    cast(extract(year from c.fecha) as integer) as anio,
    c.latitud,
    c.longitud,
    c.profundidad_km,
    c.magnitud,
    c.intensidad,
    -- «VIII-IX» se cuenta como 8,5; «S» (sentido) queda sin valor
    (r1.valor + coalesce(r2.valor, r1.valor)) / 2.0 as intensidad_num,
    c.localizacion,
    case
        when c.cod_prov is not null then 'España'
        when upper(coalesce(c.sufijo, '')) in ('ARG', 'MAC', 'POR', 'FRA', 'AND', 'TUN') then 'Otros países y mar abierto'
        when regexp_matches(c.localizacion, '(?i)C[ÁA]DIZ|ALBOR[ÁA]N|BALEARES|LEVANTE|VALENCIA|CATALAN|CANT[ÁA]BRICO|CANARIAS|GALICIA|ESTRECHO|ALMER[ÍI]A|GRANADA|TARRAGONA|LE[ÓO]N')
            then 'Mar próximo a España'
        else 'Otros países y mar abierto'
    end as ambito,
    c.cod_prov,
    t.nombre as provincia
from con_prov c
left join romanos r1 on r1.romano = split_part(c.intensidad, '-', 1)
left join romanos r2 on r2.romano = nullif(split_part(c.intensidad, '-', 2), '')
left join {{ ref('territorios') }} t on t.nivel = 'provincia' and t.cod = c.cod_prov
order by c.fecha, c.evento
