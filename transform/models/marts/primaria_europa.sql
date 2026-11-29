-- Atención primaria en los países de la UE-27 por año (Eurostat):
--   generalistas_por_100k_hab   médicos generalistas (general practitioners, GEN_PRAC) por
--                               100.000 hab. (hlth_rs_physcat)
--   medicos_por_100k_hab        médicos que ejercen (PHYS, PRACT) por 100.000 hab. (hlth_rs_prs2)
--   enfermeras_por_100k_hab     enfermeras que ejercen (NRS, PRACT) por 100.000 hab. (hlth_rs_prs2)
--   enfermeras_por_medico       enfermeras / médicos (ambos ejerciendo)
--   consultas_medico_por_hab    consultas al médico (generalista o especialista) por habitante
--                               y año (hlth_hc_phys, serie histórica que acaba en 2021)
--   necesidades_no_cubiertas_espera_pct  % de 16 y más años que dejó de hacerse un examen
--                               médico que necesitaba por la lista de espera (hlth_silc_08)
-- La media de la UE-27 solo existe en la última (Eurostat no la calcula para las demás).
with d as (
    select
        geo, cast(anio as integer) as anio,
        max(valor) filter (where indicador = 'generalistas_por_100k_hab') as generalistas_por_100k_hab,
        max(valor) filter (where indicador = 'medicos_por_100k_hab') as medicos_por_100k_hab,
        max(valor) filter (where indicador = 'enfermeras_por_100k_hab') as enfermeras_por_100k_hab,
        max(valor) filter (where indicador = 'consultas_medico_por_hab') as consultas_medico_por_hab,
        max(valor) filter (where indicador = 'necesidades_no_cubiertas_espera_pct') as necesidades_no_cubiertas_espera_pct
    from {{ source('raw_primaria', 'primaria_eurostat') }}
    group by 1, 2
)

select
    p.cod_pais,
    p.pais,
    d.anio,
    d.generalistas_por_100k_hab,
    d.medicos_por_100k_hab,
    d.enfermeras_por_100k_hab,
    d.enfermeras_por_100k_hab / nullif(d.medicos_por_100k_hab, 0) as enfermeras_por_medico,
    d.consultas_medico_por_hab,
    d.necesidades_no_cubiertas_espera_pct
from d
join {{ ref('paises_iso') }} p on p.eurostat = d.geo
order by p.cod_pais, d.anio
