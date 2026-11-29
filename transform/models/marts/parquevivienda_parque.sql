-- Parque de viviendas por año (2001-) en España, comunidades y provincias:
-- total, principales y no principales (Ministerio de Vivienda y Agenda Urbana,
-- «Estimación del parque de viviendas», boletín 33102000).
-- El año t es el parque a 31 de diciembre de t (el de 2020 coincide con el Censo
-- a 1 de enero de 2021), por eso se divide por la población a 1 de enero de t+1
-- (o la última disponible). Viviendas principales = hogares que residen en ellas.
-- Ceuta y Melilla (que el Ministerio da sumadas) no tienen fila propia; sí cuentan
-- en el total de España. El último año es provisional.
with base as (
    select nivel, cod, cast(anio as integer) as anio,
        max(viviendas) as viviendas, max(principales) as principales, max(no_principales) as no_principales
    from {{ source('raw_parquevivienda', 'parquevivienda_parque_mivau') }}
    group by all
),

pob as (
    select nivel, cod, anio, poblacion from {{ ref('poblacion_territorios') }} where sexo = 'Total'
),

con_pob as (
    select b.*, p.poblacion, p.anio as anio_poblacion
    from base b
    asof left join pob p on p.nivel = b.nivel and p.cod = b.cod and p.anio <= b.anio + 1
)

select
    b.anio,
    b.nivel,
    b.cod,
    t.nombre,
    b.viviendas,
    b.principales,
    b.no_principales,
    100.0 * b.no_principales / b.viviendas as no_principales_pct,
    b.poblacion,
    b.anio_poblacion,
    1000.0 * b.viviendas / b.poblacion as viviendas_por_1000_hab,
    1000.0 * b.no_principales / b.poblacion as no_principales_por_1000_hab,
    b.viviendas / b.principales as viviendas_por_hogar,
    b.anio = max(b.anio) over () as es_provisional,
    b.nivel || '-' || b.cod || '-' || b.anio as clave
from con_pob b
join {{ ref('territorios') }} t on t.nivel = b.nivel and t.cod = b.cod
