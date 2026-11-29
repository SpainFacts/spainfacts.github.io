-- Resumen anual del mercado mayorista de electricidad (mercado diario español).
--   precio_medio/max/min: OMIE (media aritmética de las horas; desde julio de 2007). El año en
--     curso, que OMIE no cierra, sale de la media de los precios horarios de ESIOS.
--   Estadísticas horarias (ESIOS, desde el 1/4/2014: 2014 solo abril-diciembre):
--     horas a precio cero o negativo y por debajo de 10 €/MWh, diferencia media
--     diaria entre la hora más cara y la más barata, precio medio de las horas
--     centrales (12 a 16 h) frente a la punta de la tarde (19 a 22 h).
--   Precio capturado (elaboración propia, desde 2015): media del precio horario
--     ponderada por la generación peninsular de cada tecnología (visor de REE);
--     apuntamiento = capturado / media simple del precio en las mismas horas.
--   Cuotas de generación peninsular (solar fotovoltaica y térmica; eólica), del visor.
--   PVPC (término de energía), gas MIBGAS y CO2: medias del año.
-- Euros constantes (_real) con ref('deflactor').
with h as (
    select * from {{ ref('stg_luz_horario') }} where spot_eur_mwh is not null
),

dia as (
    select fecha, max(spot_eur_mwh) - min(spot_eur_mwh) as dif
    from h
    group by fecha
),

hor as (
    select
        h.anio,
        count(*) as horas,
        avg(h.spot_eur_mwh) as media_horaria,
        max(h.spot_eur_mwh) as max_horario,
        min(h.spot_eur_mwh) as min_horario,
        count(*) filter (where h.spot_eur_mwh <= 0) as horas_cero_o_negativo,
        count(*) filter (where h.spot_eur_mwh < 10) as horas_bajo_10,
        avg(h.spot_eur_mwh) filter (where h.hora between 12 and 15) as precio_horas_centrales,
        avg(h.spot_eur_mwh) filter (where h.hora between 19 and 21) as precio_punta_tarde,
        sum(h.spot_eur_mwh * h.solar_mw) / nullif(sum(h.solar_mw), 0) as capturado_solar,
        sum(h.spot_eur_mwh * h.eolica_mw) / nullif(sum(h.eolica_mw), 0) as capturado_eolica,
        avg(h.spot_eur_mwh) filter (where h.generacion_total_mw is not null) as media_horas_generacion,
        100 * sum(h.solar_mw) / nullif(sum(h.generacion_total_mw), 0) as cuota_solar_pct,
        100 * sum(h.eolica_mw) / nullif(sum(h.generacion_total_mw), 0) as cuota_eolica_pct,
        count(h.generacion_total_mw) as horas_generacion,
        avg(h.pvpc_eur_mwh) as pvpc_eur_mwh
    from h
    group by h.anio
),

dif as (
    select cast(year(fecha) as integer) as anio, avg(dif) as diferencia_diaria_media
    from dia
    group by 1
),

omie as (
    select anio, media_es_eur_mwh, max_es_eur_mwh, min_es_eur_mwh
    from {{ source('raw_luz', 'luz_omie_anual') }}
),

-- meses con dato en OMIE: 2007 empieza en julio (arranque del MIBEL)
meses_omie as (
    select cast(year(fecha) as integer) as anio, count(*) as meses
    from {{ source('raw_luz', 'luz_omie_mensual') }}
    group by 1
),

gas as (
    select cast(year(fecha) as integer) as anio, avg(indice_eur_mwh) as gas_mibgas_eur_mwh
    from {{ source('raw_luz', 'luz_mibgas_diario') }}
    group by 1
),

co2 as (
    select cast(year(fecha) as integer) as anio, avg(co2_eur_t) as co2_eur_t
    from {{ source('raw_luz', 'luz_esios_co2') }}
    group by 1
),

anios as (
    select anio from omie
    union
    select anio from hor
),

ultimo as (
    select max(fecha) as fecha from h
),

defl as (
    select anio, factor, anio_base from {{ ref('deflactor') }}
),

base as (
    select
        a.anio,
        coalesce(o.media_es_eur_mwh, hor.media_horaria) as precio_medio_eur_mwh,
        coalesce(o.max_es_eur_mwh, hor.max_horario) as precio_max_eur_mwh,
        coalesce(o.min_es_eur_mwh, hor.min_horario) as precio_min_eur_mwh,
        hor.horas,
        hor.horas_cero_o_negativo,
        hor.horas_bajo_10,
        100.0 * hor.horas_bajo_10 / hor.horas as horas_bajo_10_pct,
        dif.diferencia_diaria_media as diferencia_diaria_media_eur_mwh,
        hor.precio_horas_centrales as precio_horas_centrales_eur_mwh,
        hor.precio_punta_tarde as precio_punta_tarde_eur_mwh,
        100 * (1 - hor.precio_horas_centrales / nullif(hor.precio_punta_tarde, 0)) as descuento_solar_pct,
        case when hor.horas_generacion > 0 then hor.capturado_solar end as capturado_solar_eur_mwh,
        case when hor.horas_generacion > 0 then hor.capturado_eolica end as capturado_eolica_eur_mwh,
        case when hor.horas_generacion > 0 then 100 * hor.capturado_solar / hor.media_horas_generacion end as apuntamiento_solar_pct,
        case when hor.horas_generacion > 0 then 100 * hor.capturado_eolica / hor.media_horas_generacion end as apuntamiento_eolica_pct,
        case when hor.horas_generacion > 0 then hor.cuota_solar_pct end as cuota_solar_pct,
        case when hor.horas_generacion > 0 then hor.cuota_eolica_pct end as cuota_eolica_pct,
        hor.pvpc_eur_mwh,
        g.gas_mibgas_eur_mwh,
        c.co2_eur_t,
        -- año en curso (OMIE aún no lo cierra) o 2007 (OMIE solo da julio-diciembre)
        (o.media_es_eur_mwh is null or coalesce(mo.meses, 12) < 12
         or a.anio = (select year(fecha) from ultimo)) as es_parcial
    from anios a
    left join omie o on o.anio = a.anio
    left join meses_omie mo on mo.anio = a.anio
    left join hor on hor.anio = a.anio
    left join dif on dif.anio = a.anio
    left join gas g on g.anio = a.anio
    left join co2 c on c.anio = a.anio
)

select
    b.anio,
    b.es_parcial,
    b.precio_medio_eur_mwh,
    b.precio_medio_eur_mwh * d.factor as precio_medio_eur_mwh_real,
    b.precio_max_eur_mwh,
    b.precio_min_eur_mwh,
    b.horas,
    b.horas_cero_o_negativo,
    b.horas_bajo_10,
    b.horas_bajo_10_pct,
    b.diferencia_diaria_media_eur_mwh,
    b.precio_horas_centrales_eur_mwh,
    b.precio_punta_tarde_eur_mwh,
    b.descuento_solar_pct,
    b.capturado_solar_eur_mwh,
    b.capturado_solar_eur_mwh * d.factor as capturado_solar_eur_mwh_real,
    b.capturado_eolica_eur_mwh,
    b.capturado_eolica_eur_mwh * d.factor as capturado_eolica_eur_mwh_real,
    b.apuntamiento_solar_pct,
    b.apuntamiento_eolica_pct,
    b.cuota_solar_pct,
    b.cuota_eolica_pct,
    b.pvpc_eur_mwh,
    b.pvpc_eur_mwh * d.factor as pvpc_eur_mwh_real,
    b.gas_mibgas_eur_mwh,
    b.gas_mibgas_eur_mwh * d.factor as gas_mibgas_eur_mwh_real,
    b.co2_eur_t,
    d.anio_base
from base b
left join defl d on d.anio = b.anio
