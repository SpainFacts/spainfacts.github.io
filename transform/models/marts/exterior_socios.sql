-- Comercio de bienes de España por país socio y año (Eurostat Comext DS-045409).
-- Exportaciones, importaciones y saldo bilateral en millones de euros corrientes y
-- constantes (deflactor IPC de España), y cuota de cada socio en el total de España.
-- Los códigos de Comext que no están en paises_iso (territorios pequeños, aguas
-- internacionales, avituallamiento, «no especificados») se agrupan en una sola fila
-- 'ZZ' «Otros territorios y no especificados»; Taiwán, Serbia (XS), Ceuta y Melilla y las
-- Malvinas se nombran con el seed exterior_paises_extra.
with base as (
    select
        s.anio,
        coalesce(x.cod_pais, p.cod_pais, 'ZZ') as cod_pais,
        sum(case when s.flujo = 'exportacion' then s.valor_eur else 0 end) / 1e6 as exportaciones_meur,
        sum(case when s.flujo = 'importacion' then s.valor_eur else 0 end) / 1e6 as importaciones_meur
    from {{ source('raw_exterior', 'exterior_comext_socios') }} s
    left join {{ ref('exterior_paises_extra') }} x on x.codigo_fuente = s.partner
    left join {{ ref('paises_iso') }} p on p.cod_pais = s.partner and not p.es_agregado
    group by 1, 2
),

totales as (
    select anio, sum(exportaciones_meur) as exp_total, sum(importaciones_meur) as imp_total
    from base group by 1
)

select
    b.anio,
    b.cod_pais,
    coalesce(p.pais, x.pais, 'Otros territorios y no especificados') as pais,
    coalesce(p.es_ue, false) as es_ue,
    b.exportaciones_meur,
    b.importaciones_meur,
    b.exportaciones_meur - b.importaciones_meur as saldo_meur,
    b.exportaciones_meur * d.factor as exportaciones_meur_real,
    b.importaciones_meur * d.factor as importaciones_meur_real,
    (b.exportaciones_meur - b.importaciones_meur) * d.factor as saldo_meur_real,
    100 * b.exportaciones_meur / nullif(t.exp_total, 0) as cuota_export_pct,
    100 * b.importaciones_meur / nullif(t.imp_total, 0) as cuota_import_pct,
    d.anio_base
from base b
join totales t using (anio)
left join {{ ref('paises_iso') }} p on p.cod_pais = b.cod_pais
left join (select distinct cod_pais, pais from {{ ref('exterior_paises_extra') }}) x on x.cod_pais = b.cod_pais
left join {{ ref('deflactor') }} d on d.anio = b.anio
order by b.anio, b.exportaciones_meur desc
