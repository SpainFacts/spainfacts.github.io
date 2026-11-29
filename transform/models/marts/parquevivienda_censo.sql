-- Antigüedad y tenencia del parque según el Censo de Población y Viviendas 2021
-- (INE, referencia 1 de enero de 2021), España, comunidades y provincias, en formato
-- largo: una fila por territorio, variable y categoría.
--   variable 'Año de construcción' (tabla 59521): todas las viviendas (principales y
--     no principales) según el año de construcción del edificio; categoría 'No consta'
--     incluida. viviendas_pct sobre el total de viviendas del territorio.
--   variable 'Régimen de tenencia' (tabla 59523): viviendas principales (hogares) en
--     propiedad, en alquiler u otro régimen (cesión gratuita, etc.), todos los tamaños
--     de municipio. viviendas_pct sobre el total de viviendas principales.
--   variable 'Régimen de tenencia por tamaño de municipio': lo mismo para España por
--     tramo de población del municipio (categoría = 'tramo | régimen').
-- orden: para ordenar las categorías en las gráficas.
with antig as (
    select nivel, cod, periodo as categoria, max(viviendas) as viviendas
    from {{ source('raw_parquevivienda', 'parquevivienda_censo2021_antiguedad') }}
    where tipo = 'Total'
    group by all
),

antig_tot as (
    select a.nivel, a.cod, 'Año de construcción' as variable, a.categoria, a.viviendas,
        100.0 * a.viviendas / t.viviendas as viviendas_pct,
        case a.categoria
            when 'Antes de 1900' then 1 when 'De 1900 a 1920' then 2 when 'De 1921 a 1940' then 3
            when 'De 1941 a 1950' then 4 when 'De 1951 a 1960' then 5 when 'De 1961 a 1970' then 6
            when 'De 1971 a 1980' then 7 when 'De 1981 a 1990' then 8 when 'De 1991 a 2000' then 9
            when 'De 2001 a 2010' then 10 when 'De 2011 a 2020' then 11 else 12 end as orden
    from antig a
    join antig t on t.nivel = a.nivel and t.cod = a.cod and t.categoria = 'Total'
    where a.categoria <> 'Total'
),

ten as (
    select nivel, cod, tamano_municipio,
        case regimen when 'En propiedad' then 'Propiedad' when 'En alquiler' then 'Alquiler'
                     when 'Otro régimen de tenencia' then 'Otro régimen' else 'Total' end as regimen,
        max(viviendas) as viviendas
    from {{ source('raw_parquevivienda', 'parquevivienda_censo2021_tenencia') }}
    group by all
),

ten_tot as (
    select a.nivel, a.cod, 'Régimen de tenencia' as variable, a.regimen as categoria, a.viviendas,
        100.0 * a.viviendas / t.viviendas as viviendas_pct,
        case a.regimen when 'Propiedad' then 1 when 'Alquiler' then 2 else 3 end as orden
    from ten a
    join ten t on t.nivel = a.nivel and t.cod = a.cod and t.tamano_municipio = a.tamano_municipio and t.regimen = 'Total'
    where a.regimen <> 'Total' and a.tamano_municipio = 'Total (tamaño de municipio)'
),

ten_tramo as (
    select a.nivel, a.cod, 'Régimen de tenencia por tamaño de municipio' as variable,
        a.tamano_municipio || ' | ' || a.regimen as categoria, a.viviendas,
        100.0 * a.viviendas / t.viviendas as viviendas_pct,
        case a.tamano_municipio
            when 'Menos de 101 habitantes' then 1 when 'De 101 a 500' then 2 when 'De 501 a 1.000' then 3
            when 'De 1.001 a 2.000' then 4 when 'De 2.001 a 5.000' then 5 when 'De 5.001 a 10.000' then 6
            when 'De 10.001 a 20.000' then 7 when 'De 20.001 a 50.000' then 8 when 'De 50.001 a 100.000' then 9
            when 'De 100.001 a 500.000' then 10 else 11 end * 10
        + case a.regimen when 'Propiedad' then 1 when 'Alquiler' then 2 else 3 end as orden
    from ten a
    join ten t on t.nivel = a.nivel and t.cod = a.cod and t.tamano_municipio = a.tamano_municipio and t.regimen = 'Total'
    where a.regimen <> 'Total' and a.tamano_municipio <> 'Total (tamaño de municipio)' and a.nivel = 'pais'
),

todo as (
    select * from antig_tot
    union all select * from ten_tot
    union all select * from ten_tramo
)

select
    x.nivel,
    x.cod,
    t.nombre,
    t.ruta,
    x.variable,
    x.categoria,
    x.orden,
    x.viviendas,
    x.viviendas_pct,
    x.nivel || '-' || x.cod || '-' || x.variable || '-' || x.categoria as clave
from todo x
join {{ ref('territorios') }} t on t.nivel = x.nivel and t.cod = x.cod
