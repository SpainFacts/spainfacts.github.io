-- ELABORACIÓN PROPIA (método en docs/elaboracion-propia/escuela.md).
-- Una fila por comunidad (y España) que cruza resultados PISA con recursos y trayectoria
-- escolar, para describir la relación sin atribuir causalidad:
--   pisa_matematicas_2022 / _2018, pisa_ciencias_2018: INEE (informes españoles de PISA)
--   pisa_brecha_privada_publica: puntos de matemáticas 2022 de la privada sobre la pública (sin
--     descontar el nivel socioeconómico)
--   pisa_cambio_matematicas: 2022 - 2018
--   gasto_alumno_medio_eur_real: media 2013-2022 del gasto por alumno en la pública
--     (escuela_gasto_ccaa), en euros constantes; los años en que estudiaron los evaluados
--   alumnos_por_profesor_publica, alumnos_por_grupo_eso_publica, idoneidad_15_pct,
--     repetidores_eso_pct: curso 2021-22 (año 2022), el de la prueba
--   pisa_esperada_por_gasto y pisa_diferencia_esperada: recta de mínimos cuadrados de la
--     media de matemáticas 2022 sobre el gasto medio por alumno, ajustada con las 17
--     comunidades (sin Ceuta ni Melilla); la diferencia es lo que cada comunidad saca por
--     encima (+) o por debajo (-) de la recta. Es una descripción, no un efecto causal.
with pisa as (
    select
        cod,
        max(puntuacion) filter (where anio = 2022 and competencia = 'Matemáticas' and grupo = 'Total') as pisa_matematicas_2022,
        max(puntuacion) filter (where anio = 2018 and competencia = 'Matemáticas' and grupo = 'Total') as pisa_matematicas_2018,
        max(puntuacion) filter (where anio = 2018 and competencia = 'Ciencias' and grupo = 'Total') as pisa_ciencias_2018,
        max(puntuacion) filter (where anio = 2022 and competencia = 'Matemáticas' and grupo = 'Privada')
          - max(puntuacion) filter (where anio = 2022 and competencia = 'Matemáticas' and grupo = 'Pública') as pisa_brecha_privada_publica
    from {{ ref('escuela_pisa_ccaa') }}
    group by cod
),

gasto as (
    select cod_ccaa as cod, avg(gasto_por_alumno_eur_real) as gasto_alumno_medio_eur_real, max(anio_base) as anio_base
    from {{ ref('escuela_gasto_ccaa') }}
    where anio between 2013 and 2022
    group by 1
),

recursos as (
    select
        p.cod,
        max(p.alumnos_por_profesor) filter (where p.titularidad = 'Pública') as alumnos_por_profesor_publica
    from {{ ref('escuela_profesorado') }} p
    where p.anio = 2022
    group by 1
),

aulas as (
    select cod, max(alumnos_por_grupo) as alumnos_por_grupo_eso_publica
    from {{ ref('escuela_aulas') }}
    where anio = 2022 and etapa = 'ESO' and titularidad = 'Pública'
    group by 1
),

trayectoria as (
    select
        i.cod,
        max(i.idoneidad_pct) as idoneidad_15_pct
    from {{ ref('escuela_idoneidad') }} i
    where i.anio = 2022 and i.edad = 15 and i.sexo = 'Total'
    group by 1
),

repeticion as (
    select cod, max(repetidores_pct) as repetidores_eso_pct
    from {{ ref('escuela_repetidores') }}
    where anio = 2022 and etapa = 'ESO' and curso_grado = 'Todos' and titularidad = 'Todos'
    group by 1
),

base as (
    select
        t.nivel,
        t.cod,
        t.nombre,
        p.pisa_matematicas_2022,
        p.pisa_matematicas_2018,
        p.pisa_matematicas_2022 - p.pisa_matematicas_2018 as pisa_cambio_matematicas,
        p.pisa_ciencias_2018,
        p.pisa_brecha_privada_publica,
        g.gasto_alumno_medio_eur_real,
        g.anio_base,
        r.alumnos_por_profesor_publica,
        a.alumnos_por_grupo_eso_publica,
        tr.idoneidad_15_pct,
        rp.repetidores_eso_pct
    from {{ ref('territorios') }} t
    join pisa p on p.cod = t.cod
    left join gasto g on g.cod = t.cod
    left join recursos r on r.cod = t.cod
    left join aulas a on a.cod = t.cod
    left join trayectoria tr on tr.cod = t.cod
    left join repeticion rp on rp.cod = t.cod
    where (t.nivel = 'ccaa' or (t.nivel = 'pais' and t.cod = '00'))
),

recta as (
    select
        regr_slope(pisa_matematicas_2022, gasto_alumno_medio_eur_real) as pendiente,
        regr_intercept(pisa_matematicas_2022, gasto_alumno_medio_eur_real) as ordenada
    from base
    where nivel = 'ccaa' and cod not in ('18', '19')
)

select
    b.*,
    case when b.nivel = 'ccaa' and b.cod not in ('18', '19')
         then r.ordenada + r.pendiente * b.gasto_alumno_medio_eur_real end as pisa_esperada_por_gasto,
    case when b.nivel = 'ccaa' and b.cod not in ('18', '19')
         then b.pisa_matematicas_2022 - (r.ordenada + r.pendiente * b.gasto_alumno_medio_eur_real) end as pisa_diferencia_esperada
from base b
cross join recta r
