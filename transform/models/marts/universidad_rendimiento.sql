-- Rendimiento académico en los grados por curso, ámbito de estudio, tipo de universidad y
-- sexo (SIIU, indicadores de rendimiento de grado). Formato largo, una fila por indicador:
--   abandono_1 / abandono_2 / abandono_3 / abandono_global: % de la cohorte de nuevo
--     ingreso del curso que deja el estudio el 1.º, 2.º o 3.er año o en total (unidad pct);
--   graduacion_4 / _5 / _6: % de la cohorte de nuevo ingreso en grados de 4, 5 y 6 años
--     que se gradúa en el tiempo previsto o un año más (pct);
--   duracion_4 / _5 / _6: duración media en años de los egresados del curso en grados de
--     4, 5 y 6 años (anios).
-- En abandono y graduación el curso es el de ingreso de la cohorte; en duración, el de egreso.
-- anio = año del final del curso. nivel_ambito: total, ambito (10 ámbitos de 2 cifras) o
-- subambito (los nombres del SIIU, sin código).
select
    curso,
    cast(anio as integer) as anio,
    tipo_universidad,
    sexo,
    case when ambito = 'Todos los ámbitos' then 'total'
         when regexp_matches(ambito, '^\d\d - ') then 'ambito' else 'subambito' end as nivel_ambito,
    case when regexp_matches(ambito, '^\d\d - ') then regexp_replace(trim(substr(ambito, 6)), '\s+', ' ', 'g') else ambito end as ambito,
    case when ambito = 'Todos los ámbitos' then '00'
         when regexp_matches(ambito, '^\d\d - ') then left(ambito, 2) end as cod_ambito,
    case indicador
        when 'Tasa de abandono el 1º año' then 'abandono_1'
        when 'Tasa de abandono el 2º año' then 'abandono_2'
        when 'Tasa de abandono el 3º año' then 'abandono_3'
        when 'Tasa global de abandono' then 'abandono_global'
        when 'Tasa de graduación en Grados de 4 años' then 'graduacion_4'
        when 'Tasa de graduación en Grados de 5 años' then 'graduacion_5'
        when 'Tasa de graduación en Grados de 6 años' then 'graduacion_6'
        when 'Duración media en estudios de Grado de 4 años' then 'duracion_4'
        when 'Duración media en estudios de Grado de 5 años' then 'duracion_5'
        when 'Duración media en estudios de Grado de 6 años' then 'duracion_6'
    end as indicador,
    indicador as indicador_nombre,
    case when medida = 'duracion' then 'anios' else 'pct' end as unidad,
    valor
from {{ source('raw_universidad', 'universidad_siiu_rendimiento') }}
