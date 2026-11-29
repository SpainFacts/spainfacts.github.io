-- Composición de cada corporación municipal (mandato 2023-2027): concejales por familia
-- política y por sexo, con una fila familia = 'Total' por municipio.
--   mujeres_pct  mujeres / concejales con sexo conocido, en %
--   cuota_pct    concejales de la familia / concejales del municipio, en %
-- El sexo solo se conoce en las filas que vienen de Interior o del registro; la fila de
-- un alcalde añadido desde alcaldes_actuales (sin electo) no lo trae (sexo_desconocido).
with c as (
    select * from {{ ref('concejales_actuales') }}
),

por_familia as (
    select
        cod_mun, municipio, cod_prov, provincia, cod_ccaa, ccaa,
        familia,
        any_value(siglas_familia) as siglas_familia,
        count(*) as concejales,
        count(*) filter (where sexo = 'Mujer') as mujeres,
        count(*) filter (where sexo = 'Hombre') as hombres,
        count(*) filter (where sexo is null) as sexo_desconocido,
        bool_or(es_alcalde) as tiene_alcaldia
    from c
    group by cod_mun, municipio, cod_prov, provincia, cod_ccaa, ccaa, familia
),

total as (
    select
        cod_mun, municipio, cod_prov, provincia, cod_ccaa, ccaa,
        'Total' as familia,
        'Total' as siglas_familia,
        count(*) as concejales,
        count(*) filter (where sexo = 'Mujer') as mujeres,
        count(*) filter (where sexo = 'Hombre') as hombres,
        count(*) filter (where sexo is null) as sexo_desconocido,
        true as tiene_alcaldia
    from c
    group by cod_mun, municipio, cod_prov, provincia, cod_ccaa, ccaa
),

unido as (
    select * from por_familia
    union all
    select * from total
)

select
    u.*,
    round(100.0 * mujeres / nullif(mujeres + hombres, 0), 1) as mujeres_pct,
    round(100.0 * concejales / sum(case when familia <> 'Total' then concejales end) over (partition by cod_mun), 1) as cuota_pct
from unido u
