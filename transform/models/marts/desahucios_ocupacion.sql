-- Hechos conocidos de allanamiento de morada y usurpación de inmuebles (ocupación ilegal)
-- por año, España, comunidades y provincias, desde 2010.
-- Fuente: Ministerio del Interior, Portal Estadístico de Criminalidad, tablas 11001 y 11002.
-- Son los hechos que conocen las fuerzas de seguridad (denuncias y actuaciones de oficio):
-- incluyen la ocupación de viviendas vacías, de segundas residencias, de locales y de
-- solares, y el allanamiento de la vivienda habitual, todo junto. Incluye los datos de
-- Mossos d'Esquadra, Ertzaintza y Policía Foral.
-- Tasas por 100.000 habitantes (padrón a 1 de enero) y por 100.000 viviendas (parque del
-- Ministerio de Vivienda a 31 de diciembre del año; sin Ceuta ni Melilla).
with hechos as (
    select nivel, cod, cast(anio as integer) as anio, max(hechos) as hechos
    from {{ source('raw_desahucios', 'desahucios_ses_ocupacion') }}
    where tabla = '11001' or nivel = 'provincia'
    group by nivel, cod, anio
),

pob as (
    select anio, nivel, cod, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total' and nivel in ('pais', 'ccaa', 'provincia')
),

viv as (
    select anio, nivel, cod, viviendas
    from {{ ref('parquevivienda_parque') }}
)

select
    h.nivel,
    h.cod,
    t.nombre,
    t.ruta,
    h.anio,
    h.hechos,
    p.poblacion,
    v.viviendas,
    100000.0 * h.hechos / p.poblacion as hechos_por_100k_hab,
    100000.0 * h.hechos / v.viviendas as hechos_por_100k_viviendas,
    h.nivel || '-' || h.cod || '-' || cast(h.anio as varchar) as clave
from hechos h
join {{ ref('territorios') }} t on t.nivel = h.nivel and t.cod = h.cod
left join pob p on p.nivel = h.nivel and p.cod = h.cod and p.anio = least(h.anio, (select max(anio) from pob))
left join viv v on v.nivel = h.nivel and v.cod = h.cod and v.anio = least(h.anio, (select max(anio) from viv))
