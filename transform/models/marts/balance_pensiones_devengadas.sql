-- Derechos de pensión devengados hasta la fecha (tabla complementaria 29 de las cuentas
-- nacionales, Eurostat nasa_10_pens1, F63_LE: derechos al cierre del año) por país, año y
-- esquema. Es lo que valen hoy, descontado a una tasa común, las pensiones ya generadas por
-- las cotizaciones y años trabajados hasta esa fecha (de pensionistas y de cotizantes), con
-- las reglas vigentes. NO es deuda: no es exigible ni negociable y la ley puede cambiarlo.
-- Solo hay años de referencia (2012 en pocos países; 2015, 2018 y 2021).
--   valor_pct_pib se calcula con el PIB de nama_10_gdp; cuando Eurostat publica el % (S13PU y
--   S1P) se usa el suyo.
with base as (
    select anio, geo, esquema,
        max(case when unidad = 'MIO_EUR' then valor end) as valor_meur,
        max(case when unidad = 'PC_GDP' then valor end) as valor_pct_pib
    from {{ source('raw_balance', 'balance_eurostat_pensiones') }}
    where valor is not null
    group by 1, 2, 3
),

esquemas (esquema, nombre, orden) as (
    values
        ('S1P', 'Todos los sistemas de pensiones', 1),
        ('S13PU', 'Públicos sin fondos (Seguridad Social y clases pasivas)', 2),
        ('S13PS', 'Seguridad Social', 3),
        ('S13PBX', 'Empleados públicos (clases pasivas)', 4),
        ('S13PBI', 'Empleados públicos, en las cuentas centrales', 5),
        ('S12P', 'Planes privados', 6),
        ('S1PF', 'Planes con fondos', 7)
)

select
    b.anio,
    r.cod_pais,
    r.pais,
    r.es_ue,
    r.es_agregado,
    b.esquema as cod_esquema,
    e.nombre as esquema,
    e.orden,
    b.valor_meur,
    b.valor_meur * r.factor as valor_meur_real,
    round(b.valor_meur * r.factor * 1e6 / r.poblacion, 0) as valor_eur_hab_real,
    round(coalesce(b.valor_pct_pib, 100.0 * b.valor_meur / r.pib_meur), 1) as valor_pct_pib,
    r.anio_base
from base b
join esquemas e on e.esquema = b.esquema
join {{ ref('stg_balance_paises') }} r on r.geo = b.geo and r.anio = b.anio
order by r.cod_pais, b.anio, e.orden
