-- Créditos presupuestarios públicos para I+D (GBARD, Eurostat gba_nabsfin07): lo que los
-- presupuestos de las administraciones destinan a I+D, total, civil y defensa. % del PIB, millones
-- de euros y euros por habitante corrientes y constantes (IPCA de cada país).
with base as (
    select
        cast(anio as integer) as anio,
        geo,
        nabs07,
        max(case when unit = 'PC_GDP' then valor end) as gbard_pct_pib,
        max(case when unit = 'MIO_EUR' then valor end) as gbard_meur,
        max(case when unit = 'EUR_HAB' then valor end) as gbard_eur_hab
    from {{ source('raw_ciencia', 'ciencia_gbard') }}
    group by 1, 2, 3
)

select
    b.anio,
    p.cod_pais,
    p.pais,
    p.es_ue,
    case b.nabs07 when 'TOTAL' then 'Total' when 'TOTALXNABS14' then 'Civil' when 'NABS14' then 'Defensa' end
        as objetivo,
    b.gbard_pct_pib,
    b.gbard_meur,
    b.gbard_eur_hab,
    b.gbard_eur_hab * d.factor as gbard_eur_hab_real,
    d.anio_base
from base b
join {{ ref('stg_ciencia_paises') }} p on p.geo = b.geo
left join {{ ref('deflactor_paises') }} d on d.cod_pais = p.cod_pais and d.anio = b.anio
where b.gbard_pct_pib is not null or b.gbard_meur is not null
