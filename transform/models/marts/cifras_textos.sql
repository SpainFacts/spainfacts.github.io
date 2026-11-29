-- España en cifras: nombre, unidad y tema de cada indicador en los cinco idiomas de la web
-- (es del catálogo; en, ca, gl y eu del seed cifras_traducciones). Lo usan las traducciones
-- de la página para no enseñar los nombres en castellano.
select
    indicador_id,
    'es' as idioma,
    tema,
    nombre,
    unidad
from {{ ref('cifras_catalogo') }}

union all

select
    t.indicador_id,
    t.idioma,
    t.tema,
    t.nombre,
    t.unidad
from {{ ref('cifras_traducciones') }} t
join {{ ref('cifras_catalogo') }} c using (indicador_id)
