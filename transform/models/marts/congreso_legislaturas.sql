-- Una fila por legislatura (I-XV): quién formó el Congreso y cuánta actividad hubo.
-- Composición: diputados que tomaron posesión al empezar la legislatura (iniciales: alta hasta
-- 7 días después de la constitución) y sustitutos que entraron después.
-- mujeres_pct, nuevos_pct y edad_media se calculan sobre los iniciales.
-- Actividad (X-XV): votaciones del Pleno, preguntas escritas registradas (XII-XV) e
-- iniciativas legislativas aprobadas (X-XV).
with dip as (
    select
        legislatura,
        legislatura_romano,
        count(*) filter (where inicial) as diputados_iniciales,
        count(*) filter (where not inicial) as sustitutos,
        100.0 * count(*) filter (where inicial and sexo = 'Mujer') / nullif(count(*) filter (where inicial), 0) as mujeres_pct,
        100.0 * count(*) filter (where inicial and nuevo) / nullif(count(*) filter (where inicial and nuevo is not null), 0) as nuevos_pct,
        avg(edad) filter (where inicial) as edad_media,
        count(edad) filter (where inicial) as diputados_con_edad
    from {{ ref('stg_congreso_diputados') }}
    group by legislatura, legislatura_romano
),
vot as (
    select legislatura, count(*) as votaciones, count(distinct fecha) as dias_con_votaciones
    from {{ ref('stg_congreso_votaciones') }}
    group by legislatura
),
preg as (
    select legislatura, count(*) as preguntas_escritas
    from {{ source('raw_congreso', 'congreso_preguntas') }}
    group by legislatura
),
leyes as (
    select legislatura, count(*) as leyes_aprobadas
    from {{ ref('congreso_iniciativas_legislativas') }}
    where aprobada
    group by legislatura
)
select
    l.legislatura,
    l.legislatura_romano,
    l.inicio,
    l.fin,
    cast(year(l.inicio) as integer) as anio_inicio,
    cast(year(l.fin) as integer) as anio_fin,
    round(date_diff('day', l.inicio, l.fin) / 365.25, 2) as duracion_anios,
    d.diputados_iniciales,
    d.sustitutos,
    d.mujeres_pct,
    d.nuevos_pct,
    case when d.diputados_con_edad >= 0.8 * d.diputados_iniciales then d.edad_media end as edad_media,
    v.votaciones,
    v.dias_con_votaciones,
    v.votaciones / (date_diff('day', l.inicio, l.fin) / 365.25) as votaciones_por_anio,
    p.preguntas_escritas,
    p.preguntas_escritas / (date_diff('day', l.inicio, l.fin) / 365.25) as preguntas_por_anio,
    y.leyes_aprobadas,
    y.leyes_aprobadas / (date_diff('day', l.inicio, l.fin) / 365.25) as leyes_por_anio
from {{ ref('congreso_legislaturas_fechas') }} l
left join dip d on d.legislatura = l.legislatura
left join vot v on v.legislatura = l.legislatura
left join preg p on p.legislatura = l.legislatura
left join leyes y on y.legislatura = l.legislatura
order by l.legislatura
