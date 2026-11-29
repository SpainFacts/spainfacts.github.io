-- Elaboración propia: qué parte de las declaraciones, de los rendimientos y de la cuota del
-- IRPF corresponde a cada grupo de renta, a partir de los deciles y cuantiles altos de la AEAT
-- (impuestos_irpf_deciles). Grupos: 50 % inferior (deciles 1-5), 40 % intermedio (6-9),
-- 10 % superior (decil 10), 1 %, 0,1 % y 0,01 % superior (cuantiles P99, P999 y P9999).
-- Los tres últimos están dentro del 10 % superior: los grupos no se suman entre sí.
-- Ver docs/elaboracion-propia/impuestos.md.
with d as (
    select * from {{ ref('impuestos_irpf_deciles') }}
),

grupos as (
    select
        anio, nivel, cod, nombre, anio_base,
        case
            when orden between 1 and 5 then '50 % inferior'
            when orden between 6 and 9 then '40 % intermedio'
            when orden = 10 then '10 % superior'
            when orden = 11 then '1 % superior'
            when orden = 12 then '0,1 % superior'
            when orden = 13 then '0,01 % superior'
        end as grupo,
        case
            when orden between 1 and 5 then 1
            when orden between 6 and 9 then 2
            else orden - 7
        end as orden,
        declarantes,
        rendimientos_meur,
        cuota_meur,
        declarantes_pct,
        rendimientos_pct,
        cuota_pct,
        cuota_media_eur_real
    from d
)

select
    anio,
    nivel,
    cod,
    nombre,
    grupo,
    orden,
    sum(declarantes) as declarantes,
    sum(declarantes_pct) as declarantes_pct,
    sum(rendimientos_pct) as rendimientos_pct,
    sum(cuota_pct) as cuota_pct,
    100 * sum(cuota_meur) / nullif(sum(rendimientos_meur), 0) as tipo_medio_pct,
    sum(cuota_media_eur_real * declarantes) / nullif(sum(declarantes), 0) as cuota_media_eur_real,
    max(anio_base) as anio_base
from grupos
group by anio, nivel, cod, nombre, grupo, orden
