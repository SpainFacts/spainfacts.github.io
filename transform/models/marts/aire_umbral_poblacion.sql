-- Elaboración propia (método en docs/elaboracion-propia/aire.md): población española que
-- vive en un municipio con al menos una estación por encima de cada umbral, por año y
-- contaminante (NO2, PM10, PM2.5: media anual; O3: días > 120 µg/m³ de media en 3 años).
-- Umbrales del seed aire_umbrales: límite vigente, límite de la UE para 2030 y guía de la
-- OMS de 2021 (esta, sin ozono).
-- poblacion_sobre_pct: % de la población de España (padrón del año; antes de 1996, el
--   de 1996).
-- poblacion_cubierta: población de los municipios con alguna estación de ese
--   contaminante (el resto del país no se mide y no se cuenta).
-- Es una cota: no toda la población de un municipio respira el aire de su peor estación
-- y en los municipios sin estaciones no se sabe.
with est as (
    select
        anio, contaminante, cod_estacion, cod_mun,
        case when contaminante = 'O3' then dias_superacion_3a else media_ugm3 end as valor
    from {{ ref('aire_estaciones_anual') }}
),

umb as (
    select contaminante, umbral, orden, valor as valor_umbral, unidad
    from {{ ref('aire_umbrales') }}
    where metrica in ('media', 'dias_superacion_3a')
),

pob as (
    select cod_mun, anio, poblacion
    from {{ ref('poblacion_municipios') }}
    where sexo = 'Total'
),

pob_espana as (
    select anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
),

anio_pob as (
    select e.anio, max(p.anio) as anio_padron
    from (select distinct anio from est) e
    join pob_espana p on p.anio <= greatest(e.anio, 1996)
    group by e.anio
),

cruce as (
    select
        e.anio, e.contaminante, u.umbral, u.orden, u.valor_umbral, u.unidad,
        e.cod_estacion, e.cod_mun, e.valor > u.valor_umbral as supera
    from est e
    join umb u using (contaminante)
    where e.valor is not null
),

mun as (
    select anio, contaminante, umbral, cod_mun, bool_or(supera) as supera
    from cruce
    where cod_mun is not null
    group by anio, contaminante, umbral, cod_mun
),

mun_pob as (
    select
        m.anio, m.contaminante, m.umbral,
        count(*) as n_municipios_medidos,
        count(*) filter (where m.supera) as n_municipios_sobre,
        sum(p.poblacion) as poblacion_cubierta,
        sum(p.poblacion) filter (where m.supera) as poblacion_sobre
    from mun m
    join anio_pob a on a.anio = m.anio
    left join pob p on p.cod_mun = m.cod_mun and p.anio = a.anio_padron
    group by m.anio, m.contaminante, m.umbral
),

est_tot as (
    select
        anio, contaminante, umbral,
        any_value(orden) as orden,
        any_value(valor_umbral) as valor_umbral,
        any_value(unidad) as unidad,
        count(*) as n_estaciones,
        count(*) filter (where supera) as n_estaciones_sobre
    from cruce
    group by anio, contaminante, umbral
)

select
    t.anio,
    t.contaminante,
    t.umbral,
    t.orden,
    t.valor_umbral,
    t.unidad,
    t.n_estaciones,
    t.n_estaciones_sobre,
    round(100.0 * t.n_estaciones_sobre / t.n_estaciones, 1) as estaciones_sobre_pct,
    m.n_municipios_medidos,
    coalesce(m.n_municipios_sobre, 0) as n_municipios_sobre,
    coalesce(m.poblacion_sobre, 0) as poblacion_sobre,
    m.poblacion_cubierta,
    round(100.0 * coalesce(m.poblacion_sobre, 0) / pe.poblacion, 1) as poblacion_sobre_pct,
    round(100.0 * m.poblacion_cubierta / pe.poblacion, 1) as poblacion_cubierta_pct,
    a.anio_padron
from est_tot t
join anio_pob a on a.anio = t.anio
left join mun_pob m on m.anio = t.anio and m.contaminante = t.contaminante and m.umbral = t.umbral
left join pob_espana pe on pe.anio = a.anio_padron
