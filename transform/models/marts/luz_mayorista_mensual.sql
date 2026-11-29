-- Precio de la electricidad mes a mes desde julio de 2007.
--   precio_medio_eur_mwh: media aritmética mensual del mercado diario español (OMIE);
--   precio_pt_eur_mwh: la de Portugal (mismo mercado ibérico, MIBEL);
--   pvpc_eur_mwh: media del término de energía del PVPC (ESIOS; desde abril de 2014);
--   ajuste_rdl_eur_mwh: coste medio del mecanismo de ajuste del RDL 10/2022
--     («excepción ibérica») repercutido a la demanda, jun. 2022 - dic. 2023 (ESIOS);
--   gas_mibgas_eur_mwh: media del índice diario MIBGAS (desde 2016);
--   co2_eur_t: precio de los derechos de emisión (ESIOS 1391, desde 2014).
-- Euros constantes (_real) con el deflactor anual del IPC (ref('deflactor')): la
-- inflación de cada mes se aproxima con la media de su año.
-- es_parcial: el mes en curso (menos días con precio horario que días del mes).
with omie as (
    select fecha, media_es_eur_mwh, media_pt_eur_mwh
    from {{ source('raw_luz', 'luz_omie_mensual') }}
),

esios as (
    select
        date_trunc('month', fecha)::date as fecha,
        count(distinct fecha) filter (where spot_eur_mwh is not null) as dias,
        avg(pvpc_eur_mwh) as pvpc_eur_mwh,
        avg(ajuste_eur_mwh) as ajuste_rdl_eur_mwh
    from {{ ref('stg_luz_horario') }}
    group by 1
),

gas as (
    select date_trunc('month', fecha)::date as fecha, avg(indice_eur_mwh) as gas_mibgas_eur_mwh
    from {{ source('raw_luz', 'luz_mibgas_diario') }}
    group by 1
),

co2 as (
    select fecha, avg(co2_eur_t) as co2_eur_t
    from {{ source('raw_luz', 'luz_esios_co2') }}
    group by 1
),

defl as (
    select anio, factor, anio_base from {{ ref('deflactor') }}
)

select
    o.fecha,
    cast(year(o.fecha) as integer) as anio,
    cast(month(o.fecha) as integer) as mes,
    o.media_es_eur_mwh as precio_medio_eur_mwh,
    o.media_es_eur_mwh * d.factor as precio_medio_eur_mwh_real,
    o.media_pt_eur_mwh as precio_pt_eur_mwh,
    e.pvpc_eur_mwh,
    e.pvpc_eur_mwh * d.factor as pvpc_eur_mwh_real,
    e.ajuste_rdl_eur_mwh,
    g.gas_mibgas_eur_mwh,
    g.gas_mibgas_eur_mwh * d.factor as gas_mibgas_eur_mwh_real,
    c.co2_eur_t,
    d.anio_base,
    coalesce(e.dias < day(last_day(o.fecha)), false) as es_parcial
from omie o
left join esios e on e.fecha = o.fecha
left join gas g on g.fecha = o.fecha
left join co2 c on c.fecha = o.fecha
left join defl d on d.anio = year(o.fecha)
