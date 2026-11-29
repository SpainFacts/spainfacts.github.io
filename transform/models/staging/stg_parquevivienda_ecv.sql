-- Encuesta de Condiciones de Vida (INE): % de hogares por régimen de tenencia de la
-- vivienda, tablas 9994 (edad y sexo de la persona de referencia), 9995 (nacionalidad)
-- y 76845 (comunidad autónoma). Separa el nombre de la serie en sus partes.
-- 9994: «<sexo>. <edad>. Total Nacional. <régimen>. Hogar.»
-- 9995: «<nacionalidad>. <régimen>. Total Nacional. Hogar.»
-- 76845: «<comunidad>. <régimen>. Hogar.»
with base as (
    select tabla, serie, cast(anyo as integer) as anio, valor,
        string_split(trim(serie), '. ') as p
    from {{ source('raw_parquevivienda', 'parquevivienda_ecv_tenencia') }}
    where valor is not null
)

select
    tabla,
    anio,
    case tabla when '9994' then p[1] end as sexo,
    case tabla when '9994' then p[2] when '9995' then p[1] end as grupo,
    case tabla when '76845' then p[1] end as territorio,
    case tabla when '9994' then p[4] else p[2] end as regimen,
    valor as hogares_pct
from base
