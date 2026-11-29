-- Tasa de ahorro bruto de los hogares (con las ISFLSH) por trimestre, desestacionalizada
-- y corregida de calendario, en % de la renta disponible bruta (Eurostat nasq_10_ki).
with crudo as (
    select
        case when geo = 'EA20' then 'EA' else geo end as geo,
        cast(substr(periodo, 1, 4) as integer) as anio,
        cast(substr(periodo, 7, 1) as integer) as trimestre,
        valor
    from {{ source('raw_riqueza', 'riqueza_eurostat_trim') }}
    where indicador = 'SRG_S14_S15'
)

select
    p.cod_pais,
    p.pais,
    coalesce(p.es_agregado, false) as es_agregado,
    make_date(c.anio, (c.trimestre - 1) * 3 + 1, 1) as fecha,
    c.anio,
    c.trimestre,
    c.valor as tasa_ahorro_pct
from crudo c
join {{ ref('paises_iso') }} p on p.eurostat = c.geo
where not coalesce(p.es_agregado, false) or p.cod_pais in ('EU27_2020', 'EA')
order by p.cod_pais, fecha
