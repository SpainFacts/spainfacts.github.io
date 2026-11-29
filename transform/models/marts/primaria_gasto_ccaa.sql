-- Gasto sanitario público de las comunidades autónomas en atención primaria y en farmacia
-- (recetas), por comunidad y año desde 2002, y el total del sector Comunidades Autónomas
-- (cod_ccaa '00', suma de las 17; Ceuta y Melilla no están porque su sanidad la gestiona el
-- INGESA, Administración Central). Fuente: Ministerio de Sanidad, Estadística de Gasto
-- Sanitario Público (EGSP), clasificación funcional del gasto consolidado de cada comunidad
-- (tablas 3.4.01-3.4.17, miles de euros). Los dos últimos años son provisionales.
--   gasto_ap_*        «servicios primarios de salud» (centros de salud, consultorios, sus
--                     profesionales y la atención continuada de AP)
--   gasto_farmacia_*  «farmacia»: recetas dispensadas en oficinas de farmacia
--   ap_pct, farmacia_pct, hospital_pct  peso en el gasto sanitario público de la comunidad.
-- Por habitante con la población del padrón (INE); en euros constantes del año base del
-- deflactor (IPC general del INE): real = nominal × factor.
with g as (
    select
        cod_ccaa, cast(anio as integer) as anio, bool_or(provisional) as provisional,
        sum(miles_eur) filter (where concepto = 'Servicios primarios de salud') / 1000 as gasto_ap_meur,
        sum(miles_eur) filter (where concepto = 'Farmacia') / 1000 as gasto_farmacia_meur,
        sum(miles_eur) filter (where concepto = 'Servicios hospitalarios y especializados') / 1000 as gasto_hospital_meur,
        sum(miles_eur) filter (where concepto = 'Total') / 1000 as gasto_total_meur
    from {{ source('raw_primaria', 'primaria_egsp_funcional') }}
    where cod_ccaa is not null
    group by 1, 2
),

con_total as (
    select * from g
    union all
    select '00', anio, bool_or(provisional), sum(gasto_ap_meur), sum(gasto_farmacia_meur),
           sum(gasto_hospital_meur), sum(gasto_total_meur)
    from g
    group by anio
),

pob as (
    select cod, cast(anio as integer) as anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'ccaa' and sexo = 'Total'
),

pob_todas as (
    select * from pob
    union all
    -- población de las 17 comunidades (sin Ceuta y Melilla) para el total del sector
    select '00', anio, sum(poblacion) from pob where cod not in ('18', '19') group by anio
)

select
    c.cod_ccaa,
    case when c.cod_ccaa = '00' then 'Comunidades autónomas (total)' else t.nombre end as ccaa,
    c.anio,
    c.provisional,
    c.gasto_ap_meur,
    c.gasto_farmacia_meur,
    c.gasto_total_meur,
    c.gasto_ap_meur * d.factor as gasto_ap_meur_real,
    1e6 * c.gasto_ap_meur / p.poblacion as gasto_ap_eur_hab,
    1e6 * c.gasto_ap_meur / p.poblacion * d.factor as gasto_ap_eur_hab_real,
    1e6 * c.gasto_farmacia_meur / p.poblacion * d.factor as gasto_farmacia_eur_hab_real,
    1e6 * c.gasto_hospital_meur / p.poblacion * d.factor as gasto_hospital_eur_hab_real,
    1e6 * c.gasto_total_meur / p.poblacion * d.factor as gasto_total_eur_hab_real,
    100 * c.gasto_ap_meur / c.gasto_total_meur as ap_pct,
    100 * c.gasto_farmacia_meur / c.gasto_total_meur as farmacia_pct,
    100 * c.gasto_hospital_meur / c.gasto_total_meur as hospital_pct,
    p.poblacion,
    d.anio_base
from con_total c
left join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = c.cod_ccaa
left join pob_todas p on p.cod = c.cod_ccaa and p.anio = c.anio
left join {{ ref('deflactor') }} d on d.anio = c.anio
order by c.anio, c.cod_ccaa
