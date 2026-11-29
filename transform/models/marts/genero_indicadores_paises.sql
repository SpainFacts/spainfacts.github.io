-- Indicadores de igualdad entre mujeres y hombres por país y año (Eurostat y EIGE).
-- Dos tipos de fila:
--   * por sexo: mujeres_pct y hombres_pct (tasa de empleo 20-64, paro 15-74,
--     parcialidad, parcialidad por cuidados, inactividad por cuidados);
--     brecha_pp = hombres_pct − mujeres_pct (puntos).
--   * cuota de mujeres: mujeres_pct es el % de mujeres en el grupo (parlamento,
--     gobierno, consejos de las grandes cotizadas, alcaldías, concejos, titulados
--     en ciencias, matemáticas, informática e ingenierías); hombres_pct va vacío.
-- Fuentes: Eurostat lfsi_emp_a, une_rt_a, lfsa_eppga, lfsa_epgar, lfsa_igar,
-- sdg_05_50, educ_uoe_grad02; EIGE Gender Statistics Database wmid_comp y
-- wmid_locpol. Las series del EIGE son semestrales (B1, B2) o anuales: se toma
-- la última ola de cada año.
with eu as (
    select * from {{ source('raw_genero', 'genero_eurostat') }}
),
por_sexo as (
    select
        case dataset
            when 'lfsi_emp_a' then 'empleo'
            when 'une_rt_a' then 'paro'
            when 'lfsa_eppga' then 'parcialidad'
            when 'lfsa_epgar' then 'parcialidad_cuidados'
            when 'lfsa_igar' then 'inactividad_cuidados'
        end as indicador,
        geo,
        anio,
        max(case when sexo = 'F' then valor end) as mujeres_pct,
        max(case when sexo = 'M' then valor end) as hombres_pct,
        max(case when sexo = 'T' then valor end) as total_pct
    from eu
    where dataset in ('lfsi_emp_a', 'une_rt_a', 'lfsa_eppga', 'lfsa_epgar', 'lfsa_igar')
    group by 1, 2, 3
),
cuota_eurostat as (
    select
        case categoria when 'PARL_NAT' then 'parlamento' else 'gobierno' end as indicador,
        geo, anio, valor as mujeres_pct
    from eu
    where dataset = 'sdg_05_50'
),
stem as (
    select
        'titulados_stem' as indicador,
        geo, anio,
        100.0 * sum(case when sexo = 'F' then valor end) / nullif(sum(case when sexo = 'T' then valor end), 0) as mujeres_pct
    from eu
    where dataset = 'educ_uoe_grad02' and categoria in ('F05', 'F06', 'F07')
    group by 2, 3
    having count(distinct categoria || sexo) = 6
),
stem_total as (
    select
        'titulados_total' as indicador,
        geo, anio,
        100.0 * max(case when sexo = 'F' then valor end) / nullif(max(case when sexo = 'T' then valor end), 0) as mujeres_pct
    from eu
    where dataset = 'educ_uoe_grad02' and categoria = 'TOTAL'
    group by 2, 3
),
eige as (
    select
        case cargo
            when 'MEMB_BRD' then 'consejos'
            when 'PRES_BRD' then 'presidencias_consejos'
            when 'CEO' then 'consejeros_delegados'
            when 'PRES_CNCL' then 'alcaldias'
            when 'MEMB_CNCL' then 'concejos'
        end as indicador,
        geo, anio, valor as mujeres_pct,
        row_number() over (partition by dataset, cargo, geo, anio order by periodo desc) as rn
    from {{ source('raw_genero', 'genero_eige') }}
    where dataset in ('wmid_comp', 'wmid_locpol')
),
todo as (
    select indicador, geo, anio, mujeres_pct, hombres_pct, total_pct from por_sexo
    union all
    select indicador, geo, anio, mujeres_pct, null, null from cuota_eurostat
    union all
    select indicador, geo, anio, mujeres_pct, null, null from stem
    union all
    select indicador, geo, anio, mujeres_pct, null, null from stem_total
    union all
    select indicador, geo, anio, mujeres_pct, null, null from eige where rn = 1
),
nombres as (
    select * from (values
        ('empleo', 'Tasa de empleo de 20 a 64 años', 'por_sexo', 1),
        ('paro', 'Tasa de paro de 15 a 74 años', 'por_sexo', 2),
        ('parcialidad', 'Ocupados a tiempo parcial (15 a 64 años)', 'por_sexo', 3),
        ('parcialidad_cuidados', 'Ocupados a tiempo parcial por cuidar de niños, mayores o dependientes (% de los ocupados a tiempo parcial)', 'por_sexo', 4),
        ('inactividad_cuidados', 'Inactivos por cuidar de niños, mayores o dependientes (% de la población de 15 a 64 años)', 'por_sexo', 5),
        ('parlamento', 'Mujeres en el parlamento nacional', 'cuota', 10),
        ('gobierno', 'Mujeres en el gobierno nacional', 'cuota', 11),
        ('consejos', 'Mujeres en los consejos de administración de las mayores cotizadas', 'cuota', 12),
        ('presidencias_consejos', 'Presidentas de consejos de las mayores cotizadas', 'cuota', 13),
        ('consejeros_delegados', 'Consejeras delegadas de las mayores cotizadas', 'cuota', 14),
        ('alcaldias', 'Alcaldesas', 'cuota', 15),
        ('concejos', 'Concejalas', 'cuota', 16),
        ('titulados_stem', 'Mujeres entre los titulados superiores en ciencias, matemáticas, informática e ingenierías', 'cuota', 20),
        ('titulados_total', 'Mujeres entre todos los titulados superiores', 'cuota', 21)
    ) as t(indicador, indicador_nombre, tipo, orden)
)
select
    t.indicador,
    n.indicador_nombre,
    n.tipo,
    n.orden,
    coalesce(p.cod_pais, t.geo) as cod_pais,
    coalesce(p.pais, t.geo) as pais,
    coalesce(p.es_ue, false) as es_ue,
    cast(t.anio as integer) as anio,
    t.mujeres_pct,
    t.hombres_pct,
    t.total_pct,
    t.hombres_pct - t.mujeres_pct as brecha_pp
from todo t
join nombres n on n.indicador = t.indicador
left join {{ ref('paises_iso') }} p on p.eurostat = t.geo
where t.mujeres_pct is not null
