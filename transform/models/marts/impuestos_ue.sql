-- Presión fiscal y su composición en Europa (Eurostat gov_10a_taxag, sector S13_S212: todas
-- las administraciones más las instituciones de la UE), en % del PIB, desde 1995. Países de la
-- UE, Noruega, Islandia, Suiza y la media UE-27. La figura «Total» es la presión fiscal con
-- cotizaciones sociales (D2+D5+D91+D61 menos lo no cobrable, D995).
with r as (
    select geo, cast(anio as integer) as anio, na_item, valor_pct_pib
    from {{ source('raw_impuestos', 'impuestos_eurostat_taxag') }}
),

figuras as (
    select * from (values
        ('D2_D5_D91_D61_M_D995', 'Total (impuestos y cotizaciones)', 0),
        ('D51A_C1', 'Impuestos sobre la renta de las personas', 1),
        ('D61', 'Cotizaciones sociales', 2),
        ('D211', 'IVA', 3),
        ('D214', 'Otros impuestos sobre productos', 4),
        ('D51B_C2', 'Impuesto sobre sociedades', 5),
        ('D29', 'Otros impuestos sobre la producción', 6),
        ('D59', 'Otros impuestos corrientes', 7),
        ('D91', 'Impuestos sobre el capital', 8)
    ) as t(na_item, figura, orden)
)

select
    p.cod_pais,
    p.pais,
    r.anio,
    f.figura,
    f.orden,
    r.valor_pct_pib as pct_pib,
    coalesce(p.es_ue, false) as es_ue,
    coalesce(p.es_agregado, false) as es_agregado
from r
join figuras f on f.na_item = r.na_item
join {{ ref('paises_iso') }} p on p.eurostat = r.geo
where p.es_ue or p.cod_pais in ('EU27_2020', 'NO', 'IS', 'CH')
