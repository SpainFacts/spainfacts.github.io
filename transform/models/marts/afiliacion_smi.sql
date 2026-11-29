-- Salario mínimo interprofesional (SMI) por año desde 1980, en euros de cada año y en euros
-- constantes del último año completo (Ministerio de Trabajo, BEL, cuadro SMI-1).
--   smi_mes: SMI mensual vigente al final del año (o hoy, en el año en curso), 14 pagas.
--   smi_mes_medio: SMI mensual medio del año, ponderado por los días que estuvo en vigor cada
--     cuantía (cambios a mitad de año: julio de 2004, septiembre de 2021, febrero de 2023). En
--     1980 solo cuenta desde el 1 de junio, cuando empieza la serie.
--   smi_anual: 14 x smi_mes_medio, desde 1990 (antes el BEL no publica la cuantía anual).
--   smi_mes_real / smi_anual_real: x factor del deflactor (anio_base). Desde 1996, main.deflactor
--     (IPC del INE / IPCA enlazado); de 1980 a 1995, ese mismo deflactor enlazado hacia atrás con
--     el IPC de España del Banco Mundial (FP.CPI.TOTL). Elaboración propia: ver
--     docs/elaboracion-propia/afiliacion.md.
--   incremento_pct: subida del SMI mensual vigente frente al del año anterior.
--   norma / fecha_efectos: última norma del año y su fecha de efectos. OJO: el BEL trae truncado
--     el año del real decreto en muchas filas («R.D. 1326/198»).
with cambios as (
    select fecha_efectos, norma, smi_mes,
        lead(fecha_efectos) over (order by fecha_efectos) as hasta
    from {{ source('raw_afiliacion', 'afiliacion_smi') }}
),

dias as (
    select cast(d as date) as dia
    from generate_series(
        (select min(fecha_efectos) from cambios)::timestamp,
        (current_date)::timestamp,
        interval 1 day
    ) as t(d)
),

diario as (
    select d.dia, c.smi_mes, c.norma, c.fecha_efectos
    from dias d
    join cambios c on d.dia >= c.fecha_efectos and (c.hasta is null or d.dia < c.hasta)
),

anual as (
    select
        year(dia) as anio,
        avg(smi_mes) as smi_mes_medio,
        arg_max(smi_mes, dia) as smi_mes,
        arg_max(norma, dia) as norma,
        arg_max(fecha_efectos, dia) as fecha_efectos
    from diario
    group by 1
),

bm as (
    select cast(anio as integer) as anio, ipc_2010
    from {{ source('raw_afiliacion', 'afiliacion_ipc_historico') }}
),

defl_ine as (
    select anio, anio_base, factor from {{ ref('deflactor') }}
),

enlace as (
    select d.factor * b.ipc_2010 as k, d.anio_base
    from defl_ine d
    join bm b on b.anio = d.anio
    where d.anio = (select min(anio) from defl_ine)
),

deflactor as (
    select anio, anio_base, factor, 'INE' as origen_deflactor from defl_ine
    union all
    select b.anio, e.anio_base, e.k / b.ipc_2010, 'Banco Mundial enlazado'
    from bm b
    cross join enlace e
    where b.anio < (select min(anio) from defl_ine)
)

select
    a.anio,
    a.smi_mes,
    a.smi_mes_medio,
    case when a.anio >= 1990 then 14 * a.smi_mes_medio end as smi_anual,
    a.smi_mes * d.factor as smi_mes_real,
    a.smi_mes_medio * d.factor as smi_mes_medio_real,
    case when a.anio >= 1990 then 14 * a.smi_mes_medio * d.factor end as smi_anual_real,
    d.anio_base,
    d.origen_deflactor,
    100.0 * (a.smi_mes / lag(a.smi_mes) over (order by a.anio) - 1) as incremento_pct,
    100.0 * (a.smi_mes_medio * d.factor / lag(a.smi_mes_medio * d.factor) over (order by a.anio) - 1)
        as incremento_real_pct,
    a.norma,
    a.fecha_efectos
from anual a
left join deflactor d on d.anio = a.anio
order by a.anio
