-- Fallecidos a 30 días, heridos hospitalizados y accidentes con víctimas por provincia y comunidad
-- autónoma desde 1993 (DGT), con tasas por habitante (padrón del INE, desde 1996) y la media de
-- tres años de la tasa de fallecidos para las provincias pequeñas.
with largo as (
    select cast(r.anio as integer) as anio, s.cod_prov, r.zona, r.medida, r.valor
    from {{ source('raw_vial', 'vial_dgt_provincia') }} r
    join {{ ref('vial_provincias_dgt') }} s on s.provincia_dgt = r.provincia_dgt
),

prov as (
    select
        anio,
        cod_prov,
        sum(valor) filter (where zona = 'todas' and medida = 'fallecidos') as fallecidos,
        sum(valor) filter (where zona = 'interurbanas' and medida = 'fallecidos') as fallecidos_interurbanas,
        sum(valor) filter (where zona = 'urbanas' and medida = 'fallecidos') as fallecidos_urbanas,
        sum(valor) filter (where zona = 'todas' and medida = 'heridos_hospitalizados') as heridos_hospitalizados,
        sum(valor) filter (where zona = 'todas' and medida = 'accidentes') as accidentes
    from largo
    group by anio, cod_prov
    -- Años que aún no están en las series del Anuario: de los microdatos (cuadran con las series)
    union all
    select
        cast(anio as integer),
        cod_prov,
        sum(fallecidos),
        sum(fallecidos) filter (where zona = 'interurbanas'),
        sum(fallecidos) filter (where zona = 'urbanas'),
        sum(heridos_hospitalizados),
        sum(accidentes)
    from {{ source('raw_vial', 'vial_micro_via') }}
    where anio > (select max(anio) from {{ source('raw_vial', 'vial_dgt_provincia') }})
    group by 1, 2
),

territorio as (
    select 'provincia' as nivel, p.cod_prov as cod, p.anio, p.fallecidos, p.fallecidos_interurbanas,
        p.fallecidos_urbanas, p.heridos_hospitalizados, p.accidentes
    from prov p
    union all
    select 'ccaa', t.cod_ccaa, p.anio, sum(p.fallecidos), sum(p.fallecidos_interurbanas),
        sum(p.fallecidos_urbanas), sum(p.heridos_hospitalizados), sum(p.accidentes)
    from prov p
    join {{ ref('territorios') }} t on t.nivel = 'provincia' and t.cod = p.cod_prov
    group by t.cod_ccaa, p.anio
),

con_tasas as (
    select
        x.anio,
        x.nivel,
        x.cod,
        n.nombre,
        x.fallecidos,
        x.fallecidos_interurbanas,
        x.fallecidos_urbanas,
        x.heridos_hospitalizados,
        x.accidentes,
        h.poblacion,
        1e6 * x.fallecidos / h.poblacion as fallecidos_por_millon_hab,
        1e5 * x.heridos_hospitalizados / h.poblacion as heridos_hospitalizados_por_100k_hab
    from territorio x
    join {{ ref('territorios') }} n on n.nivel = x.nivel and n.cod = x.cod
    left join {{ ref('poblacion_territorios') }} h
        on h.anio = x.anio and h.nivel = x.nivel and h.cod = x.cod and h.sexo = 'Total'
)

select
    *,
    -- Media móvil de tres años (el año y los dos anteriores): suma de fallecidos entre suma de población
    case when count(poblacion) over w = 3
        then 1e6 * sum(fallecidos) over w / sum(poblacion) over w
    end as fallecidos_por_millon_hab_3_anios
from con_tasas
window w as (partition by nivel, cod order by anio rows between 2 preceding and current row)
order by anio, nivel, cod
