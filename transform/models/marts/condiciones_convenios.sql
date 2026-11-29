-- Convenios colectivos con efectos económicos en cada año (Ministerio de Trabajo,
-- Estadística de Convenios Colectivos, anuarios: CCT-1 hasta 2012, CCT-5 desde 2013),
-- frente a la inflación media anual (IPC del INE, mother.deflactor).
-- Elaboración propia: ganancia_real_pct = (1 + subida) / (1 + IPC) - 1 e
-- indice_poder_compra (2008 = 100), producto acumulado de esas ganancias desde 2009.
-- La subida usada es la revisada (con la cláusula de garantía aplicada) y, si falta, la pactada.
-- Los anuarios de 2002-2006 dan empresas y trabajadores en miles: se pasan a unidades.
with base as (
    select
        cast(anio as integer) as anio,
        medida,
        valor,
        provisional,
        anuario,
        row_number() over (partition by anio, medida order by anuario desc) as orden
    from {{ source('raw_condiciones', 'condiciones_anuario_cct') }}
),

pivote as (
    select
        anio,
        max(valor) filter (where medida = 'convenios') as convenios,
        max(case when valor < 100000 then valor * 1000 else valor end)
            filter (where medida = 'empresas') as empresas,
        max(case when valor < 100000 then valor * 1000 else valor end)
            filter (where medida = 'trabajadores') as trabajadores,
        max(valor) filter (where medida = 'variacion_pactada') as variacion_pactada_pct,
        max(valor) filter (where medida = 'variacion_revisada') as variacion_revisada_pct,
        max(valor) filter (where medida = 'jornada_media') as jornada_media_horas,
        bool_or(coalesce(provisional, false)) filter (where medida = 'trabajadores') as es_provisional
    from base
    where orden = 1
    group by anio
),

ipc as (
    select
        anio,
        meses,
        100 * (ipc_medio / lag(ipc_medio) over (order by anio) - 1) as ipc_variacion_pct
    from {{ ref('deflactor') }}
),

ganancia as (
    select
        c.*,
        coalesce(c.variacion_revisada_pct, c.variacion_pactada_pct) as variacion_salarial_pct,
        i.ipc_variacion_pct,
        100 * (
            (1 + coalesce(c.variacion_revisada_pct, c.variacion_pactada_pct) / 100)
            / (1 + i.ipc_variacion_pct / 100) - 1
        ) as ganancia_real_pct
    from pivote as c
    left join ipc as i on i.anio = c.anio and i.meses = 12
)

select
    anio,
    cast(convenios as integer) as convenios,
    cast(round(empresas) as bigint) as empresas,
    cast(round(trabajadores) as bigint) as trabajadores,
    round(variacion_pactada_pct, 2) as variacion_pactada_pct,
    round(variacion_revisada_pct, 2) as variacion_revisada_pct,
    round(variacion_salarial_pct, 2) as variacion_salarial_pct,
    round(ipc_variacion_pct, 2) as ipc_variacion_pct,
    round(ganancia_real_pct, 2) as ganancia_real_pct,
    case when anio >= 2008 then round(100 * exp(sum(
        case when anio > 2008 then ln(1 + ganancia_real_pct / 100) else 0 end
    ) over (order by anio)), 1) end as indice_poder_compra,
    round(jornada_media_horas, 1) as jornada_media_horas,
    es_provisional
from ganancia
