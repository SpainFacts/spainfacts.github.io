-- Violencia contra las mujeres en Europa: comparación entre países.
-- Fuentes:
--   * Eurostat crim_hom_vrel: víctimas de homicidio intencionado según su relación
--     con el autor (pareja o expareja, familiar, cualquiera de los dos), por sexo,
--     en número y por 100.000 habitantes del mismo sexo (estadísticas policiales
--     que cada país envía a Eurostat; no siempre coinciden con las de la DGVG).
--   * Eurostat gbv_ipv_type: Encuesta europea de violencia de género 2021 (EU-GBV),
--     % de mujeres de 18 a 74 años que alguna vez tuvieron pareja y han sufrido
--     violencia de su pareja a lo largo de la vida. EU_V es la media de los países
--     que hicieron la encuesta.
with base as (
    select
        geo, anio,
        case categoria when 'IPTN' then 'homicidio_pareja' when 'FAM' then 'homicidio_familiar' else 'homicidio_pareja_familiar' end as indicador,
        case sexo when 'F' then 'Mujeres' when 'M' then 'Hombres' else 'Total' end as sexo,
        case unidad when 'NR' then 'víctimas' else 'por 100.000 habitantes del mismo sexo' end as unidad,
        valor
    from {{ source('raw_genero', 'genero_eurostat') }}
    where dataset = 'crim_hom_vrel'
    union all
    select
        geo, anio,
        case categoria
            when 'PHY_THRT_SX' then 'pareja_fisica_sexual'
            when 'PSY_PHY_THRT_SX' then 'pareja_cualquiera'
            when 'PSY' then 'pareja_psicologica'
            when 'SX' then 'pareja_sexual'
        end,
        'Mujeres',
        '% de mujeres que han tenido pareja',
        valor
    from {{ source('raw_genero', 'genero_eurostat') }}
    where dataset = 'gbv_ipv_type'
),
nombres as (
    select * from (values
        ('homicidio_pareja', 'Víctimas de homicidio a manos de su pareja o expareja', 1),
        ('homicidio_familiar', 'Víctimas de homicidio a manos de un familiar', 2),
        ('homicidio_pareja_familiar', 'Víctimas de homicidio a manos de su pareja, expareja o un familiar', 3),
        ('pareja_fisica_sexual', 'Mujeres que han sufrido violencia física (incluidas amenazas) o sexual de su pareja', 10),
        ('pareja_cualquiera', 'Mujeres que han sufrido violencia física, sexual o psicológica de su pareja', 11),
        ('pareja_psicologica', 'Mujeres que han sufrido violencia psicológica de su pareja', 12),
        ('pareja_sexual', 'Mujeres que han sufrido violencia sexual de su pareja', 13)
    ) as t(indicador, indicador_nombre, orden)
)
select
    coalesce(p.cod_pais, b.geo) as cod_pais,
    coalesce(p.pais, case b.geo when 'EU_V' then 'Media de los países encuestados' else b.geo end) as pais,
    coalesce(p.es_ue, false) as es_ue,
    cast(b.anio as integer) as anio,
    b.indicador,
    n.indicador_nombre,
    n.orden,
    b.sexo,
    b.unidad,
    b.valor
from base b
join nombres n on n.indicador = b.indicador
left join {{ ref('paises_iso') }} p on p.eurostat = b.geo
