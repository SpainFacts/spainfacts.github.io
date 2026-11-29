-- EFF (Banco de España): cuadros 1.A (renta) y 1.B (riqueza neta) de la oleada en el
-- artículo de resultados más reciente que la publica, en columnas y en euros constantes.
-- Los artículos dan cada oleada en miles de euros del año de su oleada más reciente
-- (anio_euros): se pasan a euros y se deflactan con el IPC de España
-- (ref('deflactor'): real = nominal del año anio_euros * factor) a euros del año base.
with crudo as (
    select
        cast(oleada as integer) as anio,
        cuadro,
        dimension,
        categoria,
        cast(orden as integer) as orden,
        medida,
        valor,
        articulo,
        cast(anio_euros as integer) as anio_euros
    from {{ source('raw_riqueza', 'riqueza_eff_cuadro1') }}
),

ultimo as (
    -- artículo más reciente que trae cada oleada y cuadro
    select anio, cuadro, max(anio_euros) as anio_euros
    from crudo
    group by 1, 2
),

elegido as (
    select c.*
    from crudo c
    join ultimo u using (anio, cuadro, anio_euros)
)

select
    e.anio,
    e.dimension,
    e.categoria,
    min(e.orden) as orden,
    max(case when e.cuadro = '1A' and e.medida = 'pct_hogares' then e.valor end) as hogares_pct,
    max(case when e.cuadro = '1A' and e.medida = 'mediana' then e.valor * 1000 * d.factor end) as renta_mediana_eur_real,
    max(case when e.cuadro = '1A' and e.medida = 'media' then e.valor * 1000 * d.factor end) as renta_media_eur_real,
    max(case when e.cuadro = '1B' and e.medida = 'mediana' then e.valor * 1000 * d.factor end) as riqueza_mediana_eur_real,
    max(case when e.cuadro = '1B' and e.medida = 'media' then e.valor * 1000 * d.factor end) as riqueza_media_eur_real,
    max(case when e.cuadro = '1B' then e.anio_euros end) as anio_euros_fuente,
    max(case when e.cuadro = '1B' then e.articulo end) as articulo,
    max(d.anio_base) as anio_base
from elegido e
left join {{ ref('deflactor') }} d on d.anio = e.anio_euros
group by 1, 2, 3
