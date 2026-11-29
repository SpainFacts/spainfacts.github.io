-- IRPF por tramos de rendimientos e imputaciones (AEAT, Estadística de los declarantes del
-- IRPF), España (régimen común), 2007-. A diferencia de los deciles, incluye TODAS las
-- liquidaciones, también las que no pagan cuota. Los tramos son nominales y fijos desde 2007
-- (miles de euros de cada año): como no se ajustan a la inflación, limite_*_eur_real dice
-- cuánto vale cada límite en euros de anio_base (progresividad en frío, elaboración propia).
-- Tipo efectivo = cuota resultante / (base imponible general + base imponible del ahorro).
with r as (
    select
        cast(anio as integer) as anio,
        partida,
        tramo,
        liquidaciones,
        liquidaciones_partida,
        importe_eur
    from {{ source('raw_impuestos', 'impuestos_aeat_tramos') }}
),

norm as (
    select
        *,
        case
            when lower(tramo) like 'total%' then 99
            when lower(tramo) like 'negativo%' then 1
            when lower(tramo) like 'mayor%' then 10
            when regexp_extract(tramo, '([0-9]+(,[0-9]+)?)\s*\]?\s*$', 1) = '1,5' then 2
            when regexp_extract(tramo, '([0-9]+(,[0-9]+)?)\s*\]?\s*$', 1) = '6' then 3
            when regexp_extract(tramo, '([0-9]+(,[0-9]+)?)\s*\]?\s*$', 1) = '12' then 4
            when regexp_extract(tramo, '([0-9]+(,[0-9]+)?)\s*\]?\s*$', 1) = '21' then 5
            when regexp_extract(tramo, '([0-9]+(,[0-9]+)?)\s*\]?\s*$', 1) = '30' then 6
            when regexp_extract(tramo, '([0-9]+(,[0-9]+)?)\s*\]?\s*$', 1) = '60' then 7
            when regexp_extract(tramo, '([0-9]+(,[0-9]+)?)\s*\]?\s*$', 1) = '150' then 8
            when regexp_extract(tramo, '([0-9]+(,[0-9]+)?)\s*\]?\s*$', 1) = '601' then 9
        end as orden
    from r
),

limites as (
    select * from (values
        (1, 'Negativo o cero', null, 0),
        (2, 'Hasta 1.500 €', 0, 1500),
        (3, '1.500 a 6.000 €', 1500, 6000),
        (4, '6.000 a 12.000 €', 6000, 12000),
        (5, '12.000 a 21.000 €', 12000, 21000),
        (6, '21.000 a 30.000 €', 21000, 30000),
        (7, '30.000 a 60.000 €', 30000, 60000),
        (8, '60.000 a 150.000 €', 60000, 150000),
        (9, '150.000 a 601.000 €', 150000, 601000),
        (10, 'Más de 601.000 €', 601000, null),
        (99, 'Total', null, null)
    ) as t(orden, tramo, limite_inferior_eur, limite_superior_eur)
),

ancho as (
    select
        anio,
        orden,
        max(liquidaciones) as liquidaciones,
        max(liquidaciones_partida) filter (where partida = 'cuota_resultante') as liquidaciones_con_cuota,
        max(importe_eur) filter (where partida = 'cuota_resultante') as cuota_eur,
        coalesce(max(importe_eur) filter (where partida = 'base_imponible_general'), 0)
            + coalesce(max(importe_eur) filter (where partida = 'base_imponible_ahorro'), 0) as base_imponible_eur
    from norm
    where orden is not null
    group by anio, orden
),

tot as (
    select anio, liquidaciones as liq_tot, cuota_eur as cuota_tot
    from ancho where orden = 99
)

select
    a.anio,
    a.orden,
    l.tramo,
    l.limite_inferior_eur,
    l.limite_superior_eur,
    l.limite_inferior_eur * f.factor as limite_inferior_eur_real,
    l.limite_superior_eur * f.factor as limite_superior_eur_real,
    cast(a.liquidaciones as bigint) as liquidaciones,
    cast(a.liquidaciones_con_cuota as bigint) as liquidaciones_con_cuota,
    100 * a.liquidaciones / nullif(t.liq_tot, 0) as liquidaciones_pct,
    100 * (1 - coalesce(a.liquidaciones_con_cuota, 0) / nullif(a.liquidaciones, 0)) as sin_cuota_pct,
    a.cuota_eur / 1e6 as cuota_meur,
    a.cuota_eur / 1e6 * f.factor as cuota_meur_real,
    100 * a.cuota_eur / nullif(t.cuota_tot, 0) as cuota_pct,
    a.base_imponible_eur / 1e6 as base_imponible_meur,
    100 * a.cuota_eur / nullif(a.base_imponible_eur, 0) as tipo_efectivo_pct,
    a.cuota_eur / nullif(a.liquidaciones, 0) * f.factor as cuota_media_eur_real,
    f.anio_base
from ancho a
join limites l on l.orden = a.orden
join tot t on t.anio = a.anio
left join {{ ref('deflactor') }} f on f.anio = a.anio
