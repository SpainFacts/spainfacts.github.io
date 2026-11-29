-- Personas cuidadoras no profesionales con convenio especial en la Seguridad Social
-- (IMSERSO con datos de la TGSS), por mes y comunidad desde enero de 2013.
-- Desde abril de 2019 la cuota la paga la Administración General del Estado (Real
-- Decreto-ley 6/2019); entre 2013 y marzo de 2019 el convenio era voluntario y lo pagaba
-- la persona cuidadora.
-- convenios_por_100_pe_cuidados: convenios por cada 100 prestaciones económicas para
-- cuidados en el entorno familiar del mismo mes (cuántas de esas prestaciones tienen una
-- cuidadora cotizando).
with largo as (
    select cast(fecha as date) as fecha, cod, variable, max(valor) as valor
    from {{ source('raw_dependencia', 'dependencia_cuidadores') }}
    group by 1, 2, 3
),

ancho as (
    select
        fecha,
        cod,
        max(valor) filter (where variable = 'convenios') as convenios,
        max(valor) filter (where variable = 'convenios_mujeres') as convenios_mujeres,
        max(valor) filter (where variable = 'convenios_hombres') as convenios_hombres
    from largo
    group by 1, 2
)

select
    a.fecha,
    cast(year(a.fecha) as integer) as anio,
    cast(month(a.fecha) as integer) as mes,
    case when a.cod = '00' then 'pais' else 'ccaa' end as nivel,
    a.cod,
    t.nombre,
    cast(a.convenios as bigint) as convenios,
    cast(a.convenios_mujeres as bigint) as convenios_mujeres,
    100.0 * a.convenios_mujeres / nullif(a.convenios_mujeres + a.convenios_hombres, 0) as mujeres_pct,
    m.prest_pe_cuidados_familiares,
    100.0 * a.convenios / nullif(m.prest_pe_cuidados_familiares, 0) as convenios_por_100_pe_cuidados,
    1000.0 * a.convenios / nullif(m.poblacion_65, 0) as convenios_por_1000_mayores
from ancho a
join {{ ref('territorios') }} t
    on t.cod = a.cod and t.nivel = case when a.cod = '00' then 'pais' else 'ccaa' end
left join {{ ref('dependencia_mensual') }} m on m.fecha = a.fecha and m.cod = a.cod
where a.convenios is not null
order by a.fecha, a.cod
