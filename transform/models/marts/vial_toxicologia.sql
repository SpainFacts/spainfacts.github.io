-- Alcohol, drogas y psicofármacos en los conductores fallecidos analizados por el Instituto
-- Nacional de Toxicología (memorias anuales 2016-2025, seed vial_toxicologia_memorias).
select
    anio,
    conductores_analizados,
    conductores_positivos,
    positivos_pct,
    alcohol_pct,
    drogas_pct,
    psicofarmacos_pct,
    umbral_alcohol_g_l,
    calculo,
    memoria_url
from {{ ref('vial_toxicologia_memorias') }}
order by anio
