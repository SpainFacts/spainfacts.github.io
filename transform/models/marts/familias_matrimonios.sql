-- Matrimonios por territorio y año (INE: Indicadores Demográficos Básicos y MNP).
--   pais y ccaa: número de matrimonios (6529 distinto sexo + 9109/9110 mismo sexo, desde
--     1975), tasa bruta de nupcialidad (1456), edad media al primer matrimonio por sexo
--     (1430), % de matrimonios civiles (37643, 2010-), % entre personas del mismo sexo
--     (2005-) y % con al menos un cónyuge extranjero (53667, 2010-).
--   provincia: solo la tasa bruta de nupcialidad (1493).
-- Matrimonios por lugar de residencia de los cónyuges.
with s as (
    select * from {{ ref('stg_familias_ine') }}
),

distinto as (
    select nivel, cod, anio, valor as matrimonios_distinto_sexo
    from s where tabla = '6529'
),

mismo as (
    select nivel, cod, anio, sum(valor) as matrimonios_mismo_sexo
    from s where tabla in ('9109', '9110')
    group by nivel, cod, anio
),

tasa as (
    select nivel, cod, anio, valor as tasa_nupcialidad_por_1000_hab
    from s where tabla in ('1456', '1493')
),

edad as (
    select
        nivel, cod, anio,
        max(valor) filter (where p3 = 'Varones') as edad_primer_matrimonio_hombres,
        max(valor) filter (where p3 = 'Mujeres') as edad_primer_matrimonio_mujeres
    from s
    where tabla = '1430' and p4 = 'Ambas nacionalidades'
    group by nivel, cod, anio
),

forma as (
    select
        nivel, cod, anio,
        max(valor) filter (where p6 = 'Total') as matrimonios_total_forma,
        max(valor) filter (where p6 = 'Matrimonios civiles') as matrimonios_civiles
    from s
    where tabla = '37643' and p5 = 'Total'
    group by nivel, cod, anio
),

extranjero as (
    select nivel, cod, anio, valor as matrimonios_extranjero
    from s where tabla = '53667'
),

claves as (
    select nivel, cod, anio from distinto
    union select nivel, cod, anio from tasa
    union select nivel, cod, anio from edad
)

select
    k.nivel,
    k.cod,
    t.nombre,
    k.anio,
    cast(d.matrimonios_distinto_sexo + coalesce(m.matrimonios_mismo_sexo, 0) as integer) as matrimonios,
    cast(m.matrimonios_mismo_sexo as integer) as matrimonios_mismo_sexo,
    round(100.0 * m.matrimonios_mismo_sexo / (d.matrimonios_distinto_sexo + m.matrimonios_mismo_sexo), 2)
        as matrimonios_mismo_sexo_pct,
    ta.tasa_nupcialidad_por_1000_hab,
    e.edad_primer_matrimonio_hombres,
    e.edad_primer_matrimonio_mujeres,
    round(100.0 * f.matrimonios_civiles / f.matrimonios_total_forma, 2) as matrimonios_civiles_pct,
    cast(x.matrimonios_extranjero as integer) as matrimonios_extranjero,
    round(100.0 * x.matrimonios_extranjero / f.matrimonios_total_forma, 2) as matrimonios_extranjero_pct
from claves k
left join distinto d using (nivel, cod, anio)
left join mismo m using (nivel, cod, anio)
left join tasa ta using (nivel, cod, anio)
left join edad e using (nivel, cod, anio)
left join forma f using (nivel, cod, anio)
left join extranjero x using (nivel, cod, anio)
left join {{ ref('territorios') }} t on t.nivel = k.nivel and t.cod = k.cod
order by k.nivel, k.cod, k.anio
