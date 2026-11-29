-- Precio de la electricidad día a día desde el 1/4/2014: mercado diario español
-- (media, máximo y mínimo horario, diferencia entre la hora más cara y la más
-- barata, horas a precio cero o negativo), término de energía del PVPC, componente
-- del mecanismo de ajuste del RDL 10/2022 («excepción ibérica») y precio del gas en
-- MIBGAS (índice diario y precio del gas del mecanismo de ajuste).
-- Euros corrientes: es una serie de seguimiento diario; las series anuales y
-- mensuales llevan la versión en euros constantes.
with d as (
    select
        fecha,
        avg(spot_eur_mwh) as precio_medio_eur_mwh,
        max(spot_eur_mwh) as precio_max_eur_mwh,
        min(spot_eur_mwh) as precio_min_eur_mwh,
        count(spot_eur_mwh) filter (where spot_eur_mwh <= 0) as horas_cero_o_negativo,
        count(spot_eur_mwh) as horas,
        avg(pvpc_eur_mwh) as pvpc_eur_mwh,
        avg(ajuste_eur_mwh) as ajuste_rdl_eur_mwh
    from {{ ref('stg_luz_horario') }}
    group by fecha
),

gas as (
    select fecha, indice_eur_mwh
    from {{ source('raw_luz', 'luz_mibgas_diario') }}
),

pgn as (
    select fecha, pgn_eur_mwh
    from {{ source('raw_luz', 'luz_mibgas_pgn') }}
)

select
    d.fecha,
    cast(year(d.fecha) as integer) as anio,
    d.precio_medio_eur_mwh,
    d.precio_max_eur_mwh,
    d.precio_min_eur_mwh,
    d.precio_max_eur_mwh - d.precio_min_eur_mwh as diferencia_max_min_eur_mwh,
    d.horas_cero_o_negativo,
    d.horas,
    d.pvpc_eur_mwh,
    d.ajuste_rdl_eur_mwh,
    gas.indice_eur_mwh as gas_mibgas_eur_mwh,
    pgn.pgn_eur_mwh as gas_tope_iberico_eur_mwh
from d
left join gas on gas.fecha = d.fecha
left join pgn on pgn.fecha = d.fecha
where d.horas > 0
