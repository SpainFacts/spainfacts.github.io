-- Universidad en Europa por país y año (Eurostat). Formato largo, una fila por indicador:
--   titulados_25_34 (pct): población de 25 a 34 años con estudios superiores (CINE 5-8),
--     edat_lfse_03; incluye FP de grado superior, no solo universidad;
--   empleo_recientes (pct): tasa de empleo de los titulados superiores de 20 a 34 años que
--     acabaron hace 1 a 3 años y no estudian, edat_lfse_24;
--   sobrecualificacion_25_34 (pct): titulados superiores de 25 a 34 años ocupados en
--     empleos que no requieren ese nivel (CIUO 4-9), lfsa_eoqgan;
--   gasto_estudiante_pps (pps) y gasto_estudiante_eur (eur): gasto anual en centros de
--     educación terciaria (CINE 5-8) por estudiante equivalente a tiempo completo, de todas
--     las fuentes, educ_uoe_fine09. valor_real solo en euros: deflactado con el IPCA de cada
--     país (deflactor_paises), euros del anio_base.
-- Países con su ISO2 y nombre en castellano (paises_iso); UE-27 = EU27_2020.
select
    p.cod_pais,
    p.pais,
    cast(r.anio as integer) as anio,
    r.indicador,
    r.unidad,
    r.valor,
    case when r.unidad = 'eur' then round(r.valor * d.factor, 0) end as valor_real,
    case when r.unidad = 'eur' then d.anio_base end as anio_base
from {{ source('raw_universidad', 'universidad_eurostat') }} r
join {{ ref('paises_iso') }} p on p.eurostat = r.geo
left join {{ ref('deflactor_paises') }} d on d.cod_pais = p.cod_pais and d.anio = r.anio
where r.valor is not null
