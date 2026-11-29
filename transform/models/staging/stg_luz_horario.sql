-- Una fila por hora (UTC) con el precio del mercado diario español (ESIOS 600), el
-- término de energía del PVPC (2.0A hasta mayo de 2021, 2.0TD desde junio de 2021),
-- el componente del mecanismo de ajuste del RDL 10/2022 y la generación peninsular
-- media de la hora (MW, visor de REE, desde 2015) para el precio capturado.
-- fecha y hora en hora peninsular. Desde el 1/10/2025 el mercado es cuartohorario y
-- el precio es la media de los cuatro cuartos de hora.
with p as (
    select
        hora_utc,
        min(fecha) as fecha,
        min(hora) as hora,
        avg(eur_mwh) filter (where concepto = 'spot') as spot_eur_mwh,
        avg(eur_mwh) filter (where concepto in ('pvpc_20a', 'pvpc_20td')) as pvpc_eur_mwh,
        avg(eur_mwh) filter (where concepto = 'ajuste_rdl_10_2022') as ajuste_eur_mwh
    from {{ source('raw_luz', 'luz_esios_horario') }}
    group by hora_utc
),

g as (
    select
        hora_utc,
        solar_fv,
        solar_termica,
        eolica,
        generacion_total_mw
    from {{ ref('electricidad_horaria') }}
    where sistema = 'peninsula' and n_intervalos >= 6
)

select
    p.hora_utc,
    p.fecha,
    cast(year(p.fecha) as integer) as anio,
    p.hora,
    p.spot_eur_mwh,
    p.pvpc_eur_mwh,
    p.ajuste_eur_mwh,
    g.solar_fv + coalesce(g.solar_termica, 0) as solar_mw,
    g.eolica as eolica_mw,
    g.generacion_total_mw
from p
left join g on g.hora_utc = p.hora_utc
