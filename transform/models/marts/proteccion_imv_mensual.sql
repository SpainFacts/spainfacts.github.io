-- Ingreso Mínimo Vital mes a mes por España, comunidad y provincia (Seguridad Social,
-- nómina mensual, desde enero de 2024; no se publicó el libro de julio de 2024).
--   hogares                     prestaciones en nómina (una por hogar o unidad de convivencia)
--   beneficiarios               personas que viven en esos hogares; _menores, los menores de 18
--   hogares_capi                hogares que cobran el complemento de ayuda para la infancia
--                               (en 2024 la fuente lo llama «prestaciones con API»)
--   titulares_mujeres_pct       % de titulares que son mujeres
--   importe_bruto_eur           nómina bruta del mes, con atrasos (dato secundario)
--   cuantia_media_hogar_eur     euros/mes por hogar, sin atrasos; _real en euros del año base
--   beneficiarios_por_1000_hab  con el padrón del año (o el último publicado)
--   importe_eur_hab             nómina bruta del mes por habitante
with pob as (
    select nivel, cod, anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total'
),

ultimo_pob as (
    select max(anio) as anio from pob
),

imv as (
    select
        make_date(cast(anio as integer), cast(mes as integer), 1) as fecha,
        cast(anio as integer) as anio,
        cast(mes as integer) as mes,
        nivel,
        cod,
        prestaciones as hogares,
        beneficiarios,
        beneficiarios_adultos,
        beneficiarios_menores,
        hogares_capi,
        titulares_mujeres,
        importe_bruto_eur,
        cuantia_media_hogar_eur
    from {{ source('raw_proteccion', 'proteccion_imv_nomina') }}
)

select
    i.fecha,
    i.anio,
    i.mes,
    i.nivel,
    i.cod,
    t.nombre,
    cast(i.hogares as integer) as hogares,
    cast(i.beneficiarios as integer) as beneficiarios,
    cast(i.beneficiarios_menores as integer) as beneficiarios_menores,
    cast(i.hogares_capi as integer) as hogares_capi,
    100 * i.titulares_mujeres / nullif(i.hogares, 0) as titulares_mujeres_pct,
    i.beneficiarios / nullif(i.hogares, 0) as beneficiarios_por_hogar,
    i.importe_bruto_eur,
    i.cuantia_media_hogar_eur,
    i.cuantia_media_hogar_eur * d.factor as cuantia_media_hogar_eur_real,
    d.anio_base,
    p.poblacion,
    1000 * i.beneficiarios / p.poblacion as beneficiarios_por_1000_hab,
    1000 * i.hogares / p.poblacion as hogares_por_1000_hab,
    i.importe_bruto_eur / p.poblacion as importe_eur_hab
from imv i
left join {{ ref('territorios') }} t on t.nivel = i.nivel and t.cod = i.cod
left join pob p on p.nivel = i.nivel and p.cod = i.cod
    and p.anio = least(i.anio, (select anio from ultimo_pob))
left join {{ ref('deflactor') }} d on d.anio = i.anio
order by i.fecha, i.nivel, i.cod
