-- Becas generales del Estado (AGE) y del País Vasco para estudios universitarios por curso,
-- territorio (España y comunidad de la universidad) y nivel (Total, Grado, Máster,
-- Licenciaturas y diplomaturas), cursos 2015-16 a 2023-24 (SIIU, Estadística de Becas).
-- Euros reales con el deflactor del año del final del curso. importe_medio = importe /
-- beneficiarios. becarios_por_100_matriculados = beneficiarios / matriculados del mismo
-- nivel (Total: grado + máster + licenciaturas y diplomaturas, sin doctorado) * 100.
-- becados_pct y becados_nuevo_ingreso_pct: porcentaje publicado por el SIIU para el grado
-- (universidades presenciales), solo en las filas de Grado.
-- Las universidades del Estado (UNED, UIMP) cuentan en España pero no en ninguna comunidad.
with b as (
    select
        curso,
        cast(anio as integer) as anio,
        cod_ccaa,
        case when nivel_academico = '1º y 2º ciclo' then 'Licenciaturas y diplomaturas'
             else nivel_academico end as nivel_academico,
        max(valor) filter (where medida = 'beneficiarios') as beneficiarios,
        max(valor) filter (where medida = 'importe_miles_eur') as importe_miles_eur
    from {{ source('raw_universidad', 'universidad_siiu_becas') }}
    where cod_ccaa not in ('EST', 'ND')
    group by all
),

pct as (
    select
        cast(anio as integer) as anio,
        cod_ccaa,
        max(pct) filter (where indicador like '% Sobre total%') as becados_pct,
        max(pct) filter (where indicador like '% Sobre estudiantes de nuevo%') as becados_nuevo_ingreso_pct
    from {{ source('raw_universidad', 'universidad_siiu_becados_pct') }}
    group by all
),

m as (
    select
        anio,
        cod,
        nivel_academico,
        sum(matriculados) as matriculados
    from {{ ref('universidad_estudiantes') }}
    where tipo_universidad = 'Total' and sexo = 'Ambos sexos' and rama = 'Total'
      and nivel_academico in ('Grado', 'Máster', 'Licenciaturas y diplomaturas')
    group by all
),

m_total as (
    select anio, cod, 'Total' as nivel_academico, sum(matriculados) as matriculados
    from m group by all
    union all
    select * from m
)

select
    b.curso,
    b.anio,
    case when b.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    b.cod_ccaa as cod,
    t.nombre,
    b.nivel_academico,
    cast(b.beneficiarios as bigint) as beneficiarios,
    round(b.importe_miles_eur / 1000, 3) as importe_meur,
    round(b.importe_miles_eur / 1000 * d.factor, 3) as importe_meur_real,
    round(b.importe_miles_eur * 1000 / nullif(b.beneficiarios, 0) * d.factor, 0) as importe_medio_eur_real,
    round(b.importe_miles_eur * 1000 / nullif(b.beneficiarios, 0), 0) as importe_medio_eur,
    mt.matriculados,
    round(b.beneficiarios / nullif(mt.matriculados, 0) * 100, 1) as becarios_por_100_matriculados,
    case when b.nivel_academico = 'Grado' then pct.becados_pct end as becados_pct,
    case when b.nivel_academico = 'Grado' then pct.becados_nuevo_ingreso_pct end as becados_nuevo_ingreso_pct,
    d.anio_base
from b
join {{ ref('territorios') }} t
  on t.cod = b.cod_ccaa and t.nivel = case when b.cod_ccaa = '00' then 'pais' else 'ccaa' end
left join {{ ref('deflactor') }} d on d.anio = b.anio
left join m_total mt on mt.anio = b.anio and mt.cod = b.cod_ccaa and mt.nivel_academico = b.nivel_academico
left join pct on pct.anio = b.anio and pct.cod_ccaa = b.cod_ccaa
