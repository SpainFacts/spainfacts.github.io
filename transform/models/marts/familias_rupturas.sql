-- Divorcios, separaciones y nulidades por territorio y año (INE: ENSD e Indicadores
-- Demográficos Básicos), desde 2005.
--   pais y ccaa: número de divorcios, separaciones y nulidades (20171, hasta el último año
--     de la ENSD), tasa bruta de divorcios (25204), indicador coyuntural de divorcialidad
--     (25210), edad media al divorcio por sexo (25211), % de divorcios contenciosos (21475,
--     2013-), indicador coyuntural de nupcialidad (1457).
--   provincia: tasa bruta de divorcios (25212) y de nupcialidad (1493).
-- Elaboración propia (docs/elaboracion-propia/familias.md):
--   divorcios_por_100_matrimonios = divorcios del año / matrimonios del mismo año x 100
--     (en provincias, cociente de las dos tasas brutas, que comparten la población);
--   divorcio_probabilidad_pct = indicador coyuntural de divorcialidad / indicador coyuntural
--     de nupcialidad x 100: aproximación transversal a la parte de los matrimonios que
--     acabarían en divorcio si se mantuvieran las tasas por edad del año.
with s as (
    select * from {{ ref('stg_familias_ine') }}
),

cuentas as (
    select
        nivel, cod, anio,
        max(valor) filter (where p1 = 'Divorcios') as divorcios,
        max(valor) filter (where p1 = 'Separaciones') as separaciones,
        max(valor) filter (where p1 = 'Nulidades') as nulidades
    from s where tabla = '20171'
    group by nivel, cod, anio
),

tasa as (
    select nivel, cod, anio, valor as tasa_divorcios_por_1000_hab
    from s where tabla in ('25204', '25212')
),

tasa_nup as (
    select nivel, cod, anio, valor as tasa_nupcialidad_por_1000_hab
    from s where tabla in ('1456', '1493')
),

icd as (
    select nivel, cod, anio, valor as indicador_coyuntural_divorcialidad
    from s where tabla = '25210' and p4 = 'Total' and p6 = 'Total'
),

icn as (
    select nivel, cod, anio, valor as indicador_coyuntural_nupcialidad
    from s where tabla = '1457' and p3 = 'Ambos sexos' and p4 = 'Ambas nacionalidades'
),

edad as (
    select
        nivel, cod, anio,
        max(valor) filter (where p4 = 'Hombres') as edad_media_divorcio_hombres,
        max(valor) filter (where p4 = 'Mujeres') as edad_media_divorcio_mujeres
    from s where tabla = '25211' and p6 = 'Total'
    group by nivel, cod, anio
),

tipo as (
    select
        nivel, cod, anio,
        max(valor) filter (where p4 = 'Total') as divorcios_tipo_total,
        max(valor) filter (where p4 = 'Divorcio contencioso') as divorcios_contenciosos
    from s where tabla = '21475'
    group by nivel, cod, anio
),

matrimonios as (
    select nivel, cod, anio, matrimonios from {{ ref('familias_matrimonios') }}
),

claves as (
    select nivel, cod, anio from cuentas
    union select nivel, cod, anio from tasa
)

select
    k.nivel,
    k.cod,
    t.nombre,
    k.anio,
    cast(c.divorcios as integer) as divorcios,
    cast(c.separaciones as integer) as separaciones,
    cast(c.nulidades as integer) as nulidades,
    ta.tasa_divorcios_por_1000_hab,
    i.indicador_coyuntural_divorcialidad,
    n.indicador_coyuntural_nupcialidad,
    e.edad_media_divorcio_hombres,
    e.edad_media_divorcio_mujeres,
    round(100.0 * ti.divorcios_contenciosos / ti.divorcios_tipo_total, 2) as divorcios_contenciosos_pct,
    round(case
        when k.nivel = 'provincia' then 100.0 * ta.tasa_divorcios_por_1000_hab / tn.tasa_nupcialidad_por_1000_hab
        else 100.0 * c.divorcios / m.matrimonios
    end, 1) as divorcios_por_100_matrimonios,
    round(100.0 * i.indicador_coyuntural_divorcialidad / n.indicador_coyuntural_nupcialidad, 1)
        as divorcio_probabilidad_pct
from claves k
left join cuentas c using (nivel, cod, anio)
left join tasa ta using (nivel, cod, anio)
left join tasa_nup tn using (nivel, cod, anio)
left join icd i using (nivel, cod, anio)
left join icn n using (nivel, cod, anio)
left join edad e using (nivel, cod, anio)
left join tipo ti using (nivel, cod, anio)
left join matrimonios m using (nivel, cod, anio)
left join {{ ref('territorios') }} t on t.nivel = k.nivel and t.cod = k.cod
order by k.nivel, k.cod, k.anio
