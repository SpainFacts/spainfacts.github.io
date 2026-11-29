-- Tiempo de trabajo por trabajador y mes por comunidad (INE, Encuesta Trimestral de Coste
-- Laboral, tabla 6063; ambas jornadas; industria, construcción y servicios): media anual de
-- los trimestres publicados. es_parcial marca el año en curso con menos de 4 trimestres.
with e as (
    select
        n.cod_ccaa as cod,
        case when n.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
        cast(r.anio as integer) as anio,
        r.trimestre,
        r.medida,
        r.valor
    from {{ source('raw_condiciones', 'condiciones_ine_etcl') }} as r
    inner join {{ ref('ine_ccaa_nombres') }} as n on n.nombre_ine = r.territorio
)

select
    e.nivel,
    e.cod,
    t.nombre,
    e.anio,
    round(avg(e.valor) filter (where e.medida = 'horas_pactadas'), 1) as horas_pactadas_mes,
    round(avg(e.valor) filter (where e.medida = 'horas_efectivas'), 1) as horas_efectivas_mes,
    round(avg(e.valor) filter (where e.medida = 'horas_no_trabajadas'), 1) as horas_no_trabajadas_mes,
    round(avg(e.valor) filter (where e.medida = 'horas_extra'), 2) as horas_extra_mes,
    count(distinct e.trimestre) as trimestres,
    count(distinct e.trimestre) < 4 as es_parcial,
    e.nivel || '-' || e.cod || '-' || e.anio as clave
from e
inner join {{ ref('territorios') }} as t on t.nivel = e.nivel and t.cod = e.cod
group by e.nivel, e.cod, t.nombre, e.anio
