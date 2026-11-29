-- Tasa de alumnado repetidor (% del alumnado del curso que lo repite) en primaria, ESO y
-- bachillerato, por curso, titularidad/financiación del centro, España y comunidades, desde 2007-08.
-- Fuente: Ministerio de Educación, EDUCAbase (series gen-repetidores, repetidores_01, _03 y _05).
select
    s.anio,
    s.curso,
    s.es_avance,
    case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    s.cod_ccaa as cod,
    t.nombre,
    case s.indicador
        when 'repetidores_primaria' then 'Primaria'
        when 'repetidores_eso' then 'ESO'
        else 'Bachillerato'
    end as etapa,
    s.curso_grado,
    s.titularidad,
    s.valor as repetidores_pct
from {{ ref('stg_escuela_educabase') }} s
join {{ ref('territorios') }} t
  on t.cod = s.cod_ccaa and t.nivel = case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end
where s.indicador like 'repetidores_%'
  and s.cod_ccaa is not null
