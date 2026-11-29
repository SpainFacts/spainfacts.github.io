-- Preguntas escritas al Gobierno por mes de calificación (XII-XV): cuántas se registran, qué parte
-- se contesta y cuánto tarda hasta que el BOCG publica la respuesta. Elaboración propia (ver stg_congreso_preguntas).
-- Los últimos meses de cada legislatura tienen menos contestadas porque la disolución hace caducar
-- las pendientes.
select
    cast(date_trunc('month', fecha_calificada) as date) as fecha,
    cast(year(fecha_calificada) as integer) as anio,
    legislatura,
    any_value(presidente) as presidente,
    count(*) as preguntas,
    count(*) filter (where contestada) as contestadas,
    100.0 * count(*) filter (where contestada) / count(*) as contestadas_pct,
    median(dias_hasta_cierre) as mediana_dias_cierre
from {{ ref('stg_congreso_preguntas') }}
where fecha_calificada is not null
group by all
order by fecha
