-- PISA (alumnado de 15 años) por comunidad autónoma: puntuación media en matemáticas,
-- lectura y ciencias de España y de cada comunidad, en total y por grupo (sexo, condición
-- de inmigrante y titularidad del centro). PISA 2018: matemáticas y ciencias (la lectura de
-- España no se publicó); PISA 2022: matemáticas en total y las tres competencias por grupo.
-- Fuente: INEE, informes españoles de PISA 2018 (cuadros 2.1 y 2.2) y PISA 2022 (cuadro 2.1,
-- tablas 3.1.b, 3.2.b y 3.3.b). La media de matemáticas de la Comunidad de Madrid en el
-- cuadro 2.1 de 2018 (496) aparece fuera del orden del propio cuadro, entre 487 y 486: se
-- descarta por dudosa hasta comprobarla con la OCDE.
select
    p.anio,
    case when p.cod_ccaa = '00' then 'pais' else 'ccaa' end as nivel,
    p.cod_ccaa as cod,
    t.nombre,
    p.competencia,
    p.grupo,
    p.puntuacion,
    p.pagina as pagina_informe
from {{ source('raw_escuela', 'escuela_pisa') }} p
join {{ ref('territorios') }} t
  on t.cod = p.cod_ccaa and t.nivel = case when p.cod_ccaa = '00' then 'pais' else 'ccaa' end
where p.cod_ccaa is not null
  and not (p.anio = 2018 and p.cod_ccaa = '13' and p.competencia = 'Matemáticas')
