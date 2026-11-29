-- Pobreza energética en Europa por país y año desde 2003 (Eurostat, encuesta EU-SILC):
--   no_calienta_pct: % de la población que no puede mantener la vivienda a una
--     temperatura adecuada (ilc_mdes01);
--   retrasos_facturas_pct: % con retrasos en el pago de facturas de suministros de la
--     vivienda (luz, agua, gas...) en los últimos 12 meses (ilc_mdes07).
--   poblacion: 'Total' o 'Bajo el umbral de pobreza' (renta por debajo del 60 % de la
--     mediana).
with p as (
    select
        geo,
        anio,
        case umbral when 'TOTAL' then 'Total' else 'Bajo el umbral de pobreza' end as poblacion,
        max(pct) filter (where dataset = 'ilc_mdes01') as no_calienta_pct,
        max(pct) filter (where dataset = 'ilc_mdes07') as retrasos_facturas_pct
    from {{ source('raw_luz', 'luz_eurostat_pobreza') }}
    where umbral in ('TOTAL', 'B_60')
    group by all
)

select
    p.anio,
    i.cod_pais,
    i.pais,
    p.poblacion,
    p.no_calienta_pct,
    p.retrasos_facturas_pct
from p
join {{ ref('paises_iso') }} i on i.eurostat = p.geo
