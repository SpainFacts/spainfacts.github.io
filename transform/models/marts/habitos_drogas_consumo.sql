-- Prevalencia de consumo de drogas en la población de 15 a 64 años por sustancia y periodo
-- (últimos 12 meses, últimos 30 días, a diario en los últimos 30 días). Encuesta sobre Alcohol
-- y Drogas en España (EDADES, OEDA, Ministerio de Sanidad), 1995-2024, bienal. Años sin dato
-- (la sustancia no se preguntaba) se descartan.
select
    cast(anio as integer) as anio,
    categoria as sustancia,
    case serie
        when 'edades_12_meses' then 'Últimos 12 meses'
        when 'edades_30_dias' then 'Últimos 30 días'
        when 'edades_diario' then 'A diario'
    end as periodo,
    case serie when 'edades_12_meses' then 1 when 'edades_30_dias' then 2 else 3 end as periodo_orden,
    case
        when categoria in ('Tabaco', 'Alcohol') then 'Legal'
        when categoria like 'Hipnosedantes%' or categoria like 'Opioides%' then 'Medicamento'
        else 'Ilegal'
    end as tipo,
    valor as prevalencia_pct
from {{ source('raw_habitos', 'habitos_oeda') }}
where tabla in ('1.1.12', '1.1.13', '1.1.14') and valor is not null
