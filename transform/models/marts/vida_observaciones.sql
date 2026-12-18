select tema, tabla, cod_serie, serie, territorio, categoria, origen, destino,
    cast(periodo as date) as periodo, periodo_txt, anio, valor, unidad,
    escala_original, es_proyeccion, estado, cast(extraido_en as timestamp) as extraido_en,
    url_fuente
from {{ source('raw_vida', 'ine_vida') }}
