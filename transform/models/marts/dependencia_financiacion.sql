-- Financiación del sistema de dependencia por año y comunidad (IMSERSO, libro
-- «f_general»): lo que paga la Administración General del Estado (nivel mínimo, por
-- persona atendida y grado, y nivel acordado, por convenio con cada comunidad) frente al
-- gasto en dependencia que certifica cada comunidad (desde 2012).
--   aportacion_ccaa = gasto certificado - total AGE (incluye el copago de los usuarios,
--     que el certificado no separa);
--   age_pct = AGE / gasto certificado.
-- Euros constantes con ref('deflactor'); gasto por persona atendida con las personas con
-- prestación de diciembre (dependencia_mensual).
-- Navarra y País Vasco no reciben nivel acordado por convenio (lo calculan sus regímenes
-- forales). Ceuta y Melilla las gestiona el IMSERSO y no tienen hoja.
-- El año en curso (parcial) solo trae lo abonado por la AGE hasta el mes del libro.
with base as (
    select
        cast(anio as integer) as anio,
        cod,
        bool_or(parcial) as es_parcial,
        max(age_nivel_minimo_eur) as age_nivel_minimo_eur,
        max(age_total_eur) as age_total_eur,
        max(gasto_certificado_eur) as gasto_certificado_eur
    from {{ source('raw_dependencia', 'dependencia_financiacion') }}
    group by 1, 2
),

atendidas as (
    select anio, cod, con_prestacion, poblacion_65
    from {{ ref('dependencia_mensual') }}
    where mes = 12
)

select
    b.anio,
    b.es_parcial,
    case when b.cod = '00' then 'pais' else 'ccaa' end as nivel,
    b.cod,
    t.nombre,
    b.age_nivel_minimo_eur,
    b.age_total_eur - b.age_nivel_minimo_eur as age_nivel_acordado_eur,
    b.age_total_eur,
    b.gasto_certificado_eur,
    b.gasto_certificado_eur - b.age_total_eur as aportacion_ccaa_eur,
    100.0 * b.age_total_eur / nullif(b.gasto_certificado_eur, 0) as age_pct,
    d.anio_base,
    b.age_total_eur * d.factor as age_total_eur_real,
    b.gasto_certificado_eur * d.factor as gasto_certificado_eur_real,
    (b.gasto_certificado_eur - b.age_total_eur) * d.factor as aportacion_ccaa_eur_real,
    a.con_prestacion as personas_atendidas_dic,
    b.gasto_certificado_eur * d.factor / nullif(a.con_prestacion, 0) as gasto_por_atendida_eur_real,
    b.age_total_eur * d.factor / nullif(a.con_prestacion, 0) as age_por_atendida_eur_real,
    b.gasto_certificado_eur * d.factor / nullif(a.poblacion_65, 0) as gasto_por_mayor_eur_real
from base b
join {{ ref('territorios') }} t
    on t.cod = b.cod and t.nivel = case when b.cod = '00' then 'pais' else 'ccaa' end
left join {{ ref('deflactor') }} d on d.anio = b.anio and d.meses = 12
left join atendidas a on a.anio = b.anio and a.cod = b.cod
order by b.anio, b.cod
