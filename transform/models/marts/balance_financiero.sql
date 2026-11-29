-- Balance financiero de las administraciones públicas (S13), consolidado, por país, año y
-- instrumento (Eurostat nasa_10_f_bs; para España lo compila el Banco de España en las Cuentas
-- Financieras). Activos y pasivos a valor de mercado a 31 de diciembre.
--   lado: 'Activos', 'Pasivos' o 'Patrimonio financiero neto' (BF90 = activos - pasivos).
--   es_desglose: instrumentos de primer nivel que suman el total (F2...F8; queda fuera F1, oro
--   monetario y DEG, casi siempre cero en las AAPP), para gráficas apiladas.
-- Los pasivos no son la deuda PDE: van a valor de mercado e incluyen otras cuentas pendientes
-- de pago (F8), como la deuda comercial (F81).
with base as (
    select anio, geo, lado, instrumento, max(valor_meur) as valor_meur
    from {{ source('raw_balance', 'balance_eurostat_financiero') }}
    where valor_meur is not null
    group by 1, 2, 3, 4
),

nombres (instrumento, nombre, orden, es_desglose) as (
    values
        ('F', 'Total', 0, false),
        ('F2', 'Efectivo y depósitos', 2, true),
        ('F3', 'Valores representativos de deuda', 3, true),
        ('F4', 'Préstamos', 4, true),
        ('F5', 'Acciones y participaciones', 5, true),
        ('F51', 'Participaciones en el capital', 51, false),
        ('F511', 'Acciones cotizadas', 511, false),
        ('F512', 'Acciones no cotizadas', 512, false),
        ('F519', 'Otras participaciones', 519, false),
        ('F52', 'Participaciones en fondos de inversión', 52, false),
        ('F6', 'Seguros, pensiones y garantías estandarizadas', 6, true),
        ('F7', 'Derivados financieros', 7, true),
        ('F8', 'Otras cuentas pendientes', 8, true),
        ('F81', 'Créditos comerciales y anticipos', 81, false),
        ('F89', 'Otras cuentas pendientes (impuestos, cotizaciones y otras)', 89, false),
        ('BF90', 'Patrimonio financiero neto', 90, false)
)

select
    r.anio,
    r.cod_pais,
    r.pais,
    r.es_ue,
    r.es_agregado,
    case when b.instrumento = 'BF90' then 'Patrimonio financiero neto'
         when b.lado = 'ASS' then 'Activos' else 'Pasivos' end as lado,
    b.instrumento as cod_instrumento,
    n.nombre as instrumento,
    n.orden,
    n.es_desglose,
    b.valor_meur,
    b.valor_meur * r.factor as valor_meur_real,
    round(b.valor_meur * r.factor * 1e6 / r.poblacion, 0) as valor_eur_hab_real,
    round(100.0 * b.valor_meur / r.pib_meur, 2) as valor_pct_pib,
    r.anio_base
from base b
join nombres n on n.instrumento = b.instrumento
join {{ ref('stg_balance_paises') }} r on r.geo = b.geo and r.anio = b.anio
order by r.cod_pais, r.anio, lado, n.orden
