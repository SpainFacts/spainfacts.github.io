-- Trabajadores en ERTE el último día de cada mes (Seguridad Social), desde marzo de 2020.
--   etapa: 'COVID-19' (marzo 2020 - marzo 2022, ERTE ligados a la pandemia) o 'Estatuto de los
--     Trabajadores' (desde abril de 2022: ERTE de los artículos 47 y 47 bis, incluido el
--     Mecanismo RED).
--   trabajadores_erte: total; suspension_total / suspension_parcial: con el contrato suspendido
--     o con reducción de jornada.
--   erte_por_100_afiliados: trabajadores en ERTE por cada 100 afiliados medios del mes
--     (afiliados de la serie por regímenes; el ERTE se mide el último día y la afiliación es la
--     media del mes, así que es una aproximación).
with mes as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        sum(trabajadores) as trabajadores_erte,
        sum(trabajadores) filter (where suspension = 'Total') as suspension_total,
        sum(trabajadores) filter (where suspension = 'Parcial') as suspension_parcial,
        bool_and(covid) as covid
    from {{ source('raw_afiliacion', 'afiliacion_erte') }}
    group by 1
),

afi as (
    select make_date(cast(anio as integer), cast(mes as integer), 1) as fecha, afiliados
    from {{ source('raw_pensiones', 'ss_afiliados_regimen') }}
    where regimen = 'Total'
)

select
    m.fecha,
    year(m.fecha) as anio,
    month(m.fecha) as mes,
    case when m.covid then 'COVID-19' else 'Estatuto de los Trabajadores' end as etapa,
    cast(m.trabajadores_erte as bigint) as trabajadores_erte,
    cast(m.suspension_total as bigint) as suspension_total,
    cast(m.suspension_parcial as bigint) as suspension_parcial,
    100.0 * m.trabajadores_erte / a.afiliados as erte_por_100_afiliados
from mes m
left join afi a using (fecha)
order by m.fecha
