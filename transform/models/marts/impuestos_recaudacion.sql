-- Recaudación tributaria por figura (AEAT, Informe Anual de Recaudación Tributaria, cuadro
-- 1.6: ingresos tributarios totales, antes de repartirlos con comunidades y ayuntamientos;
-- territorio de régimen común, sin País Vasco ni Navarra). Criterio de caja: lo ingresado en
-- el año, neto de devoluciones. Millones de euros corrientes, reales (euros de anio_base) y
-- euros por habitante reales (población de toda España). «Otros» = total menos las cinco
-- figuras. Los años marcados «(p)» en el cuadro son provisionales (es_provisional); la recaudación de caja del último año ya es definitiva en el informe. Antes de 2005 IRPF y Sociedades usan otra
-- clasificación de conceptos (nota (1) del cuadro).
with r as (
    select cast(anio as integer) as anio, fila, concepto, valor, informe, coalesce(provisional, false) as provisional
    from {{ source('raw_impuestos', 'impuestos_aeat_recaudacion') }}
),

primera as (
    -- primera fila de cada figura principal (las retenciones se repiten bajo IRPF y Sociedades)
    select
        case
            when concepto like 'Impuesto sobre la Renta de las Personas F%' then 'IRPF'
            when concepto = 'Impuesto sobre Sociedades' then 'Impuesto sobre Sociedades'
            when concepto = 'Impuesto sobre la Renta de No Residentes' then 'Renta de no residentes'
            when concepto like 'Impuesto sobre el Valor A%' then 'IVA'
            when concepto like 'Impuestos Especiales%' then 'Impuestos especiales'
            when concepto = 'Total Ingresos Tributarios' then 'Total'
        end as figura,
        min(fila) as fila
    from r
    group by 1
),

valores as (
    select r.anio, p.figura, r.valor, r.informe, r.provisional
    from r
    join primera p on p.fila = r.fila
    where p.figura is not null
),

otros as (
    select
        anio,
        'Otros' as figura,
        max(valor) filter (where figura = 'Total') - sum(valor) filter (where figura <> 'Total') as valor,
        max(informe) as informe,
        bool_or(provisional) as provisional
    from valores
    group by anio
),

todo as (
    select * from valores
    union all
    select * from otros
),

pob as (
    select anio, poblacion from {{ ref('poblacion_territorios') }}
    where nivel = 'pais' and sexo = 'Total'
)

select
    t.anio,
    t.figura,
    case t.figura
        when 'IRPF' then 1 when 'IVA' then 2 when 'Impuesto sobre Sociedades' then 3
        when 'Impuestos especiales' then 4 when 'Renta de no residentes' then 5
        when 'Otros' then 6 else 9
    end as orden,
    t.valor as recaudacion_meur,
    t.valor * f.factor as recaudacion_meur_real,
    t.valor * 1e6 / nullif(p.poblacion, 0) * f.factor as recaudacion_eur_hab_real,
    100 * t.valor / nullif(sum(t.valor) filter (where t.figura = 'Total') over (partition by t.anio), 0) as peso_pct,
    t.provisional as es_provisional,
    p.poblacion,
    f.anio_base,
    t.informe
from todo t
left join {{ ref('deflactor') }} f on f.anio = t.anio
left join pob p on p.anio = t.anio
