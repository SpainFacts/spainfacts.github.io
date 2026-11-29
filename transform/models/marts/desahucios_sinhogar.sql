-- Personas sin hogar según la Encuesta a las personas sin hogar del INE (2005, 2012 y 2022),
-- por comunidad y por sexo, edad, nacionalidad (2022), motivo por el que perdieron el
-- alojamiento (2022) y tiempo sin alojamiento propio (2022).
-- La encuesta cuenta a las personas de 18 años o más que en el periodo de referencia usaron
-- centros de alojamiento o de restauración en municipios de más de 20.000 habitantes: no
-- incluye a quien vive en la calle sin usar esos servicios ni a los municipios pequeños. Es
-- una estimación con error de muestreo, alto en las comunidades pequeñas. La comunidad es
-- la de ubicación del centro.
--   dimension 'Total' (una fila por territorio), 'Sexo', 'Edad', 'Nacionalidad',
--   'Motivo' (respuesta múltiple: los motivos suman más que el total), 'Tiempo sin alojamiento'.
--   personas_pct: % sobre el total del territorio; personas_por_100k_hab: personas de esa
--   categoría por 100.000 habitantes del territorio (padrón a 1 de enero del año).
with base as (
    select
        tabla, cast(anio as integer) as anio, nivel, cod, dim1 as categoria, valor,
        case
            when tabla in (54265, 10032, 10246) then 'Sexo'
            when tabla in (54266, 10033, 10247) then 'Edad'
            when tabla = 54267 then 'Nacionalidad'
            when tabla = 54270 then 'Motivo'
            when tabla = 54271 then 'Tiempo sin alojamiento'
        end as dimension
    from {{ source('raw_desahucios', 'desahucios_ine_sinhogar') }}
    where encuesta = 'personas'
      and cod is not null
      and (dim2 is null or dim2 = 'personas')
),

normal as (
    select
        anio, nivel, cod, dimension,
        case
            when categoria in ('Ambos sexos', 'Total', 'TOTAL EDAD') then 'Total'
            when categoria = 'Varones' then 'Hombres'
            else ltrim(categoria, '- ')
        end as categoria,
        starts_with(categoria, '- ') as es_desglose,
        valor
    from base
),

totales as (
    select anio, nivel, cod, max(valor) as total
    from normal
    where dimension = 'Sexo' and categoria = 'Total'
    group by anio, nivel, cod
),

filas as (
    select anio, nivel, cod, 'Total' as dimension, 'Total' as categoria, false as es_desglose, total as personas
    from totales
    union all
    select anio, nivel, cod, dimension, categoria, es_desglose, max(valor) as personas
    from normal
    where categoria <> 'Total'
    group by all
),

pob as (
    select anio, nivel, cod, poblacion
    from {{ ref('poblacion_territorios') }}
    where sexo = 'Total' and nivel in ('pais', 'ccaa')
)

select
    f.anio,
    f.nivel,
    f.cod,
    t.nombre,
    t.ruta,
    f.dimension,
    f.categoria,
    f.es_desglose,
    case f.categoria
        when 'Total' then 0 when 'Hombres' then 1 when 'Mujeres' then 2
        when 'Entre 18 y 29 años' then 1 when 'Entre 30 y 44 años' then 2 when 'Entre 45 y 64 años' then 3
        when '45 y más años' then 3 when 'Más de 64 años' then 4
        when 'Española' then 1 when 'Extranjera' then 2 when 'Unión Europea' then 3 when 'Resto de Europa' then 4
        when 'África' then 5 when 'América' then 6 when 'Asia' then 7 when 'Otra nacionalidad' then 8
        when 'Menos de 1 mes' then 1 when 'Entre 1 y 6 meses' then 2 when 'De 6 a 12 meses' then 3
        when 'Entre 1 y 3 años' then 4 when 'Más de 3 años' then 5
        when 'No consta' then 98 when 'Otras causas' then 97
        else 50
    end as orden,
    f.personas,
    100.0 * f.personas / tt.total as personas_pct,
    100000.0 * f.personas / p.poblacion as personas_por_100k_hab,
    p.poblacion,
    f.nivel || '-' || f.cod || '-' || cast(f.anio as varchar) || '-' || f.dimension || '-' || f.categoria as clave
from filas f
join {{ ref('territorios') }} t on t.nivel = f.nivel and t.cod = f.cod
left join totales tt on tt.anio = f.anio and tt.nivel = f.nivel and tt.cod = f.cod
left join pob p on p.anio = f.anio and p.nivel = f.nivel and p.cod = f.cod
