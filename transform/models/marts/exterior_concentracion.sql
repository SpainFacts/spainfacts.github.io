-- Elaboración propia: concentración de las exportaciones de bienes por país de destino
-- y por producto, índice de Herfindahl-Hirschman (IHH), para España y siete países de
-- la UE (Eurostat Comext DS-045409). Método en docs/elaboracion-propia/exterior.md.
--   ihh = 10.000 x suma de (cuota de cada destino o producto)^2, cuotas en tanto por uno
--         (0 = muy diversificado; 10.000 = un solo destino o producto);
--   numero_equivalente = 10.000 / ihh: cuántos destinos (o productos) de igual peso
--         darían la misma concentración;
--   cuota_principal_pct y principal: el destino o producto con más peso.
-- Destinos: todos los países (códigos ISO2 de Comext). Productos: partidas HS4.
with socios as (
    select declarante, anio, partner as elemento, valor_eur
    from {{ source('raw_exterior', 'exterior_comext_conc_socios') }}
),

productos as (
    select declarante, anio, producto as elemento, valor_eur
    from {{ source('raw_exterior', 'exterior_comext_conc_productos') }}
),

unido as (
    select 'socios' as dimension, * from socios
    union all
    select 'productos' as dimension, * from productos
),

cuotas as (
    select
        dimension, declarante, anio, elemento,
        valor_eur / sum(valor_eur) over (partition by dimension, declarante, anio) as cuota
    from unido
    where valor_eur > 0
),

agregado as (
    select
        dimension, declarante, anio,
        10000 * sum(cuota * cuota) as ihh,
        100 * max(cuota) as cuota_principal_pct,
        arg_max(elemento, cuota) as principal
    from cuotas
    group by 1, 2, 3
)

select
    a.anio,
    a.declarante as cod_pais,
    p.pais,
    a.dimension,
    case a.dimension when 'socios' then 'Países de destino' else 'Productos (partidas HS4)' end as dimension_nombre,
    a.ihh,
    10000 / a.ihh as numero_equivalente,
    a.cuota_principal_pct,
    a.principal as principal_cod,
    case when a.dimension = 'socios' then coalesce(ps.pais, a.principal) else a.principal end as principal
from agregado a
join {{ ref('paises_iso') }} p on p.cod_pais = a.declarante
left join {{ ref('paises_iso') }} ps on ps.cod_pais = a.principal
order by a.dimension, a.declarante, a.anio
