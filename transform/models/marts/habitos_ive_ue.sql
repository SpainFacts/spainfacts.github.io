-- Interrupciones voluntarias del embarazo por país y tasa por 1.000 mujeres de 15 a 44 años
-- (la definición del Ministerio de Sanidad), 1990-. Elaboración propia a partir de Eurostat:
-- abortos legales (demo_fabort, todas las edades) / mujeres de 15 a 44 años a 1 de enero
-- (demo_pjangroup). Cada país registra los abortos a su manera (algunos no incluyen los de
-- clínicas privadas o los farmacológicos fuera del hospital): la comparación es orientativa.
with ab as (
    select geo, anio, valor as ive
    from {{ source('raw_habitos', 'habitos_eurostat') }}
    where dataset = 'demo_fabort'
),

mu as (
    select geo, anio, sum(valor) as mujeres_15_44, count(*) as grupos
    from {{ source('raw_habitos', 'habitos_eurostat') }}
    where dataset = 'demo_pjangroup'
    group by geo, anio
)

select
    p.cod_pais,
    p.pais,
    cast(ab.anio as integer) as anio,
    cast(ab.ive as integer) as ive,
    cast(mu.mujeres_15_44 as bigint) as mujeres_15_44,
    round(1000.0 * ab.ive / mu.mujeres_15_44, 2) as ive_por_1000_mujeres_15_44
from ab
join {{ ref('paises_iso') }} p on p.eurostat = ab.geo
left join mu on mu.geo = ab.geo and mu.anio = ab.anio and mu.grupos = 6
