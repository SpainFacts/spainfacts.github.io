-- Gasto público por edad de los destinatarios, por país y año (Eurostat gov_10a_exp,
-- administraciones públicas S13, clasificación COFOG):
--   vejez_pib_pct          GF1002 Vejez (sobre todo pensiones de jubilación)
--   supervivientes_pib_pct GF1003 Supervivientes (viudedad, orfandad)
--   educacion_pib_pct      GF09 Educación (todos los niveles)
--   familia_pib_pct        GF1004 Familia e hijos
--   vivienda_pib_pct       GF1006 Vivienda (ayudas sociales a la vivienda)
--   total_pib_pct          gasto público total
-- Elaboración propia (gasto por persona de cada edad, euros constantes con el IPCA de cada
-- país, ref('deflactor_paises')):
--   gasto_mayores_eur_hab_real  vejez / población de 65 años o más
--   gasto_jovenes_eur_hab_real  (educación + familia + vivienda) / población menor de 30
--   gasto_mayores_jovenes_ratio cociente entre ambos (cuántas veces más por persona)
-- Población a 1 de enero (demo_pjangroup). Aproximación: parte de la educación va a adultos,
-- parte de familia y vivienda a hogares de cualquier edad y parte de vejez a menores de 65
-- (jubilación anticipada); el cociente ordena países y años, no mide euros exactos por persona.
with g as (
    select
        cod_pais,
        pais,
        anio,
        max(case when cofog99 = 'GF1002' and unit = 'PC_GDP' then valor end) as vejez_pib_pct,
        max(case when cofog99 = 'GF1003' and unit = 'PC_GDP' then valor end) as supervivientes_pib_pct,
        max(case when cofog99 = 'GF09' and unit = 'PC_GDP' then valor end) as educacion_pib_pct,
        max(case when cofog99 = 'GF1004' and unit = 'PC_GDP' then valor end) as familia_pib_pct,
        max(case when cofog99 = 'GF1006' and unit = 'PC_GDP' then valor end) as vivienda_pib_pct,
        max(case when cofog99 = 'TOTAL' and unit = 'PC_GDP' then valor end) as total_pib_pct,
        max(case when cofog99 = 'GF1002' and unit = 'MIO_EUR' then valor end) as vejez_meur,
        max(case when cofog99 = 'GF09' and unit = 'MIO_EUR' then valor end) as educacion_meur,
        max(case when cofog99 = 'GF1004' and unit = 'MIO_EUR' then valor end) as familia_meur,
        max(case when cofog99 = 'GF1006' and unit = 'MIO_EUR' then valor end) as vivienda_meur
    from {{ ref('stg_jovenes_eurostat') }}
    where dataset = 'gov_10a_exp'
    group by cod_pais, pais, anio
),

p as (
    select
        cod_pais,
        anio,
        sum(case when age in ('Y65-69', 'Y70-74', 'Y_GE75') then valor end) as poblacion_65_mas,
        sum(case when age in ('Y_LT5', 'Y5-9', 'Y10-14', 'Y15-19', 'Y20-24', 'Y25-29') then valor end)
            as poblacion_menor_30
    from {{ ref('stg_jovenes_eurostat') }}
    where dataset = 'demo_pjangroup' and sex = 'T'
    group by cod_pais, anio
),

u as (
    select
        g.*,
        p.poblacion_65_mas,
        p.poblacion_menor_30,
        d.factor,
        d.anio_base,
        1e6 * g.vejez_meur * d.factor / p.poblacion_65_mas as gasto_mayores_eur_hab_real,
        1e6 * (g.educacion_meur + g.familia_meur + coalesce(g.vivienda_meur, 0)) * d.factor
            / p.poblacion_menor_30 as gasto_jovenes_eur_hab_real
    from g
    left join p on p.cod_pais = g.cod_pais and p.anio = g.anio
    left join {{ ref('deflactor_paises') }} as d on d.cod_pais = g.cod_pais and d.anio = g.anio
)

select
    cod_pais,
    pais,
    anio,
    vejez_pib_pct,
    supervivientes_pib_pct,
    educacion_pib_pct,
    familia_pib_pct,
    vivienda_pib_pct,
    total_pib_pct,
    vejez_meur,
    educacion_meur,
    familia_meur,
    vivienda_meur,
    cast(poblacion_65_mas as bigint) as poblacion_65_mas,
    cast(poblacion_menor_30 as bigint) as poblacion_menor_30,
    gasto_mayores_eur_hab_real,
    gasto_jovenes_eur_hab_real,
    gasto_mayores_eur_hab_real / nullif(gasto_jovenes_eur_hab_real, 0) as gasto_mayores_jovenes_ratio,
    anio_base
from u
where vejez_pib_pct is not null
order by 1, 3
