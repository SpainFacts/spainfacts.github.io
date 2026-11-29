-- Precio público del crédito universitario en primera matrícula por curso, territorio
-- (España y comunidad), nivel (grado, máster habilitante, resto de máster) y rama, cursos
-- 2014-15 a 2024-25 (SIIU, Estadística de Precios Públicos Universitarios).
-- anio = año del final del curso. Euros reales: nominal * factor del deflactor de ese año
-- (euros del anio_base). curso_60 = precio de 60 créditos (un curso completo a tiempo
-- completo) con el precio medio. Sin la UNED (precio único estatal).
-- Elaboración propia (grado, todas las ramas, por comunidad): meses_bcm_grado = meses de base
-- media de cotización de los egresados de grado de esa comunidad, cuatro años después de
-- egresar y medida el mismo año natural del precio, que cuesta un grado de 240 créditos:
--   240 * precio medio / (base media de cotización anual / 12).
with p as (
    select
        curso,
        cast(anio as integer) as anio,
        cod_ccaa,
        case when nivel_academico = 'Grado' then 'Grado'
             when tipo_master = 'Habilitante o vinculado' then 'Máster habilitante'
             else 'Máster no habilitante' end as nivel_academico,
        rama,
        max(eur_credito) filter (where indicador = 'Precio medio') as precio_credito_eur,
        max(eur_credito) filter (where indicador = 'Precio medio ponderado') as precio_credito_ponderado_eur
    from {{ source('raw_universidad', 'universidad_siiu_precios') }}
    where cod_ccaa <> 'EST'
    group by all
),

bcm as (
    -- base media al 4.º año, en el año natural de la medición (año de egreso + 4)
    select cod_ccaa, cast(anio_egreso + anios_despues as integer) as anio_medicion, bcm_eur
    from {{ source('raw_universidad', 'universidad_siiu_bcm_ccaa') }}
    where anios_despues = 4 and cod_ccaa <> 'EST'
)

select
    p.curso,
    p.anio,
    case when p.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    p.cod_ccaa as cod,
    t.nombre,
    p.nivel_academico,
    p.rama,
    round(p.precio_credito_eur, 2) as precio_credito_eur,
    round(p.precio_credito_ponderado_eur, 2) as precio_credito_ponderado_eur,
    round(p.precio_credito_eur * d.factor, 2) as precio_credito_eur_real,
    round(60 * p.precio_credito_eur, 0) as curso_60_eur,
    round(60 * p.precio_credito_eur * d.factor, 0) as curso_60_eur_real,
    case when p.nivel_academico = 'Grado' and p.rama = 'Total' then round(b.bcm_eur, 0) end as bcm_4_anios_eur,
    case when p.nivel_academico = 'Grado' and p.rama = 'Total'
         then round(240 * p.precio_credito_eur / (b.bcm_eur / 12), 2) end as meses_bcm_grado,
    d.anio_base
from p
join {{ ref('territorios') }} t
  on t.cod = p.cod_ccaa and t.nivel = case when p.cod_ccaa = '00' then 'pais' else 'ccaa' end
left join {{ ref('deflactor') }} d on d.anio = p.anio
left join bcm b on b.cod_ccaa = p.cod_ccaa and b.anio_medicion = p.anio
where p.precio_credito_eur is not null
