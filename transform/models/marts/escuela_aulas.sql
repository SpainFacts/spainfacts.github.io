-- Número medio de alumnos por unidad (grupo o aula) por etapa y titularidad/financiación del
-- centro, España y comunidades, desde 1990-91 (según etapa).
-- Fuente: Ministerio de Educación, EDUCAbase (centros y unidades, series_2_02 a series_2_07).
select
    s.anio,
    s.curso,
    s.es_avance,
    case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    s.cod_ccaa as cod,
    t.nombre,
    case s.indicador
        when 'alumnos_unidad_infantil_1' then 'Infantil 0-2'
        when 'alumnos_unidad_infantil_2' then 'Infantil 3-5'
        when 'alumnos_unidad_primaria' then 'Primaria'
        when 'alumnos_unidad_eso' then 'ESO'
        else 'Bachillerato'
    end as etapa,
    s.titularidad,
    s.valor as alumnos_por_grupo
from {{ ref('stg_escuela_educabase') }} s
join {{ ref('territorios') }} t
  on t.cod = s.cod_ccaa and t.nivel = case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end
where s.indicador like 'alumnos_unidad_%'
  and s.cod_ccaa is not null
