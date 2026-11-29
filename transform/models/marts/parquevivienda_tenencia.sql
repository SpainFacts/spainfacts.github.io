-- Régimen de tenencia de la vivienda de los hogares en España, anual desde 2004
-- (INE, Encuesta de Condiciones de Vida, tablas 9994 y 9995): % de hogares en
-- propiedad (sin y con hipoteca), en alquiler a precio de mercado, en alquiler por
-- debajo del precio de mercado y en cesión gratuita, en total y por edad y por
-- nacionalidad de la persona de referencia. «Propiedad» es la suma de sus dos
-- subcategorías (es_subtotal = true). La ECV de cada año pregunta por la situación
-- en el momento de la entrevista.
with filas as (
    select anio, 'Total' as dimension, 'Total' as grupo, regimen, hogares_pct
    from {{ ref('stg_parquevivienda_ecv') }}
    where tabla = '9994' and sexo = 'Ambos sexos' and grupo = 'Total'
    union all
    select anio, 'Edad de la persona de referencia', grupo, regimen, hogares_pct
    from {{ ref('stg_parquevivienda_ecv') }}
    where tabla = '9994' and sexo = 'Ambos sexos' and grupo <> 'Total'
    union all
    select anio, 'Nacionalidad de la persona de referencia', grupo, regimen, hogares_pct
    from {{ ref('stg_parquevivienda_ecv') }}
    where tabla = '9995' and grupo not in ('Total', 'No consta')
)

select
    anio,
    dimension,
    grupo,
    regimen,
    case regimen
        when 'Propiedad' then 0 when 'Propiedad sin hipoteca' then 1 when 'Propiedad con hipoteca' then 2
        when 'Alquiler a precio de mercado' then 3 when 'Alquiler inferior al precio de mercado' then 4
        else 5 end as orden,
    regimen = 'Propiedad' as es_subtotal,
    hogares_pct,
    anio || '-' || dimension || '-' || grupo || '-' || regimen as clave
from filas
