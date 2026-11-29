-- Resultados de la ciencia y la innovación por país, en formato largo (indicador, unidad, valor):
--   patentes_epo        solicitudes de patentes a la Oficina Europea de Patentes por millón de
--                       habitantes (Eurostat pat_ep_tot, país del solicitante); valor_total: número
--   articulos           artículos científicos y técnicos por millón de habitantes (Banco Mundial
--                       IP.JRN.ARTC.SC / población); valor_total: número
--   doctorados          titulados de doctorado por 100.000 habitantes (Eurostat educ_uoe_grad02 /
--                       población); valor_total: número
--   doctoras_pct        mujeres en % de los titulados de doctorado
--   alta_tecnologia_pct exportaciones de alta tecnología en % de las exportaciones (htec_si_exp4)
--   innovadoras_pct     empresas con actividad innovadora en % de las de 10 o más asalariados
--                       (encuesta comunitaria de innovación 2018, 2020, 2022; el año es el de la ola)
--   innovadoras_10_49_pct, innovadoras_50_249_pct, innovadoras_250_pct: lo mismo por tamaño
--   innovacion_producto_pct empresas con innovación de producto, en %
-- Población: poblacion_paises (Eurostat / Banco Mundial).
with pob as (
    select cod_pais, anio, poblacion from {{ ref('poblacion_paises') }}
),

patentes as (
    select cast(anio as integer) as anio, geo,
           max(case when unit = 'P_MHAB' then valor end) as valor,
           max(case when unit = 'NR' then valor end) as valor_total
    from {{ source('raw_ciencia', 'ciencia_patentes') }}
    group by 1, 2
),

doct as (
    select cast(anio as integer) as anio, geo,
           max(case when sex = 'T' then valor end) as total,
           max(case when sex = 'F' then valor end) as mujeres
    from {{ source('raw_ciencia', 'ciencia_doctorados') }}
    group by 1, 2
),

eurostat as (
    select anio, geo, 'patentes_epo' as indicador, valor, valor_total from patentes
    union all
    select anio, geo, 'doctoras_pct', 100.0 * mujeres / nullif(total, 0), null from doct
    union all
    select cast(anio as integer), geo, 'alta_tecnologia_pct', valor, null
    from {{ source('raw_ciencia', 'ciencia_alta_tecnologia') }}
    union all
    select cast(ola as integer), geo,
           case
               when enterpr = 'PRD' then 'innovacion_producto_pct'
               when sizeclas = 'TOTAL' then 'innovadoras_pct'
               when sizeclas = '10-49' then 'innovadoras_10_49_pct'
               when sizeclas = '50-249' then 'innovadoras_50_249_pct'
               when sizeclas = 'GE250' then 'innovadoras_250_pct'
           end,
           valor, null
    from {{ source('raw_ciencia', 'ciencia_innovacion') }}
    where enterpr = 'INN' or (enterpr = 'PRD' and sizeclas = 'TOTAL')
),

con_pais as (
    select e.anio, p.cod_pais, p.pais, p.es_ue, e.indicador, e.valor, e.valor_total
    from eurostat e
    join {{ ref('stg_ciencia_paises') }} p on p.geo = e.geo
    union all
    select d.anio, p.cod_pais, p.pais, p.es_ue, 'doctorados', 100000.0 * d.total / pb.poblacion, d.total
    from doct d
    join {{ ref('stg_ciencia_paises') }} p on p.geo = d.geo
    join pob pb on pb.cod_pais = p.cod_pais and pb.anio = d.anio
    union all
    select cast(a.anio as integer), i.cod_pais, i.pais, coalesce(i.es_ue, false), 'articulos',
           1000000.0 * a.articulos / pb.poblacion, a.articulos
    from {{ source('raw_ciencia', 'ciencia_publicaciones') }} a
    join {{ ref('paises_iso') }} i on i.iso3 = a.iso3
    join pob pb on pb.cod_pais = i.cod_pais and pb.anio = cast(a.anio as integer)
    where not coalesce(i.es_agregado, false) or i.cod_pais = 'EU27_2020'
)

select
    c.anio,
    c.cod_pais,
    c.pais,
    c.es_ue,
    c.indicador,
    case c.indicador
        when 'patentes_epo' then 'Solicitudes de patentes europeas'
        when 'articulos' then 'Artículos científicos y técnicos'
        when 'doctorados' then 'Titulados de doctorado'
        when 'doctoras_pct' then 'Mujeres entre los titulados de doctorado'
        when 'alta_tecnologia_pct' then 'Exportaciones de alta tecnología'
        when 'innovadoras_pct' then 'Empresas con actividad innovadora'
        when 'innovadoras_10_49_pct' then 'Empresas con actividad innovadora (10 a 49 asalariados)'
        when 'innovadoras_50_249_pct' then 'Empresas con actividad innovadora (50 a 249 asalariados)'
        when 'innovadoras_250_pct' then 'Empresas con actividad innovadora (250 o más asalariados)'
        when 'innovacion_producto_pct' then 'Empresas con innovación de producto'
    end as nombre_indicador,
    case
        when c.indicador in ('patentes_epo', 'articulos') then 'por millón de habitantes'
        when c.indicador = 'doctorados' then 'por 100.000 habitantes'
        when c.indicador = 'doctoras_pct' then '% de los titulados de doctorado'
        when c.indicador = 'alta_tecnologia_pct' then '% de las exportaciones'
        else '% de las empresas de 10 o más asalariados'
    end as unidad,
    c.valor,
    c.valor_total
from con_pais c
where c.valor is not null
