-- Elaboración propia (aproximación): ritmo de la recogida separada de cada comunidad y año
-- en que llegaría al 55 % de los residuos municipales recogidos si siguiera la tendencia
-- lineal de los últimos diez años. El INE no publica la tasa de reciclaje por comunidad
-- (solo la recogida), así que el 55 % (objetivo de reciclaje de 2025 para España) se usa
-- como referencia, no como obligación de cada comunidad: parte de lo mezclado también se
-- recicla tras clasificarlo en planta y no todo lo recogido por separado se recicla.
-- Método: docs/elaboracion-propia/residuos.md.
with serie as (
    select nivel, cod, nombre, anio, cuota_pct as separada_pct, kg_hab
    from {{ ref('residuos_ccaa') }}
    where tipo = 'Recogida separada'
),

ult as (
    select cod, max(anio) as anio_ultimo from serie group by cod
),

ajuste as (
    select
        s.nivel, s.cod, any_value(s.nombre) as nombre, any_value(u.anio_ultimo) as anio_ultimo,
        regr_slope(s.separada_pct, s.anio) as pendiente,
        regr_intercept(s.separada_pct, s.anio) as ordenada,
        max(s.separada_pct) filter (where s.anio = u.anio_ultimo) as separada_pct,
        max(s.kg_hab) filter (where s.anio = u.anio_ultimo) as separada_kg_hab,
        count(*) as n_anios
    from serie s join ult u using (cod)
    where s.anio between u.anio_ultimo - 9 and u.anio_ultimo
    group by s.nivel, s.cod
),

calc as (
    select *,
        case when separada_pct >= 55 then anio_ultimo
             when pendiente > 0 then greatest(ceil(anio_ultimo + (55 - (pendiente * anio_ultimo + ordenada)) / pendiente), anio_ultimo + 1)
        end as anio_55
    from ajuste
),

hace_10 as (
    select s.cod, s.separada_pct as separada_pct_hace_10
    from serie s join ult u on u.cod = s.cod and s.anio = u.anio_ultimo - 10
),

final as (
    select c.*, h.separada_pct_hace_10,
        case when c.anio_55 > 2100 then null else c.anio_55 end as anio_55_tope
    from calc c left join hace_10 h using (cod)
)

select
    nivel,
    cod,
    nombre,
    cast(anio_ultimo as integer) as anio_ultimo,
    separada_pct,
    separada_pct_hace_10,
    separada_kg_hab,
    round(pendiente, 2) as pendiente_puntos_anio,
    cast(anio_55_tope as integer) as anio_separada_55,
    cast(anio_55_tope - 2025 as integer) as retraso_anios,
    case
        when separada_pct >= 55 then 'Ya supera el 55 %'
        when anio_55 is null then 'Sin tendencia al alza'
        when anio_55 <= 2035 then 'Antes de 2035'
        when anio_55 <= 2050 then 'Entre 2036 y 2050'
        when anio_55 <= 2100 then 'Entre 2051 y 2100'
        else 'Después de 2100'
    end as situacion
from final
where n_anios >= 6
