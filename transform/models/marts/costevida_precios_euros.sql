-- Precio medio pagado por los hogares por producto (valor unitario de la Encuesta de
-- Presupuestos Familiares, INE 73844), en euros por kilo, litro, docena, cajetilla o kWh,
-- y cantidad media consumida por persona y año, 2016-2025.
--   precio_eur: valor unitario del INE por el factor de la unidad mostrada (huevos:
--     el INE da el precio por huevo y aquí se multiplica por 12; cigarrillos: por 20).
--   precio_eur_real: en euros constantes del año base del deflactor (IPC general).
with crudo as (
    select
        cast(anio as integer) as anio,
        regexp_extract(serie, '^(.*)\. (Valor unitario|Cantidad consumida media por persona)\. Dato base\.$', 1) as producto_epf,
        case when serie like '%Valor unitario%' then 'precio' else 'cantidad' end as medida,
        valor
    from {{ source('raw_costevida', 'costevida_epf_precios') }}
),

ancho as (
    select
        anio,
        producto_epf,
        max(valor) filter (where medida = 'precio') as valor_unitario,
        max(valor) filter (where medida = 'cantidad') as cantidad_persona
    from crudo
    group by anio, producto_epf
)

select
    a.anio,
    a.producto_epf,
    s.producto,
    s.unidad,
    s.en_cesta,
    s.destacado,
    s.orden,
    a.valor_unitario * s.factor as precio_eur,
    a.valor_unitario * s.factor * d.factor as precio_eur_real,
    d.anio_base,
    a.cantidad_persona / s.factor as cantidad_persona
from ancho a
join {{ ref('costevida_epf_productos') }} s on s.producto_epf = a.producto_epf
left join {{ ref('deflactor') }} d on d.anio = a.anio
where a.valor_unitario is not null and a.valor_unitario > 0
