-- El Gobierno de Sánchez en cifras: tema, nombre, unidad y motivo del sentido de cada indicador
-- en los cinco idiomas de la web. Castellano: catálogos (cifras_catalogo y sanchez_catalogo);
-- en, ca, gl y eu: cifras_traducciones (los 50 de España en cifras) y sanchez_traducciones (los
-- añadidos). El tema sale de sanchez_temas, que agrupa los indicadores para esta página.
with catalogo as (
    select indicador_id, orden_tema, nombre, unidad, motivo_sentido
    from {{ ref('stg_sanchez_catalogo') }}
),

traducciones as (
    select indicador_id, idioma, nombre, unidad, motivo_sentido from {{ ref('cifras_traducciones') }}
    union all
    select indicador_id, idioma, nombre, unidad, motivo_sentido from {{ ref('sanchez_traducciones') }}
),

textos as (
    select indicador_id, 'es' as idioma, nombre, unidad, motivo_sentido from catalogo
    union all
    select t.indicador_id, t.idioma, t.nombre, t.unidad, t.motivo_sentido
    from traducciones t
    join catalogo c using (indicador_id)
)

select
    x.indicador_id,
    x.idioma,
    tm.tema,
    x.nombre,
    x.unidad,
    x.motivo_sentido
from textos x
join catalogo c using (indicador_id)
left join {{ ref('sanchez_temas') }} tm on tm.orden_tema = c.orden_tema and tm.idioma = x.idioma
order by c.indicador_id, x.idioma
