-- Nivel de precios de cada país frente a la media de la UE-27 (= 100) por grupo de
-- consumo, anual desde 1995 (Eurostat prc_ppp_ind, índices de nivel de precios, PLI).
-- Un 90 en alimentos quiere decir que la misma cesta de alimentos cuesta un 10 % menos
-- que la media de la UE al tipo de cambio de mercado. Compara niveles entre países en
-- un año; la evolución en el tiempo de un país se mide mejor con el IPCA.
with cat as (
    select * from (values
        ('A01', 'Consumo de los hogares (total)', 1),
        ('A0101', 'Alimentos y bebidas no alcohólicas', 2),
        ('A010101', 'Alimentos', 3),
        ('A01010101', 'Pan y cereales', 4),
        ('A01010102', 'Carne', 5),
        ('A01010103', 'Pescado', 6),
        ('A01010104', 'Leche, queso y huevos', 7),
        ('A01010105', 'Aceites y grasas', 8),
        ('A01010106', 'Frutas, verduras y patatas', 9),
        ('A010102', 'Bebidas no alcohólicas', 10),
        ('A0102', 'Bebidas alcohólicas y tabaco', 11),
        ('A010201', 'Bebidas alcohólicas', 12),
        ('A010202', 'Tabaco', 13),
        ('A0103', 'Ropa y calzado', 14),
        ('A0104', 'Vivienda, agua, electricidad y gas', 15),
        ('A010405', 'Electricidad, gas y otros combustibles', 16),
        ('A0105', 'Muebles y equipamiento del hogar', 17),
        ('A0106', 'Sanidad', 18),
        ('A0107', 'Transporte', 19),
        ('A010701', 'Compra de vehículos', 20),
        ('A010703', 'Servicios de transporte', 21),
        ('A0108', 'Comunicaciones', 22),
        ('A0109', 'Ocio y cultura', 23),
        ('A0110', 'Enseñanza', 24),
        ('A0111', 'Restaurantes y hoteles', 25),
        ('A0112', 'Otros bienes y servicios', 26),
        ('P01', 'Bienes', 27),
        ('P02', 'Servicios', 28)
    ) as t(ppp_cat, categoria, orden)
)

select
    p.cod_pais,
    p.pais,
    p.es_ue,
    p.es_agregado,
    cast(r.anio as integer) as anio,
    r.ppp_cat as cod_categoria,
    c.categoria,
    c.orden,
    r.pli as nivel_precios
from {{ source('raw_costevida', 'costevida_eurostat_pli') }} r
join cat c on c.ppp_cat = r.ppp_cat
join {{ ref('paises_iso') }} p on p.eurostat = r.geo
