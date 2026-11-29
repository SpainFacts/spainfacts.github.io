-- Diputados por circunscripción (provincia, Ceuta y Melilla) y legislatura (I-XV): escaños,
-- mujeres y habitantes por escaño.
-- Elaboración propia: habitantes_por_escano = población de la provincia el 1 de enero del año en
-- que empezó la legislatura (INE, mother.poblacion_territorios; desde 1996, padrón continuo) /
-- escaños iniciales. indice_representacion = (escaños / 350) / (población / población de España):
-- 1 = la provincia tiene los escaños que le tocarían en proporción a su población; 2 = el doble.
-- escanos: diputados iniciales (los elegidos que tomaron posesión al constituirse la cámara (alta hasta 7 días después)).
with d as (
    select
        s.legislatura,
        s.legislatura_romano,
        lpad(cast(r.id_circunscripcion as varchar), 2, '0') as cod_prov,
        count(*) filter (where s.inicial) as escanos,
        count(*) filter (where s.inicial and s.sexo = 'Mujer') as mujeres
    from {{ ref('stg_congreso_diputados') }} s
    join {{ source('raw_congreso', 'congreso_diputados') }} r
        on r.legislatura = s.legislatura and r.cod_parlamentario = s.cod_parlamentario
    group by all
),
l as (
    select legislatura, cast(year(inicio) as integer) as anio_inicio
    from {{ ref('congreso_legislaturas_fechas') }}
),
pob as (
    select anio, nivel, cod, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total' and nivel in ('provincia', 'pais')
)
select
    d.legislatura,
    d.legislatura_romano,
    l.anio_inicio,
    d.cod_prov,
    t.nombre as provincia,
    d.escanos,
    100.0 * d.mujeres / nullif(d.escanos, 0) as mujeres_pct,
    p.poblacion,
    p.poblacion / nullif(d.escanos, 0) as habitantes_por_escano,
    (d.escanos / 350.0) / (p.poblacion / e.poblacion) as indice_representacion
from d
join l on l.legislatura = d.legislatura
left join {{ ref('territorios') }} t on t.nivel = 'provincia' and t.cod = d.cod_prov
left join pob p on p.nivel = 'provincia' and p.cod = d.cod_prov and p.anio = l.anio_inicio
left join pob e on e.nivel = 'pais' and e.anio = l.anio_inicio
where d.escanos > 0
order by d.legislatura, d.cod_prov
