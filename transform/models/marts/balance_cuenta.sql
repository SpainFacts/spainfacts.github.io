-- «Cuenta de resultados» de las administraciones públicas (S13) por país y año (Eurostat
-- gov_10a_main): ingresos, gasto, ahorro bruto, inversión y saldo, y las grandes partidas del
-- gasto. Dos partidas son de elaboración propia (es_elaboracion_propia):
--   GC  Gasto corriente (aprox.) = gasto total (TE) - formación bruta de capital fijo (P51G)
--       - transferencias de capital pagadas (D9PAY). Quedan dentro, por falta de desglose,
--       la variación de existencias y las compras netas de activos no producidos (suelo), que
--       son pequeñas.
--   INV_NETA  Inversión neta = formación bruta de capital fijo (P51G) - consumo de capital
--       fijo (P51C): si es negativa, el capital público se desgasta más deprisa de lo que se
--       repone.
with base as (
    select anio, geo, partida,
        max(case when unidad = 'MIO_EUR' then valor end) as valor_meur,
        max(case when unidad = 'PC_GDP' then valor end) as valor_pct_pib
    from {{ source('raw_balance', 'balance_eurostat_cuenta') }}
    where valor is not null
    group by 1, 2, 3
),

ancho as (
    select anio, geo,
        max(case when partida = 'TE' then valor_meur end) as te,
        max(case when partida = 'P51G' then valor_meur end) as p51g,
        max(case when partida = 'P51C' then valor_meur end) as p51c,
        max(case when partida = 'D9PAY' then valor_meur end) as d9
    from base
    group by 1, 2
),

todas as (
    select anio, geo, partida, valor_meur, valor_pct_pib, false as es_elaboracion_propia from base
    union all
    select anio, geo, 'GC', te - p51g - d9, null, true from ancho where te is not null and p51g is not null and d9 is not null
    union all
    select anio, geo, 'INV_NETA', p51g - p51c, null, true from ancho where p51g is not null and p51c is not null
),

nombres (partida, nombre, orden) as (
    values
        ('TR', 'Ingresos totales', 1),
        ('TE', 'Gasto total', 2),
        ('GC', 'Gasto corriente (aprox.)', 3),
        ('D1PAY', 'Sueldos de los empleados públicos', 4),
        ('P2', 'Compras de bienes y servicios', 5),
        ('D62PAY', 'Prestaciones sociales en efectivo (pensiones, desempleo...)', 6),
        ('D632PAY', 'Prestaciones sociales en especie compradas', 7),
        ('D41PAY', 'Intereses', 8),
        ('D3PAY', 'Subvenciones', 9),
        ('D7PAY', 'Otras transferencias corrientes', 10),
        ('B8G', 'Ahorro bruto', 11),
        ('P51G', 'Inversión (formación bruta de capital fijo)', 12),
        ('P51C', 'Desgaste del capital (consumo de capital fijo)', 13),
        ('INV_NETA', 'Inversión neta', 14),
        ('D9PAY', 'Transferencias de capital pagadas', 15),
        ('B9', 'Saldo (superávit o déficit)', 16)
)

select
    t.anio,
    r.cod_pais,
    r.pais,
    r.es_ue,
    r.es_agregado,
    t.partida as cod_partida,
    n.nombre as partida,
    n.orden,
    t.es_elaboracion_propia,
    t.valor_meur,
    t.valor_meur * r.factor as valor_meur_real,
    round(t.valor_meur * r.factor * 1e6 / r.poblacion, 0) as valor_eur_hab_real,
    round(coalesce(t.valor_pct_pib, 100.0 * t.valor_meur / r.pib_meur), 2) as valor_pct_pib,
    r.anio_base
from todas t
join nombres n on n.partida = t.partida
join {{ ref('stg_balance_paises') }} r on r.geo = t.geo and r.anio = t.anio
order by r.cod_pais, t.anio, n.orden
