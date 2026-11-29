-- Ejecución del MRR en el presupuesto del Estado por ministerio (sección presupuestaria) y año (IGAE).
-- Los nombres de los ministerios son los de cada año (cambian con cada Gobierno). Millones de euros.
select
    anio,
    mes,
    mes < 12 as es_parcial,
    orden,
    seccion as ministerio,
    credito_definitivo / 1e3 as credito_definitivo_meur,
    comprometido / 1e3 as comprometido_meur,
    obligaciones / 1e3 as obligaciones_meur,
    pagos / 1e3 as pagos_meur,
    (credito_definitivo - obligaciones) / 1e3 as credito_sin_ejecutar_meur,
    100 * obligaciones / nullif(credito_definitivo, 0) as ejecucion_pct,
    100 * pagos / nullif(obligaciones, 0) as pagado_sobre_obligaciones_pct,
    obligaciones / 1e3 * d.factor as obligaciones_meur_real,
    d.anio_base
from {{ source('raw_fondosue', 'fondosue_mrr_secciones') }} s
left join {{ ref('deflactor') }} d using (anio)
