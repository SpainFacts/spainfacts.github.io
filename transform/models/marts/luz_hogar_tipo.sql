-- Elaboración propia: lo que cuesta al año la energía que consume un hogar tipo
-- (3.500 kWh al año) con la tarifa regulada (PVPC), con impuestos, desde 2015.
--   Precio diario: media del término de energía del PVPC de las horas del día (ESIOS
--     1013 hasta mayo de 2021, 1001 desde junio de 2021). Incluye la energía y los
--     peajes y cargos que se cobran por kWh.
--   Impuesto especial sobre la electricidad (IEE) sobre ese importe y el IVA sobre la
--     suma, con el tipo vigente cada día (seed luz_impuestos_tramos). El IVA rebajado de
--     2021-2024 solo se aplica si el mercado mayorista del mes anterior pasó de 45 €/MWh
--     (media mensual de OMIE).
--   Consumo repartido por igual entre los días y las horas (media simple, sin perfil).
--   No incluye el término de potencia, el alquiler del contador ni el bono social.
--   El año en curso (es_parcial) se calcula con los días que van y se expresa en
--   términos anuales (3.500 kWh al precio medio del año hasta la fecha).
{% set kwh = 3500 %}
with dia as (
    select fecha, anio, avg(pvpc_eur_mwh) as pvpc_eur_mwh
    from {{ ref('stg_luz_horario') }}
    where pvpc_eur_mwh is not null
    group by fecha, anio
),

mes_ant as (
    select
        (fecha + interval 1 month)::date as fecha_mes,
        media_es_eur_mwh as precio_mes_anterior
    from {{ source('raw_luz', 'luz_omie_mensual') }}
),

tipos as (
    select
        d.fecha,
        d.anio,
        d.pvpc_eur_mwh,
        m.precio_mes_anterior,
        (select case
                    when t.tipo_si_precio_bajo_pct is not null and m.precio_mes_anterior < 45 then t.tipo_si_precio_bajo_pct
                    else t.tipo_pct
                end
         from {{ ref('luz_impuestos') }} t
         where t.impuesto = 'IVA' and d.fecha between t.desde and t.hasta) as iva_pct,
        (select t.tipo_pct
         from {{ ref('luz_impuestos') }} t
         where t.impuesto <> 'IVA' and d.fecha between t.desde and t.hasta) as iee_pct
    from dia d
    left join mes_ant m on m.fecha_mes = date_trunc('month', d.fecha)::date
),

anual as (
    select
        anio,
        count(*) as dias,
        max(fecha) as ultimo_dia,
        avg(pvpc_eur_mwh) as pvpc_eur_mwh,
        {{ kwh }} / 1000.0 * avg(pvpc_eur_mwh) as energia_eur,
        {{ kwh }} / 1000.0 * avg(pvpc_eur_mwh * iee_pct / 100) as iee_eur,
        {{ kwh }} / 1000.0 * avg(pvpc_eur_mwh * (1 + iee_pct / 100) * iva_pct / 100) as iva_eur,
        avg(iva_pct) as iva_medio_pct,
        avg(iee_pct) as iee_medio_pct
    from tipos
    group by anio
)

select
    a.anio,
    {{ kwh }} as consumo_kwh,
    a.dias,
    (a.ultimo_dia < make_date(a.anio, 12, 31)) as es_parcial,
    a.pvpc_eur_mwh,
    a.energia_eur,
    a.iee_eur,
    a.iva_eur,
    a.energia_eur + a.iee_eur + a.iva_eur as coste_total_eur,
    (a.energia_eur + a.iee_eur + a.iva_eur) * d.factor as coste_total_eur_real,
    a.energia_eur * d.factor as energia_eur_real,
    (a.iee_eur + a.iva_eur) * d.factor as impuestos_eur_real,
    (a.energia_eur + a.iee_eur + a.iva_eur) / 12 * d.factor as coste_mes_eur_real,
    a.iva_medio_pct,
    a.iee_medio_pct,
    d.anio_base
from anual a
left join {{ ref('deflactor') }} d on d.anio = a.anio
where a.anio >= 2015
