-- Hogares que se crean frente a viviendas que se terminan, por año (2015-) en España,
-- comunidades y provincias. Elaboración propia (método en
-- docs/elaboracion-propia/parquevivienda.md).
-- hogares_netos: aumento neto del número de hogares (INE) durante el año:
--   2015-2020 Encuesta Continua de Hogares (media anual, muestra de dos años):
--     hogares del año t menos los del año t-1; comunidades = suma de sus provincias;
--   2021-     Estadística Continua de Población (hogares a 1 de enero): hogares a
--     1 de enero de t+1 menos los de 1 de enero de t.
--   Entre las dos fuentes hay un salto de método, por eso no se resta ECH 2020 de
--   ECP 2021 y cada año usa una sola fuente (columna fuente_hogares).
-- viviendas_terminadas: viviendas libres terminadas (Ministerio de Vivienda,
--   certificados de fin de obra de los colegios de aparejadores, mart
--   vivienda_obra_nueva) + viviendas protegidas con calificación definitiva
--   (Ministerio, boletín 31205000, solo años con los 12 meses).
-- deficit = hogares_netos - viviendas_terminadas (positivo: se crean más hogares que
--   viviendas nuevas). Por 1.000 habitantes con la población a 1 de enero del año.
with ech as (
    select cod_prov, cast(anio as integer) as anio, max(hogares_miles) * 1000 as hogares
    from {{ source('raw_parquevivienda', 'parquevivienda_ech_hogares') }}
    group by all
),

ech_niveles as (
    select 'pais' as nivel, '00' as cod, anio, hogares from ech where cod_prov = '00'
    union all
    select 'provincia', cod_prov, anio, hogares from ech where cod_prov <> '00'
    union all
    select 'ccaa', p.cod_ccaa, e.anio, sum(e.hogares)
    from ech e join {{ ref('territorios_provincias') }} p on p.cod_prov = e.cod_prov
    group by p.cod_ccaa, e.anio
),

ech_netos as (
    select nivel, cod, anio, 'ECH' as fuente_hogares,
        hogares - lag(hogares) over (partition by nivel, cod order by anio) as hogares_netos
    from ech_niveles
),

ecp as (
    select nivel, cod, anio, hogares from {{ ref('demografia_hogares') }}
),

ecp_netos as (
    select nivel, cod, anio, 'ECP' as fuente_hogares,
        lead(hogares) over (partition by nivel, cod order by anio) - hogares as hogares_netos
    from ecp
),

hogares as (
    select * from ech_netos where anio between 2015 and 2020 and hogares_netos is not null
    union all
    select * from ecp_netos where anio >= 2021 and hogares_netos is not null
),

protegidas as (
    select nivel, cod, cast(anio as integer) as anio, sum(viviendas) as protegidas, count(distinct mes) as meses
    from {{ source('raw_parquevivienda', 'parquevivienda_protegidas_mivau') }}
    group by all
    having count(distinct mes) = 12
),

pob as (
    select nivel, cod, anio, poblacion from {{ ref('poblacion_territorios') }} where sexo = 'Total'
),

unido as (
    select
        h.anio, h.nivel, h.cod, h.fuente_hogares, h.hogares_netos,
        o.terminadas as terminadas_libres,
        p.protegidas as terminadas_protegidas,
        o.terminadas + p.protegidas as viviendas_terminadas
    from hogares h
    join {{ ref('vivienda_obra_nueva') }} o on o.nivel = h.nivel and o.cod = h.cod and o.anio = h.anio
    join protegidas p on p.nivel = h.nivel and p.cod = h.cod and p.anio = h.anio
),

con_pob as (
    select u.*, pb.poblacion
    from unido u
    asof left join pob pb on pb.nivel = u.nivel and pb.cod = u.cod and pb.anio <= u.anio
)

select
    c.anio,
    c.nivel,
    c.cod,
    t.nombre,
    c.fuente_hogares,
    c.hogares_netos,
    c.terminadas_libres,
    c.terminadas_protegidas,
    c.viviendas_terminadas,
    c.hogares_netos - c.viviendas_terminadas as deficit,
    c.poblacion,
    1000.0 * c.hogares_netos / c.poblacion as hogares_netos_por_1000_hab,
    1000.0 * c.viviendas_terminadas / c.poblacion as viviendas_terminadas_por_1000_hab,
    1000.0 * (c.hogares_netos - c.viviendas_terminadas) / c.poblacion as deficit_por_1000_hab,
    c.nivel || '-' || c.cod || '-' || c.anio as clave
from con_pob c
join {{ ref('territorios') }} t on t.nivel = c.nivel and t.cod = c.cod
