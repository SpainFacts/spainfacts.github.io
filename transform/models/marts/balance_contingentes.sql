-- Pasivos contingentes y otros compromisos de las administraciones públicas que NO están en la
-- deuda pública oficial (suplemento de Eurostat sobre pasivos contingentes, desde 2010), por
-- país, año, partida y subsector:
--   gov_cl_guar  Garantías (avales) concedidas: FGT total, FGO_T puntuales, FGO_PC de ellas a
--                empresas públicas, FGST estandarizadas (p. ej. avales ICO a pymes).
--   gov_cl_liab  Pasivos de empresas y entes controlados por las AAPP pero clasificados fuera de
--                ellas (empresas públicas): TLGCE total, LIFA de entidades financieras, LIOA del
--                resto, LIOALM de las que tienen pérdidas. Se toma el dato sin consolidar (NCO),
--                el único que publica España.
--   gov_cl_ppp   Colaboraciones público-privadas fuera de balance: valor de capital ajustado.
--   gov_cl_npl   Préstamos dudosos concedidos por las AAPP (es un activo en riesgo, no un pasivo).
-- Los importes de Eurostat van en moneda nacional: valor_meur y valor_eur_hab_real solo se dan
-- para España (euros); para comparar países se usa valor_pct_pib.
with base as (
    select anio, geo, tabla, partida, sector,
        max(case when unidad = 'MIO_NAC' then valor end) as valor_mnac,
        max(case when unidad = 'PC_GDP' then valor end) as valor_pct_pib
    from {{ source('raw_balance', 'balance_eurostat_contingentes') }}
    where valor is not null and consolidacion in ('NA', 'NCO')
    group by 1, 2, 3, 4, 5
),

partidas (partida, nombre, orden) as (
    values
        ('FGT', 'Garantías concedidas (total)', 1),
        ('FGO_T', 'Garantías puntuales', 2),
        ('FGO_PC', 'Garantías puntuales a empresas públicas', 3),
        ('FGO_FC', 'Garantías puntuales a entidades financieras', 4),
        ('FGST', 'Garantías estandarizadas', 5),
        ('TLGCE', 'Pasivos de empresas públicas (total)', 6),
        ('LIFA', 'Pasivos de empresas públicas financieras', 7),
        ('LIOA', 'Pasivos de empresas públicas no financieras', 8),
        ('LIOALM', 'Pasivos de empresas públicas con pérdidas', 9),
        ('OFF_PPP', 'Colaboraciones público-privadas fuera de balance', 10),
        ('F4M2', 'Préstamos dudosos concedidos', 11)
),

subsectores (sector, nombre) as (
    values
        ('S13', 'Total administraciones públicas'),
        ('S1311', 'Administración central'),
        ('S1312', 'Comunidades autónomas'),
        ('S1313', 'Corporaciones locales'),
        ('S1314', 'Seguridad Social')
)

select
    b.anio,
    r.cod_pais,
    r.pais,
    r.es_ue,
    r.es_agregado,
    b.tabla,
    b.partida as cod_partida,
    p.nombre as partida,
    p.orden,
    b.sector as cod_subsector,
    s.nombre as subsector,
    case when r.cod_pais = 'ES' then b.valor_mnac end as valor_meur,
    case when r.cod_pais = 'ES' then round(b.valor_mnac * r.factor * 1e6 / r.poblacion, 0) end as valor_eur_hab_real,
    coalesce(b.valor_pct_pib, case when r.cod_pais = 'ES' then round(100.0 * b.valor_mnac / r.pib_meur, 2) end) as valor_pct_pib,
    r.anio_base
from base b
join partidas p on p.partida = b.partida
join subsectores s on s.sector = b.sector
join {{ ref('stg_balance_paises') }} r on r.geo = b.geo and r.anio = b.anio
order by r.cod_pais, b.anio, p.orden, b.sector
