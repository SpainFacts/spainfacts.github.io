-- Cuña fiscal del salario de un soltero sin hijos con el 67 %, 100 % y 167 % del salario
-- medio de su país (OCDE, Taxing Wages): impuesto sobre la renta más cotizaciones del
-- trabajador y de la empresa, en % del coste laboral; y sus partes en % del salario bruto.
-- Países de la OCDE y media de la OCDE, desde 2000. Para España, además, el salario medio
-- bruto y neto que usa la OCDE (euros corrientes).
with r as (
    select iso3, medida, nivel_salario, cast(anio as integer) as anio, valor
    from {{ source('raw_nomina', 'nomina_ocde_cuna') }}
    where hogar = 'S_C0'
),

ancho as (
    select
        iso3, anio,
        cast(replace(nivel_salario, 'AW', '') as integer) as nivel_salario_pct,
        max(valor) filter (where medida = 'AV_TW') as cuna,
        max(valor) filter (where medida = 'AV_ITR') as irpf,
        max(valor) filter (where medida = 'AV_R_EMPEE_SSC') as cot_trab,
        max(valor) filter (where medida = 'AV_R_EMPER_SSC') as cot_emp,
        max(valor) filter (where medida = 'GEBT') as bruto,
        max(valor) filter (where medida = 'NIAT') as neto
    from r
    group by 1, 2, 3
),

paises as (
    select iso3, cod_pais, pais, coalesce(es_ue, false) as es_ue, false as es_agregado
    from {{ ref('paises_iso') }}
    where not coalesce(es_agregado, false)
    union all
    select 'OECD_REP', cod_pais, pais, false, true from {{ ref('paises_iso') }} where cod_pais = 'OECD'
)

select
    p.cod_pais,
    p.pais,
    p.es_ue,
    p.es_agregado,
    a.anio,
    a.nivel_salario_pct,
    round(a.cuna, 2) as cuna_fiscal_pct,
    round(a.irpf, 2) as irpf_pct,
    round(a.cot_trab, 2) as cotizacion_trabajador_pct,
    round(a.cot_emp, 2) as cotizacion_empresa_pct,
    case when p.cod_pais = 'ES' then round(a.bruto, 2) end as salario_bruto_eur,
    case when p.cod_pais = 'ES' then round(a.neto, 2) end as salario_neto_eur
from ancho a
join paises p on p.iso3 = a.iso3
where a.cuna is not null
