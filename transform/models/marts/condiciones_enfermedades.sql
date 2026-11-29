-- Enfermedades profesionales (Ministerio de Trabajo, anuarios, a partir de CEPROSS de la
-- Seguridad Social): índice de incidencia por 100.000 trabajadores con la contingencia
-- cubierta por año y territorio (España y comunidades, EPR-8) y, para España, partes
-- comunicados con y sin baja (EPR-1). Cifra del anuario más reciente.
with base as (
    select
        nivel,
        cod,
        cast(anio as integer) as anio,
        medida,
        valor,
        row_number() over (partition by nivel, cod, anio, medida order by anuario desc) as orden
    from {{ source('raw_condiciones', 'condiciones_anuario_epr') }}
),

pivote as (
    select
        nivel,
        cod,
        anio,
        max(valor) filter (where medida = 'incidencia') as incidencia_por_100k,
        max(valor) filter (where medida = 'total') as partes,
        max(valor) filter (where medida = 'con_baja') as partes_con_baja,
        max(valor) filter (where medida = 'sin_baja') as partes_sin_baja
    from base
    where orden = 1
    group by nivel, cod, anio
)

select
    p.nivel,
    p.cod,
    t.nombre,
    p.anio,
    round(p.incidencia_por_100k, 1) as incidencia_por_100k,
    cast(p.partes as integer) as partes,
    cast(p.partes_con_baja as integer) as partes_con_baja,
    cast(p.partes_sin_baja as integer) as partes_sin_baja,
    p.nivel || '-' || p.cod || '-' || p.anio as clave
from pivote as p
inner join {{ ref('territorios') }} as t on t.nivel = p.nivel and t.cod = p.cod
