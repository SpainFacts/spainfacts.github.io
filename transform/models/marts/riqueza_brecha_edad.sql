-- Elaboración propia (docs/elaboracion-propia/riqueza.md): brecha generacional de riqueza.
-- Para cada oleada de la EFF y grupo de edad del cabeza de familia:
--   anios_de_renta = riqueza neta mediana / renta mediana del mismo grupo
--     (cuántos años de renta mediana equivale la riqueza mediana; cociente de medianas,
--     no mediana de cocientes de cada hogar);
--   veces_menor_35 = riqueza neta mediana del grupo / la de los hogares con cabeza de
--     familia menor de 35 años (para 65-74 años es «la brecha generacional»);
--   veces_menor_35_media = lo mismo con la riqueza media (menos sensible a que la
--     mediana de los jóvenes esté cerca de cero, como en 2014 y 2017).
with base as (
    select anio, categoria, orden, hogares_pct, renta_mediana_eur_real, riqueza_mediana_eur_real,
           riqueza_media_eur_real, anio_base
    from {{ ref('stg_riqueza_eff') }}
    where dimension in ('Edad del cabeza de familia', 'Total')
),

jovenes as (
    select anio, riqueza_mediana_eur_real as riqueza_menor_35, riqueza_media_eur_real as riqueza_media_menor_35
    from base
    where categoria = 'Menor de 35 años'
)

select
    b.anio,
    b.categoria as grupo_edad,
    case b.categoria
        when 'Todos los hogares' then 0
        when 'Menor de 35 años' then 1
        when 'Entre 35 y 44 años' then 2
        when 'Entre 45 y 54 años' then 3
        when 'Entre 55 y 64 años' then 4
        when 'Entre 65 y 74 años' then 5
        when 'Mayor de 74 años' then 6
    end as edad_orden,
    b.hogares_pct,
    b.riqueza_mediana_eur_real,
    b.riqueza_media_eur_real,
    b.renta_mediana_eur_real,
    b.riqueza_mediana_eur_real / nullif(b.renta_mediana_eur_real, 0) as anios_de_renta,
    b.riqueza_mediana_eur_real / nullif(j.riqueza_menor_35, 0) as veces_menor_35,
    b.riqueza_media_eur_real / nullif(j.riqueza_media_menor_35, 0) as veces_menor_35_media,
    b.anio_base
from base b
left join jovenes j using (anio)
order by b.anio, edad_orden
