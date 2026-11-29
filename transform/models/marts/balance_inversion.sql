-- Inversión pública bruta, desgaste del capital e inversión neta de las administraciones públicas
-- (S13) por país y año, y la inversión neta ACUMULADA desde 2008 (elaboración propia).
--   inversion_neta = formación bruta de capital fijo (P51G) - consumo de capital fijo (P51C),
--     de Eurostat gov_10a_main.
--   inversion_neta_acum_2008_meur_real: suma, desde 2008 hasta el año de la fila, de la
--     inversión neta de cada año pasada a euros constantes de anio_base. Positiva: desde 2008 se
--     ha invertido más de lo que se ha desgastado; negativa: el capital público ha menguado.
--   inversion_neta_acum_2008_eur_hab_real: esa suma dividida por la población del año de la fila.
--   inversion_neta_acum_2008_pct_pib: esa suma en % del PIB del año de la fila (en euros
--     constantes los dos).
-- Solo se acumula si el país tiene dato de todos los años desde 2008.
with ancho as (
    select anio, geo,
        max(case when partida = 'P51G' and unidad = 'MIO_EUR' then valor end) as fbcf_meur,
        max(case when partida = 'P51C' and unidad = 'MIO_EUR' then valor end) as ccf_meur
    from {{ source('raw_balance', 'balance_eurostat_cuenta') }}
    where partida in ('P51G', 'P51C') and valor is not null
    group by 1, 2
),

con_ref as (
    select
        a.anio, r.cod_pais, r.pais, r.es_ue, r.es_agregado, r.anio_base, r.poblacion, r.pib_meur, r.factor,
        a.fbcf_meur, a.ccf_meur, a.fbcf_meur - a.ccf_meur as neta_meur
    from ancho a
    join {{ ref('stg_balance_paises') }} r on r.geo = a.geo and r.anio = a.anio
    where a.fbcf_meur is not null and a.ccf_meur is not null
),

acumulado as (
    select *,
        case when anio >= 2008 then
            sum(neta_meur * factor) over (partition by cod_pais, anio >= 2008 order by anio
                rows between unbounded preceding and current row)
        end as acum_real,
        case when anio >= 2008 then
            count(neta_meur * factor) over (partition by cod_pais, anio >= 2008 order by anio
                rows between unbounded preceding and current row)
        end as anios_acum
    from con_ref
)

select
    anio,
    cod_pais,
    pais,
    es_ue,
    es_agregado,
    fbcf_meur,
    ccf_meur,
    neta_meur as inversion_neta_meur,
    round(100.0 * fbcf_meur / pib_meur, 2) as fbcf_pct_pib,
    round(100.0 * ccf_meur / pib_meur, 2) as ccf_pct_pib,
    round(100.0 * neta_meur / pib_meur, 2) as inversion_neta_pct_pib,
    round(fbcf_meur * factor * 1e6 / poblacion, 0) as fbcf_eur_hab_real,
    round(ccf_meur * factor * 1e6 / poblacion, 0) as ccf_eur_hab_real,
    round(neta_meur * factor * 1e6 / poblacion, 0) as inversion_neta_eur_hab_real,
    case when anios_acum = anio - 2007 then round(acum_real, 0) end as inversion_neta_acum_2008_meur_real,
    case when anios_acum = anio - 2007 then round(acum_real * 1e6 / poblacion, 0) end as inversion_neta_acum_2008_eur_hab_real,
    case when anios_acum = anio - 2007 then round(100.0 * acum_real / (pib_meur * factor), 2) end as inversion_neta_acum_2008_pct_pib,
    anio_base
from acumulado
order by cod_pais, anio
