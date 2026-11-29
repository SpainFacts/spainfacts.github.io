-- Gasto de las administraciones públicas en orden público y seguridad por país, año y función
-- (Eurostat gov_10a_exp, COFOG GF03 y subfunciones), en millones de euros corrientes, % del PIB,
-- euros por habitante y euros por habitante descontada la inflación (IPCA de cada país,
-- deflactor_paises; euros de anio_base). gasto_pct_total: peso en el gasto público total.
with g as (
    select
        geo, cast(anio as integer) as anio, cofog,
        max(valor) filter (where unidad = 'MIO_EUR') as gasto_meur,
        max(valor) filter (where unidad = 'PC_GDP') as gasto_pib_pct
    from {{ source('raw_justicia', 'justicia_eurostat_cofog') }}
    group by 1, 2, 3
),

total as (
    select geo, anio, gasto_meur as total_meur from g where cofog = 'TOTAL'
),

funciones (cofog, funcion, orden) as (
    values
        ('GF03', 'Orden público y seguridad (total)', 1),
        ('GF0301', 'Policía', 2),
        ('GF0302', 'Bomberos y protección civil', 3),
        ('GF0303', 'Tribunales de justicia', 4),
        ('GF0304', 'Prisiones', 5),
        ('GF0305', 'I+D en orden público', 6),
        ('GF0306', 'Otros servicios de orden público', 7)
)

select
    p.cod_pais,
    p.pais,
    coalesce(p.es_ue, false) as es_ue,
    g.anio,
    g.cofog,
    f.funcion,
    f.orden,
    g.gasto_meur,
    g.gasto_pib_pct,
    100.0 * g.gasto_meur / nullif(t.total_meur, 0) as gasto_pct_total,
    1e6 * g.gasto_meur / pp.poblacion as gasto_eur_hab,
    1e6 * g.gasto_meur / pp.poblacion * d.factor as gasto_eur_hab_real,
    d.anio_base
from g
join funciones f on f.cofog = g.cofog
join {{ ref('paises_iso') }} p on p.eurostat = g.geo
left join total t on t.geo = g.geo and t.anio = g.anio
left join {{ ref('poblacion_paises') }} pp on pp.cod_pais = p.cod_pais and pp.anio = g.anio
left join {{ ref('deflactor_paises') }} d on d.cod_pais = p.cod_pais and d.anio = g.anio
where g.gasto_meur is not null or g.gasto_pib_pct is not null
order by p.cod_pais, g.cofog, g.anio
