-- Índice de Igualdad de Género del EIGE (Instituto Europeo de la Igualdad de
-- Género) por país y dominio, 1 = desigualdad total, 100 = igualdad plena.
-- Fuente: EIGE Gender Statistics Database, index_scores. El índice cambió de
-- método en la edición de 2025 y el EIGE solo publica en su base la edición
-- nueva, así que no hay serie comparable con ediciones anteriores.
with nombres as (
    select * from (values
        ('INDEX', 'Índice de igualdad de género', 0),
        ('WORK', 'Trabajo', 1),
        ('MONEY', 'Dinero', 2),
        ('KNOWLEDGE', 'Conocimiento', 3),
        ('TIME', 'Tiempo', 4),
        ('POWER', 'Poder', 5),
        ('HEALTH', 'Salud', 6),
        ('power_pol', 'Poder político', 7),
        ('power_econ', 'Poder económico', 8),
        ('power_soc', 'Poder social', 9)
    ) as t(dominio, dominio_nombre, orden)
)
select
    coalesce(p.cod_pais, e.geo) as cod_pais,
    coalesce(p.pais, e.geo) as pais,
    coalesce(p.es_ue, false) as es_ue,
    cast(e.anio as integer) as anio,
    e.dominio,
    n.dominio_nombre,
    n.orden,
    e.valor as puntuacion,
    rank() over (partition by e.anio, e.dominio order by case when coalesce(p.es_ue, false) then e.valor end desc nulls last) as puesto_ue
from {{ source('raw_genero', 'genero_eige') }} e
join nombres n on n.dominio = e.dominio
left join {{ ref('paises_iso') }} p on p.eurostat = e.geo
where e.dataset = 'index_scores'
