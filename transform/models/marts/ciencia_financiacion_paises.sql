-- Gasto interno en I+D (GERD) por origen de los fondos: quién paga la I+D en cada país (Eurostat
-- rd_e_gerdfund, todos los sectores de ejecución). % del PIB, millones de euros, euros por habitante
-- y euros por habitante constantes (IPCA de cada país, deflactor_paises). «Extranjero: Comisión
-- Europea» es una parte de «Extranjero» y no se suma aparte.
with base as (
    select
        cast(anio as integer) as anio,
        geo,
        sectfund,
        max(case when unit = 'PC_GDP' then valor end) as gasto_pct_pib,
        max(case when unit = 'MIO_EUR' then valor end) as gasto_meur,
        max(case when unit = 'EUR_HAB' then valor end) as gasto_eur_hab
    from {{ source('raw_ciencia', 'ciencia_gerd_fondos') }}
    where sectperf = 'TOTAL'
    group by 1, 2, 3
)

select
    b.anio,
    p.cod_pais,
    p.pais,
    p.es_ue,
    case b.sectfund
        when 'TOTAL' then 'Total'
        when 'BES' then 'Empresas'
        when 'GOV' then 'Administraciones públicas'
        when 'HES' then 'Educación superior'
        when 'PNP' then 'Instituciones sin fines de lucro'
        when 'ROW' then 'Extranjero'
        when 'ROW_EC' then 'Extranjero: Comisión Europea'
    end as origen,
    case b.sectfund when 'TOTAL' then 0 when 'BES' then 1 when 'GOV' then 2 when 'HES' then 3
        when 'PNP' then 4 when 'ROW' then 5 else 6 end as orden,
    b.gasto_pct_pib,
    b.gasto_meur,
    b.gasto_eur_hab,
    b.gasto_eur_hab * d.factor as gasto_eur_hab_real,
    d.anio_base
from base b
join {{ ref('stg_ciencia_paises') }} p on p.geo = b.geo
left join {{ ref('deflactor_paises') }} d on d.cod_pais = p.cod_pais and d.anio = b.anio
where b.gasto_pct_pib is not null or b.gasto_meur is not null
