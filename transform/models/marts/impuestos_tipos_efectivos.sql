-- Tipos efectivos de los principales impuestos (AEAT, Informe Anual de Recaudación
-- Tributaria, cuadro 1.3): impuesto devengado entre su base macroeconómica, en %. IRPF sobre
-- la renta bruta de los hogares; Sociedades sobre la base imponible consolidada; IVA sobre el
-- gasto final sujeto (y sus partes); impuestos especiales sobre los consumos gravados. Son
-- tipos medios de la economía, no los tipos legales. Los años marcados «(p)» en el cuadro son provisionales (es_provisional).
with r as (
    select cast(anio as integer) as anio, fila, concepto, valor, provisional
    from {{ source('raw_impuestos', 'impuestos_aeat_tipos') }}
    where seccion = 'tipos'
),

mapa as (
    select * from (values
        ('Rentas brutas de los hogares', 'IRPF', 'Renta bruta de los hogares', 1),
        ('Base imponible Sociedades consolidada', 'Impuesto sobre Sociedades', 'Base imponible consolidada de las sociedades', 2),
        ('Gasto final sujeto a IVA', 'IVA', 'Gasto final sujeto a IVA', 3),
        ('Gasto en bienes y servicios de los hogares', 'IVA: consumo de los hogares', 'Gasto de los hogares en bienes y servicios', 4),
        ('Gasto en compra de vivienda de los hogares', 'IVA: compra de vivienda', 'Compra de vivienda nueva de los hogares', 5),
        ('Gasto de las AA.PP.', 'IVA: gasto de las administraciones', 'Gasto de las administraciones sujeto a IVA', 6),
        ('Consumos sujetos a impuesto especial', 'Impuestos especiales', 'Consumos sujetos a impuestos especiales', 7),
        ('Hidrocarburos', 'Especial: hidrocarburos', 'Consumo de carburantes y combustibles', 8),
        ('Tabaco', 'Especial: tabaco', 'Consumo de tabaco', 9),
        ('Alcohol y productos intermedios', 'Especial: alcohol', 'Consumo de alcohol y productos intermedios', 10),
        ('Cerveza', 'Especial: cerveza', 'Consumo de cerveza', 11),
        ('Electricidad', 'Especial: electricidad', 'Consumo de electricidad', 12),
        ('Total renta y gasto', 'Total renta y gasto', 'Rentas y gasto gravados', 13)
    ) as t(concepto, impuesto, base, orden)
)

select
    r.anio,
    m.impuesto,
    m.base,
    m.orden,
    r.valor as tipo_efectivo_pct,
    coalesce(r.provisional, false) as es_provisional
from r
join mapa m on m.concepto = trim(r.concepto)
