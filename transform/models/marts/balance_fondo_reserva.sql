-- Fondo de Reserva de la Seguridad Social (la «hucha de las pensiones»): valor a 31 de diciembre
-- de cada año (seed balance_fondo_reserva_informe, informe anual a las Cortes Generales), en euros
-- corrientes, en euros constantes de anio_base (IPC del INE; el deflactor empieza en 1996
-- ), por habitante (población media de Eurostat) y en %
-- del PIB (nama_10_gdp). variacion_meur: cambio respecto al año anterior en euros corrientes
-- (dotaciones + rendimientos - disposiciones).
select
    s.anio,
    s.saldo_meur,
    s.saldo_meur - lag(s.saldo_meur) over (order by s.anio) as variacion_meur,
    round(s.saldo_meur * r.factor, 0) as saldo_meur_real,
    round(s.saldo_meur * r.factor * 1e6 / r.poblacion, 0) as saldo_eur_hab_real,
    round(100.0 * s.saldo_meur / r.pib_meur, 2) as saldo_pct_pib,
    r.anio_base
from {{ ref('balance_fondo_reserva_informe') }} s
left join {{ ref('stg_balance_paises') }} r on r.cod_pais = 'ES' and r.anio = s.anio
order by s.anio
