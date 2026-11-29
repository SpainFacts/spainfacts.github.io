-- Elaboración propia: productos de los que España depende de un solo país de fuera de
-- la UE (Eurostat Comext DS-045409, subpartidas HS6). Método en
-- docs/elaboracion-propia/exterior.md.
-- Un producto (HS6) es «dependiente» en un año si el primer proveedor extracomunitario
-- aporta más del 50 % de todo lo que España importa de ese producto (del mundo entero,
-- UE incluida). Se descartan los productos con menos de 1 millón de euros importados
-- en el año. «Proveedor extracomunitario» = país de paises_iso que no es de la UE-27
-- o Taiwán (seed exterior_paises_extra); se excluyen los códigos de país no
-- especificado, aguas internacionales, avituallamiento y Ceuta y Melilla. repetido_anio_anterior: el mismo país ya superaba el 50 % el año
-- anterior (dependencia persistente, no un pedido puntual).
-- Descripción del producto en inglés (Eurostat no la publica en castellano); el
-- capítulo, en castellano.
with base as (
    select anio, producto, any_value(producto_en) as producto_en, partner, sum(valor_eur) as valor_eur
    from {{ source('raw_exterior', 'exterior_comext_hs6_origen') }}
    group by anio, producto, partner
),

totales as (
    select anio, producto, any_value(producto_en) as producto_en, sum(valor_eur) as total_eur,
           sum(valor_eur) filter (where p.es_ue) as ue_eur
    from base b
    left join {{ ref('paises_iso') }} p on p.cod_pais = b.partner and not p.es_agregado
    group by anio, producto
),

extra as (
    select b.anio, b.producto, coalesce(x.cod_pais, b.partner) as partner, b.valor_eur,
           row_number() over (partition by b.anio, b.producto order by b.valor_eur desc) as orden
    from base b
    left join {{ ref('paises_iso') }} p on p.cod_pais = b.partner and not p.es_agregado
    left join {{ ref('exterior_paises_extra') }} x on x.codigo_fuente = b.partner
    where (p.cod_pais is not null and not p.es_ue) or (x.cod_pais is not null and x.cod_pais <> 'XC')
),

dep as (
    select t.anio, t.producto, t.producto_en, t.total_eur, t.ue_eur, e.partner, e.valor_eur,
           100 * e.valor_eur / t.total_eur as cuota_pct
    from totales t
    join extra e on e.anio = t.anio and e.producto = t.producto and e.orden = 1
    where t.total_eur >= 1e6 and e.valor_eur > 0.5 * t.total_eur
),

ultimo as (select max(anio) as anio from base)

select
    d.anio,
    d.producto,
    d.producto_en,
    substr(d.producto, 1, 2) as capitulo,
    c.capitulo_nombre,
    c.seccion,
    d.partner as cod_pais,
    coalesce(p.pais, x.pais) as pais,
    d.total_eur / 1e6 as importaciones_meur,
    d.valor_eur / 1e6 as importaciones_pais_meur,
    d.cuota_pct,
    100 * coalesce(d.ue_eur, 0) / d.total_eur as cuota_ue_pct,
    (a.producto is not null) as repetido_anio_anterior
from dep d
join ultimo u on u.anio = d.anio
left join dep a on a.producto = d.producto and a.partner = d.partner and a.anio = d.anio - 1
left join {{ ref('exterior_capitulos_sa') }} c on c.capitulo = substr(d.producto, 1, 2)
left join {{ ref('paises_iso') }} p on p.cod_pais = d.partner
left join (select distinct cod_pais, pais from {{ ref('exterior_paises_extra') }}) x on x.cod_pais = d.partner
order by d.total_eur desc
