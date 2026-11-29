-- Pérdidas económicas por fenómenos meteorológicos y climáticos (tormentas, inundaciones, olas de
-- calor y de frío, sequías, incendios), por país y año desde 1980. Fuente: Eurostat cli_iad_loss
-- (datos de CATDAT/RiskLayer recopilados por la Agencia Europea de Medio Ambiente). Eurostat las da
-- a precios constantes de 2022 (según sus metadatos); aquí se pasan a euros del último año completo
-- con el IPCA de cada país (ref('deflactor_paises'), factor del año 2022). Pérdidas totales,
-- aseguradas o no; no incluye terremotos ni volcanes.
with perdidas as (
    select
        cast(e.anio as integer) as anio,
        p.cod_pais,
        p.pais,
        max(case when e.unidad = 'MEUR_KP' then e.valor end) as perdidas_meur_2022,
        max(case when e.unidad = 'EUR_HAB_KP' then e.valor end) as perdidas_eur_hab_2022
    from {{ source('raw_catastrofes', 'catastrofes_eurostat_perdidas') }} e
    join {{ ref('paises_iso') }} p on p.eurostat = e.geo
    where e.tipo = 'LOSS'
    group by 1, 2, 3
)

select
    x.anio,
    x.cod_pais,
    x.pais,
    x.perdidas_meur_2022 * d.factor as perdidas_meur_real,
    x.perdidas_eur_hab_2022 * d.factor as perdidas_eur_hab_real,
    d.anio_base
from perdidas x
join {{ ref('deflactor_paises') }} d on d.cod_pais = x.cod_pais and d.anio = 2022
where x.perdidas_meur_2022 is not null
order by x.cod_pais, x.anio
