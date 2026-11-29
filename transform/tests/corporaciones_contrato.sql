-- Contrato con el proyecto «competencias» (data/huecos/encargos/competencias/contrato-spainfacts.md).
-- Devuelve filas si algo falla.
-- 1) municipios_contacto: al menos 8.000 ayuntamientos.
select 'municipios_contacto con menos de 8.000 filas' as problema, cast(count(*) as varchar) as detalle
from {{ ref('municipios_contacto') }}
having count(*) < 8000
union all
-- 2) concejales_actuales: un solo alcalde (o alcalde en funciones / presidente gestor) por
--    municipio y el mismo que alcaldes_actuales.
select 'alcaldía distinta de alcaldes_actuales', a.cod_mun
from {{ ref('alcaldes_actuales') }} a
left join (
    select cod_mun, nombre, count(*) over (partition by cod_mun) as n
    from {{ ref('concejales_actuales') }}
    where es_alcalde
) c on c.cod_mun = a.cod_mun
where c.nombre is distinct from a.alcalde or c.n > 1
union all
-- 3) concejales_actuales cubre casi todos los municipios (todos tienen al menos alcalde).
select 'municipios sin corporación', cast(count(*) as varchar)
from {{ ref('municipios_contacto') }} m
where m.cod_mun not in (select cod_mun from {{ ref('concejales_actuales') }})
having count(*) > 0
