-- Reparto del IRPF por deciles de rendimientos y cuantiles altos (AEAT), España y comunidades
-- de régimen común, 2003-. Cada decil es un 10 % de las declaraciones ordenadas por
-- rendimientos; P99, P999 y P9999 son el 1 %, 0,1 % y 0,01 % con más rendimientos y están
-- DENTRO del decil 10 (no se suman a los deciles). Las cuotas por tramo salen de la propia
-- AEAT; las cuotas sobre el total (_pct) se calculan con la fila TOT de cada año y territorio.
-- Declaraciones: las que la AEAT incluye en el reparto (quita las que darían tipo medio
-- negativo; en la práctica coinciden con las que tienen cuota resultante positiva).
with d as (
    select * from {{ ref('stg_impuestos_deciles') }}
),

tot as (
    select anio, cod, declarantes as decl_tot, rendimientos_eur as rend_tot, cuota_eur as cuota_tot
    from d
    where cuantil = 'TOT'
),

defl as (
    select anio, factor, anio_base from {{ ref('deflactor') }}
)

select
    d.anio,
    d.nivel,
    d.cod,
    d.nombre,
    d.cuantil,
    case d.cuantil
        when 'P99' then '1 % superior'
        when 'P999' then '0,1 % superior'
        when 'P9999' then '0,01 % superior'
        else 'Decil ' || cast(cast(substr(d.cuantil, 2) as integer) as varchar)
    end as cuantil_nombre,
    case d.cuantil
        when 'P99' then 11 when 'P999' then 12 when 'P9999' then 13
        else cast(substr(d.cuantil, 2) as integer)
    end as orden,
    d.cuantil like 'P%' as es_cuantil_alto,
    d.limite_eur,
    d.limite_eur * f.factor as limite_eur_real,
    cast(d.declarantes as bigint) as declarantes,
    d.rendimientos_eur / 1e6 as rendimientos_meur,
    d.cuota_eur / 1e6 as cuota_meur,
    d.rendimientos_eur / nullif(d.declarantes, 0) * f.factor as rend_medio_eur_real,
    d.cuota_eur / nullif(d.declarantes, 0) * f.factor as cuota_media_eur_real,
    100 * d.cuota_eur / nullif(d.rendimientos_eur, 0) as tipo_medio_pct,
    100 * d.declarantes / nullif(t.decl_tot, 0) as declarantes_pct,
    100 * d.rendimientos_eur / nullif(t.rend_tot, 0) as rendimientos_pct,
    100 * d.cuota_eur / nullif(t.cuota_tot, 0) as cuota_pct,
    100 * d.rend_trabajo_eur / nullif(d.rendimientos_eur, 0) as trabajo_pct,
    100 * d.rend_capital_mobiliario_eur / nullif(d.rendimientos_eur, 0) as capital_mobiliario_pct,
    100 * d.rend_capital_inmobiliario_eur / nullif(d.rendimientos_eur, 0) as capital_inmobiliario_pct,
    100 * d.rend_actividades_eur / nullif(d.rendimientos_eur, 0) as actividades_pct,
    100 * d.ganancias_patrimoniales_eur / nullif(d.rendimientos_eur, 0) as ganancias_pct,
    100 * d.rend_imputados_eur / nullif(d.rendimientos_eur, 0) as imputados_pct,
    f.anio_base
from d
join tot t on t.anio = d.anio and t.cod = d.cod
left join defl f on f.anio = d.anio
where d.cuantil <> 'TOT'
