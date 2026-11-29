-- Días no trabajados por huelgas y cierres patronales por 1.000 trabajadores por país
-- (OIT, ILOSTAT STR_DAYS_ECO_RT_A). Un país-año puede venir de varias fuentes y
-- clasificaciones de actividad: se elige el total agregado, luego el de sectores y luego
-- el de la CIIU, y la fuente de código mayor.
with base as (
    select
        ref_area,
        cast(anio as integer) as anio,
        valor,
        row_number() over (
            partition by ref_area, anio
            order by
                case clasificacion
                    when 'ECO_AGGREGATE_TOTAL' then 1
                    when 'ECO_SECTOR_TOTAL' then 2
                    when 'ECO_ISIC4_TOTAL' then 3
                    when 'ECO_ISIC3_TOTAL' then 4
                    else 5
                end,
                fuente desc
        ) as orden
    from {{ source('raw_condiciones', 'condiciones_ilo_huelgas') }}
)

select
    p.cod_pais,
    p.pais,
    b.anio,
    round(b.valor, 1) as jornadas_por_1000_trabajadores,
    p.cod_pais || '-' || b.anio as clave
from base as b
inner join {{ ref('paises_iso') }} as p on p.iso3 = b.ref_area
where b.orden = 1
