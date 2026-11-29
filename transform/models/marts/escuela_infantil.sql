-- Tasa neta de escolarización en el primer ciclo de educación infantil (0 a 2 años):
-- % de los niños de cada edad matriculados en un centro autorizado, por edad y sexo,
-- España y comunidades, desde 1991-92.
-- Fuente: Ministerio de Educación, EDUCAbase (gen-escolar, escolar_03 a escolar_06).
select
    s.anio,
    s.curso,
    s.es_avance,
    case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    s.cod_ccaa as cod,
    t.nombre,
    case s.indicador
        when 'escolarizacion_0' then 'Menos de 1 año'
        when 'escolarizacion_1' then '1 año'
        when 'escolarizacion_2' then '2 años'
        else '0 a 2 años'
    end as edad,
    s.sexo,
    s.valor as escolarizacion_pct
from {{ ref('stg_escuela_educabase') }} s
join {{ ref('territorios') }} t
  on t.cod = s.cod_ccaa and t.nivel = case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end
where s.indicador like 'escolarizacion_%'
  and s.cod_ccaa is not null
