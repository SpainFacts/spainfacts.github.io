{#
  España en cifras: genera, a partir del seed cifras_catalogo, una consulta UNION ALL con el
  valor anual bruto de cada indicador (indicador_id, anio, valor_bruto).

  Cada fila del catálogo dice de qué tabla sale el indicador (`tabla`), cómo se calcula el año
  (`anio_expr`), la expresión de agregado del valor (`valor_expr`), el filtro de filas
  (`filtro`) y, si hace falta, la condición para dar por completo un año (`condicion_anio`,
  p. ej. `count(DISTINCT trim) = 4`). El ajuste por población y por inflación se hace después,
  en el modelo, con las columnas `por_habitantes` y `deflactar` del catálogo.

  El catálogo se lee con run_query, así que los ref() de las tablas de origen se resuelven al
  ejecutar. dbt exige que cada una esté declarada en el modelo que llama a la macro con una
  línea `-- depends_on: {{ ref('tabla') }}`: al añadir un indicador de una tabla nueva, añade
  también esa línea en stg_cifras_valores.sql (si falta, dbt lo dice al compilar).
#}
{% macro cifras_extraer(catalogo) %}
{% if execute %}
    {% set filas = run_query(
        "select indicador_id, tabla, anio_expr, valor_expr, filtro, condicion_anio from "
        ~ catalogo ~ " order by orden"
    ) %}
    {% for f in filas.rows %}
    {% if not loop.first %}union all{% endif %}
    select
        '{{ f[0] }}' as indicador_id,
        cast({{ f[2] or 'anio' }} as integer) as anio,
        cast({{ f[3] }} as double) as valor_bruto
    from {{ ref(f[1]) }}
    where {{ f[4] or 'true' }}
    group by 1, 2
    {% if f[5] %}having {{ f[5] }}{% endif %}
    {% endfor %}
{% else %}
    select
        cast(null as varchar) as indicador_id,
        cast(null as integer) as anio,
        cast(null as double) as valor_bruto
{% endif %}
{% endmacro %}
