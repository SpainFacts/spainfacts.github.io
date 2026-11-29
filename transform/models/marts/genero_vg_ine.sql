-- Víctimas (mujeres con orden de protección o medidas cautelares) y denunciados
-- en asuntos de violencia de género inscritos en el Registro Central para la
-- Protección de las Víctimas, por comunidad, edad y lugar de nacimiento, y
-- condenados y absueltos por sentencia firme (España).
-- Fuente: INE, Estadística de Violencia Doméstica y Violencia de Género, tablas
-- 28289, 28290, 28292, 28293 y 28196.
-- pct_del_total = personas del grupo / total del territorio, año y rol × 100.
with ine as (
    select * from {{ source('raw_genero', 'genero_ine') }}
    where tabla in ('28289', '28290', '28292', '28293', '28196')
),
base as (
    select
        cod_ccaa,
        anio,
        case when tabla = '28196' then 'Sentencias firmes' else rol end as rol,
        case
            when tabla in ('28289', '28292') then 'Edad'
            when tabla in ('28290', '28293') then 'Lugar de nacimiento'
            else 'Sentencia'
        end as desglose,
        case
            when tabla = '28196' then rol
            when grupo in ('Todas las edades', 'Total') then 'Total'
            else grupo
        end as grupo,
        valor as personas
    from ine
    -- agregados que se solapan con otros grupos del mismo desglose
    where coalesce(grupo, '') not in ('UE28 sin España', 'Europa menos UE28', 'Europa')
)
select
    b.cod_ccaa,
    case when b.cod_ccaa = '00' then 'España' else t.nombre end as ccaa,
    cast(b.anio as integer) as anio,
    b.rol,
    b.desglose,
    b.grupo,
    case b.grupo
        when 'Total' then 0
        when 'Menos de 18 años' then 1 when 'De 18 a 24 años' then 2 when 'De 25 a 44 años' then 3
        when 'De 45 a 64 años' then 4 when '65 y más años' then 5
        when 'España' then 1 when 'UE27_2020 sin España' then 2 when 'Europa menos UE27_2020' then 3
        when 'África' then 4 when 'América' then 5 when 'Asia' then 6 when 'Oceanía' then 7
        when 'Condenados' then 1 when 'Absueltos' then 2
        else 9
    end as orden,
    cast(b.personas as integer) as personas,
    case when b.desglose <> 'Sentencia' then
        100.0 * b.personas / nullif(sum(case when b.grupo = 'Total' then b.personas end)
            over (partition by b.cod_ccaa, b.anio, b.rol, b.desglose), 0)
    end as pct_del_total
from base b
left join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = b.cod_ccaa
