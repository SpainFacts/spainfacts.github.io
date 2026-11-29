-- Coste de la vida: comprobaciones de cobertura (devuelve filas si algo falla).
-- 1) La inflación por ingresos tiene los 8 tramos, el total de la EPF y el IPC oficial.
select 'tramos de ingresos' as problema, cast(count(distinct nivel_ingresos) as varchar) as detalle
from {{ ref('costevida_inflacion_ingresos') }}
having count(distinct nivel_ingresos) <> 10
union all
-- 2) Cada subgrupo del IPC de la correspondencia existe en la tabla 76126 del INE.
select 'subgrupo del IPC sin índice', m.subgrupo_ipc
from {{ ref('costevida_epf_ipc') }} m
where m.subgrupo_ipc is not null and m.subgrupo_ipc <> ''
  and m.subgrupo_ipc not in (
      select regexp_extract(serie, '^Nacional\. (.*)\. Índice\.$', 1)
      from {{ source('raw_costevida', 'costevida_ipc_subgrupos') }}
  )
union all
-- 3) Todos los productos destacados del seed existen en el IPC.
select 'producto destacado sin datos', p.subclase
from {{ ref('costevida_productos_ipc') }} p
where p.subclase not in (select subclase from {{ ref('costevida_precios_ipc') }})
union all
-- 4) Todos los productos del seed de la EPF existen en la tabla 73844.
select 'producto EPF sin precio', s.producto_epf
from {{ ref('costevida_epf_productos') }} s
where s.producto_epf not in (select producto_epf from {{ ref('costevida_precios_euros') }})
  and s.producto_epf <> 'Animales terrestres vivos con fines alimenticios'
