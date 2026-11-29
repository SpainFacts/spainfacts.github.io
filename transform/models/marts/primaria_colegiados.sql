-- Médicos colegiados por territorio (España, comunidad y provincia de colegiación, códigos
-- INE), edad y sexo, años 2024 y 2025. Fuente: INE, Estadística de Profesionales Sanitarios
-- Colegiados (tablas 75013 y 79766). Incluye a todos los colegiados: en ejercicio, jubilados
-- que siguen colegiados y sin empleo. El territorio es el del colegio, no el del trabajo.
-- Las comunidades de una sola provincia solo vienen como comunidad: se copian como provincia.
-- Por 100.000 habitantes con el padrón del mismo año (INE).
-- Elaboración propia (docs/elaboracion-propia/primaria.md):
--   relevo_por_100      médicos menores de 35 años por cada 100 de 55 a 64 (los que se
--                       jubilarán en los próximos diez años). Menos de 100: entran menos
--                       médicos jóvenes de los que se van a jubilar.
with base as (
    select
        cast(anio as integer) as anio, nivel, cod,
        sum(medicos) filter (where edad = 'Total' and sexo = 'Total') as medicos,
        sum(medicos) filter (where edad = 'Total' and sexo = 'Mujeres') as medicas,
        sum(medicos) filter (where edad = 'Menores de 35 años' and sexo = 'Total') as menores_35,
        sum(medicos) filter (where edad = 'De 35 a 44 años' and sexo = 'Total') as de_35_44,
        sum(medicos) filter (where edad = 'De 45 a 54 años' and sexo = 'Total') as de_45_54,
        sum(medicos) filter (where edad = 'De 55 a 64 años' and sexo = 'Total') as de_55_64,
        sum(medicos) filter (where edad = 'De 65 a 69 años' and sexo = 'Total') as de_65_69,
        sum(medicos) filter (where edad = 'De 70 y más años' and sexo = 'Total') as de_70_mas
    from {{ source('raw_primaria', 'primaria_colegiados_edad') }}
    group by 1, 2, 3
),

uniprov as (
    select cod_ccaa, min(cod) as cod_prov
    from {{ ref('territorios') }}
    where nivel = 'provincia'
    group by 1
    having count(*) = 1
),

todo as (
    select * from base
    union all
    select b.anio, 'provincia', u.cod_prov, b.medicos, b.medicas, b.menores_35, b.de_35_44,
           b.de_45_54, b.de_55_64, b.de_65_69, b.de_70_mas
    from base b
    join uniprov u on u.cod_ccaa = b.cod
    where b.nivel = 'ccaa'
      and not exists (select 1 from base p where p.nivel = 'provincia' and p.cod = u.cod_prov and p.anio = b.anio)
),

pob as (
    select nivel, cod, cast(anio as integer) as anio, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total'
)

select
    t.anio,
    t.nivel,
    t.cod,
    tr.nombre,
    t.medicos,
    t.medicas,
    t.menores_35,
    t.de_35_44,
    t.de_45_54,
    t.de_55_64,
    t.de_65_69,
    t.de_70_mas,
    100.0 * t.medicas / t.medicos as mujeres_pct,
    100.0 * t.de_55_64 / t.medicos as de_55_64_pct,
    100.0 * (t.de_65_69 + t.de_70_mas) / t.medicos as de_65_mas_pct,
    100.0 * (t.de_55_64 + t.de_65_69 + t.de_70_mas) / t.medicos as de_55_mas_pct,
    100.0 * t.menores_35 / nullif(t.de_55_64, 0) as relevo_por_100,
    1e5 * t.medicos / p.poblacion as medicos_por_100k_hab
from todo t
join {{ ref('territorios') }} tr on tr.nivel = t.nivel and tr.cod = t.cod
left join pob p on p.nivel = t.nivel and p.cod = t.cod
    and p.anio = least(t.anio, (select max(anio) from pob))
order by t.anio, t.nivel, t.cod
