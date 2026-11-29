-- Entregas a cuenta del sistema de financiación por comunidad de régimen común y
-- año (Ministerio de Hacienda), desde 2020: lo que el Estado adelanta cada año a
-- cuenta de la liquidación definitiva, que llega dos años después.
-- Por habitante: padrón del año (o el último publicado). Euros reales con
-- main.deflactor (el del año en curso usa el IPC medio de los meses publicados).
with pob as (
    select cod, cast(anio as integer) as anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where nivel = 'ccaa' and sexo = 'Total'
),

base as (
    select
        cast(e.anio as integer) as anio,
        e.cod_ccaa,
        t.nombre as ccaa,
        e.irpf_meur,
        e.iva_meur,
        e.impuestos_especiales_meur,
        e.impuestos_cedidos_meur,
        e.fondo_suficiencia_meur,
        e.fondo_garantia_meur,
        e.total_meur
    from {{ source('raw_financiacion', 'financiacion_entregas_cuenta') }} as e
    left join {{ ref('territorios') }} as t
        on t.nivel = 'ccaa' and t.cod = e.cod_ccaa
)

select
    b.*,
    p.poblacion,
    p.anio as anio_poblacion,
    1e6 * b.total_meur / p.poblacion as total_eur_hab,
    1e6 * b.total_meur * d.factor / p.poblacion as total_eur_hab_real,
    1e6 * b.impuestos_cedidos_meur * d.factor / p.poblacion as impuestos_cedidos_eur_hab_real,
    1e6 * b.fondo_garantia_meur * d.factor / p.poblacion as fondo_garantia_eur_hab_real,
    1e6 * b.fondo_suficiencia_meur * d.factor / p.poblacion as fondo_suficiencia_eur_hab_real,
    b.total_meur * d.factor as total_meur_real,
    d.anio_base,
    b.cod_ccaa || '-' || b.anio as clave
from base as b
asof left join pob as p
    on p.cod = b.cod_ccaa and p.anio <= b.anio
left join {{ ref('deflactor') }} as d
    on d.anio = b.anio
