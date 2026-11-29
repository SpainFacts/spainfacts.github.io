-- Gasto en prestaciones de protección social por función, España frente a Europa
-- (Eurostat ESSPROS, spr_exp_func). Una fila por año, país y función.
--   gasto_pib_pct       % del PIB
--   gasto_pps_hab       PPS (paridad de poder de compra) por habitante, para comparar países
--   gasto_eur_hab       euros corrientes por habitante
--   gasto_eur_hab_real  euros constantes del año base con el IPCA de cada país (deflactor_paises)
--   gasto_meur          millones de euros corrientes (dato secundario)
-- Países europeos de paises_iso y la UE-27 (EU27_2020). Funciones sumadas por Eurostat
-- (enfermedad y discapacidad, vejez y supervivencia...) fuera para no contar dos veces.
with funciones (funcion, funcion_nombre, orden) as (
    values
        ('TOTAL', 'Total', 0),
        ('OLD', 'Vejez', 1),
        ('SICK', 'Enfermedad y atención sanitaria', 2),
        ('SRV', 'Supervivencia', 3),
        ('DIS', 'Discapacidad', 4),
        ('UNE', 'Desempleo', 5),
        ('FAM', 'Familia e hijos', 6),
        ('EXCL', 'Exclusión social', 7),
        ('HOU', 'Vivienda', 8)
),

paises as (
    select eurostat as geo, cod_pais, pais, coalesce(es_ue, false) as es_miembro_ue
    from {{ ref('paises_iso') }}
    where (es_europa and not coalesce(es_agregado, false)) or cod_pais = 'EU27_2020'
),

datos as (
    select
        cast(anio as integer) as anio,
        geo,
        funcion,
        max(case when unidad = 'PC_GDP' then valor end) as gasto_pib_pct,
        max(case when unidad = 'PPS_HAB' then valor end) as gasto_pps_hab,
        max(case when unidad = 'EUR_HAB' then valor end) as gasto_eur_hab,
        max(case when unidad = 'MIO_EUR' then valor end) as gasto_meur
    from {{ source('raw_proteccion', 'proteccion_eurostat_funcion') }}
    group by 1, 2, 3
)

select
    d.anio,
    p.cod_pais,
    case when p.cod_pais = 'EU27_2020' then 'UE-27' else p.pais end as pais,
    p.cod_pais = 'EU27_2020' as es_ue,
    p.es_miembro_ue,
    d.funcion,
    f.funcion_nombre,
    f.orden,
    d.gasto_pib_pct,
    d.gasto_pps_hab,
    d.gasto_eur_hab,
    d.gasto_eur_hab * dp.factor as gasto_eur_hab_real,
    d.gasto_meur,
    dp.anio_base
from datos d
join paises p on p.geo = d.geo
join funciones f on f.funcion = d.funcion
left join {{ ref('deflactor_paises') }} dp on dp.cod_pais = p.cod_pais and dp.anio = d.anio
where d.gasto_pib_pct is not null or d.gasto_eur_hab is not null
order by p.cod_pais, d.anio, f.orden
