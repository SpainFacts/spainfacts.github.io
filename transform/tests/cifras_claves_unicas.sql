-- Tema España en cifras: claves sin filas repetidas y catálogo completo.
--  * claves compuestas únicas en las tablas publicadas;
--  * cada indicador del catálogo tiene datos (cifras_ultimo) y sus cuatro traducciones.
select 'stg_cifras_valores' as tabla, indicador_id || '|' || anio as clave, count(*) as n
from {{ ref('stg_cifras_valores') }} group by 1, 2 having count(*) > 1
union all
select 'cifras_indicadores', indicador_id || '|' || anio, count(*)
from {{ ref('cifras_indicadores') }} group by 1, 2 having count(*) > 1
union all
select 'cifras_textos', indicador_id || '|' || idioma, count(*)
from {{ ref('cifras_textos') }} group by 1, 2 having count(*) > 1
union all
select 'cifras_ultimo (falta indicador)', c.indicador_id, 0
from {{ ref('cifras_catalogo') }} c
left join {{ ref('cifras_ultimo') }} u using (indicador_id)
where u.indicador_id is null
union all
select 'cifras_textos (faltan traducciones)', c.indicador_id, count(t.idioma)
from {{ ref('cifras_catalogo') }} c
left join {{ ref('cifras_textos') }} t using (indicador_id)
group by 1, 2
having count(t.idioma) <> 5
