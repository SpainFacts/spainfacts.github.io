-- Eurostat del tema Jóvenes con el país en ISO2 y en castellano (seed paises_iso).
-- Eurostat usa EL para Grecia: se traduce con la columna paises_iso.eurostat.
select
    e.dataset,
    p.cod_pais,
    p.pais,
    cast(e.anio as integer) as anio,
    e.age,
    e.sex,
    e.unit,
    e.citizen,
    e.statinfo,
    e.rskpovth,
    e.cofog99,
    e.valor
from {{ source('raw_jovenes', 'jovenes_eurostat') }} as e
join {{ ref('paises_iso') }} as p
  on p.eurostat = e.geo
where e.valor is not null
