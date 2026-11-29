-- Matriz de coincidencia de voto entre grupos parlamentarios, por legislatura (X-XV).
-- Elaboración propia a partir de los datos abiertos de votaciones del Pleno del Congreso.
-- Para cada par de grupos A y B: parte de las votaciones (con voto individual) en que la
-- posición mayoritaria de A y la de B fueron la misma (Sí, No o Abstención), sobre las votaciones
-- en que los dos tuvieron posición (se excluyen 'Dividido' y 'No vota').
-- coincidencia_esperada_pct: la que habría si cada grupo votara al azar con sus propias
--   frecuencias de Sí/No/Abstención en la legislatura (suma de los productos de frecuencias). Sirve
--   de referencia: dos grupos que votan casi siempre Sí coinciden mucho aunque no se pongan de acuerdo.
-- Queda fuera el Grupo Mixto (reúne partidos que votan distinto y su «posición» no es de nadie).
with p as (
    select g.legislatura, g.id_votacion, g.grupo_siglas, g.posicion
    from {{ ref('stg_congreso_votos_grupo') }} g
    join {{ ref('stg_congreso_votaciones') }} v on v.id_votacion = g.id_votacion
    where not v.asentimiento
      and g.posicion in ('Sí', 'No', 'Abstención')
      and not coalesce(g.es_mixto, false)
),
frec as (
    select
        legislatura,
        grupo_siglas,
        count(*) filter (where posicion = 'Sí') / count(*) as f_si,
        count(*) filter (where posicion = 'No') / count(*) as f_no,
        count(*) filter (where posicion = 'Abstención') / count(*) as f_abst,
        count(*) as n
    from p
    group by legislatura, grupo_siglas
),
pares as (
    select
        a.legislatura,
        a.grupo_siglas as grupo_a,
        b.grupo_siglas as grupo_b,
        count(*) as votaciones_comunes,
        100.0 * count(*) filter (where a.posicion = b.posicion) / count(*) as coincidencia_pct
    from p a
    join p b on a.id_votacion = b.id_votacion and a.grupo_siglas <> b.grupo_siglas
    group by a.legislatura, a.grupo_siglas, b.grupo_siglas
)
select
    x.legislatura,
    l.legislatura_romano,
    x.grupo_a,
    sa.grupo_corto as grupo_a_nombre,
    x.grupo_b,
    sb.grupo_corto as grupo_b_nombre,
    sa.orden as orden_a,
    sb.orden as orden_b,
    x.votaciones_comunes,
    x.coincidencia_pct,
    100.0 * (fa.f_si * fb.f_si + fa.f_no * fb.f_no + fa.f_abst * fb.f_abst) as coincidencia_esperada_pct
from pares x
join {{ ref('congreso_legislaturas_fechas') }} l on l.legislatura = x.legislatura
join frec fa on fa.legislatura = x.legislatura and fa.grupo_siglas = x.grupo_a
join frec fb on fb.legislatura = x.legislatura and fb.grupo_siglas = x.grupo_b
left join {{ ref('congreso_grupos') }} sa on sa.legislatura = x.legislatura and sa.grupo_siglas = x.grupo_a
left join {{ ref('congreso_grupos') }} sb on sb.legislatura = x.legislatura and sb.grupo_siglas = x.grupo_b
-- grupos con presencia en casi toda la legislatura (evita grupos efímeros con pocas votaciones)
where x.votaciones_comunes >= 100
order by x.legislatura, sa.orden, sb.orden
