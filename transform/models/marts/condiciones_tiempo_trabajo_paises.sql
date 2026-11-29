-- Tiempo y lugar de trabajo por país (Eurostat, Encuesta de Población Activa de la UE):
-- horas efectivas semanales del empleo principal (lfsa_ewhan2, ocupados de 15 a 64 años),
-- trabajo desde casa habitual u ocasional (lfsa_ehomp, % de ocupados de 15 a 64 años) y
-- tiempo parcial involuntario (lfsa_eppgai, % del empleo a tiempo parcial de 15 a 64 años).
with e as (
    select geo, cast(anio as integer) as anio, indicador, valor
    from {{ source('raw_condiciones', 'condiciones_eurostat') }}
    where indicador not in ('mortales_por_100k', 'no_mortales_por_100k')
)

select
    p.cod_pais,
    p.pais,
    e.anio,
    max(e.valor) filter (where e.indicador = 'horas_semana') as horas_semana,
    max(e.valor) filter (where e.indicador = 'horas_semana_completa') as horas_semana_completa,
    max(e.valor) filter (where e.indicador = 'teletrabajo_habitual_pct') as teletrabajo_habitual_pct,
    max(e.valor) filter (where e.indicador = 'teletrabajo_ocasional_pct') as teletrabajo_ocasional_pct,
    max(e.valor) filter (where e.indicador = 'teletrabajo_habitual_pct')
    + max(e.valor) filter (where e.indicador = 'teletrabajo_ocasional_pct') as teletrabajo_total_pct,
    max(e.valor) filter (where e.indicador = 'parcial_involuntaria_pct') as parcial_involuntaria_pct,
    p.cod_pais || '-' || e.anio as clave
from e
inner join {{ ref('paises_iso') }} as p on p.eurostat = e.geo
group by p.cod_pais, p.pais, e.anio
