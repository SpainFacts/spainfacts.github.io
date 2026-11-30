{#
  Balance de un mandato (El Gobierno de Sánchez en cifras): dos macros hermanas de
  cifras_extraer (transform/macros/cifras_extraer.sql) que generan consultas UNION ALL a partir de
  un seed. Igual que en cifras_extraer, los ref() de las tablas de origen se resuelven al
  ejecutar, así que cada tabla debe estar declarada con `-- depends_on: {{ ref('tabla') }}` en el
  modelo que llama a la macro.

  sanchez_extraer_periodos(seed): valores mensuales o trimestrales de los indicadores que
    tienen dato más frecuente que el anual (seed sanchez_subanual). Devuelve
    indicador_id, fecha (primer día del periodo) y valor_bruto.

  sanchez_extraer_europa(seed): valores por país y año de las tablas europeas que no están en
    internacional_europa (seed sanchez_europa_fuentes). La tabla de origen debe tener cod_pais.
    Devuelve europa_id, cod_pais, anio y valor.
#}
{% macro sanchez_extraer_periodos(seed) %}
{% if execute %}
    {% set filas = run_query(
        "select indicador_id, tabla, fecha_expr, valor_expr, filtro from " ~ seed ~ " order by indicador_id"
    ) %}
    {% for f in filas.rows %}
    {% if not loop.first %}union all{% endif %}
    select
        '{{ f[0] }}' as indicador_id,
        cast({{ f[2] }} as date) as fecha,
        cast({{ f[3] }} as double) as valor_bruto
    from {{ ref(f[1]) }}
    where {{ f[4] or 'true' }}
    group by 1, 2
    {% endfor %}
{% else %}
    select
        cast(null as varchar) as indicador_id,
        cast(null as date) as fecha,
        cast(null as double) as valor_bruto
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
