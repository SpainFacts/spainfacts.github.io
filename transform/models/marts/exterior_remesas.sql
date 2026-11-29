-- Remesas recibidas y enviadas por país y año (Eurostat bop_rem6, partida D752
-- «personal transfers»: transferencias corrientes entre hogares residentes y no
-- residentes, frente al resto del mundo). Se usa D752 y no R1 porque España no publica R1.
-- Millones de euros corrientes y constantes (IPCA de cada país) y euros constantes
-- por habitante del país que las recibe o las envía.
with base as (
    select
        anio, geo,
        max(valor_meur) filter (where flujo = 'CRE') as recibidas_meur,
        max(valor_meur) filter (where flujo = 'DEB') as enviadas_meur
    from {{ source('raw_exterior', 'exterior_eurostat_remesas') }}
    where partida = 'D752' and partner = 'WRL_REST'
    group by 1, 2
)

select
    b.anio,
    p.cod_pais,
    p.pais,
    b.recibidas_meur,
    b.enviadas_meur,
    b.recibidas_meur - b.enviadas_meur as saldo_meur,
    b.recibidas_meur * d.factor as recibidas_meur_real,
    b.enviadas_meur * d.factor as enviadas_meur_real,
    b.recibidas_meur * 1e6 * d.factor / pob.poblacion as recibidas_eur_hab_real,
    b.enviadas_meur * 1e6 * d.factor / pob.poblacion as enviadas_eur_hab_real,
    d.anio_base
from base b
join {{ ref('paises_iso') }} p on p.eurostat = b.geo
left join {{ ref('deflactor_paises') }} d on d.cod_pais = p.cod_pais and d.anio = b.anio
left join {{ ref('poblacion_paises') }} pob on pob.cod_pais = p.cod_pais and pob.anio = b.anio
order by p.cod_pais, b.anio
