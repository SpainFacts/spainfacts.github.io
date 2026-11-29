-- Tipo implícito de los impuestos sobre el consumo (elaboración propia con Eurostat): IVA
-- (D211) más impuestos especiales y sobre consumos concretos (D214A) recaudados por las
-- administraciones, en % del gasto en consumo final de los hogares (nama_10_fcs, P31_S14).
-- Es una aproximación por arriba de lo que soporta cada euro de consumo: parte del IVA
-- recae en la compra de vivienda nueva y en las compras de las administraciones y de
-- empresas exentas. España, Alemania, Francia, Italia, Portugal y UE-27, desde 1995.
with r as (
    select geo, cast(periodo as integer) as anio, na_item, valor
    from {{ source('raw_nomina', 'nomina_eurostat_consumo') }}
    where valor is not null
),

ancho as (
    select
        geo, anio,
        max(valor) filter (where na_item = 'D211') as iva,
        max(valor) filter (where na_item = 'D214A') as especiales,
        max(valor) filter (where na_item = 'P31_S14') as consumo
    from r
    group by 1, 2
)

select
    p.cod_pais,
    p.pais,
    coalesce(p.es_agregado, false) as es_agregado,
    a.anio,
    a.iva as iva_meur,
    a.especiales as especiales_meur,
    a.consumo as consumo_hogares_meur,
    round(100 * a.iva / a.consumo, 2) as iva_consumo_pct,
    round(100 * (a.iva + a.especiales) / a.consumo, 2) as tipo_implicito_pct
from ancho a
join {{ ref('paises_iso') }} p on p.eurostat = a.geo
where a.iva is not null and a.especiales is not null and a.consumo is not null
