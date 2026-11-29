-- Tenencia y condiciones de la vivienda por país y año desde 2003 (Eurostat, EU-SILC),
-- en % de la población (personas, no hogares):
--   ilc_lvho02  régimen de tenencia: propietarios (con y sin hipoteca) e inquilinos
--               (a precio de mercado y a precio reducido o gratis)
--   ilc_lvho05a hacinamiento (la vivienda no tiene el mínimo de habitaciones que fija
--               Eurostat para el tamaño y la composición del hogar)
--   ilc_lvho07a sobrecarga del coste de la vivienda (gasto en vivienda > 40 % de la
--               renta disponible del hogar, descontadas las ayudas a la vivienda)
--   ilc_mdes01  no puede mantener la vivienda a una temperatura adecuada
-- grupo: 'Total' o 'Bajo el umbral de pobreza' (renta < 60 % de la mediana).
-- Países con el seed paises_iso (ISO2; EU27_2020 la UE-27).
with base as (
    select dataset, cod_pais_eurostat, cast(anio as integer) as anio, grupo, categoria, max(valor) as valor
    from {{ source('raw_parquevivienda', 'parquevivienda_eurostat') }}
    group by all
),

ind as (
    select *,
        case
            when dataset = 'ilc_lvho02' and categoria = 'OWN' then 'Propietarios'
            when dataset = 'ilc_lvho02' and categoria = 'OWN_L' then 'Propietarios con hipoteca'
            when dataset = 'ilc_lvho02' and categoria = 'OWN_NL' then 'Propietarios sin hipoteca'
            when dataset = 'ilc_lvho02' and categoria = 'RENT' then 'Inquilinos'
            when dataset = 'ilc_lvho02' and categoria = 'RENT_MKT' then 'Alquiler a precio de mercado'
            when dataset = 'ilc_lvho02' and categoria = 'RENT_FR' then 'Alquiler reducido o gratuito'
            when dataset = 'ilc_lvho05a' then 'Hacinamiento'
            when dataset = 'ilc_lvho07a' then 'Sobrecarga del coste de la vivienda'
            when dataset = 'ilc_mdes01' then 'No puede mantener la casa caliente'
        end as indicador
    from base
)

select
    i.anio,
    p.cod_pais,
    p.pais,
    i.indicador,
    case i.grupo when 'TOTAL' then 'Total' else 'Bajo el umbral de pobreza' end as grupo,
    i.dataset,
    i.valor as valor_pct,
    p.cod_pais || '-' || i.anio || '-' || i.indicador || '-' || i.grupo as clave
from ind i
join {{ ref('paises_iso') }} p on p.eurostat = i.cod_pais_eurostat
where i.indicador is not null
