-- Tasa de idoneidad: % del alumnado de cada edad matriculado en el curso que le corresponde
-- (sin haber repetido). España y comunidades, por sexo, desde 1992-93.
-- Fuente: Ministerio de Educación, EDUCAbase (series gen-idoneidad, idoneidad_01..05).
select
    s.anio,
    s.curso,
    s.es_avance,
    case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    s.cod_ccaa as cod,
    t.nombre,
    cast(replace(s.indicador, 'idoneidad_', '') as integer) as edad,
    s.sexo,
    s.valor as idoneidad_pct
from {{ ref('stg_escuela_educabase') }} s
join {{ ref('territorios') }} t
  on t.cod = s.cod_ccaa and t.nivel = case when s.cod_ccaa = '00' then 'pais' else 'ccaa' end
where s.indicador like 'idoneidad_%'
  and s.cod_ccaa is not null
