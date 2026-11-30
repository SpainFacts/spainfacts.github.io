-- El Gobierno de Sánchez en cifras: catálogo completo de indicadores, los 50 de España en cifras
-- (seed cifras_catalogo) más los añadidos para el balance del mandato (seed sanchez_catalogo),
-- con el tema de la página (seed sanchez_temas, que agrupa algo distinto que España en cifras).
with catalogos as (
    select *, 'cifras' as catalogo from {{ ref('cifras_catalogo') }}
    union all by name
    select *, 'sanchez' as catalogo from {{ ref('sanchez_catalogo') }}
)

select
    c.indicador_id,
    c.orden,
    c.orden_tema,
    t.tema,
    c.nombre,
    c.unidad,
    c.decimales,
    c.sentido,
    c.motivo_sentido,
    c.variacion,
    c.tabla,
    c.origen,
    c.por_habitantes,
    c.deflactar,
    c.europa_id,
    c.fuente,
    c.url_fuente,
    c.pagina,
    c.catalogo
from catalogos c
left join {{ ref('sanchez_temas') }} t
    on t.orden_tema = c.orden_tema and t.idioma = 'es'
