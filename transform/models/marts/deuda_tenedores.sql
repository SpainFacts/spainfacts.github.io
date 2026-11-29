-- ¿Quién tiene la deuda de las administraciones públicas? Deuda PDE a fin de
-- trimestre por tenedor (Banco de España, Boletín Estadístico, cuadro 11.13),
-- desde 1995. En la fuente las «instituciones financieras» incluyen al Banco de
-- España: aquí se separan para que los cuatro tenedores sumen el total.
-- fecha: primer día del trimestre (el dato es el saldo a su final).
with s as (
    select
        cast(date_trunc('quarter', fecha) as date) as fecha,
        max(case when serie = 'DTNPDE2010_P00000_PS_APU' then valor end) / 1000 as total,
        max(case when serie = 'DTNPDE2010_P00020_PS_APU' then valor end) / 1000 as inst_financieras,
        max(case when serie = 'DTNPDE2010_P00040_PS_APU' then valor end) / 1000 as banco_espana,
        max(case when serie = 'DTNPDE2010_P00050_PS_APU' then valor end) / 1000 as otros_residentes,
        max(case when serie = 'DTNPDE2010_P00060_PS_APU' then valor end) / 1000 as no_residentes
    from {{ source('raw_deuda', 'deuda_bde_series') }}
    where cuadro = 'be1113'
    group by 1
),

largo as (
    select fecha, total, 'Banco de España' as tenedor, 1 as orden, banco_espana as deuda_meur from s
    union all
    select fecha, total, 'Otras instituciones financieras residentes', 2, inst_financieras - banco_espana from s
    union all
    select fecha, total, 'Otros residentes', 3, otros_residentes from s
    union all
    select fecha, total, 'No residentes', 4, no_residentes from s
    union all
    select fecha, total, 'Total', 0, total from s
)

select
    fecha,
    cast(year(fecha) as integer) as anio,
    cast(quarter(fecha) as integer) as trimestre,
    tenedor,
    orden,
    deuda_meur,
    100 * deuda_meur / total as cuota_pct
from largo
where total is not null and deuda_meur is not null and fecha >= date '1995-01-01'
order by fecha, orden
