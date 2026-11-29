-- Reciclado de residuos de envases por país, material y año (Eurostat cei_wm020, método de
-- cálculo de los objetivos de 2025) y envases generados en kg por habitante (env_waspac),
-- con los objetivos de la Directiva (UE) 2018/852 para 2025 y 2030 (seed
-- residuos_objetivos_envases).
with tasa as (
    select anio, geo, material, tasa_pct
    from {{ source('raw_residuos', 'residuos_eurostat_envases_tasa') }}
    where tasa_pct is not null
),

gen as (
    select anio, geo, material, kg_hab
    from {{ source('raw_residuos', 'residuos_eurostat_envases_generados') }}
    where kg_hab is not null
),

claves as (
    select anio, geo, material from tasa
    union
    select anio, geo, material from gen
)

select
    p.cod_pais,
    p.pais,
    k.anio,
    o.cod_material,
    o.material,
    o.orden,
    t.tasa_pct as reciclado_pct,
    g.kg_hab as generados_kg_hab,
    round(g.kg_hab * t.tasa_pct / 100.0, 1) as reciclados_kg_hab,
    o.objetivo_2025_pct,
    o.objetivo_2030_pct
from claves k
join {{ ref('paises_iso') }} p on p.eurostat = k.geo
join {{ ref('residuos_objetivos_envases') }} o on o.cod_material = k.material
left join tasa t on t.anio = k.anio and t.geo = k.geo and t.material = k.material
left join gen g on g.anio = k.anio and g.geo = k.geo and g.material = k.material
