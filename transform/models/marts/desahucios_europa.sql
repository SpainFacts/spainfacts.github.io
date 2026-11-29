-- Dificultades para pagar la vivienda en los países europeos (Eurostat, EU-SILC), % de la
-- población:
--   'Retrasos en el pago de la hipoteca o el alquiler' (ilc_mdes06), grupo 'Total' o
--     'Bajo el umbral de pobreza' (renta < 60 % de la mediana);
--   'Sobrecarga del coste de la vivienda' (ilc_lvho07c: gasto en vivienda > 40 % de la renta
--     disponible), grupo = régimen de tenencia ('Total', 'Alquiler a precio de mercado',
--     'Alquiler reducido o gratuito', 'Propiedad con hipoteca', 'Propiedad sin hipoteca').
-- Países con el seed paises_iso (UE-27 = EU27_2020).
with datos as (
    select
        dataset,
        case dataset
            when 'ilc_mdes06' then 'Retrasos en el pago de la hipoteca o el alquiler'
            else 'Sobrecarga del coste de la vivienda'
        end as indicador,
        case indicador
            when 'TOTAL' then 'Total'
            when 'B_60' then 'Bajo el umbral de pobreza'
            when 'RENT_MKT' then 'Alquiler a precio de mercado'
            when 'RENT_FR' then 'Alquiler reducido o gratuito'
            when 'OWN_L' then 'Propiedad con hipoteca'
            when 'OWN_NL' then 'Propiedad sin hipoteca'
        end as grupo,
        geo, cast(anio as integer) as anio, valor
    from {{ source('raw_desahucios', 'desahucios_eurostat') }}
    where indicador in ('TOTAL', 'B_60', 'RENT_MKT', 'RENT_FR', 'OWN_L', 'OWN_NL')
)

select
    d.anio,
    p.cod_pais,
    p.pais,
    d.indicador,
    d.grupo,
    d.dataset,
    max(d.valor) as valor_pct,
    p.cod_pais || '-' || cast(d.anio as varchar) || '-' || d.indicador || '-' || d.grupo as clave
from datos d
join {{ ref('paises_iso') }} p on p.eurostat = d.geo
where d.grupo is not null
group by d.anio, p.cod_pais, p.pais, d.indicador, d.grupo, d.dataset
