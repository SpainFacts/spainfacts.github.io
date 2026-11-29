-- Prestaciones condicionadas a la renta («means-tested») frente a universales o
-- contributivas, por función y en total (Eurostat ESSPROS, spr_exp_f*).
-- Una fila por año, país y función. La fila funcion = 'TOTAL' suma las ocho funciones
-- (Eurostat ya no difunde el total por condición de renta) y solo se da si están las ocho.
--   gasto_pib_pct               todas las prestaciones de la función, % del PIB
--   condicionadas_pib_pct       prestaciones condicionadas a la renta, % del PIB
--   condicionadas_cuota_pct     % del gasto de la función que va condicionado a la renta
--   dinero_pib_pct              prestaciones en dinero (no en especie), % del PIB
with funciones (funcion, funcion_nombre, orden) as (
    values
        ('TOTAL', 'Total', 0), ('OLD', 'Vejez', 1), ('SICK', 'Enfermedad y atención sanitaria', 2),
        ('SRV', 'Supervivencia', 3), ('DIS', 'Discapacidad', 4), ('UNE', 'Desempleo', 5),
        ('FAM', 'Familia e hijos', 6), ('EXCL', 'Exclusión social', 7), ('HOU', 'Vivienda', 8)
),

paises as (
    select eurostat as geo, cod_pais, pais, coalesce(es_ue, false) as es_miembro_ue
    from {{ ref('paises_iso') }}
    where (es_europa and not coalesce(es_agregado, false)) or cod_pais = 'EU27_2020'
),

base as (
    select
        cast(anio as integer) as anio,
        geo,
        funcion,
        max(case when prestacion = 'SPR' and condicion = 'TOTAL' and unidad = 'PC_GDP' then valor end) as gasto_pib_pct,
        max(case when prestacion = 'SPR' and condicion = 'MT' and unidad = 'PC_GDP' then valor end) as condicionadas_pib_pct,
        max(case when prestacion = 'SPR' and condicion = 'TOTAL' and unidad = 'MIO_EUR' then valor end) as gasto_meur,
        max(case when prestacion = 'SPR' and condicion = 'MT' and unidad = 'MIO_EUR' then valor end) as condicionadas_meur,
        -- vivienda no tiene desglose en dinero: todo es en especie
        max(case when prestacion = 'CASH' and condicion = 'TOTAL' and unidad = 'PC_GDP' then valor end) as dinero_pib_pct
    from {{ source('raw_proteccion', 'proteccion_eurostat_tipo') }}
    group by 1, 2, 3
),

total as (
    select
        anio,
        geo,
        'TOTAL' as funcion,
        sum(gasto_pib_pct) as gasto_pib_pct,
        sum(coalesce(condicionadas_pib_pct, 0)) as condicionadas_pib_pct,
        sum(gasto_meur) as gasto_meur,
        sum(coalesce(condicionadas_meur, 0)) as condicionadas_meur,
        sum(coalesce(dinero_pib_pct, 0)) as dinero_pib_pct
    from base
    where gasto_pib_pct is not null
    group by anio, geo
    having count(*) = 8
),

todo as (
    select * from base where gasto_pib_pct is not null
    union all
    select * from total
)

select
    t.anio,
    p.cod_pais,
    case when p.cod_pais = 'EU27_2020' then 'UE-27' else p.pais end as pais,
    p.cod_pais = 'EU27_2020' as es_ue,
    p.es_miembro_ue,
    t.funcion,
    f.funcion_nombre,
    f.orden,
    t.gasto_pib_pct,
    t.condicionadas_pib_pct,
    case when t.gasto_meur > 0 then 100 * t.condicionadas_meur / t.gasto_meur end as condicionadas_cuota_pct,
    t.dinero_pib_pct,
    t.gasto_meur,
    t.condicionadas_meur
from todo t
join paises p on p.geo = t.geo
join funciones f on f.funcion = t.funcion
order by p.cod_pais, t.anio, f.orden
