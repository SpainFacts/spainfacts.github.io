{#
  Balance de un mandato (El Gobierno de Sánchez en cifras): dos macros hermanas de
  cifras_extraer (transform/macros/cifras_extraer.sql) que generan consultas UNION ALL a partir de
  un seed. Igual que en cifras_extraer, los ref() de las tablas de origen se resuelven al
  ejecutar, así que cada tabla debe estar declarada con `-- depends_on: {{ ref('tabla') }}` en el
  modelo que llama a la macro.

  sanchez_extraer_periodos(seed): valores por periodo (mes, trimestre, semestre o año) de los
    indicadores cuyo último dato no sale de la serie anual completa (seed sanchez_subanual).
    Devuelve indicador_id, fecha_desde, fecha (primer día del último mes, trimestre... del
    periodo), num (valor_expr) y peso (peso_expr, o null si el seed no lo da). fecha_desde =
    fecha salvo cuando el seed da desde_expr: entonces la fila ya es una ventana calculada en el
    origen (p. ej. doce meses de delitos) que empieza en fecha_desde. condicion es un HAVING
    opcional para descartar periodos incompletos.

  sanchez_extraer_europa(seed): valores por país y año de las tablas europeas que no están en
    internacional_europa (seed sanchez_europa_fuentes). La tabla de origen debe tener cod_pais.
    Devuelve europa_id, cod_pais, anio y valor.
#}
{% macro sanchez_extraer_periodos(seed) %}
{% if execute %}
    {% set filas = run_query(
        "select indicador_id, tabla, fecha_expr, valor_expr, filtro, desde_expr, peso_expr, condicion from "
        ~ seed ~ " order by indicador_id"
    ) %}
    {% for f in filas.rows %}
    {% if not loop.first %}union all{% endif %}
    select
        '{{ f[0] }}' as indicador_id,
        cast({{ f[5] or f[2] }} as date) as fecha_desde,
        cast({{ f[2] }} as date) as fecha,
        cast({{ f[3] }} as double) as num,
        cast({{ f[6] or 'null' }} as double) as peso
    from {{ ref(f[1]) }}
    where {{ f[4] or 'true' }}
    group by 1, 2, 3
    {% if f[7] %}having {{ f[7] }}{% endif %}
    {% endfor %}
{% else %}
    select
        cast(null as varchar) as indicador_id,
        cast(null as date) as fecha_desde,
        cast(null as date) as fecha,
        cast(null as double) as num,
        cast(null as double) as peso
{% endif %}
{% endmacro %}

{% macro sanchez_extraer_europa(seed) %}
{% if execute %}
    {% set filas = run_query(
        "select europa_id, tabla, anio_expr, valor_expr, filtro from " ~ seed ~ " order by europa_id"
    ) %}
    {% for f in filas.rows %}
    {% if not loop.first %}union all{% endif %}
    select
        '{{ f[0] }}' as europa_id,
        cod_pais,
        cast({{ f[2] or 'anio' }} as integer) as anio,
        cast({{ f[3] }} as double) as valor
    from {{ ref(f[1]) }}
    where {{ f[4] or 'true' }}
    group by 1, 2, 3
    {% endfor %}
{% else %}
    select
        cast(null as varchar) as europa_id,
        cast(null as varchar) as cod_pais,
        cast(null as integer) as anio,
        cast(null as double) as valor
{% endif %}
{% endmacro %}
