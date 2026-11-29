-- Ingresos del sector de telecomunicaciones y audiovisual por tipo de servicio e inversión en
-- infraestructuras (CNMC, datos generales anuales), en millones de euros corrientes y de
-- euros constantes (deflactor IPC) y en euros reales por habitante.
with ingresos as (
    select cast(anio as integer) as anio, 'Ingresos' as concepto, tipo_ingreso as servicio, millones_eur
    from {{ source('raw_digital', 'digital_cnmc_anual') }}
    where concepto = 'Ingresos' and operador = 'N/A' and tipo_ingreso <> 'N/A'
),

inversion as (
    select cast(anio as integer) as anio, 'Inversión' as concepto, 'Inversión en infraestructuras' as servicio,
        sum(millones_eur) as millones_eur
    from {{ source('raw_digital', 'digital_cnmc_anual') }}
    where concepto like 'Inversiones%'
    group by anio
),

todo as (
    select * from ingresos
    union all
    select anio, 'Ingresos', 'Total', sum(millones_eur) from ingresos group by anio
    union all
    select * from inversion
),

pob as (
    select anio, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
)

select
    t.anio,
    t.concepto,
    t.servicio,
    round(t.millones_eur, 2) as importe_meur,
    round(t.millones_eur * d.factor, 2) as importe_meur_real,
    round(1e6 * t.millones_eur * d.factor / p.poblacion, 2) as importe_eur_hab_real,
    d.anio_base
from todo t
left join {{ ref('deflactor') }} d on d.anio = t.anio
left join pob p on p.anio = t.anio
