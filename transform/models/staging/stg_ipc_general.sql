-- Serie canónica del IPC general. Un avance sin índice no es un mes definitivo.
with mensual as (
    select date_trunc('month', date)::date as mes,
        max(value) filter (where cod_serie = 'IPC290751') as indice,
        max(value) filter (where cod_serie = 'IPC290750') as var_anual,
        max(value) filter (where split_part(serie, '. ', 2) = 'Índice general' and split_part(serie, '. ', 3) = 'Variación mensual') as var_mensual
    from {{ ref('stg_ine_ipc') }}
    group by 1
)
select * from mensual where indice is not null and var_anual is not null
