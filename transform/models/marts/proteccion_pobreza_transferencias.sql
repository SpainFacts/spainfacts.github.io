-- Riesgo de pobreza antes y después de las transferencias sociales (Eurostat EU-SILC).
-- Una fila por año de encuesta, país y grupo de edad. Umbral: 60 % de la mediana.
--   tasa_antes_todas_pct          sin ninguna transferencia, ni pensiones (ilc_li09)
--   tasa_antes_otras_pct          contando las pensiones de jubilación y supervivencia como
--                                 renta, sin las demás transferencias (ilc_li10)
--   tasa_despues_pct              renta disponible con todas las transferencias (ilc_li02)
--   reduccion_pensiones_pp        puntos que quitan las pensiones (li09 - li10)
--   reduccion_otras_pp            puntos que quitan las demás transferencias (li10 - li02)
--   reduccion_otras_pct           % de la pobreza previa que eliminan las demás transferencias
-- anio_renta = anio - 1: la EU-SILC de cada año mide la renta del año anterior.
with edades (edad_cod, edad, orden) as (
    values ('TOTAL', 'Total', 0), ('Y_LT18', 'Menores de 18 años', 1),
           ('Y18-64', 'De 18 a 64 años', 2), ('Y_GE65', '65 años o más', 3)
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
        edad as edad_cod,
        max(case when medida = 'antes_todas' then pct end) as tasa_antes_todas_pct,
        max(case when medida = 'antes_sin_pensiones' then pct end) as tasa_antes_otras_pct,
        max(case when medida = 'despues' then pct end) as tasa_despues_pct
    from {{ source('raw_proteccion', 'proteccion_eurostat_pobreza') }}
    group by 1, 2, 3
)

select
    d.anio,
    d.anio - 1 as anio_renta,
    p.cod_pais,
    case when p.cod_pais = 'EU27_2020' then 'UE-27' else p.pais end as pais,
    p.cod_pais = 'EU27_2020' as es_ue,
    p.es_miembro_ue,
    e.edad,
    e.orden,
    d.tasa_antes_todas_pct,
    d.tasa_antes_otras_pct,
    d.tasa_despues_pct,
    d.tasa_antes_todas_pct - d.tasa_antes_otras_pct as reduccion_pensiones_pp,
    d.tasa_antes_otras_pct - d.tasa_despues_pct as reduccion_otras_pp,
    d.tasa_antes_todas_pct - d.tasa_despues_pct as reduccion_total_pp,
    case when d.tasa_antes_otras_pct > 0
        then 100 * (d.tasa_antes_otras_pct - d.tasa_despues_pct) / d.tasa_antes_otras_pct end as reduccion_otras_pct
from datos d
join paises p on p.geo = d.geo
join edades e on e.edad_cod = d.edad_cod
where d.tasa_despues_pct is not null
order by p.cod_pais, e.orden, d.anio
