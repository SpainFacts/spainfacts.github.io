-- Inversión extranjera directa bruta recibida por comunidad autónoma y año (DataInvex,
-- operaciones no ETVE). La comunidad es la de la sede social de la empresa que recibe
-- la inversión, no la de donde están sus fábricas u oficinas: Madrid acumula la de
-- empresas que operan en toda España. Millones de euros corrientes y constantes
-- (deflactor IPC) y euros constantes por habitante (padrón a 1 de enero).
-- DataInvex da Ceuta y Melilla juntas: se dejan fuera, igual que «Sin asignar».
with base as (
    select r.anio, s.cod_ccaa, sum(r.valor_miles_eur) / 1000 as bruta_meur
    from {{ source('raw_exterior', 'exterior_datainvex') }} r
    join {{ ref('exterior_datainvex_ccaa') }} s on strip_accents(upper(s.nombre_datainvex)) = strip_accents(upper(trim(r.elemento)))
    where r.dimension = 'ccaa' and r.sentido = 'recibida' and r.medida = 'bruta' and r.anio is not null
    group by 1, 2
),

poblacion as (
    select anio, cod, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'ccaa' and sexo = 'Total'
)

select
    b.anio,
    b.cod_ccaa,
    t.nombre as ccaa,
    b.bruta_meur,
    b.bruta_meur * d.factor as bruta_meur_real,
    b.bruta_meur * 1e6 * d.factor / p.poblacion as bruta_eur_hab_real,
    100 * b.bruta_meur / sum(b.bruta_meur) over (partition by b.anio) as cuota_pct,
    d.anio_base
from base b
join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = b.cod_ccaa
left join {{ ref('deflactor') }} d on d.anio = b.anio
left join poblacion p on p.anio = b.anio and p.cod = b.cod_ccaa
order by b.anio, b.cod_ccaa
