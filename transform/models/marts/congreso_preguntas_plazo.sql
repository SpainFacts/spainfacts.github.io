-- ¿Contesta el Gobierno las preguntas escritas dentro de plazo? Por legislatura y Gobierno (XII-XV),
-- a partir de una muestra aleatoria de fichas de preguntas (stg_congreso_preguntas_muestra).
-- Elaboración propia. Plazo: 20 días hábiles desde la publicación de la pregunta en el BOCG
-- (Reglamento del Congreso, arts. 190 y 90); días hábiles = lunes a viernes sin enero, julio ni agosto.
-- fuera_plazo_pct e ic95_pp: % de contestadas que llegaron en más de 20 días hábiles y semiamplitud del
--   intervalo de confianza al 95 % (aproximación normal con corrección de Agresti, en puntos).
-- al_limite_pct: contestadas en los días hábiles 15 a 20 del plazo.
-- mediana_dias_publicacion_respuesta: días naturales de la llegada de la respuesta a su publicación.
-- fuera_plazo_cierre_pct: lo que saldría contando de la calificación al cierre (sesgo de esa medida).
with m as (
    select * from {{ ref('stg_congreso_preguntas_muestra') }}
    where presidente is not null and fecha_presentada is not null
),
agr as (
    select
        legislatura,
        presidente,
        count(*) as muestra,
        count(*) filter (where contestada) as contestadas,
        count(*) filter (where contestada and dias_habiles > 20) as fuera_plazo,
        count(*) filter (where contestada and dias_habiles between 15 and 20) as al_limite,
        median(dias_habiles) filter (where contestada) as mediana_dias_habiles,
        median(dias_naturales) filter (where contestada) as mediana_dias_naturales,
        median(dias_calificacion_publicacion) as mediana_dias_calificacion_publicacion,
        median(dias_contestacion_cierre) filter (where contestada) as mediana_dias_publicacion_respuesta,
        count(*) filter (where contestada and dias_habiles_cierre > 20) as fuera_plazo_cierre
    from m
    group by legislatura, presidente
)
select
    a.legislatura,
    l.legislatura_romano,
    a.presidente,
    a.muestra,
    a.contestadas,
    a.fuera_plazo,
    100.0 * a.fuera_plazo / nullif(a.contestadas, 0) as fuera_plazo_pct,
    100.0 * 1.96 * sqrt(
        ((a.fuera_plazo + 2.0) / (a.contestadas + 4.0)) * (1 - (a.fuera_plazo + 2.0) / (a.contestadas + 4.0))
        / (a.contestadas + 4.0)
    ) as ic95_pp,
    100.0 * a.al_limite / nullif(a.contestadas, 0) as al_limite_pct,
    a.mediana_dias_habiles,
    a.mediana_dias_naturales,
    a.mediana_dias_calificacion_publicacion,
    a.mediana_dias_publicacion_respuesta,
    100.0 * a.fuera_plazo_cierre / nullif(a.contestadas, 0) as fuera_plazo_cierre_pct
from agr a
join {{ ref('congreso_legislaturas_fechas') }} l on l.legislatura = a.legislatura
where a.contestadas >= 20
order by a.legislatura, a.presidente
