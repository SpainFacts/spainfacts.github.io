-- Elaboración propia: cobertura de banda ancha por tamaño de municipio («brecha rural»).
-- Para cada año, tecnología y tramo de población, población cubierta =
-- suma(cobertura del municipio x habitantes del padrón de ese año); la cobertura del
-- tramo es población cubierta / población del tramo. Es una media ponderada por
-- habitantes, no la media simple de los municipios. Método en docs/elaboracion-propia/digital.md.
with m as (
    select *,
        case
            when poblacion < 1000 then 'Menos de 1.000'
            when poblacion < 5000 then '1.000 a 4.999'
            when poblacion < 20000 then '5.000 a 19.999'
            when poblacion < 50000 then '20.000 a 49.999'
            else '50.000 o más'
        end as tramo,
        case
            when poblacion < 1000 then 1
            when poblacion < 5000 then 2
            when poblacion < 20000 then 3
            when poblacion < 50000 then 4
            else 5
        end as orden
    from {{ ref('stg_digital_cobertura_mun') }}
    where poblacion is not null
)

select
    anio,
    tramo,
    orden,
    tecnologia,
    cast(count(*) as integer) as municipios,
    cast(sum(poblacion) as bigint) as poblacion,
    cast(round(sum(poblacion * cobertura)) as bigint) as poblacion_cubierta,
    cast(round(sum(poblacion * (1 - cobertura))) as bigint) as poblacion_sin_cobertura,
    round(100 * sum(poblacion * cobertura) / sum(poblacion), 2) as cobertura_pct,
    cast(sum(case when cobertura = 0 then 1 else 0 end) as integer) as municipios_sin_cobertura
from m
group by anio, tramo, orden, tecnologia
