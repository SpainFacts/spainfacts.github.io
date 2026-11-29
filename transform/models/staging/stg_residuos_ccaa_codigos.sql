-- Nombre de comunidad tal como lo escriben las tablas del INE de residuos y agua -> código
-- INE de dos cifras ('00' España). Ceuta y Melilla juntas (tablas del agua) no tienen
-- código propio y se descartan.
select distinct nombre_ine, cod_ccaa
from (
    select lower(replace(nombre_ine, ' - ', '-')) as nombre_ine, cod_ccaa from {{ ref('ine_ccaa_nombres') }}
    union all select 'españa', '00'
    union all select 'total nacional', '00'
)
