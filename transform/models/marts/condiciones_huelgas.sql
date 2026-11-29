-- Huelgas en España por año (Ministerio de Trabajo, Estadística de Huelgas y Cierres
-- Patronales, cuadro HUE-1 de los anuarios): huelgas desarrolladas, trabajadores
-- participantes y jornadas no trabajadas; cifra del anuario más reciente.
-- jornadas_por_1000_trabajadores: OIT (ILOSTAT), elaborada con la misma fuente española.
with base as (
    select
        cast(anio as integer) as anio,
        medida,
        valor,
        anuario,
        row_number() over (partition by anio, medida order by anuario desc) as orden
    from {{ source('raw_condiciones', 'condiciones_anuario_hue') }}
),

pivote as (
    select
        anio,
        max(valor) filter (where medida = 'huelgas') as huelgas,
        max(valor) filter (where medida = 'participantes') as participantes,
        max(valor) filter (where medida = 'jornadas_no_trabajadas') as jornadas_no_trabajadas,
        max(anuario) as anuario
    from base
    where orden = 1
    group by anio
)

select
    h.anio,
    cast(h.huelgas as integer) as huelgas,
    cast(round(h.participantes) as bigint) as participantes,
    cast(round(h.jornadas_no_trabajadas) as bigint) as jornadas_no_trabajadas,
    o.jornadas_por_1000_trabajadores,
    h.anio = (select max(anuario) from base) as es_avance
from pivote as h
left join {{ ref('condiciones_huelgas_paises') }} as o
    on o.cod_pais = 'ES' and o.anio = h.anio
