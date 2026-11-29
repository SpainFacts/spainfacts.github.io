-- Ejecución del MRR en el presupuesto del Estado por componente del Plan de Recuperación y año (IGAE,
-- suma de los programas de cada componente; el componente sale del nombre del programa, «C11.I02 ...»).
-- Los programas sin componente en el nombre (transferencias internas a organismos, instrumentos de préstamo
-- de la adenda...) van en «Sin componente identificado». Millones de euros.
with p as (
    select
        anio, max(mes) over (partition by anio) as mes,
        coalesce(componente, 'SC') as componente_cod,
        credito_definitivo, obligaciones, pagos
    from {{ source('raw_fondosue', 'fondosue_mrr_programas') }}
),
a as (
    select
        anio, mes, componente_cod,
        sum(credito_definitivo) / 1e3 as credito_definitivo_meur,
        sum(obligaciones) / 1e3 as obligaciones_meur,
        sum(pagos) / 1e3 as pagos_meur
    from p
    group by 1, 2, 3
)
select
    a.anio,
    a.mes,
    a.mes < 12 as es_parcial,
    a.componente_cod,
    coalesce(c.componente, 'Sin componente identificado') as componente,
    coalesce(c.politica_palanca, 'Sin componente identificado') as politica_palanca,
    a.credito_definitivo_meur,
    a.obligaciones_meur,
    a.pagos_meur,
    100 * a.obligaciones_meur / nullif(a.credito_definitivo_meur, 0) as ejecucion_pct,
    a.obligaciones_meur * d.factor as obligaciones_meur_real,
    sum(a.obligaciones_meur * d.factor) over (partition by a.componente_cod order by a.anio) as obligaciones_acum_meur_real,
    d.anio_base
from a
left join {{ ref('fondosue_componentes') }} c on c.componente_cod = a.componente_cod
left join {{ ref('deflactor') }} d on d.anio = a.anio
