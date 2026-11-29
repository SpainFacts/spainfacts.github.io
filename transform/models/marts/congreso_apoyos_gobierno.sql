-- ¿Con quién saca adelante el Gobierno sus votaciones? Por legislatura y presidente (X-XV).
-- Elaboración propia a partir de los datos abiertos de votaciones del Pleno del Congreso.
-- Base: votaciones con voto individual en las que el grupo del presidente del Gobierno votó Sí
-- y que se aprobaron (mayoría simple, o absoluta cuando la exige la votación).
-- apoyo_pct: parte de esas votaciones en que la mayoría del grupo votó también Sí.
-- decisivo_pct: parte en que los síes del grupo fueron necesarios: sin ellos (si se hubieran
--   abstenido) la votación no habría salido (a_favor - síes del grupo <= en_contra, o por debajo de
--   176 en las de mayoría absoluta).
-- Las derrotas del Gobierno están en congreso_votaciones.gobierno_pierde.
with base as (
    select v.*
    from {{ ref('stg_congreso_votaciones') }} v
    join {{ ref('stg_congreso_votos_grupo') }} gp
        on gp.id_votacion = v.id_votacion and gp.grupo_siglas = v.grupo_presidente
    where not v.asentimiento and gp.posicion = 'Sí' and v.resultado = 'Aprobada'
),
por_grupo as (
    select
        b.legislatura,
        b.presidente,
        b.partido_presidente,
        g.grupo_siglas,
        count(*) as votaciones,
        100.0 * count(*) filter (where g.posicion = 'Sí') / count(*) as apoyo_pct,
        100.0 * count(*) filter (where g.si > 0 and (
            (not b.requiere_mayoria_absoluta and b.a_favor - g.si <= b.en_contra)
            or (b.requiere_mayoria_absoluta and b.a_favor - g.si < 176))) / count(*) as decisivo_pct
    from base b
    join {{ ref('stg_congreso_votos_grupo') }} g on g.id_votacion = b.id_votacion
    where g.grupo_siglas <> b.grupo_presidente
    group by all
)
select
    p.legislatura,
    l.legislatura_romano,
    p.presidente,
    p.partido_presidente,
    p.grupo_siglas,
    s.grupo_corto,
    s.siglas_familia,
    b.bloque,
    coalesce(b.color, s.color) as color,
    s.es_mixto,
    p.votaciones,
    p.apoyo_pct,
    p.decisivo_pct
from por_grupo p
join {{ ref('congreso_legislaturas_fechas') }} l on l.legislatura = p.legislatura
left join {{ ref('congreso_grupos') }} s on s.legislatura = p.legislatura and s.grupo_siglas = p.grupo_siglas
left join {{ ref('elecciones_bloques') }} b on b.siglas_familia = s.siglas_familia
where p.votaciones >= 30
