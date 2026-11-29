-- Tasa de mortalidad estandarizada por edad (por 100.000 habitantes, población estándar europea)
-- por suicidio (CIE-10 X60-X84, Y87.0), dependencia de drogas (F11-F16, F18-F19) y trastornos
-- mentales por alcohol (F10), por país y sexo. Eurostat hlth_cd_asdr2, 2011-.
select
    p.cod_pais,
    p.pais,
    cast(e.anio as integer) as anio,
    case e.icd10 when 'X60-X84_Y870' then 'suicidio' when 'TOXICO' then 'drogas' when 'F10' then 'alcohol' end as causa,
    case e.icd10
        when 'X60-X84_Y870' then 'Suicidio y lesiones autoinfligidas'
        when 'TOXICO' then 'Dependencia de drogas'
        when 'F10' then 'Trastornos mentales por consumo de alcohol'
    end as causa_nombre,
    case e.sex when 'T' then 'Ambos sexos' when 'M' then 'Hombres' when 'F' then 'Mujeres' end as sexo,
    e.valor as tasa_estandarizada_por_100k_hab
from {{ source('raw_habitos', 'habitos_eurostat') }} e
join {{ ref('paises_iso') }} p on p.eurostat = e.geo
where e.dataset = 'hlth_cd_asdr2'
