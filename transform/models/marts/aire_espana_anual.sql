-- Evolución de la calidad del aire en España por contaminante y grupo de estaciones
-- (todas, tráfico urbano, fondo urbano, fondo suburbano, fondo rural, industrial).
-- Medias simples de las estaciones con dato válido cada año (la red cambia con los
-- años: no es una media ponderada por población, para eso está aire_salud_paises).
-- NO2, PM10 y PM2.5: media anual en µg/m³ y % de estaciones por encima de cada umbral.
-- O3: media de los días con máximo octohorario > 120 µg/m³ (3 años) y % de estaciones
-- por encima del valor objetivo vigente (25 días) y del de 2030 (18 días).
-- España no tiene datos de 2020 en el servicio de la EEA (falta ese año).
with base as (
    select
        *,
        case
            when tipo_estacion = 'Tráfico' and zona in ('Urbana', 'Suburbana') then 'Tráfico urbano'
            when tipo_estacion = 'Fondo' and zona = 'Urbana' then 'Fondo urbano'
            when tipo_estacion = 'Fondo' and zona = 'Suburbana' then 'Fondo suburbano'
            when tipo_estacion = 'Fondo' and zona = 'Rural' then 'Fondo rural'
            when tipo_estacion = 'Industrial' then 'Industrial'
        end as grupo_estaciones
    from {{ ref('aire_estaciones_anual') }}
    where (contaminante <> 'O3' and media_ugm3 is not null)
       or (contaminante = 'O3' and dias_superacion_3a is not null)
),

grupos as (
    select anio, contaminante, 'Todas' as grupo_estaciones, * exclude (anio, contaminante, grupo_estaciones) from base
    union all
    select anio, contaminante, grupo_estaciones, * exclude (anio, contaminante, grupo_estaciones) from base where grupo_estaciones is not null
)

select
    anio,
    contaminante,
    grupo_estaciones,
    count(*) as n_estaciones,
    round(avg(media_ugm3), 1) as media_ugm3,
    round(median(media_ugm3), 1) as mediana_ugm3,
    round(max(media_ugm3), 1) as max_ugm3,
    round(avg(dias_superacion_3a), 1) as dias_superacion_3a_medios,
    count(*) filter (where supera_limite_vigente) as n_supera_limite_vigente,
    round(100.0 * count(*) filter (where supera_limite_vigente) / count(*), 1) as supera_limite_vigente_pct,
    round(100.0 * count(*) filter (where supera_limite_2030) / count(*), 1) as supera_limite_2030_pct,
    round(100.0 * count(*) filter (where supera_guia_oms) / nullif(count(supera_guia_oms), 0), 1) as supera_guia_oms_pct,
    bool_or(provisional) as provisional
from grupos
group by anio, contaminante, grupo_estaciones
