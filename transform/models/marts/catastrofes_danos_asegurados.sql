-- Daños asegurados por riesgos extraordinarios que indemniza el Consorcio de Compensación de
-- Seguros (inundación, tempestad ciclónica atípica, terremoto, embate de mar, volcán,
-- terrorismo...), total anual de España desde 2008. Fuente: INE, indicadores de la Agenda 2030
-- (serie ODS225, dato del Ministerio de Economía). En euros corrientes, en euros constantes del
-- último año completo (IPC del INE, ref('deflactor')) y por habitante (padrón, 1 de enero).
with base as (
    select cast(anio as integer) as anio, danos_meur
    from {{ source('raw_catastrofes', 'catastrofes_ods_danos') }}
    where danos_meur is not null
),

pob as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
)

select
    b.anio,
    b.danos_meur,
    b.danos_meur * d.factor as danos_meur_real,
    p.poblacion,
    b.danos_meur * 1e6 / p.poblacion as danos_eur_hab,
    b.danos_meur * d.factor * 1e6 / p.poblacion as danos_eur_hab_real,
    d.anio_base
from base b
left join {{ ref('deflactor') }} d on d.anio = b.anio
left join pob p on p.anio = b.anio
order by b.anio
