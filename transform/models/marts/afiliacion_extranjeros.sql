-- Afiliados medios a la Seguridad Social por nacionalidad, mes a mes desde enero de 2022 (libros
-- de afiliados extranjeros de la Seguridad Social, todos los regímenes). Incluye España.
--   cod_pais / pais: país de nacionalidad (ISO 3166-1 alfa-2 y nombre en castellano). El código
--     numérico de la Seguridad Social se traduce con el seed afiliacion_paises_ss; quedan fuera
--     los apátridas, «no consta» y los territorios sin fila en paises_iso (Taiwán, Sáhara
--     Occidental y otros), unos 6.000 afiliados en total.
--   afiliados, mujeres_pct.
--   pct_extranjeros: % del total de afiliados extranjeros del mes (NULL para España).
--   variacion_interanual_pct: frente al mismo mes del año anterior.
with base as (
    select
        make_date(cast(e.anio as integer), cast(e.mes as integer), 1) as fecha,
        m.cod_pais,
        sum(e.afiliados) as afiliados,
        sum(e.afiliados) filter (where e.sexo = 'Mujeres') as mujeres
    from {{ source('raw_afiliacion', 'afiliacion_ext_pais') }} e
    join {{ ref('afiliacion_paises_ss') }} m on m.cod_pais_num = e.cod_pais_num
    group by 1, 2
),

total_ext as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        sum(afiliados) as extranjeros
    from {{ source('raw_afiliacion', 'afiliacion_ext_pais') }}
    where cod_pais_num <> 724
    group by 1
)

select
    b.cod_pais,
    p.pais,
    b.fecha,
    year(b.fecha) as anio,
    month(b.fecha) as mes,
    b.afiliados,
    100.0 * b.mujeres / b.afiliados as mujeres_pct,
    case when b.cod_pais <> 'ES' then 100.0 * b.afiliados / t.extranjeros end as pct_extranjeros,
    100.0 * (b.afiliados / a.afiliados - 1) as variacion_interanual_pct
from base b
join {{ ref('paises_iso') }} p on p.cod_pais = b.cod_pais
join total_ext t on t.fecha = b.fecha
left join base a on a.cod_pais = b.cod_pais and a.fecha = cast(b.fecha - interval 1 year as date)
order by b.cod_pais, b.fecha
