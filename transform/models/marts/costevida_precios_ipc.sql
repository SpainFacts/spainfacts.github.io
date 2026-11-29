-- IPC mensual de cada producto (subclase ECOICOP v2 del INE, tabla 76128), con el
-- nombre corto y la categoría de los productos destacados (seed costevida_productos_ipc).
--   indice_2019 / indice_2021: el índice con la media de 2019 (o de 2021) = 100;
--     solo para subclases con los 12 meses de ese año.
--   ponderacion_por_mil: peso de la subclase en la cesta del IPC del año en curso (76159).
-- Las subclases nuevas de la base 2025 solo tienen datos desde enero de 2026.
with crudo as (
    select
        fecha,
        regexp_extract(serie, '^Nacional\. (.*)\. (Índice|Variación anual)\.$', 1) as subclase,
        case when serie like '%. Índice.' then 'indice' else 'var_anual' end as tipo,
        valor
    from {{ source('raw_costevida', 'costevida_ipc_subclases') }}
),

mensual as (
    select
        fecha,
        subclase,
        max(valor) filter (where tipo = 'indice') as indice,
        max(valor) filter (where tipo = 'var_anual') as var_anual_pct
    from crudo
    group by fecha, subclase
),

media_2019 as (
    select subclase, avg(indice) as media
    from mensual
    where year(fecha) = 2019 and indice is not null
    group by subclase
    having count(*) = 12
),

media_2021 as (
    select subclase, avg(indice) as media
    from mensual
    where year(fecha) = 2021 and indice is not null
    group by subclase
    having count(*) = 12
),

pond as (
    select
        regexp_extract(serie, '^Total Nacional\. (.*)\. Ponderación\.$', 1) as subclase,
        valor as ponderacion_por_mil,
        cast(anio as integer) as anio_ponderacion
    from {{ source('raw_costevida', 'costevida_ipc_ponderaciones') }}
)

select
    m.fecha,
    cast(year(m.fecha) as integer) as anio,
    m.subclase,
    case
        when m.subclase = 'Índice general' then 'IPC general'
        else coalesce(p.producto, m.subclase)
    end as producto,
    case when m.subclase = 'Índice general' then 'General' else coalesce(p.categoria, 'Otros') end as categoria,
    m.subclase = 'Índice general' as es_general,
    p.subclase is not null as destacado,
    p.orden,
    m.indice,
    m.var_anual_pct,
    100 * m.indice / a.media as indice_2019,
    100 * m.indice / b.media as indice_2021,
    w.ponderacion_por_mil,
    w.anio_ponderacion
from mensual m
left join {{ ref('costevida_productos_ipc') }} p on p.subclase = m.subclase
left join media_2019 a on a.subclase = m.subclase
left join media_2021 b on b.subclase = m.subclase
left join pond w on w.subclase = m.subclase
where m.indice is not null
