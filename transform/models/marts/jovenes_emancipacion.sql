-- Emancipación de los jóvenes por país y año (Eurostat):
--   edad_emancipacion_anios: edad media estimada a la que los jóvenes dejan el hogar
--     familiar (yth_demo_030, ambos sexos), 2000-;
--   viven_padres_18_34_pct / viven_padres_25_29_pct: % de personas de esa edad que viven
--     con sus padres (ilc_lvps08, EU-SILC), 2003-.
with edad as (
    select cod_pais, pais, anio, valor as edad_emancipacion_anios
    from {{ ref('stg_jovenes_eurostat') }}
    where dataset = 'yth_demo_030' and sex = 'T'
),

padres as (
    select
        cod_pais,
        pais,
        anio,
        max(case when age = 'Y18-34' then valor end) as viven_padres_18_34_pct,
        max(case when age = 'Y25-29' then valor end) as viven_padres_25_29_pct
    from {{ ref('stg_jovenes_eurostat') }}
    where dataset = 'ilc_lvps08' and sex = 'T' and unit = 'PC'
    group by cod_pais, pais, anio
)

select
    coalesce(e.cod_pais, p.cod_pais) as cod_pais,
    coalesce(e.pais, p.pais) as pais,
    coalesce(e.anio, p.anio) as anio,
    e.edad_emancipacion_anios,
    p.viven_padres_18_34_pct,
    p.viven_padres_25_29_pct
from edad as e
full outer join padres as p on p.cod_pais = e.cod_pais and p.anio = e.anio
order by 1, 3
