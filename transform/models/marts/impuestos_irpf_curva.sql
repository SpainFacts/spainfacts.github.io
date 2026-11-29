-- Elaboración propia: curva de concentración del IRPF (porcentaje acumulado de declaraciones,
-- de menos a más rendimientos, frente al porcentaje acumulado de rendimientos y de cuota), a
-- partir de los deciles y cuantiles altos de la AEAT. Puntos: 0, 10, 20 ... 90 (fin de cada
-- decil), 99, 99,9 y 99,99 (100 menos el peso de P99, P999 y P9999) y 100. Si la cuota se
-- repartiera igual que las declaraciones, la curva sería la diagonal; cuanto más se aleja por
-- debajo de la curva de rendimientos, más progresivo es el impuesto.
-- Ver docs/elaboracion-propia/impuestos.md.
with d as (
    select * from {{ ref('impuestos_irpf_deciles') }}
),

deciles as (
    select
        anio, nivel, cod, nombre,
        orden * 10.0 as punto,
        sum(declarantes_pct) over w as declarantes_acum_pct,
        sum(rendimientos_pct) over w as rendimientos_acum_pct,
        sum(cuota_pct) over w as cuota_acum_pct
    from d
    where orden <= 10
    window w as (partition by anio, cod order by orden rows between unbounded preceding and current row)
),

altos as (
    select
        anio, nivel, cod, nombre,
        case orden when 11 then 99.0 when 12 then 99.9 when 13 then 99.99 end as punto,
        100 - declarantes_pct as declarantes_acum_pct,
        100 - rendimientos_pct as rendimientos_acum_pct,
        100 - cuota_pct as cuota_acum_pct
    from d
    where orden > 10
),

origen as (
    select distinct anio, nivel, cod, nombre, 0.0 as punto,
        0.0 as declarantes_acum_pct, 0.0 as rendimientos_acum_pct, 0.0 as cuota_acum_pct
    from d
)

select * from origen
union all
select * from deciles
union all
select * from altos
