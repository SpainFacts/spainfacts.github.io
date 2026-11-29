-- Códigos de país de Eurostat -> ISO2 y nombre en castellano (seed paises_iso).
-- Se quedan los países y la UE-27 (EU27_2020); fuera la zona euro y otros agregados.
select
    eurostat as geo,
    cod_pais,
    pais,
    coalesce(es_ue, false) as es_ue
from {{ ref('paises_iso') }}
where eurostat is not null
  and (not coalesce(es_agregado, false) or cod_pais = 'EU27_2020')
