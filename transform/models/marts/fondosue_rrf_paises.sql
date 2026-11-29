-- Mecanismo de Recuperación y Resiliencia (MRR) en contabilidad nacional por país y año (Eurostat):
-- fondos recibidos de la Comisión (gov_rrf_fa, F2R_F4R, operaciones netas) y gasto público financiado
-- con ellos (gov_rrf_use, TOTAL), por instrumento. La asignación se estima a partir de los porcentajes
-- sobre la asignación que publica Eurostat (redondeados a un decimal): suma de millones / suma de %.
with r as (
    select
        anio,
        case geo when 'EL' then 'GR' else geo end as cod_pais,
        fin_typ as instrumento_cod,
        tabla, unit, sum(valor) as valor
    from {{ source('raw_fondosue', 'fondosue_rrf') }}
    where (tabla = 'gov_rrf_fa' and na_item = 'F2R_F4R') or (tabla = 'gov_rrf_use' and na_item = 'TOTAL')
    group by all
),
p as (
    select
        anio, cod_pais, instrumento_cod,
        sum(valor) filter (where tabla = 'gov_rrf_fa' and unit = 'MIO_EUR') as recibido_meur,
        sum(valor) filter (where tabla = 'gov_rrf_fa' and unit = 'PC_GDP') as recibido_pct_pib,
        sum(valor) filter (where tabla = 'gov_rrf_fa' and unit = 'PC_ALLOC') as recibido_pct_asignacion,
        sum(valor) filter (where tabla = 'gov_rrf_use' and unit = 'MIO_EUR') as gastado_meur,
        sum(valor) filter (where tabla = 'gov_rrf_use' and unit = 'PC_GDP') as gastado_pct_pib,
        sum(valor) filter (where tabla = 'gov_rrf_use' and unit = 'PC_ALLOC') as gastado_pct_asignacion
    from r
    group by 1, 2, 3
),
asig as (
    select cod_pais, instrumento_cod,
        case when sum(recibido_pct_asignacion) >= 5
             then 100 * sum(recibido_meur) / sum(recibido_pct_asignacion) end as asignacion_estimada_meur
    from p
    group by 1, 2
),
pob_ult as (
    select cod_pais, max(anio) as anio_max from {{ ref('poblacion_paises') }} group by 1
),
d_ue as (
    -- para la media de la UE, el IPCA de la UE-27
    select anio, factor, anio_base from {{ ref('deflactor_paises') }} where cod_pais = 'EU27_2020'
),
final as (
    select
        p.anio,
        p.cod_pais,
        pi.pais,
        p.instrumento_cod,
        case p.instrumento_cod when 'GRNT' then 'Subvenciones' when 'LOAN' then 'Préstamos' else 'Total' end as instrumento,
        coalesce(p.recibido_meur, 0) as recibido_meur,
        p.recibido_pct_pib,
        p.recibido_pct_asignacion,
        coalesce(p.gastado_meur, 0) as gastado_meur,
        p.gastado_pct_pib,
        p.gastado_pct_asignacion,
        a.asignacion_estimada_meur,
        coalesce(d.factor, du.factor) as factor,
        coalesce(d.anio_base, du.anio_base) as anio_base,
        pob.poblacion
    from p
    left join asig a using (cod_pais, instrumento_cod)
    left join {{ ref('paises_iso') }} pi on pi.cod_pais = p.cod_pais
    left join pob_ult u on u.cod_pais = p.cod_pais
    left join {{ ref('poblacion_paises') }} pob on pob.cod_pais = p.cod_pais and pob.anio = least(p.anio, u.anio_max)
    left join {{ ref('deflactor_paises') }} d on d.cod_pais = p.cod_pais and d.anio = p.anio
    left join d_ue du on du.anio = p.anio
)
select
    anio, cod_pais, pais, instrumento_cod, instrumento,
    recibido_meur, recibido_pct_pib, recibido_pct_asignacion,
    gastado_meur, gastado_pct_pib, gastado_pct_asignacion,
    sum(recibido_meur) over w as recibido_acum_meur,
    sum(gastado_meur) over w as gastado_acum_meur,
    sum(recibido_meur) over w - sum(gastado_meur) over w as recibido_sin_gastar_acum_meur,
    sum(recibido_pct_asignacion) over w as recibido_acum_pct_asignacion,
    sum(gastado_pct_asignacion) over w as gastado_acum_pct_asignacion,
    asignacion_estimada_meur,
    1e6 * asignacion_estimada_meur / poblacion as asignacion_estimada_eur_hab,
    1e6 * recibido_meur * factor / poblacion as recibido_eur_hab_real,
    1e6 * gastado_meur * factor / poblacion as gastado_eur_hab_real,
    sum(1e6 * recibido_meur * factor / poblacion) over w as recibido_acum_eur_hab_real,
    sum(1e6 * gastado_meur * factor / poblacion) over w as gastado_acum_eur_hab_real,
    poblacion,
    anio_base
from final
window w as (partition by cod_pais, instrumento_cod order by anio)
