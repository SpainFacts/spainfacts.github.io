-- Cómo vota cada grupo parlamentario, por legislatura (X-XV). Solo votaciones con voto
-- individual (sin las de asentimiento).
-- si_pct / no_pct / abstencion_pct: parte de las votaciones en que la mayoría del grupo votó así.
-- participacion_pct: votos emitidos (sí, no, abstención) sobre los diputados del grupo llamados
--   a votar en cada votación (incluye ausencias, voto telemático no emitido...).
-- disciplina_pct: media, por votación, de la parte de los diputados del grupo que votaron como la
--   mayoría de su grupo.
-- lado_ganador_pct: votaciones en que la posición del grupo coincide con el resultado (Sí y
--   aprobada, No y rechazada) sobre las votaciones en que votó Sí o No.
-- coincide_gobierno_pct: votaciones en que el grupo votó lo mismo que el grupo del presidente del
--   Gobierno (no se calcula para el propio grupo del presidente).
with g as (
    select
        g.*,
        v.resultado,
        v.grupo_presidente,
        gp.posicion as posicion_gobierno
    from {{ ref('stg_congreso_votos_grupo') }} g
    join {{ ref('stg_congreso_votaciones') }} v on v.id_votacion = g.id_votacion
    left join {{ ref('stg_congreso_votos_grupo') }} gp
        on gp.id_votacion = g.id_votacion and gp.grupo_siglas = v.grupo_presidente
    where not v.asentimiento
)
select
    g.legislatura,
    l.legislatura_romano,
    g.grupo_siglas,
    s.grupo,
    s.grupo_corto,
    s.siglas_familia,
    b.bloque,
    coalesce(b.color, s.color) as color,
    s.es_mixto,
    round(median(g.miembros)) as diputados_mediana,
    count(*) as votaciones,
    100.0 * count(*) filter (where g.posicion = 'Sí') / count(*) as si_pct,
    100.0 * count(*) filter (where g.posicion = 'No') / count(*) as no_pct,
    100.0 * count(*) filter (where g.posicion = 'Abstención') / count(*) as abstencion_pct,
    100.0 * count(*) filter (where g.posicion = 'Dividido') / count(*) as dividido_pct,
    100.0 * sum(g.votan) / nullif(sum(g.miembros), 0) as participacion_pct,
    avg(g.disciplina_pct) as disciplina_pct,
    100.0 * count(*) filter (where (g.posicion = 'Sí' and g.resultado = 'Aprobada') or (g.posicion = 'No' and g.resultado = 'Rechazada'))
        / nullif(count(*) filter (where g.posicion in ('Sí', 'No')), 0) as lado_ganador_pct,
    case when bool_and(g.grupo_siglas <> g.grupo_presidente) or count(*) filter (where g.grupo_siglas <> g.grupo_presidente) > 0.5 * count(*)
        then 100.0 * count(*) filter (where g.grupo_siglas <> g.grupo_presidente and g.posicion = g.posicion_gobierno)
            / nullif(count(*) filter (where g.grupo_siglas <> g.grupo_presidente and g.posicion_gobierno is not null), 0)
    end as coincide_gobierno_pct
from g
join {{ ref('congreso_legislaturas_fechas') }} l on l.legislatura = g.legislatura
left join {{ ref('congreso_grupos') }} s on s.legislatura = g.legislatura and s.grupo_siglas = g.grupo_siglas
left join {{ ref('elecciones_bloques') }} b on b.siglas_familia = s.siglas_familia
group by all
order by g.legislatura, votaciones desc
