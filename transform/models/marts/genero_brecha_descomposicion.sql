-- Elaboración propia: de dónde sale la brecha en la ganancia anual entre mujeres
-- y hombres, separando el salario por hora de las horas pagadas en el año.
-- Método en docs/elaboracion-propia/genero.md.
-- ganancia anual = ganancia por hora × horas pagadas, así que
--   anual M / anual H = (hora M / hora H) × (horas M / horas H)
-- horas_relativas_pct = (horas M / horas H) × 100, con horas = anual / hora.
-- parte_hora_pct y parte_horas_pct reparten la brecha en logaritmos y suman 100.
-- Fuentes: INE tablas 28191 (ganancia media anual) y 30046 (ganancia media por hora).
select
    cod_ccaa,
    ccaa,
    anio,
    brecha_media_pct as brecha_anual_pct,
    brecha_hora_pct,
    100.0 * (media_mujeres_eur / hora_mujeres_eur) / (media_hombres_eur / hora_hombres_eur) as horas_relativas_pct,
    media_mujeres_eur / hora_mujeres_eur as horas_mujeres,
    media_hombres_eur / hora_hombres_eur as horas_hombres,
    100.0 * ln(hora_hombres_eur / hora_mujeres_eur) / ln(media_hombres_eur / media_mujeres_eur) as parte_hora_pct,
    100.0 * ln((media_hombres_eur / hora_hombres_eur) / (media_mujeres_eur / hora_mujeres_eur))
        / ln(media_hombres_eur / media_mujeres_eur) as parte_horas_pct
from {{ ref('genero_ganancia_ccaa') }}
where hora_mujeres_eur is not null and hora_hombres_eur is not null
  and media_hombres_eur > media_mujeres_eur
