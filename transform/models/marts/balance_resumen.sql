-- Balance resumido de las administraciones públicas españolas (S13) por año: lo que tienen, lo que
-- deben y lo que han prometido, en euros por residente (constantes de anio_base) y en % del PIB.
-- Mezcla datos oficiales y sumas propias (es_elaboracion_propia). Método completo en
-- docs/elaboracion-propia/balance.md.
--   ACT_FIN   Activos financieros (oficial, nasa_10_f_bs F activos, consolidado).
--   PAS_FIN   Pasivos financieros (oficial, F pasivos, valor de mercado; no es la deuda PDE).
--   PFN       Patrimonio financiero neto (oficial, BF90 = ACT_FIN - PAS_FIN).
--   CAP_FIJO  Capital fijo neto: edificios, infraestructuras, equipo y software (oficial,
--             nama_10_nfa_bs N11N, desde 2012; sin terrenos, que no se publican).
--   PN_CAP    Patrimonio neto con el capital fijo = PFN + CAP_FIJO (propio; sin terrenos ni
--             recursos naturales, así que es un mínimo del patrimonio total).
--   CONT      Pasivos contingentes = garantías concedidas (FGT) - garantías a empresas públicas
--             (FGO_PC, ya contadas en sus pasivos) + pasivos de empresas públicas (TLGCE, sin
--             consolidar) + colaboraciones público-privadas fuera de balance (OFF_PPP) (propio).
--             No son deuda: solo se pagan si falla el avalado o se rescata a la empresa.
--   PN_AMPL   Patrimonio neto ampliado = PFN - CONT (propio): el patrimonio financiero neto si
--             todos los contingentes acabaran a cargo de las administraciones (caso extremo).
--   PENS      Derechos de pensión devengados de la Seguridad Social y clases pasivas (oficial,
--             nasa_10_pens1 S13PS + S13PBX; solo 2015, 2018 y 2021). Memoria: no se suma a nada.
--   FRSS      Fondo de Reserva de la Seguridad Social (oficial, informe a las Cortes). Ya está
--             dentro de los activos financieros (consolidado: invierte sobre todo en deuda
--             pública española, que se anula con el pasivo del Estado).
with fin as (
    select anio,
        max(case when lado = 'Activos' and cod_instrumento = 'F' then valor_meur end) as act_fin,
        max(case when lado = 'Pasivos' and cod_instrumento = 'F' then valor_meur end) as pas_fin,
        max(case when cod_instrumento = 'BF90' then valor_meur end) as pfn
    from {{ ref('balance_financiero') }}
    where cod_pais = 'ES'
    group by 1
),

cap as (
    select anio, max(valor_meur) as cap_fijo
    from {{ ref('balance_capital') }}
    where cod_pais = 'ES' and cod_activo = 'N11N'
    group by 1
),

cont as (
    select anio,
        max(case when cod_partida = 'FGT' then valor_meur end)
        - max(case when cod_partida = 'FGO_PC' then valor_meur end)
        + max(case when cod_partida = 'TLGCE' then valor_meur end)
        + max(case when cod_partida = 'OFF_PPP' then valor_meur end) as cont
    from {{ ref('balance_contingentes') }}
    where cod_pais = 'ES' and cod_subsector = 'S13'
    group by 1
),

pens as (
    select anio, sum(valor_meur) as pens, count(*) as n
    from {{ ref('balance_pensiones_devengadas') }}
    where cod_pais = 'ES' and cod_esquema in ('S13PS', 'S13PBX') and valor_meur is not null
    group by 1
),

frss as (
    select anio, saldo_meur as frss from {{ ref('balance_fondo_reserva') }}
),

largo as (
    select anio, 'ACT_FIN' as cod, act_fin as valor_meur from fin
    union all select anio, 'PAS_FIN', pas_fin from fin
    union all select anio, 'PFN', pfn from fin
    union all select anio, 'CAP_FIJO', cap_fijo from cap
    union all select c.anio, 'PN_CAP', f.pfn + c.cap_fijo from cap c join fin f using (anio)
    union all select anio, 'CONT', cont from cont
    union all select c.anio, 'PN_AMPL', f.pfn - c.cont from cont c join fin f using (anio)
    union all select anio, 'PENS', pens from pens where n = 2
    union all select anio, 'FRSS', frss from frss
),

conceptos (cod, concepto, orden, es_elaboracion_propia) as (
    values
        ('ACT_FIN', 'Activos financieros', 1, false),
        ('PAS_FIN', 'Pasivos financieros', 2, false),
        ('PFN', 'Patrimonio financiero neto', 3, false),
        ('CAP_FIJO', 'Capital fijo neto (edificios, infraestructuras, equipo)', 4, false),
        ('PN_CAP', 'Patrimonio neto con el capital fijo', 5, true),
        ('CONT', 'Pasivos contingentes', 6, true),
        ('PN_AMPL', 'Patrimonio neto ampliado', 7, true),
        ('PENS', 'Derechos de pensión devengados', 8, false),
        ('FRSS', 'Fondo de Reserva de la Seguridad Social', 9, false)
)

select
    l.anio,
    l.cod as cod_concepto,
    c.concepto,
    c.orden,
    c.es_elaboracion_propia,
    l.valor_meur,
    round(l.valor_meur * r.factor, 0) as valor_meur_real,
    round(l.valor_meur * r.factor * 1e6 / r.poblacion, 0) as valor_eur_hab_real,
    round(100.0 * l.valor_meur / r.pib_meur, 1) as valor_pct_pib,
    r.anio_base
from largo l
join conceptos c on c.cod = l.cod
join {{ ref('stg_balance_paises') }} r on r.cod_pais = 'ES' and r.anio = l.anio
where l.valor_meur is not null
order by l.anio, c.orden
