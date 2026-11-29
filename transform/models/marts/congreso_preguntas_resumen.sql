-- Preguntas escritas al Gobierno por legislatura, Gobierno y grupo que pregunta (XII-XV).
-- Elaboración propia a partir del buscador de iniciativas del Congreso (ver stg_congreso_preguntas
-- para el cómputo de plazos). Incluye una fila por legislatura y Gobierno con todos los grupos
-- (grupo_siglas = 'Total').
-- contestadas_pct: contestadas sobre registradas (las demás caducaron con la disolución, se
--   retiraron, no se admitieron o siguen abiertas).
-- mediana_dias_cierre: mediana de días naturales de la calificación al cierre (publicación de la
--   respuesta en el BOCG), contestadas. No es el plazo del Gobierno: ver congreso_preguntas_plazo.
-- mas_de_60_dias_pct: contestadas cuyo cierre llega más de 60 días naturales después de la calificación.
with base as (
    select * from {{ ref('stg_congreso_preguntas') }} where presidente is not null
),
agr as (
    select
        legislatura, presidente, partido_presidente,
        grupo_siglas, any_value(grupo_corto) as grupo_corto, any_value(siglas_familia) as siglas_familia,
        count(*) as preguntas,
        count(*) filter (where contestada) as contestadas,
        count(*) filter (where caducada) as caducadas,
        count(*) filter (where retirada) as retiradas,
        median(dias_hasta_cierre) as mediana_dias_cierre,
        100.0 * count(*) filter (where dias_hasta_cierre > 60) / nullif(count(*) filter (where contestada), 0) as mas_de_60_dias_pct
    from base
    group by legislatura, presidente, partido_presidente, grupo_siglas
    union all
    select
        legislatura, presidente, partido_presidente,
        'Total', 'Todos los grupos', null,
        count(*),
        count(*) filter (where contestada),
        count(*) filter (where caducada),
        count(*) filter (where retirada),
        median(dias_hasta_cierre),
        100.0 * count(*) filter (where dias_hasta_cierre > 60) / nullif(count(*) filter (where contestada), 0)
    from base
    group by legislatura, presidente, partido_presidente
)
select
    a.legislatura,
    l.legislatura_romano,
    a.presidente,
    a.partido_presidente,
    a.grupo_siglas,
    coalesce(a.grupo_corto, a.grupo_siglas) as grupo_corto,
    a.siglas_familia,
    b.bloque,
    a.preguntas,
    a.contestadas,
    100.0 * a.contestadas / a.preguntas as contestadas_pct,
    a.caducadas,
    a.retiradas,
    a.mediana_dias_cierre,
    a.mas_de_60_dias_pct
from agr a
join {{ ref('congreso_legislaturas_fechas') }} l on l.legislatura = a.legislatura
left join {{ ref('elecciones_bloques') }} b on b.siglas_familia = a.siglas_familia
where a.preguntas >= 20
order by a.legislatura, a.presidente, a.preguntas desc
