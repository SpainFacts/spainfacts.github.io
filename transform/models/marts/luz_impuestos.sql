-- Tipos del IVA y del impuesto especial sobre la electricidad que pagan los hogares,
-- por tramos de fechas (seed luz_impuestos_tramos, mantenido a mano a partir del BOE).
-- tipo_si_precio_bajo_pct: entre junio de 2021 y 2024 el IVA rebajado solo se aplica
-- si el precio medio del mercado mayorista del mes anterior supera 45 €/MWh (y la
-- potencia contratada no pasa de 10 kW); si no, vuelve el 21 %.
select
    cast(desde as date) as desde,
    cast(hasta as date) as hasta,
    impuesto,
    cast(tipo_pct as double) as tipo_pct,
    cast(tipo_si_precio_bajo_pct as double) as tipo_si_precio_bajo_pct,
    norma,
    nota
from {{ ref('luz_impuestos_tramos') }}
