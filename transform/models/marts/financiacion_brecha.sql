-- ELABORACIÓN PROPIA (método en docs/elaboracion-propia/financiacion.md).
-- Distancia cada año entre la comunidad de régimen común mejor y peor
-- financiada, en euros reales por habitante ajustado, antes de cualquier
-- transferencia (capacidad tributaria) y al final del sistema (financiación
-- homogénea definitiva, con los fondos de convergencia).
with e as (
    select
        *,
        max(eur_hab_aj_real) over (partition by anio, etapa_orden) as max_c,
        min(eur_hab_aj_real) over (partition by anio, etapa_orden) as min_c
    from {{ ref('financiacion_etapas') }}
    where etapa_orden in (1, 4)
),

resumen as (
    select
        anio,
        etapa_orden,
        max(eur_hab_aj_real) as max_eur,
        min(eur_hab_aj_real) as min_eur,
        -- Empates (el Fondo de Competitividad iguala a varias en el mismo nivel):
        -- se dan todas las comunidades empatadas a 1 euro.
        string_agg(ccaa, ', ' order by ccaa) filter (where eur_hab_aj_real >= max_c - 1) as ccaa_max,
        string_agg(ccaa, ', ' order by ccaa) filter (where eur_hab_aj_real <= min_c + 1) as ccaa_min,
        stddev_pop(indice) as dispersion_indice,
        any_value(anio_base) as anio_base
    from e
    group by anio, etapa_orden
)

select
    f.anio,
    f.ccaa_max,
    f.max_eur as max_eur_hab_aj_real,
    f.ccaa_min,
    f.min_eur as min_eur_hab_aj_real,
    f.max_eur - f.min_eur as diferencia_eur_hab_aj_real,
    round(100 * (f.max_eur / f.min_eur - 1), 2) as diferencia_pct,
    round(f.dispersion_indice, 2) as dispersion_indice,
    c.ccaa_max as capacidad_ccaa_max,
    c.ccaa_min as capacidad_ccaa_min,
    c.max_eur - c.min_eur as capacidad_diferencia_eur_hab_aj_real,
    round(100 * (c.max_eur / c.min_eur - 1), 2) as capacidad_diferencia_pct,
    round(c.dispersion_indice, 2) as capacidad_dispersion_indice,
    f.anio_base
from resumen as f
join resumen as c on c.anio = f.anio and c.etapa_orden = 1
where f.etapa_orden = 4
