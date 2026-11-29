-- Senadores de la legislatura vigente (raw.cargos_parlamentarios_senado).
-- La tabla cruda solo existe si la ingesta pudo descargar el Senado (franja 02:00-06:00 de su
-- robots.txt) o tenía caché: si falta, sale vacía con las mismas columnas y el mart
-- `parlamentarios` queda solo con el Congreso (el test cargos_totales_parlamentarios avisa).
{% set fuente = source('raw_cargos', 'cargos_parlamentarios_senado') %}
{% if execute %}
  {% set rel = adapter.get_relation(database=fuente.database, schema=fuente.schema, identifier=fuente.identifier) %}
{% else %}
  {% set rel = none %}
{% endif %}

{% if rel is not none %}
select
    cast(legislatura as integer) as legislatura,
    nombre,
    procedencia,
    proced_lugar,
    cod_prov,
    isla,
    cod_ccaa,
    grupo
from {{ fuente }}
{% else %}
select
    cast(null as integer) as legislatura,
    cast(null as varchar) as nombre,
    cast(null as varchar) as procedencia,
    cast(null as varchar) as proced_lugar,
    cast(null as varchar) as cod_prov,
    cast(null as varchar) as isla,
    cast(null as varchar) as cod_ccaa,
    cast(null as varchar) as grupo
where false
{% endif %}
