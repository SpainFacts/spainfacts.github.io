-- Origen de la energía que importa España (Eurostat Comext DS-045409): importaciones
-- por país de origen y año de todo el capítulo 27 del Sistema Armonizado
-- (combustibles, petróleo, gas y electricidad) y de sus tres grandes partidas: 2709
-- petróleo crudo, 2710 derivados del petróleo y 2711 gas (natural y licuado, GNL, y
-- gases de petróleo). Millones de euros corrientes y constantes y cuota de cada país.
-- Los países fuera de paises_iso se agrupan en 'ZZ'.
with base as (
    select
        e.anio,
        e.producto,
        coalesce(x.cod_pais, p.cod_pais, 'ZZ') as cod_pais,
        sum(e.valor_eur) / 1e6 as importaciones_meur
    from {{ source('raw_exterior', 'exterior_comext_energia') }} e
    left join {{ ref('exterior_paises_extra') }} x on x.codigo_fuente = e.partner
    left join {{ ref('paises_iso') }} p on p.cod_pais = e.partner and not p.es_agregado
    group by 1, 2, 3
)

select
    b.anio,
    b.producto,
    case b.producto
        when '27' then 'Toda la energía (capítulo 27)'
        when '2709' then 'Petróleo crudo'
        when '2710' then 'Derivados del petróleo'
        when '2711' then 'Gas'
    end as producto_nombre,
    b.cod_pais,
    coalesce(p.pais, x.pais, 'Otros territorios y no especificados') as pais,
    b.importaciones_meur,
    b.importaciones_meur * d.factor as importaciones_meur_real,
    100 * b.importaciones_meur / sum(b.importaciones_meur) over (partition by b.anio, b.producto) as cuota_pct,
    d.anio_base
from base b
left join {{ ref('paises_iso') }} p on p.cod_pais = b.cod_pais
left join (select distinct cod_pais, pais from {{ ref('exterior_paises_extra') }}) x on x.cod_pais = b.cod_pais
left join {{ ref('deflactor') }} d on d.anio = b.anio
order by b.anio, b.producto, b.importaciones_meur desc
