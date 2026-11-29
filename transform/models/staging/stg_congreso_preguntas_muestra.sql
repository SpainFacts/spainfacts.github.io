-- Muestra aleatoria de preguntas escritas (legislaturas XII-XV) leída de la ficha de cada pregunta,
-- que sí trae las fechas de cada trámite:
--   fecha_publicacion  = fin del trámite «Publicación» en el BOCG: desde aquí corre el plazo.
--   fecha_contestacion = fin del trámite «Gobierno / Contestación»: llega la respuesta (o caduca).
--   fecha_cierre       = fin de «Concluido»: el BOCG publica la respuesta (una o dos semanas después).
-- Plazo (Reglamento del Congreso, art. 190): 20 días desde la publicación; art. 90: días hábiles,
-- sin contar enero, julio ni agosto. Aquí: de lunes a viernes fuera de esos meses, sin festivos.
with cal as (
    select
        cast(d as date) as dia,
        sum(case when dayofweek(d) between 1 and 5 and month(d) not in (1, 7, 8) then 1 else 0 end)
            over (order by d) as habiles_acum
    from generate_series(timestamp '2011-01-01', timestamp '2028-12-31', interval 1 day) t(d)
),
m as (
    select *
    from {{ source('raw_congreso', 'congreso_preguntas_muestra') }}
    qualify row_number() over (partition by legislatura, id_iniciativa order by fecha_cierre desc nulls last) = 1
)
select
    m.legislatura,
    m.id_iniciativa,
    m.fecha_presentada,
    m.fecha_calificada,
    m.fecha_publicacion,
    m.fecha_contestacion,
    m.fecha_cierre,
    m.resultado,
    coalesce(m.resultado like 'Tramitado por completo%', false) and m.fecha_contestacion is not null as contestada,
    g.presidente,
    date_diff('day', m.fecha_calificada, m.fecha_publicacion) as dias_calificacion_publicacion,
    date_diff('day', m.fecha_contestacion, m.fecha_cierre) as dias_contestacion_cierre,
    date_diff('day', m.fecha_publicacion, m.fecha_contestacion) as dias_naturales,
    c2.habiles_acum - c1.habiles_acum as dias_habiles,
    -- estimación que se aplica al conjunto de preguntas (stg_congreso_preguntas), para ver su acierto
    c4.habiles_acum - c3.habiles_acum as dias_habiles_cierre
from m
left join {{ ref('congreso_gobiernos') }} g
    on g.legislatura = m.legislatura and m.fecha_publicacion between g.desde and g.hasta
left join cal c1 on c1.dia = m.fecha_publicacion
left join cal c2 on c2.dia = m.fecha_contestacion
left join cal c3 on c3.dia = m.fecha_calificada
left join cal c4 on c4.dia = m.fecha_cierre
