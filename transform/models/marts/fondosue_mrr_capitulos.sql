-- Ejecución del MRR en el presupuesto del Estado por capítulo económico y año (IGAE, hoja MRR 01),
-- sin las filas de subtotales. Millones de euros.
with c as (
    select
        anio, mes,
        cast(regexp_extract(trim(capitulo), '^(\d)\.', 1) as integer) as capitulo_cod,
        trim(regexp_replace(trim(capitulo), '^\d\.\s*', '')) as capitulo_fuente,
        credito_definitivo, obligaciones, pagos
    from {{ source('raw_fondosue', 'fondosue_mrr_capitulos') }}
    where regexp_matches(trim(capitulo), '^\d\.')
)
select
    c.anio,
    c.mes,
    c.mes < 12 as es_parcial,
    c.capitulo_cod,
    case c.capitulo_cod
        when 1 then 'Gastos de personal'
        when 2 then 'Gastos corrientes en bienes y servicios'
        when 3 then 'Gastos financieros'
        when 4 then 'Transferencias corrientes'
        when 5 then 'Fondo de contingencia'
        when 6 then 'Inversiones reales'
        when 7 then 'Transferencias de capital'
        when 8 then 'Activos financieros (préstamos y capital)'
        when 9 then 'Pasivos financieros'
    end as capitulo,
    c.credito_definitivo / 1e3 as credito_definitivo_meur,
    c.obligaciones / 1e3 as obligaciones_meur,
    c.pagos / 1e3 as pagos_meur,
    100 * c.obligaciones / nullif(c.credito_definitivo, 0) as ejecucion_pct,
    c.obligaciones / 1e3 * d.factor as obligaciones_meur_real,
    d.anio_base
from c
left join {{ ref('deflactor') }} d on d.anio = c.anio
