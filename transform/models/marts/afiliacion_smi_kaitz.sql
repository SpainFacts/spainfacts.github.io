-- Salario mínimo en % del salario de los trabajadores a tiempo completo (índice de Kaitz) por país
-- y año (OCDE, DSD_EARNINGS@MIN2AVE), desde 1980.
--   kaitz_mediana_pct: salario mínimo / salario mediano x 100 (la medida habitual: dice cuánto se
--     acerca el mínimo al trabajador del medio de la tabla).
--   kaitz_media_pct: salario mínimo / salario medio x 100.
-- La OCDE calcula ambos con los salarios de los asalariados a tiempo completo; no es comparable con
-- el cálculo por comunidades de afiliacion_smi_ccaa, que usa la ganancia anual de todos.
with base as (
    select
        iso3,
        cast(anio as integer) as anio,
        max(valor_pct) filter (where medida = 'MEDIAN') as kaitz_mediana_pct,
        max(valor_pct) filter (where medida = 'MEAN') as kaitz_media_pct
    from {{ source('raw_afiliacion', 'afiliacion_ocde_kaitz') }}
    group by 1, 2
)

select p.cod_pais, p.pais, b.anio, b.kaitz_mediana_pct, b.kaitz_media_pct
from base b
join {{ ref('paises_iso') }} p on p.iso3 = b.iso3
order by p.cod_pais, b.anio
