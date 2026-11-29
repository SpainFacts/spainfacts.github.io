-- Absorción de los fondos europeos de los programas regionales de cada comunidad autónoma (elaboración
-- propia a partir de la Cohesion Open Data Platform de la Comisión Europea): importe UE planificado y pagos
-- acumulados de la UE por comunidad, fondo, periodo de programación y año. Solo programas de una
-- comunidad (FEDER, FSE/FSE+ y, en 2014-2020, FEADER); los plurirregionales y estatales no se reparten.
with p as (
    select
        c.periodo, c.anio, c.programa, f.fondo_cod, f.fondo, f.grupo,
        c.planificado_eur, c.pagado_eur,
        regexp_replace(lower(strip_accents(trim(split_part(c.programa, ' - ', 1)))), '[^a-z]', '', 'g') as clave
    from {{ source('raw_fondosue', 'fondosue_cohesion_programas_es') }} c
    join {{ ref('fondosue_fondos') }} f on f.fondo_fuente = c.fondo
    where f.grupo <> 'Excluido'
),
m as (
    select *,
        case clave
            when 'andalucia' then '01' when 'aragon' then '02' when 'asturias' then '03'
            when 'baleares' then '04' when 'canarias' then '05' when 'cantabria' then '06'
            when 'castillayleon' then '07' when 'castillaleon' then '07'
            when 'castillalamancha' then '08' when 'cataluna' then '09'
            when 'valenciana' then '10' when 'valencia' then '10'
            when 'extremadura' then '11' when 'extermadura' then '11'
            when 'galicia' then '12' when 'madrid' then '13' when 'murcia' then '14'
            when 'navarra' then '15' when 'paisvasco' then '16' when 'larioja' then '17'
            when 'ceuta' then '18' when 'melilla' then '19'
        end as cod_ccaa
    from p
),
a as (
    select periodo, anio, cod_ccaa, fondo_cod, min(fondo) as fondo,
           sum(planificado_eur) / 1e6 as planificado_meur, sum(pagado_eur) / 1e6 as pagado_meur
    from m where cod_ccaa is not null
    group by 1, 2, 3, 4
    union all
    select periodo, anio, cod_ccaa, 'TOTAL', 'Total de programas regionales',
           sum(planificado_eur) / 1e6, sum(pagado_eur) / 1e6
    from m where cod_ccaa is not null
    group by 1, 2, 3
),
pob as (
    select cod, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'ccaa' and sexo = 'Total'
      and anio = (select max(anio) from {{ ref('poblacion_territorios') }})
)
select
    a.periodo,
    a.anio,
    a.anio = (select max(anio) from a) as es_parcial,
    a.cod_ccaa,
    t.nombre as ccaa,
    a.fondo_cod,
    a.fondo,
    a.planificado_meur,
    a.pagado_meur,
    100 * a.pagado_meur / nullif(a.planificado_meur, 0) as absorcion_pct,
    1e6 * a.planificado_meur / pob.poblacion as planificado_eur_hab,
    1e6 * a.pagado_meur / pob.poblacion as pagado_eur_hab
from a
left join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = a.cod_ccaa
left join pob on pob.cod = a.cod_ccaa
