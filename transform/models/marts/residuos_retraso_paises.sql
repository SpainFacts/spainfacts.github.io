-- Elaboración propia: años de retraso de cada país respecto a los objetivos de residuos
-- municipales, según su tendencia lineal de los últimos diez años con dato (aproximación).
-- Para el reciclaje (objetivos de 55 % en 2025, 60 % en 2030 y 65 % en 2035) y el vertedero
-- (máximo 10 % en 2035): recta de mínimos cuadrados del porcentaje sobre el año en la
-- ventana [último año - 9, último año]; año en que la recta cruza el objetivo =
-- último año + (objetivo - valor de la recta en el último año) / pendiente. Retraso = año
-- de cruce - año del objetivo (negativo: lo alcanzaría antes). Sin tendencia en la buena
-- dirección no hay año de cruce. Método: docs/elaboracion-propia/residuos.md.
with serie as (
    select cod_pais, pais, anio, reciclaje_pct, vertedero_pct
    from {{ ref('residuos_municipales_paises') }}
),

ultimo as (
    select cod_pais, max(anio) filter (where reciclaje_pct is not null) as anio_ultimo
    from serie group by cod_pais
),

ventana as (
    select s.*, u.anio_ultimo
    from serie s join ultimo u using (cod_pais)
    where s.anio between u.anio_ultimo - 9 and u.anio_ultimo
),

ajuste as (
    select
        cod_pais,
        any_value(pais) as pais,
        any_value(anio_ultimo) as anio_ultimo,
        count(reciclaje_pct) as n_anios,
        regr_slope(reciclaje_pct, anio) as pend_rec,
        regr_intercept(reciclaje_pct, anio) as ord_rec,
        regr_slope(vertedero_pct, anio) as pend_ver,
        regr_intercept(vertedero_pct, anio) as ord_ver,
        max(reciclaje_pct) filter (where anio = anio_ultimo) as reciclaje_pct,
        max(vertedero_pct) filter (where anio = anio_ultimo) as vertedero_pct
    from ventana
    group by cod_pais
),

calc as (
    select
        *,
        pend_rec * anio_ultimo + ord_rec as rec_tendencia,
        pend_ver * anio_ultimo + ord_ver as ver_tendencia
    from ajuste
    where n_anios >= 6
),

cruces as (
    select
        *,
        case when reciclaje_pct >= 55 then anio_ultimo
             when pend_rec > 0 then greatest(ceil(anio_ultimo + (55 - rec_tendencia) / pend_rec), anio_ultimo + 1) end as anio_55,
        case when reciclaje_pct >= 60 then anio_ultimo
             when pend_rec > 0 then greatest(ceil(anio_ultimo + (60 - rec_tendencia) / pend_rec), anio_ultimo + 1) end as anio_60,
        case when reciclaje_pct >= 65 then anio_ultimo
             when pend_rec > 0 then greatest(ceil(anio_ultimo + (65 - rec_tendencia) / pend_rec), anio_ultimo + 1) end as anio_65,
        case when vertedero_pct <= 10 then anio_ultimo
             when pend_ver < 0 then greatest(ceil(anio_ultimo + (10 - ver_tendencia) / pend_ver), anio_ultimo + 1) end as anio_vertedero_10
    from calc
),

topes as (
    select * replace (
        case when anio_55 > 2100 then null else anio_55 end as anio_55,
        case when anio_60 > 2100 then null else anio_60 end as anio_60,
        case when anio_65 > 2100 then null else anio_65 end as anio_65,
        case when anio_vertedero_10 > 2100 then null else anio_vertedero_10 end as anio_vertedero_10
    ), anio_55 as anio_55_sin_tope
    from cruces
)

select
    cod_pais,
    pais,
    cast(anio_ultimo as integer) as anio_ultimo,
    reciclaje_pct,
    round(pend_rec, 2) as reciclaje_pend_puntos_anio,
    cast(anio_55 as integer) as anio_reciclaje_55,
    cast(anio_60 as integer) as anio_reciclaje_60,
    cast(anio_65 as integer) as anio_reciclaje_65,
    cast(anio_55 - 2025 as integer) as retraso_2025_anios,
    cast(anio_60 - 2030 as integer) as retraso_2030_anios,
    vertedero_pct,
    round(pend_ver, 2) as vertedero_pend_puntos_anio,
    cast(anio_vertedero_10 as integer) as anio_vertedero_10,
    cast(anio_vertedero_10 - 2035 as integer) as retraso_vertedero_2035_anios,
    case
        when reciclaje_pct >= 55 then 'Ya cumple el de 2025'
        when anio_55_sin_tope is null then 'Sin tendencia al alza'
        when anio_55 is null then 'Llegaría después de 2100'
        when anio_55 <= 2025 then 'Llegaría a tiempo'
        else 'Llegaría tarde'
    end as situacion_2025
from topes
