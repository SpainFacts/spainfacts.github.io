-- Muertes atribuibles a la contaminación del aire por país y año (EEA, «Harm to human
-- health from air pollution», escenario de referencia de las guías de la OMS de 2021):
-- muertes por todas las causas atribuibles a la exposición prolongada a PM2.5 y NO2
-- (población de 30 años o más) por encima de la guía de la OMS (5 y 10 µg/m³) y a la
-- exposición a corto plazo al ozono (SOMO35, todas las edades), con su intervalo de
-- confianza del 95 %, y concentración media ponderada por población.
-- muertes_por_100k_hab: sobre la población media del país (Eurostat, ref poblacion_paises;
--   si falta, la de la malla de población de la EEA, que es algo menor).
-- conc_ponderada_ugm3: µg/m³ para PM2.5 y NO2; en el ozono es SOMO35 (µg/m³·día) y va
--   en somo35_ugm3_dia.
-- Fila de la UE-27 (cod_pais EU27_2020) sumando los 27 Estados miembros (la
-- concentración, ponderada por la población de cada país).
-- No sumar contaminantes: sus muertes se solapan en parte.
with base as (
    select
        s.cod_eea as cod_pais,
        s.anio,
        s.contaminante,
        s.poblacion,
        s.conc_ponderada,
        s.muertes,
        s.muertes_min,
        s.muertes_max
    from {{ source('raw_aire', 'aire_salud_paises') }} s
    where (s.contaminante in ('PM2.5', 'NO2') and s.agregacion = 'P1Y')
       or (s.contaminante = 'O3' and s.agregacion = 'SOMO35')
),

ue as (
    select
        'EU27_2020' as cod_pais,
        b.anio,
        b.contaminante,
        sum(b.poblacion) as poblacion,
        sum(b.conc_ponderada * b.poblacion) / sum(b.poblacion) as conc_ponderada,
        sum(b.muertes) as muertes,
        sum(b.muertes_min) as muertes_min,
        sum(b.muertes_max) as muertes_max
    from base b
    join {{ ref('paises_iso') }} p on p.cod_pais = b.cod_pais and p.es_ue
    group by b.anio, b.contaminante
    having count(*) = 27
),

todo as (
    select * from base
    union all
    select * from ue
)

select
    t.cod_pais,
    p.pais,
    coalesce(p.es_ue, false) as es_ue,
    t.anio,
    t.contaminante,
    case when t.contaminante <> 'O3' then round(t.conc_ponderada, 1) end as conc_ponderada_ugm3,
    case when t.contaminante = 'O3' then round(t.conc_ponderada, 0) end as somo35_ugm3_dia,
    t.muertes,
    t.muertes_min,
    t.muertes_max,
    round(1e5 * t.muertes / coalesce(pp.poblacion, t.poblacion), 1) as muertes_por_100k_hab,
    coalesce(pp.poblacion, t.poblacion) as poblacion
from todo t
join {{ ref('paises_iso') }} p on p.cod_pais = t.cod_pais
left join {{ ref('poblacion_paises') }} pp on pp.cod_pais = t.cod_pais and pp.anio = t.anio
