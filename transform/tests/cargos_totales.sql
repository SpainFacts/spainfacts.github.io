-- Tema cargos: totales esperados.
-- Error: 350 diputados vigentes; cada territorio de gobiernos_cargos con su nombre; cada
-- comunidad con su presidencia; los electos con provincia y los designados con comunidad.
-- El Senado puede faltar en una carga local (ver cargos_senado_cargado, que solo avisa).
select 'diputados vigentes distintos de 350' as problema, count(*) as n
from {{ ref('parlamentarios') }}
where camara = 'congreso' and vigente
having count(*) <> 350
union all
select 'electo sin provincia', count(*)
from {{ ref('parlamentarios') }}
where procedencia = 'electo' and cod_prov is null
having count(*) > 0
union all
select 'designado sin comunidad', count(*)
from {{ ref('parlamentarios') }}
where procedencia = 'designado' and cod_ccaa is null
having count(*) > 0
union all
select 'presidencias autonomicas distintas de 19', count(*)
from {{ ref('gobiernos_cargos') }}
where nivel = 'autonomico' and tipo = 'presidencia'
having count(*) <> 19
union all
select 'presidencias o ministerios sin titular (una consejeria vacante si puede)', count(*)
from {{ ref('gobiernos_cargos') }}
where tipo in ('ministerio', 'presidencia') and titular is null
having count(*) > 0
