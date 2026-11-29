-- Elaboración propia: «eficacia» contra la pobreza de las transferencias sociales
-- distintas de las pensiones. Una fila por año de encuesta y país.
--   reduccion_otras_pp       puntos de riesgo de pobreza que quitan las transferencias que no
--                            son pensiones de jubilación ni supervivencia (ilc_li10 - ilc_li02)
--   gasto_otras_pib_pct      gasto en esas prestaciones en dinero en el año de la renta
--                            (anio - 1), % del PIB: dinero de enfermedad, discapacidad,
--                            familia e hijos, desempleo y exclusión social + vivienda
--                            (ESSPROS; vivienda solo existe en especie, son ayudas al alquiler)
--   pp_por_punto_pib         reduccion_otras_pp / gasto_otras_pib_pct: puntos de pobreza que
--                            se reducen por cada punto de PIB gastado
--   puesto_ue                puesto entre los países de la UE-27 ese año (1 = mayor eficacia)
-- Método, exclusiones y limitaciones: docs/elaboracion-propia/proteccion.md
with pobreza as (
    select anio, anio_renta, cod_pais, pais, es_ue, es_miembro_ue,
        tasa_antes_otras_pct, tasa_despues_pct, reduccion_otras_pp
    from {{ ref('proteccion_pobreza_transferencias') }}
    where edad = 'Total'
),

gasto as (
    select anio, cod_pais,
        sum(case when funcion in ('SICK', 'DIS', 'FAM', 'UNE', 'EXCL') then dinero_pib_pct
                 when funcion = 'HOU' then gasto_pib_pct end) as gasto_otras_pib_pct,
        count(*) filter (where funcion in ('SICK', 'DIS', 'FAM', 'UNE', 'EXCL', 'HOU')) as n_funciones
    from {{ ref('proteccion_condicionadas') }}
    where funcion <> 'TOTAL'
    group by anio, cod_pais
),

cruce as (
    select
        p.anio,
        p.anio_renta,
        p.cod_pais,
        p.pais,
        p.es_ue,
        p.es_miembro_ue,
        p.tasa_antes_otras_pct,
        p.tasa_despues_pct,
        p.reduccion_otras_pp,
        g.gasto_otras_pib_pct,
        case when g.gasto_otras_pib_pct > 0 then p.reduccion_otras_pp / g.gasto_otras_pib_pct end as pp_por_punto_pib
    from pobreza p
    join gasto g on g.cod_pais = p.cod_pais and g.anio = p.anio_renta and g.n_funciones = 6
)

select
    *,
    case when es_miembro_ue then
        rank() over (partition by anio, es_miembro_ue order by pp_por_punto_pib desc) end as puesto_ue
from cruce
where pp_por_punto_pib is not null
order by cod_pais, anio
