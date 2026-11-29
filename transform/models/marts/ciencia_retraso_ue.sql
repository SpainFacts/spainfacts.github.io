-- Elaboración propia: «años de retraso» de España frente a la UE-27 en gasto en I+D sobre el PIB
-- (Eurostat rd_e_gerdfund, gasto total). Para cada año:
--   diferencia_pp          UE-27 - España, en puntos del PIB
--   es_sobre_ue_pct        España en % del nivel de la UE-27
--   ritmo_es_pp_anual      avance medio anual de España en los 10 años anteriores (puntos del PIB)
--   ritmo_ue_pp_anual      lo mismo para la UE-27
--   anios_hasta_ue_actual  años que tardaría España, a su ritmo, en llegar al nivel que la UE tiene hoy
--   anios_hasta_3pct       años que tardaría España, a su ritmo, en llegar al objetivo europeo del 3 %
--   anios_hasta_alcanzar_ue años para alcanzar a la UE si ambas siguen a su ritmo (NULL si la UE
--                          avanza igual o más deprisa: a ese ritmo no la alcanza)
--   anio_ue_mismo_nivel    último año en que la UE-27 tenía un gasto igual o menor que el de España
--                          ese año (NULL si la UE ya lo superaba en el primer año de la serie)
--   anios_retraso          anio - anio_ue_mismo_nivel; si es NULL, anios_retraso_minimo da la cota
--                          inferior (años desde el primer dato de la UE)
with s as (
    select anio, cod_pais, gasto_pct_pib
    from {{ ref('ciencia_financiacion_paises') }}
    where origen = 'Total' and cod_pais in ('ES', 'EU27_2020') and gasto_pct_pib is not null
),

es as (select anio, gasto_pct_pib as es from s where cod_pais = 'ES'),
ue as (select anio, gasto_pct_pib as ue from s where cod_pais = 'EU27_2020'),

base as (
    select
        es.anio,
        es.es,
        ue.ue,
        (es.es - es10.es) / 10.0 as ritmo_es,
        (ue.ue - ue10.ue) / 10.0 as ritmo_ue
    from es
    join ue on ue.anio = es.anio
    left join es es10 on es10.anio = es.anio - 10
    left join ue ue10 on ue10.anio = es.anio - 10
),

igual as (
    select b.anio, max(u.anio) as anio_ue_mismo_nivel
    from base b
    join ue u on u.anio <= b.anio and u.ue <= b.es
    group by 1
)

select
    b.anio,
    b.es as es_pct_pib,
    b.ue as ue_pct_pib,
    b.ue - b.es as diferencia_pp,
    100.0 * b.es / b.ue as es_sobre_ue_pct,
    b.ritmo_es as ritmo_es_pp_anual,
    b.ritmo_ue as ritmo_ue_pp_anual,
    case when b.ritmo_es > 0 then (b.ue - b.es) / b.ritmo_es end as anios_hasta_ue_actual,
    case when b.ritmo_es > 0 then (3.0 - b.es) / b.ritmo_es end as anios_hasta_3pct,
    case when b.ritmo_es > b.ritmo_ue then (b.ue - b.es) / (b.ritmo_es - b.ritmo_ue) end as anios_hasta_alcanzar_ue,
    i.anio_ue_mismo_nivel,
    b.anio - i.anio_ue_mismo_nivel as anios_retraso,
    b.anio - (select min(anio) from ue) as anios_retraso_minimo
from base b
left join igual i on i.anio = b.anio
