-- Gasto de los hogares por grupo de gasto, total y por quintil de gasto (Encuesta de
-- Presupuestos Familiares del INE, base 2016, tabla 73828), 2016-2025, en euros
-- corrientes y constantes, por hogar y por persona, y peso de cada grupo en el gasto.
-- Se añaden las filas del total nacional de la base 2006 (tabla 10627, 2006-2015) con
-- base_epf = 2006: miden el gasto de otra forma y no se empalman con la base 2016.
-- El gasto de la EPF incluye el alquiler imputado de las viviendas en propiedad (lo
-- que pagaría el dueño si la alquilara), que va en «Vivienda y energía».
with b2016 as (
    select
        cast(anio as integer) as anio,
        split_part(serie, '. ', 1) as medida,
        split_part(serie, '. ', 2) as quintil,
        regexp_extract(serie, '^[^.]*\. [^.]*\. (.*)\. Dato base\.$', 1) as grupo,
        valor
    from {{ source('raw_costevida', 'costevida_epf_quintiles') }}
),

ancho as (
    select
        anio,
        quintil,
        grupo,
        max(valor) filter (where medida = 'Gasto medio por hogar') as gasto_hogar_eur,
        max(valor) filter (where medida = 'Gasto medio por persona') as gasto_persona_eur,
        max(valor) filter (where medida = 'Distribución (porcentajes verticales)') as peso_pct
    from b2016
    group by anio, quintil, grupo
),

b2006 as (
    select
        cast(anio as integer) as anio,
        'Total' as quintil,
        'Índice general' as grupo,
        max(valor) filter (where serie like '%por hogar%') as gasto_hogar_eur,
        max(valor) filter (where serie like '%por persona%') as gasto_persona_eur,
        100.0 as peso_pct
    from {{ source('raw_costevida', 'costevida_epf_serie2006') }}
    group by anio
),

todo as (
    select *, 2016 as base_epf from ancho
    union all
    select *, 2006 as base_epf from b2006
)

select
    t.anio,
    t.base_epf,
    t.quintil,
    case t.quintil when 'Total' then 0 else cast(right(t.quintil, 1) as integer) end as orden_quintil,
    t.grupo,
    g.grupo_corto,
    g.orden,
    t.gasto_hogar_eur,
    t.gasto_persona_eur,
    t.gasto_hogar_eur * d.factor as gasto_hogar_eur_real,
    t.gasto_persona_eur * d.factor as gasto_persona_eur_real,
    d.anio_base,
    t.peso_pct
from todo t
join {{ ref('stg_costevida_grupos_epf') }} g on g.grupo = t.grupo
left join {{ ref('deflactor') }} d on d.anio = t.anio
