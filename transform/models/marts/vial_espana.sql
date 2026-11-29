-- Siniestralidad vial en España por año: fallecidos (DGT a 30 días desde 1993; OCDE/ITF a 24 horas
-- de 1970 a 1992), heridos, accidentes, tasas por habitante, por vehículo del parque y por distancia
-- recorrida, y la elaboración propia «vidas ahorradas» frente a la tasa por habitante de 2003.
with dgt as (
    select
        cast(anio as integer) as anio,
        max(case when zona = 'todas' then accidentes end) as accidentes,
        max(case when zona = 'todas' then fallecidos end) as fallecidos,
        max(case when zona = 'todas' then heridos_hospitalizados end) as heridos_hospitalizados,
        max(case when zona = 'todas' then heridos_no_hospitalizados end) as heridos_no_hospitalizados,
        max(case when zona = 'interurbanas' then fallecidos end) as fallecidos_interurbanas,
        max(case when zona = 'urbanas' then fallecidos end) as fallecidos_urbanas
    from {{ source('raw_vial', 'vial_dgt_anual') }}
    group by 1
    -- Años que aún no están en las series del Anuario: de los microdatos (cuadran con las
    -- series en todos los años comunes, 2016-2024)
    union all
    select
        cast(anio as integer),
        sum(accidentes),
        sum(fallecidos),
        sum(heridos_hospitalizados),
        sum(heridos_no_hospitalizados),
        sum(fallecidos) filter (where zona = 'interurbanas'),
        sum(fallecidos) filter (where zona = 'urbanas')
    from {{ source('raw_vial', 'vial_micro_via') }}
    where anio > (select max(anio) from {{ source('raw_vial', 'vial_dgt_anual') }})
    group by 1
),

itf as (
    select cast(anio as integer) as anio, fallecidos
    from {{ source('raw_vial', 'vial_itf_fallecidos') }}
    where iso3 = 'ESP'
),

vehkm as (
    select cast(anio as integer) as anio, fallecidos_por_1000m_vehkm
    from {{ source('raw_vial', 'vial_itf_vehkm') }}
    where iso3 = 'ESP'
),

parque as (
    select cast(anio as integer) as anio, parque_vehiculos
    from {{ source('raw_vial', 'vial_dgt_tasas') }}
),

-- Padrón (INE) desde 1996; antes, población de Eurostat
poblacion as (
    select p.anio, coalesce(t.poblacion, p.poblacion) as poblacion
    from {{ ref('poblacion_paises') }} p
    left join {{ ref('poblacion_territorios') }} t
        on t.anio = p.anio and t.nivel = 'pais' and t.sexo = 'Total'
    where p.cod_pais = 'ES'
),

anios as (
    select anio from dgt
    union
    select anio from itf
),

serie as (
    select
        a.anio,
        coalesce(d.fallecidos, i.fallecidos) as fallecidos,
        d.anio is not null as a_30_dias,
        d.accidentes,
        d.heridos_hospitalizados,
        d.heridos_no_hospitalizados,
        d.fallecidos_interurbanas,
        d.fallecidos_urbanas,
        p.poblacion,
        q.parque_vehiculos,
        v.fallecidos_por_1000m_vehkm
    from anios a
    left join dgt d on d.anio = a.anio
    left join itf i on i.anio = a.anio
    left join poblacion p on p.anio = a.anio
    left join parque q on q.anio = a.anio
    left join vehkm v on v.anio = a.anio
),

base as (
    select fallecidos / poblacion as tasa_2003 from serie where anio = 2003
)

select
    s.anio,
    s.fallecidos,
    case when s.a_30_dias then '30 días' else '24 horas' end as computo,
    s.accidentes,
    s.heridos_hospitalizados,
    s.heridos_no_hospitalizados,
    s.fallecidos_interurbanas,
    s.fallecidos_urbanas,
    s.poblacion,
    1e6 * s.fallecidos / s.poblacion as fallecidos_por_millon_hab,
    1e5 * s.heridos_hospitalizados / s.poblacion as heridos_hospitalizados_por_100k_hab,
    s.parque_vehiculos,
    1e5 * s.fallecidos / s.parque_vehiculos as fallecidos_por_100k_vehiculos,
    s.fallecidos_por_1000m_vehkm,
    100.0 * s.fallecidos / s.accidentes as fallecidos_por_100_accidentes,
    case when s.anio >= 2003 then round(b.tasa_2003 * s.poblacion) end as fallecidos_esperados_tasa_2003,
    case when s.anio >= 2003 then round(b.tasa_2003 * s.poblacion) - s.fallecidos end as vidas_ahorradas_2003
from serie s
cross join base b
where s.fallecidos is not null
order by s.anio
