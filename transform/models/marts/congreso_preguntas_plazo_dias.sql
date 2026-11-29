-- Distribución de los días hábiles que tarda el Gobierno en contestar una pregunta escrita, desde su
-- publicación en el BOCG hasta la llegada de la respuesta, por legislatura (muestra de fichas,
-- stg_congreso_preguntas_muestra). Elaboración propia. dias_habiles se corta en 30 (30 = 30 o más).
select
    legislatura,
    least(dias_habiles, 30) as dias_habiles,
    count(*) as preguntas,
    100.0 * count(*) / sum(count(*)) over (partition by legislatura) as preguntas_pct
from {{ ref('stg_congreso_preguntas_muestra') }}
where contestada and dias_habiles is not null
group by legislatura, least(dias_habiles, 30)
order by legislatura, dias_habiles
