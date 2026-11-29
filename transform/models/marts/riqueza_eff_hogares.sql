-- Renta y riqueza neta de los hogares por características del hogar en cada oleada de la
-- Encuesta Financiera de las Familias (Banco de España, 2002-2024), en euros constantes.
-- Una fila por oleada, dimensión y categoría. Cada oleada sale del artículo de resultados
-- más reciente que la publica (ver stg_riqueza_eff). La renta es la del año anterior a la
-- encuesta; la riqueza neta (activos reales y financieros menos deudas, sin vehículos), la
-- del momento de la entrevista.
select
    anio,
    dimension,
    categoria,
    orden,
    hogares_pct,
    renta_mediana_eur_real,
    renta_media_eur_real,
    riqueza_mediana_eur_real,
    riqueza_media_eur_real,
    anio_euros_fuente,
    anio_base
from {{ ref('stg_riqueza_eff') }}
order by anio, orden
