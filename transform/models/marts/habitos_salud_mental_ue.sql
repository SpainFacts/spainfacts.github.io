-- Recursos y hospitalizaciones de salud mental por país, por 100.000 habitantes (Eurostat):
-- psiquiatras (hlth_rs_spec, 1985-2021; cada país cuenta a los que ejercen, a los
-- profesionalmente activos o a los colegiados, ver metadatos) y altas hospitalarias de
-- pacientes ingresados por trastornos mentales y del comportamiento (CIE-10 F) y algunos
-- de sus grupos (hlth_co_disch2, 1995-2021).
select
    p.cod_pais,
    p.pais,
    cast(e.anio as integer) as anio,
    case
        when e.dataset = 'hlth_rs_spec' then 'psiquiatras'
        when e.icd10 = 'F' then 'altas_trastornos_mentales'
        when e.icd10 = 'F10' then 'altas_alcohol'
        when e.icd10 = 'F11-F19' then 'altas_drogas'
        when e.icd10 = 'F20-F29' then 'altas_esquizofrenia'
        when e.icd10 = 'F30-F39' then 'altas_trastornos_animo'
    end as indicador,
    case
        when e.dataset = 'hlth_rs_spec' then 'Psiquiatras'
        when e.icd10 = 'F' then 'Altas hospitalarias por trastornos mentales'
        when e.icd10 = 'F10' then 'Altas por trastornos debidos al alcohol'
        when e.icd10 = 'F11-F19' then 'Altas por trastornos debidos a otras drogas'
        when e.icd10 = 'F20-F29' then 'Altas por esquizofrenia y trastornos delirantes'
        when e.icd10 = 'F30-F39' then 'Altas por trastornos del estado de ánimo'
    end as indicador_nombre,
    e.valor as valor_por_100k_hab
from {{ source('raw_habitos', 'habitos_eurostat') }} e
join {{ ref('paises_iso') }} p on p.eurostat = e.geo
where e.dataset in ('hlth_rs_spec', 'hlth_co_disch2')
