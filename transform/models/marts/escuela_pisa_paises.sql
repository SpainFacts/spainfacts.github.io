-- PISA: puntuación media de España, de las medias de la OCDE y de la UE y de países de
-- referencia, tal como las recogen los informes españoles de PISA 2018 y 2022 (mismas
-- cifras que la OCDE). Total por competencia y, en 2022, grupos (sexo, inmigrante,
-- titularidad) solo para España, OCDE y UE.
-- Fuente: INEE, informes españoles de PISA 2018 y 2022.
select
    p.anio,
    coalesce(p.cod_pais, 'ES') as cod_pais,
    i.pais,
    p.competencia,
    p.grupo,
    p.puntuacion,
    p.pagina as pagina_informe
from {{ source('raw_escuela', 'escuela_pisa') }} p
join {{ ref('paises_iso') }} i on i.cod_pais = coalesce(p.cod_pais, 'ES')
where p.cod_pais is not null or p.cod_ccaa = '00'
