-- Asalariados con contrato temporal en % del total de asalariados de 15 a 64 años por país y año
-- (Eurostat, lfsa_etpgan, Encuesta de Población Activa armonizada), desde 1995.
--   nacionalidad: 'Total', 'Nacionales' (del propio país), 'Extranjeros'.
--   Los países con ruptura de serie (cambio de cuestionario de 2021) se publican igual: Eurostat
--   lo marca con la bandera «b», que no se carga.
select
    p.cod_pais,
    p.pais,
    cast(e.anio as integer) as anio,
    case e.nacionalidad when 'TOTAL' then 'Total' when 'NAT' then 'Nacionales' when 'FOR' then 'Extranjeros' end
        as nacionalidad,
    e.valor_pct as temporales_pct
from {{ source('raw_afiliacion', 'afiliacion_eu_temporalidad') }} e
join {{ ref('paises_iso') }} p on p.eurostat = e.geo
where e.valor_pct is not null
order by p.cod_pais, e.nacionalidad, e.anio
