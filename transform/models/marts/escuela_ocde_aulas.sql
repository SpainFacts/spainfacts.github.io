-- Alumnos por clase en primaria y secundaria inferior (ESO) por tipo de centro, España, media
-- OCDE y países de referencia, desde 2013.
-- Fuente: OCDE, Education at a Glance (SDMX: DSD_EAG_UOE_NON_FIN_PERS@DF_UOE_NF_PERS_CLS).
select
    cast(o.anio as integer) as anio,
    p.cod_pais,
    p.pais,
    case o.nivel_educativo when 'ISCED11_1' then 'Primaria' when 'ISCED11_2' then 'Secundaria inferior (ESO)' end as nivel_educativo,
    case o.institucion
        when 'INST_EDU' then 'Todos'
        when 'INST_EDU_PUB' then 'Pública'
        when 'INST_EDU_PRIV' then 'Privada'
        when 'INST_EDU_PRIV_GOV' then 'Privada concertada'
        when 'INST_EDU_PRIV_IND' then 'Privada no concertada'
    end as titularidad,
    o.valor as alumnos_por_clase
from {{ source('raw_escuela', 'escuela_ocde') }} o
join {{ ref('paises_iso') }} p on (p.iso3 = o.ref_area or p.cod_pais = o.ref_area)
where o.medida = 'alumnos_clase'
  and o.nivel_educativo in ('ISCED11_1', 'ISCED11_2')
  and coalesce(o.estado, 'A') = 'A'
