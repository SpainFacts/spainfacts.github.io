-- Balanzas fiscales oficiales: saldos fiscales relativos por comunidad del
-- Sistema de Cuentas Públicas Territorializadas (SCPT, Ministerio de Hacienda),
-- ejercicios 2011-2014, enfoque carga-beneficio (el Ministerio no publica el de
-- flujo monetario). Saldo positivo = la comunidad recibe del conjunto de las
-- administraciones más de lo que aporta, frente a la media española (relativo:
-- neutraliza el déficit del Estado y suma cero). Ceuta y Melilla vienen juntas
-- en la fuente y no se cargan; España (todo ceros) se quita.
-- saldo_eur_hab_real: el per cápita oficial en euros de anio_base (main.deflactor).
select
    cast(s.anio as integer) as anio,
    s.cod_ccaa,
    t.nombre as ccaa,
    s.saldo_meur,
    s.saldo_ingresos_meur,
    s.saldo_gasto_meur,
    s.saldo_pct_pib,
    s.saldo_eur_hab,
    s.saldo_ingresos_eur_hab,
    s.saldo_gasto_eur_hab,
    s.saldo_eur_hab * d.factor as saldo_eur_hab_real,
    s.saldo_ingresos_eur_hab * d.factor as saldo_ingresos_eur_hab_real,
    s.saldo_gasto_eur_hab * d.factor as saldo_gasto_eur_hab_real,
    d.anio_base,
    s.cod_ccaa || '-' || s.anio as clave
from {{ source('raw_financiacion', 'financiacion_scpt_saldos') }} as s
left join {{ ref('territorios') }} as t
    on t.nivel = 'ccaa' and t.cod = s.cod_ccaa
left join {{ ref('deflactor') }} as d
    on d.anio = cast(s.anio as integer)
where s.cod_ccaa <> '00'
