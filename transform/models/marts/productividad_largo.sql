-- Serie larga del PIB por habitante (Maddison Project Database 2023, Universidad de Groningen,
-- CC BY 4.0), en dólares internacionales de 2011 (paridad de poder adquisitivo, precios constantes),
-- desde 1850, para España y países de referencia.
--   espana_pct: PIB por habitante de España en % del de cada país el mismo año (en la fila de
--     España, 100). Sirve para ver la convergencia de largo plazo antes de 1995.
with m as (
    select iso3, cast(anio as integer) as anio, pib_hab_usd2011, poblacion_miles
    from {{ source('raw_productividad', 'productividad_maddison') }}
),

es as (
    select anio, pib_hab_usd2011 as es_pib from m where iso3 = 'ESP'
)

select
    p.cod_pais,
    p.pais,
    m.anio,
    m.pib_hab_usd2011,
    m.poblacion_miles,
    100 * e.es_pib / nullif(m.pib_hab_usd2011, 0) as espana_pct
from m
join {{ ref('paises_iso') }} p on p.iso3 = m.iso3
left join es e using (anio)
order by p.cod_pais, m.anio
