-- Comercio de bienes de España por capítulo del Sistema Armonizado (2 cifras) y año
-- (Eurostat Comext DS-045409). Total = dentro de la UE + fuera de la UE.
-- Millones de euros corrientes y constantes (deflactor IPC de España), saldo, peso de
-- cada capítulo en el total y parte vendida fuera de la UE. Nombres de los capítulos
-- en castellano del seed exterior_capitulos_sa (Eurostat solo los da en inglés).
with base as (
    select
        anio,
        capitulo,
        sum(case when flujo = 'exportacion' then valor_eur else 0 end) / 1e6 as exportaciones_meur,
        sum(case when flujo = 'importacion' then valor_eur else 0 end) / 1e6 as importaciones_meur,
        sum(case when flujo = 'exportacion' and zona = 'extra_ue' then valor_eur else 0 end) / 1e6 as exportaciones_extra_ue_meur
    from {{ source('raw_exterior', 'exterior_comext_capitulos') }}
    group by 1, 2
),

totales as (
    select anio, sum(exportaciones_meur) as exp_total, sum(importaciones_meur) as imp_total
    from base group by 1
)

select
    b.anio,
    b.capitulo,
    c.capitulo_nombre,
    c.seccion,
    c.es_energia,
    b.exportaciones_meur,
    b.importaciones_meur,
    b.exportaciones_meur - b.importaciones_meur as saldo_meur,
    b.exportaciones_meur * d.factor as exportaciones_meur_real,
    b.importaciones_meur * d.factor as importaciones_meur_real,
    (b.exportaciones_meur - b.importaciones_meur) * d.factor as saldo_meur_real,
    100 * b.exportaciones_meur / nullif(t.exp_total, 0) as cuota_export_pct,
    100 * b.importaciones_meur / nullif(t.imp_total, 0) as cuota_import_pct,
    100 * b.exportaciones_extra_ue_meur / nullif(b.exportaciones_meur, 0) as export_fuera_ue_pct,
    d.anio_base
from base b
join totales t using (anio)
join {{ ref('exterior_capitulos_sa') }} c on c.capitulo = b.capitulo
left join {{ ref('deflactor') }} d on d.anio = b.anio
order by b.anio, b.capitulo
