-- Calidad del aire por estación y año (EEA: AirBase hasta 2014, AQ e-Reporting desde 2015).
-- Una fila por estación, contaminante (NO2, PM10, PM2.5, O3) y año con las métricas en
-- columnas, y si la estación supera cada umbral (límite vigente, límite de la UE para
-- 2030 y guía de la OMS de 2021; seed aire_umbrales):
--   NO2, PM10 y PM2.5: media anual frente al umbral de media anual;
--   O3: días con máximo octohorario > 120 µg/m³ (media de 3 años) frente a 25 (vigente)
--       y 18 (2030); la guía de la OMS para el ozono no se puede evaluar con estos datos.
-- Una estación «supera» si su valor es mayor que el umbral (no igual).
with m as (
    select
        cod_estacion, anio, contaminante,
        max(valor) filter (where metrica = 'media') as media_ugm3,
        max(valor) filter (where metrica = 'dias_superacion') as dias_superacion,
        max(valor) filter (where metrica = 'dias_superacion_3a') as dias_superacion_3a,
        max(valor) filter (where metrica = 'horas_superacion') as horas_superacion,
        max(cobertura_pct) filter (where metrica in ('media', 'dias_superacion')) as cobertura_pct,
        bool_or(provisional) as provisional,
        min(fuente) as fuente
    from {{ ref('stg_aire_mediciones') }}
    group by cod_estacion, anio, contaminante
),

u as (
    select
        contaminante,
        max(valor) filter (where umbral = 'Límite vigente') as lim_vigente,
        max(valor) filter (where umbral = 'Límite UE 2030') as lim_2030,
        max(valor) filter (where umbral = 'Guía OMS 2021') as lim_oms
    from {{ ref('aire_umbrales') }}
    where metrica in ('media', 'dias_superacion_3a')
    group by contaminante
)

select
    m.anio,
    m.cod_estacion,
    e.estacion,
    e.tipo_estacion,
    e.zona,
    e.tipo_estacion || ' ' || lower(e.zona) as tipo_zona,
    e.cod_mun,
    e.municipio,
    e.cod_prov,
    e.provincia,
    e.cod_ccaa,
    e.ccaa,
    e.lat,
    e.lon,
    m.contaminante,
    round(m.media_ugm3, 1) as media_ugm3,
    m.dias_superacion,
    round(m.dias_superacion_3a, 1) as dias_superacion_3a,
    m.horas_superacion,
    round(m.cobertura_pct, 1) as cobertura_pct,
    m.provisional,
    m.fuente,
    case when m.contaminante = 'O3' then m.dias_superacion_3a > u.lim_vigente else m.media_ugm3 > u.lim_vigente end as supera_limite_vigente,
    case when m.contaminante = 'O3' then m.dias_superacion_3a > u.lim_2030 else m.media_ugm3 > u.lim_2030 end as supera_limite_2030,
    case when m.contaminante = 'O3' then null else m.media_ugm3 > u.lim_oms end as supera_guia_oms
from m
join {{ ref('stg_aire_estaciones') }} e using (cod_estacion)
left join u using (contaminante)
where coalesce(m.media_ugm3, m.dias_superacion, m.dias_superacion_3a, m.horas_superacion) is not null
