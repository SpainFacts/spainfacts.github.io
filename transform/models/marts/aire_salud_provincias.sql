-- Muertes atribuibles a la contaminación del aire por provincia y año (EEA, carga de
-- enfermedad por región NUTS3, escenario de referencia de las guías de la OMS de 2021).
-- Las NUTS3 son las provincias salvo en Baleares (tres islas o grupos de islas, que se
-- suman en la provincia 07). La EEA no da Canarias (sus mapas de concentración no las
-- cubren): las provincias 35 y 38 no están.
-- muertes_por_100k_hab sobre la población del padrón (INE, ref poblacion_territorios; si
-- falta, la de la malla de la EEA); concentración ponderada
-- por población en µg/m³ (PM2.5 y NO2) o SOMO35 en µg/m³·día (ozono).
with base as (
    select
        n.cod as cod_prov,
        s.anio,
        s.contaminante,
        sum(s.poblacion) as poblacion,
        sum(s.conc_ponderada * s.poblacion) / sum(s.poblacion) as conc_ponderada,
        sum(s.muertes) as muertes,
        sum(s.muertes_min) as muertes_min,
        sum(s.muertes_max) as muertes_max
    from {{ source('raw_aire', 'aire_salud_nuts') }} s
    join {{ ref('nuts_espana') }} n on n.nuts = s.nuts and n.nivel = 'provincia'
    where (s.contaminante in ('PM2.5', 'NO2') and s.agregacion = 'P1Y')
       or (s.contaminante = 'O3' and s.agregacion = 'SOMO35')
    group by n.cod, s.anio, s.contaminante
)

select
    b.cod_prov,
    t.nombre as provincia,
    t.cod_ccaa,
    c.nombre as ccaa,
    b.anio,
    b.contaminante,
    case when b.contaminante <> 'O3' then round(b.conc_ponderada, 1) end as conc_ponderada_ugm3,
    case when b.contaminante = 'O3' then round(b.conc_ponderada, 0) end as somo35_ugm3_dia,
    b.muertes,
    b.muertes_min,
    b.muertes_max,
    round(1e5 * b.muertes / coalesce(pt.poblacion, b.poblacion), 1) as muertes_por_100k_hab,
    coalesce(pt.poblacion, b.poblacion) as poblacion
from base b
left join {{ ref('poblacion_territorios') }} pt
    on pt.nivel = 'provincia' and pt.cod = b.cod_prov and pt.anio = b.anio and pt.sexo = 'Total'
join {{ ref('territorios') }} t on t.nivel = 'provincia' and t.cod = b.cod_prov
left join {{ ref('territorios') }} c on c.nivel = 'ccaa' and c.cod = t.cod_ccaa
