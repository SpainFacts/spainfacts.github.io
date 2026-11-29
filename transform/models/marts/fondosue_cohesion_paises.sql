-- Fondos de cohesión y de desarrollo rural y pesca: importe UE planificado y pagos acumulados de la UE a
-- final de cada año, por país, fondo y periodo de programación (Comisión Europea, Cohesion Open Data
-- Platform). Absorción = pagos acumulados / importe planificado. Sin fondos de Interior ni de cooperación
-- exterior ni programas Interreg (TC). La fila TOTAL suma los fondos del país.
with b as (
    select
        c.periodo,
        c.anio,
        case c.ms when 'EL' then 'GR' when 'UK' then 'GB' else c.ms end as cod_pais,
        f.fondo_cod,
        min(f.fondo) as fondo,
        min(f.grupo) as grupo,
        sum(c.planificado_eur) / 1e6 as planificado_meur,
        sum(c.pagado_eur) / 1e6 as pagado_meur
    from {{ source('raw_fondosue', 'fondosue_cohesion_paises') }} c
    join {{ ref('fondosue_fondos') }} f on f.fondo_fuente = c.fondo
    where f.grupo <> 'Excluido' and c.ms not in ('TC', 'CH', 'NO', 'IS')
    group by 1, 2, 3, 4
),
con_total as (
    select * from b
    union all
    select periodo, anio, cod_pais, 'TOTAL', 'Total', 'Total', sum(planificado_meur), sum(pagado_meur)
    from b group by 1, 2, 3
    union all
    select periodo, anio, cod_pais, 'COHESION', 'Política de cohesión (FEDER, FSE, FC, FTJ...)', 'Total',
           sum(planificado_meur), sum(pagado_meur)
    from b where grupo = 'Cohesión' group by 1, 2, 3
),
pob_ult as (
    select cod_pais, max(anio) as anio_max from {{ ref('poblacion_paises') }} group by 1
),
ultimo as (
    select periodo, max(anio) as anio_ultimo from b group by 1
)
select
    t.periodo,
    t.anio,
    t.anio = u.anio_ultimo and t.anio = (select max(anio) from b) as es_parcial,
    t.cod_pais,
    pi.pais,
    t.fondo_cod,
    t.fondo,
    t.grupo,
    t.planificado_meur,
    t.pagado_meur,
    100 * t.pagado_meur / nullif(t.planificado_meur, 0) as absorcion_pct,
    1e6 * t.planificado_meur / p.poblacion as planificado_eur_hab,
    1e6 * t.pagado_meur / p.poblacion as pagado_eur_hab
from con_total t
join ultimo u on u.periodo = t.periodo
left join {{ ref('paises_iso') }} pi on pi.cod_pais = t.cod_pais
left join pob_ult pu on pu.cod_pais = t.cod_pais
left join {{ ref('poblacion_paises') }} p on p.cod_pais = t.cod_pais and p.anio = pu.anio_max
