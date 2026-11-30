-- El Gobierno de Sánchez en cifras: claves sin filas repetidas y catálogo completo.
--  * claves únicas en las tablas publicadas;
--  * cada indicador de los dos catálogos tiene su fila en sanchez_indicadores y sus cinco textos;
--  * ningún indicador de sanchez_catalogo repite uno de cifras_catalogo;
--  * sanchez_mandato tiene una sola fila (las fechas del periodo están en un único sitio).
select 'sanchez_series' as tabla, indicador_id || '|' || anio as clave, count(*) as n
from {{ ref('sanchez_series') }} group by 1, 2 having count(*) > 1
union all
select 'sanchez_indicadores', indicador_id, count(*)
from {{ ref('sanchez_indicadores') }} group by 1, 2 having count(*) > 1
union all
select 'sanchez_europa', europa_id || '|' || cod_pais || '|' || anio, count(*)
from {{ ref('stg_sanchez_europa') }} group by 1, 2 having count(*) > 1
union all
select 'sanchez_textos', indicador_id || '|' || idioma, count(*)
from {{ ref('sanchez_textos') }} group by 1, 2 having count(*) > 1
union all
select 'sanchez_indicadores (falta indicador)', c.indicador_id, 0
from {{ ref('stg_sanchez_catalogo') }} c
left join {{ ref('sanchez_indicadores') }} i using (indicador_id)
where i.indicador_id is null
union all
select 'sanchez_textos (faltan traducciones)', c.indicador_id, count(t.idioma)
from {{ ref('stg_sanchez_catalogo') }} c
left join {{ ref('sanchez_textos') }} t using (indicador_id)
group by 1, 2
having count(t.idioma) <> 5
union all
select 'sanchez_catalogo (repite cifras_catalogo)', s.indicador_id, 1
from {{ ref('sanchez_catalogo') }} s
join {{ ref('cifras_catalogo') }} c using (indicador_id)
union all
select 'sanchez_mandato (más de una fila)', 'mandato', count(*)
from {{ ref('sanchez_mandato') }}
having count(*) <> 1
