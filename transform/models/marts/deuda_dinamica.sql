-- Elaboración propia: de qué se compone cada año la variación de la deuda pública
-- en % del PIB (España, países de la UE y UE-27), con los datos de la
-- notificación PDE de Eurostat (gov_10dd_edpt1) en moneda nacional.
--
--   d_t = D_t / Y_t  (deuda / PIB nominal, en %)
--   d_t - d_{t-1} =   saldo primario negativo       -(B9_t + D41PAY_t) / Y_t
--                   + intereses                       D41PAY_t / Y_t
--                   + efecto del crecimiento         -d_{t-1} * g_t / (1 + g_t)
--                   + ajuste stock-flujo              resto (compras de activos
--                     financieros, ayudas a la banca, diferencias de valoración,
--                     variación de depósitos del Tesoro...)
--   con g_t = Y_t / Y_{t-1} - 1 (crecimiento del PIB nominal).
-- Las sumas cuadran por construcción: el ajuste stock-flujo es el residuo.
-- tipo_implicito_pct: intereses del año / deuda a fin del año anterior.
-- deuda_pib_pct se recalcula con los importes (puede diferir en una décima del
-- dato redondeado que publica Eurostat).
with pde as (
    select
        cast(anio as integer) as anio,
        geo,
        max(case when na_item = 'GD' and sector = 'S13' then valor end) as deuda,
        max(case when na_item = 'B9' and sector = 'S13' then valor end) as saldo,
        max(case when na_item = 'D41PAY' and sector = 'S13' then valor end) as intereses,
        max(case when na_item = 'B1GQ' and sector = 'S1' then valor end) as pib
    from {{ source('raw_deuda', 'deuda_eurostat_pde') }}
    where sector in ('S1', 'S13') and unidad = 'MIO_NAC'
    group by 1, 2
),

con_previo as (
    select
        p.*,
        100 * p.deuda / p.pib as d,
        lag(100 * p.deuda / p.pib) over (partition by p.geo order by p.anio) as d_prev,
        lag(p.deuda) over (partition by p.geo order by p.anio) as deuda_prev,
        lag(p.pib) over (partition by p.geo order by p.anio) as pib_prev,
        lag(p.anio) over (partition by p.geo order by p.anio) as anio_prev
    from pde p
    where p.deuda is not null and p.pib is not null
),

calculo as (
    select
        *,
        pib / pib_prev - 1 as g
    from con_previo
    where anio_prev = anio - 1 and saldo is not null and intereses is not null
)

select
    c.anio,
    i.cod_pais,
    case when i.cod_pais = 'EU27_2020' then 'UE-27' else i.pais end as pais,
    c.d as deuda_pib_pct,
    c.d - c.d_prev as variacion_pp,
    -100 * (c.saldo + c.intereses) / c.pib as efecto_saldo_primario_pp,
    100 * c.intereses / c.pib as efecto_intereses_pp,
    -c.d_prev * c.g / (1 + c.g) as efecto_crecimiento_pp,
    (c.d - c.d_prev) - (-100 * (c.saldo + c.intereses) / c.pib) - (100 * c.intereses / c.pib)
        - (-c.d_prev * c.g / (1 + c.g)) as ajuste_stock_flujo_pp,
    100 * c.g as crecimiento_nominal_pct,
    100 * c.intereses / c.deuda_prev as tipo_implicito_pct
from calculo c
join {{ ref('paises_iso') }} i on i.eurostat = c.geo
order by i.cod_pais, c.anio
