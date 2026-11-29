-- Indicadores de familia por país de la UE y año (Eurostat), desde 1960 según el indicador:
--   tasa_nupcialidad_por_1000_hab   demo_nind GNUPRT
--   edad_primer_matrimonio_*        demo_nind FAGEMAR1 / MAGEMAR1
--   tasa_divorcios_por_1000_hab     demo_ndivind GDIVRT
--   divorcios_por_100_matrimonios   demo_ndivind DIVMARPCT
--   edad_primer_hijo                demo_find AGEMOTH1 (edad media de la madre)
--   nacidos_fuera_matrimonio_pct    demo_find NMARPCT
--   edad_emancipacion               yth_demo_030, ambos sexos (2000-)
with e as (
    select * from {{ ref('stg_familias_eurostat') }}
    where dataset in ('demo_nind', 'demo_ndivind', 'demo_find')
       or (dataset = 'yth_demo_030' and sex = 'T')
)

select
    cod_pais,
    pais,
    anio,
    max(valor) filter (where indic_de = 'GNUPRT') as tasa_nupcialidad_por_1000_hab,
    max(valor) filter (where indic_de = 'FAGEMAR1') as edad_primer_matrimonio_mujeres,
    max(valor) filter (where indic_de = 'MAGEMAR1') as edad_primer_matrimonio_hombres,
    max(valor) filter (where indic_de = 'GDIVRT') as tasa_divorcios_por_1000_hab,
    max(valor) filter (where indic_de = 'DIVMARPCT') as divorcios_por_100_matrimonios,
    max(valor) filter (where indic_de = 'AGEMOTH1') as edad_primer_hijo,
    max(valor) filter (where indic_de = 'NMARPCT') as nacidos_fuera_matrimonio_pct,
    max(valor) filter (where dataset = 'yth_demo_030') as edad_emancipacion
from e
group by cod_pais, pais, anio
order by cod_pais, anio
