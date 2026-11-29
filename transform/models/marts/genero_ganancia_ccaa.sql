-- Ganancia anual (media y mediana) y ganancia por hora de mujeres y hombres por
-- comunidad autónoma y España (INE, Encuesta anual de estructura salarial).
-- Fuentes: INE tabla 28191 (ganancia anual por comunidad, media y percentiles) y
-- tabla 30046 (ganancia media por hora, todas las secciones de actividad).
-- Euros constantes del año base del deflactor (IPC nacional del INE).
-- brecha_*_pct = (hombres − mujeres) / hombres × 100.
-- La encuesta no da Ceuta ni Melilla por separado.
with ine as (
    select * from {{ source('raw_genero', 'genero_ine') }}
    where valor > 0
),
anual as (
    select
        cod_ccaa, anio,
        max(case when estadistico = 'Media' and sexo = 'Mujeres' then valor end) as media_mujeres_eur,
        max(case when estadistico = 'Media' and sexo = 'Hombres' then valor end) as media_hombres_eur,
        max(case when estadistico = 'Mediana' and sexo = 'Mujeres' then valor end) as mediana_mujeres_eur,
        max(case when estadistico = 'Mediana' and sexo = 'Hombres' then valor end) as mediana_hombres_eur
    from ine
    where tabla = '28191'
    group by 1, 2
),
hora as (
    select
        cod_ccaa, anio,
        max(case when sexo = 'Mujeres' then valor end) as hora_mujeres_eur,
        max(case when sexo = 'Hombres' then valor end) as hora_hombres_eur
    from ine
    where tabla = '30046' and grupo = 'Todas las secciones'
    group by 1, 2
)
select
    a.cod_ccaa,
    case when a.cod_ccaa = '00' then 'España' else t.nombre end as ccaa,
    cast(a.anio as integer) as anio,
    a.media_mujeres_eur,
    a.media_hombres_eur,
    a.media_mujeres_eur * d.factor as media_mujeres_eur_real,
    a.media_hombres_eur * d.factor as media_hombres_eur_real,
    a.mediana_mujeres_eur * d.factor as mediana_mujeres_eur_real,
    a.mediana_hombres_eur * d.factor as mediana_hombres_eur_real,
    h.hora_mujeres_eur,
    h.hora_hombres_eur,
    h.hora_mujeres_eur * d.factor as hora_mujeres_eur_real,
    h.hora_hombres_eur * d.factor as hora_hombres_eur_real,
    100.0 * (a.media_hombres_eur - a.media_mujeres_eur) / a.media_hombres_eur as brecha_media_pct,
    100.0 * (a.mediana_hombres_eur - a.mediana_mujeres_eur) / a.mediana_hombres_eur as brecha_mediana_pct,
    100.0 * (h.hora_hombres_eur - h.hora_mujeres_eur) / h.hora_hombres_eur as brecha_hora_pct,
    d.anio_base
from anual a
left join hora h on h.cod_ccaa = a.cod_ccaa and h.anio = a.anio
left join {{ ref('territorios') }} t on t.nivel = 'ccaa' and t.cod = a.cod_ccaa
left join {{ ref('deflactor') }} d on d.anio = a.anio
where a.media_mujeres_eur is not null
