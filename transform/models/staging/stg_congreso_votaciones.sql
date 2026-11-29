-- Votaciones del Pleno del Congreso (legislaturas X-XV), una fila por votación, con su tipo,
-- su resultado y el Gobierno en ejercicio ese día.
-- resultado: 'Aprobada' si hay más síes que noes (mayoría simple) o si fue por asentimiento;
--   'Rechazada' en otro caso (el empate se repite y, si persiste, decae: cuenta como rechazada).
--   Excepción: las votaciones de conjunto de leyes orgánicas y las de investidura en primera
--   votación necesitan mayoría absoluta (176 síes); se marca con requiere_mayoria_absoluta y se
--   aplica ese umbral. La votación de investidura en segunda votación y el resto, mayoría simple.
-- tipo: categoría a partir del título del punto del orden del día que da el JSON.
with v as (
    select
        legislatura,
        fecha,
        sesion,
        numero,
        cast(legislatura as varchar) || '-' || lpad(cast(sesion as varchar), 3, '0') || '-'
            || lpad(cast(numero as varchar), 3, '0') as id_votacion,
        titulo,
        texto,
        coalesce(asentimiento, false) as asentimiento,
        coalesce(a_favor, 0) as a_favor,
        coalesce(en_contra, 0) as en_contra,
        coalesce(abstenciones, 0) as abstenciones,
        coalesce(no_votan, 0) as no_votan,
        presentes,
        lower(strip_accents(coalesce(titulo, '') || ' ' || coalesce(texto, '') || ' ' || coalesce(subgrupo, '')
            || ' ' || coalesce(texto_subgrupo, ''))) as t
    from {{ source('raw_congreso', 'congreso_votaciones') }}
    -- algún JSON viene repetido en dos ZIP del mismo día
    qualify row_number() over (partition by legislatura, sesion, numero order by fecha) = 1
),
clasificada as (
    select
        *,
        case
            when lower(strip_accents(titulo)) like '%convenios internacionales%' then 'Tratados y convenios internacionales'
            when lower(strip_accents(titulo)) like 'presupuestos generales del estado%' then 'Presupuestos Generales del Estado'
            when lower(strip_accents(titulo)) like '%estado de la nacion%' then 'Debate del estado de la Nación'
            when lower(strip_accents(titulo)) like '%comisiones%' and lower(strip_accents(titulo)) not like '%iniciativas legislativas%'
                and lower(strip_accents(titulo)) not like '%dictamen%' then 'Comisiones y subcomisiones'
            when t like '%investidura%' then 'Investidura'
            when t like '%mocion de censura%' then 'Moción de censura'
            when t like '%convalidacion%' and t like '%decreto%ley%' then 'Convalidación de decretos-ley'
            when t like '%presupuestos generales%' and t like '%totalidad%' then 'Presupuestos: enmiendas a la totalidad'
            when t like '%totalidad%' then 'Enmiendas a la totalidad'
            when t like '%toma en consideracion%' then 'Toma en consideración de proposiciones de ley'
            when t like '%proposicion%no de ley%' or t like '%proposiciones no de ley%' then 'Proposiciones no de ley'
            when t like '%mocion%' then 'Mociones'
            when t like '%dictamen%' or t like '%votacion de conjunto%' or t like '%enmiendas del senado%'
                or t like '%proyecto de ley%' or t like '%proposicion de ley%' or t like '%organica%'
                then 'Leyes: dictámenes, enmiendas y votaciones de conjunto'
            when t like '%convenio%' or t like '%tratado%' or t like '%acuerdo internacional%'
                then 'Tratados y convenios internacionales'
            else 'Otras'
        end as tipo,
        (t like '%votacion de conjunto%' and t like '%organica%')
            or (t like '%investidura%' and t not like '%segunda votacion%') as requiere_mayoria_absoluta
    from v
)
select
    c.legislatura,
    c.fecha,
    c.sesion,
    c.numero,
    c.id_votacion,
    c.titulo,
    c.texto,
    c.tipo,
    c.asentimiento,
    c.requiere_mayoria_absoluta,
    c.a_favor,
    c.en_contra,
    c.abstenciones,
    c.no_votan,
    case
        when c.asentimiento then 'Aprobada'
        when c.requiere_mayoria_absoluta and c.a_favor >= 176 then 'Aprobada'
        when c.requiere_mayoria_absoluta then 'Rechazada'
        when c.a_favor > c.en_contra then 'Aprobada'
        else 'Rechazada'
    end as resultado,
    g.presidente,
    g.partido as partido_presidente,
    g.grupo_presidente,
    g.grupo_socio,
    g.en_funciones
from clasificada c
left join {{ ref('congreso_gobiernos') }} g
    on c.legislatura = g.legislatura and c.fecha between g.desde and g.hasta
