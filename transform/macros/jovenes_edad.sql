{# Etiqueta y orden en castellano de los grupos de edad de Eurostat (tema Jóvenes). #}
{% macro jovenes_edad_nombre(col) -%}
case {{ col }}
    when 'TOTAL' then 'Todas las edades'
    when 'Y_LT18' then 'Menores de 18'
    when 'Y15-24' then '15 a 24 años'
    when 'Y15-29' then '15 a 29 años'
    when 'Y16-24' then '16 a 24 años'
    when 'Y16-29' then '16 a 29 años'
    when 'Y18-24' then '18 a 24 años'
    when 'Y18-34' then '18 a 34 años'
    when 'Y20-64' then '20 a 64 años'
    when 'Y25-29' then '25 a 29 años'
    when 'Y25-34' then '25 a 34 años'
    when 'Y25-49' then '25 a 49 años'
    when 'Y25-54' then '25 a 54 años'
    when 'Y35-64' then '35 a 64 años'
    when 'Y15-64' then '15 a 64 años'
    when 'Y15-74' then '15 a 74 años'
    when 'Y18-64' then '18 a 64 años'
    when 'Y50-64' then '50 a 64 años'
    when 'Y55-64' then '55 a 64 años'
    when 'Y55-74' then '55 a 74 años'
    when 'Y_GE65' then '65 años o más'
    else {{ col }}
end
{%- endmacro %}

{% macro jovenes_edad_orden(col) -%}
case {{ col }}
    when 'Y_LT18' then 1
    when 'Y15-24' then 2
    when 'Y16-24' then 2
    when 'Y18-24' then 2
    when 'Y15-29' then 3
    when 'Y16-29' then 3
    when 'Y18-34' then 3
    when 'Y25-29' then 4
    when 'Y25-34' then 4
    when 'Y25-49' then 5
    when 'Y25-54' then 5
    when 'Y35-64' then 6
    when 'Y50-64' then 6
    when 'Y55-64' then 7
    when 'Y55-74' then 7
    when 'Y_GE65' then 8
    when 'Y18-64' then 9
    when 'Y20-64' then 9
    when 'Y15-64' then 9
    when 'Y15-74' then 9
    when 'TOTAL' then 10
    else 99
end
{%- endmacro %}

{# Grupo de referencia de cada indicador (el que hace de «total» al comparar). #}
{% macro jovenes_es_total(col) -%}
{{ col }} in ('TOTAL', 'Y15-74', 'Y15-64', 'Y20-64')
{%- endmacro %}
