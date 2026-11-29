-- Precio medio mensual del mercado diario de electricidad por país europeo desde 2015
-- (Ember, CC BY 4.0, a partir de la plataforma de transparencia de ENTSO-E), en
-- €/MWh corrientes y constantes (IPCA anual de cada país, ref('deflactor_paises');
-- NULL si aún no hay IPCA del año). En los países con varias zonas de precio (Italia,
-- los nórdicos) Ember da una media del país.
select
    e.fecha,
    cast(year(e.fecha) as integer) as anio,
    i.cod_pais,
    i.pais,
    e.eur_mwh,
    e.eur_mwh * d.factor as eur_mwh_real,
    d.anio_base
from {{ source('raw_luz', 'luz_ember_mensual') }} e
join {{ ref('paises_iso') }} i on i.iso3 = e.iso3
left join {{ ref('deflactor_paises') }} d on d.cod_pais = i.cod_pais and d.anio = year(e.fecha)
