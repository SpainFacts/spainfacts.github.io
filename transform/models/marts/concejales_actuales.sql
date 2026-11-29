-- Miembros de la corporación de cada municipio en el mandato 2023-2027, alcaldía incluida.
--
-- Orígenes (columna origen), por municipio: el registro si lo trae; si no, Interior:
--   registro_cargos_electos  registro del Ministerio de Política Territorial con la
--                            corporación completa (cargo y fecha de posesión de cada uno).
--   interior_electos_2023    respaldo cuando el portal del registro no la sirve: electos
--                            de las municipales de 2023 (Interior). Cargo «Concejal» y sin
--                            fecha de posesión, salvo la alcaldía vigente, que se toma de
--                            alcaldes_actuales y se casa con su electo por las palabras del
--                            nombre (>= 2 en común). Si el alcalde vigente no está entre los
--                            electos (sustituto que entró en la lista, concejo abierto,
--                            comisión gestora), se añade su fila con origen
--                            'registro_alcaldes'.
-- Familia: la de alcaldes_actuales para la alcaldía (mismo alcalde y misma familia que esa
-- tabla); la de la candidatura de Interior (elecciones_candidaturas, proceso 04202305)
-- para los electos; y la del seed partidos_familias (como stg_alcaldes) para el registro.
with raw as (
    select * from {{ source('raw_corporaciones', 'corporaciones_concejales') }}
),

tokens as (
    select
        *,
        list_distinct(list_filter(
            string_split(trim(regexp_replace(upper(strip_accents(coalesce(nombre, ''))), '[^A-Z]+', ' ', 'g')), ' '),
            x -> length(x) >= 3 and x not in ('DEL', 'LAS', 'LOS')
        )) as nombre_tokens,
        trim(regexp_replace(upper(strip_accents(coalesce(partido_original, ''))), '[^A-Z0-9]+', ' ', 'g')) as partido_clave
    from raw
),

alcaldes as (
    select
        cod_mun, alcalde, cargo, fecha_posesion, partido_original, familia, siglas_familia,
        list_distinct(list_filter(
            string_split(trim(regexp_replace(upper(strip_accents(coalesce(alcalde, ''))), '[^A-Z]+', ' ', 'g')), ' '),
            x -> length(x) >= 3 and x not in ('DEL', 'LAS', 'LOS')
        )) as nombre_tokens
    from {{ ref('alcaldes_actuales') }}
),

candidaturas as (
    select cod_candidatura, familia, siglas_familia
    from {{ ref('elecciones_candidaturas') }}
    where proceso = '04202305'
),

-- electo que es el alcalde vigente (solo en el respaldo de Interior)
casados as (
    select t.cod_mun, t.nombre, t.cod_candidatura
    from tokens t
    join alcaldes a using (cod_mun)
    where t.origen = 'interior_electos_2023'
        and len(list_intersect(t.nombre_tokens, a.nombre_tokens)) >= 2
    qualify row_number() over (
        partition by t.cod_mun
        order by len(list_intersect(t.nombre_tokens, a.nombre_tokens)) desc, t.orden nulls last
    ) = 1
),

-- municipios que salen del respaldo de Interior (el registro no los trae)
mun_interior as (
    select distinct cod_mun from raw where origen = 'interior_electos_2023'
),

electos as (
    select
        t.origen,
        t.cod_mun,
        case when c.nombre is not null then a.alcalde else t.nombre end as nombre,
        t.sexo,
        case when c.nombre is not null then a.cargo else coalesce(t.cargo, 'Concejal') end as cargo,
        case when c.nombre is not null then a.partido_original else t.partido_original end as partido_original,
        case
            when c.nombre is not null then a.familia
            when t.origen = 'interior_electos_2023' then cd.familia
            else pf.familia
        end as familia,
        case
            when c.nombre is not null then a.siglas_familia
            when t.origen = 'interior_electos_2023' then cd.siglas_familia
            else pf.siglas_familia
        end as siglas_familia,
        case when c.nombre is not null then a.fecha_posesion else t.fecha_posesion end as fecha_posesion,
        t.cod_candidatura,
        t.orden as orden_lista,
        t.votos_candidato
    from tokens t
    left join casados c
        on c.cod_mun = t.cod_mun and c.nombre = t.nombre and c.cod_candidatura is not distinct from t.cod_candidatura
    left join alcaldes a on a.cod_mun = t.cod_mun
    left join candidaturas cd on cd.cod_candidatura = t.cod_candidatura
    left join {{ ref('partidos_familias') }} pf
        on pf.partido_original = t.partido_clave
        and (pf.mandato is null or pf.mandato = '2023-2027')
        and (pf.cod_mun is null or pf.cod_mun = t.cod_mun)
    qualify row_number() over (
        partition by t.cod_mun, t.nombre, t.cod_candidatura
        order by (pf.cod_mun is not null) desc, (pf.mandato is not null) desc
    ) = 1
),

alcaldes_sin_electo as (
    select
        'registro_alcaldes' as origen,
        a.cod_mun,
        a.alcalde as nombre,
        null::varchar as sexo,
        a.cargo,
        a.partido_original,
        a.familia,
        a.siglas_familia,
        a.fecha_posesion,
        null::varchar as cod_candidatura,
        null::bigint as orden_lista,
        null::bigint as votos_candidato
    from alcaldes a
    where a.cod_mun not in (select cod_mun from casados)
        -- municipios sin ninguna fila (ni registro ni Interior: concejo abierto) o con
        -- respaldo de Interior en que el alcalde vigente no es un electo de 2023
        and (a.cod_mun in (select cod_mun from mun_interior)
             or a.cod_mun not in (select cod_mun from raw))
),

todos as (
    select * from electos
    union all
    select * from alcaldes_sin_electo
),

municipios as (
    select cod_mun, municipio, cod_prov, cod_ccaa
    from {{ ref('poblacion_municipios') }}
    where sexo = 'Total'
    qualify anio = max(anio) over ()
)

select
    t.cod_mun,
    m.municipio,
    coalesce(m.cod_prov, left(t.cod_mun, 2)) as cod_prov,
    pr.nombre as provincia,
    coalesce(m.cod_ccaa, pr.cod_ccaa) as cod_ccaa,
    cc.nombre as ccaa,
    t.nombre,
    case t.sexo when 'M' then 'Hombre' when 'F' then 'Mujer' when 'H' then 'Hombre' end as sexo,
    t.cargo,
    t.cargo in ('Alcalde', 'Alcalde en Funciones', 'Presidente Gestor') as es_alcalde,
    t.partido_original,
    coalesce(t.familia, 'Independientes y locales') as familia,
    coalesce(t.siglas_familia, 'Ind.') as siglas_familia,
    t.fecha_posesion,
    t.cod_candidatura,
    t.orden_lista,
    t.votos_candidato,
    t.origen
from todos t
left join municipios m using (cod_mun)
left join {{ ref('territorios_provincias') }} pr on pr.cod_prov = coalesce(m.cod_prov, left(t.cod_mun, 2))
left join {{ ref('territorios_ccaa') }} cc on cc.cod_ccaa = coalesce(m.cod_ccaa, pr.cod_ccaa)
