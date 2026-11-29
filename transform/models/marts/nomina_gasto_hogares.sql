-- Gasto de consumo de los hogares según su nivel de ingresos mensuales netos regulares (INE,
-- Encuesta de Presupuestos Familiares, base 2016, tabla 73795), desde 2016: gasto medio anual
-- por hogar, por persona y por unidad de consumo (escala OCDE modificada: 1 el primer adulto,
-- 0,5 los demás de 14 años o más, 0,3 los menores), en euros corrientes y constantes. El gasto
-- incluye el alquiler imputado de las viviendas en propiedad. La calculadora de la nómina lo
-- usa para estimar el IVA y los impuestos especiales que paga un hogar.
with r as (
    select
        cast(anyo as integer) as anio,
        split_part(serie, '. ', 1) as tramo,
        trim(split_part(serie, '. ', 3), '. ') as medida,
        valor
    from {{ source('raw_nomina', 'nomina_ine_epf') }}
    where valor is not null
),

tramos as (
    select * from (values
        ('Total', 0, null, null),
        ('Hasta 499 euros', 1, 0, 500),
        ('De 500 a 999 euros', 2, 500, 1000),
        ('De 1.000 a 1.499 euros', 3, 1000, 1500),
        ('De 1.500 a 1.999 euros', 4, 1500, 2000),
        ('De 2.000 a 2.499 euros', 5, 2000, 2500),
        ('De 2.500 a 2.999 euros', 6, 2500, 3000),
        ('De 3.000 a 4.999 euros', 7, 3000, 5000),
        ('5.000 euros o más', 8, 5000, null)
    ) as t(tramo, orden, desde, hasta)
),

ancho as (
    select
        anio, tramo,
        max(valor) filter (where medida = 'Gasto medio por hogar') as gasto_hogar,
        max(valor) filter (where medida = 'Gasto medio por persona') as gasto_persona,
        max(valor) filter (where medida = 'Gasto medio por unidad de consumo') as gasto_uc,
        max(valor) filter (where medida = 'Distribución porcentual') as pct_gasto
    from r
    group by 1, 2
)

select
    a.anio,
    a.tramo as tramo_ingresos,
    t.orden,
    cast(t.desde as double) as ingreso_mensual_desde_eur,
    cast(t.hasta as double) as ingreso_mensual_hasta_eur,
    a.gasto_hogar as gasto_hogar_eur,
    a.gasto_persona as gasto_persona_eur,
    a.gasto_uc as gasto_uc_eur,
    a.pct_gasto as gasto_total_pct,
    round(a.gasto_hogar * d.factor, 2) as gasto_hogar_eur_real,
    round(a.gasto_uc * d.factor, 2) as gasto_uc_eur_real,
    d.anio_base
from ancho a
join tramos t using (tramo)
left join {{ ref('deflactor') }} d on d.anio = a.anio
