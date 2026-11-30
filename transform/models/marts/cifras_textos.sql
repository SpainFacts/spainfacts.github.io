-- España en cifras: nombre, unidad, tema y motivo del sentido de cada indicador en los cinco
-- idiomas de la web (es del catálogo; en, ca, gl y eu del seed cifras_traducciones). Lo usan las
-- traducciones de la página para no enseñar los nombres en castellano, y la sección «Cómo leer
-- esta página» para explicar por qué cada indicador se valora como se valora.
select
    indicador_id,
    'es' as idioma,
    tema,
    nombre,
    unidad,
    motivo_sentido
from {{ ref('cifras_catalogo') }}

union all

select
    t.indicador_id,
    t.idioma,
    t.tema,
    t.nombre,
    t.unidad,
    t.motivo_sentido
from {{ ref('cifras_traducciones') }} t
join {{ ref('cifras_catalogo') }} c using (indicador_id)
