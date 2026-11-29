-- Elaboración propia (docs/elaboracion-propia/catastrofes.md): cuánto del daño de 1980 a hoy se
-- concentra en unos pocos años. Para cada país, suma de las pérdidas por fenómenos meteorológicos y
-- climáticos de toda la serie (euros constantes), parte que suman los diez peores años, peor año y
-- media anual por habitante de toda la serie y de los últimos diez años. Fuente: Eurostat
-- cli_iad_loss vía ref('catastrofes_perdidas_paises').
with base as (
    select *,
        row_number() over (partition by cod_pais order by perdidas_meur_real desc, anio) as rango
    from {{ ref('catastrofes_perdidas_paises') }}
),

ultimo as (
    select max(anio) as anio_fin from base
)

select
    b.cod_pais,
    b.pais,
    min(b.anio) as anio_inicio,
    max(b.anio) as anio_fin,
    sum(b.perdidas_meur_real) as perdidas_meur_real,
    100 * sum(case when b.rango <= 10 then b.perdidas_meur_real else 0 end)
        / nullif(sum(b.perdidas_meur_real), 0) as pct_10_peores_anios,
    max(case when b.rango = 1 then b.anio end) as peor_anio,
    max(case when b.rango = 1 then b.perdidas_meur_real end) as perdidas_peor_anio_meur_real,
    100 * max(case when b.rango = 1 then b.perdidas_meur_real end)
        / nullif(sum(b.perdidas_meur_real), 0) as pct_peor_anio,
    avg(b.perdidas_eur_hab_real) as perdidas_eur_hab_real_media,
    avg(case when b.anio > u.anio_fin - 10 then b.perdidas_eur_hab_real end) as perdidas_eur_hab_real_media_10a,
    avg(case when b.anio <= u.anio_fin - 10 then b.perdidas_eur_hab_real end) as perdidas_eur_hab_real_media_antes,
    max(b.anio_base) as anio_base
from base b
cross join ultimo u
group by b.cod_pais, b.pais
order by b.cod_pais
