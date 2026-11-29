-- Cuña fiscal sobre el salario (OCDE, Taxing Wages): impuesto sobre la renta más cotizaciones
-- del trabajador y de la empresa, menos prestaciones en efectivo, en % del coste laboral total
-- (salario bruto más cotizaciones de la empresa), por tipo de hogar y nivel de salario
-- (en % del salario medio del país), países de la OCDE y media OCDE, desde 2000. Para el
-- soltero sin hijos con el salario medio se da además su descomposición.
with r as (
    select iso3, medida, hogar, salario_principal, salario_conyuge, cast(anio as integer) as anio,
           valor_pct, tabla
    from {{ source('raw_impuestos', 'impuestos_ocde_cuna') }}
    where valor_pct is not null
),

hogares as (
    select * from (values
        ('S_C0', 'AW67', '_Z', 'Soltero sin hijos, 67 % del salario medio', 1),
        ('S_C0', 'AW100', '_Z', 'Soltero sin hijos, salario medio', 2),
        ('S_C0', 'AW167', '_Z', 'Soltero sin hijos, 167 % del salario medio', 3),
        ('S_C2', 'AW67', '_Z', 'Monoparental con 2 hijos, 67 % del salario medio', 4),
        ('C_C2', 'AW100', 'NOEARN_UNEMP', 'Pareja con 2 hijos, un sueldo medio', 5),
        ('C_C2', 'AW100', 'AW67', 'Pareja con 2 hijos, sueldos del 100 % y 67 %', 6),
        ('C_C0', 'AW100', 'AW67', 'Pareja sin hijos, sueldos del 100 % y 67 %', 7)
    ) as t(hogar, salario_principal, salario_conyuge, hogar_nombre, orden)
),

comp as (
    select r.iso3, r.anio, h.hogar_nombre, h.orden, r.valor_pct as cuna_fiscal_pct
    from r
    join hogares h using (hogar, salario_principal, salario_conyuge)
    where r.tabla = 'COMP' and r.medida = 'AV_TW'
),

decomp as (
    select
        iso3,
        anio,
        max(valor_pct) filter (where medida = 'AV_CIT') as irpf_estatal_pct,
        max(valor_pct) filter (where medida = 'AV_LIT') as irpf_regional_local_pct,
        max(valor_pct) filter (where medida = 'EESSC') as cotizacion_trabajador_pct,
        max(valor_pct) filter (where medida = 'ERSSC_PT') as cotizacion_empresa_pct,
        max(valor_pct) filter (where medida = 'CB') as prestaciones_pct
    from r
    where tabla = 'DECOMP'
    group by iso3, anio
),

paises as (
    select iso3, cod_pais, pais, es_ue, es_ocde from {{ ref('paises_iso') }}
    union all
    select 'OECD_REP', cod_pais, pais, es_ue, es_ocde from {{ ref('paises_iso') }} where cod_pais = 'OECD'
)

select
    p.cod_pais,
    p.pais,
    c.anio,
    c.hogar_nombre as hogar,
    c.orden,
    c.cuna_fiscal_pct,
    case when c.orden = 2 then d.irpf_estatal_pct end as irpf_estatal_pct,
    case when c.orden = 2 then d.irpf_regional_local_pct end as irpf_regional_local_pct,
    case when c.orden = 2 then d.cotizacion_trabajador_pct end as cotizacion_trabajador_pct,
    case when c.orden = 2 then d.cotizacion_empresa_pct end as cotizacion_empresa_pct,
    case when c.orden = 2 then d.prestaciones_pct end as prestaciones_pct,
    coalesce(p.es_ue, false) as es_ue,
    p.cod_pais = 'OECD' as es_agregado
from comp c
join paises p on p.iso3 = c.iso3
left join decomp d on d.iso3 = c.iso3 and d.anio = c.anio
