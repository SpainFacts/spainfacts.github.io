-- Preguntas al Gobierno con respuesta escrita (legislaturas XII-XV), una fila por pregunta, con
-- el Gobierno al que se dirigieron y cuánto tardó su tramitación completa.
-- contestada: el Congreso la da por «Tramitado por completo» (se recibió la contestación).
-- dias_hasta_cierre: de la calificación por la Mesa al cierre. OJO: el cierre es la fecha en que el
--   BOCG publica la respuesta, una o dos semanas después de que llegue; el export del buscador no
--   trae la fecha de llegada. El plazo del art. 190 (20 días hábiles desde la publicación de la
--   pregunta) se mide con la muestra de fichas (stg_congreso_preguntas_muestra), no aquí.
-- Gobierno: el del presidente en ejercicio el día de la calificación (seed congreso_gobiernos).
with p as (
    select
        legislatura,
        id_iniciativa,
        fecha_presentada,
        fecha_calificada,
        fecha_cierre,
        resultado,
        -- el autor viene como «Apellidos, Nombre (GV (EAJ-PNV))»: la ingesta se queda con lo de dentro
        case trim(split_part(grupos_autores, ',', 1))
            when 'EAJ-PNV' then 'GV (EAJ-PNV)'
            else trim(split_part(grupos_autores, ',', 1))
        end as grupo_siglas,
        grupos_autores
    from {{ source('raw_congreso', 'congreso_preguntas') }}
    qualify row_number() over (partition by legislatura, id_iniciativa order by fecha_cierre desc nulls last) = 1
)
select
    p.legislatura,
    p.id_iniciativa,
    p.fecha_presentada,
    p.fecha_calificada,
    p.fecha_cierre,
    p.resultado,
    p.grupo_siglas,
    s.grupo_corto,
    s.siglas_familia,
    p.resultado like 'Tramitado por completo%' as contestada,
    p.resultado like 'Caducad%' as caducada,
    p.resultado like 'Retirad%' as retirada,
    g.presidente,
    g.partido as partido_presidente,
    case when p.resultado like 'Tramitado por completo%' then date_diff('day', p.fecha_calificada, p.fecha_cierre) end as dias_hasta_cierre
from p
left join {{ ref('congreso_gobiernos') }} g
    on g.legislatura = p.legislatura and p.fecha_calificada between g.desde and g.hasta
left join {{ ref('congreso_grupos') }} s
    on s.legislatura = p.legislatura and s.grupo_siglas = p.grupo_siglas
