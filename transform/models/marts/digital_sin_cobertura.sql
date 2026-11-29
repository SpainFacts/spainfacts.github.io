-- Elaboración propia: habitantes sin cobertura de cada tecnología por provincia,
-- comunidad y España. Población sin cobertura = suma(habitantes del padrón x (1 - cobertura))
-- de los municipios del territorio. Método en docs/elaboracion-propia/digital.md.
with m as (
    select * from {{ ref('stg_digital_cobertura_mun') }} where poblacion is not null
),

agregado as (
    select 'provincia' as nivel, cod_prov as cod, anio, tecnologia,
        sum(poblacion) as poblacion, sum(poblacion * (1 - cobertura)) as sin,
        count(*) as municipios, sum(case when cobertura = 0 then 1 else 0 end) as municipios_sin_cobertura
    from m group by cod_prov, anio, tecnologia
    union all
    select 'ccaa', cod_ccaa, anio, tecnologia,
        sum(poblacion), sum(poblacion * (1 - cobertura)),
        count(*), sum(case when cobertura = 0 then 1 else 0 end)
    from m where cod_ccaa is not null group by cod_ccaa, anio, tecnologia
    union all
    select 'pais', '00', anio, tecnologia,
        sum(poblacion), sum(poblacion * (1 - cobertura)),
        count(*), sum(case when cobertura = 0 then 1 else 0 end)
    from m group by anio, tecnologia
)

select
    a.nivel,
    a.cod,
    t.nombre,
    a.anio,
    a.tecnologia,
    cast(a.poblacion as bigint) as poblacion,
    cast(round(a.sin) as bigint) as poblacion_sin_cobertura,
    round(100 * a.sin / a.poblacion, 2) as sin_cobertura_pct,
    cast(a.municipios as integer) as municipios,
    cast(a.municipios_sin_cobertura as integer) as municipios_sin_cobertura
from agregado a
join {{ ref('territorios') }} t on t.nivel = a.nivel and t.cod = a.cod
