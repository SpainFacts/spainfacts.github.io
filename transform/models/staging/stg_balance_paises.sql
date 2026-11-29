-- Referencias por país y año para las tablas del balance del sector público: código Eurostat
-- (geo) traducido a ISO2 y nombre en castellano (paises_iso), si es país de la UE-27, PIB a precios
-- corrientes (nama_10_gdp), población media (poblacion_paises) y factor para pasar a euros
-- constantes. España usa el deflactor del IPC del INE (ref deflactor), como el resto de la web;
-- los demás países, su IPCA (deflactor_paises). Solo países con nombre en paises_iso y, de los
-- agregados, la UE-27 (EU27_2020); se descartan zona euro y otros agregados.
with pib as (
    select geo, anio, max(pib_meur) as pib_meur
    from {{ source('raw_balance', 'balance_eurostat_pib') }}
    where pib_meur is not null
    group by 1, 2
),

geos as (
    select distinct geo, anio from {{ source('raw_balance', 'balance_eurostat_financiero') }}
    union
    select distinct geo, anio from {{ source('raw_balance', 'balance_eurostat_capital') }}
    union
    select distinct geo, anio from {{ source('raw_balance', 'balance_eurostat_cuenta') }}
    union
    select distinct geo, anio from {{ source('raw_balance', 'balance_eurostat_contingentes') }}
    union
    select distinct geo, anio from {{ source('raw_balance', 'balance_eurostat_pensiones') }}
)

select
    g.geo,
    g.anio,
    p.cod_pais,
    case when p.cod_pais = 'EU27_2020' then 'UE-27' else p.pais end as pais,
    coalesce(p.es_ue, false) as es_ue,
    p.cod_pais = 'EU27_2020' as es_agregado,
    pib.pib_meur,
    pb.poblacion,
    case when p.cod_pais = 'ES' then de.factor else dp.factor end as factor,
    case when p.cod_pais = 'ES' then de.anio_base else dp.anio_base end as anio_base
from geos g
join {{ ref('paises_iso') }} p on p.eurostat = g.geo
left join pib on pib.geo = g.geo and pib.anio = g.anio
left join {{ ref('poblacion_paises') }} pb on pb.cod_pais = p.cod_pais and pb.anio = g.anio
left join {{ ref('deflactor_paises') }} dp on dp.cod_pais = p.cod_pais and dp.anio = g.anio
left join {{ ref('deflactor') }} de on de.anio = g.anio
where (not coalesce(p.es_agregado, false) or p.cod_pais = 'EU27_2020')
  and g.anio >= 1995
