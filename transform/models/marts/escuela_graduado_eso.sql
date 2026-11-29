-- Tasa bruta de graduado en ESO: alumnado que obtiene el título en el curso (vía ordinaria)
-- respecto a la población de la edad teórica de terminar (15 años), en %, por sexo,
-- España y comunidades, desde 1999-2000.
-- Fuente: Ministerio de Educación, EDUCAbase (resultados, series_1_03).
select
    s.anio,
    s.curso,
    case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    s.cod_ccaa as cod,
    t.nombre,
    s.sexo,
    s.valor as graduado_eso_pct
from {{ ref('stg_escuela_educabase') }} s
join {{ ref('territorios') }} t
  on t.cod = s.cod_ccaa and t.nivel = case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end
where s.indicador = 'graduado_eso_tasa_bruta'
  and s.cod_ccaa is not null
