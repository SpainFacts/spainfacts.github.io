-- Ingresos de las universidades públicas (derechos reconocidos netos) por año, territorio
-- (España y comunidad) y capítulo o artículo del presupuesto, 2012-2023 (SIIU, Estadística
-- de Financiación y Gasto de las Universidades Públicas).
-- Euros reales con el deflactor del año. eur_por_estudiante_real = ingresos reales /
-- matriculados en universidades públicas de esa comunidad (todos los niveles) en el curso
-- que acaba ese año (2022-23 para 2023). Las universidades del Estado (UNED, UIMP) cuentan
-- en España pero no en ninguna comunidad.
-- es_capitulo distingue los capítulos y los totales (que no se suman entre sí) de los
-- artículos que los desglosan (Art.31 precios públicos, Art.40/45 y 70/75 transferencias
-- del Estado y de la comunidad).
with r as (
    select
        cast(anio as integer) as anio,
        cod_ccaa,
        capitulo,
        eur
    from {{ source('raw_universidad', 'universidad_siiu_ingresos') }}
    where cod_ccaa not in ('EST', 'ND')
),

m as (
    select anio, cod, matriculados
    from {{ ref('universidad_estudiantes') }}
    where nivel_academico = 'Total' and tipo_universidad = 'Pública' and sexo = 'Ambos sexos' and rama = 'Total'
)

select
    r.anio,
    case when r.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    r.cod_ccaa as cod,
    t.nombre,
    r.capitulo,
    not starts_with(r.capitulo, 'Art.') as es_capitulo,
    round(r.eur / 1e6, 3) as ingresos_meur,
    round(r.eur / 1e6 * d.factor, 3) as ingresos_meur_real,
    m.matriculados as matriculados_publicas,
    round(r.eur * d.factor / nullif(m.matriculados, 0), 0) as eur_por_estudiante_real,
    d.anio_base
from r
join {{ ref('territorios') }} t
  on t.cod = r.cod_ccaa and t.nivel = case when r.cod_ccaa = '00' then 'pais' else 'ccaa' end
left join {{ ref('deflactor') }} d on d.anio = r.anio
left join m on m.anio = r.anio and m.cod = r.cod_ccaa
