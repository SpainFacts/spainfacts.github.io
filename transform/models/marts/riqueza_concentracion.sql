-- Concentración de la riqueza neta de los hogares por país de la zona euro y trimestre
-- (BCE, cuentas distributivas de la riqueza, DWA). Parte de la riqueza neta total que
-- tienen el 5 % y el 10 % de hogares más ricos y la mitad menos rica, coeficiente de
-- Gini (0-100) y riqueza neta media y mediana por hogar, en euros corrientes y
-- constantes (IPCA del país, euros del año base; NULL en los años sin deflactor).
select
    cod_pais,
    any_value(pais) as pais,
    cod_pais = 'EA' as es_agregado,
    fecha,
    anio,
    trimestre,
    max(case when unidad = 'PT' and grupo = 'T10' then valor end) as riqueza_top10_pct,
    max(case when unidad = 'PT' and grupo = 'T5' then valor end) as riqueza_top5_pct,
    max(case when unidad = 'PT' and grupo = 'B50' then valor end) as riqueza_mitad_inferior_pct,
    max(case when unidad = 'GI' then valor end) as gini_riqueza,
    max(case when unidad = 'EUR_MN' then valor end) as riqueza_media_hogar_eur,
    max(case when unidad = 'EUR_MD' then valor end) as riqueza_mediana_hogar_eur,
    max(case when unidad = 'EUR_MN' then valor * factor end) as riqueza_media_hogar_eur_real,
    max(case when unidad = 'EUR_MD' then valor * factor end) as riqueza_mediana_hogar_eur_real,
    max(anio_base) as anio_base
from {{ ref('stg_riqueza_dwa') }}
where instrumento = 'NWA' and unidad in ('PT', 'GI', 'EUR_MN', 'EUR_MD')
group by cod_pais, fecha, anio, trimestre
order by cod_pais, fecha
