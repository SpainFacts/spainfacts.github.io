-- Estadísticas anuales por estación española, una fila por estación, contaminante,
-- métrica y año, uniendo AirBase (hasta 2014) y el AQ e-Reporting de la EEA (desde 2015).
--
-- Métricas normalizadas:
--   media               media anual (µg/m³) de NO2, PM10 y PM2.5
--   dias_superacion     PM10: días con media diaria > 50 µg/m³; O3: días con máximo
--                       octohorario > 120 µg/m³
--   dias_superacion_3a  O3: lo mismo, media de los 3 últimos años (criterio legal)
--   horas_superacion    NO2: horas con media horaria > 200 µg/m³
--
-- Reglas:
--   * e-Reporting repite la misma medida por régimen de evaluación y puede tener varios
--     puntos de muestreo por estación: se queda la fila de mayor cobertura.
--   * Cobertura mínima del 75 % de datos válidos para que el año cuente (la que usa la
--     EEA para sus estadísticas anuales); en e-Reporting, DataCoverage o, si falta,
--     Timecoverage.
--   * AirBase PM: se prefiere la media de datos diarios (método gravimétrico de
--     referencia) a la de datos horarios.
--   * Fuera el año en curso (incompleto): el servicio de la EEA ya trae filas de 2026.
--   * AirBase solo para años sin e-Reporting (AirBase llega a 2014, e-Reporting de
--     España empieza en 2015). El servicio de la EEA no tiene datos de España de 2020.
with er as (
    select
        cod_estacion,
        anio,
        contaminante,
        case
            when metrica = 'Annual mean / average' then 'media'
            when metrica = 'Days in exceedance in a calendar year' then 'dias_superacion'
            when metrica = 'Days in exceedance averaged over 3 calendar years' then 'dias_superacion_3a'
            when metrica = 'Hours in exceedance in a calendar year' and contaminante = 'NO2' then 'horas_superacion'
        end as metrica,
        valor,
        coalesce(cobertura_pct, cobertura_tiempo_pct) as cobertura_pct,
        provisional
    from {{ source('raw_aire', 'aire_ereporting') }}
    where valor is not null
),

er_unico as (
    select
        cod_estacion, anio, contaminante, metrica,
        arg_max(valor, coalesce(cobertura_pct, -1)) as valor,
        max(cobertura_pct) as cobertura_pct,
        bool_or(provisional) as provisional,
        'EEA e-Reporting' as fuente
    from er
    where metrica is not null
      -- los días de superación de 3 años no dependen de la cobertura de un solo año
      and (metrica = 'dias_superacion_3a' or coalesce(cobertura_pct, 0) >= 75)
    group by cod_estacion, anio, contaminante, metrica
),

ab as (
    select
        cod_estacion, anio, contaminante, metrica, valor, cobertura_pct,
        false as provisional,
        'EEA AirBase' as fuente,
        row_number() over (
            partition by cod_estacion, anio, contaminante, metrica
            order by case agregacion when 'dia' then 1 when '8h' then 1 else 2 end, cobertura_pct desc
        ) as orden
    from {{ source('raw_aire', 'aire_airbase') }}
    where valor is not null and coalesce(cobertura_pct, 0) >= 75
),

anios_er as (
    select distinct contaminante, metrica, anio from er_unico
),

todo as (
    select cod_estacion, anio, contaminante, metrica, valor, cobertura_pct, provisional, fuente
    from er_unico
    union all
    select ab.cod_estacion, ab.anio, ab.contaminante, ab.metrica, ab.valor, ab.cobertura_pct, ab.provisional, ab.fuente
    from ab
    anti join anios_er e
        on e.contaminante = ab.contaminante and e.metrica = ab.metrica and e.anio = ab.anio
    where ab.orden = 1
)

select *
from todo
where anio < extract(year from current_date)
  and anio >= 1990
