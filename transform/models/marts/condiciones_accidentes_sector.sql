-- Accidentes de trabajo con baja por año y gran sector (Total, Agrario, Industria,
-- Construcción, Servicios).
-- Ministerio de Trabajo, Estadística de Accidentes de Trabajo (anuarios).
-- Elaboración propia:
--   trabajadores_cubiertos = accidentes en jornada / índice de incidencia x 100.000
--     (población afiliada con la contingencia cubierta que usa el Ministerio);
--   mortales_por_100k: publicada hasta 2017; desde entonces mortales / trabajadores_cubiertos;
--   indice_riesgo_mortal: media de 3 años de mortales_por_100k del sector frente a la
--     de España en los mismos años (España = 100).
with s as (
    select * from {{ ref('stg_condiciones_atr') }} where dimension = 'sector'
),

pivote as (
    select
        nivel,
        cod,
        anio,
        max(valor) filter (where ambito = 'jornada' and medida = 'total') as accidentes_jornada,
        max(valor) filter (where ambito = 'jornada' and medida = 'graves') as graves_jornada,
        max(valor) filter (where ambito = 'jornada' and medida = 'mortales') as mortales_jornada,
        max(valor) filter (where ambito = 'itinere' and medida = 'total') as accidentes_itinere,
        max(valor) filter (where ambito = 'itinere' and medida = 'mortales') as mortales_itinere,
        max(valor) filter (where medida = 'incidencia') as incidencia_por_100k,
        max(valor) filter (where medida = 'incidencia_mortal') as mortales_por_100k_publicado
    from s
    group by nivel, cod, anio
),

calculo as (
    select
        *,
        case when incidencia_por_100k > 0 and accidentes_jornada is not null
            then accidentes_jornada * 100000 / incidencia_por_100k end as trabajadores_cubiertos
    from pivote
),

tasas as (
    select
        *,
        coalesce(
            mortales_por_100k_publicado,
            case when trabajadores_cubiertos > 0 then mortales_jornada * 100000 / trabajadores_cubiertos end
        ) as mortales_por_100k,
        case when trabajadores_cubiertos > 0 then graves_jornada * 100000 / trabajadores_cubiertos end
            as graves_por_100k
    from calculo
),

media3 as (
    select
        *,
        avg(mortales_por_100k) over w as mortales_por_100k_3a,
        count(mortales_por_100k) over w as anios_media
    from tasas
    window w as (partition by nivel, cod order by anio rows between 2 preceding and current row)
),

espana as (
    select anio, mortales_por_100k_3a as espana_3a, incidencia_por_100k as espana_incidencia
    from media3
    where cod = 'Total'
)

select
    m.cod as sector,
    case m.cod when 'Total' then 0 when 'Agrario' then 1 when 'Industria' then 2
        when 'Construcción' then 3 else 4 end as orden,
    m.anio,
    cast(round(m.accidentes_jornada) as bigint) as accidentes_jornada,
    cast(round(m.graves_jornada) as bigint) as graves_jornada,
    cast(round(m.mortales_jornada) as bigint) as mortales_jornada,
    cast(round(m.accidentes_itinere) as bigint) as accidentes_itinere,
    cast(round(m.mortales_itinere) as bigint) as mortales_itinere,
    round(m.incidencia_por_100k, 1) as incidencia_por_100k,
    cast(round(m.trabajadores_cubiertos) as bigint) as trabajadores_cubiertos,
    round(m.graves_por_100k, 2) as graves_por_100k,
    round(m.mortales_por_100k, 2) as mortales_por_100k,
    m.mortales_por_100k_publicado is not null as mortalidad_publicada,
    case when m.anios_media = 3 then round(m.mortales_por_100k_3a, 2) end as mortales_por_100k_3a,
    case when m.anios_media = 3 and e.espana_3a > 0
        then round(100 * m.mortales_por_100k_3a / e.espana_3a, 1) end as indice_riesgo_mortal,
    case when e.espana_incidencia > 0
        then round(100 * m.incidencia_por_100k / e.espana_incidencia, 1) end as indice_incidencia,
    m.anio = (select max(anuario) from {{ ref('stg_condiciones_atr') }}) as es_avance,
    m.cod || '-' || m.anio as clave
from media3 as m
left join espana as e on e.anio = m.anio
