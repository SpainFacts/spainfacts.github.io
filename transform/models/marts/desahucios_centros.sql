-- Centros de atención a personas sin hogar por comunidad: plazas de alojamiento, ocupación
-- y gasto (INE, Encuesta de centros y servicios de atención a personas sin hogar, ediciones
-- bienales 2018, 2020, 2022 y 2024).
--   plazas_existentes / plazas_ocupadas  número medio de plazas de alojamiento existentes y
--                       ocupadas por mayores de 18 años (media de dos fechas del año)
--   centros             centros que respondieron (total de la tabla de gasto anual)
--   gasto_medio_eur     gasto medio por centro en el año, euros corrientes (INE)
--   gasto_meur          elaboración propia: gasto medio x centros, millones de euros
--                       corrientes; _real en euros constantes del año base del deflactor
-- Elaboración propia: plazas_por_100_sin_hogar = plazas de alojamiento existentes en 2022
-- por cada 100 personas sin hogar de la encuesta de personas de 2022 (mart desahucios_sinhogar;
-- solo hay las dos encuestas en 2022). Las dos encuestas no cubren lo mismo (la de personas
-- solo municipios de más de 20.000 habitantes y usuarios de centros), así que la ratio es
-- orientativa.
with c as (
    select
        cast(anio as integer) as anio, nivel, cod, tabla,
        dim1, dim2, valor
    from {{ source('raw_desahucios', 'desahucios_ine_sinhogar') }}
    where encuesta = 'centros' and cod is not null
),

ancho as (
    select
        anio, nivel, cod,
        max(valor) filter (where tabla in (32417, 49499, 59743, 75682) and dim1 = 'Número medio de plazas existentes') as plazas_existentes,
        max(valor) filter (where tabla in (32417, 49499, 59743, 75682) and dim1 = 'Número medio de plazas ocupadas') as plazas_ocupadas,
        max(valor) filter (where tabla in (32412, 49494, 59738, 75677) and dim1 = 'Total' and dim2 = 'Centros') as centros,
        max(valor) filter (where tabla in (32413, 49495, 59739, 75678)) as gasto_medio_eur
    from c
    group by anio, nivel, cod
),

pob as (
    select anio, nivel, cod, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total' and nivel in ('pais', 'ccaa')
),

defl as (
    select anio, factor, anio_base from {{ ref('deflactor') }}
),

sinhogar as (
    select anio, nivel, cod, personas
    from {{ ref('desahucios_sinhogar') }}
    where dimension = 'Total'
)

select
    a.anio,
    a.nivel,
    a.cod,
    t.nombre,
    t.ruta,
    a.plazas_existentes,
    a.plazas_ocupadas,
    100.0 * a.plazas_ocupadas / nullif(a.plazas_existentes, 0) as ocupacion_pct,
    a.centros,
    a.gasto_medio_eur,
    a.gasto_medio_eur * a.centros / 1e6 as gasto_meur,
    a.gasto_medio_eur * a.centros / 1e6 * d.factor as gasto_meur_real,
    a.gasto_medio_eur * a.centros * d.factor / p.poblacion as gasto_eur_hab_real,
    d.anio_base,
    p.poblacion,
    100000.0 * a.plazas_existentes / p.poblacion as plazas_por_100k_hab,
    s.personas as personas_sin_hogar,
    100.0 * a.plazas_existentes / s.personas as plazas_por_100_sin_hogar,
    a.nivel || '-' || a.cod || '-' || cast(a.anio as varchar) as clave
from ancho a
join {{ ref('territorios') }} t on t.nivel = a.nivel and t.cod = a.cod
left join pob p on p.anio = least(a.anio, (select max(anio) from pob)) and p.nivel = a.nivel and p.cod = a.cod
left join defl d on d.anio = a.anio
left join sinhogar s on s.anio = a.anio and s.nivel = a.nivel and s.cod = a.cod
where a.plazas_existentes is not null
