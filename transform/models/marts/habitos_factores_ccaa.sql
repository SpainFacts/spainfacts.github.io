-- Fumadores diarios y obesidad de los adultos por comunidad autónoma y sexo, en cada edición de
-- las encuestas de salud del INE (ENSE 2006, 2011, 2017; EESE 2009, 2014, 2020; ESdE 2023).
-- Porcentaje sobre la población con respuesta (sin «No consta»), como lo publica el INE.
-- Tabaco: población de 15 años o más (16 o más en 2006 y 2009). IMC: 18 años o más, peso y
-- talla declarados.
with agg as (
    select
        edicion, encuesta, indicador, cod_ccaa, sexo,
        sum(miles) filter (where categoria = 'total') as total,
        sum(miles) filter (where categoria = 'no_consta') as no_consta,
        sum(miles) filter (where categoria = 'fumador_diario') as fumador_diario,
        sum(miles) filter (where categoria = 'obesidad') as obesidad,
        sum(miles) filter (where categoria = 'sobrepeso') as sobrepeso
    from {{ ref('stg_habitos_ine') }}
    where corte = 'ccaa' and edad = 'Total' and cod_ccaa is not null
    group by edicion, encuesta, indicador, cod_ccaa, sexo
),

pct as (
    select
        edicion, encuesta, cod_ccaa, sexo,
        max(100.0 * fumador_diario / (total - coalesce(no_consta, 0))) filter (where indicador = 'tabaco') as fumadores_diarios_pct,
        max(100.0 * obesidad / (total - coalesce(no_consta, 0))) filter (where indicador = 'imc') as obesidad_pct,
        max(100.0 * sobrepeso / (total - coalesce(no_consta, 0))) filter (where indicador = 'imc') as sobrepeso_pct
    from agg
    group by edicion, encuesta, cod_ccaa, sexo
)

select
    cast(p.edicion as integer) as anio,
    p.encuesta,
    case when p.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    p.cod_ccaa as cod,
    t.nombre,
    p.sexo,
    round(p.fumadores_diarios_pct, 2) as fumadores_diarios_pct,
    round(p.obesidad_pct, 2) as obesidad_pct,
    round(p.sobrepeso_pct, 2) as sobrepeso_pct,
    round(p.obesidad_pct + p.sobrepeso_pct, 2) as exceso_peso_pct
from pct p
join {{ ref('territorios') }} t
  on t.nivel = case when p.cod_ccaa = '00' then 'pais' else 'ccaa' end and t.cod = p.cod_ccaa
