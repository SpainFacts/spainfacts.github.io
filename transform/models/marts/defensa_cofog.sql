-- Gasto de las administraciones públicas en defensa por país y año según la clasificación
-- funcional COFOG de Eurostat (gov_10a_exp, desde 1995). Es el gasto contable de todas las
-- administraciones en la función 02 «Defensa» (defensa militar, defensa civil, ayuda militar
-- al exterior, I+D de defensa), no la definición de la OTAN (que incluye, por ejemplo, las
-- pensiones militares y excluye la defensa civil).
--   gasto_pib_pct: función 02 en % del PIB;
--   defensa_militar_pib_pct: grupo 02.1 en % del PIB;
--   gasto_pct_gasto_publico: función 02 sobre el gasto total de las administraciones;
--   gasto_eur_hab_real: euros por habitante (población de Eurostat) en euros constantes
--     (IPCA de cada país, ref deflactor_paises; NULL si el país o el año no tienen IPCA).
with c as (
    select
        cast(anio as integer) as anio,
        geo,
        max(case when cofog = 'GF02' and unidad = 'PC_GDP' then valor end) as gasto_pib_pct,
        max(case when cofog = 'GF0201' and unidad = 'PC_GDP' then valor end) as defensa_militar_pib_pct,
        max(case when cofog = 'GF0204' and unidad = 'PC_GDP' then valor end) as id_defensa_pib_pct,
        max(case when cofog = 'GF02' and unidad = 'MIO_EUR' then valor end) as gasto_meur,
        max(case when cofog = 'TOTAL' and unidad = 'MIO_EUR' then valor end) as gasto_total_aapp_meur
    from {{ source('raw_defensa', 'defensa_cofog') }}
    group by 1, 2
)

select
    i.cod_pais,
    i.pais,
    i.es_ue,
    i.es_agregado,
    c.anio,
    c.gasto_pib_pct,
    c.defensa_militar_pib_pct,
    c.id_defensa_pib_pct,
    100 * c.gasto_meur / nullif(c.gasto_total_aapp_meur, 0) as gasto_pct_gasto_publico,
    c.gasto_meur,
    c.gasto_meur * 1e6 / p.poblacion as gasto_eur_hab,
    c.gasto_meur * 1e6 / p.poblacion * d.factor as gasto_eur_hab_real,
    c.gasto_meur * d.factor as gasto_meur_real,
    p.poblacion,
    d.anio_base
from c
join {{ ref('paises_iso') }} i on i.eurostat = c.geo
left join {{ ref('poblacion_paises') }} p on p.cod_pais = i.cod_pais and p.anio = c.anio
left join {{ ref('deflactor_paises') }} d on d.cod_pais = i.cod_pais and d.anio = c.anio
where c.gasto_pib_pct is not null or c.gasto_meur is not null
order by i.cod_pais, c.anio
