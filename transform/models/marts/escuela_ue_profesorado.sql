-- Profesorado en Europa: alumnos por docente (educ_uoe_perp04) y docentes por edad y sexo
-- (educ_uoe_perp01) de España, la UE-27 y países de referencia, por nivel CINE, desde 2013.
-- Fuente: Eurostat (UOE). mujeres_pct, mayores_50_pct y menores_30_pct sobre el total de
-- docentes del nivel. «Menos de 30» suma los tramos Y_LT25 y Y25-29.
with e as (
    select geo, cast(anio as integer) as anio, dataset, isced11, edad, sexo, valor
    from {{ source('raw_escuela', 'escuela_eurostat') }}
    where dataset in ('educ_uoe_perp04', 'educ_uoe_perp01')
),

agregado as (
    select
        geo,
        anio,
        isced11,
        max(valor) filter (where dataset = 'educ_uoe_perp04') as alumnos_por_docente,
        max(valor) filter (where dataset = 'educ_uoe_perp01' and edad = 'TOTAL' and sexo = 'T') as docentes,
        max(valor) filter (where dataset = 'educ_uoe_perp01' and edad = 'TOTAL' and sexo = 'F') as docentes_mujeres,
        max(valor) filter (where dataset = 'educ_uoe_perp01' and edad = 'Y_GE50' and sexo = 'T') as docentes_50_mas,
        sum(valor) filter (where dataset = 'educ_uoe_perp01' and edad in ('Y_LT25', 'Y25-29') and sexo = 'T') as docentes_menos_30
    from e
    group by geo, anio, isced11
)

select
    a.anio,
    p.cod_pais,
    p.pais,
    a.isced11,
    case a.isced11
        when 'ED02' then 'Infantil (3-5 años)'
        when 'ED1' then 'Primaria'
        when 'ED2' then 'Secundaria inferior (ESO)'
        when 'ED3' then 'Secundaria superior'
        when 'ED2-4' then 'Secundaria y postsecundaria no superior'
    end as nivel_educativo,
    a.alumnos_por_docente,
    a.docentes,
    100.0 * a.docentes_mujeres / nullif(a.docentes, 0) as mujeres_pct,
    100.0 * a.docentes_50_mas / nullif(a.docentes, 0) as mayores_50_pct,
    100.0 * a.docentes_menos_30 / nullif(a.docentes, 0) as menores_30_pct
from agregado a
join {{ ref('paises_iso') }} p on p.eurostat = a.geo
where a.alumnos_por_docente is not null or a.docentes is not null
