-- Menores de 3 años en educación infantil formal (guarderías y escuelas infantiles), % de
-- los niños de esa edad, por horas semanales, España, UE-27 y países de referencia, desde 2005.
-- Fuente: Eurostat, encuesta de condiciones de vida (EU-SILC), ilc_caindformal.
-- en_infantil_pct = 100 - % con cero horas.
with e as (
    select geo, cast(anio as integer) as anio, duracion, valor
    from {{ source('raw_escuela', 'escuela_eurostat') }}
    where dataset = 'ilc_caindformal'
)

select
    e.anio,
    p.cod_pais,
    p.pais,
    round(100 - max(e.valor) filter (where e.duracion = 'H0'), 1) as en_infantil_pct,
    max(e.valor) filter (where e.duracion = 'H1-29') as de_1_a_29_horas_pct,
    max(e.valor) filter (where e.duracion = 'H_GE30') as de_30_horas_o_mas_pct
from e
join {{ ref('paises_iso') }} p on p.eurostat = e.geo
group by e.anio, p.cod_pais, p.pais
having max(e.valor) filter (where e.duracion = 'H0') is not null
