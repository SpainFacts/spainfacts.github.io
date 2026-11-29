-- «Déficit de vivienda» acumulado por periodo en España, comunidades y provincias.
-- Elaboración propia (método en docs/elaboracion-propia/parquevivienda.md) a partir
-- de parquevivienda_hogares_viviendas:
--   periodo '2015-2020' (hogares de la ECH), '2021-<último>' (hogares de la ECP) y
--   '2015-<último>' (suma de los dos).
--   deficit = hogares netos creados - viviendas terminadas (libres + protegidas);
--   deficit_por_1000_hab con la población a 1 de enero del último año del periodo.
--   viviendas_por_hogar_nuevo = viviendas terminadas / hogares netos creados.
--   vacias_por_hogar_nuevo = viviendas vacías del Censo 2021 / hogares netos creados en
--   2021-<último> (solo ese periodo): cuántas vacías había al empezar por cada hogar
--   que se ha formado después.
-- grupo (solo provincias):
--   'Tensionada' = las 10 provincias (sin contar Ceuta y Melilla, que van en 'Resto')
--     con el alquiler mediano por m² más alto (SERPAVI,
--     vivienda colectiva, último año, mart vivienda_alquiler);
--   'Interior'   = provincias sin litoral (seed parquevivienda_provincias_litoral) salvo
--     Madrid, que no estén entre las tensionadas;
--   'Resto'      = las demás.
with anual as (
    select * from {{ ref('parquevivienda_hogares_viviendas') }}
),

ultimo as (
    select max(anio) as fin from anual
),

periodos as (
    select '2015-2020' as periodo, 2015 as desde, 2020 as hasta
    union all select '2021-' || fin, 2021, fin from ultimo
    union all select '2015-' || fin, 2015, fin from ultimo
),

acum as (
    select p.periodo, p.desde, p.hasta, a.nivel, a.cod,
        count(*) as anios,
        sum(a.hogares_netos) as hogares_netos,
        sum(a.viviendas_terminadas) as viviendas_terminadas,
        sum(a.terminadas_libres) as terminadas_libres,
        sum(a.terminadas_protegidas) as terminadas_protegidas,
        arg_max(a.poblacion, a.anio) as poblacion
    from anual a
    join periodos p on a.anio between p.desde and p.hasta
    group by all
),

alquiler as (
    select cod as cod_prov, alquiler_m2_mediana,
        row_number() over (order by alquiler_m2_mediana desc) as puesto
    from {{ ref('vivienda_alquiler') }}
    where nivel = 'provincia' and tipologia = 'Colectiva' and cod not in ('51', '52')
      and anio = (select max(anio) from {{ ref('vivienda_alquiler') }})
),

vacias as (
    select nivel, cod, vacias from {{ ref('parquevivienda_vacias') }} where nivel <> 'municipio'
)

select
    a.periodo,
    a.desde,
    a.hasta,
    a.nivel,
    a.cod,
    t.nombre,
    t.ruta,
    a.anios,
    a.hogares_netos,
    a.viviendas_terminadas,
    a.terminadas_libres,
    a.terminadas_protegidas,
    a.hogares_netos - a.viviendas_terminadas as deficit,
    a.poblacion,
    1000.0 * a.hogares_netos / a.poblacion as hogares_netos_por_1000_hab,
    1000.0 * a.viviendas_terminadas / a.poblacion as viviendas_terminadas_por_1000_hab,
    1000.0 * (a.hogares_netos - a.viviendas_terminadas) / a.poblacion as deficit_por_1000_hab,
    case when a.hogares_netos > 0 then a.viviendas_terminadas / a.hogares_netos end as viviendas_por_hogar_nuevo,
    case when a.desde = 2021 then v.vacias end as vacias_2021,
    case when a.desde = 2021 and a.hogares_netos > 0 then v.vacias / a.hogares_netos end as vacias_por_hogar_nuevo,
    case when a.nivel = 'provincia' then al.alquiler_m2_mediana end as alquiler_m2_mediana,
    case
        when a.nivel <> 'provincia' then null
        when a.cod in ('51', '52') then 'Resto'
        when al.puesto <= 10 then 'Tensionada'
        when not l.litoral and a.cod <> '28' then 'Interior'
        else 'Resto'
    end as grupo,
    a.periodo || '-' || a.nivel || '-' || a.cod as clave
from acum a
join {{ ref('territorios') }} t on t.nivel = a.nivel and t.cod = a.cod
left join vacias v on v.nivel = a.nivel and v.cod = a.cod
left join alquiler al on a.nivel = 'provincia' and al.cod_prov = a.cod
left join {{ ref('parquevivienda_provincias_litoral') }} l on a.nivel = 'provincia' and l.cod_prov = a.cod
