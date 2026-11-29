-- Perfil horario medio del precio del mercado diario por año (hora peninsular, 0 a 23)
-- desde 2014 (2014: abril-diciembre): precio medio de cada hora del día en euros
-- corrientes y constantes, término de energía del PVPC y generación solar y eólica
-- peninsular media de esa hora (MW, visor de REE, desde 2015). Enseña cómo la solar
-- hunde el precio del mediodía.
-- La hora 2 del último domingo de octubre tiene dos valores (cambio de hora) y la del
-- último domingo de marzo ninguno: el promedio los trata como horas normales.
with h as (
    select
        anio,
        hora,
        avg(spot_eur_mwh) as precio_medio_eur_mwh,
        avg(pvpc_eur_mwh) as pvpc_eur_mwh,
        avg(solar_mw) as solar_mw,
        avg(eolica_mw) as eolica_mw,
        count(spot_eur_mwh) as horas
    from {{ ref('stg_luz_horario') }}
    where spot_eur_mwh is not null
    group by anio, hora
)

select
    h.anio,
    h.hora,
    h.precio_medio_eur_mwh,
    h.precio_medio_eur_mwh * d.factor as precio_medio_eur_mwh_real,
    h.pvpc_eur_mwh,
    h.solar_mw,
    h.eolica_mw,
    h.horas,
    d.anio_base
from h
left join {{ ref('deflactor') }} d on d.anio = h.anio
