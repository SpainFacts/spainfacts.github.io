-- Empresas de 10 o más personas ocupadas (sin sector financiero ni primario) que usan
-- inteligencia artificial, nube de pago o venden por comercio electrónico, por tamaño y país
-- de la UE (Eurostat, encuesta TIC en empresas). % de empresas de cada tamaño.
select
    p.cod_pais,
    p.pais,
    cast(r.anio as integer) as anio,
    r.indicador,
    case r.indicador
        when 'inteligencia_artificial' then 'Usan alguna tecnología de inteligencia artificial'
        when 'nube' then 'Usan servicios de nube de pago'
        when 'venta_online' then 'Venden por comercio electrónico'
    end as indicador_nombre,
    r.tamano,
    case r.tamano
        when 'GE10' then 'Total (10 o más)'
        when '10-49' then 'Pequeñas (10 a 49)'
        when '50-249' then 'Medianas (50 a 249)'
        when 'GE250' then 'Grandes (250 o más)'
    end as tamano_nombre,
    case r.tamano when 'GE10' then 0 when '10-49' then 1 when '50-249' then 2 when 'GE250' then 3 end as orden,
    round(r.valor, 2) as valor_pct
from {{ source('raw_digital', 'digital_eurostat_empresas') }} r
join {{ ref('paises_iso') }} p on p.eurostat = r.geo
where r.valor is not null and r.tamano in ('GE10', '10-49', '50-249', 'GE250')
