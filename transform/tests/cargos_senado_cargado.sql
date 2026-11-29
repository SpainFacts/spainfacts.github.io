-- Tema cargos: aviso si la tabla parlamentarios no trae el Senado completo (unos 208 electos y
-- unos 57 designados). En producción la ingesta falla antes si no puede leer el Senado; en una
-- carga local con CARGOS_SIN_SENADO=1 el Senado falta y esto solo avisa.
{{ config(severity='warn') }}
select 'senadores electos fuera de 200-260' as problema, count(*) as n
from {{ ref('parlamentarios') }}
where camara = 'senado' and procedencia = 'electo'
having count(*) not between 200 and 260
union all
select 'senadores designados fuera de 50-80', count(*)
from {{ ref('parlamentarios') }}
where camara = 'senado' and procedencia = 'designado'
having count(*) not between 50 and 80
