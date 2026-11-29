-- Inflación «de cada bolsillo» (elaboración propia, método en
-- docs/elaboracion-propia/costevida.md): IPC recalculado con la cesta de gasto de los
-- hogares de cada tramo de ingresos mensuales netos.
--   Pesos: distribución del gasto por subgrupos COICOP 2018 de la EPF del INE (tabla
--     73823) para cada tramo de ingresos, sin el alquiler imputado de las viviendas en
--     propiedad (el IPC tampoco lo incluye) y reescalados a 100. Cada subgrupo de la EPF
--     se casa con su subgrupo del IPC (seed costevida_epf_ipc).
--   Precios: índices nacionales de subgrupos del IPC base 2025 (tabla 76126).
--   Fórmula: Laspeyres encadenado cada diciembre, como el IPC. En el año Y se usan los
--     pesos de la EPF del año Y-1 (o la última publicada) y los precios relativos a
--     diciembre de Y-1. Índice = 100 en diciembre de 2017.
-- Se añade el IPC general oficial con la misma base para comparar.
with epf as (
    -- los tramos llevan puntos de millar («De 1.000 a 1.499 euros»): se separan por patrón
    select
        cast(anio as integer) as anio_epf,
        regexp_extract(serie, '^(Total|Hasta 499 euros|De [0-9.]+ a [0-9.]+ euros|5\.000 euros o más)\. (.*)\. Porcentaje\.$', 1) as tramo,
        regexp_extract(serie, '^(Total|Hasta 499 euros|De [0-9.]+ a [0-9.]+ euros|5\.000 euros o más)\. (.*)\. Porcentaje\.$', 2) as subgrupo_epf,
        valor
    from {{ source('raw_costevida', 'costevida_epf_ingresos') }}
    where valor is not null
),

pesos_epf as (
    select
        r.anio_epf,
        r.tramo,
        m.subgrupo_ipc,
        sum(r.valor) as peso
    from epf r
    join {{ ref('costevida_epf_ipc') }} m on m.subgrupo_epf = r.subgrupo_epf
    where m.subgrupo_ipc is not null and m.subgrupo_ipc <> ''
    group by r.anio_epf, r.tramo, m.subgrupo_ipc
),

pesos as (
    select anio_epf, tramo, subgrupo_ipc, peso / sum(peso) over (partition by anio_epf, tramo) as peso
    from pesos_epf
),

idx as (
    select
        fecha,
        regexp_extract(serie, '^Nacional\. (.*)\. Índice\.$', 1) as subgrupo,
        valor as indice
    from {{ source('raw_costevida', 'costevida_ipc_subgrupos') }}
),

anios as (
    select distinct
        cast(year(fecha) as integer) as anio,
        least(cast(year(fecha) as integer) - 1, (select max(anio_epf) from pesos)) as anio_epf
    from idx
    where year(fecha) >= 2018
),

dic as (
    select cast(year(fecha) as integer) + 1 as anio, subgrupo, indice as indice_dic
    from idx
    where month(fecha) = 12
),

eslabon as (
    -- L(m): coste de la cesta del mes m respecto a diciembre del año anterior
    select
        i.fecha,
        a.anio,
        a.anio_epf,
        p.tramo,
        sum(p.peso * i.indice / d.indice_dic) / sum(p.peso) as l
    from idx i
    join anios a on a.anio = year(i.fecha)
    join dic d on d.anio = a.anio and d.subgrupo = i.subgrupo
    join pesos p on p.anio_epf = a.anio_epf and p.subgrupo_ipc = i.subgrupo
    group by i.fecha, a.anio, a.anio_epf, p.tramo
),

cadena as (
    -- producto de los eslabones de diciembre de los años anteriores
    select
        tramo,
        anio,
        exp(coalesce(sum(ln(l)) over (partition by tramo order by anio rows between unbounded preceding and 1 preceding), 0)) as acumulado
    from eslabon
    where month(fecha) = 12 or fecha = (select max(fecha) from eslabon)
    qualify row_number() over (partition by tramo, anio order by fecha desc) = 1
),

propio as (
    select
        e.fecha,
        e.anio,
        case e.tramo when 'Total' then 'Todos los hogares (cesta de la EPF)' else e.tramo end as nivel_ingresos,
        case e.tramo
            when 'Hasta 499 euros' then 1
            when 'De 500 a 999 euros' then 2
            when 'De 1.000 a 1.499 euros' then 3
            when 'De 1.500 a 1.999 euros' then 4
            when 'De 2.000 a 2.499 euros' then 5
            when 'De 2.500 a 2.999 euros' then 6
            when 'De 3.000 a 4.999 euros' then 7
            when '5.000 euros o más' then 8
            else 0
        end as orden,
        e.anio_epf as anio_pesos_epf,
        100 * c.acumulado * e.l as indice
    from eslabon e
    join cadena c on c.tramo = e.tramo and c.anio = e.anio
),

oficial as (
    select
        i.fecha,
        cast(year(i.fecha) as integer) as anio,
        'IPC general (INE)' as nivel_ingresos,
        9 as orden,
        cast(null as integer) as anio_pesos_epf,
        100 * i.indice / b.indice as indice
    from idx i
    cross join (select indice from idx where subgrupo = 'Índice general' and fecha = date '2017-12-01') b
    where i.subgrupo = 'Índice general' and i.fecha >= date '2018-01-01'
),

todo as (
    select * from propio
    union all
    select * from oficial
),

media_2019 as (
    select nivel_ingresos, avg(indice) as media from todo where anio = 2019 group by nivel_ingresos
)

select
    t.fecha,
    t.anio,
    t.nivel_ingresos,
    t.orden,
    t.nivel_ingresos <> 'IPC general (INE)' as es_elaboracion_propia,
    t.anio_pesos_epf,
    t.indice as indice_dic2017,
    100 * t.indice / m.media as indice_2019,
    100 * (t.indice / lag(t.indice, 12) over (partition by t.nivel_ingresos order by t.fecha) - 1) as var_anual_pct
from todo t
join media_2019 m using (nivel_ingresos)
