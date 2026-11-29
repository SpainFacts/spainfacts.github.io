-- Proyecciones de población EUROPOP2023 (Eurostat, proj_23ndbi, escenario base) por país
-- y año hasta 2100: % de la población de 65 y más y de 80 y más y tasa de dependencia de
-- mayores (personas de 65 y más por cada 100 de 15 a 64).
-- Países con el seed paises_iso (código Eurostat -> ISO2 y nombre en castellano).
with largo as (
    select indicador, geo, cast(anio as integer) as anio, max(valor) as valor
    from {{ source('raw_dependencia', 'dependencia_eurostat') }}
    where indicador like 'proy_%'
    group by 1, 2, 3
)

select
    p.cod_pais,
    p.pais,
    p.cod_pais = 'EU27_2020' as es_media_ue,
    l.anio,
    max(l.valor) filter (where l.indicador = 'proy_65_pct') as poblacion_65_pct,
    max(l.valor) filter (where l.indicador = 'proy_80_pct') as poblacion_80_pct,
    max(l.valor) filter (where l.indicador = 'proy_dependencia_mayores') as dependencia_mayores
from largo l
join {{ ref('paises_iso') }} p on p.eurostat = l.geo
where p.es_europa or p.cod_pais = 'EU27_2020'
group by p.cod_pais, p.pais, l.anio
order by p.cod_pais, l.anio
