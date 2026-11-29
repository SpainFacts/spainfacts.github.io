-- Justicia penal comparada en Europa por país y año (Eurostat).
--   presos: personas en prisión (crim_pris_cap PRIS_ACT_CAP; antes de 2008, crim_pris_pop);
--     presos_por_100k_hab: el de Eurostat desde 2008; antes, calculado con poblacion_paises.
--   plazas: capacidad oficial de las prisiones (PRIS_OFF_CAP); ocupacion_pct = presos / plazas.
--   presos_extranjeros_pct (crim_pris_ctz), presos_mujeres_pct y presos_menores_pct (crim_pris_age).
--   jueces, policias y personal_prisiones (crim_just_job, total de ambos sexos) por 100.000 hab.
--   homicidios_por_100k_hab y delitos_cesta_por_100k_hab: delitos registrados por la policía
--     (crim_off_cat). La cesta suma homicidio intencionado (ICCS0101), robo con violencia
--     (ICCS0401), robo con fuerza en inmuebles (ICCS0501) y hurto (ICCS0502), y solo se da si el
--     país informa de las cuatro.
-- Elaboración propia: presos_por_100_delitos = presos / delitos de la cesta * 100 (la «paradoja
-- presos/delitos»; método en docs/elaboracion-propia/justicia.md).
with e as (
    select dataset, indicador, unidad, geo, cast(anio as integer) as anio, valor
    from {{ source('raw_justicia', 'justicia_eurostat') }}
),

ancho as (
    select
        geo, anio,
        max(valor) filter (where dataset = 'crim_pris_cap' and indicador = 'PRIS_ACT_CAP' and unidad = 'NR') as presos,
        max(valor) filter (where dataset = 'crim_pris_cap' and indicador = 'PRIS_ACT_CAP' and unidad = 'P_HTHAB') as presos_100k,
        max(valor) filter (where dataset = 'crim_pris_pop' and unidad = 'NR') as presos_antiguo,
        max(valor) filter (where dataset = 'crim_pris_cap' and indicador = 'PRIS_OFF_CAP' and unidad = 'NR') as plazas,
        max(valor) filter (where dataset = 'crim_pris_cap' and indicador = 'PRIS_OFF_CAP' and unidad = 'P_HTHAB') as plazas_100k,
        max(valor) filter (where dataset = 'crim_pris_ctz' and indicador = 'FOR' and unidad = 'NR') as presos_extranjeros,
        max(valor) filter (where dataset = 'crim_pris_ctz' and indicador = 'TOTAL' and unidad = 'NR') as presos_ctz_total,
        max(valor) filter (where dataset = 'crim_pris_age' and indicador = 'TOTAL_F' and unidad = 'NR') as presas,
        max(valor) filter (where dataset = 'crim_pris_age' and indicador = 'TOTAL_T' and unidad = 'NR') as presos_age_total,
        max(valor) filter (where dataset = 'crim_pris_age' and indicador = 'JUVENILE_T' and unidad = 'NR') as presos_menores,
        max(valor) filter (where dataset = 'crim_just_job' and indicador = 'OC2612A_T' and unidad = 'NR') as jueces,
        max(valor) filter (where dataset = 'crim_just_job' and indicador = 'OC2612A_T' and unidad = 'P_HTHAB') as jueces_100k,
        max(valor) filter (where dataset = 'crim_just_job' and indicador = 'OC5412_T' and unidad = 'NR') as policias,
        max(valor) filter (where dataset = 'crim_just_job' and indicador = 'OC5412_T' and unidad = 'P_HTHAB') as policias_100k,
        max(valor) filter (where dataset = 'crim_just_job' and indicador = 'PRISA_T' and unidad = 'P_HTHAB') as personal_prisiones_100k,
        max(valor) filter (where dataset = 'crim_off_cat' and indicador = 'ICCS0101' and unidad = 'P_HTHAB') as homicidios_100k,
        max(valor) filter (where dataset = 'crim_off_cat' and indicador = 'ICCS0401' and unidad = 'P_HTHAB') as robos_100k,
        max(valor) filter (where dataset = 'crim_off_cat' and indicador = 'ICCS0501' and unidad = 'P_HTHAB') as robos_fuerza_100k,
        max(valor) filter (where dataset = 'crim_off_cat' and indicador = 'ICCS0502' and unidad = 'P_HTHAB') as hurtos_100k,
        sum(valor) filter (where dataset = 'crim_off_cat' and indicador in ('ICCS0101', 'ICCS0401', 'ICCS0501', 'ICCS0502') and unidad = 'NR') as delitos_cesta,
        count(*) filter (where dataset = 'crim_off_cat' and indicador in ('ICCS0101', 'ICCS0401', 'ICCS0501', 'ICCS0502') and unidad = 'NR') as n_cesta
    from e
    group by 1, 2
),

paises as (
    select cod_pais, eurostat, pais, es_ue from {{ ref('paises_iso') }}
)

select
    p.cod_pais,
    p.pais,
    a.anio,
    coalesce(p.es_ue, false) as es_ue,
    cast(coalesce(a.presos, a.presos_antiguo) as bigint) as presos,
    coalesce(a.presos_100k, 100000.0 * a.presos_antiguo / pp.poblacion) as presos_por_100k_hab,
    cast(a.plazas as bigint) as plazas,
    a.plazas_100k as plazas_por_100k_hab,
    100.0 * a.presos / nullif(a.plazas, 0) as ocupacion_pct,
    100.0 * a.presos_extranjeros / nullif(a.presos_ctz_total, 0) as presos_extranjeros_pct,
    100.0 * a.presas / nullif(a.presos_age_total, 0) as presos_mujeres_pct,
    100.0 * a.presos_menores / nullif(a.presos_age_total, 0) as presos_menores_pct,
    cast(a.jueces as bigint) as jueces,
    a.jueces_100k as jueces_por_100k_hab,
    cast(a.policias as bigint) as policias,
    a.policias_100k as policias_por_100k_hab,
    a.personal_prisiones_100k as personal_prisiones_por_100k_hab,
    a.homicidios_100k as homicidios_por_100k_hab,
    case when a.n_cesta = 4 then a.homicidios_100k + a.robos_100k + a.robos_fuerza_100k + a.hurtos_100k end as delitos_cesta_por_100k_hab,
    case when a.n_cesta = 4 and a.delitos_cesta > 0 then 100.0 * a.presos / a.delitos_cesta end as presos_por_100_delitos
from ancho a
join paises p on p.eurostat = a.geo
left join {{ ref('poblacion_paises') }} pp on pp.cod_pais = p.cod_pais and pp.anio = a.anio
where coalesce(a.presos, a.presos_antiguo, a.jueces, a.policias, a.homicidios_100k) is not null
order by p.cod_pais, a.anio
