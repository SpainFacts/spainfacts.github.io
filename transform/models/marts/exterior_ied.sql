-- Inversión extranjera directa en España (recibida) y de España en el exterior
-- (emitida) por año (DataInvex, Registro de Inversiones Exteriores), operaciones no
-- ETVE. Flujos brutos (nuevas inversiones) y netos (inversión menos desinversiones),
-- en millones de euros corrientes y constantes (deflactor IPC) y en euros constantes
-- por habitante. El último semestre publicado (periodo no anual) no se incluye.
with base as (
    select
        anio, sentido,
        sum(valor_miles_eur) filter (where medida = 'bruta') / 1000 as bruta_meur,
        sum(valor_miles_eur) filter (where medida = 'neta') / 1000 as neta_meur
    from {{ source('raw_exterior', 'exterior_datainvex') }}
    where dimension = 'total' and anio is not null
    group by 1, 2
),

poblacion as (
    select anio, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and cod = '00' and sexo = 'Total'
)

select
    b.anio,
    b.sentido,
    case b.sentido when 'recibida' then 'Inversión extranjera en España' else 'Inversión española en el exterior' end as sentido_nombre,
    b.bruta_meur,
    b.neta_meur,
    b.bruta_meur * d.factor as bruta_meur_real,
    b.neta_meur * d.factor as neta_meur_real,
    b.bruta_meur * 1e6 * d.factor / p.poblacion as bruta_eur_hab_real,
    b.neta_meur * 1e6 * d.factor / p.poblacion as neta_eur_hab_real,
    d.anio_base
from base b
left join {{ ref('deflactor') }} d on d.anio = b.anio
left join poblacion p on p.anio = b.anio
order by b.sentido, b.anio
